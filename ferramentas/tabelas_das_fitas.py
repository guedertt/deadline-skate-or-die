"""
Escreve em documentacao/controles.md (como liberar) e documentacao/sistemas.md (efeito próprio) as tabelas das fitas,
lidas de dados/. Uso, na raiz do projeto, depois de gerar_dados: python -I ferramentas/tabelas_das_fitas.py
Só troca o que está entre <!-- fitas:nome --> e <!-- fim fitas:nome -->.
"""
import os
import re

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CLASSES = {1: "Fácil", 2: "Média", 3: "Difícil", 4: "Especialista", 5: "Lendária", 6: "Maldita"}
TIPOS = {0: "pulo", 1: "aérea", 2: "chão", 3: "grind"}
SETAS = {"C": "↑", "B": "↓", "E": "←", "D": "→", "M": "H"}
A_PE = {"S": "J", "K": "K", "X": "L"}


def ler(pasta):
    saida = []
    for nome in sorted(os.listdir(os.path.join(RAIZ, "dados", pasta))):
        if not nome.endswith(".tres"):
            continue
        with open(os.path.join(RAIZ, "dados", pasta, nome), encoding="utf-8") as arquivo:
            t = arquivo.read()

        def texto(chave):
            m = re.search(r'^%s = &?"((?:[^"\\]|\\.)*)"' % chave, t, re.M)
            return m.group(1) if m else ""

        def numero(chave):
            m = re.search(r"^%s = (-?\d+)" % chave, t, re.M)
            return int(m.group(1)) if m else 0
        seq = re.search(r"^sequencia = PackedStringArray\((.*)\)", t, re.M)
        saida.append({"id": texto("id"), "nome": texto("nome"), "descricao": texto("descricao"), "forma": texto("forma"), "como": texto("como"),
                      "efeito": texto("efeito_texto"), "personagem": texto("personagem"), "classe": numero("classe"), "tipo": numero("tipo"),
                      "vezes": int((re.search(r'"meta": (\d+)', t) or [0, 0])[1]),
                      "sequencia": re.findall(r'"([^"]+)"', seq.group(1)) if seq else []})
    return saida


def como(f, conquistas):
    que, _, onde = f["forma"].partition(":")
    dono = f["personagem"].capitalize()
    if que == "inicial":
        return "desde o início"
    if que == "skatista":
        return "**só de quem é: %s**" % dono
    if que == "conquista":
        c = conquistas[onde]
        return "%sconquista **%s** (%s)" % (dono + " · " if dono else "", c["nome"], c["descricao"].split(" Libera ")[0].rstrip("."))
    if que == "desafio":
        frase = f["como"].rstrip(".")
        return "desafio: " + (frase if re.search(r"Acerte \d+", frase) else "%s, %d vezes" % (frase, f["vezes"]))
    return {"fita": "fita escondida: ", "bonus": "pista bônus: ", "chefe": "chefe: "}[que] + f["como"].rstrip(".")


def trocar(arquivo, nome, novo):
    caminho = os.path.join(RAIZ, "documentacao", arquivo)
    with open(caminho, encoding="utf-8") as a:
        t = a.read()
    de, ate = "<!-- fitas:%s -->\n" % nome, "<!-- fim fitas:%s -->" % nome
    i, j = t.index(de) + len(de), t.index(ate)
    with open(caminho, "w", encoding="utf-8", newline="\n") as a:
        a.write(t[:i] + novo + "\n" + t[j:])


def main():
    conquistas = {c["id"]: c for c in ler("conquistas")}
    manobras = sorted(ler("manobras"), key=lambda m: (m["classe"], m["nome"]))
    golpes = sorted(ler("golpes"), key=lambda g: (g["classe"], len(g["sequencia"]), g["nome"]))
    linhas = ["| Classe | Manobra | Sequência | Tipo | Como liberar |", "|---|---|---|---|---|"]
    for m in manobras:
        seq = "P" if m["tipo"] == 0 else " ".join(SETAS.get(s, s) for s in m["sequencia"])
        linhas.append("| %d · %s | %s | %s | %s | %s |" % (m["classe"], CLASSES[m["classe"]], m["nome"], seq, TIPOS[m["tipo"]], como(m, conquistas)))
    trocar("controles.md", "manobras", "\n".join(linhas))
    linhas = ["| Golpe | Comando | Como liberar |", "|---|---|---|"]
    for g in golpes:
        linhas.append("| %s | %s | %s |" % (g["nome"], " ".join(A_PE.get(s, SETAS.get(s, s)) for s in g["sequencia"]), como(g, conquistas)))
    trocar("controles.md", "golpes", "\n".join(linhas))
    linhas = ["| Fita | Só dela |", "|---|---|"]
    for f in manobras + golpes:
        linhas.append("| %s | %s |" % (f["nome"], f["efeito"]))
    trocar("sistemas.md", "efeitos", "\n".join(linhas))
    print("Tabelas das fitas escritas.")


main()
