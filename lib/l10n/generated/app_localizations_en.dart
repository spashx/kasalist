// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'KasaList';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDone => 'Done';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get commonKeepEditing => 'Keep editing';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonNone => 'None';

  @override
  String commonError(String details) {
    return 'Error: $details';
  }

  @override
  String get validationNameRequired => 'Name is required.';

  @override
  String get validationInvalidAmount =>
      'Enter a positive amount with at most 2 decimals.';

  @override
  String get validationPropertyKeyRequired => 'Property name is required.';

  @override
  String get validationDuplicatePropertyKey =>
      'This property name already exists.';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldAcquisitionDate => 'Acquisition date';

  @override
  String get fieldSerialNumber => 'Serial number';

  @override
  String get fieldBrand => 'Brand';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldPurchasePrice => 'Purchase price';

  @override
  String get fieldReplacementValue => 'Replacement value';

  @override
  String get fieldPurchasePlace => 'Place of purchase';

  @override
  String get fieldRoom => 'Room / location';

  @override
  String get fieldCondition => 'Condition';

  @override
  String get fieldWarrantyEnd => 'Warranty end date';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldTags => 'Tags';

  @override
  String get fieldMainPhoto => 'Main photo';

  @override
  String get fieldCreatedAt => 'Date added';

  @override
  String get conditionNew => 'New';

  @override
  String get conditionVeryGood => 'Very good';

  @override
  String get conditionGood => 'Good';

  @override
  String get conditionFair => 'Fair';

  @override
  String get conditionPoor => 'Poor';

  @override
  String get documentTypeInvoice => 'Invoice';

  @override
  String get documentTypeWarranty => 'Warranty';

  @override
  String get documentTypeManual => 'User manual';

  @override
  String get documentTypeCertificate => 'Certificate / appraisal';

  @override
  String get documentTypeOther => 'Other';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get categoryAppliances => 'Household appliances';

  @override
  String get categoryFurniture => 'Furniture';

  @override
  String get categoryJewellery => 'Jewellery and watches';

  @override
  String get categoryArt => 'Art and collectibles';

  @override
  String get categoryClothing => 'Clothing and accessories';

  @override
  String get categorySports => 'Sports and leisure';

  @override
  String get categoryTools => 'Tools and DIY';

  @override
  String get categoryVehicles => 'Vehicles and bikes';

  @override
  String get categoryMusic => 'Musical instruments';

  @override
  String get categoryKitchen => 'Kitchenware and tableware';

  @override
  String get categoryOther => 'Other';

  @override
  String get homeSearchHint => 'Search items…';

  @override
  String get homeEmptyTitle => 'Your inventory is empty';

  @override
  String get homeEmptyBody =>
      'Photograph your valuables and keep their invoices: if they are stolen or damaged, you can prove to your insurer what you owned.';

  @override
  String get homeEmptyAction => 'Add my first item';

  @override
  String get homeNoResults => 'No items match your search or filters.';

  @override
  String get homeAddItem => 'Add item';

  @override
  String get homeCancelSelection => 'Cancel selection';

  @override
  String get homeDeleteSelected => 'Delete selected';

  @override
  String get homeSelectBy => 'Select by…';

  @override
  String get homeManageTags => 'Manage tags';

  @override
  String get homeExportSelected => 'Export selected';

  @override
  String homeSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get homeAbout => 'About';

  @override
  String get homeSettings => 'Settings';

  @override
  String get homeSort => 'Sort';

  @override
  String get homeSortAscending => 'Ascending';

  @override
  String get homeSortDescending => 'Descending';

  @override
  String get homeLayoutList => 'List view';

  @override
  String get homeLayoutGrid => 'Grid view';

  @override
  String homeSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0 · total $total';
  }

  @override
  String get homeFilterClear => 'Clear filters';

  @override
  String homeExportFailed(String details) {
    return 'Export failed: $details';
  }

  @override
  String get warrantyExpired => 'Warranty expired';

  @override
  String get warrantyExpiring => 'Warranty ends soon';

  @override
  String get aboutAttribution =>
      'Entirely generated by AI following a reproducible, human-defined engineering process -- demonstrating that deterministic results are achievable with Software Generative AI.';

  @override
  String get backupReminderTitle => 'No recent backup';

  @override
  String get backupReminderBody =>
      'If this device is lost, your inventory is lost with it. Create an encrypted backup.';

  @override
  String get backupReminderAction => 'Back up now';

  @override
  String get backupReminderLater => 'Later';

  @override
  String deleteItemsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count items?',
      one: 'Delete item?',
    );
    return '$_temp0';
  }

  @override
  String deleteItemsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'These $count items and their photos and documents will be permanently deleted.',
      one:
          'This item and its photos and documents will be permanently deleted.',
    );
    return '$_temp0';
  }

  @override
  String deleteMediaTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count files?',
      one: 'Delete this file?',
    );
    return '$_temp0';
  }

  @override
  String get deleteMediaBody =>
      'The files will be removed from the item when you save it.';

  @override
  String get selectSheetAll => 'Select all displayed';

  @override
  String get selectSheetByTag => 'By tag';

  @override
  String get selectSheetByCategory => 'By category';

  @override
  String get selectSheetByRoom => 'By room';

  @override
  String get selectSheetNoTags => 'No tags available';

  @override
  String get selectSheetNoCategories => 'No categories available';

  @override
  String get selectSheetNoRooms => 'No rooms available';

  @override
  String get itemFormTitleCreate => 'New item';

  @override
  String get itemFormTitleEdit => 'Edit item';

  @override
  String get itemFormSectionPhotos => 'Photos';

  @override
  String get itemFormSectionIdentification => 'Identification';

  @override
  String get itemFormSectionPurchase => 'Purchase and value';

  @override
  String get itemFormSectionLocation => 'Location and tags';

  @override
  String get itemFormSectionDocuments => 'Documents';

  @override
  String get itemFormSectionCustom => 'Custom properties';

  @override
  String get itemFormSectionNotes => 'Notes';

  @override
  String get itemFormGallery => 'Media gallery';

  @override
  String get itemFormHintCustomKey => 'Property name';

  @override
  String get itemFormHintCustomValue => 'Value';

  @override
  String get itemFormAddProperty => 'Add property';

  @override
  String get itemFormRemoveProperty => 'Remove property';

  @override
  String get itemFormMainPhotoHint => 'Tap to add the main photo';

  @override
  String itemFormSaveError(String details) {
    return 'Could not save: $details';
  }

  @override
  String get itemFormSaveFailed => 'The item could not be saved.';

  @override
  String itemFormLoadError(String details) {
    return 'Could not load the item: $details';
  }

  @override
  String get itemFormFixErrors => 'Please complete the required fields.';

  @override
  String get itemFormDiscardTitle => 'Discard changes?';

  @override
  String get itemFormDiscardBody => 'Your changes to this item will be lost.';

  @override
  String get itemFormClearDate => 'Clear date';

  @override
  String get itemFormSetAsMain => 'Set as main photo';

  @override
  String get itemFormDocumentType => 'Document type';

  @override
  String itemFormCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get itemFormRequiredHint => '* required';

  @override
  String get galleryPhotos => 'Photos';

  @override
  String get galleryDocuments => 'Documents';

  @override
  String get galleryAddPhoto => 'Add photo';

  @override
  String get galleryAddDocument => 'Add document';

  @override
  String get galleryDeleteSelected => 'Delete selected';

  @override
  String get galleryNoPhotos => 'No additional photos';

  @override
  String get galleryNoDocuments => 'No documents';

  @override
  String get photoSourceTitle => 'Add photo';

  @override
  String get photoSourceCamera => 'Take a photo';

  @override
  String get photoSourceGallery => 'Choose from files';

  @override
  String get tagPickerNew => 'New tag…';

  @override
  String get tagNameLabel => 'Tag name';

  @override
  String get tagNameEmpty => 'Tag name cannot be empty.';

  @override
  String get tagNameDuplicate => 'A tag with this name already exists.';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get tagsEmpty => 'No tags yet. Tap + to create one.';

  @override
  String get tagsCreate => 'Create tag';

  @override
  String get tagsRename => 'Rename tag';

  @override
  String get tagsDelete => 'Delete tag';

  @override
  String tagsOperationFailed(String details) {
    return 'Operation failed: $details';
  }

  @override
  String tagsUsage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used by $count items',
      one: 'Used by 1 item',
      zero: 'Not used',
    );
    return '$_temp0';
  }

  @override
  String get tagEditNewTitle => 'New tag';

  @override
  String get tagEditRenameTitle => 'Rename tag';

  @override
  String tagEditAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This tag is used by $count items.',
      one: 'This tag is used by 1 item.',
    );
    return '$_temp0';
  }

  @override
  String get tagDeleteTitle => 'Delete tag?';

  @override
  String tagDeleteUnused(String name) {
    return 'Delete the tag “$name”? This cannot be undone.';
  }

  @override
  String tagDeleteUsed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Deleting “$name” will remove it from $count items. This cannot be undone.',
      one:
          'Deleting “$name” will remove it from 1 item. This cannot be undone.',
    );
    return '$_temp0';
  }

  @override
  String exportFormatTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export $count items',
      one: 'Export 1 item',
    );
    return '$_temp0';
  }

  @override
  String get exportFormatPdf => 'PDF report';

  @override
  String get exportFormatPdfDescription =>
      'Photos and all properties, with totals';

  @override
  String get exportFormatZip => 'ZIP archive';

  @override
  String get exportFormatZipDescription =>
      'PDF report plus all photos and documents';

  @override
  String get exportGenerating => 'Generating…';

  @override
  String get exportReadyTitle => 'Export ready';

  @override
  String get exportShare => 'Share';

  @override
  String get exportSaveAs => 'Save as…';

  @override
  String get exportOpen => 'Open';

  @override
  String exportSaved(String path) {
    return 'Saved to $path';
  }

  @override
  String exportFailed(String details) {
    return 'Export failed: $details';
  }

  @override
  String get exportSaveDialogTitle => 'Save export';

  @override
  String get exportShareSubject => 'KasaList -- asset inventory';

  @override
  String exportOpenFailed(String details) {
    return 'Could not open the file: $details';
  }

  @override
  String get detailDuplicate => 'Duplicate';

  @override
  String get detailExport => 'Export';

  @override
  String get detailNotFound => 'This item no longer exists.';

  @override
  String get detailSelectPrompt => 'Select an item to see its details.';

  @override
  String get detailNoDocuments => 'No documents';

  @override
  String viewerCounter(int index, int total) {
    return '$index / $total';
  }

  @override
  String get viewerPrevious => 'Previous photo';

  @override
  String get viewerNext => 'Next photo';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsSectionOwner => 'Owner information (printed in reports)';

  @override
  String get settingsOwnerName => 'Full name';

  @override
  String get settingsOwnerAddress => 'Postal address';

  @override
  String get settingsInsurerName => 'Insurer';

  @override
  String get settingsPolicyNumber => 'Insurance policy number';

  @override
  String get settingsSectionSecurity => 'Security';

  @override
  String get settingsAppLock => 'Lock the app';

  @override
  String get settingsAppLockDescription =>
      'Require fingerprint, face or device PIN to open the app';

  @override
  String get settingsAppLockUnsupported =>
      'No device authentication is available on this device';

  @override
  String get settingsSectionBackup => 'Backup';

  @override
  String get settingsBackup => 'Backup and restore';

  @override
  String settingsLastBackup(String date) {
    return 'Last backup: $date';
  }

  @override
  String get settingsNeverBackedUp => 'No backup yet';

  @override
  String get lockTitle => 'KasaList is locked';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockReason => 'Unlock your inventory';

  @override
  String get lockFailed => 'Authentication failed. Try again.';

  @override
  String get backupTitle => 'Backup and restore';

  @override
  String get backupCreateTitle => 'Create a backup';

  @override
  String get backupCreateBody =>
      'The backup contains all your items, photos, documents and settings, encrypted with a password. Keep it somewhere safe outside this device (USB key, cloud drive, e-mail).';

  @override
  String get backupPassword => 'Password';

  @override
  String get backupPasswordConfirm => 'Confirm password';

  @override
  String backupPasswordTooShort(int min) {
    return 'At least $min characters.';
  }

  @override
  String get backupPasswordMismatch => 'Passwords do not match.';

  @override
  String get backupPasswordWarning =>
      'Without this password the backup cannot be restored.';

  @override
  String get backupCreate => 'Create backup';

  @override
  String get backupCreating => 'Creating backup…';

  @override
  String get backupCreated => 'Backup created';

  @override
  String get backupRestoreTitle => 'Restore a backup';

  @override
  String get backupRestoreBody =>
      'Replace all current data with the content of a backup file.';

  @override
  String get backupChooseFile => 'Choose a backup file';

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupRestoring => 'Restoring…';

  @override
  String get backupRestoreConfirmTitle => 'Replace all data?';

  @override
  String get backupRestoreConfirmBody =>
      'All current items, tags, photos and documents will be replaced by the content of the backup. This cannot be undone.';

  @override
  String get backupRestored => 'Backup restored';

  @override
  String get backupWrongPassword => 'Wrong password.';

  @override
  String get backupInvalidFile =>
      'This file is not a valid KasaList backup or it is damaged.';

  @override
  String backupFailed(String details) {
    return 'Operation failed: $details';
  }

  @override
  String get pdfTitle => 'Asset inventory';

  @override
  String pdfGeneratedOn(String date) {
    return 'Generated on $date';
  }

  @override
  String get pdfOwner => 'Owner';

  @override
  String get pdfAddress => 'Address';

  @override
  String get pdfInsurer => 'Insurer';

  @override
  String get pdfPolicyNumber => 'Policy number';

  @override
  String get pdfItemCount => 'Number of items';

  @override
  String get pdfTotalValue => 'Total value';

  @override
  String get pdfSummary => 'Summary';

  @override
  String get pdfColumnRoom => 'Room';

  @override
  String get pdfColumnAcquired => 'Acquired';

  @override
  String get pdfColumnReplacement => 'Replacement';

  @override
  String get pdfTotal => 'Total';

  @override
  String pdfPage(int page, int total) {
    return 'Page $page / $total';
  }

  @override
  String get pdfPhotos => 'Photos';

  @override
  String get pdfDocuments => 'Documents';

  @override
  String get pdfCoverSubtitle => 'Report for the insurer';

  @override
  String get pdfPolicyholder => 'Policyholder';

  @override
  String get pdfContract => 'Insurance contract';

  @override
  String get pdfAnnexCount => 'Annexed invoices';

  @override
  String get pdfDeclaredValueNote =>
      'Declared value: replacement value, otherwise purchase price.';

  @override
  String get pdfTableOfContents => 'Contents';

  @override
  String get pdfItemSheets => 'Item sheets';

  @override
  String pdfItemPosition(int index, int count) {
    return 'Item $index of $count';
  }

  @override
  String get pdfProperties => 'Properties';

  @override
  String get pdfDeclaredValue => 'Declared value';

  @override
  String get pdfRoomSummary => 'Valuation by room';

  @override
  String get pdfNoRoom => 'No room';

  @override
  String get pdfSubtotal => 'Subtotal';

  @override
  String get pdfGrandTotal => 'Grand total';

  @override
  String get pdfAnnexes => 'Annexes';

  @override
  String pdfAnnexCode(int number) {
    return 'A$number';
  }

  @override
  String pdfAnnexTitle(String code) {
    return 'Annex $code';
  }

  @override
  String pdfAnnexEntry(String code, String document, String item) {
    return 'Annex $code: $document ($item)';
  }

  @override
  String pdfDocumentAnnexReference(String file, String code, int page) {
    return '$file - Annex $code, page $page';
  }

  @override
  String get pdfAnnexItem => 'Item';

  @override
  String get pdfAnnexDocument => 'Document';

  @override
  String pdfAnnexDocumentPage(int page, int total) {
    return 'Document page $page of $total';
  }

  @override
  String get pdfAnnexUnreadable =>
      'This document could not be included in the report.';

  @override
  String get exportNoItemsFound => 'No items found for the export.';

  @override
  String get exportNoFile => 'No file has been generated yet.';

  @override
  String itemFormImportFailed(String details) {
    return 'Could not add the file: $details';
  }

  @override
  String get itemFormPhotoUnsupported => 'This file is not a readable image.';

  @override
  String get itemFormReplaceMainPhoto => 'Replace main photo';

  @override
  String get commonMore => 'More actions';

  @override
  String dossierGreeting(String name) {
    return 'Hello $name';
  }

  @override
  String get dossierGreetingAnonymous => 'Your inventory';

  @override
  String get dossierTitleComplete => 'Your dossier is complete';

  @override
  String get dossierTitleInProgress => 'Your dossier is taking shape';

  @override
  String dossierJustified(int justified, int total) {
    return '$justified of $total items justified';
  }

  @override
  String dossierRingSemantics(int percent) {
    return '$percent percent of the items are justified';
  }

  @override
  String dossierRingPercent(int percent) {
    return '$percent %';
  }

  @override
  String dossierNextDocument(String name) {
    return 'Add a proof for “$name”';
  }

  @override
  String dossierNextValue(String name) {
    return 'Enter the value of “$name”';
  }

  @override
  String dossierNextBoth(String name) {
    return 'Add a proof and the value of “$name”';
  }

  @override
  String get dossierNextHint => 'Invoice or certificate, and a price';

  @override
  String get dossierAllJustified => 'Every item has its proof and value.';

  @override
  String dossierWarrantyEndsIn(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'less than a day',
    );
    return '$name: warranty ends in $_temp0';
  }

  @override
  String dossierWarrantyEndedAgo(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
      zero: 'today',
    );
    return '$name: warranty ended $_temp0';
  }

  @override
  String get dossierByRoom => 'By room';

  @override
  String dossierRoomCard(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $total';
  }

  @override
  String get dossierAllItems => 'All items';

  @override
  String get recognitionReviewTitle => 'Recognised values';

  @override
  String get recognitionReviewLanguage => 'Document language';

  @override
  String recognitionReviewCurrentValue(String value) {
    return 'Current: $value';
  }

  @override
  String get recognitionReviewApply => 'Apply';

  @override
  String get recognitionNoValueFound => 'No value found';

  @override
  String get recognitionInProgress => 'Recognition in progress…';

  @override
  String get recognitionLanguageEnglish => 'English';

  @override
  String get recognitionLanguageFrench => 'French';

  @override
  String get recognitionLanguageApplication => 'Application language';

  @override
  String get recognitionRecogniseDocument => 'Recognise text';

  @override
  String get recognitionRecognisePhoto => 'Recognise text on a photo';

  @override
  String get recognitionReadBarcode => 'Read a barcode';

  @override
  String get settingsRecognitionLanguage => 'Recognition language';

  @override
  String get incompleteLabel => 'Incomplete';

  @override
  String incompleteCount(int met, int total) {
    return '$met/$total';
  }

  @override
  String incompleteTooltip(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get missingInfoTitle => 'What this item is missing';

  @override
  String missingInfoSummary(int met, int total) {
    return '$met of $total pieces of information provided';
  }

  @override
  String get missingInfoProofDocument => 'Proof document';

  @override
  String get missingInfoProofDocumentHint =>
      'Invoice or certificate / appraisal';

  @override
  String get missingInfoDeclaredValue => 'Declared value';

  @override
  String get missingInfoDeclaredValueHint =>
      'Purchase price or replacement value';

  @override
  String get missingInfoMet => 'Provided';

  @override
  String get missingInfoMissing => 'Missing';

  @override
  String get missingInfoComplete => 'Complete';

  @override
  String itemsDeletedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items deleted',
      one: 'Item deleted',
    );
    return '$_temp0';
  }

  @override
  String get commonUndo => 'Undo';

  @override
  String itemsDeletionFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items could not be deleted',
      one: 'The item could not be deleted',
    );
    return '$_temp0';
  }

  @override
  String get itemFormItemDeleted =>
      'This item has been deleted. Your changes were not saved.';

  @override
  String get homeFilterDossier => 'Dossier';

  @override
  String get dossierFilterNotJustified => 'Not justified';

  @override
  String get dossierFilterWarranty => 'Warranty alert';

  @override
  String get dossierFilterWithoutValue => 'Without value';

  @override
  String get dossierFilterIncomplete => 'Incomplete';

  @override
  String get savedSearchesTitle => 'Saved searches';

  @override
  String get savedSearchesSaveCurrent => 'Save current view';

  @override
  String get savedSearchesEmpty => 'No saved search yet.';

  @override
  String get savedSearchesDelete => 'Delete saved search';

  @override
  String get savedSearchesSaveTitle => 'Save search';

  @override
  String get savedSearchesNameLabel => 'Name';

  @override
  String get homeExportDisplayed => 'Export displayed items';

  @override
  String get selectionEditMenu => 'Edit selection';

  @override
  String get selectionAssignRoom => 'Assign a room';

  @override
  String get selectionAssignCategory => 'Assign a category';

  @override
  String get selectionAddTag => 'Add a tag';

  @override
  String get selectionApply => 'Apply';

  @override
  String selectionItemsUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items updated',
      one: '1 item updated',
    );
    return '$_temp0';
  }

  @override
  String get detailPreviousItem => 'Previous item';

  @override
  String get detailNextItem => 'Next item';

  @override
  String get roomInventoryMenu => 'Inventory a room';

  @override
  String get roomInventoryStart => 'Start';

  @override
  String get roomInventoryCardAction => 'Inventory this room';

  @override
  String roomInventoryTitle(String room) {
    return 'Inventory: $room';
  }

  @override
  String get roomInventorySaveAndNext => 'Save and next';

  @override
  String get roomInventoryFinish => 'Finish';

  @override
  String roomInventoryItemSaved(String name) {
    return '$name saved';
  }

  @override
  String roomInventorySummaryTitle(String room) {
    return 'Inventory of $room finished';
  }

  @override
  String roomInventorySummaryItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items saved',
      one: '1 item saved',
      zero: 'No item saved',
    );
    return '$_temp0';
  }

  @override
  String roomInventorySummaryIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplete',
      one: '1 incomplete',
      zero: 'None incomplete',
    );
    return '$_temp0';
  }

  @override
  String roomInventorySummaryTotal(String total) {
    return 'Total value: $total';
  }

  @override
  String get sharedFilesTargetTitle => 'Add the shared files to';

  @override
  String get sharedFilesNewItem => 'New item';

  @override
  String get sharedFilesExistingItem => 'Existing item';

  @override
  String get sharedFilesPickItemTitle => 'Choose an item';

  @override
  String get sharedFilesSearchHint => 'Search items';

  @override
  String get sharedFilesNoItem => 'No matching item';

  @override
  String externalFilesIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsupported files ignored',
      one: '1 unsupported file ignored',
    );
    return '$_temp0';
  }
}
