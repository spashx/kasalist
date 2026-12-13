// RQ-BCK-001 / RQ-BCK-002 / D-92
// Widget tests of the backup screen validation.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/services/backup_service.dart';
import 'package:flutins/presentation/backup/backup_screen.dart';

import '../../helpers/pump_app.dart';

const String _shortPassword = 'short';
const String _validPassword = 'long enough password';
const String _otherPassword = 'another long password';

Future<void> _pumpScreen(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(child: localizedApp(const BackupScreen())),
  );
}

Future<void> _tapCreate(WidgetTester tester) async {
  final create = find.text('Create backup');
  await tester.ensureVisible(create);
  await tester.tap(create);
  await tester.pump();
}

void main() {
  group('BackupScreen -- RQ-BCK-001 / RQ-BCK-002', () {
    testWidgets('Given the screen, When opened, Then both cards are shown', (
      tester,
    ) async {
      await _pumpScreen(tester);
      expect(find.text('Create a backup'), findsOneWidget);
      expect(find.text('Restore a backup'), findsOneWidget);
      expect(
        find.text('Without this password the backup cannot be restored.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Given a short password, When creating, Then a minimum length error is shown',
      (tester) async {
        await _pumpScreen(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          _shortPassword,
        );
        await _tapCreate(tester);
        expect(
          find.text(
            'At least ${BackupConstants.minPasswordLength} characters.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Given different passwords, When creating, Then a mismatch error is shown',
      (tester) async {
        await _pumpScreen(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          _validPassword,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Confirm password'),
          _otherPassword,
        );
        await _tapCreate(tester);
        expect(find.text('Passwords do not match.'), findsOneWidget);
        expect(find.textContaining('At least'), findsNothing);
      },
    );

    testWidgets(
      'Given the password fields, When rendered, Then they are obscured',
      (tester) async {
        await _pumpScreen(tester);
        final fields = tester.widgetList<TextField>(find.byType(TextField));
        expect(fields.every((f) => f.obscureText), isTrue);
      },
    );
  });
}
