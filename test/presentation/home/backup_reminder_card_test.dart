// RQ-BCK-005 / RQ-BCK-004 / DEC-BCK-005
// Widget test: a dismissed backup reminder stays hidden until the
// application restarts (session-only dismissal).
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/presentation/backup/backup_reminder_provider.dart';
import 'package:flutins/presentation/home/widgets/backup_reminder_card.dart';

import '../../helpers/pump_app.dart';

const String _title = 'No recent backup';
const String _later = 'Later';

// RQ-BCK-005: pumps the reminder card in [container] with a due reminder.
Future<void> _pumpCard(WidgetTester tester, ProviderContainer container) =>
    tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: localizedApp(const Scaffold(body: BackupReminderCard())),
      ),
    );

// RQ-BCK-005: a fresh container stands for a new application start.
ProviderContainer _newStart() => ProviderContainer(
  overrides: [backupReminderDueProvider.overrideWithValue(true)],
);

// RQ-BCK-005 / RQ-BCK-004
void main() {
  testWidgets('Given a due reminder, When the user taps Later, Then the '
      'reminder is hidden', (tester) async {
    final container = _newStart();
    addTearDown(container.dispose);
    await _pumpCard(tester, container);
    expect(find.text(_title), findsOneWidget);

    await tester.tap(find.text(_later));
    await tester.pumpAndSettle();

    expect(find.text(_title), findsNothing);
  });

  test('Given a dismissed reminder, When the application restarts, Then the '
      'reminder is offered again', () {
    final session = _newStart();
    session.read(backupReminderDismissedProvider.notifier).dismiss();
    expect(session.read(backupReminderDismissedProvider), isTrue);
    session.dispose();

    final restarted = _newStart();
    addTearDown(restarted.dispose);
    expect(restarted.read(backupReminderDismissedProvider), isFalse);
  });
}
