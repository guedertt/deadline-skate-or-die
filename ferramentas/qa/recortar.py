"""Recorta e amplia (vizinho mais próximo) um PNG RGB/RGBA 8 bits. Python puro.
uso: python recortar.py entrada.png saida.png x y largura altura [escala]"""
import struct
import sys
import zlib


def ler_png(caminho):
    dados = open(caminho, "rb").read()
    pos = 8
    idat = b""
    while pos < len(dados):
        n = struct.unpack(">I", dados[pos:pos + 4])[0]
        tipo = dados[pos + 4:pos + 8]
        corpo = dados[pos + 8:pos + 8 + n]
        if tipo == b"IHDR":
            w, h, prof, cor = struct.unpack(">IIBB", corpo[:10])
        elif tipo == b"IDAT":
            idat += corpo
        pos += 12 + n
    canais = {0: 1, 2: 3, 4: 2, 6: 4}[cor]
    bruto = zlib.decompress(idat)
    linha = w * canais
    saida = []
    anterior = bytearray(linha)
    i = 0
    for _ in range(h):
        filtro = bruto[i]
        atual = bytearray(bruto[i + 1:i + 1 + linha])
        i += 1 + linha
        for x in range(linha):
            a = atual[x - canais] if x >= canais else 0
            b = anterior[x]
            c = anterior[x - canais] if x >= canais else 0
            if filtro == 1:
                atual[x] = (atual[x] + a) & 255
            elif filtro == 2:
                atual[x] = (atual[x] + b) & 255
            elif filtro == 3:
                atual[x] = (atual[x] + (a + b) // 2) & 255
            elif filtro == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                atual[x] = (atual[x] + (a if pa <= pb and pa <= pc else (b if pb <= pc else c))) & 255
        saida.append(atual)
        anterior = atual
    return w, h, canais, saida


def escrever_png(caminho, w, h, linhas):
    bruto = b"".join(b"\x00" + bytes(l) for l in linhas)
    def bloco(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n" + bloco(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += bloco(b"IDAT", zlib.compress(bruto, 6)) + bloco(b"IEND", b"")
    open(caminho, "wb").write(png)


if __name__ == "__main__":
    entrada, saida = sys.argv[1], sys.argv[2]
    x0, y0, lw, lh = (int(v) for v in sys.argv[3:7])
    escala = int(sys.argv[7]) if len(sys.argv) > 7 else 1
    w, h, c, linhas = ler_png(entrada)
    novas = []
    for y in range(lh):
        origem = linhas[min(y0 + y, h - 1)]
        nova = bytearray()
        for x in range(lw):
            px = min(x0 + x, w - 1) * c
            nova += origem[px:px + 3] * escala
        for _ in range(escala):
            novas.append(nova)
    escrever_png(saida, lw * escala, lh * escala, novas)
