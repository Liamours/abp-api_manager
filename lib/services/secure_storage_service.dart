import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/api_key_entry.dart';
import 'api_key_storage.dart';

class SecureStorageService implements ApiKeyStorage {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _entriesKey = 'api_key_entries';

  final FlutterSecureStorage _storage;

  @override
  Future<List<ApiKeyEntry>> loadEntries() async {
    final value = await _storage.read(key: _entriesKey);
    if (value == null || value.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(value);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Stored API key data is invalid.');
    }

    return decoded
        .map(
          (item) => ApiKeyEntry.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
        .toList();
  }

  @override
  Future<void> saveEntries(List<ApiKeyEntry> entries) async {
    final value = jsonEncode(entries.map((entry) => entry.toJson()).toList());
    await _storage.write(key: _entriesKey, value: value);
  }
}
