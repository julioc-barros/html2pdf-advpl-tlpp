# Histórico de versões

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
