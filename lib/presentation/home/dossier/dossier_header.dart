// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / RQ-NFR-006 / DEC-DOS-002 / DEC-DOS-004 / RQ-DSN-001
// RQ-INV-001 / DEC-INV-005: "Inventory this room" button of the room cards.
// Dashboard shown above the collection: greeting, progress ring, proof
// figures, next action, warranty alert and "By room" cards.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/formatting/app_formatters.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/dossier/dossier.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/item.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/encrypted_media_image.dart';
import '../../common/l10n_extension.dart';
import '../inventory_filters_notifier.dart';
import 'dossier_providers.dart';

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / RQ-NFR-006
abstract final class _Layout {
  static const double padding = SemanticTokens.spaceDefault;
  static const double gap = SemanticTokens.spaceMedium;
  static const double smallGap = SemanticTokens.spaceTight;
  static const double ringSize = SemanticTokens.indicatorRing;
  static const double ringStroke = SemanticTokens.strokeRing;
  static const double percentScale = 100;
  static const double roomCardWidth = SemanticTokens.layoutStripCardWidth;
  static const double roomListHeight = SemanticTokens.layoutStripHeight;
  static const double thumbSize = SemanticTokens.thumbnailSmall;
  static const double thumbOverlap = SemanticTokens.spaceSnug;
  static const double thumbRadius = SemanticTokens.radiusMedium;
  static const double thumbBorder = SemanticTokens.strokeEmphasis;
  static const double iconBox = SemanticTokens.iconBox;
  static const double iconRadius = SemanticTokens.radiusMedium;
  static const double iconSize = SemanticTokens.iconMedium;
}

/// Dashboard above the item collection -- RQ-DOS-002 / DEC-DOS-002.
///
/// [onOpenItem] opens an item (detail route, or the right pane on wide
/// windows) and is used by the warranty alert (RQ-DOS-004).
class DossierHeader extends ConsumerWidget {
  const DossierHeader({super.key, required this.onOpenItem});

  final ValueChanged<String> onOpenItem;

  // RQ-DOS-004 / RQ-DOS-002
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider).valueOrNull;
    final formatters = AppFormatters(
      l10n.localeName,
      settings?.currencyCode ?? SupportedCurrencies.defaultCode,
    );
    final summary = ref.watch(dossierSummaryProvider);
    final alert = ref.watch(warrantyAlertProvider);
    final rooms = ref.watch(roomSummaryListProvider);
    final firstName = settings?.ownerName?.trim().split(RegExp(r'\s+')).first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        _Layout.padding,
        _Layout.smallGap,
        _Layout.padding,
        SemanticTokens.spaceNone,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            firstName == null || firstName.isEmpty
                ? l10n.dossierGreetingAnonymous
                : l10n.dossierGreeting(firstName),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            summary.nextAction == null
                ? l10n.dossierTitleComplete
                : l10n.dossierTitleInProgress,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: _Layout.gap),
          _SummaryCard(summary: summary, formatters: formatters),
          if (alert != null) ...[
            const SizedBox(height: _Layout.gap),
            _WarrantyAlertCard(
              item: alert,
              now: ref.watch(dossierClockProvider)(),
              onTap: () => onOpenItem(alert.id),
            ),
          ],
          if (rooms.isNotEmpty) ...[
            const SizedBox(height: _Layout.padding),
            _SectionTitle(l10n.dossierByRoom),
            const SizedBox(height: _Layout.gap - _Layout.smallGap),
            SizedBox(
              height: _Layout.roomListHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: rooms.length,
                separatorBuilder: (_, _) => const SizedBox(width: _Layout.gap),
                itemBuilder: (context, i) => _RoomCard(
                  room: rooms[i],
                  formatters: formatters,
                  onTap: () => ref
                      .read(inventoryFiltersNotifierProvider.notifier)
                      .setRooms({rooms[i].room}),
                  onInventory: () =>
                      context.push(AppRoutes.roomInventoryOf(rooms[i].room)),
                ),
              ),
            ),
          ],
          const SizedBox(height: _Layout.padding),
          _SectionTitle(l10n.dossierAllItems),
          const SizedBox(height: _Layout.smallGap),
        ],
      ),
    );
  }
}

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / RQ-NFR-006
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  // RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / RQ-NFR-006
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
  );
}

/// Ring, total value, justified count and next action -- RQ-DOS-002/003.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.formatters});

  final DossierSummary summary;
  final AppFormatters formatters;

  // RQ-DOS-002
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final percent = (summary.ratio * _Layout.percentScale).round();
    final action = summary.nextAction;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(_Layout.padding),
            child: Row(
              children: [
                Semantics(
                  label: l10n.dossierRingSemantics(percent),
                  child: ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: _Layout.ringSize,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            key: const ValueKey('dossier-ring'),
                            value: summary.ratio,
                            strokeWidth: _Layout.ringStroke,
                            strokeCap: StrokeCap.round,
                            backgroundColor: theme.colorScheme.outlineVariant,
                          ),
                          Center(
                            child: Text(
                              l10n.dossierRingPercent(percent),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: _Layout.padding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatters.money(summary.totalValue),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: _Layout.smallGap),
                      Text(
                        l10n.dossierJustified(
                          summary.justifiedCount,
                          summary.itemCount,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: SemanticTokens.strokeHairline,
            color: theme.colorScheme.outlineVariant,
          ),
          if (action == null)
            ListTile(
              leading: Icon(
                Icons.verified_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.dossierAllJustified),
            )
          else
            ListTile(
              key: const ValueKey('dossier-next-action'),
              leading: Icon(
                Icons.post_add_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(_actionText(l10n, action)),
              subtitle: Text(l10n.dossierNextHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.itemEditOf(action.item.id)),
            ),
        ],
      ),
    );
  }

  // RQ-DOS-002
  static String _actionText(AppLocalizations l10n, NextDossierAction a) {
    final name = a.item.name;
    final doc = a.missing.contains(MissingProof.document);
    final value = a.missing.contains(MissingProof.value);
    if (doc && value) return l10n.dossierNextBoth(name);
    return doc ? l10n.dossierNextDocument(name) : l10n.dossierNextValue(name);
  }
}

/// Warm alert for the closest warranty end -- RQ-DOS-004.
class _WarrantyAlertCard extends StatelessWidget {
  const _WarrantyAlertCard({
    required this.item,
    required this.now,
    required this.onTap,
  });

  final Item item;
  final DateTime now;
  final VoidCallback onTap;

  // RQ-DOS-004
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // Fallback for themes without the Sérénité extension (DEC-DOS-004).
    final warm =
        theme.extension<WarmColors>() ??
        WarmColors(
          container: theme.colorScheme.tertiaryContainer,
          onContainer: theme.colorScheme.onTertiaryContainer,
        );
    final end = item.warrantyEndDate!.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final days = DateTime(
      end.year,
      end.month,
      end.day,
    ).difference(today).inDays;
    final text = days >= 0
        ? l10n.dossierWarrantyEndsIn(item.name, days)
        : l10n.dossierWarrantyEndedAgo(item.name, -days);
    return Card(
      key: const ValueKey('dossier-warranty-alert'),
      margin: EdgeInsets.zero,
      color: warm.container,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(_Layout.gap),
          child: Row(
            children: [
              Container(
                width: _Layout.iconBox,
                height: _Layout.iconBox,
                decoration: BoxDecoration(
                  color: warm.onContainer.withAlpha(
                    SemanticTokens.attentionTintAlpha,
                  ),
                  borderRadius: BorderRadius.circular(_Layout.iconRadius),
                ),
                child: Icon(
                  Icons.schedule,
                  size: _Layout.iconSize,
                  color: warm.onContainer,
                ),
              ),
              const SizedBox(width: _Layout.gap),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: warm.onContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: warm.onContainer),
            ],
          ),
        ),
      ),
    );
  }
}

/// One room card: overlapping thumbnails, name, count and value (RQ-SCR-011),
/// with an "Inventory this room" button (RQ-INV-001 / DEC-INV-005).
class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.formatters,
    required this.onTap,
    required this.onInventory,
  });

  final RoomSummary room;
  final AppFormatters formatters;
  final VoidCallback onTap;

  /// Starts the room inventory of [room] -- RQ-INV-001 / DEC-INV-005.
  final VoidCallback onInventory;

  // RQ-SCR-011
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardTheme.color ?? theme.colorScheme.surface;
    return SizedBox(
      width: _Layout.roomCardWidth,
      child: Card(
        key: ValueKey('room-card-${room.room}'),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(child: _buildContent(context, theme, cardColor)),
            // RQ-INV-001 / DEC-INV-005
            Positioned(
              top: SemanticTokens.spaceNone,
              right: SemanticTokens.spaceNone,
              child: IconButton(
                tooltip: context.l10n.roomInventoryCardAction,
                visualDensity: VisualDensity.compact,
                iconSize: _Layout.iconSize,
                icon: const Icon(Icons.playlist_add),
                onPressed: onInventory,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tappable card body (RQ-SCR-011).
  Widget _buildContent(BuildContext context, ThemeData theme, Color cardColor) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(_Layout.gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: _Layout.thumbSize,
              child: Stack(
                children: [
                  for (var i = 0; i < room.thumbnails.length; i++)
                    Positioned(
                      left: i * (_Layout.thumbSize - _Layout.thumbOverlap),
                      child: Container(
                        width: _Layout.thumbSize,
                        height: _Layout.thumbSize,
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(
                            _Layout.thumbRadius,
                          ),
                          border: Border.all(
                            color: cardColor,
                            width: _Layout.thumbBorder,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            _Layout.thumbRadius - _Layout.thumbBorder,
                          ),
                          child: MediaImage(
                            storageKey:
                                room.thumbnails[i].mainPhoto!.storageKey,
                            thumbnail: true,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              room.room,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              context.l10n.dossierRoomCard(
                room.itemCount,
                formatters.money(room.totalValue),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
