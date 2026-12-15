<h1 align="center">Html2PDF for ADVPL/TLPP</h1>

<p align="center"><b>Write the document in HTML and CSS. Protheus hands you the PDF.</b><br>
No browser, no headless Chrome, no <code>wkhtmltopdf</code>, no external service and nothing to install on the server:<br>
<b>20,000 lines of pure ADVPL/TLPP</b> and one function call.</p>

<p align="center"><i>Português: <a href="README.md">README.md</a> (full documentation in Portuguese under <a href="docs">docs/</a>)</i></p>

```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)      // HTML (string)  ->  PDF (bytes), in memory, inside the AppServer
```

<table>
<tr>
<td align="center"><img src="docs/img/ex09.png" width="230"><br><b>Payment slip with Pix</b><br><sub>QR Code, barcode and digitable line computed in ADVPL</sub></td>
<td align="center"><img src="docs/img/ex12.png" width="480"><br><b>5-page commercial proposal</b><br><sub>full-bleed cover, table of contents, paginating table, signatures</sub></td>
<td align="center"><img src="docs/img/ex11.png" width="230"><br><b>Batch ID badges</b><br><sub>8 per sheet, color per department, QR and barcode</sub></td>
</tr>
<tr>
<td colspan="2" align="center"><img src="docs/img/ex10.png" width="640"><br><b>Executive dashboard, A4 landscape</b><br><sub>KPIs, heat map, ranking, goals: just HTML and CSS, no charting library</sub></td>
<td align="center"><img src="docs/img/ex13.png" width="230"><br><b>100 x 150 mm shipping labels</b><br><sub>paper size set in CSS, one per page</sub></td>
</tr>
</table>

*Every PDF above comes out of the examples in this repository ([`examples/`](examples), ready-made PDFs in [`examples/output`](examples/output)), with entirely fictitious data.*

> Author: **Julio** · juliocbarros339@gmail.com · license **MIT + Commons Clause** (free to use, **not for sale**) — see [LICENSE](LICENSE).

---

## Documents in Protheus no longer have to hurt

Anyone who has built a payment slip, a DANFE, a quote or a management report in Protheus knows the routine: `FWMsPrinter`, hundreds of `Say`, `Box` and `Line` calls with hand-picked coordinates, hand-written page control, and a test run inside the ERP for every 2 mm adjustment. Or a browser installed on the server, or a third-party service receiving the company's data.

Html2PDF replaces all that with **HTML and CSS**: what everybody already knows, what you can preview in a browser before it goes into the ERP, and what a designer can tweak alone.

<table>
<tr><th>Before: hand-placed coordinates</th><th>Now: HTML</th></tr>
<tr><td>

```advpl
oPrn:Say(40, 30, "Invoice 0001234", oF18)
oPrn:Box(80, 30, 120, 560)
For nI := 1 To Len(aItems)
  oPrn:Say(nLin, 40,  aItems[nI,1], oF10)
  oPrn:Say(nLin, 380, Transform(aItems[nI,2], ;
           "@E 999,999.99"), oF10)
  nLin += 14
  If nLin > 780        // pagination:
    oPrn:EndPage()     // up to you
    oPrn:StartPage()
    nLin := 80
    // and redraw the header...
  EndIf
Next
```

</td><td>

```advpl
cHtml := "<h1>Invoice 0001234</h1><table>"
cHtml += "<thead><tr><th>Item</th><th>Amount</th></tr></thead>"
For nI := 1 To Len(aItems)
  cHtml += "<tr><td>" + aItems[nI,1] + "</td><td>" + ;
           Transform(aItems[nI,2], "@E 999,999.99") + "</td></tr>"
Next
cHtml += "</table>"

// repeated header, page breaks and
// rows that never split: the engine does it
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
```

</td></tr>
</table>

## What it changes in practice

- **A new document in hours, not days.** Layout is CSS: color, grid, gradient, border, typography. What a designer hands over in HTML goes almost straight into the ERP.
- **One visual standard for everything.** Payment slip, quote, statement, label, contract and dashboard share the same CSS; rebranding is editing one style block.
- **Zero infrastructure.** Nothing to install, license, update or watch on the server. Works in **jobs, REST and screens**, on **Linux and Windows** AppServers, and company data never leaves the AppServer.
- **Same output everywhere.** The PDF is identical in the 3 a.m. job, in the portal's REST call and in the user's routine: it depends on no printer, no driver, no screen resolution.
- **You can test outside the ERP.** The HTML opens in a browser, and a [tool](tools/comparar_com_chrome.py) measures the difference against Chrome.

## See what it can do

### Payment slip with Pix, from the math to the drawing — [`ex09_boleto_pix.prw`](examples/ex09_boleto_pix.prw)

<img src="docs/img/ex09.png" width="360" align="right">

A "Pay with Pix" card with gradient and QR Code, the payer's receipt, a bank compensation slip in a table and a **44-digit ITF barcode**. The due-date factor, the mod-11 check digit of the barcode and the mod-10 digit of each field of the digitable line are all computed inside the example, in ADVPL.

```advpl
cBarra := Left(cBase, 4) + H2PBolM11(cBase) + SubStr(cBase, 5)   // mod-11 check digit
// ...and in the HTML:  JsBarcode("#bc", "99991169200001234560001234567800000000123090", {format: "ITF"});
//                      new QRCode(document.getElementById("qrpix"), {text: "<Pix payload>"});
```

The engine reads those `JsBarcode` and `QRCode` calls (it does not run JavaScript) and **draws the bars and the QR for real in the PDF**, as vector graphics.

<br clear="right">

### Executive dashboard without a BI tool — [`ex10_painel_executivo.prw`](examples/ex10_painel_executivo.prw)

<img src="docs/img/ex10.png" width="520" align="right">

A gradient title bar; four KPIs with mini column charts; a **region × month heat map whose cell colors are computed in ADVPL** (light to dark blue by value); ranking and composition bars made of `div` elements with `%` widths; a zebra table via `:nth-child(even)`; goals with progress bars.

```advpl
cHtml += '<td style="background:#' + H2PPnlHex(Int(232 - (nT * 211))) + ... + '">' + cValToChar(nV) + '</td>'
```

No charting library, no JavaScript. Swap the array for a `SELECT` and the dashboard becomes the monthly report.

<br clear="right">

### Multi-page business documents — [`ex12_proposta_comercial.prw`](examples/ex12_proposta_comercial.prw)

<img src="docs/img/ex12.png" width="100%">

A **full-bleed** cover with a diagonal gradient, a table of contents with dotted leaders, highlight boxes, justified text, an **item table that takes as many pages as it needs, repeating its header and never splitting a row**, forced page breaks between sections and a signature block. It is the kind of document that usually comes out of a word processor; here it comes out of the quote, instantly, with 5 or 500 items.

### Badges, ID cards and labels in batch — [`ex11_crachas.prw`](examples/ex11_crachas.prw), [`ex13_etiquetas_expedicao.prw`](examples/ex13_etiquetas_expedicao.prw), [`ex03_etiquetas.prw`](examples/ex03_etiquetas.prw)

<img src="docs/img/ex11.png" width="300" align="left" hspace="12">

Eight badges per A4 sheet, one per employee, built from an array: gradient strip and avatar in the department color, initials in a circle (`border-radius: 50%`), shadow, a **QR Code** for the record and an **ITF barcode** for the employee number. Replace the array with a query on the employee table and the same function prints 500 badges in a job.

The shipping labels use the CSS feature that surprises people most: the **paper size** (`@page { size: 100mm 150mm }`) and the page break (`break-after: page`) give one label per page, ready for the thermal-printer roll.

<br clear="left">

## Want to see it running in 5 minutes?

1. **Compile** the sources in [`src/`](src) into your RPO and copy [`include/`](include) to your includes folder (order and requirements in [docs/01-instalacao.md](docs/01-instalacao.md), Portuguese).
2. **Call** the function:

```advpl
#include "TOTVS.CH"

User Function MyPdf()

	Local cHtml := '<meta charset="windows-1252"><h1 style="color:#1f4e79">Hello, world!</h1><p>PDF generated in <b>pure ADVPL</b>.</p>'
	Local cErro := ""
	Local cPdf  := ""

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If Empty(cErro)
		MemoWrite("/spool/my.pdf", cPdf)     // or attach it to an e-mail, or return it from REST
	EndIf

Return
```

3. To see the 12 examples working, compile `ex00` to `ex07` and `ex09` to `ex13` from [`examples/`](examples) and call `U_H2PEx01()` ... `U_H2PEx13()` (except 8). `ex08` is a timing route **for test environments only**: do not compile it in production.

## Recipes in a few lines

```advpl
// Password-protected PDF (RC4 128-bit, written in ADVPL), ready to attach to an e-mail
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
MemoWrite("/spool/statement.pdf", cPdf)
jc.h2p.U_JcPdfSenha("/spool/statement.pdf", "/spool/statement_prot.pdf", SubStr(cTaxId, 1, 6), @cErro)

// Cover + body + annex (portrait and landscape) in a single PDF
jc.h2p.U_JcPdfJoin({"/spool/cover.pdf", "/spool/body.pdf", "/spool/annex.pdf"}, "/spool/dossier.pdf", @cErro)

// One HTML page per employee, all in one PDF (payslips, booklets, reports...)
cErro := jc.h2p.U_JcH2pPags(aPages, "/spool/", "/spool/payslips.pdf")

// The same HTML straight to the printer, no PDF (standard Protheus dialog)
lOk := jc.h2p.U_JcH2pImp({cHtml}, @cErro)
```

And over REST, so any system (portal, app, another ERP) can ask for a PDF: `POST /jc/h2p/pdf` takes the HTML and returns the bytes. **Protect the endpoint** (see [REST security](#rest-security)).

## Why you can trust it

- **Real layout**: block, inline, tables (header repeated on every page), lists, `float`, `position`, **flexbox**, **grid**, `calc()`, CSS variables `var()`, `@page`, `@media print`, rounded corners, shadows, gradients, opacity, rotation.
- **Browser-like pagination**: automatic breaks, `page-break-*` / `break-*` (and `break-inside: avoid` so table rows are never split), repeated `thead`/`tfoot`, widows and orphans.
- **Fidelity to Chrome**: calibrated against the Linux server's Chrome on a battery of 66 real ERP documents (**average similarity 0.87** on a 0-to-1 scale; **57 of 66** with the same page count as Chrome; the battery is not published). On production documents (payment slip, DANFE, statements) the result can be **pixel-identical**. Method and numbers in [docs/06-fidelidade-e-desempenho.md](docs/06-fidelidade-e-desempenho.md) (Portuguese). It is not a browser: see the limits below.
- **QR Code and ITF barcode** actually drawn, reading the same `new QRCode(...)` / `JsBarcode(...)` calls a browser would run.
- **Fonts**: Arial/Times/Courier (the 12 base PDF fonts), **DejaVu Sans embedded in the source itself** (nothing to copy to the server) and **`@font-face` with TrueType** (file or base64 `data:`).
- **Images**: JPEG, PNG, BMP and GIF; from file, `data:` URI or `http(s)://` (with cache and timeout).
- **PDF password** (128-bit RC4 in ADVPL) and **PDF merge** (own PDF parser).
- **Direct printing** (`U_JcH2pImp`) with its own TrueType rasterizer, so `@font-face` text prints the same as the PDF.
- **Everything in memory**: no temporary file on the main path.

### How it works inside

```mermaid
flowchart LR
    A[HTML + CSS] --> B[DOM]
    B --> C[CSS cascade<br/>var, calc, @media]
    C --> D[Layout<br/>block, table, flex, grid]
    D --> E[Pagination<br/>thead, break-*]
    E --> F[PDF writer<br/>fonts, QR, images, RC4]
    F --> G[(PDF bytes)]
```

All written in ADVPL/TLPP, with no external library. Full architecture in [docs/05-arquitetura.md](docs/05-arquitetura.md) (Portuguese).

## Entry points

| Function | What it does |
|---|---|
| `jc.h2p.U_JcH2pMem(cHtml, @cErro [, cBase [, cCs]])` | HTML string → PDF bytes (all in memory) |
| `jc.h2p.U_JcH2pArq(cHtml, cPdf [, cPaper [, lWin]])` | `.html` file on the server → `.pdf` file (`cPaper`: paper when the HTML has no `@page size`; `lWin`: Windows-Chrome Courier/Consolas metrics) |
| `jc.h2p.U_JcH2pPags(aPages, cFolder, cOut)` | One HTML per page, merged into a single PDF |
| `jc.h2p.U_JcPdfJoin(aSources, cOut, @cErro)` | Merge ready-made PDFs (files or raw bytes) |
| `jc.h2p.U_JcPdfSenha(cSource, cOut, cPwd, @cErro [, cOwnerPwd])` | Password-protect a PDF (RC4 128) |
| `jc.h2p.U_JcH2pImp(aHtmls, @cErro ...)` | Print straight to the printer, no PDF |
| `POST /jc/h2p/pdf?format=raw\|json&cs=utf8\|cp1252\|auto&img=0` | REST: body = HTML |

Full details, parameters and examples in Portuguese: [docs/02-uso.md](docs/02-uso.md).

## Examples

| Example | What it shows |
|---|---|
| [`ex01_ola_mundo.prw`](examples/ex01_ola_mundo.prw) | The smallest use: a variable with HTML → PDF |
| [`ex02_fatura.prw`](examples/ex02_fatura.prw) | 70-item invoice: repeated table header, zebra, totals, `Transform()` |
| [`ex03_etiquetas.prw`](examples/ex03_etiquetas.prw) | 12 labels in a CSS grid, each with QR Code and barcode |
| [`ex04_relatorio_vendas.prw`](examples/ex04_relatorio_vendas.prw) | A4 landscape dashboard: gradient cards, CSS-only bar charts |
| [`ex05_certificado.prw`](examples/ex05_certificado.prw) | Certificate with gradient frame, password-protected |
| [`ex06_juntar_pdfs.prw`](examples/ex06_juntar_pdfs.prw) | Cover + body + annex (portrait and landscape) merged into one PDF |
| [`ex07_lote_de_paginas.prw`](examples/ex07_lote_de_paginas.prw) | 6-installment booklet, one HTML page per installment, all in one PDF |
| [`ex09_boleto_pix.prw`](examples/ex09_boleto_pix.prw) | **Payment slip with Pix**: QR Code, 44-digit ITF, mod-10/11 check digits |
| [`ex10_painel_executivo.prw`](examples/ex10_painel_executivo.prw) | **Executive dashboard**: KPIs, computed heat map, ranking, goals |
| [`ex11_crachas.prw`](examples/ex11_crachas.prw) | **Batch badges**: gradient avatar, QR Code and barcode per person |
| [`ex12_proposta_comercial.prw`](examples/ex12_proposta_comercial.prw) | **5-page proposal**: cover, contents, paginating table, signatures |
| [`ex13_etiquetas_expedicao.prw`](examples/ex13_etiquetas_expedicao.prw) | **100 x 150 mm labels**: paper from CSS, one per page, ITF and tracking QR |

## Tested on Windows and Linux

| | Windows | Linux |
|---|---|---|
| AppServer | Protheus 7.00.260324P (release 2610) | Protheus 7.00.240223P |
| Machine | Intel Core i5-13420H laptop, 8 cores, 24 GB, SSD, Windows 11 Pro | Shared test server |
| Result | the sources and examples 01 to 07 compile with no warnings and run | The sources and all 12 examples compile with no warnings and run |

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

Numbers vary between rounds and machines (up to about 65 % on Windows); treat them as orders of magnitude, not as a Windows-versus-Linux comparison. Examples 09 to 13 have only been run on Linux (the PDF produced by the ADVPL is pixel-identical to the one from the same HTML sent straight to the engine) and take about 0.6 to 1.4 s each on a shared server; they have not been run on Windows yet. Details, method and how to reproduce with [`tools/medir_exemplos.py`](tools/medir_exemplos.py): [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho) (Portuguese).

## REST security

> The `POST /jc/h2p/pdf` endpoint converts **any HTML it receives** and has **no authentication of its own and no body-size/time limit**. Require authentication, put limits in front of it, and read [SECURITY.md](SECURITY.md) before exposing it. `img=0` only disables `http(s)` image downloads; local images under `RootPath` remain readable.

## Limits (read before adopting)

The engine **is not a browser and does not run JavaScript** (it only recognizes three script patterns: QR Code, ITF barcode, and the QR text in `var T=`); **generic inline SVG and `<canvas>` are not drawn**; only linear gradients (no radial or conic); no `writing-mode`, `text-shadow`, clickable links, background images (`background: url()`), CSS headers/footers or page numbers; text outside Windows-1252 (CJK, emoji, Cyrillic…) becomes `?`; `@font-face` is TrueType only. The complete, honest list is in [docs/04-referencia-html-css.md](docs/04-referencia-html-css.md) (Portuguese). If your document fits these limits (and the vast majority of ERP documents do), it comes out.

## Requirements

A Protheus AppServer with **TLPP** enabled. Developed on a **Linux AppServer, build 7.00.240223P**; the sources and examples 01 to 07 also compile and run on a **Windows AppServer, build 7.00.260324P**, producing PDFs with the same text and drawing as Linux's (timings in [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho), Portuguese). It does not touch any Protheus table: it is plain text and byte processing.

## License

[MIT + Commons Clause](LICENSE): **anyone may use, study and modify it for free; nobody may sell it** (nor hosting or support whose value is Html2PDF itself). A plain-language summary (Portuguese) is in [LICENCA.md](LICENCA.md). The embedded DejaVu font keeps its own license ([THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)). Note: because it restricts selling, the license is **not "open source"** by the OSI definition — this project is *source-available*.

## Trademarks

Protheus and TOTVS are trademarks of TOTVS S.A.; Chrome and Google are trademarks of Google LLC; Windows and Microsoft are trademarks of Microsoft Corporation. This project is independent and is **not affiliated with, sponsored by or endorsed by** any of them. "Banco Exemplo" and every name, amount, tax ID, e-mail and number in the examples are fictitious.

## Author

**Julio** — ADVPL/TLPP developer · juliocbarros339@gmail.com
Every source carries `@author Julio | juliocbarros339@gmail.com`.
Suggestions, questions and usage reports are welcome (open an issue or write by e-mail). Contributions are accepted under the same license: see [CONTRIBUTING.md](CONTRIBUTING.md). Vulnerabilities: [SECURITY.md](SECURITY.md).
