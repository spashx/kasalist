# PLAN-UXE-002: Repository README

## Overview
Rewrite of the repository README as a bilingual product and repository presentation (session UXE): what
KasaList is, its use cases, screenshots from `docs/assets/img/`, website link, repository structure, AGNOS
process, build commands, former name and license; version history removed.

## References
- **Requirements**: RQ-WEB-007, RQ-NFR-008
- **ADRs**: ADR-NFR-005

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-005: Rewrite bilingual repository README
- **Tier**: M
- **Status**: Done
- **Description**: Replace README.md by an English product and repository presentation and add its French counterpart README.fr.md, each linking to the other (RQ-WEB-007).
- **Requirement refs**: RQ-WEB-007, RQ-NFR-008
- **ADR refs**: ADR-NFR-005
- **Acceptance Criteria**:
  - Given the repository root
  - When README.md and README.fr.md are opened
  - Then each presents KasaList, its use cases, screenshots, the website link, the repository structure, the AGNOS process, the build commands, the former name and the license, and links to the other language
  - And no version history section is present
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: README.md (en) and README.fr.md (fr) re-read: sections product, use cases (11), screenshots docs/assets/img/screen-{list,detail,form,grid,desktop}.webp, website and download links, repository structure, AGNOS, build and test, former name Flutins, GPL v3 license; reciprocal language links; no version history. Script check: every local link and image path exists; CI claims checked in .github/workflows/flutter-build.yaml (flutter analyze, flutter test, build apk, build windows).
- **Assumptions**: Use cases drafted by the agent from the stakeholder's examples (insurance, moving, bailiff); website and features text taken from docs/index.html; volatile figures (test and requirement counts) left out to avoid staleness. Stale comment "README section 1" in docs/index.html left unchanged (no rendering effect).
