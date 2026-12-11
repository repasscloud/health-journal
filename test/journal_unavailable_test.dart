import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/journal_open_failure.dart';
import 'package:health_journal/features/journal_unavailable.dart';
import 'package:health_journal/platform/security/secure_installation_key_store.dart';

void main() {
  test('Android secure storage never erases entries after an error', () {
    expect(
      SecureInstallationKeyStore.androidOptions.toMap()['resetOnError'],
      'false',
    );
  });

  test('every open failure has its own explanation', () {
    final texts = {
      for (final failure in JournalOpenFailure.values)
        JournalUnavailable.explanation(failure),
    };
    expect(texts, hasLength(JournalOpenFailure.values.length));
    for (final text in texts) {
      // Reassure the user; never claim data was lost.
      expect(
        text,
        anyOf(contains('not been changed'), contains('Nothing has been')),
      );
    }
  });

  test('a key-store failure also covers a damaged key', () {
    final text = JournalUnavailable.explanation(
      JournalOpenFailure.keyStoreUnavailable,
    );
    expect(text, isNot(contains('did not respond')));
    expect(text, contains('may be damaged'));
    expect(text, contains('portable backup'));
  });

  Future<({List<String> calls})> pump(
    WidgetTester tester,
    JournalOpenFailure failure, {
    bool eraseAccepted = false,
  }) async {
    final calls = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: JournalUnavailable(
              failure: failure,
              onRetry: () => calls.add('retry'),
              onErase: () async {
                calls.add('erase');
                return eraseAccepted;
              },
            ),
          ),
        ),
      ),
    );
    return (calls: calls);
  }

  testWidgets('retry is always offered and nothing is erased by default', (
    tester,
  ) async {
    for (final failure in JournalOpenFailure.values) {
      final result = await pump(tester, failure);
      expect(find.text('Journal unavailable'), findsOneWidget);
      expect(
        find.text(JournalUnavailable.explanation(failure)),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(result.calls, ['retry']);
    }
  });

  testWidgets('a newer-schema journal is never offered erase', (tester) async {
    await pump(tester, JournalOpenFailure.unsupportedSchema);
    expect(find.text('Erase and start over'), findsNothing);
  });

  testWidgets('erase needs the typed confirmation and reports failure', (
    tester,
  ) async {
    final result = await pump(tester, JournalOpenFailure.keyMissing);
    await tester.tap(find.text('Erase and start over'));
    await tester.pumpAndSettle();
    final erase = find.widgetWithText(FilledButton, 'Erase app data');
    expect(tester.widget<FilledButton>(erase).onPressed, isNull);
    await tester.enterText(
      find.widgetWithText(TextField, 'Type ERASE'),
      'erase',
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(erase).onPressed, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result.calls, isEmpty);

    await tester.tap(find.text('Erase and start over'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Type ERASE'),
      'ERASE',
    );
    await tester.pumpAndSettle();
    await tester.tap(erase);
    await tester.pumpAndSettle();
    expect(result.calls, ['erase']);
    expect(find.text('Could not erase app data. Try again.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
