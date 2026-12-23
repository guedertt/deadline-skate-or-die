# -*- coding: utf-8 -*-
"""
Gerador de áudio ORIGINAL do DEADLINE: SKATE OR DIE.

Todos os sons (efeitos, interface, ambiente) e todas as músicas são sintetizados aqui do zero,
com osciladores, ruído, filtros e distorção — nenhum sample ou música de terceiros é usado.
Requer apenas Python 3 (biblioteca padrão). Rode a partir da raiz do projeto:

    python ferramentas/gerar_audio.py            (gera tudo)
    python ferramentas/gerar_audio.py efeitos    (só efeitos/interface/ambiente)
    python ferramentas/gerar_audio.py musicas    (só músicas)
    python ferramentas/gerar_audio.py historia   (só as músicas das cutscenes)
    python ferramentas/gerar_audio.py v4         (só os sons novos da v4: spray, folha)
    python ferramentas/gerar_audio.py v5         (só os da v5: berro, lata, trem e ambientes novos)

Saída: audio/efeitos_sonoros, audio/interface, audio/ambiente e audio/musicas (WAV 16 bits mono).
"""
import math
import os
import random
import struct
import sys
import wave
from array import array

TAXA = 22050
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOIS_PI = 2.0 * math.pi


# ---------------------------------------------------------------------------------------------
# Utilidades básicas
# ---------------------------------------------------------------------------------------------
def buffer(segundos):
    return array("f", bytes(4 * int(segundos * TAXA)))


def salvar(pasta, nome, amostras, volume=0.9):
    pico = max(1e-6, max(abs(min(amostras)), abs(max(amostras))))
    ganho = volume / pico
    dados = array("h", (int(max(-1.0, min(1.0, a * ganho)) * 32767) for a in amostras))
    caminho = os.path.join(RAIZ, "audio", pasta, nome + ".wav")
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    with wave.open(caminho, "wb") as arquivo:
        arquivo.setnchannels(1)
        arquivo.setsampwidth(2)
        arquivo.setframerate(TAXA)
        if sys.byteorder == "big":
            dados.byteswap()
        arquivo.writeframes(dados.tobytes())
    print("  %-28s %5.1f s" % (pasta + "/" + nome, len(amostras) / TAXA))


def misturar(destino, fonte, inicio_s=0.0, ganho=1.0, circular=False):
    """Soma `fonte` em `destino` a partir de inicio_s. Com circular=True a sobra volta ao começo (loops)."""
    inicio = int(inicio_s * TAXA)
    n = len(destino)
    for i, v in enumerate(fonte):
        j = inicio + i
        if j >= n:
            if not circular:
                break
            j %= n
        destino[j] += v * ganho


def nota(semitom, base=82.40689):
    """Frequência de uma nota em semitons acima de Mi1 (E2 = 82,4 Hz)."""
    return base * (2.0 ** (semitom / 12.0))


# ---------------------------------------------------------------------------------------------
# Osciladores, envelopes e filtros
# ---------------------------------------------------------------------------------------------
def envelope_exp(n, decaimento, ataque=0.002):
    a = max(1, int(ataque * TAXA))
    env = array("f", bytes(4 * n))
    k = math.exp(-1.0 / max(1.0, decaimento * TAXA))
    valor = 1.0
    for i in range(n):
        if i < a:
            env[i] = i / a
        else:
            valor *= k
            env[i] = valor
    return env


LIMITE_SVF = TAXA * 0.14  # acima disso o filtro de Chamberlin fica instável


def passa_baixa_simples(amostras, corte):
    """Passa-baixa de um polo (sempre estável), usado para cortes altos."""
    saida = array("f", bytes(4 * len(amostras)))
    alfa = 1.0 - math.exp(-DOIS_PI * min(corte, TAXA * 0.45) / TAXA)
    y = 0.0
    for i, x in enumerate(amostras):
        y += alfa * (x - y)
        saida[i] = y
    return saida


def passa_baixa(amostras, corte, ressonancia=0.0):
    """Filtro de variável de estado (Chamberlin) — passa-baixa com ressonância opcional."""
    if corte > LIMITE_SVF:
        return passa_baixa_simples(amostras, corte)
    saida = array("f", bytes(4 * len(amostras)))
    f = 2.0 * math.sin(math.pi * corte / TAXA)
    q = 1.0 - min(ressonancia, 0.95)
    baixo = banda = 0.0
    for i, x in enumerate(amostras):
        baixo += f * banda
        alto = x - baixo - q * banda
        banda += f * alto
        saida[i] = baixo
    return saida


def passa_alta(amostras, corte):
    saida = array("f", bytes(4 * len(amostras)))
    rc = 1.0 / (DOIS_PI * corte)
    dt = 1.0 / TAXA
    alfa = rc / (rc + dt)
    anterior_x = anterior_y = 0.0
    for i, x in enumerate(amostras):
        y = alfa * (anterior_y + x - anterior_x)
        saida[i] = y
        anterior_x, anterior_y = x, y
    return saida


def passa_faixa(amostras, centro, ressonancia=0.6):
    saida = array("f", bytes(4 * len(amostras)))
    f = 2.0 * math.sin(math.pi * min(centro, LIMITE_SVF) / TAXA)
    q = 1.0 - min(ressonancia, 0.95)
    baixo = banda = 0.0
    for i, x in enumerate(amostras):
        baixo += f * banda
        alto = x - baixo - q * banda
        banda += f * alto
        saida[i] = banda
    return saida


def distorcer(amostras, ganho):
    return array("f", (math.tanh(a * ganho) for a in amostras))


def ruido(segundos, rng):
    return array("f", (rng.uniform(-1.0, 1.0) for _ in range(int(segundos * TAXA))))


def serra(freq, segundos, desafinacao=0.0, fase=0.0):
    n = int(segundos * TAXA)
    passo = freq * (1.0 + desafinacao) / TAXA
    saida = array("f", bytes(4 * n))
    p = fase
    for i in range(n):
        saida[i] = 2.0 * p - 1.0
        p += passo
        if p >= 1.0:
            p -= 1.0
    return saida


def quadrada(freq, segundos, largura=0.5):
    n = int(segundos * TAXA)
    passo = freq / TAXA
    saida = array("f", bytes(4 * n))
    p = 0.0
    for i in range(n):
        saida[i] = 1.0 if p < largura else -1.0
        p += passo
        if p >= 1.0:
            p -= 1.0
    return saida


def seno(freq, segundos, varredura_para=None):
    n = int(segundos * TAXA)
    saida = array("f", bytes(4 * n))
    fase = 0.0
    for i in range(n):
        f = freq if varredura_para is None else freq * (varredura_para / freq) ** (i / max(1, n - 1))
        fase += DOIS_PI * f / TAXA
        saida[i] = math.sin(fase)
    return saida


def aplicar(amostras, env):
    return array("f", (a * e for a, e in zip(amostras, env)))


def somar(*fontes):
    n = max(len(f) for f in fontes)
    saida = array("f", bytes(4 * n))
    for f in fontes:
        for i, v in enumerate(f):
            saida[i] += v
    return saida


def escalar(amostras, ganho):
    return array("f", (a * ganho for a in amostras))


def fade(amostras, entrada=0.005, saida=0.02):
    n = len(amostras)
    a = int(entrada * TAXA)
    b = int(saida * TAXA)
    for i in range(min(a, n)):
        amostras[i] *= i / a
    for i in range(min(b, n)):
        amostras[n - 1 - i] *= i / b
    return amostras


def loop_suave(amostras, cruzamento=0.25):
    """Cruza o fim com o começo para o loop não estalar."""
    n = len(amostras)
    c = int(cruzamento * TAXA)
    for i in range(c):
        t = i / c
        amostras[i] = amostras[i] * t + amostras[n - c + i] * (1.0 - t)
    return array("f", amostras[: n - c])


# ---------------------------------------------------------------------------------------------
# Bateria
# ---------------------------------------------------------------------------------------------
def bumbo(rng, forca=1.0):
    corpo = aplicar(seno(110.0, 0.32, 42.0), envelope_exp(int(0.32 * TAXA), 0.11))
    clique = aplicar(passa_alta(ruido(0.02, rng), 2000.0), envelope_exp(int(0.02 * TAXA), 0.004))
    return escalar(distorcer(somar(escalar(corpo, 1.1), escalar(clique, 0.4)), 1.6), forca)


def caixa(rng, forca=1.0):
    tom = aplicar(seno(195.0, 0.2, 160.0), envelope_exp(int(0.2 * TAXA), 0.05))
    esteira = aplicar(passa_faixa(ruido(0.25, rng), 3200.0, 0.3), envelope_exp(int(0.25 * TAXA), 0.075))
    return escalar(distorcer(somar(escalar(tom, 0.6), escalar(esteira, 1.4)), 1.3), forca)


def chimbal(rng, aberto=False, forca=1.0):
    duracao = 0.28 if aberto else 0.06
    som = aplicar(passa_alta(ruido(duracao, rng), 7000.0), envelope_exp(int(duracao * TAXA), 0.09 if aberto else 0.018))
    return escalar(som, 0.55 * forca)


def prato(rng):
    som = aplicar(passa_alta(ruido(1.6, rng), 4500.0), envelope_exp(int(1.6 * TAXA), 0.55))
    return escalar(som, 0.5)


def tom_grave(rng, freq=90.0):
    corpo = aplicar(seno(freq * 1.4, 0.4, freq), envelope_exp(int(0.4 * TAXA), 0.16))
    return escalar(distorcer(corpo, 1.4), 0.9)


# ---------------------------------------------------------------------------------------------
# Instrumentos melódicos
# ---------------------------------------------------------------------------------------------
_cache_acordes = {}


def power_chord(semitom, duracao, abafado=False, base=82.40689, ganho_dist=7.0):
    """Guitarra distorcida: tônica + quinta + oitava, serras desafinadas, saturação e filtro."""
    chave = (semitom, round(duracao, 3), abafado, base, ganho_dist)
    if chave in _cache_acordes:
        return _cache_acordes[chave]
    f = nota(semitom, base)
    vozes = [serra(f, duracao, -0.003), serra(f, duracao, 0.004, 0.3), serra(f * 1.4983, duracao, 0.002, 0.6),
             serra(f * 2.0, duracao, -0.002, 0.1)]
    sinal = somar(*vozes)
    sinal = distorcer(escalar(sinal, 0.35), ganho_dist)
    sinal = passa_baixa(sinal, 1500.0 if abafado else 3400.0, 0.25)
    env = envelope_exp(len(sinal), 0.07 if abafado else max(0.25, duracao * 0.9), 0.003)
    resultado = fade(aplicar(sinal, env), 0.002, 0.015)
    _cache_acordes[chave] = resultado
    return resultado


def baixo(semitom, duracao, base=41.2034):
    f = nota(semitom, base)
    sinal = somar(serra(f, duracao), escalar(quadrada(f * 0.5, duracao), 0.4))
    sinal = passa_baixa(distorcer(escalar(sinal, 0.5), 2.5), 700.0, 0.3)
    return fade(aplicar(sinal, envelope_exp(len(sinal), max(0.15, duracao * 0.8), 0.004)), 0.002, 0.02)


def solo(semitom, duracao, base=329.6276, vibrato=5.5):
    """Linha solo (onda quadrada estreita com vibrato), para os momentos de chefe."""
    n = int(duracao * TAXA)
    f = nota(semitom, base)
    saida = array("f", bytes(4 * n))
    fase = 0.0
    for i in range(n):
        t = i / TAXA
        fi = f * (1.0 + 0.008 * math.sin(DOIS_PI * vibrato * t) * min(1.0, t * 4.0))
        fase = (fase + fi / TAXA) % 1.0
        saida[i] = 1.0 if fase < 0.3 else -1.0
    saida = passa_baixa(distorcer(escalar(saida, 0.4), 3.0), 2600.0, 0.4)
    return fade(aplicar(saida, envelope_exp(n, duracao * 1.2, 0.01)), 0.005, 0.03)


def pad(semitons, duracao, base=82.40689, corte=900.0):
    """Camada sombria sustentada (serras lentas filtradas)."""
    vozes = []
    for s in semitons:
        f = nota(s, base)
        vozes.append(serra(f, duracao, -0.004))
        vozes.append(serra(f, duracao, 0.005, 0.5))
    sinal = passa_baixa(escalar(somar(*vozes), 0.25), corte, 0.2)
    n = len(sinal)
    ataque = int(0.6 * TAXA)
    for i in range(n):
        g = min(1.0, i / ataque) * min(1.0, (n - i) / ataque)
        sinal[i] *= g
    return sinal


# ---------------------------------------------------------------------------------------------
# Composição
# ---------------------------------------------------------------------------------------------
class Faixa:
    def __init__(self, bpm, compassos, semente):
        self.bpm = bpm
        self.batida = 60.0 / bpm
        self.duracao = compassos * 4 * self.batida
        self.saida = buffer(self.duracao)
        self.rng = random.Random(semente)

    def t(self, compasso, tempo):
        return (compasso * 4 + tempo) * self.batida

    def por(self, som, compasso, tempo, ganho=1.0):
        misturar(self.saida, som, self.t(compasso, tempo), ganho, circular=True)

    def finalizar(self, nome, volume=0.88):
        mestre = distorcer(escalar(self.saida, 0.9), 1.2)
        salvar("musicas", nome, mestre, volume)


def bateria_punk(f, compassos, inicio=0, dbeat=False, preenchimento=True, chimbal_aberto=False):
    k = [bumbo(f.rng, 1.0), bumbo(f.rng, 0.85)]
    s = [caixa(f.rng, 1.0), caixa(f.rng, 0.8)]
    h = [chimbal(f.rng, False, 1.0), chimbal(f.rng, False, 0.7), chimbal(f.rng, True, 0.8)]
    c = prato(f.rng)
    for compasso in range(inicio, inicio + compassos):
        ultimo = (compasso - inicio) % 4 == 3
        for oitavo in range(8):
            tempo = oitavo * 0.5
            if dbeat:
                if oitavo in (0, 3, 4, 7) or (oitavo == 1 and compasso % 2 == 1):
                    f.por(k[oitavo % 2], compasso, tempo, 0.95)
                if oitavo in (2, 6):
                    f.por(s[0], compasso, tempo, 0.9)
            else:
                if oitavo in (0, 5) or (oitavo == 3 and compasso % 2 == 0):
                    f.por(k[0], compasso, tempo, 1.0)
                if oitavo in (2, 6):
                    f.por(s[0], compasso, tempo, 0.9)
            f.por(h[2] if (chimbal_aberto and oitavo % 2 == 1) else h[oitavo % 2], compasso, tempo, 0.7)
        if preenchimento and ultimo:
            for i, tempo in enumerate((3.0, 3.25, 3.5, 3.75)):
                f.por(s[i % 2], compasso, tempo, 0.7 + i * 0.08)
        if (compasso - inicio) % 4 == 0:
            f.por(c, compasso, 0.0, 0.8)


def guitarra_riff(f, padrao, compassos, inicio=0, ganho=0.42, baixo_ganho=0.5):
    """padrao: lista de (tempo_em_batidas, semitom, duração_em_batidas, abafado) para um compasso de 4 tempos
    ou para 2 compassos (tempos até 8). Repete ao longo de `compassos`."""
    extensao = 8 if any(p[0] >= 4 for p in padrao) else 4
    repeticoes = compassos * 4 // extensao
    for r in range(repeticoes):
        for tempo, semitom, dur, abafado in padrao:
            pos = r * extensao + tempo
            compasso, batida = divmod(pos, 4)
            duracao = dur * f.batida
            f.por(power_chord(semitom, duracao, abafado), inicio + int(compasso), batida, ganho)
            f.por(baixo(semitom, duracao), inicio + int(compasso), batida, baixo_ganho)


def musica_exploracao():
    f = Faixa(152, 16, 11)
    # Mi menor punk: i – VI – III – VII (Mi – Dó – Sol – Ré), colcheias abafadas com acentos abertos.
    def compasso_colcheias(semitom):
        return [(i * 0.5, semitom, 0.5, i % 4 != 0) for i in range(8)]
    progressao = [0, 8, 3, 10]
    for c in range(16):
        semitom = progressao[(c // 2) % 4]
        for tempo, s, d, abafado in compasso_colcheias(semitom):
            f.por(power_chord(s, d * f.batida, abafado), c, tempo, 0.4)
            f.por(baixo(s, d * f.batida), c, tempo, 0.5)
    bateria_punk(f, 16)
    f.finalizar("exploracao")


def musica_horda():
    f = Faixa(178, 16, 23)
    riff = [(0, 0, 0.5, False), (0.5, 0, 0.5, True), (1, 0, 0.5, True), (1.5, 3, 0.5, False),
            (2, 5, 0.5, False), (2.5, 5, 0.5, True), (3, 6, 0.5, False), (3.5, 5, 0.5, True),
            (4, 0, 0.5, False), (4.5, 0, 0.5, True), (5, 0, 0.5, True), (5.5, 3, 0.5, False),
            (6, 10, 0.5, False), (6.5, 8, 0.5, False), (7, 7, 1.0, False)]
    guitarra_riff(f, riff, 16, ganho=0.42)
    bateria_punk(f, 16, dbeat=True, chimbal_aberto=True)
    f.finalizar("horda")


def musica_chefe():
    f = Faixa(140, 16, 37)
    # Riff pesado com trítono (Mi – Si bemol) e "chugs" abafados; solo dissonante nos compassos 8–15.
    riff = [(0, -2, 0.25, True), (0.25, -2, 0.25, True), (0.5, -2, 0.5, True), (1, 4, 0.75, False),
            (2, -2, 0.25, True), (2.25, -2, 0.25, True), (2.5, -2, 0.5, True), (3, 5, 0.5, False), (3.5, 4, 0.5, False),
            (4, -2, 0.25, True), (4.25, -2, 0.25, True), (4.5, -2, 0.5, True), (5, 1, 0.75, False),
            (6, -2, 0.25, True), (6.5, -2, 0.25, True), (7, 6, 1.0, False)]
    guitarra_riff(f, riff, 16, ganho=0.45, baixo_ganho=0.6)
    k = bumbo(f.rng, 1.0)
    s = caixa(f.rng, 1.0)
    h = chimbal(f.rng, True, 0.9)
    pr = prato(f.rng)
    for c in range(16):
        for tempo in (0, 0.5, 1.5, 2.25, 2.5):
            f.por(k, c, tempo, 1.0)
        f.por(s, c, 1.0, 0.9)
        f.por(s, c, 3.0, 0.9)
        for i in range(4):
            f.por(h, c, i + 0.5, 0.5)
        if c % 4 == 0:
            f.por(pr, c, 0, 0.9)
    linha = [7, 6, 7, 10, 12, 11, 10, 6]
    for c in range(8, 16):
        f.por(solo(linha[c - 8], 2.0 * f.batida), c, 0, 0.22)
        f.por(solo(linha[(c - 7) % 8] - 1, 1.5 * f.batida), c, 2.5, 0.2)
    f.finalizar("chefe")


def musica_tensao():
    f = Faixa(100, 8, 41)
    for c in range(0, 8, 2):
        f.por(pad([0, 7, 12], 8 * f.batida + 1.0, base=41.2034, corte=500.0), c, 0, 0.5)
    pulso = [0, 0, 1, 0, 0, 0, 6, 5]
    for c in range(8):
        for i in range(8):
            if i in (0, 3, 6):
                f.por(baixo(pulso[(c + i) % 8] if i == 6 else 0, 0.4 * f.batida), c, i * 0.5, 0.55)
        f.por(bumbo(f.rng, 0.8), c, 0, 0.8)
        f.por(tom_grave(f.rng, 70.0), c, 2.5, 0.5)
        if c % 2 == 1:
            f.por(caixa(f.rng, 0.6), c, 3.0, 0.45)
        for i in range(4):
            f.por(chimbal(f.rng, False, 0.5), c, i + 0.5, 0.4)
    # Notas agudas esparsas e desafinadas (caixinha de música quebrada).
    for c, semitom in ((1, 15), (3, 14), (5, 18), (7, 13)):
        f.por(solo(semitom, 1.2, base=164.8138, vibrato=3.0), c, 1.0, 0.12)
    f.finalizar("tensao")


def musica_menu():
    f = Faixa(118, 16, 53)
    progressao = [0, 0, 8, 8, 3, 3, 10, 7]
    arpejo = [0, 7, 12, 7, 15, 12, 7, 12]
    for c in range(16):
        s = progressao[c % 8]
        # Guitarra "limpa" arpejada (pouca distorção) + acordes abertos a partir do compasso 8.
        for i, intervalo in enumerate(arpejo):
            nota_arpejo = power_chord(s + intervalo, 0.45 * f.batida, True, base=164.8138, ganho_dist=1.5)
            f.por(nota_arpejo, c, i * 0.5, 0.18)
        f.por(baixo(s, 2.0 * f.batida), c, 0, 0.5)
        f.por(baixo(s + 7, 1.0 * f.batida), c, 2.5, 0.35)
        if c >= 8:
            f.por(power_chord(s, 2.0 * f.batida, False), c, 0, 0.3)
            f.por(power_chord(s, 1.5 * f.batida, False), c, 2.0, 0.26)
    k = bumbo(f.rng, 0.9)
    sn = caixa(f.rng, 0.8)
    for c in range(16):
        f.por(k, c, 0, 0.8)
        f.por(k, c, 2.5, 0.6)
        f.por(sn, c, 1.0, 0.65 if c >= 4 else 0.0)
        f.por(sn, c, 3.0, 0.65 if c >= 4 else 0.0)
        for i in range(8):
            f.por(chimbal(f.rng, i == 7, 0.6), c, i * 0.5, 0.45 if c >= 2 else 0.0)
    f.finalizar("menu")


def musica_perseguicao():
    """Fuga das cutscenes: skate punk a mil, em Lá menor, com o baixo galopando e um solo que sobe sem parar."""
    f = Faixa(188, 16, 71)
    progressao = [5, 1, 8, 3]
    for c in range(16):
        s = progressao[(c // 2) % 4]
        for i in range(8):
            f.por(power_chord(s, 0.5 * f.batida, i % 8 not in (0, 3, 6)), c, i * 0.5, 0.4)
        for i in range(16):
            f.por(baixo(s + (12 if i % 4 == 3 else 0), 0.25 * f.batida), c, i * 0.25, 0.42)
    escada = [0, 3, 5, 7, 10, 12, 10, 7]
    for c in range(8, 16):
        for i in range(8):
            f.por(solo(5 + escada[(i + c) % 8] + (12 if c >= 12 and i % 2 else 0), 0.48 * f.batida, base=164.8138), c, i * 0.5, 0.17)
    bateria_punk(f, 16, dbeat=True, chimbal_aberto=True)
    f.finalizar("perseguicao")


def musica_show_da_marrom():
    """A banda da Marrom no Glub Park: hardcore torto e dançante, com paradas para a plateia pular."""
    f = Faixa(166, 16, 73)
    riff = [(0, 0, 0.5, False), (0.5, 0, 0.5, True), (1, 7, 0.5, False), (1.5, 6, 0.5, False), (2, 0, 0.5, True), (2.5, 0, 0.5, True), (3, 3, 1.0, False),
            (4, 0, 0.5, False), (4.5, 0, 0.5, True), (5, 10, 0.5, False), (5.5, 8, 0.5, False), (6, 5, 0.5, False), (7, 3, 0.5, False), (7.5, 2, 0.5, False)]
    guitarra_riff(f, riff, 16, ganho=0.44, baixo_ganho=0.55)
    bateria_punk(f, 16, chimbal_aberto=True)
    melodia = [(0, 12), (0.75, 12), (1.5, 15), (2, 17), (3, 18), (3.5, 17), (4, 15), (5, 12), (6, 10), (7, 7)]
    for r in range(4, 8):
        for tempo, s in melodia:
            compasso, batida = divmod(r * 8 + tempo, 4)
            f.por(solo(s, 0.7 * f.batida, base=164.8138, vibrato=7.0), int(compasso), batida, 0.2)
    f.finalizar("show_da_marrom")


def musica_amanhecer():
    """O fim: a guitarra limpa do menu virada para maior (Sol – Ré – Mi menor – Dó), que cresce até a banda inteira."""
    f = Faixa(104, 16, 79)
    progressao = [3, 10, 0, 8]
    arpejo = [0, 7, 12, 16, 12, 7, 12, 19]
    menor = [0, 7, 12, 15, 12, 7, 12, 19]
    for c in range(16):
        s = progressao[c % 4]
        for i, intervalo in enumerate(menor if s == 0 else arpejo):
            f.por(power_chord(s + intervalo, 0.48 * f.batida, True, base=164.8138, ganho_dist=1.3), c, i * 0.5, 0.17)
        f.por(baixo(s, 3.6 * f.batida), c, 0, 0.45)
        terca = 3 if s == 0 else 4
        f.por(pad([s, s + 7, s + 12 + terca], 4.0 * f.batida), c, 0, 0.2)
        if c >= 8:
            f.por(power_chord(s, 3.8 * f.batida, False), c, 0, 0.24)
    canto = [(4, 0, 19, 1.5), (4, 2, 17, 1.0), (4, 3, 15, 1.0), (5, 0, 17, 2.5), (6, 0, 15, 1.5), (6, 2, 12, 1.0), (6, 3, 10, 1.0), (7, 0, 12, 3.0)]
    for volta in range(3):
        for c, tempo, s, d in canto:
            f.por(solo(s, d * f.batida, base=164.8138, vibrato=4.5), c + volta * 4, tempo, 0.13 + volta * 0.02)
    k, sn = bumbo(f.rng, 0.9), caixa(f.rng, 0.75)
    for c in range(6, 16):
        f.por(k, c, 0, 0.8)
        f.por(k, c, 2.5, 0.6)
        f.por(sn, c, 1.0, 0.55)
        f.por(sn, c, 3.0, 0.55)
        for i in range(8):
            f.por(chimbal(f.rng, i == 7, 0.5), c, i * 0.5, 0.4)
    f.por(prato(f.rng), 8, 0, 0.6)
    f.finalizar("amanhecer")


def jingle_vitoria():
    f = Faixa(160, 4, 61)
    f.saida = buffer(6.0)
    sequencia = [(0, 0, 0.5), (0.5, 3, 0.5), (1, 7, 0.5), (1.5, 10, 0.5), (2, 12, 2.0), (4, 8, 1.0), (5, 10, 1.0), (6, 12, 6.0)]
    for tempo, s, d in sequencia:
        misturar(f.saida, power_chord(s, d * f.batida, False), tempo * f.batida, 0.45)
        misturar(f.saida, baixo(s, d * f.batida), tempo * f.batida, 0.5)
        misturar(f.saida, solo(s + 12, d * f.batida, base=164.8138), tempo * f.batida, 0.15)
    misturar(f.saida, prato(f.rng), 6 * f.batida, 0.8)
    misturar(f.saida, bumbo(f.rng), 6 * f.batida, 1.0)
    for i in range(8):
        misturar(f.saida, caixa(f.rng, 0.6 + i * 0.05), (2 + i * 0.25) * f.batida, 0.6)
    salvar("musicas", "vitoria", fade(distorcer(f.saida, 1.1), 0.01, 0.6), 0.85)


def jingle_derrota():
    f = Faixa(70, 4, 67)
    f.saida = buffer(6.5)
    for i, s in enumerate((7, 6, 5, 4, 0)):
        dur = 1.0 if i < 4 else 3.0
        misturar(f.saida, power_chord(s - 12, dur, False, ganho_dist=5.0), i * 0.75, 0.45)
        misturar(f.saida, baixo(s, dur), i * 0.75, 0.6)
    misturar(f.saida, tom_grave(f.rng, 55.0), 3.0, 1.0)
    misturar(f.saida, prato(f.rng), 3.0, 0.5)
    salvar("musicas", "derrota", fade(f.saida, 0.01, 1.5), 0.85)


# ---------------------------------------------------------------------------------------------
# Efeitos sonoros
# ---------------------------------------------------------------------------------------------
def efeitos():
    rng = random.Random(7)
    pasta = "efeitos_sonoros"

    # Rodas no asfalto: ruído grave filtrado + batidas das juntas da calçada (loop).
    base = passa_baixa(ruido(2.4, rng), 380.0, 0.4)
    graos = passa_faixa(ruido(2.4, rng), 1200.0, 0.2)
    rodas = somar(escalar(base, 1.4), escalar(graos, 0.08))
    for t in (0.3, 1.1, 1.9):
        misturar(rodas, aplicar(passa_baixa(ruido(0.05, rng), 900.0), envelope_exp(int(0.05 * TAXA), 0.01)), t, 1.2)
    salvar(pasta, "rodas_loop", loop_suave(rodas, 0.3), 0.7)

    # Ollie: estalo da tail no chão + "pop" de madeira.
    estalo = aplicar(passa_faixa(ruido(0.12, rng), 2500.0, 0.5), envelope_exp(int(0.12 * TAXA), 0.012))
    madeira = aplicar(seno(420.0, 0.12, 180.0), envelope_exp(int(0.12 * TAXA), 0.03))
    salvar(pasta, "ollie", somar(escalar(estalo, 1.2), madeira))

    # Manobra: sopro (whoosh) + giro da prancha.
    n = int(0.42 * TAXA)
    sopro = passa_faixa(ruido(0.42, rng), 900.0, 0.7)
    env = array("f", (math.sin(math.pi * i / n) ** 2 for i in range(n)))
    giro = aplicar(seno(300.0, 0.42, 700.0), envelope_exp(n, 0.2))
    salvar(pasta, "manobra", somar(aplicar(sopro, env), escalar(giro, 0.15)), 0.75)

    # Aterrissagem: baque grave + estalo dos trucks.
    baque = aplicar(seno(90.0, 0.3, 45.0), envelope_exp(int(0.3 * TAXA), 0.07))
    trucks = aplicar(passa_faixa(ruido(0.15, rng), 3500.0, 0.6), envelope_exp(int(0.15 * TAXA), 0.02))
    salvar(pasta, "aterrissagem", somar(escalar(distorcer(baque, 2.0), 1.0), escalar(trucks, 0.7)))

    # Grind: metal raspando com ressonâncias (loop).
    raspa = ruido(2.0, rng)
    metal = somar(passa_faixa(raspa, 1800.0, 0.9), passa_faixa(raspa, 2900.0, 0.9), passa_faixa(raspa, 4300.0, 0.85))
    zumbido = escalar(serra(110.0, 2.0), 0.05)
    salvar(pasta, "grind_loop", loop_suave(somar(metal, zumbido), 0.3), 0.7)

    # Queda: corpo no chão + skate raspando para longe.
    corpo = aplicar(passa_baixa(ruido(0.5, rng), 300.0), envelope_exp(int(0.5 * TAXA), 0.12))
    raspao = aplicar(passa_faixa(ruido(0.9, rng), 2200.0, 0.5), envelope_exp(int(0.9 * TAXA), 0.35))
    queda = buffer(1.0)
    misturar(queda, escalar(distorcer(corpo, 3.0), 1.2), 0.0)
    misturar(queda, escalar(raspao, 0.4), 0.08)
    salvar(pasta, "queda", queda)

    # Impactos da onda de manobra.
    soco = aplicar(seno(160.0, 0.35, 50.0), envelope_exp(int(0.35 * TAXA), 0.08))
    estouro = aplicar(passa_baixa(ruido(0.35, rng), 1800.0), envelope_exp(int(0.35 * TAXA), 0.05))
    salvar(pasta, "impacto", distorcer(somar(soco, escalar(estouro, 0.8)), 2.5))
    soco = aplicar(seno(120.0, 0.8, 30.0), envelope_exp(int(0.8 * TAXA), 0.22))
    estouro = aplicar(passa_baixa(ruido(0.8, rng), 1200.0, 0.3), envelope_exp(int(0.8 * TAXA), 0.18))
    salvar(pasta, "impacto_forte", distorcer(somar(soco, escalar(estouro, 0.9)), 3.5))

    # Crítico: "ting" metálico + estalo.
    ting = somar(aplicar(seno(1760.0, 0.5), envelope_exp(int(0.5 * TAXA), 0.15)),
                 escalar(aplicar(seno(2637.0, 0.5), envelope_exp(int(0.5 * TAXA), 0.1)), 0.5))
    salvar(pasta, "critico", somar(escalar(ting, 0.6), aplicar(passa_alta(ruido(0.1, rng), 3000.0), envelope_exp(int(0.1 * TAXA), 0.015))))

    # Vozes de zumbi: serra grave com formantes e tremolo irregular.
    def voz_zumbi(duracao, f0, f1, formante, semente, aspereza=0.6):
        r = random.Random(semente)
        n = int(duracao * TAXA)
        sinal = array("f", bytes(4 * n))
        fase = 0.0
        for i in range(n):
            t = i / n
            f = f0 + (f1 - f0) * t + r.uniform(-6, 6)
            fase = (fase + f / TAXA) % 1.0
            sinal[i] = (2.0 * fase - 1.0) + r.uniform(-aspereza, aspereza)
        voz = somar(passa_faixa(sinal, formante, 0.85), escalar(passa_faixa(sinal, formante * 2.3, 0.8), 0.5))
        env = array("f", (math.sin(math.pi * min(1.0, i / n)) ** 0.7 * (0.75 + 0.25 * math.sin(i / TAXA * DOIS_PI * 11)) for i in range(n)))
        return distorcer(aplicar(voz, env), 2.0)

    salvar(pasta, "zumbi_gemido", voz_zumbi(1.4, 95.0, 70.0, 520.0, 1), 0.7)
    salvar(pasta, "zumbi_ataque", voz_zumbi(0.45, 150.0, 210.0, 700.0, 2, 0.9), 0.8)
    morte = voz_zumbi(0.8, 130.0, 55.0, 450.0, 3)
    respingo = aplicar(passa_baixa(ruido(0.3, rng), 1500.0, 0.6), envelope_exp(int(0.3 * TAXA), 0.06))
    salvar(pasta, "zumbi_morte", somar(morte, escalar(respingo, 0.7)), 0.8)

    # Explosão: estrondo grave longo + estilhaços.
    grave = aplicar(passa_baixa(ruido(1.6, rng), 260.0, 0.3), envelope_exp(int(1.6 * TAXA), 0.45))
    choque = aplicar(seno(70.0, 0.6, 28.0), envelope_exp(int(0.6 * TAXA), 0.2))
    estilhacos = aplicar(passa_alta(ruido(0.8, rng), 2500.0), envelope_exp(int(0.8 * TAXA), 0.12))
    salvar(pasta, "explosao", distorcer(somar(escalar(grave, 2.5), choque, escalar(estilhacos, 0.4)), 2.2))

    # Cusparada ácida: borbulho molhado.
    n = int(0.5 * TAXA)
    bolhas = array("f", bytes(4 * n))
    for i in range(n):
        bolhas[i] = math.sin(DOIS_PI * (300 + 200 * math.sin(i / TAXA * DOIS_PI * 23)) * i / TAXA)
    molhado = aplicar(passa_faixa(ruido(0.5, rng), 1400.0, 0.7), envelope_exp(n, 0.12))
    salvar(pasta, "cuspe", somar(aplicar(bolhas, envelope_exp(n, 0.1)), escalar(molhado, 1.4)), 0.75)

    # Jogador ferido: pancada abafada + gemido curto.
    pancada = aplicar(passa_baixa(ruido(0.2, rng), 600.0), envelope_exp(int(0.2 * TAXA), 0.04))
    gemido = aplicar(passa_faixa(serra(190.0, 0.25, 0.0), 800.0, 0.8), envelope_exp(int(0.25 * TAXA), 0.08))
    salvar(pasta, "jogador_ferido", somar(escalar(distorcer(pancada, 3.0), 1.0), escalar(gemido, 0.8)))

    # Combo: duas notas subindo (quinta) — e o especial com acorde distorcido.
    plim = buffer(0.5)
    misturar(plim, aplicar(seno(880.0, 0.25), envelope_exp(int(0.25 * TAXA), 0.08)), 0.0)
    misturar(plim, aplicar(seno(1318.5, 0.3), envelope_exp(int(0.3 * TAXA), 0.1)), 0.08)
    salvar(pasta, "combo", plim, 0.6)
    especial = buffer(1.4)
    misturar(especial, power_chord(0, 1.2, False), 0.0, 0.8)
    misturar(especial, power_chord(7, 1.0, False), 0.12, 0.6)
    misturar(especial, aplicar(seno(400.0, 1.2, 1600.0), envelope_exp(int(1.2 * TAXA), 0.5)), 0.0, 0.25)
    salvar(pasta, "combo_especial", especial)

    # Chefes.
    rugido = somar(voz_zumbi(2.0, 70.0, 45.0, 380.0, 9, 1.0), escalar(voz_zumbi(2.0, 52.0, 38.0, 260.0, 10, 1.0), 0.8))
    salvar(pasta, "chefe_rugido", distorcer(rugido, 1.5), 0.85)
    golpe = aplicar(seno(80.0, 1.0, 25.0), envelope_exp(int(1.0 * TAXA), 0.3))
    terra = aplicar(passa_baixa(ruido(1.0, rng), 500.0, 0.2), envelope_exp(int(1.0 * TAXA), 0.25))
    salvar(pasta, "chefe_pancada", distorcer(somar(escalar(golpe, 1.5), escalar(terra, 1.2)), 3.0))

    # Raio/trovão: estalo seco + ribombo.
    estalo = aplicar(passa_alta(ruido(0.15, rng), 1500.0), envelope_exp(int(0.15 * TAXA), 0.03))
    ribombo = aplicar(passa_baixa(ruido(2.5, rng), 180.0, 0.3), envelope_exp(int(2.5 * TAXA), 0.9))
    trovao = buffer(2.6)
    misturar(trovao, escalar(estalo, 1.3), 0.0)
    misturar(trovao, escalar(ribombo, 3.0), 0.05)
    salvar(pasta, "raio", distorcer(trovao, 1.6))

    # Fogo: crepitar (loop).
    fogo = escalar(passa_baixa(ruido(2.0, rng), 500.0), 0.5)
    for _ in range(70):
        t = rng.uniform(0.0, 1.95)
        misturar(fogo, aplicar(passa_alta(ruido(0.02, rng), 2000.0), envelope_exp(int(0.02 * TAXA), 0.004)), t, rng.uniform(0.3, 1.0))
    salvar(pasta, "fogo_loop", loop_suave(fogo, 0.2), 0.6)

    # Sirene da viatura: dois tons alternados (onda quadrada filtrada), 2,8 s.
    sirene = buffer(2.8)
    passo = 0.35
    for k in range(8):
        freq = 640.0 if k % 2 == 0 else 880.0
        tom = passa_baixa(quadrada(freq, passo, 0.4), 2400.0)
        misturar(sirene, aplicar(tom, envelope_exp(int(passo * TAXA), 1.5, 0.01)), k * passo, 0.55)
    salvar(pasta, "sirene", fade(sirene, 0.02, 0.15), 0.7)

    # Batida da viatura: pancada grave, lataria amassando e vidro estilhaçando.
    pancada = aplicar(seno(70.0, 0.6, 30.0), envelope_exp(int(0.6 * TAXA), 0.15))
    lataria = aplicar(passa_faixa(ruido(0.5, rng), 700.0, 0.6), envelope_exp(int(0.5 * TAXA), 0.12))
    vidro = buffer(0.7)
    for _ in range(24):
        caco = aplicar(passa_alta(ruido(0.04, rng), 4000.0), envelope_exp(int(0.04 * TAXA), 0.008))
        misturar(vidro, caco, rng.uniform(0.03, 0.6), rng.uniform(0.2, 0.7))
    batida = buffer(0.8)
    misturar(batida, distorcer(escalar(pancada, 1.6), 3.0), 0.0)
    misturar(batida, escalar(lataria, 1.2), 0.0)
    misturar(batida, vidro, 0.02)
    salvar(pasta, "batida_viatura", batida, 0.9)


def interface():
    rng = random.Random(13)
    pasta = "interface"
    clique = aplicar(quadrada(1200.0, 0.05, 0.3), envelope_exp(int(0.05 * TAXA), 0.01))
    salvar(pasta, "clique", passa_baixa(clique, 4000.0), 0.5)
    selecionar = aplicar(seno(660.0, 0.08), envelope_exp(int(0.08 * TAXA), 0.025))
    salvar(pasta, "selecionar", selecionar, 0.4)
    subida = buffer(0.9)
    for i, s in enumerate((0, 4, 7, 12)):
        misturar(subida, aplicar(quadrada(nota(s, 523.25), 0.3, 0.25), envelope_exp(int(0.3 * TAXA), 0.12)), i * 0.09, 0.4)
    misturar(subida, power_chord(12, 0.5, False, base=82.40689), 0.36, 0.5)
    salvar(pasta, "nivel_acima", passa_baixa(subida, 5000.0), 0.75)
    salvar(pasta, "coleta_xp", aplicar(seno(1046.5, 0.09, 1568.0), envelope_exp(int(0.09 * TAXA), 0.03)), 0.35)
    moeda = buffer(0.25)
    misturar(moeda, aplicar(quadrada(988.0, 0.08, 0.5), envelope_exp(int(0.08 * TAXA), 0.03)), 0.0, 0.4)
    misturar(moeda, aplicar(quadrada(1318.5, 0.15, 0.5), envelope_exp(int(0.15 * TAXA), 0.06)), 0.06, 0.4)
    salvar(pasta, "coleta_moeda", passa_baixa(moeda, 5000.0), 0.4)
    compra = buffer(0.5)
    for i, s in enumerate((0, 7, 12)):
        misturar(compra, aplicar(seno(nota(s, 659.25), 0.25), envelope_exp(int(0.25 * TAXA), 0.1)), i * 0.06, 0.5)
    misturar(compra, aplicar(passa_alta(ruido(0.1, rng), 4000.0), envelope_exp(int(0.1 * TAXA), 0.02)), 0.0, 0.3)
    salvar(pasta, "compra", compra, 0.6)
    erro = buffer(0.35)
    misturar(erro, aplicar(quadrada(155.0, 0.15, 0.5), envelope_exp(int(0.15 * TAXA), 0.08)), 0.0, 0.5)
    misturar(erro, aplicar(quadrada(130.0, 0.2, 0.5), envelope_exp(int(0.2 * TAXA), 0.1)), 0.13, 0.5)
    salvar(pasta, "erro", passa_baixa(erro, 2000.0), 0.55)
    estrela = buffer(1.0)
    misturar(estrela, aplicar(seno(1567.98, 0.8), envelope_exp(int(0.8 * TAXA), 0.3)), 0.0, 0.5)
    misturar(estrela, aplicar(seno(2093.0, 0.7), envelope_exp(int(0.7 * TAXA), 0.25)), 0.05, 0.4)
    misturar(estrela, aplicar(passa_alta(ruido(0.4, rng), 6000.0), envelope_exp(int(0.4 * TAXA), 0.1)), 0.0, 0.25)
    salvar(pasta, "estrela", estrela, 0.65)


def ambiente():
    rng = random.Random(29)
    pasta = "ambiente"
    # Vento: ruído filtrado com corte variando lentamente.
    duracao = 8.0
    n = int(duracao * TAXA)
    fonte = ruido(duracao, rng)
    vento = array("f", bytes(4 * n))
    baixo_v = banda = 0.0
    for i, x in enumerate(fonte):
        corte = max(90.0, 330.0 + 200.0 * math.sin(DOIS_PI * i / n * 2) + 90.0 * math.sin(DOIS_PI * i / n * 5))
        f = 2.0 * math.sin(math.pi * corte / TAXA)
        baixo_v += f * banda
        alto = x - baixo_v - 0.4 * banda
        banda += f * alto
        vento[i] = banda * (0.7 + 0.3 * math.sin(DOIS_PI * i / n * 3))
    salvar(pasta, "vento", loop_suave(passa_alta(vento, 60.0), 0.8), 0.6)
    # Chuva: ruído claro + gotas.
    chuva = escalar(passa_alta(passa_baixa(ruido(6.0, rng), 6000.0), 600.0), 0.6)
    for _ in range(500):
        t = rng.uniform(0.0, 5.95)
        gota = aplicar(passa_faixa(ruido(0.02, rng), rng.uniform(2000, 5000), 0.7), envelope_exp(int(0.02 * TAXA), 0.004))
        misturar(chuva, gota, t, rng.uniform(0.2, 0.7))
    salvar(pasta, "chuva", loop_suave(chuva, 0.5), 0.55)
    # Ambiente de horror (túneis): drones graves desafinados + batidas metálicas distantes.
    drone = pad([0, 1, 7], 12.0, base=41.2034, corte=300.0)
    for t in (1.5, 5.2, 9.1):
        batida = aplicar(somar(passa_faixa(ruido(1.2, rng), 700.0, 0.92), passa_faixa(ruido(1.2, rng), 1150.0, 0.9)),
                         envelope_exp(int(1.2 * TAXA), 0.4))
        misturar(drone, escalar(batida, 0.6), t)
    salvar(pasta, "ambiente_horror", loop_suave(drone, 1.0), 0.6)


def efeitos_v4():
    """Sons novos da v4 (mapa-múndi e telas de zine)."""
    rng = random.Random(44)
    # Spray: chacoalhada da bolinha na lata + chiado do jato.
    total = buffer(1.0)
    for i, t in enumerate((0.0, 0.09, 0.18)):
        bolinha = aplicar(passa_faixa(ruido(0.05, rng), 3200.0 + 300.0 * i, 0.7), envelope_exp(int(0.05 * TAXA), 0.008))
        misturar(total, bolinha, t, 0.9)
    jato = passa_alta(ruido(0.62, rng), 2600.0)
    jato = somar(escalar(jato, 0.8), escalar(passa_faixa(ruido(0.62, rng), 5200.0, 0.3), 0.5))
    misturar(total, fade(jato, 0.03, 0.18), 0.32, 0.7)
    salvar("efeitos_sonoros", "spray", total, 0.75)
    # Folha de papel virando (pausa em zine): ruído médio com envelope duplo.
    folha = passa_faixa(ruido(0.32, rng), 1500.0, 0.25)
    env = array("f", (math.sin(math.pi * min(i / (0.32 * TAXA), 1.0)) ** 1.5 * (0.6 + 0.4 * math.sin(i / TAXA * 38.0)) for i in range(len(folha))))
    salvar("interface", "folha", aplicar(folha, env), 0.6)


def efeitos_v5():
    """Sons novos da v5: berro do bode (abertura), lata abrindo, trem do metrô e o ambiente de
    cada lugar novo (pizzaria, metrô, usina, cidade destruída)."""
    rng = random.Random(55)
    # Berro: dente de serra com vibrato rápido (o "méééé"), passando por dois formantes.
    dur = 1.1
    n = int(dur * TAXA)
    voz = array("f", bytes(4 * n))
    fase = 0.0
    for i in range(n):
        t = i / TAXA
        f0 = 360.0 * (1.0 + 0.07 * math.sin(DOIS_PI * 9.5 * t)) * (1.0 - 0.12 * t)
        fase += f0 / TAXA
        voz[i] = 2.0 * (fase % 1.0) - 1.0
    voz = somar(escalar(passa_faixa(voz, 850.0, 0.85), 1.0), escalar(passa_faixa(voz, 1650.0, 0.8), 0.6),
                escalar(passa_faixa(voz, 2900.0, 0.7), 0.25))
    env = array("f", (min(1.0, i / (0.06 * TAXA)) * (1.0 if i < 0.7 * TAXA else max(0.0, 1.0 - (i - 0.7 * TAXA) / (0.4 * TAXA)))
                      * (0.75 + 0.25 * math.sin(DOIS_PI * 9.5 * i / TAXA)) for i in range(n)))
    salvar("efeitos_sonoros", "berro", distorcer(aplicar(voz, env), 1.8), 0.8)
    # Lata abrindo: estalo do anel + chiado do gás.
    lata = buffer(0.7)
    estalo = aplicar(passa_faixa(ruido(0.03, rng), 3800.0, 0.8), envelope_exp(int(0.03 * TAXA), 0.006))
    misturar(lata, estalo, 0.0, 1.0)
    chiado = fade(passa_alta(ruido(0.55, rng), 3000.0), 0.01, 0.35)
    misturar(lata, escalar(chiado, 0.7), 0.02)
    salvar("efeitos_sonoros", "lata_abrindo", lata, 0.7)
    # Trem passando: ronco grave que cresce e some + batidas das rodas nos trilhos.
    dur = 4.0
    n = int(dur * TAXA)
    ronco = passa_baixa(ruido(dur, rng), 260.0, 0.3)
    env = array("f", (math.sin(math.pi * i / n) ** 2 for i in range(n)))
    trem = aplicar(somar(escalar(ronco, 2.2), escalar(passa_faixa(ruido(dur, rng), 1800.0, 0.6), 0.25)), env)
    batida = 0.4
    while batida < dur - 0.3:
        for desloc in (0.0, 0.11):
            clique = aplicar(passa_faixa(ruido(0.06, rng), 900.0, 0.85), envelope_exp(int(0.06 * TAXA), 0.012))
            misturar(trem, clique, batida + desloc, 0.8 * math.sin(math.pi * batida / dur) ** 2)
        batida += 0.42
    salvar("efeitos_sonoros", "trem", trem, 0.85)
    # Ambiente da pizzaria: zumbido do forno, exaustor girando e chiado de fritura.
    dur = 8.0
    n = int(dur * TAXA)
    zumbido = pad([0, 12], dur, base=55.0, corte=220.0)
    exaustor = array("f", (x * (0.55 + 0.45 * math.sin(DOIS_PI * 7.0 * i / TAXA)) for i, x in enumerate(passa_faixa(ruido(dur, rng), 420.0, 0.5))))
    fritura = passa_alta(ruido(dur, rng), 4200.0)
    for _ in range(260):
        t = rng.uniform(0.0, dur - 0.05)
        estalo = aplicar(passa_faixa(ruido(0.03, rng), rng.uniform(2500, 6000), 0.6), envelope_exp(int(0.03 * TAXA), 0.006))
        misturar(fritura, estalo, t, rng.uniform(0.3, 0.9))
    pizzaria = somar(escalar(zumbido, 0.5), escalar(exaustor, 0.5), escalar(fritura, 0.22))
    salvar("ambiente", "ambiente_pizzaria", loop_suave(pizzaria, 1.0), 0.5)
    # Ambiente do metrô: ronco do túnel, eco de gotas e um anúncio distorcido (tons).
    dur = 10.0
    tunel = passa_baixa(ruido(dur, rng), 140.0, 0.4)
    metro = escalar(tunel, 2.4)
    for t in (2.0, 6.5, 8.8):
        gota = aplicar(passa_faixa(ruido(0.05, rng), 2400.0, 0.9), envelope_exp(int(0.05 * TAXA), 0.03))
        misturar(metro, gota, t, 0.5)
    for k, (t, st) in enumerate(((4.0, 7), (4.35, 4), (4.7, 0))):
        tom = aplicar(quadrada(nota(st, 392.0), 0.3), envelope_exp(int(0.3 * TAXA), 0.12))
        misturar(metro, escalar(passa_faixa(tom, 1100.0, 0.5), 0.35), t)
    salvar("ambiente", "ambiente_metro", loop_suave(metro, 1.0), 0.55)
    # Ambiente da usina: máquinas em 60 Hz, vapor chiando e um contador Geiger.
    dur = 8.0
    n = int(dur * TAXA)
    maquina = somar(escalar(seno(60.0, dur), 0.5), escalar(seno(120.0, dur), 0.3), escalar(seno(180.0, dur), 0.12))
    maquina = array("f", (x * (0.8 + 0.2 * math.sin(DOIS_PI * 0.5 * i / TAXA)) for i, x in enumerate(maquina)))
    vapor = array("f", bytes(4 * n))
    for t in (1.2, 5.0):
        jato = fade(passa_alta(ruido(1.4, rng), 2200.0), 0.1, 0.6)
        misturar(vapor, jato, t, 0.5)
    geiger = array("f", bytes(4 * n))
    for _ in range(140):
        t = rng.uniform(0.0, dur - 0.01)
        clique = aplicar(ruido(0.004, rng), envelope_exp(int(0.004 * TAXA), 0.001))
        misturar(geiger, clique, t, rng.uniform(0.4, 1.0))
    usina = somar(escalar(maquina, 0.55), escalar(vapor, 0.4), escalar(geiger, 0.35))
    salvar("ambiente", "ambiente_usina", loop_suave(usina, 1.0), 0.5)
    # Ambiente da cidade destruída: fogo estalando, vento grave e destroços caindo longe.
    dur = 10.0
    n = int(dur * TAXA)
    fogo = escalar(passa_baixa(ruido(dur, rng), 900.0), 0.5)
    for _ in range(420):
        t = rng.uniform(0.0, dur - 0.02)
        estalo = aplicar(passa_faixa(ruido(0.02, rng), rng.uniform(1200, 3500), 0.6), envelope_exp(int(0.02 * TAXA), 0.004))
        misturar(fogo, estalo, t, rng.uniform(0.2, 0.8))
    vento = escalar(passa_faixa(ruido(dur, rng), 260.0, 0.6), 0.9)
    for t in (3.0, 7.4):
        queda = aplicar(passa_baixa(ruido(1.0, rng), 300.0, 0.3), envelope_exp(int(1.0 * TAXA), 0.35))
        misturar(fogo, escalar(queda, 1.6), t)
    salvar("ambiente", "ambiente_destrocos", loop_suave(somar(fogo, vento), 1.0), 0.55)


def efeitos_v6():
    """Interface de sucata: madeira, placa de rua e teclado velho (curtos e secos)."""
    rng = random.Random(606)
    # Tábua que se mexe no prego: toque oco curto.
    toque = aplicar(somar(escalar(seno(310.0, 0.07, 240.0), 0.8), escalar(passa_faixa(ruido(0.07, rng), 900.0, 0.5), 0.9)),
                    envelope_exp(int(0.07 * TAXA), 0.012))
    salvar("interface", "madeira_foco", toque, 0.5)
    # Tábua apertada: batida mais grave e um rangido mínimo.
    batida = aplicar(somar(escalar(seno(190.0, 0.13, 120.0), 1.2), escalar(passa_faixa(ruido(0.13, rng), 600.0, 0.5), 0.8)),
                     envelope_exp(int(0.13 * TAXA), 0.022))
    salvar("interface", "madeira_aperta", distorcer(batida, 1.4), 0.65)
    # Placa de lata balançando: parciais metálicos desafinados que somem depressa.
    placa = somar(*[aplicar(seno(f, 0.28), envelope_exp(int(0.28 * TAXA), d)) for f, d in ((523.0, 0.05), (811.0, 0.04), (1340.0, 0.03), (2210.0, 0.018))],
                  aplicar(passa_alta(ruido(0.28, rng), 2500.0), envelope_exp(int(0.28 * TAXA), 0.008)))
    salvar("interface", "placa_balanca", passa_baixa(placa, 4200.0), 0.5)
    # Tecla de teclado velho: clique da mola e batida do fundo.
    tecla = array("f", bytes(4 * int(0.09 * TAXA)))
    misturar(tecla, aplicar(passa_faixa(ruido(0.02, rng), 3200.0, 0.5), envelope_exp(int(0.02 * TAXA), 0.003)), 0.0, 0.7)
    misturar(tecla, aplicar(somar(escalar(seno(420.0, 0.05, 260.0), 0.6), passa_faixa(ruido(0.05, rng), 1500.0, 0.4)), envelope_exp(int(0.05 * TAXA), 0.007)), 0.018, 1.0)
    salvar("interface", "tecla_velha", tecla, 0.5)
    # Combo perdido: um estalo seco e os cacos caindo.
    cacos = array("f", bytes(4 * int(0.55 * TAXA)))
    misturar(cacos, aplicar(passa_alta(ruido(0.09, rng), 900.0), envelope_exp(int(0.09 * TAXA), 0.014)), 0.0, 1.0)
    for i in range(7):
        d = 0.05
        toque = aplicar(somar(seno(rng.uniform(900.0, 2400.0), d), escalar(ruido(d, rng), 0.4)), envelope_exp(int(d * TAXA), 0.009))
        misturar(cacos, toque, 0.16 + i * 0.045 + rng.uniform(0.0, 0.02), 0.5 - i * 0.05)
    salvar("interface", "combo_quebra", cacos, 0.55)
    # Derrapada: roda de uretano cantando no asfalto (chiado rouco que desce) e o tranco da saída.
    d = 0.42
    canto = somar(escalar(seno(1180.0, d, 760.0), 0.35), escalar(seno(1530.0, d, 980.0), 0.22),
                  escalar(passa_faixa(ruido(d, rng), 1700.0, 0.35), 1.4), escalar(passa_faixa(ruido(d, rng), 500.0, 0.5), 0.6))
    derrapada = distorcer(aplicar(canto, envelope_exp(int(d * TAXA), 0.13)), 1.8)
    salvar("efeitos_sonoros", "derrapada", passa_baixa(derrapada, 5200.0), 0.7)
    # Sem carga: o pé bate no chão e nada acontece.
    seco = aplicar(somar(seno(120.0, 0.09, 80.0), escalar(passa_faixa(ruido(0.09, rng), 380.0, 0.5), 1.1)), envelope_exp(int(0.09 * TAXA), 0.014))
    salvar("efeitos_sonoros", "derrapada_vazia", seco, 0.55)
    efeitos_malditos(rng)


def sons_das_cartas():
    """Cartas de melhoria (papelão, chapa, bueiro e fusão) e a mochila."""
    rng = random.Random(909)

    def batida(freq, d, brilho, corpo, metal=()):
        n = int(d * TAXA)
        fontes = [aplicar(seno(freq, d, freq * 0.6), envelope_exp(n, corpo)),
                  escalar(aplicar(passa_faixa(ruido(d, rng), brilho, 0.5), envelope_exp(n, corpo * 0.6)), 1.2)]
        for f, cai, g in metal:
            fontes.append(escalar(aplicar(seno(f, d), envelope_exp(n, cai)), g))
        return somar(*fontes)

    salvar("interface", "carta_papelao", batida(150.0, 0.2, 700.0, 0.03), 0.6)
    salvar("interface", "carta_metal", distorcer(batida(240.0, 0.5, 2600.0, 0.03, (
        (613.0, 0.12, 0.5), (1187.0, 0.09, 0.4), (1931.0, 0.06, 0.3), (3170.0, 0.03, 0.25))), 1.3), 0.6)
    # Tampa de bueiro: ferro pesado, sino grave desafinado e a gosma chapinhando depois.
    d = 0.95
    tampa = array("f", bytes(4 * int(d * TAXA)))
    misturar(tampa, batida(74.0, d, 420.0, 0.09, ((211.0, 0.3, 0.5), (347.0, 0.24, 0.35), (559.0, 0.16, 0.25), (1022.0, 0.07, 0.2))), 0.0, 1.0)
    for i in range(6):
        g = 0.09
        f = rng.uniform(260.0, 620.0)
        misturar(tampa, aplicar(seno(f, g, f * 2.1), envelope_exp(int(g * TAXA), 0.02)), 0.16 + i * 0.09 + rng.uniform(0.0, 0.04), 0.4)
    salvar("interface", "carta_bueiro", distorcer(tampa, 1.7), 0.8)
    # Fusão: arco de solda, a pancada das duas peças e a brasa chiando.
    d = 1.15
    n = int(d * TAXA)
    fusao = array("f", bytes(4 * n))
    arco = passa_alta(distorcer(somar(escalar(serra(118.0, 0.34), 0.7), escalar(ruido(0.34, rng), 0.7)), 3.0), 700.0)
    misturar(fusao, fade(arco, 0.02, 0.1), 0.0, 0.4)
    misturar(fusao, batida(58.0, 0.8, 900.0, 0.13, ((174.0, 0.3, 0.6), (261.0, 0.26, 0.5), (392.0, 0.2, 0.4), (1480.0, 0.05, 0.3))), 0.02, 1.3)
    misturar(fusao, aplicar(passa_faixa(ruido(1.0, rng), 2400.0, 0.4), envelope_exp(int(1.0 * TAXA), 0.3)), 0.1, 0.35)
    salvar("interface", "carta_fusao", distorcer(fusao, 2.0), 0.9)
    # Cartas quebrando: papelão rasgado e lata no chão.
    d = 0.5
    quebra = array("f", bytes(4 * int(d * TAXA)))
    misturar(quebra, aplicar(passa_faixa(ruido(0.2, rng), 1900.0, 0.4), envelope_exp(int(0.2 * TAXA), 0.05)), 0.0, 1.0)
    misturar(quebra, batida(90.0, 0.25, 500.0, 0.05), 0.0, 0.9)
    for i in range(6):
        g = 0.07
        misturar(quebra, aplicar(somar(seno(rng.uniform(700.0, 1900.0), g), escalar(ruido(g, rng), 0.5)), envelope_exp(int(g * TAXA), 0.012)), 0.1 + i * 0.05, 0.4)
    salvar("interface", "carta_quebra", quebra, 0.6)
    # Zíper da mochila: dentes passando cada vez mais depressa (e o contrário para fechar).
    for nome, sobe in (("mochila_abre", True), ("mochila_fecha", False)):
        d = 0.42
        ziper = array("f", bytes(4 * int(d * TAXA)))
        t = 0.0
        while t < d - 0.03:
            k = t / d if sobe else 1.0 - t / d
            g = 0.012
            misturar(ziper, aplicar(passa_faixa(ruido(g, rng), 1300.0 + 2600.0 * k, 0.5), envelope_exp(int(g * TAXA), 0.003)), t, 0.8)
            t += 0.017 - 0.009 * k
        misturar(ziper, batida(130.0, 0.1, 500.0, 0.02), d - 0.1, 0.7)
        salvar("interface", nome, ziper, 0.5)


def ambiente_parque():
    """Glub Park: a bomba velha engasgando, goteiras nas piscinas e a festa abafada ao longe."""
    rng = random.Random(707)
    dur = 12.0
    n = int(dur * TAXA)
    motor = somar(escalar(seno(48.0, dur), 0.6), escalar(seno(96.0, dur), 0.25), escalar(passa_baixa(ruido(dur, rng), 260.0, 0.3), 0.8))
    motor = array("f", (x * (0.55 + 0.45 * max(0.0, math.sin(DOIS_PI * 1.5 * i / TAXA)) ** 2) for i, x in enumerate(motor)))
    parque = escalar(motor, 0.55)
    for _ in range(16):
        t = rng.uniform(0.0, dur - 0.3)
        freq = rng.uniform(900.0, 1700.0)
        gota = aplicar(seno(freq, 0.12, freq * 1.6), envelope_exp(int(0.12 * TAXA), 0.03))
        for eco in range(3):
            misturar(parque, gota, t + eco * 0.09, 0.3 * 0.45 ** eco)
    # A festa: bumbo e um baixo de três notas atrás de muita parede (120 bpm, 6 compassos exatos).
    festa = array("f", bytes(4 * n))
    for b in range(24):
        misturar(festa, aplicar(seno(70.0, 0.22, 42.0), envelope_exp(int(0.22 * TAXA), 0.08)), b * 0.5, 0.9)
        grave = aplicar(quadrada(nota([0, 0, 3, 5][(b // 4) % 4], 82.4), 0.2), envelope_exp(int(0.2 * TAXA), 0.12))
        misturar(festa, grave, b * 0.5 + 0.25, 0.4)
    parque = somar(parque, escalar(passa_baixa(festa, 230.0, 0.2), 0.7))
    salvar("ambiente", "ambiente_parque", loop_suave(parque, 1.0), 0.5)


def efeitos_malditos(rng):
    """Manobras: impacto grave (classes 4 e 5) e os sons da classe Maldita."""
    d = 0.7
    grave = somar(aplicar(seno(74.0, d, 34.0), envelope_exp(int(d * TAXA), 0.2)),
                  escalar(aplicar(passa_baixa(ruido(d, rng), 420.0), envelope_exp(int(d * TAXA), 0.07)), 0.8))
    salvar("efeitos_sonoros", "impacto_grave", distorcer(grave, 1.9), 0.9)
    # Transformar em Maldita: acorde torto subindo, com sopro.
    d = 0.6
    acorde = somar(escalar(seno(98.0, d, 147.0), 0.6), escalar(serra(104.0, d), 0.25), escalar(seno(139.0, d, 233.0), 0.45),
                   escalar(passa_faixa(ruido(d, rng), 900.0, 0.4), 0.7))
    salvar("efeitos_sonoros", "maldita", fade(passa_baixa(distorcer(acorde, 2.4), 2600.0), 0.05, 0.25), 0.75)
    # H sem combo: tecla abafada, como soco em travesseiro.
    abafado = aplicar(somar(seno(92.0, 0.16, 58.0), escalar(passa_baixa(ruido(0.16, rng), 260.0), 0.8)), envelope_exp(int(0.16 * TAXA), 0.035))
    salvar("efeitos_sonoros", "maldita_vazia", passa_baixa(abafado, 420.0), 0.6)
    # Impacto da Maldita: pancada, sino rachado e cauda.
    d = 1.3
    n = int(d * TAXA)
    sino = somar(*[aplicar(seno(f, d), envelope_exp(n, t)) for f, t in ((116.5, 0.6), (174.0, 0.4), (247.0, 0.28), (331.0, 0.2))])
    pancada = somar(aplicar(seno(62.0, d, 27.0), envelope_exp(n, 0.32)), escalar(sino, 0.28),
                    escalar(aplicar(passa_baixa(ruido(d, rng), 1500.0), envelope_exp(n, 0.13)), 0.9))
    salvar("efeitos_sonoros", "maldita_impacto", distorcer(pancada, 2.2), 0.95)


def sons_dos_skatistas():
    """Seleção na calçada: bufada, estalo de dedos, toque de celular e acorde de guitarra."""
    rng = random.Random(1010)
    n = lambda d: int(d * TAXA)
    ar = aplicar(passa_faixa(ruido(0.3, rng), 900.0, 0.6), envelope_exp(n(0.3), 0.09))
    salvar("efeitos_sonoros", "bufada", somar(ar, escalar(aplicar(serra(92.0, 0.3), envelope_exp(n(0.3), 0.05)), 0.4)), 0.6)
    estalos = array("f", bytes(4 * n(0.22)))
    for i, quando in enumerate((0.0, 0.05, 0.085, 0.13)):
        g = 0.03
        misturar(estalos, aplicar(somar(passa_faixa(ruido(g, rng), 2300.0 + 300 * i, 0.4), escalar(seno(1150.0 + 170 * i, g), 0.5)), envelope_exp(n(g), 0.005)), quando, 1.0)
    salvar("efeitos_sonoros", "estalo_dedos", estalos, 0.6)
    toque = array("f", bytes(4 * n(0.34)))
    for quando, f in ((0.0, 1318.5), (0.09, 1760.0), (0.18, 1568.0)):
        misturar(toque, aplicar(seno(f, 0.1), envelope_exp(n(0.1), 0.035)), quando, 0.7)
    salvar("efeitos_sonoros", "toque_celular", toque, 0.4)
    d = 0.7
    acorde = somar(*[aplicar(serra(f, d), envelope_exp(n(d), 0.22)) for f in (82.4, 123.5, 164.8, 165.9)])
    salvar("efeitos_sonoros", "acorde", fade(distorcer(acorde, 4.0), 0.004, 0.15), 0.55)


def sons_dos_shapes():
    """Shapes malditos e épicos: rugido, badalada de relógio velho, mordida e chiado de TV."""
    rng = random.Random(610)
    n = lambda d: int(d * TAXA)
    d = 0.95
    garganta = somar(escalar(serra(58.0, d), 0.7), escalar(serra(61.5, d), 0.6), escalar(passa_faixa(ruido(d, rng), 520.0, 0.5), 1.1))
    salvar("efeitos_sonoros", "rugido_do_shape", fade(passa_baixa(distorcer(garganta, 3.4), 1500.0), 0.08, 0.5), 0.85)
    d = 1.6
    sino = somar(*[escalar(aplicar(seno(f, d), envelope_exp(n(d), t)), g) for f, t, g in
                   ((220.0, 0.7, 1.0), (222.4, 0.7, 0.6), (439.0, 0.42, 0.5), (663.0, 0.26, 0.4), (1187.0, 0.1, 0.3))])
    batida = aplicar(passa_baixa(ruido(d, rng), 1900.0), envelope_exp(n(d), 0.02))
    salvar("efeitos_sonoros", "badalada_do_shape", fade(distorcer(somar(sino, batida), 1.4), 0.002, 0.3), 0.8)
    mordida = array("f", bytes(4 * n(0.26)))
    for quando, tom in ((0.0, 210.0), (0.09, 150.0)):
        dente = somar(aplicar(seno(tom, 0.12, tom * 0.5), envelope_exp(n(0.12), 0.03)), aplicar(passa_faixa(ruido(0.12, rng), 2600.0, 0.5), envelope_exp(n(0.12), 0.012)))
        misturar(mordida, dente, quando, 1.0)
    salvar("efeitos_sonoros", "mordida_do_shape", mordida, 0.7)
    chiado = somar(passa_faixa(ruido(0.5, rng), 4200.0, 0.3), escalar(seno(110.0, 0.5), 0.15))
    salvar("efeitos_sonoros", "chiado_da_tv", fade(chiado, 0.01, 0.3), 0.5)


def efeitos_v62():
    """Muro de taguear (6.2): a bolinha chacoalhando na lata e o chiado do jato, com as paradas da mão."""
    rng = random.Random(62)
    lata = buffer(0.5)
    for i, t in enumerate((0.0, 0.07, 0.13, 0.2, 0.26, 0.33, 0.39)):
        bolinha = aplicar(passa_faixa(ruido(0.05, rng), 2700.0 + 420.0 * (i % 3), 0.75), envelope_exp(int(0.05 * TAXA), 0.007))
        misturar(lata, bolinha, t + rng.uniform(0, 0.012), 0.75 + 0.25 * (i % 2))
        oco = aplicar(seno(620.0 + 60.0 * (i % 2), 0.04), envelope_exp(int(0.04 * TAXA), 0.01))
        misturar(lata, oco, t, 0.25)
    salvar("efeitos_sonoros", "lata_chacoalha", lata, 0.7)
    total = buffer(1.4)
    t = 0.0
    while t < 1.22:
        dura = min(rng.uniform(0.12, 0.26), 1.32 - t)
        chiado = somar(escalar(passa_alta(ruido(dura, rng), 3000.0), 0.7), escalar(passa_faixa(ruido(dura, rng), rng.uniform(4600.0, 6200.0), 0.35), 0.6))
        misturar(total, fade(chiado, 0.012, 0.03), t, rng.uniform(0.75, 1.0))
        t += dura + rng.uniform(0.01, 0.035)
    salvar("efeitos_sonoros", "spray_chiado", total, 0.6)


def main():
    alvo = sys.argv[1] if len(sys.argv) > 1 else "tudo"
    if alvo in ("tudo", "efeitos", "v6"):
        print("Sons da v6:")
        efeitos_v6()
    if alvo in ("tudo", "efeitos", "v62"):
        print("Sons da v6.2:")
        efeitos_v62()
    if alvo in ("tudo", "efeitos", "cartas"):
        print("Cartas e mochila:")
        sons_das_cartas()
    if alvo in ("tudo", "efeitos", "shapes"):
        print("Sons dos shapes:")
        sons_dos_shapes()
    if alvo in ("tudo", "efeitos", "skatistas"):
        print("Sons dos skatistas:")
        sons_dos_skatistas()
    if alvo in ("tudo", "efeitos", "v5"):
        print("Sons da v5:")
        efeitos_v5()
    if alvo in ("tudo", "efeitos", "parque"):
        print("Ambiente do Glub Park:")
        ambiente_parque()
    if alvo in ("tudo", "efeitos", "v4"):
        print("Sons da v4:")
        efeitos_v4()
    if alvo in ("tudo", "efeitos"):
        print("Efeitos sonoros:")
        efeitos()
        print("Interface:")
        interface()
        print("Ambiente:")
        ambiente()
    if alvo in ("tudo", "musicas"):
        print("Músicas:")
        musica_menu()
        musica_exploracao()
        musica_tensao()
        musica_horda()
        musica_chefe()
        jingle_vitoria()
        jingle_derrota()
    if alvo in ("tudo", "musicas", "historia"):
        print("Músicas da história:")
        musica_perseguicao()
        musica_show_da_marrom()
        musica_amanhecer()


if __name__ == "__main__":
    main()
