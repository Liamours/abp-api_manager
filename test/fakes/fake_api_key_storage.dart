import 'package:api_key_manager/models/api_key_entry.dart';
import 'package:api_key_manager/services/api_key_storage.dart';

class FakeApiKeyStorage implements ApiKeyStorage {
  FakeApiKeyStorage({List<ApiKeyEntry>? entries, this.shouldFail = false})
    : entries = [...?entries];

  List<ApiKeyEntry> entries;
  bool shouldFail;

  @override
  Future<List<ApiKeyEntry>> loadEntries() async {
    if (shouldFail) {
      throw StateError('Storage failure');
    }
    return [...entries];
  }

  @override
  Future<void> saveEntries(List<ApiKeyEntry> entries) async {
    if (shouldFail) {
      throw StateError('Storage failure');
    }
    this.entries = [...entries];
  }
}
