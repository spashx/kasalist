// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get validationNameRequired => 'Name is required.';

  @override
  String get validationCategoryRequired => 'Category is required.';

  @override
  String get validationMainPhotoRequired => 'A main photo is required.';

  @override
  String get validationInvalidAmount =>
      'Enter a positive amount with at most 2 decimals.';

  @override
  String get validationPropertyKeyRequired => 'Property name is required.';

  @override
  String get validationDuplicatePropertyKey =>
      'This property name already exists.';
}
