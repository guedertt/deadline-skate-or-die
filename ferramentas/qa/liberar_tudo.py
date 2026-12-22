"""Modo de teste: libera no salvamento todas as peças da garagem (inclusive shapes de personagem),
todos os skatistas e o mapa inteiro (chave "mapa_liberado"). Faz uma cópia antes.
FECHE O JOGO ANTES (aberto, ele sobrescreve o salvamento).
O salvamento fica em %APPDATA%\Godot\app_userdata\DEADLINE- SKATE OR DIE\salvamento.json.
Uso: python -I ferramentas/qa/liberar_tudo.py <pasta_do_projeto> <salvamento.json> <copia.json>"""
import json, os, re, shutil, sys

projeto, salvamento, backup = sys.argv[1], sys.argv[2], sys.argv[3]

def ids(pasta):
    saida = []
    for nome in sorted(os.listdir(pasta)):
        if nome.endswith(".tres"):
            texto = open(os.path.join(pasta, nome), encoding="utf-8").read()
            m = re.search(r'^id = &"([^"]+)"', texto, re.M)
            if m:
                saida.append(m.group(1))
    return saida

shutil.copyfile(salvamento, backup)
dados = json.load(open(salvamento, encoding="utf-8"))
pecas = ids(os.path.join(projeto, "dados", "componentes"))
personagens = ids(os.path.join(projeto, "dados", "personagens"))
for p in pecas:
    if p not in dados.setdefault("pecas", []):
        dados["pecas"].append(p)
for p in personagens:
    if p not in dados.setdefault("personagens", []):
        dados["personagens"].append(p)
dados["mapa_liberado"] = True
with open(salvamento, "w", encoding="utf-8") as f:
    json.dump(dados, f, ensure_ascii=False, indent="\t")
print("peças: %d, skatistas: %d, mapa_liberado: sim" % (len(dados["pecas"]), len(dados["personagens"])))
