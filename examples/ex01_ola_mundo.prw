/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 01 - OLÁ, MUNDO
	O menor uso possível do Html2PDF: uma variável com HTML vira um PDF.

	Como rodar: compile o motor (src/) e este fonte, e chame U_H2PEx01() de um menu, de um job ou de um REST. A função não abre tela: o erro, se houver, volta em cErro.
	Resultado: /spool/h2p/ex01_ola_mundo.pdf (a pasta é criada na primeira execução).
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx01
Converte um HTML simples em PDF e grava o arquivo.
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEx01(cErro)

	Local cHtml := ""
	Local cPdf  := ""

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252">'
	cHtml += '<style>'
	cHtml += '  @page { size: A4; margin: 20mm }'
	cHtml += '  body  { font-family: Arial, sans-serif; color: #222 }'
	cHtml += '  h1    { color: #1f4e79; border-bottom: 3px solid #1f4e79; padding-bottom: 6px }'
	cHtml += '  .caixa{ background: #eaf1f8; border-left: 6px solid #1f4e79; padding: 12px 16px; border-radius: 6px }'
	cHtml += '</style></head><body>'
	cHtml += '<h1>Olá, mundo!</h1>'
	cHtml += '<p>Este PDF foi gerado por <b>ADVPL/TLPP puro</b>: sem navegador, sem biblioteca externa e sem instalar nada no servidor.</p>'
	cHtml += '<div class="caixa">Data da geração: <b>' + DToC(Date()) + '</b> às <b>' + Time() + '</b></div>'
	cHtml += '</body></html>'

	// a porta de entrada mais simples: HTML (texto) -> PDF (texto binário), tudo em memória
	cErro := ""
	cPdf  := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex01_ola_mundo.pdf", cPdf, @cErro)
