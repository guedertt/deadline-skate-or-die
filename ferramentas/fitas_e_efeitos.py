"""
Como se consegue cada fita (manobra ou golpe), o efeito próprio de cada uma e o desenho que a deixa reconhecível
de longe. Usado por gerar_dados.py e gerar_dados_v4.py. Regras (o teste confere):
  - cada fita tem UMA forma: inicial, skatista, desafio, fita:<fase>, bonus:<pista>, chefe:<chefe> ou conquista:<id>;
  - Lendária só de chefe; Maldita só de conquista; cerca de 1 em 4 das outras sai de conquista;
  - o efeito fere no máximo 8% do que a própria manobra feriu (EfeitosProprios.LIMITE).
"""

# id: (forma, como se consegue, desafio)
# desafio: tipo "acertar" (qualquer uma de `com`, com combo mínimo), "mesmo_combo" (todas no combo), "seguidas" (uma logo
# depois da outra) ou "zumbis" (acertar `zumbis` ou mais de uma vez só); golpe usa a sequência no lugar do combo.
FITAS = {
    # Manobras
    "ollie": ("inicial", "", {}),
    "fifty_fifty": ("inicial", "", {}),
    "shove_it": ("desafio", "Acerte 10 Ollies.", dict(tipo="acertar", com=["ollie"], combo=1, meta=10)),
    "manual": ("desafio", "Ollie e Shove-it no mesmo combo.", dict(tipo="mesmo_combo", com=["ollie", "shove_it"], meta=6)),
    "nose_manual": ("desafio", "Manual com combo de 3 ou mais.", dict(tipo="acertar", com=["manual"], combo=3, meta=8)),
    "boneless": ("conquista:na_manha", "", {}),
    "kickflip": ("desafio", "Ollie com combo de 3 ou mais.", dict(tipo="acertar", com=["ollie"], combo=3, meta=15)),
    "heelflip": ("desafio", "Kickflip com combo de 3 ou mais.", dict(tipo="acertar", com=["kickflip"], combo=3, meta=15)),
    "pop_shove_it": ("desafio", "Shove-it que acerta 2 zumbis ou mais.", dict(tipo="zumbis", com=["shove_it"], zumbis=2, meta=8)),
    "frontside_shove_it": ("desafio", "Pop Shove-it com combo de 4 ou mais.", dict(tipo="acertar", com=["pop_shove_it"], combo=4, meta=8)),
    "ollie_180": ("conquista:combo_5", "", {}),
    "impossible": ("conquista:manobreira", "", {}),
    "varial_kickflip": ("desafio", "Kickflip logo depois de um Shove-it.", dict(tipo="seguidas", com=["shove_it", "kickflip"], meta=12)),
    "hardflip": ("desafio", "Kickflip e Pop Shove-it no mesmo combo.", dict(tipo="mesmo_combo", com=["kickflip", "pop_shove_it"], meta=10)),
    "kickflip_duplo": ("desafio", "Kickflip com combo de 8 ou mais.", dict(tipo="acertar", com=["kickflip"], combo=8, meta=20)),
    "boardslide": ("conquista:trilheiro", "", {}),
    "ollie_360": ("conquista:combo_20", "", {}),
    "heelflip_duplo": ("fita:pizzaria", "Na Pizzaria, no alto do telhado.", {}),
    "nosegrind": ("fita:metro", "No Metrô, no fim de uma linha de corrimão.", {}),
    "shove_it_360": ("fita:glub_park", "No Glub Park, no alto da torre dos tobogãs.", {}),
    "varial_heelflip": ("fita:marco_zero", "No Marco Zero, no que sobrou de um prédio.", {}),
    "smith_grind": ("bonus:corrimao_sem_fim", "Vença a pista bônus Corrimão Sem Fim.", {}),
    "tre_flip": ("bonus:show_de_manobras", "Vença a pista bônus Show de Manobras.", {}),
    "laser_flip": ("bonus:trilho_energizado", "Vença a pista bônus Trilho Energizado.", {}),
    "bigspin_flip": ("bonus:toboga_sem_fim", "Vença a pista bônus Tobogã Sem Fim.", {}),
    "inward_heelflip": ("conquista:especialista", "", {}),
    "bode_flip": ("chefe:rei_do_transito", "Derrube o Rei do Trânsito, na Pizzaria.", {}),
    "darkslide": ("chefe:mae_do_metro", "Derrube a Mãe do Metrô.", {}),
    "ghetto_bird": ("chefe:glubao", "Derrube o Glubão, no Glub Park.", {}),
    "kickflip_triplo": ("chefe:a_prensa", "Derrube a Prensa, na Usina.", {}),
    "apocalipse_900": ("chefe:pro_morto", "Derrube o Pro Morto, no Marco Zero.", {}),
    "entrega_540": ("skatista", "Só do Corre.", {}),
    "rata_flip": ("skatista", "Só da Rata.", {}),
    "piao_540": ("skatista", "Só do Fominha.", {}),
    "chifrada_do_capeta": ("conquista:chifre_quente", "", {}),
    "rei_dos_ratos": ("conquista:coroa_de_esgoto", "", {}),
    "embargo_total": ("conquista:alvara_vencido", "", {}),
    "entrega_final": ("conquista:cinco_estrelas", "", {}),
    "roda_infernal": ("conquista:ultima_musica", "", {}),
    "so_mais_uma": ("conquista:mae_ja_chamou", "", {}),
    "skate_or_die": ("conquista:pacto_com_o_asfalto", "", {}),
    # Golpes a pé
    "soco": ("inicial", "", {}),
    "direto": ("desafio", "Acerte 15 Socos.", dict(tipo="acertar", com=["soco"], combo=1, meta=15)),
    "chute": ("desafio", "Direto com 3 golpes seguidos ou mais.", dict(tipo="acertar", com=["direto"], combo=3, meta=10)),
    "rasteira": ("desafio", "Chute Frontal que acerta 2 zumbis ou mais.", dict(tipo="zumbis", com=["chute"], zumbis=2, meta=8)),
    "gancho": ("desafio", "Direto e Chute Frontal na mesma sequência.", dict(tipo="mesmo_combo", com=["direto", "chute"], meta=10)),
    "investida": ("desafio", "Gancho e Rasteira na mesma sequência.", dict(tipo="mesmo_combo", com=["gancho", "rasteira"], meta=6)),
    "shape_na_cara": ("desafio", "Ombrada que acerta 2 zumbis ou mais.", dict(tipo="zumbis", com=["investida"], zumbis=2, meta=6)),
    "voadora": ("fita:pista_velha", "Na Pista Velha, em cima de um telhado.", {}),
    "giratorio": ("fita:usina", "Na Usina, na beira do telhado mais alto.", {}),
    "sequencia_da_quebrada": ("bonus:revanche_do_rei", "Vença a pista bônus Revanche do Rei.", {}),
    "pisao": ("chefe:zelador", "Derrube o Zelador, na Pista Velha.", {}),
    "chifrada": ("skatista", "Só do Bode.", {}),
    "mosh": ("skatista", "Só da Marrom.", {}),
    "tijolada": ("skatista", "Só do Tijolo.", {}),
}

# id: (frase da ficha, ações, desenho da onda, cor, rastro)
# ação: [nome, parâmetros]; "dano" é a fração do dano da manobra. Ver EfeitosProprios.
# rastro: fio, grosso, duplo, pontilhado ou onda.
EFEITOS = {
    "ollie": ("Afasta um tiquinho quem está colado.", [["empurra", dict(raio=1.9, forca=3.0)]], "anel", "f2efe0", "fio"),
    "fifty_fifty": ("As faíscas do truck pegam o zumbi mais perto.", [["raio", dict(saltos=1, alcance=5.0, dano=0.07)]], "trilhos", "ffb43c", "duplo"),
    "shove_it": ("O shape varre: quem está em volta sai girando.", [["roda", dict(raio=2.6, forca=4.0)]], "meia_lua", "58b7ff", "fio"),
    "manual": ("Rola mais solto: um empurrãozinho de velocidade.", [["embalo", dict(ganho=0.5)]], "serra", "8cf25a", "fio"),
    "nose_manual": ("Quem está na frente fica lerdo por um instante.", [["frente_lenta", dict(raio=4.0, fator=0.5, tempo=0.8)]], "seta", "8cf25a", "pontilhado"),
    "boneless": ("O pé no chão levanta o zumbi mais perto.", [["levanta", dict(n=1, raio=4.0, forca=5.0)]], "ferradura", "ff9a3c", "grosso"),
    "kickflip": ("Uma faísca pula para mais um zumbi.", [["raio", dict(saltos=1, alcance=6.0, dano=0.08)]], "raio", "ffe14a", "fio"),
    "heelflip": ("O calcanhar empurra quem está na frente.", [["frente", dict(raio=5.0, forca=7.0)]], "seta", "ffc21f", "fio"),
    "impossible": ("Enrola o skate e prende um zumbi por 0,5 s.", [["prende", dict(n=1, raio=5.0, tempo=0.5)]], "espiral", "ff8a1f", "onda"),
    "pop_shove_it": ("Deixa três zumbis lerdos por 1 s.", [["devagar", dict(n=3, raio=4.5, fator=0.55, tempo=1.0)]], "meia_lua", "3f8cff", "duplo"),
    "frontside_shove_it": ("Puxa o zumbi mais longe para dentro da onda.", [["pesca", dict(n=1, raio=8.0, forca=9.0)]], "ferradura", "3f8cff", "fio"),
    "ollie_180": ("De costas para o perigo: 0,25 s sem levar dano.", [["protege", dict(tempo=0.25)]], "leque", "6fd0ff", "fio"),
    "varial_kickflip": ("Puxa os zumbis um pouco para o meio.", [["puxa", dict(raio=5.0, forca=5.0)]], "xis", "ffe14a", "onda"),
    "varial_heelflip": ("Abre caminho: joga os da frente para os lados.", [["abre", dict(raio=5.5, forca=7.0)]], "xis", "ff9f1f", "onda"),
    "hardflip": ("Atravessa o primeiro zumbi e acerta o de trás.", [["atravessa", dict(alcance=6.0, dano=0.08)]], "raio", "ff7a1f", "grosso"),
    "kickflip_duplo": ("Bate de novo no mesmo zumbi.", [["repete", dict(vezes=1, intervalo=0.16, dano=0.08)]], "duplo", "ffe14a", "duplo"),
    "heelflip_duplo": ("Os dois calcanhares riscam uma linha na frente.", [["linha", dict(alcance=6.0, dano=0.05)]], "duplo", "ffb01f", "duplo"),
    "ollie_360": ("O vento do giro leva todo mundo de lado.", [["roda", dict(raio=5.5, forca=7.0)]], "espiral", "6fd0ff", "grosso"),
    "shove_it_360": ("A onda volta: bate fraquinho outra vez.", [["eco", dict(vezes=1, atraso=0.4, raio=5.0, dano=0.06)]], "duplo", "3f8cff", "pontilhado"),
    "boardslide": ("A barriga do shape varre os dois lados do trilho.", [["abre", dict(raio=4.0, forca=5.0)]], "serra", "ff4a3c", "grosso"),
    "nosegrind": ("O nariz abre o trilho: empurra quem está na frente.", [["frente", dict(raio=6.0, forca=6.0)]], "trilhos", "ff6a4a", "pontilhado"),
    "smith_grind": ("O truck torto risca e deixa lerdo quem está perto.", [["devagar", dict(n=6, raio=4.5, fator=0.45, tempo=1.2)]], "ziguezague", "ff3c2a", "duplo"),
    "tre_flip": ("Segura o combo: +0,6 s para emendar a próxima.", [["combo", dict(tempo=0.6)]], "flor", "ffe14a", "onda"),
    "laser_flip": ("Um risco reto corta quem estiver na linha.", [["linha", dict(alcance=11.0, dano=0.06)]], "cruz", "ff2ad0", "grosso"),
    "bigspin_flip": ("O giro largo deixa três zumbis zonzos.", [["prende", dict(n=3, raio=5.0, tempo=0.4)], ["roda", dict(raio=4.0, forca=3.0)]], "flor", "ff9f1f", "grosso"),
    "inward_heelflip": ("Vira para dentro: puxa três que estavam longe.", [["pesca", dict(n=3, raio=9.0, forca=8.0)]], "estrela", "ffb01f", "onda"),
    "entrega_540": ("Às vezes cai uma latinha da bag.", [["latinha", dict(chance=0.08)]], "quadrado", "ff8a1f", "grosso"),
    "rata_flip": ("Limpo: devolve um quarto de uma derrapada.", [["derrapada", dict(fracao=0.25)]], "triangulo", "35e0c8", "duplo"),
    "piao_540": ("Zumbi que encosta no pião sai rodando.", [["roda", dict(raio=4.5, forca=5.0)]], "espiral", "ffcc1a", "onda"),
    "bode_flip": ("Chifre no chão: joga cinco zumbis para cima.", [["levanta", dict(n=5, raio=6.0, forca=6.0)]], "coroa", "ff5a1f", "grosso"),
    "darkslide": ("De cabeça para baixo: suga quem está em volta do trilho.", [["puxa", dict(raio=6.5, forca=6.0)]], "ziguezague", "9a5cff", "grosso"),
    "ghetto_bird": ("A sombra do pássaro bate meio segundo depois.", [["eco", dict(vezes=1, atraso=0.5, raio=8.0, dano=0.08)]], "estrela", "5cc8ff", "pontilhado"),
    "kickflip_triplo": ("Bate mais duas vezes no mesmo zumbi.", [["repete", dict(vezes=2, intervalo=0.14, dano=0.04)]], "triangulo", "ffe14a", "pontilhado"),
    "apocalipse_900": ("O chão fica em brasa por 1,5 s.", [["eco", dict(vezes=3, atraso=0.5, raio=6.0, dano=0.027)]], "coroa", "ff2a2a", "onda"),
    "chifrada_do_capeta": ("Rasga uma linha de fogo na frente.", [["linha", dict(alcance=14.0, dano=0.05)]], "coroa", "ffb01f", "duplo"),
    "rei_dos_ratos": ("Quatro mordidas saem correndo pela horda.", [["raio", dict(saltos=4, alcance=9.0, dano=0.02)]], "estrela", "35e0c8", "pontilhado"),
    "embargo_total": ("Obra parada: oito zumbis travam por 0,8 s.", [["prende", dict(n=8, raio=8.0, tempo=0.8)]], "quadrado", "ffd21f", "duplo"),
    "entrega_final": ("Prazo esticado: +1 s de combo.", [["combo", dict(tempo=1.0)]], "leque", "ff8a1f", "duplo"),
    "roda_infernal": ("A roda gira e fecha: todo mundo para o meio.", [["roda", dict(raio=7.0, forca=6.0)], ["puxa", dict(raio=7.0, forca=5.0)]], "espiral", "ff2a4a", "duplo"),
    "so_mais_uma": ("Mais uma: o giro bate de novo.", [["eco", dict(vezes=1, atraso=0.6, raio=8.0, dano=0.08)]], "espiral", "ffcc1a", "grosso"),
    "skate_or_die": ("Meio segundo em que nada te acerta.", [["protege", dict(tempo=0.5)]], "cruz", "f2efe0", "grosso"),
    # Golpes a pé
    "soco": ("Quem leva fica lerdo por meio segundo.", [["devagar", dict(n=1, raio=2.6, fator=0.6, tempo=0.5)]], "anel", "ffe14a", "fio"),
    "direto": ("O tranco passa para o zumbi de trás.", [["atravessa", dict(alcance=3.5, dano=0.08)]], "seta", "ffe14a", "fio"),
    "chute": ("O chutado vira boliche: esbarra em mais dois.", [["raio", dict(saltos=2, alcance=3.5, dano=0.04)]], "seta", "ff9f1f", "fio"),
    "gancho": ("O zumbi cai e a queda bate em quem está embaixo.", [["eco", dict(vezes=1, atraso=0.7, raio=2.2, dano=0.08)]], "triangulo", "6fd0ff", "fio"),
    "rasteira": ("Quem levanta, levanta devagar.", [["devagar", dict(n=8, raio=3.0, fator=0.5, tempo=2.5)]], "meia_lua", "8cf25a", "fio"),
    "voadora": ("Passa reto: pega quem vem atrás na linha.", [["linha", dict(alcance=5.0, dano=0.05)]], "raio", "6fd0ff", "fio"),
    "investida": ("O ombro abre a horda no meio.", [["abre", dict(raio=4.0, forca=8.0)]], "leque", "ff7a1f", "fio"),
    "giratorio": ("O vento da perna leva todo mundo de lado.", [["roda", dict(raio=4.0, forca=6.0)]], "espiral", "ff5a4a", "fio"),
    "shape_na_cara": ("Estrelinhas: o acertado trava por 0,6 s.", [["prende", dict(n=1, raio=3.0, tempo=0.6)]], "estrela", "ffe14a", "fio"),
    "sequencia_da_quebrada": ("Lava a alma: cura 1% da vida.", [["cura", dict(fracao=0.01)]], "flor", "8cf25a", "fio"),
    "pisao": ("A cratera treme mais uma vez.", [["eco", dict(vezes=1, atraso=0.45, raio=5.0, dano=0.08)]], "ziguezague", "c08a5a", "fio"),
    "chifrada": ("O chifre levanta mais um do lado.", [["levanta", dict(n=2, raio=3.5, forca=4.5)]], "coroa", "f2efe0", "fio"),
    "mosh": ("A roda puxa mais gente para dentro.", [["puxa", dict(raio=6.0, forca=7.0)]], "ferradura", "ff2a4a", "fio"),
    "tijolada": ("Poeira de obra: arde três vezes.", [["eco", dict(vezes=3, atraso=0.4, raio=3.6, dano=0.026)]], "quadrado", "c8643c", "fio"),
}


def campos(mid, Cor):
    """Campos da fita para o .tres da manobra ou do golpe (`Cor` é a classe de gerar_dados)."""
    forma, como, desafio = FITAS[mid]
    frase, acoes, desenho, cor, rastro = EFEITOS[mid]
    rgb = tuple(int(cor[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
    return {
        "forma": forma, "como": como, "desafio": desafio, "efeito_texto": frase,
        "efeitos": [dict(acao=nome, **valores) for nome, valores in acoes],
        "desenho": desenho, "cor_propria": Cor(tuple(round(c, 3) for c in rgb)), "rastro": rastro,
    }
