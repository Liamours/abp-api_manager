import 'package:api_key_manager/models/api_key_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes and deserializes an API key entry', () {
    const entry = ApiKeyEntry(
      id: 'entry-1',
      name: 'OpenAI Demo',
      apiKey: 'sk-demo-value',
    );

    final restored = ApiKeyEntry.fromJson(entry.toJson());

    expect(restored.id, entry.id);
    expect(restored.name, entry.name);
    expect(restored.apiKey, entry.apiKey);
  });
}
