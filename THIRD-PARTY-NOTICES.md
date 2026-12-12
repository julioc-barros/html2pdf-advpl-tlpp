# Avisos de terceiros / Third-party notices

## DejaVu Sans (fonte embutida)

O arquivo `src/Pdf/jc.fontedeja.tlpp` contém, codificados em base64, **subconjuntos** (apenas os caracteres do Windows-1252, sem *hinting* e sem tabelas de layout; os avisos de copyright e licença da própria fonte foram mantidos) das quatro faces da família **DejaVu Sans**: Regular, Bold, Oblique e Bold Oblique. Eles são usados como fonte genérica (`system-ui`, `DejaVu Sans`) para imitar o Chrome do Linux.

*The file `src/Pdf/jc.fontedeja.tlpp` embeds, base64-encoded, **subsets** (Windows-1252 characters only, unhinted, without layout tables) of the four DejaVu Sans faces.*

- Origem / source: <https://github.com/dejavu-fonts/dejavu-fonts> (fontes DejaVu, derivadas de Bitstream Vera; glifos importados das fontes Arev, de Tavmjong Bah).
- Licença / license: **Bitstream Vera Fonts Copyright + Arev Fonts Copyright + alterações do DejaVu em domínio público** — texto integral em [`licenses/DejaVu-Fonts-LICENSE.txt`](licenses/DejaVu-Fonts-LICENSE.txt). Essa licença permite uso, cópia, modificação e distribuição, inclusive comercial, desde que o aviso acompanhe as cópias; as fontes podem ser vendidas como parte de um pacote maior, mas não isoladamente.
- O recorte (subconjunto) foi gerado com a ferramenta `tools/gera_fontedeja.py` a partir dos arquivos originais; os nomes internos das fontes (DejaVu Sans) foram mantidos. Nenhum glifo foi desenhado ou alterado.

A restrição de venda da licença deste projeto (Commons Clause) **não** se aplica à fonte DejaVu: ela segue exclusivamente a licença acima.

## Métricas de fontes

As larguras de caractere (em 1/1000 de em) usadas para medir texto em Helvetica, Times e Courier, e os pares de *kerning* de Arial e Times, em `src/Pdf/jc.fontes.tlpp`, são **dados métricos** das fontes ArialMT, TimesNewRomanPSMT e CourierNewPSMT; os pares de *kerning* foram lidos da tabela `kern` das fontes Liberation (licença SIL OFL, <https://github.com/liberationfonts/liberation-fonts>), compatíveis em métrica com Arial e Times New Roman. Nenhum arquivo de fonte desses é distribuído aqui, apenas números de largura.

## O resto

O restante do código (parser HTML, CSS, layout, gerador de PDF, TrueType, QR Code, RC4, junção de PDF) foi escrito para este projeto em ADVPL/TLPP a partir das especificações públicas (HTML/CSS, PDF 1.4, TrueType, QR Code ISO/IEC 18004, RC4), sem usar bibliotecas de terceiros. Os padrões `new QRCode(...)` e `JsBarcode(...)` reconhecidos no HTML são apenas **nomes de chamadas** de bibliotecas JavaScript populares, que o motor lê como texto; nenhum código dessas bibliotecas faz parte deste repositório.
