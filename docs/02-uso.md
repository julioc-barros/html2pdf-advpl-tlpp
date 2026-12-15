# 2. Guia de uso completo

Este guia descreve **todas** as portas de entrada do Html2PDF. Para o que o HTML/CSS aceita, veja [04-referencia-html-css.md](04-referencia-html-css.md); para exemplos prontos, [03-casos-de-uso.md](03-casos-de-uso.md).

## Visão geral

| Você quer... | Use |
|---|---|
| Converter um HTML que está numa variável e receber os bytes do PDF | [`jc.h2p.U_JcH2pMem`](#21-u_jch2pmem--html-em-memória--pdf-em-memória) |
| Converter um arquivo `.html` do servidor e gravar um `.pdf` | [`jc.h2p.U_JcH2pArq`](#22-u_jch2parq--arquivo-html--arquivo-pdf) |
| Montar um documento de várias páginas HTML e juntar tudo | [`jc.h2p.U_JcH2pPags`](#23-u_jch2ppags--várias-páginas-html-um-pdf) |
| Juntar PDFs prontos | [`jc.h2p.U_JcPdfJoin`](#24-u_jcpdfjoin--juntar-pdfs) |
| Proteger um PDF com senha | [`jc.h2p.U_JcPdfSenha`](#25-u_jcpdfsenha--senha-para-abrir) |
| Converter por HTTP, de outro sistema | [REST `POST /jc/h2p/pdf`](#26-rest) |
| Controle fino (tempos, opções) | [classe `jc.h2p.Conversor`](#27-a-classe-conversor) |

---

## 2.1 `U_JcH2pMem` — HTML em memória → PDF em memória

É a porta de entrada recomendada: o HTML e o PDF ficam em memória (nenhum arquivo temporário). O motor só grava os caches opcionais `jcfontes/` e `jcimgcache/` descritos em [01-instalacao.md](01-instalacao.md#13-o-que-é-criado-no-servidor-sozinho).

```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro [, cBase [, cCs]])
```

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `cHtml` | character | O HTML completo (com ou sem `<!DOCTYPE>`; o CSS pode vir em `<style>`) |
| `cErro` | character, **por referência** | `""` se deu certo; senão a mensagem |
| `cBase` | character, opcional | Pasta do servidor, com a barra no fim, onde procurar imagens com caminho **relativo** (`<img src="logo.png">`) |
| `cCs` | character, opcional | Codificação de `cHtml`: `"utf8"`, `"cp1252"` ou `"auto"` (padrão) |

**Retorno:** os bytes do PDF (`""` se deu erro).

### Codificação do HTML (`cCs`)

- `"auto"` (padrão): se houver BOM UTF-8, ou a palavra `utf-8` nos primeiros 3000 caracteres (por exemplo `<meta charset="utf-8">`), trata como UTF-8; senão como Windows-1252.
- Fontes `.prw`/`.tlpp` ficam em Windows-1252, então um HTML montado dentro do fonte já está em Windows-1252: use `<meta charset="windows-1252">` (como os exemplos) ou `cCs := "cp1252"`.
- HTML que vem de fora (arquivo, REST, banco em UTF-8): use `"utf8"` (ou `<meta charset="utf-8">` com `"auto"`).
- Internamente tudo é Windows-1252: **caractere que não existe nesse conjunto (CJK, emoji, cirílico, grego...) vira `?`**.

### Tamanho de página e margens

Sem `@page`, o resultado é **A4 retrato com margens de 1 cm**. Para mudar, use CSS:

```css
@page { size: A4 landscape; margin: 12mm }      /* paisagem */
@page { size: 80mm 200mm; margin: 4mm }         /* bobina */
@page { size: Letter; margin: 20mm 15mm }
```

`size` aceita `a3, a4, a5, a6, b4, b5, letter, legal, ledger, jis-b4, jis-b5`, `portrait`/`landscape` ou um/dois comprimentos. `@page :first` pode ter margens **superior e inferior** diferentes na primeira folha. **Só `size` e `margin`** são lidos em `@page` (cabeçalho/rodapé e numeração de página por CSS não existem).

### Erros

`cErro` vem preenchido quando o HTML está vazio, quando há exceção interna ou quando o motor devolve um PDF vazio. O parser segue as regras do HTML real (fecha tags implicitamente), então HTML malformado não é erro; exceções internas são capturadas e voltam em `cErro`. Imagens que não carregam **não** são erro: aparecem como imagem quebrada (ou somem).

## 2.2 `U_JcH2pArq` — arquivo HTML → arquivo PDF

```advpl
cErro := jc.h2p.U_JcH2pArq(cHtml, cPdf [, cPapel [, lWin]])
```

| Parâmetro | Descrição |
|---|---|
| `cHtml` | Caminho do `.html` no servidor (relativo ao `RootPath`, ou completo dentro dele) |
| `cPdf` | Caminho do `.pdf` a gravar |
| `cPapel` | Opcional. Papel usado quando o HTML não tem `@page size` (`"letter"`, `"a4"`...); sem ele, A4. Conteúdo mais largo que o papel é cortado à direita |
| `lWin` | Opcional, padrão `.F.`. `.T.` usa as métricas de Courier New/Consolas do **Chrome do Windows** (avanço inteiro em pixel e alturas medidas): use quando o PDF deve ficar igual ao que o Chrome do Windows mostra |

**Retorno:** `""` se deu certo; senão a mensagem de erro. O HTML é lido em blocos (sem o limite de 64 KB do `MemoRead`), a codificação é detectada (`auto`) e as imagens relativas são procuradas **na pasta do próprio HTML**.

## 2.3 `U_JcH2pPags` — várias páginas HTML, um PDF

Quando cada página é um HTML diferente (carnê, ficha por funcionário, laudo por item):

```advpl
cErro := jc.h2p.U_JcH2pPags(aPaginas, cPasta, cSaida)
```

| Parâmetro | Descrição |
|---|---|
| `aPaginas` | Array `{ {"p01.html", cHtml1}, {"p02.html", cHtml2}, ... }` na ordem das páginas. O nome vira um arquivo temporário em `cPasta` (e o PDF parcial é esse nome + `.pdf`): **não pode ter `/`, `\`, `..` nem `:`** (a função devolve erro) e, no Linux, use sempre a mesma caixa de letras |
| `cPasta` | Pasta de trabalho no servidor, **com a barra no fim** (ex.: `"/spool/h2p/"`) e que já exista |
| `cSaida` | Nome do `.pdf` final, gravado em `cPasta` |

Cada página é gravada, convertida e apagada; no fim os PDFs parciais são unidos ([`U_JcPdfJoin`](#24-u_jcpdfjoin--juntar-pdfs)) e apagados. Um PDF antigo com o mesmo nome de saída é apagado antes. Lista vazia, tipos errados e nomes inválidos devolvem a mensagem de erro (a função não levanta exceção). **Retorno:** `""` ou a mensagem de erro. Veja o [exemplo 07](../examples/ex07_lote_de_paginas.prw).

## 2.4 `U_JcPdfJoin` — juntar PDFs

```advpl
lOk := jc.h2p.U_JcPdfJoin(aOrigens, cSaida, @cErro)
```

| Parâmetro | Descrição |
|---|---|
| `aOrigens` | Array com, em cada posição, **o caminho de um `.pdf` no servidor ou os próprios bytes do PDF** (pode misturar) |
| `cSaida` | Caminho do `.pdf` a gravar (pode ser um dos de origem) |
| `cErro` | Por referência: `""` ou a mensagem |

**Retorno:** `.T.` se gravou. Os fluxos (conteúdo, fontes, imagens) são copiados **como estão**, sem descompactar, então juntar é rápido. Funciona com PDFs que **não** nasceram no Html2PDF (boletos, laudos, notas), desde que sejam PDFs comuns.

**Fica de fora:** PDF **com senha** (junte antes de proteger), marcadores (bookmarks), formulário interativo e assinatura digital (a união os perde).

## 2.5 `U_JcPdfSenha` — senha para abrir

```advpl
lOk := jc.h2p.U_JcPdfSenha(cOrigem, cSaida, cPwd, @cErro [, cPwdDono])
```

| Parâmetro | Descrição |
|---|---|
| `cOrigem` | Caminho do `.pdf` no servidor **ou os bytes do PDF** (sem senha) |
| `cSaida` | Caminho do `.pdf` protegido a gravar |
| `cPwd` | Senha para abrir (só os 32 primeiros caracteres valem) |
| `cErro` | Por referência |
| `cPwdDono` | Opcional: senha de dono; sem ela vale a mesma de abrir |

Criptografia **RC4 de 128 bits** (a do PDF padrão), implementada em ADVPL: o RC4 nativo do Protheus (`RC4Crypt`) derruba o AppServer com chaves de bytes altos, então o algoritmo foi escrito à mão. Fluxos grandes sem filtro são compactados (Flate) antes de cifrar para não pagar uma volta do RC4 por byte desnecessário.

> **A proteção vale o que a senha vale.** RC4 é um algoritmo antigo e senha curta ou tirada de dado público (CPF, data de nascimento) se descobre por tentativa. Use para o que o PDF precisa: um cadeado contra olhares casuais, não sigilo forte.

## 2.6 REST

O fonte opcional `jc.api.html2pdf.tlpp` publica:

```
POST /jc/h2p/pdf?cs=utf8&format=raw&img=0
Content-Type: text/plain; charset=utf-8
(corpo = o HTML)
```

| Parâmetro de query | Valores | Padrão |
|---|---|---|
| `cs` | `utf8`, `cp1252`, `auto` | `utf8` |
| `format` | `raw` (devolve o PDF, `application/pdf`) ou `json` | `json` |
| `img` | `0` = não baixar imagens `http(s)` | baixa |

Resposta `format=json` (exemplo ilustrativo):

```json
{ "erro": "", "paginas": 2, "altura": 1530.4, "bytes": 8819,
  "msCascata": 41, "msLayout": 310, "msPdf": 120, "escala": 1, "ms": 520,
  "extOp": "", "imgUrl": 0, "imgPrep": 0, "imgErro": "",
  "pdfBase64": "JVBERi0xLjQK..." }
```

Em exceção, `erro` traz a mensagem e `pilha` as primeiras linhas da pilha (`extOp` é um campo de diagnóstico interno). Com `format=raw` **e sucesso** o corpo é o próprio PDF; com `format=raw` e erro a resposta volta em JSON.

### Exemplos de chamada

**curl**

```bash
curl -s -X POST "https://seu-servidor:8080/rest/jc/h2p/pdf?format=raw" \
     -u usuario:senha -H "Content-Type: text/plain; charset=utf-8" \
     --data-binary @fatura.html -o fatura.pdf
```

**PowerShell**

```powershell
$cred = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("usuario:senha"))
Invoke-WebRequest -Method Post -Uri "https://seu-servidor:8080/rest/jc/h2p/pdf?format=raw" `
  -Headers @{ Authorization = "Basic $cred" } -ContentType "text/plain; charset=utf-8" `
  -InFile fatura.html -OutFile fatura.pdf
```

**Python**

```python
import requests
r = requests.post("https://seu-servidor:8080/rest/jc/h2p/pdf", params={"format": "json"},
                  data=open("fatura.html", "rb").read(), auth=("usuario", "senha"),
                  headers={"Content-Type": "text/plain; charset=utf-8"})
j = r.json()
if not j["erro"]:
    import base64; open("fatura.pdf", "wb").write(base64.b64decode(j["pdfBase64"]))
```

(O prefixo da URL — `/rest`, porta, esquema — depende da configuração do seu REST.)

## 2.7 A classe `Conversor`

As funções acima usam a classe `jc.h2p.Conversor`. Use direto quando quiser os tempos de cada etapa ou desligar algo:

```advpl
Local oC   := jc.h2p.Conversor():New()
Local aRet := {}

oC:lImgUrl := .F.                          // não baixar imagens http(s)
oC:lDeja   := .T.                          // DejaVu Sans para system-ui (padrão)
cHtml := oC:Decodifica(cHtml, "utf8")      // bytes -> Windows-1252, que é o que o motor entende
aRet  := oC:ConverterBytes(cHtml, cBase)   // { cErro, cPdfBytes, nPaginas }
// ou, gravando arquivo:
aRet  := oC:Converter(cHtml, cDir, cNome)  // { cErro, cCaminho, nPaginas }

nMs := oC:nMsCss + oC:nMsLay + oC:nMsPdf   // tempos (ms) de cascata, layout e geração do PDF
```

| Membro | Significado |
|---|---|
| `ConverterBytes(cHtml, cBase)` | Tudo em memória. **É o único caminho que baixa imagens por URL e que "ajusta o conteúdo largo à página"** |
| `Converter(cHtml, cDir, cNome)` | Grava `cDir\cNome.pdf`. Não ajusta página nem baixa imagens remotas |
| `lImgUrl` | `.F.` não baixa `http(s)` |
| `lDeja` | Usa a DejaVu embutida para `system-ui` / `DejaVu Sans` |
| `nMsCss`, `nMsLay`, `nMsPdf` | Tempos por etapa |
| `nTotal`, `nSc` | Altura total do layout (pt) e fator de redução aplicado |
| `nImgUrl`, `nImgPrep`, `cImgErr` | Imagens baixadas, preparadas pelo motor nativo e o último erro de imagem |

## 2.8 Imagens

| Origem | Como |
|---|---|
| Arquivo no servidor | `<img src="logo.png">` + `cBase` apontando para a pasta; ou caminho absoluto dentro do `RootPath` |
| `data:` URI | `<img src="data:image/png;base64,iVBOR...">` (só base64). Sem nenhum arquivo, ótimo para logotipos embutidos no fonte |
| `http(s)://` | Baixada uma vez (`HttpGet`, **6 s** por imagem, **20 s** no total por documento), guardada em `jcimgcache/` por 24 h; falha é lembrada por 10 min. `img=0` (REST) ou `oC:lImgUrl := .F.` desliga |

Formatos: **JPEG** e **PNG** (sem transparência) e **BMP** pequeno vão **direto** ao PDF, sem decodificar (rápido). **PNG com transparência grande, BMP grande, GIF e JPEG CMYK** passam pelo motor nativo do Protheus (`U_JCH2PFW`, que precisa estar compilado) uma vez e ficam em cache. WebP, SVG como `<img>`, AVIF e TIFF **não** são suportados.

Dica: imagem do tamanho exato que será impressa (ex.: logotipo de 200 px, não de 5000 px) = PDF menor e conversão mais rápida.

## 2.9 Fontes

| `font-family` pedida | Resultado |
|---|---|
| `Arial`, `Helvetica`, `sans-serif`, `Liberation Sans`, `Arimo` | Helvetica (métricas de Arial) |
| `Times New Roman`, `Times`, `serif`, `Liberation Serif` | Times |
| `Courier New`, `Courier`, `monospace` | Courier |
| `system-ui`, `DejaVu Sans` | **DejaVu Sans**, embutida no fonte (4 faces) |
| Qualquer outro nome (Segoe UI, Roboto, Calibri...) | **Pulado**; vale o próximo da lista; se nenhum servir, Times |
| Família declarada com `@font-face` | Tem prioridade |

Escreva sempre uma lista com fallback (`font-family: Roboto, Arial, sans-serif`), como se faz para a web.

### `@font-face`

```css
@font-face { font-family: "MinhaFonte"; src: url(data:font/ttf;base64,AAEAAAAS...) }
@font-face { font-family: "MinhaFonte"; src: url("/fontes/MinhaFonte.ttf"); font-weight: bold }
```

- **Só TrueType com contornos `glyf`** (`.ttf`). **WOFF, WOFF2 e OpenType CFF (`.otf`) não funcionam**: o texto cai na fonte padrão.
- `src` pode ser `data:` base64 ou arquivo do servidor (relativo ao `RootPath` ou à pasta `cBase`). Endereço `http(s)` **não** é baixado.
- A fonte é embutida **inteira** no PDF (sem subconjunto): uma fonte de 500 KB pesa 500 KB no PDF.
- O texto é Windows-1252: glifos fora disso não são acessíveis.

## 2.10 QR Code e código de barras

O motor **não executa JavaScript**, mas **reconhece** estas chamadas dentro de `<script>` e desenha o resultado de verdade:

```html
<div id="qr" style="width:120px;height:120px"></div>
<svg id="bc" width="190" height="46"></svg>
<script>
  new QRCode(document.getElementById("qr"), {text: "https://exemplo.invalid/pedido/1234", width: 120, height: 120});
  JsBarcode("#bc", "78900001234567", {format: "ITF", height: 40});
</script>
```

- **QR Code**: `new QRCode(document.getElementById("id"), {text: "..." ou atob("..."), width: W, height: H})`. Codificação em modo byte (UTF-8), correção de erro M, versões 1 a 20 (até 666 bytes). O texto precisa ser um **literal** (variável não é lida). Como o HTML sai do ADVPL, é só concatenar o valor na string.
- **Código de barras**: `JsBarcode("#id", "dígitos", {format: "ITF", ...})`, **somente ITF** (Intercalado 2 de 5, o dos boletos), com quantidade **par** de dígitos. O texto legível sob as barras não é desenhado: escreva-o você mesmo em um `<div>`.
- Cada QR/código precisa de um `id` único na página.

## 2.11 Paginação

- A quebra é automática; nunca corta **no meio de uma linha de texto**.
- `page-break-before/after: always` (ou `break-before/after: page`) força quebra; `page-break-inside: avoid` / `break-inside: avoid` evita partir o bloco ou a linha de tabela. **Só valem no nível superior** do documento (não dentro de células de tabela, flex ou grid).
- `thead` e `tfoot` **se repetem em cada página** se a tabela atravessar páginas e o cabeçalho couber em 1/4 da folha.
- `position: fixed` se repete em **todas** as páginas (marca d'água, faixa).
- Conteúdo mais largo que a área útil é **reduzido** para caber (como o "ajustar à página" do Chrome), no máximo 1,5 vez, só no caminho `ConverterBytes`.
- Limite de segurança: 500 páginas por documento.

## 2.12 Desempenho

Os tempos medidos em Windows e em Linux, as especificações das máquinas e o método estão em [06-fidelidade-e-desempenho.md](06-fidelidade-e-desempenho.md#64-desempenho) (de dezenas de milissegundos numa página simples a cerca de 1,5 s para 12 etiquetas com QR Code e códigos de barras).

Dicas: prefira `U_JcH2pMem` (sem disco); evite imagens enormes; para muitas páginas iguais, monte **um** HTML com todas as linhas em vez de um HTML por página (quando o layout permitir); `img=0` evita esperar rede.

## 2.13 Segurança

- **O motor não executa o HTML**: não roda JavaScript, não abre `iframe`, não carrega CSS externo (`<link>`, `@import`) — o que reduz a superfície de ataque comparado a um navegador no servidor.
- Mesmo assim, **escape tudo que vier de fora** antes de montar o HTML (veja `U_H2PEsc` em [`examples/ex00_utilitarios.prw`](../examples/ex00_utilitarios.prw)). Um `<` solto num nome quebra o layout; HTML não confiável pode referenciar imagens `http(s)` (o servidor fará a requisição, com o tempo limite de 6 s) ou arquivos locais por `src`.
- Se usar o REST, **exija autenticação** e limite quem pode chamar; o endpoint converte qualquer HTML recebido.
- Imagens remotas: o servidor do Protheus fará a requisição (risco de SSRF). `img=0` (ou `oC:lImgUrl := .F.`) desliga **só o download `http(s)`**: ele **não** impede que `<img src="caminho">` e `@font-face` leiam arquivos locais dentro do `RootPath`. Para HTML não confiável, restrinja também a saída de rede e o que existe no `RootPath`.
- **Sem limite de tamanho nem de tempo**: o REST não limita o corpo da requisição nem o tempo de conversão; um HTML hostil (enorme ou patológico) gasta CPU e memória da thread. Coloque um limite de corpo e de taxa na frente (proxy/balanceador) e use usuário de serviço dedicado.
- Veja também [SECURITY.md](../SECURITY.md).
- Senha de PDF: veja o aviso em [2.5](#25-u_jcpdfsenha--senha-para-abrir).

## 2.14 `U_JcH2pImp` — imprimir direto, sem PDF

Imprime o HTML direto na impressora, desenhando na `FWMsPrinter` como os relatórios do Protheus (nada de baixar e abrir o PDF).

```advpl
Local cErro := ""
Local aAv   := {}
Local lOk   := jc.h2p.U_JcH2pImp({cHtml}, @cErro, "", "Fatura", 1, , @aAv)
```

| Parâmetro | Uso |
|---|---|
| `aHtmls` | um HTML por documento, na ordem |
| `cErro` | por referência: `""` se deu certo; `"impressao cancelada"` se o usuário cancelou o diálogo |
| `cBase` | pasta (a partir do `RootPath`) das imagens relativas |
| `cJob` | nome do trabalho no spool |
| `nModo` | `1` = spool com diálogo (padrão, só em tela); `2` = PDF gerado pela `FWMsPrinter` no servidor (teste/job) |
| `aAvisos` | por referência: o que não saiu na impressão |
| `oSetup` | `FWMsPrinter` já configurada: imprime nela, sem abrir o diálogo |
| `aRest` | com `oSetup`: `{resolução, margem}` que ela tinha; é restaurada depois de imprimir |

**Como o texto sai igual ao Chrome.** A `FWMsPrinter` só conhece as fontes instaladas na estação. Para o texto das fontes do `@font-face`, o `jc.raster` lê a TrueType (`glyf`, `loca`, `cmap`), converte os contornos em cobertura de pixels e o `SpoolOut` envia o resultado como imagem de 216 dpi, nas mesmas posições que o gerador de PDF usa. Texto girado ou fonte ilegível volta à fonte da impressora.

**Limites da impressora:** sem recorte, sem transparência (mistura com o branco), degradê em faixas, canto arredondado reto. Linhas tracejadas muito finas saem mais finas na resolução 72.
