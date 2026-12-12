/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 04 - RELATÓRIO GERENCIAL EM PAISAGEM COM GRÁFICOS
	Um painel de vendas inventado, em A4 paisagem:
	  - @page size: A4 landscape;
	  - cartões de indicadores (flexbox) com degradê e sombra;
	  - gráfico de colunas e gráfico de barras horizontais feitos só com CSS (altura em px e largura em %), calculados em ADVPL;
	  - tabela de resumo mensal.
	É o tipo de relatório que antes exigia TReport/FWMsPrinter com dezenas de linhas de coordenadas.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx04
Gera o relatório em /spool/h2p/ex04_relatorio_vendas.pdf.
@param cErro, character, por referência: "" se deu certo; senão a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 11/12/2026
/*/
User Function H2PEx04(cErro)

	Local aMes   := {"Jan", "Fev", "Mar", "Abr", "Mai", "Jun", "Jul", "Ago", "Set", "Out", "Nov", "Dez"}
	Local aVal   := {}
	Local cHtml  := ""
	Local aCat   := {"Cadernos", "Canetas e lápis", "Papelaria de escritório", "Arte e pintura", "Mochilas"}
	Local aPeso  := {34, 27, 21, 11, 7}
	Local cPdf   := ""
	Local nI     := 0
	Local nMax   := 0
	Local nSoma  := 0
	Local nPct   := 0
	Local nAnt   := 0
	Local nVar   := 0

	For nI := 1 To 12
		AAdd(aVal, 180 + (Mod(nI * 37, 90)) + (nI * 9))    // milhares de reais, valores inventados
		nSoma += aVal[nI]
		If aVal[nI] > nMax
			nMax := aVal[nI]
		EndIf
	Next nI

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += '@page { size: A4 landscape; margin: 12mm }'
	cHtml += 'body { font-family: Arial, sans-serif; color: #1b2a41; font-size: 11px }'
	cHtml += 'h1 { margin: 0; font-size: 22px } .sub { color: #5c6b82; margin: 2px 0 10px }'
	cHtml += '.cards { display: flex; gap: 10px }'
	cHtml += '.card { flex: 1; padding: 10px 14px; border-radius: 10px; color: #fff; box-shadow: 0 2px 6px rgba(0,0,0,.25) }'
	cHtml += '.c1 { background: linear-gradient(135deg, #1565c0, #42a5f5) } .c2 { background: linear-gradient(135deg, #2e7d32, #66bb6a) }'
	cHtml += '.c3 { background: linear-gradient(135deg, #ef6c00, #ffb74d) } .c4 { background: linear-gradient(135deg, #6a1b9a, #ba68c8) }'
	cHtml += '.card small { display: block; opacity: .85 } .card b { font-size: 20px }'
	cHtml += '.duas { display: flex; gap: 12px; margin-top: 12px }'
	cHtml += '.bloco { flex: 1; border: 1px solid #cfd8dc; border-radius: 8px; padding: 8px 10px }'
	cHtml += '.bloco h3 { margin: 0 0 6px; font-size: 12px; color: #37474f }'
	cHtml += '.barras { display: flex; align-items: flex-end; gap: 6px; height: 150px; border-bottom: 1px solid #90a4ae }'
	cHtml += '.col { flex: 1; text-align: center; font-size: 9px } .col i { display: block; background: #1565c0; border-radius: 3px 3px 0 0 }'
	cHtml += '.hb { margin: 7px 0 } .hb span { display: block; margin-bottom: 2px }'
	cHtml += '.hb div { background: #eceff1; border-radius: 4px } .hb i { display: block; height: 14px; border-radius: 4px; background: #ef6c00 }'
	cHtml += '.rot { display: flex; gap: 6px } .rot span { flex: 1; text-align: center; font-size: 9px; color: #546e7a }'
	cHtml += 'table { width: 100%; border-collapse: collapse; margin-top: 12px }'
	cHtml += 'th { background: #1b2a41; color: #fff; padding: 4px 8px; text-align: right } th:first-child, td:first-child { text-align: left }'
	cHtml += 'td { padding: 3px 8px; text-align: right; border-bottom: 1px solid #eceff1 }'
	cHtml += '.up { color: #2e7d32 } .dn { color: #c62828 }'
	cHtml += '</style></head><body>'
	cHtml += '<h1>Painel de Vendas 2026</h1><div class="sub">Loja Modelo - valores em milhares de reais (dados fictícios)</div>'
	cHtml += '<div class="cards">'
	cHtml += '<div class="card c1"><small>Faturamento no ano</small><b>R$ ' + Transform(nSoma, "@E 99,999") + ' mil</b></div>'
	cHtml += '<div class="card c2"><small>Média mensal</small><b>R$ ' + Transform(nSoma / 12, "@E 99,999.9") + ' mil</b></div>'
	cHtml += '<div class="card c3"><small>Melhor mês</small><b>R$ ' + Transform(nMax, "@E 99,999") + ' mil</b></div>'
	cHtml += '<div class="card c4"><small>Meses analisados</small><b>12</b></div></div>'

	// gráfico de colunas: a altura de cada coluna em px é proporcional ao maior valor (a caixa tem 150 px; sobram 20 px para o rótulo)
	cHtml += '<div class="duas"><div class="bloco"><h3>Faturamento por mês</h3><div class="barras">'
	For nI := 1 To 12
		nPct := Round(aVal[nI] / nMax * 130, 0)
		cHtml += '<div class="col">' + cValToChar(aVal[nI]) + '<i style="height:' + cValToChar(nPct) + 'px"></i></div>'
	Next nI
	cHtml += '</div><div class="rot">'
	For nI := 1 To 12
		cHtml += '<span>' + aMes[nI] + '</span>'
	Next nI
	cHtml += '</div></div>'

	// barras horizontais: a largura de cada barra é um percentual da faixa (blocos aceitam largura em %)
	cHtml += '<div class="bloco"><h3>Vendas por categoria (% do total)</h3>'
	For nI := 1 To Len(aCat)
		cHtml += '<div class="hb"><span>' + U_H2PEsc(aCat[nI]) + ' - ' + cValToChar(aPeso[nI]) + '%</span><div><i style="width:' + cValToChar(aPeso[nI]) + '%"></i></div></div>'
	Next nI
	cHtml += '</div></div>'

	cHtml += '<table><thead><tr><th>Mês</th><th>Faturamento</th><th>Variação</th></tr></thead><tbody>'
	For nI := 1 To 12
		If nI > 1
			nVar := Round((aVal[nI] - nAnt) / nAnt * 100, 1)
		Else
			nVar := 0
		EndIf
		cHtml += '<tr><td>' + aMes[nI] + '</td><td>R$ ' + Transform(aVal[nI], "@E 99,999") + ' mil</td>'
		If nVar >= 0
			cHtml += '<td class="up">+' + AllTrim(Transform(nVar, "@E 999.9")) + '%</td></tr>'
		Else
			cHtml += '<td class="dn">' + AllTrim(Transform(nVar, "@E 999.9")) + '%</td></tr>'
		EndIf
		nAnt := aVal[nI]
	Next nI
	cHtml += '</tbody></table></body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex04_relatorio_vendas.pdf", cPdf, @cErro)
