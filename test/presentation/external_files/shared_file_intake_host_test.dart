// RQ-MED-013 / RQ-SEC-005 / DEC-MED-015 / DEC-MED-016
// Widget tests of the unlock-gated reception of shared files above home.
// Generated with Claude Code

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/external_file_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/value_objects/external_file_batch.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/app_lock/app_lock_controller.dart';
import 'package:flutins/presentation/external_files/shared_file_intake_host.dart';
import 'package:flutins/presentation/home/pending_deletion_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_shared_file_source.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

/// Lock controller fake with a settable state -- RQ-SEC-005.
class _FakeLock extends AppLockController {
  _FakeLock(this.initial);

  final AppLockState initial;

  // RQ-SEC-005
  @override
  AppLockState build() => initial;

  /// Moves the lock to [next] -- RQ-SEC-005.
  void set(AppLockState next) => state = next;
}

// RQ-MED-013 / RQ-SEC-005 / DEC-MED-015 / DEC-MED-016
void main() {
  late AppDatabase db;
  late FakeSharedFileSource source;
  late _FakeLock lock;

  String describe(String route, Object? extra) {
    final batch = extra as ExternalFileBatch?;
    return '$route photos=${batch?.photoPaths} docs=${batch?.documentPaths}';
  }

  Future<void> pumpHost(
    WidgetTester tester, {
    AppLockState lockState = AppLockState.unlocked,
    List<String> initial = const [],
  }) async {
    db = createTestDatabase();
    source = FakeSharedFileSource(initial: initial);
    lock = _FakeLock(lockState);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) =>
              const SharedFileIntakeHost(child: Scaffold(body: Text('home'))),
        ),
        GoRoute(
          path: AppRoutes.itemCreate,
          builder: (_, state) => Text(describe('create', state.extra)),
        ),
        GoRoute(
          path: AppRoutes.itemEdit,
          builder: (_, state) => Text(
            describe(
              'edit ${state.pathParameters[AppRoutes.idParam]}',
              state.extra,
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedFileSourceProvider.overrideWithValue(source),
          appLockControllerProvider.overrideWith(() => lock),
        ],
        child: MaterialApp.router(
          locale: testLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  testWidgets('Given the application started by sharing an invoice PDF, When '
      'the user chooses a new item, Then the creation form opens with the PDF '
      'as a document', (tester) async {
    await pumpHost(tester, initial: ['/cache/invoice.pdf']);

    expect(find.text('Add the shared files to'), findsOneWidget);
    await tester.tap(find.text('New item'));
    await tester.pumpAndSettle();

    expect(
      find.text('create photos=[] docs=[/cache/invoice.pdf]'),
      findsOneWidget,
    );
    expect(source.released, isEmpty);
    await unmount(tester);
  });

  testWidgets('Given a shared photo while running, When the user chooses the '
      'existing item "Camera" found by search, Then its edit form opens with '
      'the photo', (tester) async {
    await pumpHost(tester);
    final repo = ProviderScope.containerOf(
      tester.element(find.text('home')),
    ).read(itemRepositoryProvider);
    await tester.runAsync(() async {
      await repo.saveItem(makeItem(id: 'cam', name: 'Camera'));
      await repo.saveItem(makeItem(id: 'lap', name: 'Laptop'));
    });

    source.share(['/cache/photo.jpg']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Existing item'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Laptop'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cam');
    await tester.pumpAndSettle();
    expect(find.text('Laptop'), findsNothing);
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();

    expect(
      find.text('edit cam photos=[/cache/photo.jpg] docs=[]'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  // RQ-MED-013 / RQ-OBJ-022 / DEC-OBJ-013: an item whose deletion is
  // pending (undo delay) is hidden everywhere, the item picker included.
  testWidgets('Given "Laptop" deleted and still undoable, When a shared photo '
      'is sent to an existing item, Then "Laptop" is not offered', (
    tester,
  ) async {
    await pumpHost(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.text('home')),
    );
    final repo = container.read(itemRepositoryProvider);
    await tester.runAsync(() async {
      await repo.saveItem(makeItem(id: 'cam', name: 'Camera'));
      await repo.saveItem(makeItem(id: 'lap', name: 'Laptop'));
    });
    container.read(pendingDeletionNotifierProvider.notifier).schedule(['lap']);

    source.share(['/cache/photo.jpg']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Existing item'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Laptop'), findsNothing);
    await unmount(tester);
  });

  testWidgets('Given the application locked (RQ-SEC-005), When a file is '
      'shared, Then no choice is shown until the application is unlocked', (
    tester,
  ) async {
    await pumpHost(tester, lockState: AppLockState.locked);

    source.share(['/cache/photo.jpg']);
    await tester.pumpAndSettle();
    expect(find.text('Add the shared files to'), findsNothing);

    lock.set(AppLockState.unlocked);
    await tester.pumpAndSettle();
    expect(find.text('Add the shared files to'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Given a shared photo, When the choice sheet is dismissed, Then '
      'the files are released and no form opens', (tester) async {
    await pumpHost(tester, initial: ['/cache/photo.jpg']);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(source.released, ['/cache/photo.jpg']);
    await unmount(tester);
  });

  testWidgets('Given only an unsupported shared file, When received, Then a '
      'localised message is shown, no choice is offered and the file is '
      'released', (tester) async {
    await pumpHost(tester);

    source.share(['/cache/clip.mp4']);
    await tester.pumpAndSettle();

    expect(find.text('1 unsupported file ignored'), findsOneWidget);
    expect(find.text('Add the shared files to'), findsNothing);
    expect(source.released, ['/cache/clip.mp4']);
    await unmount(tester);
  });
}
