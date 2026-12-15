# 3. Casos de uso e exemplos

Todos os exemplos estão em [`examples/`](../examples), compilam sem aviso e foram executados de verdade num AppServer Protheus; os PDFs resultantes estão em [`examples/output`](../examples/output). **Todos os dados são fictícios.**

Para rodar: compile `ex00_utilitarios.prw` (funções `U_H2PEsc` e `U_H2PSalva`) e os demais; chame `U_H2PEx01()` ... `U_H2PEx13()` (menos o 8, que é a rota de medição). Cada função devolve o caminho do PDF gravado em `/spool/h2p/` e a mensagem de erro em `cErro` (por referência).

---

## Exemplo 01 — Olá, mundo
[`ex01_ola_mundo.prw`](../examples/ex01_ola_mundo.prw) · <img src="img/ex01.png" width="180" align="right">

O menor uso possível: uma variável com HTML vira PDF. Mostra `U_JcH2pMem`, `@page`, CSS no `<style>`, cantos arredondados e a regra de ouro do tratamento de erro (`cErro` por referência, nada de tela dentro da função, para que ela funcione em job e em REST).

## Exemplo 02 — Fatura com tabela em várias páginas
[`ex02_fatura.prw`](../examples/ex02_fatura.prw) · <img src="img/ex02.png" width="180" align="right">

O caso mais comum no ERP: um documento montado a partir de registros. 70 itens inventados geram uma tabela de **2 páginas** com:

- `thead { display: table-header-group }`: o cabeçalho repete na página 2;
- `tr { break-inside: avoid }`: nenhuma linha é partida entre páginas;
- zebra com `tbody tr:nth-child(even)`, cabeçalho em flexbox, bloco de totais com borda arredondada;
- valores no padrão brasileiro com `Transform(nValor, "@E 999,999.99")`;
- **`U_H2PEsc()`** em todo texto que poderia vir de um cadastro (aqui `"Escola Modelo & Cia <Filial Centro>"`): o `&` e o `<` aparecem corretamente em vez de quebrar o HTML.

## Exemplo 03 — Etiquetas com QR Code e código de barras
[`ex03_etiquetas.prw`](../examples/ex03_etiquetas.prw) · <img src="img/ex03.png" width="180" align="right">

Doze etiquetas em uma folha A4, em **CSS grid** de 3 colunas (`grid-template-columns: repeat(3, 1fr)`), cada uma com um QR Code (`new QRCode(...)`) e um código de barras ITF (`JsBarcode(...)`). O laço em ADVPL monta um `id` único (`qr01`, `bc01`...) por etiqueta e acumula as chamadas num único `<script>`. O motor lê as chamadas como texto e desenha o QR/código de verdade no PDF: **nenhum JavaScript é executado**.

## Exemplo 04 — Relatório gerencial em paisagem
[`ex04_relatorio_vendas.prw`](../examples/ex04_relatorio_vendas.prw) · <img src="img/ex04.png" width="260" align="right">

`@page { size: A4 landscape }`, quatro cartões de indicadores em **flexbox** com `linear-gradient` e `box-shadow`, um **gráfico de colunas** e outro de **barras horizontais** feitos só com `div`s (alturas em `px` e larguras em `%` calculadas em ADVPL a partir dos dados) e uma tabela de resumo com variação percentual colorida. Mostra que dá para ter gráficos **sem** JavaScript nem SVG: o cálculo fica no ADVPL e o desenho no CSS.

> SVG inline genérico (`<svg><polyline/>...`) **não** é desenhado pelo motor. Para gráficos, use `div`s com altura/largura calculadas, como neste exemplo.

## Exemplo 05 — Certificado protegido por senha
[`ex05_certificado.prw`](../examples/ex05_certificado.prw) · <img src="img/ex05.png" width="260" align="right">

Certificado em paisagem com moldura em degradê dourado (um `div` com `background: linear-gradient(...)` e `padding: 4px` por trás de outro `div`), fonte serifada, texto centralizado e linhas de assinatura em flexbox. Depois de gerado, `U_JcPdfSenha` recebe os **bytes** do PDF e grava direto uma cópia que **pede senha para abrir** (RC4 128 bits em ADVPL), sem nunca gravar a versão aberta em disco. A senha do exemplo é `demo123`; o arquivo `examples/output/ex05_certificado.pdf` pede essa senha ao abrir.

## Exemplo 06 — Juntar PDFs (dossiê)
[`ex06_juntar_pdfs.prw`](../examples/ex06_juntar_pdfs.prw) · <img src="img/ex06.png" width="140" align="right">

Gera **três** documentos independentes (capa em A4 retrato, corpo de várias páginas, anexo em A4 **paisagem**), cada um com o próprio `@page`, e junta com `U_JcPdfJoin` passando os **bytes** dos PDFs (nenhum arquivo temporário). O resultado tem 5 páginas, com a orientação de cada parte preservada. O mesmo `U_JcPdfJoin` junta PDFs de qualquer origem (boleto + nota + laudo, por exemplo).

## Exemplo 07 — Lote de páginas (carnê)
[`ex07_lote_de_paginas.prw`](../examples/ex07_lote_de_paginas.prw) · <img src="img/ex07.png" width="160" align="right">

Seis parcelas de um carnê, **um HTML por página**, montados num array `{nome, html}` e entregues a `U_JcH2pPags`, que converte cada um e junta tudo num único PDF. É o lugar do antigo "um navegador por página + uma ferramenta de junção".

## Exemplo 09 — Boleto bancário com Pix
[`ex09_boleto_pix.prw`](../examples/ex09_boleto_pix.prw) · <img src="img/ex09.png" width="200" align="right">

Banco fictício ("Banco Exemplo 999"): cartão "Pague com Pix" com degradê e QR Code, recibo do pagador, ficha de compensação em tabela e **código de barras ITF de 44 dígitos**. O fator de vencimento, o dígito verificador módulo 11 do código de barras e o módulo 10 de cada campo da linha digitável são calculados em ADVPL (funções estáticas `H2PBolM10`/`H2PBolM11`). Mostra `JsBarcode` com `format: "ITF"` (quantidade par de dígitos) e `new QRCode(...)`.

## Exemplo 10 — Painel executivo (A4 paisagem)
[`ex10_painel_executivo.prw`](../examples/ex10_painel_executivo.prw) · <img src="img/ex10.png" width="260" align="right">

Faixa de título com degradê, 4 KPIs com mini gráfico de colunas (cor por variável CSS `--c`), **mapa de calor região × mês com a cor de cada célula calculada em ADVPL**, ranking com barras de degradê, barra de composição empilhada, tabela zebrada e metas com barra de progresso. Nenhuma biblioteca de gráficos e nenhum JavaScript: tudo é `div` com largura em `%`. Troque os arrays por uma consulta e vira o relatório do mês.

## Exemplo 11 — Crachás em lote
[`ex11_crachas.prw`](../examples/ex11_crachas.prw) · <img src="img/ex11.png" width="200" align="right">

Oito crachás 86 x 54 mm por folha A4 (grade 2 x 4). Cada um tem faixa e avatar com degradê na cor do departamento, iniciais em círculo (`border-radius: 50%`), sombra, **QR Code** e **código de barras ITF** da matrícula. O laço lê um array; com uma consulta ao cadastro, o mesmo código imprime centenas de crachás num job.

## Exemplo 12 — Proposta comercial de 5 páginas
[`ex12_proposta_comercial.prw`](../examples/ex12_proposta_comercial.prw) · <img src="img/ex12.png" width="420" align="right">

Capa em página inteira com degradê diagonal (`@page { margin: 0 }`), sumário com pontilhado, três quadros de destaque, **tabela de 30 itens que ocupa 2 páginas com cabeçalho repetido e linhas que não se partem**, caixa de total, condições e assinaturas. As seções começam em página nova com `break-before: page`. Com 5 ou 500 itens o documento se ajusta sozinho.

## Exemplo 13 — Etiquetas de expedição 100 x 150 mm
[`ex13_etiquetas_expedicao.prw`](../examples/ex13_etiquetas_expedicao.prw) · <img src="img/ex13.png" width="320" align="right">

O papel vem do CSS (`@page { size: 100mm 150mm }`) e cada volume ocupa uma página (`break-after: page`): serviço, "VOLUME 1/3", destinatário, CEP e UF em destaque, nota fiscal, rastreio, **ITF** e **QR Code**. É o formato da bobina de impressora térmica.

---

## Receitas rápidas

### Enviar o PDF por e-mail (sem gravar arquivo)
```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
If Empty(cErro)
	MemoWrite("/spool/temp/pedido.pdf", cPdf)          // anexos de e-mail do Protheus pedem um arquivo
	// ... TMailManager / MailSend com "/spool/temp/pedido.pdf" como anexo ...
	FErase("/spool/temp/pedido.pdf")
EndIf
```

### Devolver o PDF num REST seu
```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
oRest:setKeyHeaderResponse("Content-Type", "application/pdf")
oRest:setResponse(cPdf)
```

### Logotipo sem arquivo nenhum
```advpl
// grave o logotipo uma vez em base64 (ex.: num parâmetro ou num fonte) e use como data URI
cHtml += '<img src="data:image/png;base64,' + cLogoBase64 + '" style="height:40px">'
```

### Etiqueta térmica 80 mm
```css
@page { size: 80mm 50mm; margin: 2mm }
body  { font: 9px Arial, sans-serif; margin: 0 }
```

### Marca d'água "RASCUNHO" em todas as páginas
```html
<div style="position:fixed; top:40%; left:0; right:0; text-align:center;
            font-size:90px; color:rgba(200,0,0,.12)">RASCUNHO</div>
```
(`position: fixed` se repete em todas as páginas. O texto sai na horizontal: `transform` aceita só rotação em múltiplos de 90°, então não há marca d'água na diagonal.)

### Quebra de página entre documentos de um mesmo HTML
```html
<section style="page-break-after: always">...documento 1...</section>
<section>...documento 2...</section>
```
