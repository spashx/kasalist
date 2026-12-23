# ADR-NFR-006: Public address alignment

## Status
Accepted

## Context
ADR-NFR-005 renamed the product to "KasaList" (RQ-NFR-008) but kept the repository address, the website address
and the SonarCloud key under the former name (DEC-NFR-028). The stakeholder asked in session UXE to align them.

State observed on 2026-12-22, before any release:
- `spashx/flutins` is private, without GitHub Pages and without release: `https://spashx.github.io/flutins/`
  answers 404, so no visitor holds a working link to the website or to a download.
- The former addresses appear in `README.md`, `README.fr.md`, `docs/index.html` (canonical, Open Graph, source and
  download links), `sonar-project.properties` and `.vscode/settings.json` (text search).
- The application code (`lib/`) holds none of these addresses.

Requirements motivating the decision: RQ-NFR-008, RQ-WEB-001, RQ-WEB-002, RQ-WEB-007.
Design system: no visual value changes (ADR-DSN-001 unaffected).

## Decision

### DEC-NFR-030: KasaList public addresses
- **Statement**: The repository files SHALL use `https://github.com/spashx/kasalist`, `https://spashx.github.io/kasalist/` and the SonarCloud key `spashx_kasalist` for every public address of the project.
- **Rationale**: These addresses are read by visitors, unlike the stored-data identifiers of DEC-NFR-027 and DEC-NFR-028, which stay unchanged; nothing published depends on the former ones yet, so the change costs least before the first release.

## Consequences
- The repository and the SonarCloud project have to be renamed by their owner; until then the new links and the
  SonarCloud scan fail. The pull request is therefore merged after both renamings.
- GitHub redirects the former repository address (web and git) as long as no new repository takes the name
  `flutins`; it does not redirect the former GitHub Pages address.
- `product_identity_test.dart` fails if a former address comes back in the public pages or the SonarCloud settings.
- Completed plans keep the former address as a record of what was done.

| Risk | Mitigation |
|---|---|
| Pull request merged before the renaming | Order of operations stated in the pull request |
| Local clones on the former address | Redirected by GitHub; `git remote set-url` recommended |

## Alternatives Considered
- Keep the former addresses: rejected, visitors would see two names for one product.
- Rename the stored-data identifiers too: rejected, existing installations would lose their data (DEC-NFR-028).
- Custom domain for the website: not retained, not requested; possible later without changing the repository name.

## Diagram

Static view: public addresses and unchanged identifiers.

```mermaid
classDiagram
    class PublicAddresses {
        repository = "github.com/spashx/kasalist"
        website = "spashx.github.io/kasalist"
        sonarKey = "spashx_kasalist"
    }
    class PublicPages {
        README.md
        README.fr.md
        docs/index.html
    }
    class SonarSettings {
        sonar-project.properties
        .vscode/settings.json
    }
    class StoredDataIdentifiers {
        <<unchanged>>
        com.spashx.flutins
        flutins.db
        flutinsbackup
    }
    class ProductIdentityTest
    PublicPages --> PublicAddresses
    SonarSettings --> PublicAddresses
    ProductIdentityTest ..> PublicPages : no former address
    ProductIdentityTest ..> SonarSettings : no former address
    ProductIdentityTest ..> StoredDataIdentifiers : kept
```

Dynamic view: order of the renaming.

```mermaid
sequenceDiagram
    actor Owner
    participant GH as GitHub
    participant SC as SonarCloud
    participant PR as Pull request
    Owner->>GH: rename repository to kasalist
    GH-->>Owner: former address redirected
    Owner->>SC: change project key to spashx_kasalist
    Owner->>PR: merge
    PR->>GH: links and Sonar key on main
    Owner->>GH: make public, enable Pages on main /docs
    GH-->>Owner: spashx.github.io/kasalist online
```
