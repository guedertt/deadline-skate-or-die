"""
Dados da v4 do DEADLINE: SKATE OR DIE: poderes de rua, poderes exclusivos, fusões,
movimentos exclusivos dos personagens, shapes de personagem e as conquistas que os liberam.
Também acrescenta passiva/exclusivo/poder aos arquivos de personagem (sem apagar o resto).

Uso (a partir da pasta bode/):
    python ferramentas/gerar_dados_v4.py

Só escreve os arquivos listados aqui (não limpa pastas), então pode rodar de novo à vontade.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_dados import POSES, RAIZ, SN, Cor, V3, PI, escrever_tres, frase, marcos  # noqa: E402
from pecas_do_skate import DESAFIOS, NOVAS, extras  # noqa: E402
from fitas_e_efeitos import campos as da_fita  # noqa: E402

SCRIPT_MELHORIA = "res://scripts/progressao/dados_da_melhoria.gd"
SCRIPT_MANOBRA = "res://scripts/manobras/dados_da_manobra.gd"
SCRIPT_GOLPE = "res://scripts/combate/dados_do_golpe.gd"
SCRIPT_COMPONENTE = "res://scripts/skate/dados_do_componente.gd"
SCRIPT_CONQUISTA = "res://scripts/progressao/dados_da_conquista.gd"
HABILIDADE = 4

# ---------------------------------------------------------------------------
# PODERES: (habilidade, nome, raridade, peso, ícone, fases, fases_destaque, descrição)
# Fases: 0 Pista Velha, 1 Pizzaria 24h, 2 Metrô Linha Final, 3 Glub Park, 4 Usina Nuclear, 5 Marco Zero.
# ---------------------------------------------------------------------------
PODERES = [
    ("trilha_de_gasolina", "Trilha de Gasolina", 2, 0.9, "fire", [1, 2, 4, 5], [2],
     "O tanque vaza: no skate você deixa poças de gasolina, e cada manobra põe fogo nelas."),
    ("boombox", "Boombox Pirata", 2, 0.9, "exploding", [0, 1, 2, 3, 5], [1, 3],
     "Larga uma boombox no chão: cada batida do grave empurra e machuca quem estiver perto."),
    ("corrente", "Corrente com Cadeado", 1, 1.0, "extra_corrente", [0, 1, 2, 3, 4, 5], [2],
     "Zumbi chegou perto? A corrente com cadeado gira em volta e manda ele embora."),
    ("latas_bomba", "Latas-Bomba", 1, 1.0, "exploding", [0, 1, 2, 3, 5], [1],
     "Latas de spray viram granadas caseiras: você arremessa no zumbi mais perto."),
    ("spray_toxico", "Spray Tóxico", 2, 0.9, "extra_gota", [1, 2, 3, 4, 5], [1],
     "Em manual ou grind você solta uma nuvem tóxica que corrói quem passar nela."),
    ("corrimao_eletrico", "Corrimão Elétrico", 2, 0.9, "extra_raio", [2, 3, 4, 5], [3, 4],
     "Gambiarra na fiação: no grind, raios pulam do trilho para os zumbis em volta."),
    ("cachorro_punk", "Cachorro Punk", 2, 0.9, "pawn_right", [0, 1, 4, 5], [0],
     "Um vira-lata de coleira de spike te segue e morde qualquer zumbi que aparecer."),
    ("rojao", "Rojão no Ollie", 1, 1.0, "flag_triangle", [0, 1, 2, 3, 4, 5], [0],
     "Todo ollie solta um rojão teleguiado no zumbi mais perto."),
    ("shape_bumerangue", "Shape-Bumerangue", 1, 1.0, "extra_skate", [0, 1, 2, 3, 4, 5], [0],
     "A pé, você arremessa o shape como bumerangue: acerta na ida e na volta."),
    ("camera_lenta", "Câmera Lenta", 3, 0.7, "hourglass", [4, 5], [5],
     "Combo de 5 ou mais: o mundo desacelera e as manobras machucam mais. Vídeo de skate dos anos 90."),
    ("clone_fantasma", "Clone Fantasma", 3, 0.7, "flip_head", [2, 3, 4, 5], [4],
     "Um eco fantasma seu repete cada manobra logo depois, no mesmo lugar."),
]

EXCLUSIVOS = [
    ("berro_do_bode", "Berro do Bode", "bode", "suit_clubs",
     "Exclusivo do Bode: um BÉÉÉ tão alto que empurra a horda e deixa todo mundo tonto."),
    ("marmitas_bomba", "Marmitas-Bomba", "corre", "pouch",
     "Exclusivo do Corre: em alta velocidade, larga marmitas para trás que explodem na cara da horda."),
    ("pioes", "Piões", "fominha", "arrow_clockwise",
     "Exclusivo do Fominha: a cada 4 batidas da música sai um pião que ricocheteia de zumbi em zumbi."),
    ("microfonia", "Microfonia", "marrom", "spinner",
     "Exclusivo da Marrom: o amplificador nas costas solta anéis de microfonia (dobra a pé)."),
    ("ratazanas", "Ratazanas", "rata", "pawns",
     "Exclusivo da Rata: as ratazanas do esgoto saem correndo e mordem os zumbis."),
    ("chuva_de_tijolos", "Chuva de Tijolos", "tijolo", "structure_wall",
     "Exclusivo do Tijolo: tijolos caem do céu na cabeça dos zumbis por perto."),
]

FUSOES = [
    ("inferno_de_rojao", "Inferno de Rojão", ["poder_trilha_de_gasolina", "poder_rojao"], "fire",
     "FUSÃO de Trilha de Gasolina + Rojão no Ollie: dois rojões por ollie e cada explosão vira um lago de fogo."),
    ("show_de_alta_tensao", "Show de Alta Tensão", ["poder_boombox", "poder_corrimao_eletrico"], "extra_raio",
     "FUSÃO de Boombox + Corrimão Elétrico: cada batida do grave solta raios em cadeia."),
    ("matilha_fantasma", "Matilha Fantasma", ["poder_cachorro_punk", "poder_clone_fantasma"], "pawns",
     "FUSÃO de Cachorro Punk + Clone Fantasma: três cães fantasmas mordem mais forte."),
    ("shape_acorrentado", "Shape Acorrentado", ["poder_corrente", "poder_shape_bumerangue"], "extra_corrente",
     "FUSÃO de Corrente + Shape-Bumerangue: um shape preso na corrente gira em volta de você sem parar."),
    ("nuvem_quimica", "Nuvem Química", ["poder_spray_toxico", "poder_latas_bomba"], "extra_gota",
     "FUSÃO de Spray Tóxico + Latas-Bomba: as latas explodem em nuvens tóxicas e o spray fica enorme."),
]


def gerar_poderes():
    for hab, nome, rar, peso, icone, fases, destaque, desc in PODERES:
        escrever_tres("dados/melhorias/poder_%s.tres" % hab, "DadosDaMelhoria", SCRIPT_MELHORIA, {
            "id": SN("poder_" + hab), "nome": nome, "descricao": desc, "categoria": HABILIDADE,
            "raridade": rar, "nivel_maximo": 5, "efeitos": {}, "habilidade": hab, "icone": icone,
            "peso": float(peso), "fases": PI(fases), "fases_destaque": PI(destaque), "marcos": marcos("poder_" + hab),
            "frase": frase("poder_" + hab),
        })
    for hab, nome, personagem, icone, desc in EXCLUSIVOS:
        escrever_tres("dados/melhorias/poder_%s.tres" % hab, "DadosDaMelhoria", SCRIPT_MELHORIA, {
            "id": SN("poder_" + hab), "nome": nome, "descricao": desc, "categoria": HABILIDADE,
            "raridade": 2, "nivel_maximo": 5, "efeitos": {}, "habilidade": hab, "icone": icone,
            "peso": 1.0, "personagem": SN(personagem), "marcos": marcos("poder_" + hab),
            "frase": frase("poder_" + hab),
        })
    for hab, nome, partes, icone, desc in FUSOES:
        escrever_tres("dados/melhorias/fusao_%s.tres" % hab, "DadosDaMelhoria", SCRIPT_MELHORIA, {
            "id": SN("fusao_" + hab), "nome": nome, "descricao": desc, "categoria": HABILIDADE,
            "raridade": 3, "nivel_maximo": 1, "efeitos": {}, "habilidade": hab, "icone": icone,
            "peso": 1.0, "evolucao_de": partes, "frase": frase("fusao_" + hab),
        })


# ---------------------------------------------------------------------------
# MOVIMENTOS EXCLUSIVOS
# ---------------------------------------------------------------------------
def gerar_exclusivos():
    escrever_tres("dados/golpes/chifrada.tres", "DadosDoGolpe", SCRIPT_GOLPE, {
        "id": SN("chifrada"), "nome": "Chifrada",
        "descricao": "→ → SOCO: exclusivo do Bode. Abaixa a cabeça e atropela no peito, jogando longe.",
        "sequencia": ["D", "D", "S"], "dano": 2.6, "alcance": 3.0, "em_area": False, "repulsao": 15.0,
        "lancamento": 1.4, "atordoamento": 0.8, "impulso": 9.5, "duracao": 0.6, "momento_impacto": 0.42,
        "clipe": SN("investida"), "velocidade_clipe": 1.1, "pose": "", "com_shape": False, "classe": 3,
        "pontos": 300, "inicial": False, "personagem": SN("bode"), **da_fita("chifrada", Cor),
    })
    escrever_tres("dados/golpes/mosh.tres", "DadosDoGolpe", SCRIPT_GOLPE, {
        "id": SN("mosh"), "nome": "Mosh",
        "descricao": "↑ ↓ CHUTE: exclusivo da Marrom. Pula na roda e cai com tudo: todo mundo em volta fica tonto.",
        "sequencia": ["C", "B", "K"], "dano": 2.2, "alcance": 3.4, "em_area": True, "repulsao": 9.0,
        "lancamento": 2.5, "atordoamento": 1.3, "impulso": 3.0, "duracao": 0.75, "momento_impacto": 0.55,
        "clipe": SN("salto_aterrissar"), "velocidade_clipe": 1.7, "pose": "", "com_shape": False, "classe": 4,
        "pontos": 400, "inicial": False, "personagem": SN("marrom"), **da_fita("mosh", Cor),
    })
    escrever_tres("dados/golpes/tijolada.tres", "DadosDoGolpe", SCRIPT_GOLPE, {
        "id": SN("tijolada"), "nome": "Tijolada",
        "descricao": "↓ ↓ SOCO: exclusivo do Tijolo. Soca o chão e a onda derruba quem estiver em volta.",
        "sequencia": ["B", "B", "S"], "dano": 3.0, "alcance": 3.6, "em_area": True, "repulsao": 12.0,
        "lancamento": 1.0, "atordoamento": 1.0, "impulso": 0.0, "duracao": 0.8, "momento_impacto": 0.5,
        "clipe": SN("golpe_amplo"), "velocidade_clipe": 1.6, "pose": "", "com_shape": False, "classe": 4,
        "pontos": 400, "inicial": False, "personagem": SN("tijolo"), **da_fita("tijolada", Cor),
    })
    escrever_tres("dados/manobras/entrega_540.tres", "DadosDaManobra", SCRIPT_MANOBRA, {
        "id": SN("entrega_540"), "nome": "Entrega 540",
        "descricao": "Exclusiva do Corre: 540 com a bag térmica girando junto. Família GIRO, empurra muito.",
        "classe": 4, "tipo": 1, "sequencia": ["D", "D", "G"], "janela_entrada": 0.42, "tempo_maximo": 1.4,
        "duracao": 0.6, "pontos": 900, "multiplicador_dano": 1.15, "rotacao_corpo": 540.0, "pose": "", "som": "manobra", "desbloqueada_inicialmente": False,
        "personagem": SN("corre"),
        **POSES["entrega_540"], **da_fita("entrega_540", Cor),
    })
    escrever_tres("dados/manobras/piao_540.tres", "DadosDaManobra", SCRIPT_MANOBRA, {
        "id": SN("piao_540"), "nome": "Pião 540",
        "descricao": "Exclusiva do Fominha: volta e meia fechado que nem pião, braço colado e um pé só no shape. Família GIRO.",
        "classe": 4, "tipo": 1, "sequencia": ["B", "C", "G"], "janela_entrada": 0.42, "tempo_maximo": 1.4,
        "duracao": 0.6, "pontos": 900, "multiplicador_dano": 1.15, "rotacao_corpo": 540.0, "pose": "", "som": "manobra", "desbloqueada_inicialmente": False,
        "personagem": SN("fominha"),
        **POSES["piao_540"], **da_fita("piao_540", Cor),
    })
    escrever_tres("dados/manobras/rata_flip.tres", "DadosDaManobra", SCRIPT_MANOBRA, {
        "id": SN("rata_flip"), "nome": "Rata Flip",
        "descricao": "Exclusiva da Rata: duplo flip com meio giro do shape, limpo e certeiro. Família FLIP.",
        "classe": 4, "tipo": 1, "sequencia": ["D", "E", "F"], "janela_entrada": 0.42, "tempo_maximo": 1.4,
        "duracao": 0.6, "pontos": 1000, "multiplicador_dano": 1.2, "rotacao_prancha": V3((720.0, 180.0, 0.0)),
        "rotacao_corpo": 0.0, "pose": "", "som": "manobra", "desbloqueada_inicialmente": False,
        "personagem": SN("rata"),
        **POSES["rata_flip"], **da_fita("rata_flip", Cor),
    })


# ---------------------------------------------------------------------------
# SHAPES DE PERSONAGEM (comum + versão dourada) e as conquistas que os liberam
# ---------------------------------------------------------------------------
SHAPES = [
    # personagem, id, nome, estampa, cor1, cor2, atributos
    ("bode", "deck_chifrudo", "Shape Chifrudo", "chifres", (0.28, 0.12, 0.08), (0.95, 0.9, 0.8),
     {"manuseio": 0.1, "vida_maxima": 15.0}),
    ("corre", "deck_entrega", "Shape da Entrega", "entrega", (0.95, 0.45, 0.1), (0.15, 0.12, 0.1),
     {"velocidade_maxima": 0.06, "raio_coleta": 0.2}),
    ("fominha", "deck_recreio", "Shape Recreio", "amarelinha", (0.30, 0.34, 0.40), (0.98, 0.95, 0.86),
     {"manuseio": 0.1, "controle_aereo": 0.06}),
    ("marrom", "deck_hardcore", "Shape Hardcore", "anarquia", (0.1, 0.1, 0.1), (0.9, 0.15, 0.2),
     {"dano_a_pe": 0.12, "mult_dano": 0.04}),
    ("rata", "deck_rataria", "Shape da Rataria", "rato", (0.3, 0.9, 0.8), (0.12, 0.1, 0.14),
     {"manuseio": 0.15, "janela_combo": 0.15}),
    ("tijolo", "deck_alvenaria", "Shape de Alvenaria", "tijolos", (0.62, 0.28, 0.18), (0.88, 0.84, 0.78),
     {"vida_maxima": 25.0, "reducao_dano": 0.04}),
]

CONQUISTAS = [
    # personagem, id, nome, descrição, estatística, meta, ícone, recompensa
    ("bode", "cabra_da_peste", "Cabra da Peste", "Conclua 5 fases com o Bode. Libera o Shape Chifrudo.",
     "fases_concluidas_bode", 5, "suit_clubs", "peca:deck_chifrudo"),
    ("bode", "teimoso_que_nem_bode", "Teimoso que Nem Bode", "Se segure 40 vezes com a Teimosia do Bode. Libera o Shape Chifrudo Dourado.",
     "teimosias_bode", 40, "crown_b", "peca:deck_chifrudo_ouro"),
    ("corre", "entrega_no_prazo", "Entrega no Prazo", "Pegue 1.500 latinhas com o Corre. Libera o Shape da Entrega.",
     "latinhas_corre", 1500, "pouch", "peca:deck_entrega"),
    ("corre", "motoboy_do_apocalipse", "Motoboy do Apocalipse", "Conclua 10 fases com o Corre. Libera o Shape da Entrega Dourado.",
     "fases_concluidas_corre", 10, "crown_b", "peca:deck_entrega_ouro"),
    ("fominha", "no_compasso", "No Compasso", "Acerte 8 manobras seguidas na batida com o Fominha. Libera o Shape Recreio.",
     "ritmo_fominha", 8, "extra_corrente", "peca:deck_recreio"),
    ("fominha", "dono_do_recreio", "Dono do Recreio", "Conclua 10 fases com o Fominha. Libera o Shape Recreio Dourado.",
     "fases_concluidas_fominha", 10, "crown_b", "peca:deck_recreio_ouro"),
    ("marrom", "roda_punk", "Roda Punk", "Derrube 300 zumbis a pé com a Marrom. Libera o Shape Hardcore.",
     "abates_a_pe_marrom", 300, "hand", "peca:deck_hardcore"),
    ("marrom", "sem_chefe_sem_patrao", "Sem Chefe, Sem Patrão", "Derrote 5 chefes com a Marrom. Libera o Shape Hardcore Dourado.",
     "chefes_marrom", 5, "crown_b", "peca:deck_hardcore_ouro"),
    ("rata", "rata_de_pista", "Rata de Pista", "Faça um combo de 12 manobras com a Rata. Libera o Shape da Rataria.",
     "melhor_combo_rata", 12, "extra_corrente", "peca:deck_rataria"),
    ("rata", "rainha_do_esgoto", "Rainha do Esgoto", "Faça um combo de 25 manobras com a Rata. Libera o Shape da Rataria Dourado.",
     "melhor_combo_rata", 25, "crown_b", "peca:deck_rataria_ouro"),
    ("tijolo", "parede_de_tijolo", "Parede de Tijolo", "Derrote 3 chefes com o Tijolo. Libera o Shape de Alvenaria.",
     "chefes_tijolo", 3, "structure_wall", "peca:deck_alvenaria"),
    ("tijolo", "obra_embargada", "Obra Embargada", "Conclua 10 fases com o Tijolo. Libera o Shape de Alvenaria Dourado.",
     "fases_concluidas_tijolo", 10, "crown_b", "peca:deck_alvenaria_ouro"),
    ("todos", "doze_de_ouro", "Doze de Ouro", "Ache as 12 latinhas douradas escondidas na cidade. Libera o Shape Glub Premiado.",
     "latinhas_douradas", 12, "crown_b", "peca:deck_glub"),
]


def gerar_shapes():
    for personagem, did, nome, estampa, c1, c2, atributos in SHAPES:
        base = {
            "id": SN(did), "nome": nome, "tipo": "deck", "preco": 0, "estrelas_necessarias": 0,
            "atributos": atributos, "cor_primaria": Cor(c1 + (1.0,)), "cor_secundaria": Cor(c2 + (1.0,)),
            "estampa": estampa, "formato": "popsicle", "brilho": False, "inicial": False,
            "descricao": "Shape do personagem: só sai por conquista.",
        }
        escrever_tres("dados/componentes/%s.tres" % did, "DadosDoComponente", SCRIPT_COMPONENTE, dict(base, **extras(did)))
        ouro = dict(base)
        ouro.update({
            "id": SN(did + "_ouro"), "nome": nome + " Dourado", "cor_primaria": Cor((0.95, 0.75, 0.2, 1.0)),
            "cor_secundaria": Cor(c1 + (1.0,)), "brilho": True,
            "atributos": {k: v * 1.5 for k, v in atributos.items()},
            "descricao": "Versão dourada do shape do personagem: só para quem fez por merecer.",
        })
        escrever_tres("dados/componentes/%s_ouro.tres" % did, "DadosDoComponente", SCRIPT_COMPONENTE, dict(ouro, **extras(did + "_ouro")))


    # O shape da promoção: vale para qualquer skatista e só sai com as 12 latinhas douradas do mapa.
    escrever_tres("dados/componentes/deck_glub.tres", "DadosDoComponente", SCRIPT_COMPONENTE, {
        "id": SN("deck_glub"), "nome": "Shape Glub Premiado", "tipo": "deck", "preco": 0, "estrelas_necessarias": 0,
        "atributos": {"velocidade_maxima": 0.05, "manuseio": 0.1, "raio_coleta": 0.25, "mult_dano": 0.05},
        "cor_primaria": Cor((0.96, 0.74, 0.16, 1.0)), "cor_secundaria": Cor((0.2, 0.62, 0.14, 1.0)),
        "estampa": "glub", "formato": "popsicle", "brilho": True, "inicial": False,
        "descricao": "Prêmio da promoção que ninguém ganhou: doze latinhas douradas, um shape.", **extras("deck_glub"),
    })


def gerar_pecas_novas():
    """Shapes, trucks, rodas e lixas da 6.1 (tabela em pecas_do_skate.py)."""
    dicas = {d[6]: d[7] for d in DESAFIOS}
    for nova in NOVAS:
        campos = {k: v for k, v in nova.items() if k not in ("cor1", "cor2")}
        campos["id"] = SN(nova["id"])
        campos["cor_primaria"] = Cor(nova["cor1"] + (1.0,))
        campos["cor_secundaria"] = Cor(nova["cor2"] + (1.0,))
        if nova["id"] in dicas:
            campos["dica"] = dicas[nova["id"]]
        escrever_tres("dados/componentes/%s.tres" % nova["id"], "DadosDoComponente", SCRIPT_COMPONENTE, campos)


def gerar_conquistas():
    for i, (_personagem, cid, nome, desc, estat, meta, icone, recompensa) in enumerate(CONQUISTAS):
        escrever_tres("dados/conquistas/%s.tres" % cid, "DadosDaConquista", SCRIPT_CONQUISTA, {
            "id": SN(cid), "nome": nome, "descricao": desc, "estatistica": estat, "meta": float(meta),
            "icone": icone, "recompensas": [recompensa], "ordem": 40 + i,
        })
    for i, (cid, nome, desc, estat, meta, icone, peca, _dica) in enumerate(DESAFIOS):
        escrever_tres("dados/conquistas/%s.tres" % cid, "DadosDaConquista", SCRIPT_CONQUISTA, {
            "id": SN(cid), "nome": nome, "descricao": desc, "estatistica": estat, "meta": float(meta),
            "icone": icone, "recompensas": ["peca:" + peca], "ordem": 60 + i,
        })


# ---------------------------------------------------------------------------
# PERSONAGENS: passiva, exclusivo e poder (edita só estes campos)
# ---------------------------------------------------------------------------
PERSONAGENS = {
    "bode": ("teimosia", "Teimosia", "A cada 25 s, a primeira queda vira um \"se segurou\": não cai e o combo continua.",
             "chifrada", "poder_berro_do_bode"),
    "corre": ("entrega_expressa", "Entrega Expressa", "Cada latinha pega dá +4% de velocidade por 4 s (acumula até 6 vezes).",
              "entrega_540", "poder_marmitas_bomba"),
    "fominha": ("no_ritmo", "No Ritmo", "Manobra que termina na batida vale +12% de dano e pontos, até +60%. Fora dela perde um degrau. O círculo no chão marca a hora.",
                "piao_540", "poder_pioes"),
    "marrom": ("pogo", "Pogo", "Golpes a pé em sequência batem cada vez mais forte: +10% por acerto, até +60%.",
               "mosh", "poder_microfonia"),
    "rata": ("variedade", "Variedade", "Cada manobra DIFERENTE no combo vale +6% de pontos e dano (até +60%). Repetir não soma.",
             "rata_flip", "poder_ratazanas"),
    "tijolo": ("muralha", "Muralha", "A pé leva 30% menos dano, e quem bate nele é empurrado para trás.",
               "tijolada", "poder_chuva_de_tijolos"),
}


def atualizar_personagens():
    for pid, (passiva, nome, desc, exclusivo, poder) in PERSONAGENS.items():
        caminho = os.path.join(RAIZ, "dados/personagens/%s.tres" % pid)
        with open(caminho, encoding="utf-8") as arquivo:
            texto = arquivo.read()
        texto = re.sub(r"^(passiva|nome_passiva|descricao_passiva|exclusivo|poder) = .*\n", "", texto, flags=re.M)
        extra = 'passiva = &"%s"\nnome_passiva = "%s"\ndescricao_passiva = "%s"\nexclusivo = &"%s"\npoder = &"%s"\n' % (
            passiva, nome, desc.replace('"', '\\"'), exclusivo, poder)
        texto = texto.rstrip("\n") + "\n" + extra
        with open(caminho, "w", encoding="utf-8", newline="\n") as arquivo:
            arquivo.write(texto)


if __name__ == "__main__":
    gerar_poderes()
    gerar_exclusivos()
    gerar_shapes()
    gerar_pecas_novas()
    gerar_conquistas()
    atualizar_personagens()
    print("Dados da v4 gerados.")
