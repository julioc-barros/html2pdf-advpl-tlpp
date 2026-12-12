/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 07 - DOCUMENTO DE VÁRIAS PÁGINAS MONTADAS UMA A UMA (CARNÊ)
	Quando cada página é um HTML diferente (um carnê com uma parcela por página, uma ficha por funcionário, um laudo por
	item), monte o array {nome, html} e deixe jc.h2p.U_JcH2pPags converter cada página e juntar tudo num PDF só.
	O lugar de "um navegador por página + uma ferramenta de junção" é este laço.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx07
Gera um carnê fictício de 6 parcelas e grava /spool/h2p/ex07_carne.pdf.
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEx07(cErro)

	Local aPag  := {}
	Local cHtml := ""
	Local nI    := 0

	MakeDir("/spool")
	MakeDir("/spool/h2p")

	For nI := 1 To 6
		cHtml := '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
		cHtml += '@page { size: A4; margin: 15mm } body { font-family: Arial, sans-serif; color: #263238 }'
		cHtml += '.via { border: 2px solid #37474f; border-radius: 8px; padding: 12px 16px; margin-bottom: 14px }'
		cHtml += '.via h2 { margin: 0 0 6px; color: #00695c } .l { display: flex; justify-content: space-between; padding: 3px 0; border-bottom: 1px dotted #b0bec5 }'
		cHtml += '.v { font-size: 20px; font-weight: bold; text-align: right; margin-top: 8px }'
		cHtml += '.corte { border-top: 2px dashed #90a4ae; margin: 10px 0; text-align: center; font-size: 9px; color: #90a4ae }'
		cHtml += '</style></head><body>'
		cHtml += '<div class="via"><h2>Carnê Exemplo - Via do cliente</h2>'
		cHtml += '<div class="l"><span>Parcela</span><b>' + cValToChar(nI) + '/6</b></div>'
		cHtml += '<div class="l"><span>Vencimento</span><b>' + DToC(Date() + 30 * nI) + '</b></div>'
		cHtml += '<div class="l"><span>Pagador</span><b>Cliente Exemplo da Silva</b></div>'
		cHtml += '<div class="v">R$ ' + Transform(250 + nI * 12.5, "@E 99,999.99") + '</div></div>'
		cHtml += '<div class="corte">corte aqui</div>'
		cHtml += '<div class="via"><h2>Carnê Exemplo - Via da loja</h2>'
		cHtml += '<div class="l"><span>Parcela</span><b>' + cValToChar(nI) + '/6</b></div>'
		cHtml += '<div class="l"><span>Vencimento</span><b>' + DToC(Date() + 30 * nI) + '</b></div>'
		cHtml += '<div class="v">R$ ' + Transform(250 + nI * 12.5, "@E 99,999.99") + '</div></div>'
		cHtml += '</body></html>'
		AAdd(aPag, {"ex07_p" + StrZero(nI, 2) + ".html", cHtml})
	Next nI

	cErro := jc.h2p.U_JcH2pPags(aPag, "/spool/h2p/", "ex07_carne.pdf")
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return "/spool/h2p/ex07_carne.pdf"
