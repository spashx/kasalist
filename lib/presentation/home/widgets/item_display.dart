// RQ-SCR-001 / RQ-SCR-008 / RQ-OBJ-020 / RQ-OBJ-021
// Text helpers shared by the list tile and the grid card.
// Generated with Claude Code

import '../../../core/formatting/app_formatters.dart';
import '../../../domain/entities/item.dart';

// RQ-SCR-001 / RQ-SCR-008 / RQ-OBJ-020
abstract final class _Text {
  static const String subtitleSeparator = ' · ';
}

/// "category · room", each part omitted when empty -- RQ-SCR-001 /
/// RQ-OBJ-021 (an incomplete item may have no category).
String itemSubtitle(Item item) => [
  item.category.trim(),
  item.room?.trim() ?? '',
].where((part) => part.isNotEmpty).join(_Text.subtitleSeparator);

/// Formatted value of [item], or null when it has none (DEC-NFR-018) -- RQ-SCR-001.
String? itemValueText(Item item, AppFormatters formatters) =>
    item.value.minorUnits == 0 ? null : formatters.money(item.value);
