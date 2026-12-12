"""Gera src/Pdf/jc.fontedeja.tlpp com as 4 faces da DejaVu Sans em base64 (so Windows-1252, sem hinting).
Uso: python gera_fontedeja.py <pasta com as DejaVuSans*.ttf originais>   (precisa de fonttools: pip install fonttools)
A DejaVu tem licenca livre (Bitstream Vera) que permite embutir e redistribuir.
Autor: Julio | juliocbarros339@gmail.com - licenca MIT + Commons Clause (veja LICENSE)"""
import base64, io, os, sys
from fontTools import subset
from fontTools.ttLib import TTFont

ESP = [8364, 8218, 402, 8222, 8230, 8224, 8225, 710, 8240, 352, 8249, 338, 381, 8216, 8217, 8220, 8221, 8226, 8211, 8212, 732, 8482, 353, 8250, 339, 382, 376]
UNI = list(range(0x20, 0x7F)) + list(range(0xA0, 0x100)) + ESP
FACES = ["DejaVuSans", "DejaVuSans-Bold", "DejaVuSans-Oblique", "DejaVuSans-BoldOblique"]
DESTINO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src", "Pdf", "jc.fontedeja.tlpp")


def reduzir(caminho):
    o = subset.Options()
    o.hinting = False; o.layout_features = []; o.glyph_names = False; o.notdef_outline = True
    o.name_IDs = [0, 1, 2, 3, 4, 5, 6, 13, 14]   # mantem copyright (0), licenca (13) e URL da licenca (14) dentro da propria fonte
    o.drop_tables += ["GSUB", "GPOS", "GDEF", "kern", "DSIG", "gasp", "cvt ", "fpgm", "prep", "MATH", "FFTM"]
    f = TTFont(caminho)
    s = subset.Subsetter(o); s.populate(unicodes=UNI); s.subset(f)
    buf = io.BytesIO(); f.save(buf)
    return buf.getvalue()


def main(pasta):
    corpo = []
    for i, n in enumerate(FACES, 1):
        b64 = base64.b64encode(reduzir(os.path.join(pasta, n + ".ttf"))).decode()
        linhas = [b64[k:k + 1900] for k in range(0, len(b64), 1900)]
        corpo.append((i, n, len(b64), linhas))
    s = []
    s.append('/*\n\tHtml2PDF (ADVPL/TLPP) - conversor de HTML e CSS para PDF 100% em ADVPL/TLPP, sem navegador.\n\tCopyright (c) 2026 Julio | juliocbarros339@gmail.com\n\tLicenca: MIT com Commons Clause (veja o arquivo LICENSE): uso livre, proibido vender.\n\tA fonte DejaVu embutida neste arquivo tem licenca propria: veja THIRD-PARTY-NOTICES.md.\n*/\n')
    s.append('#include "tlpp-core.th"\n\nnamespace jc.h2p\n\n/*\n\tDejaVu Sans (4 faces) EMBUTIDA NO FONTE - conversor HTML -> PDF em ADVPL.\n\n'
             '\tO Chrome do Linux usa a DejaVu Sans para "system-ui". Aqui ela vai dentro do proprio fonte, em base64 (so os caracteres\n'
             '\tWindows-1252, sem hinting: uns 26 KB cada, com os avisos de copyright e licenca da propria fonte mantidos), para nao depender de arquivo no servidor. Gerado por\n'
             '\ttools/gera_fontedeja.py. Licenca da DejaVu: livre (Bitstream Vera), permite embutir e redistribuir; veja THIRD-PARTY-NOTICES.md.\n'
             '\tNao editar a mao.\n*/\n\n')
    s.append('//' + '-' * 111 + '\n/*/{Protheus.doc} FonteDeja\nDados da DejaVu Sans: bytes das 4 faces (1 normal, 2 negrito, 3 italico, 4 negrito italico) e copia deles na pasta\njcfontes do RootPath (o que o HTML pode usar em @font-face).\n@author Julio | juliocbarros339@gmail.com\n@since 11/12/2026\n/*/\n')
    s.append('Class FonteDeja\n\n\tPublic Method New() Constructor\n\tPublic Method Dados( nFace ) As Character\n\tPublic Method Garante() As Logical\n\nEndClass\n\nMethod New() Class FonteDeja\n\nReturn Self\n\n')
    s.append('//' + '-' * 111 + '\n/*/{Protheus.doc} Dados\nBytes do TrueType da face (vazio se nFace invalido).\n/*/\nMethod Dados( nFace ) Class FonteDeja\n\n\tLocal cB64 := ""\n\n\tIf nFace == 1\n\t\tcB64 := JcFdB64a()\n\tElseIf nFace == 2\n\t\tcB64 := JcFdB64b()\n\tElseIf nFace == 3\n\t\tcB64 := JcFdB64c()\n\tElseIf nFace == 4\n\t\tcB64 := JcFdB64d()\n\tEndIf\n\tIf Len(cB64) == 0\n\t\tReturn ""\n\tEndIf\n\nReturn Decode64(cB64)\n\n')
    s.append('//' + '-' * 111 + '\n/*/{Protheus.doc} Garante\nCria a pasta jcfontes no RootPath e grava nela as 4 faces que ainda nao estiverem la (duas threads gravando juntas escrevem o mesmo\nconteudo; o conversor nunca le a copia em disco). Tenta e segue: sem permissao de gravar, o conversor continua funcionando, pois as faces\nvem deste fonte. .T. se as 4 estao na pasta.\n/*/\n'
             'Method Garante() Class FonteDeja\n\n\tLocal aNom := {"DejaVuSans.ttf", "DejaVuSans-Bold.ttf", "DejaVuSans-Oblique.ttf", "DejaVuSans-BoldOblique.ttf"}\n\tLocal nI   := 0\n\tLocal nH   := -1\n\tLocal cArq := ""\n\tLocal cBin := ""\n\tLocal nOk  := 0\n\n'
             '\tMakeDir("/jcfontes")\n\tFor nI := 1 To Len(aNom)\n\t\tcArq := "/jcfontes/" + aNom[nI]\n\t\tnH := FOpen(cArq, 0, , .F.)\n\t\tIf nH >= 0\n\t\t\tFClose(nH)\n\t\t\tnOk++\n\t\t\tLoop\n\t\tEndIf\n\t\tcBin := ::Dados(nI)\n\t\tnH := FCreate(cArq, 0, , .F.)\n\t\tIf nH < 0\n\t\t\tLoop\n\t\tEndIf\n\t\tIf FWrite(nH, cBin) == Len(cBin)\n\t\t\tnOk++\n\t\tEndIf\n\t\tFClose(nH)\n\tNext nI\n\nReturn (nOk == Len(aNom))\n\n')
    for (i, n, tam, linhas), letra in zip([c for c in corpo if c != ""], "abcd"):
        s.append('//' + '-' * 111 + '\n/*/{Protheus.doc} JcFdB64%s\nBase64 do TrueType %s (%d caracteres).\n/*/\nStatic Function JcFdB64%s()\n\n\tLocal cB := ""\n\n' % (letra, n, tam, letra))
        for ln in linhas:
            s.append('\tcB += "%s"\n' % ln)
        s.append('\nReturn cB\n\n')
    texto = "".join(s).replace("\n", "\r\n")
    open(DESTINO, "wb").write(texto.encode("cp1252"))
    print(os.path.abspath(DESTINO), len(texto), "bytes")


if __name__ == "__main__":
    main(sys.argv[1])
