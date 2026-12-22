// RQ-SCR-006 / DEC-NFR-018
// Pure total of the displayed items for the summary header.
// Generated with Claude Code

import '../../domain/entities/item.dart';
import '../../domain/value_objects/money.dart';

/// Sum of [Item.value] (replacement, else purchase, else zero: DEC-NFR-018) over
/// [items] -- RQ-SCR-006.
Money inventoryTotal(Iterable<Item> items) =>
    items.fold(Money.zero, (sum, item) => sum + item.value);
