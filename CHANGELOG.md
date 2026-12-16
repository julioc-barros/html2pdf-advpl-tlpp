# Histórico de versões

## Não lançado

- **Licença: de MIT + Commons Clause para MIT puro** (código aberto, aprovado pela OSI; passa a ser permitido vender). Cabeçalhos dos fontes, READMEs, `LICENSE` e `LICENCA.md` atualizados.

## 0.3.0 (14/12/2026)

Cinco exemplos novos de "tirar o fôlego" e melhorias do motor trazidas do uso em produção.

- Exemplos novos: `ex09` boleto com Pix (QR Code, ITF de 44 dígitos, DV módulo 10/11 em ADVPL), `ex10` painel executivo (mapa de calor com cores calculadas, KPIs, ranking, metas), `ex11` crachás em lote, `ex12` proposta comercial de 5 páginas e `ex13` etiquetas de expedição 100 x 150 mm. A rota `ex08` agora roda os exemplos 1 a 13 e, com `pdf=1`, devolve o PDF em base64.
- `U_JcH2pArq` ganhou os parâmetros opcionais `cPapel` (papel quando o HTML não tem `@page size`, ex.: `"letter"`) e `lWin` (métricas de Courier New/Consolas do Chrome do Windows; padrão `.F.`).
- Palavras coladas por marcas inline (`<b>ab</b>cd`) agora quebram de linha como no Chrome.
- Imagem por caminho relativo dentro do `RootPath` (ex.: `<img src="logo.png">` com o HTML em outra pasta).
- Corte à direita (`CortaDir`) quando o papel é menor que o conteúdo.
- Correção: linhas com CR duplicado em `jc.layout.tlpp`.

## 0.2.0 (12/12/2026)

Impressão direta na impressora, sem gerar PDF.

- `jc.h2p.U_JcH2pImp`: desenha o mesmo HTML direto no spool da `FWMsPrinter` (diálogo padrão de impressão do Protheus, ou uma impressora já configurada passada em `oSetup`). Útil quando o usuário só quer imprimir, não baixar o PDF.
- `SpoolOut`: a saída da impressora no lugar do gerador de PDF (retângulos, linhas, degradês em faixas, imagens originais).
- `jc.raster`: leitor de fonte TrueType e rasterizador 100% em ADVPL/TLPP. Como a `FWMsPrinter` só usa fontes instaladas na estação, o texto das fontes do `@font-face` (ex.: Roboto) é desenhado como imagem de 216 dpi, nas mesmas posições do PDF, e sai igual ao Chrome.
- `U_JcH2pImp` devolve a impressora recebida em `oSetup` à resolução e margem que ela tinha antes (parâmetro opcional `aRest`), para não deslocar o que for impresso depois nela.

## 0.1.0 (12/12/2026)

Primeira versão pública.

- Conversor HTML/CSS para PDF 100% em ADVPL/TLPP (DOM, cascata CSS, layout com flex/grid/tabelas, paginação, gerador de PDF próprio).
- Entradas: `U_JcH2pMem`, `U_JcH2pArq`, `U_JcH2pPags`, `U_JcPdfJoin`, `U_JcPdfSenha` e REST `POST /jc/h2p/pdf`.
- QR Code e código de barras ITF, fonte DejaVu Sans embutida, PDF protegido por senha (RC4 128 bits), junção de PDFs.
- Testado em AppServer Linux (7.00.240223P) e Windows (7.00.260324P); sete exemplos e documentação em português (resumo em inglês).
