// RQ-OCR-004 / RQ-OCR-010 / DEC-OCR-009
// English rule set of the field extractor.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import 'predefined_category.dart';
import 'recognised_field.dart';
import 'recognition_language_rules.dart';

/// English labels, formats and keywords -- RQ-OCR-004 / DEC-OCR-009.
class EnglishRecognitionRules extends RecognitionLanguageRules {
  const EnglishRecognitionRules();

  /// Language code, also the fallback language -- RQ-OCR-010 / DEC-OCR-010.
  static const String code = 'en';

  static const int _monthsPerYear = 12;
  static const int _oneMonth = 1;

  @override
  String get languageCode => code;

  @override
  Map<RecognisedField, List<String>> get fieldLabels => const {
    RecognisedField.name: ['description', 'item', 'product'],
    RecognisedField.brand: ['brand', 'manufacturer', 'make'],
    RecognisedField.model: ['model number', 'model no', 'model'],
    RecognisedField.serialNumber: ['serial number', 'serial no', 's/n', 'sn'],
    RecognisedField.purchasePlace: ['sold by', 'seller', 'retailer'],
    RecognisedField.purchasePrice: ['grand total', 'amount due', 'total'],
    RecognisedField.purchaseDate: [
      'invoice date',
      'order date',
      'purchase date',
      'date',
    ],
    RecognisedField.warrantyEndDate: ['warranty', 'guarantee'],
  };

  @override
  DateOrder get dateOrder => DateOrder.monthDayYear;

  @override
  String get decimalSeparator => '.';

  @override
  Map<String, int> get monthNames => const {
    'january': 1,
    'jan': 1,
    'february': 2,
    'feb': 2,
    'march': 3,
    'mar': 3,
    'april': 4,
    'apr': 4,
    'may': 5,
    'june': 6,
    'jun': 6,
    'july': 7,
    'jul': 7,
    'august': 8,
    'aug': 8,
    'september': 9,
    'sep': 9,
    'sept': 9,
    'october': 10,
    'oct': 10,
    'november': 11,
    'nov': 11,
    'december': 12,
    'dec': 12,
  };

  @override
  Map<String, int> get durationUnitsInMonths => const {
    'year': _monthsPerYear,
    'years': _monthsPerYear,
    'month': _oneMonth,
    'months': _oneMonth,
  };

  @override
  Map<PredefinedCategory, List<String>> get categoryKeywords => const {
    PredefinedCategory.electronics: [
      'television',
      'tv',
      'laptop',
      'computer',
      'smartphone',
      'phone',
      'tablet',
      'console',
      'headphones',
      'speaker',
      'camera',
      'monitor',
      'oled',
      'qled',
    ],
    PredefinedCategory.appliances: [
      'refrigerator',
      'fridge',
      'freezer',
      'washing machine',
      'dishwasher',
      'dryer',
      'oven',
      'microwave',
      'vacuum',
      'coffee machine',
      'air conditioner',
    ],
    PredefinedCategory.furniture: [
      'sofa',
      'couch',
      'chair',
      'wardrobe',
      'bed',
      'mattress',
      'desk',
      'armchair',
      'bookcase',
      'dresser',
    ],
    PredefinedCategory.jewellery: [
      'ring',
      'necklace',
      'bracelet',
      'watch',
      'earrings',
      'jewel',
      'jewellery',
      'jewelry',
      'carat',
    ],
    PredefinedCategory.art: [
      'painting',
      'sculpture',
      'lithograph',
      'artwork',
      'canvas',
    ],
    PredefinedCategory.clothing: [
      'coat',
      'jacket',
      'dress',
      'shoes',
      'handbag',
      'suit',
    ],
    PredefinedCategory.sports: [
      'bike',
      'bicycle',
      'ski',
      'racket',
      'treadmill',
      'golf',
    ],
    PredefinedCategory.tools: [
      'drill',
      'screwdriver',
      'saw',
      'sander',
      'lawn mower',
      'tool',
    ],
    PredefinedCategory.vehicles: ['car', 'motorcycle', 'scooter'],
    PredefinedCategory.music: [
      'guitar',
      'piano',
      'violin',
      'drum',
      'synthesizer',
    ],
    PredefinedCategory.kitchen: [
      'kitchen',
      'knife',
      'pan',
      'saucepan',
      'cookware',
      'tableware',
      'blender',
    ],
  };
}
