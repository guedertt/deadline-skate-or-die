"""Gera as texturas do estilo Bonito: os mesmos 16 materiais do atlas do cenário (mesma ordem, mesmo tamanho no mundo),
agora com cor, relevo e rugosidade em 256×256 cada.

  recursos/texturas/bonito_cor.png     RGB = quanto multiplica a cor do vértice (média 0,85)
  recursos/texturas/bonito_relevo.png  R, G = inclinação da superfície · B = rugosidade

Os dois são folhas 4×4 importadas como Texture2DArray (com mipmaps). Só biblioteca padrão.
Uso: python -I ferramentas/gerar_texturas_bonitas.py   (e depois --import)
"""
import math
import os
import random
import struct
import sys
import zlib
from multiprocessing import Pool

L = 256
PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "recursos", "texturas")


def campo(rng, celula, oitavas=1):
    """Ruído de valor suave que se repete nas bordas, de -1 a 1."""
    saida = [[0.0] * L for _ in range(L)]
    peso, total = 1.0, 0.0
    for _ in range(oitavas):
        n = max(L // celula, 1)
        g = [[rng.uniform(-1, 1) for _ in range(n)] for _ in range(n)]
        eixo = []
        for i in range(L):
            f = i / celula
            t = f - int(f)
            eixo.append((int(f) % n, (int(f) + 1) % n, t * t * (3 - 2 * t)))
        for y in range(L):
            y0, y1, ty = eixo[y]
            a, b, linha = g[y0], g[y1], saida[y]
            for x in range(L):
                x0, x1, tx = eixo[x]
                c = a[x0] + (a[x1] - a[x0]) * tx
                d = b[x0] + (b[x1] - b[x0]) * tx
                linha[x] += (c + (d - c) * ty) * peso
        total += peso
        peso *= 0.5
        celula = max(celula // 2, 1)
    for linha in saida:
        for x in range(L):
            linha[x] /= total
    return saida


class Ladrilho:
    """Altura (metros × 100, mais ou menos), tom, tinta e rugosidade de cada ponto."""

    def __init__(self, tom=0.85, rugoso=0.9):
        self.a = [[0.0] * L for _ in range(L)]
        self.t = [[tom] * L for _ in range(L)]
        self.r = [[rugoso] * L for _ in range(L)]
        self.c = [[(1.0, 1.0, 1.0)] * L for _ in range(L)]

    def somar(self, c, altura=0.0, tom=0.0, rugoso=0.0):
        for y in range(L):
            a, t, r, f = self.a[y], self.t[y], self.r[y], c[y]
            for x in range(L):
                v = f[x]
                a[x] += v * altura
                t[x] += v * tom
                r[x] += v * rugoso

    def tingir(self, c, cor, de, ate):
        """Puxa a tinta para `cor` onde o campo passa de `de` até `ate`."""
        for y in range(L):
            for x in range(L):
                p = (c[y][x] - de) / (ate - de)
                if p > 0:
                    p = min(p, 1.0)
                    v = self.c[y][x]
                    self.c[y][x] = tuple(v[i] + (cor[i] - v[i]) * p for i in range(3))

    def risco(self, rng, passos, fundo, escuro, largo=1.4):
        x, y = rng.uniform(0, L), rng.uniform(0, L)
        ang = rumo = rng.uniform(0, math.tau)
        for _ in range(passos):
            for dy in range(-2, 3):
                for dx in range(-2, 3):
                    p = max(0.0, 1.0 - math.hypot(dx, dy) / largo)
                    if p > 0:
                        yy, xx = int(y + dy) % L, int(x + dx) % L
                        self.a[yy][xx] = min(self.a[yy][xx], -fundo * p)
                        self.t[yy][xx] = min(self.t[yy][xx], self.t[yy][xx] * (1 - escuro * 0.5 * p))
            ang += rng.uniform(-0.28, 0.28) - 0.06 * math.sin(ang - rumo)
            x += math.cos(ang)
            y += math.sin(ang)


def blocos(rng, l, larg, alt, junta, desloca, variacao, bisel=3.0, tinta=0.0, fundo=1.6, junta_tom=0.55):
    """Peças assentadas (tijolo, azulejo, bloquete), com junta funda e quina arredondada."""
    tons = {}
    for y in range(L):
        fila = y // alt
        for x in range(L):
            xx = (x + (larg // 2 if desloca and fila % 2 else 0)) % L
            col = xx // larg
            if (fila, col) not in tons:
                k = rng.uniform(-variacao, variacao)
                q = rng.uniform(-tinta, tinta)
                tons[(fila, col)] = (k, (1 + q, 1.0, 1 - q))
            d = min(xx % larg, larg - 1 - xx % larg, y % alt, alt - 1 - y % alt) - junta
            k, cor = tons[(fila, col)]
            if d < 0:
                l.a[y][x] -= fundo
                l.t[y][x] = junta_tom
                l.r[y][x] = 0.95
            else:
                l.a[y][x] -= fundo * max(0.0, 1.0 - d / bisel) ** 2
                l.t[y][x] += k
                l.c[y][x] = cor


def reboco(rng):
    l = Ladrilho(0.86, 0.92)
    l.somar(campo(rng, 64, 3), 0.5, 0.06)
    l.somar(campo(rng, 8, 2), 0.7, 0.03)
    l.tingir(campo(rng, 64, 2), (0.93, 0.9, 0.84), 0.15, 0.7)
    return l


def concreto(rng):
    l = Ladrilho(0.86, 0.86)
    l.somar(campo(rng, 64, 3), 0.4, 0.07, -0.12)
    l.somar(campo(rng, 4, 2), 0.35, 0.05)
    l.tingir(campo(rng, 128, 3), (0.9, 0.92, 0.95), 0.0, 0.6)
    for _ in range(90):
        x, y, r = rng.randrange(L), rng.randrange(L), rng.uniform(0.8, 2.2)
        for dy in range(-3, 4):
            for dx in range(-3, 4):
                p = max(0.0, 1 - math.hypot(dx, dy) / r)
                l.a[(y + dy) % L][(x + dx) % L] -= 1.2 * p
                l.t[(y + dy) % L][(x + dx) % L] -= 0.15 * p
    for _ in range(3):
        l.risco(rng, 110, 1.6, 0.5)
    for i in range(L):
        for k, f in ((0, 1.0), (1, 1.0), (2, 0.5), (L - 1, 0.5)):
            for yy, xx in ((k, i), (i, k)):
                l.a[yy][xx] = -2.0 * f
                l.t[yy][xx] -= 0.2 * f
    return l


def asfalto(rng):
    l = Ladrilho(0.82, 0.88)
    grao = campo(rng, 4, 2)
    l.somar(grao, 1.5, 0.1, -0.1)
    l.somar(campo(rng, 64, 2), 0.2, 0.05)
    for _ in range(900):
        x, y, v = rng.randrange(L), rng.randrange(L), rng.uniform(-0.18, 0.22)
        for dy in range(2):
            for dx in range(2):
                l.t[(y + dy) % L][(x + dx) % L] += v
                l.a[(y + dy) % L][(x + dx) % L] += v * 3
    for _ in range(2):
        l.risco(rng, 130, 2.4, 0.6, 1.8)
    return l


def tijolo(rng):
    l = Ladrilho(0.8, 0.88)
    blocos(rng, l, 64, 32, 2, True, 0.09, 4.0, 0.05, 2.2, 0.9)
    l.somar(campo(rng, 4, 2), 0.7, 0.05)
    l.somar(campo(rng, 32, 2), 0.3, 0.05)
    return l


def madeira(rng):
    l = Ladrilho(0.84, 0.72)
    ondas = campo(rng, 64, 2)
    fino = campo(rng, 4, 1)
    for tabua in range(4):
        base, fase = rng.uniform(-0.09, 0.07), rng.uniform(0, 6)
        q = rng.uniform(-0.04, 0.05)
        ny, nx = rng.randrange(40, 216), 32 + rng.uniform(-8, 8)
        for y in range(L):
            for x in range(tabua * 64, tabua * 64 + 64):
                u = x - tabua * 64
                no = math.exp(-(((u - nx) / 9) ** 2 + ((y - ny) / 16) ** 2))
                veio = math.sin(u * 0.42 + ondas[y][x] * 5 + fase + no * 7)
                l.a[y][x] += veio * 0.45 + fino[y // 6 % L][x] * 0.35
                l.t[y][x] += base + veio * 0.045 + fino[y // 6 % L][x] * 0.05 - no * 0.16
                l.c[y][x] = (1 + q, 1.0, 1 - q)
                d = min(u, 63 - u)
                if d < 3:
                    l.a[y][x] -= (3 - d) * 1.0
                    l.t[y][x] -= (3 - d) * 0.13
        for py in (14, 241):
            for px in (15, 48):
                for dy in range(-3, 4):
                    for dx in range(-3, 4):
                        if math.hypot(dx, dy) < 3:
                            l.t[py + dy][tabua * 64 + px + dx] = 0.42
                            l.r[py + dy][tabua * 64 + px + dx] = 0.4
                            l.a[py + dy][tabua * 64 + px + dx] = -0.8
    return l


def azulejo(rng):
    l = Ladrilho(0.93, 0.16)
    blocos(rng, l, 64, 64, 2, False, 0.035, 5.0, 0.012, 1.8, 0.6)
    l.somar(campo(rng, 64, 2), 0.25, 0.0, 0.05)
    l.risco(rng, 60, 0.8, 0.35, 1.1)
    return l


def chapa(rng):
    l = Ladrilho(0.8, 0.42)
    l.somar(campo(rng, 64, 3), 0.1, 0.05, 0.18)
    for cy in range(0, L, 32):
        for cx in range(0, L, 32):
            s = 1 if ((cx + cy) // 32) % 2 == 0 else -1
            for y in range(32):
                for x in range(32):
                    u, v = x - 15.5, y - 15.5
                    p, q = (u + v * s) * 0.7071, (u - v * s) * 0.7071
                    h = max(0.0, 1.0 - (p / 11) ** 2 - (q / 3.6) ** 2)
                    if h > 0:
                        l.a[cy + y][cx + x] += 2.4 * math.sqrt(h)
                        l.t[cy + y][cx + x] += 0.12 * h
                        l.r[cy + y][cx + x] -= 0.12 * h
    return l


def grama(rng):
    l = Ladrilho(0.72, 0.95)
    l.somar(campo(rng, 64, 2), 0.4, 0.08)
    for _ in range(2600):
        x, y, v = rng.uniform(0, L), rng.randrange(L), rng.uniform(-0.16, 0.26)
        curva, n = rng.uniform(-0.35, 0.35), rng.randint(6, 15)
        for k in range(n):
            yy, xx = (y - k) % L, int(x + curva * k) % L
            l.t[yy][xx] = 0.74 + v * (0.4 + k / n)
            l.a[yy][xx] = 0.5 + v * 5 * k / n
    l.tingir(campo(rng, 64, 2), (1.12, 1.02, 0.8), 0.1, 0.8)
    return l


def terra(rng):
    l = Ladrilho(0.82, 0.95)
    l.somar(campo(rng, 64, 3), 1.3, 0.1)
    l.somar(campo(rng, 8, 2), 1.0, 0.07)
    for _ in range(120):
        x, y, r = rng.randrange(L), rng.randrange(L), rng.uniform(1.5, 4.5)
        v = rng.uniform(0.0, 0.16)
        for dy in range(-5, 6):
            for dx in range(-5, 6):
                h = 1 - (dx * dx + dy * dy) / (r * r)
                if h > 0:
                    yy, xx = (y + dy) % L, (x + dx) % L
                    l.a[yy][xx] = 1.6 * math.sqrt(h)
                    l.t[yy][xx] = 0.84 + v
    return l


def ondulado(rng):
    l = Ladrilho(0.82, 0.45)
    for y in range(L):
        for x in range(L):
            s = math.sin(x / 32.0 * math.tau)
            l.a[y][x] = s * 4.0
            l.t[y][x] = 0.84 + s * 0.09
    m = campo(rng, 64, 3)
    l.somar(m, 0.0, 0.05, 0.25)
    l.tingir(m, (1.05, 0.82, 0.62), 0.25, 0.8)
    return l


def bloquete(rng):
    l = Ladrilho(0.87, 0.88)
    blocos(rng, l, 64, 32, 3, True, 0.06, 5.0, 0.02, 2.6, 0.55)
    l.somar(campo(rng, 4, 2), 0.6, 0.05)
    l.tingir(campo(rng, 64, 2), (0.86, 0.95, 0.8), 0.2, 0.9)
    return l


def listras(rng):
    l = Ladrilho(0.9, 0.55)
    gasto = campo(rng, 16, 3)
    for y in range(L):
        for x in range(L):
            claro = ((x + y) // 32) % 2 == 0
            g = max(0.0, gasto[y][x] - 0.25) * 1.2
            l.t[y][x] = (1.0 - g * 0.6) if claro else (0.22 + g * 0.4)
            l.a[y][x] = -g * 1.2
    l.somar(campo(rng, 4, 1), 0.2, 0.02, 0.05)
    return l


def calcada(rng):
    l = Ladrilho(0.8, 0.55)
    tons = {}
    for y in range(L):
        for x in range(L):
            j = (int(3 * math.sin(y * 0.19 + x // 16)), int(3 * math.sin(x * 0.17 + y // 16 * 2)))
            px, py = (x + j[0]) % L, (y + j[1]) % L
            cx, cy = px // 16, py // 16
            onda = math.sin((cx + 0.5) / 16 * math.tau * 2) * 28.0
            clara = int((cy * 16 + 8 + onda) // 64) % 2 == 0
            if (cx, cy) not in tons:
                tons[(cx, cy)] = rng.uniform(-0.06, 0.06)
            d = min(px % 16, 15 - px % 16, py % 16, 15 - py % 16)
            l.t[y][x] = (0.95 if clara else 0.6) + tons[(cx, cy)] - (0.14 if d < 1 else 0.0)
            l.a[y][x] = -1.8 * max(0.0, 1 - d / 3.5) ** 2 + tons[(cx, cy)] * 4
            if d < 1:
                l.r[y][x] = 0.95
    l.somar(campo(rng, 4, 1), 0.3, 0.02)
    return l


def pichado(rng):
    l = concreto(rng)
    for _ in range(12):
        x0, y0, largo, comprido = rng.randrange(L), rng.randrange(L), rng.randint(6, 22), rng.randint(60, 190)
        for k in range(comprido):
            for dx in range(largo):
                y, x = (y0 + k) % L, (x0 + dx) % L
                p = math.sin(math.pi * (dx + 0.5) / largo) * (1 - k / comprido)
                l.t[y][x] *= 1 - 0.13 * p
                l.r[y][x] -= 0.08 * p
    return l


def pedra(rng):
    l = Ladrilho(0.8, 0.85)
    centros = [(rng.uniform(0, L), rng.uniform(0, L), rng.uniform(-0.12, 0.12), rng.uniform(-0.03, 0.04)) for _ in range(18)]
    for y in range(L):
        for x in range(L):
            d1 = d2 = 1e9
            dono = centros[0]
            for c in centros:
                dx, dy = abs(x - c[0]), abs(y - c[1])
                d = min(dx, L - dx) ** 2 + min(dy, L - dy) ** 2
                if d < d1:
                    d1, d2, dono = d, d1, c
                elif d < d2:
                    d2 = d
            borda = math.sqrt(d2) - math.sqrt(d1)
            p = max(0.0, 1 - borda / 11)
            l.a[y][x] = -3.2 * p * p + dono[2] * 5
            l.t[y][x] = 0.84 + dono[2] - (0.3 if borda < 4 else 0.0)
            l.c[y][x] = (1 + dono[3], 1.0, 1 - dono[3])
    l.somar(campo(rng, 16, 3), 1.0, 0.06)
    return l


def ferrugem(rng):
    l = Ladrilho(0.85, 0.5)
    m = campo(rng, 64, 4)
    l.somar(campo(rng, 8, 2), 0.35, 0.04, 0.1)
    for y in range(L):
        for x in range(L):
            p = min(1.0, max(0.0, (m[y][x] - 0.02) * 5))
            l.r[y][x] += 0.42 * p
            l.t[y][x] -= 0.12 * p
            l.a[y][x] -= 0.8 * p
    l.tingir(m, (1.12, 0.8, 0.56), 0.02, 0.25)
    for _ in range(14):
        x0, y0, comprido = rng.randrange(L), rng.randrange(L), rng.randint(40, 130)
        for k in range(comprido):
            for dx in range(-2, 3):
                p = (1 - abs(dx) / 3) * (1 - k / comprido)
                l.t[(y0 + k) % L][(x0 + dx) % L] -= 0.16 * p
    return l


GERADORES = [reboco, concreto, asfalto, tijolo, madeira, azulejo, chapa, grama, terra, ondulado, bloquete, listras, calcada,
             pichado, pedra, ferrugem]


def byte(v):
    return max(0, min(255, int(v * 255 + 0.5)))


def fazer(i):
    l = GERADORES[i](random.Random(4000 + i))
    # Mesma média do atlas do PS1: trocar de estilo não clareia nem escurece o lugar.
    ajuste = 0.0 if GERADORES[i] in (listras, calcada) else 0.85 - sum(map(sum, l.t)) / (L * L)
    cor, relevo = [], []
    for y in range(L):
        c, r = bytearray(), bytearray()
        for x in range(L):
            t = l.t[y][x] + ajuste
            c += bytes(byte(t * k) for k in l.c[y][x])
            dx = (l.a[y][(x + 1) % L] - l.a[y][x - 1]) * 0.5
            dy = (l.a[(y + 1) % L][x] - l.a[y - 1][x]) * 0.5
            n = 1.0 / math.sqrt(dx * dx + dy * dy + 1.0)
            r += bytes((byte(0.5 - dx * n * 0.5), byte(0.5 - dy * n * 0.5), byte(max(0.06, min(1.0, l.r[y][x])))))
        cor.append(bytes(c))
        relevo.append(bytes(r))
    return cor, relevo


def gravar(nome, folhas):
    linhas = bytearray()
    for fila in range(4):
        for y in range(L):
            linhas.append(0)
            for col in range(4):
                linhas += folhas[fila * 4 + col][y]

    def bloco(tipo, dados):
        return struct.pack(">I", len(dados)) + tipo + dados + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF)

    with open(os.path.join(PASTA, nome), "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + bloco(b"IHDR", struct.pack(">IIBBBBB", L * 4, L * 4, 8, 2, 0, 0, 0))
                + bloco(b"IDAT", zlib.compress(bytes(linhas), 9)) + bloco(b"IEND", b""))
    print("gerado: recursos/texturas/" + nome)


if __name__ == "__main__":
    if sys.argv[1:]:
        PASTA = sys.argv[1]
    with Pool(3) as grupo:
        prontos = grupo.map(fazer, range(16), 1)
    gravar("bonito_cor.png", [p[0] for p in prontos])
    gravar("bonito_relevo.png", [p[1] for p in prontos])
