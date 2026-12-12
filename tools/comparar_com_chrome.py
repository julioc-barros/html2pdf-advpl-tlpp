"""Compara o Html2PDF (ADVPL/TLPP) com o Google Chrome para um ou mais arquivos HTML.

Uso:
    python comparar_com_chrome.py pagina.html [outra.html ...]

Configuracao por variaveis de ambiente (nada de senha dentro do script):
    H2P_URL     endereco do REST, ex.: https://servidor:8080/rest   (o script chama H2P_URL + /jc/h2p/pdf)
    H2P_USER    usuario do REST   |  H2P_PASS  senha do REST   (autenticacao Basic)
    H2P_CHROME  caminho do Chrome (opcional; tenta os lugares comuns)
    H2P_TLS     "0" para aceitar certificado auto-assinado (homologacao)
    H2P_HEADERS cabecalhos extras do seu REST, no formato "Nome:valor;Outro:valor" (opcional)

Saida (pasta ./comparacao): <nome>_chrome.pdf, <nome>_h2p.pdf, <nome>_lado.png e a semelhanca por pagina.

Semelhanca: cada pagina vira uma imagem em tons de cinza (60 dpi), borra-se um pouco (gaussiana 2) e mede-se a
diferenca media absoluta; semelhanca = 1 - 4 x diferenca media. 1,00 = identico; paginas que faltam de um lado valem 0.
E uma medida simples e util para ver regressao, nao uma prova de que "esta igual".

Requisitos: pip install pymupdf pillow numpy
Autor: Julio | juliocbarros339@gmail.com - Copyright (c) 2026 - licenca MIT + Commons Clause (veja LICENSE)
"""
import base64, os, re, shutil, ssl, subprocess, sys, tempfile, time, urllib.request

import numpy as np
import pymupdf
from PIL import Image, ImageDraw, ImageFilter

SAIDA = os.path.join(os.getcwd(), "comparacao")
CANDIDATOS = [
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    "/usr/bin/google-chrome", "/usr/bin/chromium", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
]


def achar_chrome():
    if os.environ.get("H2P_CHROME"):
        return os.environ["H2P_CHROME"]
    for c in CANDIDATOS:
        if os.path.exists(c):
            return c
    sys.exit("Chrome nao encontrado: defina H2P_CHROME")


def chrome_pdf(html, destino):
    texto = open(html, "rb").read().decode("utf-8", "replace")
    if not re.search(r"@page[^{}]*\{[^}]*size\s*:", texto, re.I):
        texto = "<style>@page{size:A4}</style>" + texto      # sem tamanho o Chrome usa Letter; o Html2PDF usa A4
    tmp = os.path.join(SAIDA, "_entrada.html")
    open(tmp, "w", encoding="utf-8").write(texto)
    perfil = tempfile.mkdtemp(prefix="h2pchr_")
    try:
        subprocess.run([achar_chrome(), "--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--user-data-dir=" + perfil,
                        "--virtual-time-budget=3000", "--print-to-pdf=" + destino, "file:///" + tmp.replace("\\", "/")],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=90)
    finally:
        shutil.rmtree(perfil, ignore_errors=True)


def h2p_pdf(html, destino):
    base = os.environ["H2P_URL"].rstrip("/")
    ctx = ssl.create_default_context()
    if os.environ.get("H2P_TLS") == "0":
        ctx.check_hostname, ctx.verify_mode = False, ssl.CERT_NONE
    cred = base64.b64encode(("%s:%s" % (os.environ["H2P_USER"], os.environ["H2P_PASS"])).encode()).decode()
    cab = {"Authorization": "Basic " + cred, "Content-Type": "text/plain; charset=utf-8"}
    for par in filter(None, os.environ.get("H2P_HEADERS", "").split(";")):
        k, _, v = par.partition(":")
        cab[k.strip()] = v.strip()
    req = urllib.request.Request(base + "/jc/h2p/pdf?format=raw&cs=utf8", data=open(html, "rb").read(), method="POST", headers=cab)
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=180, context=ctx) as r:
        open(destino, "wb").write(r.read())
    return time.time() - t0


def pagina(doc, i, dpi=60):
    if i >= len(doc):
        return None
    pm = doc[i].get_pixmap(dpi=dpi, colorspace=pymupdf.csGRAY)
    return Image.frombytes("L", (pm.width, pm.height), pm.samples)


def semelhanca(a, b):
    if a is None or b is None:
        return 0.0
    w, h = min(a.width, b.width), min(a.height, b.height)
    A = np.asarray(a.crop((0, 0, w, h)).filter(ImageFilter.GaussianBlur(2)), float)
    B = np.asarray(b.crop((0, 0, w, h)).filter(ImageFilter.GaussianBlur(2)), float)
    return 1 - float((np.abs(A - B) / 255).mean() * 4)


def lado_a_lado(pc, ph, destino, maximo=3):
    a, b = pymupdf.open(pc), pymupdf.open(ph)
    linhas = []
    for i in range(min(max(len(a), len(b)), maximo)):
        x = pagina(a, i, 70) or Image.new("L", (580, 820), 200)
        y = pagina(b, i, 70) or Image.new("L", (580, 820), 200)
        q = Image.new("L", (x.width + y.width + 20, max(x.height, y.height) + 22), 90)
        q.paste(x, (0, 22)); q.paste(y, (x.width + 20, 22))
        d = ImageDraw.Draw(q)
        d.text((6, 6), "CHROME  pagina %d de %d" % (i + 1, len(a)), fill=255)
        d.text((x.width + 26, 6), "HTML2PDF  pagina %d de %d" % (i + 1, len(b)), fill=255)
        linhas.append(q)
    tudo = Image.new("L", (max(q.width for q in linhas), sum(q.height + 12 for q in linhas)), 40)
    y = 0
    for q in linhas:
        tudo.paste(q, (0, y)); y += q.height + 12
    tudo.save(destino)


def main(arquivos):
    os.makedirs(SAIDA, exist_ok=True)
    for f in arquivos:
        nome = os.path.splitext(os.path.basename(f))[0]
        pc, ph = os.path.join(SAIDA, nome + "_chrome.pdf"), os.path.join(SAIDA, nome + "_h2p.pdf")
        chrome_pdf(f, pc)
        seg = h2p_pdf(f, ph)
        a, b = pymupdf.open(pc), pymupdf.open(ph)
        sims = [semelhanca(pagina(a, i), pagina(b, i)) for i in range(max(len(a), len(b)))]
        lado_a_lado(pc, ph, os.path.join(SAIDA, nome + "_lado.png"))
        print("%-30s paginas chrome/h2p: %d/%d  semelhanca media: %.3f  (h2p: %.1f s)" % (nome, len(a), len(b), sum(sims) / len(sims), seg))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1:])
