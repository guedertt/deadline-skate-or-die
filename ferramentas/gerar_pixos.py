"""Pinta os pixos do jogo (recursos/pixos/*.png): tinta de spray de verdade, para usar em Decal.

Cada letra é uma lista de traços (a mesma grade 4 x 10 da fonte Pixo Bode). O jato anda por cima do traço
carimbando tinta: borda borrada, névoa em volta, falha onde a mão passou rápido, acúmulo nas curvas e um
ou outro escorrido fino no fim do traço vertical.

Estilos (pasta/arquivo = <estilo>_<texto>.png):
  pixo   frases soltas, letra alta e reta, uma cor só (branca aqui; o jogo dá a cor)
  tag    a assinatura de cada skatista (com o tempo de cada ponto do traço em tempo_<id>.png)
  turma  as quatro turmas rivais, cada uma com a sua letra
  bomb   letra gorda colorida, só nos muros grandes (nome da fase)
  chao   nomes das linhas de combo e dos gaps, pintados no piso
  vez    "DA VEZ: ... x3" no alto do muro de taguear
  tinta  retângulo cinza da prefeitura e risco de atropelo

Os textos saem do próprio código do jogo (FRASES_GRAFITE, nomes_das_linhas, gap(...), manobras), então basta
rodar de novo quando algum mudar; os testes avisam se faltar pintura.

Python puro. Uso, na raiz do projeto:
    python -I ferramentas/gerar_pixos.py [filtro]
"""
import glob
import importlib.util
import math
import multiprocessing
import os
import random
import re
import struct
import sys
import unicodedata
import zlib

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "recursos", "pixos")

_mod = importlib.util.spec_from_file_location("gerar_fonte_pixo", os.path.join(RAIZ, "ferramentas", "gerar_fonte_pixo.py"))
fonte = importlib.util.module_from_spec(_mod)
_mod.loader.exec_module(fonte)
fonte.glifos_compostos()
G = fonte.G
LARGURAS = fonte.LARGURAS

# Altura da letra, em pontos da imagem, em cada estilo (o jogo usa para dar o tamanho em metros:
# scripts/fases/pixo/pixo.gd, ALTURA_DA_LETRA).
ALTURA = {"pixo": 96, "tag": 170, "turma": 96, "bomb": 150, "nome": 96, "chao": 52, "vez": 52}

SKATISTAS = {"bode": "BODE", "rata": "RATA", "tijolo": "TIJOLO", "corre": "CORRE", "marrom": "MARROM", "fominha": "FOMINHA"}
TURMAS = {"insones": "INSONES", "laje_fria": "LAJE FRIA", "mao_suja": "MÃO SUJA", "resto_de_nada": "RESTO DE NADA"}
# Nome da fase em letra gorda: miolo de cima, miolo de baixo, contorno fino.
BOMBS = {
    "PISTA VELHA": ((255, 150, 60), (240, 80, 70), (70, 30, 60)),
    "PIZZARIA 24H": ((255, 215, 90), (240, 90, 50), (90, 25, 30)),
    "METRÔ LINHA FINAL": ((120, 220, 255), (50, 110, 220), (25, 30, 80)),
    "GLUB PARK": ((190, 255, 110), (40, 180, 110), (20, 60, 70)),
    "USINA NUCLEAR": ((255, 235, 90), (230, 160, 30), (50, 50, 40)),
    "MARCO ZERO": ((235, 225, 215), (170, 150, 150), (90, 25, 25)),
    "SKATE OR DIE": ((255, 120, 190), (170, 60, 200), (45, 25, 70)),
    "REMA OU MORRE": ((140, 240, 230), (40, 150, 190), (25, 40, 70)),
    "OFICINA": ((255, 200, 80), (235, 110, 40), (70, 30, 30)),
}


def apelido(texto):
    """Nome de arquivo: sem acento, minúsculo, com _ no lugar do resto."""
    limpo = unicodedata.normalize("NFD", texto).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "_", limpo).strip("_")


# --- Tela ------------------------------------------------------------------------------------------------
class Tela:
    def __init__(self, largura, altura):
        self.l = largura
        self.a = altura
        self.tinta = [bytearray(largura) for _ in range(altura)]
        self.tempo = None  # quando cada ponto foi pintado (só nas tags)

    def ponto(self, x, y, v):
        x, y = int(x), int(y)
        if 0 <= x < self.l and 0 <= y < self.a and v > self.tinta[y][x]:
            self.tinta[y][x] = v

    def carimbo(self, cx, cy, raio, forca, quando=0):
        """Bola de tinta com a borda borrada."""
        fora = raio * 1.45 + 1.0
        dentro = raio * 0.62
        for y in range(max(0, int(cy - fora)), min(self.a, int(cy + fora) + 2)):
            linha = self.tinta[y]
            dy2 = (y - cy) ** 2
            for x in range(max(0, int(cx - fora)), min(self.l, int(cx + fora) + 2)):
                d = math.sqrt((x - cx) ** 2 + dy2)
                if d >= fora:
                    continue
                f = 1.0 if d <= dentro else 1.0 - (d - dentro) / (fora - dentro)
                v = int(255 * forca * f * f * (3 - 2 * f))
                if v > linha[x]:
                    linha[x] = v
                    if self.tempo is not None and v > 40 and self.tempo[y][x] == 255:
                        self.tempo[y][x] = quando


def jato(tela, pontos, raio, rng, quando=(0, 0), escorre=0.0, cheio=1.0):
    """Um traço de spray. `quando` = (começo, fim) de 0 a 250."""
    total = sum(math.dist(pontos[i], pontos[i + 1]) for i in range(len(pontos) - 1)) or 1.0
    andou = 0.0
    fase = rng.uniform(0, 6.28)
    for i in range(len(pontos) - 1):
        (ax, ay), (bx, by) = pontos[i], pontos[i + 1]
        comp = math.dist(pontos[i], pontos[i + 1])
        n = max(1, int(comp / max(1.0, raio * 0.35)))
        # A mão corre no meio do traço comprido: tinta mais rala ali.
        pressa = min(1.0, comp / (raio * 22.0)) * rng.uniform(0.2, 0.7)
        torto = rng.uniform(-0.35, 0.35) * raio
        for k in range(n + 1):
            t = k / n
            meio = math.sin(math.pi * t)
            nx, ny = -(by - ay) / (comp or 1), (bx - ax) / (comp or 1)
            x = ax + (bx - ax) * t + nx * torto * meio
            y = ay + (by - ay) * t + ny * torto * meio
            falha = 0.5 + 0.5 * math.sin(fase + (andou + comp * t) / (raio * 2.3)) * math.sin(fase * 1.7 + (andou + comp * t) / (raio * 5.1))
            forca = cheio * (0.97 - 0.42 * pressa * meio * falha)
            acumulo = 1.0 + 0.16 * max(0.0, 1.0 - min(t, 1 - t) * comp / (raio * 2.5))
            q = int(quando[0] + (quando[1] - quando[0]) * (andou + comp * t) / total)
            tela.carimbo(x, y, raio * acumulo * (1.0 - 0.1 * pressa * meio), forca, q)
            # Névoa: gotinhas em volta do jato.
            for _ in range(2 if rng.random() < 0.8 else 5):
                d = raio * (1.3 + abs(rng.gauss(0, 1.15)))
                a = rng.uniform(0, 6.283)
                tela.ponto(x + math.cos(a) * d, y + math.sin(a) * d, int(rng.uniform(25, 120) * cheio))
        andou += comp
    if escorre > 0.0:
        fx, fy = max(pontos[-2:], key=lambda p: p[1])
        escorrido(tela, fx + rng.uniform(-0.4, 0.4) * raio, fy, raio, escorre, rng, int(quando[1]))


def escorrido(tela, x, y, raio, comprimento, rng, quando=0):
    """Fio fino e torto que desce de onde a tinta acumulou, com a gota no fim."""
    fino = max(0.75, raio * 0.17)
    passos = int(comprimento)
    vai = 0.0
    for i in range(passos):
        vai += rng.uniform(-0.12, 0.12)
        vai *= 0.96
        x += vai * 0.5
        y += 1.0
        grosso = fino * (1.5 - 0.8 * min(1.0, i / max(1.0, passos * 0.3)))
        tela.carimbo(x, y, grosso, 0.92 - 0.25 * i / passos, quando)
    tela.carimbo(x, y, fino * 1.9, 0.95, quando)


# --- Letras ----------------------------------------------------------------------------------------------
def largura_da_letra(c):
    return 3.4 if c == " " else LARGURAS.get(c, 4) + 1.15


def tracos_da_frase(linhas, alto, rng, muda=None, entre=1.0, entrelinha=1.22):
    """Lista de [pontos, vertical no fim] em pontos da imagem (y para baixo), começando em (0, 0)."""
    u = alto / 10.0
    saida = []
    larguras = [sum(largura_da_letra(c) * entre for c in l) * u for l in linhas]
    maior = max(larguras)
    for n, linha in enumerate(linhas):
        x = (maior - larguras[n]) * rng.choice([0.0, 0.5, 0.5])
        base = alto * (1 + n * entrelinha)
        for i, c in enumerate(linha):
            if c != " ":
                if c not in G:
                    raise ValueError("a letra %r não existe na fonte de pixo (%s)" % (c, linha))
                alt = rng.uniform(0.93, 1.07)
                sobe = rng.uniform(-0.25, 0.25)
                for traco in G[c]:
                    pts = []
                    for px, py in traco:
                        py = py * alt + sobe
                        if muda:
                            px, py = muda(px, py, i, len(linha), c)
                        pts.append((x + (px + rng.uniform(-0.09, 0.09)) * u, base - (py + rng.uniform(-0.09, 0.09)) * u))
                    desce = abs(traco[-1][0] - traco[-2][0]) < 0.3 and traco[-1][1] < 1.5
                    saida.append([pts, desce])
            x += largura_da_letra(c) * entre * u
    return saida


def caixa(tracos, folga):
    xs = [p[0] for t in tracos for p in t[0]]
    ys = [p[1] for t in tracos for p in t[0]]
    return min(xs) - folga, min(ys) - folga, max(xs) + folga, max(ys) + folga


def quebrar(texto, ate):
    """Quebra a frase em fileiras de até `ate` letras."""
    linhas = [""]
    for palavra in texto.split(" "):
        if linhas[-1] and len(linhas[-1]) + 1 + len(palavra) > ate:
            linhas.append("")
        linhas[-1] = (linhas[-1] + " " + palavra).strip()
    return linhas


def pintar(tracos, raio, rng, escorre=0.12, pe=0.0, com_tempo=False, falhas=False):
    """Pinta todos os traços numa tela justa. Devolve (tela, traços já na posição da tela)."""
    folga = raio * 4.0
    x0, y0, x1, y1 = caixa(tracos, folga)
    y1 += pe
    tela = Tela(int(x1 - x0) + 1, int(y1 - y0) + 1)
    if com_tempo:
        tela.tempo = [bytearray(b"\xff" * tela.l) for _ in range(tela.a)]
    postos = [([(px - x0, py - y0) for px, py in t[0]], t[1]) for t in tracos]
    total = sum(math.dist(p[i], p[i + 1]) for p, _ in postos for i in range(len(p) - 1)) or 1.0
    andou = 0.0
    for pts, desce in postos:
        comp = sum(math.dist(pts[i], pts[i + 1]) for i in range(len(pts) - 1))
        quando = (250.0 * andou / total, 250.0 * (andou + comp) / total)
        fio = rng.uniform(0.25, 1.0) * pe if pe > 0 and desce and rng.random() < escorre else 0.0
        if falhas:  # traço quebrado: a lata estava no fim
            for i in range(len(pts) - 1):
                (ax, ay), (bx, by) = pts[i], pts[i + 1]
                corte = rng.uniform(0.08, 0.2)
                jato(tela, [(ax + (bx - ax) * corte * 0.4, ay + (by - ay) * corte * 0.4),
                            (bx - (bx - ax) * corte, by - (by - ay) * corte)], raio, rng, quando, 0.0, rng.uniform(0.7, 1.0))
        else:
            jato(tela, pts, raio, rng, quando, fio)
        andou += comp
    return tela, postos


# --- Letra de cada turma -----------------------------------------------------------------------------------
def turma(id_da_turma, rng):
    texto = TURMAS[id_da_turma]
    alto = ALTURA["turma"]
    u = alto / 10.0
    if id_da_turma == "insones":  # finos e altos, a primeira e a última letra crescem; traço por cima de tudo
        def muda(x, y, i, n, c):
            y = y * 1.18 if y > 5 else y
            if i in (0, n - 1):
                y = y * 1.0 - (2.4 if y < 1 else 0.0)
            return x * 0.72 + y * 0.09, y
        t = tracos_da_frase([texto], alto, rng, muda, 0.8)
        x0, _, x1, _ = caixa(t, 0)
        t.append([[(x0 - u, -alto * 0.32), (x1 + u * 2, -alto * 0.40)], False])
        for i in range(3):  # olho aberto em cima
            t.append([[(x0 + (x1 - x0) * 0.5 + (i - 1) * u * 1.2, -alto * 0.45), (x0 + (x1 - x0) * 0.5 + (i - 1) * u * 1.6, -alto * 0.62)], False])
        return pintar(t, alto * 0.05, rng, 0.25, alto * 0.45)[0]
    if id_da_turma == "laje_fria":  # larga e achatada, com duas linhas de laje embaixo
        def muda(x, y, i, n, c):
            return x * 1.22, y * 0.72
        t = tracos_da_frase([texto], alto, rng, muda, 1.2)
        x0, _, x1, _ = caixa(t, 0)
        t.append([[(x0 - u, alto * 1.12), (x1 + u, alto * 1.12)], False])
        t.append([[(x0 - u, alto * 1.12), (x0 - u, alto * 1.32), (x1 + u, alto * 1.32), (x1 + u, alto * 1.12)], True])
        return pintar(t, alto * 0.062, rng, 0.08, alto * 0.25)[0]
    if id_da_turma == "mao_suja":  # torta, gorda, pingando
        def muda(x, y, i, n, c):
            return x + math.sin(y * 0.6 + i) * 0.35, y + math.sin(i * 2.1) * 0.9
        t = tracos_da_frase([texto], alto, rng, muda, 1.02)
        x0, _, x1, _ = caixa(t, 0)
        for k in range(4):  # quatro dedos arrastados
            t.append([[(x1 + u * (1.6 + k * 1.3), alto * (0.18 + 0.05 * (k % 2))), (x1 + u * (1.4 + k * 1.3), alto * 0.95)], True])
        return pintar(t, alto * 0.075, rng, 0.75, alto * 0.7)[0]
    # resto_de_nada: deitada para trás, traço falhado, duas fileiras
    def muda(x, y, i, n, c):
        return x - y * 0.13, y
    t = tracos_da_frase(["RESTO", "DE NADA"], alto, rng, muda, 0.95, 1.18)
    return pintar(t, alto * 0.055, rng, 0.0, 0.0, False, True)[0]


# --- Assinatura de cada skatista -----------------------------------------------------------------------------
def tag(id_do_skatista, rng):
    texto = SKATISTAS[id_do_skatista]
    alto = ALTURA["tag"]
    u = alto / 10.0
    largo = {"bode": 0.95, "rata": 0.85, "tijolo": 0.82, "corre": 0.95, "marrom": 0.82, "fominha": 0.8}[id_do_skatista]

    def muda(x, y, i, n, c):
        if id_do_skatista == "corre":
            return x * largo + y * 0.22, y
        if id_do_skatista == "rata":
            return x * largo + (y * 0.1), y * (1.1 if i in (0, n - 1) else 0.92)
        if id_do_skatista == "marrom":
            return x * largo, y * (1.12 if i in (0, n - 1) else 0.86)
        return x * largo, y
    t = tracos_da_frase([texto], alto, rng, muda, largo)
    x0, y0, x1, y1 = caixa(t, 0)
    m = (x0 + x1) * 0.5
    if id_do_skatista == "bode":  # os chifres em cima
        for l in (-1, 1):
            t.append([[(m + l * u * 1.2, y0 - u * 0.5), (m + l * u * 3.6, y0 - u * 1.6), (m + l * u * 4.6, y0 - u * 3.8), (m + l * u * 3.4, y0 - u * 4.6)], False])
        t.append([[(m - u * 0.9, y1 + u * 1.0), (m, y1 + u * 3.0), (m + u * 0.9, y1 + u * 1.0)], True])  # a barbicha
    elif id_do_skatista == "rata":  # orelhas no começo e o rabo por baixo
        for k in (0.4, 2.9):
            t.append([[(x0 + u * k, y0 - u * 0.4), (x0 + u * (k + 0.2), y0 - u * 2.2), (x0 + u * (k + 1.7), y0 - u * 2.2), (x0 + u * (k + 1.8), y0 - u * 0.4)], False])
        t.append([[(x1, y1), (x1 + u * 1.5, y1 + u * 1.3), (m, y1 + u * 1.9), (x0, y1 + u * 1.3), (x0 - u, y1 + u * 2.6), (x0 + u * 1.4, y1 + u * 3.1)], False])
    elif id_do_skatista == "tijolo":  # moldura de tijolos
        a, b = y1 + u * 0.9, y1 + u * 2.5
        t.append([[(x0 - u * 0.5, a), (x1 + u * 0.5, a), (x1 + u * 0.5, b), (x0 - u * 0.5, b), (x0 - u * 0.5, a)], True])
        for k in (0.28, 0.55, 0.8):
            t.append([[(x0 + (x1 - x0) * k, a), (x0 + (x1 - x0) * k, b)], True])
    elif id_do_skatista == "corre":  # riscos de velocidade e a seta
        for k, l in ((0.25, 4.6), (0.5, 3.2), (0.75, 5.2)):
            t.append([[(x0 - u * l, y0 + (y1 - y0) * k), (x0 - u * 0.6, y0 + (y1 - y0) * k)], False])
        t.append([[(x0 + u, y1 + u * 1.3), (x1 + u * 2.0, y1 + u * 1.1)], False])
        t.append([[(x1 + u * 0.4, y1 - u * 0.1), (x1 + u * 2.2, y1 + u * 1.1), (x1 + u * 0.4, y1 + u * 2.5)], False])
    elif id_do_skatista == "fominha":  # o fone de latinhas em cima e a espiral do pião por baixo
        t.append([[(m - u * 2.6, y0 - u * 0.5), (m - u * 2.2, y0 - u * 2.2), (m, y0 - u * 3.2), (m + u * 2.2, y0 - u * 2.2), (m + u * 2.6, y0 - u * 0.5)], False])
        for l in (-1, 1):
            t.append([[(m + l * u * 2.0, y0 - u * 1.3), (m + l * u * 3.3, y0 - u * 1.3), (m + l * u * 3.3, y0 - u * 0.2), (m + l * u * 2.0, y0 - u * 0.2), (m + l * u * 2.0, y0 - u * 1.3)], False])
        t.append([[(m + math.cos(k * 0.7) * u * (2.3 - k * 0.11), y1 + u * 2.3 + math.sin(k * 0.7) * u * (1.3 - k * 0.06)) for k in range(18)], False])
    else:  # a estrela da camiseta e o grifo
        cx, cy, r = m, y0 - u * 2.1, u * 1.9
        pts = [(cx + math.sin(k * 2.5133) * r, cy - math.cos(k * 2.5133) * r) for k in range(6)]
        t.append([pts, False])
        t.append([[(x0 - u, y1 + u * 1.1), (x1 + u, y1 + u * 0.7), (x0 + u, y1 + u * 2.2)], False])
    return pintar(t, alto * 0.045, rng, 0.4, alto * 0.22, True)


# --- Letra gorda ----------------------------------------------------------------------------------------------
def bomb(texto, rng):
    cima, baixo, borda = BOMBS[texto]
    alto = ALTURA["bomb"]
    u = alto / 10.0
    linhas = quebrar(texto, 9)
    gordo = u * 1.12
    larg = [sum((largura_da_letra(c) + 0.95) for c in l) * u * 0.92 for l in linhas]
    maior = max(larg)
    folga = int(gordo * 3.4)
    L, A = int(maior + folga * 2), int(alto * (len(linhas) * 1.42 - 0.3) + folga * 2 + alto * 0.2)
    cor = [[None] * L for _ in range(A)]
    fora = gordo + u * 0.34
    for n, linha in enumerate(linhas):
        x = folga + (maior - larg[n]) * 0.5 + u * 0.3
        for i, c in enumerate(linha):
            if c != " ":
                base = folga + alto * (1 + n * 1.42) + (u * 0.7 if i % 2 else -u * 0.4)
                giro = rng.uniform(-0.09, 0.09)
                segs = []
                for traco in G[c]:
                    pts = []
                    for px, py in traco:
                        dx, dy = (px - 2) * u * 1.02, (py - 5) * u * 0.92
                        pts.append((x + 2 * u + dx * math.cos(giro) - dy * math.sin(giro), base - 5 * u - dx * math.sin(giro) - dy * math.cos(giro)))
                    segs += [(pts[k], pts[k + 1]) for k in range(len(pts) - 1)]
                xs = [p[0] for s in segs for p in s]
                ys = [p[1] for s in segs for p in s]
                for y in range(max(0, int(min(ys) - fora - 3)), min(A, int(max(ys) + fora + 4))):
                    for xx in range(max(0, int(min(xs) - fora - 3)), min(L, int(max(xs) + fora + 4))):
                        d = 1e9
                        for (ax, ay), (bx, by) in segs:
                            vx, vy = bx - ax, by - ay
                            q = vx * vx + vy * vy
                            t = 0.0 if q == 0 else max(0.0, min(1.0, ((xx - ax) * vx + (y - ay) * vy) / q))
                            e = math.hypot(xx - ax - vx * t, y - ay - vy * t)
                            if e < d:
                                d = e
                        if d >= fora + 2.5:
                            continue
                        if d <= gordo:
                            f = max(0.0, min(1.0, (y - (base - alto)) / alto))
                            f = max(0.0, min(1.0, f + 0.10 * math.sin(xx * 0.05 + y * 0.021)))
                            c3 = [cima[k] + (baixo[k] - cima[k]) * f for k in range(3)]
                            # Brilho de spray claro no alto de cada letra.
                            if d < gordo * 0.36 and y < base - alto * 0.62:
                                c3 = [v + (255 - v) * 0.55 * (1 - d / (gordo * 0.36)) for v in c3]
                            if d > gordo - 2:
                                m = (d - gordo + 2) / 2
                                c3 = [c3[k] + (borda[k] - c3[k]) * m for k in range(3)]
                            cor[y][xx] = (c3[0], c3[1], c3[2], 246)
                        else:
                            v = 246 if d < fora else 246 * max(0.0, 1 - (d - fora) / 2.5)
                            velho = cor[y][xx]
                            if velho is None or v >= velho[3] or d < fora:
                                cor[y][xx] = (borda[0], borda[1], borda[2], v)
            x += (largura_da_letra(c) + 0.95) * u * 0.92
    # Névoa da cor de cima em volta, e falhas de tinta por dentro.
    pintados = [(x, y) for y in range(0, A, 5) for x in range(0, L, 5) if cor[y][x]]
    for x, y in pintados:
        for _ in range(3):
            d, a = abs(rng.gauss(0, fora * 0.9)), rng.uniform(0, 6.283)
            i, j = int(x + math.cos(a) * d), int(y + math.sin(a) * d)
            if 0 <= i < L and 0 <= j < A and cor[j][i] is None:
                cor[j][i] = (*cima, rng.uniform(20, 95))
    pixels = bytearray()
    for y in range(A):
        pixels.append(0)
        for x in range(L):
            c4 = cor[y][x] or (*borda, 0)
            g = rng.uniform(-9, 9)
            pixels += bytes((_b(c4[0] + g), _b(c4[1] + g), _b(c4[2] + g), _b(c4[3] - (rng.uniform(0, 26) if c4[3] > 200 else 0))))
    return pixels, L, A


def _b(v):
    return 0 if v < 0 else (255 if v > 255 else int(v))


# --- Tinta da prefeitura e atropelo -----------------------------------------------------------------------------
def tinta_cinza(numero, rng):
    tela = Tela(330, 190)
    faixas = 6
    for k in range(faixas):  # passadas de rolo, cada uma com o seu começo e o seu fim
        y0, y1 = 14 + k * 27, 14 + (k + 1) * 27 + 5
        a, b = 14 + rng.uniform(0, 20), 316 - rng.uniform(0, 26)
        cheio = rng.uniform(205, 235)
        for y in range(int(y0), min(tela.a - 4, int(y1))):
            for x in range(int(a + rng.uniform(-3, 3)), int(b + rng.uniform(-4, 4))):
                v = cheio
                if x > b - 40 and rng.random() < (x - b + 40) / 60.0:  # o rolo secando
                    v *= rng.uniform(0.25, 0.8)
                if rng.random() < 0.04:
                    v *= 0.72
                tela.ponto(x, y, _b(v))
    for _ in range(2 + numero):
        escorrido(tela, rng.uniform(40, 290), 172, 7, rng.uniform(4, 12), rng)
    return tela


def risco(numero, rng):
    """Atropelo: rabisco de raiva por cima do pixo do outro."""
    tela = Tela(420, 150)
    pts = []
    if numero == 0:
        for k in range(9):
            pts.append((24 + k * 46, 30 if k % 2 else 118))
        jato(tela, pts, 6, rng)
    else:
        for y in (54, 92):
            jato(tela, [(20, y + rng.uniform(-8, 8)), (210, y + rng.uniform(-10, 10)), (400, y + rng.uniform(-8, 8))], 7, rng)
    return tela


# --- PNG ----------------------------------------------------------------------------------------------------
def gravar(nome, pixels, largura, altura, tipo):
    """tipo: 0 cinza, 4 cinza com transparência, 6 cor com transparência."""
    def bloco(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    gravar_import(nome)
    with open(os.path.join(PASTA, nome + ".png"), "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + bloco(b"IHDR", struct.pack(">IIBBBBB", largura, altura, 8, tipo, 0, 0, 0))
                + bloco(b"IDAT", zlib.compress(bytes(pixels), 9)) + bloco(b"IEND", b""))


def gravar_import(nome):
    """Ajuste de importação do Godot: com mipmap (o pixo de longe não chuvisca) e sem compressão."""
    caminho = os.path.join(PASTA, nome + ".png.import")
    if not os.path.exists(caminho):
        with open(caminho, "w", encoding="utf-8", newline="\n") as f:
            f.write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\n'
                    "compress/mode=0\nmipmaps/generate=true\ndetect_3d/compress_to=0\n")


def gravar_tela(nome, tela):
    pixels = bytearray()
    for linha in tela.tinta:
        pixels.append(0)
        for v in linha:
            pixels += bytes((255, v))
    gravar(nome, pixels, tela.l, tela.a, 4)


# --- O que pintar ---------------------------------------------------------------------------------------------
def ler(caminho):
    with open(os.path.join(RAIZ, caminho), encoding="utf-8") as f:
        return f.read()


def textos():
    """[(estilo, id, texto)] tirados do próprio jogo."""
    lista = []
    cenario = ler("scripts/fases/construtor_de_cenario.gd")
    frases = re.search(r"FRASES_GRAFITE := \[(.*?)\]", cenario, re.S).group(1)
    pixos = set(re.findall(r'"([^"]+)"', frases))
    chao = set()
    for caminho in glob.glob(os.path.join(RAIZ, "scripts", "**", "*.gd"), recursive=True):
        with open(caminho, encoding="utf-8") as f:
            s = f.read()
        for linha in s.split("\n"):
            if linha.lstrip().startswith("#") or linha.lstrip().startswith("func"):
                continue
            ditos = {t for t in re.findall(r'"([^"]*)"', linha) if len(t) > 1 and t == t.upper()}
            if "grafite(" in linha or " palco(" in linha.replace("\t", " ") or "pichacao" in linha:
                pixos |= ditos
            if re.search(r"\bgap\(", linha):
                chao |= {n + " >" for n in ditos}
        for m in re.finditer(r"func nomes_das_linhas\(\)[^\[]*\[([^\]]*)\]", s):
            chao |= {n + " >>" for n in re.findall(r'"([^"]+)"', m.group(1))}
    chao = {t for t in chao if len(t) > 3}
    lista += [("pixo", apelido(t), t) for t in sorted(pixos)]
    lista += [("chao", apelido(t), t) for t in sorted(chao)]
    for caminho in sorted(glob.glob(os.path.join(RAIZ, "dados", "manobras", "*.tres"))):
        nome = re.search(r'^nome = "(.+)"', ler(caminho), re.M).group(1).upper()
        lista.append(("vez", apelido(nome), "DA VEZ: %s \u00d73" % nome))
    bonus = re.findall(r'"nome": "([^"]+)", "duracao"', ler("scripts/mapa/mapa_da_corrida.gd"))
    lista += [("pixo", apelido(n.upper()), n.upper()) for n in bonus]
    fases = [re.search(r'^nome = "(.+)"', ler(c), re.M).group(1) for c in sorted(glob.glob(os.path.join(RAIZ, "dados", "fases", "*.tres")))]
    for n in fases + bonus:  # tapumes do mapa: sempre numa linha só
        n = n.upper().replace("REVANCHE: ", "")
        lista.append(("nome", apelido(n), n))
    lista += [("tag", i, t) for i, t in SKATISTAS.items()] + [("turma", i, t) for i, t in TURMAS.items()]
    lista.append(("pixo", "1", "1"))  # o número da fase no muro da largada
    lista += [("bomb", apelido(t), t) for t in BOMBS]
    lista += [("tinta", "cinza_%d" % i, "") for i in range(3)] + [("tinta", "risco_%d" % i, "") for i in range(2)]
    return lista


def fazer(item):
    estilo, ident, texto = item
    nome = "%s_%s" % (estilo, ident)
    rng = random.Random(zlib.crc32(nome.encode()))
    if estilo in ("pixo", "nome", "chao", "vez"):
        alto = ALTURA[estilo]
        linhas = quebrar(texto, 13) if estilo == "pixo" else [texto]
        magro = rng.uniform(0.78, 0.95) if estilo == "pixo" else 1.12 if estilo == "nome" else 0.9
        torto = rng.uniform(-0.05, 0.1)
        t = tracos_da_frase(linhas, alto, rng, lambda x, y, i, n, c: (x * magro + y * torto, y), magro)
        pe = alto * 0.55 if estilo == "pixo" else 0.0
        gravar_tela(nome, pintar(t, alto * (0.058 if estilo == "pixo" else 0.088 if estilo == "nome" else 0.066), rng, 0.14, pe)[0])
    elif estilo == "tag":
        tela, postos = tag(ident, rng)
        gravar_tela(nome, tela)
        pixels = bytearray()
        # A névoa e os escorridos herdam a hora do ponto pintado mais perto, à esquerda.
        for y, linha in enumerate(tela.tempo):
            pixels.append(0)
            ultimo = 0
            for v in linha:
                ultimo = v if v != 255 else ultimo
                pixels.append(v if v != 255 else ultimo)
        gravar("tempo_" + ident, pixels, tela.l, tela.a, 0)
        return ident, tela.l, tela.a, [p for p, _ in postos]
    elif estilo == "turma":
        gravar_tela(nome, turma(ident, rng))
    elif estilo == "bomb":
        gravar(nome, *bomb(texto, rng), 6)
    else:
        numero = int(ident[-1])
        gravar_tela(nome, tinta_cinza(numero, rng) if "cinza" in ident else risco(numero, rng))
    return None


def gravar_caminhos(tags):
    """O caminho da mão em cada tag, para o braço do skatista acompanhar (scripts/fases/pixo/tracos_das_tags.gd)."""
    s = "class_name TracosDasTags\n## Gerado por ferramentas/gerar_pixos.py: o caminho da lata em cada tag, de (0, 0) no canto de cima à\n"
    s += "## esquerda a (1, 1) no de baixo à direita. Cada linha é um traço (a lata sai da parede entre um e outro).\n\nconst TRACOS := {\n"
    for ident, l, a, tracos in tags:
        s += '\t"%s": [\n' % ident
        for t in tracos:
            s += "\t\t[%s],\n" % ", ".join("Vector2(%.3f, %.3f)" % (x / l, y / a) for x, y in t)
        s += "\t],\n"
    s += "}\n"
    pasta = os.path.join(RAIZ, "scripts", "fases", "pixo")
    os.makedirs(pasta, exist_ok=True)
    with open(os.path.join(pasta, "tracos_das_tags.gd"), "w", encoding="utf-8", newline="\n") as f:
        f.write(s)


if __name__ == "__main__":
    os.makedirs(PASTA, exist_ok=True)
    filtro = sys.argv[1] if len(sys.argv) > 1 else ""
    itens = [i for i in textos() if filtro in "%s_%s" % (i[0], i[1])]
    if not filtro:
        ficam = {"%s_%s.png" % (i[0], i[1]) for i in itens} | {"tempo_%s.png" % i for i in SKATISTAS}
        for sobra in glob.glob(os.path.join(PASTA, "*.png")):
            if os.path.basename(sobra) not in ficam:
                os.remove(sobra)
                if os.path.exists(sobra + ".import"):
                    os.remove(sobra + ".import")
    with multiprocessing.Pool() as pool:
        feitos = pool.map(fazer, itens, 1)
    tags = [f for f in feitos if f]
    if len(tags) == len(SKATISTAS):
        gravar_caminhos(tags)
    print("%d pixos em recursos/pixos" % len(itens))
