// RQ-EXP-007 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014 / RQ-LNG-001 / DEC-EXP-014 / DEC-EXP-015
// Builds the localized texts of the PDF report from AppLocalizations.
// Generated with Claude Code

import '../../domain/entities/item_condition.dart';
import '../../domain/entities/media_attachment.dart';
import '../../domain/services/pdf_report_request.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/enum_labels.dart';

/// Resolves every report string in the language of [l10n] -- RQ-EXP-007 /
/// RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014.
ReportTexts buildReportTexts(AppLocalizations l10n) => ReportTexts(
  localeName: l10n.localeName,
  title: l10n.pdfTitle,
  generatedOn: l10n.pdfGeneratedOn,
  owner: l10n.pdfOwner,
  address: l10n.pdfAddress,
  insurer: l10n.pdfInsurer,
  policyNumber: l10n.pdfPolicyNumber,
  itemCount: l10n.pdfItemCount,
  totalValue: l10n.pdfTotalValue,
  summary: l10n.pdfSummary,
  total: l10n.pdfTotal,
  page: (page, total) => l10n.pdfPage(page, total),
  photos: l10n.pdfPhotos,
  documents: l10n.pdfDocuments,
  customProperties: l10n.itemFormSectionCustom,
  fieldName: l10n.fieldName,
  fieldCategory: l10n.fieldCategory,
  fieldRoom: l10n.fieldRoom,
  fieldAcquisitionDate: l10n.fieldAcquisitionDate,
  fieldPurchasePrice: l10n.fieldPurchasePrice,
  fieldReplacementValue: l10n.fieldReplacementValue,
  columnRoom: l10n.pdfColumnRoom,
  columnAcquired: l10n.pdfColumnAcquired,
  columnReplacement: l10n.pdfColumnReplacement,
  fieldSerialNumber: l10n.fieldSerialNumber,
  fieldBrand: l10n.fieldBrand,
  fieldModel: l10n.fieldModel,
  fieldPurchasePlace: l10n.fieldPurchasePlace,
  fieldCondition: l10n.fieldCondition,
  fieldWarrantyEnd: l10n.fieldWarrantyEnd,
  fieldNotes: l10n.fieldNotes,
  fieldTags: l10n.fieldTags,
  conditionLabels: {for (final c in ItemCondition.values) c: c.label(l10n)},
  documentTypeLabels: {for (final d in DocumentType.values) d: d.label(l10n)},
  appName: l10n.appTitle,
  coverSubtitle: l10n.pdfCoverSubtitle,
  policyholder: l10n.pdfPolicyholder,
  contract: l10n.pdfContract,
  annexCount: l10n.pdfAnnexCount,
  declaredValueNote: l10n.pdfDeclaredValueNote,
  tableOfContents: l10n.pdfTableOfContents,
  itemSheets: l10n.pdfItemSheets,
  itemPosition: l10n.pdfItemPosition,
  properties: l10n.pdfProperties,
  declaredValue: l10n.pdfDeclaredValue,
  roomSummary: l10n.pdfRoomSummary,
  noRoom: l10n.pdfNoRoom,
  subtotal: l10n.pdfSubtotal,
  grandTotal: l10n.pdfGrandTotal,
  annexes: l10n.pdfAnnexes,
  annexCode: l10n.pdfAnnexCode,
  annexTitle: l10n.pdfAnnexTitle,
  annexEntry: l10n.pdfAnnexEntry,
  documentAnnexReference: l10n.pdfDocumentAnnexReference,
  annexItem: l10n.pdfAnnexItem,
  annexDocument: l10n.pdfAnnexDocument,
  annexDocumentPage: l10n.pdfAnnexDocumentPage,
  annexUnreadable: l10n.pdfAnnexUnreadable,
);
