import 'package:api_key_manager/controllers/api_key_controller.dart';
import 'package:api_key_manager/models/api_key_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_api_key_storage.dart';

void main() {
  test('loads entries sorted by name', () async {
    final storage = FakeApiKeyStorage(
      entries: const [
        ApiKeyEntry(id: '2', name: 'Weather API', apiKey: 'weather-demo'),
        ApiKeyEntry(id: '1', name: 'OpenAI Demo', apiKey: 'openai-demo'),
      ],
    );
    final controller = ApiKeyController(storage: storage);

    await controller.loadEntries();

    expect(controller.entries.map((entry) => entry.name), [
      'OpenAI Demo',
      'Weather API',
    ]);
  });

  test('adds, updates, and deletes entries through storage', () async {
    final storage = FakeApiKeyStorage();
    final controller = ApiKeyController(
      storage: storage,
      idGenerator: () => 'entry-1',
    );

    await controller.addEntry(name: 'OpenAI Demo', apiKey: 'openai-demo');
    expect(storage.entries.single.name, 'OpenAI Demo');

    await controller.updateEntry(
      entry: controller.entries.single,
      name: 'OpenAI Test',
      apiKey: 'openai-test',
    );
    expect(storage.entries.single.name, 'OpenAI Test');
    expect(storage.entries.single.apiKey, 'openai-test');

    await controller.deleteEntry('entry-1');
    expect(storage.entries, isEmpty);
  });

  test('rejects empty and duplicate values', () async {
    final controller = ApiKeyController(
      storage: FakeApiKeyStorage(
        entries: const [
          ApiKeyEntry(id: '1', name: 'OpenAI Demo', apiKey: 'openai-demo'),
        ],
      ),
    );
    await controller.loadEntries();

    expect(controller.validateName(''), 'Name is required.');
    expect(controller.validateName('openai demo'), 'Name must be unique.');
    expect(controller.validateApiKey(' '), 'API key is required.');
  });

  test('keeps visible entries unchanged when saving fails', () async {
    final storage = FakeApiKeyStorage(
      entries: const [
        ApiKeyEntry(id: '1', name: 'OpenAI Demo', apiKey: 'openai-demo'),
      ],
    );
    final controller = ApiKeyController(storage: storage);
    await controller.loadEntries();
    storage.shouldFail = true;

    await expectLater(
      controller.addEntry(name: 'Weather API', apiKey: 'weather-demo'),
      throwsStateError,
    );

    expect(controller.entries.single.name, 'OpenAI Demo');
  });
}
