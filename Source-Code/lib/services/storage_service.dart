/// Abstract offline-first storage interface for ReadyAll.
abstract interface class StorageService {
  Future<String?> readRawState();
  Future<void> writeRawState(String jsonPayload);
  Future<void> clearState();
}
