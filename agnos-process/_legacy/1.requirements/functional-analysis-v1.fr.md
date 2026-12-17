# Flutins — Analyse fonctionnelle et UX

> Base : code source de `flutins-main` (lecture statique uniquement).
> **Limite :** l'application n'a pas été exécutée (Flutter absent de l'environnement). Les points marqués *(à confirmer)* sont déduits du code et doivent être vérifiés à l'exécution.

---

## 1. Inventaire fonctionnel existant

### 1.1 Navigation (5 routes, `core/router/router.dart`)
| Route | Écran | Accès |
|---|---|---|
| `/` | Accueil (liste) | démarrage |
| `/item/new` | Formulaire création | FAB « + » |
| `/item/:id` | Formulaire édition | tap sur un objet |
| `/tags` | Gestion des tags | icône AppBar |
| `/export` | Résultat export | automatique après génération PDF |

Pas de menu, pas de tiroir de navigation, pas d'écran de réglages, pas d'écran de consultation (fiche détail) : le tap ouvre directement l'édition.

### 1.2 Modèle de données
- **Item** : `name`*, `category`* (texte libre), `acquisitionDate`*, `serialNumber`, `tagIds`, `customProperties` (Map clé→valeur), `mediaAttachments`, `createdAt`, `updatedAt`.
- **MediaAttachment** : `type` (photo|document), `fileName`, `filePath`, `isMainPhoto`.
- **Tag** : `id`, `name` (pas de contrainte d'unicité, pas de couleur).
- Aucune notion de : prix d'achat, valeur estimée, devise, marque/modèle, pièce/localisation, garantie, état, notes libres.

### 1.3 Accueil (`presentation/home/home_screen.dart`)
- Liste `ListTile` : vignette 48 px (photo principale) + nom + catégorie.
- Barre de recherche plein texte (nom, catégorie, n° série, clés/valeurs perso, noms de tags).
- FAB « Ajouter ».
- AppBar : Tags, À propos.
- Appui long → mode sélection : compteur, Annuler, Exporter (PDF), Supprimer, « Sélectionner par » (tout / par tag / par catégorie).
- États vides : texte simple.

### 1.4 Formulaire objet (`presentation/item_form/item_form_screen.dart`)
Un seul long formulaire scrollable, création et édition identiques :
Nom → Catégorie → Date → N° série → Photo principale → Galerie (photos + documents, mode édition avec cases à cocher) → Tags (FilterChips + « Nouveau tag ») → Propriétés perso (lignes clé/valeur) → bouton Enregistrer en bas.

### 1.5 Médias
- Photo : feuille « Prendre une photo / Galerie » (caméra masquée si absente), un seul fichier à la fois.
- Document : sélecteur de fichiers, un seul fichier, tous types.
- Fichiers copiés dans `<Documents applicatif>/media/<itemId>/`.

### 1.6 Tags (`presentation/tag_management/`)
Liste, créer, renommer (affiche le nb d'objets impactés), supprimer (idem, avec confirmation).

### 1.7 Export
Sélection → icône partage → génération PDF immédiate (page de garde + 1 page/objet) → écran Export affichant le chemin → boutons « Export ZIP » (PDF + médias, dialogue d'enregistrement) et « Partager ».

### 1.8 À propos
`showAboutDialog` standard : nom, version, licence, auteur, mention IA.

---

## 2. Défauts et écarts constatés (vérifiés dans le code)

| # | Gravité | Constat | Localisation |
|---|---|---|---|
| B1 | **Haute** | **Le tri n'est pas accessible** : `setSort()` n'est appelé nulle part dans l'UI. RQ-SCR-002 est marqué « implémenté » mais l'utilisateur ne peut pas trier. | `home/item_list_provider.dart:73` |
| B2 | Haute | Même si le tri était exposé, il serait **réinitialisé** à chaque émission du flux DB (sort `const` dans `build()`) → après toute sauvegarde, retour au tri par nom. | `item_list_provider.dart:60` |
| B3 | **Haute** | **Fichiers médias jamais supprimés du disque** : ni à la suppression d'un objet, ni d'un média, ni au remplacement de la photo principale, ni à l'abandon d'un formulaire (la copie a lieu dès la sélection). Accumulation de fichiers orphelins. | `item_repository_impl.dart:86`, `media_storage_service.dart` |
| B4 | **Haute (sécurité)** | **Médias stockés en clair** alors que la base est chiffrée. Sur Windows, `getApplicationDocumentsDirectory()` = dossier *Documents* de l'utilisateur *(à confirmer)* → photos/factures visibles par tout logiciel. Incohérent avec RQ-DAT-002. Idem PDF générés. | `media_storage_service.dart:48`, `pdf_export_service_impl.dart:314` |
| B5 | Moyenne | ZIP : chemins internes construits avec `p.join` → séparateur `\` sous Windows dans l'archive *(à confirmer à l'ouverture)* ; collisions de noms si deux médias ont le même `fileName` (ex. `image.jpg` caméra) → doublons/écrasement dans l'archive. | `zip_export_service_impl.dart:60` |
| B6 | Moyenne | Formulaire : erreurs de validation affichées **dès l'ouverture** d'un formulaire vierge (champs en rouge avant toute saisie) et bouton Enregistrer grisé sans explication. | `item_form_screen.dart:275` |
| B7 | Moyenne | **Perte silencieuse de données** : quitter le formulaire (retour) ne demande aucune confirmation ; les propriétés perso en cours (ligne non validée par ✓) sont perdues à l'enregistrement. | `item_form_screen.dart` (_DraftPropertyRow) |
| B8 | Moyenne | Propriété perso avec clé déjà existante → écrase la valeur sans avertir ; impossible de renommer une clé. | `item_form_controller.dart` setCustomProperty |
| B9 | Moyenne | Tags : doublons possibles (aucune vérification de nom existant, casse incluse). | `tag_picker.dart`, `tag_edit_dialog.dart` |
| B10 | Faible | `TextEditingController` recréé à chaque build (recherche, date) → curseur/saisie instables, fuite mémoire. | `home_screen.dart:344`, `item_form_screen.dart:364` |
| B11 | Faible | `autofocus` sur le nom aussi en **édition** → clavier qui s'ouvre à chaque consultation (mobile). | `item_form_screen.dart:165` |
| B12 | Faible | Images non redimensionnées (`pickImage` sans `maxWidth`/`imageQuality`) → fichiers lourds, PDF volumineux, liste lente. | `media_picker_service.dart:65,74` |
| B13 | Faible | Après export, le mode sélection reste actif ; l'écran Export ne montre qu'un chemin brut ; un nouvel export PDF est requis avant chaque ZIP. | `export_notifier.dart`, `export_screen.dart` |
| B14 | Faible | « Sélectionner tout » sélectionne tous les objets, pas seulement ceux filtrés par la recherche ; chaque filtre **remplace** la sélection (pas de cumul). | `filter_select_sheet.dart` |
| B15 | *(à confirmer)* | PDF avec police par défaut (Helvetica, sans police embarquée) : risque de caractères non rendus hors Latin-1 (ex. `€`, `œ`). | `pdf_export_service_impl.dart` |
| B16 | Info | Statut RQ-OBJ-003 : brouillon demandait que les propriétés obligatoires soient des entrées de la collection de propriétés ; implémenté comme champs fixes. | — |

---

## 3. Lacunes fonctionnelles (au regard du besoin « justification assurance »)

Points absents qui, en pratique, sont attendus par un assureur ou un expert :

1. **Valeur** : prix d'achat, devise, valeur de remplacement estimée → total du patrimoine, total par pièce/catégorie. *C'est la donnée n°1 d'une déclaration de sinistre.*
2. **Identification** : marque, modèle, n° série (existe), lieu d'achat.
3. **Localisation** : pièce / logement (multi-logements : résidence principale, secondaire, garage…).
4. **Justificatifs typés** : facture, garantie, certificat, expertise — aujourd'hui « document » générique ; la facture d'achat demandée par le brouillon n'est pas identifiable.
5. **Garantie** : date de fin, rappel.
6. **État / notes** : état du bien, description libre.
7. **Consultation** : fiche détail en lecture, visionneuse photo plein écran, ouverture des documents (PDF/facture) — aujourd'hui impossible d'ouvrir un document attaché.
8. **Catégories** : texte libre sans suggestion → incohérences (« TV », « Télé », « télévision »).
9. **Sauvegarde / restauration** : aucune. Les données sont chiffrées avec une clé liée à l'appareil → **perte de l'appareil = perte totale de l'inventaire**, exactement le scénario (vol/incendie) où l'app doit servir. Risque majeur.
10. **Langue** : UI 100 % anglais en dur, pas d'i18n, alors que le public cible semble francophone ; formats de date ISO.
11. **Tri** : manquant (B1), et pas de tri par valeur/date de création.
12. **Filtres persistants** sur la liste (par tag, catégorie, pièce) — aujourd'hui les filtres ne servent qu'à la sélection.
13. **Duplication d'objet** (lots similaires), **suppression depuis la fiche**.
14. **Rapport PDF** : pas de synthèse (tableau récapitulatif, totaux), pas d'informations propriétaire (nom, adresse, n° contrat), pas de langue FR.
15. **Protection d'accès optionnelle** (biométrie/PIN) — écartée par RQ-SEC-001, à réévaluer pour un contenu aussi sensible (factures, n° série, photos du domicile).

---

## 4. Défauts UX / IHM

- **Accueil** : liste textuelle dense, vignettes petites ; pas de vue grille ; pas de compteur/total ; recherche toujours visible qui consomme de l'espace ; pas d'onboarding ni d'état vide illustré.
- **Sélection** : actions uniquement en icônes sans libellé ; export et suppression côte à côte sans hiérarchie.
- **Formulaire** : un seul écran très long, ordre peu naturel (la photo — action principale sur mobile — arrive après 4 champs) ; bouton Enregistrer hors de vue en bas ; pas de sections repliables ; erreurs prématurées (B6).
- **Parcours de création mobile** non optimisé : le geste naturel est « photo d'abord, détails ensuite » (capture rapide).
- **Galerie** : pas de visionneuse, pas de réordonnancement, pas de « définir comme photo principale », ajout un par un.
- **Tags** : pas de compteur d'usage dans la liste, pas de couleur, création possible à 2 endroits sans cohérence de validation.
- **Export** : écran intermédiaire peu clair (chemin de fichier brut), pas de choix du format en amont, pas de prévisualisation.
- **Desktop (Windows)** : pas de raccourcis clavier, pas de clic droit, pas de mise en page adaptative (liste + détail côte à côte), appui long peu naturel à la souris.
- **Retours utilisateur** : peu de SnackBar de confirmation (sauvegarde, suppression), pas d'annulation (« Undo ») après suppression.

---

## 5. Propositions — lots priorisés (à valider)

### Lot 1 — Consolidation (corriger avant d'ajouter)
B1/B2 tri exposé et persistant · B3 nettoyage des fichiers · B6/B7/B8 fiabilité formulaire (validation au submit, garde « modifications non enregistrées », brouillons propriétés) · B9 unicité des tags · B10/B11 · B5 ZIP · B12 compression images · B13/B14.

### Lot 2 — Sécurité & pérennité des données
Chiffrement des médias (ou stockage dans répertoire privé applicatif) · **Sauvegarde/restauration chiffrée** (fichier exporté protégé par mot de passe) · verrou optionnel biométrie/PIN.

### Lot 3 — Modèle métier « assurance »
Valeur d'achat/remplacement + devise · marque/modèle · pièce/lieu · type de justificatif (facture, garantie…) · fin de garantie · notes · catégories gérées (liste + suggestions).

### Lot 4 — Refonte UX
Fiche détail en lecture + visionneuse + ouverture documents · création « photo d'abord » · formulaire en sections · accueil avec en-tête de synthèse (nb objets, valeur totale), vue liste/grille, filtres en chips · Undo après suppression · layout adaptatif Windows (maître/détail, raccourcis).

### Lot 5 — Rapport & i18n
Localisation FR/EN (ARB) · rapport PDF avec page récapitulative, totaux, coordonnées propriétaire, police Unicode embarquée.

---

## 6. Questions ouvertes (bloquantes pour l'architecture)
Voir message associé.
