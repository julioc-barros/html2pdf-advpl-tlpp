/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 11 - CRACHAS DE IDENTIFICACAO EM LOTE (QR CODE + CODIGO DE BARRAS)
	Oito crachas de 86 x 54 mm por pagina A4, um por colaborador, gerados de um array:
	  - faixa lateral e avatar com degrade na cor do departamento (cada pessoa tem o seu par de cores);
	  - iniciais dentro de um circulo (border-radius: 50%), sombra suave e moldura arredondada;
	  - QR Code que aponta para o cadastro e codigo de barras ITF da matricula, desenhados de verdade no PDF.
	Troque o array por uma consulta (SRA, por exemplo) e a impressao de 500 crachas e a mesma funcao.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx11
Gera os crachas em /spool/h2p/ex11_crachas.pdf.
@param cErro, character, por referencia: "" se deu certo; senao a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
User Function H2PEx11(cErro)

	Local aPes  := {}
	Local aNome := {}
	Local cHtml := ""
	Local cJs   := ""
	Local cPdf  := ""
	Local cIni  := ""
	Local cMat  := ""
	Local nI    := 0

	// nome, cargo, departamento, cor 1, cor 2 (dados ficticios)
	AAdd(aPes, {"Ana Beatriz Lima", "Analista de Faturamento", "Financeiro", "#1d4e89", "#00a8a8"})
	AAdd(aPes, {"Carlos Eduardo Rocha", "Coordenador de Logística", "Operações", "#2e7d32", "#9ccc65"})
	AAdd(aPes, {"Fernanda Alves", "Desenvolvedora ADVPL", "Tecnologia", "#6a1b9a", "#ba68c8"})
	AAdd(aPes, {"João Pedro Santos", "Vendedor Externo", "Comercial", "#e65100", "#ffb74d"})
	AAdd(aPes, {"Mariana Costa", "Analista de RH", "Pessoas", "#ad1457", "#f48fb1"})
	AAdd(aPes, {"Rafael Nogueira", "Comprador", "Suprimentos", "#00695c", "#4db6ac"})
	AAdd(aPes, {"Patrícia Mendes", "Gerente de Qualidade", "Qualidade", "#283593", "#7986cb"})
	AAdd(aPes, {"Tiago Barbosa", "Motorista", "Frota", "#37474f", "#90a4ae"})

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += ' @page { size: A4; margin: 8mm } body { margin:0; font-family: Arial, sans-serif } .grade { display:grid; grid-template-columns: 1fr 1fr; gap: 6mm 6mm; justify-items:center } .cr { width: 86mm; height: 54mm; border-radius: 9px; overflow:hidden; display:flex; background:#fff; border:1px solid #cfd8dc; box-shadow:0 2px 6px rgba(0,0,0,.25) } .fx { width: 9mm; display:flex; align-items:center; justify-content:center; color:#fff; font-size:8px; font-weight:bold; letter-spacing:2px; }  .ct { flex:1; padding: 3.2mm 3.5mm; position:relative } .emp { font-size:8px; letter-spacing:1px; text-transform:uppercase; color:#607d8b } .lin { display:flex; gap:3mm; align-items:center; margin-top:2mm } .av { width: 17mm; height: 17mm; border-radius:50%; color:#fff; font-size:19px; font-weight:bold; text-align:center; line-height:17mm; border:2px solid #fff; box-shadow:0 0 0 1.5px #b0bec5 } .nm { font-size:13px; font-weight:bold; line-height:1.15 } .rl { font-size:9px; color:#455a64; margin-top:1px } .dp { display:inline-block; margin-top:3px; padding:1px 7px; border-radius:8px; font-size:8px; color:#fff; font-weight:bold } .baixo { display:flex; justify-content:space-between; align-items:flex-end; margin-top:2.5mm } .mt { font-size:8px; color:#607d8b } .mt b { display:block; font-size:12px; color:#263238 } </style>'
	cHtml += '</head><body><div class="grade">'

	For nI := 1 To Len(aPes)
		aNome := StrTokArr(aPes[nI, 1], " ")
		cIni  := Left(aNome[1], 1) + Left(aNome[2], 1)
		cMat  := "2026" + StrZero(1200 + ((nI - 1) * 37), 4)
		cHtml += '<div class="cr"><div class="fx" style="background:linear-gradient(180deg,' + aPes[nI, 4] + ',' + aPes[nI, 5] + ')"></div><div class="ct">'
		cHtml += '<div class="emp">Papelaria Modelo Ltda</div><div class="lin"><div class="av" style="background:linear-gradient(135deg,' + aPes[nI, 4] + ',' + aPes[nI, 5] + ')">' + cIni + '</div>'
		cHtml += '<div><div class="nm">' + U_H2PEsc(aPes[nI, 1]) + '</div><div class="rl">' + U_H2PEsc(aPes[nI, 2]) + '</div><span class="dp" style="background:' + aPes[nI, 4] + '">' + aPes[nI, 3] + '</span></div></div>'
		cHtml += '<div class="baixo"><div class="mt">Matrícula<b>' + cMat + '</b><svg id="b' + cValToChar(nI - 1) + '" width="92" height="26" style="margin-top:2px"></svg></div>'
		cHtml += '<div id="q' + cValToChar(nI - 1) + '" style="width:52px;height:52px"></div></div></div></div>'
		cJs   += 'new QRCode(document.getElementById("q' + cValToChar(nI - 1) + '"), {text: "https://rh.exemplo.invalid/colaborador/' + cMat + '", width: 52, height: 52});'
		cJs   += 'JsBarcode("#b' + cValToChar(nI - 1) + '", "' + cMat + '", {format: "ITF", height: 22});'
	Next nI

	cHtml += '</div><script>' + cJs + '</script></body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex11_crachas.pdf", cPdf, @cErro)
