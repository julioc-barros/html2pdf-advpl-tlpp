/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 09 - BOLETO BANCARIO COM PIX (QR CODE) E CODIGO DE BARRAS
	Um boleto completo, com dados ficticios (Banco Exemplo, codigo 999), todo desenhado em HTML e CSS:
	  - cartao "Pague com Pix" com degrade e QR Code (o motor entende new QRCode(...));
	  - recibo do pagador e ficha de compensacao em tabela;
	  - codigo de barras de 44 digitos (ITF) e linha digitavel, calculados aqui em ADVPL: fator de vencimento,
	    digito verificador modulo 11 do codigo de barras e modulo 10 de cada campo da linha digitavel.
	Os numeros nao pertencem a nenhum banco real: o boleto serve para mostrar a tecnica, nao para ser pago.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx09
Gera o boleto em /spool/h2p/ex09_boleto_pix.pdf.
@param cErro, character, por referencia: "" se deu certo; senao a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
User Function H2PEx09(cErro)

	Local cHtml  := ""
	Local cPdf   := ""
	Local nFator := (SToD("20270115") - SToD("20250222")) + 1000     // fator de vencimento (4 digitos, ciclo iniciado em 22/02/2025)
	Local cLivre := PadR("00012345678" + "00000000123" + "09", 25, "0")
	Local cBase  := ""
	Local cBarra := ""
	Local cC1    := ""
	Local cC2    := ""
	Local cC3    := ""
	Local cLd    := ""

	// banco 999, moeda 9, fator, valor 1.234,56 (10 digitos) e campo livre de 25 posicoes
	cBase  := "999" + "9" + StrZero(nFator, 4) + StrZero(123456, 10) + cLivre
	cBarra := Left(cBase, 4) + H2PBolM11(cBase) + SubStr(cBase, 5)
	cC1    := SubStr(cBarra, 1, 4) + SubStr(cBarra, 20, 5)
	cC2    := SubStr(cBarra, 25, 10)
	cC3    := SubStr(cBarra, 35, 10)
	cLd    := Left(cC1, 5) + "." + SubStr(cC1, 6) + H2PBolM10(cC1) + " " + Left(cC2, 5) + "." + SubStr(cC2, 6) + H2PBolM10(cC2) + " " + ;
	          Left(cC3, 5) + "." + SubStr(cC3, 6) + H2PBolM10(cC3) + " " + SubStr(cBarra, 5, 1) + " " + SubStr(cBarra, 6, 14)

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += ' @page { size: A4; margin: 9mm } body { margin:0; font-family: Arial, sans-serif; color:#1a1a1a; font-size:10px } .pix { display:flex; gap:14px; align-items:center; padding:12px 16px; border-radius:12px; color:#fff; background:linear-gradient(120deg,#0b3d91,#1565c0 55%,#00a99d); box-shadow:0 3px 8px rgba(0,0,0,.3) } .pix h2 { margin:0 0 3px; font-size:20px } .pix p { margin:2px 0; font-size:11px; opacity:.92 } .pix .qr { background:#fff; padding:6px; border-radius:8px; width:110px; height:110px } .pix .val { font-size:26px; font-weight:bold; margin-top:4px } .rec { display:flex; border:1px solid #000; margin-top:10px } .rec div { padding:3px 8px 5px; border-right:1px solid #000; flex:1 } .rec div:last-child { border-right:0; text-align:right } .rec small { display:block; font-size:7px; color:#444; text-transform:uppercase } .rec b { font-size:12px } .rec .t { background:#eceff1; flex:0 0 95px; font-weight:bold; font-size:11px } .recorte { border-top:1.5px dashed #607d8b; margin:16px 0 8px; text-align:center; color:#607d8b; font-size:8px; padding-top:2px } .cab { display:flex; align-items:flex-end; border-bottom:2px solid #000; padding-bottom:3px } .logo { display:flex; align-items:center; gap:6px; width:170px } .logo i { display:block; width:30px; height:30px; border-radius:8px; background:linear-gradient(135deg,#0b3d91,#00a99d); color:#fff; font-style:normal; font-weight:bold; font-size:15px; text-align:center; line-height:30px } .logo b { font-size:14px } .cod { border-left:2px solid #000; border-right:2px solid #000; padding:0 10px; font-size:17px; font-weight:bold; margin:0 8px } .ld { flex:1; text-align:right; font-size:15px; font-weight:bold; letter-spacing:.3px } table.f { width:100%; border-collapse:collapse; margin-top:0 } table.f td { border:1px solid #000; padding:1px 4px 3px; vertical-align:top; height:34px } table.f td small { display:block; font-size:7px; color:#444; text-transform:uppercase } table.f td b { font-size:11px } .d { text-align:right } .instr { height:120px } .instr b { font-weight:normal; display:block; margin-top:2px } .aut { text-align:right; font-size:8px; margin:3px 0 0 } </style>'
	cHtml += '</head><body> <div class="pix"><div class="qr" id="qrpix"></div><div><h2>Pague com Pix</h2><p>Aponte a câmera do app do seu banco para o QR Code.</p>'
	cHtml += '<p>Pagamento confirmado na hora, sem fila e sem taxa.</p><div class="val">R$ 1.234,56</div><p>Vencimento 15/01/2027 &middot; Fatura 0001234/12</p>'
	cHtml += '</div></div> <div class="rec"><div class="t">Recibo do<br>pagador</div><div><small>Beneficiário</small><b>Papelaria Modelo Ltda</b></div><div><small>'
	cHtml += 'Pagador</small><b>Maria Souza Exemplo</b></div><div><small>Vencimento</small><b>15/01/2027</b></div><div><small>Valor</small><b>R$ 1.234,56</b></div>'
	cHtml += '</div> <div class="recorte">Recibo do pagador &middot; destaque aqui</div> <div class="cab"><div class="logo"><i>BX</i><b>Banco Exemplo</b></div>'
	cHtml += '<div class="cod">999-9</div><div class="ld">'
	cHtml += cLd
	cHtml += '</div></div> <table class="f"> <tr><td colspan="6"><small>Local de pagamento</small><b>PAGÁVEL EM QUALQUER BANCO ATÉ O VENCIMENTO</b></td>'
	cHtml += '<td class="d" style="width:150px"><small>Vencimento</small><b>15/01/2027</b></td></tr> <tr><td colspan="6"><small>Beneficiário</small><b>'
	cHtml += 'Papelaria Modelo Ltda &middot; CNPJ 00.000.000/0001-00</b><br>Rua das Acácias, 100 - Centro - Recife/PE</td><td class="d"><small>'
	cHtml += 'Agência / Código do beneficiario</small><b>0001 / 0012345-6</b></td></tr> <tr><td style="width:85px"><small>Data do documento</small>14/12/2026</td>'
	cHtml += '<td style="width:110px"><small>Número do documento</small>0001234/12</td><td style="width:70px"><small>Espécie doc.</small>DM</td>'
	cHtml += '<td style="width:45px"><small>Aceite</small>N</td><td style="width:90px"><small>Data processamento</small>14/12/2026</td><td></td><td class="d">'
	cHtml += '<small>Nosso número</small><b>09/00000123-4</b></td></tr> <tr><td><small>Uso do banco</small>&nbsp;</td><td><small>Carteira</small>09</td><td><small>'
	cHtml += 'Espécie</small>R$</td><td colspan="3"><small>Quantidade</small>&nbsp;</td><td class="d"><small>(=) Valor do documento</small><b>1.234,56</b></td></tr>'
	cHtml += ' <tr><td colspan="6" rowspan="4" class="instr"><small>Instruções (texto de responsabilidade do beneficiario)</small><b>'
	cHtml += 'Após o vencimento cobrar multa de 2% e juros de 1% ao mes.</b><b>Protestar após 10 dias corridos do vencimento.</b><b>'
	cHtml += 'Desconto de R$ 20,00 até 10/01/2027.</b><b>Em caso de dúvida: financeiro@papelariamodelo.invalid</b></td><td class="d"><small>'
	cHtml += '(-) Desconto / abatimentos</small>&nbsp;</td></tr> <tr><td class="d"><small>(+) Mora / multa</small>&nbsp;</td></tr> <tr><td class="d"><small>'
	cHtml += '(+) Outros acréscimos</small>&nbsp;</td></tr> <tr><td class="d"><small>(=) Valor cobrado</small>&nbsp;</td></tr> <tr><td colspan="7"><small>'
	cHtml += 'Pagador</small><b>Maria Souza Exemplo</b> &middot; CPF 000.000.000-00<br>Av. Exemplo, 500, apto 12 - Boa Viagem - Recife/PE - CEP 51000-000</td></tr>'
	cHtml += ' </table> <div class="aut">Autenticação mecânica &middot; Ficha de compensação</div> <svg id="bc" width="410" height="60" style="margin-top:10px">'
	cHtml += '</svg> <script>'
	cHtml += 'new QRCode(document.getElementById("qrpix"), {text: "00020126580014br.gov.bcb.pix0136exemplo-chave-pix-ficticia-0000000520400005303986540712345.665802BR5913PAPELARIA MODELO6007RECIFE62070503***6304ABCD", width: 98, height: 98});JsBarcode("#bc", "'
	cHtml += cBarra
	cHtml += '", {format: "ITF", height: 56});</script> </body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex09_boleto_pix.pdf", cPdf, @cErro)

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PBolM10
Digito verificador modulo 10 (pesos 2 e 1 alternados, da direita para a esquerda) de um campo da linha digitavel.
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
Static Function H2PBolM10(cNum)

	Local nSoma := 0
	Local nPeso := 2
	Local nV    := 0
	Local nI    := 0

	For nI := Len(cNum) To 1 Step -1
		nV := Val(SubStr(cNum, nI, 1)) * nPeso
		nSoma += Int(nV / 10) + Mod(nV, 10)
		If nPeso == 2
			nPeso := 1
		Else
			nPeso := 2
		EndIf
	Next nI

Return cValToChar(Mod(10 - Mod(nSoma, 10), 10))

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PBolM11
Digito verificador modulo 11 do codigo de barras (43 digitos, pesos de 2 a 9 da direita para a esquerda).
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
Static Function H2PBolM11(cNum)

	Local nSoma := 0
	Local nPeso := 2
	Local nDv   := 0
	Local nI    := 0

	For nI := Len(cNum) To 1 Step -1
		nSoma += Val(SubStr(cNum, nI, 1)) * nPeso
		If nPeso == 9
			nPeso := 2
		Else
			nPeso++
		EndIf
	Next nI
	nDv := 11 - Mod(nSoma, 11)
	If nDv == 0 .Or. nDv == 10 .Or. nDv == 11
		nDv := 1
	EndIf

Return cValToChar(nDv)
