# Segurança

## O que o motor faz e não faz

- **Não executa JavaScript**, não abre `iframe` e não carrega CSS externo (`<link>`, `@import`).
- **Lê imagens e fontes** indicadas no HTML: `http(s)://` (baixadas pelo servidor, com tempo limite de 6 s por imagem e 20 s por documento), `data:` e **arquivos locais dentro do `RootPath`** do AppServer.
- Não limita o tamanho do HTML nem o tempo de conversão.

## Riscos ao expor o endpoint REST (`POST /jc/h2p/pdf`)

| Risco | Mitigação |
|---|---|
| Qualquer cliente pode pedir conversões (consumo de CPU/memória) | Exija autenticação, use um usuário de serviço, limite tamanho do corpo e taxa de chamadas num proxy |
| **SSRF**: `<img src="http://rede-interna/...">` faz o servidor requisitar a URL | `img=0` ou `oC:lImgUrl := .F.`; restrinja a saída de rede do servidor |
| Leitura de arquivos do `RootPath` por `<img src="caminho">` e `@font-face` | Só aceite HTML de origem confiável; mantenha o `RootPath` sem arquivos sensíveis legíveis como imagem. **Testado só no AppServer Windows (7.00.260324P):** caminho relativo ao `RootPath` é lido; caminho absoluto fora dele (`C:\...`, `file:///`) e `..` **não** foram lidos nos testes. O código do motor **não filtra** `..` nem letra de unidade: quem isola é o AppServer, e isso **não foi verificado no Linux** |
| Rota de teste `GET /jc/h2p/exemplo` (`examples/ex08_rota_de_medicao.tlpp`) | **Não compile em produção**: grava arquivos em `/spool/h2p/` e só tem a autenticação do próprio REST |
| Nomes de página em `U_JcH2pPags` | A função rejeita `/`, `\`, `..` e `:` nos nomes, mas use nomes que você controla (não nomes vindos de usuário) |
| HTML montado com dados de terceiros (injeção de HTML) | Escape tudo que vier de fora (veja `U_H2PEsc` em `examples/ex00_utilitarios.prw`) |
| Crescimento do cache `jcimgcache/` | O motor não limpa o cache: agende a limpeza |

## Senha de PDF

A proteção é RC4 de 128 bits (o padrão do PDF 1.4). É um cadeado contra olhares casuais, não sigilo forte: senha curta ou derivada de dado público se descobre por tentativa.

## Reportar uma vulnerabilidade

Use o recurso **"Report a vulnerability"** (aba Security do repositório no GitHub), se estiver ativo, ou escreva para **juliocbarros339@gmail.com** com o assunto "Html2PDF - segurança", descrevendo o problema e como reproduzir. Por favor, não abra uma *issue* pública com detalhes de exploração antes de combinarmos uma correção.
