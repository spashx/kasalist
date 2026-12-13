// RQ-SCR-006 / D-68
// Pure total of the displayed items for the summary header.
// Generated with Claude Code

import '../../domain/entities/item.dart';
import '../../domain/value_objects/money.dart';

/// Sum of [Item.value] (replacement, else purchase, else zero: D-68) over
/// [items] -- RQ-SCR-006.
Money inventoryTotal(Iterable<Item> items) =>
    items.fold(Money.zero, (sum, item) => sum + item.value);
