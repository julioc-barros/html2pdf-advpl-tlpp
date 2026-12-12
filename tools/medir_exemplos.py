"""Mede o tempo dos 7 exemplos do Html2PDF, rodando-os pela rota GET /jc/h2p/exemplo (examples/ex08_rota_de_medicao.tlpp).

Autor: Julio | juliocbarros339@gmail.com - Copyright (c) 2026 - licenca MIT + Commons Clause (veja LICENSE)

Cada exemplo roda 1 vez "a frio" (a primeira chamada) e N vezes "a quente"; o script imprime frio, mediana, minimo e maximo
das quentes, em milissegundos, do tempo medido DENTRO do AppServer (campo "ms"), e a mediana da chamada HTTP inteira.

Variaveis de ambiente:
  H2P_URL   base do REST, ex.: http://127.0.0.1:8080/rest   (use 127.0.0.1 em vez de localhost no Windows: veja docs/06)
  H2P_USER / H2P_PASS   usuario e senha do REST (Basic); ou H2P_AUTH com o cabecalho Authorization pronto
  H2P_REPS  quantas execucoes a quente (padrao 5)
  H2P_TLS   0 para aceitar certificado HTTPS autoassinado (so em ambiente de teste)
"""
import base64, json, os, ssl, statistics as st, sys, time, urllib.error, urllib.request

NOMES = {1: "ex01 Ola, mundo", 2: "ex02 Fatura", 3: "ex03 Etiquetas", 4: "ex04 Relatorio", 5: "ex05 Certificado",
         6: "ex06 Dossie", 7: "ex07 Carne"}


def chamar(caminho):
    base = os.environ.get("H2P_URL", "").rstrip("/")
    if not base:
        sys.exit("Defina H2P_URL (ex.: http://127.0.0.1:8080/rest)")
    auth = os.environ.get("H2P_AUTH")
    if not auth and os.environ.get("H2P_USER"):
        auth = "Basic " + base64.b64encode(("%s:%s" % (os.environ["H2P_USER"], os.environ.get("H2P_PASS", ""))).encode()).decode()
    cab = {"Authorization": auth} if auth else {}
    req = urllib.request.Request(base + caminho, headers=cab)
    t0 = time.perf_counter()
    try:
        ctx = None
        if os.environ.get("H2P_TLS") == "0":
            ctx = ssl.create_default_context()
            ctx.check_hostname = False
            ctx.verify_mode = ssl.CERT_NONE
        with urllib.request.urlopen(req, timeout=180, context=ctx) as r:
            corpo = r.read()
    except urllib.error.HTTPError as e:
        return {"erro": "HTTP %s" % e.code}, 0
    except Exception as e:
        return {"erro": str(e)}, 0
    try:
        return json.loads(corpo), (time.perf_counter() - t0) * 1000
    except ValueError:
        return {"erro": "resposta nao e JSON (rota nao compilada ou sem permissao?)"}, 0


def main():
    reps = max(1, int(os.environ.get("H2P_REPS", "5")))
    print("%-18s %8s %9s %7s %7s %13s" % ("exemplo", "frio ms", "mediana", "min", "max", "HTTP mediana"))
    for n, nome in NOMES.items():
        ms, http = [], []
        for _ in range(reps + 1):
            j, t = chamar("/jc/h2p/exemplo?n=%d" % n)
            if j.get("erro"):
                print("%-18s ERRO: %s" % (nome, j["erro"]))
                break
            if "ms" not in j:
                print("%-18s ERRO: resposta sem o campo ms" % nome)
                break
            ms.append(j["ms"])
            http.append(t)
        else:
            q = ms[1:]
            print("%-18s %8.0f %9.0f %7.0f %7.0f %13.0f" % (nome, ms[0], st.median(q), min(q), max(q), st.median(http[1:])))


if __name__ == "__main__":
    main()
