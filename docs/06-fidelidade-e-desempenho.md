# 6. Fidelidade ao Chrome e desempenho

## 6.1 Como a fidelidade foi medida

A meta do projeto é que o PDF do Html2PDF fique **o mais próximo possível do PDF que o Chrome gera do mesmo HTML**. Para não depender de "parece igual", foi montado um ciclo de medição:

1. Uma **bateria de 66 documentos HTML** (como documentos fiscais, boletos e cartas, mais páginas de teste de CSS) é convertida pelo Chrome (o mesmo do servidor) e pelo Html2PDF.
2. Cada página vira uma imagem em tons de cinza (60 dpi), levemente borrada, e mede-se a diferença média absoluta: **semelhança = 1 − 4 × diferença média** (1,00 = idêntico; página que existe só de um lado vale 0). A mesma medida está em [`tools/comparar_com_chrome.py`](../tools/comparar_com_chrome.py), para você rodar nos seus HTMLs.
3. A cada mudança no motor a bateria roda de novo, **antes e depois**, e só entra o que melhora sem piorar nada.

> A bateria usa documentos reais de um ERP e por isso **não é publicada**: os números abaixo são **medições internas do autor, não reproduzíveis por terceiros** com este repositório. Para medir com os *seus* documentos use `tools/comparar_com_chrome.py`; `examples/html/pagina-exemplo.html` é um ponto de partida.

## 6.2 Resultado (bateria de 66 documentos)

| Medida | Valor |
|---|---|
| Documentos medidos | 66 de 66 |
| Semelhança média por página | **0,873** |
| Mesmo número de páginas que o Chrome | **57 de 66** |
| Última rodada: melhoraram / pioraram / iguais | 3 / **0** / 62 (soma 65: um dos 66 documentos não entrou nessa comparação) |

Os documentos que mais divergem são os que dependem de **JavaScript** (o motor não o executa; três documentos da bateria montam o conteúdo por script) e alguns poucos com diferenças ainda não explicadas. Um teste de limite superior mostrou que, **mesmo com um interpretador de JavaScript perfeito**, esses três documentos só chegariam a 0,30–0,91 de semelhança, então a decisão foi não embutir um interpretador por enquanto.

Semelhança 1,00 não é o objetivo realista: o Chrome e o Html2PDF desenham a mesma letra com *antialias* e *kerning* ligeiramente diferentes. A medida serve para **detectar regressão e comparar abordagens**, e para saber se a quebra de página caiu no mesmo lugar.

## 6.3 O que foi calibrado

| Tema | Como o motor se comporta |
|---|---|
| Fontes genéricas do Linux | Medido no Chrome do servidor: `sans-serif`/Arial → Liberation Sans; `monospace`/Courier New → Liberation Mono; `serif` → Liberation Serif; `system-ui` → DejaVu Sans; nomes sem fonte instalada (Segoe UI, Roboto, Calibri...) são **pulados** e, se nada servir, vale Times |
| Altura | `body { height: 100% }` vale a área útil da folha; porcentagens de altura dos filhos usam essa base |
| Página | Sem `@page`, A4 retrato com margem de 1 cm; `@media` avaliado como impressão |
| Arredondamentos | Bordas e margens de página em pixel inteiro; avanço de letra em pixel inteiro em fontes `@font-face` |
| Quebras | Linha de tabela alta pode ser partida entre páginas; `thead`/`tfoot` repetem; a margem no topo da página seguinte a uma quebra natural é descartada |
| Ajuste à página | Conteúdo mais largo que a área útil é reduzido (até 1,5×), como na impressão do Chrome |

## 6.4 Desempenho

### Onde foi testado

| | **Windows** | **Linux** |
|---|---|---|
| AppServer | Protheus **7.00.260324P** (release 2610), 64 bits | Protheus **7.00.240223P** |
| Sistema | Windows 11 Pro (build 28000) | Linux (servidor de homologação compartilhado) |
| Máquina | Notebook de desenvolvimento: Intel Core i5-13420H (8 núcleos, 12 threads), 24 GB de RAM, SSD | Servidor compartilhado; **processador, memória e distribuição não foram medidos** (sem acesso ao sistema operacional) |
| Carga na máquina | A máquina estava em uso normal (navegador, ferramentas de desenvolvimento, outros serviços): os tempos **variam** | Servidor com outras aplicações no ar |
| Acesso REST | `http://127.0.0.1:<porta>/rest`, mesmo computador | Rede interna, HTTPS |
| Banco de dados | Não usado: o motor não toca em nenhuma tabela | Idem |
| Resultado | Os 18 fontes de `src/` e os 9 de `examples/` (`ex00` a `ex08`) compilam **sem aviso**; os 7 exemplos rodam | Idem |

Os PDFs gerados nos dois sistemas têm **o mesmo texto e o mesmo desenho**: diferença de pixel 0,000 nas páginas dos exemplos 2 a 7; o exemplo 1 só difere na hora impressa dentro do documento, e o ex07 imprime datas calculadas a partir do dia da execução (compare PDFs gerados no mesmo dia). Os arquivos **não são byte a byte iguais**.

### Tempos medidos

Cada exemplo roda **1 vez a frio** (a primeira chamada) e **10 vezes a quente**. O tempo é o **da conversão dentro do AppServer** (montar o HTML, converter e gravar o PDF), medido com `Seconds()`; não inclui a chamada HTTP. Entre parênteses, o menor e o maior das execuções a quente. Todas as linhas vêm da mesma rodada final, em cada ambiente, já com a versão final do código.

| Exemplo | Páginas | Windows (mediana, mín–máx) | Linux (mediana, mín–máx) |
|---|---|---|---|
| ex01 Olá, mundo | 1 | 41 ms (17–70) | 68 ms (67–287) |
| ex02 Fatura, 70 itens | 2 | 467 ms (431–526) | 656 ms (650–719) |
| ex03 Etiquetas, 12 com QR Code e código de barras | 1 | 982 ms (822–1324) | 1511 ms (1482–1908) |
| ex04 Relatório com gráficos | 1 | 281 ms (225–359) | 330 ms (327–354) |
| ex05 Certificado com senha (RC4 128 bits) | 1 | 102 ms (67–153) | 163 ms (162–183) |
| ex06 Dossiê juntando 3 PDFs | 5 | 526 ms (392–838) | 540 ms (532–684) |
| ex07 Carnê, lote de 6 páginas | 6 | 592 ms (546–774) | 680 ms (660–811) |

Leitura honesta dos números:
- **Não são comparações de igualdade entre sistemas.** O Windows é um notebook moderno e o Linux é um servidor compartilhado de outra geração; use a tabela para ter a **ordem de grandeza** (de dezenas de milissegundos para uma página simples a cerca de 1 a 1,5 s para 12 etiquetas com QR Code e códigos de barras), não para dizer que um sistema é mais rápido que o outro.
- **Há variação entre rodadas.** No Windows, repetindo a medição em outro momento, as medianas mudaram até cerca de 65 % (por exemplo, a mediana da fatura foi 419 ms numa rodada e 696 ms noutra; na rodada final, 467 ms). Rode `tools/medir_exemplos.py` na sua máquina.
- **Um estouro de tempo numa rodada anterior.** Numa rodada anterior no Windows, uma chamada do ex04 não respondeu em 180 s. Depois disso o ex04 rodou 25 execuções seguidas e mais 11 na rodada final, **sem reproduzir**, e não identifiquei a causa. A suspeita é a camada HTTP/REST e não a conversão, porque nessas 25 execuções, mesmo com `127.0.0.1`, uma chamada levou 3,7 s no total para 308 ms de conversão. Se você observar algo parecido, abra uma *issue* com o log do AppServer.
- Num documento denso de **22 páginas**, o Linux levou cerca de 3,6 s (medição anterior, uma execução).
- **Cuidado com `localhost` no Windows.** Chamar o REST por `http://localhost:...` custou **cerca de 2 s extras por chamada** (provavelmente porque o nome resolve primeiro para IPv6 e espera estourar antes de cair em IPv4; não investiguei mais a fundo). Com `127.0.0.1` esse atraso some. Isso não é do motor. Se o seu REST é local, use `127.0.0.1`. Pelo REST, além da conversão, as medições mostraram cerca de 120 a 200 ms por chamada (autenticação e rede) no Windows com `127.0.0.1` e no Linux.
- Dentro do Protheus (job, rotina, fonte) chame `U_JcH2pMem`/`U_JcH2pArq` direto: não há custo de HTTP.

### Como reproduzir

1. Compile `src/` e `examples/`. O `ex08_rota_de_medicao.tlpp` expõe `GET /jc/h2p/exemplo?n=1..7`, **só deve existir em ambiente de teste** (grava arquivos em `/spool/h2p/` e usa só a autenticação do próprio REST) e precisa de `tlpp-rest.th`.
2. Rode:

```powershell
$env:H2P_URL  = "http://127.0.0.1:8080/rest"     # base do seu REST
$env:H2P_USER = "usuario"; $env:H2P_PASS = "senha"
$env:H2P_REPS = "10"                              # execuções a quente
# $env:H2P_AUTH = "Basic ..."                    # alternativa a USER/PASS: cabeçalho Authorization pronto
# $env:H2P_TLS  = "0"                             # aceita certificado HTTPS autoassinado (só em teste)
python tools/medir_exemplos.py
```

Outros pontos de custo:

| Item | O que acontece |
|---|---|
| Senha em PDF grande | Fluxos grandes sem filtro são compactados antes de cifrar, para não pagar uma volta do RC4 por byte |
| Fonte genérica DejaVu | O PDF embute só as faces usadas, ~26 KB cada (a fonte inteira acrescentaria cerca de 750 KB por face) |

O tempo se divide, em geral, em **cascata CSS → layout → PDF**; a classe `Conversor` expõe `nMsCss`, `nMsLay` e `nMsPdf` para você ver onde o tempo foi.

## 6.5 Rodando você mesmo

```powershell
pip install pymupdf pillow numpy
$env:H2P_URL  = "https://seu-servidor:8080/rest"
$env:H2P_USER = "usuario"; $env:H2P_PASS = "senha"
python tools/comparar_com_chrome.py examples/html/pagina-exemplo.html
```

Gera `comparacao/pagina-exemplo_chrome.pdf`, `..._h2p.pdf` e `..._lado.png` (lado a lado) e imprime a semelhança. (O Chrome não executa a chamada `new QRCode(...)` do exemplo sem a biblioteca JavaScript na página, então o QR só aparece no Html2PDF: é uma diferença esperada.)
