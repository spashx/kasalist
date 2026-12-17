// RQ-DOS-001 / RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / DEC-NFR-018 / DEC-DOS-001
// Insurance dossier rules: justified items, summary, next action, warranty
// alert and room summaries. Pure Dart, derived from existing item fields.
// Generated with Claude Code

import '../entities/item.dart';
import '../entities/media_attachment.dart';
import '../value_objects/money.dart';

/// What prevents an item from being justified -- RQ-DOS-001.
enum MissingProof { document, value }

/// Document types that prove ownership or value -- RQ-DOS-001.
const Set<DocumentType> proofDocumentTypes = {
  DocumentType.invoice,
  DocumentType.certificate,
};

/// Width of the warranty alert window on each side of today (RQ-DOS-004).
const Duration warrantyAlertWindow = Duration(days: 30);

/// Maximum number of thumbnails of a room card (RQ-SCR-011).
const int roomThumbnailCount = 3;

/// Missing elements of [item]; empty when the item is justified (RQ-DOS-001).
Set<MissingProof> missingProofOf(Item item) {
  final hasDocument = item.mediaAttachments.any(
    (a) =>
        a.type == MediaType.document &&
        proofDocumentTypes.contains(a.documentType),
  );
  final hasValue = item.purchasePrice != null || item.replacementValue != null;
  return {
    if (!hasDocument) MissingProof.document,
    if (!hasValue) MissingProof.value,
  };
}

/// True when [item] has a proof document and a declared value (RQ-DOS-001).
bool isJustified(Item item) => missingProofOf(item).isEmpty;

/// The unjustified item to complete first and what it lacks (RQ-DOS-003).
class NextDossierAction {
  const NextDossierAction(this.item, this.missing);

  final Item item;
  final Set<MissingProof> missing;
}

/// Figures of the dossier summary -- RQ-DOS-002 / RQ-DOS-003.
class DossierSummary {
  const DossierSummary({
    required this.itemCount,
    required this.justifiedCount,
    required this.totalValue,
    required this.nextAction,
  });

  /// Computes the summary of [items].
  factory DossierSummary.of(Iterable<Item> items) {
    var total = Money.zero;
    var justified = 0;
    var count = 0;
    Item? candidate;
    for (final item in items) {
      count++;
      total += item.value;
      if (isJustified(item)) {
        justified++;
        continue;
      }
      if (candidate == null || _ranksBefore(item, candidate)) {
        candidate = item;
      }
    }
    return DossierSummary(
      itemCount: count,
      justifiedCount: justified,
      totalValue: total,
      nextAction: candidate == null
          ? null
          : NextDossierAction(candidate, missingProofOf(candidate)),
    );
  }

  final int itemCount;
  final int justifiedCount;

  /// Sum of item values, DEC-NFR-018.
  final Money totalValue;

  /// Null when every item is justified.
  final NextDossierAction? nextAction;

  /// Share of justified items in [0, 1]; 0 for an empty inventory.
  /// RQ-DOS-002 / RQ-DOS-003
  double get ratio => itemCount == 0 ? 0 : justifiedCount / itemCount;

  /// Highest value first, then name (case-insensitive) -- RQ-DOS-003.
  static bool _ranksBefore(Item a, Item b) {
    final byValue = b.value.compareTo(a.value);
    if (byValue != 0) return byValue < 0;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase()) < 0;
  }
}

/// Item whose warranty end is the closest to [now] among those ending
/// within [warrantyAlertWindow] before or after it; null otherwise
/// (RQ-DOS-004).
Item? nextWarrantyAlert(Iterable<Item> items, DateTime now) {
  Item? best;
  Duration? bestDistance;
  for (final item in items) {
    final end = item.warrantyEndDate;
    if (end == null) continue;
    final distance = end.difference(now).abs();
    if (distance > warrantyAlertWindow) continue;
    if (bestDistance == null || distance < bestDistance) {
      best = item;
      bestDistance = distance;
    }
  }
  return best;
}

/// One card of the "By room" section -- RQ-SCR-011.
class RoomSummary {
  const RoomSummary({
    required this.room,
    required this.itemCount,
    required this.totalValue,
    required this.thumbnails,
  });

  /// Room name as first written in the inventory.
  final String room;
  final int itemCount;
  final Money totalValue;

  /// Up to [roomThumbnailCount] items having a main photo.
  final List<Item> thumbnails;
}

/// Room summaries grouped case-insensitively, by total value descending
/// then room name (RQ-SCR-011). Items without room are ignored.
List<RoomSummary> roomSummaries(Iterable<Item> items) {
  final names = <String, String>{};
  final grouped = <String, List<Item>>{};
  for (final item in items) {
    final room = item.room?.trim();
    if (room == null || room.isEmpty) continue;
    final key = room.toLowerCase();
    names.putIfAbsent(key, () => room);
    grouped.putIfAbsent(key, () => []).add(item);
  }
  final result = [
    for (final entry in grouped.entries)
      RoomSummary(
        room: names[entry.key]!,
        itemCount: entry.value.length,
        totalValue: entry.value.fold(Money.zero, (sum, i) => sum + i.value),
        thumbnails: entry.value
            .where((i) => i.mainPhoto != null)
            .take(roomThumbnailCount)
            .toList(),
      ),
  ];
  result.sort((a, b) {
    final byValue = b.totalValue.compareTo(a.totalValue);
    return byValue != 0
        ? byValue
        : a.room.toLowerCase().compareTo(b.room.toLowerCase());
  });
  return result;
}
