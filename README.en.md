# Html2PDF (ADVPL/TLPP)

**An HTML + CSS to PDF converter written 100% in ADVPL/TLPP, for TOTVS Protheus.**
No browser, no `wkhtmltopdf`, no headless Chrome, no external library and nothing to install on the server: you pass a string of HTML to a function and get the bytes of a PDF back.

*Português: veja [README.md](README.md) (documentação completa em português em [`docs/`](docs)).*

> Author: **Julio** · juliocbarros339@gmail.com · license **MIT + Commons Clause** (free to use, **not for sale**) — see [LICENSE](LICENSE).

```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)      // HTML (string) -> PDF (bytes)
```

| 2-page invoice | Labels with QR Code and barcode | Sales dashboard (landscape) |
|---|---|---|
| <img src="docs/img/ex02.png" width="220"> | <img src="docs/img/ex03.png" width="220"> | <img src="docs/img/ex04.png" width="300"> |

*These PDFs were produced by the examples in this repository ([`examples/output`](examples/output)), with entirely fictitious data.*

## Why it exists

In Protheus, producing a nice-looking PDF usually means `FWMsPrinter` with hundreds of lines of coordinates, or installing a browser/tool on the server, or sending data to an external service. Html2PDF replaces that with HTML and CSS, which everybody can write and preview in a browser first:

- **Real layout**: block, inline, tables (header repeated on every page), lists, `float`, `position`, **flexbox**, **grid**, `calc()`, CSS variables, `@page`, `@media print`, rounded corners, shadows, gradients, opacity, rotation.
- **Browser-like pagination**: automatic page breaks, `page-break-*` / `break-*`, `break-inside: avoid` to keep rows whole, repeated `thead`/`tfoot`, widows and orphans.
- **Chrome fidelity**: calibrated against the Linux server's Chrome on a battery of 66 real ERP documents (**average similarity 0.87** on a 0–1 scale; **57 of 66** with the same page count as Chrome; the battery is not published). Method and numbers in [docs/06-fidelidade-e-desempenho.md](docs/06-fidelidade-e-desempenho.md) (Portuguese). It is not a browser: see the limits below.
- **QR Code and barcode (ITF)** really drawn in the PDF, reading the same `new QRCode(...)` / `JsBarcode(...)` calls a browser would run.
- **Fonts**: Arial/Times/Courier (the 12 base PDF fonts), **DejaVu Sans embedded in the source itself** (nothing to copy to the server) and **`@font-face` with TrueType** (file or base64 `data:`).
- **Images**: JPEG, PNG, BMP and GIF; from file, `data:` URI or `http(s)://` (with cache and timeout).
- **PDF password** (128-bit RC4 encryption **written in ADVPL**) and **PDF merge** (own PDF parser).
- **REST ready**: `POST /jc/h2p/pdf` takes HTML and returns the PDF.
- Runs in **jobs, REST and UI**; everything in memory (no temp files on the main path).

## Quick start

1. **Compile** the sources in [`src/`](src) into your RPO (and copy [`include/`](include) to your includes folder) (order and requirements: [docs/01-instalacao.md](docs/01-instalacao.md), in Portuguese).
2. **Call** it:

```advpl
#include "TOTVS.CH"

User Function MyPdf()

	Local cHtml := '<meta charset="windows-1252"><h1 style="color:#1f4e79">Hello, world!</h1><p>PDF made in <b>pure ADVPL</b>.</p>'
	Local cErro := ""
	Local cPdf  := ""

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If Empty(cErro)
		MemoWrite("/spool/my.pdf", cPdf)     // or attach it to an e-mail, or return it from a REST endpoint
	EndIf

Return
```

3. To see it all working, compile `ex00` to `ex07` in [`examples/`](examples) and call `U_H2PEx01()` … `U_H2PEx07()`. (`ex08` is a timing route for **test environments only**: do not compile it in production.)

## Entry points

| Function | What it does |
|---|---|
| `jc.h2p.U_JcH2pMem(cHtml, @cErro [, cBase [, cCs]])` | HTML string → PDF bytes (all in memory) |
| `jc.h2p.U_JcH2pArq(cHtml, cPdf)` | `.html` file on the server → `.pdf` file |
| `jc.h2p.U_JcH2pPags(aPages, cFolder, cOut)` | One HTML per page, merged into a single PDF |
| `jc.h2p.U_JcPdfJoin(aSources, cOut, @cErro)` | Merge ready-made PDFs (files or raw bytes) |
| `jc.h2p.U_JcPdfSenha(cSource, cOut, cPwd, @cErro [, cOwnerPwd])` | Password-protect a PDF (RC4 128) |
| `POST /jc/h2p/pdf?format=raw\|json&cs=utf8\|cp1252\|auto&img=0` | REST: body = HTML |

Full details, parameters and examples in Portuguese: [docs/02-uso.md](docs/02-uso.md).

## Examples

| Example | Shows |
|---|---|
| [`ex01_ola_mundo.prw`](examples/ex01_ola_mundo.prw) | The smallest possible use |
| [`ex02_fatura.prw`](examples/ex02_fatura.prw) | 70-line invoice: repeated table header, zebra rows, totals |
| [`ex03_etiquetas.prw`](examples/ex03_etiquetas.prw) | 12 labels in a CSS grid, each with a QR Code and a barcode |
| [`ex04_relatorio_vendas.prw`](examples/ex04_relatorio_vendas.prw) | Landscape dashboard: gradient cards, CSS-only charts |
| [`ex05_certificado.prw`](examples/ex05_certificado.prw) | Certificate with gradient frame, password protected |
| [`ex06_juntar_pdfs.prw`](examples/ex06_juntar_pdfs.prw) | Cover + body + landscape annex merged into one PDF |
| [`ex07_lote_de_paginas.prw`](examples/ex07_lote_de_paginas.prw) | 6-installment payment booklet, one HTML page each |

## Tested on Windows and Linux

| | Windows | Linux |
|---|---|---|
| AppServer | Protheus 7.00.260324P (release 2610) | Protheus 7.00.240223P |
| Machine | Intel Core i5-13420H laptop, 8 cores, 24 GB, SSD, Windows 11 Pro | Shared test server |
| Result | 18 sources + 9 in `examples/` compile with no warnings; the 7 examples run | Same |

The PDFs from both systems have the same text and the same drawing (except the time printed in ex01). Conversion time inside the AppServer, warm (median of 10 runs):

| Example | Pages | Windows (median, min–max) | Linux (median, min–max) |
|---|---|---|---|
| ex01 Hello, world | 1 | 41 ms (17–70) | 68 ms (67–287) |
| ex02 Invoice, 70 items | 2 | 467 ms (431–526) | 656 ms (650–719) |
| ex03 Labels, 12 with QR Code and barcode | 1 | 982 ms (822–1324) | 1511 ms (1482–1908) |
| ex04 Report with charts | 1 | 281 ms (225–359) | 330 ms (327–354) |
| ex05 Password-protected certificate (RC4 128-bit) | 1 | 102 ms (67–153) | 163 ms (162–183) |
| ex06 Dossier merging 3 PDFs | 5 | 526 ms (392–838) | 540 ms (532–684) |
| ex07 Payment booklet, 6-page batch | 6 | 592 ms (546–774) | 680 ms (660–811) |

Numbers vary between rounds and machines (up to about 65 % on Windows); treat them as orders of magnitude, not as a Windows-versus-Linux comparison. Details, method, caveats and how to reproduce with [`tools/medir_exemplos.py`](tools/medir_exemplos.py): [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho) (Portuguese).

## REST security

> The `POST /jc/h2p/pdf` endpoint converts **any HTML it receives** and has **no authentication of its own and no body-size/time limit**. Require authentication, put limits in front of it, and read [SECURITY.md](SECURITY.md) before exposing it. `img=0` only disables `http(s)` image downloads; local images under `RootPath` remain readable.

## Limits (read before adopting)

The engine **does not run JavaScript** (it only recognizes three script patterns: QR Code, ITF barcode, and the QR text in `var T=`); **generic inline SVG and `<canvas>` are not drawn**; there are no clickable links, background images (`background: url()`), CSS headers/footers or page numbers; text outside Windows-1252 (CJK, emoji, Cyrillic…) becomes `?`; `@font-face` is TrueType only. The complete, honest list is in [docs/04-referencia-html-css.md](docs/04-referencia-html-css.md) (Portuguese).

## Requirements

A Protheus AppServer with **TLPP** enabled. Developed on a **Linux AppServer, build 7.00.240223P**; the 18 sources and 7 examples also compile and run on a **Windows AppServer, build 7.00.260324P**, producing PDFs with the same text and drawing as Linux's (timings in [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho), Portuguese). It does not touch any Protheus table: it is plain text and byte processing.

## License

[MIT + Commons Clause](LICENSE): **anyone may use, study and modify it for free; nobody may sell it** (nor hosting or support whose value is Html2PDF itself). A plain-language summary (Portuguese) is in [LICENCA.md](LICENCA.md). The embedded DejaVu font keeps its own license ([THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)). Note: because it restricts selling, the license is **not "open source"** by the OSI definition — this project is *source-available*.

## Trademarks

Protheus and TOTVS are trademarks of TOTVS S.A.; Chrome and Google are trademarks of Google LLC; Windows and Microsoft are trademarks of Microsoft Corporation. This project is independent and is **not affiliated with, sponsored by or endorsed by** any of them.

## Author

**Julio** — ADVPL/TLPP developer · juliocbarros339@gmail.com
Every source carries `@author Julio | juliocbarros339@gmail.com`.
Feedback, questions and usage reports are welcome (open an issue or e-mail). Contributions are accepted under the same license: see [CONTRIBUTING.md](CONTRIBUTING.md) (Portuguese). Vulnerabilities: [SECURITY.md](SECURITY.md).
