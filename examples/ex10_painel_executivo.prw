/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 10 - PAINEL EXECUTIVO DE VENDAS (A4 PAISAGEM) COM MAPA DE CALOR
	O tipo de painel que costuma exigir uma ferramenta de BI, feito so com HTML e CSS dentro do Protheus:
	  - faixa de titulo com degrade e quatro indicadores (KPI) com mini grafico de colunas;
	  - mapa de calor regiao x mes: a cor de cada celula e calculada aqui em ADVPL (do claro ao escuro conforme o valor);
	  - ranking com barras (largura em %), barra empilhada de composicao, tabela com linhas zebradas e metas com progresso.
	Nenhuma biblioteca de graficos e nenhum JavaScript: so div, table e CSS. Os numeros sao ficticios.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx10
Gera o painel em /spool/h2p/ex10_painel_executivo.pdf.
@param cErro, character, por referencia: "" se deu certo; senao a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
User Function H2PEx10(cErro)

	Local aReg   := {"Norte", "Nordeste", "Centro-Oeste", "Sudeste", "Sul", "Exportação"}
	Local aCor   := {"#1d4e89", "#00a8a8", "#6a4bbd", "#e08a00", "#c2185b", "#607d8b"}
	Local aVal   := Array(6, 12)
	Local aTot   := Array(6)
	Local aOrd   := {}
	Local aKpi   := {}
	Local aCli   := {}
	Local aMeta  := {}
	Local cHtml  := ""
	Local cPdf   := ""
	Local cBarras := ""
	Local nR     := 0
	Local nM     := 0
	Local nJ     := 0
	Local nK     := 0
	Local nMin   := 999999
	Local nMax   := 0
	Local nGeral := 0
	Local nPct   := 0

	// vendas inventadas por regiao (1 a 6) e mes (1 a 12), em R$ mil
	For nR := 0 To 5
		aTot[nR + 1] := 0
		For nM := 0 To 11
			aVal[nR + 1, nM + 1] := 40 + Mod((nR * 53) + (nM * 29) + (nR * nM * 7), 61)
			If nR == 1 .Or. nR == 3
				aVal[nR + 1, nM + 1] += nM * 3
			EndIf
			nMin := Min(nMin, aVal[nR + 1, nM + 1])
			nMax := Max(nMax, aVal[nR + 1, nM + 1])
			aTot[nR + 1] += aVal[nR + 1, nM + 1]
		Next nM
		nGeral += aTot[nR + 1]
		AAdd(aOrd, {aTot[nR + 1], nR + 1})
	Next nR
	// ranking: maior total primeiro; empate fica na ordem original
	ASort(aOrd, , , {|a, b| a[1] > b[1] .Or. (a[1] == b[1] .And. a[2] < b[2])})

	// indicadores: titulo, valor, variacao, classe (up/dn), cor
	AAdd(aKpi, {"Faturamento", AllTrim(Transform(nGeral * 12, "@E 999,999,999")), "+8,2% vs 2025", "up", "#1d4e89"})
	AAdd(aKpi, {"Margem bruta", "31,4%", "+1,1 p.p.", "up", "#00a8a8"})
	AAdd(aKpi, {"Ticket médio", "R$ 2.870", "-2,3%", "dn", "#e08a00"})
	AAdd(aKpi, {"Pedidos", "18.420", "+12,6%", "up", "#6a4bbd"})
	AAdd(aCli, {"Distribuidora Alfa Ltda", "Sudeste", 412, 3820})
	AAdd(aCli, {"Rede Beta Atacado", "Nordeste", 388, 3510})
	AAdd(aCli, {"Grupo Gama Comércio", "Sul", 301, 2940})
	AAdd(aCli, {"Delta Importadora", "Exportação", 254, 2655})
	AAdd(aCli, {"Comercial Ômega", "Norte", 233, 2210})
	AAdd(aMeta, {"Faturamento", 92, "#1d4e89"})
	AAdd(aMeta, {"Margem", 104, "#1b8f4c"})
	AAdd(aMeta, {"Novos clientes", 71, "#e08a00"})
	AAdd(aMeta, {"Prazo de entrega", 88, "#6a4bbd"})

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += ' @page { size: A4 landscape; margin: 10mm } body { margin:0; font-family: Arial, sans-serif; color:#12263f; font-size:10px } .top { display:flex; justify-content:space-between; align-items:center; padding:12px 18px; border-radius:12px; color:#fff; background:linear-gradient(100deg,#0d1b3d,#1d4e89 60%,#00a8a8) } .top h1 { margin:0; font-size:22px } .top p { margin:2px 0 0; opacity:.85; font-size:11px } .sel { text-align:right; font-size:11px } .sel b { font-size:15px } .kpis { display:flex; gap:10px; margin-top:10px } .k { flex:1; background:#fff; border:1px solid #d5dde8; border-radius:10px; padding:9px 12px; border-top:4px solid var(--c); box-shadow:0 2px 5px rgba(0,0,0,.12) } .k small { color:#5b6b80; font-size:9px; text-transform:uppercase; letter-spacing:.5px } .k b { display:block; font-size:22px; margin:2px 0 1px } .k .d { font-size:10px; font-weight:bold } .up { color:#1b8f4c } .dn { color:#c62828 } .spark { display:flex; align-items:flex-end; gap:2px; height:22px; margin-top:4px } .spark i { display:block; width:100%; background:var(--c); opacity:.75; border-radius:1px } .cols { display:flex; gap:10px; margin-top:10px } .box { border:1px solid #d5dde8; border-radius:10px; padding:8px 10px } .box h3 { margin:0 0 6px; font-size:12px } table.hm { border-collapse:collapse; width:100% } table.hm td, table.hm th { text-align:center; padding:4px 0; font-size:9px; border:2px solid #fff } table.hm th { color:#5b6b80; font-weight:normal } table.hm td.n { text-align:left; padding-left:4px; font-weight:bold; background:#fff; color:#12263f; width:78px } .rk div { display:flex; align-items:center; gap:6px; margin:5px 0 } .rk span { width:78px } .rk i { display:block; height:11px; border-radius:6px; background:linear-gradient(90deg,#1d4e89,#00a8a8) } .rk em { font-style:normal; font-weight:bold } .pilha { display:flex; height:24px; border-radius:7px; overflow:hidden; margin:4px 0 6px } .pilha div { color:#fff; font-size:9px; font-weight:bold; text-align:center; line-height:24px } .tb { border-collapse:collapse; width:100% } .tb th { text-align:left; font-size:9px; color:#5b6b80; border-bottom:2px solid #1d4e89; padding:3px 4px } .tb td { padding:4px; border-bottom:1px solid #e1e8f0 } .tb tr:nth-child(even) td { background:#f4f7fb } .leg { color:#5b6b80; font-size:9px } </style>'
	cHtml += '</head><body> <div class="top"><div><h1>Painel Executivo de Vendas</h1><p>'
	cHtml += 'Visão consolidada &middot; exercício 2026 &middot; valores em R$ mil (dados fictícios)</p></div><div class="sel">Atualizado em<br><b>'
	cHtml += '14/12/2026 08:00</b></div></div> <div class="kpis">'

	For nK := 1 To Len(aKpi)
		cBarras := ""
		For nJ := 0 To 13
			cBarras += '<i style="height:' + cValToChar(5 + Mod((nJ * 7) + ((nK - 1) * 5) + (Mod(nJ * nJ, 5) * 3), 17)) + 'px"></i>'
		Next nJ
		cHtml += '<div class="k" style="border-top-color:' + aKpi[nK, 5] + '"><small>' + aKpi[nK, 1] + '</small><b>' + aKpi[nK, 2] + '</b>'
		cHtml += '<span class="d ' + aKpi[nK, 4] + '">' + aKpi[nK, 3] + '</span><div class="spark" style="--c:' + aKpi[nK, 5] + '">' + cBarras + '</div></div>'
	Next nK

	cHtml += '</div><div class="cols"><div class="box" style="flex:2.1"><h3>Mapa de calor: vendas por região e mês</h3><table class="hm"><tr><th></th><th>Jan</th>'
	cHtml += '<th>Fev</th><th>Mar</th><th>Abr</th><th>Mai</th><th>Jun</th><th>Jul</th><th>Ago</th><th>Set</th><th>Out</th><th>Nov</th><th>Dez</th></tr>'

	// mapa de calor: uma linha por regiao, uma celula por mes; a cor vai do azul claro ao escuro conforme o valor
	For nR := 1 To 6
		cHtml += '<tr><td class="n">' + aReg[nR] + '</td>'
		For nM := 1 To 12
			cHtml += H2PPnlCel(aVal[nR, nM], nMin, nMax)
		Next nM
		cHtml += '</tr>'
	Next nR

	cHtml += '</table><p class="leg">Quanto mais escuro, maior a venda do mês. Cores calculadas em ADVPL, uma por célula.</p></div><div class="box" style="flex:1">'
	cHtml += '<h3>Ranking por região</h3><div class="rk">'

	For nK := 1 To 6
		nR := aOrd[nK, 2]
		cHtml += '<div><span>' + aReg[nR] + '</span><i style="width:' + cValToChar(Int(aTot[nR] / aOrd[1, 1] * 62)) + '%"></i><em>' + cValToChar(aTot[nR]) + '</em></div>'
	Next nK

	cHtml += '</div></div></div><div class="box" style="margin-top:10px"><h3>Composição da receita</h3><div class="pilha">'

	For nR := 1 To 6
		cHtml += '<div style="width:' + AllTrim(Str(Round(aTot[nR] / nGeral * 100, 1), 6, 1)) + '%;background:' + aCor[nR] + '">' + aReg[nR] + ' ' + cValToChar(Round(aTot[nR] / nGeral * 100, 0)) + '%</div>'
	Next nR

	cHtml += '</div><span class="leg">Gráficos feitos só com HTML e CSS (largura em %, cor por célula): nenhuma biblioteca, nenhum JavaScript.</span></div>'
	cHtml += '<div class="cols"><div class="box" style="flex:1.4"><h3>Maiores clientes do ano</h3><table class="tb"><tr><th>#</th><th>Cliente</th><th>Região</th>'
	cHtml += '<th>Pedidos</th><th style="text-align:right">Receita (R$ mil)</th></tr>'

	For nK := 1 To Len(aCli)
		cHtml += '<tr><td>' + cValToChar(nK) + '</td><td><b>' + aCli[nK, 1] + '</b></td><td>' + aCli[nK, 2] + '</td><td>' + cValToChar(aCli[nK, 3]) + '</td>'
		cHtml += '<td style="text-align:right">' + AllTrim(Transform(aCli[nK, 4], "@E 9,999")) + '</td></tr>'
	Next nK

	cHtml += '</table></div><div class="box" style="flex:1"><h3>Metas do trimestre</h3>'

	For nK := 1 To Len(aMeta)
		nPct := aMeta[nK, 2]
		cHtml += '<div style="margin:7px 0"><div style="display:flex;justify-content:space-between"><span>' + aMeta[nK, 1] + '</span><b>' + cValToChar(nPct) + '%</b></div>'
		cHtml += '<div style="height:9px;background:#e6ecf3;border-radius:5px"><div style="width:' + cValToChar(Min(nPct, 100)) + '%;height:9px;border-radius:5px;background:' + aMeta[nK, 3] + '"></div></div></div>'
	Next nK

	cHtml += '</div></div></body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex10_painel_executivo.pdf", cPdf, @cErro)

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PPnlCel
Celula do mapa de calor: a cor de fundo vai do azul claro ao azul escuro conforme o valor entre o menor e o maior; o texto fica
escuro nas celulas claras e branco nas escuras.
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
Static Function H2PPnlCel(nV, nMin, nMax)

	Local nT     := (nV - nMin) / (nMax - nMin)
	Local cTexto := "#0d2a4a"

	If nT > 0.55
		cTexto := "#fff"
	EndIf

Return '<td style="background:#' + H2PPnlHex(Int(232 - (nT * 211))) + H2PPnlHex(Int(241 - (nT * 140))) + H2PPnlHex(Int(253 - (nT * 61))) + ';color:' + cTexto + '">' + cValToChar(nV) + '</td>'

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PPnlHex
Numero de 0 a 255 em duas letras hexadecimais minusculas.
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
Static Function H2PPnlHex(nN)

	Local cDig := "0123456789abcdef"

Return SubStr(cDig, Int(nN / 16) + 1, 1) + SubStr(cDig, Mod(nN, 16) + 1, 1)
