<h1 align="center">Html2PDF para ADVPL/TLPP</h1>

<p align="center"><b>Escreva o documento em HTML e CSS. O Protheus entrega o PDF.</b><br>
Sem navegador, sem Chrome headless, sem <code>wkhtmltopdf</code>, sem serviço externo e sem instalar nada no servidor:<br>
são <b>20 mil linhas de ADVPL/TLPP puro</b> e uma chamada de função.</p>

<p align="center"><i>English: <a href="README.en.md">README.en.md</a></i></p>

```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)      // HTML (texto)  ->  PDF (bytes), em memória, dentro do AppServer
```

<table>
<tr>
<td align="center"><img src="docs/img/ex09.png" width="230"><br><b>Boleto com Pix</b><br><sub>QR Code, código de barras e linha digitável calculados em ADVPL</sub></td>
<td align="center"><img src="docs/img/ex12.png" width="480"><br><b>Proposta comercial de 5 páginas</b><br><sub>capa em página inteira, sumário, tabela que pagina, assinaturas</sub></td>
<td align="center"><img src="docs/img/ex11.png" width="230"><br><b>Crachás em lote</b><br><sub>8 por folha, cor por departamento, QR e código de barras</sub></td>
</tr>
<tr>
<td colspan="2" align="center"><img src="docs/img/ex10.png" width="640"><br><b>Painel executivo em A4 paisagem</b><br><sub>KPIs, mapa de calor, ranking, metas: só HTML e CSS, nenhuma biblioteca de gráficos</sub></td>
<td align="center"><img src="docs/img/ex13.png" width="230"><br><b>Etiquetas de expedição 100 x 150 mm</b><br><sub>papel definido no CSS, uma por página</sub></td>
</tr>
</table>

*Todos os PDFs acima saem dos exemplos deste repositório ([`examples/`](examples), PDFs prontos em [`examples/output`](examples/output)), com dados totalmente fictícios.*

> Autor: **Julio** · juliocbarros339@gmail.com · licença **MIT + Commons Clause** (uso livre, **proibido vender**) — veja [LICENCA.md](LICENCA.md).

---

## Documento no Protheus nunca mais precisa ser doloroso

Quem já fez um boleto, uma DANFE, um orçamento ou um relatório gerencial no Protheus conhece o roteiro: `FWMsPrinter`, centenas de linhas de `Say`, `Box` e `Line` com coordenadas na mão, controle de página na mão, teste rodando no ERP a cada ajuste de dois milímetros. Ou então um navegador instalado no servidor, ou um serviço de terceiros recebendo os dados da empresa.

O Html2PDF troca tudo isso por **HTML e CSS**: o que qualquer pessoa já sabe escrever, que se visualiza no navegador antes de ir para o ERP e que um designer consegue ajustar sozinho.

<table>
<tr><th>Antes: coordenadas na mão</th><th>Agora: HTML</th></tr>
<tr><td>

```advpl
oPrn:Say(40, 30, "Fatura 0001234", oF18)
oPrn:Box(80, 30, 120, 560)
For nI := 1 To Len(aItens)
  oPrn:Say(nLin, 40,  aItens[nI,1], oF10)
  oPrn:Say(nLin, 380, Transform(aItens[nI,2], ;
           "@E 999,999.99"), oF10)
  nLin += 14
  If nLin > 780        // paginação:
    oPrn:EndPage()     // por sua conta
    oPrn:StartPage()
    nLin := 80
    // e redesenhar o cabeçalho...
  EndIf
Next
```

</td><td>

```advpl
cHtml := "<h1>Fatura 0001234</h1><table>"
cHtml += "<thead><tr><th>Item</th><th>Valor</th></tr></thead>"
For nI := 1 To Len(aItens)
  cHtml += "<tr><td>" + aItens[nI,1] + "</td><td>" + ;
           Transform(aItens[nI,2], "@E 999,999.99") + "</td></tr>"
Next
cHtml += "</table>"

// cabeçalho repetido, página quebrada
// e linha sem partir: o motor cuida
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
```

</td></tr>
</table>

## O que isso muda na prática

- **Documento novo em horas, não em dias.** Layout é CSS: cor, grade, degradê, borda, tipografia. O que o designer entrega em HTML vai quase direto para o ERP.
- **Um padrão visual para tudo.** Boleto, orçamento, extrato, etiqueta, contrato e painel gerencial compartilham o mesmo CSS; trocar a identidade visual da empresa é editar um bloco de estilo.
- **Zero infraestrutura.** Nada para instalar, licenciar, atualizar ou vigiar no servidor. Roda em **job, REST e tela**, em AppServer **Linux e Windows**, e o dado da empresa nunca sai do AppServer.
- **Mesma saída em qualquer lugar.** O PDF sai idêntico no job das 3 da manhã, no REST do portal e na rotina do usuário: não depende de impressora, de driver nem de resolução de tela.
- **Dá para testar fora do ERP.** O HTML abre no navegador; o motor ainda tem [uma ferramenta](tools/comparar_com_chrome.py) que mede a diferença para o Chrome.

## Veja o que dá para fazer

### Boleto bancário com Pix, do cálculo ao desenho — [`ex09_boleto_pix.prw`](examples/ex09_boleto_pix.prw)

<img src="docs/img/ex09.png" width="360" align="right">

Cartão "Pague com Pix" com degradê e QR Code, recibo do pagador, ficha de compensação em tabela e **código de barras ITF de 44 dígitos**. O fator de vencimento, o dígito verificador módulo 11 do código de barras e o módulo 10 de cada campo da linha digitável são calculados no próprio exemplo, em ADVPL.

```advpl
cBarra := Left(cBase, 4) + H2PBolM11(cBase) + SubStr(cBase, 5)   // DV módulo 11
// ...e no HTML:  JsBarcode("#bc", "99991169200001234560001234567800000000123090", {format: "ITF"});
//                new QRCode(document.getElementById("qrpix"), {text: "<payload do Pix>"});
```

O motor lê essas chamadas de `JsBarcode` e `QRCode` (sem executar JavaScript) e **desenha as barras e o QR de verdade no PDF**, como vetor.

<br clear="right">

### Painel executivo sem ferramenta de BI — [`ex10_painel_executivo.prw`](examples/ex10_painel_executivo.prw)

<img src="docs/img/ex10.png" width="520" align="right">

A faixa de título tem degradê; os quatro KPIs têm mini gráfico de colunas; o **mapa de calor região × mês** tem a cor de cada célula calculada em ADVPL (do azul claro ao escuro conforme o valor); o ranking e a barra de composição são `div` com largura em `%`; a tabela é zebrada com `:nth-child(even)`; as metas têm barra de progresso.

```advpl
cHtml += '<td style="background:#' + H2PPnlHex(Int(232 - (nT * 211))) + ... + '">' + cValToChar(nV) + '</td>'
```

Nenhuma biblioteca de gráficos, nenhum JavaScript. Trocar o array por um `SELECT` e o painel vira o relatório do mês.

<br clear="right">

### Documentos comerciais de várias páginas — [`ex12_proposta_comercial.prw`](examples/ex12_proposta_comercial.prw)

<img src="docs/img/ex12.png" width="100%">

Capa em **página inteira** com degradê diagonal, sumário com pontilhado, quadros de destaque, texto justificado, **tabela de itens que ocupa quantas páginas precisar, repetindo o cabeçalho e sem partir nenhuma linha**, quebras de página forçadas entre as seções e bloco de assinaturas. É o documento que costuma sair de um editor de texto; aqui sai do orçamento, na hora, com 5 ou 500 itens.

### Crachás, carteirinhas e etiquetas em lote — [`ex11_crachas.prw`](examples/ex11_crachas.prw), [`ex13_etiquetas_expedicao.prw`](examples/ex13_etiquetas_expedicao.prw), [`ex03_etiquetas.prw`](examples/ex03_etiquetas.prw)

<img src="docs/img/ex11.png" width="300" align="left" hspace="12">

Oito crachás por folha A4, um por colaborador, a partir de um array: faixa e avatar com degradê na cor do departamento, iniciais em círculo (`border-radius: 50%`), sombra, **QR Code** para o cadastro e **código de barras ITF** da matrícula. Troque o array por uma consulta ao cadastro de funcionários e a mesma função imprime 500 crachás num job.

As etiquetas de expedição usam o recurso que mais surpreende no CSS: o **tamanho do papel** (`@page { size: 100mm 150mm }`) e a quebra de página (`break-after: page`) fazem uma etiqueta por página, pronta para a bobina da impressora térmica.

<br clear="left">

## Quer ver rodando em 5 minutos?

1. **Compile** os fontes de [`src/`](src) no seu RPO e copie [`include/`](include) para a sua pasta de includes (ordem e requisitos em [docs/01-instalacao.md](docs/01-instalacao.md)).
2. **Chame** a função:

```advpl
#include "TOTVS.CH"

User Function MeuPdf()

	Local cHtml := '<meta charset="windows-1252"><h1 style="color:#1f4e79">Olá, mundo!</h1><p>PDF gerado em <b>ADVPL puro</b>.</p>'
	Local cErro := ""
	Local cPdf  := ""

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If Empty(cErro)
		MemoWrite("/spool/meu.pdf", cPdf)     // ou anexe a um e-mail, ou devolva no REST
	EndIf

Return
```

3. Para ver os 12 exemplos funcionando, compile `ex00` a `ex07` e `ex09` a `ex13` de [`examples/`](examples) e chame `U_H2PEx01()` ... `U_H2PEx13()` (menos o 8). O `ex08` é uma rota de medição de tempo, **só para ambiente de teste**: não compile em produção.

## Receitas que cabem em poucas linhas

```advpl
// PDF protegido por senha (criptografia RC4 128 bits, escrita em ADVPL), pronto para anexar a um e-mail
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
MemoWrite("/spool/extrato.pdf", cPdf)
jc.h2p.U_JcPdfSenha("/spool/extrato.pdf", "/spool/extrato_prot.pdf", SubStr(cCgc, 1, 6), @cErro)

// Capa + corpo + anexo (retrato e paisagem) num único PDF
jc.h2p.U_JcPdfJoin({"/spool/capa.pdf", "/spool/corpo.pdf", "/spool/anexo.pdf"}, "/spool/dossie.pdf", @cErro)

// Uma página HTML por funcionário, tudo num PDF só (holerite, carnê, laudo...)
cErro := jc.h2p.U_JcH2pPags(aPaginas, "/spool/", "/spool/holerites.pdf")

// O mesmo HTML direto na impressora, sem gerar PDF (diálogo padrão do Protheus)
lOk := jc.h2p.U_JcH2pImp({cHtml}, @cErro)
```

E por REST, para qualquer sistema (portal, app, outro ERP) pedir um PDF: `POST /jc/h2p/pdf` recebe o HTML e devolve os bytes. **Proteja o endpoint** (veja [Segurança do REST](#segurança-do-rest)).

## Por que dá para confiar

- **Layout de verdade**: blocos, inline, tabelas (cabeçalho repetido a cada página), listas, `float`, `position`, **flexbox**, **grid**, `calc()`, variáveis CSS `var()`, `@page`, `@media print`, cantos arredondados, sombras, degradês, opacidade, rotação.
- **Paginação como o navegador**: quebra automática, `page-break-*` / `break-*` (e `break-inside: avoid` para não partir linhas de tabela), `thead`/`tfoot` repetidos, viúvas e órfãs.
- **Fidelidade ao Chrome**: o motor foi calibrado contra o Chrome do servidor Linux em uma bateria de 66 documentos reais de um ERP (**semelhança média 0,87** numa escala de 0 a 1; **57 de 66** com o mesmo número de páginas do Chrome; a bateria não é publicada). Em documentos de produção (boleto, DANFE, extratos), o resultado chega a ser **idêntico ao pixel**. Método e números em [docs/06-fidelidade-e-desempenho.md](docs/06-fidelidade-e-desempenho.md). Não é um navegador: veja os limites abaixo.
- **QR Code e código de barras** (ITF) desenhados de verdade, lendo as mesmas chamadas `new QRCode(...)` / `JsBarcode(...)` que o navegador executaria.
- **Fontes**: Arial/Times/Courier (as 12 fontes base do PDF), **DejaVu Sans embutida no próprio fonte** (nada para copiar no servidor) e **`@font-face` com TrueType** (arquivo ou `data:` base64).
- **Imagens**: JPEG, PNG, BMP e GIF; de arquivo, `data:` URI ou `http(s)://` (com cache e tempo limite).
- **Senha no PDF** (RC4 de 128 bits em ADVPL) e **junção de PDFs** (parser de PDF próprio).
- **Impressão direta** (`U_JcH2pImp`) com rasterizador TrueType próprio, para o texto em `@font-face` sair igual na impressora.
- **Tudo em memória**: sem arquivo temporário no caminho principal.

### Como funciona por dentro

```mermaid
flowchart LR
    A[HTML + CSS] --> B[DOM]
    B --> C[Cascata CSS<br/>var, calc, @media]
    C --> D[Layout<br/>bloco, tabela, flex, grid]
    D --> E[Paginação<br/>thead, break-*]
    E --> F[Gerador de PDF<br/>fontes, QR, imagens, RC4]
    F --> G[(bytes do PDF)]
```

Tudo escrito em ADVPL/TLPP, sem biblioteca externa. A arquitetura completa está em [docs/05-arquitetura.md](docs/05-arquitetura.md).

## Testado em Windows e em Linux

| | Windows | Linux |
|---|---|---|
| AppServer | Protheus 7.00.260324P (release 2610) | Protheus 7.00.240223P |
| Máquina | Notebook Intel Core i5-13420H, 8 núcleos, 24 GB, SSD, Windows 11 Pro | Servidor de homologação compartilhado |
| Resultado | os fontes e os exemplos 01 a 07 compilam sem aviso e rodam | Os fontes e os 12 exemplos compilam sem aviso e rodam |

Os PDFs dos dois sistemas têm o mesmo texto e o mesmo desenho (exceto a hora impressa no ex01). Tempo de conversão dentro do AppServer, a quente (mediana de 10 execuções):

| Exemplo | Páginas | Windows (mediana, mín–máx) | Linux (mediana, mín–máx) |
|---|---|---|---|
| ex01 Olá, mundo | 1 | 41 ms (17–70) | 68 ms (67–287) |
| ex02 Fatura, 70 itens | 2 | 467 ms (431–526) | 656 ms (650–719) |
| ex03 Etiquetas, 12 com QR Code e código de barras | 1 | 982 ms (822–1324) | 1511 ms (1482–1908) |
| ex04 Relatório com gráficos | 1 | 281 ms (225–359) | 330 ms (327–354) |
| ex05 Certificado com senha (RC4 128 bits) | 1 | 102 ms (67–153) | 163 ms (162–183) |
| ex06 Dossiê juntando 3 PDFs | 5 | 526 ms (392–838) | 540 ms (532–684) |
| ex07 Carnê, lote de 6 páginas | 6 | 592 ms (546–774) | 680 ms (660–811) |

Os números variam entre rodadas e entre máquinas (no Windows até cerca de 65 %); são ordem de grandeza, não comparação entre sistemas. Os exemplos 09 a 13 só foram executados no Linux (o PDF gerado pelo ADVPL é idêntico, ao pixel, ao do mesmo HTML enviado direto ao motor) e levam cerca de 0,6 a 1,4 s cada, em servidor compartilhado; no Windows ainda não foram rodados. Detalhes, método e como reproduzir com [`tools/medir_exemplos.py`](tools/medir_exemplos.py): [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho).

## Exemplos prontos

| Exemplo | O que mostra |
|---|---|
| [`ex01_ola_mundo.prw`](examples/ex01_ola_mundo.prw) | O menor uso possível: variável com HTML → PDF |
| [`ex02_fatura.prw`](examples/ex02_fatura.prw) | Fatura de 70 itens: cabeçalho de tabela repetido, zebra, totais, `Transform()` |
| [`ex03_etiquetas.prw`](examples/ex03_etiquetas.prw) | 12 etiquetas em grade CSS, cada uma com QR Code e código de barras |
| [`ex04_relatorio_vendas.prw`](examples/ex04_relatorio_vendas.prw) | Painel em A4 paisagem: cartões com degradê, gráficos de barras só com CSS |
| [`ex05_certificado.prw`](examples/ex05_certificado.prw) | Certificado com moldura em degradê, protegido por senha |
| [`ex06_juntar_pdfs.prw`](examples/ex06_juntar_pdfs.prw) | Capa + corpo + anexo (retrato e paisagem) unidos em um só PDF |
| [`ex07_lote_de_paginas.prw`](examples/ex07_lote_de_paginas.prw) | Carnê de 6 parcelas, uma página HTML por parcela, tudo num PDF |
| [`ex09_boleto_pix.prw`](examples/ex09_boleto_pix.prw) | **Boleto com Pix**: QR Code, ITF de 44 dígitos, DV módulo 10/11, ficha de compensação |
| [`ex10_painel_executivo.prw`](examples/ex10_painel_executivo.prw) | **Painel executivo**: KPIs, mapa de calor calculado, ranking, metas, tabela zebrada |
| [`ex11_crachas.prw`](examples/ex11_crachas.prw) | **Crachás em lote**: avatar com degradê, QR Code e código de barras por pessoa |
| [`ex12_proposta_comercial.prw`](examples/ex12_proposta_comercial.prw) | **Proposta de 5 páginas**: capa, sumário, tabela que pagina, assinaturas |
| [`ex13_etiquetas_expedicao.prw`](examples/ex13_etiquetas_expedicao.prw) | **Etiquetas 100 x 150 mm**: papel pelo CSS, uma por página, ITF e QR de rastreio |

Cada um está explicado, com a imagem do resultado, em [docs/03-casos-de-uso.md](docs/03-casos-de-uso.md).

## Documentação completa

| Documento | Conteúdo |
|---|---|
| [docs/01-instalacao.md](docs/01-instalacao.md) | Requisitos, ordem de compilação, pastas criadas no servidor, REST |
| [docs/02-uso.md](docs/02-uso.md) | **Todas** as funções, parâmetros, retornos, REST, senha, junção, imagens, fontes, QR/barras, desempenho |
| [docs/03-casos-de-uso.md](docs/03-casos-de-uso.md) | Os 12 exemplos comentados + receitas (etiqueta, boleto, e-mail, anexo, lote) |
| [docs/04-referencia-html-css.md](docs/04-referencia-html-css.md) | O que o HTML/CSS suporta e o que **não** suporta, propriedade por propriedade |
| [docs/05-arquitetura.md](docs/05-arquitetura.md) | Como funciona por dentro: DOM → cascata → layout → paginação → PDF |
| [docs/06-fidelidade-e-desempenho.md](docs/06-fidelidade-e-desempenho.md) | Como a fidelidade ao Chrome foi medida e os números |

## Segurança do REST

> O endpoint `POST /jc/h2p/pdf` converte **qualquer HTML recebido** e **não tem autenticação própria nem limite de tamanho/tempo**. Exija autenticação, coloque limites na frente e leia [SECURITY.md](SECURITY.md) antes de expô-lo. `img=0` só desliga o download de imagens `http(s)`; imagens locais do `RootPath` continuam legíveis.

## Limites (leia antes de adotar)

O motor **não é um navegador**. Ele **não executa JavaScript** (só reconhece três padrões de script: QR Code, código ITF e o texto do QR em `var T=`); **SVG inline genérico e `<canvas>` não aparecem**; não há links clicáveis, imagem de fundo (`background: url()`), cabeçalho/rodapé nem numeração de páginas por CSS; texto fora do Windows-1252 (CJK, emoji, cirílico...) vira `?`; `@font-face` só TrueType. A lista completa e honesta está em [docs/04-referencia-html-css.md](docs/04-referencia-html-css.md#8-limitações-e-comportamentos-conhecidos). Se o seu documento cabe nesses limites (e a imensa maioria dos documentos de ERP cabe), ele sai.

## Requisitos

AppServer Protheus com **TLPP** habilitado. Desenvolvido num AppServer **Linux, build 7.00.240223P**; os fontes e os exemplos também compilam e rodam em AppServer **Windows, build 7.00.260324P**, com PDFs de mesmo texto e desenho que os do Linux (tempos em [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho)). Não depende de nenhuma tabela do Protheus: é só processamento de texto e bytes.

## Licença

[MIT + Commons Clause](LICENSE): **qualquer pessoa pode usar, estudar e modificar gratuitamente; ninguém pode vender** o Html2PDF (nem hospedagem ou suporte cujo valor seja o próprio Html2PDF). Resumo em português em [LICENCA.md](LICENCA.md). A fonte DejaVu embutida tem licença própria ([THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)). Atenção: por restringir a venda, a licença **não é "open source"** pela definição da OSI; o projeto é *source-available*.

## Marcas

Protheus e TOTVS são marcas da TOTVS S.A.; Chrome e Google são marcas da Google LLC; Windows e Microsoft são marcas da Microsoft Corporation. Este projeto é independente e **não é afiliado, patrocinado nem endossado** por nenhuma delas. "Banco Exemplo" e todos os nomes, valores, CPFs, CNPJs, e-mails e números dos exemplos são fictícios.

## Autor

**Julio** — desenvolvedor ADVPL/TLPP · juliocbarros339@gmail.com
Todos os fontes trazem `@author Julio | juliocbarros339@gmail.com`.
Sugestões, dúvidas e relatos de uso são bem-vindos (abra uma *issue* ou escreva por e-mail). Contribuições são aceitas sob a mesma licença: veja [CONTRIBUTING.md](CONTRIBUTING.md). Vulnerabilidades: [SECURITY.md](SECURITY.md).
