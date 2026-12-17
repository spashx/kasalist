// RQ-EXP-007 / DEC-EXP-014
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
);
