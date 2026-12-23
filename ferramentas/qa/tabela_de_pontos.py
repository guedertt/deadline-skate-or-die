"""Resume as partidas do medir_pontos.sh.

Uso: python -I ferramentas/qa/tabela_de_pontos.py pontos.jsonl [outras.jsonl ...] [--sugerir] [--guardar]

Para cada fase: mediana dos pontos por robô, de onde eles vêm e a taxa de cada estrela com as metas de hoje
(lidas de dados/fases). DESCONTO é a parte dos pontos do robô que uma pessoa do mesmo nível faria: o robô não
erra como gente, e quanto melhor ele joga, maior é a diferença. --sugerir calcula metas para as taxas de ALVO
(só com a Quebrada); --guardar grava os pontos já descontados em testes/medidas_de_pontos.json, que o teste das metas lê.
"""
import glob
import json
import re
import sys

ROBOS = ("iniciante", "medio", "bom")
# Régua: as duas vitórias do dono, na conta antiga, deram 22% e 100% do que o robô bom fez nas mesmas fases (média geométrica: 47%).
DESCONTO = {"iniciante": 0.85, "medio": 0.7, "bom": 0.47}
# Estrela: (robô, parte das vitórias dele que chega lá).
ALVO = (("iniciante", 0.85), ("medio", 0.55), ("bom", 0.35))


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


def milhar(n):
    return "{:,}".format(int(n)).replace(",", ".")


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    arquivos = [a for a in sys.argv[1:] if not a.startswith("--")]
    partidas = [json.loads(linha) for a in arquivos for linha in open(a, encoding="utf-8")]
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
                taxas = [100 * sum(p["total"] * DESCONTO[robo] >= m for p in g) // len(g) for m in metas.get(fase, [])]
                print("| %d | %s | %d | %s | %s | %s | %s |" % (fase + 1, robo, len(g), milhar(fatia([p.get("ate_o_chefe", 0) for p in g], 0.5)),
                      milhar(fatia([p["total"] for p in g], 0.5)), " | ".join("%d%%" % (100 * soma[f] // tudo) for f in soma),
                      " | ".join("%d%%" % t for t in taxas)))
    if "--sugerir" in sys.argv:
        print("\nMetas para as taxas pedidas:")
        for fase in range(6):
            linha = []
            for robo, taxa in ALVO:
                g = [p["total"] * DESCONTO[robo] for p in partidas if p["fase"] == fase and p["perfil"] == robo and p["dificuldade"] == "quebrada"]
                linha.append(milhar(fatia(g, 1.0 - taxa)) if g else "?")
            print("  fase %d: %s" % (fase + 1, " / ".join(linha)))
    if "--guardar" in sys.argv:
        saida = {}
        for p in partidas:
            saida.setdefault(p["dificuldade"], {}).setdefault(str(p["fase"]), {}).setdefault(p["perfil"], []).append(int(p["total"] * DESCONTO[p["perfil"]]))
        with open("testes/medidas_de_pontos.json", "w", encoding="utf-8", newline="\n") as f:
            json.dump(saida, f, sort_keys=True)
            f.write("\n")


main()
