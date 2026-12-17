// RQ-EXP-001 / RQ-EXP-007 / DEC-EXP-012 / DEC-EXP-014
// Input of the PDF report: items, tag names, settings and localized texts.
// Pure Dart -- no dependency on Flutter or AppLocalizations.
// Generated with Claude Code

import '../entities/app_settings.dart';
import '../entities/item.dart';
import '../entities/item_condition.dart';
import '../entities/media_attachment.dart';

/// Localized strings of the report, resolved by the presentation layer
/// -- RQ-EXP-007 / DEC-EXP-014.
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
