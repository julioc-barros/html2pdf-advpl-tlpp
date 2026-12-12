/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 03 - ETIQUETAS COM QR CODE E CÓDIGO DE BARRAS
	Uma folha A4 com 12 etiquetas de produto (grade de 3 colunas), cada uma com:
	  - QR Code: o motor entende a chamada new QRCode(document.getElementById("id"), {text: "...", width: W, height: H})
	    do script da página, a mesma que o navegador executaria, e desenha o QR de verdade no PDF (sem JavaScript rodando);
	  - código de barras ITF (Interleaved 2 of 5): chamada JsBarcode("#id", "digitos", {format: "ITF"}), com número PAR de dígitos.
	Os produtos e códigos são fictícios.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx03
Gera a folha de etiquetas em /spool/h2p/ex03_etiquetas.pdf.
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEx03(cErro)

	Local aNomes := {"Caderno 200 fls", "Caneta azul", "Lápis HB", "Borracha", "Apontador", "Régua 30 cm", ;
	                 "Marca-texto", "Cola bastão", "Tesoura", "Papel A4", "Pasta suspensa", "Grampeador"}
	Local cHtml  := ""
	Local cJs    := ""
	Local cCod   := ""
	Local cId    := ""
	Local cPdf   := ""
	Local nI     := 0

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += '@page { size: A4; margin: 10mm }'
	cHtml += 'body { margin: 0; font-family: Arial, sans-serif }'
	cHtml += '.grade { display: grid; grid-template-columns: repeat(3, 1fr); gap: 4mm }'
	cHtml += '.et { border: 1.5px dashed #546e7a; border-radius: 4px; padding: 3mm; height: 62mm; box-sizing: border-box; overflow: hidden }'
	cHtml += '.et h2 { margin: 0 0 2mm; font-size: 13px; color: #0d47a1 }'
	cHtml += '.et .ref { font-size: 9px; color: #607d8b }'
	cHtml += '.linha { display: flex; gap: 3mm; align-items: center; margin-top: 2mm }'
	cHtml += '.preco { font-size: 18px; font-weight: bold }'
	cHtml += '.qr { width: 70px; height: 70px }'
	cHtml += '</style></head><body><div class="grade">'

	For nI := 1 To 12
		cId  := StrZero(nI, 2)
		cCod := "7890000" + StrZero(nI * 137, 7)   // 14 dígitos: o ITF exige quantidade par
		cHtml += '<div class="et"><h2>' + U_H2PEsc(aNomes[nI]) + '</h2><div class="ref">Ref. ' + StrZero(nI, 4) + ' &middot; Lote 12/2026</div>'
		cHtml += '<div class="linha"><div id="qr' + cId + '" class="qr"></div>'
		cHtml += '<div class="preco">R$ ' + Transform(4.9 + nI * 3.35, "@E 999.99") + '</div></div>'
		cHtml += '<svg id="bc' + cId + '" width="190" height="46" style="margin-top:2mm"></svg></div>'
		cJs += 'new QRCode(document.getElementById("qr' + cId + '"), {text: "https://exemplo.invalid/produto/' + StrZero(nI, 4) + '", width: 70, height: 70});'
		cJs += 'JsBarcode("#bc' + cId + '", "' + cCod + '", {format: "ITF", height: 40});'
	Next nI

	cHtml += '</div><script>' + cJs + '</script></body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex03_etiquetas.pdf", cPdf, @cErro)
