import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import 'storage_service.dart';

/// SharedPreferences-backed storage implementation (Android & Web).
class LocalStorageService implements StorageService {
  const LocalStorageService();

  @override
  Future<String?> readRawState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.storageKey);
  }

  @override
  Future<void> writeRawState(String jsonPayload) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.storageKey, jsonPayload);
  }

  @override
  Future<void> clearState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.storageKey);
  }
}
