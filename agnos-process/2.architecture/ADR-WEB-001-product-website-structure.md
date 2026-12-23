# ADR-WEB-001: Product website structure

## Status
Accepted

## Context
Flutins needs a public page that explains what the application is for and lets visitors download it
(FTR-WEB-001). The page is published by GitHub Pages from the repository, without a build server, and has to:

| Requirement | Need |
|---|---|
| RQ-WEB-001 | One self-contained page under `docs/` presenting the purpose, every feature grouped by user benefit, screenshots and the insurance report; every asset stored under `docs/` (works offline) |
| RQ-WEB-002 | Download links to the Android APK and the Windows build in the first screen and in a download section |
| RQ-WEB-003 | Binaries published as a GitHub release when a `v*` tag is pushed (workflow artifacts need a login and expire) |
| RQ-WEB-004 | French or English content from the browser language, with a switch |
| RQ-WEB-005 | No horizontal scroll from 360 to 1920 CSS pixels |
| RQ-WEB-006 | Contrast >= 4.5:1 for every text colour; every colour, font and spacing value from design tokens declared once and aligned with the application tokens |

Forces: the repository has no web tool chain (Flutter only) and the maintainers should not have to learn one;
the page must look like the application, whose visual identity is defined by the design system ADR-DSN-001
(three token tiers in `lib/core/theme/design_tokens.dart`, palette "Sérénité" of DEC-DOS-004, bundled Manrope);
GitHub Pages "deploy from a branch" serves the `/docs` folder of the default branch as static files.

Design system: this ADR applies ADR-DSN-001 (DEC-DSN-001 three-tier tokens, DEC-DSN-002 semantic consumption,
RQ-DSN-001, RQ-DSN-003) to the website; the website token file mirrors the application tokens instead of
defining a second identity.

## Decision

### DEC-WEB-001: Static single page in docs folder
- **Statement**: The website SHALL use one static HTML page `docs/index.html` with hand-written CSS and vanilla JavaScript under `docs/assets/`, self-hosted fonts and images, no framework, no CDN and no external request, served by GitHub Pages from the `/docs` folder with a `.nojekyll` marker, for an offline-capable product presentation (RQ-WEB-001).
- **Rationale**: Nothing to build or update, no supply chain, the page opens from `file://` exactly as on GitHub Pages (verified with Playwright: 0 failed and 0 external requests); `.nojekyll` stops Jekyll from processing the folder.

### DEC-WEB-002: Custom-property token mirror
- **Statement**: The website SHALL declare its design tokens once as CSS custom properties in `docs/assets/css/tokens.css`, in a global tier with the names and values of `GlobalTokens`, a documented web extension tier (large spacing, type scale, shadows, colour mixes of global colours only), a semantic tier with the role names of `SemanticColors` and a `.theme-night` scope rebinding the roles to the dark values, and the other stylesheets SHALL read only `var()` references, for visual parity with the application and contrast control (RQ-WEB-006, RQ-WEB-005, ADR-DSN-001).
- **Rationale**: Same tier structure as DEC-DSN-001, so a palette change is applied in two mirrored files; a scan script finds 0 colour, font or length literal outside `tokens.css`, and the WCAG ratio of every text/background pair is computed from the token file (minimum 4.84:1). Media-query widths cannot read custom properties: they repeat the token values named in a comment.

### DEC-WEB-003: Language attribute switch
- **Statement**: The website SHALL hold both languages in the markup, each text marked `data-lang="en"` or `data-lang="fr"`, and SHALL use a stylesheet rule hiding the language that differs from `<html lang>` plus a script `docs/assets/js/site.js`, loaded in `<head>`, that sets `<html lang>` from the stored choice, else from `navigator.language`, and swaps the translated attributes (`alt`, `aria-label`, meta description), for bilingual content without a second page (RQ-WEB-004).
- **Rationale**: One page keeps one URL and one layout to verify; hidden text uses `display: none`, so assistive technologies read only the active language; setting `lang` before the first paint avoids a flash of the other language; the choice is kept in `localStorage` and the page still works when storage is unavailable.

### DEC-WEB-004: Latest-release download links
- **Statement**: The website SHALL point every download action to `https://github.com/spashx/kasalist/releases/latest`, the first-screen action leading to the download section that holds one Android and one Windows link with their minimum system versions, for downloads that never go stale (RQ-WEB-002).
- **Rationale**: The latest-release URL always resolves to the newest published release, so the page needs no edit per version; the asset file names hold the version tag, which forbids a fixed direct-file URL.

### DEC-WEB-005: Tag-triggered release job
- **Status**: Superseded by ADR-WEB-002 (DEC-WEB-006 to DEC-WEB-010): the build workflow no longer publishes releases.
- **Statement**: The build workflow `.github/workflows/flutter-build.yaml` SHALL apply a `release` job, run only for `refs/tags/v*` after the Android and Windows jobs, that downloads their artifacts, zips the Windows application and publishes both files with `softprops/action-gh-release@v2`, with `contents: write` granted to that job only, for release asset publication (RQ-WEB-003).
- **Rationale**: Reuses the binaries already built and tested by the existing jobs, which stay unchanged; the workflow keeps `contents: read` everywhere else (least privilege); the action is pinned to its major version.

## Consequences
- DEC-WEB-001: editing the page means editing HTML by hand; there is no templating, so each text exists twice (EN and FR) side by side, which keeps translations reviewable in one place.
- DEC-WEB-002: a change of `lib/core/theme/design_tokens.dart` global or semantic values SHALL be repeated in `docs/assets/css/tokens.css` (no generator); the favicon SVG, a standalone image, repeats two global colours and is the only recorded exception.
- DEC-WEB-003: the HTML is about twice as long; search engines index both languages from one URL; without JavaScript the page shows English.
- DEC-WEB-004: the links work only after a first release has been published (ADR-WEB-002); before that, the latest-release URL shows an empty releases page.
- DEC-WEB-005 (superseded by ADR-WEB-002): publishing a version meant pushing a tag such as `v3.1.0`.
- The report images `docs/assets/img/report-1.png` to `report-3.png` are copies of a generated sample report; they must be refreshed when the report layout changes (FTR-EXP-001).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-WEB-002 | Website tokens drift from the application tokens | Same names and tiers; header comment of `tokens.css` names the source file |
| DEC-WEB-003 | A text added in one language only | Each `data-lang="en"` element sits next to its `data-lang="fr"` twin; Playwright check compares both renderings |
| DEC-WEB-005 | Release created from a failing build | `needs: [android, windows]`, which themselves need `analyze-test` |

## Alternatives Considered
- **Static site generator (Jekyll, Hugo, Astro)**: rejected, a build tool chain and a theme to maintain for a single page; Jekyll themes also pull remote fonts and scripts, against RQ-WEB-001.
- **CSS framework or external design system (Tailwind, Bootstrap, Material Web)**: rejected, a second visual identity next to ADR-DSN-001 and a CDN or build step; the mirrored token file gives the same consistency with the application's own system.
- **Two pages `index.html` and `fr/index.html`**: rejected, the layout and the assets would be duplicated and verified twice, and the language detection would need a redirect.
- **Translations in a JavaScript dictionary**: rejected, the content would be invisible without JavaScript and to crawlers.
- **Direct links to the workflow artifacts**: rejected, artifacts need a GitHub login and expire after their retention period (RQ-WEB-003 rationale).

## Diagram

Static view: website files, token tiers and their sources (RQ-WEB-001, RQ-WEB-006, DEC-WEB-001, DEC-WEB-002).

```mermaid
classDiagram
    class IndexHtml {
        <<docs/index.html>>
        +data-lang en / fr texts
        +sections hero..download
    }
    class TokensCss {
        <<docs/assets/css/tokens.css>>
        +global tier (GlobalTokens values)
        +web extension tier
        +semantic tier (SemanticColors.light)
        +.theme-night (SemanticColors.dark)
    }
    class SiteCss {
        <<docs/assets/css/site.css>>
        +var() references only
    }
    class SiteJs {
        <<docs/assets/js/site.js>>
        +detectLanguage()
        +applyLanguage(language)
        +setNavOpen(open)
    }
    class DesignTokensDart {
        <<lib/core/theme/design_tokens.dart>>
        +GlobalTokens
        +SemanticColors
    }
    class Assets {
        +Manrope fonts
        +screenshots, report pages
    }
    class ReleaseJob {
        <<flutter-build.yaml release>>
        +APK + Windows zip
    }
    IndexHtml --> TokensCss
    IndexHtml --> SiteCss
    IndexHtml --> SiteJs
    IndexHtml --> Assets
    SiteCss ..> TokensCss : var()
    TokensCss ..> DesignTokensDart : mirrors (ADR-DSN-001)
    IndexHtml ..> ReleaseJob : links to releases/latest (DEC-WEB-004)
```

Dynamic view: language selection and download (RQ-WEB-002, RQ-WEB-004, DEC-WEB-003, DEC-WEB-004).

```mermaid
sequenceDiagram
    actor Visitor
    participant Page as index.html
    participant Js as site.js
    participant Store as localStorage
    participant Releases as GitHub releases/latest
    Visitor->>Page: open page
    Page->>Js: load in head
    Js->>Store: read stored language
    alt no stored choice
        Js->>Js: navigator.language starts with fr ? fr : en
    end
    Js->>Page: set html lang (CSS hides the other language)
    Visitor->>Js: select EN or FR
    Js->>Store: remember choice
    Js->>Page: set html lang, alt, aria-label, title
    Visitor->>Page: Download (first screen)
    Page-->>Visitor: scroll to download section
    Visitor->>Releases: Android APK or Windows ZIP link
```

Dynamic view: release publication on a version tag (RQ-WEB-003, DEC-WEB-005, superseded: see ADR-WEB-002).

```mermaid
stateDiagram-v2
    [*] --> AnalyzeTest : push tag v*
    AnalyzeTest --> BuildAndroid
    AnalyzeTest --> BuildWindows
    BuildAndroid --> Release : artifact flutins-android-apk
    BuildWindows --> Release : artifact flutins-windows-x64
    Release --> Published : zip Windows app, action-gh-release@v2
    Published --> [*]
```
