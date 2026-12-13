# Functional and Non-Functional Requirements
## Asset Inventory Application for Insurance Justification

> **Version:** 3.0
> **Date:** 2026-12-13 (v2.1 and v2.0: 2026-12-12/13, v1.1: 2026-03-23)
> **Status:** v1.1 AI-reviewed and stakeholder validated -- v2.0 (section 4 and amendments marked *[v2.0]*) AI-authored under stakeholder-delegated autonomy -- Implementation in progress

---

# 1 CONTEXT AND OBJECTIVES

The application allows the user to justify the condition of their possessions to insurance providers by maintaining a multimedia catalogue of items, including photos, documents, and descriptive properties.

---

# 2 FUNCTIONAL REQUIREMENTS

## 2.1 Item Properties

### RQ-OBJ-001
The system shall represent each item as a collection of properties containing at minimum:
- Name (mandatory)
- Nature / category (mandatory)
- Acquisition date (mandatory)
- Serial number (optional)
- Main photo (mandatory)
- Additional photos (optional)
- Documents (optional), including the purchase invoice

*[v2.0 amendment]* In addition, the system shall support the following optional properties:
- Brand
- Model
- Purchase price (monetary amount, RQ-OBJ-019)
- Replacement value (monetary amount, RQ-OBJ-019)
- Place of purchase
- Room / location
- Condition (one of: new, very good, good, fair, poor)
- Warranty end date
- Notes (free multi-line text)

### RQ-OBJ-002
The system shall allow the user to associate any number of tags (reusable across items) with an item.

### RQ-OBJ-003
The system shall allow the user to associate any number of custom properties (key/value pairs) with an item. Custom property keys are specific to each item and are NOT shared across items.

### RQ-OBJ-004
While an item is being created or edited, the system shall prevent the deletion of mandatory properties from the property collection.

---

## 2.2 Main Screen

### RQ-SCR-001
The system shall display all items on the main screen as a list showing a photo thumbnail and the item name.

### RQ-SCR-002
The system shall allow the user to sort the item list by any item property, in ascending or descending order.

*[v2.0 amendment]* The sort control shall be reachable from the main screen action bar. Sortable properties are: name, category, acquisition date, purchase price, replacement value, room and creation date. Custom properties are not sortable (keys are per-item, RQ-OBJ-003). Items lacking the sort property shall be placed last whatever the direction.

### RQ-SCR-003
The system shall sort the item list by item name in ascending alphabetical order by default.

### RQ-SCR-004
The system shall display a text search bar on the main screen allowing the user to filter items by searching across all item properties or tags

---

## 2.3 Item Creation

### RQ-OBJ-005
The system shall allow the user to create a new item and enter its properties.

### RQ-OBJ-006
When the user attempts to save a new item, the system shall require all mandatory properties to be filled in before persisting the item.

### RQ-OBJ-007
When a new item is saved, the system shall insert it into the item list at the position determined by the current sort order.

### RQ-OBJ-008
When creating or editing an item, the system shall allow the user to associate a tag by selecting an existing tag or by creating a new one.

---

## 2.4 Item Editing

### RQ-OBJ-009
When the user taps an item in the list, the system shall display an edit screen allowing the user to modify all item properties.

*[v2.0 amendment -- supersedes the sentence above]* When the user taps an item in the list, the system shall display its read-only detail view (RQ-DET-001). When the user selects the Edit action of the detail view, the system shall display the edit screen allowing the user to modify all item properties.

### RQ-MED-001
When the user adds a photo to an item, the system shall offer the choice of:
- taking a photo with the device camera, or
- selecting an image from the device file system (defaulting to the OS-defined user image directory).

### RQ-MED-002
While the device has no camera detected, the system shall hide the "take a photo" option.

### RQ-MED-003
When the user adds a document to an item, the system shall allow the user to select a file from the device file system (defaulting to the OS-defined user documents directory). No camera option shall be presented for documents.

### RQ-MED-004
When the user activates edit mode on the media gallery of an item, the system shall display a checkbox on each photo and document thumbnail, allowing the user to select media for deletion.

---

## 2.5 Item Deletion

### RQ-OBJ-010
The system shall allow the user to delete one or more selected items.

### RQ-OBJ-011
When the user requests deletion of selected items, the system shall display a confirmation dialog stating the count of items to be deleted before executing the deletion.

---

## 2.6 Multi-Selection

### RQ-SEL-001
When the user performs a long-press on an item, the system shall enter multi-selection mode and mark that item as selected.

### RQ-SEL-002
While in multi-selection mode, the system shall display a Cancel button in the action bar. When the user taps Cancel, the system shall exit multi-selection mode and clear all selections.

### RQ-SEL-003
The system shall provide a filter mechanism allowing the user to select all items matching specified criteria (e.g., all items sharing a given tag).

---

## 2.7 Tag Management

### RQ-TAG-001
The system shall provide a tag management screen listing all existing tags.

### RQ-TAG-002
The system shall support full CRUD operations on tags (create, read, update, delete).

### RQ-TAG-003
When the user requests modification or deletion of a tag, the system shall display the number of items that will be affected before applying the change.

### RQ-TAG-004
When the user confirms deletion of a tag, the system shall silently remove that tag from all items that reference it.

---

## 2.8 Export and Sharing

### RQ-EXP-001
The system shall allow the user to export a selection of items as a PDF report including item photos and all properties.

### RQ-EXP-002
The system shall allow the user to export a selection of items as a ZIP archive containing the PDF report and all associated media files. The application shall ask the user via the operating system file manager a location where to store the archive. If not possible, the archive shall be saved into the user's document folder or home folder depending on the capabiltities of the operating system.

### RQ-EXP-003
The system shall allow the user to share the generated PDF or ZIP using the native OS share mechanism (email, messaging applications, etc.).

---

## 2.9 About

### RQ-ABT-001
The system shall provide an "About" dialog accessible from the main screen, displaying the application name, package identifier, version number, author name, and licence. The dialog shall include a statement that the application was entirely generated by AI following a reproducible, human-defined engineering process, demonstrating that deterministic results are achievable with Software Generative AI.

---

# 3 NON-FUNCTIONAL REQUIREMENTS

## 3.1 Target Platforms

### RQ-NFR-001 
The system shall be implemented in Flutter, targeting Windows and Android as primary platforms.

## 3.2 Data Storage

### RQ-DAT-001
The system shall store all application data in a local SQLite3 database.

### RQ-DAT-002
The system shall encrypt the SQLite3 database by default.

## 3.3 Security and Authentication

### RQ-SEC-001
The system shall use a device-specific automatically generated encryption key, transparent to the user and managed by the OS keystore. No authentication screen shall be required at launch.

*[v2.0 amendment]* No authentication screen shall be required at launch **unless the user has enabled the optional app lock** (RQ-SEC-005).

## 3.4 User Interface

### RQ-NFR-002
The system shall provide a professional-grade user interface using Material Design 3 with a cohesive color scheme, consistent typography, and thoughtful component styling across all screens. The UI shall support both light and dark modes, adapting automatically to the operating system preference.

---

# 4 VERSION 2.0 REQUIREMENTS

> Source: `features-v2.md` (feature layer) and `functional-analysis-v1.fr.md` (audit).
> Requirements below are new in v2.0. Amendments to v1.1 requirements are marked *[v2.0 amendment]* in sections 2 and 3.

## 4.1 Data Foundation

### RQ-NFR-005
When the application starts on a database created by a previous schema version, the system shall migrate it to the current schema automatically, without loss of any item, tag, custom property, media attachment or tag association.

### RQ-SEC-002
The system shall store the database file and all media files in the application-private support directory of the operating system (not in the user's Documents folder). When files from a previous version exist in the former location, the system shall move them to the new location at first launch after the upgrade.

### RQ-SET-003
The system shall persist every user setting in the encrypted database.

## 4.2 Settings and Language

### RQ-SET-001
The system shall provide a settings screen reachable from the main screen.

### RQ-SET-002
The settings screen shall allow the user to define:
- the application language (system default, French, English) -- RQ-LNG-001;
- the default currency (EUR, USD, GBP, CHF, CAD; default EUR);
- the owner information printed in reports: full name, postal address, insurer name, insurance policy number (all optional, free text).

### RQ-LNG-001
The system shall provide its entire user interface in French and in English. While the language setting is "system default", the system shall use the operating system language when it is French or English, and English otherwise.

### RQ-LNG-002
The system shall format dates and monetary amounts according to the active language.

## 4.3 Main Screen and Selection

### RQ-SCR-005
The system shall keep the selected sort option when the item list is refreshed and across application restarts.

### RQ-SCR-006
The system shall display above the item list the number of displayed items and the total of their values, where the value of an item is its replacement value if defined, otherwise its purchase price, otherwise zero.

*[v3.0 amendment]* While the dossier dashboard is shown (RQ-DOS-002: no search, filter or selection, so all items are displayed), the dashboard carries these figures and the separate summary line is not displayed.

### RQ-SCR-007
The system shall allow the user to filter the displayed items by category, by room and by tag. Active filters shall combine with each other and with the text search (an item is displayed only if it satisfies all of them).

### RQ-SCR-008
The system shall allow the user to switch the item list between a list layout and a grid layout, and shall keep the chosen layout across application restarts.

### RQ-SCR-010
*[v2.1]* The system shall size each card of the grid layout to its content (thumbnail, name, value and, when present, warranty badge), without reserving empty space below the last line.

### RQ-SCR-009
While the inventory contains no item, the system shall display an empty state explaining the purpose of the application and offering a button to create the first item.

### RQ-SEL-004
When the user applies "select all" or a criteria-based selection (RQ-SEL-003), the system shall apply it only to the currently displayed items and shall add the matching items to the current selection.

### RQ-SEL-005
On Windows, when the user right-clicks an item, the system shall enter multi-selection mode and mark that item as selected (equivalent to RQ-SEL-001).

## 4.4 Item Form

### RQ-OBJ-012
The system shall display the validation error of a mandatory field only after the user has modified that field or has attempted to save. The save action shall remain enabled; when activated while mandatory data is missing, the system shall display all validation errors and shall not save.

### RQ-OBJ-013
When the user attempts to leave the item form with unsaved changes, the system shall ask for confirmation before discarding them.

### RQ-OBJ-014
The system shall reject a custom property whose key is empty or equal (case-insensitive, trimmed) to another key of the same item, and shall allow the user to rename the key of an existing custom property.

### RQ-OBJ-015
When the user saves an item while a pending custom property row has a valid non-empty key, the system shall include that property in the saved item.

### RQ-OBJ-018
When the user enters the category or the room of an item, the system shall suggest values already used in the inventory; for the category, it shall also suggest a predefined list of common categories in the active language.

### RQ-OBJ-019
The system shall accept monetary amounts as non-negative decimal numbers with at most two decimal places, expressed in the default currency (RQ-SET-002), and shall reject any other input with an error message.

### RQ-OBJ-020
While an item has a warranty end date that is past or falls within the next 30 days, the system shall display a warranty indicator on that item in the list and in the detail view.

## 4.5 Item Detail and Actions

### RQ-DET-001
The system shall provide a read-only detail view of an item showing all its properties, tags, photos and documents, with the actions Edit, Duplicate, Export and Delete.

### RQ-DET-002
When the user taps a photo in the detail view or in the item form, the system shall display it full screen with pinch / wheel zoom and the ability to move to the previous and next photo of the item.

### RQ-DET-003
When the user taps a document in the detail view, the system shall open it with the operating system default application for its file type.

### RQ-DET-004
*[v2.1]* While the width of the detail view app bar is below 600 logical pixels, the system shall show in it only the Edit action and group Duplicate, Export and Delete in an overflow menu, so that the item name remains readable on at most two lines.

### RQ-DET-005
*[v2.1]* The system shall limit the height of the main photo of the detail view to 40 % of the window height, with a maximum of 360 logical pixels, keeping the photo aspect ratio and centring it, so that the first property cards remain visible without scrolling on a 800 px high window.

### RQ-OBJ-016
When the user selects Delete in the detail view and confirms, the system shall delete the item.

### RQ-OBJ-017
When the user selects Duplicate in the detail view, the system shall create a new item copying all properties, tags, custom properties and media of the original, except the serial number, with the name suffixed by a localized "(copy)" marker, and shall open it in the edit screen.

## 4.6 Media

### RQ-MED-005
When an item is deleted, the system shall delete all media files stored for that item.

### RQ-MED-006
When the user saves an item from which media attachments were removed or replaced, the system shall delete the corresponding stored files. When the user discards the item form, the system shall delete the files imported during that editing session.

### RQ-MED-007
When the user imports a photo, the system shall store it as a JPEG whose longest edge does not exceed 2560 pixels (JPEG quality 85), with the orientation corrected.

### RQ-MED-008
The system shall allow the user to select several photos, or several documents, in a single file-system picker operation.

### RQ-MED-009
The system shall allow the user to set any additional photo of an item as its main photo; the previous main photo shall become an additional photo.

### RQ-MED-010
The system shall allow the user to assign to each document a type among: invoice, warranty, user manual, certificate / appraisal, other (default: other), and shall display the type next to the document.

## 4.7 Tags

### RQ-TAG-005
The system shall reject the creation or renaming of a tag whose trimmed name equals (case-insensitive) the name of another tag, and shall display an error message.

### RQ-TAG-006
The tag management screen shall display, for each tag, the number of items using it.

## 4.8 Export

### RQ-EXP-004
When the user requests an export, the system shall ask the user to choose between a PDF report and a ZIP archive before generating the file.

### RQ-EXP-005
The ZIP archive shall use "/" as path separator in all entry names and shall never contain two entries with the same name.

### RQ-EXP-006
When an export file has been generated, the system shall offer the actions Share, Save as (native save dialog on Windows and Android) and Open, and shall exit multi-selection mode.

### RQ-EXP-007
The PDF report shall contain: a cover page with the generation date and the owner information (RQ-SET-002); a summary table listing for each item its name, category, room, acquisition date, purchase price and replacement value, with the totals of both amounts; then one section per item with all its properties, its photos and the list of its documents with their types.

### RQ-EXP-008
The system shall produce the PDF report in the active language, with an embedded Unicode font, and with photos downscaled so that their longest edge does not exceed 1600 pixels.

## 4.9 Security and Durability

### RQ-SEC-003
The system shall encrypt every stored media file with AES-256-GCM using a device-specific key held in the OS keystore. When plaintext media files from a previous version exist, the system shall encrypt them at first launch after the upgrade.

### RQ-SEC-004
The system shall write decrypted copies of media, needed for export, sharing or opening, only in a dedicated temporary directory, and shall empty that directory at each application start.

### RQ-SEC-005
Where the device supports biometric or device-credential authentication, the system shall offer an optional app lock, disabled by default. While the app lock is enabled, the system shall require a successful authentication at launch and when the application returns to the foreground after more than 60 seconds in the background.

### RQ-BCK-001
The system shall allow the user to create a backup file containing all items, tags, custom properties, settings and media, encrypted with a password chosen by the user (at least 8 characters, entered twice), and to save it through the native save dialog or share it.

### RQ-BCK-002
The system shall allow the user to restore a backup file after entering its password and confirming that all current data will be replaced.

### RQ-BCK-003
If the backup password is wrong or the backup file is invalid or corrupted, the system shall display an error message and shall leave the current data unchanged.

### RQ-BCK-004
While the inventory contains at least one item and no backup has been created, or the last backup is older than 30 days, the system shall display on the main screen a reminder with an action leading to backup creation.

## 4.10 Desktop and Layout

### RQ-NFR-003
While the application window is at least 840 logical pixels wide, the system shall display the item list and the detail view of the selected item side by side.

### RQ-NFR-004
On Windows, the system shall support the keyboard shortcuts: Ctrl+N (new item), Ctrl+F (focus search), Escape (exit multi-selection mode), Delete (delete selected items, with confirmation).

---

# 5 VERSION 3.0 REQUIREMENTS -- DOSSIER AND VISUAL IDENTITY

> Source: design exploration "Flutins -- 3 directions de design" (canvas), stakeholder choice
> 2026-12-13: direction C "Sérénité" (dashboard) combined with direction B "Galerie" (photo grid),
> with the proof figures computed for real (`features-v2.md`, FEAT-21).

## 5.1 Insurance dossier

### RQ-DOS-001
The system shall consider an item **justified** when it has at least one document of type invoice or certificate / appraisal (RQ-MED-010) and a declared value (purchase price or replacement value, RQ-OBJ-019).

### RQ-DOS-002
While no text search, filter or multi-selection is active, the main screen shall display a dossier summary showing: a greeting with the owner's first name when it is set (RQ-SET-002), the total value of all items (D-68), the number of justified items out of the total number of items, and the corresponding percentage as a progress ring.

### RQ-DOS-003
While at least one item is not justified, the dossier summary shall show the next recommended action: the unjustified item with the highest value (ties broken by name), stating what is missing (proof document, value, or both). When the user selects it, the system shall open that item's edit screen.

### RQ-DOS-004
While at least one item has a warranty that ends within the next 30 days or has ended within the last 30 days, the main screen shall display an alert naming the item whose warranty end is the closest to today; when the user selects it, the system shall open that item's detail view.

## 5.2 Main screen

### RQ-SCR-011
While no text search, filter or multi-selection is active and the inventory has items with a room, the main screen shall display a "By room" section with one card per room showing the number of items, their total value and up to three thumbnails. When the user selects a card, the system shall apply the corresponding room filter (RQ-SCR-007).

### RQ-SCR-012
The grid layout (RQ-SCR-008) shall show each item as a square photo with its value overlaid on the photo and, when relevant, the warranty indicator (RQ-OBJ-020) overlaid on the top of the photo, followed by the item name.

## 5.3 Visual identity

### RQ-NFR-006
The system shall use the "Sérénité" visual identity in light and dark modes: warm sand background, sage green accent, the Manrope typeface bundled with the application (no network download), cards with 20 to 24 logical pixels corner radius and soft elevation, with every text meeting a 4.5:1 contrast ratio.

---

# APPENDIX A -- AI REVIEW CHANGE LOG

| # | Type | Detail |
|---|---|---|
| 1 | Duplicate removed | `purchase invoice` was listed both as a standalone property and inside `documents`. Retained only under documents. |
| 2 | Numbering fixed | Section 3: `1)` / `2)` corrected to `3.1` / `3.2` |
| 3 | Typos corrected | `princpale`, `parmis`, `propriétées` corrected |
| 4 | Added | RQ-SCR-003: default sort = ascending alphabetical by name |
| 5 | Added | RQ-SCR-004: text search bar on main screen |
| 6 | Added | RQ-SEL-002: exit multi-selection via Cancel button |
| 7 | Added | RQ-MED-002: hide camera option when no camera detected (Windows) |
| 8 | Added | RQ-MED-004: media deletion via edit mode with checkboxes |
| 9 | Clarified | RQ-OBJ-003: custom properties are per-item -- keys NOT shared across items |
| 10 | Added | RQ-TAG-004: tag deletion cascades silently after confirmation |
| 11 | New section | Section 2.8: PDF export, ZIP export, and native OS sharing (RQ-EXP-001/002/003) |
| 12 | Resolved | RQ-SEC-001: transparent OS-keystore encryption selected (Option B). No authentication screen at launch. |


| 13 | v2.0 Amended | RQ-OBJ-001: nine optional insurance-oriented properties added (brand, model, purchase price, replacement value, place of purchase, room, condition, warranty end date, notes). |
| 14 | v2.0 Amended | RQ-SCR-002: sort control location and list of sortable properties made explicit (v1.1 implementation exposed no sort control). |
| 15 | v2.0 Amended | RQ-OBJ-009: tap opens the read-only detail view; editing is reached from it. |
| 16 | v2.0 Amended | RQ-SEC-001: launch authentication allowed only through the optional app lock (RQ-SEC-005). |
| 17 | v2.0 Added | Section 4: 48 new requirements (foundation, settings, language, main screen, form, detail, media, tags, export, security, backup, desktop). See `features-v2.md`. |
| 18 | v2.0 Note | Draft item "les propriétés énumérées sont des entrées prédéfinies de la collection des propriétés" is kept implemented as typed fields (ADR-004); custom properties remain a separate per-item collection. |
| 19 | v2.1 Added | RQ-DET-004, RQ-DET-005, RQ-SCR-010: three defects found by the visual review of the v2.0 captures (truncated detail title, oversized detail photo on wide windows, empty space in grid cards). |
| 20 | v3.0 Added | Section 5: RQ-DOS-001..004 (insurance dossier, proof figures), RQ-SCR-011..012 (rooms, photo grid), RQ-NFR-006 (visual identity). Design direction C + B chosen by the stakeholder. |
| 21 | v3.0 Amended | RQ-SCR-006: figures carried by the dossier dashboard while it is shown. |
