# Requirement status

Release 3.0.1+4 (PLAN-NFR-003, TASK-NFR-004). Generated on 2026-12-17 from `agnos-process/process.idx.md` and the
requirement IDs cited in the hand-written Dart files of `lib/` and `test/` (generated files excluded); replaces
the legacy status appendix of DEC-NFR-025 (ADR-NFR-004).

Method and limits: a requirement counts as implemented when a source file of `lib/` cites its ID, and as tested
when a file of `test/` cites it. Since PLAN-MIG-004, declarations without their own reference inherit the IDs of
their class or file header (stakeholder choice), so a citation proves traceability, not full coverage. Last full
run: `flutter analyze` 0 issue, `flutter test` 578 passed, 0 skipped, 0 failed.

## Summary

| Status | Requirements |
|---|---|
| Implemented and tested | 101 |
| Implemented as a test (design-system check) | 1 |
| Implemented, no test cites it | 2 |
| Process requirement (agnos-process/) | 8 |
| Total | 112 |

## Requirements

| ID | Title | Feature | Status | Source files | Test files |
|---|---|---|---|---|---|
| RQ-ABT-001 | Application information display | FTR-ABT-001 | Implemented and tested | 3 | 1 |
| RQ-BCK-001 | Password-encrypted backup creation | FTR-BCK-001 | Implemented and tested | 9 | 3 |
| RQ-BCK-002 | Backup restoration after replacement confirmation | FTR-BCK-001 | Implemented and tested | 8 | 3 |
| RQ-BCK-003 | Data preservation on failed restoration | FTR-BCK-001 | Implemented and tested | 6 | 2 |
| RQ-BCK-004 | Backup reminder | FTR-BCK-001 | Implemented and tested | 7 | 5 |
| RQ-BCK-005 | Backup reminder dismissal | FTR-BCK-001 | Implemented and tested | 2 | 1 |
| RQ-BCK-006 | Interrupted restoration recovery | FTR-BCK-001 | Implemented and tested | 1 | 1 |
| RQ-DAT-001 | Local data record storage ratio | FTR-DAT-001 | Implemented and tested | 14 | 2 |
| RQ-DAT-002 | Encrypted database content ratio | FTR-DAT-001 | Implemented and tested | 4 | 1 |
| RQ-DET-001 | Item detail display | FTR-DET-001 | Implemented and tested | 9 | 1 |
| RQ-DET-002 | Full-screen photo viewing | FTR-DET-001 | Implemented and tested | 6 | 2 |
| RQ-DET-003 | Document opening in system application | FTR-DET-001 | Implemented and tested | 6 | 1 |
| RQ-DET-004 | Detail action overflow on narrow width | FTR-DET-001 | Implemented and tested | 3 | 1 |
| RQ-DET-005 | Detail main photo height cap | FTR-DET-001 | Implemented and tested | 1 | 1 |
| RQ-DET-006 | Detail screen on narrow width | FTR-DET-001 | Implemented and tested | 1 | 1 |
| RQ-DOS-001 | Item justification assessment | FTR-DOS-001 | Implemented and tested | 1 | 1 |
| RQ-DOS-002 | Dossier summary display | FTR-DOS-001 | Implemented and tested | 5 | 3 |
| RQ-DOS-003 | Next proof action recommendation | FTR-DOS-001 | Implemented and tested | 3 | 2 |
| RQ-DOS-004 | Warranty deadline alert | FTR-DOS-001 | Implemented and tested | 3 | 2 |
| RQ-DSN-001 | Single visual token source | FTR-DSN-001 | Implemented and tested | 32 | 2 |
| RQ-DSN-002 | Raw visual literal absence | FTR-DSN-001 | Implemented as a test (design-system check) | 0 | 1 |
| RQ-DSN-003 | Theme value parity | FTR-DSN-001 | Implemented and tested | 2 | 2 |
| RQ-EXP-001 | PDF report export | FTR-EXP-001 | Implemented and tested | 5 | 2 |
| RQ-EXP-002 | ZIP archive export to chosen location | FTR-EXP-001 | Implemented and tested | 4 | 2 |
| RQ-EXP-003 | Native sharing of export files | FTR-EXP-001 | Implemented and tested | 6 | 1 |
| RQ-EXP-004 | Export format choice | FTR-EXP-001 | Implemented and tested | 6 | 3 |
| RQ-EXP-005 | Archive entry path naming | FTR-EXP-001 | Implemented and tested | 1 | 1 |
| RQ-EXP-006 | Post-export action offer | FTR-EXP-001 | Implemented and tested | 4 | 2 |
| RQ-EXP-007 | Insurance report content | FTR-EXP-001 | Implemented and tested | 5 | 2 |
| RQ-EXP-008 | Localised self-contained report rendering | FTR-EXP-001 | Implemented and tested | 3 | 2 |
| RQ-LNG-001 | User interface translation | FTR-LNG-001 | Implemented and tested | 13 | 5 |
| RQ-LNG-002 | Locale-aware value formatting | FTR-LNG-001 | Implemented and tested | 2 | 1 |
| RQ-MED-001 | Photo source selection | FTR-MED-001 | Implemented and tested | 18 | 5 |
| RQ-MED-002 | Camera option removal without camera | FTR-MED-001 | Implemented and tested | 5 | 1 |
| RQ-MED-003 | Document selection from file system | FTR-MED-001 | Implemented and tested | 9 | 3 |
| RQ-MED-004 | Media selection for deletion | FTR-MED-001 | Implemented, no test cites it | 8 | 0 |
| RQ-MED-005 | Media file deletion with item | FTR-MED-001 | Implemented and tested | 5 | 4 |
| RQ-MED-006 | Unreferenced media file cleanup | FTR-MED-001 | Implemented and tested | 8 | 7 |
| RQ-MED-007 | Imported photo normalisation | FTR-MED-001 | Implemented and tested | 5 | 5 |
| RQ-MED-008 | Multi-file picker selection | FTR-MED-001 | Implemented and tested | 4 | 3 |
| RQ-MED-009 | Main photo designation | FTR-MED-001 | Implemented and tested | 2 | 2 |
| RQ-MED-010 | Document type assignment | FTR-MED-001 | Implemented and tested | 6 | 2 |
| RQ-MED-011 | Orphan media removal at startup | FTR-MED-001 | Implemented and tested | 1 | 1 |
| RQ-MED-012 | Photo thumbnail generation | FTR-MED-001 | Implemented and tested | 1 | 1 |
| RQ-MIG-001 | Legacy identifier mapping | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-MIG-002 | Feature file conformity | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-MIG-003 | Decision record conformity | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-MIG-004 | Plan file conformity | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-MIG-005 | Source code traceability | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-MIG-006 | Legacy document archive | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-MIG-008 | Specification precedence order | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-MIG-007 | Application behavior preservation | FTR-MIG-001 | Process requirement (agnos-process/) | 0 | 0 |
| RQ-NFR-001 | Primary platform coverage | FTR-NFR-001 | Implemented and tested | 6 | 2 |
| RQ-NFR-002 | Visual theme consistency | FTR-NFR-001 | Implemented and tested | 2 | 2 |
| RQ-NFR-003 | Master-detail layout breakpoint | FTR-NFR-001 | Implemented and tested | 3 | 1 |
| RQ-NFR-004 | Keyboard shortcut coverage | FTR-NFR-001 | Implemented and tested | 3 | 1 |
| RQ-NFR-005 | Schema upgrade data preservation | FTR-NFR-001 | Implemented and tested | 3 | 3 |
| RQ-NFR-006 | Visual identity conformity | FTR-NFR-001 | Implemented and tested | 4 | 2 |
| RQ-OBJ-001 | Item property representation | FTR-OBJ-001 | Implemented and tested | 20 | 7 |
| RQ-OBJ-002 | Item tag association | FTR-OBJ-001 | Implemented and tested | 8 | 3 |
| RQ-OBJ-003 | Per-item custom property association | FTR-OBJ-001 | Implemented and tested | 7 | 3 |
| RQ-OBJ-004 | Mandatory property deletion prevention | FTR-OBJ-001 | Implemented and tested | 2 | 1 |
| RQ-OBJ-005 | Item creation | FTR-OBJ-001 | Implemented and tested | 6 | 1 |
| RQ-OBJ-006 | Mandatory property check before persistence | FTR-OBJ-001 | Implemented and tested | 5 | 2 |
| RQ-OBJ-007 | New item sorted insertion | FTR-OBJ-001 | Implemented and tested | 3 | 1 |
| RQ-OBJ-008 | Tag assignment from item form | FTR-OBJ-001 | Implemented and tested | 3 | 2 |
| RQ-OBJ-009 | Item edit access through detail view | FTR-OBJ-001 | Implemented and tested | 8 | 1 |
| RQ-OBJ-010 | Selected item deletion | FTR-OBJ-001 | Implemented and tested | 6 | 2 |
| RQ-OBJ-011 | Item deletion confirmation | FTR-OBJ-001 | Implemented and tested | 2 | 1 |
| RQ-OBJ-012 | Deferred validation error display | FTR-OBJ-001 | Implemented and tested | 7 | 2 |
| RQ-OBJ-013 | Unsaved change discard confirmation | FTR-OBJ-001 | Implemented and tested | 2 | 2 |
| RQ-OBJ-014 | Custom property key editing | FTR-OBJ-001 | Implemented and tested | 4 | 2 |
| RQ-OBJ-015 | Pending custom property commit | FTR-OBJ-001 | Implemented and tested | 3 | 2 |
| RQ-OBJ-016 | Item deletion from detail view | FTR-OBJ-001 | Implemented and tested | 3 | 1 |
| RQ-OBJ-017 | Item duplication | FTR-OBJ-001 | Implemented and tested | 6 | 2 |
| RQ-OBJ-018 | Item field value suggestion | FTR-OBJ-001 | Implemented and tested | 5 | 2 |
| RQ-OBJ-019 | Monetary amount input validation | FTR-OBJ-001 | Implemented and tested | 10 | 5 |
| RQ-OBJ-020 | Warranty expiry indicator | FTR-OBJ-001 | Implemented and tested | 11 | 3 |
| RQ-SCR-001 | Item collection display | FTR-SCR-001 | Implemented and tested | 6 | 2 |
| RQ-SCR-002 | Item list sorting | FTR-SCR-001 | Implemented and tested | 5 | 3 |
| RQ-SCR-003 | Default alphabetical sort | FTR-SCR-001 | Implemented and tested | 2 | 2 |
| RQ-SCR-004 | Text search filtering | FTR-SCR-001 | Implemented and tested | 6 | 3 |
| RQ-SCR-005 | Sort option persistence | FTR-SCR-001 | Implemented and tested | 5 | 4 |
| RQ-SCR-006 | Displayed item value summary | FTR-SCR-001 | Implemented and tested | 7 | 4 |
| RQ-SCR-007 | Attribute-based list filtering | FTR-SCR-001 | Implemented and tested | 8 | 2 |
| RQ-SCR-008 | Collection layout switching | FTR-SCR-001 | Implemented and tested | 9 | 3 |
| RQ-SCR-009 | Empty inventory state | FTR-SCR-001 | Implemented and tested | 2 | 1 |
| RQ-SCR-010 | Grid card content sizing | FTR-SCR-001 | Implemented and tested | 2 | 1 |
| RQ-SCR-011 | Room summary display | FTR-SCR-001 | Implemented and tested | 4 | 2 |
| RQ-SCR-012 | Photo-first grid card display | FTR-SCR-001 | Implemented and tested | 1 | 1 |
| RQ-SEC-005 | Access locking by device authentication | FTR-SEC-001 | Implemented and tested | 11 | 5 |
| RQ-SEC-006 | App lock activation authentication | FTR-SEC-001 | Implemented and tested | 1 | 1 |
| RQ-SEC-007 | Lock persistence after failed authentication | FTR-SEC-001 | Implemented and tested | 2 | 2 |
| RQ-SEC-001 | Encryption key exposure outside keystore | FTR-SEC-001 | Implemented and tested | 6 | 1 |
| RQ-SEC-002 | Private-directory data file ratio | FTR-SEC-001 | Implemented and tested | 7 | 4 |
| RQ-SEC-003 | Encrypted media file ratio | FTR-SEC-001 | Implemented and tested | 9 | 4 |
| RQ-SEC-004 | Decrypted media copy leakage | FTR-SEC-001 | Implemented and tested | 9 | 5 |
| RQ-SEL-001 | Long-press selection entry | FTR-SEL-001 | Implemented and tested | 6 | 2 |
| RQ-SEL-002 | Multi-selection cancellation | FTR-SEL-001 | Implemented and tested | 3 | 2 |
| RQ-SEL-003 | Criteria-based batch selection | FTR-SEL-001 | Implemented and tested | 3 | 2 |
| RQ-SEL-004 | Displayed-item selection scope | FTR-SEL-001 | Implemented and tested | 5 | 1 |
| RQ-SEL-005 | Right-click selection entry | FTR-SEL-001 | Implemented and tested | 3 | 1 |
| RQ-SET-001 | Settings screen access | FTR-SET-001 | Implemented and tested | 5 | 2 |
| RQ-SET-002 | User preference editing | FTR-SET-001 | Implemented and tested | 5 | 4 |
| RQ-SET-003 | Encrypted settings persistence | FTR-SET-001 | Implemented and tested | 7 | 2 |
| RQ-SET-004 | Currency change without conversion | FTR-SET-001 | Implemented and tested | 2 | 1 |
| RQ-TAG-001 | Tag list display | FTR-TAG-001 | Implemented and tested | 11 | 3 |
| RQ-TAG-002 | Tag lifecycle operations | FTR-TAG-001 | Implemented and tested | 6 | 1 |
| RQ-TAG-003 | Impact count before tag change | FTR-TAG-001 | Implemented, no test cites it | 6 | 0 |
| RQ-TAG-004 | Silent tag unlinking on deletion | FTR-TAG-001 | Implemented and tested | 8 | 3 |
| RQ-TAG-005 | Tag name uniqueness enforcement | FTR-TAG-001 | Implemented and tested | 4 | 3 |
| RQ-TAG-006 | Tag usage count display | FTR-TAG-001 | Implemented and tested | 5 | 2 |
