# 4. Referência de suporte HTML/CSS

Este documento descreve o que o conversor `jc.h2p` realmente faz, levantado **lendo o código** em [`src/`](../src) (Entrada, Html, Layout, Pdf). Nada aqui vem de conhecimento geral de CSS. Os itens marcados **não confirmado** foram deduzidos da ausência de código e não de um teste; se você testar algum, uma *issue* ou *pull request* com o resultado é bem-vinda. Onde não foi possível confirmar pelo código, o item diz **não confirmado**. O código-fonte é a verdade.

## 0. Visão geral do pipeline

```
HTML -> Dom:Parse -> Sheet:AddSheet (CSS do navegador + CSS do autor) -> Cascade:Run (estilo computado)
     -> Layout:Run / LayoutFit (lista de operações de desenho, em pt, folha contínua)
     -> Conversor:Pagina2 (paginação) -> PdfOut (gerador de PDF próprio, PDF 1.4)
```

| Ponto de entrada | O que faz | Arquivo |
|---|---|---|
| `U_JcH2pMem(cHtml, @cErro, cBase, cCs)` | HTML em memória -> bytes do PDF. Caminho principal (baixa imagens http/https, usa "ajustar à página") | `jc.arquivo.html2pdf.tlpp` |
| `U_JcH2pArq(cHtml, cPdf)` | HTML -> arquivo PDF | `jc.arquivo.html2pdf.tlpp` |
| `U_JcH2pPags(aPaginas, cPasta, cSaida)` | Converte várias páginas e junta (usa `U_JcPdfJoin`) | `jc.arquivo.html2pdf.tlpp` |
| `U_JcPdfJoin` / `U_JcPdfSenha` | Junta PDFs prontos / grava PDF com senha (RC4 128 bits) | `jc.pdfmerge.tlpp`, `jc.pdfsenha.tlpp` |
| REST `POST /jc/h2p/pdf` | Query: `cs=cp1252\|utf8\|auto` (padrão utf8), `img=0` (não baixa imagens http/https), `format=json\|raw` | `jc.api.html2pdf.tlpp` |

Observações:

- O endpoint REST não tem autenticação própria (o comentário do fonte manda proteger como qualquer REST do Protheus).
- `Converter(cHtml, cDir, cNome)` (caminho por arquivo) chama `Layout:Run` direto: **não** usa "ajustar à página" nem baixa imagens remotas. Só `ConverterBytes` (caminho em memória) faz isso (`jc.conversor.tlpp`).
- Codificação de entrada (`Decodifica`): `utf8`, `cp1252` ou `auto` (BOM ou "utf-8" nos primeiros 3000 caracteres -> utf8; senão cp1252). Internamente tudo é CP-1252: **caractere fora do Windows-1252 vira `?`**.
- Modo "quirks": sem `<!doctype` nos primeiros 2000 caracteres o conversor imita o modo quirks (tabela não herda fonte/white-space/line-height, margens do primeiro/último p/h1-h6 removidas em body/td/th, dimensionamento de img) (`jc.cascata.tlpp`, `jc.conversor.tlpp`).
- Referência de calibração: o Chrome de um servidor Linux (fontes Liberation/DejaVu). Muitas regras imitam o Chrome (arredondar bordas para px inteiro, avanço de letras em px inteiro etc.).

---

## 1. Tags HTML

### 1.1 Parser (`jc.dom.tlpp`)

| Item | Comportamento |
|---|---|
| Comentários `<!-- -->`, `<!...>` (doctype), `<?...>` | Descartados |
| Nomes de tag | Convertidos para minúsculas |
| Atributos | Com ou sem aspas; nome em minúsculas; valor passa por decodificação de entidades. `>` dentro de valor entre aspas é aceito |
| Void / auto-fechadas | `br, hr, img, input, meta, link, col, area, base, source, wbr, param, track, embed` e qualquer tag com `/>` |
| `<style>` e `<script>` | Conteúdo lido cru até `</style>` / `</script>`; o texto do `<style>` vai para a folha de estilos |
| `<pre>` / `<textarea>` | A primeira quebra de linha logo após a abertura é descartada |
| Profundidade | Pilha de no máximo 44 níveis; tags além disso deixam de ser tratadas para fechamento |
| Hífen suave (Chr 173) | Removido do texto |
| Entidades | ~100 nomeadas Latin-1 (`amp lt gt quot apos nbsp copy reg euro mdash ndash hellip bull laquo raquo ldquo rdquo lsquo rsquo trade` e letras acentuadas), numéricas decimais `&#N;` e hexa `&#xH;` mapeadas para CP-1252, o resto vira `?`. Entidade desconhecida permanece como `&`; o `;` precisa estar a até 10 caracteres |

**Fechamento implícito** (como o HTML real): `p` é fechado por tags de bloco (address, article, aside, blockquote, div, dl, fieldset, footer, form, h1-h6, header, hr, main, nav, ol, p, pre, section, table, ul); `li`, `td/th`, `tr`, `thead/tbody/tfoot` se fecham mutuamente. `td/th` direto em `table/thead/tbody/tfoot` ganha um `tr` automático. `table` dentro de `table/tbody/tr` fecha a anterior. **Foster parenting**: texto e elementos que não são de tabela, soltos dentro de `table/tr`, vão para antes da tabela.

**Documento**: o que estiver fora de `<body>` é movido para dentro, exceto `meta|style|link|title|base|script|noscript|template`. Sem `<body>`, é criado um. Um segundo `<body>` é mesclado.

### 1.2 Tags tratadas especificamente

| Tag(s) | Tratamento |
|---|---|
| `html`, `body` | Bloco. `body` com margem 8px. Fundo de `html` ou `body` pinta a folha inteira (canvas). `body{height:100%}` tratado. `color-scheme: dark` (sem `light`) pinta o fundo da página `#121212` |
| `div, p, section, article, aside, header, footer, main, nav, figure, figcaption, address, blockquote, center, form, fieldset, legend, details, summary, menu, dir, dl, dt, dd, pre, hr` | `display:block` (UA, `jc.cascata.tlpp`) |
| `h1`-`h6` | Bloco, tamanhos e margens do navegador |
| `p, blockquote, ul, ol, dl, pre, menu, dir, figure, fieldset` | Margens padrão (1em, blockquote com margens laterais); `ul/ol` com `padding-left:40px` |
| `ul, ol, li` | Marcadores desenhados (ver 3.5). `<ol start>`, `<li value>`, `reversed`: **não suportados** (sem referências no código) |
| `table, thead, tbody, tfoot, tr, td, th, col, colgroup` | Layout de tabela próprio (ver 3.6). `th` negrito e centralizado. `border-collapse: separate`, spacing 2px, `box-sizing: border-box` por padrão |
| `caption` | **Não é desenhado**: a coleta de linhas (`TblGrid`) só considera grupos de linhas e linhas; o conteúdo de `caption` não é colocado (pelo código lido) |
| `b, strong` | Negrito |
| `i, em, cite, var, dfn, address` | Itálico |
| `u, ins` | Sublinhado |
| `s, strike, del` | Tachado |
| `small, big` | Menor / maior |
| `sub, sup` | `vertical-align` + tamanho menor |
| `code, kbd, samp, tt, pre` | Monoespaçada (Courier) |
| `a` | Azul `#0000ee` sublinhado. **Não gera link clicável**: não há anotação de link no gerador de PDF (`jc.pdf.tlpp` não tem `/Link`) |
| `mark` | Fundo amarelo |
| `img` | `display:inline-block`. Ver seção 7 |
| `br` | Quebra de linha |
| `hr` | Bloco com estilo do navegador; atributo `width` lido |
| `font` | Atributos `color`, `face`, `size` (1 a 7) |
| `center` | `text-align:-webkit-center` |
| `details` / `summary` | `details` sem `open`: só o primeiro `summary` é mantido (`JcHtmCDt`). Com `open`: conteúdo normal. **Não há interatividade** |
| `svg` | **`display:none`** por padrão (UA CSS). Exceção: `svg[data-cod]` (QR Code e código de barras gerados pelos padrões de JavaScript da seção 6). **SVG genérico inline não é desenhado** |
| `canvas` | Sem regra no UA nem tratamento específico: tratado como elemento inline genérico, **nada é desenhado** (não confirmado além da ausência de código) |
| `script` | Nunca executado (ver seção 6) |
| `style` | Lido (ver seção 2 a 5) |
| `head, meta, link, title, base, noscript, template, area, datalist, param, source, track, option` | `display:none`. **`<link rel="stylesheet">` não é carregado** (nenhum código lê o `href`; não confirmado se existe leitura em outro ponto, mas `link` é `display:none` e não há referência ao conteúdo) |
| `input, button, select, textarea, label, iframe, video, audio, object, embed` | Sem regras de UA: tratados como elementos inline genéricos. **Controles de formulário não são desenhados como no navegador**; `iframe`, `video`, `audio` não renderizam (não confirmado o detalhe de cada um, só a ausência de regras/código) |

### 1.3 Atributos de apresentação HTML (menor prioridade no cascateamento)

| Atributo | Em | Efeito |
|---|---|---|
| `width` | table, td, th, img, svg, col, colgroup, hr, div | Largura (px ou %) |
| `height` | table, td, th, tr, img, svg | Altura |
| `align` | table (center/left/right -> margin auto / float), img (left/right -> float), div/p/td/th/tr/thead/tbody/tfoot/h1-h6/caption/col/colgroup (-> `text-align: -webkit-*`) | |
| `valign` | células | Alinhamento vertical |
| `bgcolor` | | Cor de fundo |
| `nowrap` | | Sem quebra |
| `border` | table | `solid 1px #808080` |
| `cellspacing`, `cellpadding` | table | |
| `colspan`, `rowspan` | td/th | Tratados no layout |
| `color`, `face`, `size` | font | |
| `style` | qualquer | CSS inline, com a maior especificidade |

---

## 2. Seletores CSS (`jc.css.tlpp`, `jc.cascata.tlpp`)

### 2.1 Seletores básicos e combinadores

| Seletor | Suporte |
|---|---|
| Tipo (`div`), universal (`*`), classe (`.a`), id (`#a`) | Sim |
| Atributo `[a]`, `[a=v]`, `[a~=v]`, `[a^=v]`, `[a$=v]`, `[a*=v]`, `[a\|=v]` | Sim. A flag `i` é apenas removida: **a comparação insensível a maiúsculas NÃO é implementada** |
| Descendente (espaço), filho `>`, irmão adjacente `+`, irmão geral `~` | Sim |
| Lista com vírgula | Sim |
| Especificidade | ids*10000 + classes/atributos/pseudo-classes*100 + tags; `:where()` = 0 |
| `!important` | Sim |
| Aninhamento CSS (`&`) | Não confirmado (nada no código indica suporte) |
| Namespaces (`ns\|tag`) | Não confirmado |

### 2.2 Pseudo-classes

| Suportadas | Observação |
|---|---|
| `:first-child`, `:last-child`, `:only-child` | |
| `:nth-child(an+b / odd / even)`, `:nth-last-child(...)` | |
| `:first-of-type`, `:last-of-type`, `:nth-of-type(...)` | |
| `:not()`, `:is()`, `:where()`, `:matches()`, `:-webkit-any()` | **Os argumentos só aceitam lista de seletores simples (sem combinadores)** |
| `:root`, `:empty` | |
| `:link` | `a[href]` |
| `:checked`, `:disabled` | Pelos atributos HTML |

**Qualquer outra pseudo-classe nunca casa e a regra inteira não é aplicada**: `:hover`, `:focus`, `:active`, `:visited`, `:has()`, `:nth-last-of-type`, `:only-of-type`, `:enabled`, `:required`, `:target`, `:first-line` etc.

### 2.3 Pseudo-elementos

| Suportado | `::before` e `::after` (também a forma antiga com um `:`) |
|---|---|
| `content` | Strings entre aspas (com escapes `\hex`) e `attr(nome)`. `counter()`, `url()`, `open-quote` etc. são ignorados. O pseudo-elemento vira um nó com estilo computado próprio |
| **Não suportados** | `::first-line`, `::first-letter`, `::marker`, `::selection`, `::placeholder`, `::backdrop` (nunca casam) |

---

## 3. Propriedades CSS

Legenda: "lida" = o valor é interpretado e guardado; "usada" = o layout/desenho efetivamente a consome. Propriedade **lida mas não usada** não tem efeito visível.

### 3.1 Herança

Herdadas: `color`, `font-family`, `font-size`, `font-weight`, `font-style`, `line-height`, `text-align`, `text-transform`, `text-decoration`, `white-space`, `letter-spacing`, `word-spacing`, `text-indent`, `visibility`, `border-collapse`, `border-spacing`, `list-style-type`, `direction`, `overflow-wrap`, `word-break`, propriedades personalizadas `--x`.

Valores globais: `inherit` funciona. **`initial`, `unset` e `revert` são ignorados** (sem efeito). Propriedades com valor de palavra-chave inválido (`display`, `position`, `float`, `clear`, `visibility`, `box-sizing`, `table-layout`, `border-collapse`, `direction`) têm a declaração descartada, valendo a anterior.

Ordem do cascateamento: UA < autor < UA `!important` < autor `!important`; `style=""` inline com a maior especificidade; vence a última declaração válida.

### 3.2 Caixa (box model)

| Propriedade | Valores aceitos | Observações |
|---|---|---|
| `display` | `none, block, inline, inline-block, list-item, table, inline-table, table-row, table-row-group, table-header-group, table-footer-group, table-column, table-column-group, table-cell, table-caption, flex, inline-flex, grid, inline-grid, contents, flow-root, ruby, ruby-text, run-in` | Valores lidos; `ruby*`, `run-in` e `contents` sem tratamento próprio confirmado (não confirmado). `table-caption` não desenha conteúdo |
| `width`, `height`, `min-width`, `min-height`, `max-width`, `max-height` | comprimento, `%`, `auto`, `none`, `calc()`, `min()`, `max()`, `clamp()` | `%` de altura só vale com altura definida no contêiner (`body{height:100%}` tratado). `min-content/max-content/fit-content` em width: não confirmado |
| `box-sizing` | `content-box`, `border-box` | `table` usa `border-box` no UA |
| `margin`, `margin-*` | 1 a 4 valores, `auto`, `%` | Colapso de margens: irmãos, pai/primeiro e último filho, blocos vazios. `margin:auto` centraliza |
| `padding`, `padding-*` | 1 a 4 valores, `%` | |
| `overflow`, `overflow-x`, `overflow-y` | `visible`, demais | **Os três viram uma única propriedade**; qualquer valor diferente de `visible` recorta (retângulo, com raio). **Sem barras de rolagem** |
| `visibility` | `visible`, `hidden`, `collapse` | Herdada |
| `float` | `left`, `right`, `none` (e `inline-start/end`) | Caixa encolhe ao conteúdo, texto contorna (lista `aFl`) |
| `clear` | lida | **Sem efeito** (nenhuma referência no layout/flex) |
| `aspect-ratio` | lida | **Sem efeito** (nenhuma referência) |
| `object-fit`, `object-position` | **não tratadas** | |
| `resize`, `cursor`, `pointer-events`, `user-select` | **não tratadas** (sem sentido em PDF) | |

### 3.3 Texto e fonte

| Propriedade | Valores aceitos | Observações |
|---|---|---|
| `font-family` | lista | Ver seção 7.3 (só Arial/Times/Courier, DejaVu Sans e `@font-face` TrueType) |
| `font-size` | `xx-small ... xxx-large`, `larger`/`smaller` (x1,2), `em`, `rem`, `%`, comprimentos | Padrão 12pt (16px); família só monoespaçada: 13px |
| `font-weight` | `bold`, `bolder` (700), `lighter`/`normal` (400), 1 a 1000 | Só duas faces reais: normal e negrito (>=600 negrito, na prática) |
| `font-style` | `italic`, `oblique` (-> itálico), `normal` | |
| `font` (atalho) | estilo/peso/tamanho/line-height/família | `small-caps` ignorado |
| `font-variant`, `font-stretch`, `font-feature-settings`, `font-kerning` | **não tratadas** (kerning de pares é aplicado automaticamente só em Arial e Times) | |
| `line-height` | `normal`, número, comprimento, `%` | |
| `letter-spacing`, `word-spacing` | comprimento | |
| `text-indent` | comprimento, `%` | |
| `text-align` | `left, right, center, justify, start, end, -webkit-center/-left/-right, match-parent` | `justify` não estica a última linha nem linhas terminadas em quebra forçada |
| `text-transform` | `uppercase, lowercase, capitalize` | |
| `text-decoration`, `text-decoration-line` | `underline`, `line-through` | `overline` não é desenhado. **`text-decoration-color`, `-style`, `-thickness` não são suportados** (o traço usa a cor do texto, ~size/16 de espessura; só o sublinhado foi confirmado no gerador de PDF) |
| `white-space` | `normal, nowrap, pre, pre-wrap, pre-line` | `tab-size` fixo em 8 |
| `overflow-wrap`, `word-wrap`, `word-break` | `break-word`, `anywhere`, `break-all` quebram palavras | |
| `vertical-align` | Lida (comprimento, `%`, palavras-chave) | Efetivos: `middle` em imagens, `top/middle/bottom` em células de tabela; `sub`/`super` pelo UA de `sub`/`sup`. Demais valores (`text-top`, `text-bottom`, `%`): não confirmado |
| `direction`, `writing-mode` | `direction` lida e **sem efeito de bidi** (não confirmado); `writing-mode: vertical-*` gira o texto 90 graus | Não há suporte a escrita da direita para a esquerda |
| `text-shadow` | **não tratada** | |
| `text-overflow`, `line-clamp`, `hyphens` | **não tratadas** (não há `...` nem hifenização; só quebra em hífen existente) | |
| `content` | Só em `::before/::after` | |

Quebra de linha: gulosa (greedy); oportunidades após hífen e antes de `( [ {`; órfãs/viúvas = 2 linhas; caixas inline (com fundo, borda, padding, margem) são fragmentadas entre linhas; inline-block/inline-table/inline-flex/inline-grid entram como átomos com linha de base.

### 3.4 Cores, fundos, bordas, sombras

| Propriedade | Suporte |
|---|---|
| `color`, `background-color` | Ver 5.2. Também `currentcolor`, `transparent` |
| `background` (atalho) | Cor + `linear-gradient(...)`. **`url()` não suportado**. Gradiente não linear: usa a primeira cor como cor sólida |
| `background-image` | **Somente `linear-gradient(`** (ângulo em `deg/turn/rad` ou `to ...`; paradas de cor com `%` ou automáticas; qualquer número de paradas). **`radial-gradient`, `conic-gradient`, `repeating-*` não são desenhados** |
| `background-size`, `-position`, `-repeat`, `-attachment`, `-clip`, `-origin` | **não tratadas** |
| `border`, `border-top/right/bottom/left` (atalhos), `border-width/style/color` (1 a 4 valores), `border-*-width/-style/-color` | Lidas. `thin`=0,75pt, `medium`=2,25pt, `thick`=3,75pt. Largura de cada lado arredondada para px inteiro como o Chrome (mínimo 1px). **Estilos desenhados de fato: sólido, `dashed`, `dotted`**. `none`/`hidden` suprimem. `double`, `groove`, `ridge`, `inset`, `outset` são lidos mas, pelo código do gerador (`JcHtmPdD`, `Linha`), **só `dashed` e `dotted` diferem do sólido**: os demais saem como linha sólida (confirmado no gerador; não confirmado no layout) |
| `border-collapse`, `border-spacing` | Ver 3.6 |
| `border-radius`, `border-*-radius` | 1 a 4 valores; a parte depois de `/` é descartada (raios elípticos não são suportados); `%` calculado contra min(largura, altura). Recorta fundo, imagem e overflow; borda uniforme arredondada desenhada como traço contínuo |
| `border-image` | **não tratada** |
| `box-shadow` | Lida. **Só a primeira sombra não `inset` é desenhada**, aproximada por retângulos translúcidos empilhados (desfoque aproximado). `inset` é ignorada |
| `outline`, `outline-*` | **não tratadas** |
| `opacity` | Sim (grupos de transparência, aninhados; também em imagens) |
| `filter` | Lido como texto. **Somente `brightness(0)` (+ `invert(1)`) em `img`** (imagem de uma cor só, preto ou branco, mantendo a máscara de transparência). Demais filtros ignorados |
| `mix-blend-mode`, `backdrop-filter`, `clip-path`, `mask` | **não tratadas** |
| `color-scheme` | Só `dark` sem `light` -> fundo `#121212` na página |

### 3.5 Listas

| Propriedade | Suporte |
|---|---|
| `list-style`, `list-style-type` | `none, disc, circle, square, decimal, decimal-leading-zero, lower-alpha, upper-alpha, lower-latin, upper-latin, lower-roman, upper-roman`. Outros (`lower-greek`, `armenian`...) ignorados. Desenho: `disc` e `square` usam o mesmo caractere de bolinha (Chr 149); `circle` é um `o`; numerados recebem `.` depois |
| `list-style-position`, `list-style-image` | **não tratadas** (marcador sempre fora) |
| `counter-reset`, `counter-increment`, `counter()` | **não suportados**. A numeração é pelo índice do item |

### 3.6 Tabelas (`jc.layout.tlpp`: `TblGrid`, `TblCols`, `LTable`)

| Item | Suporte |
|---|---|
| `table-layout` | `fixed` e `auto` |
| `border-collapse` | `separate` e `collapse` (com resolução de bordas compartilhadas) |
| `border-spacing` | 1 ou 2 valores |
| `colspan`, `rowspan` | Sim |
| `<col>`/`<colgroup>` | Larguras (com `span`) |
| Largura de célula | px ou % |
| `vertical-align` em células | `top`, `middle`, `bottom` (`baseline` tratado como `top`) |
| Altura da tabela | `%` distribui o excesso entre as linhas |
| Tabelas aninhadas, células com cantos arredondados | Sim |
| `thead`/`tfoot` | Reordenados (cabeçalho primeiro, rodapé por último); **repetidos em cada página** se a tabela atravessar páginas e o cabeçalho couber em 1/4 da página |
| Quebra de linha de tabela entre páginas | Linhas altas (>30pt) podem ser divididas (regra de 2 linhas órfã/viúva) a menos que `break-inside: avoid` |
| `caption-side`, `empty-cells` | **não tratadas**; `<caption>` não é desenhado |
| `display:table*` em elementos quaisquer | Lido; `td{display:block}` é tratado como célula (não confirmado o caso geral) |

### 3.7 Flexbox (`jc.flex.tlpp`)

| Propriedade | Suporte |
|---|---|
| `display: flex / inline-flex` | Sim |
| `flex-direction` | `row, row-reverse, column, column-reverse` |
| `flex-wrap` | Qualquer valor diferente de `nowrap` quebra. **`wrap-reverse` NÃO inverte** |
| `flex`, `flex-flow`, `flex-grow`, `flex-shrink`, `flex-basis` | px, %, `auto`, `content`; resolução iterativa com min/max |
| `order` | Sim |
| `gap`, `row-gap`, `column-gap` | Sim |
| `justify-content` | `flex-start/start/left/normal/stretch/baseline/self-start` = início; `flex-end/end/right/self-end`; `center`; `space-between`; `space-around`; `space-evenly`. Espaço livre negativo: recai no início |
| `align-items`, `align-self`, `align-content` | `normal/stretch`, `center`, `flex-end/end/self-end`, `start`. **`baseline` é tratado como `start`** |
| `margin:auto` em itens, filhos absolutos | Sim |

### 3.8 Grid (`jc.flex.tlpp`)

| Propriedade | Suporte |
|---|---|
| `display: grid / inline-grid` | Sim |
| `grid-template-columns`, `grid-template-rows` | px, `%`, `fr`, `auto`, `min-content`, `max-content`, `minmax()`, `fit-content()`, `repeat(n \| auto-fill \| auto-fit, ...)`. Nomes de linha `[nome]` ignorados |
| `grid-template-areas` + `grid-area` (nome) | Sim |
| `grid-column`, `grid-row`, `-start`, `-end` | Números, negativos, `span N`, atalho com `/` |
| `grid-auto-rows`, `grid-auto-columns` | Sim; linhas implícitas |
| `grid-auto-flow` | **Só `dense` é lido; fluxo `column` não é tratado** |
| `gap`, `grid-gap`, `row-gap`, `column-gap` | Sim |
| `justify-items/-self`, `align-items/-self/-content` | `stretch`, `center`, `end` |
| `place-items`, `place-content`, `place-self` | Lidas |
| `subgrid`, `masonry` | **não suportados** |

### 3.9 Posicionamento

| Propriedade | Suporte |
|---|---|
| `position` | `static`, `relative` (deslocamento por `left/top/right/bottom`), `absolute` (bloco contêiner = ancestral posicionado mais próximo; `left/right/top/bottom/width/height/max-width`; imagens via `AbsImg`, usado em marcas d'água), `fixed` (repetido em **todas as páginas**, não conta na altura do documento), `sticky` (**tratado como `relative`**) |
| `top, right, bottom, left`, `inset` | Comprimento, `%`, `auto` |
| `z-index` | Lido. **Sem efeito**: a ordem de pintura é a ordem do documento (confirmado: nenhuma referência no layout/flex/conversor) |

### 3.10 Transformações e efeitos

| Propriedade | Suporte |
|---|---|
| `transform` | **Somente `rotate()` em múltiplos de 90 graus** (`deg/turn/grad/rad`), em torno do centro. `scale`, `translate`, `skew`, `matrix`, `rotate3d` e ângulos arbitrários **não são suportados** |
| `transform-origin` | Lida, **sem efeito** |
| `transition`, `animation`, `@keyframes` | **não tratadas** (PDF é estático) |
| `column-count`, `columns`, `column-gap` (multi-coluna) | `column-count` lida, **sem efeito** |

### 3.11 Paginação e impressão

| Propriedade | Suporte |
|---|---|
| `page-break-before/after/inside`, `break-before/after/inside` | `always`, `page`, `left`, `right`, `recto`, `verso` -> quebra forçada (todos iguais); `avoid` e `avoid-page` -> evitar; demais -> auto. **Só tem efeito no nível superior** (fora de células de tabela e de flex/grid; `nCell == 0`) |
| `orphans`, `widows` | Não lidas como propriedade: valor fixo 2 |
| `@page` | Ver seção 4 |

---

## 4. Regras @ (`jc.css.tlpp`, `jc.conversor.tlpp`)

| Regra | Suporte |
|---|---|
| `@media` | Avaliada como **impressão** com página de 718 x 1047 px. `screen`, `speech`, `tty`, `tv`, `projection`, `handheld` = falso; `print` e `all` = verdadeiro; `not`, `only`, `and`; vírgula = ou (ver 4.1) |
| `@font-face` | `font-family`, `font-weight` (negrito se `bold` ou >=600), `font-style` (`italic`/`oblique`), `src: url(...)` (lista). **Só TrueType** (ver 7.3). Um `src` com quebra de linha dentro das aspas é descartado |
| `@page` | Só `@page` simples e `@page :first` (este altera só as margens superior/inferior da primeira folha). `:left`, `:right` e páginas nomeadas **ignoradas**. Caixas de margem (`@top-center`, `@bottom-center`...) **removidas e ignoradas** (não há cabeçalho/rodapé/numeração de página via CSS). Propriedades: `size`, `margin`, `margin-top/right/bottom/left` |
| `@supports`, `@layer`, `@container` | **O conteúdo é SEMPRE aplicado; a condição não é avaliada** |
| `@import` | **Ignorado** (nenhuma folha externa é carregada) |
| `@keyframes`, `@charset`, `@namespace`, `@property`, `@counter-style`, `@font-feature-values` | Ignoradas |

`@page size`: nomes `a4, a3, letter, legal, a5, a6, b4, b5, jis-b4, jis-b5, ledger`; `landscape`/`portrait`; um ou dois comprimentos (um comprimento = quadrado). `margin`: 1 a 4 valores; `auto` = 1 cm. **Padrão: A4 retrato com margens de 1 cm (28,35 pt).** As margens são arredondadas como o Chrome (px inteiro).

### 4.1 Recursos de media query reconhecidos

| Recurso | Avaliação |
|---|---|
| `width`, `height`, `min-/max-width`, `min-/max-height` | px, em/rem (=16px), pt, in, cm, mm; **sintaxe de intervalo** (`width >= 600px`, `400px <= width <= 700px`) |
| `orientation` | Sim |
| `prefers-color-scheme` | Somente `light` verdadeiro |
| `prefers-reduced-motion`, `prefers-contrast`, `prefers-reduced-transparency` | `no-preference` / `none` verdadeiros |
| `hover`, `any-hover`, `pointer`, `any-pointer` | `none` |
| `color` | Sim |
| `resolution`, `min-resolution`, `-webkit-min-device-pixel-ratio`, `min-device-pixel-ratio` | Verdadeiro apenas nas formas `min-` |
| `display-mode` | `browser` |
| Qualquer outro recurso | **Falso** |

---

## 5. Funções e unidades de valor

### 5.1 Unidades

| Unidade | Conversão |
|---|---|
| `px` | x 0,75 pt |
| `pt`, `mm`, `cm`, `in`, `pc`, `q` | Absolutas |
| `em`, `rem` | Relativas ao tamanho de fonte |
| `ex`, `ch` | **Ambas = 0,5em** (aproximação) |
| `vw`, `vh`, `vmin`, `vmax` | Relativas à área de página (calibração do Chrome, 718 x 1047 px; valor exato por contexto: não confirmado) |
| `%` | Resolvido no layout (guardado internamente como `p:<pt>:<pct>`) |
| Número sem unidade | Somente `0` |
| `fr` | Só em `grid-template-*` |
| `deg`, `turn`, `grad`, `rad` | Em `rotate()` e gradientes |

### 5.2 Cores

| Forma | Suporte |
|---|---|
| `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa` | Sim |
| `rgb()`, `rgba()` | Sintaxe com vírgula ou espaço, `/` para alfa, canais em `%`, alfa em `%` |
| `hsl()`, `hsla()` | Sim |
| `transparent`, `currentcolor` | Sim |
| **Nomes de cor** | **Apenas ~50**: black, white, red, green, blue, yellow, orange, gray/grey, silver, maroon, navy, purple, teal, lime, aqua, cyan, fuchsia, magenta, olive, lightgray/lightgrey, darkgray/darkgrey, whitesmoke, gainsboro, brown, pink, gold, darkred, darkgreen, darkblue, lightblue, crimson, coral, orangered, steelblue, dimgray/dimgrey, lightyellow, beige, ivory, tan, indigo, violet. **Qualquer outro nome CSS (ex.: `lightgreen`, `skyblue`, `salmon`) é inválido e a declaração é descartada** |
| `hwb()`, `lab()`, `lch()`, `oklab()`, `oklch()`, `color()`, `color-mix()` | **Não suportadas** |
| Alfa | Suportado (canal alfa empacotado na cor); alfa 0 = transparente |

### 5.3 Funções

| Função | Suporte |
|---|---|
| `calc()` | `+ - * /`, parênteses, mistura de `%` com absolutos (resolvida no layout); `*` e `/` exigem um operando numérico puro |
| `min()`, `max()`, `clamp()` | Numéricos ou resolvidos no layout quando há `%` |
| `var(--x, fallback)` | Sim; até 20 substituições por valor; propriedades personalizadas herdadas e com capitalização preservada. Não funciona dentro do nome da propriedade |
| `linear-gradient()` | Sim (ver 3.4) |
| `url()` | Só em `@font-face src`. **Não em `background`/`background-image`/`list-style-image`/`content`** |
| `attr()` | Só em `content` de `::before/::after` |
| `radial-gradient()`, `conic-gradient()`, `repeating-*` | Não desenhados |
| `env()`, `counter()`, `counters()`, `image-set()`, `element()`, `cubic-bezier()`, `steps()` | Não suportadas |
| `rotate()` | Em `transform` (ver 3.10) |
| `brightness()`, `invert()` | Em `filter` (ver 3.4) |

---

## 6. JavaScript (`jc.dom.tlpp`)

**O conversor NÃO executa JavaScript.** Não há DOM mutável, `document.write`, eventos, temporizadores nem `fetch`. O que existe é o **reconhecimento de padrões de texto** dentro de `<script>`, para três bibliotecas comuns. Qualquer outro script é ignorado.

| Padrão reconhecido | O que o conversor faz |
|---|---|
| `<script>` contendo `var T=` nos primeiros 600 caracteres | Lê o literal string da variável `T` (escapes `\n \r \t` viram espaço, `\uXXXX` entre 32 e 255 senão `?`, `\xXX`) como texto do QR Code e o aplica ao `svg` com `id="qrsvg"` (atributo `data-cod`) |
| `new QRCode(document.getElementById("id"), { text: "..." ou atob("..."), width: W, height: H })` (qrcode.js) | Insere dentro do elemento de id informado um `<svg data-cod="QRN;texto">` (padrão 256x256 px). `atob` é decodificado de base64. **Texto vindo de variável não é lido** |
| `JsBarcode("#id", "dígitos", { format: "ITF", width, height, margin, marginLeft/Top/Right/Bottom })` | **Somente `format: "ITF"`** (Intercalado 2 de 5, número par de dígitos). O svg é dimensionado como o JsBarcode faria; `displayValue` (texto legível) **não é desenhado**. Outros formatos são ignorados |

Detalhes do QR Code (`jc.qr.tlpp`, `jc.pdf.tlpp`): codificação em modo byte (UTF-8), correção de erro **M**, versões **1 a 20** (até 666 bytes; texto maior não gera o QR), menor versão que couber, melhor máscara por penalidade. Com o prefixo `QRN;` não há zona de silêncio (como o qrcode.js); nos demais há 4 módulos de silêncio. Desenhado em preto sobre o fundo da caixa.

Consequência prática: página que monta conteúdo por JavaScript (templates, gráficos, tabelas dinâmicas, frameworks) sai **vazia ou incompleta**; o HTML precisa chegar pronto.

---

## 7. Imagens e fontes

### 7.1 Imagens (`jc.imgurl.tlpp`, `jc.imgprep.tlpp`, `jc.pdf.tlpp`, `jc.fwprint.prw`)

| Item | Comportamento |
|---|---|
| Formatos | **JPEG** (base e progressivo, 1 ou 3 componentes: vai direto ao PDF sem decodificar, `DCTDecode`), **PNG** (sem transparência, sem entrelaçamento, 1/2/4/8 bits e 16 bits em cinza/RGB: direto; PNG de 8 bits com alfa vai direto se tiver até 20.000 pixels com o motor nativo disponível, 160.000 sem ele), **BMP** (sem compressão, 1/4/8/24/32 bits; direto até 100.000 pixels com motor nativo, 400.000 sem ele), **GIF** |
| Casos que passam pelo motor nativo do Protheus | PNG com transparência grande, PNG entrelaçado ou com `tRNS`, BMP grande, **GIF**, JPEG CMYK/aritmético. A função `U_JCH2PFW` (FWMsPrinter) gera um PDF de uma página; os fluxos prontos (cor e máscara) são lidos e gravados em cache `.jci`. **Sem a função `U_JCH2PFW` compilada, esses casos não são desenhados** (o `PdfOut` pula o que não entende) |
| WebP, SVG como `<img>`, AVIF, ICO, TIFF | **Não suportados** (nenhum leitor no código) |
| Origens | Arquivo local (caminho absoluto ou relativo à pasta `cBase`; tenta também o nome em minúsculas), `data:...;base64,...`, `http://` e `https://` |
| `data:` URI | Só base64 (sem `base64,` -> descartada). Espaços e quebras de linha dentro do base64 são removidos. Para medir dimensões lê só os primeiros 90.000 caracteres base64. Se o dado é maior, é gravado no cache em disco e referenciado por arquivo |
| http/https | `ImgRemota:Prefetch` baixa uma vez com `HttpGet` (timeout **6 s** por imagem, orçamento total **20 s por documento**, cabeçalhos `Connection: close` e `User-Agent: jc-h2p`), aceita só o que parecer JPEG/PNG/BMP/GIF pelos primeiros bytes. Cache em disco (`\jcimgcache\`, ou `/jcimgcache/` no Linux) por MD5 da URL com validade de **24 h**. Falha é lembrada por **10 min** (arquivo `.err`) e a imagem some sem derrubar o documento. `img=0` na API desliga o download. **Só vale no caminho `ConverterBytes`** |
| `src` com espaços/quebras nas pontas | Removidos |
| `src` local com mais de 520 caracteres ou com quebra de linha | Não é tratado como caminho |
| Dimensionamento | `width`/`height` por CSS ou atributo, `min/max`, proporção mantida; `display:block` + `margin:auto` centraliza; `opacity` e `filter:brightness(0)[+invert(1)]` aplicam-se |
| Imagem quebrada | Sem `alt`: caixa de ícone 16x16 px; com `alt` não vazio: mostra o texto; `alt=""`: nada |
| Imagem de fundo | **Não suportada** (`background-image: url()`) |
| `srcset`, `<picture>`, `loading`, `object-fit` | **Não suportados** |

### 7.2 Códigos QR e de barras

Ver seção 6; só nascem dos padrões de script reconhecidos.

### 7.3 Fontes (`jc.fontes.tlpp`, `jc.ttf.tlpp`, `jc.fontedeja.tlpp`, `jc.pdf.tlpp`)

| Item | Comportamento |
|---|---|
| Fontes base do PDF | **12 faces**: Helvetica, Times e Courier, cada uma em normal, itálico, negrito e negrito-itálico, codificação WinAnsi (CP-1252). As larguras são as de Arial, Times New Roman e Courier New (tabelas geradas por script), então o layout vale no visualizador |
| Métricas | Larguras 1/1000 de em para os códigos 32 a 255. Caractere sem glifo usa a largura do `?`. **Kerning de pares só em Arial e Times** (faces 1 a 8); Courier sem kerning |
| Resolução de `font-family` | `monospace` ou nome contendo "courier"/"mono" -> Courier; `sans-serif`, `arial`, `helvetica`, `liberation sans`, `arimo` -> Helvetica/Arial; `serif`, `times`, `times new roman`, `liberation serif` -> Times; `system-ui`, `dejavu sans` -> **DejaVu Sans embutida no fonte** (base64, 4 faces, ~26 KB cada, só caracteres Windows-1252; sem a carga, cai para Helvetica); família de `@font-face` carregada tem precedência. **Nome desconhecido (Segoe UI, Verdana, Tahoma, Roboto, Calibri, Consolas, Georgia...) é pulado para o próximo da lista**; se nada servir, usa **Times** (padrão do navegador) |
| `@font-face` | **Somente TrueType com contornos `glyf`** (`0x00010000` ou `true`) e tabelas `head, hhea, hmtx, cmap, glyf` (obrigatórias); cmap formato 4 (preferência Windows Unicode 3,1). **WOFF, WOFF2, OpenType CFF (`OTTO`) e fontes sem `glyf` não funcionam**: o texto cai na fonte padrão |
| Origem do `src` | `data:` base64, ou arquivo no servidor (caminho relativo ao RootPath, caminho do SO dentro do RootPath, ou relativo a `cBase`; `file://` aceito). **Endereços http/https não são baixados** |
| Embutimento no PDF | A fonte TrueType **inteira** é embutida (`/FontFile2`, sem subconjunto) |
| Negrito sintético | Pedindo negrito de uma fonte `@font-face` que só tem a normal, o negrito é sintetizado (preenchimento + contorno); itálico não é sintetizado (não confirmado) |
| Caracteres | Só o conjunto Windows-1252 (código 32 a 255, com 128-159 mapeados por tabela). **Texto fora desse conjunto (CJK, árabe, emoji, grego, cirílico...) vira `?`** |
| Tamanhos | Avanço de letras arredondado para px inteiro nas fontes `@font-face` (como o Chrome do Linux); ppem inteiro quando a fonte pede (`head.flags` bit 3) |

---

## 8. Limitações e comportamentos conhecidos

### 8.1 Divergências deliberadas ou conhecidas em relação ao Chrome

| Tema | Comportamento (fonte) |
|---|---|
| "Ajustar à página" (`LayoutFit`, `jc.conversor.tlpp`) | Emula o encolhimento do Chrome na impressão: se o conteúdo for mais largo que a área útil, o layout é refeito **uma vez** com largura k vezes maior (k limitado a 1,5) e a página é desenhada escalada por 1/k. Só preenchimentos, imagens, linhas, QR e traços arredondados contam para a extensão; **texto e `box-shadow` não contam**, nem partes recortadas por `overflow`. Só no caminho em memória |
| Folha contínua e quebra de página | O layout é feito numa folha contínua e depois fatiado. Quebras só em oportunidades registradas (fim de linha de texto, bloco, linha de tabela) ou quebra forçada; sem ponto de quebra, corta no limite **mas nunca no meio de uma linha de texto**. A margem no topo da página seguinte a uma quebra natural é descartada (como o Chrome). Limite de segurança: 500 páginas |
| Ordem de pintura | Em 4 passadas por página: fundos/gradientes, imagens/QR, bordas, texto. `z-index` ignorado. Grupos de opacidade viram formulários PDF |
| Fundo da página | Pintado só dentro das margens de `@page` |
| Arredondamentos | Bordas e margens de página arredondadas para px inteiro (como o Chrome); avanço de texto em fontes embutidas em px inteiro |
| Modo quirks | Sem `<!doctype>`: aplica as esquisitices do Chrome (ver seção 0) |

### 8.2 O que não existe (resumo)

- **JavaScript**: não é executado (só três padrões de QR/código de barras, seção 6).
- **SVG inline genérico e `<canvas>`**: não aparecem.
- **Links clicáveis, marcadores (bookmarks), formulários interativos**: o PDF não os gera.
- **Cabeçalho/rodapé e numeração de páginas via CSS** (`@page` margin boxes, `counter(page)`): não.
- **Imagens de fundo** (`url()`), `background-size/position/repeat`, gradientes radiais/cônicos: não.
- **`transform`** além de rotação de múltiplos de 90 graus; `z-index`, `clear`, `aspect-ratio`, `column-count`, `transform-origin` são lidos e ignorados.
- **Texto**: `text-shadow`, `text-overflow`, `hyphens`, `text-decoration-color/style`, `font-variant`, bidi/RTL: não. Texto fora do CP-1252 vira `?`.
- **Fontes**: Arial/Times/Courier, DejaVu Sans e `@font-face` TrueType (sem WOFF/WOFF2/OTF). Nome de fonte do sistema (Segoe UI, Roboto...) é ignorado.
- **Cores nomeadas**: apenas ~50 nomes; sem `hwb/lab/lch/oklch/color-mix`.
- **Seletores**: sem `:hover`, `:has()`, `:nth-last-of-type`, `:only-of-type`; `:not/:is/:where` só com seletores simples; `::first-line`, `::first-letter`, `::marker` não existem; flag `i` de atributo não implementada.
- **At-rules**: `@import`, `@keyframes` ignorados; `@supports`/`@layer`/`@container` aplicam o conteúdo sempre; `@page` só `size`, `margin` e `:first` (margens).
- **Tabelas**: `<caption>` não é desenhado.
- **Flex/Grid**: `flex-wrap: wrap-reverse` sem inversão; `align-*: baseline` vira `start`; `grid-auto-flow: column` não tratado; `subgrid`/`masonry` não.
- **Listas**: sem `list-style-position`/`image`, `start`, `value`, `reversed`; `circle` e `square` aproximados por caracteres.
- **Posicionamento**: `sticky` = `relative`; `position: fixed` repete em todas as páginas.
- **Imagens**: sem WebP/SVG/AVIF; GIF, PNG com transparência grande e JPEG CMYK dependem da função `U_JCH2PFW` (FWMsPrinter) compilada no ambiente.
- **Rede**: imagem http/https com timeout de 6 s e orçamento de 20 s por documento; fontes http/https não são baixadas; folhas de estilo externas (`<link>`, `@import`) não são carregadas.
- **Segurança operacional**: o endpoint REST não tem autenticação própria; o cache de imagens e o DejaVu em `jcfontes` gravam no RootPath do servidor (`FonteDeja:Garante` tenta e segue se não puder gravar).

### 8.3 Itens não confirmados (a validar com teste, não com leitura)

- Efeito real de `display: contents`, `ruby`, `run-in`.
- Valores de `vertical-align` além de `middle`, `top`, `bottom`, `sub`, `super`.
- Comportamento de `input`, `button`, `select`, `textarea`, `iframe`, `video`, `audio`, `object` (apenas a ausência de regras foi constatada).
- Aninhamento CSS (`&`), namespaces de seletor.
- Valores exatos de `vw/vh` em cada contexto.
- Estilos de borda `double/groove/ridge/inset/outset` no layout (no gerador de PDF saem como sólido).
- Itálico sintético em fontes `@font-face` sem face itálica.
- `min-content/max-content/fit-content` em `width` fora do grid.
