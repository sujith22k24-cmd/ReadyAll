import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/utils/readiness_calculator.dart';
import '../models/admin_models.dart';
import '../models/emergency_profile.dart';
import '../models/evacuation_plan.dart';
import '../models/readyall_state.dart';
import '../models/sos_request.dart';
import '../models/trusted_contact.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/readyall_api_service.dart';
import '../services/storage_service.dart';
import '../services/token_storage.dart';

/// Central state controller connecting ReadyAll UI to the Node.js/MongoDB API
/// with secure JWT storage and local offline cache fallback.
class ReadyAllController extends ChangeNotifier {
  ReadyAllController({
    required StorageService storage,
    required TokenStorage tokenStorage,
    required ReadyAllApiService api,
  })  : _storage = storage,
        _tokenStorage = tokenStorage,
        _api = api;

  final StorageService _storage;
  final TokenStorage _tokenStorage;
  final ReadyAllApiService _api;

  ReadyAllState _state = const ReadyAllState();
  UserAccount? _currentUser;
  List<ShareRecord> _shareHistory = const <ShareRecord>[];
  List<SosRequest> _sosRequests = const <SosRequest>[];

  // Admin state
  AdminStats _adminStats = const AdminStats();
  List<UserAccount> _adminUsers = const <UserAccount>[];
  List<AuditLogEntry> _auditLogs = const <AuditLogEntry>[];
  List<AdminSosSummary> _adminSos = const <AdminSosSummary>[];

  bool _isInitializing = true;
  bool _isBusy = false;
  bool _isOffline = false;
  String? _errorMessage;

  StorageService get storage => _storage;
  ReadyAllApiService get api => _api;
  ReadyAllState get state => _state;
  UserAccount? get currentUser => _currentUser;
  List<ShareRecord> get shareHistory => _shareHistory;
  List<SosRequest> get sosRequests => _sosRequests;
  AdminStats get adminStats => _adminStats;
  List<UserAccount> get adminUsers => _adminUsers;
  List<AuditLogEntry> get auditLogs => _auditLogs;
  List<AdminSosSummary> get adminSos => _adminSos;

  bool get isAuthenticated => _currentUser != null && _currentUser!.isActive;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isInitializing => _isInitializing;
  bool get isBusy => _isBusy;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;
  String get apiBaseUrl => _api.client.baseUrl;
  ReadinessSummary get readiness => ReadinessCalculator.calculate(_state);

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();

    await _loadLocalCache();
    final String override = _state.settings.apiBaseUrlOverride.trim();
    if (override.isNotEmpty && ApiConfig.isValidBaseUrl(override)) {
      _api.client.updateBaseUrl(override);
    }

    final String? token = await _tokenStorage.readToken();
    if (token != null && token.isNotEmpty) {
      _api.client.setAuthToken(token);
      try {
        _currentUser = await _api.getMe();
        _isOffline = false;
        await _syncAllUserData();
      } on ApiException catch (e) {
        if (e.isUnauthorized) {
          await _clearSession();
        } else {
          _isOffline = true;
          _errorMessage = e.message;
        }
      }
    }

    _isInitializing = false;
    notifyListeners();
  }

  Future<bool> checkServerHealth() async {
    try {
      await _api.checkHealth();
      _isOffline = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _isOffline = true;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateApiBaseUrl(String newUrl) async {
    final String normalized = ApiConfig.normalize(newUrl);
    if (!ApiConfig.isValidBaseUrl(normalized)) {
      throw const ApiException('Enter a valid http:// or https:// server URL.');
    }
    _api.client.updateBaseUrl(normalized);
    _state = _state.copyWith(
      settings: _state.settings.copyWith(apiBaseUrlOverride: normalized),
    );
    await _saveLocalCache();
    notifyListeners();
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
    required bool acceptedTerms,
  }) =>
      _runAction(() async {
        final AuthPayload payload = await _api.register(
          fullName: fullName,
          email: email,
          mobileNumber: mobileNumber,
          password: password,
          acceptedTerms: acceptedTerms,
        );
        await _applySession(payload);
        await _syncAllUserData();
      });

  Future<bool> login({
    required String email,
    required String password,
    bool adminOnly = false,
  }) =>
      _runAction(() async {
        final AuthPayload payload = await _api.login(
          email: email,
          password: password,
          adminOnly: adminOnly,
        );
        await _applySession(payload);
        await _syncAllUserData();
      });

  Future<void> logout() async {
    await _clearSession();
    _state = ReadyAllState(settings: _state.settings);
    _shareHistory = const <ShareRecord>[];
    _sosRequests = const <SosRequest>[];
    _adminUsers = const <UserAccount>[];
    _auditLogs = const <AuditLogEntry>[];
    _adminSos = const <AdminSosSummary>[];
    _adminStats = const AdminStats();
    _errorMessage = null;
    await _saveLocalCache();
    notifyListeners();
  }

  Future<bool> updateProfile(Map<String, dynamic> patch) => _runAction(() async {
        _currentUser = await _api.updateProfile(patch);
      });

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _runAction(() async {
        await _api.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
      });

  Future<bool> saveEmergencyCard({
    EmergencyProfile? profile,
    MobilityNeeds? mobility,
    MedicalNeeds? medical,
    CommunicationNeeds? communication,
  }) =>
      _runAction(() async {
        final Map<String, dynamic> card = await _api.saveEmergencyCard(
          profile: profile,
          mobility: mobility,
          medical: medical,
          communication: communication,
        );
        _applyCardJson(card);
        await _saveLocalCache();
      });

  Future<bool> saveEvacuationPlan(
    EvacuationPlan plan, {
    bool markReviewed = false,
  }) =>
      _runAction(() async {
        final EvacuationPlan saved = await _api.saveEvacuationPlan(
          plan,
          markReviewed: markReviewed,
        );
        _replacePlan(saved);
        await _saveLocalCache();
      });

  Future<bool> deleteEvacuationPlan(EvacuationLocationType type) =>
      _runAction(() async {
        await _api.deleteEvacuationPlan(type);
        final List<EvacuationPlan> next = _state.evacuationPlans
            .where((EvacuationPlan p) => p.locationType != type)
            .toList();
        _state = _state.copyWith(evacuationPlans: next);
        await _saveLocalCache();
      });

  Future<bool> addStep(EvacuationLocationType type, String title, String details) =>
      _runAction(() async {
        _replacePlan(
          await _api.addEvacuationStep(type: type, title: title, details: details),
        );
        await _saveLocalCache();
      });

  Future<bool> toggleStep(EvacuationLocationType type, EvacuationStep step) =>
      _runAction(() async {
        _replacePlan(
          await _api.updateEvacuationStep(
            type: type,
            stepId: step.id,
            isCompleted: !step.isCompleted,
          ),
        );
        await _saveLocalCache();
      });

  Future<bool> deleteStep(EvacuationLocationType type, String stepId) =>
      _runAction(() async {
        _replacePlan(await _api.deleteEvacuationStep(type: type, stepId: stepId));
        await _saveLocalCache();
      });

  Future<bool> addGoBagItem(
    EvacuationLocationType type,
    String label,
    String category,
  ) =>
      _runAction(() async {
        _replacePlan(
          await _api.addGoBagItem(type: type, label: label, category: category),
        );
        await _saveLocalCache();
      });

  Future<bool> toggleGoBagItem(
    EvacuationLocationType type,
    ChecklistItem item,
  ) =>
      _runAction(() async {
        _replacePlan(
          await _api.updateGoBagItem(
            type: type,
            itemId: item.id,
            isPacked: !item.isPacked,
          ),
        );
        await _saveLocalCache();
      });

  Future<bool> deleteGoBagItem(EvacuationLocationType type, String itemId) =>
      _runAction(() async {
        _replacePlan(await _api.deleteGoBagItem(type: type, itemId: itemId));
        await _saveLocalCache();
      });

  Future<bool> saveContact(TrustedContact contact, {required bool isNew}) =>
      _runAction(() async {
        final TrustedContact saved = isNew
            ? await _api.createContact(contact)
            : await _api.updateContact(contact);
        final List<TrustedContact> next = List<TrustedContact>.from(_state.contacts);
        final int idx = next.indexWhere((TrustedContact c) => c.id == saved.id);
        if (idx >= 0) {
          next[idx] = saved;
        } else {
          next.add(saved);
        }
        next.sort((TrustedContact a, TrustedContact b) => a.priority.compareTo(b.priority));
        _state = _state.copyWith(contacts: next);
        await _saveLocalCache();
      });

  Future<bool> deleteContact(String contactId) => _runAction(() async {
        await _api.deleteContact(contactId);
        _state = _state.copyWith(
          contacts: _state.contacts
              .where((TrustedContact c) => c.id != contactId)
              .toList(),
        );
        await _saveLocalCache();
      });

  Future<SharePreviewPayload?> fetchSharePreview(String contactId) async {
    try {
      return await _api.previewShare(contactId);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<SharePreviewPayload?> confirmAndRecordShare(String contactId) async {
    try {
      final SharePreviewPayload payload = await _api.confirmShare(contactId);
      _shareHistory = await _api.fetchShareHistory();
      _errorMessage = null;
      notifyListeners();
      return payload;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<bool> revokeShare(String shareId) => _runAction(() async {
        await _api.revokeShare(shareId);
        _shareHistory = await _api.fetchShareHistory();
      });

  Future<bool> sendSos({
    required String description,
    required List<String> assistanceNeeds,
    required List<String> contactIds,
  }) =>
      _runAction(() async {
        // Unique idempotency key prevents duplicate SOS records if retried.
        final String requestId =
            '${DateTime.now().microsecondsSinceEpoch}-${_currentUser?.id ?? "u"}';
        await _api.createSosRequest(
          description: description,
          assistanceNeeds: assistanceNeeds,
          contactIds: contactIds,
          consentConfirmed: true,
          clientRequestId: requestId,
        );
        _sosRequests = await _api.fetchMySosRequests();
      });

  Future<bool> updateSosStatus(String sosId, String status) => _runAction(() async {
        await _api.updateSosStatus(sosId: sosId, status: status);
        _sosRequests = await _api.fetchMySosRequests();
      });

  Future<bool> loadAdminData({String search = ''}) => _runAction(() async {
        final Map<String, dynamic> dash = await _api.fetchAdminDashboard();
        _adminStats = AdminStats.fromJson(dash['stats'] as Map<String, dynamic>?);
        _adminUsers = await _api.fetchAdminUsers(search: search);
        _adminSos = await _api.fetchAdminSos();
        _auditLogs = await _api.fetchAuditLogs();
      });

  Future<bool> adminToggleUserStatus(UserAccount user) => _runAction(() async {
        await _api.updateUserStatus(userId: user.id, isActive: !user.isActive);
        _adminUsers = await _api.fetchAdminUsers();
        final Map<String, dynamic> dash = await _api.fetchAdminDashboard();
        _adminStats = AdminStats.fromJson(dash['stats'] as Map<String, dynamic>?);
        _auditLogs = await _api.fetchAuditLogs();
      });

  Future<bool> adminChangeUserRole(UserAccount user, String role) =>
      _runAction(() async {
        await _api.updateUserRole(userId: user.id, role: role);
        _adminUsers = await _api.fetchAdminUsers();
        _auditLogs = await _api.fetchAuditLogs();
      });

  Future<bool> adminUpdateSosStatus(String sosId, String status) =>
      _runAction(() async {
        await _api.updateAdminSosStatus(sosId: sosId, status: status);
        _adminSos = await _api.fetchAdminSos();
        final Map<String, dynamic> dash = await _api.fetchAdminDashboard();
        _adminStats = AdminStats.fromJson(dash['stats'] as Map<String, dynamic>?);
      });

  Future<void> refreshData() => _runAction(() => _syncAllUserData());

  void setThemeMode(ThemeMode mode) {
    _state = _state.copyWith(settings: _state.settings.copyWith(themeMode: mode));
    _saveLocalCache();
    notifyListeners();
  }

  void toggleHighContrast() {
    _state = _state.copyWith(
      settings:
          _state.settings.copyWith(highContrast: !_state.settings.highContrast),
    );
    _saveLocalCache();
    notifyListeners();
  }

  void toggleLargeTextBoost() {
    _state = _state.copyWith(
      settings: _state.settings
          .copyWith(largeTextBoost: !_state.settings.largeTextBoost),
    );
    _saveLocalCache();
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> _applySession(AuthPayload payload) async {
    _api.client.setAuthToken(payload.token);
    await _tokenStorage.writeToken(payload.token);
    _currentUser = payload.user;
    _isOffline = false;
  }

  Future<void> _clearSession() async {
    _api.client.setAuthToken(null);
    await _tokenStorage.clearToken();
    _currentUser = null;
  }

  Future<void> _syncAllUserData() async {
    if (_currentUser == null) return;
    final Map<String, dynamic> card = await _api.fetchEmergencyCard();
    _applyCardJson(card);

    final List<EvacuationPlan> plans = await _api.fetchEvacuationPlans();
    final List<TrustedContact> contacts = await _api.fetchContacts();
    final List<ShareRecord> shares = await _api.fetchShareHistory();
    final List<SosRequest> sos = await _api.fetchMySosRequests();

    _state = _state.copyWith(
      evacuationPlans: plans,
      contacts: contacts,
      lastUpdated: DateTime.now(),
    );
    _shareHistory = shares;
    _sosRequests = sos;
    await _saveLocalCache();

    if (_currentUser!.isAdmin) {
      final Map<String, dynamic> dash = await _api.fetchAdminDashboard();
      _adminStats = AdminStats.fromJson(dash['stats'] as Map<String, dynamic>?);
      _adminUsers = await _api.fetchAdminUsers();
      _adminSos = await _api.fetchAdminSos();
      _auditLogs = await _api.fetchAuditLogs();
    }
  }

  void _applyCardJson(Map<String, dynamic> card) {
    _state = _state.copyWith(
      profile: EmergencyProfile.fromJson(card['profile'] as Map<String, dynamic>?),
      mobilityNeeds:
          MobilityNeeds.fromJson(card['mobility'] as Map<String, dynamic>?),
      medicalNeeds:
          MedicalNeeds.fromJson(card['medical'] as Map<String, dynamic>?),
      communicationNeeds: CommunicationNeeds.fromJson(
        card['communication'] as Map<String, dynamic>?,
      ),
      lastUpdated: DateTime.tryParse(card['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  void _replacePlan(EvacuationPlan saved) {
    final List<EvacuationPlan> next = List<EvacuationPlan>.from(_state.evacuationPlans);
    final int idx = next.indexWhere(
      (EvacuationPlan p) => p.locationType == saved.locationType,
    );
    if (idx >= 0) {
      next[idx] = saved;
    } else {
      next.add(saved);
    }
    _state = _state.copyWith(evacuationPlans: next);
  }

  Future<void> _loadLocalCache() async {
    try {
      final String? raw = await _storage.readRawState();
      if (raw != null && raw.isNotEmpty) {
        final dynamic decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _state = ReadyAllState.fromJson(decoded);
        }
      }
    } catch (_) {
      // Corrupt local cache falls back cleanly to defaults.
    }
  }

  Future<void> _saveLocalCache() async {
    try {
      await _storage.writeRawState(jsonEncode(_state.toJson()));
    } catch (_) {
      // Ignore cache write errors.
    }
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      _isOffline = false;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      if (e.isUnauthorized) {
        await _clearSession();
      }
      return false;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
