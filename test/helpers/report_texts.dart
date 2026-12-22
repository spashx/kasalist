// RQ-EXP-007 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014 / DEC-EXP-014
// Test helper: ReportTexts with recognisable (partly French) strings.
// Generated with Claude Code

import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/pdf_report_request.dart';

/// French label containing an accent, used to check text rendering.
const String frenchOwnerLabel = 'Propriétaire';

/// Builds report texts; [localeName] drives dates and amounts.
/// RQ-EXP-007
ReportTexts makeReportTexts({String localeName = 'en'}) => ReportTexts(
  localeName: localeName,
  title: 'Inventaire des biens',
  generatedOn: (date) => 'Généré le $date',
  owner: frenchOwnerLabel,
  address: 'Adresse',
  insurer: 'Assureur',
  policyNumber: 'Numéro de contrat',
  itemCount: 'Nombre d\'objets',
  totalValue: 'Valeur totale',
  summary: 'Récapitulatif',
  total: 'Total',
  page: (page, total) => 'Page $page / $total',
  photos: 'Photos',
  documents: 'Documents',
  customProperties: 'Propriétés personnalisées',
  fieldName: 'Nom',
  fieldCategory: 'Catégorie',
  fieldRoom: 'Pièce',
  fieldAcquisitionDate: 'Date d\'acquisition',
  fieldPurchasePrice: 'Prix d\'achat',
  fieldReplacementValue: 'Valeur de remplacement',
  columnRoom: 'Pièce',
  columnAcquired: 'Acquis le',
  columnReplacement: 'Remplacement',
  fieldSerialNumber: 'Numéro de série',
  fieldBrand: 'Marque',
  fieldModel: 'Modèle',
  fieldPurchasePlace: 'Lieu d\'achat',
  fieldCondition: 'État',
  fieldWarrantyEnd: 'Fin de garantie',
  fieldNotes: 'Notes',
  fieldTags: 'Étiquettes',
  conditionLabels: {for (final c in ItemCondition.values) c: 'État ${c.name}'},
  documentTypeLabels: {
    for (final d in DocumentType.values) d: 'Type ${d.name}',
  },
  // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
  appName: 'KasaList',
  coverSubtitle: 'Rapport destiné à l\'assureur',
  policyholder: 'Assuré',
  contract: 'Contrat d\'assurance',
  annexCount: 'Factures annexées',
  declaredValueNote: 'Valeur déclarée : valeur de remplacement.',
  tableOfContents: 'Sommaire',
  itemSheets: 'Fiches des biens',
  itemPosition: (index, count) => 'Bien $index sur $count',
  properties: 'Caractéristiques',
  declaredValue: 'Valeur déclarée',
  roomSummary: 'Valorisation par pièce',
  noRoom: 'Sans pièce',
  subtotal: 'Sous-total',
  grandTotal: 'Total général',
  annexes: 'Annexes',
  annexCode: (number) => 'A$number',
  annexTitle: (code) => 'Annexe $code',
  annexEntry: (code, document, item) => 'Annexe $code : $document ($item)',
  documentAnnexReference: (file, code, page) =>
      '$file - Annexe $code, page $page',
  annexItem: 'Bien',
  annexDocument: 'Document',
  annexDocumentPage: (page, total) => 'Page $page sur $total du document',
  annexUnreadable: 'Ce document n\'a pas pu être inclus dans le rapport.',
);
