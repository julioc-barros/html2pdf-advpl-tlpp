# Html2PDF (ADVPL/TLPP)

**Conversor de HTML + CSS para PDF escrito 100% em ADVPL/TLPP, para o TOTVS Protheus.**
Sem navegador, sem `wkhtmltopdf`, sem Chrome headless, sem biblioteca externa e sem instalar nada no servidor: você passa um texto HTML para uma função e recebe os bytes de um PDF.

*English: see [README.en.md](README.en.md).*

> Autor: **Julio** · juliocbarros339@gmail.com · licença **MIT + Commons Clause** (uso livre, **proibido vender**) — veja [LICENCA.md](LICENCA.md).

```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)      // HTML (texto) -> PDF (bytes)
```

| Fatura de 2 páginas | Etiquetas com QR Code e código de barras | Painel de vendas (paisagem) |
|---|---|---|
| <img src="docs/img/ex02.png" width="220"> | <img src="docs/img/ex03.png" width="220"> | <img src="docs/img/ex04.png" width="300"> |

*Os três PDFs acima foram gerados pelos exemplos deste repositório (pasta [`examples/output`](examples/output)), com dados totalmente fictícios.*

## Por que isto existe

No Protheus, gerar PDF "bonito" costuma significar `FWMsPrinter` com centenas de linhas de coordenadas (`Say`, `Box`, `Line`), ou instalar um navegador/ferramenta no servidor, ou mandar o dado para um serviço externo. O Html2PDF troca isso por HTML e CSS — o que qualquer pessoa sabe escrever e que dá para visualizar no navegador antes de rodar no ERP:

- **Layout de verdade**: blocos, inline, tabelas (com cabeçalho repetido a cada página), listas, `float`, `position`, **flexbox**, **grid**, `calc()`, variáveis CSS `var()`, `@page`, `@media print`, cantos arredondados, sombras, degradês, opacidade, rotação.
- **Paginação como o navegador**: quebra de página automática, `page-break-*` / `break-*` (e `break-inside: avoid` para não partir linhas de tabela), `thead`/`tfoot` repetidos, viúvas e órfãs.
- **Fidelidade ao Chrome**: o motor foi calibrado contra o Chrome do servidor Linux em uma bateria de 66 documentos reais de um ERP (**semelhança média 0,87** numa escala de 0 a 1; **57 de 66** com o mesmo número de páginas do Chrome; a bateria não é publicada). Método e números em [docs/06-fidelidade-e-desempenho.md](docs/06-fidelidade-e-desempenho.md). Não é um navegador: veja os limites abaixo.
- **QR Code e código de barras** (ITF) desenhados de verdade no PDF, lendo as mesmas chamadas `new QRCode(...)` / `JsBarcode(...)` que o navegador executaria.
- **Fontes**: Arial/Times/Courier (as 12 fontes base do PDF), **DejaVu Sans embutida no próprio fonte** (nada para copiar no servidor) e **`@font-face` com TrueType** (arquivo ou `data:` base64).
- **Imagens**: JPEG, PNG, BMP e GIF; de arquivo, `data:` URI ou `http(s)://` (com cache e tempo limite).
- **Senha no PDF** (criptografia RC4 de 128 bits **escrita em ADVPL**) e **junção de PDFs** (parser de PDF próprio).
- **REST pronto**: `POST /jc/h2p/pdf` recebe HTML e devolve o PDF.
- Roda em **job, REST e tela**; tudo em memória (sem arquivo temporário no caminho principal).

## Começando em 5 minutos

1. **Compile** os fontes de [`src/`](src) no seu RPO (e copie [`include/`](include) para a sua pasta de includes) (ordem e requisitos em [docs/01-instalacao.md](docs/01-instalacao.md)).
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

3. Para ver tudo funcionando, compile `ex00` a `ex07` de [`examples/`](examples) e chame `U_H2PEx01()` ... `U_H2PEx07()`. (O `ex08` é uma rota de medição de tempo, **só para ambiente de teste**: não compile em produção.)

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

Cada um está explicado, com a imagem do resultado, em [docs/03-casos-de-uso.md](docs/03-casos-de-uso.md).

## Testado em Windows e em Linux

| | Windows | Linux |
|---|---|---|
| AppServer | Protheus 7.00.260324P (release 2610) | Protheus 7.00.240223P |
| Máquina | Notebook Intel Core i5-13420H, 8 núcleos, 24 GB, SSD, Windows 11 Pro | Servidor de homologação compartilhado |
| Resultado | 18 fontes + 9 de `examples/` compilam sem aviso; 7 exemplos rodam | Idem |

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

Os números variam entre rodadas e entre máquinas (no Windows até cerca de 65 %); são ordem de grandeza, não comparação entre sistemas. Detalhes, método, observações e como reproduzir com [`tools/medir_exemplos.py`](tools/medir_exemplos.py): [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho).

## Documentação completa

| Documento | Conteúdo |
|---|---|
| [docs/01-instalacao.md](docs/01-instalacao.md) | Requisitos, ordem de compilação, pastas criadas no servidor, REST |
| [docs/02-uso.md](docs/02-uso.md) | **Todas** as funções, parâmetros, retornos, REST, senha, junção, imagens, fontes, QR/barras, desempenho |
| [docs/03-casos-de-uso.md](docs/03-casos-de-uso.md) | Os 7 exemplos comentados + receitas (etiqueta, boleto, e-mail, anexo, lote) |
| [docs/04-referencia-html-css.md](docs/04-referencia-html-css.md) | O que o HTML/CSS suporta e o que **não** suporta, propriedade por propriedade |
| [docs/05-arquitetura.md](docs/05-arquitetura.md) | Como funciona por dentro: DOM → cascata → layout → paginação → PDF |
| [docs/06-fidelidade-e-desempenho.md](docs/06-fidelidade-e-desempenho.md) | Como a fidelidade ao Chrome foi medida e os números |

## Segurança do REST

> O endpoint `POST /jc/h2p/pdf` converte **qualquer HTML recebido** e **não tem autenticação própria nem limite de tamanho/tempo**. Exija autenticação, coloque limites na frente e leia [SECURITY.md](SECURITY.md) antes de expô-lo. `img=0` só desliga o download de imagens `http(s)`; imagens locais do `RootPath` continuam legíveis.

## Limites (leia antes de adotar)

O motor **não executa JavaScript** (só reconhece três padrões de script: QR Code, código ITF e o texto do QR em `var T=`); **SVG inline genérico e `<canvas>` não aparecem**; não há links clicáveis, imagem de fundo (`background: url()`), cabeçalho/rodapé nem numeração de páginas por CSS; texto fora do Windows-1252 (CJK, emoji, cirílico...) vira `?`; `@font-face` só TrueType. A lista completa e honesta está em [docs/04-referencia-html-css.md](docs/04-referencia-html-css.md#8-limitações-e-comportamentos-conhecidos).

## Requisitos

AppServer Protheus com **TLPP** habilitado. Desenvolvido num AppServer **Linux, build 7.00.240223P**; os 18 fontes e os 7 exemplos também compilam e rodam em AppServer **Windows, build 7.00.260324P**, com PDFs de mesmo texto e desenho que os do Linux (tempos em [docs/06](docs/06-fidelidade-e-desempenho.md#64-desempenho)). Não depende de nenhuma tabela do Protheus: é só processamento de texto e bytes.

## Licença

[MIT + Commons Clause](LICENSE): **qualquer pessoa pode usar, estudar e modificar gratuitamente; ninguém pode vender** o Html2PDF (nem hospedagem ou suporte cujo valor seja o próprio Html2PDF). Resumo em português em [LICENCA.md](LICENCA.md). A fonte DejaVu embutida tem licença própria ([THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)). Atenção: por restringir a venda, a licença **não é "open source"** pela definição da OSI; o projeto é *source-available*.

## Marcas

Protheus e TOTVS são marcas da TOTVS S.A.; Chrome e Google são marcas da Google LLC; Windows e Microsoft são marcas da Microsoft Corporation. Este projeto é independente e **não é afiliado, patrocinado nem endossado** por nenhuma delas.

## Autor

**Julio** — desenvolvedor ADVPL/TLPP · juliocbarros339@gmail.com
Todos os fontes trazem `@author Julio | juliocbarros339@gmail.com`.
Sugestões, dúvidas e relatos de uso são bem-vindos (abra uma *issue* ou escreva por e-mail). Contribuições são aceitas sob a mesma licença: veja [CONTRIBUTING.md](CONTRIBUTING.md). Vulnerabilidades: [SECURITY.md](SECURITY.md).
