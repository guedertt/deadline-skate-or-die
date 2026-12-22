"""Gera dados/loja/*.tres: os sete estados da loja (um por fase vencida, somando aos anteriores).

Uso (na raiz do projeto): python -I ferramentas/gerar_dados_da_loja.py
"""
import os

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "dados", "loja")

# id, fase vencida, hora do céu, zumbis na rua, estrago do cartaz, o que o dono faz, falha do letreiro,
# tinta do céu (r, g, b, força), segundos entre trens, segundos entre sirenes, para onde a turma olha na novidade
ESTADOS = [
    ("comeco", "", 0.6, 2, 0, "cochila", 0.0, (0, 0, 0, 0), 0, 0, (0, 1.3, -5)),
    ("pista_velha", "pista_velha", 0.62, 4, 0, "varre", 0.0, (0, 0, 0, 0), 0, 0, (-2.6, 1.4, -4.6)),
    ("pizzaria", "pizzaria", 0.68, 5, 1, "cochila", 0.35, (0, 0, 0, 0), 0, 0, (2.2, 0.5, -3.0)),
    ("metro", "metro", 0.75, 6, 1, "segura", 0.35, (0, 0, 0, 0), 40, 0, (3.4, 3.2, -1.6)),
    ("glub_park", "glub_park", 0.85, 6, 2, "cochila", 0.35, (0.1, 0.24, 0.1, 0.18), 40, 0, (0, 3.2, -1.6)),
    ("usina", "usina", 0.95, 7, 3, "mascara", 0.5, (0.22, 0.62, 0.12, 0.55), 40, 26, (-3.4, 1.9, -5)),
    ("marco_zero", "marco_zero", 1.9, 0, 3, "cafe", 0.0, (0, 0, 0, 0), 40, 0, (-3.4, 2.4, -5)),
]


def num(v):
    return repr(float(v))


def main():
    os.makedirs(RAIZ, exist_ok=True)
    for i, (ident, fase, hora, zumbis, cartaz, dono, falha, tinta, trem, sirene, olhar) in enumerate(ESTADOS):
        linhas = [
            '[gd_resource type="Resource" script_class="DadosDaLoja" format=3]', "",
            '[ext_resource type="Script" path="res://scripts/interfaces/loja/dados_da_loja.gd" id="1"]', "", "[resource]",
            'script = ExtResource("1")', 'id = &"%s"' % ident, "indice = %d" % i, 'fase = &"%s"' % fase,
            "hora = %s" % num(hora), "zumbis = %d" % zumbis, "estrago_do_cartaz = %d" % cartaz, 'dono = "%s"' % dono,
            "falha_do_letreiro = %s" % num(falha), "tinta_do_ceu = Color(%s)" % ", ".join(num(c) for c in tinta),
            "espera_do_trem = %s" % num(trem), "espera_da_sirene = %s" % num(sirene),
            "novidade = Vector3(%s)" % ", ".join(num(c) for c in olhar), ""]
        with open(os.path.join(RAIZ, "%02d_%s.tres" % (i, ident)), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(linhas))
    print("%d estados da loja" % len(ESTADOS))


main()
