// RQ-OBJ-021 / DEC-OBJ-011 / RQ-DSN-001
// Widget tests of the incomplete item indicator.
// Generated with Claude Code

import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/presentation/common/incomplete_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

const String _label = 'Incomplete';
const String _bothTooltip =
    'Add a category and a main photo to complete this item';
const String _categoryTooltip = 'Add a category to complete this item';
const String _photoTooltip = 'Add a main photo to complete this item';

// RQ-OBJ-021 / DEC-OBJ-011
void main() {
  Future<void> pump(
    WidgetTester tester,
    Item item, {
    bool compact = false,
    Locale locale = testLocale,
  }) => tester.pumpWidget(
    localizedApp(
      Scaffold(
        body: Center(
          child: IncompleteBadge(item: item, compact: compact),
        ),
      ),
      locale: locale,
    ),
  );

  final mainPhoto = makeAttachment(id: 'main', isMainPhoto: true);

  group('IncompleteBadge -- RQ-OBJ-021 / DEC-OBJ-011', () {
    testWidgets('Given a complete item, When shown, Then nothing is '
        'rendered', (tester) async {
      await pump(tester, makeItem(mediaAttachments: [mainPhoto]));

      expect(find.text(_label), findsNothing);
      expect(find.byType(Tooltip), findsNothing);
    });

    testWidgets('Given an item without category nor photo, When shown, '
        'Then the label and the tooltip naming both fields are shown', (
      tester,
    ) async {
      await pump(tester, makeItem(category: ''));

      expect(find.text(_label), findsOneWidget);
      expect(find.byTooltip(_bothTooltip), findsOneWidget);
    });

    testWidgets('Given an item without category, When shown, Then the '
        'tooltip asks for a category', (tester) async {
      await pump(tester, makeItem(category: '', mediaAttachments: [mainPhoto]));

      expect(find.byTooltip(_categoryTooltip), findsOneWidget);
    });

    testWidgets('Given an item without main photo, When shown compact, '
        'Then only the icon is shown with the photo tooltip', (tester) async {
      await pump(tester, makeItem(), compact: true);

      expect(find.text(_label), findsNothing);
      expect(find.byIcon(IncompleteBadge.icon), findsOneWidget);
      expect(find.byTooltip(_photoTooltip), findsOneWidget);
    });

    testWidgets('Given the French locale, When shown, Then the label is '
        'localised', (tester) async {
      await pump(tester, makeItem(), locale: const Locale('fr'));

      expect(find.text('Incomplet'), findsOneWidget);
    });
  });
}
