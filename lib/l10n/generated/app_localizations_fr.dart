// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get validationNameRequired => 'Le nom est obligatoire.';

  @override
  String get validationCategoryRequired => 'La catégorie est obligatoire.';

  @override
  String get validationMainPhotoRequired =>
      'Une photo principale est obligatoire.';

  @override
  String get validationInvalidAmount =>
      'Saisissez un montant positif avec au plus 2 décimales.';

  @override
  String get validationPropertyKeyRequired =>
      'Le nom de la propriété est obligatoire.';

  @override
  String get validationDuplicatePropertyKey =>
      'Ce nom de propriété existe déjà.';
}
