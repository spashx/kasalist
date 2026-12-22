// RQ-OCR-004 / RQ-OCR-010 / DEC-OCR-009
// French rule set of the field extractor.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import 'predefined_category.dart';
import 'recognised_field.dart';
import 'recognition_language_rules.dart';

/// French labels, formats and keywords -- RQ-OCR-004 / DEC-OCR-009.
class FrenchRecognitionRules extends RecognitionLanguageRules {
  const FrenchRecognitionRules();

  /// Language code -- RQ-OCR-010.
  static const String code = 'fr';

  static const int _monthsPerYear = 12;
  static const int _oneMonth = 1;

  @override
  String get languageCode => code;

  @override
  Map<RecognisedField, List<String>> get fieldLabels => const {
    RecognisedField.name: [
      'désignation',
      'article',
      'produit',
      'libellé',
      'description',
    ],
    RecognisedField.brand: ['marque', 'fabricant'],
    RecognisedField.model: ['référence modèle', 'modèle', 'réf'],
    RecognisedField.serialNumber: [
      'n° de série',
      'numéro de série',
      'no de série',
      'n° série',
      'série',
      's/n',
    ],
    RecognisedField.purchasePlace: ['vendu par', 'vendeur', 'magasin'],
    RecognisedField.purchasePrice: [
      'total ttc',
      'net à payer',
      'montant ttc',
      'total',
    ],
    RecognisedField.purchaseDate: [
      'date de facture',
      "date d'achat",
      'date de commande',
      'date',
    ],
    RecognisedField.warrantyEndDate: ['garantie'],
  };

  @override
  DateOrder get dateOrder => DateOrder.dayMonthYear;

  @override
  String get decimalSeparator => ',';

  @override
  Map<String, int> get monthNames => const {
    'janvier': 1,
    'janv': 1,
    'février': 2,
    'févr': 2,
    'mars': 3,
    'avril': 4,
    'avr': 4,
    'mai': 5,
    'juin': 6,
    'juillet': 7,
    'juil': 7,
    'août': 8,
    'septembre': 9,
    'sept': 9,
    'octobre': 10,
    'oct': 10,
    'novembre': 11,
    'nov': 11,
    'décembre': 12,
    'déc': 12,
  };

  @override
  Map<String, int> get durationUnitsInMonths => const {
    'an': _monthsPerYear,
    'ans': _monthsPerYear,
    'année': _monthsPerYear,
    'années': _monthsPerYear,
    'mois': _oneMonth,
  };

  @override
  Map<PredefinedCategory, List<String>> get categoryKeywords => const {
    PredefinedCategory.electronics: [
      'téléviseur',
      'télévision',
      'tv',
      'ordinateur',
      'smartphone',
      'téléphone',
      'tablette',
      'console',
      'casque',
      'enceinte',
      'appareil photo',
      'écran',
      'oled',
      'qled',
    ],
    PredefinedCategory.appliances: [
      'réfrigérateur',
      'frigo',
      'congélateur',
      'lave-linge',
      'lave-vaisselle',
      'sèche-linge',
      'four',
      'micro-ondes',
      'aspirateur',
      'machine à café',
      'cafetière',
      'climatiseur',
    ],
    PredefinedCategory.furniture: [
      'canapé',
      'chaise',
      'armoire',
      'lit',
      'matelas',
      'commode',
      'fauteuil',
      'étagère',
      'bibliothèque',
    ],
    PredefinedCategory.jewellery: [
      'bague',
      'collier',
      'bracelet',
      'montre',
      "boucles d'oreilles",
      'bijou',
      'carats',
    ],
    PredefinedCategory.art: [
      'tableau',
      'peinture',
      'sculpture',
      'lithographie',
      'toile',
    ],
    PredefinedCategory.clothing: [
      'manteau',
      'veste',
      'robe',
      'chaussures',
      'sac à main',
      'costume',
    ],
    PredefinedCategory.sports: [
      'vélo',
      'ski',
      'raquette',
      'tapis de course',
      'golf',
    ],
    PredefinedCategory.tools: [
      'perceuse',
      'visseuse',
      'scie',
      'ponceuse',
      'tondeuse',
      'outil',
    ],
    PredefinedCategory.vehicles: ['voiture', 'moto', 'scooter', 'trottinette'],
    PredefinedCategory.music: [
      'guitare',
      'piano',
      'violon',
      'batterie',
      'synthétiseur',
    ],
    PredefinedCategory.kitchen: [
      'casserole',
      'poêle',
      'couteau',
      'vaisselle',
      'mixeur',
      'cuisine',
    ],
  };
}
