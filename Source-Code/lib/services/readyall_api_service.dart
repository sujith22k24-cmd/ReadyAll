import '../models/admin_models.dart';
import '../models/emergency_profile.dart';
import '../models/evacuation_plan.dart';
import '../models/sos_request.dart';
import '../models/trusted_contact.dart';
import '../models/user_model.dart';
import 'api_client.dart';

/// Auth session payload returned by login/register endpoints.
class AuthPayload {
  const AuthPayload({required this.token, required this.user});
  final String token;
  final UserAccount user;
}

/// Share preview payload returned by the backend.
class SharePreviewPayload {
  const SharePreviewPayload({
    required this.includedFields,
    required this.summaryText,
  });

  final List<String> includedFields;
  final String summaryText;
}

/// Typed wrapper over all ReadyAll Node.js/Express REST API endpoints.
class ReadyAllApiService {
  const ReadyAllApiService({required this.client});

  final ApiClient client;

  // --- Health ---
  Future<Map<String, dynamic>> checkHealth() => client.get('/api/health');

  // --- Auth & Profile ---
  Future<AuthPayload> register({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
    required bool acceptedTerms,
  }) async {
    final Map<String, dynamic> res = await client.post(
      '/api/auth/register',
      body: <String, dynamic>{
        'fullName': fullName.trim(),
        'email': email.trim(),
        'mobileNumber': mobileNumber.trim(),
        'password': password,
        'acceptedTerms': acceptedTerms,
      },
    );
    return AuthPayload(
      token: res['token']?.toString() ?? '',
      user: UserAccount.fromJson(res['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthPayload> login({
    required String email,
    required String password,
    bool adminOnly = false,
  }) async {
    final String path = adminOnly ? '/api/auth/admin/login' : '/api/auth/login';
    final Map<String, dynamic> res = await client.post(
      path,
      body: <String, dynamic>{
        'email': email.trim(),
        'password': password,
      },
    );
    return AuthPayload(
      token: res['token']?.toString() ?? '',
      user: UserAccount.fromJson(res['user'] as Map<String, dynamic>),
    );
  }

  Future<UserAccount> getMe() async {
    final Map<String, dynamic> res = await client.get('/api/auth/me');
    return UserAccount.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<UserAccount> updateProfile(Map<String, dynamic> patch) async {
    final Map<String, dynamic> res =
        await client.patch('/api/auth/me', body: patch);
    return UserAccount.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await client.post(
      '/api/auth/change-password',
      body: <String, dynamic>{
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  // --- Emergency Card ---
  Future<Map<String, dynamic>> fetchEmergencyCard() async {
    final Map<String, dynamic> res = await client.get('/api/emergency-card');
    return res['card'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> saveEmergencyCard({
    EmergencyProfile? profile,
    MobilityNeeds? mobility,
    MedicalNeeds? medical,
    CommunicationNeeds? communication,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{
      if (profile != null) 'profile': profile.toJson(),
      if (mobility != null) 'mobility': mobility.toJson(),
      if (medical != null) 'medical': medical.toJson(),
      if (communication != null) 'communication': communication.toJson(),
    };
    final Map<String, dynamic> res =
        await client.put('/api/emergency-card', body: body);
    return res['card'] as Map<String, dynamic>;
  }

  // --- Evacuation Plans ---
  Future<List<EvacuationPlan>> fetchEvacuationPlans() async {
    final Map<String, dynamic> res = await client.get('/api/evacuation-plans');
    final List<dynamic> list = res['plans'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(EvacuationPlan.fromJson)
        .toList();
  }

  Future<EvacuationPlan> saveEvacuationPlan(
    EvacuationPlan plan, {
    bool markReviewed = false,
  }) async {
    final Map<String, dynamic> res = await client.put(
      '/api/evacuation-plans/${plan.locationType.name}',
      body: <String, dynamic>{
        'locationName': plan.locationName,
        'address': plan.address,
        'primaryExit': plan.primaryExit,
        'secondaryExit': plan.secondaryExit,
        'assemblyPoint': plan.assemblyPoint,
        'accessibilityBarriers': plan.accessibilityBarriers,
        'utilityShutoffNotes': plan.utilityShutoffNotes,
        'assistanceRoles': plan.assistanceRoles,
        'markReviewed': markReviewed,
      },
    );
    return EvacuationPlan.fromJson(res['plan'] as Map<String, dynamic>);
  }

  Future<void> deleteEvacuationPlan(EvacuationLocationType type) async {
    await client.delete('/api/evacuation-plans/${type.name}');
  }

  Future<EvacuationPlan> addEvacuationStep({
    required EvacuationLocationType type,
    required String title,
    String details = '',
  }) async {
    final Map<String, dynamic> res = await client.post(
      '/api/evacuation-plans/${type.name}/steps',
      body: <String, dynamic>{'title': title, 'details': details},
    );
    return EvacuationPlan.fromJson(res['plan'] as Map<String, dynamic>);
  }

  Future<EvacuationPlan> updateEvacuationStep({
    required EvacuationLocationType type,
    required String stepId,
    String? title,
    String? details,
    bool? isCompleted,
    int? order,
  }) async {
    final Map<String, dynamic> res = await client.patch(
      '/api/evacuation-plans/${type.name}/steps/$stepId',
      body: <String, dynamic>{
        if (title != null) 'title': title,
        if (details != null) 'details': details,
        if (isCompleted != null) 'isCompleted': isCompleted,
        if (order != null) 'order': order,
      },
    );
    return EvacuationPlan.fromJson(res['plan'] as Map<String, dynamic>);
  }

  Future<EvacuationPlan> deleteEvacuationStep({
    required EvacuationLocationType type,
    required String stepId,
  }) async {
    final Map<String, dynamic> res = await client.delete(
      '/api/evacuation-plans/${type.name}/steps/$stepId',
    );
    return EvacuationPlan.fromJson(res['plan'] as Map<String, dynamic>);
  }

  Future<EvacuationPlan> addGoBagItem({
    required EvacuationLocationType type,
    required String label,
    String category = 'Essentials',
  }) async {
    final Map<String, dynamic> res = await client.post(
      '/api/evacuation-plans/${type.name}/go-bag',
      body: <String, dynamic>{'label': label, 'category': category},
    );
    return EvacuationPlan.fromJson(res['plan'] as Map<String, dynamic>);
  }

  Future<EvacuationPlan> updateGoBagItem({
    required EvacuationLocationType type,
    required String itemId,
    bool? isPacked,
  }) async {
    final Map<String, dynamic> res = await client.patch(
      '/api/evacuation-plans/${type.name}/go-bag/$itemId',
      body: <String, dynamic>{if (isPacked != null) 'isPacked': isPacked},
    );
    return EvacuationPlan.fromJson(res['plan'] as Map<String, dynamic>);
  }

  Future<EvacuationPlan> deleteGoBagItem({
    required EvacuationLocationType type,
    required String itemId,
  }) async {
    final Map<String, dynamic> res = await client.delete(
      '/api/evacuation-plans/${type.name}/go-bag/$itemId',
    );
    return EvacuationPlan.fromJson(res['plan'] as Map<String, dynamic>);
  }

  // --- Trusted Contacts & Sharing ---
  Future<List<TrustedContact>> fetchContacts() async {
    final Map<String, dynamic> res = await client.get('/api/contacts');
    final List<dynamic> list =
        res['contacts'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(TrustedContact.fromJson)
        .toList();
  }

  Future<TrustedContact> createContact(TrustedContact contact) async {
    final Map<String, dynamic> res =
        await client.post('/api/contacts', body: contact.toJson());
    return TrustedContact.fromJson(res['contact'] as Map<String, dynamic>);
  }

  Future<TrustedContact> updateContact(TrustedContact contact) async {
    final Map<String, dynamic> res = await client.patch(
      '/api/contacts/${contact.id}',
      body: contact.toJson(),
    );
    return TrustedContact.fromJson(res['contact'] as Map<String, dynamic>);
  }

  Future<void> deleteContact(String contactId) async {
    await client.delete('/api/contacts/$contactId');
  }

  Future<SharePreviewPayload> previewShare(String contactId) async {
    final Map<String, dynamic> res =
        await client.get('/api/contacts/$contactId/share-preview');
    final List<dynamic> fields =
        res['includedFields'] as List<dynamic>? ?? const <dynamic>[];
    return SharePreviewPayload(
      includedFields: fields.map((dynamic e) => e.toString()).toList(),
      summaryText: res['summaryText']?.toString() ?? '',
    );
  }

  Future<SharePreviewPayload> confirmShare(String contactId) async {
    final Map<String, dynamic> res = await client.post(
      '/api/contacts/$contactId/share',
      body: <String, dynamic>{'consentConfirmed': true},
    );
    final List<dynamic> fields =
        res['includedFields'] as List<dynamic>? ?? const <dynamic>[];
    return SharePreviewPayload(
      includedFields: fields.map((dynamic e) => e.toString()).toList(),
      summaryText: res['summaryText']?.toString() ?? '',
    );
  }

  Future<List<ShareRecord>> fetchShareHistory() async {
    final Map<String, dynamic> res =
        await client.get('/api/contacts/shares/history');
    final List<dynamic> list =
        res['shares'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ShareRecord.fromJson)
        .toList();
  }

  Future<ShareRecord> revokeShare(String shareId) async {
    final Map<String, dynamic> res =
        await client.patch('/api/contacts/shares/$shareId/revoke');
    return ShareRecord.fromJson(res['share'] as Map<String, dynamic>);
  }

  // --- SOS Assistance ---
  Future<List<SosRequest>> fetchMySosRequests() async {
    final Map<String, dynamic> res = await client.get('/api/sos');
    final List<dynamic> list =
        res['requests'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(SosRequest.fromJson)
        .toList();
  }

  Future<SosRequest> createSosRequest({
    required String description,
    required List<String> assistanceNeeds,
    required List<String> contactIds,
    required bool consentConfirmed,
    String? clientRequestId,
  }) async {
    final Map<String, dynamic> res = await client.post(
      '/api/sos',
      body: <String, dynamic>{
        'description': description,
        'assistanceNeeds': assistanceNeeds,
        'contactIds': contactIds,
        'consentConfirmed': consentConfirmed,
        if (clientRequestId != null && clientRequestId.isNotEmpty)
          'clientRequestId': clientRequestId,
      },
    );
    return SosRequest.fromJson(res['sos'] as Map<String, dynamic>);
  }

  Future<SosRequest> updateSosStatus({
    required String sosId,
    required String status,
  }) async {
    final Map<String, dynamic> res = await client.patch(
      '/api/sos/$sosId/status',
      body: <String, dynamic>{'status': status},
    );
    return SosRequest.fromJson(res['sos'] as Map<String, dynamic>);
  }

  // --- Admin ---
  Future<Map<String, dynamic>> fetchAdminDashboard() =>
      client.get('/api/admin/dashboard');

  Future<List<UserAccount>> fetchAdminUsers({String search = ''}) async {
    final Map<String, dynamic> res = await client.get(
      '/api/admin/users',
      queryParameters:
          search.trim().isNotEmpty ? <String, String>{'search': search.trim()} : null,
    );
    final List<dynamic> list =
        res['users'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(UserAccount.fromJson)
        .toList();
  }

  Future<UserAccount> updateUserStatus({
    required String userId,
    required bool isActive,
  }) async {
    final Map<String, dynamic> res = await client.patch(
      '/api/admin/users/$userId/status',
      body: <String, dynamic>{'isActive': isActive},
    );
    return UserAccount.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<UserAccount> updateUserRole({
    required String userId,
    required String role,
  }) async {
    final Map<String, dynamic> res = await client.patch(
      '/api/admin/users/$userId/role',
      body: <String, dynamic>{'role': role},
    );
    return UserAccount.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<List<AdminSosSummary>> fetchAdminSos() async {
    final Map<String, dynamic> res = await client.get('/api/admin/sos');
    final List<dynamic> list =
        res['requests'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(AdminSosSummary.fromJson)
        .toList();
  }

  Future<void> updateAdminSosStatus({
    required String sosId,
    required String status,
  }) async {
    await client.patch(
      '/api/admin/sos/$sosId/status',
      body: <String, dynamic>{'status': status},
    );
  }

  Future<List<AuditLogEntry>> fetchAuditLogs() async {
    final Map<String, dynamic> res = await client.get('/api/admin/audit-logs');
    final List<dynamic> list =
        res['logs'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(AuditLogEntry.fromJson)
        .toList();
  }
}
