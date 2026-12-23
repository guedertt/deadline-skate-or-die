"""Resume as partidas do medir_pontos.sh.

Uso: python -I ferramentas/qa/tabela_de_pontos.py pontos.jsonl [desconto]

Para cada fase: mediana dos pontos por robô, de onde eles vêm e a taxa de cada estrela com as metas de hoje
(lidas de dados/fases). "desconto" (0 a 1) é a parte dos pontos do robô que uma pessoa faria.
"""
import glob
import json
import re
import sys

ROBOS = ("iniciante", "medio", "bom")


def fatia(valores, parte):
    v = sorted(valores)
    return v[min(int(len(v) * parte), len(v) - 1)]


def metas_de_hoje():
    metas = {}
    for caminho in glob.glob("dados/fases/*.tres"):
        texto = open(caminho, encoding="utf-8").read()
        achou = re.search(r"metas_de_pontos = PackedInt32Array\(([^)]*)\)", texto)
        indice = re.search(r"^indice = (\d+)", texto, re.M)
        if achou:
            metas[int(indice.group(1)) if indice else 0] = [int(n) for n in achou.group(1).split(",")]
    return metas


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    partidas = [json.loads(linha) for linha in open(sys.argv[1], encoding="utf-8")]
    desconto = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0
    metas = metas_de_hoje()
    for dificuldade in sorted({p["dificuldade"] for p in partidas}):
        print("\n### %s\n" % dificuldade)
        print("| Fase | Robô | Partidas | Até o chefe | Com o Sufoco | Abate | Manobra | Corrimão | Extras | 1★ | 2★ | 3★ |")
        print("|---|---|---|---|---|---|---|---|---|---|---|---|")
        for fase in range(6):
            for robo in ROBOS:
                g = [p for p in partidas if p["fase"] == fase and p["perfil"] == robo and p["dificuldade"] == dificuldade]
                if not g:
                    continue
                soma = {f: sum(p["fontes"][f] for p in g) for f in ("abates", "manobras", "corrimao", "extras")}
                tudo = max(sum(soma.values()), 1)
                taxas = [100 * sum(p["total"] * desconto >= m for p in g) // len(g) for m in metas.get(fase, [])]
                milhar = lambda n: "{:,}".format(int(n)).replace(",", ".")
                print("| %d | %s | %d | %s | %s | %s | %s |" % (fase + 1, robo, len(g), milhar(fatia([p.get("ate_o_chefe", 0) for p in g], 0.5)),
                      milhar(fatia([p["total"] for p in g], 0.5)), " | ".join("%d%%" % (100 * soma[f] // tudo) for f in soma),
                      " | ".join("%d%%" % t for t in taxas)))


main()
