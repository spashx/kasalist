# ADR-EXP-004: Insurance report presentation

## Status
Accepted

## Context
Motivating requirements: RQ-EXP-010 (professional layout: cover, table of contents, running header and footer,
visual identity), RQ-EXP-011 (invoice annexes), RQ-EXP-012 (annex cross-references), RQ-EXP-013 (room valuation
summary) and RQ-EXP-014 (unreadable invoice annex), requested by the stakeholder in session YOL. They extend the
report content of RQ-EXP-007 and the rendering rules of RQ-EXP-008 decided by ADR-EXP-003 (DEC-EXP-012..014).
Visual identity: RQ-NFR-006 (warm sand, sage accent, Manrope), design system ADR-DSN-001 (FTR-DSN-001,
RQ-DSN-001, RQ-DSN-002). Media access: DEC-MED-011 (the service never touches files), RQ-SEC-004 (decrypted copies
only in temporary storage). PDF rendering of documents: ADR-OCR-001 (DEC-OCR-005 `PdfPageRasteriser` over pdfx,
DEC-OCR-012 renderer cache cleaning).

State of the code before this ADR (`lib/data/services/pdf_export_service_impl.dart`, 469 lines): cover, summary
and item pages built as `pw.MultiPage` with a "Page n / N" and date footer on every page, the cover included;
`PdfColors.grey300` table header; Roboto embedded (DEC-EXP-013); no table of contents, no running header, no room
summary; documents listed by name only. Forces:
- page numbers of later sections (items, annexes) must be printed in earlier ones (table of contents, item
  pages), but the `pdf` package lays a page out when it is added (`Document.addPage` calls `generate`) and its
  `TableOfContent` widget refuses `MultiPage` and has a fixed style;
- invoices are stored encrypted, as PDF or image files, and may be damaged;
- FTR-DSN-001 §10 excluded the report from the design system, which RQ-EXP-010 now contradicts.

Glyph coverage evidence (fontTools cmap of the bundled files, session YOL): Manrope 400/700/800 and Roboto cover
`€`, `œ`, `Œ`, `’`, French accents, `«»`, `…`, `–`, `—`, `•`, `·`, `°`, `×` and U+00A0; neither has U+202F (the
French digit-group separator of `intl`), which the `pdf` package lays out as a space without a glyph lookup.

## Decision

### DEC-EXP-015: Section-per-page report sequence
- **Statement**: The PDF export service SHALL apply a report sequence made of a cover `pw.Page` without header or footer, then one `pw.MultiPage` per section (table of contents, summary, each item sheet, room valuation) and one `pw.Page` per annex page, all with a running header (report title, owner name) and a footer (generation date, "Page n / N"), for an insurer-grade document (RQ-EXP-010, RQ-EXP-007).
- **Rationale**: Starting every section on a new page makes its first page number the page count before it is added, which needs no widget probe; the cover keeps a full-bleed identity band (zero margin). An annex page is a single `pw.Page` whose body is an `Expanded` column, so the invoice image is scaled into whatever space the heading leaves (a long item name cannot push it to an empty page); its footer is a `pw.DelayedWidget`, rebuilt when painted once the page count is final. Sub-section titles are wrapped with their first row in `pw.Inseparable` to avoid orphan titles. Supersedes DEC-EXP-012 (the footer is no longer printed on the cover).

### DEC-EXP-016: Two-pass report pagination
- **Statement**: The PDF export service SHALL apply a two-pass layout that builds the document once with provisional page numbers, records the first page of every section and annex, and rebuilds it with the recorded numbers until they are stable (at most three passes), for the table of contents and the annex cross-references (RQ-EXP-010, RQ-EXP-012).
- **Rationale**: `Document.addPage` lays pages out immediately and images are decoded only by `save`, so a discarded first pass costs layout only. The recorded pages also name the PDF destinations of the table of contents links and of the `pw.Outline` bookmarks.

### DEC-EXP-017: Embedded Manrope report typeface
- **Statement**: The PDF export service SHALL use the bundled Manrope 400, 700 and 800 TTF files as regular, bold and heading fonts, with Roboto Regular and Bold as per-weight glyph fallback, for the visual identity typeface with full character coverage (RQ-EXP-010, RQ-EXP-008, RQ-NFR-006).
- **Rationale**: Evidence in Context: Manrope covers every glyph the report and the RQ-EXP-008 test need; Roboto stays as fallback for scripts Manrope lacks (896 against 678 mapped code points). Supersedes DEC-EXP-013 (Roboto as main typeface).

### DEC-EXP-018: Design-token report style
- **Statement**: The report renderer SHALL use a `ReportStyle` deriving every PDF colour from `SemanticColors.light` and every size from `SemanticTokens` report tokens (type scale in points, page margin, photo boxes) and the shared spacing, radius and stroke tokens, for a report palette and typeface that follow the design system (RQ-EXP-010, RQ-DSN-001, ADR-DSN-001).
- **Rationale**: Print is always light, so the light semantic roles apply (sand ground for zebra rows and boxes, sage accent for bands, header rows and grand total, ink text). The report files enter the scope of the design-system check test (DEC-DSN-003), which also rejects `PdfColor(` and `PdfColors.` literals; FTR-DSN-001 §10 no longer excludes the report.

### DEC-EXP-019: First-appearance room valuation grouping
- **Statement**: The report SHALL use a pure `buildRoomValuation` function grouping the items by trimmed room name in order of first appearance, items without room last under the "No room" label, each line valued at `Item.value` (replacement value, else purchase price), with room subtotals and a grand total, for the room valuation summary (RQ-EXP-013, DEC-NFR-018).
- **Rationale**: The report keeps the order of the exported list (RQ-EXP-009) and the acceptance example of RQ-EXP-013 lists Office before Living room; `Item.value` is already the declared value of the cover and the totals (DEC-NFR-018).

### DEC-EXP-020: Rasterised invoice annexes
- **Statement**: The report SHALL use a `ReportAnnexLoader` that reads each invoice document of the reported items through `MediaStore`, renders every page of a file starting with the `%PDF` signature through the injected `PdfPageRasteriser` at 1600 pixels on the longest edge, embeds any other file as an image downscaled by `PhotoProcessor`, and keeps an annex without pages when reading or rendering fails, for numbered invoice annexes with an unreadable placeholder (RQ-EXP-011, RQ-EXP-014, RQ-SEC-004).
- **Rationale**: Reuses the pdfx rasteriser of DEC-OCR-005 (Android and Windows) and its cache cleaning (DEC-OCR-012, called after rendering, as the OCR service does); the signature test also catches a damaged file named `.pdf`. 1600 pixels is the photo bound of RQ-EXP-008 and gives about 145 dpi on an A4 page, legible for an invoice. Annexes are numbered A1, A2... in item order then document order.

## Consequences
- Easier: the insurer finds every proof from the item page (file name, annex number, page) and from the table of
  contents or the PDF bookmarks; the room table gives the cover per room.
- Harder: generation lays the document out two or three times; annexes add one page per invoice page.
- Constrained: `PdfExportServiceImpl` now requires a `PdfPageRasteriser` (fake in tests); every new report text
  is a `ReportTexts` field built from l10n (en and fr); any new report colour or size is a design-system token
  first (FTR-DSN-001 §0).
- DEC-EXP-012: superseded by DEC-EXP-015. DEC-EXP-013: superseded by DEC-EXP-017. DEC-EXP-014 is unchanged
  (request object, photo downscaling, output file name and location).

## Alternatives Considered
- `pw.TableOfContent` of the `pdf` package: rejected, it refuses `MultiPage`, has a fixed style and does not
  print annex references in the item pages.
- Placeholder widget probes recording the page during layout: rejected, sections starting on a new page give the
  same numbers with no custom widget.
- Embedding the invoice PDF pages as vector content: rejected, the `pdf` package cannot import pages of another
  PDF.
- Keeping Roboto as main typeface: rejected, RQ-EXP-010 requires the identity typeface.

## Diagram

```mermaid
classDiagram
    class PdfExportServiceImpl {
        +exportToPdf(PdfReportRequest request) Future~String~
    }
    class ReportAnnexLoader {
        +load(List~Item~ items) Future~List~ReportAnnex~~
    }
    class ReportAnnex {
        +int number
        +Item item
        +MediaAttachment document
        +List~MemoryImage~ pages
        +bool isReadable
    }
    class RoomValuation {
        +List~RoomValuationGroup~ groups
        +Money grandTotal
    }
    class RoomValuationGroup {
        +String room
        +List~Item~ items
        +Money subtotal
    }
    class ReportStyle {
        +ThemeData theme
        +TextStyle heading
    }
    class ReportPages {
        +cover() Page
        +contents() MultiPage
        +summary() MultiPage
        +item(int index) MultiPage
        +rooms() MultiPage
        +annex(ReportAnnex annex) List~Page~
    }
    class PdfPageRasteriser {
        <<interface>>
        +open(Uint8List pdf) Future~PdfDocumentSource~
        +cleanUp() Future~void~
    }
    class MediaStore {
        <<interface>>
        +read(String storageKey) Future~Uint8List~
    }
    PdfExportServiceImpl --> ReportAnnexLoader
    PdfExportServiceImpl --> ReportPages
    ReportAnnexLoader --> MediaStore
    ReportAnnexLoader --> PdfPageRasteriser
    ReportAnnexLoader --> ReportAnnex
    ReportPages --> ReportStyle
    ReportPages --> RoomValuation
    RoomValuation *-- RoomValuationGroup
```

```mermaid
sequenceDiagram
    participant N as ExportNotifier
    participant P as PdfExportServiceImpl
    participant L as ReportAnnexLoader
    participant M as MediaStore
    participant R as PdfPageRasteriser
    participant B as ReportPages
    N->>P: exportToPdf(request)
    P->>M: read photos (downscaled 1600 px)
    P->>L: load(items)
    loop each invoice document
        L->>M: read(storageKey)
        alt starts with %PDF
            L->>R: open(bytes), renderPage(1..n, 1600)
        else image
            L->>L: PhotoProcessor.forReport
        end
        Note over L: failure gives an annex without pages
    end
    L->>R: cleanUp()
    loop until page numbers are stable (max 3)
        P->>B: build cover, contents, summary, items, rooms, annexes
        B-->>P: first page of every section and annex
    end
    P->>P: save, write flutins_report_timestamp.pdf
    P-->>N: file path
```

```mermaid
stateDiagram-v2
    [*] --> Reading
    Reading --> RenderingPdf: %PDF signature
    Reading --> DecodingImage: other bytes
    Reading --> Unreadable: read error
    RenderingPdf --> Readable: every page rendered
    RenderingPdf --> Unreadable: render error
    DecodingImage --> Readable: image decoded
    DecodingImage --> Unreadable: undecodable
    Readable --> [*]
    Unreadable --> [*]
```
