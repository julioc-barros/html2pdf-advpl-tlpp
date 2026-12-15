/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 13 - ETIQUETAS DE EXPEDICAO 100 x 150 mm (UMA POR PAGINA, PRONTAS PARA IMPRESSORA TERMICA)
	O tamanho do papel vem do CSS (@page { size: 100mm 150mm }), entao a etiqueta sai no formato exato da bobina:
	  - uma pagina por volume (break-after: page), com "VOLUME 1/3", destinatario, CEP e UF em destaque;
	  - codigo de barras ITF e QR Code de rastreio, desenhados de verdade;
	  - blocos com bordas grossas, fundo preto com texto branco, flexbox.
	Para volumes de varias notas, monte o HTML de todas e converta de uma vez: o PDF sai com uma etiqueta por pagina.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx13
Gera as etiquetas em /spool/h2p/ex13_etiquetas_expedicao.pdf.
@param cErro, character, por referencia: "" se deu certo; senao a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
User Function H2PEx13(cErro)

	Local cHtml := ""
	Local cJs   := ""
	Local cPdf  := ""
	Local cCod  := ""
	Local nI    := 0
	Local nVol  := 3

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += ' @page { size: 100mm 150mm; margin: 4mm } body { margin:0; font-family: Arial, sans-serif; color:#000 } .et { height: 141mm; box-sizing:border-box; border:2.5px solid #000; border-radius:5px; display:flex; flex-direction:column; break-after: page } .et:last-child { break-after: auto } .t { display:flex; align-items:stretch; border-bottom:2.5px solid #000 } .t .l { flex:1; padding:3mm 4mm } .t .r { width:25mm; background:#000; color:#fff; text-align:center; padding:3mm 0 } .t .r b { font-size:26px; display:block; line-height:1 } .t .r span { font-size:9px } .l small, .box small { display:block; font-size:8px; color:#555; text-transform:uppercase; letter-spacing:.5px } .l b { font-size:15px } .dest { padding:3mm 4mm; border-bottom:2.5px solid #000; flex:1 } .dest .n { font-size:21px; font-weight:bold; margin:1mm 0 } .dest p { margin:0; font-size:14px; line-height:1.35 } .cep { display:flex; align-items:center; gap:4mm; margin-top:3mm } .cep .c { font-size:30px; font-weight:bold; letter-spacing:1px } .uf { background:#000; color:#fff; font-size:28px; font-weight:bold; padding:0 8px; border-radius:5px } .meio { display:flex; border-bottom:2.5px solid #000 } .meio .box { flex:1; padding:2mm 4mm; border-right:2.5px solid #000 } .meio .box:last-child { border-right:0 } .meio b { font-size:17px } .fim { display:flex; align-items:center; justify-content:space-between; padding:3mm 4mm; gap:4mm } .rem { font-size:9px; line-height:1.3 } .rem b { font-size:10px } </style>'
	cHtml += '</head><body>'

	For nI := 1 To nVol
		cCod := "3510" + StrZero(481200 + ((nI - 1) * 7), 8)
		cHtml += '<div class="et"><div class="t"><div class="l"><small>Serviço</small><b>SEDEX</b><br><small style="margin-top:2mm">Pedido</small><b>2026/0481</b></div>'
		cHtml += '<div class="r"><span>VOLUME</span><b>' + cValToChar(nI) + '/' + cValToChar(nVol) + '</b><span>PESO 2,4 kg</span></div></div>'
		cHtml += '<div class="dest"><small>Destinatário</small><div class="n">Maria Souza Exemplo</div><p>Av. Exemplo, 500 apto 12<br>Boa Viagem &middot; Recife/PE</p>'
		cHtml += '<div class="cep"><div class="c">51000-000</div><div class="uf">PE</div></div></div>'
		cHtml += '<div class="meio"><div class="box"><small>Nota fiscal</small><b>000012' + cValToChar(344 + nI) + '</b></div>'
		cHtml += '<div class="box"><small>Rastreio</small><b>BR' + StrZero(481200 + ((nI - 1) * 7), 9) + 'XY</b></div></div>'
		cHtml += '<div class="fim"><div><svg id="b' + cValToChar(nI - 1) + '" width="170" height="64"></svg><div style="font-size:9px;letter-spacing:1px">' + cCod + '</div></div>'
		cHtml += '<div id="q' + cValToChar(nI - 1) + '" style="width:64px;height:64px"></div></div></div>'
		cJs   += 'JsBarcode("#b' + cValToChar(nI - 1) + '", "' + cCod + '", {format: "ITF", height: 58});'
		cJs   += 'new QRCode(document.getElementById("q' + cValToChar(nI - 1) + '"), {text: "https://rastreio.exemplo.invalid/BR' + StrZero(481200 + ((nI - 1) * 7), 9) + 'XY", width: 64, height: 64});'
	Next nI

	cHtml += '<script>' + cJs + '</script></body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex13_etiquetas_expedicao.pdf", cPdf, @cErro)
