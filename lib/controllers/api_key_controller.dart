import 'package:flutter/foundation.dart';

import '../models/api_key_entry.dart';
import '../services/api_key_storage.dart';

class ApiKeyController extends ChangeNotifier {
  ApiKeyController({
    required ApiKeyStorage storage,
    String Function()? idGenerator,
  }) : _storage = storage,
       _idGenerator =
           idGenerator ??
           (() => DateTime.now().microsecondsSinceEpoch.toString());

  final ApiKeyStorage _storage;
  final String Function() _idGenerator;

  List<ApiKeyEntry> _entries = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ApiKeyEntry> get entries => List.unmodifiable(_entries);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadEntries() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = _sorted(await _storage.loadEntries());
    } catch (_) {
      _errorMessage = 'Could not load API keys.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String? validateName(String value, {String? excludingId}) {
    final name = value.trim();
    if (name.isEmpty) {
      return 'Name is required.';
    }

    final isDuplicate = _entries.any(
      (entry) =>
          entry.id != excludingId &&
          entry.name.toLowerCase() == name.toLowerCase(),
    );
    if (isDuplicate) {
      return 'Name must be unique.';
    }

    return null;
  }

  String? validateApiKey(String value) {
    if (value.trim().isEmpty) {
      return 'API key is required.';
    }
    return null;
  }

  Future<void> addEntry({required String name, required String apiKey}) async {
    _validate(name: name, apiKey: apiKey);
    final candidate = [
      ..._entries,
      ApiKeyEntry(id: _idGenerator(), name: name.trim(), apiKey: apiKey.trim()),
    ];
    await _persist(candidate);
  }

  Future<void> updateEntry({
    required ApiKeyEntry entry,
    required String name,
    required String apiKey,
  }) async {
    _validate(name: name, apiKey: apiKey, excludingId: entry.id);
    final candidate = _entries
        .map(
          (item) => item.id == entry.id
              ? item.copyWith(name: name.trim(), apiKey: apiKey.trim())
              : item,
        )
        .toList();
    await _persist(candidate);
  }

  Future<void> deleteEntry(String id) async {
    final candidate = _entries.where((entry) => entry.id != id).toList();
    await _persist(candidate);
  }

  void _validate({
    required String name,
    required String apiKey,
    String? excludingId,
  }) {
    final nameError = validateName(name, excludingId: excludingId);
    final apiKeyError = validateApiKey(apiKey);
    if (nameError != null || apiKeyError != null) {
      throw ArgumentError(nameError ?? apiKeyError);
    }
  }

  Future<void> _persist(List<ApiKeyEntry> candidate) async {
    await _storage.saveEntries(candidate);
    _entries = _sorted(candidate);
    _errorMessage = null;
    notifyListeners();
  }

  List<ApiKeyEntry> _sorted(List<ApiKeyEntry> entries) {
    final result = [...entries];
    result.sort(
      (first, second) =>
          first.name.toLowerCase().compareTo(second.name.toLowerCase()),
    );
    return result;
  }
}
