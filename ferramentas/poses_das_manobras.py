"""
Animação de cada manobra, por dado (usado por gerar_dados.py e gerar_dados_v4.py).

Eixos: frente do skate = +Z; o peito do skatista aponta para +X e as costas para -X. "f" = pé/braço da
frente, "t" = de trás. O significado de cada chave está em scripts/manobras/dados_da_manobra.gd.
"""


def poses(V3, V2L):
    def q(t, tronco=None, cabeca=None, bt=None, bf=None, at=None, af=None, pe_f=None, pe_t=None, cola=None, cf=None,
          ct=None, agacha=None, pos=None, rot=None, corpo=None, raiz=None):
        """Um quadro-chave. bt/bf = braço de trás/da frente, at/af = antebraços (braço dobrado)."""
        d = {"t": float(t)}
        for chave, valor in (("tronco", tronco), ("cabeca", cabeca), ("braco_e", bt), ("braco_d", bf), ("antebraco_e", at),
                             ("antebraco_d", af), ("pe_f", pe_f), ("pe_t", pe_t), ("shape_pos", pos), ("shape_rot", rot),
                             ("corpo", corpo)):
            if valor is not None:
                d[chave] = V3(valor)
        if cola is not None:
            cf = ct = cola
        for chave, valor in (("cola_f", cf), ("cola_t", ct), ("agacha", agacha), ("raiz", raiz)):
            if valor is not None:
                d[chave] = float(valor)
        return d

    def inicio(**k):
        return q(0.0, **k)

    def fim(**k):
        return q(1.0, agacha=0.6, **k)

    duas = V2L([(0.06, 0.0), (0.42, 0.5), (0.54, 0.5), (0.9, 1.0)])
    tres = V2L([(0.05, 0.0), (0.27, 0.3333), (0.36, 0.3333), (0.56, 0.6667), (0.66, 0.6667), (0.9, 1.0)])

    # Hardflip e Ghetto Bird: o shape fica de pé entre as pernas abertas.
    de_pe = dict(pe_f=(0.02, 0.0, 0.22), pe_t=(0.02, 0.0, -0.2), rot=(-82, 0, 0), agacha=0.8)

    return {
        # --- Classe 1 ---
        "boneless": dict(altura_shape=0.5, quadros=[
            inicio(),
            q(0.25, tronco=(48, -10, 0), cabeca=(-20, -40, 0), bf=(-28, 0, -14), af=(-6, 0, 0), bt=(20, 0, 95), pe_f=(-0.34, -0.42, 0.02), ct=1, agacha=0.72, rot=(-20, 0, 0)),
            q(0.6, tronco=(44, -12, 0), cabeca=(-20, -40, 0), bf=(-26, 0, -12), af=(-6, 0, 0), bt=(10, 0, 130), pe_f=(-0.42, -0.3, 0.12), ct=1, agacha=0.66, rot=(-26, 0, 0)),
            fim()]),
        # Baixinho, corpo em pé e braços soltos: só o shape trabalha.
        "shove_it": dict(altura_shape=0.02, quadros=[
            inicio(agacha=0.8),
            q(0.3, tronco=(4, 0, 0), bt=(0, 0, 26), bf=(0, 0, -26), pe_t=(-0.2, 0.02, 0.06), pe_f=(0.0, 0.03, 0.04), agacha=0.93),
            q(0.65, tronco=(2, 0, 0), bt=(0, 0, 32), bf=(0, 0, -32), pe_t=(-0.06, 0.03, 0), pe_f=(0, 0.03, 0), agacha=0.95),
            q(1.0, agacha=0.8)]),
        # --- Classe 2 ---
        "kickflip": dict(altura_shape=0.36, quadros=[
            inicio(),
            q(0.24, tronco=(16, 20, 0), bt=(-30, 0, 128), bf=(18, 0, -34), pe_f=(-0.36, 0.1, 0.26), agacha=0.66),
            q(0.5, tronco=(20, 10, 0), bt=(-20, 0, 118), bf=(10, 0, -50), pe_f=(-0.22, 0.14, 0.12), agacha=0.56),
            q(0.84, bt=(-10, 0, 80), bf=(-10, 0, -70), cola=1, agacha=0.6), fim()]),
        "heelflip": dict(altura_shape=0.36, quadros=[
            inicio(),
            q(0.24, tronco=(-26, -14, 0), cabeca=(18, -60, 0), bt=(30, 0, 38), bf=(-55, 0, -122), pe_f=(0.42, 0.08, 0.2), agacha=0.7),
            q(0.5, tronco=(-22, -8, 0), cabeca=(18, -60, 0), bt=(24, 0, 50), bf=(-40, 0, -112), pe_f=(0.3, 0.12, 0.1), agacha=0.62),
            q(0.84, tronco=(-4, 0, 0), bt=(-10, 0, 70), bf=(-10, 0, -80), cola=1, agacha=0.6), fim()]),
        # Bem alto, joelhos no peito.
        "pop_shove_it": dict(altura_shape=0.62, quadros=[
            inicio(),
            q(0.28, tronco=(26, 12, 0), bt=(-20, 0, 105), bf=(-20, 0, -105), pe_t=(-0.24, 0.1, 0.02), pe_f=(0, 0.1, 0.03), agacha=0.44),
            q(0.6, tronco=(30, 6, 0), bt=(-30, 0, 118), bf=(-30, 0, -118), pe_t=(-0.06, 0.12, 0), pe_f=(0, 0.12, 0), agacha=0.4),
            fim()]),
        # Peito aberto para a frente, braço de trás jogado para as costas.
        "frontside_shove_it": dict(altura_shape=0.3, quadros=[
            inicio(),
            q(0.28, tronco=(-14, -58, 0), cabeca=(0, -20, 0), bt=(62, 0, 82), bf=(48, 0, -86), pe_t=(0.3, 0.04, 0.02), agacha=0.74),
            q(0.62, tronco=(-16, -62, 0), cabeca=(0, -16, 0), bt=(66, 0, 88), bf=(52, 0, -92), pe_t=(0.12, 0.06, 0), agacha=0.7),
            fim()]),
        "ollie_180": dict(altura_shape=0.4, curva_do_corpo=V2L([(0.1, 0.0), (0.85, 1.0)]), quadros=[
            inicio(cola=1),
            q(0.16, tronco=(16, -42, 0), bt=(-10, 0, 72), bf=(20, 0, -72), cola=1, agacha=0.52),
            q(0.5, tronco=(14, 52, 0), cabeca=(0, 20, 0), bt=(20, 0, 86), bf=(-40, 0, -86), cola=1, agacha=0.6),
            fim(cola=1)]),
        "impossible": dict(altura_shape=0.42, eixo_do_giro=V3((0.0, 0.1, -0.2)), curva_da_prancha=V2L([(0.1, 0.0), (0.9, 1.0)]), quadros=[
            inicio(),
            q(0.22, tronco=(12, 0, 0), bt=(-20, 0, 62), bf=(-60, 0, -92), pe_f=(0.16, 0.42, 0.34), ct=1, agacha=0.9),
            q(0.66, tronco=(6, 0, 0), bt=(-10, 0, 72), bf=(-70, 0, -100), pe_f=(0.2, 0.56, 0.38), ct=1, agacha=0.92),
            fim()]),
        "fifty_fifty": dict(quadros=[q(0, tronco=(10, 0, 0), bt=(0, 0, 80), bf=(0, 0, -80), cola=1, agacha=0.78)]),
        # --- Classe 3 ---
        # Estrela: pés e braços bem abertos esperando a volta inteira.
        "shove_it_360": dict(altura_shape=0.46, curva_da_prancha=V2L([(0.08, 0.0), (0.86, 1.0)]), quadros=[
            inicio(),
            q(0.3, tronco=(6, 0, 0), bt=(0, 0, 96), bf=(0, 0, -96), at=(0, 0, 0), af=(0, 0, 0), pe_f=(0.02, 0.1, 0.24), pe_t=(0.02, 0.1, -0.22), agacha=0.6),
            q(0.7, tronco=(6, 0, 0), bt=(0, 0, 104), bf=(0, 0, -104), at=(0, 0, 0), af=(0, 0, 0), pe_f=(0.02, 0.1, 0.24), pe_t=(0.02, 0.1, -0.22), agacha=0.58),
            fim()]),
        # Baixo e aberto, corpo quase deitado por cima.
        "varial_kickflip": dict(altura_shape=0.12, quadros=[
            inicio(agacha=0.5),
            q(0.25, tronco=(46, 18, 0), cabeca=(-26, -50, 0), bt=(-10, 0, 112), bf=(30, 0, -58), pe_f=(-0.34, 0.1, 0.24), pe_t=(-0.1, 0.02, -0.1), agacha=0.52),
            q(0.62, tronco=(50, 8, 0), cabeca=(-30, -50, 0), bt=(0, 0, 98), bf=(0, 0, -98), pe_f=(-0.14, 0.1, 0.18), pe_t=(0, 0.04, -0.14), agacha=0.48),
            q(1.0, agacha=0.5)]),
        "varial_heelflip": dict(altura_shape=0.16, quadros=[
            inicio(agacha=0.6),
            q(0.25, tronco=(-24, -46, 0), cabeca=(12, -30, 0), bt=(58, 0, 62), bf=(-30, 0, -96), pe_f=(0.42, 0.06, 0.22), pe_t=(0.14, 0.02, -0.08), agacha=0.8),
            q(0.62, tronco=(-28, -50, 0), cabeca=(12, -30, 0), bt=(66, 0, 72), bf=(20, 0, -110), pe_f=(0.2, 0.08, 0.18), pe_t=(0.08, 0.04, -0.12), agacha=0.76),
            fim()]),
        "hardflip": dict(altura_shape=0.5, quadros=[
            inicio(),
            q(0.28, tronco=(8, 0, 0), cabeca=(30, -20, 0), bt=(-10, 0, 100), bf=(-10, 0, -100), **de_pe),
            q(0.62, tronco=(6, 0, 0), cabeca=(30, -20, 0), bt=(-10, 0, 112), bf=(-10, 0, -112), **de_pe),
            fim()]),
        "kickflip_duplo": dict(altura_shape=0.5, curva_da_prancha=duas, quadros=[
            inicio(),
            q(0.2, tronco=(18, 20, 0), bt=(-30, 0, 128), bf=(18, 0, -40), pe_f=(-0.34, 0.16, 0.24), agacha=0.52),
            q(0.48, tronco=(30, 8, 0), bt=(-70, 0, 118), bf=(-70, 0, -118), pe_f=(-0.08, 0.26, 0.06), pe_t=(0, 0.2, 0), agacha=0.38),
            q(0.88, bt=(-10, 0, 90), bf=(-10, 0, -80), cola=1, agacha=0.5), fim()]),
        "heelflip_duplo": dict(altura_shape=0.5, curva_da_prancha=duas, quadros=[
            inicio(),
            q(0.2, tronco=(-26, -14, 0), cabeca=(18, -60, 0), bt=(30, 0, 44), bf=(-55, 0, -128), pe_f=(0.42, 0.14, 0.2), agacha=0.6),
            q(0.48, tronco=(-34, 0, 0), cabeca=(26, -50, 0), bt=(48, 0, 74), bf=(48, 0, -74), pe_f=(0.3, 0.3, 0.06), pe_t=(0.22, 0.24, 0), agacha=0.46),
            q(0.88, tronco=(-6, 0, 0), bt=(-10, 0, 80), bf=(-10, 0, -90), cola=1, agacha=0.52), fim()]),
        # Pião: braços fechados no peito, agachado, shape colado.
        "ollie_360": dict(altura_shape=0.5, curva_do_corpo=V2L([(0.08, 0.0), (0.9, 1.0)]), quadros=[
            inicio(cola=1),
            q(0.14, tronco=(22, -60, 0), bt=(0, 0, 88), bf=(20, 0, -88), cola=1, agacha=0.44),
            q(0.4, tronco=(26, 46, 0), cabeca=(10, 30, 0), bt=(-66, 0, -14), bf=(-66, 0, 14), at=(-112, 0, 0), af=(-112, 0, 0), cola=1, agacha=0.4),
            q(0.74, tronco=(24, 40, 0), cabeca=(10, 30, 0), bt=(-66, 0, -14), bf=(-66, 0, 14), at=(-112, 0, 0), af=(-112, 0, 0), cola=1, agacha=0.42),
            fim(cola=1)]),
        "boardslide": dict(quadros=[q(0, tronco=(14, 0, 0), cabeca=(-6, 0, 0), bt=(-10, 0, 92), bf=(-10, 0, -92), at=(-10, 0, 0), af=(-10, 0, 0),
                                      cola=1, agacha=0.72, rot=(0, -90, 0), pos=(0, -0.05, 0), raiz=0)]),
        "nosegrind": dict(quadros=[q(0, tronco=(30, -14, 0), cabeca=(-20, -56, 0), bt=(-20, 0, 128), bf=(30, 0, -44), cola=1, agacha=0.62,
                                     rot=(26, 0, 0), pos=(0, 0.1, -0.16))]),
        # --- Classe 4 ---
        # Largo e lento: pernas abertas, corpo em pé e parado, mãos baixas.
        "tre_flip": dict(altura_shape=0.16, curva_da_prancha=V2L([(0.02, 0.0), (0.94, 1.0)]), quadros=[
            inicio(agacha=0.74),
            q(0.24, tronco=(2, 0, 0), cabeca=(16, -60, 0), bt=(6, 0, 46), bf=(6, 0, -46), at=(-8, 0, 0), af=(-8, 0, 0), pe_t=(-0.26, 0.1, -0.1), pe_f=(-0.05, 0.12, 0.22), agacha=0.86),
            q(0.7, tronco=(0, 0, 0), cabeca=(20, -60, 0), bt=(6, 0, 52), bf=(6, 0, -52), at=(-8, 0, 0), af=(-8, 0, 0), pe_t=(0, 0.14, -0.18), pe_f=(0, 0.14, 0.2), agacha=0.86),
            q(1.0, agacha=0.7)]),
        # Espelho do 360 Flip e seco: encolhe tudo, gira rápido e espera pronto.
        "laser_flip": dict(altura_shape=0.54, curva_da_prancha=V2L([(0.12, 0.0), (0.58, 1.0), (1.0, 1.0)]), quadros=[
            inicio(),
            q(0.2, tronco=(-34, -36, 0), cabeca=(20, -40, 0), bt=(70, 0, 60), bf=(-60, 0, -132), pe_f=(0.46, 0.14, 0.18), pe_t=(0.12, 0.06, 0), agacha=0.5),
            q(0.56, tronco=(-30, -30, 0), cabeca=(20, -40, 0), bt=(76, 0, 52), bf=(76, 0, -52), pe_f=(0.24, 0.16, 0.04), pe_t=(0.24, 0.12, 0.04), agacha=0.42),
            q(0.72, tronco=(-6, -10, 0), bt=(0, 0, 100), bf=(0, 0, -100), cola=1, agacha=0.44), fim()]),
        # Ombros fechados, corpo torcido para dentro.
        "inward_heelflip": dict(altura_shape=0.36, quadros=[
            inicio(),
            q(0.26, tronco=(30, 56, 0), cabeca=(0, -80, 0), bt=(30, 0, 66), bf=(-84, 0, 22), pe_f=(0.38, 0.1, 0.12), pe_t=(-0.2, 0.06, -0.02), agacha=0.6),
            q(0.62, tronco=(34, 60, 0), cabeca=(0, -80, 0), bt=(46, 0, 74), bf=(-92, 0, 26), pe_f=(0.14, 0.12, 0.08), pe_t=(-0.08, 0.1, 0), agacha=0.54),
            fim()]),
        # Shape dispara na frente; o corpo vem depois, puxado por um braço só no alto.
        "bigspin_flip": dict(altura_shape=0.44, curva_da_prancha=V2L([(0.05, 0.0), (0.62, 1.0), (1.0, 1.0)]),
                             curva_do_corpo=V2L([(0.3, 0.0), (0.95, 1.0)]), quadros=[
            inicio(),
            q(0.25, tronco=(14, -56, 0), bt=(40, 0, 60), bf=(30, 0, -70), pe_f=(-0.3, 0.12, 0.2), pe_t=(-0.16, 0.08, -0.04), agacha=0.64),
            q(0.6, tronco=(8, 44, 14), cabeca=(-10, 10, 0), bt=(-172, 0, 10), bf=(10, 0, -36), at=(0, 0, 0), pe_f=(0, 0.16, 0.12), pe_t=(0, 0.16, -0.1), agacha=0.58),
            q(0.82, tronco=(10, 20, 6), bt=(-150, 0, 30), bf=(0, 0, -60), cola=1, agacha=0.56), fim()]),
        # Nariz no ar, peso na rabeta e shape torto no trilho.
        "smith_grind": dict(quadros=[q(0, tronco=(-20, 0, 10), cabeca=(12, -70, 0), bt=(26, 0, 58), bf=(-46, 0, -118), cola=1, agacha=0.7,
                                       rot=(-25, 20, 10), pos=(0, 0.09, 0.15))]),
        "entrega_540": dict(altura_shape=0.6, rotacao_prancha=V3((0.0, 0.0, 0.0)), curva_do_corpo=V2L([(0.06, 0.0), (0.42, 0.5), (0.56, 0.58), (0.94, 1.0)]), quadros=[
            inicio(cola=1),
            q(0.14, tronco=(18, -60, 0), bt=(10, 0, 90), bf=(20, 0, -80), cola=1, agacha=0.5),
            # Pose: segura a alça da bag e estica a outra mão com a entrega.
            q(0.42, tronco=(-6, 0, 16), cabeca=(-10, -30, 0), bt=(-20, 0, 24), at=(-150, 0, 0), bf=(-96, 0, -70), af=(0, 0, 0), cola=1, agacha=0.42, corpo=(-24, 0, 14)),
            q(0.58, tronco=(-6, 0, 16), cabeca=(-10, -30, 0), bt=(-20, 0, 24), at=(-150, 0, 0), bf=(-96, 0, -70), af=(0, 0, 0), cola=1, agacha=0.42, corpo=(-24, 0, 14)),
            fim(cola=1)]),
        "piao_540": dict(altura_shape=0.52, rotacao_prancha=V3((0.0, 0.0, 0.0)), curva_do_corpo=V2L([(0.05, 0.0), (0.3, 0.3), (0.72, 0.8), (0.95, 1.0)]), quadros=[
            inicio(cola=1),
            q(0.16, tronco=(16, -50, 0), bt=(20, 0, 80), bf=(-30, 0, -90), cola=1, agacha=0.5),
            # Pose: pião. Braços esticados e juntos no alto, corpo fininho e um joelho recolhido.
            q(0.36, tronco=(-4, 0, 0), cabeca=(-14, 0, 0), bt=(0, 0, 170), bf=(0, 0, -170), at=(0, 0, 0), af=(0, 0, 0), pe_f=(0, 0.26, -0.1), cf=0, ct=1, agacha=0.82),
            q(0.7, tronco=(-4, 0, 0), cabeca=(-14, 0, 0), bt=(0, 0, 170), bf=(0, 0, -170), at=(0, 0, 0), af=(0, 0, 0), pe_f=(0, 0.26, -0.1), cf=0, ct=1, agacha=0.82),
            fim(cola=1)]),
        "rata_flip": dict(altura_shape=0.56, curva_da_prancha=duas, quadros=[
            inicio(),
            q(0.2, tronco=(24, 20, 0), bt=(-30, 0, 118), bf=(20, 0, -40), pe_f=(-0.34, 0.16, 0.24), agacha=0.44),
            # Pose: bolinha de rato, patinhas juntas na frente da cara.
            q(0.42, tronco=(58, 0, 0), cabeca=(-46, -20, 0), bt=(-74, 0, -8), bf=(-74, 0, 8), at=(-122, 0, 0), af=(-122, 0, 0), pe_f=(0, 0.2, -0.06), pe_t=(0, 0.2, 0.08), agacha=0.32),
            q(0.58, tronco=(58, 0, 0), cabeca=(-46, -20, 0), bt=(-74, 0, -8), bf=(-74, 0, 8), at=(-122, 0, 0), af=(-122, 0, 0), pe_f=(0, 0.2, -0.06), pe_t=(0, 0.2, 0.08), agacha=0.32),
            fim()]),
        # --- Classe 5 (Lendárias): sempre uma pose parada no ponto mais alto ---
        "bode_flip": dict(altura_shape=0.8, curva_da_prancha=tres, curva_do_corpo=V2L([(0.05, 0.0), (0.4, 0.5), (0.6, 0.5), (0.95, 1.0)]), quadros=[
            inicio(),
            q(0.2, tronco=(-20, -30, 0), bt=(40, 0, 70), bf=(40, 0, -70), pe_f=(-0.3, 0.14, 0.2), agacha=0.6),
            # Pose: cabeça baixa e braços em chifre.
            q(0.42, tronco=(52, 0, 0), cabeca=(30, 0, 0), bt=(-118, 0, 74), bf=(-118, 0, -74), at=(-96, 0, 0), af=(-96, 0, 0), pe_f=(-0.16, 0.24, 0.14), pe_t=(-0.3, 0.3, -0.12), agacha=0.56),
            q(0.6, tronco=(52, 0, 0), cabeca=(30, 0, 0), bt=(-118, 0, 74), bf=(-118, 0, -74), at=(-96, 0, 0), af=(-96, 0, 0), pe_f=(-0.16, 0.24, 0.14), pe_t=(-0.3, 0.3, -0.12), agacha=0.56),
            fim()]),
        "kickflip_triplo": dict(altura_shape=0.58, curva_da_prancha=tres, quadros=[
            inicio(),
            q(0.18, tronco=(16, 20, 0), bt=(-30, 0, 128), bf=(18, 0, -40), pe_f=(-0.34, 0.18, 0.24), agacha=0.5),
            # Pose: em pé no ar, tesoura aberta e braços em V, com o shape girando longe lá embaixo.
            q(0.4, tronco=(-8, 0, 0), cabeca=(24, -40, 0), bt=(-10, 0, 148), bf=(-10, 0, -148), at=(0, 0, 0), af=(0, 0, 0), pe_f=(-0.12, 0.46, 0.26), pe_t=(0.06, 0.4, -0.26), agacha=0.74),
            q(0.64, tronco=(-8, 0, 0), cabeca=(24, -40, 0), bt=(-10, 0, 148), bf=(-10, 0, -148), at=(0, 0, 0), af=(0, 0, 0), pe_f=(-0.12, 0.46, 0.26), pe_t=(0.06, 0.4, -0.26), agacha=0.74),
            fim()]),
        "apocalipse_900": dict(altura_shape=0.7, rotacao_prancha=V3((0, 0, 0)), curva_do_corpo=V2L([(0.04, 0.0), (0.4, 0.44), (0.56, 0.52), (0.96, 1.0)]), quadros=[
            inicio(cola=1),
            q(0.14, tronco=(20, -60, 0), bt=(10, 0, 95), bf=(20, 0, -95), cola=1, agacha=0.44),
            # Pose: deitado no ar, uma mão no shape e a outra cravada no céu.
            q(0.4, tronco=(40, 0, 0), cabeca=(-30, -20, 0), bf=(-36, 0, -10), af=(-4, 0, 0), bt=(0, 0, 162), at=(0, 0, 0), cola=1, agacha=0.4, corpo=(0, 0, 52)),
            q(0.58, tronco=(40, 0, 0), cabeca=(-30, -20, 0), bf=(-36, 0, -10), af=(-4, 0, 0), bt=(0, 0, 162), at=(0, 0, 0), cola=1, agacha=0.4, corpo=(0, 0, 52)),
            fim(cola=1)]),
        "darkslide": dict(quadros=[q(0, tronco=(24, 0, 0), cabeca=(-10, -60, 0), bt=(-20, 0, 120), bf=(-20, 0, -120), cola=1, agacha=0.6,
                                     pe_f=(0, -0.21, 0.08), pe_t=(0, -0.21, -0.06), rot=(0, 0, 180), pos=(0, 0.02, 0))]),
        "ghetto_bird": dict(altura_shape=0.66, curva_do_corpo=V2L([(0.45, 0.0), (0.95, 1.0)]), quadros=[
            inicio(),
            q(0.22, tronco=(10, -30, 0), bt=(20, 0, 80), bf=(20, 0, -80), agacha=0.7, rot=(-50, 0, 0)),
            # Pose: asas abertas (cotovelos no alto, mãos caídas) com o shape de pé no meio.
            q(0.4, tronco=(26, 0, 0), cabeca=(-20, -30, 0), bt=(20, 0, 118), bf=(20, 0, -118), at=(-20, 0, -78), af=(-20, 0, 78), **de_pe),
            q(0.6, tronco=(26, 0, 0), cabeca=(-20, -30, 0), bt=(20, 0, 118), bf=(20, 0, -118), at=(-20, 0, -78), af=(-20, 0, 78), **de_pe),
            fim()]),
        # --- Chão ---
        "manual": dict(quadros=[q(0, tronco=(-14, 0, 0), bt=(0, 0, 62), bf=(-20, 0, -78), cola=1, agacha=0.86, rot=(-16, 0, 0), pos=(0, 0.06, 0.02))]),
        "nose_manual": dict(quadros=[q(0, tronco=(24, 0, 0), cabeca=(-14, -70, 0), bt=(-20, 0, 96), bf=(0, 0, -44), cola=1, agacha=0.78, rot=(16, 0, 0), pos=(0, 0.06, -0.02))]),
    }
