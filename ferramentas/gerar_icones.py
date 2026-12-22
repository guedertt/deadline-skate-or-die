"""Gera ícones brancos (128 px, fundo transparente) que faltam no pacote Kenney:
raio, ímã, asa, mola, roda, olho, corrente, skate, estrela, gota e viatura. Os ícones são tingidos no jogo
(TextureRect.modulate), como os do Kenney.

Python puro (sem bibliotecas externas): formas vetoriais simples rasterizadas com
superamostragem 4×4 e gravadas como PNG RGBA.

Uso (na raiz do projeto):  python -I ferramentas/gerar_icones.py
"""
import math
import os
import struct
import zlib

TAMANHO = 128
AMOSTRAS = 4
PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "recursos", "interface", "icones")


# --- Formas: cada uma responde "o ponto (x, y) está dentro?" e tem uma caixa envolvente ---
def poligono(pontos):
    xs = [p[0] for p in pontos]
    ys = [p[1] for p in pontos]
    caixa = (min(xs), min(ys), max(xs), max(ys))

    def dentro(x, y):
        c = False
        n = len(pontos)
        j = n - 1
        for i in range(n):
            xi, yi = pontos[i]
            xj, yj = pontos[j]
            if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
                c = not c
            j = i
        return c
    return caixa, dentro


def circulo(cx, cy, r):
    return (cx - r, cy - r, cx + r, cy + r), lambda x, y: (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def anel(cx, cy, r1, r2, a0=None, a1=None):
    """Anel entre r1 e r2; com a0/a1 (graus, 0 = direita, sentido horário na tela) vira arco."""
    def dentro(x, y):
        d = (x - cx) ** 2 + (y - cy) ** 2
        if not (r1 * r1 <= d <= r2 * r2):
            return False
        if a0 is None:
            return True
        a = math.degrees(math.atan2(y - cy, x - cx)) % 360
        return (a0 <= a <= a1) if a0 <= a1 else (a >= a0 or a <= a1)
    return (cx - r2, cy - r2, cx + r2, cy + r2), dentro


def traco(pontos, largura):
    """Linha grossa com pontas redondas passando pelos pontos."""
    r = largura / 2.0
    xs = [p[0] for p in pontos]
    ys = [p[1] for p in pontos]
    caixa = (min(xs) - r, min(ys) - r, max(xs) + r, max(ys) + r)
    segmentos = list(zip(pontos, pontos[1:]))

    def dentro(x, y):
        for (ax, ay), (bx, by) in segmentos:
            dx, dy = bx - ax, by - ay
            comp = dx * dx + dy * dy
            t = 0.0 if comp == 0 else max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / comp))
            px, py = ax + t * dx, ay + t * dy
            if (x - px) ** 2 + (y - py) ** 2 <= r * r:
                return True
        return False
    return caixa, dentro


def retangulo_redondo(x0, y0, x1, y1, r):
    def dentro(x, y):
        if not (x0 <= x <= x1 and y0 <= y <= y1):
            return False
        cx = min(max(x, x0 + r), x1 - r)
        cy = min(max(y, y0 + r), y1 - r)
        return (x - cx) ** 2 + (y - cy) ** 2 <= r * r
    return (x0, y0, x1, y1), dentro


def rasterizar(formas):
    """formas: lista de (forma, soma). soma=False recorta (fura) o que já foi pintado."""
    alfa = bytearray(TAMANHO * TAMANHO)
    passo = 1.0 / AMOSTRAS
    for py in range(TAMANHO):
        for px in range(TAMANHO):
            relevantes = [(d, s) for (c, d), s in formas if c[0] - 1 <= px <= c[2] + 1 and c[1] - 1 <= py <= c[3] + 1]
            if not relevantes:
                continue
            cobertos = 0
            for sy in range(AMOSTRAS):
                y = py + (sy + 0.5) * passo
                for sx in range(AMOSTRAS):
                    x = px + (sx + 0.5) * passo
                    dentro = False
                    for d, soma in relevantes:
                        if d(x, y):
                            dentro = soma
                    cobertos += dentro
            alfa[py * TAMANHO + px] = int(255 * cobertos / (AMOSTRAS * AMOSTRAS))
    return alfa


def gravar_png(caminho, alfa):
    linhas = bytearray()
    for y in range(TAMANHO):
        linhas.append(0)
        for x in range(TAMANHO):
            linhas += bytes((255, 255, 255, alfa[y * TAMANHO + x]))

    def bloco(tipo, dados):
        return struct.pack(">I", len(dados)) + tipo + dados + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n"
    png += bloco(b"IHDR", struct.pack(">IIBBBBB", TAMANHO, TAMANHO, 8, 6, 0, 0, 0))
    png += bloco(b"IDAT", zlib.compress(bytes(linhas), 9))
    png += bloco(b"IEND", b"")
    with open(caminho, "wb") as f:
        f.write(png)


# --- Desenhos (coordenadas em 0–128) ----------------------------------------------------------
def raio():
    return [(poligono([(74, 8), (30, 70), (60, 70), (46, 120), (98, 52), (66, 52), (84, 8)]), True)]


def ima():
    return [
        (anel(64, 60, 22, 46, 180, 360), True),
        (retangulo_redondo(18, 58, 42, 110, 3), True),
        (retangulo_redondo(86, 58, 110, 110, 3), True),
        (retangulo_redondo(18, 90, 42, 94, 0), False),
        (retangulo_redondo(86, 90, 110, 94, 0), False),
    ]


def asa():
    formas = []
    for i, (comp, ang) in enumerate([(92, -12), (80, 6), (66, 24), (50, 42)]):
        a = math.radians(ang)
        x0, y0 = 22, 34 + i * 4
        x1, y1 = x0 + comp * math.cos(a), y0 + comp * math.sin(a)
        formas.append((traco([(x0, y0), (x1, y1)], 20 - i * 2), True))
    formas.append((circulo(26, 42, 18), True))
    return formas


def mola():
    pontos = [(64, 116)]
    for i in range(7):
        y = 104 - i * 14
        pontos.append((26 if i % 2 == 0 else 102, y))
    pontos.append((64, 10))
    return [(traco(pontos, 12), True)]


def roda():
    return [
        (circulo(64, 64, 54), True),
        (circulo(64, 64, 30), False),
        (circulo(64, 64, 20), True),
        (circulo(64, 64, 8), False),
    ]


def olho():
    contorno = []
    for i in range(41):
        t = math.pi * i / 40
        contorno.append((10 + 108 * i / 40, 64 - 38 * math.sin(t)))
    for i in range(41):
        t = math.pi * i / 40
        contorno.append((118 - 108 * i / 40, 64 + 38 * math.sin(t)))
    return [
        (poligono(contorno), True),
        (circulo(64, 64, 26), False),
        (circulo(64, 64, 17), True),
        (circulo(57, 57, 6), False),
    ]


def corrente():
    return [
        (retangulo_redondo(8, 38, 72, 78, 20), True),
        (retangulo_redondo(22, 50, 58, 66, 8), False),
        (retangulo_redondo(56, 50, 120, 90, 20), True),
        (retangulo_redondo(70, 62, 106, 78, 8), False),
        (retangulo_redondo(56, 54, 66, 72, 0), True),
    ]


def skate():
    return [
        (retangulo_redondo(6, 40, 122, 70, 15), True),
        (retangulo_redondo(14, 46, 114, 64, 9), False),
        (retangulo_redondo(20, 49, 108, 61, 6), True),
        (circulo(32, 88, 13), True),
        (circulo(96, 88, 13), True),
        (retangulo_redondo(24, 70, 40, 78, 2), True),
        (retangulo_redondo(88, 70, 104, 78, 2), True),
    ]


def estrela():
    pontos = []
    for i in range(10):
        r = 60 if i % 2 == 0 else 25
        a = math.radians(-90 + i * 36)
        pontos.append((64 + math.cos(a) * r, 68 + math.sin(a) * r))
    return [(poligono(pontos), True)]


def gota():
    # Gota de tinta/gosma: círculo embaixo + ponta em cima.
    return [(circulo(64, 82, 34), True), (poligono([(64, 6), (32, 70), (96, 70)]), True)]


def viatura():
    # Carro de polícia visto de lado: carroceria, cabine, giroflex e rodas.
    return [
        (retangulo_redondo(6, 58, 122, 92, 10), True),
        (poligono([(30, 58), (42, 34), (90, 34), (104, 58)]), True),
        (poligono([(40, 56), (48, 40), (62, 40), (62, 56)]), False),
        (poligono([(68, 56), (68, 40), (86, 40), (96, 56)]), False),
        (retangulo_redondo(54, 20, 74, 32, 3), True),
        (circulo(34, 94, 15), True),
        (circulo(96, 94, 15), True),
        (circulo(34, 94, 6), False),
        (circulo(96, 94, 6), False),
    ]


DESENHOS = {"raio": raio, "ima": ima, "asa": asa, "mola": mola, "roda": roda, "olho": olho,
            "corrente": corrente, "skate": skate, "estrela": estrela, "gota": gota, "viatura": viatura}


if __name__ == "__main__":
    os.makedirs(PASTA, exist_ok=True)
    for nome, funcao in DESENHOS.items():
        gravar_png(os.path.join(PASTA, "extra_%s.png" % nome), rasterizar(funcao()))
        print("gerado: extra_%s.png" % nome)
