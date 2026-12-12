/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	UTILITÁRIOS DOS EXEMPLOS
	Duas funções pequenas que todos os exemplos usam: escapar texto para HTML e gravar o PDF.
	Compile este fonte junto com os exemplos.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEsc
Escapa um texto para ser colocado dentro do HTML (&, <, > e aspas). Sempre passe por aqui o que vier de banco de dados,
de formulário ou de qualquer lugar que você não controla: um "<" solto no nome de um cliente quebraria o layout.
@param xTxt, variant, texto (outros tipos viram texto com cValToChar)
@return character, texto seguro para HTML
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEsc(xTxt)

	Local cTxt := AllTrim(cValToChar(xTxt))

	cTxt := StrTran(cTxt, "&", "&amp;")
	cTxt := StrTran(cTxt, "<", "&lt;")
	cTxt := StrTran(cTxt, ">", "&gt;")
	cTxt := StrTran(cTxt, '"', "&quot;")

Return cTxt

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PSalva
Grava os bytes de um PDF em /spool/h2p/ (cria a pasta se não existir) e devolve o caminho.
@param cNome, character, nome do arquivo, com .pdf
@param cPdf, character, os bytes do PDF
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PSalva(cNome, cPdf, cErro)

	Local cArq := "/spool/h2p/" + cNome

	cErro := ""
	MakeDir("/spool")
	MakeDir("/spool/h2p")
	If .Not. MemoWrite(cArq, cPdf)
		cErro := "não gravou " + cArq
		Return ""
	EndIf

Return cArq
