// RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020 / DEC-SCR-004 / DEC-SCR-009 / DEC-DET-002 / RQ-DSN-001
// RQ-OBJ-021 / DEC-OBJ-011 / RQ-OBJ-022 / DEC-OBJ-012 / RQ-DET-007 / DEC-DET-006 / DEC-DET-007
// RQ-DET-008 / DEC-DET-009 / DEC-DET-010
// Reusable read-only body of the item detail view (screen and master-detail).
// Generated with Claude Code

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/formatting/app_formatters.dart';
import '../../core/router/app_routes.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/media_attachment.dart';
import '../common/encrypted_media_image.dart';
import '../common/enum_labels.dart';
import '../common/incomplete_badge.dart';
import '../common/l10n_extension.dart';
import '../common/warranty_badge.dart';
import '../home/tag_list_provider.dart';
import '../item_form/item_form_section.dart';
import 'adjacent_item_navigation.dart';
import 'item_detail_actions.dart';
import 'item_detail_provider.dart';
import 'item_photos.dart';

// RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
abstract final class _Layout {
  static const double padding = SemanticTokens.spaceDefault;
  static const double gap = SemanticTokens.spaceMedium;
  static const double smallGap = SemanticTokens.spaceSmall;
  static const double mainPhotoAspect = 4 / 3;

  /// Photo height cap: 40 % of the window height, at most 360 (RQ-DET-005 /
  /// DEC-DET-002).
  static const double maxPhotoHeightFraction = 0.4;
  static const double maxPhotoHeight = SemanticTokens.mediaPreviewMaxHeight;

  /// Readable content width on large windows (UI review of v2 captures).
  static const double maxContentWidth = SemanticTokens.layoutContentMaxWidth;
  static const double thumbSize = SemanticTokens.thumbnailLarge;
  static const double labelWidth = SemanticTokens.layoutLabelWidth;
  static const double photoRadius = SemanticTokens.radiusMedium;
  static const double rowPadding = SemanticTokens.spaceHairline;
}

/// Read-only detail of the item [itemId] -- RQ-DET-001.
///
/// Empty fields and sections are omitted. When [showActions] is true a row of
/// Edit / Duplicate / Export / Delete buttons heads the pane (used by the
/// master-detail layout); [onDeleted] runs after the item was deleted
/// (RQ-OBJ-016). When [onNavigate] is given, a horizontal fling moves to the
/// previous or next displayed item and, with [showActions], previous / next
/// buttons head the pane (RQ-DET-007 / DEC-DET-006 / DEC-DET-007).
class ItemDetailPane extends ConsumerWidget {
  const ItemDetailPane({
    super.key,
    required this.itemId,
    this.onDeleted,
    this.showActions = false,
    this.onNavigate,
  });

  final String itemId;
  final VoidCallback? onDeleted;
  final bool showActions;

  /// Moves the host to an adjacent item (DEC-DET-005); null disables
  /// adjacent navigation.
  final ValueChanged<String>? onNavigate;

  // RQ-OBJ-016 / RQ-DET-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(itemDetailProvider(itemId));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text(l10n.itemFormLoadError(error.toString()))),
      data: (item) {
        if (item == null) return Center(child: Text(l10n.detailNotFound));
        final body = _ItemBody(
          item: item,
          showActions: showActions,
          onDeleted: onDeleted,
          onNavigate: onNavigate,
        );
        final navigate = onNavigate;
        if (navigate == null) return body;
        // RQ-DET-007 / DEC-DET-007: swipe to the previous / next item.
        return AdjacentItemSwipe(
          itemId: item.id,
          onNavigate: navigate,
          child: body,
        );
      },
    );
  }
}

// RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
class _ItemBody extends ConsumerWidget {
  const _ItemBody({
    required this.item,
    required this.showActions,
    required this.onDeleted,
    required this.onNavigate,
  });

  final Item item;
  final bool showActions;
  final VoidCallback? onDeleted;
  final ValueChanged<String>? onNavigate;

  // RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020 / RQ-OBJ-021
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(appSettingsProvider).value?.currencyCode;
    final fmt = AppFormatters(
      l10n.localeName,
      currency ?? SupportedCurrencies.defaultCode,
    );
    final tagNames = _tagNames(ref);
    final photos = orderedPhotosOf(item);
    final documents = documentsOf(item);

    final identification = <_Field>[
      _Field(l10n.fieldCategory, item.category),
      _Field(l10n.fieldBrand, item.brand),
      _Field(l10n.fieldModel, item.model),
      _Field(l10n.fieldSerialNumber, item.serialNumber),
    ];
    final purchase = <_Field>[
      _Field(l10n.fieldAcquisitionDate, fmt.date(item.acquisitionDate)),
      _Field(l10n.fieldPurchasePlace, item.purchasePlace),
      _Field(
        l10n.fieldPurchasePrice,
        item.purchasePrice == null ? null : fmt.money(item.purchasePrice!),
      ),
      _Field(
        l10n.fieldReplacementValue,
        item.replacementValue == null
            ? null
            : fmt.money(item.replacementValue!),
      ),
      _Field(l10n.fieldCondition, item.condition?.label(l10n)),
      _Field(
        l10n.fieldWarrantyEnd,
        item.warrantyEndDate == null ? null : fmt.date(item.warrantyEndDate!),
        trailing: WarrantyBadge(endDate: item.warrantyEndDate),
      ),
    ];
    final location = <_Field>[_Field(l10n.fieldRoom, item.room)];
    final custom = item.customProperties.entries
        .map((e) => _Field(e.key, e.value))
        .toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _Layout.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.all(_Layout.padding),
          children: [
            if (showActions)
              // RQ-DET-007 / DEC-DET-006: previous / next on the left.
              Row(
                children: [
                  if (onNavigate != null)
                    AdjacentItemButtons(
                      itemId: item.id,
                      onNavigate: onNavigate!,
                    ),
                  const Spacer(),
                  ItemDetailActions(item: item, onDeleted: onDeleted),
                ],
              ),
            // RQ-OBJ-021 / DEC-OBJ-011: shown until category and main photo
            // are set; renders nothing for a complete item.
            Align(
              alignment: Alignment.centerLeft,
              child: IncompleteBadge(item: item),
            ),
            // RQ-DET-008 / DEC-DET-009: each section opens the edit screen
            // at that section on double tap.
            if (photos.isNotEmpty)
              _EditOnDoubleTap(
                itemId: item.id,
                section: ItemFormSection.photos,
                child: _PhotoHeader(itemId: item.id, photos: photos),
              ),
            _EditOnDoubleTap(
              itemId: item.id,
              section: ItemFormSection.identification,
              child: _FieldsCard(
                title: l10n.itemFormSectionIdentification,
                fields: identification,
              ),
            ),
            _EditOnDoubleTap(
              itemId: item.id,
              section: ItemFormSection.purchase,
              child: _FieldsCard(
                title: l10n.itemFormSectionPurchase,
                fields: purchase,
              ),
            ),
            _EditOnDoubleTap(
              itemId: item.id,
              section: ItemFormSection.location,
              child: _FieldsCard(
                title: l10n.itemFormSectionLocation,
                fields: location,
                extra: tagNames.isEmpty
                    ? null
                    : Wrap(
                        spacing: _Layout.smallGap,
                        runSpacing: _Layout.smallGap,
                        children: [
                          for (final name in tagNames) Chip(label: Text(name)),
                        ],
                      ),
              ),
            ),
            if (documents.isNotEmpty)
              _EditOnDoubleTap(
                itemId: item.id,
                section: ItemFormSection.documents,
                child: _SectionCard(
                  title: l10n.itemFormSectionDocuments,
                  child: Column(
                    children: [
                      for (final doc in documents)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.description_outlined),
                          title: Text(doc.fileName),
                          subtitle: Text(
                            (doc.documentType ?? DocumentType.defaultType)
                                .label(l10n),
                          ),
                          onTap: () => openDocument(context, ref, doc),
                        ),
                    ],
                  ),
                ),
              ),
            _EditOnDoubleTap(
              itemId: item.id,
              section: ItemFormSection.custom,
              child: _FieldsCard(
                title: l10n.itemFormSectionCustom,
                fields: custom,
              ),
            ),
            if (item.notes != null && item.notes!.trim().isNotEmpty)
              _EditOnDoubleTap(
                itemId: item.id,
                section: ItemFormSection.notes,
                child: _SectionCard(
                  title: l10n.itemFormSectionNotes,
                  child: Text(item.notes!),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
  List<String> _tagNames(WidgetRef ref) {
    final tags = ref.watch(tagListProvider).value ?? const [];
    final byId = {for (final t in tags) t.id: t.name};
    return [
      for (final id in item.tagIds)
        if (byId[id] != null) byId[id]!,
    ];
  }
}

/// Opens the edit screen of [itemId] at [section] when [child] is
/// double-tapped -- RQ-DET-008 / DEC-DET-009 / DEC-DET-010.
///
/// The gesture arena holds the single taps of [child] (photo viewer,
/// document opening) until the double tap is rejected (DEC-DET-009).
class _EditOnDoubleTap extends StatelessWidget {
  const _EditOnDoubleTap({
    required this.itemId,
    required this.section,
    required this.child,
  });

  final String itemId;
  final ItemFormSection section;
  final Widget child;

  // RQ-DET-008 / DEC-DET-009 / DEC-DET-010
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: () =>
          context.push(AppRoutes.itemEditOf(itemId, section: section.name)),
      child: child,
    );
  }
}

// RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({required this.itemId, required this.photos});

  final String itemId;
  final List<MediaAttachment> photos;

  // RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
  @override
  Widget build(BuildContext context) {
    void openViewer(int index) =>
        context.push(AppRoutes.itemPhotosOf(itemId, index));
    final additional = photos.skip(1).toList();
    final maxPhotoHeight = math.min(
      MediaQuery.sizeOf(context).height * _Layout.maxPhotoHeightFraction,
      _Layout.maxPhotoHeight,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: _Layout.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxPhotoHeight),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_Layout.photoRadius),
                child: AspectRatio(
                  aspectRatio: _Layout.mainPhotoAspect,
                  child: InkWell(
                    onTap: () => openViewer(0),
                    child: MediaImage(storageKey: photos.first.storageKey),
                  ),
                ),
              ),
            ),
          ),
          if (additional.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: _Layout.smallGap),
              child: SizedBox(
                height: _Layout.thumbSize,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: additional.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: _Layout.smallGap),
                  itemBuilder: (context, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(_Layout.smallGap),
                    child: InkWell(
                      onTap: () => openViewer(i + 1),
                      child: MediaImage(
                        storageKey: additional[i].storageKey,
                        thumbnail: true,
                        width: _Layout.thumbSize,
                        height: _Layout.thumbSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
class _Field {
  const _Field(this.label, this.value, {this.trailing});

  final String label;
  final String? value;
  final Widget? trailing;

  // RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
  bool get isEmpty => value == null || value!.trim().isEmpty;
}

// RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  // RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: _Layout.gap),
      child: Padding(
        padding: const EdgeInsets.all(_Layout.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: _Layout.smallGap),
            child,
          ],
        ),
      ),
    );
  }
}

/// Card listing the non-empty [fields]; hidden when there is nothing to show.
/// RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
class _FieldsCard extends StatelessWidget {
  const _FieldsCard({required this.title, required this.fields, this.extra});

  final String title;
  final List<_Field> fields;
  final Widget? extra;

  // RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-DET-003 / RQ-DET-005 / RQ-OBJ-020
  @override
  Widget build(BuildContext context) {
    final shown = fields.where((f) => !f.isEmpty).toList();
    if (shown.isEmpty && extra == null) return const SizedBox.shrink();
    final labelStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return _SectionCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final f in shown)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: _Layout.rowPadding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _Layout.labelWidth,
                    child: Text(f.label, style: labelStyle),
                  ),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: _Layout.smallGap,
                      children: [Text(f.value!), ?f.trailing],
                    ),
                  ),
                ],
              ),
            ),
          if (extra != null) ...[
            const SizedBox(height: _Layout.smallGap),
            extra!,
          ],
        ],
      ),
    );
  }
}
