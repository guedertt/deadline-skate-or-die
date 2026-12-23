"""Gera o atlas de texturas do cenário: recursos/texturas/atlas_cenario.png (256×256, 4×4
ladrilhos de 64 px, em tons de cinza). O shader PS1 projeta o ladrilho no espaço do mundo
(triplanar) e multiplica pela cor do vértice, então a mesma textura serve para várias cores.

Ordem dos ladrilhos (o índice vai no canal alfa da cor do vértice, ver MalhaLowPoly):
 0 reboco      1 concreto     2 asfalto      3 tijolo
 4 madeira     5 azulejo      6 chapa        7 grama
 8 terra       9 ondulado    10 bloquete    11 listras de perigo
12 calçada portuguesa  13 concreto pichado  14 pedra  15 ferrugem

Python puro (sem bibliotecas externas). Uso, na raiz do projeto:
    python -I ferramentas/gerar_texturas.py
"""
import math
import os
import random
import struct
import zlib

L = 64
PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "recursos", "texturas")
MEDIA = 0.85


def novo(valor=0.85):
    return [[valor] * L for _ in range(L)]


def ruido(img, amplitude, rng, bloco=1):
    for y in range(0, L, bloco):
        for x in range(0, L, bloco):
            v = rng.uniform(-amplitude, amplitude)
            for yy in range(y, min(y + bloco, L)):
                for xx in range(x, min(x + bloco, L)):
                    img[yy][xx] += v


def ruido_suave(img, amplitude, celula, rng):
    """Ruído de valor com interpolação (manchas), repetível nas bordas."""
    n = L // celula
    grade = [[rng.uniform(-1, 1) for _ in range(n)] for _ in range(n)]
    for y in range(L):
        for x in range(L):
            fx, fy = x / celula, y / celula
            x0, y0 = int(fx) % n, int(fy) % n
            x1, y1 = (x0 + 1) % n, (y0 + 1) % n
            tx, ty = fx - int(fx), fy - int(fy)
            tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
            a = grade[y0][x0] * (1 - tx) + grade[y0][x1] * tx
            b = grade[y1][x0] * (1 - tx) + grade[y1][x1] * tx
            img[y][x] += (a * (1 - ty) + b * ty) * amplitude


def rachadura(img, rng, passos, valor):
    x, y = rng.randrange(L), rng.randrange(L)
    ang = rng.uniform(0, math.tau)
    for _ in range(passos):
        img[int(y) % L][int(x) % L] = valor
        ang += rng.uniform(-0.6, 0.6)
        x += math.cos(ang)
        y += math.sin(ang)


def normalizar(img):
    total = sum(sum(linha) for linha in img) / (L * L)
    for y in range(L):
        for x in range(L):
            img[y][x] = max(0.05, min(1.0, img[y][x] - total + MEDIA))
    return img


def reboco(rng):
    img = novo()
    ruido_suave(img, 0.06, 16, rng)
    ruido(img, 0.03, rng)
    return img


def concreto(rng):
    img = novo()
    ruido_suave(img, 0.05, 16, rng)
    ruido(img, 0.04, rng)
    for _ in range(40):
        img[rng.randrange(L)][rng.randrange(L)] -= 0.15
    for i in range(L):
        img[0][i] -= 0.22
        img[i][0] -= 0.22
    for _ in range(2):
        rachadura(img, rng, 30, 0.5)
    return img


def asfalto(rng):
    img = novo(0.8)
    ruido(img, 0.12, rng, 2)
    ruido(img, 0.04, rng)
    for _ in range(30):
        img[rng.randrange(L)][rng.randrange(L)] = 0.98
    rachadura(img, rng, 26, 0.45)
    return img


def tijolo(rng):
    img = novo(0.95)
    for linha in range(8):
        deslocamento = 8 if linha % 2 else 0
        for coluna in range(5):
            base = rng.uniform(0.62, 0.8)
            x0 = coluna * 16 - deslocamento
            for y in range(linha * 8 + 1, linha * 8 + 8):
                for x in range(x0 + 1, x0 + 16):
                    if 0 <= x < L:
                        v = base + rng.uniform(-0.04, 0.04)
                        if y == linha * 8 + 7 or x == x0 + 15:
                            v -= 0.08
                        img[y][x] = v
    return img


def madeira(rng):
    img = novo()
    for tabua in range(4):
        base = rng.uniform(0.7, 0.88)
        fase = rng.uniform(0, 6)
        for y in range(L):
            for x in range(tabua * 16, tabua * 16 + 16):
                veio = math.sin((x * 0.9 + math.sin(y * 0.15 + fase) * 2.5)) * 0.05
                img[y][x] = base + veio + rng.uniform(-0.02, 0.02)
        for y in range(L):
            img[y][tabua * 16] = 0.4
        for y in (4, 59):
            img[y][tabua * 16 + 4] = 0.35
            img[y][tabua * 16 + 11] = 0.35
    return img


def azulejo(rng):
    img = novo(0.62)
    for ty in range(4):
        for tx in range(4):
            base = rng.uniform(0.9, 1.0)
            for y in range(ty * 16 + 1, ty * 16 + 15):
                for x in range(tx * 16 + 1, tx * 16 + 15):
                    img[y][x] = base + rng.uniform(-0.015, 0.015)
            img[ty * 16 + 3][tx * 16 + 3] = 1.0
            img[ty * 16 + 3][tx * 16 + 4] = 1.0
    return img


def chapa(rng):
    img = novo(0.72)
    ruido(img, 0.03, rng)
    for cy in range(0, L, 8):
        for cx in range(0, L, 8):
            sentido = 1 if ((cx + cy) // 8) % 2 == 0 else -1
            for k in range(-2, 3):
                x = cx + 4 + k
                y = cy + 4 + k * sentido
                img[y % L][x % L] = 0.98
                img[(y + 1) % L][x % L] = 0.5
    return img


def grama(rng):
    img = novo(0.75)
    ruido_suave(img, 0.08, 16, rng)
    for _ in range(260):
        x, y = rng.randrange(L), rng.randrange(L)
        v = rng.choice((0.55, 0.98))
        for k in range(rng.randint(2, 4)):
            img[(y - k) % L][x] = v
    return img


def terra(rng):
    img = novo(0.8)
    ruido_suave(img, 0.1, 16, rng)
    ruido_suave(img, 0.05, 8, rng)
    ruido(img, 0.04, rng)
    for _ in range(25):
        x, y = rng.randrange(L), rng.randrange(L)
        img[y][x] = 0.98
        img[(y + 1) % L][x] = 0.5
    return img


def ondulado(rng):
    img = novo()
    for y in range(L):
        for x in range(L):
            img[y][x] = 0.8 + math.sin(x / 8.0 * math.tau) * 0.15 + rng.uniform(-0.02, 0.02)
    return img


def bloquete(rng):
    img = novo(0.55)
    for linha in range(8):
        deslocamento = 8 if linha % 2 else 0
        for coluna in range(5):
            base = rng.uniform(0.8, 0.92)
            x0 = coluna * 16 - deslocamento
            for y in range(linha * 8 + 1, linha * 8 + 7):
                for x in range(x0 + 1, x0 + 15):
                    if 0 <= x < L:
                        v = base + rng.uniform(-0.03, 0.03)
                        if y == linha * 8 + 1 or x == x0 + 1:
                            v += 0.06
                        img[y][x] = v
    return img


def listras(rng):
    img = novo()
    for y in range(L):
        for x in range(L):
            faixa = ((x + y) // 8) % 2
            img[y][x] = (1.0 if faixa == 0 else 0.22) + rng.uniform(-0.03, 0.03)
    return img


def calcada(rng):
    img = novo()
    for y in range(L):
        for x in range(L):
            onda = math.sin(x / L * math.tau * 2) * 7.0
            faixa = int((y + onda) // 16) % 2
            pedra = 0.04 if (x // 4 + y // 4) % 2 == 0 else -0.04
            img[y][x] = (0.95 if faixa == 0 else 0.62) + pedra + rng.uniform(-0.03, 0.03)
            if x % 4 == 0 or y % 4 == 0:
                img[y][x] -= 0.08
    return img


def pichado(rng):
    """Muro de rua gasto: manchas de chuva escorridas. A pichação de verdade é Decal (gerar_pixos.py)."""
    img = concreto(rng)
    for _ in range(7):
        x0, y0 = rng.randrange(L), rng.randrange(L)
        largo, comprido = rng.randint(2, 6), rng.randint(14, 40)
        for k in range(comprido):
            for dx in range(largo):
                y, x = (y0 + k) % L, (x0 + dx) % L
                img[y][x] *= 1.0 - 0.10 * (1.0 - k / comprido)
    return img


def pedra(rng):
    img = novo(0.5)
    centros = [(rng.uniform(0, L), rng.uniform(0, L), rng.uniform(0.72, 0.95)) for _ in range(18)]
    for y in range(L):
        for x in range(L):
            distancias = []
            for cx, cy, v in centros:
                dx = min(abs(x - cx), L - abs(x - cx))
                dy = min(abs(y - cy), L - abs(y - cy))
                distancias.append((dx * dx + dy * dy, v))
            distancias.sort()
            d1, v1 = distancias[0]
            d2 = distancias[1][0]
            img[y][x] = 0.45 if math.sqrt(d2) - math.sqrt(d1) < 1.2 else v1 + rng.uniform(-0.03, 0.03)
    return img


def ferrugem(rng):
    img = novo(0.85)
    ruido_suave(img, 0.08, 16, rng)
    for _ in range(9):
        x, y = rng.randrange(L), rng.randrange(L)
        for k in range(rng.randint(8, 30)):
            img[(y + k) % L][x] -= 0.25 * (1 - k / 32)
            img[(y + k) % L][(x + 1) % L] -= 0.12
    return img


GERADORES = [reboco, concreto, asfalto, tijolo, madeira, azulejo, chapa, grama, terra, ondulado,
             bloquete, listras, calcada, pichado, pedra, ferrugem]


def gravar_png(caminho, pixels, largura, altura):
    linhas = bytearray()
    for y in range(altura):
        linhas.append(0)
        for x in range(largura):
            v = int(round(pixels[y][x] * 255))
            linhas += bytes((v, v, v))

    def bloco(tipo, dados):
        return struct.pack(">I", len(dados)) + tipo + dados + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += bloco(b"IHDR", struct.pack(">IIBBBBB", largura, altura, 8, 2, 0, 0, 0))
    png += bloco(b"IDAT", zlib.compress(bytes(linhas), 9))
    png += bloco(b"IEND", b"")
    with open(caminho, "wb") as arquivo:
        arquivo.write(png)


if __name__ == "__main__":
    os.makedirs(PASTA, exist_ok=True)
    atlas = [[0.0] * (L * 4) for _ in range(L * 4)]
    for indice, gerador in enumerate(GERADORES):
        rng = random.Random(1000 + indice)
        img = normalizar(gerador(rng)) if gerador not in (listras, calcada) else gerador(rng)
        ox, oy = (indice % 4) * L, (indice // 4) * L
        for y in range(L):
            for x in range(L):
                atlas[oy + y][ox + x] = max(0.0, min(1.0, img[y][x]))
    gravar_png(os.path.join(PASTA, "atlas_cenario.png"), atlas, L * 4, L * 4)
    print("gerado: recursos/texturas/atlas_cenario.png")
