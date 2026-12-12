/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 06 - JUNTAR VÁRIOS PDFs EM UM SÓ
	Gera três documentos curtos (capa, corpo e anexo), cada um com o próprio @page, e junta tudo num PDF único com
	jc.h2p.U_JcPdfJoin. A função aceita caminhos de arquivo ou os próprios bytes dos PDFs: aqui passamos os bytes, então
	nenhum arquivo temporário é criado.
	Serve também para unir PDFs que não nasceram aqui (boletos, laudos, notas), desde que sem senha.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx06
Gera capa, corpo e anexo e grava a união em /spool/h2p/ex06_dossie.pdf.
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEx06(cErro)

	Local aPdfs := {}
	Local cPdf  := ""
	Local cFim  := "/spool/h2p/ex06_dossie.pdf"
	Local cCab  := '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>@page{size:A4;margin:25mm} body{font-family:Arial,sans-serif;color:#222}'
	Local cHtml := ""
	Local nI    := 0
	Local lOk   := .F.

	MakeDir("/spool")
	MakeDir("/spool/h2p")

	// 1) capa
	cPdf := jc.h2p.U_JcH2pMem(cCab + 'body{text-align:center} h1{margin-top:90mm;font-size:34px;color:#0d47a1} .s{color:#78909c}</style></head>' + ;
	        '<body><h1>Dossiê de Demonstração</h1><p class="s">Três documentos, um só PDF</p></body></html>', @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf
	AAdd(aPdfs, cPdf)

	// 2) corpo: 120 linhas, ocupa mais de uma página
	cHtml := cCab + 'h2{color:#0d47a1} p{margin:4px 0}</style></head><body><h2>Corpo do documento</h2>'
	For nI := 1 To 120
		cHtml += '<p>Linha ' + StrZero(nI, 3) + ': texto de exemplo para preencher a página.</p>'
	Next nI
	cPdf := jc.h2p.U_JcH2pMem(cHtml + '</body></html>', @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf
	AAdd(aPdfs, cPdf)

	// 3) anexo em paisagem
	cPdf := jc.h2p.U_JcH2pMem(StrTran(cCab, "size:A4", "size:A4 landscape") + 'table{border-collapse:collapse;width:100%} td,th{border:1px solid #90a4ae;padding:6px}' + ;
	        'th{background:#eceff1}</style></head><body><h2>Anexo</h2><table><tr><th>Campo</th><th>Valor</th></tr>' + ;
	        '<tr><td>Origem</td><td>Gerado em ADVPL/TLPP</td></tr><tr><td>Páginas</td><td>capa + corpo + anexo</td></tr></table></body></html>', @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf
	AAdd(aPdfs, cPdf)

	lOk := jc.h2p.U_JcPdfJoin(aPdfs, cFim, @cErro)
	If .Not. lOk .Or. .Not. Empty(cErro)
		Return ""
	EndIf

Return cFim
