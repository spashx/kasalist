<!-- RQ-WEB-007 / RQ-NFR-008 / ADR-NFR-005 / TASK-UXE-005 : présentation bilingue du dépôt. -->

# KasaList

[![Contrôle qualité SonarQube Cloud](https://sonarcloud.io/api/project_badges/measure?project=spashx_kasalist&metric=alert_status)](https://sonarcloud.io/summary/overall?id=spashx_kasalist)

[English](README.md) · **Français**

**L'inventaire privé de tout ce que vous possédez, prêt le jour où il faut le prouver.**

KasaList recense vos biens pièce par pièce, avec leurs photos, factures, certificats et valeurs, et en fait un
rapport PDF professionnel ou une archive ZIP complète. Tout reste sur votre appareil, chiffré.
Libre et gratuit, pour **Android** et **Windows**.

### 👉 [Découvrir KasaList sur son site](https://spashx.github.io/kasalist/) · [Télécharger](https://github.com/spashx/kasalist/releases/latest)

<p align="center">
  <img src="docs/assets/img/screen-list.webp" alt="Liste des biens" width="24%">
  <img src="docs/assets/img/screen-detail.webp" alt="Fiche d'un bien" width="24%">
  <img src="docs/assets/img/screen-form.webp" alt="Formulaire d'un bien" width="24%">
  <img src="docs/assets/img/screen-grid.webp" alt="Grille de photos" width="24%">
</p>

---

## À quoi sert KasaList

| Usage | Ce que KasaList apporte |
|---|---|
| **Dossier d'assurance habitation** | Prouver ce que vous possédez et ce que cela vaut avant un cambriolage, un incendie ou un dégât des eaux, puis remettre un rapport unique. |
| **Déclaration de vol** | Numéros de série, marques, modèles et photos prêts pour la plainte et la déclaration de sinistre. |
| **Déménagement** | Inventaire pièce par pièce, valeurs à déclarer au déménageur, vérification à l'arrivée en cas de casse ou de perte. |
| **Inventaire préparatoire pour un commissaire de justice** | Une liste structurée et illustrée, préparée en amont (succession, séparation, litige), qui appuie l'acte officiel sans le remplacer. |
| **Succession** | Recenser les biens d'un logement avec photos et valeurs pour préparer le partage entre héritiers. |
| **Séparation ou divorce** | Lister les biens communs et leurs justificatifs d'achat pour préparer leur répartition. |
| **Location meublée** | Inventaire du mobilier remis au locataire, avec photos de son état à l'entrée et à la sortie. |
| **Garanties et SAV** | Alertes de fin de garantie, factures et notices toujours sous la main. |
| **Objets de valeur et collections** | Montres, bijoux, œuvres, instruments : certificats, expertises et valeurs de remplacement. |
| **Résidence secondaire, cave, garde-meubles** | Savoir ce qui se trouve où sans se déplacer. |
| **Revente d'occasion** | Photos, facture d'origine et numéro de série prêts pour une annonce. |

## Fonctions principales

- **Saisie rapide** — enregistrer un bien avec son seul nom et le compléter plus tard ; l'inventaire guidé enchaîne les biens pièce après pièce.
- **Fiches prêtes pour l'assurance** — catégorie, marque, modèle, numéro de série, prix d'achat, valeur de remplacement, état, fin de garantie, notes et propriétés personnalisées.
- **Photos et documents** — appareil photo ou fichiers ; chaque document est typé (facture, garantie, notice, certificat ou expertise).
- **Reconnaissance de texte et de codes-barres** (Android) — champs proposés à partir d'une facture, d'une plaque signalétique ou d'un code-barres, traités sur l'appareil.
- **Tableau de bord du dossier** — part des biens justifiés, prochaine action, alertes de garantie, complétude de chaque bien.
- **Rapport PDF et export ZIP** — biens avec photos et valeurs, totaux par pièce, factures en annexe.
- **Confidentialité dès la conception** — base SQLCipher (AES-256), médias chiffrés en AES-256-GCM, verrouillage optionnel, sauvegarde et restauration chiffrées ; ni compte, ni serveur, ni publicité, ni mesure d'audience.

<p align="center">
  <img src="docs/assets/img/screen-desktop.webp" alt="KasaList sous Windows" width="70%">
</p>

La présentation complète, l'exemple de rapport et la FAQ sont sur le **[site](https://spashx.github.io/kasalist/)**.

---

## Structure du dépôt

```
kasalist/
├── lib/                  Code de l'application (Flutter / Dart)
│   ├── core/             Constantes, formatage, routeur, thème du design system
│   ├── domain/           Entités, règles métier, cas d'utilisation (Dart pur)
│   ├── data/             Base chiffrée, stockage des médias, sauvegarde, export, reconnaissance
│   ├── presentation/     Écrans et widgets (accueil, fiche, formulaire, réglages…)
│   └── l10n/             Traductions anglaise et française (fichiers ARB et code généré)
├── test/                 Tests unitaires, de widgets et de fumée, calqués sur lib/
├── test_screens/         Captures d'écran pour la revue visuelle (hors suite de tests)
├── agnos-process/        Artefacts d'ingénierie du process AGNOS (voir plus bas)
├── docs/                 Site du produit, publié avec GitHub Pages
├── android/  windows/    Projets des plateformes
├── assets/               Polices embarquées
└── .github/workflows/    Intégration continue
```

L'architecture est orientée domaine, en trois couches (domain / data / presentation), avec Riverpod pour la
gestion d'état et Drift sur SQLCipher pour le stockage.

---

## Développé avec AGNOS

KasaList est développé par des agents d'IA qui suivent **[AGNOS](https://github.com/spashx/agnos-marketplace)**, un process d'ingénierie logicielle léger,
supervisé par un humain. Chaque évolution suit la même chaîne, et chaque artefact porte un identifiant qui le
relie aux autres :

```mermaid
flowchart LR
    S["Session<br/>branche feature/TRI"] --> R["Exigences<br/>FTR / RQ (EARS + Gherkin)"]
    R --> A["Décisions d'architecture<br/>ADR / DEC"]
    A --> P["Plans et tâches<br/>PLAN / TASK (DoR, DoD)"]
    P --> C["Code et tests<br/>tests d'abord"]
    C --> G["Un commit par tâche"]
```

- **Exigences** (`agnos-process/1.requirements/`) : rédigées en EARS, avec des critères d'acceptation Gherkin.
- **Décisions d'architecture** (`agnos-process/2.architecture/`) : chaque choix transverse, ses alternatives et ses diagrammes.
- **Plans et tâches** (`agnos-process/3.plan/`) : un niveau (S / M / L), des critères d'acceptation et les preuves de leur vérification.
- **Traçabilité** : les identifiants d'exigences et de décisions (par exemple `RQ-OBJ-023`, `DEC-DET-009`) figurent dans les commentaires du code et les noms des tests ; un `grep` retrouve tout ce qui concerne une exigence.
- `agnos-process/process.idx.md` est l'index généré de tous les artefacts ; `agnos-process/project-rules.md` contient les règles propres au projet.

AGNOS s'installe comme plugin depuis la [marketplace AGNOS](https://github.com/spashx/agnos-marketplace).
Pour voir comment se déroule une session, lisez [AGNOS-GETTING-STARTED.md](agnos-process/AGNOS-GETTING-STARTED.md) (en anglais).

---

## Compiler et tester

Prérequis : la version du SDK Flutter fixée dans `.github/workflows/flutter-build.yaml`, un SDK Android pour
Android, Visual Studio pour Windows.

```bash
flutter pub get
```

```bash
flutter analyze
```

```bash
flutter test
```

```bash
flutter build apk
```

```bash
flutter build windows
```

Les sources générées (`*.g.dart`, `lib/l10n/generated/`) sont versionnées. Après une modification des classes
annotées ou des fichiers ARB :

```bash
dart run build_runner build --delete-conflicting-outputs
```

```bash
flutter gen-l10n
```

L'intégration continue (`.github/workflows/`) analyse, teste et compile les applications Android et Windows.
Les versions sont publiées à partir de la compilation de `main` : voir [RELEASING.md](RELEASING.md) (en anglais).

---

## Nom et licence

KasaList s'appelait auparavant **Flutins**. Le package Dart et l'identifiant de l'application Android
gardent le nom technique `flutins`, afin que les versions installées se mettent à jour sur place et conservent
leurs données et sauvegardes.

KasaList est un logiciel libre, distribué sous licence [GNU GPL v3](LICENSE) avec une
[permission supplémentaire pour Google ML Kit](LICENSE-EXCEPTION.md) (en anglais) : l'application Android lit les
textes et les codes-barres avec cette bibliothèque, qui n'est pas un logiciel libre.
