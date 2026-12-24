# -*- coding: utf-8 -*-
"""Confere a trilha da v6.3 e grava as amostras das passagens.

    python -I ferramentas/amostras_da_trilha.py          (mede volume, pico, tamanho e emenda do loop)
    python -I ferramentas/amostras_da_trilha.py gravar   (também refaz documentacao/amostras/*.wav)

Junta as camadas do mesmo jeito que o jogo: a etapa nova entra no começo do compasso, com a virada nos dois
últimos tempos da anterior."""
import math
import os
import sys
import wave
from array import array

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gerar_audio as ga  # noqa: E402

MUSICAS = os.path.join(ga.RAIZ, "audio", "musicas")
AMOSTRAS = os.path.join(ga.RAIZ, "documentacao", "amostras")


def ler(nome):
    with wave.open(os.path.join(MUSICAS, nome + ".wav")) as w:
        a = array("h", w.readframes(w.getnframes()))
    return array("f", (v / 32767.0 for v in a))


def juntar(camadas, tamanho):
    saida = array("f", bytes(4 * tamanho))
    for c in camadas:
        n = len(c)
        for i in range(tamanho):
            saida[i] += c[i % n]
    return saida


def db(x):
    return 20.0 * math.log10(max(x, 1e-9))


def emenda(a):
    """Salto entre a última e a primeira amostra, comparado com o maior salto de dentro da música."""
    dentro = max(abs(a[i + 1] - a[i]) for i in range(0, len(a) - 1))
    return abs(a[0] - a[-1]) / max(dentro, 1e-6)


def etapas(fase):
    familia = ga.FAMILIA[fase]
    for e in range(4):
        passo = int(round(ga.TAXA * 60.0 / ga.ANDAMENTOS[familia][e]))
        nomes = ["%s_%d_base" % (fase, e + 1), "%s_%d_bateria" % (familia, e + 1)] + (["%s_%d_riff" % (fase, e + 1)] if e else [])
        yield e, passo, nomes, familia


def principal():
    grava = "gravar" in sys.argv
    if grava:
        os.makedirs(AMOSTRAS, exist_ok=True)
        open(os.path.join(AMOSTRAS, ".gdignore"), "w").close()
    faixas = []
    for fase in ga.FAMILIA:
        amostra, volumes = array("f"), []
        for e, passo, nomes, familia in etapas(fase):
            camadas = [ler(n) for n in nomes]
            for n, c in zip(nomes, camadas):
                assert len(c) % (passo * 4) == 0, n + " não fecha em compassos"
                assert emenda(c) <= 1.0, "%s estala na volta (%.2f)" % (n, emenda(c))
            tudo = juntar(camadas, max(map(len, camadas)))
            volumes.append(db(ga.forca_ouvida(tudo)))
            pico = max(abs(min(tudo)), abs(max(tudo)))
            if grava:
                pedaco = juntar(camadas, passo * (8 if familia == "exploracao" else 4))
                if e < 3:
                    vir = ler("%s_%d_virada" % (familia, e + 1))
                    comeco = len(pedaco) - 2 * passo
                    resto = vir[2 * passo:2 * passo + int(ga.TAXA * 0.9)]
                    for i in range(2 * passo):
                        pedaco[comeco + i] += vir[i]
                else:
                    resto = array("f")
                if e:
                    for i, v in enumerate(sobra):
                        pedaco[i] += v
                sobra = resto
                amostra.extend(pedaco)
            faixas.append((fase, e + 1, volumes[-1], pico))
        print("%-12s %s  diferença %.1f dB" % (fase, " ".join("%6.1f" % v for v in volumes), max(volumes) - min(volumes)))
        if grava:
            gravar("fase_" + fase, amostra)
    grupos = [("chefe_" + n, ["chefe_%s_%d" % (n, k) for k in (1, 2, 3)]) for n in ga.CHEFES]
    grupos += [("sufoco", ["sufoco_%d" % k for k in (1, 2, 3)]), ("minichefe", ["minichefe"])]
    for titulo, nomes in grupos:
        lidas = [ler(n) for n in nomes]
        print("%-22s %s" % (titulo, " ".join("%6.1f" % db(ga.forca_ouvida(a)) for a in lidas)))
        for n, a in zip(nomes, lidas):
            assert emenda(a) <= 1.0, "%s estala na volta" % n
        if grava:
            gravar(titulo, array("f", (v for a in lidas for v in a[:len(a) // 4])))
    print("maior soma de camadas: %.2f" % max(f[3] for f in faixas))
    total = sum(os.path.getsize(os.path.join(MUSICAS, n)) for n in os.listdir(MUSICAS) if n.endswith(".wav"))
    print("músicas: %.1f MB" % (total / 1e6))


def gravar(nome, a):
    pico = max(1.0, max(abs(min(a)), abs(max(a))))
    dados = array("h", (int(v / pico * 32000) for v in a))
    with wave.open(os.path.join(AMOSTRAS, nome + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(ga.TAXA)
        w.writeframes(dados.tobytes())


if __name__ == "__main__":
    principal()
