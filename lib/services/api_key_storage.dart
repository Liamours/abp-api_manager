import '../models/api_key_entry.dart';

abstract class ApiKeyStorage {
  Future<List<ApiKeyEntry>> loadEntries();

  Future<void> saveEntries(List<ApiKeyEntry> entries);
}
