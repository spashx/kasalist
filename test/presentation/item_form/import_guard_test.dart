// RQ-MED-007 / RQ-MED-006 / RQ-LNG-001 / DEC-MED-007 / RQ-INV-002 / DEC-INV-003
// Widget test: a rejected photo import is reported in the item form with a
// localised message; other import failures keep the generic message.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/services/media_store.dart';
import 'package:flutins/presentation/item_form/media_edit_session.dart';
import 'package:flutins/presentation/item_form/widgets/import_guard.dart';

import '../../helpers/pump_app.dart';

const String _runLabel = 'run';
const String _failurePrefix = 'Could not add the file';
const String _unsupportedEn = 'This file is not a readable image.';
const String _unsupportedFr = "Ce fichier n'est pas une image lisible.";
const String _exceptionName = 'UnsupportedPhotoException';
const Locale _french = Locale('fr');

// RQ-MED-006: pumps a button running [action] through guardImport.
Future<void> _runGuarded(
  WidgetTester tester,
  Future<void> Function() action, {
  Locale locale = testLocale,
}) async {
  await tester.pumpWidget(
    localizedApp(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => guardImport(context, action),
            child: const Text(_runLabel),
          ),
        ),
      ),
      locale: locale,
    ),
  );
  await tester.tap(find.text(_runLabel));
  await tester.pumpAndSettle();
}

// RQ-MED-007 / RQ-MED-006 / RQ-LNG-001
void main() {
  // RQ-MED-007: an undecodable photo is rejected with a localised message.
  testWidgets(
    'Given an import rejecting an undecodable photo, When guarded, Then the '
    'localised unsupported-photo message is shown without the exception name',
    (tester) async {
      await _runGuarded(
        tester,
        () async => throw const UnsupportedPhotoException(),
      );

      expect(find.text(_unsupportedEn), findsOneWidget);
      expect(find.textContaining(_exceptionName), findsNothing);
    },
  );

  // RQ-LNG-001: French locale.
  testWidgets(
    'Given the French locale, When a photo import is rejected, Then the French '
    'message is shown',
    (tester) async {
      await _runGuarded(
        tester,
        () async => throw const UnsupportedPhotoException(),
        locale: _french,
      );

      expect(find.text(_unsupportedFr), findsOneWidget);
    },
  );

  // RQ-MED-006: other failures keep the generic message.
  testWidgets(
    'Given another import failure, When guarded, Then the generic failure '
    'message is shown',
    (tester) async {
      await _runGuarded(tester, () async => throw StateError('disk full'));

      expect(find.textContaining(_failurePrefix), findsOneWidget);
    },
  );

  // RQ-INV-002 / DEC-INV-003 (TASK-NFR-015): an import discarded because the
  // next inventory draft started is not an error for the user.
  testWidgets(
    'Given an import discarded by the start of the next draft, When guarded, '
    'Then no message is shown',
    (tester) async {
      await _runGuarded(
        tester,
        () async => throw const MediaImportDiscardedException(),
      );

      expect(find.byType(SnackBar), findsNothing);
    },
  );
}
