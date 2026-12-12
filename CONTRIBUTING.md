# Contribuindo

Contribuições são bem-vindas e são aceitas sob a mesma licença do projeto (MIT + Commons Clause, veja [LICENSE](LICENSE)). Ao enviar um *pull request* você declara que (1) tem o direito de fazê-lo e (2) **concede ao autor do projeto o direito de manter e de relicenciar a sua contribuição junto com o restante do código** (por exemplo, para mudar a licença do projeto no futuro). Os nomes dos autores originais e o `@author` dos arquivos existentes devem ser mantidos.

## Antes de enviar

- **Abra uma *issue*** descrevendo o problema ou a ideia, de preferência com um HTML mínimo que reproduza a diferença (e o PDF do Chrome para comparar: veja `tools/comparar_com_chrome.py`).
- **Não envie dados reais** (documentos de clientes, CNPJ/CPF, tokens). Use dados fictícios.

## Regras do código

- Fontes em `src/`: ASCII puro, fim de linha **CRLF**, prefixo `jc.` nos arquivos, namespace `jc.h2p`, `@author` e bloco `Protheus.doc` em cada função/método.
- Exemplos em `examples/`: Windows-1252 com CRLF (acentos permitidos), funções `U_H2PExNN`, dados fictícios.
- Sem `IIf()`/`If()` em linha, sem `ConOut`, sem avisos de compilação (`W0003`).
- Não use `cFilial` nem `aS` como nome de variável (reservadas); não compare strings com `=` ou `<>` quando quiser igualdade exata (use `==` e `.Not. (a == b)`).
- Mudança de comportamento: descreva a medição (antes/depois) no *pull request*; para layout, compare com o Chrome.
- Atualize a documentação em `docs/` se a mudança alterar o que é suportado.

## Dúvidas

juliocbarros339@gmail.com
