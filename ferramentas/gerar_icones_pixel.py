"""Gera os ícones em pixel art das melhorias, da oficina e das conquistas
(recursos/interface/icones_pixel/<grupo>_<id>.png).

Estilo: objeto detalhado num quadro 32x32 (mostrado ampliado, sem suavização), com contorno
escuro, sombreamento de 4 tons com luz vindo do alto à esquerda (pontilhado na transição),
linhas internas separando as peças e sombra projetada. A moldura é de um MATERIAL de rua por
categoria (lixa de shape, chapa enferrujada com rebites, papelão com silver tape, faixa zebrada,
concreto com spray escorrendo, caixote, ouro, trilho, concreto rachado, xerox), e o fundo leva
sujeira, ferrugem e escorridos — tudo com cara de achado no lixo.

Cada objeto é desenhado com primitivas (retângulo, elipse, polígono, traço grosso) numa tela
de 26x26; o sombreamento e o contorno são automáticos. Python puro (sem bibliotecas).

Uso (na raiz do projeto):  python -I ferramentas/gerar_icones_pixel.py
"""
import math
import os
import struct
import zlib

N = 26          # tela do objeto
QUADRO = 32     # ícone final (antes de ampliar)
AMPLIAR = 4     # PNG final: 128 x 128
DESLOCAMENTO = 3
PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "recursos", "interface", "icones_pixel")
CONTORNO = (0.07, 0.05, 0.06)

# --- Rampas de cor (escuro, médio, claro, brilho) -------------------------------------------
VERMELHO = [(0.42, 0.05, 0.07), (0.75, 0.12, 0.12), (0.95, 0.3, 0.22), (1.0, 0.7, 0.55)]
VERDE = [(0.18, 0.38, 0.05), (0.45, 0.78, 0.1), (0.7, 1.0, 0.2), (0.92, 1.0, 0.7)]
CONCRETO = [(0.25, 0.25, 0.27), (0.48, 0.48, 0.5), (0.68, 0.68, 0.68), (0.9, 0.9, 0.88)]
METAL = [(0.2, 0.24, 0.32), (0.45, 0.52, 0.62), (0.7, 0.76, 0.84), (0.95, 0.97, 1.0)]
OSSO = [(0.5, 0.42, 0.3), (0.8, 0.74, 0.6), (0.94, 0.9, 0.79), (1.0, 1.0, 0.95)]
OURO = [(0.5, 0.3, 0.05), (0.85, 0.6, 0.1), (1.0, 0.82, 0.25), (1.0, 0.97, 0.7)]
MADEIRA = [(0.3, 0.16, 0.07), (0.55, 0.32, 0.14), (0.75, 0.5, 0.25), (0.92, 0.72, 0.45)]
PRETO = [(0.06, 0.06, 0.07), (0.15, 0.15, 0.17), (0.27, 0.27, 0.3), (0.5, 0.5, 0.55)]
FOGO = [(0.6, 0.12, 0.02), (0.95, 0.4, 0.05), (1.0, 0.7, 0.15), (1.0, 0.95, 0.6)]
AZUL = [(0.08, 0.2, 0.4), (0.15, 0.4, 0.7), (0.35, 0.65, 0.95), (0.75, 0.9, 1.0)]
ZUMBI = [(0.2, 0.32, 0.18), (0.4, 0.55, 0.32), (0.58, 0.72, 0.45), (0.8, 0.9, 0.65)]
ROSA = [(0.5, 0.15, 0.25), (0.85, 0.4, 0.5), (0.98, 0.62, 0.68), (1.0, 0.85, 0.88)]
ROXO = [(0.22, 0.08, 0.35), (0.45, 0.2, 0.65), (0.65, 0.4, 0.85), (0.88, 0.75, 1.0)]
JEANS = [(0.1, 0.15, 0.3), (0.2, 0.3, 0.55), (0.35, 0.48, 0.75), (0.6, 0.72, 0.9)]
BRANCO = [(0.55, 0.55, 0.6), (0.82, 0.82, 0.85), (0.95, 0.95, 0.96), (1.0, 1.0, 1.0)]
PELE = [(0.45, 0.25, 0.15), (0.78, 0.52, 0.36), (0.92, 0.7, 0.52), (1.0, 0.88, 0.75)]
# Cópias com a mesma cor: peças "diferentes" do mesmo material ganham linha interna entre si.
LARANJA = [(0.55, 0.2, 0.04), (0.9, 0.42, 0.08), (1.0, 0.62, 0.2), (1.0, 0.85, 0.55)]
PAPELAO = [(0.35, 0.22, 0.1), (0.58, 0.4, 0.22), (0.74, 0.56, 0.34), (0.88, 0.75, 0.55)]
TIJOLO = [(0.4, 0.12, 0.06), (0.66, 0.24, 0.12), (0.82, 0.38, 0.2), (0.95, 0.6, 0.4)]
FANTASMA = [(0.2, 0.35, 0.6), (0.45, 0.65, 0.9), (0.7, 0.88, 1.0), (0.93, 0.98, 1.0)]
RATO = [(0.2, 0.18, 0.22), (0.38, 0.35, 0.4), (0.55, 0.52, 0.56), (0.75, 0.72, 0.75)]
TOXICO = [(0.15, 0.35, 0.05), (0.38, 0.7, 0.1), (0.62, 0.95, 0.2), (0.88, 1.0, 0.6)]
PELE_B = list(PELE)
VERMELHO_B = list(VERMELHO)

# Cores das molduras (fundo do quadro).
MOLDURA = {
    "movimento": (0.3, 0.55, 0.78), "combate": (0.85, 0.16, 0.14), "sobrevivencia": (0.55, 0.85, 0.12),
    "utilidade": (0.95, 0.75, 0.18), "habilidade": (0.58, 0.32, 0.85), "oficina": (0.92, 0.48, 0.14),
    "abates": (0.85, 0.16, 0.14), "manobras": (0.55, 0.85, 0.12), "a_pe": (0.92, 0.48, 0.14),
    "chefes": (0.95, 0.75, 0.18), "grind": (0.3, 0.55, 0.78), "jornada": (0.7, 0.68, 0.62),
    "poder": (0.62, 0.3, 0.88), "fusao": (0.62, 0.92, 0.18), "personagem": (0.95, 0.4, 0.62),
    "travado": (0.35, 0.35, 0.36), "maldita": (0.36, 0.85, 0.2),
}
# Material da moldura de cada categoria.
MATERIAL = {
    "movimento": "lixa", "combate": "ferrugem", "sobrevivencia": "papelao", "utilidade": "zebrado",
    "habilidade": "spray", "poder": "spray", "fusao": "ouro_toxico", "oficina": "madeira",
    "abates": "ferrugem", "manobras": "lixa", "a_pe": "madeira", "chefes": "ouro", "grind": "trilho",
    "jornada": "concreto", "personagem": "xerox", "maldita": "lixa", "travado": "concreto",
}


# --- Tela de desenho -------------------------------------------------------------------------
class Arte:
    def __init__(self):
        self.grupo = [[0] * N for _ in range(N)]
        self.rampa = {}
        self.cru = {}
        self.brilhos = set()
        self.liso = set()  # grupos sem degradê (peças pequenas)
        self.prox = 1

    def _novo(self, rampa, liso=False):
        g = self.prox
        self.prox += 1
        self.rampa[g] = rampa
        if liso:
            self.liso.add(g)
        return g

    def _preencher(self, teste, rampa, liso=False):
        g = 0 if rampa is None else self._novo(rampa, liso)
        for y in range(N):
            for x in range(N):
                if teste(x + 0.5, y + 0.5):
                    self.grupo[y][x] = g
                    self.cru.pop((x, y), None)
        return g

    def ret(self, x0, y0, x1, y1, rampa, liso=False):
        return self._preencher(lambda x, y: x0 <= x - 0.5 <= x1 and y0 <= y - 0.5 <= y1, rampa, liso)

    def elipse(self, cx, cy, rx, ry, rampa, liso=False):
        return self._preencher(lambda x, y: ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0, rampa, liso)

    def anel(self, cx, cy, r_fora, r_dentro, rampa, liso=False):
        return self._preencher(lambda x, y: r_dentro ** 2 < (x - cx) ** 2 + (y - cy) ** 2 <= r_fora ** 2, rampa, liso)

    def poli(self, pts, rampa, liso=False):
        def dentro(x, y):
            c = False
            j = len(pts) - 1
            for i in range(len(pts)):
                xi, yi = pts[i]
                xj, yj = pts[j]
                if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
                    c = not c
                j = i
            return c
        return self._preencher(dentro, rampa, liso)

    def traco(self, pts, esp, rampa, liso=False):
        meia = esp * 0.5

        def dentro(x, y):
            for i in range(len(pts) - 1):
                ax, ay = pts[i]
                bx, by = pts[i + 1]
                dx, dy = bx - ax, by - ay
                t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy or 1)))
                if (x - ax - t * dx) ** 2 + (y - ay - t * dy) ** 2 <= meia * meia:
                    return True
            return False
        return self._preencher(dentro, rampa, liso)

    def arco(self, cx, cy, r, a0, a1, esp, rampa, passos=14, liso=False):
        pts = [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / passos)),
                cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / passos))) for i in range(passos + 1)]
        return self.traco(pts, esp, rampa, liso)

    def ponto(self, x, y, cor):
        if 0 <= x < N and 0 <= y < N and self.grupo[y][x]:
            self.cru[(x, y)] = cor

    def linha(self, x0, y0, x1, y1, cor):
        passos = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(passos + 1):
            self.ponto(round(x0 + (x1 - x0) * i / passos), round(y0 + (y1 - y0) * i / passos), cor)

    def brilho(self, x, y):
        self.brilhos.add((x, y))

    # --- Sombreamento ---------------------------------------------------------------------
    def cores(self):
        caixas = {}
        for y in range(N):
            for x in range(N):
                g = self.grupo[y][x]
                if g:
                    c = caixas.setdefault(g, [x, y, x, y])
                    c[0], c[1], c[2], c[3] = min(c[0], x), min(c[1], y), max(c[2], x), max(c[3], y)
        saida = [[None] * N for _ in range(N)]
        for y in range(N):
            for x in range(N):
                g = self.grupo[y][x]
                if not g:
                    continue
                r = self.rampa[g]
                viz = lambda xx, yy: self.grupo[yy][xx] if 0 <= xx < N and 0 <= yy < N else 0
                indice = 1
                if g not in self.liso:
                    x0, y0, x1, y1 = caixas[g]
                    t = ((x - x0) + (y - y0)) / max((x1 - x0) + (y1 - y0), 1)
                    xadrez = (x + y) % 2 == 0
                    if t < 0.22 or (t < 0.32 and xadrez):
                        indice = 2
                    elif t > 0.78 or (t > 0.66 and xadrez):
                        indice = 0
                if viz(x, y - 1) != g or viz(x - 1, y) != g:
                    indice = min(3, max(indice, 1) + 1)
                if viz(x, y + 1) != g or viz(x + 1, y) != g:
                    indice = 0
                # Linha interna: peça de trás encostada numa peça desenhada por cima.
                for xx, yy in ((x + 1, y), (x, y + 1), (x - 1, y), (x, y - 1)):
                    h = viz(xx, yy)
                    if h and h > g and self.rampa[h] is not r:
                        indice = -1
                if (x, y) in self.brilhos:
                    indice = 3
                if indice == -1:
                    cor = tuple(c * 0.45 for c in r[0])
                else:
                    cor = r[indice]
                saida[y][x] = self.cru.get((x, y), cor)
        return saida


# --- Números 3x5 (selos) ---------------------------------------------------------------------
DIGITOS = {
    "0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"],
    "2": ["111", "001", "111", "100", "111"], "3": ["111", "001", "011", "001", "111"],
    "4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "111", "001", "111"],
    "8": ["111", "101", "111", "101", "111"], "x": ["000", "101", "010", "101", "000"],
}


def selo(a, texto, x1, y1, rampa=OSSO):
    """Plaquinha com número no canto inferior direito (x1, y1 = canto)."""
    largura = len(texto) * 4 + 1
    x0, y0 = x1 - largura, y1 - 6
    a.ret(x0, y0, x1, y1, rampa, liso=True)
    for i, ch in enumerate(texto):
        for yy, linha in enumerate(DIGITOS[ch]):
            for xx, bit in enumerate(linha):
                if bit == "1":
                    a.ponto(x0 + 1 + i * 4 + xx, y0 + 1 + yy, CONTORNO)


# --- Peças reaproveitáveis ------------------------------------------------------------------
def caveira(a, x, y, s=1.0, rampa=OSSO, olhos=PRETO, chifres=False):
    if chifres:
        a.poli([(x + 1 * s, y + 5 * s), (x - 2 * s, y - 2 * s), (x + 4 * s, y + 2 * s)], OSSO)
        a.poli([(x + 13 * s, y + 5 * s), (x + 16 * s, y - 2 * s), (x + 10 * s, y + 2 * s)], OSSO)
    a.elipse(x + 7 * s, y + 6 * s, 7 * s, 6.2 * s, rampa)
    a.ret(x + 3 * s, y + 9 * s, x + 11 * s - 1, y + 13 * s - 1, rampa)
    a.elipse(x + 4.4 * s, y + 7 * s, 1.9 * s, 2.0 * s, olhos, liso=True)
    a.elipse(x + 9.6 * s, y + 7 * s, 1.9 * s, 2.0 * s, olhos, liso=True)
    a.poli([(x + 7 * s, y + 8.6 * s), (x + 6 * s, y + 10.6 * s), (x + 8 * s, y + 10.6 * s)], PRETO, liso=True)
    for dx in (4.6, 6.6, 8.6):
        a.linha(round(x + dx * s), round(y + 11 * s), round(x + dx * s), round(y + 13 * s - 1), PRETO[0])
    a.brilho(round(x + 3 * s), round(y + 2 * s))


def tenis(a, x, y, s=1.0, cor=VERMELHO, sola=BRANCO):
    """Tênis de perfil, bico para a direita (caixa ~18x10)."""
    a.poli([(x + 1 * s, y + 2 * s), (x + 7 * s, y + 1 * s), (x + 10 * s, y + 4 * s), (x + 17 * s, y + 6 * s),
            (x + 18 * s, y + 8 * s), (x + 1 * s, y + 8 * s)], cor)
    a.ret(x, y + 8 * s, x + 18 * s, y + 10 * s - 1, sola)
    a.ret(x + 12 * s, y + 5 * s, x + 17 * s, y + 7 * s, sola)
    for i in range(3):
        a.ponto(round(x + (6 + i * 1.6) * s), round(y + (3 + i * 0.6) * s), BRANCO[2])
    a.linha(round(x + 1 * s), round(y + 9 * s), round(x + 18 * s), round(y + 9 * s), sola[0])


def punho(a, x, y, s=1.0, rampa=PELE):
    """Punho fechado de frente (caixa ~14x13): palma, quatro dedos dobrados e o polegar por cima."""
    dedos = PELE_B if rampa is PELE else list(rampa)
    a.ret(x + 1 * s, y + 4 * s, x + 13 * s, y + 13 * s, rampa)
    for i in range(4):
        a.elipse(x + (2.6 + i * 3) * s, y + 4.6 * s, 1.75 * s, 2.6 * s, dedos)
    for i in range(1, 4):
        a.linha(round(x + (1 + i * 3) * s), round(y + 2.6 * s), round(x + (1 + i * 3) * s), round(y + 7 * s), rampa[0])
    a.poli([(x + 0.5 * s, y + 8 * s), (x + 8.5 * s, y + 7.6 * s), (x + 10 * s, y + 9 * s), (x + 8.5 * s, y + 10.6 * s),
            (x + 0.5 * s, y + 10.6 * s)], dedos)
    for i in range(4):
        a.brilho(round(x + (2.2 + i * 3) * s), round(y + 3 * s))


def shape(a, x0, y0, x1, y1, esp=6.0, deck=VERMELHO, rodas=OSSO):
    """Shape visto de cima, na diagonal, com lixa e rodas."""
    a.traco([(x0, y0), (x1, y1)], esp, deck)
    a.traco([(x0 + (x1 - x0) * 0.12, y0 + (y1 - y0) * 0.12), (x0 + (x1 - x0) * 0.88, y0 + (y1 - y0) * 0.88)],
            esp - 3.2, PRETO, liso=True)
    dx, dy = x1 - x0, y1 - y0
    c = math.hypot(dx, dy)
    nx, ny = -dy / c * (esp * 0.5 + 0.6), dx / c * (esp * 0.5 + 0.6)
    for t in (0.2, 0.8):
        px, py = x0 + dx * t, y0 + dy * t
        for sinal in (-1, 1):
            a.elipse(px + nx * sinal, py + ny * sinal, 1.5, 1.5, rodas, liso=True)


def coracao(a, cx, cy, r, rampa=VERMELHO):
    a.elipse(cx - r * 0.5, cy - r * 0.15, r * 0.62, r * 0.6, rampa)
    g = a.grupo
    a.elipse(cx + r * 0.5, cy - r * 0.15, r * 0.62, r * 0.6, rampa)
    a.poli([(cx - r * 1.1, cy), (cx + r * 1.1, cy), (cx, cy + r * 1.2)], rampa)
    # junta as três peças num grupo só (um coração liso, sem linhas internas)
    alvo = a.prox - 1
    for y in range(N):
        for x in range(N):
            if g[y][x] in (alvo - 1, alvo - 2):
                g[y][x] = alvo
    a.brilho(round(cx - r * 0.7), round(cy - r * 0.45))


def lata(a, x, y, alt=14, larg=9, rampa=VERDE, faixa=PRETO):
    a.ret(x, y + 1, x + larg - 1, y + alt - 2, rampa)
    a.elipse(x + larg / 2, y + 1.2, larg / 2, 1.4, METAL, liso=True)
    a.elipse(x + larg / 2, y + alt - 1.4, larg / 2, 1.3, METAL, liso=True)
    a.ret(x, y + alt * 0.45, x + larg - 1, y + alt * 0.45 + 2, faixa, liso=True)


def lata_amassada(a, x, y, rampa=VERMELHO):
    a.poli([(x, y + 2), (x + 3, y), (x + 9, y + 1), (x + 8, y + 4), (x + 10, y + 7), (x + 7, y + 9), (x + 1, y + 8),
            (x + 2, y + 5)], rampa)
    a.linha(x + 2, y + 5, x + 8, y + 4, METAL[1])
    a.ponto(x + 3, y + 1, METAL[3])
    a.ponto(x + 4, y + 1, METAL[2])


def raio(a, x, y, s=1.0, rampa=OURO):
    a.poli([(x + 5 * s, y), (x + 1 * s, y + 8 * s), (x + 4 * s, y + 8 * s), (x + 2 * s, y + 14 * s),
            (x + 8 * s, y + 5 * s), (x + 5 * s, y + 5 * s), (x + 7 * s, y)], rampa)


def chama(a, cx, base, alt, larg):
    a.poli([(cx - larg / 2, base), (cx - larg * 0.45, base - alt * 0.45), (cx - larg * 0.1, base - alt * 0.7),
            (cx, base - alt), (cx + larg * 0.25, base - alt * 0.55), (cx + larg * 0.5, base - alt * 0.4),
            (cx + larg / 2, base)], FOGO)
    a.poli([(cx - larg * 0.25, base), (cx - larg * 0.15, base - alt * 0.4), (cx + larg * 0.05, base - alt * 0.6),
            (cx + larg * 0.25, base - alt * 0.3), (cx + larg * 0.25, base)], OURO, liso=True)


def roda(a, cx, cy, r, rampa=OSSO):
    a.elipse(cx, cy, r, r, rampa)
    a.elipse(cx, cy, r * 0.45, r * 0.45, METAL, liso=True)
    a.elipse(cx, cy, r * 0.15 + 0.4, r * 0.15 + 0.4, PRETO, liso=True)


def ondas(a, cx, cy, raios, rampa=OSSO, a0=200, a1=340, esp=1.6):
    for r in raios:
        a.arco(cx, cy, r, a0, a1, esp, rampa, liso=True)


def estrela(a, cx, cy, r, rampa=OURO, pontas=5, interno=0.45):
    pts = []
    for i in range(pontas * 2):
        rr = r if i % 2 == 0 else r * interno
        ang = math.radians(-90 + i * 180 / pontas)
        pts.append((cx + rr * math.cos(ang), cy + rr * math.sin(ang)))
    a.poli(pts, rampa)


def cabeca_zumbi(a, x, y, s=1.0):
    a.elipse(x + 7 * s, y + 7 * s, 6.5 * s, 7 * s, ZUMBI)
    a.elipse(x + 4.5 * s, y + 6.5 * s, 1.6 * s, 1.4 * s, VERMELHO, liso=True)
    a.elipse(x + 9.5 * s, y + 6.5 * s, 1.6 * s, 1.4 * s, VERMELHO, liso=True)
    a.ret(x + 4 * s, y + 10 * s, x + 10 * s, y + 11 * s, PRETO, liso=True)
    for dx in (5, 7, 9):
        a.ponto(round(x + dx * s), round(y + 10 * s), OSSO[2])
    a.linha(round(x + 2 * s), round(y + 2 * s), round(x + 4 * s), round(y + 4 * s), ZUMBI[0])


def trilho(a, y, x0=2, x1=23):
    a.ret(x0, y, x1, y + 2, METAL)
    for xx in (x0 + 3, x1 - 4):
        a.ret(xx, y + 3, xx + 1, y + 9, CONCRETO)


# --- Ícones ----------------------------------------------------------------------------------
def m_aterrissagem_sismica(a):
    a.ret(1, 18, 24, 23, CONCRETO)
    for xs in ((5, 18, 3, 23), (12, 18, 14, 23), (19, 18, 21, 22)):
        a.linha(*xs, PRETO[0])
    shape(a, 5, 15, 20, 15, 4.2, VERMELHO)
    ondas(a, 12.5, 16, [6, 9.5], OURO, 200, 340, 1.5)
    a.ret(10, 2, 15, 4, OURO, liso=True)
    a.poli([(10, 5), (15, 5), (12.5, 9)], OURO, liso=True)


def m_capacete_rachado(a):
    a.elipse(13, 14, 10, 9, VERMELHO)
    a.ret(2, 14, 24, 22, None)
    a.ret(3, 14, 23, 17, PRETO)
    a.ret(18, 15, 24, 19, PRETO)
    a.linha(9, 6, 11, 9, PRETO[0])
    a.linha(11, 9, 9, 12, PRETO[0])
    a.linha(9, 12, 11, 13, PRETO[0])
    for x in (6, 13, 19):
        a.ponto(x, 10, OSSO[2])
    a.brilho(7, 7)
    a.brilho(8, 6)


def m_corrente_de_combos(a):
    for i, (cx, cy) in enumerate(((6, 18), (12, 13), (18, 8))):
        rampa = METAL if i != 1 else OURO
        if i % 2 == 0:
            a.anel(cx, cy, 5.2, 2.6, rampa)
        else:
            a.anel(cx, cy, 5.2, 2.6, rampa)
    selo(a, "x5", 24, 24, VERDE)


def m_energetico(a):
    lata(a, 8, 3, 20, 10, VERDE, PRETO)
    raio(a, 10, 7, 0.9, OURO)
    a.brilho(9, 6)
    a.brilho(9, 7)


def m_escudo_de_bueiro(a):
    a.elipse(13, 13, 11, 11, CONCRETO)
    a.anel(13, 13, 8.5, 7.5, PRETO, liso=True)
    for x in range(6, 21, 3):
        a.linha(x, 7, x, 19, PRETO[1])
    for y in (10, 13, 16):
        a.linha(6, y, 20, y, PRETO[1])
    a.ret(10, 12, 16, 14, OURO, liso=True)


def m_estilo_lendario(a):
    a.poli([(3, 19), (3, 7), (8, 13), (13, 4), (18, 13), (23, 7), (23, 19)], OURO)
    a.ret(3, 19, 23, 22, OURO)
    for cx, rampa in ((8, VERMELHO), (13, VERDE), (18, AZUL)):
        a.elipse(cx, 20.5, 1.6, 1.4, rampa, liso=True)
    a.elipse(13, 4, 1.6, 1.6, VERMELHO, liso=True)


def m_folego_de_combo(a):
    a.ret(11, 1, 15, 3, METAL, liso=True)
    a.ret(12, 3, 14, 5, METAL, liso=True)
    a.elipse(13, 15, 10, 10, METAL)
    a.elipse(13, 15, 8, 8, OSSO)
    a.traco([(13, 15), (13, 9)], 1.4, PRETO, liso=True)
    a.traco([(13, 15), (17.5, 17)], 1.4, VERMELHO, liso=True)
    for ang in range(0, 360, 90):
        a.ponto(round(13 + 6.5 * math.cos(math.radians(ang))), round(15 + 6.5 * math.sin(math.radians(ang))), PRETO[0])


def m_giro_mortal(a):
    estrela(a, 13, 13, 11.5, METAL, 8, 0.7)
    a.elipse(13, 13, 7, 7, METAL)
    a.elipse(13, 13, 3, 3, VERMELHO, liso=True)
    a.arco(13, 13, 9.5, 200, 290, 1.2, OSSO, liso=True)


def m_ima_de_geladeira(a):
    a.traco([(7, 4), (7, 14)], 5.5, VERMELHO)
    a.traco([(19, 4), (19, 14)], 5.5, VERMELHO)
    a.arco(13, 14, 6, 0, 180, 5.5, VERMELHO, 16)
    a.ret(5, 2, 9, 5, METAL, liso=True)
    a.ret(17, 2, 21, 5, METAL, liso=True)
    for x, y in ((3, 2), (23, 2), (2, 6), (24, 6)):
        a.ponto(x, y, AZUL[3])


def m_impacto_amplo(a):
    estrela(a, 13, 13, 12, OURO, 8, 0.55)
    estrela(a, 13, 13, 7, VERMELHO, 8, 0.55)
    punho(a, 8, 7, 0.72, PELE)


def m_joelheiras(a):
    a.elipse(13, 13, 9, 11, PRETO)
    a.elipse(13, 12, 6, 7, CONCRETO)
    a.ret(5, 6, 21, 8, VERMELHO, liso=True)
    a.ret(5, 18, 21, 20, VERMELHO, liso=True)
    for x in range(9, 18, 2):
        a.ponto(x, 12, OSSO[2])


def m_leitura_de_rua(a):
    a.poli([(2, 7), (12, 9), (12, 22), (2, 20)], OSSO)
    a.poli([(24, 7), (14, 9), (14, 22), (24, 20)], OSSO)
    a.ret(12, 9, 13, 22, MADEIRA, liso=True)
    for y in (12, 15, 18):
        a.linha(4, y, 10, y + 1, CONCRETO[1])
    caveira(a, 15, 10, 0.55, ZUMBI)


def m_lixa_afiada(a):
    a.poli([(3, 8), (23, 8), (23, 18), (3, 18)], METAL)
    a.ret(7, 11, 19, 15, None)
    a.elipse(13, 13, 2.2, 2.2, None)
    a.linha(3, 18, 23, 18, BRANCO[3])
    for x, y in ((24, 6), (25, 4), (2, 20)):
        a.ponto(x, y, OURO[3])
    a.brilho(5, 9)


def m_mola_no_shape(a):
    pts = [(6 + (i % 2) * 14, 21 - i * 2.6) for i in range(8)]
    a.traco(pts, 2.4, METAL)
    a.ret(4, 21, 22, 23, CONCRETO)
    shape(a, 3, 3, 23, 3, 4.0, VERMELHO)


def m_mola_ferramenta(a):
    m_mola_no_shape(a)


def m_nitro_punk(a):
    chama(a, 13, 25, 9, 9)
    a.ret(8, 6, 18, 17, AZUL)
    a.ret(11, 2, 15, 6, METAL)
    a.ret(10, 1, 16, 2, VERMELHO, liso=True)
    a.ret(8, 10, 18, 12, OSSO, liso=True)
    a.linha(10, 11, 16, 11, VERMELHO[1])


def m_olho_de_lince(a):
    a.poli([(2, 13), (8, 7), (18, 7), (24, 13), (18, 19), (8, 19)], BRANCO)
    a.elipse(13, 13, 5, 5, VERDE)
    a.elipse(13, 13, 2.2, 2.2, PRETO, liso=True)
    a.ponto(12, 11, BRANCO[3])
    for (x0, y0, x1, y1) in ((13, 1, 13, 4), (13, 22, 13, 25), (1, 13, 3, 13), (23, 13, 25, 13)):
        a.ret(min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1), VERMELHO, liso=True)


def m_olho_grande(a):
    a.anel(10, 10, 8, 5.5, METAL)
    a.elipse(10, 10, 5.5, 5.5, AZUL)
    a.traco([(15.5, 15.5), (22, 22)], 3.6, MADEIRA)
    lata_amassada(a, 6, 6, VERMELHO)
    a.brilho(8, 7)


def m_pancada_brutal(a):
    estrela(a, 16, 9, 8, OURO, 7, 0.5)
    punho(a, 3, 9, 1.0, PELE)
    for x, y in ((22, 20), (23, 18), (20, 22)):
        a.ponto(x, y, VERMELHO[2])


def m_pe_de_borracha(a):
    tenis(a, 3, 7, 1.1, AZUL, PRETO)
    for x in range(5, 23, 3):
        a.ret(x, 19, x + 1, 20, PRETO, liso=True)
    ondas(a, 13, 26, [3, 6], OSSO, 210, 330, 1.0)


def m_pes_ligeiros(a):
    a.poli([(2, 6), (9, 3), (12, 8), (5, 10)], BRANCO)
    a.poli([(1, 10), (8, 8), (11, 12), (4, 13)], BRANCO)
    tenis(a, 6, 10, 1.0, VERDE, BRANCO)
    for y in (6, 9):
        a.linha(17, y, 24, y, OSSO[1])


def m_remada_forte(a):
    tenis(a, 2, 5, 1.0, VERMELHO, BRANCO)
    a.ret(1, 20, 24, 22, CONCRETO)
    for x in (6, 13, 20):
        a.traco([(x, 16), (x + 3, 13.5), (x, 11)], 1.6, OURO, liso=True)


def m_rodas_eletricas(a):
    roda(a, 13, 14, 10, OSSO)
    raio(a, 8, 3, 1.2, OURO)
    for x, y in ((2, 4), (24, 22), (22, 3)):
        a.ponto(x, y, OURO[3])


def m_rolamentos_turbinados(a):
    a.anel(12, 13, 10, 4, METAL)
    for i in range(7):
        ang = math.radians(i * 360 / 7)
        a.elipse(12 + 7 * math.cos(ang), 13 + 7 * math.sin(ang), 1.8, 1.8, BRANCO, liso=True)
    a.poli([(21, 14), (19, 19), (21, 22), (23, 19)], PRETO)
    a.brilho(20, 18)


def m_skate_flamejante(a):
    chama(a, 8, 20, 12, 8)
    chama(a, 17, 18, 14, 9)
    shape(a, 2, 21, 24, 21, 5.0, PRETO, OSSO)


def m_rastro_de_borracha(a):
    a.traco([(3, 24), (9, 18), (17, 15)], 2.6, PRETO, liso=True)
    a.traco([(8, 25), (13, 21), (21, 18)], 2.6, PRETO, liso=True)
    chama(a, 5, 20, 8, 6)
    chama(a, 11, 16, 8, 6)
    roda(a, 19, 9, 6.5, OSSO)


def m_roda_reserva(a):
    roda(a, 9, 9, 6.5, OSSO)
    roda(a, 17, 17, 7.5, OSSO)
    a.traco([(20, 3), (20, 9)], 2.2, OURO, liso=True)
    a.traco([(17, 6), (23, 6)], 2.2, OURO, liso=True)


def m_freada_brusca(a):
    ondas(a, 13, 25, (8, 12.5, 17), OURO, 200, 340, 2.0)
    shape(a, 7, 4, 17, 21, 5.0, PRETO, OSSO)
    roda(a, 9, 21, 3.2, OSSO)
    roda(a, 18, 21, 3.2, OSSO)


def m_trevo_podre(a):
    for cx, cy in ((9, 8), (17, 8), (9, 15), (17, 15)):
        a.elipse(cx, cy, 4.6, 4.6, ZUMBI)
    a.traco([(13, 15), (15, 24)], 2.0, MADEIRA, liso=True)
    for x, y in ((7, 7), (18, 15), (10, 16)):
        a.ponto(x, y, MADEIRA[0])
    a.ponto(16, 6, ROXO[1])


def m_trucks_soltos(a):
    a.traco([(3, 14), (23, 14)], 3.4, METAL)
    a.poli([(9, 14), (17, 14), (15, 7), (11, 7)], METAL)
    a.ret(8, 4, 18, 6, CONCRETO)
    roda(a, 3, 15, 3.2, OSSO)
    roda(a, 23, 15, 3.2, OSSO)
    a.traco([(19, 21), (22, 24)], 1.8, OURO, liso=True)
    a.ponto(18, 20, OURO[3])


# --- Oficina ---------------------------------------------------------------------------------
def o_bolso_magnetico(a):
    a.poli([(3, 3), (23, 3), (23, 18), (13, 24), (3, 18)], JEANS)
    for y in (6,):
        a.linha(4, y, 22, y, OURO[2])
    a.linha(4, 17, 13, 22, OURO[2])
    a.linha(22, 17, 13, 22, OURO[2])
    a.traco([(10, 9), (10, 15)], 3.2, VERMELHO, liso=True)
    a.traco([(16, 9), (16, 15)], 3.2, VERMELHO, liso=True)
    a.arco(13, 15, 3, 0, 180, 3.2, VERMELHO, 10, liso=True)


def o_mente_afiada(a):
    a.elipse(13, 13, 11, 9, ROSA)
    for pts in (((5, 10), (8, 8), (10, 11)), ((14, 7), (17, 10), (20, 8)), ((7, 16), (11, 14), (13, 17)),
                ((16, 15), (19, 17), (21, 14))):
        a.linha(*pts[0], *pts[1], ROSA[0])
        a.linha(*pts[1], *pts[2], ROSA[0])
    a.linha(13, 5, 13, 21, ROSA[0])
    raio(a, 15, 1, 0.8, OURO)


def o_respiracao_de_combo(a):
    a.ret(5, 2, 21, 4, MADEIRA)
    a.ret(5, 22, 21, 24, MADEIRA)
    a.poli([(7, 5), (19, 5), (13, 13)], AZUL)
    a.poli([(13, 13), (19, 21), (7, 21)], AZUL)
    a.poli([(10, 18), (16, 18), (18, 21), (8, 21)], OURO, liso=True)
    a.linha(13, 13, 13, 17, OURO[2])


def o_saude_de_ferro(a):
    coracao(a, 13, 12, 10, METAL)
    for x, y in ((8, 9), (18, 9), (13, 17), (9, 14), (17, 14)):
        a.ponto(x, y, PRETO[2])
    a.linha(13, 6, 13, 19, METAL[0])


def o_segunda_chance(a):
    coracao(a, 13, 12, 10, VERMELHO)
    a.poli([(6, 15), (17, 4), (21, 8), (10, 19)], OSSO)
    for x, y in ((11, 10), (13, 11), (12, 12), (14, 9)):
        a.ponto(x, y, OSSO[0])


def o_sorte_grande(a):
    a.poli([(4, 9), (13, 4), (22, 9), (13, 14)], BRANCO)
    a.poli([(4, 9), (13, 14), (13, 24), (4, 19)], BRANCO)
    a.poli([(13, 14), (22, 9), (22, 19), (13, 24)], BRANCO)
    for x, y in ((13, 9), (7, 13), (10, 19), (16, 13), (19, 16), (17, 19)):
        a.ponto(x, y, VERMELHO[1])


def o_sucateiro(a):
    lata_amassada(a, 2, 14, VERMELHO)
    lata_amassada(a, 14, 14, VERDE)
    lata_amassada(a, 8, 6, AZUL)
    lata_amassada(a, 14, 2, OURO)


def o_treino_de_rua(a):
    a.traco([(5, 13), (21, 13)], 2.2, METAL)
    for x in (4, 7, 19, 22):
        a.ret(x - 1, 6 if x in (4, 22) else 7, x + 1, 20 if x in (4, 22) else 19, PRETO)
    a.brilho(3, 7)


# --- Conquistas ------------------------------------------------------------------------------
def c_primeiro_sangue(a):
    caveira(a, 5, 4, 1.15)
    a.poli([(20, 3), (17, 9), (20, 11), (23, 9)], VERMELHO)


def c_abatedor(a):
    a.traco([(3, 21), (23, 5)], 2.6, OSSO)
    a.traco([(3, 5), (23, 21)], 2.6, OSSO)
    caveira(a, 6, 5, 1.0)


def c_acougue(a):
    a.poli([(4, 4), (18, 4), (20, 15), (4, 15)], METAL)
    a.elipse(15, 7, 1.6, 1.6, None)
    a.traco([(6, 15), (6, 23)], 3.4, MADEIRA)
    for x, y in ((10, 12), (14, 13), (18, 11)):
        a.ponto(x, y, VERMELHO[1])
    a.linha(4, 15, 20, 15, BRANCO[3])


def c_exterminador(a):
    caveira(a, 1, 11, 0.85)
    caveira(a, 13, 11, 0.85)
    caveira(a, 7, 2, 0.9, OSSO, VERMELHO)


def c_brigao(a):
    punho(a, 6, 6, 1.0, PELE)
    for x, y in ((3, 4), (22, 5), (21, 20)):
        a.ponto(x, y, OURO[3])


def c_brigona(a):
    """Luva de boxe: corpo redondo, polegar separado e punho de amarrar."""
    a.ret(8, 17, 20, 24, OSSO)
    for y in (19, 21):
        a.linha(10, y, 18, y, OSSO[0])
    a.elipse(14, 10, 9, 8.5, VERMELHO)
    a.elipse(6.5, 13, 3.4, 4.6, VERMELHO_B)
    a.linha(10, 8, 10, 15, VERMELHO[0])
    a.brilho(10, 4)
    a.brilho(11, 4)
    a.brilho(9, 5)


def c_voadora(a):
    tenis(a, 6, 6, 1.0, VERDE, BRANCO)
    for y in (8, 11, 14):
        a.linha(1, y, 5, y, OSSO[1])
    estrela(a, 22, 18, 4, OURO, 6, 0.5)


def c_terremoto(a):
    a.ret(1, 14, 24, 24, CONCRETO)
    a.linha(13, 14, 11, 18, PRETO[0])
    a.linha(11, 18, 14, 21, PRETO[0])
    a.linha(14, 21, 12, 24, PRETO[0])
    a.linha(6, 14, 4, 19, PRETO[0])
    a.linha(19, 14, 21, 20, PRETO[0])
    for x, y, r in ((6, 9, 2), (19, 7, 2.4), (12, 5, 1.6)):
        a.elipse(x, y, r, r, CONCRETO)
    punho(a, 8, 1, 0.55, PELE)


def c_mao_pesada(a):
    punho(a, 5, 6, 1.1, PELE)
    a.ret(5, 6, 21, 9, METAL)
    for i in range(4):
        a.ponto(7 + i * 4, 7, BRANCO[3])


def c_chute_de_rua(a):
    tenis(a, 2, 10, 1.0, VERMELHO, BRANCO)
    estrela(a, 21, 9, 5, OURO, 6, 0.45)


def c_rasteira(a):
    tenis(a, 4, 10, 1.0, AZUL, BRANCO)
    a.ret(1, 21, 24, 23, CONCRETO)
    for x, y, r in ((3, 18, 2.2), (6, 16, 1.6), (2, 14, 1.2)):
        a.elipse(x, y, r, r, OSSO)


def c_combo_a_pe(a):
    punho(a, 2, 4, 0.9, PELE)
    a.traco([(15, 6), (21, 6)], 1.4, OURO, liso=True)
    a.traco([(15, 10), (22, 10)], 1.4, OURO, liso=True)
    selo(a, "8", 24, 24, VERDE)


def _combo(a, numero):
    shape(a, 3, 20, 22, 4, 6.0, VERDE)
    selo(a, numero, 24, 24, OSSO)


def c_combo_5(a):
    _combo(a, "5")


def c_combo_10(a):
    _combo(a, "10")


def c_combo_20(a):
    _combo(a, "20")


def c_na_manha(a):
    shape(a, 3, 17, 23, 13, 5.0, VERMELHO)
    ondas(a, 13, 26, [5, 8], OSSO, 210, 330, 1.2)


def c_manobreira(a):
    shape(a, 3, 20, 22, 6, 5.5, ROXO)
    estrela(a, 18, 18, 5.5, OURO)


def c_girador(a):
    shape(a, 4, 18, 22, 8, 5.0, VERMELHO)
    a.arco(13, 13, 11, 180, 330, 1.8, OURO, liso=True)
    a.poli([(22, 5), (25, 9), (20, 10)], OURO, liso=True)


def c_especialista(a):
    a.ret(8, 7, 17, 23, VERDE)
    a.ret(10, 3, 15, 7, METAL)
    a.ret(11, 1, 14, 3, PRETO, liso=True)
    a.ret(8, 12, 17, 15, PRETO, liso=True)
    for x, y in ((18, 2), (21, 1), (20, 4), (23, 3), (22, 6)):
        a.ponto(x, y, VERDE[2])
    a.brilho(9, 8)


def c_elite_da_quebrada(a):
    cabeca_zumbi(a, 5, 7, 1.15)
    estrela(a, 13, 4, 4, OURO, 5, 0.45)


def c_cacador_de_chefes(a):
    caveira(a, 5, 9, 1.15, OSSO, VERMELHO, chifres=True)
    a.poli([(7, 7), (7, 2), (10, 5), (13, 1), (16, 5), (19, 2), (19, 7)], OURO)


def c_cacador_de_minis(a):
    a.traco([(4, 22), (20, 6)], 2.6, METAL)
    a.traco([(5, 17), (9, 21)], 2.0, MADEIRA, liso=True)
    caveira(a, 11, 12, 0.8, OSSO, VERMELHO, chifres=True)


def c_lenda(a):
    a.poli([(5, 3), (21, 3), (19, 12), (13, 15), (7, 12)], OURO)
    a.arco(5, 7, 3, 90, 270, 1.6, OURO, liso=True)
    a.arco(21, 7, 3, -90, 90, 1.6, OURO, liso=True)
    a.ret(11, 15, 15, 19, OURO)
    a.ret(7, 19, 19, 23, MADEIRA)
    caveira(a, 9, 4, 0.55, OSSO)


def c_maratonista(a):
    o_respiracao_de_combo(a)


def c_rei_do_corrimao(a):
    trilho(a, 13)
    a.poli([(6, 11), (6, 4), (9, 7), (13, 2), (17, 7), (20, 4), (20, 11)], OURO)
    a.elipse(13, 9, 1.4, 1.4, VERMELHO, liso=True)


def c_trilheiro(a):
    trilho(a, 12)
    shape(a, 4, 8, 20, 8, 4.0, VERDE)
    for x, y in ((21, 15), (23, 14), (22, 17), (24, 16)):
        a.ponto(x, y, OURO[3])
    a.ponto(22, 15, FOGO[2])


def c_sobrevivente(a):
    a.elipse(13, 20, 8, 6, OURO)
    a.ret(1, 20, 24, 24, PRETO)
    a.traco([(6, 22), (6, 3)], 1.6, METAL, liso=True)
    a.poli([(7, 3), (18, 5), (14, 8), (19, 11), (7, 11)], VERMELHO)


def c_sucateiro(a):
    o_sucateiro(a)
    selo(a, "x", 24, 24, OURO)



# --- v4: poderes, fusões e conquistas de personagem ------------------------------------------
def cabeca_bode(a, cx, cy, s=1.0, rampa=OSSO, chifre=MADEIRA):
    a.traco([(cx - 2.5 * s, cy - 4 * s), (cx - 6 * s, cy - 8 * s), (cx - 3.5 * s, cy - 11 * s)], 2.4 * s, chifre)
    a.traco([(cx + 2.5 * s, cy - 4 * s), (cx + 6 * s, cy - 8 * s), (cx + 3.5 * s, cy - 11 * s)], 2.4 * s, chifre)
    a.poli([(cx - 4 * s, cy - 3.5 * s), (cx - 10 * s, cy - 2.5 * s), (cx - 4.5 * s, cy)], rampa)
    a.poli([(cx + 4 * s, cy - 3.5 * s), (cx + 10 * s, cy - 2.5 * s), (cx + 4.5 * s, cy)], rampa)
    a.elipse(cx, cy - 0.5 * s, 4.6 * s, 5.4 * s, rampa)
    a.elipse(cx, cy + 4 * s, 3.2 * s, 2.6 * s, rampa)
    a.poli([(cx - 1.4 * s, cy + 6 * s), (cx + 1.4 * s, cy + 6 * s), (cx, cy + 10 * s)], rampa)
    a.ret(cx - 3 * s, cy - 2 * s, cx - 1.4 * s, cy - 1.2 * s, OURO, liso=True)
    a.ret(cx + 1.4 * s, cy - 2 * s, cx + 3 * s, cy - 1.2 * s, OURO, liso=True)
    a.ponto(round(cx - 2.2 * s), round(cy - 1.6 * s), CONTORNO)
    a.ponto(round(cx + 2.2 * s), round(cy - 1.6 * s), CONTORNO)
    a.brilho(round(cx - 2 * s), round(cy - 4 * s))


def cachorro(a, cx, cy, s=1.0, rampa=MADEIRA, crista=VERMELHO):
    if crista:
        a.poli([(cx - 3 * s, cy - 5 * s), (cx - 2 * s, cy - 10 * s), (cx - 0.5 * s, cy - 6 * s), (cx + 1 * s, cy - 11 * s),
                (cx + 2 * s, cy - 6 * s), (cx + 3.5 * s, cy - 9 * s), (cx + 3.5 * s, cy - 4 * s)], crista)
    a.poli([(cx - 6 * s, cy - 3 * s), (cx - 9 * s, cy - 10 * s), (cx - 3 * s, cy - 5 * s)], rampa)
    a.poli([(cx + 6 * s, cy - 3 * s), (cx + 9 * s, cy - 10 * s), (cx + 3 * s, cy - 5 * s)], rampa)
    a.elipse(cx, cy, 7 * s, 6.5 * s, rampa)
    a.elipse(cx, cy + 4 * s, 4 * s, 3 * s, OSSO)
    a.elipse(cx, cy + 2.6 * s, 1.5 * s, 1.1 * s, PRETO, liso=True)
    a.elipse(cx - 3 * s, cy - 1.5 * s, 1.0 * s, 1.2 * s, PRETO, liso=True)
    a.elipse(cx + 3 * s, cy - 1.5 * s, 1.0 * s, 1.2 * s, PRETO, liso=True)


def rato(a, x, y, s=1.0, rampa=RATO):
    """Rato de perfil virado para a esquerda (caixa ~25x12 em s=1)."""
    a.traco([(x + 20 * s, y + 7 * s), (x + 24 * s, y + 3 * s), (x + 22 * s, y), (x + 25 * s, y - 3 * s)], 1.2 * s + 0.2, ROSA, liso=True)
    a.elipse(x + 13 * s, y + 6 * s, 8 * s, 5 * s, rampa)
    a.poli([(x + 7 * s, y + 2 * s), (x, y + 6.5 * s), (x + 7 * s, y + 10 * s)], rampa)
    a.elipse(x + 7.5 * s, y + 1.5 * s, 2.2 * s, 2.4 * s, ROSA)
    a.elipse(x + 4.4 * s, y + 5 * s, 0.9 * s + 0.2, 0.9 * s + 0.2, VERMELHO, liso=True)
    a.ponto(round(x), round(y + 6.5 * s), ROSA[1])
    a.ret(x + 9 * s, y + 10 * s, x + 10.5 * s, y + 11.5 * s, ROSA, liso=True)
    a.ret(x + 16 * s, y + 10 * s, x + 17.5 * s, y + 11.5 * s, ROSA, liso=True)


def tijolo(a, cx, cy, ang, w=8.0, h=4.0):
    c, sn = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    pts = [(cx + dx * c - dy * sn, cy + dx * sn + dy * c) for dx, dy in ((-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2))]
    a.poli(pts, TIJOLO)
    for t in (-0.25, 0.25):
        a.ponto(round(cx + t * w * c), round(cy + t * w * sn), TIJOLO[0])


def boombox(a, y=9):
    a.traco([(6, y), (7, y - 5), (19, y - 5), (20, y)], 1.6, PRETO, liso=True)
    a.ret(2, y, 23, y + 12, METAL)
    for cx in (7.5, 18.5):
        a.elipse(cx, y + 6.5, 4.2, 4.2, PRETO)
        a.elipse(cx, y + 6.5, 2.2, 2.2, CONCRETO, liso=True)
        a.ponto(round(cx), round(y + 6.5), PRETO[0])
    a.ret(11, y + 2, 14, y + 4, VERDE, liso=True)
    a.ret(11, y + 7, 14, y + 10, PRETO, liso=True)


def lata_de_spray(a, x, y, alt=15, larg=8, rampa=VERMELHO):
    a.ret(x + larg / 2 - 1, y - 2, x + larg / 2 + 1, y, METAL, liso=True)
    a.poli([(x, y + 2), (x + 1.5, y), (x + larg - 2.5, y), (x + larg - 1, y + 2)], METAL)
    a.ret(x, y + 2, x + larg - 1, y + alt, rampa)
    a.ret(x, y + alt * 0.5, x + larg - 1, y + alt * 0.5 + 2, PRETO, liso=True)


def rojao(a, x0, y0, x1, y1, rampa=VERMELHO):
    dx, dy = x1 - x0, y1 - y0
    c = math.hypot(dx, dy)
    ux, uy = dx / c, dy / c
    a.traco([(x0 - ux * 6, y0 - uy * 6), (x0, y0)], 1.2, MADEIRA, liso=True)
    a.traco([(x0, y0), (x1, y1)], 4.6, rampa)
    nx, ny = -uy, ux
    a.poli([(x1 + nx * 2.6, y1 + ny * 2.6), (x1 + ux * 5, y1 + uy * 5), (x1 - nx * 2.6, y1 - ny * 2.6)], OSSO)
    mx, my = x0 + dx * 0.55, y0 + dy * 0.55
    a.traco([(mx + nx * 2.2, my + ny * 2.2), (mx - nx * 2.2, my - ny * 2.2)], 1.4, OURO, liso=True)


def nuvem(a, pontos, rampa=TOXICO):
    for cx, cy, rx, ry in pontos:
        a.elipse(cx, cy, rx, ry, rampa)


def p_berro_do_bode(a):
    cabeca_bode(a, 9, 13, 0.95)
    ondas(a, 14, 17, [5, 8, 11], OURO, -55, 25, 1.5)


def p_boombox(a):
    boombox(a, 9)
    ondas(a, 13, 9, [9, 12], ROXO, 215, 325, 1.3)


def p_cachorro_punk(a):
    cachorro(a, 13, 13)
    a.ret(6, 19.5, 20, 21.5, PRETO, liso=True)
    for x in (8, 11, 14, 17):
        a.poli([(x - 1, 22), (x + 1, 22), (x, 24.5)], METAL, liso=True)


def p_camera_lenta(a):
    a.ret(4, 2, 21, 4, MADEIRA)
    a.ret(4, 21, 21, 23, MADEIRA)
    a.poli([(6.5, 5), (18.5, 5), (13.5, 12.5), (18.5, 20), (6.5, 20), (11.5, 12.5)], AZUL)
    a.poli([(8.5, 7.5), (16.5, 7.5), (12.5, 11.5)], OURO, liso=True)
    a.poli([(7.5, 20), (17.5, 20), (12.5, 16)], OURO, liso=True)
    a.linha(12, 12, 12, 16, OURO[2])
    a.ret(4, 5, 5, 20, MADEIRA, liso=True)
    a.ret(20, 5, 21, 20, MADEIRA, liso=True)
    a.brilho(8, 6)


def p_chuva_de_tijolos(a):
    for x0, y0 in ((3, 1), (11, 0), (19, 3)):
        a.traco([(x0, y0), (x0 + 1, y0 + 5)], 1.0, CONCRETO, liso=True)
    tijolo(a, 6, 11, -20)
    tijolo(a, 15, 8, 15)
    tijolo(a, 13, 19, -8, 9, 4.4)
    tijolo(a, 21, 15, 30, 7, 3.6)


def p_clone_fantasma(a):
    a.elipse(13, 10, 7, 7, FANTASMA)
    a.ret(6, 10, 20, 20, FANTASMA)
    for x in (6, 10.7, 15.4):
        a.poli([(x, 20), (x + 2.35, 24), (x + 4.7, 20)], FANTASMA)
    a.elipse(10, 10, 1.4, 2.0, PRETO, liso=True)
    a.elipse(16, 10, 1.4, 2.0, PRETO, liso=True)
    a.elipse(13, 15, 1.8, 1.3, PRETO, liso=True)
    a.elipse(13, 4.5, 6, 2.6, VERMELHO)
    a.ret(13, 4.5, 23, 6, VERMELHO_B, liso=True)


def p_corrente(a):
    elos = ((5, 20, 4.2, 2.8), (10, 15, 2.8, 4.2), (15, 10, 4.2, 2.8), (20, 5, 2.8, 4.2))
    for cx, cy, rx, ry in elos:
        a.elipse(cx, cy, rx + 0.6, ry + 0.6, METAL)
        a.elipse(cx, cy, rx - 1.2, ry - 1.2, None)
    a.arco(21, 20, 3, 180, 360, 1.6, METAL, 10)
    a.ret(17, 20, 25, 25, OURO)
    a.ret(20.5, 22, 21.5, 24, PRETO, liso=True)


def p_corrimao_eletrico(a):
    trilho(a, 15)
    raio(a, 8, 0, 1.05, OURO)
    for cx, cy in ((4, 12), (20, 12), (16, 21)):
        estrela(a, cx, cy, 2.6, AZUL, 4, 0.35)


def p_latas_bomba(a):
    lata_de_spray(a, 5, 9, 15, 10, VERMELHO)
    a.traco([(10, 7), (13, 4), (17, 5)], 1.1, OSSO, liso=True)
    estrela(a, 19.5, 4.5, 3.6, OURO, 4, 0.35)
    a.ret(7, 16, 12, 17, OSSO, liso=True)


def p_marmitas_bomba(a):
    a.arco(12.5, 9, 4, 180, 360, 1.6, PRETO, 10, liso=True)
    a.ret(3, 9, 22, 12, BRANCO)
    a.ret(3, 12, 22, 22, METAL)
    a.ret(6, 10.5, 7, 14, CONCRETO, liso=True)
    a.ret(18, 10.5, 19, 14, CONCRETO, liso=True)
    a.ret(10, 15, 15, 19, VERMELHO, liso=True)
    a.linha(12, 16, 12, 17, OSSO[3])
    a.ponto(12, 18, OSSO[3])
    a.traco([(20, 9), (22, 5), (24, 4)], 1.0, OSSO, liso=True)
    estrela(a, 23, 3, 2.6, OURO, 4, 0.35)


def p_microfonia(a):
    a.traco([(12, 12), (21, 22)], 3.4, PRETO)
    a.traco([(21, 22), (24, 25)], 1.2, PRETO, liso=True)
    a.elipse(9, 9, 5.4, 5.4, METAL)
    for x, y in ((7, 7), (9, 6), (11, 8), (8, 10), (10, 11), (6, 9)):
        a.ponto(x, y, METAL[0])
    a.ret(11, 12, 13, 14, OURO, liso=True)
    raio(a, 17, 0, 0.7, ROXO)
    ondas(a, 9, 9, [8], ROXO, 260, 350, 1.3)


def p_ratazanas(a):
    rato(a, 10, 2, 0.6, PRETO)
    rato(a, 0, 10, 1.0)


def p_rojao(a):
    rojao(a, 7, 19, 18, 8)
    chama(a, 6, 25, 6, 5)
    for x, y in ((3, 13), (10, 23), (13, 21)):
        a.elipse(x, y, 0.8, 0.8, OURO, liso=True)


def p_shape_bumerangue(a):
    a.arco(13, 21, 10, 200, 340, 5.0, VERMELHO, 16)
    a.arco(13, 21, 10, 210, 330, 1.8, PRETO, 14, liso=True)
    for ang in (205, 335):
        r = math.radians(ang)
        a.elipse(13 + 13.2 * math.cos(r), 21 + 13.2 * math.sin(r), 1.6, 1.6, OSSO, liso=True)
    a.arco(13, 21, 15, 225, 315, 1.2, OSSO, 10, liso=True)
    a.arco(13, 21, 17.5, 240, 300, 1.0, OSSO, 8, liso=True)


def p_spray_toxico(a):
    lata_de_spray(a, 3, 10, 14, 8, VERDE)
    nuvem(a, ((15, 8, 5, 4), (20, 12, 4.4, 3.8), (15, 14, 4.4, 3.4), (21, 5, 3, 2.6)))
    a.elipse(14, 9, 1, 1, PRETO, liso=True)
    a.elipse(17, 9, 1, 1, PRETO, liso=True)
    a.ret(14, 12, 17, 12.5, PRETO, liso=True)


def p_trilha_de_gasolina(a):
    a.traco([(13, 8), (17, 3)], 2.0, METAL)
    a.poli([(3, 8), (13, 8), (15, 10), (15, 21), (3, 21)], VERMELHO)
    a.ret(5, 4, 10, 7.5, VERMELHO_B)
    a.ret(6.5, 5.5, 8.5, 7.5, None)
    a.ret(5, 13, 13, 15, OURO, liso=True)
    a.elipse(20, 23.5, 5.5, 1.6, PRETO, liso=True)
    chama(a, 21, 24, 9, 6)


def f_inferno_de_rojao(a):
    chama(a, 13, 25, 11, 18)
    rojao(a, 4, 18, 13, 6, VERMELHO)
    rojao(a, 22, 18, 13, 5, ROXO)


def f_matilha_fantasma(a):
    cachorro(a, 17, 12, 0.8, FANTASMA, None)
    cachorro(a, 9, 15, 0.9, FANTASMA, ROXO)
    for x in (4, 22):
        a.elipse(x, 23, 1.1, 1.1, FANTASMA, liso=True)


def f_nuvem_quimica(a):
    nuvem(a, ((8, 10, 6, 5), (16, 8, 7, 6), (20, 14, 5, 4.4), (11, 15, 7, 4.6)))
    caveira(a, 8, 5, 0.7, OSSO)
    lata_de_spray(a, 2, 17, 7, 5, VERDE)
    lata_de_spray(a, 19, 18, 6, 5, VERMELHO)


def f_shape_acorrentado(a):
    shape(a, 3, 22, 22, 3, 6.0, VERMELHO)
    for cx, cy, rx, ry in ((6, 6, 3.2, 2.2), (10, 10, 2.2, 3.2), (14, 14, 3.2, 2.2), (18, 18, 2.2, 3.2), (22, 22, 3.2, 2.2)):
        a.elipse(cx, cy, rx + 0.6, ry + 0.6, OURO)
        a.elipse(cx, cy, rx - 1, ry - 1, None)


def f_show_de_alta_tensao(a):
    boombox(a, 12)
    raio(a, 2, 0, 0.75, AZUL)
    raio(a, 17, 0, 0.75, AZUL)
    estrela(a, 13, 3, 3, OURO, 4, 0.35)


def c_cabra_da_peste(a):
    cabeca_bode(a, 12, 13)
    selo(a, "5", 24, 24, OURO)


def c_teimoso_que_nem_bode(a):
    cabeca_bode(a, 12, 13, 1.0, OSSO, OURO)
    a.ret(14, 4, 18, 6, OSSO, liso=True)
    a.linha(15, 5, 17, 5, PELE[1])
    selo(a, "40", 24, 24, OURO)


def caixa_de_entrega(a, x, y, s=1.0, rampa=PAPELAO):
    a.poli([(x, y + 4 * s), (x + 8 * s, y), (x + 18 * s, y + 4 * s), (x + 10 * s, y + 8 * s)], rampa)
    a.poli([(x, y + 4 * s), (x + 10 * s, y + 8 * s), (x + 10 * s, y + 19 * s), (x, y + 15 * s)], rampa)
    a.poli([(x + 10 * s, y + 8 * s), (x + 18 * s, y + 4 * s), (x + 18 * s, y + 15 * s), (x + 10 * s, y + 19 * s)], rampa)
    a.traco([(x + 4 * s, y + 2 * s), (x + 14 * s, y + 6 * s)], 1.6 * s, OSSO, liso=True)


def c_entrega_no_prazo(a):
    caixa_de_entrega(a, 2, 3)
    lata_amassada(a, 15, 15, VERDE)
    lata_amassada(a, 4, 17, VERDE)


def c_motoboy_do_apocalipse(a):
    caixa_de_entrega(a, 3, 8, 0.9, OURO)
    a.elipse(9, 6, 6, 5, VERMELHO)
    a.ret(3, 6, 15, 11, None)
    a.ret(4, 6, 14, 7.5, PRETO, liso=True)
    selo(a, "10", 24, 24, OURO)


def c_obra_embargada(a):
    a.poli([(10, 2), (14, 2), (19, 21), (5, 21)], LARANJA)
    a.poli([(8.8, 7), (15.2, 7), (16, 10), (8, 10)], BRANCO, liso=True)
    a.poli([(7.3, 13), (16.7, 13), (17.5, 16), (6.5, 16)], BRANCO, liso=True)
    a.ret(2, 21, 22, 23, PRETO)
    tijolo(a, 21, 17, -10, 7, 3.6)
    selo(a, "10", 24, 24, OURO)


def c_doze_de_ouro(a):
    lata_amassada(a, 2, 13, OURO)
    lata_amassada(a, 14, 13, OURO)
    lata_amassada(a, 8, 3, OURO)
    selo(a, "12", 24, 24, VERDE)


def c_parede_de_tijolo(a):
    for linha in range(5):
        y = 3 + linha * 4
        deslocamento = 0 if linha % 2 == 0 else 4
        for coluna in range(4):
            x = 1 + deslocamento + coluna * 8
            if x + 7 > 25:
                continue
            a.ret(x, y, x + 6.6, y + 3.2, TIJOLO)
    a.linha(12, 3, 10, 9, PRETO[0])
    a.linha(10, 9, 13, 14, PRETO[0])
    selo(a, "3", 24, 24, OURO)


def c_rainha_do_esgoto(a):
    rato(a, 0, 10, 1.0)
    a.poli([(2, 9), (3, 3), (5.5, 6.5), (7.5, 2), (9.5, 6.5), (12, 3), (13, 9)], OURO)
    a.elipse(7.5, 6.5, 0.9, 0.9, VERMELHO, liso=True)
    selo(a, "25", 24, 24, OURO)


def c_rata_de_pista(a):
    rato(a, 1, 3, 0.85)
    shape(a, 2, 18, 22, 18, 4.4, ROSA)
    selo(a, "12", 24, 24, OURO)


def c_roda_punk(a):
    punho(a, 6, 2, 1.0)
    a.ret(6, 15, 20, 19, PRETO)
    for x in (8, 11, 14, 17):
        a.poli([(x - 1, 15), (x + 1, 15), (x, 12.5)], METAL, liso=True)
        a.poli([(x - 1, 19), (x + 1, 19), (x, 21.5)], METAL, liso=True)
    selo(a, "300", 24, 24, OURO)


def c_sem_chefe_sem_patrao(a):
    a.anel(12, 13, 10.5, 8.2, VERMELHO)
    a.traco([(3, 24), (12, 1), (21, 24)], 2.6, PRETO)
    a.traco([(5, 16), (19, 16)], 2.4, PRETO)
    selo(a, "5", 25, 25, OURO)


# --- v6: conquistas que liberam as Malditas ---
MALDITO = [(0.12, 0.03, 0.18), (0.27, 0.1, 0.38), (0.42, 0.95, 0.25), (0.8, 1.0, 0.6)]


def c_pacto_com_o_asfalto(a):
    shape(a, 3, 23, 23, 3, 5.4, VERMELHO)
    shape(a, 3, 3, 23, 23, 5.4, PRETO)
    caveira(a, 8, 7, 0.95, OSSO)
    a.ret(10, 12, 12, 13, MALDITO[2:] + MALDITO[2:], liso=True)
    a.ret(15, 12, 17, 13, MALDITO[2:] + MALDITO[2:], liso=True)


def c_chifre_quente(a):
    chama(a, 6, 11, 5, 9)
    chama(a, 19, 11, 5, 9)
    cabeca_bode(a, 12.5, 15, 1.0, OSSO, FOGO)


def c_coroa_de_esgoto(a):
    a.elipse(13, 19, 11, 5, METAL)
    for x in (6, 10, 14, 18):
        a.ret(x, 16, x + 1, 22, PRETO, liso=True)
    a.poli([(4, 15), (3, 4), (8, 9), (13, 2), (18, 9), (23, 4), (22, 15)], OURO)
    for x, y in ((8, 11.5), (13, 9.5), (18, 11.5)):
        a.elipse(x, y, 1.3, 1.3, VERDE, liso=True)
    a.traco([(20, 14), (20.5, 19)], 1.6, VERDE, liso=True)


def c_alvara_vencido(a):
    a.poli([(4, 1), (19, 1), (22, 5), (22, 24), (4, 24)], OSSO)
    for y in (6, 9, 12):
        a.linha(7, y, 18, y, PRETO[2])
    a.anel(13, 17, 6.5, 4.8, VERMELHO)
    a.traco([(8, 20), (18, 14)], 2.4, VERMELHO)
    tijolo(a, 20, 21, -15, 9, 4.4)


def c_cinco_estrelas(a):
    caixa_de_entrega(a, 4, 7, 0.95, LARANJA)
    for x, y in ((3, 6), (8, 3), (13, 2), (18, 3), (23, 6)):
        estrela(a, x, y, 2.7, OURO, 5, 0.42)


def c_ultima_musica(a):
    a.traco([(8, 18), (20, 3)], 2.6, MADEIRA)
    a.ret(18, 1, 23, 4, PRETO)
    a.elipse(8, 18, 6.5, 5.5, VERMELHO)
    a.elipse(11, 14, 4, 3.6, VERMELHO)
    a.elipse(8.5, 17.5, 1.9, 1.9, PRETO, liso=True)
    raio(a, 14, 11, 0.8, OURO)


# Tabela: (grupo, id) -> (desenho, categoria da moldura)
MELHORIAS = {
    "rastro_de_borracha": (m_rastro_de_borracha, "habilidade"), "roda_reserva": (m_roda_reserva, "movimento"),
    "freada_brusca": (m_freada_brusca, "habilidade"),
    "aterrissagem_sismica": (m_aterrissagem_sismica, "habilidade"),
    "capacete_rachado": (m_capacete_rachado, "sobrevivencia"), "corrente_de_combos": (m_corrente_de_combos, "combate"),
    "energetico": (m_energetico, "sobrevivencia"), "escudo_de_bueiro": (m_escudo_de_bueiro, "sobrevivencia"),
    "estilo_lendario": (m_estilo_lendario, "combate"), "folego_de_combo": (m_folego_de_combo, "combate"),
    "giro_mortal": (m_giro_mortal, "habilidade"),
    "ima_de_geladeira": (m_ima_de_geladeira, "utilidade"), "impacto_amplo": (m_impacto_amplo, "combate"),
    "joelheiras": (m_joelheiras, "sobrevivencia"), "leitura_de_rua": (m_leitura_de_rua, "utilidade"),
    "lixa_afiada": (m_lixa_afiada, "combate"), "mola_no_shape": (m_mola_no_shape, "movimento"),
    "nitro_punk": (m_nitro_punk, "habilidade"), "olho_de_lince": (m_olho_de_lince, "combate"),
    "olho_grande": (m_olho_grande, "utilidade"), "pancada_brutal": (m_pancada_brutal, "combate"),
    "pe_de_borracha": (m_pe_de_borracha, "sobrevivencia"), "pes_ligeiros": (m_pes_ligeiros, "combate"),
    "remada_forte": (m_remada_forte, "movimento"), "rodas_eletricas": (m_rodas_eletricas, "habilidade"),
    "rolamentos_turbinados": (m_rolamentos_turbinados, "movimento"), "skate_flamejante": (m_skate_flamejante, "habilidade"),
    "trevo_podre": (m_trevo_podre, "utilidade"), "trucks_soltos": (m_trucks_soltos, "movimento"),
    # extras do sistema de melhorias (cura e latinhas quando as melhorias acabam)
    "cura": (lambda a: coracao(a, 13, 12, 10, VERMELHO), "sobrevivencia"),
    "latinhas": (o_sucateiro, "utilidade"),
    # v4: poderes de rua, exclusivos dos personagens e fusões
    "poder_berro_do_bode": (p_berro_do_bode, "poder"), "poder_boombox": (p_boombox, "poder"),
    "poder_cachorro_punk": (p_cachorro_punk, "poder"), "poder_camera_lenta": (p_camera_lenta, "poder"),
    "poder_chuva_de_tijolos": (p_chuva_de_tijolos, "poder"), "poder_clone_fantasma": (p_clone_fantasma, "poder"),
    "poder_corrente": (p_corrente, "poder"), "poder_corrimao_eletrico": (p_corrimao_eletrico, "poder"),
    "poder_latas_bomba": (p_latas_bomba, "poder"), "poder_marmitas_bomba": (p_marmitas_bomba, "poder"),
    "poder_microfonia": (p_microfonia, "poder"), "poder_ratazanas": (p_ratazanas, "poder"),
    "poder_rojao": (p_rojao, "poder"), "poder_shape_bumerangue": (p_shape_bumerangue, "poder"),
    "poder_spray_toxico": (p_spray_toxico, "poder"), "poder_trilha_de_gasolina": (p_trilha_de_gasolina, "poder"),
    "fusao_inferno_de_rojao": (f_inferno_de_rojao, "fusao"), "fusao_matilha_fantasma": (f_matilha_fantasma, "fusao"),
    "fusao_nuvem_quimica": (f_nuvem_quimica, "fusao"), "fusao_shape_acorrentado": (f_shape_acorrentado, "fusao"),
    "fusao_show_de_alta_tensao": (f_show_de_alta_tensao, "fusao"),
}
OFICINA = {
    "bolso_magnetico": o_bolso_magnetico, "mente_afiada": o_mente_afiada, "respiracao_de_combo": o_respiracao_de_combo,
    "saude_de_ferro": o_saude_de_ferro, "segunda_chance": o_segunda_chance, "sorte_grande": o_sorte_grande,
    "sucateiro": o_sucateiro, "treino_de_rua": o_treino_de_rua,
}
# --- v6.1: desafios que liberam os shapes lendários e malditos ---
def c_rua_inteira(a):
    a.poli([(8, 1), (18, 1), (25, 25), (1, 25)], PRETO)
    for y0, y1, l in ((3, 7, 1.0), (10, 15, 1.5), (18, 24, 2.2)):
        a.poli([(13 - l * 0.7, y0), (13 + l * 0.7, y0), (13 + l, y1), (13 - l, y1)], OURO, liso=True)
    chama(a, 5, 13, 3.5, 7)
    chama(a, 21, 13, 3.5, 7)


def c_sol_na_cara(a):
    estrela(a, 13, 12, 12.0, OURO, 12, 0.66)
    a.elipse(13, 12, 6.6, 6.6, LARANJA)
    a.ret(7, 10, 12, 12, PRETO, liso=True)
    a.ret(14, 10, 19, 12, PRETO, liso=True)
    a.ret(2, 19, 24, 24, VERDE)


def c_coveiro(a):
    a.poli([(8, 1), (18, 1), (23, 9), (19, 25), (7, 25), (3, 9)], [(0.2, 0.1, 0.05), (0.36, 0.2, 0.1), (0.52, 0.32, 0.17), (0.66, 0.44, 0.25)])
    a.ret(12, 4, 14, 20, OURO, liso=True)
    a.ret(8, 8, 18, 10, OURO, liso=True)


def c_lingua_de_fogo(a):
    a.elipse(13, 10, 11.5, 9, VERMELHO)
    a.elipse(13, 11, 8.5, 6, PRETO)
    for x in (6, 10, 14, 18):
        a.poli([(x, 5), (x + 3, 5), (x + 1.5, 9)], OSSO, liso=True)
    chama(a, 13, 18, 5.5, 13)


def c_dentro_do_prazo(a):
    a.ret(9, 1, 17, 25, PRETO)
    a.elipse(13, 13, 10, 10, OURO)
    a.elipse(13, 13, 7.6, 7.6, OSSO)
    a.traco([(13, 13), (13, 7)], 1.8, VERMELHO, liso=True)
    a.traco([(13, 13), (9.5, 15)], 1.8, PRETO, liso=True)


CONQUISTAS = {
    "rua_inteira": (c_rua_inteira, "abates"), "sol_na_cara": (c_sol_na_cara, "abates"), "coveiro": (c_coveiro, "abates"),
    "lingua_de_fogo": (c_lingua_de_fogo, "abates"), "dentro_do_prazo": (c_dentro_do_prazo, "abates"),
    "primeiro_sangue": (c_primeiro_sangue, "abates"), "abatedor": (c_abatedor, "abates"),
    "acougue": (c_acougue, "abates"), "exterminador": (c_exterminador, "abates"),
    "elite_da_quebrada": (c_elite_da_quebrada, "abates"),
    "brigao": (c_brigao, "a_pe"), "brigona": (c_brigona, "a_pe"), "voadora": (c_voadora, "a_pe"),
    "terremoto": (c_terremoto, "a_pe"), "mao_pesada": (c_mao_pesada, "a_pe"), "chute_de_rua": (c_chute_de_rua, "a_pe"),
    "rasteira": (c_rasteira, "a_pe"), "combo_a_pe": (c_combo_a_pe, "a_pe"),
    "combo_5": (c_combo_5, "manobras"), "combo_10": (c_combo_10, "manobras"), "combo_20": (c_combo_20, "manobras"),
    "na_manha": (c_na_manha, "manobras"), "manobreira": (c_manobreira, "manobras"), "girador": (c_girador, "manobras"),
    "especialista": (c_especialista, "manobras"),
    "cacador_de_chefes": (c_cacador_de_chefes, "chefes"), "cacador_de_minis": (c_cacador_de_minis, "chefes"),
    "lenda": (c_lenda, "chefes"), "sobrevivente": (c_sobrevivente, "chefes"),
    "rei_do_corrimao": (c_rei_do_corrimao, "grind"), "trilheiro": (c_trilheiro, "grind"),
    "maratonista": (c_maratonista, "jornada"), "sucateiro": (c_sucateiro, "jornada"),
    "cabra_da_peste": (c_cabra_da_peste, "personagem"), "teimoso_que_nem_bode": (c_teimoso_que_nem_bode, "personagem"),
    "entrega_no_prazo": (c_entrega_no_prazo, "personagem"), "motoboy_do_apocalipse": (c_motoboy_do_apocalipse, "personagem"),
    "obra_embargada": (c_obra_embargada, "personagem"), "parede_de_tijolo": (c_parede_de_tijolo, "personagem"),
    "rainha_do_esgoto": (c_rainha_do_esgoto, "personagem"), "rata_de_pista": (c_rata_de_pista, "personagem"),
    "roda_punk": (c_roda_punk, "personagem"), "sem_chefe_sem_patrao": (c_sem_chefe_sem_patrao, "personagem"),
    "doze_de_ouro": (c_doze_de_ouro, "personagem"),
    "pacto_com_o_asfalto": (c_pacto_com_o_asfalto, "maldita"), "chifre_quente": (c_chifre_quente, "maldita"),
    "coroa_de_esgoto": (c_coroa_de_esgoto, "maldita"), "alvara_vencido": (c_alvara_vencido, "maldita"),
    "cinco_estrelas": (c_cinco_estrelas, "maldita"), "ultima_musica": (c_ultima_musica, "maldita"),
}


# --- Montagem do quadro ----------------------------------------------------------------------
def misturar(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def _acaso(x, y, semente):
    """Ruído determinístico 0–1 por pixel (cada ícone tem sua semente)."""
    h = (x * 374761393 + y * 668265263 + semente * 1442695041) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF) / 65535.0


def _pixel_da_moldura(material, x, y, borda, cor, semente):
    r = _acaso(x, y, semente)
    claro_lado = x + y < QUADRO - 1  # topo/esquerda pegam luz
    if material == "lixa":  # lixa de shape: preta granulada com lascas de tinta
        base = (0.09, 0.09, 0.1) if borda == 2 else (0.14, 0.14, 0.15)
        if r > 0.72:
            base = (0.24, 0.24, 0.26)
        if r < 0.1:
            base = cor
        return base
    if material == "ferrugem":  # chapa pintada descascando, com ferrugem
        base = misturar(cor, (0, 0, 0), 0.25 if claro_lado else 0.5)
        if r < 0.38:
            base = (0.5, 0.24, 0.1) if r > 0.14 else (0.72, 0.38, 0.13)
        if borda == 2:
            base = misturar(base, (0, 0, 0), 0.45)
        return base
    if material == "papelao":  # papelão ondulado
        base = PAPELAO[2] if claro_lado else PAPELAO[1]
        if (x if borda and min(y, QUADRO - 1 - y) <= 2 else y) % 2 == 0:
            base = misturar(base, (0, 0, 0), 0.12)
        if borda == 2:
            base = PAPELAO[0]
        if r < 0.06:
            base = misturar(cor, (0, 0, 0), 0.3)
        return base
    if material == "zebrado":  # faixa de cuidado gasta
        listra = ((x + y) // 3) % 2 == 0
        base = cor if listra else (0.08, 0.08, 0.08)
        if borda == 2:
            base = misturar(base, (0, 0, 0), 0.4)
        if r < 0.12:
            base = misturar(base, (0.3, 0.25, 0.2), 0.6)
        return base
    if material == "spray":  # concreto com spray por cima
        base = (0.42, 0.42, 0.44) if claro_lado else (0.3, 0.3, 0.32)
        if r < 0.5:
            base = misturar(cor, (1, 1, 1), 0.15) if r < 0.2 else cor
        if borda == 2:
            base = misturar(base, (0, 0, 0), 0.5)
        return base
    if material == "madeira":  # caixote
        grao = (y if min(y, QUADRO - 1 - y) <= 2 else x) % 3 == 0
        base = MADEIRA[2] if claro_lado else MADEIRA[1]
        if grao:
            base = MADEIRA[1] if claro_lado else MADEIRA[0]
        if borda == 2:
            base = MADEIRA[0]
        if r < 0.05:
            base = misturar(cor, (0, 0, 0), 0.2)
        return base
    if material in ("ouro", "ouro_toxico"):
        if borda == 1:
            base = OURO[3] if claro_lado else OURO[0]
        else:
            base = OURO[1]
        if material == "ouro_toxico" and (x + y) % 4 == 0 and borda == 2:
            base = OURO[0]
        if r < 0.07:
            base = OURO[0]
        return base
    if material == "trilho":
        base = METAL[2] if claro_lado else METAL[0]
        if borda == 2:
            base = METAL[1]
        if r < 0.08:
            base = METAL[3]
        return base
    if material == "xerox":  # papel xerocado
        base = (0.93, 0.9, 0.82) if borda == 1 else (0.8, 0.77, 0.7)
        if r < 0.14:
            base = (0.1, 0.1, 0.1)
        return base
    # concreto
    base = CONCRETO[2] if claro_lado else CONCRETO[0]
    if borda == 2:
        base = CONCRETO[1]
    if r < 0.12:
        base = misturar(base, (0, 0, 0), 0.35)
    return base


def _fundo(categoria, semente):
    """Moldura de material + fundo sujo com escorridos (sem o objeto)."""
    cor = MOLDURA[categoria]
    material = MATERIAL.get(categoria, "concreto")
    img = [[None] * QUADRO for _ in range(QUADRO)]
    escuro = misturar(cor, (0, 0, 0), 0.8)
    medio = misturar(cor, (0, 0, 0), 0.5)
    centro = (QUADRO - 1) / 2
    for y in range(QUADRO):
        for x in range(QUADRO):
            borda = min(x, y, QUADRO - 1 - x, QUADRO - 1 - y)
            if borda == 0:
                img[y][x] = CONTORNO
            elif borda <= 2:
                img[y][x] = _pixel_da_moldura(material, x, y, borda, cor, semente)
            else:
                d = math.hypot(x - centro + 3, y - centro + 4) / (QUADRO * 0.62)
                t = min(1.0, d)
                base = misturar(misturar(cor, (0, 0, 0), 0.2), escuro, t)
                if (x + y) % 2 == 0 and 0.45 < t < 0.6:
                    base = medio
                if material == "xerox" and x % 3 == 0 and y % 3 == 0:
                    base = misturar(base, (0, 0, 0), 0.4)
                # sujeira: manchas grandes e pontinhos
                if _acaso(x // 4, y // 4, semente + 7) < 0.18:
                    base = misturar(base, (0.12, 0.09, 0.05), 0.35)
                rr = _acaso(x, y, semente + 3)
                if rr < 0.05:
                    base = misturar(base, (0, 0, 0), 0.45)
                elif rr > 0.975:
                    base = misturar(base, (1, 1, 1), 0.18)
                img[y][x] = base
    # Escorridos descendo da moldura de cima (tinta, ferrugem, gosma ou sujeira).
    tinta = {"spray": misturar(cor, (1, 1, 1), 0.1), "ferrugem": (0.6, 0.3, 0.1), "ouro_toxico": TOXICO[2],
             "zebrado": (0.1, 0.1, 0.1)}.get(material, misturar(cor, (0, 0, 0), 0.6))
    quantos = 4 if material in ("spray", "ouro_toxico", "ferrugem") else 2
    for i in range(quantos):
        x = 5 + int(_acaso(i, 99, semente) * (QUADRO - 10))
        comprimento = 2 + int(_acaso(i, 98, semente) * (9 if material in ("spray", "ouro_toxico") else 4))
        for y in range(3, 3 + comprimento):
            img[y][x] = tinta
        img[3 + comprimento][x] = misturar(tinta, (0, 0, 0), 0.3)
        if comprimento > 4:
            img[2 + comprimento][x + 1] = tinta  # gota engrossa na ponta
    # Ferragens: parafusos (lixa/trilho), rebites (ferrugem), pregos (madeira).
    if material in ("lixa", "trilho", "madeira", "ouro", "ouro_toxico"):
        for px, py in ((1, 1), (QUADRO - 3, 1), (1, QUADRO - 3), (QUADRO - 3, QUADRO - 3)):
            img[py][px] = METAL[3] if material != "madeira" else METAL[2]
            img[py][px + 1] = METAL[1]
            img[py + 1][px] = METAL[1]
            img[py + 1][px + 1] = METAL[0]
    if material == "ferrugem":
        for p in (6, 13, 19, 25):
            for px, py in ((p, 1), (p, QUADRO - 2), (1, p), (QUADRO - 2, p)):
                img[py][px] = (0.78, 0.7, 0.62)
    if material == "concreto":  # rachadura num canto
        x, y = 2, 9
        for i in range(6):
            img[y][x] = (0.05, 0.05, 0.05)
            x += 1
            y += 1 if i % 2 == 0 else 0
    return img


def montar(arte, categoria, semente=1):
    cores = arte.cores()
    img = _fundo(categoria, semente)
    preenchido = lambda x, y: 0 <= x < N and 0 <= y < N and cores[y][x] is not None
    contorno = set()
    for y in range(-1, N + 1):
        for x in range(-1, N + 1):
            if preenchido(x, y):
                continue
            if any(preenchido(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                contorno.add((x, y))
    silhueta = {(x, y) for y in range(N) for x in range(N) if cores[y][x] is not None} | contorno
    for x, y in silhueta:  # sombra projetada
        sx, sy = x + DESLOCAMENTO + 2, y + DESLOCAMENTO + 2
        if 3 <= sx < QUADRO - 3 and 3 <= sy < QUADRO - 3:
            img[sy][sx] = misturar(img[sy][sx], (0, 0, 0), 0.55)
    for x, y in contorno:
        px, py = x + DESLOCAMENTO, y + DESLOCAMENTO
        if 0 <= px < QUADRO and 0 <= py < QUADRO and min(px, py, QUADRO - 1 - px, QUADRO - 1 - py) >= 2:
            img[py][px] = CONTORNO
    for y in range(N):
        for x in range(N):
            if cores[y][x] is not None:
                c = cores[y][x]
                if _acaso(x, y, semente + 11) < 0.04:  # encardido no objeto
                    c = misturar(c, (0.1, 0.08, 0.05), 0.35)
                img[y + DESLOCAMENTO][x + DESLOCAMENTO] = c
    if MATERIAL.get(categoria) == "papelao":  # silver tape nos cantos, por cima de tudo
        for y in range(QUADRO):
            for x in range(QUADRO):
                for d in (x + y, (QUADRO - 1 - x) + (QUADRO - 1 - y)):
                    if 3 <= d <= 6:
                        img[y][x] = (0.78, 0.8, 0.82) if d != 6 else (0.55, 0.57, 0.6)
                        if _acaso(x, y, semente + 5) < 0.15:
                            img[y][x] = (0.92, 0.93, 0.95)
    return img


def montar_solto(arte):
    """Arte sem moldura: fundo transparente, contorno preto e sombra dura deslocada."""
    cores = arte.cores()
    img = [[None] * QUADRO for _ in range(QUADRO)]
    preenchido = lambda x, y: 0 <= x < N and 0 <= y < N and cores[y][x] is not None
    contorno = set()
    for y in range(-1, N + 1):
        for x in range(-1, N + 1):
            if not preenchido(x, y) and any(preenchido(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                contorno.add((x, y))
    silhueta = {(x, y) for y in range(N) for x in range(N) if cores[y][x] is not None} | contorno
    for x, y in silhueta:
        sx, sy = x + DESLOCAMENTO + 2, y + DESLOCAMENTO + 2
        if 0 <= sx < QUADRO and 0 <= sy < QUADRO:
            img[sy][sx] = (0.0, 0.0, 0.0)
    for x, y in contorno:
        px, py = x + DESLOCAMENTO, y + DESLOCAMENTO
        if 0 <= px < QUADRO and 0 <= py < QUADRO:
            img[py][px] = CONTORNO
    for y in range(N):
        for x in range(N):
            if cores[y][x] is not None:
                img[y + DESLOCAMENTO][x + DESLOCAMENTO] = cores[y][x]
    return img


def moeda_latinha():
    """Latinha amassada verde ácido (a moeda do jogo), sem moldura, para preços e saldos."""
    a = Arte()
    a.poli([(8, 5), (18, 5), (19, 10), (16, 13), (19, 16), (18, 22), (8, 22), (7, 16), (10, 13), (7, 10)], VERDE)
    a.ret(8, 12, 17, 14, PRETO, liso=True)
    a.elipse(13, 5, 5, 1.6, METAL, liso=True)
    a.elipse(13, 22, 5, 1.4, METAL, liso=True)
    a.ponto(12, 4, METAL[3])
    a.ponto(14, 4, METAL[3])
    return a


# --- Estatísticas da tela de fim de jogo (soltas, sem moldura) ------------------------------
def estat_tempo():
    a = Arte()
    a.elipse(13, 14, 10, 10, OSSO)
    a.anel(13, 14, 10, 8.2, VERMELHO, liso=True)
    a.ret(11, 1, 15, 3, VERMELHO, liso=True)
    a.traco([(13, 14), (13, 8)], 1.8, PRETO, liso=True)
    a.traco([(13, 14), (18, 16)], 1.8, PRETO, liso=True)
    a.elipse(13, 14, 1.3, 1.3, VERMELHO, liso=True)
    return a


def estat_zumbis():
    a = Arte()
    caveira(a, 4, 4, 1.3, ZUMBI)
    return a


def estat_nivel():
    a = Arte()
    a.poli([(13, 2), (24, 13), (18, 13), (18, 23), (8, 23), (8, 13), (2, 13)], VERDE)
    a.ret(8, 17, 18, 18, PRETO, liso=True)
    return a


def estat_pontos():
    a = Arte()
    pts = []
    for i in range(10):
        r = 11.5 if i % 2 == 0 else 5.0
        ang = math.radians(-90 + i * 36)
        pts.append((13 + r * math.cos(ang), 14 + r * math.sin(ang)))
    a.poli(pts, OSSO)
    return a


def estat_multiplicador():
    a = Arte()
    a.traco([(4, 4), (22, 22)], 5.0, VERMELHO)
    a.traco([(22, 4), (4, 22)], 5.0, VERMELHO_B)
    return a


ESTATISTICAS = {"tempo": estat_tempo, "zumbis": estat_zumbis, "latinhas": moeda_latinha,
                "nivel": estat_nivel, "pontos": estat_pontos, "multiplicador": estat_multiplicador}


# --- Dificuldades (recordes e tapume): chinelo, shape quebrado e caveira em fogo, soltos ------------
def dif_role():
    a = Arte()
    a.poli([(8, 2), (15, 1), (20, 6), (19, 13), (16, 17), (17, 23), (13, 25), (8, 24), (7, 17), (5, 11), (5, 5)], BRANCO)
    a.poli([(9, 4), (14, 3), (18, 7), (17, 13), (14, 17), (15, 22), (12, 23), (9, 22), (9, 17), (7, 11), (7, 6)], AZUL)
    a.traco([(12, 7), (7, 14)], 2.4, BRANCO)
    a.traco([(12, 7), (17, 14)], 2.4, BRANCO)
    return a


def dif_quebrada():
    a = Arte()
    a.poli([(9, 2), (16, 2), (19, 5), (19, 23), (16, 20), (14, 24), (12, 19), (9, 23), (7, 19), (6, 21), (6, 5)], MADEIRA)
    a.poli([(10, 4), (15, 4), (17, 7), (17, 16), (14, 14), (12, 17), (8, 14), (8, 7)], VERDE)
    a.ret(3, 8, 22, 9, METAL, liso=True)
    a.ret(2, 6, 5, 11, OSSO)
    a.ret(20, 6, 23, 11, OSSO)
    return a


def dif_deadline():
    a = Arte()
    a.poli([(3, 22), (2, 12), (5, 14), (6, 5), (10, 9), (13, 1), (16, 8), (20, 4), (21, 13), (24, 10), (23, 22)], FOGO)
    caveira(a, 6, 9, 1.0, OSSO)
    return a


DIFICULDADES = {"role": dif_role, "quebrada": dif_quebrada, "deadline": dif_deadline}


# --- Skatistas (ficha da seleção): passiva e movimento de cada um, soltos, sem moldura -----------
# A ficha imprime em três tintas (preto, a cor do skatista e claro): as rampas já saem nelas.
FICHA_COR = [(0.42, 0.42, 0.42), (0.5, 0.5, 0.5), (0.55, 0.55, 0.55), (0.8, 0.8, 0.8)]
FICHA_CLARO = [(0.6, 0.6, 0.6), (0.9, 0.9, 0.9), (0.95, 0.95, 0.95), (1.0, 1.0, 1.0)]
FICHA_TINTA = [(0.05, 0.05, 0.05)] * 4


def boneco(a, cabeca, tracos, rampa, raio=3.2, esp=2.6):
    """Gente de palito gordo: cabeça e membros."""
    for pts in tracos:
        a.traco(pts, esp, rampa, liso=True)
    a.elipse(cabeca[0], cabeca[1], raio, raio, rampa)


def shape_solto(a, x0, y0, x1, y1, rampa, esp=3.6):
    """Shape de lado com as duas rodas, em qualquer ângulo."""
    a.traco([(x0, y0), (x1, y1)], esp, rampa, liso=True)
    d = math.hypot(x1 - x0, y1 - y0)
    nx, ny = -(y1 - y0) / d, (x1 - x0) / d
    for q in (0.24, 0.76):
        a.elipse(x0 + (x1 - x0) * q + nx * 2.6, y0 + (y1 - y0) * q + ny * 2.6, 1.5, 1.5, FICHA_CLARO if rampa is not FICHA_CLARO else FICHA_COR, liso=True)


def punho_fechado(a, x, y, s, rampa=FICHA_COR):
    """Punho de frente: quatro dedos, polegar cruzado e pulso."""
    a.ret(round(x + 2 * s), round(y + 7 * s), round(x + 8 * s), round(y + 11 * s), FICHA_CLARO)
    a.ret(round(x), round(y + 1 * s), round(x + 10 * s), round(y + 7 * s), rampa)
    for d in range(4):
        x0 = x + d * 2.6 * s
        a.ret(round(x0), round(y), round(x0 + 1.7 * s), round(y + 4 * s), rampa, liso=True)
    a.ret(round(x + 1 * s), round(y + 5 * s), round(x + 7 * s), round(y + 6.4 * s), FICHA_CLARO, liso=True)


def tijolo_da_ficha(a, x, y, w=9, h=5):
    a.ret(x, y, x + w, y + h, FICHA_COR)
    a.ret(x, y, x + w, y + 1, FICHA_CLARO, liso=True)
    for k in (0.22, 0.5, 0.78):
        a.ponto(round(x + w * k), y + 4, FICHA_TINTA[0])


def s_bode_passiva(a):  # tombo de cabeça riscado com um X
    a.ret(0, 24, 26, 25, FICHA_COR, liso=True)
    boneco(a, (7, 19), [[(8, 16), (11, 8)], [(11, 8), (17, 6), (20, 9)], [(11, 8), (13, 1)], [(9, 14), (2, 12)], [(9, 14), (14, 17)]], FICHA_CLARO)
    shape_solto(a, 18, 2, 25, 5, FICHA_COR, 2.8)
    for pts in ([(16, 13), (25, 22)], [(25, 13), (16, 22)]):
        a.traco(pts, 3.8, FICHA_COR, liso=True)


def s_bode_movimento(a):  # chifres em carga
    a.poli([(5, 10), (13, 7), (21, 10), (18, 21), (13, 25), (8, 21)], OSSO)
    a.arco(5, 8, 5, 60, 260, 3.4, MADEIRA)
    a.arco(21, 8, 5, -80, 120, 3.4, MADEIRA)
    a.ret(9, 13, 10, 15, PRETO, liso=True)
    a.ret(16, 13, 17, 15, PRETO, liso=True)


def s_rata_passiva(a):  # três manobras diferentes, cada uma mais alta: soma
    shape_solto(a, 1, 21, 9, 21, FICHA_COR, 3.0)
    shape_solto(a, 9, 16, 15, 10, FICHA_COR, 3.0)
    shape_solto(a, 20, 9, 20, 1, FICHA_COR, 3.0)
    a.traco([(5, 3), (5, 11)], 2.8, FICHA_CLARO, liso=True)
    a.traco([(1, 7), (9, 7)], 2.8, FICHA_CLARO, liso=True)
    a.traco([(23, 24), (23, 17)], 2.6, FICHA_CLARO, liso=True)
    a.poli([(18, 18), (28, 18), (23, 12)], FICHA_CLARO, liso=True)


def s_rata_movimento(a):  # shape girando no ar, duas voltas
    shape_solto(a, 5, 17, 19, 9, FICHA_COR, 4.6)
    a.arco(12, 12, 10.5, 185, 300, 2.4, FICHA_CLARO, liso=True)
    a.poli([(15, 0), (22, 4), (15, 7)], FICHA_CLARO, liso=True)
    a.traco([(12, 21), (15, 24)], 1.8, FICHA_CLARO, liso=True)
    a.traco([(15, 21), (12, 24)], 1.8, FICHA_CLARO, liso=True)
    a.traco([(18, 18), (22, 18), (22, 21), (18, 21), (18, 25), (23, 25)], 1.9, FICHA_CLARO, liso=True)


def s_rata_poder(a):  # ratazana de perfil, dente à mostra
    a.traco([(19, 19), (24, 18), (25, 12), (21, 8), (23, 3)], 1.9, FICHA_CLARO, liso=True)
    a.elipse(14, 16.5, 8, 6, FICHA_COR)
    a.poli([(1, 17), (9, 9), (14, 12), (13, 21), (6, 21)], FICHA_COR)
    a.elipse(12, 8, 4, 4, FICHA_COR)
    a.elipse(12, 8, 2, 2, FICHA_CLARO, liso=True)
    a.ret(6, 14, 7, 15, FICHA_TINTA, liso=True)
    a.elipse(1.5, 17, 1.5, 1.5, FICHA_CLARO, liso=True)
    a.ret(4, 21, 5, 24, FICHA_CLARO, liso=True)
    a.ret(7, 21, 8, 24, FICHA_CLARO, liso=True)
    for x in (11, 17):
        a.ret(x, 22, x + 3, 24, FICHA_CLARO, liso=True)


def s_tijolo_passiva(a):  # zumbi bate no muro e sai voando
    for y, desvio in ((3, 0), (9, -4), (15, 0), (21, -4)):
        for x in (desvio, desvio + 7):
            a.ret(max(x, 0), y, min(x + 5, 9), y + 4, FICHA_COR)
    for pts in ([(11, 13), (14, 9)], [(11, 15), (15, 15)], [(11, 17), (14, 21)]):
        a.traco(pts, 1.8, FICHA_CLARO, liso=True)
    boneco(a, (23, 6), [[(21, 9), (17, 14)], [(17, 14), (18, 20), (15, 24)], [(17, 14), (23, 17), (25, 22)], [(20, 10), (15, 5)], [(20, 10), (26, 12)]], FICHA_CLARO, 3.0, 2.3)


def s_tijolo_movimento(a):  # punho gigante batendo no chão
    a.ret(9, 0, 17, 6, FICHA_CLARO)
    a.ret(6, 6, 20, 15, FICHA_COR)
    for x in (6, 10, 14, 18):
        a.ret(x, 12, x + 2, 17, FICHA_COR, liso=True)
    a.ret(8, 9, 16, 10, FICHA_CLARO, liso=True)
    a.ret(0, 19, 26, 20, FICHA_CLARO, liso=True)
    for pts in ([(13, 20), (10, 23), (12, 26)], [(6, 20), (3, 25)], [(20, 20), (23, 25)]):
        a.traco(pts, 1.8, FICHA_COR, liso=True)
    for pts in ([(3, 16), (0, 11)], [(23, 16), (26, 11)]):
        a.traco(pts, 2.0, FICHA_CLARO, liso=True)


def s_tijolo_poder(a):  # tijolos caindo do céu
    for x, y in ((0, 7), (15, 4), (8, 19)):
        for k in (1, 5, 8):
            a.traco([(x + k, y - 6), (x + k, y - 3)], 1.4, FICHA_CLARO, liso=True)
    tijolo_da_ficha(a, 0, 7, 10, 6)
    tijolo_da_ficha(a, 15, 4, 10, 6)
    tijolo_da_ficha(a, 8, 19, 10, 6)


def s_corre_passiva(a):  # latinha disparada
    for y, x in ((6, 6), (12, 0), (18, 4)):
        a.traco([(x, y), (11, y)], 2.2, FICHA_CLARO, liso=True)
    a.poli([(14, 3), (25, 3), (22, 22), (11, 22)], FICHA_COR)
    a.poli([(13, 9), (24, 9), (23, 15), (12, 15)], FICHA_CLARO)
    a.poli([(14, 1), (25, 1), (25, 4), (14, 4)], FICHA_CLARO, liso=True)
    a.poli([(11, 21), (22, 21), (22, 24), (11, 24)], FICHA_CLARO, liso=True)
    a.traco([(19, 10), (16, 13), (20, 13), (17, 16)], 1.4, FICHA_TINTA, liso=True)


def s_corre_movimento(a):  # bag girando em volta de quem segura
    a.arco(13, 13, 11.5, 15, 160, 2.4, FICHA_CLARO, liso=True)
    a.arco(13, 13, 11.5, 195, 330, 2.4, FICHA_CLARO, liso=True)
    a.poli([(-1, 17), (6, 15), (1, 10)], FICHA_CLARO, liso=True)
    a.poli([(27, 9), (20, 10), (25, 16)], FICHA_CLARO, liso=True)
    a.arco(13, 9, 4, 180, 360, 1.8, FICHA_CLARO, liso=True)
    a.ret(7, 8, 19, 20, FICHA_COR)
    a.ret(7, 11, 19, 11, FICHA_TINTA, liso=True)
    a.ret(10, 14, 16, 17, FICHA_CLARO, liso=True)


def s_corre_poder(a):  # marmita com pavio, no meio da explosão
    pts = []
    for i in range(20):
        r = 13.5 if i % 2 == 0 else 9.0
        ang = math.radians(i * 18 - 90)
        pts.append((13 + r * math.cos(ang), 13 + r * math.sin(ang)))
    a.poli(pts, FICHA_COR, liso=True)
    a.poli([(5, 13), (21, 13), (19, 21), (7, 21)], FICHA_CLARO)
    a.ret(3, 10, 23, 12, FICHA_CLARO, liso=True)
    a.ret(5, 13, 21, 13, FICHA_TINTA, liso=True)
    a.traco([(13, 10), (13, 6), (17, 4)], 1.6, FICHA_TINTA, liso=True)
    a.elipse(18, 3, 2, 2, FICHA_CLARO, liso=True)
    a.ret(9, 16, 10, 18, FICHA_TINTA, liso=True)
    a.ret(15, 16, 16, 18, FICHA_TINTA, liso=True)


def s_marrom_passiva(a):  # um, dois, três: cada soco maior
    punho_fechado(a, 0, 17, 0.55)
    punho_fechado(a, 7, 11, 0.75)
    punho_fechado(a, 16, 2, 1.0)
    for x, y, r in ((3, 13, 2), (11, 6, 3)):
        a.traco([(x - r, y), (x + r, y)], 1.4, FICHA_CLARO, liso=True)
        a.traco([(x, y - r), (x, y + r)], 1.4, FICHA_CLARO, liso=True)


def s_marrom_movimento(a):  # bota caindo, estrelinhas de tontura
    a.poli([(8, 0), (16, 0), (16, 8), (24, 11), (24, 15), (8, 15)], FICHA_COR)
    a.ret(7, 14, 24, 16, FICHA_CLARO, liso=True)
    for y in (4, 7, 10):
        a.ret(12, y, 16, y, FICHA_CLARO, liso=True)
    for x, y, r in ((4, 21, 4.4), (14, 23, 4.0), (23, 21, 4.4)):
        estrela(a, x, y, r, FICHA_CLARO)
    for pts in ([(4, 2), (4, 9)], [(20, 1), (20, 6)]):
        a.traco(pts, 1.6, FICHA_CLARO, liso=True)


def s_marrom_poder(a):  # microfone apitando
    a.traco([(11, 14), (3, 24)], 4.6, FICHA_COR)
    a.elipse(13, 10, 6, 6, FICHA_CLARO)
    for d in (-3, 0, 3):
        a.linha(13 + d, 5, 13 + d, 15, FICHA_COR[1])
        a.linha(8, 10 + d, 18, 10 + d, FICHA_COR[1])
    a.traco([(8, 13), (13, 17)], 2.0, FICHA_TINTA, liso=True)
    for d in (0, 4):
        a.traco([(19 + d, 2), (22 + d, 7), (19 + d, 10), (22 + d, 15), (19 + d, 19)], 1.9, FICHA_COR, liso=True)


SKATISTAS = {
    "bode": (s_bode_passiva, s_bode_movimento, p_berro_do_bode), "rata": (s_rata_passiva, s_rata_movimento, s_rata_poder),
    "tijolo": (s_tijolo_passiva, s_tijolo_movimento, s_tijolo_poder), "corre": (s_corre_passiva, s_corre_movimento, s_corre_poder),
    "marrom": (s_marrom_passiva, s_marrom_movimento, s_marrom_poder),
}


def gravar_png(caminho, img):
    tamanho = QUADRO * AMPLIAR
    linhas = []
    for y in range(tamanho):
        linha = bytearray(b"\x00")
        for x in range(tamanho):
            c = img[y // AMPLIAR][x // AMPLIAR]
            if c is None:
                linha += b"\x00\x00\x00\x00"
                continue
            linha += bytes([max(0, min(255, round(v * 255))) for v in c]) + b"\xff"
        linhas.append(bytes(linha))
    bloco = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    dados = (b"\x89PNG\r\n\x1a\n" + bloco(b"IHDR", struct.pack(">IIBBBBB", tamanho, tamanho, 8, 6, 0, 0, 0))
             + bloco(b"IDAT", zlib.compress(b"".join(linhas), 9)) + bloco(b"IEND", b""))
    with open(caminho, "wb") as f:
        f.write(dados)


def gerar():
    os.makedirs(PASTA, exist_ok=True)
    total = 0
    lotes = [("melhoria", {k: v for k, v in MELHORIAS.items()}),
             ("oficina", {k: (f, "oficina") for k, f in OFICINA.items()}),
             ("conquista", CONQUISTAS)]
    for prefixo, tabela in lotes:
        for ident, (desenho, categoria) in tabela.items():
            arte = Arte()
            desenho(arte)
            semente = sum(ord(c) * (i + 1) for i, c in enumerate(ident)) % 9973
            gravar_png(os.path.join(PASTA, "%s_%s.png" % (prefixo, ident)), montar(arte, categoria, semente))
            total += 1
    # Cadeado (conquista/oficina travada).
    arte = Arte()
    arte.arco(13, 10, 6, 180, 360, 2.6, METAL, 12)
    arte.ret(5, 10, 21, 23, OURO)
    arte.elipse(13, 15, 2, 2, PRETO, liso=True)
    arte.ret(12, 16, 14, 19, PRETO, liso=True)
    gravar_png(os.path.join(PASTA, "travado.png"), montar(arte, "travado", 5))
    gravar_png(os.path.join(PASTA, "moeda_latinha.png"), montar_solto(moeda_latinha()))
    for ident, desenho in ESTATISTICAS.items():
        gravar_png(os.path.join(PASTA, "estat_%s.png" % ident), montar_solto(desenho()))
    for ident, desenho in DIFICULDADES.items():
        gravar_png(os.path.join(PASTA, "dificuldade_%s.png" % ident), montar_solto(desenho()))
    for ident, (passiva, movimento, poder) in SKATISTAS.items():
        for qual, desenho in (("passiva", passiva), ("movimento", movimento), ("poder", poder)):
            arte = Arte()
            desenho(arte)
            gravar_png(os.path.join(PASTA, "skatista_%s_%s.png" % (ident, qual)), montar_solto(arte))
            total += 1
    print("[Ícones pixel] %d ícones -> %s" % (total + 2 + len(ESTATISTICAS) + len(DIFICULDADES), os.path.normpath(PASTA)))


if __name__ == "__main__":
    gerar()
