# Exemplos

Sete casos de uso com **dados fictícios**, prontos para compilar e rodar. Detalhes e imagens em [`../docs/03-casos-de-uso.md`](../docs/03-casos-de-uso.md).

| Arquivo | Função | Resultado (em `/spool/h2p/`) |
|---|---|---|
| `ex00_utilitarios.prw` | `U_H2PEsc`, `U_H2PSalva` (usadas por todos) | — |
| `ex01_ola_mundo.prw` | `U_H2PEx01(@cErro)` | `ex01_ola_mundo.pdf` |
| `ex02_fatura.prw` | `U_H2PEx02(@cErro)` | `ex02_fatura.pdf` |
| `ex03_etiquetas.prw` | `U_H2PEx03(@cErro)` | `ex03_etiquetas.pdf` |
| `ex04_relatorio_vendas.prw` | `U_H2PEx04(@cErro)` | `ex04_relatorio_vendas.pdf` |
| `ex05_certificado.prw` | `U_H2PEx05(@cErro)` | `ex05_certificado.pdf` (senha: `demo123`) |
| `ex06_juntar_pdfs.prw` | `U_H2PEx06(@cErro)` | `ex06_dossie.pdf` |
| `ex07_lote_de_paginas.prw` | `U_H2PEx07(@cErro)` | `ex07_carne.pdf` |
| `ex08_rota_de_medicao.tlpp` | rota `GET /jc/h2p/exemplo?n=1..7` | mede o tempo dos exemplos 1 a 7 (grava PDFs e HTMLs temporários em `/spool/h2p/`); **somente ambiente de teste** (veja [docs/06](../docs/06-fidelidade-e-desempenho.md#64-desempenho)) |

Cada função devolve o caminho do PDF (ou `""` em caso de erro, com a mensagem em `cErro`). Os PDFs de referência, gerados por estes mesmos fontes, estão em [`output/`](output).
`html/pagina-exemplo.html` é uma página estática para testar o REST ou a ferramenta `tools/comparar_com_chrome.py` sem escrever ADVPL.
