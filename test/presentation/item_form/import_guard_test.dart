// RQ-MED-007 / RQ-MED-006 / DEC-MED-007
// Widget test: a rejected photo import is reported in the item form.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/services/media_store.dart';
import 'package:flutins/presentation/item_form/widgets/import_guard.dart';

import '../../helpers/pump_app.dart';

const String _runLabel = 'run';
const String _failurePrefix = 'Could not add the file';

// RQ-MED-007 / RQ-MED-006
void main() {
  // RQ-MED-007: an undecodable photo is rejected with a visible message.
  testWidgets(
    'Given an import rejecting an undecodable photo, When guarded, Then the failure message is shown',
    (tester) async {
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => guardImport(
                  context,
                  () async => throw const UnsupportedPhotoException(),
                ),
                child: const Text(_runLabel),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text(_runLabel));
      await tester.pumpAndSettle();

      expect(find.textContaining(_failurePrefix), findsOneWidget);
    },
  );
}
