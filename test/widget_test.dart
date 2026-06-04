import 'package:api_key_manager/app.dart';
import 'package:api_key_manager/models/api_key_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/fake_api_key_storage.dart';

void main() {
  testWidgets('shows the empty state', (tester) async {
    await tester.pumpWidget(ApiKeyManagerApp(storage: FakeApiKeyStorage()));
    await tester.pumpAndSettle();

    expect(find.text('No API keys saved'), findsOneWidget);
    expect(find.text('Add key'), findsOneWidget);
  });

  testWidgets('masks stored API keys by default', (tester) async {
    const entry = ApiKeyEntry(
      id: 'entry-1',
      name: 'OpenAI Demo',
      apiKey: 'sk-demo-value',
    );
    await tester.pumpWidget(
      ApiKeyManagerApp(storage: FakeApiKeyStorage(entries: const [entry])),
    );
    await tester.pumpAndSettle();

    expect(find.text(entry.apiKey), findsNothing);
    final maskedText = tester.widget<Text>(
      find.byKey(const ValueKey('api-key-entry-1')),
    );
    expect(maskedText.data, '*************');
  });

  testWidgets('validates required form fields', (tester) async {
    await tester.pumpWidget(ApiKeyManagerApp(storage: FakeApiKeyStorage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add key'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('Name is required.'), findsOneWidget);
    expect(find.text('API key is required.'), findsOneWidget);
  });
}
