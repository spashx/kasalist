// RQ-DET-008 / RQ-OBJ-024 / DEC-DET-010
// Tests of the section-targeted edit entry: route location and initial scroll.
// Generated with Claude Code

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/presentation/item_form/item_form_screen.dart';
import 'package:flutins/presentation/item_form/item_form_section.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutins/presentation/item_form/widgets/notes_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_picker_service.dart';
import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

const String _open = 'open';
const String _itemId = 'drill';

// RQ-DET-008 / RQ-OBJ-024 / DEC-DET-010
void main() {
  late AppDatabase db;

  Future<void> pumpEdit(WidgetTester tester, ItemFormSection? section) async {
    await ItemRepositoryImpl(db).saveItem(makeItem(id: _itemId, name: 'Drill'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          mediaPickerServiceProvider.overrideWithValue(
            FakeMediaPickerService(),
          ),
          appSettingsProvider.overrideWith(
            (ref) => Stream.value(AppSettings.defaults),
          ),
        ],
        child: localizedApp(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ItemFormScreen(
                      itemId: _itemId,
                      initialSection: section,
                    ),
                  ),
                ),
                child: const Text(_open),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text(_open));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('AppRoutes.itemEditOf -- DEC-DET-010', () {
    test('Given no section, When the location is built, Then it is the '
        'plain edit path', () {
      expect(AppRoutes.itemEditOf(_itemId), '/item/$_itemId/edit');
    });

    test('Given the purchase section, When the location is built, Then it '
        'carries the section query parameter', () {
      expect(
        AppRoutes.itemEditOf(_itemId, section: ItemFormSection.purchase.name),
        '/item/$_itemId/edit?${AppRoutes.sectionParam}=purchase',
      );
    });

    test('Given a section name, When parsed, Then the section is found; an '
        'unknown name gives null', () {
      expect(ItemFormSection.fromName('notes'), ItemFormSection.notes);
      expect(ItemFormSection.fromName('nope'), isNull);
      expect(ItemFormSection.fromName(null), isNull);
    });
  });

  group('ItemFormScreen initialSection -- RQ-DET-008 / DEC-DET-010', () {
    testWidgets('Given the edit form opened without section, When shown, '
        'Then the notes section is out of view', (tester) async {
      await pumpEdit(tester, null);

      expect(find.byType(NotesSection).hitTestable(), findsNothing);
      await unmount(tester);
    });

    testWidgets('Given the edit form opened at the notes section, When '
        'shown, Then the notes section is visible', (tester) async {
      await pumpEdit(tester, ItemFormSection.notes);

      expect(find.byType(NotesSection).hitTestable(), findsOneWidget);
      await unmount(tester);
    });
  });
}
