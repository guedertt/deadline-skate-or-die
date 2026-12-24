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
    python ferramentas/gerar_audio.py trilha     (a trilha da v6.3: etapas das fases, chefes, minichefe e Sufoco;
                                                  "trilha zelador" refaz só o que tem esse nome)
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


# ---------------------------------------------------------------------------------------------
# v6.3: a trilha que acelera com o relógio da fase
# ---------------------------------------------------------------------------------------------
# Cada fase tem quatro etapas, cada uma gerada no andamento dela. Uma etapa é um punhado de camadas do mesmo
# tamanho, que o jogo toca juntas: base (baixo e chimbal, o que fica no respiro), riff (da fase), bateria e horda
# (iguais para as fases da mesma família). Em exploração e tensão, os andamentos vêm do pedido do dono.
ANDAMENTOS = {"exploracao": (144, 152, 162, 174), "tensao": (100, 110, 122, 136)}
FAMILIA = {"pista_velha": "exploracao", "pizzaria": "exploracao", "metro": "tensao", "glub_park": "exploracao",
           "usina": "tensao", "marco_zero": "exploracao"}
# Força de cada camada (raiz da média dos quadrados, com os graves descontados). A soma dá sempre o mesmo volume.
VOLUME_DA_TRILHA = 0.27
FATIA = {"base": 0.35, "bateria": 0.51, "riff": 0.55, "horda": 0.6}


class FaixaExata(Faixa):
    """A batida é um número inteiro de amostras: as camadas fecham o loop juntas e o relógio do jogo não escorrega."""

    def __init__(self, bpm, compassos, semente):
        super().__init__(bpm, 1, semente)
        self.passo = int(round(TAXA * 60.0 / bpm))
        self.batida = self.passo / TAXA
        self.saida = array("f", bytes(4 * compassos * 4 * self.passo))
        self.compassos = compassos

    def por(self, som, compasso, tempo, ganho=1.0):
        n = len(self.saida)
        j = int(round((compasso * 4 + tempo) * self.passo)) % n
        saida = self.saida
        for v in som:
            saida[j] += v * ganho
            j += 1
            if j == n:
                j = 0


def vozes_dos_zumbis():
    """Uma voz por tipo (6.3): duas falas e um aviso de golpe cada. Tudo entra devagar: bizarro, sem grito de susto."""
    def garganta(duracao, f0, f1, formantes, semente, sopro=0.4, tremor=9.0, molhado=0.0):
        """Voz de papelão: serra grave por três formantes que andam, com sopro e bolhas."""
        r = random.Random(semente)
        n = int(duracao * TAXA)
        fonte = array("f", bytes(4 * n))
        fase = 0.0
        for i in range(n):
            t = i / n
            f = (f0 + (f1 - f0) * t) * (1.0 + 0.05 * math.sin(i / TAXA * tremor * DOIS_PI))
            fase = (fase + f / TAXA) % 1.0
            fonte[i] = (2.0 * fase - 1.0) * (1.0 - sopro) + r.uniform(-1, 1) * sopro
        voz = somar(*[escalar(passa_faixa(fonte, formante, 0.88), 1.0 / (k + 1)) for k, formante in enumerate(formantes)])
        if molhado:
            bolhas = buffer(duracao)
            t = 0.03
            while t < duracao - 0.12:
                f = r.uniform(240, 620)
                misturar(bolhas, aplicar(seno(f, 0.05, f * 1.9), envelope_exp(int(0.05 * TAXA), 0.014)), t, r.uniform(0.3, 0.9))
                t += r.uniform(0.03, 0.11)
            voz = somar(voz, escalar(bolhas, molhado))
        return voz

    def contorno(amostras, entrada, saida):
        return fade(amostras, entrada, saida)

    def silabas(semente, quantas, f0, passo, formantes, sopro=0.3):
        r = random.Random(semente)
        fala = buffer(quantas * passo + 0.3)
        for i in range(quantas):
            d = passo * r.uniform(0.7, 1.15)
            f = f0 * r.uniform(0.85, 1.25)
            s = garganta(d, f, f * r.uniform(0.75, 1.0), [x * r.uniform(0.7, 1.4) for x in formantes], semente * 31 + i, sopro)
            misturar(fala, aplicar(s, envelope_exp(len(s), d * 0.45, 0.02)), i * passo, 0.9)
        return fala

    def ao_contrario(amostras):
        return array("f", reversed(amostras))

    def rangido(duracao, f0, f1, semente, corpo=900.0):
        """Madeira ou lata sob esforço: estalos que se juntam até virar nota."""
        r = random.Random(semente)
        saida = buffer(duracao)
        t = 0.0
        while t < duracao - 0.05:
            a = t / duracao
            misturar(saida, aplicar(passa_faixa(ruido(0.03, r), corpo * r.uniform(0.9, 1.15), 0.9), envelope_exp(int(0.03 * TAXA), 0.006)), t, 0.5 + 0.5 * math.sin(a * math.pi))
            t += 1.0 / (f0 + (f1 - f0) * math.sin(a * math.pi)) * r.uniform(0.85, 1.2)
        return saida

    def respiracao(duracao, semente, centro):
        r = random.Random(semente)
        ar = passa_faixa(ruido(duracao, r), centro, 0.75)
        n = len(ar)
        return aplicar(ar, array("f", (math.sin(math.pi * i / n) ** 1.6 for i in range(n))))

    p = "efeitos_sonoros"
    # Comum: respiração molhada, com a boca que não fecha.
    salvar(p, "voz_comum_1", contorno(somar(escalar(respiracao(1.5, 1, 900.0), 1.4), escalar(garganta(1.5, 78, 62, (380, 820, 2100), 2, 0.55, 6.0, 0.35), 0.8)), 0.12, 0.35), 0.55)
    salvar(p, "voz_comum_2", contorno(somar(escalar(respiracao(1.3, 3, 640.0), 1.2), escalar(garganta(1.3, 92, 70, (520, 1040, 2300), 4, 0.5, 8.0, 0.5), 0.7)), 0.15, 0.3), 0.55)
    salvar(p, "voz_comum_golpe", contorno(garganta(0.5, 105, 150, (600, 1150, 2400), 5, 0.45, 13.0, 0.25), 0.045, 0.12), 0.62)
    # Corredor: juntas rangendo e sopro curto, no passo da corrida.
    salvar(p, "voz_corredor_1", contorno(somar(rangido(0.9, 28, 85, 6, 1500.0), escalar(respiracao(0.9, 7, 1700.0), 0.7)), 0.04, 0.2), 0.5)
    salvar(p, "voz_corredor_2", contorno(somar(rangido(0.7, 60, 22, 8, 1900.0), escalar(respiracao(0.35, 9, 2100.0), 0.9)), 0.04, 0.2), 0.5)
    salvar(p, "voz_corredor_golpe", contorno(somar(rangido(0.35, 40, 160, 10, 1700.0), escalar(garganta(0.35, 190, 260, (900, 1700, 2900), 11, 0.5, 20.0), 0.5)), 0.03, 0.08), 0.62)
    # Cuspidor: gargarejo no pescoço comprido.
    salvar(p, "voz_cuspidor_1", contorno(garganta(1.4, 118, 84, (300, 700, 1500), 12, 0.35, 15.0, 1.3), 0.1, 0.3), 0.55)
    salvar(p, "voz_cuspidor_2", contorno(garganta(1.1, 84, 132, (340, 620, 1700), 13, 0.3, 17.0, 1.5), 0.1, 0.3), 0.55)
    salvar(p, "voz_cuspidor_golpe", contorno(garganta(0.7, 90, 220, (320, 900, 1900), 14, 0.4, 22.0, 1.6), 0.06, 0.08), 0.62)
    # Bombado: risada abafada dentro de um balão, e a borracha rangendo.
    def risada(semente, quantas, f0):
        r = random.Random(semente)
        ri = buffer(quantas * 0.17 + 0.3)
        for i in range(quantas):
            f = f0 * (1.0 - 0.04 * i)
            h = garganta(0.13, f, f * 0.82, (420, 760, 1200), semente * 7 + i, 0.4)
            misturar(ri, aplicar(h, envelope_exp(len(h), 0.06, 0.015)), i * 0.17 + r.uniform(0, 0.02), 1.0 - 0.09 * i)
        return passa_baixa(ri, 900.0, 0.2)
    salvar(p, "voz_explosivo_1", contorno(risada(15, 6, 150.0), 0.03, 0.2), 0.55)
    salvar(p, "voz_explosivo_2", contorno(somar(risada(16, 4, 128.0), escalar(rangido(0.9, 90, 240, 17, 700.0), 0.5)), 0.05, 0.2), 0.55)
    salvar(p, "voz_explosivo_golpe", contorno(somar(rangido(0.8, 70, 420, 18, 820.0), escalar(aplicar(seno(210.0, 0.8, 560.0), array("f", (0.35 * i / (0.8 * TAXA) for i in range(int(0.8 * TAXA))))), 0.6)), 0.05, 0.06), 0.6)
    # Mutante: duas pessoas falando ao contrário, uma por cima da outra.
    salvar(p, "voz_mutante_1", contorno(ao_contrario(somar(silabas(19, 6, 112.0, 0.21, (560, 1180, 2500)), escalar(silabas(20, 5, 168.0, 0.25, (720, 1500, 2700)), 0.6))), 0.06, 0.15), 0.55)
    salvar(p, "voz_mutante_2", contorno(ao_contrario(somar(silabas(21, 5, 96.0, 0.24, (480, 980, 2300)), escalar(silabas(22, 6, 182.0, 0.18, (820, 1350, 2800)), 0.55))), 0.06, 0.15), 0.55)
    salvar(p, "voz_mutante_golpe", contorno(ao_contrario(somar(silabas(23, 2, 150.0, 0.2, (640, 1300, 2600)), escalar(silabas(24, 2, 205.0, 0.19, (800, 1600, 2900)), 0.7))), 0.05, 0.08), 0.62)
    # Tanque: lataria rangendo e um sopro no buraco do rosto.
    salvar(p, "voz_tanque_1", contorno(somar(rangido(1.6, 12, 38, 25, 420.0), escalar(garganta(1.6, 46, 38, (210, 460, 900), 26, 0.45, 4.0), 0.7)), 0.1, 0.4), 0.6)
    salvar(p, "voz_tanque_2", contorno(somar(rangido(1.3, 34, 14, 27, 520.0), escalar(respiracao(1.3, 28, 300.0), 1.2)), 0.1, 0.4), 0.6)
    salvar(p, "voz_tanque_golpe", contorno(somar(rangido(0.8, 16, 70, 29, 380.0), escalar(garganta(0.8, 50, 78, (260, 560, 1000), 30, 0.4, 9.0), 0.9)), 0.06, 0.1), 0.65)


def forca_ouvida(amostras):
    """Volume como o ouvido sente: sem os graves, que enchem o medidor e quase não soam."""
    limpo = passa_alta(amostras, 160.0)
    return math.sqrt(sum(a * a for a in limpo) / len(limpo))


def gravar_no_volume(f, nome, alvo):
    """Grava no volume pedido, amaciando só os picos que passariam do teto."""
    ganho = alvo / max(1e-6, forca_ouvida(f.saida))
    for _ in range(4):
        pronta = array("f", (math.tanh(a * ganho * 0.8) / 0.8 if abs(a * ganho) > 0.5 else a * ganho for a in f.saida))
        ganho *= alvo / max(1e-6, forca_ouvida(pronta))
    pico = max(abs(min(pronta)), abs(max(pronta)))
    salvar("musicas", nome, pronta, min(0.98, pico))


# --- Timbres da trilha -----------------------------------------------------------------------
_cache_timbres = {}


def guardado(funcao):
    def dentro(*args):
        chave = (funcao.__name__,) + args
        if chave not in _cache_timbres:
            _cache_timbres[chave] = funcao(*args)
        return _cache_timbres[chave]
    return dentro


@guardado
def orgao(semitom, duracao, base=164.8138):
    """Órgão de parque: canos quadrados que balançam."""
    f0 = nota(semitom, base)
    som = somar(escalar(quadrada(f0, duracao, 0.5), 0.5), escalar(seno(f0 * 2.0, duracao), 0.6), escalar(seno(f0 * 3.0, duracao), 0.3), escalar(quadrada(f0 * 1.006, duracao, 0.35), 0.3))
    som = array("f", (a * (0.8 + 0.2 * math.sin(DOIS_PI * 6.5 * i / TAXA)) for i, a in enumerate(som)))
    return fade(passa_baixa(som, 2600.0, 0.1), 0.006, min(0.05, duracao * 0.3))


@guardado
def acordeao(semitom, duracao, base=164.8138):
    """Sanfona de cantina: três palhetas levemente desafinadas."""
    f0 = nota(semitom, base)
    som = somar(serra(f0, duracao, -0.006), serra(f0, duracao, 0.007, 0.4), escalar(quadrada(f0 * 2.0, duracao, 0.3), 0.4))
    return fade(aplicar(passa_baixa(escalar(som, 0.4), 3000.0, 0.2), envelope_exp(len(som), max(0.2, duracao * 1.5), 0.015)), 0.01, 0.03)


@guardado
def ferro(semitom, duracao, base=329.6276):
    """Ferro batido: parciais que não combinam entre si."""
    f0 = nota(semitom, base)
    n = int(duracao * TAXA)
    som = array("f", bytes(4 * n))
    for razao, forca, queda in ((1.0, 0.6, 0.5), (2.76, 0.45, 0.3), (5.4, 0.3, 0.16), (8.93, 0.18, 0.08)):
        if f0 * razao < TAXA * 0.45:
            for i, v in enumerate(aplicar(seno(f0 * razao, duracao), envelope_exp(n, duracao * queda, 0.001))):
                som[i] += v * forca
    return fade(som, 0.001, 0.02)


@guardado
def surfe(semitom, duracao, base=164.8138):
    """Guitarra de surfe: limpa, palhetada em tremolo e com mola."""
    f0 = nota(semitom, base)
    som = distorcer(escalar(somar(serra(f0, duracao, 0.002), escalar(quadrada(f0, duracao, 0.2), 0.6)), 0.5), 1.8)
    som = array("f", (a * (0.45 + 0.55 * abs(math.cos(math.pi * 11.0 * i / TAXA))) for i, a in enumerate(som)))
    som = passa_alta(passa_baixa(som, 3200.0, 0.4), 260.0)
    return fade(aplicar(som, envelope_exp(len(som), duracao * 0.9, 0.003)), 0.002, 0.03)


@guardado
def sirene(semitom, duracao, base=329.6276):
    """Sirene longe: sobe e cai devagar."""
    n = int(duracao * TAXA)
    f0 = nota(semitom, base)
    som = array("f", bytes(4 * n))
    fase = 0.0
    for i in range(n):
        fase = (fase + f0 * (1.0 + 0.22 * math.sin(math.pi * i / n)) / TAXA) % 1.0
        som[i] = (1.0 if fase < 0.4 else -1.0) * math.sin(math.pi * i / n)
    return passa_baixa(som, 1500.0, 0.3)


@guardado
def pancada(freq, duracao, brilho):
    """Pancada de metal com chiado: serve de caixa na usina e de trilho no metrô."""
    rng = random.Random(int(freq * 7 + brilho))
    corpo = aplicar(seno(freq, duracao, freq * 0.8), envelope_exp(int(duracao * TAXA), duracao * 0.2))
    chiado = aplicar(passa_faixa(ruido(duracao, rng), brilho, 0.7), envelope_exp(int(duracao * TAXA), duracao * 0.18))
    toque = aplicar(seno(freq * 5.4, duracao), envelope_exp(int(duracao * TAXA), duracao * 0.3))
    return distorcer(somar(corpo, escalar(chiado, 1.2), escalar(toque, 0.35)), 1.6)


@guardado
def motor(freq, duracao):
    """Motor de moto engasgado, no lugar do baixo."""
    som = serra(freq, duracao)
    som = array("f", (a * (0.55 + 0.45 * math.sin(DOIS_PI * freq * 0.25 * i / TAXA)) for i, a in enumerate(som)))
    return fade(passa_baixa(distorcer(som, 3.0), 620.0, 0.5), 0.004, 0.02)


@guardado
def buzina(semitom, duracao):
    f0 = nota(semitom, 329.6276)
    return fade(passa_baixa(distorcer(escalar(somar(quadrada(f0, duracao), quadrada(f0 * 1.26, duracao)), 0.5), 2.0), 2500.0, 0.3), 0.008, 0.03)


@guardado
def vassoura(duracao):
    """Vassoura no chão: o chiado abre e fecha."""
    chiado = passa_faixa(ruido(duracao, random.Random(5)), 2600.0, 0.4)
    n = len(chiado)
    return array("f", (a * math.sin(math.pi * i / n) ** 2 for i, a in enumerate(chiado)))


@guardado
def chaveiro(duracao):
    rng = random.Random(9)
    som = buffer(duracao)
    for _ in range(9):
        misturar(som, ferro(rng.choice((19, 22, 26, 29)), 0.12), rng.uniform(0, duracao - 0.13), rng.uniform(0.2, 0.5))
    return som


@guardado
def voz_longe(semitom, duracao, abre):
    """Voz distante: uma vogal presa no túnel, com eco."""
    f0 = nota(semitom, 164.8138)
    fonte = somar(serra(f0, duracao, -0.004), serra(f0, duracao, 0.005, 0.5))
    vogal = somar(passa_faixa(fonte, 640.0 if abre else 340.0, 0.85), escalar(passa_faixa(fonte, 1120.0 if abre else 860.0, 0.88), 0.6))
    n = len(vogal)
    vogal = array("f", (a * math.sin(math.pi * i / n) for i, a in enumerate(vogal)))
    som = buffer(duracao + 0.7)
    for eco, forca in ((0.0, 0.5), (0.19, 0.3), (0.38, 0.18), (0.6, 0.1)):
        misturar(som, vogal, eco, forca)
    return som


# --- Bateria e horda (divididas pelas fases da mesma família) ----------------------------------
def bateria_da_etapa(f, etapa, tensa):
    k, s, s2 = bumbo(f.rng, 1.0), caixa(f.rng, 1.0), caixa(f.rng, 0.55)
    aberto, pr, tom = chimbal(f.rng, True, 0.8), prato(f.rng), tom_grave(f.rng, 75.0)
    bumbos = {False: [(0, 2), (0, 1.5, 2.5), (0, 0.75, 1.5, 2, 2.75), (0, 0.5, 1.5, 2, 2.5, 3.5)],
              True: [(0,), (0, 2.5), (0, 1.5, 2.5), (0, 0.75, 1.5, 2.5, 3.25)]}[tensa][etapa]
    for c in range(f.compassos):
        for tempo in bumbos:
            f.por(k, c, tempo, 1.0)
        for tempo in ((3,) if tensa and etapa == 0 else (1, 3)):
            f.por(s, c, tempo, 0.9)
        if tensa:
            f.por(tom, c, 2.5 if c % 2 == 0 else 3.5, 0.6)
        if etapa >= 1 and c % 2 == 1:
            f.por(s2, c, 3.5, 0.8)
        if etapa >= 2:  # bateria dobrada
            for i in range(4):
                f.por(s2, c, i + 0.75 if i % 2 else i + 0.25, 0.4)
        if etapa == 3:
            for i in range(4):
                f.por(aberto, c, i + 0.5, 0.75)
                f.por(pr, c, i, 0.22)
        if c == 0 and etapa >= 1:
            f.por(pr, c, 0, 0.6)


def horda_da_etapa(f, tensa):
    """D-beat com guitarra abafada só na tônica: cabe em cima do acorde de qualquer fase."""
    k, s, aberto, pr = bumbo(f.rng, 1.0), caixa(f.rng, 1.0), chimbal(f.rng, True, 0.8), prato(f.rng)
    for c in range(f.compassos):
        for tempo in (0, 0.5, 1.5, 2, 2.5, 3.5):
            f.por(k, c, tempo, 0.95)
        for tempo in (1, 3):
            f.por(s, c, tempo, 1.0)
        for i in range(8):
            f.por(aberto, c, i * 0.5, 0.45)
            f.por(power_chord(0, 0.25 * f.batida, True), c, i * 0.5, 0.2)
            f.por(power_chord(0, 0.25 * f.batida, True), c, i * 0.5 + 0.25, 0.14)
        if c % 2 == 0:
            f.por(pr, c, 0, 0.6)
        else:
            for i in range(4):
                f.por(s, c, 3 + i * 0.25, 0.5 + 0.12 * i)
        if tensa:
            f.por(ferro(0, 0.5), c, 3.5, 0.4)


def virada(f, tensa):
    """Dois tempos de virada no andamento que sai, e o prato que cai no primeiro tempo da etapa nova."""
    s, tom, tom2, pr = caixa(f.rng, 1.0), tom_grave(f.rng, 120.0), tom_grave(f.rng, 80.0), prato(f.rng)
    for i in range(8):
        f.por((s, s, tom, tom, s, tom, tom2, tom2)[i], 0, i * 0.25, 0.55 + 0.06 * i)
    f.por(pr, 0, 2.0, 0.9)
    if tensa:
        f.por(ferro(-5, 1.0), 0, 2.0, 0.6)


# --- O que é de cada fase ----------------------------------------------------------------------
PROGRESSAO = {"pista_velha": (0, 8, 3, 10), "pizzaria": (0, 5, 7, 0), "metro": (0, 0, 1, 0), "glub_park": (0, 3, 5, 7), "usina": (0, 0, 6, 5), "marco_zero": (0, 1, 3, 1)}


def base_da_fase(f, fase, etapa):
    """Baixo e chimbal: a única camada que fica no respiro, então já traz o jeito da fase."""
    fechado = [chimbal(f.rng, False, 1.0), chimbal(f.rng, False, 0.6)]
    b = f.batida
    for c in range(f.compassos):
        s = PROGRESSAO[fase][c % 4]
        if fase == "pista_velha":  # colcheias de punk
            linha = [(i * 0.5, s, 0.5) for i in range(8)]
        elif fase == "pizzaria":  # tarantela: tônica e quinta pulando
            linha = [(0, s, 0.7), (0.75, s + 7, 0.25), (1, s + 12, 0.5), (1.5, s + 7, 0.5), (2, s, 0.7), (2.75, s + 7, 0.25), (3, s + 12, 0.5), (3.5, s + 11 if c % 4 == 2 else s + 7, 0.5)]
        elif fase == "metro":  # rodas na emenda do trilho
            linha = [(0, s, 0.5), (0.5, s, 0.5), (2, s, 0.5), (2.5, s, 0.5), (3.5, s + 6, 0.5)]
        elif fase == "glub_park":  # baixo andando, de surfe
            linha = [(i, s + (0, 4 if s else 3, 7, 9)[i], 0.9) for i in range(4)] + [(3.5, s + 7, 0.4)]
        elif fase == "usina":  # correia: semicolcheias iguais
            linha = [(i * 0.25, s, 0.25) for i in range(16) if i % 8 != 7]
        else:  # marco_zero: arrastado, com o meio-tom que incomoda
            linha = [(0, s, 1.4), (1.5, s, 0.5), (2, s + 1, 0.9), (3, s, 0.5), (3.5, s - 2, 0.5)]
        for tempo, semitom, dur in linha:
            f.por(baixo(semitom, dur * b), c, tempo, 0.6)
        if fase == "metro":
            for tempo in (0, 0.25, 2, 2.25):
                f.por(pancada(210.0, 0.14, 2900.0), c, tempo, 0.22)
        for i in range(8 if etapa < 2 else 16):
            passo = 0.5 if etapa < 2 else 0.25
            f.por(fechado[i % 2], c, i * passo, 0.5)


def riff_da_fase(f, fase, etapa):
    """Etapa 1 guitarra; 2 a segunda guitarra; 3 o solo, tudo aberto."""
    b = f.batida
    for c in range(f.compassos):
        s = PROGRESSAO[fase][c % 4]
        # Guitarra de base.
        acentos = {"pista_velha": (0, 4), "pizzaria": (0, 3, 6), "metro": (0, 7), "glub_park": (1, 3, 5, 7), "usina": (0, 1, 4, 5), "marco_zero": (0, 3)}[fase]
        for i in range(8):
            aberta = i in acentos
            if fase in ("metro", "glub_park", "marco_zero") and not aberta and etapa < 3:
                continue
            dur = {"marco_zero": 1.4, "metro": 0.9}.get(fase, 0.5) if aberta else 0.5
            f.por(power_chord(s, dur * b, not aberta and etapa < 3), c, i * 0.5, 0.36 if aberta else 0.26)
        # O timbre do lugar.
        if fase == "pista_velha":
            if etapa >= 2:
                for i in range(8):
                    f.por(power_chord(s + 12 + (0, 7, 3, 7)[i % 4], 0.5 * b, True), c, i * 0.5, 0.16)
        elif fase == "pizzaria":
            melodia = ((0, 12, 0.5), (0.5, 15, 0.25), (0.75, 12, 0.25), (1, 11, 0.5), (1.5, 12, 0.5), (2, 14, 0.5), (2.5, 15, 0.25), (2.75, 14, 0.25), (3, 12, 1.0))
            for tempo, n, d in melodia:
                f.por(acordeao(s + n if c % 2 == 0 else s + n - 5, d * b), c, tempo, 0.34)
                if etapa >= 2:
                    f.por(acordeao((s + n if c % 2 == 0 else s + n - 5) + 12, d * b), c, tempo, 0.14)
        elif fase == "metro":
            for tempo, n in ((1, 12), (2.75, 13), (3, 18)) if c % 2 else ((1, 12),):
                f.por(ferro(n - 12, 1.2 * b), c, tempo, 0.4)
            if etapa >= 2:
                f.por(voz_longe(7 if c % 2 else 6, 2.5 * b, c % 2 == 0), c, 0.5, 0.6)
        elif fase == "glub_park":
            for tempo, n, d in ((0, 12, 0.75), (0.75, 10, 0.25), (1, 12, 0.5), (1.5, 15, 1.0), (2.5, 14, 0.5), (3, 12, 1.0)):
                f.por(surfe(s + n, d * b), c, tempo, 0.4)
            if etapa >= 2:
                for i in range(6):  # carrossel em três por quatro escondido no compasso
                    f.por(orgao(s + (12, 19, 24)[i % 3], 0.5 * b), c, i * 2.0 / 3.0, 0.12)
        elif fase == "usina":
            for tempo in (0.5, 1.75, 2.5, 3.75):
                f.por(pancada(320.0, 0.2, 2400.0), c, tempo, 0.3)
            f.por(ferro(s, 1.5 * b), c, 3 if c % 2 else 1, 0.3)
            if etapa >= 2:
                for i in range(16):
                    f.por(solo(s + (0, 0, 12, 0, 6, 0, 12, 1)[i % 8] - 12, 0.22 * b), c, i * 0.25, 0.1)
        else:
            f.por(sirene(12 + (c % 2), 3.6 * b), c, 0, 0.13)
            if etapa >= 2:
                for i in range(8):
                    f.por(power_chord(s + 12 + (0, 1, 0, 6)[i // 2], 0.5 * b, False), c, i * 0.5, 0.13)
        if etapa == 3:
            linha = {"pista_velha": (12, 15, 17, 19, 22, 19, 17, 15), "pizzaria": (24, 23, 24, 26, 27, 26, 24, 19), "metro": (12, 13, 12, 18, 19, 18, 13, 12),
                     "glub_park": (24, 22, 19, 17, 15, 17, 19, 22), "usina": (12, 12, 18, 18, 13, 13, 24, 23), "marco_zero": (12, 13, 15, 13, 18, 15, 13, 11)}[fase]
            for i in range(8):
                f.por(solo(linha[(i + c * 3) % 8] + (0 if fase in ("metro", "usina") else s % 5), 0.48 * b, 164.8138, 6.5), c, i * 0.5, 0.2)


# --- Chefes ------------------------------------------------------------------------------------
CHEFES = {"zelador": 126, "rei_do_transito": 156, "mae_do_metro": 132, "glubao": 160, "a_prensa": 138, "pro_morto": 152}


def ritmo_de_chefe(f, forma, meio_tempo=False, metal=False):
    k, s, h, pr = bumbo(f.rng, 1.0), caixa(f.rng, 1.0), chimbal(f.rng, True, 0.8), prato(f.rng)
    bumbos = [(0, 0.75, 2.5), (0, 0.5, 1.5, 2.25, 2.5), (0, 0.25, 0.5, 1.5, 1.75, 2, 2.25, 2.5, 3.5, 3.75)][forma - 1]
    caixas = (2,) if meio_tempo and forma == 1 else (1, 3)
    for c in range(f.compassos):
        for tempo in bumbos:
            f.por(k, c, tempo, 0.95)
        for tempo in caixas:
            f.por(s, c, tempo, 0.9)
            if metal:
                f.por(pancada(240.0, 0.35, 2700.0), c, tempo, 0.7)
        for i in range(4 if forma == 1 else 8):
            f.por(h, c, i * (1.0 if forma == 1 else 0.5) + (0.5 if forma == 1 else 0.0), 0.4)
        if c % (4 if forma < 3 else 2) == 0:
            f.por(pr, c, 0, 0.8)
        if c % 4 == 3:
            for i in range(4):
                f.por(s, c, 3 + i * 0.25, 0.4 + 0.12 * i)


def musica_de_chefe(nome, forma):
    f = FaixaExata(CHEFES[nome] * (1.0, 1.08, 1.16)[forma - 1], 8, 300 + forma)
    b = f.batida

    def riff(padrao, ganho=0.4, com_baixo=0.5):
        for c in range(f.compassos):
            for tempo, s, d, abafado in padrao[c % len(padrao)]:
                f.por(power_chord(s, d * b, abafado and forma < 3), c, tempo, ganho)
                if com_baixo:
                    f.por(baixo(s, d * b), c, tempo, com_baixo)

    def lamento(linha, ganho=0.2):
        for c in range(f.compassos):
            for i in range(4 if forma == 2 else 8):
                d = 1.0 if forma == 2 else 0.5
                f.por(solo(linha[(i + c * 3) % len(linha)], d * 0.95 * b, 164.8138, 6.0), c, i * d, ganho)

    if nome == "zelador":  # arrastado: a vassoura marca o compasso, o chaveiro responde
        ritmo_de_chefe(f, forma, meio_tempo=True)
        riff([[(0, -2, 1.4, False), (1.5, -2, 0.5, True), (2, 1, 0.9, False), (3, 0, 0.9, False)], [(0, -2, 1.4, False), (1.5, -2, 0.5, True), (2, 4, 0.9, False), (3, 3, 0.9, False)]])
        for c in range(8):
            for tempo in (0.5, 2.5) if forma < 3 else (0.5, 1.5, 2.5, 3.5):
                f.por(vassoura(0.8 * b), c, tempo, 0.75)
            f.por(chaveiro(0.9 * b), c, 1.0 if c % 2 else 3.0, 0.6)
        if forma >= 2:
            lamento((10, 9, 10, 13, 10, 9, 6, 7))
    elif nome == "rei_do_transito":  # o motor é o baixo; as buzinas discutem
        ritmo_de_chefe(f, forma)
        for c in range(8):
            for i in range(8):
                s = (0, 0, 3, 5)[c % 4]
                f.por(motor(nota(s + (12 if i in (3, 7) and forma > 1 else 0), 41.2034), 0.5 * b), c, i * 0.5, 0.6)
            for tempo, s in ((0, 0), (0.75, 0), (1.5, 1)) if c % 2 == 0 else ((2, 5), (2.5, 5), (3, 6)):
                f.por(buzina(s, 0.4 * b), c, tempo, 0.26)
        riff([[(0, 0, 0.5, False), (1, 0, 0.5, True), (1.5, 3, 0.5, False), (2.5, 0, 0.5, True), (3, 5, 0.9, False)]], 0.36, 0)
        if forma >= 2:
            lamento((12, 15, 12, 17, 18, 17, 15, 10))
    elif nome == "mae_do_metro":  # trilho batendo e a voz no fundo do túnel
        ritmo_de_chefe(f, forma, meio_tempo=True)
        riff([[(0, 0, 0.9, False), (1, 0, 0.5, True), (1.5, 0, 0.5, True), (2.5, 1, 1.4, False)], [(0, 0, 0.9, False), (1, 0, 0.5, True), (1.5, 0, 0.5, True), (2.5, 6, 1.4, False)]])
        for c in range(8):
            for tempo in (0, 0.25, 2, 2.25) if forma == 1 else (0, 0.25, 1, 1.25, 2, 2.25, 3, 3.25):
                f.por(pancada(210.0, 0.16, 2900.0), c, tempo, 0.4)
            f.por(voz_longe((7, 8, 7, 1)[c % 4], 3.0 * b, c % 2 == 0), c, 0.5, 0.9)
            if forma == 3:
                f.por(voz_longe((13, 14, 13, 7)[c % 4], 2.0 * b, True), c, 2.0, 0.7)
        if forma >= 2:
            lamento((12, 13, 12, 6, 7, 6, 1, 0), 0.15)
    elif nome == "glubao":  # a musiquinha do carrossel; a cada forma o hardcore engole mais dela
        if forma == 1:
            k, h, s = bumbo(f.rng, 0.8), chimbal(f.rng, False, 0.9), caixa(f.rng, 0.6)
            for c in range(8):
                for tempo in ((0, 2) if c < 4 else (0, 0.5, 1.5, 2, 2.5, 3.5)):
                    f.por(k, c, tempo, 0.9)
                for tempo in (1, 3):
                    f.por(s, c, tempo, 0.7)
                for i in range(8):
                    f.por(h, c, i * 0.5, 0.5)
        else:
            ritmo_de_chefe(f, forma)
        canto = ((0, 12), (0.5, 16), (1, 19), (1.5, 16), (2, 21), (2.5, 19), (3, 16), (3.5, 14)), ((0, 11), (0.5, 14), (1, 19), (1.5, 14), (2, 17), (2.5, 16), (3, 14), (3.5, 11))
        for c in range(8):
            for tempo, s in canto[c % 2]:
                f.por(orgao(s if forma < 3 else s - (1 if tempo % 1 else 0), 0.45 * b), c, tempo, 0.34 if forma < 3 else 0.26)
            for i in range(4):
                f.por(baixo((0, 7)[i % 2] if c % 2 == 0 else (7, 2)[i % 2], 0.8 * b), c, i, 0.6)
        if forma == 1:
            for c in range(4, 8):
                f.por(power_chord(0 if c % 2 == 0 else 7, 3.8 * b, False), c, 0, 0.26)
        else:
            riff([[(i * 0.5, 0, 0.5, i % 4 != 0) for i in range(8)], [(i * 0.5, 7 if i < 6 else 6, 0.5, i % 4 != 0) for i in range(8)]], 0.36, 0)
    elif nome == "a_prensa":  # máquina: pancada certa, metal na caixa
        ritmo_de_chefe(f, forma, metal=True)
        for c in range(8):
            for i in range(16):
                if i % 4 != 3 or forma > 1:
                    f.por(baixo((0, 0, 0, 1)[c % 4], 0.24 * b), c, i * 0.25, 0.42)
            f.por(ferro((0, 6)[c % 2], 2.0 * b), c, 0, 0.45)
            f.por(pancada(90.0, 0.5, 1500.0), c, 0, 0.8)
            if forma >= 2:
                for i in range(8):
                    f.por(pancada(420.0, 0.1, 3000.0), c, i * 0.5 + 0.25, 0.25)
        riff([[(0, 0, 0.5, False), (0.5, 0, 0.25, True), (1.5, 0, 0.5, True), (2, 0, 0.5, False), (3, 1, 0.9, False)], [(0, 0, 0.5, False), (0.5, 0, 0.25, True), (1.5, 0, 0.5, True), (2, 6, 1.9, False)]], 0.4, 0)
        if forma == 3:
            lamento((0, 0, 6, 0, 1, 0, 12, 11), 0.18)
    else:  # pro_morto: a música da Pista Velha, desafinada e torcida
        ritmo_de_chefe(f, forma)
        torto = (0, 8, 3, 9)
        for c in range(8):
            s = torto[(c // 2 if forma == 1 else c) % 4]
            for i in range(8):
                grave = 82.40689 * (0.985 if i % 4 == 3 else 1.0)
                f.por(power_chord(s, 0.5 * b, i % 4 != 0 and forma < 3, grave, 14.0), c, i * 0.5, 0.38)
                f.por(baixo(s, 0.5 * b), c, i * 0.5, 0.5)
            f.por(power_chord(s + 13, 2.0 * b, False, 82.40689, 14.0), c, 2, 0.12)
            f.por(sirene(6 + c % 2, 3.8 * b), c, 0, 0.12 + 0.03 * forma)
        if forma >= 2:
            lamento((12, 15, 17, 18, 22, 18, 17, 13))
    gravar_no_volume(f, "chefe_%s_%d" % (nome, forma), VOLUME_DA_TRILHA)


def musica_do_minichefe():
    f = FaixaExata(164, 8, 340)
    ritmo_de_chefe(f, 2)
    padrao = [[(0, 0, 0.5, False), (0.5, 0, 0.25, True), (0.75, 0, 0.25, True), (1, 0, 0.5, True), (1.5, 6, 0.5, False), (2, 5, 0.5, False), (2.5, 0, 0.5, True), (3, 3, 0.9, False)],
              [(0, 0, 0.5, False), (0.5, 0, 0.25, True), (0.75, 0, 0.25, True), (1, 0, 0.5, True), (1.5, 8, 0.5, False), (2, 7, 0.5, False), (2.5, 6, 0.5, False), (3, 1, 0.9, False)]]
    for c in range(8):
        for tempo, s, d, abafado in padrao[c % 2]:
            f.por(power_chord(s, d * f.batida, abafado), c, tempo, 0.4)
            f.por(baixo(s, d * f.batida), c, tempo, 0.5)
        if c >= 4:
            for i in range(4):
                f.por(solo((12, 11, 12, 18)[i], 0.9 * f.batida, 164.8138), c, i, 0.18)
    gravar_no_volume(f, "minichefe", VOLUME_DA_TRILHA)


def musica_do_sufoco(minuto):
    """Um andamento por minuto: a corrida até o amanhecer, cada vez mais sem fôlego."""
    f = FaixaExata((180, 192, 204)[minuto - 1], 8, 350)
    b = f.batida
    k, s, h, pr = bumbo(f.rng, 1.0), caixa(f.rng, 1.0), chimbal(f.rng, True, 0.8), prato(f.rng)
    for c in range(8):
        raiz_ = (0, 1, 3, 1, 0, 1, 6, 5)[c]
        for i in range(8):
            f.por(power_chord(raiz_, 0.5 * b, minuto == 1 and i % 4 != 0), c, i * 0.5, 0.36)
            f.por(baixo(raiz_, 0.5 * b), c, i * 0.5, 0.5)
            f.por(k, c, i * 0.5, 0.85 if i in (0, 3, 4, 7) or minuto == 3 else 0.0)
            f.por(h, c, i * 0.5, 0.4)
        for tempo in (1, 3) if minuto < 3 else (0.5, 1.5, 2.5, 3.5):
            f.por(s, c, tempo, 0.95)
        if c % 2 == 0:
            f.por(pr, c, 0, 0.7)
        f.por(sirene((12, 13)[c % 2] + 2 * (minuto - 1), 3.8 * b), c, 0, 0.1 + 0.05 * minuto)
        if minuto >= 2:
            for i in range(8 if minuto == 2 else 16):
                d = 0.5 if minuto == 2 else 0.25
                f.por(solo((12, 13, 15, 13, 18, 15, 13, 12)[(i + c) % 8] + (12 if minuto == 3 and i % 4 == 3 else 0), d * 0.95 * b, 164.8138, 8.0), c, i * d, 0.17)
    gravar_no_volume(f, "sufoco_%d" % minuto, VOLUME_DA_TRILHA)


# --- Linha de montagem -------------------------------------------------------------------------
def pedaco_da_trilha(tarefa):
    tipo = tarefa[0]
    if tipo == "chefe":
        musica_de_chefe(tarefa[1], tarefa[2])
    elif tipo == "minichefe":
        musica_do_minichefe()
    elif tipo == "sufoco":
        musica_do_sufoco(tarefa[1])
    elif tipo == "familia":
        _, familia, etapa = tarefa
        bpm, tensa = ANDAMENTOS[familia][etapa], familia == "tensao"
        f = FaixaExata(bpm, 4, 100 + etapa)
        bateria_da_etapa(f, etapa, tensa)
        # Sem riff na primeira etapa: a bateria e a base sobem para o volume não cair.
        gravar_no_volume(f, "%s_%d_bateria" % (familia, etapa + 1), VOLUME_DA_TRILHA * ({False: 0.71, True: 0.88}[tensa] if etapa == 0 else FATIA["bateria"]))
        f = FaixaExata(bpm, 4, 110 + etapa)
        horda_da_etapa(f, tensa)
        gravar_no_volume(f, "%s_%d_horda" % (familia, etapa + 1), VOLUME_DA_TRILHA * FATIA["horda"])
        if etapa < 3:
            f = FaixaExata(bpm, 2, 120 + etapa)
            virada(f, tensa)
            gravar_no_volume(f, "%s_%d_virada" % (familia, etapa + 1), VOLUME_DA_TRILHA * 0.6)
    else:
        _, fase, etapa = tarefa
        bpm = ANDAMENTOS[FAMILIA[fase]][etapa]
        f = FaixaExata(bpm, 4, 200 + etapa)
        base_da_fase(f, fase, etapa)
        gravar_no_volume(f, "%s_%d_base" % (fase, etapa + 1), VOLUME_DA_TRILHA * (0.42 if etapa == 0 else FATIA["base"]))
        if etapa > 0:
            f = FaixaExata(bpm, 4, 210 + etapa)
            riff_da_fase(f, fase, etapa)
            gravar_no_volume(f, "%s_%d_riff" % (fase, etapa + 1), VOLUME_DA_TRILHA * FATIA["riff"])


def trilha_v63(so=""):
    from multiprocessing import Pool
    tarefas = [("familia", fam, e) for fam in ANDAMENTOS for e in range(4)] + [("fase", fase, e) for fase in FAMILIA for e in range(4)]
    tarefas += [("chefe", nome, forma) for nome in CHEFES for forma in (1, 2, 3)] + [("minichefe",)] + [("sufoco", m) for m in (1, 2, 3)]
    with Pool(max(1, min(4, (os.cpu_count() or 2) // 2))) as grupo:
        grupo.map(pedaco_da_trilha, [t for t in tarefas if so in " ".join(map(str, t))], 1)


def main():
    alvo = sys.argv[1] if len(sys.argv) > 1 else "tudo"
    if alvo in ("tudo", "efeitos", "v6"):
        print("Sons da v6:")
        efeitos_v6()
    if alvo in ("tudo", "efeitos", "v62"):
        print("Sons da v6.2:")
        efeitos_v62()
    if alvo in ("tudo", "efeitos", "vozes"):
        print("Vozes dos zumbis (v6.3):")
        vozes_dos_zumbis()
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
    if alvo in ("tudo", "musicas", "trilha"):
        print("Trilha da v6.3:")
        trilha_v63(sys.argv[2] if len(sys.argv) > 2 else "")


if __name__ == "__main__":
    main()
