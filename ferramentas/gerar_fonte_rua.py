"""Gera a fonte original "Rua Bode" (recursos/fontes/rua_bode.ttf).

Letreiro de rua pintado a pincel chato: letras largas e pesadas, só maiúsculas, cada traço
feito com uma "pena" retangular inclinada. A pena deixa as pontas cortadas em ângulo, engrossa
e afina o traço conforme a direção e forma quinas chanfradas nas curvas. Alguns traços
terminam afinando (marcados com "afina"), como pincelada que perde tinta.

Cada segmento vira o fecho convexo da pena no início e no fim (soma de Minkowski de um
segmento com um retângulo), e o TrueType une as sobreposições (regra não-zero).
Minúsculas usam os mesmos glifos das maiúsculas.

Uso: python ferramentas/gerar_fonte_rua.py
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_fonte_pixo import escrever_ttf  # noqa: E402

UNIDADE = 80            # unidades da fonte por unidade da grade
PENA_LARGURA = 2.75     # comprimento da pena (grade)
PENA_ESPESSURA = 0.8     # espessura da pena (grade)
PENA_ANGULO = 38.0      # inclinação da pena (graus, a partir da horizontal)
AFINAR = 0.28           # fração da pena na ponta de um traço que afina
MARGEM = 45             # espaço à esquerda de cada glifo (unidades da fonte)
ESPACO_ENTRE = 55       # espaço à direita
ASCENDENTE = 1180
DESCENDENTE = -300

A = "afina"  # marcador: o último ponto do traço afina

# --- Desenho dos glifos (grade: x 0..6, y 0..10) --------------------------------------------
G = {
    "A": [[(0, -0.2), (0, 6.6), (2.4, 10), (6, 10), (6, -0.2)], [(0, 4.2), (6, 4.2)]],
    "B": [[(0, 0), (0, 10), (4.8, 10), (6, 8.8), (6, 6.4), (4.7, 5.2), (0, 5.2)],
          [(4.7, 5.2), (6, 4), (6, 1.2), (4.8, 0), (0, 0)]],
    "C": [[(6, 8.6), (6, 10), (1.3, 10), (0, 8.7), (0, 1.3), (1.3, 0), (6, 0), (6, 1.4)]],
    "D": [[(0, 0), (0, 10), (4, 10), (6, 8), (6, 2), (4, 0), (0, 0)]],
    "E": [[(6.2, 10), (0, 10), (0, 0), (6.2, 0)], [(0, 5.1), (4.6, 5.1)]],
    "F": [[(6.2, 10), (0, 10), (0, -0.3)], [(0, 5.1), (4.6, 5.1)]],
    "G": [[(6, 10), (1.3, 10), (0, 8.7), (0, 1.3), (1.3, 0), (6, 0), (6, 4.8), (3.2, 4.8)]],
    "H": [[(0, -0.3), (0, 10.3)], [(6, -0.3), (6, 10.3)], [(0, 5), (6, 5)]],
    "I": [[(0, -0.3), (0, 10.3)]],
    "J": [[(2.6, 10), (6, 10), (6, 1.3), (4.7, 0), (1.3, 0), (0, 1.3), (0, 3.2)]],
    "K": [[(0, -0.3), (0, 10.3)], [A, (0.8, 4.4), (6.4, 10.6)], [A, (2.6, 6), (6.6, -0.6)]],
    "L": [[(0, 10.3), (0, 0), (6.2, 0)]],
    "M": [[(0, -0.3), (0, 10), (3.5, 5.2), (7, 10), (7, -0.3)]],
    "N": [[(0, -0.3), (0, 10), (6, 0), (6, 10.3)]],
    "O": [[(1.3, 0), (0, 1.3), (0, 8.7), (1.3, 10), (4.7, 10), (6, 8.7), (6, 1.3), (4.7, 0), (1.3, 0)]],
    "P": [[(0, -0.3), (0, 10), (4.8, 10), (6, 8.8), (6, 6), (4.8, 4.8), (0, 4.8)]],
    "Q": [[(1.3, 0), (0, 1.3), (0, 8.7), (1.3, 10), (4.7, 10), (6, 8.7), (6, 1.3), (4.7, 0), (1.3, 0)],
          [A, (3.6, 2.6), (7, -1.6)]],
    "R": [[(0, -0.3), (0, 10), (4.8, 10), (6, 8.8), (6, 6), (4.8, 4.8), (0, 4.8)], [A, (2.4, 4.8), (6.6, -0.6)]],
    "S": [[(6.2, 10), (0, 10), (0, 6.3), (6, 3.7), (6, 0), (-0.2, 0)]],
    "T": [[(-0.4, 10), (6.4, 10)], [A, (3, 10), (3, -0.8)]],
    "U": [[(0, 10.3), (0, 1.3), (1.3, 0), (4.7, 0), (6, 1.3), (6, 10.3)]],
    "V": [[(-0.2, 10.3), (3, 0), (6.2, 10.3)]],
    "W": [[(-0.2, 10.3), (1.4, 0), (3.5, 6), (5.6, 0), (7.2, 10.3)]],
    "X": [[(0, 10.3), (6, -0.3)], [A, (6, 10.3), (0, -0.6)]],
    "Y": [[(0, 10.3), (3, 5), (6, 10.3)], [A, (3, 5), (3, -0.8)]],
    "Z": [[(-0.2, 10), (6, 10), (0, 0), (6.2, 0)]],
    "0": [[(1.2, 0), (0, 1.2), (0, 8.8), (1.2, 10), (3.8, 10), (5, 8.8), (5, 1.2), (3.8, 0), (1.2, 0)],
          [(1.2, 2.2), (3.8, 7.8)]],
    "1": [[(0, 7.8), (2.4, 10), (2.4, -0.3)]],
    "2": [[(0, 8.4), (1.4, 10), (3.6, 10), (5, 8.6), (5, 6.4), (0, 2), (0, 0), (5.2, 0)]],
    "3": [[(0, 10), (3.8, 10), (5, 8.8), (5, 1.2), (3.8, 0), (0, 0)], [(1.6, 5.1), (5, 5.1)]],
    "4": [[(3.8, -0.3), (3.8, 10), (0, 3.4), (0, 3), (5.4, 3)]],
    "5": [[(5.2, 10), (0, 10), (0, 5.6), (3.8, 5.6), (5, 4.4), (5, 1.2), (3.8, 0), (-0.2, 0)]],
    "6": [[(5, 10), (1.2, 10), (0, 8.8), (0, 1.2), (1.2, 0), (3.8, 0), (5, 1.2), (5, 4.2), (3.8, 5.4), (0, 5.4)]],
    "7": [[(0, 8.4), (0, 10), (5, 10)], [A, (5, 10), (1.6, -0.8)]],
    "8": [[(1.2, 5.2), (0, 6.4), (0, 8.8), (1.2, 10), (3.8, 10), (5, 8.8), (5, 6.4), (3.8, 5.2), (1.2, 5.2),
           (0, 4), (0, 1.2), (1.2, 0), (3.8, 0), (5, 1.2), (5, 4), (3.8, 5.2)]],
    "9": [[(5, 4.6), (1.2, 4.6), (0, 5.8), (0, 8.8), (1.2, 10), (3.8, 10), (5, 8.8), (5, 1.2), (3.8, 0), (0, 0)]],
    ".": [[(0, 0), (0, 0.9)]],
    ",": [[A, (0.4, 0.9), (-0.6, -2.0)]],
    ":": [[(0, 6), (0, 6.9)], [(0, 0), (0, 0.9)]],
    ";": [[(0, 6), (0, 6.9)], [A, (0.4, 0.9), (-0.6, -2.0)]],
    "!": [[A, (0, 10.3), (0, 3.2)], [(0, 0), (0, 0.9)]],
    "?": [[(0, 8.4), (1.3, 10), (3.8, 10), (5, 8.7), (5, 6.6), (2.6, 4.6), (2.6, 3.2)], [(2.6, 0), (2.6, 0.9)]],
    "-": [[(0, 4.8), (3.4, 4.8)]],
    "+": [[(0, 5), (4.6, 5)], [(2.3, 2.6), (2.3, 7.4)]],
    "=": [[(0, 6.4), (4.6, 6.4)], [(0, 3.4), (4.6, 3.4)]],
    "/": [[(0, -0.6), (3.6, 10.6)]],
    "%": [[A, (0.2, -0.4), (5.6, 10.4)], [(0.4, 10), (0.4, 7.4)], [(5.2, 2.6), (5.2, 0)]],
    "(": [[(2.4, 10.8), (0.6, 8.4), (0.6, 1.6), (2.4, -0.8)]],
    ")": [[(0, 10.8), (1.8, 8.4), (1.8, 1.6), (0, -0.8)]],
    "'": [[A, (0, 10.3), (0, 7.4)]],
    "\"": [[A, (0, 10.3), (0, 7.4)], [A, (2.4, 10.3), (2.4, 7.4)]],
    "\u00d7": [[(0.4, 7.4), (4.2, 2.6)], [(4.2, 7.4), (0.4, 2.6)]],
    "#": [[(1.4, -0.3), (1.8, 10.3)], [(3.8, -0.3), (4.2, 10.3)], [(0, 6.8), (5.6, 6.8)], [(0, 3.2), (5.6, 3.2)]],
    "&": [[A, (6, 0), (0, 6.6), (0, 8.8), (1.2, 10), (3, 10), (4, 8.8), (4, 7.4), (0, 3.8), (0, 1.2), (1.2, 0),
           (3.6, 0), (5.6, 3)]],
    "_": [[(0, -0.8), (5, -0.8)]],
    "<": [[(4.6, 8.4), (0, 5), (4.6, 1.6)]],
    ">": [[(0, 8.4), (4.6, 5), (0, 1.6)]],
    "*": [[(2.2, 10), (2.2, 5.6)], [(0.2, 9), (4.2, 6.6)], [(4.2, 9), (0.2, 6.6)]],
    "$": [[(5.2, 9), (0, 9), (0, 5.8), (5, 4.2), (5, 1), (-0.2, 1)], [(2.5, 10.6), (2.5, -0.6)]],
}

ACENTOS = {
    "agudo": [[A, (2.2, 12.3), (4.4, 14.3)]],
    "grave": [[A, (3.8, 14.3), (1.6, 12.3)]],
    "circunflexo": [[(0.8, 12.3), (3, 14.1), (5.2, 12.3)]],
    "til": [[(0.6, 12.5), (2, 13.8), (4, 12.8), (5.4, 14.1)]],
    "trema": [[(1.4, 12.5), (1.4, 13.5)], [(4.6, 12.5), (4.6, 13.5)]],
}
COMPOSTOS = {
    "\u00c1": ("A", "agudo"), "\u00c0": ("A", "grave"), "\u00c2": ("A", "circunflexo"), "\u00c3": ("A", "til"),
    "\u00c9": ("E", "agudo"), "\u00ca": ("E", "circunflexo"), "\u00cd": ("I", "agudo"),
    "\u00d3": ("O", "agudo"), "\u00d4": ("O", "circunflexo"), "\u00d5": ("O", "til"),
    "\u00da": ("U", "agudo"), "\u00dc": ("U", "trema"), "\u00d1": ("N", "til"),
}


def glifos_compostos():
    for letra, (base, acento) in COMPOSTOS.items():
        acentos = ACENTOS[acento]
        if base == "I":  # acento centrado na haste única
            acentos = [[p if isinstance(p, str) else (p[0] - 2.6, p[1]) for p in t] for t in acentos]
        G[letra] = G[base] + acentos
    G["\u00c7"] = G["C"] + [[A, (3.2, 0), (3.8, -1.4), (2, -2.6)]]


# --- Geometria ---------------------------------------------------------------------------
def fecho_convexo(pontos):
    """Cadeia monótona de Andrew; devolve no sentido horário (contorno externo TrueType)."""
    pts = sorted(set(pontos))
    if len(pts) <= 2:
        return pts

    def cruz(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    baixo, cima = [], []
    for p in pts:
        while len(baixo) >= 2 and cruz(baixo[-2], baixo[-1], p) <= 0:
            baixo.pop()
        baixo.append(p)
    for p in reversed(pts):
        while len(cima) >= 2 and cruz(cima[-2], cima[-1], p) <= 0:
            cima.pop()
        cima.append(p)
    anti_horario = baixo[:-1] + cima[:-1]
    return list(reversed(anti_horario))


def pena(centro, angulo, escala, rng):
    """Cantos do retângulo da pena em volta de um ponto (com tremida de mão)."""
    c, s = math.cos(angulo), math.sin(angulo)
    meia_l = PENA_LARGURA * 0.5 * escala
    meia_e = PENA_ESPESSURA * 0.5 * max(escala, 0.6)
    cantos = []
    for u, v in ((meia_l, meia_e), (-meia_l, meia_e), (-meia_l, -meia_e), (meia_l, -meia_e)):
        cantos.append((centro[0] + u * c - v * s + rng.uniform(-0.07, 0.07),
                       centro[1] + u * s + v * c + rng.uniform(-0.07, 0.07)))
    return cantos


def contornos_do_glifo(caractere):
    rng = random.Random(ord(caractere) * 104729)
    # Cada letra tem a pena um pouco diferente e um pulo leve na linha de base (pintado à mão).
    angulo = math.radians(PENA_ANGULO + rng.uniform(-4.0, 4.0))
    pulo = rng.uniform(-0.18, 0.18)
    contornos = []
    for traco in G[caractere]:
        afina = bool(traco) and traco[0] == A
        pontos = [p for p in traco if not isinstance(p, str)]
        for i in range(len(pontos) - 1):
            ultimo = afina and i == len(pontos) - 2
            a = (pontos[i][0], pontos[i][1] + pulo)
            b = (pontos[i + 1][0], pontos[i + 1][1] + pulo)
            casca = fecho_convexo(pena(a, angulo, 1.0, rng) + pena(b, angulo, AFINAR if ultimo else 1.0, rng))
            contornos.append(casca)
    xs = [x for c in contornos for x, _ in c]
    deslocamento = -min(xs)
    largura = max(xs) - min(xs)
    contornos_fonte = [[(round((x + deslocamento) * UNIDADE) + MARGEM, round(y * UNIDADE)) for x, y in c] for c in contornos]
    avanco = round(largura * UNIDADE) + MARGEM + ESPACO_ENTRE
    return contornos_fonte, avanco


NOMES = {1: "Rua Bode", 2: "Regular", 3: "RuaBode-Regular-1.0", 4: "Rua Bode Regular", 5: "Version 1.0",
         6: "RuaBode-Regular", 0: "Fonte original do DEADLINE: SKATE OR DIE (CC0)"}


def gerar(destino):
    glifos_compostos()
    caracteres = sorted(G.keys())
    mapa = {32: 1, 0xA0: 1}
    glifos = [([[(60, 0), (60, 860), (420, 860), (420, 0)]], 520), ([], 330)]
    for i, c in enumerate(caracteres):
        gid = i + 2
        mapa[ord(c)] = gid
        minuscula = c.lower()
        if minuscula != c and len(minuscula) == 1:
            mapa[ord(minuscula)] = gid
        glifos.append(contornos_do_glifo(c))
    escrever_ttf(destino, glifos, mapa, NOMES, ASCENDENTE, DESCENDENTE, "Rua")


if __name__ == "__main__":
    raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    gerar(os.path.join(raiz, "recursos", "fontes", "rua_bode.ttf"))
