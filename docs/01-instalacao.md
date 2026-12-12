# 1. Instalação

## 1.1 Requisitos

| Item | Requisito |
|---|---|
| AppServer | Protheus com **TLPP** habilitado. Validado em AppServer **Linux (build 7.00.240223P)** e **Windows (build 7.00.260324P, release 2610)**; especificações das máquinas e tempos em [06-fidelidade-e-desempenho.md](06-fidelidade-e-desempenho.md#64-desempenho): os 7 exemplos geram o mesmo texto e o mesmo desenho nos dois. O código usa `IsSrvUnix()` e funciona com caminhos de Windows e de Linux. A bateria de 66 documentos de fidelidade foi feita só no Linux |
| Compilador | O mesmo que você já usa (TDS-VSCode, TDS-CLI...) |
| Includes | `tlpp-core.th`, `tlpp-rest.th` (só o REST), `TOTVS.CH`, `RPTDEF.CH`, `FWPRINTSETUP.CH` (padrão da TOTVS; os dois últimos por causa do caminho legado por `FWMsPrinter` que ainda existe em `jc.conversor.tlpp`, hoje não usado) e o [`include/jc.h2p.ch`](../include/jc.h2p.ch) deste repositório |
| Banco / dicionário | **Nenhum.** Não lê nem grava tabelas; não cria campos nem parâmetros |
| Rede | Só se o HTML usar imagens `http(s)://` (o servidor precisa alcançar a URL) |

## 1.2 O que compilar

Copie a pasta [`include/`](../include) para uma pasta de includes do seu projeto (o compilador não acha `.ch` dentro da subpasta do fonte) e compile os fontes de [`src/`](../src), **nesta ordem**:

| Ordem | Fonte | Papel |
|---|---|---|
| 1 | `src/Pdf/jc.fwprint.prw` | `U_JCH2PFW`: decodifica imagens "difíceis" com o motor nativo (usado por `jc.imgprep`) |
| 2 | `src/Pdf/jc.imgprep.tlpp` | Prepara imagens (decide o que vai direto ao PDF) |
| 3 | `src/Pdf/jc.ttf.tlpp`, `jc.fontes.tlpp`, `jc.fontedeja.tlpp`, `jc.qr.tlpp`, `jc.pdf.tlpp` | Fontes, QR Code e gerador de PDF |
| 4 | `src/Html/jc.css.tlpp`, `jc.dom.tlpp`, `jc.cascata.tlpp`, `jc.imgurl.tlpp` | HTML, CSS, cascata e imagens remotas |
| 5 | `src/Layout/jc.layout.tlpp`, `jc.flex.tlpp` | Layout |
| 6 | `src/Pdf/jc.pdfmerge.tlpp`, `jc.pdfsenha.tlpp` | Junção de PDFs e senha |
| 7 | `src/Entrada/jc.conversor.tlpp`, `jc.arquivo.html2pdf.tlpp` | Conversor e funções de entrada |
| 8 | `src/Entrada/jc.api.html2pdf.tlpp` | **Opcional**: o endpoint REST `POST /jc/h2p/pdf` |

> Com o TDS você pode selecionar os 18 arquivos e compilar de uma vez; a ordem da tabela é a de dependência (quem usa vem depois de quem é usado; `jc.layout` e `jc.flex` se referenciam, por isso entram juntos na mesma compilação).

Os fontes de `src/` e o `include/jc.h2p.ch` são **ASCII puro com fim de linha CRLF** (sem acentos, então não há risco de codificação). Os exemplos em `examples/` têm acentos e estão em **Windows-1252 com CRLF**, o padrão do compilador Protheus: **se você editar os exemplos, mantenha essa codificação** (um editor que salva em UTF-8 corrompe os acentos). O `.gitattributes` impede o Git de converter os fontes. O GitHub mostra os acentos dos exemplos como `�` porque não lê Windows-1252; abra-os num editor que respeite a codificação.

### Namespace

Tudo vive no namespace `jc.h2p`. De **fora** do namespace, chame as funções com o prefixo:

```advpl
cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
```

Se você renomear um fonte já compilado, o RPO guarda a definição pelo nome antigo e a recompilação dá **"Duplicated class"**: mantenha os nomes (e o namespace) ou retire o objeto antigo do RPO antes.

## 1.3 O que é criado no servidor (sozinho)

Nada precisa ser criado ou copiado à mão. Na primeira vez em que são necessárias, as pastas abaixo (dentro do `RootPath` do AppServer) são criadas pelo próprio motor; se o servidor não permitir gravar, o motor segue sem elas:

| Pasta | Para quê | Pode apagar? |
|---|---|---|
| `jcfontes/` | 4 arquivos `.ttf` da DejaVu Sans, extraídos do próprio fonte `jc.fontedeja.tlpp`; só servem de conveniência para você usar `@font-face` apontando para eles | Sim (volta a ser criada) |
| `jcimgcache/` | Cache de imagens baixadas por URL (validade de 24 h) e de imagens preparadas pelo motor nativo (`.jci`). **O motor não apaga arquivos antigos**: com o REST muito usado, limpe a pasta periodicamente (uma rotina agendada que remova o que tem mais de alguns dias) | Sim |

Além disso, `U_JcPdfJoin` e `U_JcPdfSenha` gravam um arquivo `.tmp` ao lado da saída enquanto trabalham; ele é renomeado no fim e removido se algo falhar (pode sobrar se o processo for encerrado no meio).

## 1.4 Testando

1. Compile `ex00` a `ex07` de [`examples/`](../examples) (`ex00_utilitarios.prw` primeiro). O `ex08_rota_de_medicao.tlpp` é só para medir tempo em ambiente de teste (veja [06](06-fidelidade-e-desempenho.md#64-desempenho)); não o compile em produção.
2. No SmartClient/console, ou num REST/job seu, chame `U_H2PEx01()`. Ele grava `/spool/h2p/ex01_ola_mundo.pdf` e devolve o caminho; em caso de erro devolve `""` e a mensagem em `cErro`.
3. Compare o resultado com os PDFs de [`examples/output`](../examples/output).

## 1.5 O endpoint REST

`src/Entrada/jc.api.html2pdf.tlpp` publica `POST /jc/h2p/pdf` com as anotações do TLPP (`@Post`). Ele precisa de:

- o serviço REST do AppServer habilitado e configurado, como para qualquer API TLPP (veja a documentação da TOTVS sobre REST em TLPP);
- **autenticação**: o endpoint **não tem autenticação própria**, ele herda a do seu REST (Basic, JWT etc.). Como ele converte qualquer HTML que receber, **nunca o exponha sem autenticação**. Veja [02-uso.md](02-uso.md#26-rest) e a nota de segurança em [02-uso.md](02-uso.md#213-segurança).

Se você não precisa de REST, simplesmente não compile o item 8.

## 1.6 Desinstalar

Retire os fontes do RPO e apague (se existirem) as pastas `jcfontes/` e `jcimgcache/` do `RootPath`. Nenhum dado de dicionário ou de banco foi tocado.
