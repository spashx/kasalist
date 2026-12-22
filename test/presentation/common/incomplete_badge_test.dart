// RQ-OBJ-021 / RQ-OBJ-023 / RQ-OBJ-024 / DEC-OBJ-011 / DEC-OBJ-016 / RQ-DSN-001
// Widget tests of the incomplete item indicator and its missing-information
// panel.
// Generated with Claude Code

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/validation/item_completeness.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/common/incomplete_badge.dart';
import 'package:flutins/presentation/common/missing_info_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

const String _label = 'Incomplete';
const String _editPrefix = 'edit:';
const String _complete = 'Complete';
const Money _price = Money(1000);

// RQ-OBJ-021 / RQ-OBJ-023 / RQ-OBJ-024 / DEC-OBJ-011 / DEC-OBJ-016
void main() {
  Future<void> pump(
    WidgetTester tester,
    Item item, {
    bool compact = false,
    Locale locale = testLocale,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => Scaffold(
            body: Center(
              child: IncompleteBadge(item: item, compact: compact),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.itemEdit,
          builder: (_, state) => Text('$_editPrefix${state.uri}'),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  final mainPhoto = makeAttachment(id: 'main', isMainPhoto: true);
  // RQ-OBJ-023: proof document of a complete item.
  final invoice = makeAttachment(
    id: 'invoice',
    type: MediaType.document,
    documentType: DocumentType.invoice,
  );

  group('IncompleteBadge -- RQ-OBJ-021 / RQ-OBJ-023 / DEC-OBJ-016', () {
    testWidgets('Given a complete item, When shown, Then nothing is '
        'rendered', (tester) async {
      await pump(
        tester,
        makeItem(purchasePrice: _price, mediaAttachments: [mainPhoto, invoice]),
      );

      expect(find.text(_label), findsNothing);
      expect(find.byType(Tooltip), findsNothing);
    });

    testWidgets('Given an item with a category and a main photo only, When '
        'shown, Then the label and the count 2/4 are shown', (tester) async {
      await pump(tester, makeItem(mediaAttachments: [mainPhoto]));

      expect(find.text(_label), findsOneWidget);
      expect(find.text('2/4'), findsOneWidget);
    });

    testWidgets('Given an item without main photo, When shown compact, Then '
        'only the icon is shown', (tester) async {
      await pump(tester, makeItem(), compact: true);

      expect(find.text(_label), findsNothing);
      expect(find.byIcon(IncompleteBadge.icon), findsOneWidget);
    });

    testWidgets('Given the French locale, When shown, Then the label is '
        'localised', (tester) async {
      await pump(tester, makeItem(), locale: const Locale('fr'));

      expect(find.text('Incomplet'), findsOneWidget);
    });
  });

  group('MissingInfoSheet -- RQ-OBJ-024 / DEC-OBJ-016', () {
    // Acceptance item of RQ-OBJ-024: category and price, no photo, no proof.
    final drill = makeItem(name: 'Drill', purchasePrice: _price);

    testWidgets('Given "Drill" with a category and a price, When its '
        'indicator is tapped, Then the panel shows each criterion as met or '
        'missing and 2/4', (tester) async {
      await pump(tester, drill);

      await tester.tap(find.text(_label));
      await tester.pumpAndSettle();

      final sheet = find.byType(MissingInfoSheet);
      expect(sheet, findsOneWidget);
      Finder row(IncompleteField field, {required bool met}) => find.descendant(
        of: sheet,
        matching: find.byKey(MissingInfoSheet.rowKey(field, met: met)),
      );
      expect(row(IncompleteField.category, met: true), findsOneWidget);
      expect(row(IncompleteField.declaredValue, met: true), findsOneWidget);
      expect(row(IncompleteField.mainPhoto, met: false), findsOneWidget);
      expect(row(IncompleteField.proofDocument, met: false), findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.text('2/4')),
        findsOneWidget,
      );
    });

    testWidgets('Given the panel of "Drill", When Complete is selected, Then '
        'the edit screen opens at the photos section', (tester) async {
      await pump(tester, drill);
      await tester.tap(find.text(_label));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_complete));
      await tester.pumpAndSettle();

      expect(
        find.text(
          '$_editPrefix${AppRoutes.itemEditOf(drill.id, section: 'photos')}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Given the compact indicator, When tapped, Then the panel '
        'opens', (tester) async {
      await pump(tester, drill, compact: true);

      await tester.tap(find.byIcon(IncompleteBadge.icon));
      await tester.pumpAndSettle();

      expect(find.byType(MissingInfoSheet), findsOneWidget);
    });
  });
}
