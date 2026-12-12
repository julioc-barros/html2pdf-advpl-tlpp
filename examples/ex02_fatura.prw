/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 02 - FATURA COM TABELA QUE SE REPETE EM VÁRIAS PÁGINAS
	Mostra o uso mais comum em Protheus: um documento montado a partir de registros (aqui, uma lista inventada).
	  - cabeçalho da tabela repetido a cada página (thead);
	  - linhas que não se partem no meio da página (break-inside: avoid);
	  - zebra, totais, cantos arredondados e cores, tudo em CSS comum;
	  - valores formatados no padrão brasileiro com Transform().
	Todos os dados são fictícios.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx02
Gera uma fatura de 70 itens (2 páginas) e grava em /spool/h2p/ex02_fatura.pdf.
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEx02(cErro)

	Local aProd  := {"Caderno universitário 200 fls", "Caneta esferográfica azul", "Lápis preto HB", "Borracha branca macia", ;
	                 "Apontador com depósito", "Régua 30 cm", "Marca-texto amarelo", "Cola bastão 20 g", "Tesoura escolar", ;
	                 "Papel sulfite A4 (resma)", "Pasta suspensa", "Grampeador de mesa"}
	Local cHtml  := ""
	Local cLin   := ""
	Local cPdf   := ""
	Local nI     := 0
	Local nQtd   := 0
	Local nUnit  := 0
	Local nSub   := 0
	Local nTotal := 0
	Local nDesc  := 0

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += '@page { size: A4; margin: 15mm 14mm }'
	cHtml += 'body { font-family: Arial, sans-serif; font-size: 11px; color: #263238 }'
	cHtml += '.topo { display: flex; justify-content: space-between; align-items: flex-start; border-bottom: 3px solid #00796b; padding-bottom: 10px }'
	cHtml += '.marca { font-size: 22px; font-weight: bold; color: #00796b }'
	cHtml += '.marca small { display: block; font-size: 10px; font-weight: normal; color: #607d8b }'
	cHtml += '.doc { text-align: right } .doc b { font-size: 16px }'
	cHtml += '.cli { margin: 12px 0; padding: 10px 12px; background: #e0f2f1; border-radius: 6px; line-height: 1.5 }'
	cHtml += 'table { width: 100%; border-collapse: collapse }'
	cHtml += 'thead { display: table-header-group }'
	cHtml += 'th { background: #00796b; color: #fff; text-align: left; padding: 6px 8px }'
	cHtml += 'td { padding: 5px 8px; border-bottom: 1px solid #cfd8dc }'
	cHtml += 'tr { break-inside: avoid }'
	cHtml += 'tbody tr:nth-child(even) td { background: #f5f9f9 }'
	cHtml += '.d { text-align: right; white-space: nowrap }'
	cHtml += '.tot { margin-top: 14px; margin-left: auto; width: 260px; border: 2px solid #00796b; border-radius: 8px; padding: 10px 14px }'
	cHtml += '.tot div { display: flex; justify-content: space-between; padding: 2px 0 }'
	cHtml += '.tot .g { font-size: 15px; font-weight: bold; color: #00796b; border-top: 1px solid #00796b; margin-top: 4px; padding-top: 6px }'
	cHtml += '.rod { margin-top: 18px; color: #78909c; font-size: 9px; text-align: center }'
	cHtml += '</style></head><body>'
	cHtml += '<div class="topo"><div class="marca">Empresa Exemplo Ltda<small>Rua das Acácias, 100 - Cidade Exemplo - UF</small></div>'
	cHtml += '<div class="doc"><b>FATURA Nº 2026-000123</b><br>Emissão: ' + DToC(Date()) + '<br>Vencimento: 30 dias</div></div>'
	cHtml += '<div class="cli"><b>Cliente:</b> ' + U_H2PEsc("Escola Modelo & Cia <Filial Centro>") + '<br>'
	cHtml += '<b>Documento:</b> 00.000.000/0001-00 &nbsp; <b>Contato:</b> compras@exemplo.invalid</div>'
	cHtml += '<table><thead><tr><th>Item</th><th>Descrição</th><th class="d">Qtde</th><th class="d">Unitário</th><th class="d">Subtotal</th></tr></thead><tbody>'

	For nI := 1 To 70
		nQtd  := 1 + Mod(nI * 7, 24)
		nUnit := 2.5 + Mod(nI * 13, 90) + (Mod(nI, 4) * 0.25)
		nSub  := nQtd * nUnit
		nTotal += nSub
		cLin := '<tr><td>' + StrZero(nI, 3) + '</td><td>' + U_H2PEsc(aProd[Mod(nI - 1, Len(aProd)) + 1]) + '</td>'
		cLin += '<td class="d">' + cValToChar(nQtd) + '</td>'
		cLin += '<td class="d">R$ ' + Transform(nUnit, "@E 999,999.99") + '</td>'
		cLin += '<td class="d">R$ ' + Transform(nSub, "@E 999,999.99") + '</td></tr>'
		cHtml += cLin
	Next nI

	nDesc := Round(nTotal * 0.05, 2)
	cHtml += '</tbody></table>'
	cHtml += '<div class="tot"><div><span>Produtos</span><span>R$ ' + Transform(nTotal, "@E 9,999,999.99") + '</span></div>'
	cHtml += '<div><span>Desconto (5%)</span><span>- R$ ' + Transform(nDesc, "@E 9,999,999.99") + '</span></div>'
	cHtml += '<div class="g"><span>TOTAL</span><span>R$ ' + Transform(nTotal - nDesc, "@E 9,999,999.99") + '</span></div></div>'
	cHtml += '<div class="rod">Documento gerado por ADVPL/TLPP com o Html2PDF. Dados fictícios, apenas para demonstração.</div>'
	cHtml += '</body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex02_fatura.pdf", cPdf, @cErro)
