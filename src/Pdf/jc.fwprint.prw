/*
	Html2PDF (ADVPL/TLPP) - conversor de HTML e CSS para PDF 100% em ADVPL/TLPP, sem navegador.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#INCLUDE "TOTVS.CH"
#INCLUDE "RPTDEF.CH"
#INCLUDE "FWPRINTSETUP.CH"

/*/{Protheus.doc} JCH2PFW
Decodifica uma imagem com o motor nativo do Protheus: gera um PDF de uma pagina com o FWMsPrinter contendo a imagem. O conversor
HTML->PDF (jc.h2p) le desse PDF os fluxos ja decodificados (cor e transparencia) e guarda em cache; assim qualquer PNG com
transparencia, BMP grande, GIF ou JPEG CMYK funciona sem o laco pixel a pixel em ADVPL (um logo 5001x600 leva ~6 s no lugar de ~70 s).
@type User Function
@param cImg, character, caminho da imagem no servidor
@param cDir, character, pasta onde gravar o PDF temporario
@param cNome, character, nome do PDF (sem extensao)
@return character, "" se deu certo; senao a descricao do erro
@author Julio | juliocbarros339@gmail.com
@since 03/12/2026
/*/
User Function JCH2PFW(cImg, cDir, cNome)

	Local oPrn  := Nil
	Local oEx   := Nil
	Local cErro := ""
	Local bErr  := ErrorBlock({|oE| Break(oE)})

	MakeDir(cDir)
	Begin Sequence
		oPrn := FWMSPrinter():New(cNome, IMP_PDF, .F., , .T.)
		oPrn:lServer := .T.
		oPrn:cPathPDF := cDir
		oPrn:SetResolution(72)
		oPrn:SetPortrait()
		oPrn:SetPaperSize(DMPAPER_A4)
		oPrn:SetMargin(0, 0, 0, 0)
		oPrn:StartPage()
		oPrn:SayBitmap(10, 10, cImg, 100, 100)
		oPrn:EndPage()
		oPrn:Print()
	Recover Using oEx
		cErro := "erro: " + oEx:Description
	End Sequence
	ErrorBlock(bErr)
	oPrn := Nil

Return cErro
