/*
	Html2PDF (ADVPL/TLPP) - exemplos de uso.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
#include "TOTVS.CH"

/*
	EXEMPLO 12 - PROPOSTA COMERCIAL DE VARIAS PAGINAS (CAPA, SUMARIO, TABELA QUE PAGINA, ASSINATURA)
	Um documento que normalmente se faz em editor de texto, gerado pelo ERP com os dados do orcamento:
	  - capa em pagina inteira com degrade diagonal (A4 sem margem: @page margin: 0, e cada folha com o seu preenchimento);
	  - sumario com pontilhado, quadros de destaque, texto justificado;
	  - tabela de itens com cabecalho repetido a cada pagina e linhas que nao se partem (break-inside: avoid);
	  - quebra de pagina forcada entre as secoes (break-before: page) e bloco de assinaturas.
	O numero de itens vem de um array: com 5 ou 500 linhas o documento se ajusta sozinho.
*/

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PEx12
Gera a proposta em /spool/h2p/ex12_proposta_comercial.pdf.
@param cErro, character, por referencia: "" se deu certo; senao a mensagem de erro
@return character, caminho do PDF gravado ("" se deu erro)
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
User Function H2PEx12(cErro)

	Local aItem  := {}
	Local aBase  := {}
	Local cHtml  := ""
	Local cPdf   := ""
	Local nTotal := 0
	Local nI     := 0
	Local nRep   := 0

	// descricao, detalhe, quantidade, valor unitario (dados ficticios)
	AAdd(aBase, {"Implantação do módulo de faturamento", "Parametrização, cargas iniciais e treinamento", 1, 18500})
	AAdd(aBase, {"Customização de documentos em HTML", "Boleto, orçamento, DANFE e extratos", 1, 12400})
	AAdd(aBase, {"Integração com marketplace", "Pedidos, estoque e notas em tempo real", 1, 9800})
	AAdd(aBase, {"Painel executivo de vendas", "12 indicadores, mapa de calor e metas", 1, 7200})
	AAdd(aBase, {"Licença de portal do cliente", "Por usuário, 12 meses", 25, 148})
	AAdd(aBase, {"Suporte evolutivo", "Banco de 40 horas, uso em 12 meses", 40, 210})
	AAdd(aBase, {"Treinamento da equipe", "Turmas de até 10 pessoas", 3, 1600})
	AAdd(aBase, {"Migração de histórico", "Clientes, produtos e títulos em aberto", 1, 6500})
	AAdd(aBase, {"Homologação assistida", "Acompanhamento no go-live", 1, 4300})
	AAdd(aBase, {"Documentação técnica", "Manual do usuário e do administrador", 1, 2900})
	// repete o bloco 3 vezes so para a tabela passar de uma pagina
	For nRep := 1 To 3
		For nI := 1 To Len(aBase)
			AAdd(aItem, aBase[nI])
			nTotal += aBase[nI, 3] * aBase[nI, 4]
		Next nI
	Next nRep

	cHtml += '<!DOCTYPE html><html><head><meta charset="windows-1252"><style>'
	cHtml += ' @page { size: A4; margin: 0 } body { margin:0; font-family: Arial, sans-serif; color:#1c2b3a; font-size:11px } .pg { padding: 16mm 16mm 14mm; box-sizing:border-box } .capa { height: 297mm; box-sizing:border-box; padding: 26mm 20mm; color:#fff; background: linear-gradient(160deg,#0b1f3a 0%,#144a7c 55%,#00a8a8 100%); display:flex; flex-direction:column; justify-content:space-between } .capa .tag { font-size:12px; letter-spacing:4px; text-transform:uppercase; opacity:.8 } .capa h1 { font-size:44px; line-height:1.05; margin:10mm 0 6mm; font-weight:bold } .capa h1 span { color:#7ff0e8 } .capa p { font-size:15px; max-width:120mm; opacity:.92; line-height:1.4 } .capa .rod { display:flex; justify-content:space-between; align-items:flex-end; border-top:1px solid rgba(255,255,255,.45); padding-top:6mm; font-size:11px } .capa .num { font-size:24px; font-weight:bold } h2 { font-size:20px; color:#0b3b66; margin:0 0 4mm; padding-bottom:2mm; border-bottom:3px solid #00a8a8 } h3 { font-size:13px; color:#0b3b66; margin:5mm 0 1mm } p { line-height:1.5; margin:0 0 3mm; text-align:justify } .ind { margin: 6mm 0 } .ind div { display:flex; margin:2.2mm 0; font-size:13px } .ind div span { flex:1; border-bottom:1px dotted #90a4ae; margin:0 6px 4px } .ind div b { color:#0b3b66 } .dest { display:flex; gap:5mm; margin:5mm 0 } .dest div { flex:1; border-radius:8px; padding:4mm; color:#fff; background:linear-gradient(135deg,#144a7c,#00a8a8) } .dest b { display:block; font-size:22px } .dest small { opacity:.9 } table.pr { border-collapse:collapse; width:100% } table.pr th { background:#0b3b66; color:#fff; text-align:left; padding:6px 7px; font-size:10px } table.pr td { padding:6px 7px; border-bottom:1px solid #dbe4ee; vertical-align:top } table.pr tr:nth-child(even) td { background:#f3f7fb } table.pr small { color:#607d8b } table.pr tr { break-inside: avoid } td.n, th.n { text-align:right } .total { margin-top:5mm; margin-left:auto; width:75mm; border-radius:8px; background:#0b3b66; color:#fff; padding:4mm 5mm; text-align:right } .total b { font-size:20px; display:block } .ass { display:flex; gap:12mm; margin-top:24mm } .ass div { flex:1; border-top:1px solid #1c2b3a; padding-top:2mm; text-align:center; font-size:10px } .pq { break-before: page } </style>'
	cHtml += '</head><body> <div class="capa"><div class="tag">Proposta comercial</div><div><div class="tag">Papelaria Modelo &middot; TI</div><h1>Transformando<br>'
	cHtml += 'documentos em <span>valor</span></h1><p>'
	cHtml += 'Proposta para modernização dos documentos e relatórios do ERP: do boleto ao painel executivo, tudo gerado direto do sistema, sem servidor extra.</p>'
	cHtml += '</div><div class="rod"><div>Preparada para<br><b>Distribuidora Alfa Ltda</b></div><div style="text-align:right">Proposta<div class="num">'
	cHtml += 'Nº 2026/0481</div>14 de dezembro de 2026</div></div></div> <div class="pg pq"><h2>Sumário</h2><div class="ind"><div><b>1. Contexto e objetivos</b>'
	cHtml += '<span></span>2</div><div><b>2. Escopo e entregáveis</b><span></span>3</div><div><b>3. Investimento</b><span></span>3</div><div><b>'
	cHtml += '4. Prazos e condições</b><span></span>5</div><div><b>5. Aceite</b><span></span>5</div></div> <h2 style="margin-top:12mm">1. Contexto e objetivos</h2>'
	cHtml += ' <p>'
	cHtml += 'A operação gera diariamente centenas de documentos: orçamentos, boletos, notas, extratos e relatórios gerenciais. Hoje cada um deles depende de um layout programado por coordenadas, difícil de manter e impossível de visualizar antes de rodar no sistema.</p>'
	cHtml += ' <p>O objetivo desta proposta é substituir esse modelo por documentos descritos em <b>HTML e CSS</b>'
	cHtml += ', convertidos em PDF dentro do próprio servidor de aplicação. O resultado é um padrão visual único, alterações em minutos e nenhuma dependência de ferramenta externa.</p>'
	cHtml += ' <div class="dest"><div><b>-70%</b><small>tempo para alterar um layout</small></div><div><b>1 dia</b><small>do pedido ao documento novo</small></div>'
	cHtml += '<div><b>0</b><small>programas extras no servidor</small></div></div> <h3>Premissas</h3><p>'
	cHtml += 'Ambiente de homologação disponível, acesso ao dicionário de dados e um responsável do negócio para validar cada documento.</p></div>'
	cHtml += ' <div class="pg pq"><h2>2. Escopo e 3. Investimento</h2><p>'
	cHtml += 'Os itens abaixo compõem o escopo fechado. Valores em reais, sem impostos. A tabela se estende por quantas páginas forem necessárias, repetindo o cabeçalho e sem partir nenhuma linha ao meio.</p>'
	cHtml += ' <table class="pr"><thead><tr><th>Item</th><th class="n">Qtd</th><th class="n">Unitário</th><th class="n">Subtotal</th></tr></thead><tbody>'

	For nI := 1 To Len(aItem)
		cHtml += '<tr><td><b>' + StrZero(nI, 2) + '. ' + U_H2PEsc(aItem[nI, 1]) + '</b><br><small>' + U_H2PEsc(aItem[nI, 2]) + '</small></td>'
		cHtml += '<td class="n">' + cValToChar(aItem[nI, 3]) + '</td><td class="n">R$ ' + H2PPrpVal(aItem[nI, 4]) + '</td><td class="n">R$ ' + H2PPrpVal(aItem[nI, 3] * aItem[nI, 4]) + '</td></tr>'
	Next nI

	cHtml += '</tbody></table><div class="total">Investimento total<b>R$ '
	cHtml += H2PPrpVal(nTotal)
	cHtml += '</b></div></div> <div class="pg pq"><h2>4. Prazos e condições</h2><p>'
	cHtml += 'Início em até 10 dias úteis após o aceite. Entregas semanais em homologação, com validação do responsável do negócio a cada documento. A colocação em produção ocorre em janela combinada, com acompanhamento da equipe durante o primeiro dia.</p>'
	cHtml += '<p>Pagamento em 30% na assinatura, 40% na entrega da homologação e 30% após a colocação em produção. Validade desta proposta: 30 dias.</p>'
	cHtml += ' <h2 style="margin-top:12mm">5. Aceite</h2><p>'
	cHtml += 'Ao assinar abaixo, as partes concordam com o escopo, o investimento e as condições descritas neste documento.</p> <div class="ass"><div>'
	cHtml += 'Papelaria Modelo Ltda<br>Responsável técnico</div><div>Distribuidora Alfa Ltda<br>Representante legal</div></div></div> </body></html>'

	cPdf := jc.h2p.U_JcH2pMem(cHtml, @cErro)
	If .Not. Empty(cErro)
		Return ""
	EndIf

Return U_H2PSalva("ex12_proposta_comercial.pdf", cPdf, @cErro)

//---------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} H2PPrpVal
Valor no formato brasileiro (18.500,00).
@author Julio | juliocbarros339@gmail.com
@since 14/12/2026
/*/
Static Function H2PPrpVal(nVal)

Return AllTrim(Transform(nVal, "@E 9,999,999.99"))
