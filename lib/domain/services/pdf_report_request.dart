// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014 / DEC-EXP-014 / DEC-EXP-015
// Input of the PDF report: items, tag names, settings and localized texts.
// Pure Dart -- no dependency on Flutter or AppLocalizations.
// Generated with Claude Code

import '../entities/app_settings.dart';
import '../entities/item.dart';
import '../entities/item_condition.dart';
import '../entities/media_attachment.dart';

/// Localized strings of the report, resolved by the presentation layer
/// -- RQ-EXP-007 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 /
/// RQ-EXP-014 / DEC-EXP-014.
class ReportTexts {
  const ReportTexts({
    required this.localeName,
    required this.title,
    required this.generatedOn,
    required this.owner,
    required this.address,
    required this.insurer,
    required this.policyNumber,
    required this.itemCount,
    required this.totalValue,
    required this.summary,
    required this.total,
    required this.page,
    required this.photos,
    required this.documents,
    required this.customProperties,
    required this.fieldName,
    required this.fieldCategory,
    required this.fieldRoom,
    required this.fieldAcquisitionDate,
    required this.fieldPurchasePrice,
    required this.fieldReplacementValue,
    required this.columnRoom,
    required this.columnAcquired,
    required this.columnReplacement,
    required this.fieldSerialNumber,
    required this.fieldBrand,
    required this.fieldModel,
    required this.fieldPurchasePlace,
    required this.fieldCondition,
    required this.fieldWarrantyEnd,
    required this.fieldNotes,
    required this.fieldTags,
    required this.conditionLabels,
    required this.documentTypeLabels,
    required this.appName,
    required this.coverSubtitle,
    required this.policyholder,
    required this.contract,
    required this.annexCount,
    required this.declaredValueNote,
    required this.tableOfContents,
    required this.itemSheets,
    required this.itemPosition,
    required this.properties,
    required this.declaredValue,
    required this.roomSummary,
    required this.noRoom,
    required this.subtotal,
    required this.grandTotal,
    required this.annexes,
    required this.annexCode,
    required this.annexTitle,
    required this.annexEntry,
    required this.documentAnnexReference,
    required this.annexItem,
    required this.annexDocument,
    required this.annexDocumentPage,
    required this.annexUnreadable,
  });

  /// Locale identifier such as `fr` for dates and amounts (RQ-LNG-002).
  final String localeName;

  final String title;

  /// "Generated on {date}".
  final String Function(String date) generatedOn;
  final String owner;
  final String address;
  final String insurer;
  final String policyNumber;
  final String itemCount;
  final String totalValue;
  final String summary;
  final String total;

  /// "Page {page} / {total}".
  final String Function(int page, int total) page;
  final String photos;
  final String documents;
  final String customProperties;

  final String fieldName;
  final String fieldCategory;
  final String fieldRoom;
  final String fieldAcquisitionDate;
  final String fieldPurchasePrice;
  final String fieldReplacementValue;

  /// Short summary-table column labels -- RQ-EXP-007 / RQ-EXP-010 (TASK-EXP-012).
  final String columnRoom;
  final String columnAcquired;
  final String columnReplacement;
  final String fieldSerialNumber;
  final String fieldBrand;
  final String fieldModel;
  final String fieldPurchasePlace;
  final String fieldCondition;
  final String fieldWarrantyEnd;
  final String fieldNotes;
  final String fieldTags;

  final Map<ItemCondition, String> conditionLabels;
  final Map<DocumentType, String> documentTypeLabels;

  // Professional layout -- RQ-EXP-010 / DEC-EXP-015.

  /// Application name printed in the cover band.
  final String appName;
  final String coverSubtitle;

  /// Cover block titles.
  final String policyholder;
  final String contract;
  final String tableOfContents;
  final String itemSheets;

  /// "Item {index} of {count}".
  final String Function(int index, int count) itemPosition;
  final String properties;

  // Room valuation -- RQ-EXP-013 / DEC-EXP-019.
  final String declaredValue;

  /// Explains the declared value (replacement value, else purchase price).
  final String declaredValueNote;
  final String roomSummary;

  /// Group of the items without room, listed last.
  final String noRoom;
  final String subtotal;
  final String grandTotal;

  // Invoice annexes -- RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-014 / DEC-EXP-020.
  final String annexCount;
  final String annexes;

  /// Annex code from its number, "A{number}".
  final String Function(int number) annexCode;

  /// "Annex {code}".
  final String Function(String code) annexTitle;

  /// Table of contents entry "Annex {code}: {document} ({item})".
  final String Function(String code, String document, String item) annexEntry;

  /// Item page document line "{file} - Annex {code}, page {page}".
  final String Function(String file, String code, int page)
  documentAnnexReference;
  final String annexItem;
  final String annexDocument;

  /// "Document page {page} of {total}".
  final String Function(int page, int total) annexDocumentPage;

  /// Placeholder of an invoice that could not be read (RQ-EXP-014).
  final String annexUnreadable;
}

/// Everything the PDF service needs to build a report -- RQ-EXP-001 / DEC-EXP-014.
class PdfReportRequest {
  const PdfReportRequest({
    required this.items,
    required this.tagNames,
    required this.settings,
    required this.texts,
  });

  final List<Item> items;

  /// Tag name by tag id.
  final Map<String, String> tagNames;

  /// Owner information and currency (RQ-SET-002).
  final AppSettings settings;

  final ReportTexts texts;
}
