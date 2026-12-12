/*
	Html2PDF (ADVPL/TLPP) - conversor de HTML e CSS para PDF 100% em ADVPL/TLPP, sem navegador.
	Copyright (c) 2026 Julio | juliocbarros339@gmail.com
	Licenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.
*/
/*
	jc.h2p.ch - estruturas do conversor HTML -> PDF em ADVPL/TLPP (namespace jc.h2p).
	@author Julio | juliocbarros339@gmail.com
*/

// No do DOM (array): tag em minusculo ("" = no de texto; "#root" = raiz)
#define ND_TAG 1
#define ND_TXT 2
#define ND_ATT 3
#define ND_KID 4
#define ND_DEC 5
#define ND_CS  6
#define ND_BOX 7
#define ND_SIG 8
#define ND_SIZE 8

// Seletor composto (array): combinador com o anterior, tag, id, classes, atributos, pseudos
#define CP_COMB 1
#define CP_TAG  2
#define CP_ID   3
#define CP_CLS  4
#define CP_ATT  5
#define CP_PSE  6

// Regra de CSS (array): seletores {aCompostos, nSpec}, declaracoes, ordem, origem (0 UA, 1 autor)
#define RL_SEL 1
#define RL_DEC 2
#define RL_ORD 3
#define RL_ORI 4

// Declaracao (array): propriedade, valor, importante
#define DC_PRO 1
#define DC_VAL 2
#define DC_IMP 3

// Atomo de linha (array): tipo 1 palavra, 2 espaco, 3 quebra de linha, 4 imagem/atomico, 5 abre e 6 fecha caixa inline
#define AT_KIND 1
#define AT_TXT  2
#define AT_W    3
#define AT_FACE 4
#define AT_H    5
#define AT_PT   6
#define AT_CLR  7
#define AT_DEC  8
#define AT_LH   9
#define AT_ASC  10
#define AT_DSC  11
#define AT_EXT  12
#define AT_DR   13
#define AT_SZ   13

// Operacao de desenho (array): 1 tipo; 2 x; 3 y (topo, ou linha de base no texto); depois depende do tipo
//   R retangulo:  {"R", x, y, w, h, cor}
//   F retangulo pintado depois das bordas (fundo de span deslocado), mesmo formato do R; J = imagem I dentro dele
//   L segmento:   {"L", x1, y1, x2, y2, espessura, cor, estilo}
//   T texto:      {"T", x, yBase, largura, face, alturaTFont, cor, decoracao, texto}
//   I imagem:     {"I", x, y, w, h, origem}
#define OP_TYP 1
#define OP_X   2
#define OP_Y   3

// Margens/bordas/preenchimentos: {topo, direita, baixo, esquerda} de cada
#define ED_PT 1
#define ED_PR 2
#define ED_PB 3
#define ED_PL 4
#define ED_BT 5
#define ED_BR 6
#define ED_BB 7
#define ED_BL 8

// Celula de tabela (array)
#define CL_NO   1
#define CL_ROW  2
#define CL_COL  3
#define CL_RS   4
#define CL_CS   5
#define CL_MIN  6
#define CL_MAX  7
#define CL_PW   8
#define CL_H    9
#define CL_DE   10
#define CL_ATE  11
#define CL_X    12
#define CL_Y    13
#define CL_W    14
#define CL_FH   15
#define CL_SIZE 15

// Item de flexbox (array)
#define FX_NO   1
#define FX_CS   2
#define FX_M    3
#define FX_E    4
#define FX_BASE 5
#define FX_MIN  6
#define FX_MAX  7
#define FX_GROW 8
#define FX_SHR  9
#define FX_MAIN 10
#define FX_FROZ 11
#define FX_CRS  12
#define FX_RES  13
#define FX_ORD  14
#define FX_SEQ  15
#define FX_AT   16
#define FX_AB   17
#define FX_MG   18
#define FX_TMP  19
#define FX_BH   20
#define FX_SIZE 20

// Item de grid (array)
#define GI_NO   1
#define GI_CS   2
#define GI_M    3
#define GI_E    4
#define GI_R    5
#define GI_C    6
#define GI_RS   7
#define GI_CSP  8
#define GI_RES  9
#define GI_BW   10
#define GI_BH   11
#define GI_MIN  12
#define GI_MAX  13
#define GI_AX   14
#define GI_AY   15
#define GI_SIZE 15

// Trilha de grid (array): tipo/valor minimo, tipo/valor maximo, base, limite, tamanho final
#define TK_KMIN 1
#define TK_VMIN 2
#define TK_KMAX 3
#define TK_VMAX 4
#define TK_BASE 5
#define TK_LIM  6
#define TK_SIZE 7
#define TK_CMIN 8
#define TK_CMAX 9
#define TK_SZ   9
