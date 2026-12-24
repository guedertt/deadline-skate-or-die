"""Monta documentacao/CONTEXTO_COMPLETO.md: um arquivo só, com tudo o que o jogo tem.

Uso (na raiz do projeto): python -I ferramentas/gerar_contexto.py [--conferir]

Junta três fontes e não guarda texto próprio além da abertura, para nada ficar diferente em dois lugares:
  - o catálogo, lido de dados/**/*.tres (números e listas do jogo de verdade);
  - documentacao/prompt_para_outra_ia.md (o jogo explicado e as regras);
  - documentacao/decisoes_e_ideias.md (o porquê, o que foi recusado e as ideias).
--conferir não grava: só avisa (saída 1) se o arquivo está desatualizado.
"""
import glob
import os
import re
import sys

SAIDA = "documentacao/CONTEXTO_COMPLETO.md"
CLASSES = {1: "Fácil", 2: "Média", 3: "Difícil", 4: "Especialista", 5: "Lendária", 6: "Maldita"}
TOKENS = {"C": "↑", "B": "↓", "E": "←", "D": "→", "F": "Flip", "G": "Giro", "R": "Grind", "P": "Pulo", "M": "Maldita", "S": "Soco", "K": "Chute", "H": "Shape"}
RARIDADES = ["Comum", "Raro", "Épico", "Lendário", "Maldito"]
RARIDADES_DE_CARTA = {0: "comum", 1: "comum", 2: "rara", 3: "épica", 4: "lendária"}
TIPOS = {"deck": "Shapes", "trucks": "Trucks", "rodas": "Rodas", "rolamentos": "Rolamentos", "lixa": "Lixas (só visuais)"}


def valor(texto):
    """O pedaço de .tres que interessa: número, texto, lista de textos e dicionário simples."""
    t = texto.strip()
    if t.startswith('&"') or t.startswith('"'):
        return t.lstrip("&").strip('"').replace('\\"', '"').replace("\\n", " ")
    if t in ("true", "false"):
        return t == "true"
    m = re.match(r"Packed(String|Int32|Float32|Vector2)Array\((.*)\)$", t, re.S)
    if m:
        return re.findall(r'"((?:[^"\\]|\\.)*)"', m.group(2)) if m.group(1) == "String" else [float(n) for n in m.group(2).split(",") if n.strip()]
    try:
        return float(t) if "." in t or "e" in t else int(t)
    except ValueError:
        return t


def ler(pasta):
    itens = []
    for caminho in sorted(glob.glob("dados/%s/*.tres" % pasta)):
        texto = open(caminho, encoding="utf-8").read()
        texto = texto[texto.index("[resource]"):]
        d = {"id": os.path.splitext(os.path.basename(caminho))[0]}
        for m in re.finditer(r"^(\w+) = (.*?)(?=^\w+ = |\Z)", texto, re.M | re.S):
            d[m.group(1)] = valor(m.group(2))
        itens.append(d)
    return itens


def numero(n, casas=2):
    if not isinstance(n, (int, float)):
        return str(n)
    if float(n) == int(n):
        return "{:,}".format(int(n)).replace(",", ".")
    return ("%.*f" % (casas, n)).rstrip("0").rstrip(".").replace(".", ",")


def tabela(titulos, linhas):
    limpa = lambda c: str(c).replace("|", "/").replace("\n", " ")
    return "\n".join(["| " + " | ".join(titulos) + " |", "|" + "---|" * len(titulos)] + ["| " + " | ".join(limpa(c) for c in l) + " |" for l in linhas]) + "\n"


def teclas(sequencia, chute="K"):
    nomes = dict(TOKENS)
    return " ".join(nomes.get(t, t) for t in sequencia or [])


ACENTOS = {"maxima": "máxima", "maximo": "máximo", "aceleracao": "aceleração", "eficiencia": "eficiência", "critico": "crítico", "aereo": "aéreo", "reducao": "redução",
           "vomito": "vômito", "esfregoes_vivos": "esfregões vivos", "sequencia": "sequência", "bote_da_grade": "bote da grade", "vagao_sem_fim": "vagão sem fim", "geiser": "gêiser de Glub", "puxao": "puxão", "copia": "cópia da manobra", "divisao": "divisão", "poca": "poça", "toxica": "tóxica", "destrocos": "destroços", "aderencia": "aderência", "raio impacto mult": "raio do impacto",
           "mult dano": "dano", "dano a pe": "dano a pé", "raio coleta": "raio de coleta", "janela combo": "janela de combo", "chance drop extra": "chance de item extra"}


def bonito(nome):
    texto = nome.replace("_", " ")
    for feio, certo in ACENTOS.items():
        texto = re.sub(r"\b%s\b" % feio, certo, texto)
    return texto


def atributos(texto):
    pares = re.findall(r'"(\w+)": (-?[\d.]+)', texto if isinstance(texto, str) else "")
    return ", ".join("%s %s%s" % (bonito(c), "+" if float(v) >= 0 else "−", numero(abs(float(v)))) for c, v in pares) or "—"


def catalogo():
    manobras, golpes, melhorias = ler("manobras"), ler("golpes"), ler("melhorias")
    conquistas, pecas, pessoas = ler("conquistas"), ler("componentes"), ler("personagens")
    fases, chefes, inimigos = ler("fases"), ler("chefes"), ler("inimigos")
    combos, oficina, dificuldades = ler("combos"), ler("melhorias_permanentes"), ler("dificuldades")
    nome = {}
    for lista in (manobras, golpes, melhorias, conquistas, pecas, pessoas, chefes, inimigos, fases):
        for d in lista:
            nome.setdefault(d["id"], d.get("nome", d["id"]))

    def premio(texto):
        tipo, _, alvo = texto.partition(":")
        if tipo == "latinhas":
            return numero(int(alvo)) + " latinhas"
        return nome.get(alvo, alvo or tipo)

    s = ["Tirado dos arquivos de `dados/`: é o que o jogo usa. Se um número de outra seção for diferente, vale o daqui.\n"]
    s.append("### Manobras (%d)\n" % len(manobras))
    s.append("Direções e botões na ordem em que se aperta.\n")
    s.append(tabela(["Classe", "Manobra", "Como sai", "Pontos", "Só de", "O que é"], [
        (CLASSES.get(d.get("classe", 1)), d["nome"], teclas(d.get("sequencia")), numero(d.get("pontos", 0)), nome.get(d.get("personagem", ""), "") or "—", d.get("descricao", ""))
        for d in sorted(manobras, key=lambda d: (d.get("classe", 1), d.get("pontos", 0)))]))
    s.append("### Combos especiais (%d)\n" % len(combos))
    s.append(tabela(["Combo", "Manobras", "Dano", "Pontos", "O que faz"], [
        (d["nome"], " → ".join(nome.get(m, m) for m in d.get("sequencia") or []) or "%s manobras no mesmo combo" % d.get("contagem_minima"),
         "×" + numero(d.get("multiplicador_dano", 1)), numero(d.get("bonus_pontos", 0)), d.get("descricao", "")) for d in combos]))
    s.append("### Golpes a pé (%d)\n" % len(golpes))
    s.append(tabela(["Golpe", "Dano-base", "Pontos", "Só de", "Como sai e o que faz"], [
        (d["nome"], numero(d.get("dano", 1)), numero(d.get("pontos", 0)), nome.get(d.get("personagem", ""), "") or "—", d.get("descricao", "")) for d in sorted(golpes, key=lambda d: d.get("dano", 1))]))
    s.append("### Skatistas (%d)\n" % len(pessoas))
    for d in pessoas:
        como = "liberado desde o começo" if d.get("inicial") else "conquista %s ou %s latinhas" % (nome.get(d.get("conquista", ""), "—"), numero(d.get("preco", 0)))
        s.append("- **%s**, %s: \"%s\" %s Atributos: %s. Passiva **%s**: %s Exclusivo: %s. Poder: %s. Como libera: %s." % (
            d["nome"], d.get("estilo", ""), d.get("frase", ""), d.get("descricao", ""), atributos(d.get("atributos")), d.get("nome_passiva", ""), d.get("descricao_passiva", ""),
            nome.get(d.get("exclusivo", ""), "—"), nome.get(d.get("poder", ""), "—"), como))
    s.append("")
    comuns = [d for d in melhorias if not d["id"].startswith(("poder_", "fusao_"))]
    for titulo, grupo in (("Melhorias de carta", comuns), ("Poderes", [d for d in melhorias if d["id"].startswith("poder_")]), ("Fusões", [d for d in melhorias if d["id"].startswith("fusao_")])):
        s.append("### %s (%d)\n" % (titulo, len(grupo)))
        linhas = []
        for d in grupo:
            marcos = re.findall(r'"nivel": (\d+).*?"nome": "([^"]*)", "texto": "([^"]*)"', d.get("marcos", "") if isinstance(d.get("marcos"), str) else "")
            extra = "; ".join("nível %s, **%s**: %s" % m for m in marcos)
            if d.get("evolucao_de"):
                extra = "nasce de " + " + ".join(nome.get(i, i) for i in d["evolucao_de"])
            linhas.append((d["nome"], d.get("nivel_maximo", 1), d.get("descricao", ""), extra or "—"))
        s.append(tabela(["Nome", "Nível máximo", "O que faz", "Origem" if titulo == "Fusões" else "Marcos"], linhas))
    s.append("### Inimigos (%d)\n" % len(inimigos))
    s.append(tabela(["Tipo", "Vida", "Velocidade", "Dano", "XP", "Pontos", "Como é"], [
        (d["nome"], numero(d.get("vida", 0)), numero(d.get("velocidade", 0)), numero(d.get("dano", 0)), d.get("xp", 1), numero(d.get("pontos", 0)), d.get("descricao", "")) for d in sorted(inimigos, key=lambda d: d.get("vida", 0))]))
    s.append("### Chefes e minichefes (%d)\n" % len(chefes))
    s.append("Vida antes dos multiplicadores de fase, dificuldade e ciclo.\n")
    def formas(d):
        achadas = re.findall(r'"nome": "([^"]*)".*?"ataques": PackedStringArray\(([^)]*)\)', str(d.get("formas", "")))
        return "<br>".join("**%s**: %s" % (n, ", ".join(bonito(a.strip(' "')) for a in lista.split(","))) for n, lista in achadas)
    s.append(tabela(["Nome", "Papel", "Vida", "Formas e golpes", "Como é"], [
        (d["nome"], "minichefe" if d.get("eh_mini") else "chefe", numero(d.get("vida", 0)), formas(d), d.get("descricao", ""))
        for d in sorted(chefes, key=lambda d: (not d.get("eh_mini"), d.get("vida", 0)))]))
    s.append("### Fases (%d)\n" % len(fases))
    s.append(tabela(["#", "Fase", "Relógio", "Minichefe", "Chefe", "Metas de estrelas", "Como é"], [
        (i + 1, d["nome"], "%d:%02d" % divmod(int(d.get("duracao", 0)), 60), ", ".join(nome.get(m, m) for m in d.get("minichefes") or []), nome.get(d.get("chefe", ""), "—"),
         " / ".join(numero(n) for n in d.get("metas_de_pontos") or [15000, 40000, 80000]), d.get("descricao", "")) for i, d in enumerate(fases)]))
    s.append("### Dificuldades (%d)\n" % len(dificuldades))
    s.append(tabela(["Nome", "Frase", "Zumbis", "Vida", "Dano", "Latinhas"], [
        (d["nome"], d.get("frase", ""), *("×" + numero(d.get(c, 1.0)) for c in ("mult_quantidade", "mult_vida", "mult_dano", "mult_latinhas"))) for d in sorted(dificuldades, key=lambda d: d.get("indice", 0))]))
    s.append("### Garagem (%d peças)\n" % len(pecas))
    for tipo, titulo in TIPOS.items():
        grupo = sorted((d for d in pecas if d.get("tipo", "deck") == tipo), key=lambda d: (d.get("raridade", 0), d.get("preco", 0)))
        linhas = []
        for d in grupo:
            onde = d.get("obtencao", "")
            quem, _, alvo = onde.partition(":")
            if quem == "chefe":
                como = "cai do chefe " + nome.get(alvo, alvo)
            elif quem in ("segredo", "conquista", "desafio"):
                como = quem + ": " + nome.get(alvo, alvo.replace("_", " "))
            else:
                como = numero(d["preco"]) + " latinhas" if d.get("preco") else (d.get("dica") or "desde o começo")
            linhas.append((d["nome"], RARIDADES[d.get("raridade", 0)], como, atributos(d.get("atributos")), (d.get("efeito") or "").replace("_", " ") or "—", (d.get("conjunto") or "").replace("_", " ") or "—", d.get("descricao", "")))
        s.append("#### %s (%d)\n" % (titulo, len(grupo)))
        s.append(tabela(["Peça", "Raridade", "Como consegue", "Atributos", "Efeito", "Conjunto", "Como é"], linhas))
    s.append("### Oficina (%d melhorias permanentes)\n" % len(oficina))
    s.append(tabela(["Melhoria", "Níveis", "Custo inicial", "Aumenta por nível", "Estrelas pedidas", "O que faz"], [
        (d["nome"], d.get("nivel_maximo", 1), numero(d.get("custo_base", 0)), numero(d.get("custo_incremento", 0)), d.get("estrelas_necessarias", 0), d.get("descricao", "")) for d in oficina]))
    s.append("### Conquistas (%d)\n" % len(conquistas))
    s.append(tabela(["Conquista", "Como se faz", "O que libera"], [
        (d["nome"], d.get("descricao", ""), ", ".join(premio(r) for r in d.get("recompensas") or []) or "—") for d in sorted(conquistas, key=lambda d: d.get("ordem", 0))]))
    return "\n".join(s)


def rebaixar(texto):
    """Um # a mais em cada título, para caber dentro deste documento."""
    return re.sub(r"^(#+ )", r"#\1", texto, flags=re.M)


def montar():
    versao = re.search(r'config/version="([^"]+)"', open("project.godot", encoding="utf-8").read()).group(1)
    prompt = open("documentacao/prompt_para_outra_ia.md", encoding="utf-8").read().split("\n---\n", 1)[1].strip()
    decisoes = open("documentacao/decisoes_e_ideias.md", encoding="utf-8").read().split("\n", 1)[1].strip()
    abertura = """# DEADLINE: SKATE OR DIE — contexto completo (versão %s)

Tudo o que o jogo tem, as regras, as decisões e as ideias, num arquivo só. **Arquivo gerado**: não edite aqui. Mude a fonte e rode
`python -I ferramentas/gerar_contexto.py`.

## Comece por aqui (pessoa ou IA, em qualquer computador)

1. Instale o **Godot 4.8 estável** (não a versão .NET) e clone o repositório.
2. Leia o `CLAUDE.md` da raiz (regras e comandos) e este arquivo.
3. Rode `--import` uma vez e depois `ferramentas/qa/testes.sh`. Só mude alguma coisa se a base estiver com 0 falhas.
4. Veja o fim de `documentacao/historico.md` e o último `PROGRESSO.md` para saber onde o trabalho parou.
5. Antes de propor algo, confira "O que ele já recusou", na Parte 3.

O salvamento fica fora do repositório e **não** vai junto para outro computador: copie `salvamento.json` e `configuracoes.cfg` da pasta de dados do
Godot, com o jogo fechado, se quiser levar o progresso.

### Para duas IAs não divergirem

- **Uma fonte por assunto.** Número e lista: `dados/`. Como o sistema funciona: `documentacao/sistemas.md`. Porquê e ideias: `documentacao/decisoes_e_ideias.md`.
  Regras de trabalho: `CLAUDE.md`.
- Se as fontes discordarem: dados do jogo, depois a decisão mais nova, depois o pedido antigo. Conserte a que ficou velha.
- Conteúdo se muda no gerador (`ferramentas/gerar_dados.py` e, em seguida, `gerar_dados_v4.py`), não só no `.tres`.
- Decisão nova do dono entra em `decisoes_e_ideias.md` no mesmo commit. Ideia de IA só entra marcada como sugestão não aprovada.
- `git pull` antes de começar e `git push` ao terminar: dois computadores nunca trabalham no mesmo ramo ao mesmo tempo sem juntar.

### Onde está cada coisa

| Arquivo | O que tem |
|---|---|
| `CLAUDE.md` | regras do dono, comandos, armadilhas, estado atual |
| `documentacao/sistemas.md` | cada sistema por dentro, com os arquivos |
| `documentacao/arquitetura.md` | autoloads, fluxo de cenas, pastas, desempenho |
| `documentacao/historico.md` | o que mudou em cada versão |
| `documentacao/controles.md` · `instalacao.md` | teclas · instalar e exportar |
| `documentacao/tabela_de_forca.md` · `tabela_de_pontos.md` | medições de força e de pontos |
| `documentacao/relatorio_de_testes.md` | resultado dos testes |
| `documentacao/pedidos_do_dono/`, `prompts_v6/`, `prompts_v6_1/` | os pedidos na íntegra e o andamento |

# Parte 1 — O jogo explicado e as regras

""" % versao
    return abertura + rebaixar(prompt) + "\n\n# Parte 2 — Catálogo do que existe\n\n" + catalogo().strip() + "\n\n# Parte 3 — Decisões e ideias\n\n" + rebaixar(decisoes) + "\n"


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    novo = montar()
    if "--conferir" in sys.argv:
        atual = open(SAIDA, encoding="utf-8").read() if os.path.exists(SAIDA) else ""
        print("em dia" if atual == novo else "DESATUALIZADO: rode python -I ferramentas/gerar_contexto.py")
        sys.exit(0 if atual == novo else 1)
    with open(SAIDA, "w", encoding="utf-8", newline="\n") as f:
        f.write(novo)
    print("%s: %d linhas" % (SAIDA, novo.count("\n")))


main()
