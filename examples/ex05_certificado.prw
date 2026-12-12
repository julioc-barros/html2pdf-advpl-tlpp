/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 05 - CERTIFICADO EM PAISAGEM PROTEGIDO POR SENHA
	Um certificado de conclusão com moldura em degradê, fonte serifada e texto centralizado, depois protegido com senha
	(criptografia RC4 de 128 bits, escrita inteiramente em ADVPL: sem qpdf, sem biblioteca externa).
	A senha deste exemplo é "demo123": em produção use uma senha forte e que NÃO seja um dado público do documento.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx05
Gera o certificado em memória, protege com senha e grava /spool/h2p/ex05_certificado.pdf.
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEx05(cErro)

	Local cHtml := ""
	Local cPdf  := ""
	Local cFim  := ""
	Local lOk   := .F.

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += '@page { size: A4 landscape; margin: 0 }'
	cHtml += 'body { margin: 0; font-family: Georgia, "Times New Roman", serif; color: #3e2723 }'
	cHtml += '.moldura { margin: 12mm; padding: 4px; border-radius: 14px; background: linear-gradient(135deg, #b8860b, #ffd54f, #b8860b) }'
	cHtml += '.miolo { background: #fffdf5; border-radius: 11px; padding: 14mm 18mm; text-align: center; border: 2px solid #8d6e63 }'
	cHtml += 'h1 { margin: 0; font-size: 40px; letter-spacing: 6px; color: #6d4c41 }'
	cHtml += '.linha { width: 40%; height: 3px; margin: 10px auto 18px; background: #b8860b }'
	cHtml += '.nome { font-size: 34px; font-style: italic; margin: 14px 0; color: #1a237e; border-bottom: 1px solid #8d6e63; display: inline-block; padding: 0 30px }'
	cHtml += 'p { font-size: 16px; line-height: 1.7; margin: 8px 40px }'
	cHtml += '.ass { display: flex; justify-content: space-around; margin-top: 34px }'
	cHtml += '.ass div { width: 30%; border-top: 1px solid #5d4037; padding-top: 4px; font-size: 12px }'
	cHtml += '</style></head><body><div class="moldura"><div class="miolo">'
	cHtml += '<h1>CERTIFICADO</h1><div class="linha"></div>'
	cHtml += '<p>Certificamos que</p><div class="nome">' + U_H2PEsc("Maria das Dores Exemplo") + '</div>'
	cHtml += '<p>concluiu com aproveitamento o curso de <b>Programação em ADVPL/TLPP</b>, com carga horária de 40 horas, '
	cHtml += 'realizado entre 01/10/2026 e 30/11/2026.</p>'
	cHtml += '<div class="ass"><div>Coordenação</div><div>Instrutor</div></div>'
	cHtml += '<p style="font-size:11px;color:#8d6e63">Emitido em ' + DToC(Date()) + ' &middot; Documento fictício de demonstração</p>'
	cHtml += '</div></div></body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

	// U_JcPdfSenha aceita os próprios bytes do PDF: o certificado sem senha nunca vai para o disco
	MakeDir("/spool")
	MakeDir("/spool/h2p")
	cFim := "/spool/h2p/ex05_certificado.pdf"
	lOk  := jc.h2p.U_JcPdfSenha(cPdf, cFim, "demo123", @cErro)
	If .Not. lOk .Or. .Not. Empty(cErro)
		Return ""
	EndIf

Return cFim
