"""Junta várias capturas PNG numa folha (grade), reduzindo cada uma por um fator inteiro.
Uso: python -I ferramentas/qa/folha.py saida.png colunas reducao img1.png img2.png ..."""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from recortar import ler_png, escrever_png

saida, cols, E = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
imgs = [ler_png(n) for n in sys.argv[4:]]
w0, h0 = imgs[0][0], imgs[0][1]
w, h = w0 // E, h0 // E
linhas_n = (len(imgs) + cols - 1) // cols
W, H = w * cols, h * linhas_n
linhas = []
for yy in range(H):
    l = bytearray()
    for cx in range(cols):
        idx = (yy // h) * cols + cx
        if idx >= len(imgs):
            l += bytes(w * 3)
            continue
        iw, ih, c, px = imgs[idx]
        row = px[min((yy % h) * E, ih - 1)]
        for x in range(w):
            o = min(x * E, iw - 1) * c
            l += bytes(row[o:o + 3])
    linhas.append(bytes(l))
escrever_png(saida, W, H, linhas)
