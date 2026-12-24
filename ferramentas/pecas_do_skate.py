# -*- coding: utf-8 -*-
"""Peças da 6.1: raridade, rastro, efeito, conjunto e dica de tudo o que se põe no skate.

`EXTRAS` completa as peças que já existiam (gerar_dados.py e gerar_dados_v4.py somam estes campos);
`NOVAS` traz os 25 shapes, os trucks e rodas novos e as lixas. As cores são (r, g, b).
Quem escreve os arquivos é gerar_dados_v4.py (rode gerar_dados.py e depois ele).
"""

COMUM, RARO, EPICO, LENDARIO, MALDITO = range(5)

OURO = {"raridade": EPICO, "rastro": "ouro", "vida": "ouro", "efeito": "latinha",
        "efeito_valores": {"classe_minima": 3.0, "chance": 0.12, "recarga": 8.0}}

EXTRAS = {
    "deck_caveira": {"raridade": COMUM},
    "deck_xadrez": {"raridade": COMUM},
    "deck_chamas": {"raridade": RARO, "rastro": "brasa", "conjunto": "fogo"},
    "deck_biohazard": {"raridade": RARO, "rastro": "gas"},
    "deck_raio": {"raridade": RARO, "rastro": "faisca"},
    "deck_bode": {"raridade": RARO, "rastro": "chifre"},
    "deck_chifrudo": {"raridade": RARO, "rastro": "chifre", "dica": "o Bode sabe quem esculpiu esse."},
    "deck_entrega": {"raridade": RARO, "rastro": "brasa", "dica": "o Corre guarda um na bag."},
    "deck_hardcore": {"raridade": RARO, "rastro": "faisca", "dica": "a Marrom só dá pra quem bate de frente."},
    "deck_recreio": {"raridade": RARO, "rastro": "faisca", "dica": "o Fominha riscou com giz. não pisa na linha."},
    "deck_rataria": {"raridade": RARO, "rastro": "gas", "dica": "a Rata achou no esgoto. e escondeu."},
    "deck_alvenaria": {"raridade": RARO, "rastro": "poeira", "dica": "o Tijolo fez dois. um ele quebrou."},
    "deck_chifrudo_ouro": dict(OURO, dica="só pra bode teimoso de verdade."),
    "deck_entrega_ouro": dict(OURO, dica="gorjeta de quem nunca atrasou."),
    "deck_hardcore_ouro": dict(OURO, dica="arrancado da mão de cinco chefes."),
    "deck_recreio_ouro": dict(OURO, dica="tocou o sinal e ninguém foi embora."),
    "deck_rataria_ouro": dict(OURO, dica="a coroa do esgoto virou shape."),
    "deck_alvenaria_ouro": dict(OURO, dica="obra embargada, shape liberado."),
    "deck_glub": {"raridade": LENDARIO, "rastro": "ouro", "vida": "lata", "efeito": "latinha", "marca": "gosma", "conjunto": "glub",
                  "efeito_valores": {"classe_minima": 3.0, "chance": 0.22, "recarga": 6.0},
                  "dica": "doze latinhas douradas espalhadas pela cidade. a promoção ainda vale."},
    "trucks_leves": {"raridade": COMUM, "formato": "ocos"},
    "trucks_pesados": {"raridade": COMUM, "formato": "blindados", "conjunto": "lata_velha"},
    "trucks_titanio": {"raridade": RARO, "formato": "titanio", "rastro": "luz"},
    "rodas_macias": {"raridade": COMUM, "formato": "macias"},
    "rodas_duras": {"raridade": COMUM, "formato": "duras", "conjunto": "lata_velha"},
    "rodas_neon": {"raridade": RARO, "formato": "neon", "rastro": "luz"},
    "rol_abec7": {"raridade": COMUM},
    "rol_ceramica": {"raridade": RARO},
    "rol_suicida": {"raridade": EPICO},
}


# Preço em latinhas pela renda medida: uma partida nas duas primeiras fases rende de 570 (iniciante) a uns 1.500.
# Comum sai em 1 ou 2 partidas, raro em 3 a 5, épico à venda em 6 ou mais.
PRECOS = {
    "deck_caveira": 400, "deck_xadrez": 600, "trucks_leves": 450, "trucks_pesados": 650, "rodas_macias": 400, "rodas_duras": 500, "rol_abec7": 400,
    "deck_feira": 700, "deck_caixote": 700, "deck_bandeja": 800, "deck_passar": 850, "deck_placa": 900, "deck_boia": 900, "deck_geladeira": 1000,
    "deck_capo": 1200, "lixa_vermelha": 350, "lixa_furada": 400,
    "deck_chamas": 2400, "deck_biohazard": 2600, "deck_raio": 3000, "deck_bode": 3800, "deck_jornal": 2600, "deck_pizza": 2800, "deck_neon": 3000,
    "deck_raio_x": 3200, "deck_disco": 3300, "deck_fliperama": 3400, "deck_vitral": 3600, "trucks_corneta": 2600, "trucks_latinha": 2600,
    "trucks_titanio": 3000, "rodas_vinil": 2500, "rodas_tampinha": 2500, "rodas_neon": 2800, "rol_ceramica": 2500, "lixa_tabuleiro": 1200,
    "lixa_tapete": 1300,
    "trucks_cabide": 500, "trucks_dobradica": 600, "rodas_rolha": 450, "rodas_carrinho": 650,
    "trucks_garfo_e_faca": 2500, "trucks_guidao": 2800, "trucks_torneira": 3000, "rodas_pizza": 2600, "rodas_moeda": 3000, "rodas_queijo": 2700,
    "trucks_mola": 6500, "rodas_globo": 6900,
    "rol_suicida": 5000, "trucks_brasa": 7000, "rodas_fogo": 6800, "lixa_brasa": 3000,
}


def shape(pid, nome, raridade, atributos, cor1, cor2, forma, descricao, **mais):
    campos = {"id": pid, "nome": nome, "tipo": "deck", "raridade": raridade, "preco": PRECOS.get(pid, 0), "atributos": atributos,
              "cor1": cor1, "cor2": cor2, "formato": forma, "estampa": forma, "descricao": descricao}
    campos.update(mais)
    return campos


def peca(tipo, pid, nome, raridade, atributos, cor1, cor2, descricao, **mais):
    campos = {"id": pid, "nome": nome, "tipo": tipo, "raridade": raridade, "preco": PRECOS.get(pid, 0), "atributos": atributos,
              "cor1": cor1, "cor2": cor2, "formato": "", "estampa": "lisa", "descricao": descricao}
    campos.update(mais)
    return campos


NOVAS = [
    # --- 8 comuns: forma e estampa próprias -------------------------------------------------------------
    shape("deck_feira", "Tábua de Feira", COMUM, {"estabilidade": 0.04}, (0.72, 0.54, 0.34), (0.86, 0.24, 0.18), "tabua",
          "Saiu da barraca de tomate. Ainda tem preço por quilo."),
    shape("deck_geladeira", "Porta de Geladeira", COMUM, {"vida_maxima": 14.0, "manuseio": -0.02}, (0.9, 0.9, 0.84), (0.36, 0.66, 0.72), "geladeira",
          "Pesada, larga e com o bilhete da mãe grudado.", conjunto="lata_velha"),
    shape("deck_placa", "Placa de Rua", COMUM, {"velocidade_maxima": 0.04}, (0.12, 0.3, 0.62), (0.95, 0.95, 0.9), "placa",
          "Rua Sem Saída, número nenhum. Metal amassado no capricho.", conjunto="lata_velha"),
    shape("deck_passar", "Tábua de Passar", COMUM, {"controle_aereo": 0.12, "curva": -0.03}, (0.86, 0.5, 0.56), (0.98, 0.92, 0.72), "passar",
          "Comprida e pontuda. O paninho florido é da avó de alguém."),
    shape("deck_bandeja", "Bandeja de Pastel", COMUM, {"aceleracao": 0.05}, (0.72, 0.74, 0.76), (0.8, 0.56, 0.16), "bandeja",
          "Alumínio com gordura de verdade. Escorrega que é uma beleza.", conjunto="lata_velha"),
    shape("deck_capo", "Capô Velho", COMUM, {"velocidade_maxima": 0.05, "vida_maxima": 6.0}, (0.7, 0.2, 0.14), (0.95, 0.92, 0.84), "capo",
          "Era de um Chevette. A faixa de corrida deixa mais rápido, juram.", conjunto="lata_velha"),
    shape("deck_caixote", "Caixote", COMUM, {"manuseio": 0.05}, (0.76, 0.58, 0.36), (0.24, 0.5, 0.24), "caixote",
          "Três ripas, dois pregos e um carimbo de laranja."),
    shape("deck_boia", "Boia Furada", COMUM, {"estabilidade": 0.06, "velocidade_maxima": -0.02}, (0.94, 0.42, 0.34), (0.96, 0.94, 0.86), "boia",
          "Murchou no verão do recall. Com remendo, ainda anda."),
    # --- 7 raros: rastro próprio -----------------------------------------------------------------------------
    shape("deck_neon", "Lixa Neon", RARO, {"manuseio": 0.1, "velocidade_maxima": 0.03}, (0.07, 0.07, 0.1), (0.3, 1.0, 0.85), "neon",
          "Shape clássico com risco de luz na beirada.", rastro="luz", vida="neon"),
    shape("deck_raio_x", "Raio-X", RARO, {"controle_aereo": 0.18}, (0.08, 0.16, 0.26), (0.66, 0.92, 1.0), "raio_x",
          "Chapa do pé quebrado de alguém. O skate saiu ileso.", rastro="fantasma", vida="raio_x"),
    shape("deck_pizza", "Caixa de Pizza", RARO, {"vida_maxima": 14.0, "aceleracao": 0.05}, (0.78, 0.6, 0.4), (0.82, 0.16, 0.12), "pizza",
          "Quadrada. A tampa bate e a borda ainda tá recheada.", rastro="queijo", vida="pizza"),
    shape("deck_vitral", "Vitral", RARO, {"estabilidade": 0.06, "controle_aereo": 0.1}, (0.12, 0.1, 0.12), (0.96, 0.8, 0.3), "vitral",
          "Cacos da igreja da esquina, colados com chumbo.", rastro="cores", vida="vitral"),
    shape("deck_fliperama", "Fliperama", RARO, {"janela_combo": 0.15, "manuseio": 0.06}, (0.16, 0.1, 0.3), (1.0, 0.78, 0.16), "fliperama",
          "Ainda aceita ficha. A tela da ponta roda sozinha.", rastro="pixels", vida="fliperama"),
    shape("deck_jornal", "Jornal de Ontem", RARO, {"manuseio": 0.12, "vida_maxima": -5.0}, (0.86, 0.83, 0.74), (0.14, 0.13, 0.13), "jornal",
          "Papel machê com a manchete do fim do mundo.", rastro="folhas"),
    shape("deck_disco", "Disco Riscado", RARO, {"curva": 0.12, "janela_combo": 0.08}, (0.07, 0.07, 0.08), (0.88, 0.3, 0.2), "disco",
          "Redondo. Toca sempre a mesma faixa.", rastro="ondas", vida="disco", conjunto="barulho"),
    # --- 5 épicos: vivos, com efeito pequeno --------------------------------------------------------------------
    shape("deck_aquario", "Aquário", EPICO, {"estabilidade": 0.08, "vida_maxima": 12.0}, (0.2, 0.62, 0.7), (0.98, 0.56, 0.2), "aquario",
          "Tem água, tem pedrinha e tem um peixe que não morreu direito.", rastro="agua", vida="aquario", brilho=True, conjunto="glub",
          efeito="peixe", efeito_valores={"classe_minima": 3.0, "chance": 0.5, "recarga": 3.0, "dano": 1.8, "raio": 7.0},
          obtencao="chefe:glubao", dica="dizem que o Glubão engoliu um."),
    shape("deck_lava", "Lava", EPICO, {"mult_dano": 0.05, "velocidade_maxima": 0.03}, (0.1, 0.06, 0.06), (1.0, 0.42, 0.06), "lava",
          "A crosta racha e brilha. Não encosta a mão.", rastro="brasa", vida="lava", brilho=True, conjunto="fogo",
          efeito="brasa", efeito_valores={"intervalo": 0.5, "raio": 3.2, "dps": 0.9, "tempo": 1.5},
          obtencao="chefe:pro_morto", dica="o Pro Morto anda em cima de um, lá na cratera."),
    shape("deck_tv", "TV de Tubo", EPICO, {"janela_combo": 0.2, "manuseio": 0.05}, (0.42, 0.26, 0.16), (0.7, 0.9, 1.0), "tv",
          "Só pega um canal: o teu.", rastro="chiado", vida="tv", brilho=True, conjunto="barulho",
          efeito="chiado", efeito_valores={"combo": 6.0, "raio": 4.5, "tonto": 1.1, "recarga": 5.0},
          obtencao="chefe:rei_do_transito", dica="o Rei do Trânsito assiste o jogo nela."),
    shape("deck_amplificador", "Amplificador", EPICO, {"janela_combo": 0.1, "mult_dano": 0.04}, (0.13, 0.12, 0.13), (0.86, 0.72, 0.4), "amplificador",
          "Liga no onze. O cone empurra quem tá na frente.", rastro="som", vida="amplificador", brilho=True, conjunto="barulho",
          efeito="empurrao", efeito_valores={"raio": 3.4, "forca": 5.0, "recarga": 0.6},
          obtencao="segredo:glub_park", dica="ainda tem som no palco do Glub Park. só alcança quem pula."),
    shape("deck_freezer", "Freezer", EPICO, {"vida_maxima": 20.0, "estabilidade": 0.04}, (0.86, 0.94, 0.98), (0.4, 0.78, 1.0), "freezer",
          "Pinga, solta fumaça e deixa o chão uma pista de gelo.", rastro="gelo", vida="freezer", brilho=True,
          efeito="gelo", efeito_valores={"raio": 2.2, "lento": 0.5, "tempo": 3.0},
          obtencao="segredo:pizzaria", dica="esqueceram um no telhado da pizzaria. o corrimão passa do lado."),
    # --- 3 lendários: mudam de forma e deixam marca --------------------------------------------------------------
    shape("deck_asfalto", "Asfalto Vivo", LENDARIO, {"mult_dano": 0.06, "velocidade_maxima": 0.06}, (0.16, 0.16, 0.17), (0.96, 0.8, 0.2), "asfalto",
          "Um pedaço da rua que se quebra e se remonta no ar.", rastro="fogo", vida="asfalto", brilho=True, marca="racho", conjunto="fogo",
          efeito="fenda", efeito_valores={"classe_minima": 4.0, "comprimento": 5.0, "raio": 1.5, "dano": 1.1, "recarga": 2.0}),
    shape("deck_glub_pura", "Glub Pura", LENDARIO, {"manuseio": 0.12, "raio_coleta": 0.25}, (0.24, 0.66, 0.14), (0.7, 1.0, 0.3), "glub_pura",
          "A fórmula sem gás. Derrete, estica e volta.", rastro="gosma", vida="glub_pura", brilho=True, marca="gosma", conjunto="glub",
          efeito="gosma", efeito_valores={"raio": 1.7, "tempo": 4.0, "tonto": 0.7, "recarga": 1.2}),
    shape("deck_caixao", "Caixão", LENDARIO, {"vida_maxima": 30.0, "mult_dano": 0.03}, (0.3, 0.18, 0.1), (0.86, 0.78, 0.5), "caixao",
          "A tampa abre no flip. Quem mora dentro não reclama.", rastro="fumaca", vida="caixao", brilho=True, marca="cruz",
          efeito="fantasma", efeito_valores={"abates": 25.0, "dano": 3.0, "raio": 12.0}),
    # --- 2 malditos: reagem ao combo ---------------------------------------------------------------------------------
    shape("deck_boca", "Boca do Inferno", MALDITO, {"mult_dano": 0.08, "vida_maxima": -10.0}, (0.5, 0.06, 0.08), (0.95, 0.9, 0.78), "boca",
          "Boceja parada, baba no combo 5 e ruge no 10.", rastro="fogo", vida="boca", brilho=True, marca="racho", conjunto="fogo",
          efeito="mordida", efeito_valores={"combo": 10.0, "dano": 1.6, "raio": 6.0}),
    shape("deck_prazo", "O Prazo", MALDITO, {"janela_combo": 0.3, "vida_maxima": -8.0}, (0.12, 0.11, 0.13), (0.9, 0.86, 0.72), "prazo",
          "O ponteiro anda com o combo. Todo mundo sabe que horas são.", rastro="tempo", vida="prazo", brilho=True, marca="racho",
          efeito="badalada", efeito_valores={"combo": 12.0, "raio": 4.5, "dano": 1.6, "janela": 1.0}),
    # --- Trucks e rodas -------------------------------------------------------------------------------------------------
    peca("trucks", "trucks_corneta", "Trucks de Corneta", RARO, {"curva": 0.12, "janela_combo": 0.1}, (0.92, 0.7, 0.24), (0.2, 0.18, 0.2),
         "Dois bocais de corneta. Apitam na curva.", formato="corneta", rastro="som", conjunto="barulho"),
    peca("trucks", "trucks_latinha", "Trucks de Latinha", RARO, {"raio_coleta": 0.2, "estabilidade": 0.04}, (0.36, 0.8, 0.26), (0.8, 0.82, 0.84),
         "Alumínio reciclado na marra: seis latas por eixo.", formato="latinha", rastro="gosma", conjunto="glub"),
    peca("trucks", "trucks_brasa", "Trucks de Brasa", EPICO, {"curva": 0.14, "mult_dano": 0.04}, (0.95, 0.36, 0.08), (0.12, 0.08, 0.08),
         "Forjados no forno a lenha. Nunca esfriaram.", formato="brasa", rastro="brasa", brilho=True, conjunto="fogo"),
    peca("rodas", "rodas_vinil", "Rodas de Vinil", RARO, {"velocidade_maxima": 0.06, "janela_combo": 0.08}, (0.1, 0.1, 0.11), (0.88, 0.3, 0.2),
         "Dois compactos por roda. Lado B não gruda.", formato="vinil", rastro="ondas", conjunto="barulho"),
    peca("rodas", "rodas_tampinha", "Rodas de Tampinha", RARO, {"aceleracao": 0.12, "aderencia": 0.08}, (0.82, 0.84, 0.86), (0.3, 0.74, 0.22),
         "Dentadas como tampa de garrafa. Mordem o chão.", formato="tampinha", rastro="faisca", conjunto="glub"),
    peca("rodas", "rodas_fogo", "Rodas de Fogo", EPICO, {"velocidade_maxima": 0.09, "aceleracao": 0.08}, (1.0, 0.5, 0.1), (0.3, 0.08, 0.04),
         "Uretano que não apaga.", formato="fogo", rastro="fogo", brilho=True, conjunto="fogo"),
    # --- Trucks da 6.3 ---------------------------------------------------------------------------------------------------
    peca("trucks", "trucks_cabide", "Cabide", COMUM, {"controle_aereo": 0.12}, (0.68, 0.44, 0.24), (0.86, 0.3, 0.34),
         "Do armário da avó. Ainda segura uma calça.", formato="cabide"),
    peca("trucks", "trucks_dobradica", "Dobradiça", COMUM, {"curva": 0.1, "estabilidade": 0.03}, (0.66, 0.5, 0.36), (0.42, 0.24, 0.14),
         "Range em toda curva. Óleo é pra quem tem dinheiro.", formato="dobradica"),
    peca("trucks", "trucks_garfo_e_faca", "Garfo e Faca", RARO, {"curva": 0.12, "manuseio": 0.05}, (0.78, 0.8, 0.84), (0.16, 0.14, 0.16),
         "Um pra cada roda. A mesa já não existe.", formato="garfo_e_faca", rastro="faisca"),
    peca("trucks", "trucks_guidao", "Guidão", RARO, {"curva": 0.16, "aceleracao": 0.04}, (0.82, 0.84, 0.88), (0.2, 0.5, 0.9),
         "Da bicicleta de alguém que não volta pra buscar. Com fitinha.", formato="guidao", rastro="cores"),
    peca("trucks", "trucks_torneira", "Torneira", RARO, {"estabilidade": 0.06, "aderencia": 0.08}, (0.86, 0.7, 0.34), (0.86, 0.16, 0.14),
         "Pinga. Sempre pingou. Ninguém nunca consertou.", formato="torneira", rastro="agua"),
    peca("trucks", "trucks_mola", "Mola de Colchão", EPICO, {"controle_aereo": 0.16, "estabilidade": 0.05}, (0.74, 0.76, 0.82), (0.9, 0.5, 0.6),
         "Colchão de casal, uso severo. Quem cai do lado, quica.", formato="mola", rastro="penas",
         efeito="quique", efeito_valores={"ar": 0.7, "raio": 3.2, "forca": 6.0, "tonto": 0.5, "recarga": 1.5}),
    peca("trucks", "trucks_mandibula", "Mandíbula", EPICO, {"curva": 0.12, "mult_dano": 0.05}, (0.96, 0.92, 0.8), (0.78, 0.24, 0.3),
         "Range os dentes sozinha. No corrimão, abocanha quem chega perto.", formato="mandibula", rastro="dentes",
         efeito="dentada", efeito_valores={"intervalo": 0.8, "raio": 3.0, "dano": 0.7},
         obtencao="chefe:mae_do_metro", dica="caiu da boca de alguém nos trilhos do metrô."),
    peca("trucks", "trucks_trilho", "Trilho de Trem", LENDARIO, {"velocidade_maxima": 0.08, "estabilidade": 0.08}, (0.56, 0.52, 0.52), (0.4, 0.26, 0.16),
         "Arrancado da Linha Final, com dormente e tudo. Corrimão vira linha viva.", formato="trilho", rastro="trem", brilho=True, marca="trilho",
         efeito="descarga", efeito_valores={"intervalo": 1.4, "raio": 4.0, "dano": 0.9, "tonto": 0.4}),
    peca("trucks", "trucks_maos", "Mãos de Zumbi", LENDARIO, {"curva": 0.2, "vida_maxima": 14.0}, (0.52, 0.66, 0.42), (0.34, 0.26, 0.4),
         "Agarraram o eixo e não soltaram mais. Tamborilam quando você para.", formato="maos", rastro="terra", marca="mao",
         efeito="agarrao", efeito_valores={"raio": 3.6, "tonto": 1.3, "quantos": 3.0, "dano": 0.4, "recarga": 2.5}),
    peca("trucks", "trucks_algema", "Algema", MALDITO, {"mult_dano": 0.08, "curva": -0.06}, (0.72, 0.74, 0.8), (0.2, 0.16, 0.2),
         "A corrente segura até o combo 10. Depois, ninguém segura.", formato="algema", rastro="elos", marca="corrente",
         efeito="corrente", efeito_valores={"combo": 10.0, "cada": 4.0, "raio": 5.5, "quantos": 4.0, "dano": 1.4}),
    # --- Rodas da 6.3 ----------------------------------------------------------------------------------------------------
    peca("rodas", "rodas_rolha", "Rolha", COMUM, {"aderencia": 0.14, "velocidade_maxima": -0.01}, (0.8, 0.62, 0.42), (0.5, 0.1, 0.22),
         "Quatro garrafas depois. Não faz barulho nenhum.", formato="rolha"),
    peca("rodas", "rodas_carrinho", "Carrinho de Mercado", COMUM, {"aceleracao": 0.1, "aderencia": -0.04}, (0.24, 0.42, 0.76), (0.13, 0.13, 0.14),
         "Uma delas sempre puxa pra esquerda. É de lei.", formato="carrinho"),
    peca("rodas", "rodas_pizza", "Pizza", RARO, {"aceleracao": 0.1, "vida_maxima": 8.0}, (0.82, 0.56, 0.28), (0.78, 0.16, 0.12),
         "Calabresa. Se cair no chão, ainda vale.", formato="pizza", rastro="queijo"),
    peca("rodas", "rodas_moeda", "Moeda", RARO, {"velocidade_maxima": 0.07, "raio_coleta": 0.08}, (0.95, 0.76, 0.26), (0.7, 0.48, 0.12),
         "Cara: anda. Coroa: anda também.", formato="moeda", rastro="moedas"),
    peca("rodas", "rodas_queijo", "Queijo", RARO, {"aderencia": 0.2, "aceleracao": 0.06}, (0.98, 0.82, 0.32), (0.84, 0.6, 0.16),
         "Falta uma fatia. A Rata jura que não viu nada.", formato="queijo", rastro="queijo"),
    peca("rodas", "rodas_globo", "Globo de Festa", EPICO, {"janela_combo": 0.16, "velocidade_maxima": 0.05}, (0.82, 0.86, 0.94), (0.3, 0.28, 0.34),
         "A festa acabou, a luz ficou. Deixa zumbi olhando pro teto.", formato="globo", rastro="espelho", brilho=True,
         efeito="reflexo", efeito_valores={"classe_minima": 3.0, "raio": 6.0, "quantos": 3.0, "tonto": 0.9, "recarga": 3.0}),
    peca("rodas", "rodas_helice", "Hélice de Ventilador", EPICO, {"velocidade_maxima": 0.08, "controle_aereo": 0.12}, (0.42, 0.74, 0.86), (0.84, 0.84, 0.8),
         "Três velocidades e um barulho no meio. A derrapada espalha quem tá perto.", formato="helice", rastro="vento",
         efeito="vento", efeito_valores={"raio": 3.4, "forca": 7.0, "recarga": 1.0},
         obtencao="chefe:a_prensa", dica="a Prensa puxa o ar por alguma coisa. escuta o barulho na Usina."),
    peca("rodas", "rodas_planeta", "Planeta", LENDARIO, {"controle_aereo": 0.2, "velocidade_maxima": 0.06}, (0.9, 0.82, 0.62), (0.55, 0.42, 0.3),
         "Quatro mundos, um anel em cada. A gravidade é por conta deles.", formato="planeta", rastro="estrelas", brilho=True, marca="orbita",
         efeito="orbita", efeito_valores={"ar": 0.9, "raio": 5.0, "forca": 6.0, "dano": 0.8, "recarga": 2.5}),
    peca("rodas", "rodas_efervescente", "Glub Efervescente", LENDARIO, {"aceleracao": 0.14, "raio_coleta": 0.2}, (0.4, 0.86, 0.24), (0.76, 1.0, 0.5),
         "Uma pastilha por roda. Solte na rua e saia de perto.", formato="efervescente", rastro="bolhas", brilho=True, marca="bolhas", conjunto="glub",
         efeito="efervescer", efeito_valores={"raio": 2.4, "dano": 0.8, "espera": 0.7, "recarga": 1.8}),
    peca("rodas", "rodas_olho", "Olho", MALDITO, {"mult_dano": 0.06, "janela_combo": 0.18, "vida_maxima": -8.0}, (0.62, 0.86, 0.2), (0.7, 0.08, 0.1),
         "Olha pro zumbi mais perto. Do combo 5 em diante, ele olha de volta e trava.", formato="olho", rastro="olhar", marca="olho",
         efeito="encarada", efeito_valores={"combo": 5.0, "raio": 7.0, "dano": 1.1, "tonto": 0.8, "recarga": 0.8}),
    # --- Lixas (só visual) -----------------------------------------------------------------------------------------------
    peca("lixa", "lixa_preta", "Lixa Preta", COMUM, {}, (0.1, 0.1, 0.11), (0.2, 0.2, 0.21), "A de sempre. Come o tênis do mesmo jeito.",
         estampa="lixa", inicial=True),
    peca("lixa", "lixa_vermelha", "Lixa Vermelha", COMUM, {}, (0.58, 0.1, 0.1), (0.72, 0.2, 0.16), "Vermelho de placa de pare. Ninguém para.", estampa="lixa"),
    peca("lixa", "lixa_furada", "Lixa Furada", COMUM, {}, (0.14, 0.14, 0.15), (0.5, 0.42, 0.34), "Gasta no lugar do pé. Prova de serviço.",
         estampa="furada", conjunto="lata_velha"),
    peca("lixa", "lixa_tabuleiro", "Lixa Tabuleiro", RARO, {}, (0.08, 0.08, 0.09), (0.86, 0.84, 0.78), "Preto e branco, dois tons, pé trocado.",
         estampa="tabuleiro", rastro="pixels", conjunto="barulho"),
    peca("lixa", "lixa_tapete", "Tapete de Banheiro", RARO, {}, (0.34, 0.72, 0.5), (0.8, 0.95, 0.82), "Felpudo e úmido. Melhor não perguntar.",
         estampa="tapete", rastro="agua", conjunto="glub"),
    peca("lixa", "lixa_brasa", "Lixa Brasa", EPICO, {}, (0.12, 0.05, 0.04), (1.0, 0.44, 0.08), "Grão de carvão aceso. A sola agradece.",
         estampa="brasa", rastro="brasa", brilho=True, conjunto="fogo"),
]

# Desafios que liberam os lendários e os malditos (viram conquistas).
DESAFIOS = [
    # id, nome, descrição, estatística, meta, ícone, peça
    ("rua_inteira", "A Rua Inteira", "Vença as 6 fases numa corrida só. Libera o Asfalto Vivo.", "fases_numa_corrida", 6, "structure_wall", "deck_asfalto",
     "a rua inteira, de uma vez só."),
    ("sol_na_cara", "Sol na Cara", "Aguente até o amanhecer nas 6 fases. Libera a Glub Pura.", "fases_amanhecidas", 6, "campfire", "deck_glub_pura",
     "ela só aparece pra quem vê o sol nascer em todo lugar."),
    ("coveiro", "Coveiro", "Abata 5.000 zumbis. Libera o Caixão.", "abates", 5000, "skull", "deck_caixao", "cinco mil enterros e ele é teu."),
    ("lingua_de_fogo", "Língua de Fogo", "Faça um combo de 30 manobras. Libera a Boca do Inferno.", "melhor_combo", 30, "fire", "deck_boca",
     "ela só respeita quem não encosta no chão: trinta seguidas."),
    ("dentro_do_prazo", "Dentro do Prazo", "Vença o Marco Zero no Deadline. Libera O Prazo.", "marco_zero_no_deadline", 1, "hourglass", "deck_prazo",
     "o Marco Zero, no Deadline. sem choro."),
    ("linha_final", "Linha Final", "Some 5 minutos de corrimão numa corrida só. Libera o Trilho de Trem.", "grind_numa_corrida", 300, "structure_wall",
     "trucks_trilho", "cinco minutos de corrimão na mesma corrida. o trem agradece."),
    ("mao_na_roda", "Mão na Roda", "Abata 100 zumbis de elite. Libera as Mãos de Zumbi.", "elites", 100, "skull", "trucks_maos",
     "cem elites abatidos. alguma mão vai sobrar."),
    ("fugitivo", "Fugitivo", "Vença um chefe no Deadline sem cair do skate nenhuma vez. Libera a Algema.", "chefe_sem_cair_no_deadline", 1, "hourglass",
     "trucks_algema", "um chefe, no Deadline, sem cair nenhuma vez. só assim ela abre."),
    ("fora_de_orbita", "Fora de Órbita", "Fique 8 segundos no ar num combo só. Libera as rodas Planeta.", "ar_num_combo", 8, "arrow_rotate", "rodas_planeta",
     "oito segundos no ar no mesmo combo. pode ser em pedaços."),
    ("todos_os_sabores", "Todos os Sabores", "Vença as 5 pistas bônus. Libera a Glub Efervescente.", "bonus_diferentes", 5, "campfire", "rodas_efervescente",
     "uma pastilha em cada pista bônus. são cinco."),
    ("olho_vivo", "Olho Vivo", "Faça 10 desvios perfeitos numa fase. Libera as rodas Olho.", "desvios_numa_fase", 10, "shield", "rodas_olho",
     "dez desvios perfeitos na mesma fase. ele tá contando."),
]


def extras(pid):
    return EXTRAS.get(pid, {})
