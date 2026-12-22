// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'KasaList';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCreate => 'Créer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonDiscard => 'Abandonner';

  @override
  String get commonKeepEditing => 'Continuer la saisie';

  @override
  String get commonClear => 'Effacer';

  @override
  String get commonNone => 'Aucun';

  @override
  String commonError(String details) {
    return 'Erreur : $details';
  }

  @override
  String get validationNameRequired => 'Le nom est obligatoire.';

  @override
  String get validationInvalidAmount =>
      'Saisissez un montant positif avec au plus 2 décimales.';

  @override
  String get validationPropertyKeyRequired =>
      'Le nom de la propriété est obligatoire.';

  @override
  String get validationDuplicatePropertyKey =>
      'Ce nom de propriété existe déjà.';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldCategory => 'Catégorie';

  @override
  String get fieldAcquisitionDate => 'Date d\'acquisition';

  @override
  String get fieldSerialNumber => 'Numéro de série';

  @override
  String get fieldBrand => 'Marque';

  @override
  String get fieldModel => 'Modèle';

  @override
  String get fieldPurchasePrice => 'Prix d\'achat';

  @override
  String get fieldReplacementValue => 'Valeur de remplacement';

  @override
  String get fieldPurchasePlace => 'Lieu d\'achat';

  @override
  String get fieldRoom => 'Pièce / emplacement';

  @override
  String get fieldCondition => 'État';

  @override
  String get fieldWarrantyEnd => 'Fin de garantie';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldTags => 'Tags';

  @override
  String get fieldMainPhoto => 'Photo principale';

  @override
  String get fieldCreatedAt => 'Date d\'ajout';

  @override
  String get conditionNew => 'Neuf';

  @override
  String get conditionVeryGood => 'Très bon état';

  @override
  String get conditionGood => 'Bon état';

  @override
  String get conditionFair => 'État correct';

  @override
  String get conditionPoor => 'Mauvais état';

  @override
  String get documentTypeInvoice => 'Facture';

  @override
  String get documentTypeWarranty => 'Garantie';

  @override
  String get documentTypeManual => 'Notice';

  @override
  String get documentTypeCertificate => 'Certificat / expertise';

  @override
  String get documentTypeOther => 'Autre';

  @override
  String get categoryElectronics => 'Électronique';

  @override
  String get categoryAppliances => 'Électroménager';

  @override
  String get categoryFurniture => 'Mobilier';

  @override
  String get categoryJewellery => 'Bijoux et montres';

  @override
  String get categoryArt => 'Art et objets de collection';

  @override
  String get categoryClothing => 'Vêtements et accessoires';

  @override
  String get categorySports => 'Sport et loisirs';

  @override
  String get categoryTools => 'Outillage et bricolage';

  @override
  String get categoryVehicles => 'Véhicules et vélos';

  @override
  String get categoryMusic => 'Instruments de musique';

  @override
  String get categoryKitchen => 'Cuisine et arts de la table';

  @override
  String get categoryOther => 'Autre';

  @override
  String get homeSearchHint => 'Rechercher un objet…';

  @override
  String get homeEmptyTitle => 'Votre inventaire est vide';

  @override
  String get homeEmptyBody =>
      'Photographiez vos biens de valeur et conservez leurs factures : en cas de vol ou de sinistre, vous pourrez prouver à votre assureur ce que vous possédiez.';

  @override
  String get homeEmptyAction => 'Ajouter mon premier objet';

  @override
  String get homeNoResults =>
      'Aucun objet ne correspond à la recherche ou aux filtres.';

  @override
  String get homeAddItem => 'Ajouter un objet';

  @override
  String get homeCancelSelection => 'Annuler la sélection';

  @override
  String get homeDeleteSelected => 'Supprimer la sélection';

  @override
  String get homeSelectBy => 'Sélectionner par…';

  @override
  String get homeManageTags => 'Gérer les tags';

  @override
  String get homeExportSelected => 'Exporter la sélection';

  @override
  String homeSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get homeAbout => 'À propos';

  @override
  String get homeSettings => 'Réglages';

  @override
  String get homeSort => 'Trier';

  @override
  String get homeSortAscending => 'Croissant';

  @override
  String get homeSortDescending => 'Décroissant';

  @override
  String get homeLayoutList => 'Vue liste';

  @override
  String get homeLayoutGrid => 'Vue grille';

  @override
  String homeSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets',
      one: '1 objet',
      zero: 'Aucun objet',
    );
    return '$_temp0 · total $total';
  }

  @override
  String get homeFilterClear => 'Effacer les filtres';

  @override
  String homeExportFailed(String details) {
    return 'Échec de l\'export : $details';
  }

  @override
  String get warrantyExpired => 'Garantie expirée';

  @override
  String get warrantyExpiring => 'Garantie bientôt expirée';

  @override
  String get aboutAttribution =>
      'Application entièrement générée par IA selon un processus d\'ingénierie reproductible défini par un humain -- démontrant que des résultats déterministes sont atteignables avec l\'IA générative logicielle.';

  @override
  String get backupReminderTitle => 'Pas de sauvegarde récente';

  @override
  String get backupReminderBody =>
      'Si cet appareil est perdu, votre inventaire l\'est aussi. Créez une sauvegarde chiffrée.';

  @override
  String get backupReminderAction => 'Sauvegarder';

  @override
  String get backupReminderLater => 'Plus tard';

  @override
  String deleteItemsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count objets ?',
      one: 'Supprimer l\'objet ?',
    );
    return '$_temp0';
  }

  @override
  String deleteItemsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ces $count objets, leurs photos et leurs documents seront définitivement supprimés.',
      one:
          'Cet objet, ses photos et ses documents seront définitivement supprimés.',
    );
    return '$_temp0';
  }

  @override
  String deleteMediaTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count fichiers ?',
      one: 'Supprimer ce fichier ?',
    );
    return '$_temp0';
  }

  @override
  String get deleteMediaBody =>
      'Les fichiers seront retirés de l\'objet lors de l\'enregistrement.';

  @override
  String get selectSheetAll => 'Tout sélectionner (objets affichés)';

  @override
  String get selectSheetByTag => 'Par tag';

  @override
  String get selectSheetByCategory => 'Par catégorie';

  @override
  String get selectSheetByRoom => 'Par pièce';

  @override
  String get selectSheetNoTags => 'Aucun tag disponible';

  @override
  String get selectSheetNoCategories => 'Aucune catégorie disponible';

  @override
  String get selectSheetNoRooms => 'Aucune pièce disponible';

  @override
  String get itemFormTitleCreate => 'Nouvel objet';

  @override
  String get itemFormTitleEdit => 'Modifier l\'objet';

  @override
  String get itemFormSectionPhotos => 'Photos';

  @override
  String get itemFormSectionIdentification => 'Identification';

  @override
  String get itemFormSectionPurchase => 'Achat et valeur';

  @override
  String get itemFormSectionLocation => 'Emplacement et tags';

  @override
  String get itemFormSectionDocuments => 'Documents';

  @override
  String get itemFormSectionCustom => 'Propriétés personnalisées';

  @override
  String get itemFormSectionNotes => 'Notes';

  @override
  String get itemFormGallery => 'Galerie';

  @override
  String get itemFormHintCustomKey => 'Nom de la propriété';

  @override
  String get itemFormHintCustomValue => 'Valeur';

  @override
  String get itemFormAddProperty => 'Ajouter une propriété';

  @override
  String get itemFormRemoveProperty => 'Supprimer la propriété';

  @override
  String get itemFormMainPhotoHint =>
      'Touchez pour ajouter la photo principale';

  @override
  String itemFormSaveError(String details) {
    return 'Enregistrement impossible : $details';
  }

  @override
  String get itemFormSaveFailed => 'L\'objet n\'a pas pu être enregistré.';

  @override
  String itemFormLoadError(String details) {
    return 'Impossible de charger l\'objet : $details';
  }

  @override
  String get itemFormFixErrors => 'Veuillez compléter les champs obligatoires.';

  @override
  String get itemFormDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get itemFormDiscardBody =>
      'Les modifications apportées à cet objet seront perdues.';

  @override
  String get itemFormClearDate => 'Effacer la date';

  @override
  String get itemFormSetAsMain => 'Définir comme photo principale';

  @override
  String get itemFormDocumentType => 'Type de document';

  @override
  String itemFormCopyName(String name) {
    return '$name (copie)';
  }

  @override
  String get itemFormRequiredHint => '* obligatoire';

  @override
  String get galleryPhotos => 'Photos';

  @override
  String get galleryDocuments => 'Documents';

  @override
  String get galleryAddPhoto => 'Ajouter une photo';

  @override
  String get galleryAddDocument => 'Ajouter un document';

  @override
  String get galleryDeleteSelected => 'Supprimer la sélection';

  @override
  String get galleryNoPhotos => 'Aucune photo supplémentaire';

  @override
  String get galleryNoDocuments => 'Aucun document';

  @override
  String get photoSourceTitle => 'Ajouter une photo';

  @override
  String get photoSourceCamera => 'Prendre une photo';

  @override
  String get photoSourceGallery => 'Choisir dans les fichiers';

  @override
  String get tagPickerNew => 'Nouveau tag…';

  @override
  String get tagNameLabel => 'Nom du tag';

  @override
  String get tagNameEmpty => 'Le nom du tag ne peut pas être vide.';

  @override
  String get tagNameDuplicate => 'Un tag porte déjà ce nom.';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get tagsEmpty => 'Aucun tag. Touchez + pour en créer un.';

  @override
  String get tagsCreate => 'Créer un tag';

  @override
  String get tagsRename => 'Renommer le tag';

  @override
  String get tagsDelete => 'Supprimer le tag';

  @override
  String tagsOperationFailed(String details) {
    return 'Échec de l\'opération : $details';
  }

  @override
  String tagsUsage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utilisé par $count objets',
      one: 'Utilisé par 1 objet',
      zero: 'Non utilisé',
    );
    return '$_temp0';
  }

  @override
  String get tagEditNewTitle => 'Nouveau tag';

  @override
  String get tagEditRenameTitle => 'Renommer le tag';

  @override
  String tagEditAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ce tag est utilisé par $count objets.',
      one: 'Ce tag est utilisé par 1 objet.',
    );
    return '$_temp0';
  }

  @override
  String get tagDeleteTitle => 'Supprimer le tag ?';

  @override
  String tagDeleteUnused(String name) {
    return 'Supprimer le tag « $name » ? Cette action est irréversible.';
  }

  @override
  String tagDeleteUsed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Supprimer « $name » le retirera de $count objets. Cette action est irréversible.',
      one:
          'Supprimer « $name » le retirera de 1 objet. Cette action est irréversible.',
    );
    return '$_temp0';
  }

  @override
  String exportFormatTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exporter $count objets',
      one: 'Exporter 1 objet',
    );
    return '$_temp0';
  }

  @override
  String get exportFormatPdf => 'Rapport PDF';

  @override
  String get exportFormatPdfDescription =>
      'Photos et toutes les propriétés, avec totaux';

  @override
  String get exportFormatZip => 'Archive ZIP';

  @override
  String get exportFormatZipDescription =>
      'Rapport PDF, toutes les photos et tous les documents';

  @override
  String get exportGenerating => 'Génération en cours…';

  @override
  String get exportReadyTitle => 'Export prêt';

  @override
  String get exportShare => 'Partager';

  @override
  String get exportSaveAs => 'Enregistrer sous…';

  @override
  String get exportOpen => 'Ouvrir';

  @override
  String exportSaved(String path) {
    return 'Enregistré dans $path';
  }

  @override
  String exportFailed(String details) {
    return 'Échec de l\'export : $details';
  }

  @override
  String get exportSaveDialogTitle => 'Enregistrer l\'export';

  @override
  String get exportShareSubject => 'KasaList -- inventaire des biens';

  @override
  String exportOpenFailed(String details) {
    return 'Impossible d\'ouvrir le fichier : $details';
  }

  @override
  String get detailDuplicate => 'Dupliquer';

  @override
  String get detailExport => 'Exporter';

  @override
  String get detailNotFound => 'Cet objet n\'existe plus.';

  @override
  String get detailSelectPrompt =>
      'Sélectionnez un objet pour afficher sa fiche.';

  @override
  String get detailNoDocuments => 'Aucun document';

  @override
  String viewerCounter(int index, int total) {
    return '$index / $total';
  }

  @override
  String get viewerPrevious => 'Photo précédente';

  @override
  String get viewerNext => 'Photo suivante';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSectionGeneral => 'Général';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du système';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsCurrency => 'Devise';

  @override
  String get settingsSectionOwner => 'Propriétaire (imprimé dans les rapports)';

  @override
  String get settingsOwnerName => 'Nom complet';

  @override
  String get settingsOwnerAddress => 'Adresse postale';

  @override
  String get settingsInsurerName => 'Assureur';

  @override
  String get settingsPolicyNumber => 'Numéro de contrat d\'assurance';

  @override
  String get settingsSectionSecurity => 'Sécurité';

  @override
  String get settingsAppLock => 'Verrouiller l\'application';

  @override
  String get settingsAppLockDescription =>
      'Exiger empreinte, visage ou code de l\'appareil à l\'ouverture';

  @override
  String get settingsAppLockUnsupported =>
      'Aucune authentification n\'est disponible sur cet appareil';

  @override
  String get settingsSectionBackup => 'Sauvegarde';

  @override
  String get settingsBackup => 'Sauvegarde et restauration';

  @override
  String settingsLastBackup(String date) {
    return 'Dernière sauvegarde : $date';
  }

  @override
  String get settingsNeverBackedUp => 'Aucune sauvegarde';

  @override
  String get lockTitle => 'KasaList est verrouillé';

  @override
  String get lockUnlock => 'Déverrouiller';

  @override
  String get lockReason => 'Déverrouillez votre inventaire';

  @override
  String get lockFailed => 'Échec de l\'authentification. Réessayez.';

  @override
  String get backupTitle => 'Sauvegarde et restauration';

  @override
  String get backupCreateTitle => 'Créer une sauvegarde';

  @override
  String get backupCreateBody =>
      'La sauvegarde contient tous vos objets, photos, documents et réglages, chiffrés avec un mot de passe. Conservez-la en lieu sûr hors de cet appareil (clé USB, stockage en ligne, e-mail).';

  @override
  String get backupPassword => 'Mot de passe';

  @override
  String get backupPasswordConfirm => 'Confirmer le mot de passe';

  @override
  String backupPasswordTooShort(int min) {
    return 'Au moins $min caractères.';
  }

  @override
  String get backupPasswordMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get backupPasswordWarning =>
      'Sans ce mot de passe, la sauvegarde ne pourra pas être restaurée.';

  @override
  String get backupCreate => 'Créer la sauvegarde';

  @override
  String get backupCreating => 'Création de la sauvegarde…';

  @override
  String get backupCreated => 'Sauvegarde créée';

  @override
  String get backupRestoreTitle => 'Restaurer une sauvegarde';

  @override
  String get backupRestoreBody =>
      'Remplacer toutes les données actuelles par le contenu d\'un fichier de sauvegarde.';

  @override
  String get backupChooseFile => 'Choisir un fichier de sauvegarde';

  @override
  String get backupRestore => 'Restaurer';

  @override
  String get backupRestoring => 'Restauration en cours…';

  @override
  String get backupRestoreConfirmTitle => 'Remplacer toutes les données ?';

  @override
  String get backupRestoreConfirmBody =>
      'Tous les objets, tags, photos et documents actuels seront remplacés par le contenu de la sauvegarde. Cette action est irréversible.';

  @override
  String get backupRestored => 'Sauvegarde restaurée';

  @override
  String get backupWrongPassword => 'Mot de passe incorrect.';

  @override
  String get backupInvalidFile =>
      'Ce fichier n\'est pas une sauvegarde KasaList valide ou il est endommagé.';

  @override
  String backupFailed(String details) {
    return 'Échec de l\'opération : $details';
  }

  @override
  String get pdfTitle => 'Inventaire des biens';

  @override
  String pdfGeneratedOn(String date) {
    return 'Généré le $date';
  }

  @override
  String get pdfOwner => 'Propriétaire';

  @override
  String get pdfAddress => 'Adresse';

  @override
  String get pdfInsurer => 'Assureur';

  @override
  String get pdfPolicyNumber => 'N° de contrat';

  @override
  String get pdfItemCount => 'Nombre d\'objets';

  @override
  String get pdfTotalValue => 'Valeur totale';

  @override
  String get pdfSummary => 'Récapitulatif';

  @override
  String get pdfColumnRoom => 'Pièce';

  @override
  String get pdfColumnAcquired => 'Acquis le';

  @override
  String get pdfColumnReplacement => 'Remplacement';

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
  String get pdfCoverSubtitle => 'Rapport destiné à l\'assureur';

  @override
  String get pdfPolicyholder => 'Assuré';

  @override
  String get pdfContract => 'Contrat d\'assurance';

  @override
  String get pdfAnnexCount => 'Factures annexées';

  @override
  String get pdfDeclaredValueNote =>
      'Valeur déclarée : valeur de remplacement, à défaut prix d\'achat.';

  @override
  String get pdfTableOfContents => 'Sommaire';

  @override
  String get pdfItemSheets => 'Fiches des biens';

  @override
  String pdfItemPosition(int index, int count) {
    return 'Bien $index sur $count';
  }

  @override
  String get pdfProperties => 'Caractéristiques';

  @override
  String get pdfDeclaredValue => 'Valeur déclarée';

  @override
  String get pdfRoomSummary => 'Valorisation par pièce';

  @override
  String get pdfNoRoom => 'Sans pièce';

  @override
  String get pdfSubtotal => 'Sous-total';

  @override
  String get pdfGrandTotal => 'Total général';

  @override
  String get pdfAnnexes => 'Annexes';

  @override
  String pdfAnnexCode(int number) {
    return 'A$number';
  }

  @override
  String pdfAnnexTitle(String code) {
    return 'Annexe $code';
  }

  @override
  String pdfAnnexEntry(String code, String document, String item) {
    return 'Annexe $code : $document ($item)';
  }

  @override
  String pdfDocumentAnnexReference(String file, String code, int page) {
    return '$file - Annexe $code, page $page';
  }

  @override
  String get pdfAnnexItem => 'Bien';

  @override
  String get pdfAnnexDocument => 'Document';

  @override
  String pdfAnnexDocumentPage(int page, int total) {
    return 'Page $page sur $total du document';
  }

  @override
  String get pdfAnnexUnreadable =>
      'Ce document n\'a pas pu être inclus dans le rapport.';

  @override
  String get exportNoItemsFound => 'Aucun objet à exporter.';

  @override
  String get exportNoFile => 'Aucun fichier n\'a encore été généré.';

  @override
  String itemFormImportFailed(String details) {
    return 'Impossible d\'ajouter le fichier : $details';
  }

  @override
  String get itemFormPhotoUnsupported =>
      'Ce fichier n\'est pas une image lisible.';

  @override
  String get itemFormReplaceMainPhoto => 'Remplacer la photo principale';

  @override
  String get commonMore => 'Plus d\'actions';

  @override
  String dossierGreeting(String name) {
    return 'Bonjour $name';
  }

  @override
  String get dossierGreetingAnonymous => 'Votre inventaire';

  @override
  String get dossierTitleComplete => 'Votre dossier est complet';

  @override
  String get dossierTitleInProgress => 'Votre dossier se construit';

  @override
  String dossierJustified(int justified, int total) {
    return '$justified sur $total biens justifiés';
  }

  @override
  String dossierRingSemantics(int percent) {
    return '$percent % des biens sont justifiés';
  }

  @override
  String dossierRingPercent(int percent) {
    return '$percent %';
  }

  @override
  String dossierNextDocument(String name) {
    return 'Ajoutez un justificatif pour « $name »';
  }

  @override
  String dossierNextValue(String name) {
    return 'Indiquez la valeur de « $name »';
  }

  @override
  String dossierNextBoth(String name) {
    return 'Ajoutez un justificatif et la valeur de « $name »';
  }

  @override
  String get dossierNextHint => 'Facture ou certificat, et un prix';

  @override
  String get dossierAllJustified =>
      'Chaque bien a son justificatif et sa valeur.';

  @override
  String dossierWarrantyEndsIn(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
      zero: 'moins d\'un jour',
    );
    return '$name : garantie terminée dans $_temp0';
  }

  @override
  String dossierWarrantyEndedAgo(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'depuis $days jours',
      one: 'depuis 1 jour',
      zero: 'aujourd\'hui',
    );
    return '$name : garantie terminée $_temp0';
  }

  @override
  String get dossierByRoom => 'Par pièce';

  @override
  String dossierRoomCard(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count biens',
      one: '1 bien',
    );
    return '$_temp0 · $total';
  }

  @override
  String get dossierAllItems => 'Tous les biens';

  @override
  String get recognitionReviewTitle => 'Valeurs reconnues';

  @override
  String get recognitionReviewLanguage => 'Langue du document';

  @override
  String recognitionReviewCurrentValue(String value) {
    return 'Actuel : $value';
  }

  @override
  String get recognitionReviewApply => 'Appliquer';

  @override
  String get recognitionNoValueFound => 'Aucune valeur trouvée';

  @override
  String get recognitionInProgress => 'Reconnaissance en cours…';

  @override
  String get recognitionLanguageEnglish => 'Anglais';

  @override
  String get recognitionLanguageFrench => 'Français';

  @override
  String get recognitionLanguageApplication => 'Langue de l\'application';

  @override
  String get recognitionRecogniseDocument => 'Reconnaître le texte';

  @override
  String get recognitionRecognisePhoto => 'Reconnaître le texte d\'une photo';

  @override
  String get recognitionReadBarcode => 'Lire un code-barres';

  @override
  String get settingsRecognitionLanguage => 'Langue de reconnaissance';

  @override
  String get incompleteLabel => 'Incomplet';

  @override
  String incompleteCount(int met, int total) {
    return '$met/$total';
  }

  @override
  String incompleteTooltip(String fields) {
    return 'Manquant : $fields';
  }

  @override
  String get missingInfoTitle => 'Ce qu\'il manque à cet objet';

  @override
  String missingInfoSummary(int met, int total) {
    return '$met informations sur $total renseignées';
  }

  @override
  String get missingInfoProofDocument => 'Justificatif';

  @override
  String get missingInfoProofDocumentHint =>
      'Facture ou certificat / expertise';

  @override
  String get missingInfoDeclaredValue => 'Valeur déclarée';

  @override
  String get missingInfoDeclaredValueHint =>
      'Prix d\'achat ou valeur de remplacement';

  @override
  String get missingInfoMet => 'Renseigné';

  @override
  String get missingInfoMissing => 'Manquant';

  @override
  String get missingInfoComplete => 'Compléter';

  @override
  String itemsDeletedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets supprimés',
      one: 'Objet supprimé',
    );
    return '$_temp0';
  }

  @override
  String get commonUndo => 'Annuler';

  @override
  String itemsDeletionFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets n\'ont pas pu être supprimés',
      one: 'L\'objet n\'a pas pu être supprimé',
    );
    return '$_temp0';
  }

  @override
  String get itemFormItemDeleted =>
      'Cet objet a été supprimé. Vos modifications n\'ont pas été enregistrées.';

  @override
  String get homeFilterDossier => 'Dossier';

  @override
  String get dossierFilterNotJustified => 'Non justifié';

  @override
  String get dossierFilterWarranty => 'Alerte garantie';

  @override
  String get dossierFilterWithoutValue => 'Sans valeur';

  @override
  String get dossierFilterIncomplete => 'Incomplet';

  @override
  String get savedSearchesTitle => 'Recherches enregistrées';

  @override
  String get savedSearchesSaveCurrent => 'Enregistrer la vue actuelle';

  @override
  String get savedSearchesEmpty => 'Aucune recherche enregistrée.';

  @override
  String get savedSearchesDelete => 'Supprimer la recherche enregistrée';

  @override
  String get savedSearchesSaveTitle => 'Enregistrer la recherche';

  @override
  String get savedSearchesNameLabel => 'Nom';

  @override
  String get homeExportDisplayed => 'Exporter les objets affichés';

  @override
  String get selectionEditMenu => 'Modifier la sélection';

  @override
  String get selectionAssignRoom => 'Attribuer une pièce';

  @override
  String get selectionAssignCategory => 'Attribuer une catégorie';

  @override
  String get selectionAddTag => 'Ajouter un tag';

  @override
  String get selectionApply => 'Appliquer';

  @override
  String selectionItemsUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets modifiés',
      one: '1 objet modifié',
    );
    return '$_temp0';
  }

  @override
  String get detailPreviousItem => 'Objet précédent';

  @override
  String get detailNextItem => 'Objet suivant';

  @override
  String get roomInventoryMenu => 'Inventorier une pièce';

  @override
  String get roomInventoryStart => 'Commencer';

  @override
  String get roomInventoryCardAction => 'Inventorier cette pièce';

  @override
  String roomInventoryTitle(String room) {
    return 'Inventaire : $room';
  }

  @override
  String get roomInventorySaveAndNext => 'Enregistrer et suivant';

  @override
  String get roomInventoryFinish => 'Terminer';

  @override
  String roomInventoryItemSaved(String name) {
    return '$name enregistré';
  }

  @override
  String roomInventorySummaryTitle(String room) {
    return 'Inventaire de $room terminé';
  }

  @override
  String roomInventorySummaryItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets enregistrés',
      one: '1 objet enregistré',
      zero: 'Aucun objet enregistré',
    );
    return '$_temp0';
  }

  @override
  String roomInventorySummaryIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplets',
      one: '1 incomplet',
      zero: 'Aucun incomplet',
    );
    return '$_temp0';
  }

  @override
  String roomInventorySummaryTotal(String total) {
    return 'Valeur totale : $total';
  }

  @override
  String get sharedFilesTargetTitle => 'Ajouter les fichiers partagés à';

  @override
  String get sharedFilesNewItem => 'Nouvel objet';

  @override
  String get sharedFilesExistingItem => 'Objet existant';

  @override
  String get sharedFilesPickItemTitle => 'Choisir un objet';

  @override
  String get sharedFilesSearchHint => 'Rechercher un objet';

  @override
  String get sharedFilesNoItem => 'Aucun objet correspondant';

  @override
  String externalFilesIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers non pris en charge ignorés',
      one: '1 fichier non pris en charge ignoré',
    );
    return '$_temp0';
  }
}
