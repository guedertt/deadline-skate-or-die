"""Gera o ícone do jogo: o bode em pixel art, desenhado à mão nas grades abaixo.

Cada caractere é um pixel; a tabela PALETA diz a cor. São três desenhos (16, 24 e 32 px), e os
tamanhos maiores são ampliações inteiras deles, sem filtro:
    16, 32 (do de 16 não: tem desenho próprio), 24, 48 (2 x 24), 64, 128 e 256 (2, 4 e 8 x 32).

Saída: recursos/icones/icone.png (256 px, janela) e recursos/icones/icone.ico (executável).
Python puro, sem bibliotecas.

Uso (na raiz do projeto):  python -I ferramentas/gerar_icone_do_jogo.py
"""
import os
import struct
import zlib

PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "recursos", "icones")

PALETA = {
    ".": (0, 0, 0, 0),
    "K": (20, 14, 18, 255),      # contorno
    "W": (240, 232, 212, 255),   # pelo na luz
    "w": (204, 194, 168, 255),   # pelo encardido
    "g": (142, 132, 116, 255),   # pelo na sombra
    "H": (162, 128, 88, 255),    # chifre na luz
    "h": (96, 70, 52, 255),      # chifre na sombra
    "F": (190, 134, 122, 255),   # focinho
    "R": (255, 40, 28, 255),     # olho
    "Y": (255, 214, 150, 255),   # brilho do olho
    "r": (206, 74, 58, 255),     # luz vermelha (lado esquerdo)
    "G": (168, 240, 40, 255),    # luz verde ácida (lado direito)
}

DESENHO_32 = """
..............KKKKKK...KKK......
.............KHHHHHHKKKhhhKKK...
............KHHhHHhHHHhhGhhGhK..
...........KHHhHHhHHHhhhhhGhhGK.
..........KHhHHKKKhHhHhhhhhhhGK.
..........KHHhHK.KhhHhHKKhhhhhGK
..........KhHHHK.KhhhhHK.KKhhhGK
..........KHhHHKKKhhhhKK...KhhGK
..........KHHhWWWWhhhhK....KhGK.
...KKK...KWWWWWWWWwhhK......KGK.
.KKwwwKKKWWWWWWWWWwggK.KKKK..K..
KrwwwwwwwWWWWWWWWwggggKgGGGKKK..
.KrwFFwwwKKWWWWWKKggggggggggGGK.
..KrwFFwrWKKKWWKKKwgggFFFggggGGK
...KrwwwrWRRKKWKKRRgggggFFgggGK.
....KKKwrWRYRRWRRYRgggggggggGK..
......KrWWWRRWWWRRwgggggggKKK...
......KrWWWWWWWWwggggKKKK.......
......KrWWWWWWWWwgggGK..........
......KrWWWWWWWwwggGK...........
.......KrWWWWWWwggGK............
.......KrWWWWWwwggGK............
......KFFFWWFFwwgGK.............
......KFKFFFKFwwgGK.............
......KFFFKFFFwwgGK.............
.......KFFKFFwwwgK..............
........KKKKKwwWwGK.............
.........KwWwWwWgGK.............
.........KKWwWwwGK..............
..........KWwWwgGK..............
...........KWwwGK...............
............KKKK................
"""

DESENHO_24 = """
.........KKKKK..KKKK....
........KHHhHHKKhhGhK...
.......KHHhHHhHhhhhhGK..
.......KHhHKKKhHhKKhhGK.
.......KhHHK.KhhhK.KhhGK
.......KHhHKKKhhhK..KhGK
.KKK...KHHWWWWhhK...KGK.
KrwwKKKWWWWWWWwgKKKK.K..
.KrFwwWWWWWWWWwggggGKKK.
..KrFwWKKWWWKKggggFFgGGK
...KKwWRKKWKKRgggggggGK.
....KrWRYRWRYRggggGKKK..
....KrWWRWWWRWgggKK.....
....KrWWWWWWWwggGK......
....KrWWWWWWwggGK.......
.....KrWWWWwwgGK........
.....KFFWWFwwgGK........
.....KKFFKFwwgGK........
.....KFFKFFwwgK.........
......KKKKKwWwGK........
.......KwWwWwgGK........
.......KKWwWwGK.........
.........KWwGK..........
..........KKK...........
"""

DESENHO_16 = """
.....KKKK.KKK...
....KHHHHKhhGK..
....KHKKHhKKhGK.
....KHK.KhK.KhGK
....KHWWWhK.KGK.
.KK.KWWWWgKKKK..
KrwKWWWWWggggGK.
.KrwKKWWKKgggK..
..KKRYWRYggKK...
...KrWWWWgGK....
....KrWWwgK.....
....KFFFwGK.....
....KKFKwGK.....
.....KKWwwK.....
......KWwGK.....
.......KKK......
"""


def ler(desenho):
    linhas = desenho.strip("\n").split("\n")
    lado = len(linhas)
    for i, linha in enumerate(linhas):
        if len(linha) != lado:
            raise SystemExit("linha %d do desenho de %d px tem %d colunas" % (i, lado, len(linha)))
    return [[PALETA[c] for c in linha] for linha in linhas]


def ampliar(grade, vezes):
    return [[cor for cor in linha for _ in range(vezes)] for linha in grade for _ in range(vezes)]


def png(grade):
    lado = len(grade)
    cru = b"".join(b"\0" + bytes(canal for cor in linha for canal in cor) for linha in grade)

    def bloco(tipo, dados):
        return struct.pack(">I", len(dados)) + tipo + dados + struct.pack(">I", zlib.crc32(tipo + dados))

    return (b"\x89PNG\r\n\x1a\n" + bloco(b"IHDR", struct.pack(">IIBBBBB", lado, lado, 8, 6, 0, 0, 0))
            + bloco(b"IDAT", zlib.compress(cru, 9)) + bloco(b"IEND", b""))


def bmp(grade):
    """Imagem de ícone clássica (DIB de 32 bits + máscara): a que todo leitor de .ico entende."""
    lado = len(grade)
    cores = b"".join(bytes((b, g, r, a)) for linha in reversed(grade) for (r, g, b, a) in linha)
    passo = ((lado + 31) // 32) * 4
    mascara = b""
    for linha in reversed(grade):
        bits = bytearray(passo)
        for x, cor in enumerate(linha):
            if cor[3] == 0:
                bits[x // 8] |= 0x80 >> (x % 8)
        mascara += bytes(bits)
    return struct.pack("<IiiHHIIiiII", 40, lado, lado * 2, 1, 32, 0, len(cores) + len(mascara), 0, 0, 0, 0) + cores + mascara


def ico(imagens):
    """imagens: lista de (lado, dados)."""
    saida = struct.pack("<HHH", 0, 1, len(imagens))
    posicao = 6 + 16 * len(imagens)
    for lado, dados in imagens:
        saida += struct.pack("<BBBBHHII", lado % 256, lado % 256, 0, 0, 1, 32, len(dados), posicao)
        posicao += len(dados)
    return saida + b"".join(dados for _, dados in imagens)


def tamanhos():
    d16, d24, d32 = ler(DESENHO_16), ler(DESENHO_24), ler(DESENHO_32)
    return [d16, d24, d32, ampliar(d24, 2), ampliar(d32, 2), ampliar(d32, 4), ampliar(d32, 8)]


def principal():
    os.makedirs(PASTA, exist_ok=True)
    grades = tamanhos()
    with open(os.path.join(PASTA, "icone.png"), "wb") as arquivo:
        arquivo.write(png(grades[-1]))
    imagens = [(len(g), png(g) if len(g) == 256 else bmp(g)) for g in grades]
    with open(os.path.join(PASTA, "icone.ico"), "wb") as arquivo:
        arquivo.write(ico(imagens))
    print("icone.png e icone.ico:", ", ".join(str(len(g)) for g in grades), "px")


if __name__ == "__main__":
    principal()
