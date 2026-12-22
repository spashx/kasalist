import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'KasaList'**
  String get appTitle;

  /// Generic cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Generic delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Generic save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Generic create
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// Generic edit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// Generic done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Generic close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Generic retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Discard changes
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get commonDiscard;

  /// Keep editing
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get commonKeepEditing;

  /// Clear a value
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No value
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// Generic error
  ///
  /// In en, this message translates to:
  /// **'Error: {details}'**
  String commonError(String details);

  /// RQ-OBJ-006
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get validationNameRequired;

  /// RQ-OBJ-019
  ///
  /// In en, this message translates to:
  /// **'Enter a positive amount with at most 2 decimals.'**
  String get validationInvalidAmount;

  /// RQ-OBJ-014
  ///
  /// In en, this message translates to:
  /// **'Property name is required.'**
  String get validationPropertyKeyRequired;

  /// RQ-OBJ-014
  ///
  /// In en, this message translates to:
  /// **'This property name already exists.'**
  String get validationDuplicatePropertyKey;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Acquisition date'**
  String get fieldAcquisitionDate;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get fieldSerialNumber;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get fieldBrand;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get fieldPurchasePrice;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Replacement value'**
  String get fieldReplacementValue;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Place of purchase'**
  String get fieldPurchasePlace;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Room / location'**
  String get fieldRoom;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get fieldCondition;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Warranty end date'**
  String get fieldWarrantyEnd;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get fieldTags;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Main photo'**
  String get fieldMainPhoto;

  /// RQ-OBJ-001 property label
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get fieldCreatedAt;

  /// RQ-OBJ-001 ItemCondition
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get conditionNew;

  /// RQ-OBJ-001 ItemCondition
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get conditionVeryGood;

  /// RQ-OBJ-001 ItemCondition
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get conditionGood;

  /// RQ-OBJ-001 ItemCondition
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get conditionFair;

  /// RQ-OBJ-001 ItemCondition
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get conditionPoor;

  /// RQ-MED-010 DocumentType
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get documentTypeInvoice;

  /// RQ-MED-010 DocumentType
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get documentTypeWarranty;

  /// RQ-MED-010 DocumentType
  ///
  /// In en, this message translates to:
  /// **'User manual'**
  String get documentTypeManual;

  /// RQ-MED-010 DocumentType
  ///
  /// In en, this message translates to:
  /// **'Certificate / appraisal'**
  String get documentTypeCertificate;

  /// RQ-MED-010 DocumentType
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get documentTypeOther;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get categoryElectronics;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Household appliances'**
  String get categoryAppliances;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get categoryFurniture;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Jewellery and watches'**
  String get categoryJewellery;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Art and collectibles'**
  String get categoryArt;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Clothing and accessories'**
  String get categoryClothing;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Sports and leisure'**
  String get categorySports;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Tools and DIY'**
  String get categoryTools;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Vehicles and bikes'**
  String get categoryVehicles;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Musical instruments'**
  String get categoryMusic;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Kitchenware and tableware'**
  String get categoryKitchen;

  /// RQ-OBJ-018 predefined category suggestion
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// RQ-SCR-004
  ///
  /// In en, this message translates to:
  /// **'Search items…'**
  String get homeSearchHint;

  /// RQ-SCR-009
  ///
  /// In en, this message translates to:
  /// **'Your inventory is empty'**
  String get homeEmptyTitle;

  /// RQ-SCR-009
  ///
  /// In en, this message translates to:
  /// **'Photograph your valuables and keep their invoices: if they are stolen or damaged, you can prove to your insurer what you owned.'**
  String get homeEmptyBody;

  /// RQ-SCR-009
  ///
  /// In en, this message translates to:
  /// **'Add my first item'**
  String get homeEmptyAction;

  /// RQ-SCR-004 / RQ-SCR-007
  ///
  /// In en, this message translates to:
  /// **'No items match your search or filters.'**
  String get homeNoResults;

  /// RQ-OBJ-005
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get homeAddItem;

  /// RQ-SEL-002
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get homeCancelSelection;

  /// RQ-OBJ-010
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get homeDeleteSelected;

  /// RQ-SEL-003
  ///
  /// In en, this message translates to:
  /// **'Select by…'**
  String get homeSelectBy;

  /// RQ-TAG-001
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get homeManageTags;

  /// RQ-EXP-004
  ///
  /// In en, this message translates to:
  /// **'Export selected'**
  String get homeExportSelected;

  /// RQ-SEL-001
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String homeSelectedCount(int count);

  /// RQ-ABT-001
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get homeAbout;

  /// RQ-SET-001
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// RQ-SCR-002
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get homeSort;

  /// RQ-SCR-002
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get homeSortAscending;

  /// RQ-SCR-002
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get homeSortDescending;

  /// RQ-SCR-008
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get homeLayoutList;

  /// RQ-SCR-008
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get homeLayoutGrid;

  /// RQ-SCR-006
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}} · total {total}'**
  String homeSummary(int count, String total);

  /// RQ-SCR-007
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get homeFilterClear;

  /// RQ-EXP-001
  ///
  /// In en, this message translates to:
  /// **'Export failed: {details}'**
  String homeExportFailed(String details);

  /// RQ-OBJ-020
  ///
  /// In en, this message translates to:
  /// **'Warranty expired'**
  String get warrantyExpired;

  /// RQ-OBJ-020
  ///
  /// In en, this message translates to:
  /// **'Warranty ends soon'**
  String get warrantyExpiring;

  /// RQ-ABT-001
  ///
  /// In en, this message translates to:
  /// **'Entirely generated by AI following a reproducible, human-defined engineering process -- demonstrating that deterministic results are achievable with Software Generative AI.'**
  String get aboutAttribution;

  /// RQ-BCK-004
  ///
  /// In en, this message translates to:
  /// **'No recent backup'**
  String get backupReminderTitle;

  /// RQ-BCK-004
  ///
  /// In en, this message translates to:
  /// **'If this device is lost, your inventory is lost with it. Create an encrypted backup.'**
  String get backupReminderBody;

  /// RQ-BCK-004
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupReminderAction;

  /// RQ-BCK-004
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get backupReminderLater;

  /// RQ-OBJ-011
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete item?} other{Delete {count} items?}}'**
  String deleteItemsTitle(int count);

  /// RQ-OBJ-011
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This item and its photos and documents will be permanently deleted.} other{These {count} items and their photos and documents will be permanently deleted.}}'**
  String deleteItemsBody(int count);

  /// RQ-MED-004
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this file?} other{Delete {count} files?}}'**
  String deleteMediaTitle(int count);

  /// RQ-MED-004 / RQ-MED-006
  ///
  /// In en, this message translates to:
  /// **'The files will be removed from the item when you save it.'**
  String get deleteMediaBody;

  /// RQ-SEL-004
  ///
  /// In en, this message translates to:
  /// **'Select all displayed'**
  String get selectSheetAll;

  /// RQ-SEL-003
  ///
  /// In en, this message translates to:
  /// **'By tag'**
  String get selectSheetByTag;

  /// RQ-SEL-003
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get selectSheetByCategory;

  /// RQ-SEL-003
  ///
  /// In en, this message translates to:
  /// **'By room'**
  String get selectSheetByRoom;

  /// RQ-SEL-003
  ///
  /// In en, this message translates to:
  /// **'No tags available'**
  String get selectSheetNoTags;

  /// RQ-SEL-003
  ///
  /// In en, this message translates to:
  /// **'No categories available'**
  String get selectSheetNoCategories;

  /// RQ-SEL-003
  ///
  /// In en, this message translates to:
  /// **'No rooms available'**
  String get selectSheetNoRooms;

  /// RQ-OBJ-005
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get itemFormTitleCreate;

  /// RQ-OBJ-009
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get itemFormTitleEdit;

  /// DEC-SCR-010
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get itemFormSectionPhotos;

  /// DEC-SCR-010
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get itemFormSectionIdentification;

  /// DEC-SCR-010
  ///
  /// In en, this message translates to:
  /// **'Purchase and value'**
  String get itemFormSectionPurchase;

  /// DEC-SCR-010
  ///
  /// In en, this message translates to:
  /// **'Location and tags'**
  String get itemFormSectionLocation;

  /// DEC-SCR-010
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get itemFormSectionDocuments;

  /// RQ-OBJ-003
  ///
  /// In en, this message translates to:
  /// **'Custom properties'**
  String get itemFormSectionCustom;

  /// DEC-SCR-010
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get itemFormSectionNotes;

  /// RQ-MED-004
  ///
  /// In en, this message translates to:
  /// **'Media gallery'**
  String get itemFormGallery;

  /// RQ-OBJ-003
  ///
  /// In en, this message translates to:
  /// **'Property name'**
  String get itemFormHintCustomKey;

  /// RQ-OBJ-003
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get itemFormHintCustomValue;

  /// RQ-OBJ-003
  ///
  /// In en, this message translates to:
  /// **'Add property'**
  String get itemFormAddProperty;

  /// RQ-OBJ-003
  ///
  /// In en, this message translates to:
  /// **'Remove property'**
  String get itemFormRemoveProperty;

  /// RQ-OBJ-001
  ///
  /// In en, this message translates to:
  /// **'Tap to add the main photo'**
  String get itemFormMainPhotoHint;

  /// RQ-OBJ-006
  ///
  /// In en, this message translates to:
  /// **'Could not save: {details}'**
  String itemFormSaveError(String details);

  /// RQ-OBJ-005
  ///
  /// In en, this message translates to:
  /// **'The item could not be saved.'**
  String get itemFormSaveFailed;

  /// RQ-OBJ-009
  ///
  /// In en, this message translates to:
  /// **'Could not load the item: {details}'**
  String itemFormLoadError(String details);

  /// RQ-OBJ-012
  ///
  /// In en, this message translates to:
  /// **'Please complete the required fields.'**
  String get itemFormFixErrors;

  /// RQ-OBJ-013
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get itemFormDiscardTitle;

  /// RQ-OBJ-013
  ///
  /// In en, this message translates to:
  /// **'Your changes to this item will be lost.'**
  String get itemFormDiscardBody;

  /// RQ-OBJ-020
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get itemFormClearDate;

  /// RQ-MED-009
  ///
  /// In en, this message translates to:
  /// **'Set as main photo'**
  String get itemFormSetAsMain;

  /// RQ-MED-010
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get itemFormDocumentType;

  /// RQ-OBJ-017
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String itemFormCopyName(String name);

  /// RQ-OBJ-006
  ///
  /// In en, this message translates to:
  /// **'* required'**
  String get itemFormRequiredHint;

  /// RQ-MED-001
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get galleryPhotos;

  /// RQ-MED-003
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get galleryDocuments;

  /// RQ-MED-001
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get galleryAddPhoto;

  /// RQ-MED-003
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get galleryAddDocument;

  /// RQ-MED-004
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get galleryDeleteSelected;

  /// RQ-MED-001
  ///
  /// In en, this message translates to:
  /// **'No additional photos'**
  String get galleryNoPhotos;

  /// RQ-MED-003
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get galleryNoDocuments;

  /// RQ-MED-001
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photoSourceTitle;

  /// RQ-MED-001
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoSourceCamera;

  /// RQ-MED-001
  ///
  /// In en, this message translates to:
  /// **'Choose from files'**
  String get photoSourceGallery;

  /// RQ-OBJ-008
  ///
  /// In en, this message translates to:
  /// **'New tag…'**
  String get tagPickerNew;

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagNameLabel;

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'Tag name cannot be empty.'**
  String get tagNameEmpty;

  /// RQ-TAG-005
  ///
  /// In en, this message translates to:
  /// **'A tag with this name already exists.'**
  String get tagNameDuplicate;

  /// RQ-TAG-001
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsTitle;

  /// RQ-TAG-001
  ///
  /// In en, this message translates to:
  /// **'No tags yet. Tap + to create one.'**
  String get tagsEmpty;

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'Create tag'**
  String get tagsCreate;

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get tagsRename;

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get tagsDelete;

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'Operation failed: {details}'**
  String tagsOperationFailed(String details);

  /// RQ-TAG-006
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not used} =1{Used by 1 item} other{Used by {count} items}}'**
  String tagsUsage(int count);

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get tagEditNewTitle;

  /// RQ-TAG-002
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get tagEditRenameTitle;

  /// RQ-TAG-003
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This tag is used by 1 item.} other{This tag is used by {count} items.}}'**
  String tagEditAffected(int count);

  /// RQ-TAG-003
  ///
  /// In en, this message translates to:
  /// **'Delete tag?'**
  String get tagDeleteTitle;

  /// RQ-TAG-003
  ///
  /// In en, this message translates to:
  /// **'Delete the tag “{name}”? This cannot be undone.'**
  String tagDeleteUnused(String name);

  /// RQ-TAG-003
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleting “{name}” will remove it from 1 item. This cannot be undone.} other{Deleting “{name}” will remove it from {count} items. This cannot be undone.}}'**
  String tagDeleteUsed(int count, String name);

  /// RQ-EXP-004
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Export 1 item} other{Export {count} items}}'**
  String exportFormatTitle(int count);

  /// RQ-EXP-001
  ///
  /// In en, this message translates to:
  /// **'PDF report'**
  String get exportFormatPdf;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Photos and all properties, with totals'**
  String get exportFormatPdfDescription;

  /// RQ-EXP-002
  ///
  /// In en, this message translates to:
  /// **'ZIP archive'**
  String get exportFormatZip;

  /// RQ-EXP-002
  ///
  /// In en, this message translates to:
  /// **'PDF report plus all photos and documents'**
  String get exportFormatZipDescription;

  /// RQ-EXP-004
  ///
  /// In en, this message translates to:
  /// **'Generating…'**
  String get exportGenerating;

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'Export ready'**
  String get exportReadyTitle;

  /// RQ-EXP-003
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get exportShare;

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'Save as…'**
  String get exportSaveAs;

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get exportOpen;

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String exportSaved(String path);

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'Export failed: {details}'**
  String exportFailed(String details);

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'Save export'**
  String get exportSaveDialogTitle;

  /// RQ-EXP-003
  ///
  /// In en, this message translates to:
  /// **'KasaList -- asset inventory'**
  String get exportShareSubject;

  /// RQ-DET-003 / RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'Could not open the file: {details}'**
  String exportOpenFailed(String details);

  /// RQ-OBJ-017
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get detailDuplicate;

  /// RQ-DET-001
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get detailExport;

  /// RQ-DET-001
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get detailNotFound;

  /// RQ-NFR-003
  ///
  /// In en, this message translates to:
  /// **'Select an item to see its details.'**
  String get detailSelectPrompt;

  /// RQ-DET-001
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get detailNoDocuments;

  /// RQ-DET-002
  ///
  /// In en, this message translates to:
  /// **'{index} / {total}'**
  String viewerCounter(int index, int total);

  /// RQ-DET-002
  ///
  /// In en, this message translates to:
  /// **'Previous photo'**
  String get viewerPrevious;

  /// RQ-DET-002
  ///
  /// In en, this message translates to:
  /// **'Next photo'**
  String get viewerNext;

  /// RQ-SET-001
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// RQ-LNG-001
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// RQ-LNG-001 (endonym, not translated)
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// RQ-LNG-001 (endonym, not translated)
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get settingsLanguageFrench;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'Owner information (printed in reports)'**
  String get settingsSectionOwner;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get settingsOwnerName;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'Postal address'**
  String get settingsOwnerAddress;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'Insurer'**
  String get settingsInsurerName;

  /// RQ-SET-002
  ///
  /// In en, this message translates to:
  /// **'Insurance policy number'**
  String get settingsPolicyNumber;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSectionSecurity;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get settingsAppLock;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'Require fingerprint, face or device PIN to open the app'**
  String get settingsAppLockDescription;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'No device authentication is available on this device'**
  String get settingsAppLockUnsupported;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsSectionBackup;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get settingsBackup;

  /// RQ-BCK-004
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String settingsLastBackup(String date);

  /// RQ-BCK-004
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get settingsNeverBackedUp;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'KasaList is locked'**
  String get lockTitle;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'Unlock your inventory'**
  String get lockReason;

  /// RQ-SEC-005
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Try again.'**
  String get lockFailed;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupTitle;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Create a backup'**
  String get backupCreateTitle;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'The backup contains all your items, photos, documents and settings, encrypted with a password. Keep it somewhere safe outside this device (USB key, cloud drive, e-mail).'**
  String get backupCreateBody;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPassword;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get backupPasswordConfirm;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'At least {min} characters.'**
  String backupPasswordTooShort(int min);

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get backupPasswordMismatch;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Without this password the backup cannot be restored.'**
  String get backupPasswordWarning;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backupCreate;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Creating backup…'**
  String get backupCreating;

  /// RQ-BCK-001
  ///
  /// In en, this message translates to:
  /// **'Backup created'**
  String get backupCreated;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestoreTitle;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'Replace all current data with the content of a backup file.'**
  String get backupRestoreBody;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get backupChooseFile;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestore;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get backupRestoring;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupRestoreConfirmTitle;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'All current items, tags, photos and documents will be replaced by the content of the backup. This cannot be undone.'**
  String get backupRestoreConfirmBody;

  /// RQ-BCK-002
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupRestored;

  /// RQ-BCK-003
  ///
  /// In en, this message translates to:
  /// **'Wrong password.'**
  String get backupWrongPassword;

  /// RQ-BCK-003
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid KasaList backup or it is damaged.'**
  String get backupInvalidFile;

  /// RQ-BCK-003
  ///
  /// In en, this message translates to:
  /// **'Operation failed: {details}'**
  String backupFailed(String details);

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Asset inventory'**
  String get pdfTitle;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Generated on {date}'**
  String pdfGeneratedOn(String date);

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get pdfOwner;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get pdfAddress;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Insurer'**
  String get pdfInsurer;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Policy number'**
  String get pdfPolicyNumber;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Number of items'**
  String get pdfItemCount;

  /// RQ-EXP-007 / DEC-NFR-018
  ///
  /// In en, this message translates to:
  /// **'Total value'**
  String get pdfTotalValue;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get pdfSummary;

  /// RQ-EXP-007 / RQ-EXP-010 (TASK-EXP-012): short summary column label
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get pdfColumnRoom;

  /// RQ-EXP-007 / RQ-EXP-010 (TASK-EXP-012): short summary column label
  ///
  /// In en, this message translates to:
  /// **'Acquired'**
  String get pdfColumnAcquired;

  /// RQ-EXP-007 / RQ-EXP-010 (TASK-EXP-012): short summary column label
  ///
  /// In en, this message translates to:
  /// **'Replacement'**
  String get pdfColumnReplacement;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pdfTotal;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Page {page} / {total}'**
  String pdfPage(int page, int total);

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get pdfPhotos;

  /// RQ-EXP-007
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get pdfDocuments;

  /// RQ-EXP-010
  ///
  /// In en, this message translates to:
  /// **'Report for the insurer'**
  String get pdfCoverSubtitle;

  /// RQ-EXP-010
  ///
  /// In en, this message translates to:
  /// **'Policyholder'**
  String get pdfPolicyholder;

  /// RQ-EXP-010
  ///
  /// In en, this message translates to:
  /// **'Insurance contract'**
  String get pdfContract;

  /// RQ-EXP-011
  ///
  /// In en, this message translates to:
  /// **'Annexed invoices'**
  String get pdfAnnexCount;

  /// RQ-EXP-013
  ///
  /// In en, this message translates to:
  /// **'Declared value: replacement value, otherwise purchase price.'**
  String get pdfDeclaredValueNote;

  /// RQ-EXP-010
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get pdfTableOfContents;

  /// RQ-EXP-010
  ///
  /// In en, this message translates to:
  /// **'Item sheets'**
  String get pdfItemSheets;

  /// RQ-EXP-010
  ///
  /// In en, this message translates to:
  /// **'Item {index} of {count}'**
  String pdfItemPosition(int index, int count);

  /// RQ-EXP-010
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get pdfProperties;

  /// RQ-EXP-013
  ///
  /// In en, this message translates to:
  /// **'Declared value'**
  String get pdfDeclaredValue;

  /// RQ-EXP-013
  ///
  /// In en, this message translates to:
  /// **'Valuation by room'**
  String get pdfRoomSummary;

  /// RQ-EXP-013
  ///
  /// In en, this message translates to:
  /// **'No room'**
  String get pdfNoRoom;

  /// RQ-EXP-013
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get pdfSubtotal;

  /// RQ-EXP-013
  ///
  /// In en, this message translates to:
  /// **'Grand total'**
  String get pdfGrandTotal;

  /// RQ-EXP-011
  ///
  /// In en, this message translates to:
  /// **'Annexes'**
  String get pdfAnnexes;

  /// RQ-EXP-011
  ///
  /// In en, this message translates to:
  /// **'A{number}'**
  String pdfAnnexCode(int number);

  /// RQ-EXP-011
  ///
  /// In en, this message translates to:
  /// **'Annex {code}'**
  String pdfAnnexTitle(String code);

  /// RQ-EXP-012
  ///
  /// In en, this message translates to:
  /// **'Annex {code}: {document} ({item})'**
  String pdfAnnexEntry(String code, String document, String item);

  /// RQ-EXP-012
  ///
  /// In en, this message translates to:
  /// **'{file} - Annex {code}, page {page}'**
  String pdfDocumentAnnexReference(String file, String code, int page);

  /// RQ-EXP-011
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get pdfAnnexItem;

  /// RQ-EXP-011
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get pdfAnnexDocument;

  /// RQ-EXP-011
  ///
  /// In en, this message translates to:
  /// **'Document page {page} of {total}'**
  String pdfAnnexDocumentPage(int page, int total);

  /// RQ-EXP-014
  ///
  /// In en, this message translates to:
  /// **'This document could not be included in the report.'**
  String get pdfAnnexUnreadable;

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'No items found for the export.'**
  String get exportNoItemsFound;

  /// RQ-EXP-006
  ///
  /// In en, this message translates to:
  /// **'No file has been generated yet.'**
  String get exportNoFile;

  /// RQ-MED-006
  ///
  /// In en, this message translates to:
  /// **'Could not add the file: {details}'**
  String itemFormImportFailed(String details);

  /// RQ-MED-007
  ///
  /// In en, this message translates to:
  /// **'This file is not a readable image.'**
  String get itemFormPhotoUnsupported;

  /// RQ-DET-002 / RQ-MED-001
  ///
  /// In en, this message translates to:
  /// **'Replace main photo'**
  String get itemFormReplaceMainPhoto;

  /// RQ-DET-004 -- tooltip of the overflow menu button
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get commonMore;

  /// RQ-DOS-002 -- greeting with the owner's first name
  ///
  /// In en, this message translates to:
  /// **'Hello {name}'**
  String dossierGreeting(String name);

  /// RQ-DOS-002 -- greeting when no owner name is set
  ///
  /// In en, this message translates to:
  /// **'Your inventory'**
  String get dossierGreetingAnonymous;

  /// RQ-DOS-002 -- every item justified
  ///
  /// In en, this message translates to:
  /// **'Your dossier is complete'**
  String get dossierTitleComplete;

  /// RQ-DOS-002 -- some items not justified
  ///
  /// In en, this message translates to:
  /// **'Your dossier is taking shape'**
  String get dossierTitleInProgress;

  /// RQ-DOS-002 -- justified items count
  ///
  /// In en, this message translates to:
  /// **'{justified} of {total} items justified'**
  String dossierJustified(int justified, int total);

  /// RQ-DOS-002 -- screen reader label of the ring
  ///
  /// In en, this message translates to:
  /// **'{percent} percent of the items are justified'**
  String dossierRingSemantics(int percent);

  /// RQ-DOS-002 -- percentage inside the ring
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String dossierRingPercent(int percent);

  /// RQ-DOS-003 -- missing invoice or certificate
  ///
  /// In en, this message translates to:
  /// **'Add a proof for “{name}”'**
  String dossierNextDocument(String name);

  /// RQ-DOS-003 -- missing value
  ///
  /// In en, this message translates to:
  /// **'Enter the value of “{name}”'**
  String dossierNextValue(String name);

  /// RQ-DOS-003 -- both missing
  ///
  /// In en, this message translates to:
  /// **'Add a proof and the value of “{name}”'**
  String dossierNextBoth(String name);

  /// RQ-DOS-001 -- what counts as justified
  ///
  /// In en, this message translates to:
  /// **'Invoice or certificate, and a price'**
  String get dossierNextHint;

  /// RQ-DOS-003 -- nothing left to do
  ///
  /// In en, this message translates to:
  /// **'Every item has its proof and value.'**
  String get dossierAllJustified;

  /// RQ-DOS-004 -- upcoming end
  ///
  /// In en, this message translates to:
  /// **'{name}: warranty ends in {days, plural, =0{less than a day} =1{1 day} other{{days} days}}'**
  String dossierWarrantyEndsIn(String name, int days);

  /// RQ-DOS-004 -- recent end
  ///
  /// In en, this message translates to:
  /// **'{name}: warranty ended {days, plural, =0{today} =1{1 day ago} other{{days} days ago}}'**
  String dossierWarrantyEndedAgo(String name, int days);

  /// RQ-SCR-011 -- section title
  ///
  /// In en, this message translates to:
  /// **'By room'**
  String get dossierByRoom;

  /// RQ-SCR-011 -- room card figures
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} · {total}'**
  String dossierRoomCard(int count, String total);

  /// RQ-DOS-002 -- title above the collection
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get dossierAllItems;

  /// RQ-OCR-005 -- title of the candidate review sheet
  ///
  /// In en, this message translates to:
  /// **'Recognised values'**
  String get recognitionReviewTitle;

  /// RQ-OCR-011 -- label of the language selector of the review sheet
  ///
  /// In en, this message translates to:
  /// **'Document language'**
  String get recognitionReviewLanguage;

  /// RQ-OCR-005 -- current form value under a candidate
  ///
  /// In en, this message translates to:
  /// **'Current: {value}'**
  String recognitionReviewCurrentValue(String value);

  /// RQ-OCR-005 -- button copying the selected values into the form
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get recognitionReviewApply;

  /// RQ-OCR-006 -- message when a recognition finds no value
  ///
  /// In en, this message translates to:
  /// **'No value found'**
  String get recognitionNoValueFound;

  /// RQ-OCR-009 -- progress message during a recognition
  ///
  /// In en, this message translates to:
  /// **'Recognition in progress…'**
  String get recognitionInProgress;

  /// RQ-OCR-010 / RQ-OCR-012 -- name of the English recognition language
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get recognitionLanguageEnglish;

  /// RQ-OCR-010 / RQ-OCR-012 -- name of the French recognition language
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get recognitionLanguageFrench;

  /// RQ-OCR-010 -- recognition language setting following the application language
  ///
  /// In en, this message translates to:
  /// **'Application language'**
  String get recognitionLanguageApplication;

  /// RQ-OCR-001 -- action on an image or PDF document
  ///
  /// In en, this message translates to:
  /// **'Recognise text'**
  String get recognitionRecogniseDocument;

  /// RQ-OCR-002 -- item form action
  ///
  /// In en, this message translates to:
  /// **'Recognise text on a photo'**
  String get recognitionRecognisePhoto;

  /// RQ-OCR-003 -- item form action
  ///
  /// In en, this message translates to:
  /// **'Read a barcode'**
  String get recognitionReadBarcode;

  /// RQ-OCR-010 -- settings entry of the recognition language
  ///
  /// In en, this message translates to:
  /// **'Recognition language'**
  String get settingsRecognitionLanguage;

  /// RQ-OBJ-021 / DEC-OBJ-011 -- label of the incomplete item indicator
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get incompleteLabel;

  /// RQ-OBJ-023 / DEC-OBJ-016 -- criteria met out of the total, on the incomplete indicator
  ///
  /// In en, this message translates to:
  /// **'{met}/{total}'**
  String incompleteCount(int met, int total);

  /// RQ-OBJ-024 / DEC-OBJ-016 -- hover text of the incomplete indicator listing the missing criteria
  ///
  /// In en, this message translates to:
  /// **'Missing: {fields}'**
  String incompleteTooltip(String fields);

  /// RQ-OBJ-024 / DEC-OBJ-016 -- title of the missing-information panel
  ///
  /// In en, this message translates to:
  /// **'What this item is missing'**
  String get missingInfoTitle;

  /// RQ-OBJ-024 / DEC-OBJ-016 -- progress line of the missing-information panel
  ///
  /// In en, this message translates to:
  /// **'{met} of {total} pieces of information provided'**
  String missingInfoSummary(int met, int total);

  /// RQ-OBJ-023 / DEC-OBJ-016 -- proof document criterion
  ///
  /// In en, this message translates to:
  /// **'Proof document'**
  String get missingInfoProofDocument;

  /// RQ-OBJ-023 / DEC-OBJ-016 -- what counts as a proof document (RQ-DOS-001)
  ///
  /// In en, this message translates to:
  /// **'Invoice or certificate / appraisal'**
  String get missingInfoProofDocumentHint;

  /// RQ-OBJ-023 / DEC-OBJ-016 -- declared value criterion
  ///
  /// In en, this message translates to:
  /// **'Declared value'**
  String get missingInfoDeclaredValue;

  /// RQ-OBJ-023 / DEC-OBJ-016 -- what counts as a declared value (RQ-DOS-001)
  ///
  /// In en, this message translates to:
  /// **'Purchase price or replacement value'**
  String get missingInfoDeclaredValueHint;

  /// RQ-OBJ-024 / DEC-OBJ-016 -- semantic label of a met criterion
  ///
  /// In en, this message translates to:
  /// **'Provided'**
  String get missingInfoMet;

  /// RQ-OBJ-024 / DEC-OBJ-016 -- semantic label of a missing criterion
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get missingInfoMissing;

  /// RQ-OBJ-024 / DEC-OBJ-016 -- action opening the edit screen at the first missing criterion
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get missingInfoComplete;

  /// RQ-OBJ-022 / DEC-OBJ-014 -- snack bar after a confirmed deletion
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Item deleted} other{{count} items deleted}}'**
  String itemsDeletedMessage(int count);

  /// RQ-OBJ-022 / DEC-OBJ-014 -- undo action of the deletion snack bar
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// RQ-OBJ-022 / DEC-OBJ-012 -- snack bar when a deferred deletion failed (TASK-NFR-015)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The item could not be deleted} other{{count} items could not be deleted}}'**
  String itemsDeletionFailed(int count);

  /// RQ-OBJ-022 / RQ-OBJ-009 / DEC-OBJ-012 -- edit form saved after its item was deleted (TASK-NFR-015)
  ///
  /// In en, this message translates to:
  /// **'This item has been deleted. Your changes were not saved.'**
  String get itemFormItemDeleted;

  /// RQ-SCR-013 / DEC-SCR-013 -- dossier status filter chip
  ///
  /// In en, this message translates to:
  /// **'Dossier'**
  String get homeFilterDossier;

  /// RQ-SCR-013 / DEC-SCR-013 -- filter option: items not justified
  ///
  /// In en, this message translates to:
  /// **'Not justified'**
  String get dossierFilterNotJustified;

  /// RQ-SCR-013 / DEC-SCR-013 -- filter option: items showing the warranty indicator
  ///
  /// In en, this message translates to:
  /// **'Warranty alert'**
  String get dossierFilterWarranty;

  /// RQ-SCR-013 / DEC-SCR-013 -- filter option: items without declared value
  ///
  /// In en, this message translates to:
  /// **'Without value'**
  String get dossierFilterWithoutValue;

  /// RQ-SCR-013 / DEC-SCR-013 -- filter option: incomplete items
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get dossierFilterIncomplete;

  /// RQ-SCR-014 / DEC-SCR-017 -- saved searches chip and sheet title
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get savedSearchesTitle;

  /// RQ-SCR-014 / DEC-SCR-017 -- saves the current search text and filters
  ///
  /// In en, this message translates to:
  /// **'Save current view'**
  String get savedSearchesSaveCurrent;

  /// RQ-SCR-014 / DEC-SCR-017 -- empty saved searches list
  ///
  /// In en, this message translates to:
  /// **'No saved search yet.'**
  String get savedSearchesEmpty;

  /// RQ-SCR-014 / DEC-SCR-017 -- delete button tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete saved search'**
  String get savedSearchesDelete;

  /// RQ-SCR-014 / DEC-SCR-017 -- save dialog title
  ///
  /// In en, this message translates to:
  /// **'Save search'**
  String get savedSearchesSaveTitle;

  /// RQ-SCR-014 / DEC-SCR-015 -- saved search name field; an existing name is replaced
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get savedSearchesNameLabel;

  /// RQ-EXP-009 / DEC-SCR-018 -- overflow menu entry exporting the displayed items
  ///
  /// In en, this message translates to:
  /// **'Export displayed items'**
  String get homeExportDisplayed;

  /// RQ-SEL-006 / DEC-SEL-006 -- selection app bar menu of batch attribute edits
  ///
  /// In en, this message translates to:
  /// **'Edit selection'**
  String get selectionEditMenu;

  /// RQ-SEL-006 / DEC-SEL-006 -- menu entry and dialog title
  ///
  /// In en, this message translates to:
  /// **'Assign a room'**
  String get selectionAssignRoom;

  /// RQ-SEL-006 / DEC-SEL-006 -- menu entry and dialog title
  ///
  /// In en, this message translates to:
  /// **'Assign a category'**
  String get selectionAssignCategory;

  /// RQ-SEL-006 / DEC-SEL-006 -- menu entry and dialog title
  ///
  /// In en, this message translates to:
  /// **'Add a tag'**
  String get selectionAddTag;

  /// RQ-SEL-006 / DEC-SEL-006 -- confirm button of the batch assignment dialogs
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get selectionApply;

  /// RQ-SEL-006 / DEC-SEL-006 -- confirmation snackbar after a batch assignment
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item updated} other{{count} items updated}}'**
  String selectionItemsUpdated(int count);

  /// RQ-DET-007 / DEC-DET-006 -- tooltip of the previous item control
  ///
  /// In en, this message translates to:
  /// **'Previous item'**
  String get detailPreviousItem;

  /// RQ-DET-007 / DEC-DET-006 -- tooltip of the next item control
  ///
  /// In en, this message translates to:
  /// **'Next item'**
  String get detailNextItem;

  /// RQ-INV-001 / DEC-INV-005 -- overflow menu entry and start dialog title
  ///
  /// In en, this message translates to:
  /// **'Inventory a room'**
  String get roomInventoryMenu;

  /// RQ-INV-001 / DEC-INV-005 -- confirm button of the start dialog
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get roomInventoryStart;

  /// RQ-INV-001 / DEC-INV-005 -- tooltip of the room card button
  ///
  /// In en, this message translates to:
  /// **'Inventory this room'**
  String get roomInventoryCardAction;

  /// RQ-INV-001 / DEC-INV-002 -- item form title in inventory mode
  ///
  /// In en, this message translates to:
  /// **'Inventory: {room}'**
  String roomInventoryTitle(String room);

  /// RQ-INV-002 / DEC-INV-003 -- button saving the item and opening the next form
  ///
  /// In en, this message translates to:
  /// **'Save and next'**
  String get roomInventorySaveAndNext;

  /// RQ-INV-003 / DEC-INV-004 -- button ending the room inventory
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get roomInventoryFinish;

  /// RQ-INV-002 / DEC-INV-003 -- confirmation after Save and next
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String roomInventoryItemSaved(String name);

  /// RQ-INV-003 / DEC-INV-004 -- summary dialog title
  ///
  /// In en, this message translates to:
  /// **'Inventory of {room} finished'**
  String roomInventorySummaryTitle(String room);

  /// RQ-INV-003 / DEC-INV-004 -- number of saved items
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No item saved} =1{1 item saved} other{{count} items saved}}'**
  String roomInventorySummaryItems(int count);

  /// RQ-INV-003 / DEC-INV-004 -- number of incomplete items (RQ-OBJ-021)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None incomplete} =1{1 incomplete} other{{count} incomplete}}'**
  String roomInventorySummaryIncomplete(int count);

  /// RQ-INV-003 / DEC-INV-004 -- total declared value
  ///
  /// In en, this message translates to:
  /// **'Total value: {total}'**
  String roomInventorySummaryTotal(String total);

  /// RQ-MED-013 / DEC-MED-015
  ///
  /// In en, this message translates to:
  /// **'Add the shared files to'**
  String get sharedFilesTargetTitle;

  /// RQ-MED-013 / DEC-MED-015
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get sharedFilesNewItem;

  /// RQ-MED-013 / DEC-MED-015
  ///
  /// In en, this message translates to:
  /// **'Existing item'**
  String get sharedFilesExistingItem;

  /// RQ-MED-013 / DEC-MED-015
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get sharedFilesPickItemTitle;

  /// RQ-MED-013 / DEC-MED-015
  ///
  /// In en, this message translates to:
  /// **'Search items'**
  String get sharedFilesSearchHint;

  /// RQ-MED-013 / DEC-MED-015
  ///
  /// In en, this message translates to:
  /// **'No matching item'**
  String get sharedFilesNoItem;

  /// RQ-MED-013 / DEC-MED-016
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unsupported file ignored} other{{count} unsupported files ignored}}'**
  String externalFilesIgnored(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
