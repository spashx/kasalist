// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014 / DEC-EXP-015 / DEC-EXP-016 / DEC-EXP-018 / DEC-EXP-019 / DEC-EXP-020
// Page builders of the PDF report: cover, table of contents, summary, item
// sheets, room valuation and invoice annexes, with running header and footer.
// Generated with Claude Code

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/formatting/app_formatters.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/media_attachment.dart';
import '../../../domain/services/pdf_report_request.dart';
import '../../../domain/value_objects/money.dart';
import 'report_annexes.dart';
import 'report_style.dart';
import 'room_valuation.dart';

/// Visual metrics of the report, all aliasing design tokens
/// -- RQ-EXP-010 / DEC-EXP-018.
abstract final class _Metrics {
  _Metrics._();

  static const double pageMargin = SemanticTokens.reportPageMargin;
  static const double hairline = SemanticTokens.strokeHairline;
  static const double emphasis = SemanticTokens.strokeEmphasis;
  static const double corner = SemanticTokens.radiusSmall;
  static const double gapHairline = SemanticTokens.spaceHairline;
  static const double gapTight = SemanticTokens.spaceTight;
  static const double gapSmall = SemanticTokens.spaceSmall;
  static const double gapMedium = SemanticTokens.spaceMedium;
  static const double gapDefault = SemanticTokens.spaceDefault;
  static const double gapLoose = SemanticTokens.spaceLoose;
  static const double photoFrameWidth = SemanticTokens.reportPhotoFrameWidth;
  static const double photoFrameHeight = SemanticTokens.reportPhotoFrameHeight;
  static const double photoTileHeight = SemanticTokens.reportPhotoTileHeight;
  static const double badgeSize = SemanticTokens.iconBox;

  /// Width available between the page margins of an A4 page.
  static final double contentWidth =
      PdfPageFormat.a4.width - pageMargin - pageMargin;

  /// Largest width of a table of contents title, the rest holding the dotted
  /// leader and the page number.
  static final double tocTitleMaxWidth =
      contentWidth * _Columns.tocTitleFraction;

  /// Top padding of the cover band, which fills about the top half of the
  /// cover.
  static const double coverBandTop = pageMargin * _Columns.coverBandFactor;
}

/// Table column proportions (ratios, not visual sizes) -- RQ-EXP-007 /
/// RQ-EXP-013.
abstract final class _Columns {
  /// Separator of inline values (category and room, annex caption).
  static const String separator = '  \u00B7  ';

  _Columns._();

  static const double wideFactor = 3;

  /// Summary table column shares, sized from the measured widths of the
  /// short labels, dates and amounts at the table font size, so that headers
  /// and usual item names hold on one line -- RQ-EXP-007 / RQ-EXP-010
  /// (TASK-EXP-012).
  static const double summaryNameFactor = 139;
  static const double summaryCategoryFactor = 70;
  static const double summaryRoomFactor = 65;
  static const double summaryDateFactor = 76;
  static const double summaryPurchaseFactor = 82;
  static const double summaryReplacementFactor = 83;
  static const double normalFactor = 2;
  static const int photoColumns = 3;
  static const int propertyColumns = 2;

  /// Share of the content width given to a table of contents title.
  static const double tocTitleFraction = 0.8;

  /// Cover band top padding, in page margins.
  static const double coverBandFactor = 3;
}

/// Names of the PDF destinations of the report sections; they also key the
/// first page of each section (DEC-EXP-016) -- RQ-EXP-010 / RQ-EXP-012.
abstract final class ReportAnchors {
  ReportAnchors._();

  static const String contents = 'contents';
  static const String summary = 'summary';
  static const String items = 'items';
  static const String rooms = 'rooms';
  static const String annexes = 'annexes';
  static const String _itemPrefix = 'item-';
  static const String _annexPrefix = 'annex-';

  /// Destination of the item sheet at [index] (from 0) -- RQ-EXP-010.
  static String item(int index) => '$_itemPrefix$index';

  /// Destination of annex [number] (from 1) -- RQ-EXP-012.
  static String annex(int number) => '$_annexPrefix$number';
}

/// Values shared by the page builders of one layout pass
/// -- RQ-EXP-007 / RQ-EXP-010 / DEC-EXP-016.
class ReportContext {
  ReportContext({
    required this.request,
    required this.fmt,
    required DateTime now,
    required this.photos,
    required this.annexes,
    required this.style,
    required this.pages,
  }) : generated = fmt.date(now);

  final PdfReportRequest request;
  final AppFormatters fmt;
  final Map<String, pw.MemoryImage> photos;
  final List<ReportAnnex> annexes;
  final ReportStyle style;

  /// First page of each section by anchor, from the previous pass
  /// (DEC-EXP-016); 0 in the first pass.
  final Map<String, int> pages;

  /// Formatted generation date.
  final String generated;

  // RQ-EXP-007
  ReportTexts get texts => request.texts;

  /// First page of the section [anchor] -- RQ-EXP-012 / DEC-EXP-016.
  int pageOf(String anchor) => pages[anchor] ?? 0;
}

/// One line of the table of contents -- RQ-EXP-010 / RQ-EXP-012.
class _TocEntry {
  const _TocEntry(this.title, this.anchor, {this.nested = false});

  final String title;
  final String anchor;
  final bool nested;
}

/// Builds the pages of the report -- RQ-EXP-007 / RQ-EXP-010 / DEC-EXP-015.
class ReportPages {
  ReportPages(this._c);

  final ReportContext _c;

  ReportStyle get _s => _c.style;
  ReportTexts get _t => _c.texts;

  // -----------------------------------------------------------------------
  // Frame
  // -----------------------------------------------------------------------

  /// Section page with running header and footer -- RQ-EXP-010 / DEC-EXP-015.
  pw.MultiPage _section(List<pw.Widget> Function() build) => pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(_Metrics.pageMargin),
    header: (_) => _header(),
    footer: _footer,
    build: (_) => build(),
  );

  /// Report title and owner name -- RQ-EXP-010.
  pw.Widget _header() {
    final owner = _c.request.settings.ownerName?.trim() ?? '';
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: _Metrics.gapLoose),
      padding: const pw.EdgeInsets.only(bottom: _Metrics.gapSmall),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: ReportColors.accent)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            _t.title,
            style: _s.captionBold.copyWith(color: ReportColors.accent),
          ),
          if (owner.isNotEmpty)
            pw.Text(
              owner,
              style: _s.caption.copyWith(color: ReportColors.textMuted),
            ),
        ],
      ),
    );
  }

  /// Generation date and "Page n / N" -- RQ-EXP-010.
  pw.Widget _footer(pw.Context context) => pw.Container(
    margin: const pw.EdgeInsets.only(top: _Metrics.gapDefault),
    padding: const pw.EdgeInsets.only(top: _Metrics.gapSmall),
    decoration: pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: ReportColors.border)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          _t.generatedOn(_c.generated),
          style: _s.caption.copyWith(color: ReportColors.textMuted),
        ),
        pw.Text(
          _t.page(context.pageNumber, context.pagesCount),
          style: _s.captionBold,
        ),
      ],
    ),
  );

  /// Section title with its bookmark and destination -- RQ-EXP-010.
  pw.Widget _sectionTitle(String title, String anchor, {int level = 0}) =>
      pw.Outline(
        name: anchor,
        title: title,
        level: level,
        child: pw.Container(
          width: double.infinity,
          margin: const pw.EdgeInsets.only(bottom: _Metrics.gapDefault),
          padding: const pw.EdgeInsets.only(bottom: _Metrics.gapSmall),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(
                color: ReportColors.accent,
                width: _Metrics.emphasis,
              ),
            ),
          ),
          child: pw.Text(title, style: _s.heading),
        ),
      );

  /// Bookmark of a group of sections, placed on its first page
  /// -- RQ-EXP-010.
  pw.Widget _groupBookmark(String title, String anchor) =>
      pw.Outline(name: anchor, title: title, child: pw.SizedBox());

  /// Sub-section title kept on the page of [first] -- RQ-EXP-007.
  pw.Widget _keepWithTitle(String title, pw.Widget first) => pw.Inseparable(
    child: pw.Padding(
      padding: const pw.EdgeInsets.only(top: _Metrics.gapDefault),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: _Metrics.gapSmall),
            child: pw.Text(
              title,
              style: _s.subtitle.copyWith(color: ReportColors.accent),
            ),
          ),
          first,
        ],
      ),
    ),
  );

  /// Note in muted caption -- RQ-EXP-013.
  pw.Widget _note(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: _Metrics.gapMedium),
    child: pw.Text(
      text,
      style: _s.caption.copyWith(color: ReportColors.textMuted),
    ),
  );

  // -----------------------------------------------------------------------
  // Cover
  // -----------------------------------------------------------------------

  /// Full-bleed cover without header or footer -- RQ-EXP-007 / RQ-EXP-010.
  pw.Page cover() {
    final s = _c.request.settings;
    String? clean(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    final holder = [
      (_t.owner, clean(s.ownerName)),
      (_t.address, clean(s.ownerAddress)),
    ].where((e) => e.$2 != null).toList();
    final contract = [
      (_t.insurer, clean(s.insurerName)),
      (_t.policyNumber, clean(s.policyNumber)),
    ].where((e) => e.$2 != null).toList();
    final total = _c.request.items.fold<Money>(
      Money.zero,
      (a, i) => a + i.value,
    );
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _coverBand(),
          pw.Padding(
            padding: const pw.EdgeInsets.all(_Metrics.pageMargin),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                if (holder.isNotEmpty || contract.isNotEmpty)
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(child: _coverCard(_t.policyholder, holder)),
                      pw.SizedBox(width: _Metrics.gapDefault),
                      pw.Expanded(child: _coverCard(_t.contract, contract)),
                    ],
                  ),
                pw.SizedBox(height: _Metrics.gapLoose),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: _figure(
                        _t.itemCount,
                        '${_c.request.items.length}',
                      ),
                    ),
                    pw.SizedBox(width: _Metrics.gapDefault),
                    pw.Expanded(
                      child: _figure(
                        _t.totalValue,
                        _c.fmt.money(total),
                        accent: true,
                      ),
                    ),
                    pw.SizedBox(width: _Metrics.gapDefault),
                    pw.Expanded(
                      child: _figure(_t.annexCount, '${_c.annexes.length}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.Spacer(),
          pw.Container(
            margin: const pw.EdgeInsets.all(_Metrics.pageMargin),
            padding: const pw.EdgeInsets.only(top: _Metrics.gapSmall),
            decoration: pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: ReportColors.border)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  _t.declaredValueNote,
                  style: _s.caption.copyWith(color: ReportColors.textMuted),
                ),
                pw.Text(
                  _t.appName,
                  style: _s.captionBold.copyWith(color: ReportColors.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Identity band: application name, title, subtitle, date -- RQ-EXP-010.
  pw.Widget _coverBand() {
    final onAccent = ReportColors.onAccent;
    return pw.Container(
      color: ReportColors.accent,
      padding: const pw.EdgeInsets.fromLTRB(
        _Metrics.pageMargin,
        _Metrics.coverBandTop,
        _Metrics.pageMargin,
        _Metrics.pageMargin,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _t.appName.toUpperCase(),
            style: _s.captionBold.copyWith(color: onAccent),
          ),
          pw.SizedBox(height: _Metrics.coverBandTop),
          pw.Text(_t.title, style: _s.display.copyWith(color: onAccent)),
          pw.SizedBox(height: _Metrics.gapSmall),
          pw.Text(
            _t.coverSubtitle,
            style: _s.subtitle.copyWith(
              color: onAccent,
              fontWeight: pw.FontWeight.normal,
            ),
          ),
          pw.SizedBox(height: _Metrics.gapLoose),
          pw.Container(
            padding: const pw.EdgeInsets.only(top: _Metrics.gapSmall),
            decoration: pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: onAccent)),
            ),
            child: pw.Text(
              _t.generatedOn(_c.generated),
              style: _s.body.copyWith(color: onAccent),
            ),
          ),
        ],
      ),
    );
  }

  /// Labelled block of the cover (policyholder, contract) -- RQ-EXP-007.
  pw.Widget _coverCard(String title, List<(String, String?)> lines) {
    if (lines.isEmpty) return pw.SizedBox();
    return pw.Container(
      padding: const pw.EdgeInsets.all(_Metrics.gapDefault),
      decoration: pw.BoxDecoration(
        color: ReportColors.ground,
        borderRadius: const pw.BorderRadius.all(
          pw.Radius.circular(_Metrics.corner),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title.toUpperCase(),
            style: _s.captionBold.copyWith(color: ReportColors.accent),
          ),
          for (final (label, value) in lines) ...[
            pw.SizedBox(height: _Metrics.gapMedium),
            pw.Text(
              label,
              style: _s.caption.copyWith(color: ReportColors.textMuted),
            ),
            pw.SizedBox(height: _Metrics.gapHairline),
            pw.Text(value!, style: _s.bodyBold),
          ],
        ],
      ),
    );
  }

  /// Key figure box -- RQ-EXP-007 / RQ-EXP-010.
  pw.Widget _figure(String label, String value, {bool accent = false}) =>
      pw.Container(
        padding: const pw.EdgeInsets.all(_Metrics.gapDefault),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(
            color: accent ? ReportColors.accent : ReportColors.border,
            width: accent ? _Metrics.emphasis : _Metrics.hairline,
          ),
          borderRadius: const pw.BorderRadius.all(
            pw.Radius.circular(_Metrics.corner),
          ),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: _s.caption.copyWith(color: ReportColors.textMuted),
            ),
            pw.SizedBox(height: _Metrics.gapTight),
            pw.Text(
              value,
              style: _s.figure.copyWith(
                color: accent ? ReportColors.accent : ReportColors.text,
              ),
            ),
          ],
        ),
      );

  // -----------------------------------------------------------------------
  // Table of contents
  // -----------------------------------------------------------------------

  /// Sections, item sheets and annexes with their first page
  /// -- RQ-EXP-010 / RQ-EXP-012 / DEC-EXP-016.
  pw.MultiPage contents() {
    final items = _c.request.items;
    final entries = <_TocEntry>[
      _TocEntry(_t.summary, ReportAnchors.summary),
      if (items.isNotEmpty) ...[
        _TocEntry(_t.itemSheets, ReportAnchors.item(0)),
        for (var i = 0; i < items.length; i++)
          _TocEntry(items[i].name, ReportAnchors.item(i), nested: true),
      ],
      _TocEntry(_t.roomSummary, ReportAnchors.rooms),
      if (_c.annexes.isNotEmpty) ...[
        _TocEntry(_t.annexes, ReportAnchors.annex(1)),
        for (final a in _c.annexes)
          _TocEntry(
            _t.annexEntry(
              _t.annexCode(a.number),
              a.document.fileName,
              a.item.name,
            ),
            ReportAnchors.annex(a.number),
            nested: true,
          ),
      ],
    ];
    return _section(
      () => [
        _sectionTitle(_t.tableOfContents, ReportAnchors.contents),
        for (final e in entries) _tocLine(e),
      ],
    );
  }

  /// Linked line with a dotted leader -- RQ-EXP-010.
  pw.Widget _tocLine(_TocEntry e) {
    final style = e.nested ? _s.body : _s.bodyBold;
    return pw.Padding(
      padding: e.nested
          ? const pw.EdgeInsets.only(
              left: _Metrics.gapDefault,
              top: _Metrics.gapTight,
            )
          : const pw.EdgeInsets.only(top: _Metrics.gapMedium),
      child: pw.Link(
        destination: e.anchor,
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.ConstrainedBox(
              constraints: pw.BoxConstraints(
                maxWidth: _Metrics.tocTitleMaxWidth,
              ),
              child: pw.Text(e.title, style: style, maxLines: 1),
            ),
            pw.SizedBox(width: _Metrics.gapSmall),
            pw.Expanded(
              child: pw.Divider(
                borderStyle: pw.BorderStyle.dotted,
                color: ReportColors.textMuted,
                thickness: _Metrics.hairline,
                height: _Metrics.gapSmall,
              ),
            ),
            pw.SizedBox(width: _Metrics.gapSmall),
            pw.SizedBox(
              width: _Metrics.badgeSize,
              child: pw.Text(
                '${_c.pageOf(e.anchor)}',
                style: style,
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // Tables
  // -----------------------------------------------------------------------

  /// Table cell; amounts are right-aligned -- RQ-EXP-007 / RQ-EXP-013.
  pw.Widget _cell(
    String text,
    pw.TextStyle style, {
    bool amount = false,
    bool nested = false,
  }) => pw.Padding(
    padding: pw.EdgeInsets.fromLTRB(
      nested ? _Metrics.gapDefault : _Metrics.gapSmall,
      _Metrics.gapSmall,
      _Metrics.gapSmall,
      _Metrics.gapSmall,
    ),
    child: pw.Text(
      text,
      style: style,
      textAlign: amount ? pw.TextAlign.right : pw.TextAlign.left,
    ),
  );

  /// Repeated header row in the accent colour -- RQ-EXP-007.
  pw.TableRow _headerRow(List<String> labels, Set<int> amounts) => pw.TableRow(
    repeat: true,
    decoration: pw.BoxDecoration(color: ReportColors.accent),
    children: [
      for (var i = 0; i < labels.length; i++)
        _cell(
          labels[i],
          _s.tableBold.copyWith(color: ReportColors.onAccent),
          amount: amounts.contains(i),
        ),
    ],
  );

  /// Body row, zebra on odd [index] -- RQ-EXP-007.
  pw.TableRow _bodyRow(List<String> cells, int index, Set<int> amounts) =>
      pw.TableRow(
        decoration: pw.BoxDecoration(
          color: index.isOdd ? ReportColors.ground : null,
        ),
        children: [
          for (var i = 0; i < cells.length; i++)
            _cell(cells[i], _s.table, amount: amounts.contains(i)),
        ],
      );

  /// Emphasised total row -- RQ-EXP-007 / RQ-EXP-013.
  pw.TableRow _totalRow(
    List<String> cells,
    Set<int> amounts, {
    bool accent = false,
  }) => pw.TableRow(
    decoration: pw.BoxDecoration(
      color: accent ? ReportColors.accent : ReportColors.border,
    ),
    children: [
      for (var i = 0; i < cells.length; i++)
        _cell(
          cells[i],
          _s.tableBold.copyWith(
            color: accent ? ReportColors.onAccent : ReportColors.text,
          ),
          amount: amounts.contains(i),
        ),
    ],
  );

  // -----------------------------------------------------------------------
  // Summary
  // -----------------------------------------------------------------------

  /// Summary table with totals -- RQ-EXP-007 / RQ-EXP-010 (TASK-EXP-012).
  pw.MultiPage summary() {
    final items = _c.request.items;
    final purchase = items.fold<Money>(
      Money.zero,
      (a, i) => a + (i.purchasePrice ?? Money.zero),
    );
    final replacement = items.fold<Money>(
      Money.zero,
      (a, i) => a + (i.replacementValue ?? Money.zero),
    );
    String moneyOrEmpty(Money? m) => m == null ? '' : _c.fmt.money(m);
    const amounts = {4, 5};
    return _section(
      () => [
        _sectionTitle(_t.summary, ReportAnchors.summary),
        pw.Table(
          columnWidths: const {
            0: pw.FlexColumnWidth(_Columns.summaryNameFactor),
            1: pw.FlexColumnWidth(_Columns.summaryCategoryFactor),
            2: pw.FlexColumnWidth(_Columns.summaryRoomFactor),
            3: pw.FlexColumnWidth(_Columns.summaryDateFactor),
            4: pw.FlexColumnWidth(_Columns.summaryPurchaseFactor),
            5: pw.FlexColumnWidth(_Columns.summaryReplacementFactor),
          },
          children: [
            _headerRow([
              _t.fieldName,
              _t.fieldCategory,
              _t.columnRoom,
              _t.columnAcquired,
              _t.fieldPurchasePrice,
              _t.columnReplacement,
            ], amounts),
            for (var i = 0; i < items.length; i++)
              _bodyRow(
                [
                  items[i].name,
                  items[i].category,
                  items[i].room ?? '',
                  _c.fmt.date(items[i].acquisitionDate),
                  moneyOrEmpty(items[i].purchasePrice),
                  moneyOrEmpty(items[i].replacementValue),
                ],
                i,
                amounts,
              ),
            _totalRow([
              _t.total,
              '',
              '',
              '',
              _c.fmt.money(purchase),
              _c.fmt.money(replacement),
            ], amounts),
          ],
        ),
      ],
    );
  }

  // -----------------------------------------------------------------------
  // Item sheet
  // -----------------------------------------------------------------------

  /// Sheet of the item at [index] -- RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-012.
  pw.MultiPage item(int index) {
    final item = _c.request.items[index];
    final mainImage = item.mainPhoto == null
        ? null
        : _c.photos[item.mainPhoto!.storageKey];
    final extra = [
      for (final a in item.mediaAttachments)
        if (a.type == MediaType.photo &&
            !a.isMainPhoto &&
            _c.photos[a.storageKey] != null)
          _c.photos[a.storageKey]!,
    ];
    final docs = item.mediaAttachments
        .where((a) => a.type == MediaType.document)
        .toList();
    final properties = _properties(item);
    final custom = item.customProperties.entries
        .where((e) => e.value.trim().isNotEmpty)
        .map((e) => (e.key, e.value.trim()))
        .toList();
    final notes = item.notes?.trim() ?? '';

    return _section(
      () => [
        if (index == 0) _groupBookmark(_t.itemSheets, ReportAnchors.items),
        _itemTitle(item, index),
        _itemOverview(item, mainImage),
        ..._propertyGrid(_t.properties, properties),
        if (notes.isNotEmpty)
          _keepWithTitle(
            _t.fieldNotes,
            pw.Text(notes, style: _s.body, overflow: pw.TextOverflow.span),
          ),
        ..._propertyGrid(_t.customProperties, custom),
        ..._photoGrid(extra),
        if (docs.isNotEmpty) ..._documentList(item, docs),
      ],
    );
  }

  /// Position, name, category and room with the item bookmark
  /// -- RQ-EXP-010.
  pw.Widget _itemTitle(Item item, int index) {
    final meta = [
      item.category.trim(),
      item.room?.trim() ?? '',
    ].where((e) => e.isNotEmpty).join(_Columns.separator);
    return pw.Outline(
      name: ReportAnchors.item(index),
      title: item.name,
      level: 1,
      child: pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(bottom: _Metrics.gapDefault),
        padding: const pw.EdgeInsets.only(bottom: _Metrics.gapSmall),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(
              color: ReportColors.accent,
              width: _Metrics.emphasis,
            ),
          ),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              _t.itemPosition(index + 1, _c.request.items.length).toUpperCase(),
              style: _s.captionBold.copyWith(color: ReportColors.accent),
            ),
            pw.SizedBox(height: _Metrics.gapTight),
            pw.Text(item.name, style: _s.heading),
            if (meta.isNotEmpty) ...[
              pw.SizedBox(height: _Metrics.gapTight),
              pw.Text(
                meta,
                style: _s.body.copyWith(color: ReportColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Main photo beside the declared value and the amounts -- RQ-EXP-007.
  pw.Widget _itemOverview(Item item, pw.MemoryImage? photo) {
    final amounts = <(String, String)>[
      if (item.purchasePrice != null)
        (_t.fieldPurchasePrice, _c.fmt.money(item.purchasePrice!)),
      if (item.replacementValue != null)
        (_t.fieldReplacementValue, _c.fmt.money(item.replacementValue!)),
    ];
    final facts = pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _figure(_t.declaredValue, _c.fmt.money(item.value), accent: true),
        for (final (label, value) in amounts) _propertyCell(label, value),
      ],
    );
    if (photo == null) return facts;
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: _Metrics.photoFrameWidth,
          height: _Metrics.photoFrameHeight,
          padding: const pw.EdgeInsets.all(_Metrics.gapSmall),
          decoration: pw.BoxDecoration(
            color: ReportColors.ground,
            borderRadius: const pw.BorderRadius.all(
              pw.Radius.circular(_Metrics.corner),
            ),
          ),
          child: pw.Center(child: pw.Image(photo)),
        ),
        pw.SizedBox(width: _Metrics.gapDefault),
        pw.Expanded(child: facts),
      ],
    );
  }

  /// Non-empty properties of [item] except the amounts of the overview
  /// -- RQ-EXP-007.
  List<(String, String)> _properties(Item item) {
    final rows = <(String, String?)>[
      (_t.fieldCategory, item.category),
      (_t.fieldRoom, item.room),
      (_t.fieldAcquisitionDate, _c.fmt.date(item.acquisitionDate)),
      (_t.fieldBrand, item.brand),
      (_t.fieldModel, item.model),
      (_t.fieldSerialNumber, item.serialNumber),
      (_t.fieldPurchasePlace, item.purchasePlace),
      (
        _t.fieldCondition,
        item.condition == null ? null : _t.conditionLabels[item.condition],
      ),
      (
        _t.fieldWarrantyEnd,
        item.warrantyEndDate == null
            ? null
            : _c.fmt.date(item.warrantyEndDate!),
      ),
      (
        _t.fieldTags,
        item.tagIds.isEmpty
            ? null
            : item.tagIds.map((id) => _c.request.tagNames[id] ?? id).join(', '),
      ),
    ];
    return [
      for (final (label, value) in rows)
        if (value != null && value.trim().isNotEmpty) (label, value.trim()),
    ];
  }

  /// Label above value, ruled below -- RQ-EXP-007.
  pw.Widget _propertyCell(String label, String value) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: _Metrics.gapSmall),
    decoration: pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: ReportColors.border)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: _s.caption.copyWith(color: ReportColors.textMuted),
        ),
        pw.SizedBox(height: _Metrics.gapHairline),
        pw.Text(value, style: _s.body),
      ],
    ),
  );

  /// Two-column key/value grid; its title stays with the first row
  /// -- RQ-EXP-007.
  List<pw.Widget> _propertyGrid(String title, List<(String, String)> cells) {
    final rows = <pw.Widget>[
      for (var i = 0; i < cells.length; i += _Columns.propertyColumns)
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (var j = i; j < i + _Columns.propertyColumns; j++) ...[
              if (j > i) pw.SizedBox(width: _Metrics.gapLoose),
              pw.Expanded(
                child: j < cells.length
                    ? _propertyCell(cells[j].$1, cells[j].$2)
                    : pw.SizedBox(),
              ),
            ],
          ],
        ),
    ];
    if (rows.isEmpty) return const [];
    return [_keepWithTitle(title, rows.first), ...rows.skip(1)];
  }

  /// Additional photos, three per row -- RQ-EXP-001 / RQ-EXP-007.
  List<pw.Widget> _photoGrid(List<pw.MemoryImage> images) {
    final rows = <pw.Widget>[
      for (var i = 0; i < images.length; i += _Columns.photoColumns)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: _Metrics.gapSmall),
          child: pw.Row(
            children: [
              for (var j = i; j < i + _Columns.photoColumns; j++) ...[
                if (j > i) pw.SizedBox(width: _Metrics.gapSmall),
                pw.Expanded(
                  child: j < images.length
                      ? pw.Container(
                          height: _Metrics.photoTileHeight,
                          padding: const pw.EdgeInsets.all(_Metrics.gapTight),
                          decoration: pw.BoxDecoration(
                            color: ReportColors.ground,
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(_Metrics.corner),
                            ),
                          ),
                          child: pw.Center(child: pw.Image(images[j])),
                        )
                      : pw.SizedBox(),
                ),
              ],
            ],
          ),
        ),
    ];
    if (rows.isEmpty) return const [];
    return [_keepWithTitle(_t.photos, rows.first), ...rows.skip(1)];
  }

  /// Documents with their type; invoices cite their annex and first page
  /// -- RQ-EXP-007 / RQ-EXP-012.
  List<pw.Widget> _documentList(Item item, List<MediaAttachment> docs) {
    String line(MediaAttachment d) {
      for (final a in _c.annexes) {
        if (identical(a.item, item) && a.document.id == d.id) {
          return _t.documentAnnexReference(
            d.fileName,
            _t.annexCode(a.number),
            _c.pageOf(ReportAnchors.annex(a.number)),
          );
        }
      }
      return d.fileName;
    }

    final rows = <pw.Widget>[
      for (final d in docs)
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: _Metrics.gapSmall),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: ReportColors.border),
            ),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: pw.Text(line(d), style: _s.body)),
              if (d.documentType != null) ...[
                pw.SizedBox(width: _Metrics.gapDefault),
                pw.Text(
                  _t.documentTypeLabels[d.documentType]!,
                  style: _s.caption.copyWith(color: ReportColors.textMuted),
                ),
              ],
            ],
          ),
        ),
    ];
    return [_keepWithTitle(_t.documents, rows.first), ...rows.skip(1)];
  }

  // -----------------------------------------------------------------------
  // Room valuation
  // -----------------------------------------------------------------------

  /// Items grouped by room with subtotals and grand total -- RQ-EXP-013.
  pw.MultiPage rooms() {
    final valuation = buildRoomValuation(
      _c.request.items,
      noRoomLabel: _t.noRoom,
    );
    const amounts = {2};
    return _section(
      () => [
        _sectionTitle(_t.roomSummary, ReportAnchors.rooms),
        pw.Table(
          columnWidths: const {
            0: pw.FlexColumnWidth(_Columns.wideFactor),
            1: pw.FlexColumnWidth(_Columns.normalFactor),
            2: pw.FlexColumnWidth(_Columns.normalFactor),
          },
          children: [
            _headerRow([
              _t.fieldName,
              _t.fieldCategory,
              _t.declaredValue,
            ], amounts),
            for (final group in valuation.groups) ...[
              pw.TableRow(
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: ReportColors.accent),
                  ),
                ),
                children: [
                  _cell(
                    group.room,
                    _s.bodyBold.copyWith(color: ReportColors.accent),
                  ),
                  pw.SizedBox(),
                  pw.SizedBox(),
                ],
              ),
              for (var i = 0; i < group.items.length; i++)
                pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: i.isOdd ? ReportColors.ground : null,
                  ),
                  children: [
                    _cell(group.items[i].name, _s.table, nested: true),
                    _cell(group.items[i].category, _s.table),
                    _cell(
                      _c.fmt.money(group.items[i].value),
                      _s.table,
                      amount: true,
                    ),
                  ],
                ),
              _totalRow([
                [_t.subtotal, group.room].join(_Columns.separator),
                '',
                _c.fmt.money(group.subtotal),
              ], amounts),
            ],
            _totalRow(
              [_t.grandTotal, '', _c.fmt.money(valuation.grandTotal)],
              amounts,
              accent: true,
            ),
          ],
        ),
        _note(_t.declaredValueNote),
      ],
    );
  }

  // -----------------------------------------------------------------------
  // Annexes
  // -----------------------------------------------------------------------

  /// Annex pages: each repeats the annex heading above one invoice page,
  /// scaled into the remaining space; an unreadable invoice gets one page
  /// with the notice -- RQ-EXP-011 / RQ-EXP-014.
  List<pw.Page> annex(ReportAnnex annex) {
    final code = _t.annexCode(annex.number);
    final count = annex.pages.length;
    if (!annex.isReadable) {
      return [
        _framedPage([
          ..._annexOpening(annex, code),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(_Metrics.gapLoose),
            decoration: pw.BoxDecoration(
              color: ReportColors.ground,
              border: pw.Border.all(color: ReportColors.border),
              borderRadius: const pw.BorderRadius.all(
                pw.Radius.circular(_Metrics.corner),
              ),
            ),
            child: pw.Text(_t.annexUnreadable, style: _s.bodyBold),
          ),
        ]),
      ];
    }
    return [
      for (var i = 0; i < count; i++)
        _framedPage([
          if (i == 0)
            ..._annexOpening(annex, code)
          else
            _annexHeading(annex, code),
          if (count > 1)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: _Metrics.gapSmall),
              child: pw.Text(
                _t.annexDocumentPage(i + 1, count),
                style: _s.caption.copyWith(color: ReportColors.textMuted),
              ),
            ),
          pw.Expanded(child: _annexImage(annex.pages[i])),
        ]),
    ];
  }

  /// Bookmarks and heading of the first page of an annex -- RQ-EXP-011 /
  /// RQ-EXP-012.
  List<pw.Widget> _annexOpening(ReportAnnex annex, String code) => [
    if (annex.number == 1) _groupBookmark(_t.annexes, ReportAnchors.annexes),
    pw.Outline(
      name: ReportAnchors.annex(annex.number),
      title: _t.annexEntry(code, annex.document.fileName, annex.item.name),
      level: 1,
      child: _annexHeading(annex, code),
    ),
  ];

  /// Single page whose body fills the space between the running header and
  /// the footer, so that an invoice page is scaled to fit -- RQ-EXP-010 /
  /// RQ-EXP-011.
  pw.Page _framedPage(List<pw.Widget> body) => pw.Page(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(_Metrics.pageMargin),
    build: (_) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _header(),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: body,
          ),
        ),
        // Built again when painted, once the page count is final.
        pw.DelayedWidget(build: _footer),
      ],
    ),
  );

  /// Badge, annex title, item and document names -- RQ-EXP-011.
  pw.Widget _annexHeading(ReportAnnex annex, String code) => pw.Container(
    margin: const pw.EdgeInsets.only(bottom: _Metrics.gapMedium),
    padding: const pw.EdgeInsets.only(bottom: _Metrics.gapSmall),
    decoration: pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(
          color: ReportColors.accent,
          width: _Metrics.emphasis,
        ),
      ),
    ),
    child: pw.Row(
      children: [
        pw.Container(
          width: _Metrics.badgeSize,
          height: _Metrics.badgeSize,
          alignment: pw.Alignment.center,
          decoration: pw.BoxDecoration(
            color: ReportColors.accent,
            borderRadius: const pw.BorderRadius.all(
              pw.Radius.circular(_Metrics.corner),
            ),
          ),
          child: pw.Text(
            code,
            style: _s.subtitle.copyWith(color: ReportColors.onAccent),
          ),
        ),
        pw.SizedBox(width: _Metrics.gapMedium),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(_t.annexTitle(code), style: _s.heading),
              pw.SizedBox(height: _Metrics.gapTight),
              pw.RichText(
                text: pw.TextSpan(
                  style: _s.body,
                  children: [
                    pw.TextSpan(
                      text: '${_t.annexItem}  ',
                      style: _s.body.copyWith(color: ReportColors.textMuted),
                    ),
                    pw.TextSpan(text: annex.item.name, style: _s.bodyBold),
                    pw.TextSpan(
                      text: '${_Columns.separator}${_t.annexDocument}  ',
                      style: _s.body.copyWith(color: ReportColors.textMuted),
                    ),
                    pw.TextSpan(
                      text: annex.document.fileName,
                      style: _s.bodyBold,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// Invoice page or image scaled into the remaining space, framed
  /// -- RQ-EXP-011.
  pw.Widget _annexImage(pw.MemoryImage image) => pw.Center(
    child: pw.AspectRatio(
      aspectRatio: image.width! / image.height!,
      child: pw.Container(
        foregroundDecoration: pw.BoxDecoration(
          border: pw.Border.all(color: ReportColors.border),
        ),
        child: pw.Image(image, fit: pw.BoxFit.fill),
      ),
    ),
  );
}
