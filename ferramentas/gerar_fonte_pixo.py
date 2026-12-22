"""Gera a fonte original "Pixo Bode" (recursos/fontes/pixo_bode.ttf).

Letras de pixação paulistana: altas, estreitas, retas e angulosas, com ganchos nas pontas.
Cada glifo é desenhado como traços (polilinhas) numa grade 4 x 10; cada segmento vira um
quadrilátero grosso e o TrueType une as sobreposições (regra de enrolamento não-zero).
Minúsculas usam os mesmos glifos das maiúsculas (pixo é sempre caixa-alta).

Escrito à mão (sem fontTools): cabeçalho sfnt + tabelas head, hhea, maxp, OS/2, hmtx, cmap
(formato 4), loca, glyf, name e post.

Uso: python ferramentas/gerar_fonte_pixo.py
"""
import math
import os
import random
import struct

UNIDADE = 90          # unidades da fonte por unidade da grade
ESPESSURA = 0.95      # espessura do traço (em unidades da grade)
ESPACO_ENTRE = 75     # espaço extra entre letras (unidades da fonte)
UPM = 1000
ASCENDENTE = 1200
DESCENDENTE = -260

# --- Desenho dos glifos (grade: x 0..4, y 0..10; acentos acima de 10) ----------------------
G = {
    "A": [[(0, -0.6), (0, 7), (2, 10.4), (4, 7), (4, -0.6)], [(0, 4.4), (4, 4.4)]],
    "B": [[(0, 0), (0, 10), (3.2, 10), (4, 9), (4, 6.4), (2.7, 5.3), (0, 5.3)],
          [(2.7, 5.3), (4, 4.2), (4, 0.8), (3.2, 0), (0, 0)]],
    "C": [[(4, 8.3), (4, 10), (0, 10), (0, 0), (4, 0), (4, 1.7)]],
    "D": [[(0, 0), (0, 10), (2.6, 10), (4, 8), (4, 2), (2.6, 0), (0, 0)]],
    "E": [[(4, 10), (0, 10), (0, 0), (4, 0)], [(0, 5.2), (3, 5.2)], [(4, 10), (4, 8.6)]],
    "F": [[(4, 8.6), (4, 10), (0, 10), (0, 0)], [(0, 5.2), (3, 5.2)]],
    "G": [[(4, 8.3), (4, 10), (0, 10), (0, 0), (4, 0), (4, 4.6), (2, 4.6)]],
    "H": [[(0, 0), (0, 10)], [(4, 0), (4, 10)], [(0, 5), (4, 5)]],
    "I": [[(2, 10), (2, 0)], [(0.8, 10), (3.2, 10)], [(0.8, 0), (3.2, 0)]],
    "J": [[(1, 10), (4, 10), (4, 0), (0, 0), (0, 2.6)]],
    "K": [[(0, 0), (0, 10)], [(4.3, 10.6), (0, 4.4)], [(1.5, 6.3), (4.3, -0.6)]],
    "L": [[(0, 10), (0, 0), (4, 0), (4, 1.7)]],
    "M": [[(0, 0), (0, 10.4), (2, 4.6), (4, 10.4), (4, 0)]],
    "N": [[(0, 0), (0, 10.4), (4, -0.4), (4, 10)]],
    "O": [[(0, 0), (0, 10), (4, 10), (4, 0), (0, 0)]],
    "P": [[(0, 0), (0, 10), (4, 10), (4, 5), (0, 5)]],
    "Q": [[(0, 0), (0, 10), (4, 10), (4, 0), (0, 0)], [(2.5, 2.2), (4.6, -1.2)]],
    "R": [[(0, 0), (0, 10), (4, 10), (4, 5), (0, 5)], [(1.6, 5), (4.4, -0.7)]],
    "S": [[(4, 8.3), (4, 10), (0, 10), (0, 5), (4, 5), (4, 0), (0, 0), (0, 1.7)]],
    "T": [[(0, 8.5), (0, 10), (4, 10), (4, 8.5)], [(2, 10), (2, 0)]],
    "U": [[(0, 10), (0, 0), (4, 0), (4, 10)]],
    "V": [[(0, 10), (2, 0), (4, 10)]],
    "W": [[(0, 10), (0, 0), (2, 4), (4, 0), (4, 10)]],
    "X": [[(-0.2, 10.5), (4.2, -0.5)], [(4.2, 10.5), (-0.2, -0.5)]],
    "Y": [[(0, 10), (2, 5.4), (4, 10)], [(2, 5.4), (2, 0)]],
    "Z": [[(0, 8.6), (0, 10), (4, 10), (0, 0), (4, 0)]],
    "0": [[(0, 0), (0, 10), (4, 10), (4, 0), (0, 0)], [(0.3, 1.6), (3.7, 8.4)]],
    "1": [[(0.5, 7.8), (2.4, 10), (2.4, 0)], [(0.8, 0), (4, 0)]],
    "2": [[(0, 8.3), (0, 10), (4, 10), (4, 5.6), (0, 3.2), (0, 0), (4, 0)]],
    "3": [[(0, 10), (4, 10), (4, 0), (0, 0)], [(1.1, 5.2), (4, 5.2)]],
    "4": [[(3, 0), (3, 10), (0, 3.6), (4, 3.6)]],
    "5": [[(4, 10), (0, 10), (0, 5.6), (4, 5.6), (4, 0), (0, 0)]],
    "6": [[(4, 10), (0, 10), (0, 0), (4, 0), (4, 5.2), (0, 5.2)]],
    "7": [[(0, 8.3), (0, 10), (4, 10), (1.4, 0)]],
    "8": [[(0, 0), (0, 10), (4, 10), (4, 0), (0, 0)], [(0, 5.2), (4, 5.2)]],
    "9": [[(4, 5), (0, 5), (0, 10), (4, 10), (4, 0), (0, 0)]],
    ".": [[(1, 0), (1, 1.1)]],
    ",": [[(1.2, 1.1), (0.5, -1.3)]],
    ":": [[(1, 6.2), (1, 7.3)], [(1, 0), (1, 1.1)]],
    ";": [[(1, 6.2), (1, 7.3)], [(1.2, 1.1), (0.5, -1.3)]],
    "!": [[(1, 10), (1, 3)], [(1, 0), (1, 1.1)]],
    "?": [[(0, 8.3), (0, 10), (4, 10), (4, 6), (2, 4.6), (2, 3)], [(2, 0), (2, 1.1)]],
    "-": [[(0.3, 5), (3.2, 5)]],
    "+": [[(0, 5), (4, 5)], [(2, 3), (2, 7)]],
    "=": [[(0, 6.2), (4, 6.2)], [(0, 3.8), (4, 3.8)]],
    "/": [[(0, -0.5), (3, 10.5)]],
    "%": [[(0, 0), (4, 10)], [(0.4, 10), (0.4, 7.6)], [(3.6, 2.4), (3.6, 0)]],
    "(": [[(2.2, 10.5), (1, 8.6), (1, 1.4), (2.2, -0.5)]],
    ")": [[(0.8, 10.5), (2, 8.6), (2, 1.4), (0.8, -0.5)]],
    "'": [[(1, 10), (1, 7.8)]],
    "\"": [[(0.6, 10), (0.6, 7.8)], [(2.2, 10), (2.2, 7.8)]],
    "\u00d7": [[(0.4, 7.2), (3.6, 2.8)], [(3.6, 7.2), (0.4, 2.8)]],
    "#": [[(1.2, 0), (1.6, 10)], [(2.8, 0), (3.2, 10)], [(0, 6.6), (4, 6.6)], [(0, 3.4), (4, 3.4)]],
    "&": [[(4, 0), (0, 6.5), (0, 10), (3, 10), (3, 7.5), (0, 4), (0, 0), (2.6, 0), (4, 2.6)]],
    "_": [[(0, -0.6), (4, -0.6)]],
    "<": [[(4, 8), (0, 5), (4, 2)]],
    ">": [[(0, 8), (4, 5), (0, 2)]],
    "*": [[(2, 9.5), (2, 5.5)], [(0.4, 8.6), (3.6, 6.4)], [(3.6, 8.6), (0.4, 6.4)]],
}

LARGURAS = {".": 2, ",": 2, ":": 2, ";": 2, "!": 2, "'": 2, "\"": 2.8, "(": 3, ")": 3, "-": 3.5, "I": 4, "1": 4}

ACENTOS = {
    "agudo": [[(1.5, 10.9), (2.9, 12.6)]],
    "grave": [[(1.1, 12.6), (2.5, 10.9)]],
    "circunflexo": [[(0.7, 10.9), (2, 12.5), (3.3, 10.9)]],
    "til": [[(0.3, 11.1), (1.3, 12.3), (2.7, 11.3), (3.7, 12.5)]],
    "trema": [[(1, 11.2), (1, 12.2)], [(3, 11.2), (3, 12.2)]],
}
COMPOSTOS = {
    "\u00c1": ("A", "agudo"), "\u00c0": ("A", "grave"), "\u00c2": ("A", "circunflexo"), "\u00c3": ("A", "til"),
    "\u00c9": ("E", "agudo"), "\u00ca": ("E", "circunflexo"), "\u00cd": ("I", "agudo"),
    "\u00d3": ("O", "agudo"), "\u00d4": ("O", "circunflexo"), "\u00d5": ("O", "til"),
    "\u00da": ("U", "agudo"), "\u00dc": ("U", "trema"), "\u00d1": ("N", "til"),
}


def glifos_compostos():
    for letra, (base, acento) in COMPOSTOS.items():
        G[letra] = G[base] + ACENTOS[acento]
        LARGURAS[letra] = LARGURAS.get(base, 4)
    G["\u00c7"] = G["C"] + [[(2.2, 0), (2.8, -1.1), (1.4, -2.0)]]


# --- Geometria ---------------------------------------------------------------------------
def quadrilatero(a, b, meia, extensao, rng):
    ax, ay = a
    bx, by = b
    dx, dy = bx - ax, by - ay
    comp = math.hypot(dx, dy) or 1.0
    dx, dy = dx / comp, dy / comp
    nx, ny = -dy, dx
    ax, ay = ax - dx * extensao, ay - dy * extensao
    bx, by = bx + dx * extensao, by + dy * extensao
    # Pequena irregularidade de mão (determinística por glifo).
    j = lambda: rng.uniform(-0.1, 0.1)
    pts = [(ax + nx * meia + j(), ay + ny * meia + j()), (bx + nx * meia + j(), by + ny * meia + j()),
           (bx - nx * meia + j(), by - ny * meia + j()), (ax - nx * meia + j(), ay - ny * meia + j())]
    area = sum(pts[i][0] * pts[(i + 1) % 4][1] - pts[(i + 1) % 4][0] * pts[i][1] for i in range(4))
    if area > 0:  # TrueType: contornos externos no sentido horário
        pts.reverse()
    return pts


def contornos_do_glifo(caractere):
    rng = random.Random(ord(caractere) * 7919)
    meia = ESPESSURA * 0.5
    contornos = []
    margem = meia  # desloca para que o traço não tenha x negativo
    for traco in G[caractere]:
        for i in range(len(traco) - 1):
            quad = quadrilatero(traco[i], traco[i + 1], meia, meia * 0.92, rng)
            contornos.append([(round((x + margem) * UNIDADE), round(y * UNIDADE)) for x, y in quad])
    return contornos


# --- Escrita das tabelas -------------------------------------------------------------------
def soma(dados):
    dados += b"\0" * ((4 - len(dados) % 4) % 4)
    return sum(struct.unpack(">%dI" % (len(dados) // 4), dados)) & 0xFFFFFFFF


def glifo_binario(contornos):
    if not contornos:
        return b"", (0, 0, 0, 0), 0
    xs = [p[0] for c in contornos for p in c]
    ys = [p[1] for c in contornos for p in c]
    caixa = (min(xs), min(ys), max(xs), max(ys))
    dados = struct.pack(">hhhhh", len(contornos), *caixa)
    fim = -1
    for c in contornos:
        fim += len(c)
        dados += struct.pack(">H", fim)
    dados += struct.pack(">H", 0)  # sem instruções
    pontos = [p for c in contornos for p in c]
    dados += bytes([0x01] * len(pontos))  # todos sobre a curva, coordenadas em int16
    x0 = y0 = 0
    for x, _ in pontos:
        dados += struct.pack(">h", x - x0)
        x0 = x
    for _, y in pontos:
        dados += struct.pack(">h", y - y0)
        y0 = y
    dados += b"\0" * ((4 - len(dados) % 4) % 4)
    return dados, caixa, len(pontos)


NOMES_PIXO = {1: "Pixo Bode", 2: "Regular", 3: "PixoBode-Regular-1.0", 4: "Pixo Bode Regular", 5: "Version 1.0",
              6: "PixoBode-Regular", 0: "Fonte original do DEADLINE: SKATE OR DIE (CC0)"}


def tabela_name(nomes):
    registros = b""
    textos = b""
    for nid in sorted(nomes):
        t = nomes[nid].encode("utf-16-be")
        registros += struct.pack(">HHHHHH", 3, 1, 0x0409, nid, len(t), len(textos))
        textos += t
    return struct.pack(">HHH", 0, len(nomes), 6 + 12 * len(nomes)) + registros + textos


def tabela_cmap(mapa):
    codigos = sorted(mapa)
    segmentos = [(c, c, (mapa[c] - c) % 65536) for c in codigos] + [(0xFFFF, 0xFFFF, 1)]
    n = len(segmentos)
    busca = 2 * 2 ** int(math.log2(n))
    sub = struct.pack(">HHHHH", n * 2, busca, int(math.log2(busca // 2)), n * 2 - busca, 0)
    fim = b"".join(struct.pack(">H", s[1]) for s in segmentos)
    inicio = b"".join(struct.pack(">H", s[0]) for s in segmentos)
    delta = b"".join(struct.pack(">H", s[2]) for s in segmentos)
    faixa = b"".join(struct.pack(">H", 0) for _ in segmentos)
    corpo = sub[0:2] + sub[2:4] + sub[4:6] + sub[6:8] + fim + struct.pack(">H", 0) + inicio + delta + faixa
    formato4 = struct.pack(">HHH", 4, 6 + len(corpo), 0) + corpo
    return struct.pack(">HHHHI", 0, 1, 3, 1, 12) + formato4


def gerar(destino):
    glifos_compostos()
    caracteres = sorted(G.keys())
    ordem = [".notdef", " "] + caracteres
    mapa = {32: 1, 0xA0: 1}
    for i, c in enumerate(caracteres):
        gid = i + 2
        mapa[ord(c)] = gid
        minuscula = c.lower()
        if minuscula != c and len(minuscula) == 1:
            mapa[ord(minuscula)] = gid
    glifos = []
    for nome in ordem:
        if nome == ".notdef":
            glifos.append(([[(60, 0), (60, 900), (400, 900), (400, 0)]], 500))
        elif nome == " ":
            glifos.append(([], 300))
        else:
            glifos.append((contornos_do_glifo(nome), round((LARGURAS.get(nome, 4) + ESPESSURA) * UNIDADE) + ESPACO_ENTRE))
    escrever_ttf(destino, glifos, mapa, NOMES_PIXO, ASCENDENTE, DESCENDENTE, "Pixo")


def escrever_ttf(destino, glifos, mapa, nomes, ascendente, descendente, rotulo):
    """Grava um TTF com os glifos [(contornos, avanço)] (o 1º é .notdef) e o mapa código → índice."""
    ASCENDENTE, DESCENDENTE = ascendente, descendente
    glyf = b""
    loca = [0]
    metricas = []
    caixas = []
    max_pontos = max_contornos = 0
    for contornos, avanco in glifos:
        dados, caixa, pontos = glifo_binario(contornos)
        glyf += dados
        loca.append(len(glyf))
        metricas.append((avanco, caixa[0]))
        if contornos:
            caixas.append(caixa)
        max_pontos = max(max_pontos, pontos)
        max_contornos = max(max_contornos, len(contornos))
    n = len(glifos)
    x_min = min(c[0] for c in caixas)
    y_min = min(c[1] for c in caixas)
    x_max = max(c[2] for c in caixas)
    y_max = max(c[3] for c in caixas)
    avanco_max = max(m[0] for m in metricas)

    head = struct.pack(">IIIIHHqqhhhhHHhhh", 0x00010000, 0x00010000, 0, 0x5F0F3CF5, 0x000B, UPM,
                       0, 0, x_min, y_min, x_max, y_max, 0, 8, 2, 1, 0)
    hhea = struct.pack(">IhhhHhhhhhhhhhhhH", 0x00010000, ASCENDENTE, DESCENDENTE, 0, avanco_max,
                       min(m[1] for m in metricas), 0, x_max, 1, 0, 0, 0, 0, 0, 0, 0, n)
    maxp = struct.pack(">IHHHHHHHHHHHHHH", 0x00010000, n, max_pontos, max_contornos, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0)
    hmtx = b"".join(struct.pack(">Hh", a, l) for a, l in metricas)
    largura_media = round(sum(m[0] for m in metricas) / n)
    os2 = struct.pack(">HhHHHhhhhhhhhhhh", 4, largura_media, 400, 5, 0, 650, 700, 0, 140, 650, 700, 0, 480, 50, 300, 0)
    os2 += bytes(10)  # panose
    os2 += struct.pack(">IIII", 1, 0, 0, 0) + b"BODE"
    os2 += struct.pack(">HHHhhhHHII", 0x40, 32, 0xFFFF if max(mapa) > 0xFFFF else max(mapa), ASCENDENTE, DESCENDENTE, 0,
                       ASCENDENTE, -DESCENDENTE, 1, 0)
    os2 += struct.pack(">hhHHH", 500, 900, 0, 32, 1)
    post = struct.pack(">IIhhIIIII", 0x00030000, 0, -100, 50, 0, 0, 0, 0, 0)
    loca_bin = b"".join(struct.pack(">I", o) for o in loca)
    tabelas = {"head": head, "hhea": hhea, "maxp": maxp, "OS/2": os2, "hmtx": hmtx, "cmap": tabela_cmap(mapa),
               "loca": loca_bin, "glyf": glyf, "name": tabela_name(nomes), "post": post}

    etiquetas = sorted(tabelas)
    num = len(etiquetas)
    busca = 16 * 2 ** int(math.log2(num))
    cabecalho = struct.pack(">IHHHH", 0x00010000, num, busca, int(math.log2(busca // 16)), num * 16 - busca)
    deslocamento = 12 + 16 * num
    diretorio = b""
    corpo = b""
    pos_head = 0
    for etiqueta in etiquetas:
        dados = tabelas[etiqueta]
        if etiqueta == "head":
            pos_head = deslocamento + len(corpo)
        diretorio += struct.pack(">4sIII", etiqueta.encode("latin-1"), soma(dados), deslocamento + len(corpo), len(dados))
        corpo += dados + b"\0" * ((4 - len(dados) % 4) % 4)
    fonte = bytearray(cabecalho + diretorio + corpo)
    ajuste = (0xB1B0AFBA - soma(bytes(fonte))) & 0xFFFFFFFF
    struct.pack_into(">I", fonte, pos_head + 8, ajuste)
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    with open(destino, "wb") as arquivo:
        arquivo.write(fonte)
    print("[%s] %d glifos, %d bytes -> %s" % (rotulo, n, len(fonte), destino))


if __name__ == "__main__":
    raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    gerar(os.path.join(raiz, "recursos", "fontes", "pixo_bode.ttf"))
