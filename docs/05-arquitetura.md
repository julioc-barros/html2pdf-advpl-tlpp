# 5. Arquitetura — como funciona por dentro

O Html2PDF tem cerca de **20 mil linhas** de ADVPL/TLPP e nenhuma dependência além do próprio AppServer. Este documento mostra o caminho de um HTML até o PDF, as decisões de projeto e os problemas de ADVPL/Protheus que precisaram ser contornados.

## 5.1 O caminho do HTML ao PDF

```
 HTML (texto)
    │  Decodifica            utf8 / cp1252 / auto → Windows-1252
    ▼
 Dom:Parse                   jc.dom.tlpp       leitor de HTML no estilo do HTML real (fechamento implícito, foster parenting)
    │
    ▼
 Sheet:AddSheet              jc.css.tlpp       CSS do "navegador" (UA) + CSS do autor (<style>, style="")
    │
    ▼
 Cascade:Run                 jc.cascata.tlpp   cascata: especificidade, herança, var(), calc(), shorthands, @media, @font-face
    │                                          → estilo computado de cada nó
    ▼
 Layout:Run / Flow           jc.layout.tlpp    blocos, linhas de texto, tabelas, listas, float, position, rotação
                             jc.flex.tlpp      flexbox, grid, absolutos
    │                                          → uma "folha contínua" com uma lista de operações de desenho
    ▼
 Conversor:Pagina2           jc.conversor.tlpp paginação: fatia a folha em páginas, repete thead/tfoot e itens fixos
    │
    ▼
 PdfOut                      jc.pdf.tlpp       gerador de PDF: fontes, texto, retângulos, degradês, imagens, QR, opacidade
    │         ▲
    │         └── Metricas (jc.fontes) · TtfFonte (jc.ttf) · FonteDeja · QrEnc (jc.qr) · ImgRemota / ImgPrep
    ▼
 PDF (bytes)                 opcional: PdfMerge (junção) · PdfCifra (senha)
```

| Etapa | Classe | Fonte |
|---|---|---|
| Fachada, paginação e pintura | `Conversor` | `jc.conversor.tlpp` |
| Leitura do HTML | `Dom` | `jc.dom.tlpp` |
| Valores e folhas de CSS | `Util`, `Sheet` | `jc.css.tlpp` |
| Cascata de estilos | `Cascade` | `jc.cascata.tlpp` |
| Layout (blocos, texto, tabela) | `Layout` | `jc.layout.tlpp` |
| Flexbox, grid, posicionamento | `Flow` | `jc.flex.tlpp` |
| Gerador de PDF | `PdfOut` | `jc.pdf.tlpp` |
| Métricas de fonte | `Metricas` | `jc.fontes.tlpp` |
| Leitor de TrueType | `TtfFonte` | `jc.ttf.tlpp` |
| DejaVu Sans embutida | `FonteDeja` | `jc.fontedeja.tlpp` |
| Codificador de QR Code | `QrEnc` | `jc.qr.tlpp` |
| Imagens remotas e cache | `ImgRemota` | `jc.imgurl.tlpp` |
| Preparo de imagens difíceis | `ImgPrep` (+ `U_JCH2PFW`) | `jc.imgprep.tlpp`, `jc.fwprint.prw` |
| Junção de PDFs | `PdfMerge` | `jc.pdfmerge.tlpp` |
| Senha (RC4 128) | `PdfCifra` | `jc.pdfsenha.tlpp` |

## 5.2 Decisões de projeto

### Layout numa folha contínua, depois paginar
O layout é calculado **uma vez**, numa folha de altura ilimitada, e só depois fatiado em páginas. Isso simplifica o código (o layout não sabe que existem páginas) e permite o mesmo tratamento para `thead` repetido, `position: fixed` e quebras forçadas. Os pontos de quebra possíveis (fim de linha de texto, fim de bloco, fim de linha de tabela) são **registrados durante o layout**; a paginação escolhe entre eles, e nunca corta uma linha de texto ao meio.

### Gerador de PDF próprio, sem `FWMsPrinter` no caminho principal
Em job e REST o `GetTextWidth` do `FWMsPrinter` devolve `0`, o que inviabiliza medir texto. A solução foi **medir o texto sem o motor gráfico**: as larguras (em 1/1000 de em) das 12 fontes base do PDF (Helvetica, Times, Courier × normal/negrito/itálico/negrito-itálico), com as métricas de Arial, Times New Roman e Courier New, e os pares de *kerning* de Arial/Times, vivem em tabelas geradas por script (`Metricas`). O PDF é escrito direto (`PdfOut`): objetos, fluxos, fontes WinAnsi, `ExtGState` para opacidade, *shading* axial para `linear-gradient`, *clipping* para cantos arredondados e `overflow`.

O `FWMsPrinter` só é usado, no caminho principal, em um lugar: decodificar **imagens difíceis** (`Conversor` ainda guarda um caminho legado de pintura por `FWMsPrinter`, `lPdf := .F.`, hoje não usado) (PNG com transparência grande, GIF...). Decodificar pixel a pixel em ADVPL custaria ~23 µs por pixel (um logotipo de 5001×600 levava ~70 s); o motor nativo gera um PDF de uma página com a imagem, o Html2PDF lê desse PDF os fluxos já prontos (cor + máscara) e guarda num cache `.jci`. Resultado: ~6 s na primeira vez e custo zero nas seguintes. JPEG e PNG simples **nem decodificam**: os bytes vão direto ao PDF (`DCTDecode` / `FlateDecode` com preditor).

### Imitar o Chrome, de propósito
A referência de "como deve ficar" é o Chrome. Várias regras existem só para reproduzi-lo: arredondar bordas e margens de página para pixel inteiro, avanço de letra em pixel inteiro nas fontes `@font-face`, modo *quirks* sem `<!DOCTYPE>`, "ajustar à página" (reduz o conteúdo largo, como a impressão do Chrome), `@media` avaliado como impressão, a lista de nomes de fonte que o Chrome do Linux resolve para Liberation/DejaVu e a regra "nome sem fonte instalada é pulado; se nada servir, Times". Veja [06-fidelidade-e-desempenho.md](06-fidelidade-e-desempenho.md).

### Zero instalação no servidor
Tudo que o motor precisa vai **dentro dos fontes**: as métricas são tabelas em código; a fonte DejaVu Sans vai em base64 em `jc.fontedeja.tlpp` (4 faces recortadas ao alfabeto Windows-1252, sem *hinting*, ~26 KB cada) e é decodificada em memória na hora de usar. Nada para copiar, nada para configurar (o motor ainda grava, por conveniência e como cache, as pastas opcionais `jcfontes/` e `jcimgcache/`; veja [01-instalacao.md](01-instalacao.md#13-o-que-é-criado-no-servidor-sozinho)).

### Algoritmos implementados a partir das especificações
- **Leitor de TrueType** (`TtfFonte`): tabelas `head`, `hhea`, `hmtx`, `cmap` (formato 4) e `glyf`, para embutir fontes `@font-face` e medir texto.
- **QR Code** (`QrEnc`): modo byte, correção de erro M, versões 1–20, escolha da melhor máscara pela regra de penalidade, desenho em módulos.
- **Código ITF** (Intercalado 2 de 5) com as mesmas larguras de barra do JsBarcode.
- **Leitor e gravador de PDF** (`PdfMerge`): *tokenizer* de objetos PDF, tabelas `xref` (inclusive *xref streams*), renumeração de objetos e cópia dos fluxos sem descompactar.
- **Criptografia RC4 128** do PDF (`PdfCifra`): derivação de chave (MD5), entradas `/O` e `/U`, cifragem objeto a objeto.

## 5.3 Armadilhas de ADVPL/Protheus encontradas (e como foram contornadas)

Desenvolver isto em ADVPL exigiu conhecer bem os cantos do ambiente. Registro aqui o que custou tempo, para quem for escrever código parecido:

| Armadilha | O que acontece | Contorno |
|---|---|---|
| Nomes de função/método com os **10 primeiros caracteres** iguais | Em fontes `.prw` (AdvPL) dá erro de redefinição: o compilador só distingue 10 caracteres. Em fontes `.tlpp` essa limitação não apareceu nos testes (o código tem pares assim, como `JcHtmFoster` e `JcHtmFosterNd`), mas nomes distintos são mais seguros | Nomes que diferem logo no começo (`JcHtmCFm`, `JcHtmQrNw`, `JcHtmBcLe`...) |
| `<>` e `=` entre strings | Comparação **inexata**: `"abc" = "ab"` é verdadeiro (prefixo) | `.Not. (a == b)` e `==` |
| Ler uma chave inexistente de `JsonObject` | **Cria** a chave | `hasProperty()` antes de ler |
| `RC4Crypt` nativa com chave de bytes altos | Derruba o AppServer (SIGSEGV) | RC4 escrito em ADVPL |
| `GetTextWidth` do `FWMsPrinter` em job/REST | Devolve 0 | Tabelas próprias de métricas |
| Funções de arquivo fora do `RootPath` | Caminho absoluto do SO é tratado como relativo ao `RootPath` | Normalizar o caminho (`JcH2pRel`) e criar os arquivos dentro do `RootPath` |
| `FRename`/`FErase` no Linux | Perdem a caixa (maiúsculas) do nome, deixando arquivos órfãos | Gravar direto com `FOpen/FCreate(..., .F.)` |
| Renomear/mover um fonte já compilado | `Duplicated class` (o RPO guarda a definição pelo nome antigo) | Manter nomes e namespace; ou retirar o objeto antigo do RPO |
| Variáveis com nomes de palavras reservadas | `cFilial` e `aS` não são aceitos como nome de variável | Outros nomes |
| `IIf()` e `If()` em linha | Evitados por legibilidade e para não esconder avaliação de ramos | `If/Else/EndIf` |
| Linhas muito longas de base64 | Limite de tamanho de literal/linha | Blocos de 1900 caracteres concatenados |

## 5.4 Como o código está organizado

- **Um arquivo por responsabilidade**, com a classe principal no nome (`jc.flex.tlpp` → `Flow`). Os fontes têm cabeçalho explicando o *porquê* do módulo e cada função/método tem bloco `Protheus.doc`.
- **Comentários explicam o "porquê"** (por exemplo, por que a margem do topo da página seguinte é descartada: porque o Chrome faz assim), e as divergências conhecidas em relação ao Chrome estão escritas ao lado do código que as causa.
- **Constantes por posição em array** (`include/jc.h2p.ch`): nó do DOM, regra de CSS, átomo de linha, operação de desenho, célula de tabela, item de flex e de grid são arrays com *defines* de índice (`ND_TAG`, `CL_ROW`, `FX_GROW`...), o que em ADVPL é bem mais rápido que objetos para estruturas pequenas criadas aos milhares.
- Compila sem avisos no build testado e sem `ConOut` nem `IIf` (há uma pequena função própria `IIf2` em `jc.qr.tlpp`).
