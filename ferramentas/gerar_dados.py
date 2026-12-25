"""
Gerador dos arquivos de dados (.tres) do DEADLINE: SKATE OR DIE.

Uso (a partir da pasta bode/):
    python ferramentas/gerar_dados.py

ATENÇÃO: sobrescreve os arquivos em dados/. Depois de gerados, os .tres podem ser
editados diretamente no editor do Godot (inspetor). Use este script apenas para
recriar a base de dados do zero.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from poses_das_manobras import poses  # noqa: E402
from pecas_do_skate import PRECOS, extras  # noqa: E402
import fitas_e_efeitos  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# ---------------------------------------------------------------------------
# Serialização no formato de texto de recursos do Godot 4
# ---------------------------------------------------------------------------
class SN(str):
    """StringName."""


class Cor(tuple):
    pass


class V3(tuple):
    pass


class V2(tuple):
    pass


class V2L(list):
    """PackedVector2Array."""


class PF(list):
    """PackedFloat32Array."""


class PI(list):
    """PackedInt32Array."""


def fmt(valor):
    if isinstance(valor, bool):
        return "true" if valor else "false"
    if isinstance(valor, SN):
        return '&"%s"' % valor
    if isinstance(valor, str):
        return '"%s"' % valor.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
    if isinstance(valor, int):
        return str(valor)
    if isinstance(valor, float):
        texto = repr(round(valor, 4))
        return texto
    if isinstance(valor, Cor):
        r, g, b = valor[:3]
        a = valor[3] if len(valor) > 3 else 1.0
        return "Color(%s, %s, %s, %s)" % (fmt(float(r)), fmt(float(g)), fmt(float(b)), fmt(float(a)))
    if isinstance(valor, V3):
        return "Vector3(%s, %s, %s)" % tuple(fmt(float(x)) for x in valor)
    if isinstance(valor, V2):
        return "Vector2(%s, %s)" % tuple(fmt(float(x)) for x in valor)
    if isinstance(valor, V2L):
        return "PackedVector2Array(%s)" % ", ".join("%s, %s" % (fmt(float(x)), fmt(float(y))) for x, y in valor)
    if isinstance(valor, PF):
        return "PackedFloat32Array(%s)" % ", ".join(fmt(float(x)) for x in valor)
    if isinstance(valor, PI):
        return "PackedInt32Array(%s)" % ", ".join(str(int(x)) for x in valor)
    if isinstance(valor, list) and valor and all(isinstance(x, dict) for x in valor):
        return "Array[Dictionary]([%s])" % ", ".join(fmt(x) for x in valor)
    if isinstance(valor, list):
        return "PackedStringArray(%s)" % ", ".join(fmt(str(x)) for x in valor)
    if isinstance(valor, dict):
        if not valor:
            return "{}"
        itens = ", ".join('"%s": %s' % (k, fmt(v)) for k, v in valor.items())
        return "{%s}" % itens
    raise TypeError("Tipo não suportado: %r" % (valor,))


def escrever_tres(caminho_relativo, classe, script, campos):
    caminho = os.path.join(RAIZ, caminho_relativo)
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    linhas = [
        '[gd_resource type="Resource" script_class="%s" format=3]' % classe,
        "",
        '[ext_resource type="Script" path="%s" id="1"]' % script,
        "",
        "[resource]",
        'script = ExtResource("1")',
    ]
    for chave, valor in campos.items():
        linhas.append("%s = %s" % (chave, fmt(valor)))
    with open(caminho, "w", encoding="utf-8", newline="\n") as arquivo:
        arquivo.write("\n".join(linhas) + "\n")


def marcos(melhoria):
    """Marcos (nível 3 e máximo) de uma melhoria: ferramentas/marcos_das_melhorias.json."""
    with open(os.path.join(RAIZ, "ferramentas", "marcos_das_melhorias.json"), encoding="utf-8") as arquivo:
        return json.load(arquivo).get(melhoria, [])


def frase(melhoria):
    """A frase da carta (até 60 letras): ferramentas/frases_das_cartas.json."""
    with open(os.path.join(RAIZ, "ferramentas", "frases_das_cartas.json"), encoding="utf-8") as arquivo:
        texto = json.load(arquivo)[melhoria]
    assert len(texto) <= 60, "%s: frase com %d letras" % (melhoria, len(texto))
    return texto


def limpar_pasta(pasta):
    caminho = os.path.join(RAIZ, pasta)
    os.makedirs(caminho, exist_ok=True)
    for nome in os.listdir(caminho):
        if nome.endswith(".tres"):
            os.remove(os.path.join(caminho, nome))


# ---------------------------------------------------------------------------
# MANOBRAS
# tipo: 0 OLLIE, 1 AEREA, 2 SOLO, 3 GRIND
# ---------------------------------------------------------------------------
MANOBRAS = [
    # id, nome, classe, tipo, sequencia, duracao, pontos, rot_prancha, rot_corpo, pose, liberada, descricao
    ("ollie", "Ollie", 1, 0, ["P"], 0.0, 50, (0, 0, 0), 0, "", True,
     "O pulo que começou tudo. Bata o tail e suba. Cada ollie solta um pequeno impacto."),
    ("boneless", "Boneless", 1, 1, ["F"], 0.28, 70, (0, 0, 0), 0, "pegada", True,
     "Segura o shape com a mão e pula com o pé de trás. Simples e estiloso."),
    ("shove_it", "Shove-it", 1, 1, ["G"], 0.30, 80, (0, 180, 0), 0, "", True,
     "O shape gira 180° embaixo dos pés, sem pop."),
    ("manual", "Manual", 1, 2, ["R"], 0.0, 100, (0, 0, 0), 0, "", True,
     "Equilibre nas rodas de trás. Mantém o combo vivo no chão. Equilibre com ↑ e ↓."),
    ("nose_manual", "Nose Manual", 1, 2, ["C", "R"], 0.0, 120, (0, 0, 0), 0, "", True,
     "Manual nas rodas da frente. Mais difícil, mais pontos."),
    ("kickflip", "Kickflip", 2, 1, ["E", "F"], 0.38, 200, (360, 0, 0), 0, "", True,
     "O clássico: o shape gira uma volta completa no eixo longo."),
    ("heelflip", "Heelflip", 2, 1, ["D", "F"], 0.38, 200, (-360, 0, 0), 0, "", True,
     "Flip com o calcanhar, girando para o lado oposto do kickflip."),
    ("pop_shove_it", "Pop Shove-it", 2, 1, ["B", "G"], 0.36, 180, (0, 180, 0), 0, "", True,
     "Shove-it com pop: mais alto, mais limpo."),
    ("ollie_180", "180 Ollie", 2, 1, ["E", "G"], 0.40, 220, (0, 0, 0), 180, "", True,
     "Corpo e skate giram meia volta juntos. Você aterrissa de fakie."),
    ("frontside_shove_it", "Frontside Shove-it", 2, 1, ["D", "G"], 0.36, 190, (0, -180, 0), 0, "", True,
     "Shove-it para o outro lado, com o peito aberto para a rua."),
    ("impossible", "Impossible", 2, 1, ["C", "F"], 0.40, 240, (0, 0, -360), 0, "", True,
     "O shape dá a volta enrolado no pé de trás."),
    ("fifty_fifty", "50-50 Grind", 2, 3, ["R"], 0.0, 150, (0, 0, 0), 0, "", True,
     "Os dois trucks raspando no corrimão. Equilibre com ← e →."),
    ("shove_it_360", "360 Shove-it", 3, 1, ["B", "B", "G"], 0.50, 420, (0, 360, 0), 0, "", True,
     "O shape gira uma volta inteira embaixo dos pés."),
    ("varial_kickflip", "Varial Kickflip", 3, 1, ["B", "E", "F"], 0.50, 450, (360, 180, 0), 0, "", True,
     "Kickflip combinado com pop shove-it."),
    ("varial_heelflip", "Varial Heelflip", 3, 1, ["B", "D", "F"], 0.50, 450, (-360, -180, 0), 0, "", True,
     "Heelflip combinado com frontside shove-it."),
    ("hardflip", "Hardflip", 3, 1, ["C", "B", "F"], 0.52, 480, (360, -180, 0), 0, "", True,
     "O shape passa na vertical entre as pernas. Feio e lindo ao mesmo tempo."),
    ("kickflip_duplo", "Kickflip Duplo", 3, 1, ["E", "E", "F"], 0.52, 430, (720, 0, 0), 0, "", True,
     "Duas voltas completas de kickflip."),
    ("heelflip_duplo", "Heelflip Duplo", 3, 1, ["D", "D", "F"], 0.52, 430, (-720, 0, 0), 0, "", True,
     "Duas voltas completas de heelflip."),
    ("ollie_360", "360 Ollie", 3, 1, ["E", "E", "G"], 0.55, 440, (0, 0, 0), 360, "", True,
     "Corpo e skate dão uma volta inteira no ar."),
    ("boardslide", "Boardslide", 3, 3, ["D", "R"], 0.0, 350, (0, 0, 0), 0, "", True,
     "Deslize com o meio do shape atravessado no corrimão."),
    ("nosegrind", "Nosegrind", 3, 3, ["C", "R"], 0.0, 330, (0, 0, 0), 0, "", True,
     "Grind apenas no truck da frente."),
    ("tre_flip", "360 Flip", 4, 1, ["B", "B", "E", "F"], 0.62, 800, (360, 360, 0), 0, "", True,
     "O tre flip: kickflip com 360 shove-it. A manobra mais bonita do skate."),
    ("laser_flip", "Laser Flip", 4, 1, ["B", "B", "D", "F"], 0.64, 850, (-360, -360, 0), 0, "", True,
     "Heelflip com 360 frontside shove-it. Pouquíssimos acertam."),
    ("inward_heelflip", "Inward Heelflip", 4, 1, ["C", "B", "D", "F"], 0.60, 780, (-360, 180, 0), 0, "", True,
     "Heelflip com giro para dentro."),
    ("bigspin_flip", "Bigspin Flip", 4, 1, ["E", "B", "E", "F"], 0.68, 900, (360, 360, 0), 180, "", True,
     "Flip com 360 shove-it enquanto o corpo gira 180°."),
    ("smith_grind", "Smith Grind", 4, 3, ["B", "E", "R"], 0.0, 650, (0, 0, 0), 0, "", True,
     "Grind no truck de trás: peso todo na rabeta, nariz torto no ar."),
    ("bode_flip", "Bode Flip", 5, 1, ["C", "B", "F", "E", "D", "G"], 0.76, 2000, (1080, 360, 0), 360, "", False,
     "Manobra assinatura do Bode: triplo flip com giro completo do corpo. Lendária."),
    ("kickflip_triplo", "Kickflip Triplo", 5, 1, ["E", "F", "E", "E", "F"], 0.72, 1600, (1080, 0, 0), 0, "", False,
     "Três voltas de kickflip. Precisa de MUITO tempo no ar."),
    ("apocalipse_900", "900 do Apocalipse", 5, 1, ["E", "D", "G", "E", "D", "G", "F"], 0.80, 2500, (0, 0, 0), 900, "", False,
     "Duas voltas e meia no ar. Só para quem tem rampa grande e coragem."),
    ("darkslide", "Darkslide", 5, 3, ["C", "B", "F", "C", "R"], 0.0, 1800, (0, 0, 0), 0, "", False,
     "Grind com o shape de cabeça para baixo. Lendário e destruidor de lixa."),
    ("ghetto_bird", "Ghetto Bird", 5, 1, ["C", "G", "B", "B", "F"], 0.76, 2200, (360, -180, 0), 180, "", False,
     "Hardflip com 180 de corpo. Manobra de rua pura."),
]

# Classe 6 (Maldita): (dono ou "", poses-chave). As poses são quadros: "t" de 0 a 1 e, em cada um, as
# juntas (graus), "shape_pos" (m, a partir dos pés), "shape_rot" (graus, somada ao giro) e "corpo"
# (inclinação do corpo inteiro em X e Z, graus). O que falta num quadro vem da pose normal de voo.
MALDITAS = {
    "skate_or_die": ("", "Skate or Die", ["C", "B", "F", "G", "M"], (0, 720, 0), 0,
        "Ergue o shape acima da cabeça e crava no chão. Uma caveira de shapes quebrados sobe e fecha a boca.", [
        {"t": 0.0},
        {"t": 0.3, "tronco": V3((-18, 0, 0)), "cabeca": V3((-25, -20, 0)), "braco_e": V3((-165, 0, 22)), "braco_d": V3((-165, 0, -22)),
         "antebraco_e": V3((-10, 0, 0)), "antebraco_d": V3((-10, 0, 0)), "perna_e": V3((-15, 0, 28)), "canela_e": V3((70, 0, 0)),
         "perna_d": V3((-15, 0, -28)), "canela_d": V3((70, 0, 0)), "shape_pos": V3((0, 1.75, 0.1)), "shape_rot": V3((0, 0, 0))},
        {"t": 0.6, "tronco": V3((-28, 0, 0)), "cabeca": V3((-10, 0, 0)), "braco_e": V3((-178, 0, 14)), "braco_d": V3((-178, 0, -14)),
         "perna_e": V3((-70, 0, 34)), "canela_e": V3((100, 0, 0)), "perna_d": V3((-70, 0, -34)), "canela_d": V3((100, 0, 0)),
         "shape_pos": V3((0, 1.95, 0.0)), "shape_rot": V3((25, 0, 0))},
        {"t": 0.85, "tronco": V3((62, 0, 0)), "cabeca": V3((-30, 0, 0)), "braco_e": V3((-60, 0, 10)), "braco_d": V3((-60, 0, -10)),
         "perna_e": V3((-60, 0, 40)), "canela_e": V3((80, 0, 0)), "perna_d": V3((-60, 0, -40)), "canela_d": V3((80, 0, 0)),
         "shape_pos": V3((0, 0.1, 0.25)), "shape_rot": V3((-10, 0, 0))},
        {"t": 1.0, "shape_pos": V3((0, 0, 0))}]),
    "chifrada_do_capeta": ("bode", "Chifrada do Capeta", ["E", "D", "F", "C", "G", "M"], (360, 360, 0), 0,
        "Exclusiva do Bode. Recolhe o corpo e dá a cabeçada: um bode de fumaça verde atravessa a rua.", [
        {"t": 0.0},
        {"t": 0.35, "tronco": V3((-42, 0, 0)), "cabeca": V3((-35, 0, 0)), "braco_e": V3((55, 0, 50)), "braco_d": V3((55, 0, -50)),
         "antebraco_e": V3((-80, 0, 0)), "antebraco_d": V3((-80, 0, 0)), "perna_e": V3((-85, 0, 12)), "canela_e": V3((120, 0, 0)),
         "perna_d": V3((-20, 0, -12)), "canela_d": V3((95, 0, 0)), "corpo": V3((-22, 0, 0))},
        {"t": 0.65, "tronco": V3((78, 0, 0)), "cabeca": V3((35, 0, 0)), "braco_e": V3((-150, 0, 40)), "braco_d": V3((-150, 0, -40)),
         "antebraco_e": V3((-70, 0, 0)), "antebraco_d": V3((-70, 0, 0)), "perna_e": V3((35, 0, 14)), "canela_e": V3((25, 0, 0)),
         "perna_d": V3((35, 0, -14)), "canela_d": V3((25, 0, 0)), "corpo": V3((30, 0, 0)), "shape_pos": V3((0, 0.05, -0.35))},
        {"t": 0.85, "tronco": V3((55, 0, 0)), "cabeca": V3((15, 0, 0)), "braco_e": V3((40, 0, 70)), "braco_d": V3((40, 0, -70)),
         "corpo": V3((12, 0, 0))},
        {"t": 1.0}]),
    "rei_dos_ratos": ("rata", "Rei dos Ratos", ["D", "E", "G", "B", "F", "M"], (0, 1080, 0), 360,
        "Exclusiva da Rata. Gira o shape na ponta do dedo e chama a maré: os ratos jogam todo mundo pro alto.", [
        {"t": 0.0},
        {"t": 0.3, "tronco": V3((48, 0, 0)), "cabeca": V3((-40, 0, 0)), "braco_e": V3((-50, 0, 60)), "braco_d": V3((-50, 0, -60)),
         "antebraco_e": V3((-95, 0, 0)), "antebraco_d": V3((-95, 0, 0)), "perna_e": V3((-105, 0, 30)), "canela_e": V3((130, 0, 0)),
         "perna_d": V3((-105, 0, -30)), "canela_d": V3((130, 0, 0)), "shape_pos": V3((0.5, 0.35, 0))},
        {"t": 0.6, "tronco": V3((-8, 0, 14)), "cabeca": V3((-28, 0, 0)), "braco_e": V3((10, 0, 80)), "braco_d": V3((-176, 0, -6)),
         "antebraco_e": V3((-100, 0, 0)), "antebraco_d": V3((0, 0, 0)), "perna_e": V3((-80, 0, 10)), "canela_e": V3((115, 0, 0)),
         "perna_d": V3((8, 0, -4)), "canela_d": V3((15, 0, 0)), "shape_pos": V3((-0.15, 2.05, 0))},
        {"t": 0.82, "tronco": V3((20, 0, 0)), "cabeca": V3((10, 0, 0)), "braco_e": V3((-20, 0, 105)), "braco_d": V3((-20, 0, -105)),
         "perna_e": V3((-30, 0, 34)), "canela_e": V3((70, 0, 0)), "perna_d": V3((-30, 0, -34)), "canela_d": V3((70, 0, 0)), "shape_pos": V3((0.5, 0.6, 0))},
        {"t": 1.0}]),
    "embargo_total": ("tijolo", "Embargo Total", ["B", "B", "F", "D", "G", "M"], (360, 0, 360), 0,
        "Exclusiva do Tijolo. Cruza os braços, junta os punhos e marreta: um muro sobe em volta e desaba.", [
        {"t": 0.0},
        {"t": 0.3, "tronco": V3((-6, 0, 0)), "cabeca": V3((8, 0, 0)), "braco_e": V3((-70, 0, -25)), "braco_d": V3((-70, 0, 25)),
         "antebraco_e": V3((-85, 0, 0)), "antebraco_d": V3((-85, 0, 0)), "perna_e": V3((-10, 0, 24)), "canela_e": V3((25, 0, 0)),
         "perna_d": V3((-10, 0, -24)), "canela_d": V3((25, 0, 0))},
        {"t": 0.58, "tronco": V3((-38, 0, 0)), "cabeca": V3((-10, 0, 0)), "braco_e": V3((-172, 0, -12)), "braco_d": V3((-172, 0, 12)),
         "antebraco_e": V3((-35, 0, 0)), "antebraco_d": V3((-35, 0, 0)), "perna_e": V3((-95, 0, 26)), "canela_e": V3((115, 0, 0)),
         "perna_d": V3((-95, 0, -26)), "canela_d": V3((115, 0, 0))},
        {"t": 0.84, "tronco": V3((72, 0, 0)), "cabeca": V3((-35, 0, 0)), "braco_e": V3((-45, 0, -14)), "braco_d": V3((-45, 0, 14)),
         "antebraco_e": V3((-5, 0, 0)), "antebraco_d": V3((-5, 0, 0)), "perna_e": V3((-55, 0, 34)), "canela_e": V3((75, 0, 0)),
         "perna_d": V3((-55, 0, -34)), "canela_d": V3((75, 0, 0))},
        {"t": 1.0}]),
    "entrega_final": ("corre", "Entrega Final", ["D", "D", "G", "E", "F", "M"], (0, 360, 0), 0,
        "Exclusiva do Corre. Pilota uma moto que não existe mais e joga a bag: a rua inteira vira marmita.", [
        {"t": 0.0},
        {"t": 0.28, "tronco": V3((34, 0, 0)), "cabeca": V3((-28, 0, 0)), "braco_e": V3((-72, 0, 24)), "braco_d": V3((-72, 0, -24)),
         "antebraco_e": V3((-20, 0, 0)), "antebraco_d": V3((-20, 0, 0)), "perna_e": V3((-82, 0, 26)), "canela_e": V3((95, 0, 0)),
         "perna_d": V3((-82, 0, -26)), "canela_d": V3((95, 0, 0)), "corpo": V3((-28, 0, 0)), "shape_rot": V3((-28, 0, 0))},
        {"t": 0.55, "tronco": V3((30, 0, 0)), "cabeca": V3((-28, 0, 0)), "braco_e": V3((-72, 0, 24)), "braco_d": V3((40, 0, -60)),
         "antebraco_d": V3((-90, 0, 0)), "perna_e": V3((-82, 0, 26)), "canela_e": V3((95, 0, 0)),
         "perna_d": V3((-82, 0, -26)), "canela_d": V3((95, 0, 0)), "corpo": V3((-10, 0, 22)), "shape_rot": V3((-8, 0, 20))},
        {"t": 0.8, "tronco": V3((44, -35, 0)), "cabeca": V3((-20, 0, 0)), "braco_e": V3((30, 0, 65)), "braco_d": V3((-100, 0, -12)),
         "antebraco_d": V3((0, 0, 0)), "perna_e": V3((-40, 0, 16)), "canela_e": V3((60, 0, 0)), "perna_d": V3((25, 0, -14)),
         "canela_d": V3((40, 0, 0))},
        {"t": 1.0}]),
    "roda_infernal": ("marrom", "Roda Infernal", ["C", "C", "G", "B", "F", "M"], (0, 0, 360), 720,
        "Exclusiva da Marrom. Deita no ar, vira hélice e abre a roda: sombras giram e o amplificador estoura.", [
        {"t": 0.0},
        {"t": 0.28, "tronco": V3((40, 0, 0)), "cabeca": V3((20, 0, 0)), "braco_e": V3((-70, 0, 20)), "braco_d": V3((-70, 0, -20)),
         "antebraco_e": V3((-120, 0, 0)), "antebraco_d": V3((-120, 0, 0)), "perna_e": V3((-110, 0, 8)), "canela_e": V3((135, 0, 0)),
         "perna_d": V3((-110, 0, -8)), "canela_d": V3((135, 0, 0))},
        {"t": 0.6, "tronco": V3((-10, 0, 0)), "cabeca": V3((-40, 0, 0)), "braco_e": V3((0, 0, 100)), "braco_d": V3((0, 0, -100)),
         "antebraco_e": V3((0, 0, 0)), "antebraco_d": V3((0, 0, 0)), "perna_e": V3((0, 0, 48)), "canela_e": V3((0, 0, 0)),
         "perna_d": V3((0, 0, -48)), "canela_d": V3((0, 0, 0)), "corpo": V3((72, 0, 0)), "shape_pos": V3((0, -0.1, 0))},
        {"t": 0.82, "tronco": V3((26, 0, 0)), "cabeca": V3((30, 0, 0)), "braco_e": V3((-120, 0, 40)), "braco_d": V3((-30, 0, -30)),
         "antebraco_d": V3((-110, 0, 0)), "perna_e": V3((-20, 0, 30)), "canela_e": V3((40, 0, 0)), "perna_d": V3((-90, 0, -10)),
         "canela_d": V3((100, 0, 0))},
        {"t": 1.0}]),
}

MALDITAS["so_mais_uma"] = ("fominha", "Só Mais Uma", ["B", "C", "F", "E", "G", "M"], (0, 1440, 0), 720,
    "Exclusiva do Fominha. Enrola o corpo, puxa a corda e solta: um pião gigante varre a rua inteira.", [
    {"t": 0.0},
    {"t": 0.28, "tronco": V3((40, -40, 0)), "cabeca": V3((-10, 30, 0)), "braco_e": V3((-60, 0, -30)), "braco_d": V3((-50, 0, 40)),
     "antebraco_e": V3((-100, 0, 0)), "antebraco_d": V3((-110, 0, 0)), "perna_e": V3((-90, 0, 6)), "canela_e": V3((120, 0, 0)),
     "perna_d": V3((-90, 0, -6)), "canela_d": V3((120, 0, 0))},
    {"t": 0.58, "tronco": V3((-6, 0, 0)), "cabeca": V3((-16, 0, 0)), "braco_e": V3((0, 0, 172)), "braco_d": V3((0, 0, -172)),
     "antebraco_e": V3((0, 0, 0)), "antebraco_d": V3((0, 0, 0)), "perna_e": V3((0, 0, 3)), "canela_e": V3((0, 0, 0)),
     "perna_d": V3((-70, 0, 0)), "canela_d": V3((125, 0, 0)), "shape_pos": V3((0, 0.1, 0))},
    {"t": 0.82, "tronco": V3((10, 30, 0)), "cabeca": V3((-10, -20, 0)), "braco_e": V3((-20, 0, 100)), "braco_d": V3((-100, 0, -20)),
     "antebraco_e": V3((-10, 0, 0)), "antebraco_d": V3((-6, 0, 0)), "perna_e": V3((-30, 0, 24)), "canela_e": V3((55, 0, 0)),
     "perna_d": V3((-40, 0, -24)), "canela_d": V3((65, 0, 0))},
    {"t": 1.0}])

JANELA_POR_CLASSE = {1: 0.50, 2: 0.45, 3: 0.42, 4: 0.40, 5: 0.50, 6: 0.60}
TEMPO_MAXIMO_POR_CLASSE = {1: 0.8, 2: 1.0, 3: 1.3, 4: 1.6, 5: 2.0, 6: 2.6}
POSES = poses(V3, V2L)
MULT_DANO = {"tre_flip": 1.05, "laser_flip": 1.1, "apocalipse_900": 1.15, "bode_flip": 1.2}


def gerar_manobras():
    limpar_pasta("dados/manobras")
    for (mid, nome, classe, tipo, seq, dur, pts, rotp, rotc, pose, liberada, desc) in MANOBRAS:
        som = {0: "ollie", 1: "manobra", 2: "manual", 3: "grind"}[tipo]
        escrever_tres(
            "dados/manobras/%s.tres" % mid, "DadosDaManobra", "res://scripts/manobras/dados_da_manobra.gd",
            {
                "id": SN(mid), "nome": nome, "descricao": desc, "classe": classe, "tipo": tipo,
                "sequencia": seq, "janela_entrada": JANELA_POR_CLASSE[classe],
                "tempo_maximo": TEMPO_MAXIMO_POR_CLASSE[classe], "duracao": float(dur), "pontos": pts,
                "multiplicador_dano": MULT_DANO.get(mid, 1.0), "rotacao_prancha": V3(rotp),
                "rotacao_corpo": float(rotc), "pose": pose, "som": som,
                "desbloqueada_inicialmente": mid in INICIAIS, **POSES.get(mid, {}), **fitas_e_efeitos.campos(mid, Cor),
            },
        )
    for mid, (dono, nome, seq, rotp, rotc, desc, quadros) in MALDITAS.items():
        escrever_tres(
            "dados/manobras/%s.tres" % mid, "DadosDaManobra", "res://scripts/manobras/dados_da_manobra.gd",
            {
                "id": SN(mid), "nome": nome, "descricao": desc, "classe": 6, "tipo": 1, "sequencia": seq,
                "janela_entrada": JANELA_POR_CLASSE[6], "tempo_maximo": TEMPO_MAXIMO_POR_CLASSE[6], "duracao": 0.95,
                "pontos": 6000, "multiplicador_dano": 1.0, "rotacao_prancha": V3(rotp), "rotacao_corpo": float(rotc),
                "pose": "", "som": "maldita", "desbloqueada_inicialmente": False, "personagem": SN(dono), "quadros": quadros, **fitas_e_efeitos.campos(mid, Cor),
            },
        )


## Na v2 só o ollie e o 50-50 (grind básico) vêm liberados; o resto sai em fita
## (fitas_e_efeitos.py).
INICIAIS = ("ollie", "fifty_fifty")


# ---------------------------------------------------------------------------
# COMBOS ESPECIAIS
# ---------------------------------------------------------------------------
COMBOS = [
    ("linha_de_rua", "Linha de Rua", ["ollie", "kickflip", "fifty_fifty"], 0, 1.5, 800, 1.5, (0.6, 1.0, 0.3), "toxico",
     "Ollie, kickflip e um 50-50: a linha mais clássica de qualquer pico."),
    ("fogo_cruzado", "Fogo Cruzado", ["kickflip", "heelflip"], 0, 1.6, 500, 1.5, (1.0, 0.5, 0.1), "fogo",
     "Kickflip seguido de heelflip incendeia o asfalto."),
    ("rei_do_corrimao", "Rei do Corrimão", ["fifty_fifty", "boardslide"], 0, 1.8, 1200, 2.0, (0.3, 0.7, 1.0), "raio",
     "Dois grinds em sequência eletrificam tudo ao redor."),
    ("furacao_podre", "Furacão Podre", ["shove_it_360", "ollie_360"], 0, 2.0, 1500, 2.5, (0.7, 1.0, 0.8), "furacao",
     "Giro de prancha e giro de corpo criam um redemoinho mortal."),
    ("trindade_do_asfalto", "Trindade do Asfalto", ["kickflip", "heelflip", "tre_flip"], 0, 2.2, 2000, 3.0, (1.0, 0.8, 0.2), "explosao",
     "Kickflip, heelflip e 360 flip: a santíssima trindade do street."),
    ("furia_punk", "Fúria Punk", ["varial_kickflip", "varial_heelflip", "laser_flip"], 0, 2.8, 3500, 3.5, (0.9, 0.3, 1.0), "raio",
     "Três variais em sequência. A plateia morta-viva vai ao delírio."),
    ("bode_expiatorio", "Bode Expiatório", ["manual", "bode_flip"], 0, 3.5, 8000, 4.0, (1.0, 0.3, 0.1), "fogo",
     "Sai de um manual direto para o Bode Flip. Lendário."),
    ("sexta_feira_13", "Sexta-Feira 13", [], 13, 3.0, 6666, 4.0, (0.9, 0.1, 0.15), "explosao",
     "Treze manobras no mesmo combo. Azar dos zumbis."),
]


def gerar_combos():
    limpar_pasta("dados/combos")
    for (cid, nome, seq, minimo, mult, bonus, raio, cor, efeito, desc) in COMBOS:
        escrever_tres(
            "dados/combos/%s.tres" % cid, "DadosDoComboEspecial", "res://scripts/manobras/dados_do_combo_especial.gd",
            {
                "id": SN(cid), "nome": nome, "descricao": desc, "sequencia": seq, "contagem_minima": minimo,
                "multiplicador_dano": float(mult), "bonus_pontos": bonus, "raio_extra": float(raio),
                "cor": Cor(cor), "efeito": efeito,
            },
        )


# ---------------------------------------------------------------------------
# INIMIGOS — comportamento: 0 COMUM, 1 CORREDOR, 2 TANQUE, 3 EXPLOSIVO, 4 ATIRADOR, 5 MUTANTE
# ---------------------------------------------------------------------------
INIMIGOS = [
    dict(id="comum", nome="Zumbi Comum", comportamento=0, vida=24.0, escala_vida=0.36, velocidade=2.3, dano=8.0, alcance_ataque=1.5,
         tempo_preparo=0.5, intervalo_ataque=1.3, xp=1, chance_latinha=0.05, pontos=50, escala=1.0, raio_colisao=0.4,
         cor_pele=(0.42, 0.52, 0.36), cor_roupa=(0.32, 0.30, 0.40), cor_detalhe=(0.55, 0.12, 0.10),
         descricao="Lento e fraco, mas nunca está sozinho. Vem em bandos."),
    dict(id="corredor", nome="Corredor", comportamento=1, vida=14.0, escala_vida=0.36, velocidade=6.2, dano=6.0, alcance_ataque=1.4,
         tempo_preparo=0.25, intervalo_ataque=0.9, xp=1, chance_latinha=0.05, pontos=70, escala=0.95,
         raio_colisao=0.35, cor_pele=(0.58, 0.52, 0.42), cor_roupa=(0.70, 0.30, 0.12), cor_detalhe=(0.9, 0.9, 0.85),
         descricao="Era maratonista. Ainda é. Rápido, agressivo e dá botes."),
    dict(id="tanque", nome="Tanque", comportamento=2, vida=160.0, escala_vida=0.36, velocidade=1.6, dano=22.0, alcance_ataque=2.6,
         tempo_preparo=0.9, intervalo_ataque=2.2, xp=6, chance_latinha=0.35, pontos=300, escala=1.7,
         raio_colisao=0.75, cor_pele=(0.38, 0.45, 0.32), cor_roupa=(0.20, 0.27, 0.40), cor_detalhe=(0.85, 0.70, 0.10),
         descricao="Pedreiro gigante. Lento, muita vida e uma pancada que derruba."),
    dict(id="explosivo", nome="Bombado", comportamento=3, vida=30.0, escala_vida=0.4, velocidade=3.2, dano=32.0, alcance_ataque=2.2,
         tempo_preparo=0.9, intervalo_ataque=1.0, raio_explosao=4.2, xp=2, chance_latinha=0.1, pontos=120,
         escala=1.1, raio_colisao=0.5, cor_pele=(0.55, 0.60, 0.30), cor_roupa=(0.40, 0.35, 0.20),
         cor_detalhe=(0.90, 1.00, 0.20),
         descricao="Inchado de gás tóxico. Explode perto de você — e também ao morrer. Use isso a seu favor."),
    dict(id="cuspidor", nome="Cuspidor", comportamento=4, vida=32.0, escala_vida=0.5, velocidade=2.7, dano=10.0, alcance_ataque=15.0,
         tempo_preparo=0.7, intervalo_ataque=2.6, alcance_projetil=18.0, velocidade_projetil=13.0, xp=3,
         chance_latinha=0.12, pontos=150, escala=1.05, raio_colisao=0.4, cor_pele=(0.50, 0.45, 0.55),
         cor_roupa=(0.25, 0.35, 0.25), cor_detalhe=(0.60, 0.95, 0.20),
         descricao="Mantém distância e cospe ácido. Não fique parado."),
    dict(id="mutante", nome="Mutante", comportamento=5, vida=95.0, escala_vida=0.5, velocidade=3.9, dano=15.0, alcance_ataque=1.9,
         tempo_preparo=0.35, intervalo_ataque=1.1, xp=5, chance_latinha=0.25, pontos=400, escala=1.35,
         raio_colisao=0.6, cor_pele=(0.58, 0.30, 0.35), cor_roupa=(0.20, 0.15, 0.20), cor_detalhe=(0.90, 0.20, 0.40),
         descricao="Algo deu muito errado aqui. Se move de forma imprevisível e salta sobre a vítima."),
]


def gerar_inimigos():
    limpar_pasta("dados/inimigos")
    for d in INIMIGOS:
        campos = {"id": SN(d["id"])}
        for chave, valor in d.items():
            if chave == "id":
                continue
            if chave.startswith("cor_"):
                campos[chave] = Cor(valor)
            else:
                campos[chave] = valor
        escrever_tres("dados/inimigos/%s.tres" % d["id"], "DadosDoInimigo",
                      "res://scripts/inimigos/dados_do_inimigo.gd", campos)


# ---------------------------------------------------------------------------
# CHEFES
# ---------------------------------------------------------------------------
CHEFES = [
    # ataque_extra: golpe a mais que o chefe só usa na dificuldade Deadline.
    dict(id="acougueiro", ataque_extra="onda_circular", nome="O Açougueiro", titulo="Minichefe", eh_mini=True, vida=3800.0, velocidade=3.4,
         dano_contato=12.0, dano_ataques=18.0, escala=1.9, raio_colisao=0.9, invocacao=SN("comum"), xp=25, latinhas=15, pontos=1500,
         cor_principal=(0.60, 0.52, 0.45), cor_secundaria=(0.78, 0.74, 0.66), cor_detalhe=(0.60, 0.05, 0.05),
         descricao="Ainda usa o avental do mercadinho. E o cutelo."),
    dict(id="inchado", ataque_extra="salto_esmagador", nome="O Inchado", titulo="Minichefe", eh_mini=True, vida=5000.0, velocidade=2.2,
         dano_contato=10.0, dano_ataques=14.0, escala=2.1, raio_colisao=1.1, invocacao=SN("explosivo"), xp=28, latinhas=18, pontos=1500,
         cor_principal=(0.50, 0.62, 0.30), cor_secundaria=(0.35, 0.30, 0.25), cor_detalhe=(0.80, 1.00, 0.20),
         descricao="Uma bolha ambulante de bile tóxica."),
    dict(id="brutamontes", ataque_extra="investida", segunda_forma_em="marco_zero", nome="Brutamontes", titulo="Minichefe", eh_mini=True, vida=5700.0, velocidade=2.8,
         dano_contato=14.0, dano_ataques=22.0, escala=2.3, raio_colisao=1.1, invocacao=SN("comum"), xp=32, latinhas=22, pontos=1800,
         cor_principal=(0.45, 0.40, 0.38), cor_secundaria=(0.25, 0.22, 0.20), cor_detalhe=(0.90, 0.40, 0.10),
         descricao="Ex-segurança de balada. Salta e esmaga."),
    dict(id="vulto", ataque_extra="onda_circular", nome="O Vulto", titulo="Minichefe", eh_mini=True, vida=5600.0, velocidade=5.0,
         dano_contato=12.0, dano_ataques=19.0, escala=1.8, raio_colisao=0.8,
         invocacao=SN("corredor"), xp=32, latinhas=22, pontos=1800,
         cor_principal=(0.22, 0.16, 0.28), cor_secundaria=(0.10, 0.08, 0.12), cor_detalhe=(0.80, 0.30, 1.00),
         descricao="Uma sombra com garras. Some e reaparece onde você menos espera."),
    dict(id="zelador", ataque_extra="pancada_em_linha", nome="O Zelador", titulo="Chefe da Pista Velha", eh_mini=False, vida=13600.0, velocidade=2.8,
         dano_contato=15.0, dano_ataques=13.0, escala=3.0, raio_colisao=1.4, invocacao=SN("comum"), xp=60, latinhas=40,
         pontos=5000, cor_principal=(0.40, 0.50, 0.34), cor_secundaria=(0.25, 0.32, 0.45), cor_detalhe=(0.85, 0.75, 0.20),
         descricao="Cuidou da pista por 30 anos. Agora cuida dela para sempre. Varre tudo com sua vassoura gigante."),
    dict(id="rei_do_transito", ataque_extra="pancada", nome="Rei do Trânsito", titulo="Chefe da Pizzaria 24h", eh_mini=False, vida=17300.0,
         velocidade=3.2, dano_contato=16.0, dano_ataques=14.0, escala=3.2, raio_colisao=1.5, invocacao=SN("corredor"), xp=80, latinhas=55, pontos=7000,
         cor_principal=(0.45, 0.42, 0.38), cor_secundaria=(0.80, 0.55, 0.10), cor_detalhe=(0.90, 0.10, 0.10),
         descricao="Fundiu-se com as ferragens de um engavetamento. Usa portas de carro como armadura."),
    dict(id="salva_vidas", ataque_extra="onda_circular", nome="O Salva-Vidas", titulo="Minichefe", eh_mini=True, vida=5400.0, velocidade=3.6,
         dano_contato=13.0, dano_ataques=21.0, escala=2.1, raio_colisao=1.0, invocacao=SN("corredor"), xp=34, latinhas=24, pontos=2000,
         cor_principal=(0.78, 0.46, 0.26), cor_secundaria=(0.90, 0.20, 0.14), cor_detalhe=(1.00, 0.85, 0.20),
         descricao="Nunca salvou ninguém. Continua de plantão, bronzeado e apitando."),
    dict(id="glubao", ataque_extra="salto_esmagador", nome="O Glubão", titulo="Chefe do Glub Park", eh_mini=False, vida=18600.0,
         velocidade=2.9, dano_contato=17.0, dano_ataques=20.0, escala=3.0, raio_colisao=1.7, invocacao=SN("comum"), xp=110, latinhas=80, pontos=10500,
         cor_principal=(0.36, 0.92, 0.26), cor_secundaria=(0.94, 0.92, 0.80), cor_detalhe=(0.70, 1.00, 0.30),
         descricao="O mascote inflável do parque. Remendado, sorridente e cheio de Glub até a tampa."),
    dict(id="a_prensa", ataque_extra="investida", nome="A Prensa", titulo="Chefe da Usina Nuclear", eh_mini=False, vida=19000.0,
         velocidade=2.5, dano_contato=18.0, dano_ataques=20.0, escala=3.4, raio_colisao=1.6, invocacao=SN("explosivo"), xp=100, latinhas=70, pontos=9000,
         cor_principal=(0.50, 0.45, 0.30), cor_secundaria=(0.35, 0.35, 0.38), cor_detalhe=(0.95, 0.60, 0.05),
         descricao="Um operário mutado com um braço hidráulico. Esmaga tudo em linha reta."),
    dict(id="mae_do_metro", ataque_extra="chuva_de_destrocos", nome="Mãe do Metrô", titulo="Chefe do Metrô Linha Final", eh_mini=False, vida=19900.0,
         velocidade=3.0, dano_contato=18.0, dano_ataques=24.0, escala=3.3, raio_colisao=1.7, invocacao=SN("corredor"), xp=130, latinhas=90, pontos=12000,
         cor_principal=(0.35, 0.25, 0.30), cor_secundaria=(0.20, 0.18, 0.20), cor_detalhe=(0.95, 0.25, 0.20),
         descricao="Uma coisa de muitas pernas que vive nos túneis. Ela pariu metade da horda."),
    dict(id="pro_morto", ataque_extra="teleporte", nome="O Pro Morto", titulo="Chefe Final — Marco Zero", eh_mini=False, vida=17600.0,
         velocidade=4.2, dano_contato=20.0, dano_ataques=22.0, escala=3.0, raio_colisao=1.4,
         invocacao=SN("mutante"), xp=200, latinhas=150, pontos=20000,
         cor_principal=(0.45, 0.50, 0.40), cor_secundaria=(0.15, 0.12, 0.18), cor_detalhe=(1.00, 0.45, 0.05),
         descricao="A lenda do skate local. Morreu fazendo o que amava. Voltou fazendo o que amava: destruindo."),
]



# As formas de cada chefe, na ordem. `limite`: parte da vida em que ela começa. Velocidade e escala multiplicam as do chefe.
# Cada uma troca ao menos metade dos golpes da anterior e tem um golpe que se responde do ar ou do corrimão (AtaquesDeChefes.PELO_AR).
FORMAS = {
    "zelador": [
        dict(nome="O turno da noite", ataques=["varrida", "pancada", "invocar"], intervalo=2.3, velocidade=0.9),
        dict(nome="De quatro pelo corredor", limite=0.66, fala="MINHA VASSOURA!", ataques=["investida", "salto_esmagador", "onda_circular"], intervalo=1.8, velocidade=1.45),
        dict(nome="Os esfregões acordaram", limite=0.33, fala="TUDO LIMPO. TUDO.", ataques=["esfregoes_vivos", "giro_cutelo", "onda_circular"], intervalo=1.6, velocidade=1.2, escala=1.1, perigo="sabao")],
    "rei_do_transito": [
        dict(nome="Blindado de porta", ataques=["investida", "chuva_de_destrocos", "varrida"], intervalo=2.3, velocidade=0.9),
        dict(nome="Farol alto", limite=0.66, fala="SAI DA FRENTE!", ataques=["sequencia", "onda_circular", "investida"], intervalo=1.8, velocidade=1.4),
        dict(nome="Perda total", limite=0.33, fala="BI-BIIIII!", ataques=["capotagem", "salto_esmagador", "onda_circular"], intervalo=1.6, velocidade=1.35, escala=1.08, perigo="oleo")],
    "mae_do_metro": [
        dict(nome="Atrás das pernas", ataques=["invocar", "emergir", "poca_toxica"], intervalo=2.2, velocidade=0.9),
        dict(nome="Leve demais", limite=0.66, fala="NASCERAM TODOS...", ataques=["bote_da_grade", "vomito_em_leque", "onda_circular"], intervalo=1.6, velocidade=1.5, escala=0.92),
        dict(nome="Linha final", limite=0.33, fala="PRÓXIMA ESTAÇÃO: VOCÊ", ataques=["vagao_sem_fim", "emergir", "vomito_em_leque"], intervalo=1.6, velocidade=1.25, perigo="eletrico")],
    "glubao": [
        dict(nome="Mascote cheio", ataques=["quicada", "rolo", "encher"], intervalo=2.1),
        dict(nome="Furado", limite=0.66, fala="PSSSSSSS!", ataques=["jato_de_glub", "quicada", "poca_toxica"], intervalo=1.7, velocidade=1.25),
        dict(nome="Só a casca", limite=0.33, fala="GLUB. GLUB. GLUB.", ataques=["geiser", "onda_circular", "jato_de_glub"], intervalo=1.6, velocidade=1.3, perigo="mare")],
    "a_prensa": [
        dict(nome="Operário padrão", ataques=["pancada_em_linha", "onda_circular", "invocar"], intervalo=2.2),
        dict(nome="O braço manda", limite=0.66, fala="ELE NÃO PARA!", ataques=["puxao", "giro_cutelo", "pancada_em_linha"], intervalo=1.8, velocidade=1.25, escala=1.05),
        dict(nome="Linha de montagem", limite=0.33, fala="PRODUÇÃO: 100%", ataques=["linha_de_montagem", "poca_toxica", "onda_circular"], intervalo=1.6, velocidade=1.1, escala=1.05, perigo="pistoes")],
    "pro_morto": [
        dict(nome="Volta de aquecimento", ataques=["copia", "investida", "onda_circular", "invocar"], intervalo=1.9),
        dict(nome="Um só com o skate", limite=0.66, fala="AGORA É MANOBRA MINHA!", ataques=["salto_esmagador", "varrida", "investida"], intervalo=1.5, velocidade=1.3),
        dict(nome="O sorriso do cartaz", limite=0.33, fala="SORRIA!", ataques=["sorriso", "chuva_de_destrocos", "vomito_em_leque", "onda_circular"], intervalo=1.5, velocidade=1.2, escala=1.2, perigo="jatos")],
    "acougueiro": [
        dict(nome="Balcão aberto", ataques=["investida", "giro_cutelo", "varrida"], intervalo=2.4),
        dict(nome="Ganchos", limite=0.5, fala="VEM CÁ, PEÇA!", ataques=["puxao", "giro_cutelo"], intervalo=1.8, velocidade=1.2)],
    "inchado": [
        dict(nome="Cheio", ataques=["vomito_em_leque", "poca_toxica"], intervalo=2.6),
        dict(nome="A metade rápida", limite=0.5, fala="POP!", ataques=["investida", "onda_circular"], intervalo=1.5, velocidade=2.1, escala=0.85)],
    "brutamontes": [
        dict(nome="Na porta", ataques=["salto_esmagador", "pancada", "onda_circular"], intervalo=2.5),
        dict(nome="Taco de poste", limite=0.5, fala="LISTA VIP!", ataques=["varrida", "salto_esmagador"], intervalo=1.8, velocidade=1.2)],
    "salva_vidas": [
        dict(nome="De plantão", ataques=["apito", "boia", "barrigada"], intervalo=2.3),
        dict(nome="Nado no seco", limite=0.5, fala="ÁGUA!", ataques=["nado", "barrigada"], intervalo=1.7, velocidade=1.25)],
    "vulto": [
        dict(nome="Um", ataques=["teleporte", "investida", "varrida"], intervalo=2.0),
        dict(nome="Três", limite=0.5, fala="...  ...  ...", ataques=["divisao", "varrida"], intervalo=1.7, velocidade=1.1)],
}


def gerar_chefes():
    limpar_pasta("dados/chefes")
    for d in CHEFES:
        campos = {"id": SN(d["id"]), "modelo": d["id"]}
        for chave, valor in d.items():
            if chave == "id":
                continue
            campos[chave] = Cor(valor) if chave.startswith("cor_") else valor
        campos["formas"] = [dict(dict(limite=1.0, fala="", velocidade=1.0, escala=1.0, perigo=""), **forma) for forma in FORMAS[d["id"]]]
        escrever_tres("dados/chefes/%s.tres" % d["id"], "DadosDoChefe", "res://scripts/chefes/dados_do_chefe.gd", campos)


# ---------------------------------------------------------------------------
# MELHORIAS DA CORRIDA — categoria: 0 MOVIMENTO, 1 COMBATE, 2 SOBREVIVENCIA, 3 UTILIDADE, 4 HABILIDADE
# ---------------------------------------------------------------------------
MELHORIAS = [
    ("rolamentos_turbinados", "Rolamentos Turbinados", 0, 1, 5, {"velocidade_maxima": 0.08}, "", "»", 1.0,
     "Rolamentos lubrificados com óleo de motor queimado."),
    ("remada_forte", "Remada Forte", 0, 1, 5, {"aceleracao": 0.20}, "", "⇑", 1.0,
     "Cada remada empurra muito mais."),
    ("trucks_soltos", "Trucks Soltos", 0, 1, 5, {"curva": 0.12, "aderencia": 0.08, "frenagem": 0.20}, "", "↻", 1.0,
     "Afrouxe os parafusos: curva como cobra e para quase na hora."),
    # v6: juntou a Asa-Delta (que saiu); o Freio de Mão foi para os Trucks Soltos.
    ("mola_no_shape", "Mola no Shape", 0, 2, 4, {"impulso_pulo": 0.10, "controle_aereo": 0.25}, "", "⇡", 0.9,
     "Ollie mais alto e com direção no ar: sobra tempo para manobra difícil."),
    ("lixa_afiada", "Lixa Afiada", 1, 1, 8, {"mult_dano": 0.20}, "", "✖", 1.3,
     "Sua lixa corta como navalha. Todas as manobras causam mais dano."),
    ("corrente_de_combos", "Corrente de Combos", 1, 2, 5, {"crescimento_combo": 0.10}, "", "⛓", 0.9,
     "Cada manobra no combo aumenta mais o multiplicador."),
    ("olho_de_lince", "Olho de Lince", 1, 1, 5, {"chance_critico": 0.08}, "", "◎", 1.0,
     "Acerte o ponto fraco dos zumbis com mais frequência."),
    ("pancada_brutal", "Pancada Brutal", 1, 2, 5, {"mult_critico": 0.40}, "", "✸", 0.8,
     "Acertos críticos arrebentam muito mais."),
    ("folego_de_combo", "Fôlego de Combo", 1, 1, 5, {"janela_combo": 0.40}, "", "⏱", 1.0,
     "Mais tempo para emendar a próxima manobra."),
    ("estilo_lendario", "Estilo Lendário", 1, 2, 5, {"mult_dano_especial": 0.30}, "", "♛", 0.8,
     "Manobras de classe Difícil ou superior causam ainda mais dano."),
    ("pes_ligeiros", "Pés Ligeiros", 1, 2, 5, {"manuseio": 0.12}, "", "⚡", 0.9,
     "Manobras executadas mais rápido: dá tempo de encaixar mais no ar."),
    ("impacto_amplo", "Impacto Amplo", 1, 1, 5, {"raio_impacto_mult": 0.15}, "", "◉", 1.0,
     "As ondas de impacto das manobras alcançam mais longe."),
    ("capacete_rachado", "Capacete Rachado", 2, 1, 5, {"vida_maxima": 20.0}, "", "♥", 1.2,
     "Melhor rachado do que nenhum. Aumenta a vida máxima."),
    ("joelheiras", "Joelheiras Remendadas", 2, 1, 5, {"reducao_dano": 0.07}, "", "▣", 1.0,
     "Reduz todo dano recebido."),
    ("energetico", "Energético Vencido", 2, 2, 5, {"regeneracao": 0.60}, "", "✚", 0.9,
     "Regenera vida continuamente. Validade é só um número."),
    ("pe_de_borracha", "Pé de Borracha", 2, 1, 4, {"estabilidade": 0.06, "equilibrio": 0.15}, "pe_de_borracha", "⚓", 0.9,
     "Sola que gruda: segura uma queda e equilibra melhor."),
    ("escudo_de_bueiro", "Escudo de Bueiro", 2, 2, 4, {}, "escudo", "⛨", 0.7,
     "Uma tampa de bueiro presa nas costas bloqueia golpes periodicamente."),
    ("ima_de_geladeira", "Ímã de Geladeira", 3, 1, 5, {"raio_coleta": 0.35}, "", "⊃", 1.0,
     "Atrai experiência e latinhas de mais longe."),
    ("olho_grande", "Olho Grande", 3, 1, 5, {"mult_latinhas": 0.15}, "olho_grande", "⚙", 0.9,
     "Mais latinhas, e cada uma ainda tem um gole dentro."),
    ("leitura_de_rua", "Leitura de Rua", 3, 1, 5, {"mult_xp": 0.12}, "", "✎", 1.0,
     "Aprenda mais rápido com cada zumbi derrubado."),
    ("trevo_podre", "Trevo Podre", 3, 2, 4, {"chance_drop_extra": 0.05}, "", "♣", 0.7,
     "Zumbis deixam cair itens de cura e ímãs com mais frequência."),
    ("aterrissagem_sismica", "Aterrissagem Sísmica", 4, 2, 5, {}, "onda_de_choque", "◍", 0.8,
     "Aterrissar depois de bastante tempo no ar cria uma onda de choque."),
    ("skate_flamejante", "Skate Flamejante", 4, 2, 5, {}, "skate_flamejante", "♨", 0.8,
     "Suas manobras incendeiam os zumbis atingidos e você deixa um rastro de fogo em alta velocidade."),
    ("rodas_eletricas", "Rodas Elétricas", 4, 3, 5, {}, "impacto_eletrico", "ϟ", 0.6,
     "Cada manobra solta raios que saltam para zumbis próximos."),
    ("nitro_punk", "Nitro Punk", 4, 2, 4, {}, "turbo", "➤", 0.7,
     "Combos de 4+ manobras ativam um turbo de velocidade e dano de atropelo."),
    ("giro_mortal", "Giro Mortal", 4, 3, 5, {}, "giro_mortal", "✺", 0.6,
     "Manobras com giro de 360° ou mais criam um anel de lâminas giratórias."),
    # v6: melhorias da derrapada.
    ("rastro_de_borracha", "Rastro de Borracha", 4, 2, 4, {}, "rastro_de_borracha", "≈", 0.7,
     "A roda canta tanto que o asfalto pega fogo por onde você derrapa."),
    ("roda_reserva", "Roda Reserva", 0, 2, 3, {}, "roda_reserva", "◉", 0.7,
     "Uma rodinha a mais no bolso: mais uma derrapada antes de esperar."),
    ("freada_brusca", "Freada Brusca", 4, 3, 4, {}, "freada_brusca", "⊗", 0.6,
     "Parar de repente também é um golpe."),
]


def gerar_melhorias():
    limpar_pasta("dados/melhorias")
    for (mid, nome, cat, rar, maximo, efeitos, hab, icone, peso, desc) in MELHORIAS:
        escrever_tres(
            "dados/melhorias/%s.tres" % mid, "DadosDaMelhoria", "res://scripts/progressao/dados_da_melhoria.gd",
            {
                "id": SN(mid), "nome": nome, "descricao": desc, "categoria": cat, "raridade": rar,
                "nivel_maximo": maximo, "efeitos": {k: float(v) for k, v in efeitos.items()}, "habilidade": hab,
                "icone": icone, "peso": float(peso), "frase": frase(mid), "marcos": marcos(mid),
            },
        )


# ---------------------------------------------------------------------------
# MELHORIAS PERMANENTES (OFICINA) — tipo: 0 ATRIBUTO, 1 MANOBRA, 2 PERSONAGEM
# ---------------------------------------------------------------------------
PERMANENTES = [
    ("saude_de_ferro", "Saúde de Ferro", 0, 5, 60, 45, {"vida_maxima": 10.0}, 0, "", "♥",
     "Começa toda corrida com mais vida máxima."),
    ("treino_de_rua", "Treino de Rua", 0, 5, 80, 60, {"mult_dano": 0.05}, 0, "", "✖",
     "Anos de treino: todas as manobras causam mais dano."),
    ("mente_afiada", "Mente Afiada", 0, 5, 70, 50, {"mult_xp": 0.05}, 0, "", "✎",
     "Ganha mais experiência em toda corrida."),
    ("bolso_magnetico", "Bolso Magnético", 0, 3, 60, 40, {"raio_coleta": 0.12}, 0, "", "⊃",
     "Raio de coleta inicial maior."),
    ("sucateiro", "Sucateiro", 0, 5, 90, 60, {"mult_latinhas": 0.10}, 0, "", "⚙",
     "Ganha mais latinhas em todas as corridas."),
    ("respiracao_de_combo", "Respiração de Combo", 0, 3, 100, 80, {"janela_combo": 0.20}, 1, "", "⏱",
     "Janela de combo inicial maior."),
    ("sorte_grande", "Sorte Grande", 0, 3, 120, 100, {"rerrolagens": 1.0}, 2, "", "↺",
     "Permite rerrolar as opções de melhoria uma vez por subida de nível (por nível comprado)."),
    ("segunda_chance", "Segunda Chance", 0, 1, 500, 0, {"segunda_chance": 1.0}, 5, "", "✚",
     "Uma vez por corrida, levanta do chão com metade da vida ao morrer."),
]


def gerar_permanentes():
    limpar_pasta("dados/melhorias_permanentes")
    for (pid, nome, tipo, maximo, custo, inc, efeitos, estrelas, alvo, icone, desc) in PERMANENTES:
        escrever_tres(
            "dados/melhorias_permanentes/%s.tres" % pid, "DadosDaMelhoriaPermanente",
            "res://scripts/progressao/dados_da_melhoria_permanente.gd",
            {
                "id": SN(pid), "nome": nome, "descricao": desc, "tipo": tipo, "nivel_maximo": maximo,
                "custo_base": custo, "custo_incremento": inc, "efeitos": efeitos,
                "estrelas_necessarias": estrelas, "alvo_id": SN(alvo), "icone": icone,
            },
        )


# ---------------------------------------------------------------------------
# COMPONENTES DO SKATE
# ---------------------------------------------------------------------------
COMPONENTES = [
    # id, nome, tipo, preco, estrelas, atributos, cor1, cor2, estampa, formato, brilho, inicial, descricao
    ("deck_basico", "Shape da Loja", "deck", 0, {}, (0.55, 0.45, 0.35), (0.90, 0.45, 0.10), "listras", "popsicle",
     False, True, "Shape genérico comprado na última loja que ainda estava aberta."),
    ("deck_caveira", "Caveira Punk", "deck", 0, {"manuseio": 0.08}, (0.12, 0.12, 0.12), (0.92, 0.90, 0.85),
     "caveira", "popsicle", False, False, "Leve e responsivo. Manobras saem mais rápido."),
    ("deck_xadrez", "Xadrez Velho", "deck", 1, {"estabilidade": 0.05, "controle_aereo": 0.15},
     (0.90, 0.88, 0.80), (0.10, 0.10, 0.10), "xadrez", "old_school", False, False,
     "Shape old school largo: estável no ar e na aterrissagem."),
    ("deck_chamas", "Inferno na Rua", "deck", 2, {"manuseio": 0.10, "vida_maxima": 10.0},
     (0.20, 0.05, 0.05), (1.00, 0.50, 0.05), "chamas", "popsicle", False, False,
     "Chamas pintadas à mão. Rápido e resistente."),
    ("deck_biohazard", "Risco Biológico", "deck", 3, {"estabilidade": 0.08, "vida_maxima": 25.0},
     (0.85, 0.80, 0.10), (0.10, 0.10, 0.08), "biohazard", "cruiser", False, False,
     "Compensado reforçado com placas de contenção. Durável."),
    ("deck_raio", "Descarga", "deck", 5, {"manuseio": 0.18, "estabilidade": -0.03, "chance_critico": 0.03},
     (0.10, 0.12, 0.25), (0.35, 0.80, 1.00), "raio", "popsicle", True, False,
     "Shape agressivo: manobras muito rápidas e mais críticos, porém menos estável."),
    ("deck_bode", "Shape do Bode", "deck", 10, {"manuseio": 0.15, "vida_maxima": 20.0, "mult_dano": 0.08},
     (0.30, 0.10, 0.35), (0.95, 0.85, 0.30), "bode", "popsicle", True, False,
     "O shape assinatura. Para quem já provou o que vale."),
    ("trucks_basico", "Trucks de Aço", "trucks", 0, {}, (0.65, 0.65, 0.68), (0.30, 0.30, 0.32), "lisa", "",
     False, True, "Trucks padrão. Fazem o trabalho."),
    ("trucks_leves", "Trucks Ocos", "trucks", 0, {"curva": 0.15, "controle_aereo": 0.10},
     (0.85, 0.85, 0.30), (0.30, 0.30, 0.32), "lisa", "", False, False, "Eixos ocos: leves e ágeis nas curvas."),
    ("trucks_pesados", "Trucks Blindados", "trucks", 2, {"estabilidade": 0.08, "curva": -0.05, "vida_maxima": 15.0},
     (0.25, 0.25, 0.28), (0.60, 0.15, 0.10), "lisa", "", False, False, "Pesados e firmes. Aterrissagens seguras."),
    ("trucks_titanio", "Trucks de Titânio", "trucks", 6, {"curva": 0.20, "estabilidade": 0.05},
     (0.55, 0.75, 0.85), (0.20, 0.25, 0.30), "lisa", "", True, False, "O melhor dos dois mundos."),
    ("rodas_basicas", "Rodas 52mm", "rodas", 0, {}, (0.92, 0.90, 0.82), (0.5, 0.5, 0.5), "lisa", "",
     False, True, "Rodas de street comuns."),
    ("rodas_macias", "Rodas Macias 60mm", "rodas", 0, {"aderencia": 0.25, "aceleracao": 0.10, "velocidade_maxima": -0.03},
     (0.95, 0.45, 0.20), (0.5, 0.5, 0.5), "lisa", "", False, False, "Grudam no chão: curvas firmes e boa arrancada."),
    ("rodas_duras", "Rodas Duras 99A", "rodas", 1, {"velocidade_maxima": 0.10, "aderencia": -0.10},
     (0.95, 0.95, 0.95), (0.5, 0.5, 0.5), "lisa", "", False, False, "Muito rápidas, mas escorregam nas curvas."),
    ("rodas_neon", "Rodas Neon", "rodas", 4, {"velocidade_maxima": 0.08, "aceleracao": 0.12, "aderencia": 0.10},
     (0.40, 1.00, 0.30), (0.5, 0.5, 0.5), "lisa", "", True, False, "Brilham no escuro. E são ótimas."),
    ("rol_basico", "Rolamentos ABEC 3", "rolamentos", 0, {}, (0.6, 0.6, 0.6), (0.3, 0.3, 0.3), "lisa", "",
     False, True, "Rolamentos de entrada."),
    ("rol_abec7", "Rolamentos ABEC 7", "rolamentos", 0, {"aceleracao": 0.12, "eficiencia": 0.10},
     (0.7, 0.7, 0.75), (0.3, 0.3, 0.3), "lisa", "", False, False, "Arrancada melhor e perdem menos velocidade."),
    ("rol_ceramica", "Rolamentos de Cerâmica", "rolamentos", 3, {"eficiencia": 0.25, "velocidade_maxima": 0.05},
     (0.95, 0.95, 0.95), (0.3, 0.3, 0.3), "lisa", "", False, False, "Quase não perdem velocidade ao deslizar."),
    ("rol_suicida", "Rolamentos Suicidas", "rolamentos", 6,
     {"aceleracao": 0.25, "velocidade_maxima": 0.10, "estabilidade": -0.05}, (0.80, 0.10, 0.10), (0.3, 0.3, 0.3),
     "lisa", "", True, False, "Sem blindagem, sem freio, sem medo."),
]


def gerar_componentes():
    limpar_pasta("dados/componentes")
    for (cid, nome, tipo, estrelas, attrs, c1, c2, estampa, formato, brilho, inicial, desc) in COMPONENTES:
        escrever_tres(
            "dados/componentes/%s.tres" % cid, "DadosDoComponente", "res://scripts/skate/dados_do_componente.gd",
            {
                "id": SN(cid), "nome": nome, "descricao": desc, "tipo": tipo, "preco": PRECOS.get(cid, 0),
                "estrelas_necessarias": estrelas, "atributos": {k: float(v) for k, v in attrs.items()},
                "cor_primaria": Cor(c1), "cor_secundaria": Cor(c2), "estampa": estampa, "formato": formato,
                "brilho": brilho, "inicial": inicial, **extras(cid),
            },
        )
    limpar_pasta("dados/skates")
    escrever_tres("dados/skates/montagem_padrao.tres", "MontagemDeSkate", "res://scripts/skate/montagem_de_skate.gd",
                  {"nome": "Montagem de Rua", "deck": SN("deck_basico"), "trucks": SN("trucks_basico"),
                   "rodas": SN("rodas_basicas"), "rolamentos": SN("rol_basico"), "lixa": SN("lixa_preta")})


# ---------------------------------------------------------------------------
# FASES
# ---------------------------------------------------------------------------
FASES = [
    dict(id="pista_velha", indice=0, nome="A Pista Velha", subtitulo="Fase 1 — Onde tudo começou",
         descricao="A pista abandonada do bairro, do fim de tarde até a madrugada. Rampas, corrimãos e muito zumbi.",
         cena_pista="res://cenas/pistas/pista_velha.tscn", musica="pista_velha",
         duracao=360.0, fracao_minichefe=0.55, metas_de_pontos=PI([33000, 140000, 850000]),
         minichefes=["acougueiro"], chefe=SN("zelador"),
         composicao={"comum": 10.0, "corredor": 3.0, "tanque": 1.0, "explosivo": 1.0},
         tempo_liberacao={"comum": 0.0, "corredor": 40.0, "tanque": 110.0, "explosivo": 160.0},
         mult_vida=1.0, mult_dano=0.82, taxa_spawn_base=1.0, taxa_spawn_crescimento=0.01, max_inimigos_mult=0.7,
         chance_elite=0.0, climas=["por_do_sol", "por_do_sol", "nublado"], particulas="poeira",
         cor_ceu_topo=Cor((0.26, 0.32, 0.62)), cor_ceu_horizonte=Cor((1.0, 0.64, 0.42)), cor_chao=Cor((0.2, 0.16, 0.18)),
         cor_sol=Cor((1.0, 0.86, 0.68)), energia_sol=1.35, angulo_sol=V2((34.0, 65.0)),
         cor_ambiente=Cor((0.52, 0.56, 0.72)), energia_ambiente=0.75, cor_neblina=Cor((0.86, 0.66, 0.62)),
         densidade_neblina=0.0045, recompensa_base=25),
    dict(id="pizzaria", indice=1, nome="Pizzaria 24h", subtitulo="Fase 2 — Entrega atrasada",
         descricao="A maior pizzaria da cidade, aberta até o fim do mundo: cozinha gigante, fornos que lançam, balcões de inox, motos de entrega e a placa no telhado.",
         cena_pista="res://cenas/pistas/pizzaria.tscn", musica="pizzaria",
         duracao=420.0, fracao_minichefe=0.55, metas_de_pontos=PI([45000, 180000, 900000]),
         minichefes=["inchado"], chefe=SN("rei_do_transito"),
         primeira_onda={"comum": 3.0, "corredor": 2.0},
         composicao={"comum": 9.0, "corredor": 4.0, "tanque": 1.5, "explosivo": 2.0, "cuspidor": 2.0},
         tempo_liberacao={"comum": 0.0, "corredor": 0.0, "tanque": 60.0, "explosivo": 30.0, "cuspidor": 15.0},
         mult_vida=1.6, mult_dano=0.9, mult_xp=0.9, taxa_spawn_base=1.25, taxa_spawn_crescimento=0.0108, max_inimigos_mult=0.8,
         chance_elite=0.012, climas=["limpo", "chuva", "limpo", "nublado"], particulas="poeira",
         cor_ceu_topo=Cor((0.14, 0.11, 0.3)), cor_ceu_horizonte=Cor((0.95, 0.42, 0.32)), cor_chao=Cor((0.05, 0.05, 0.07)),
         cor_sol=Cor((0.68, 0.72, 1.0)), energia_sol=0.8, angulo_sol=V2((28.0, 200.0)),
         cor_ambiente=Cor((0.4, 0.42, 0.66)), energia_ambiente=0.75, cor_neblina=Cor((0.42, 0.34, 0.58)),
         densidade_neblina=0.007, recompensa_base=35),
    dict(id="metro", indice=2, nome="Metrô Linha Final", subtitulo="Fase 3 — Última composição",
         descricao="Estação a céu aberto em dois andares: escadas rolantes para grind, trens parados, um trem que passa sem parar, túneis escuros e o trilho energizado.",
         cena_pista="res://cenas/pistas/metro.tscn", musica="metro",
         duracao=480.0, fracao_minichefe=0.55, metas_de_pontos=PI([65000, 225000, 905000]),
         minichefes=["brutamontes"],
         chefe=SN("mae_do_metro"),
         primeira_onda={"comum": 2.0, "corredor": 3.0, "explosivo": 1.0},
         composicao={"comum": 7.0, "corredor": 4.0, "tanque": 2.5, "explosivo": 2.5, "cuspidor": 2.5, "mutante": 1.5},
         tempo_liberacao={"comum": 0.0, "corredor": 0.0, "tanque": 20.0, "explosivo": 0.0, "cuspidor": 0.0, "mutante": 60.0},
         mult_vida=2.0, mult_dano=1.06, mult_xp=0.8, taxa_spawn_base=1.5, taxa_spawn_crescimento=0.0116, max_inimigos_mult=0.9,
         chance_elite=0.026, climas=["neblina", "nublado", "limpo"], particulas="poeira",
         cor_ceu_topo=Cor((0.04, 0.05, 0.14)), cor_ceu_horizonte=Cor((0.3, 0.3, 0.55)), cor_chao=Cor((0.04, 0.04, 0.06)),
         cor_sol=Cor((0.7, 0.75, 1.0)), energia_sol=0.7, angulo_sol=V2((30.0, 120.0)),
         cor_ambiente=Cor((0.4, 0.42, 0.6)), energia_ambiente=0.8, cor_neblina=Cor((0.2, 0.2, 0.32)),
         densidade_neblina=0.009, recompensa_base=45),
    dict(id="glub_park", indice=3, nome="Glub Park", subtitulo="Fase 4 — Verão eterno",
         descricao="O parque aquático da Glub Cola, fechado desde o recall: piscinas secas que viraram bowl, rio sem água, quatro tobogãs para descer no grind e uma onda verde que ninguém desligou.",
         cena_pista="res://cenas/pistas/glub_park.tscn", musica="glub_park",
         duracao=510.0, fracao_minichefe=0.55, metas_de_pontos=PI([78000, 285000, 1800000]),
         minichefes=["salva_vidas"],
         chefe=SN("glubao"),
         primeira_onda={"comum": 2.0, "corredor": 3.0, "explosivo": 1.5},
         composicao={"comum": 7.0, "corredor": 4.5, "tanque": 2.5, "explosivo": 2.5, "cuspidor": 3.0, "mutante": 2.0},
         tempo_liberacao={"cuspidor": 8.0, "tanque": 20.0, "mutante": 40.0},
         mult_vida=2.2, mult_dano=1.26, mult_xp=0.75, taxa_spawn_base=1.73, taxa_spawn_crescimento=0.0124, max_inimigos_mult=0.99,
         chance_elite=0.042, climas=["limpo", "neblina", "nublado"], particulas="esporos",
         cor_ceu_topo=Cor((0.05, 0.12, 0.2)), cor_ceu_horizonte=Cor((0.95, 0.55, 0.42)), cor_chao=Cor((0.05, 0.07, 0.08)),
         cor_sol=Cor((0.85, 0.9, 1.0)), energia_sol=0.75, angulo_sol=V2((28.0, 150.0)),
         cor_ambiente=Cor((0.42, 0.52, 0.56)), energia_ambiente=0.85, cor_neblina=Cor((0.5, 0.46, 0.44)),
         densidade_neblina=0.0035, recompensa_base=50),
    dict(id="usina", indice=4, nome="Usina Nuclear", subtitulo="Fase 5 — Ingrediente secreto",
         descricao="A usina que fazia o ingrediente do refri: passarelas para ir pulando, tanques, esteiras, piscinas verdes e a torre de resfriamento que virou bowl.",
         cena_pista="res://cenas/pistas/usina.tscn", musica="usina",
         duracao=540.0, fracao_minichefe=0.55, metas_de_pontos=PI([83000, 385000, 2250000]),
         minichefes=["vulto"],
         chefe=SN("a_prensa"),
         primeira_onda={"comum": 2.0, "corredor": 3.0, "explosivo": 2.0},
         composicao={"comum": 6.0, "corredor": 5.0, "tanque": 2.5, "explosivo": 3.0, "cuspidor": 3.0, "mutante": 2.5},
         tempo_liberacao={"cuspidor": 12.0, "mutante": 25.0},
         mult_vida=2.4, mult_dano=1.36, mult_xp=0.68, taxa_spawn_base=1.96, taxa_spawn_crescimento=0.0132, max_inimigos_mult=1.09,
         chance_elite=0.06, climas=["nublado", "limpo", "limpo"], particulas="esporos",
         cor_ceu_topo=Cor((0.06, 0.12, 0.08)), cor_ceu_horizonte=Cor((0.45, 0.62, 0.3)), cor_chao=Cor((0.04, 0.06, 0.04)),
         cor_sol=Cor((0.85, 0.95, 0.6)), energia_sol=0.7, angulo_sol=V2((26.0, 60.0)),
         cor_ambiente=Cor((0.45, 0.5, 0.42)), energia_ambiente=0.85, cor_neblina=Cor((0.3, 0.38, 0.26)),
         densidade_neblina=0.006, recompensa_base=55),
    dict(id="marco_zero", indice=5, nome="Marco Zero", subtitulo="Fase 6 — O dia seguinte",
         descricao="O que sobrou da cidade depois que a usina explodiu: prédios caídos viraram rampas, fogo por todo lado e a cratera que virou o último bowl. O Pro Morto espera lá no fundo.",
         cena_pista="res://cenas/pistas/marco_zero.tscn", musica="marco_zero",
         duracao=600.0, fracao_minichefe=0.55, metas_de_pontos=PI([110000, 570000, 2500000]),
         minichefes=["brutamontes"],
         chefe=SN("pro_morto"),
         primeira_onda={"comum": 2.0, "corredor": 3.0, "explosivo": 2.0},
         composicao={"comum": 5.0, "corredor": 5.0, "tanque": 3.0, "explosivo": 3.0, "cuspidor": 3.0, "mutante": 3.5},
         tempo_liberacao={"cuspidor": 10.0, "mutante": 20.0},
         mult_vida=2.6, mult_dano=1.42, mult_xp=0.55, taxa_spawn_base=2.2, taxa_spawn_crescimento=0.014, max_inimigos_mult=1.18,
         chance_elite=0.08, climas=["limpo", "nublado", "limpo"], particulas="brasas",
         cor_ceu_topo=Cor((0.08, 0.02, 0.06)), cor_ceu_horizonte=Cor((0.75, 0.25, 0.12)), cor_chao=Cor((0.03, 0.02, 0.04)),
         cor_sol=Cor((1.0, 0.6, 0.4)), energia_sol=0.85, angulo_sol=V2((24.0, 300.0)),
         cor_ambiente=Cor((0.62, 0.42, 0.4)), energia_ambiente=1.0, cor_neblina=Cor((0.38, 0.16, 0.12)),
         densidade_neblina=0.006, recompensa_base=75),
]


def gerar_fases():
    limpar_pasta("dados/fases")
    for d in FASES:
        campos = {}
        for chave, valor in d.items():
            if chave == "id":
                campos[chave] = SN(valor)
            elif chave in ("composicao", "tempo_liberacao", "primeira_onda"):
                campos[chave] = {k: float(v) for k, v in valor.items()}
            else:
                campos[chave] = valor
        escrever_tres("dados/fases/%02d_%s.tres" % (d["indice"] + 1, d["id"]), "DadosDaFase",
                      "res://scripts/fases/dados_da_fase.gd", campos)


# ---------------------------------------------------------------------------
# DIFICULDADES
# ---------------------------------------------------------------------------
DIFICULDADES = [
    dict(id="role", indice=0, nome="Rolê", frase="Só dar um rolê. Dá tempo de errar.", cor=Cor((0.45, 0.85, 1.0)),
         mult_quantidade=0.65, mult_intervalo=1.35, mult_vida=0.9, mult_dano=0.7, mult_latinhas=0.8),
    dict(id="quebrada", indice=1, nome="Quebrada", frase="A rua como ela é.", cor=Cor((0.71, 0.95, 0.12)),
         mult_quantidade=0.85, mult_intervalo=1.15, mult_vida=1.0, mult_dano=0.85, mult_latinhas=1.0),
    dict(id="deadline", indice=2, nome="Deadline", frase="Eles combinam ataque. Paga melhor.", cor=Cor((1.0, 0.22, 0.16)),
         mult_quantidade=1.0, mult_intervalo=1.0, mult_vida=1.05, mult_dano=1.0, chance_emendar=0.35,
         golpe_extra=True, mult_latinhas=1.5),
]


def gerar_dificuldades():
    os.makedirs(os.path.join(RAIZ, "dados/dificuldades"), exist_ok=True)
    limpar_pasta("dados/dificuldades")
    for d in DIFICULDADES:
        campos = dict(d)
        campos["id"] = SN(d["id"])
        escrever_tres("dados/dificuldades/%s.tres" % d["id"], "DadosDaDificuldade",
                      "res://scripts/fases/dados_da_dificuldade.gd", campos)


# ---------------------------------------------------------------------------
# PERSONAGENS
# ---------------------------------------------------------------------------
PERSONAGENS = [
    dict(id="bode", nome="Bode", estilo="o equilibrado",
         shape_proprio="deck_bode", cor_da_fala=(1.0, 0.82, 0.2), tom_da_voz=0.8,
         frase="Cresceu nessa rua. Faz de tudo um pouco e não cai fácil.",
         resumo_passiva="Primeira queda não conta", resumo_exclusivo="Chifrada pra frente", resumo_poder="Berro que empurra", inicial=True, preco=0, conquista="",
         descricao="Skatista do bairro desde moleque. Equilibrado em tudo: anda, briga e manobra na média.",
         atributos={}, cor_destaque=(0.95, 0.45, 0.10),
         animacao_parado="parado", animacao_andar="andar", animacao_correr="correr", animacao_comemorar="comemorar",
         ajuste_postura={},
         aparencia=dict(rosto={"queixo": 0.022, "queixo_largo": 0.86, "largura": 0.98, "cavanhaque": True, "nariz": V2((1.0, 1.05)), "iris": Cor((0.42, 0.24, 0.06))},
                        corpo="masculino", cabelo="Hair_Buzzed", pele=Cor((0.78, 0.56, 0.42)),
                        camisa=Cor((0.32, 0.42, 0.22)), estampa_camisa=3, tipo_manga=3,
                        calca=Cor((0.18, 0.20, 0.26)), estampa_calca=2, tenis=Cor((0.92, 0.90, 0.84)),
                        detalhe=Cor((0.95, 0.45, 0.10)), detalhe2=Cor((0.95, 0.95, 0.92)),
                        cor_cabelo=Cor((0.12, 0.08, 0.06)), acessorios=["gorro"])),
    dict(id="rata", nome="Rata", estilo="a técnica",
         shape_proprio="deck_rataria", cor_da_fala=(1.0, 0.45, 0.65), tom_da_voz=1.35,
         frase="Pequena, rápida e técnica. Ninguém pega, ninguém repete.",
         resumo_passiva="Manobra nova rende mais", resumo_exclusivo="Flip duplo e limpo", resumo_poder="Ratazanas que mordem", inicial=False, preco=900, conquista="manobreira",
         descricao="Pequena, rápida e técnica. Aguenta pouco, mas ninguém a alcança e as manobras saem limpas.",
         atributos={"velocidade_maxima": 0.12, "manuseio": 0.10, "vida_maxima": -20.0}, cor_destaque=(0.30, 0.90, 0.80),
         animacao_parado="parado", animacao_andar="andar", animacao_correr="correr", animacao_comemorar="danca",
         ajuste_postura={"perna_e": V3((-8, 0, 0)), "perna_d": V3((-8, 0, 0)), "canela_e": V3((10, 0, 0)), "canela_d": V3((10, 0, 0))},
         aparencia=dict(rosto={"largura": 0.86, "queixo": -0.008, "queixo_largo": 0.62, "olho": 1.3, "nariz": V2((0.75, 1.6)), "sobrancelha": 0.75, "boca": 1.0, "maca": 1.02, "pescoco": 0.8, "dentes": [4, 8, 12], "iris": Cor((0.1, 0.5, 0.42))},
                        proporcoes={"cabeca": 1.12, "ombro": 0.84, "quadril": 0.86, "corpo": 0.92, "tronco": 0.92, "pernas": 0.86, "bracos": 0.9,
                                    "grossura_das_pernas": 0.66, "grossura_dos_bracos": 0.86, "maos": 0.92, "pes": 1.12},
                        corpo="feminino", cabelo="Hair_Buns", cor_cabelo=Cor((0.90, 0.25, 0.45)),
                        pele=Cor((0.62, 0.42, 0.30)), camisa=Cor((0.45, 0.22, 0.50)), tipo_manga=3, estampa_camisa=3, folga_da_camisa=1.32,
                        barra_da_camisa=0.1, detalhe=Cor((0.95, 0.62, 0.72)), detalhe2=Cor((0.30, 0.90, 0.80)), calca=Cor((0.10, 0.10, 0.12)),
                        tipo_calca=3, meias=True, meia_e=Cor((0.30, 0.90, 0.80)), meia_d=Cor((0.95, 0.55, 0.12)), tenis=Cor((0.15, 0.15, 0.15)),
                        jeito={"desce": 0.1, "ritmo": 0.8, "balanco": {"cabeca": V3((3, 11, 0))},
                               "pose": {"tronco": V3((16, 0, 0)), "cabeca": V3((-14, 0, 0)), "perna_e": V3((-30, 0, 4)), "canela_e": V3((54, 0, 0)), "pe_e": V3((-24, 0, 0)),
                                        "perna_d": V3((-30, 0, -4)), "canela_d": V3((54, 0, 0)), "pe_d": V3((-24, 0, 0)), "braco_e": V3((-8, 0, 10)), "braco_d": V3((-8, 0, -10))}},
                        acessorios=["capuz_orelhas"], escala=0.9)),
    dict(id="tijolo", nome="Tijolo", estilo="o parede",
         shape_proprio="deck_alvenaria", cor_da_fala=(0.95, 0.45, 0.25), tom_da_voz=0.62,
         frase="Anda devagar porque o chão é que sai da frente.",
         resumo_passiva="Quem bate voa longe", resumo_exclusivo="Soco que derruba geral", resumo_poder="Chuva de tijolo", inicial=False, preco=1500, conquista="cacador_de_chefes",
         descricao="Grandão e teimoso. Mais lento, mas aguenta tudo, bate com força e abre espaço no braço.",
         atributos={"vida_maxima": 40.0, "reducao_dano": 0.10, "velocidade_maxima": -0.08, "raio_impacto_mult": 0.15, "dano_a_pe": 0.15},
         cor_destaque=(0.95, 0.85, 0.20),
         animacao_parado="parado_bracos_cruzados", animacao_andar="andar_formal", animacao_correr="correr", animacao_comemorar="comemorar",
         ajuste_postura={"tronco": V3((6, 0, 0)), "perna_e": V3((-6, 0, 4)), "perna_d": V3((-6, 0, -4))},
         aparencia=dict(rosto={"largura": 1.14, "queixo": 0.012, "queixo_largo": 1.5, "pescoco": 1.42, "nariz": V2((1.6, 0.95)), "sobrancelha": 1.5, "boca": 1.05, "maca": 1.03, "olho": 0.92, "iris": Cor((0.24, 0.14, 0.06))},
                        proporcoes={"cabeca": 0.84, "ombro": 1.44, "quadril": 1.26, "corpo": 1.34, "tronco": 1.04, "pernas": 0.86, "bracos": 1.08,
                                    "grossura_das_pernas": 1.32, "grossura_dos_bracos": 1.85, "maos": 2.1, "pes": 1.22},
                        corpo="masculino", cabelo="", barba=True, pele=Cor((0.45, 0.30, 0.22)),
                        camisa=Cor((0.85, 0.36, 0.08)), tipo_manga=1, estampa_camisa=0, fundo_das_costas=-0.3, detalhe=Cor((0.95, 0.85, 0.20)),
                        detalhe2=Cor((0.12, 0.10, 0.10)), calca=Cor((0.22, 0.28, 0.40)), estampa_calca=1,
                        tenis=Cor((0.45, 0.29, 0.14)), sola=Cor((0.16, 0.13, 0.11)), altura_tenis=0.3, biqueira=Cor((0.62, 0.64, 0.68)),
                        jeito={"pose": {"perna_e": V3((0, 0, 6)), "pe_e": V3((0, 0, -6)), "perna_d": V3((0, 0, -6)), "pe_d": V3((0, 0, 6)), "braco_e": V3((0, 0, 9)), "braco_d": V3((0, 0, -9)), "cabeca": V3((5, 0, 0))}},
                        acessorios=["bandana", "faixa_refletiva", "cinto_de_ferramentas"], escala=1.1)),
    dict(id="corre", nome="Corre", estilo="o entregador",
         shape_proprio="deck_entrega", cor_da_fala=(0.35, 0.75, 1.0), tom_da_voz=1.15,
         frase="O mundo acabou, mas o pedido ainda está no prazo.",
         resumo_passiva="Latinha vira velocidade", resumo_exclusivo="Giro com a bag", resumo_poder="Marmita que explode", inicial=False, preco=1200, conquista="maratonista",
         descricao="Faz entrega de app no meio do apocalipse. Muito rápido, e a bag térmica carrega mais coisa: "
                   "pega itens de mais longe e acha mais caçambas.",
         atributos={"velocidade_maxima": 0.15, "aceleracao": 0.15, "raio_coleta": 0.2, "chance_drop_extra": 0.06, "vida_maxima": -10.0},
         cor_destaque=(1.0, 0.35, 0.15),
         animacao_parado="parado_celular", animacao_andar="andar", animacao_correr="correr", animacao_comemorar="comemorar",
         ajuste_postura={"tronco": V3((14, 0, 0)), "cabeca": V3((-8, 0, 0))},
         aparencia=dict(rosto={"largura": 0.88, "queixo": 0.012, "queixo_largo": 0.76, "pescoco": 0.86, "nariz": V2((0.9, 1.2)), "maca": 0.94, "boca": 0.92, "iris": Cor((0.3, 0.17, 0.06))},
                        proporcoes={"cabeca": 0.94, "ombro": 0.84, "quadril": 0.84, "corpo": 0.86, "tronco": 1.06, "pernas": 1.13, "bracos": 1.1,
                                    "grossura_das_pernas": 0.8, "grossura_dos_bracos": 0.78, "maos": 0.95, "pes": 1.04},
                        corpo="masculino", cabelo="Hair_SimpleParted", pele=Cor((0.55, 0.38, 0.27)),
                        camisa=Cor((0.10, 0.45, 0.48)), estampa_camisa=4, fundo_das_costas=-0.62, detalhe=Cor((0.95, 0.30, 0.15)),
                        detalhe2=Cor((0.12, 0.12, 0.14)), calca=Cor((0.15, 0.15, 0.18)), calca_justa=True, estampa_calca=3,
                        jeito={"ritmo": 1.5, "pose": {"tronco": V3((7, 0, 0))},
                               "balanco": {"tronco": V3((3, 7, 2)), "cabeca": V3((6, 16, 0)), "braco_e": V3((7, 0, 5)), "braco_d": V3((7, 0, 5)), "pe_d": V3((13, 0, 0))}},
                        tenis=Cor((0.95, 0.50, 0.10)), acessorios=["bag_entrega", "capacete_moto", "faixa_refletiva", "celular_no_braco"], escala=1.02)),
    dict(id="fominha", nome="Fominha", estilo="o moleque",
         shape_proprio="deck_recreio", cor_da_fala=(1.0, 0.9, 0.35), tom_da_voz=1.6,
         frase="Só mais uma. Depois eu vou. Mentira.",
         resumo_passiva="Na batida rende mais", resumo_exclusivo="Giro de pião no ar", resumo_poder="Pião que ricocheteia", inicial=False, preco=1600, conquista="nao_larga_a_pista",
         descricao="Tem uns 10 anos e não larga a pista pra ninguém. Leve e solto no ar; quem joga no ritmo da música vai longe com ele.",
         atributos={"manuseio": 0.12, "controle_aereo": 0.1, "vida_maxima": -15.0, "dano_a_pe": -0.15}, cor_destaque=(1.0, 0.8, 0.1),
         animacao_parado="parado", animacao_andar="andar", animacao_correr="correr", animacao_comemorar="danca",
         ajuste_postura={"tronco": V3((6, 0, 0))},
         aparencia=dict(rosto={"largura": 1.0, "queixo": -0.008, "queixo_largo": 1.08, "olho": 1.22, "nariz": V2((0.9, 0.8)), "sobrancelha": 1.25, "boca": 1.12, "maca": 1.12, "pescoco": 0.72,
                              "dentes": [9, 10, 11], "curativo": True, "iris": Cor((0.32, 0.17, 0.06))},
                        proporcoes={"cabeca": 1.46, "ombro": 0.84, "quadril": 0.88, "corpo": 0.96, "tronco": 0.84, "pernas": 0.72, "bracos": 0.82,
                                    "grossura_das_pernas": 0.86, "grossura_dos_bracos": 1.12, "maos": 1.2, "pes": 1.34},
                        crianca=True, contorno=0.013, batida=1.0,
                        corpo="masculino", cabelo="Hair_SimpleParted", cor_cabelo=Cor((0.14, 0.08, 0.05)), pele=Cor((0.60, 0.40, 0.28)),
                        camisa=Cor((1.0, 0.78, 0.08)), tipo_manga=3, estampa_camisa=0, folga_da_camisa=1.6, barra_da_camisa=0.09, detalhe=Cor((0.16, 0.62, 0.24)),
                        detalhe2=Cor((0.16, 0.42, 0.82)), calca=Cor((0.20, 0.24, 0.38)), tipo_calca=1, meias=True, meia_e=Cor((0.92, 0.2, 0.22)), meia_d=Cor((0.95, 0.95, 0.92)),
                        tenis=Cor((0.90, 0.32, 0.14)),
                        jeito={"desce": 0.04, "ritmo": 0.9, "pose": {"tronco": V3((6, 0, 0)), "cabeca": V3((-6, 0, 0)), "perna_e": V3((-13, 0, 5)), "canela_e": V3((24, 0, 0)), "pe_e": V3((-11, 0, -5)),
                                                         "perna_d": V3((-13, 0, -5)), "canela_d": V3((24, 0, 0)), "pe_d": V3((-11, 0, 5)), "braco_e": V3((0, 0, 9)), "braco_d": V3((0, 0, -9))},
                               "balanco": {"tronco": V3((0, 6, 3)), "braco_e": V3((6, 0, 4)), "braco_d": V3((6, 0, 4))}},
                        acessorios=["capa_de_chuva", "bone_aba_alta", "fone_de_latinhas", "caixinha_de_som"], escala=0.8)),
    dict(id="marrom", nome="Marrom", estilo="a punk",
         shape_proprio="deck_hardcore", cor_da_fala=(0.7, 0.95, 0.35), tom_da_voz=1.0,
         frase="Indígena, punk e barulhenta. Resolve no braço e pede bis.",
         resumo_passiva="Soco seguido dói mais", resumo_exclusivo="Pulo que deixa tonto", resumo_poder="Microfonia que machuca", inicial=False, preco=2000, conquista="brigona",
         descricao="Guitarrista da cidade, debochada e brava. O apelido vem do primeiro amplificador, uma caixa marrom de feira. No braço ela é a melhor: socos e chutes doem muito mais.",
         atributos={"dano_a_pe": 0.35, "chance_critico": 0.08, "mult_dano": 0.05, "vida_maxima": 10.0},
         cor_destaque=(0.85, 0.10, 0.15),
         animacao_parado="guarda_arma", animacao_andar="andar", animacao_correr="correr", animacao_comemorar="negar",
         ajuste_postura={"tronco": V3((10, 0, 0)), "braco_e": V3((0, 0, 10)), "braco_d": V3((0, 0, -10))},
         aparencia=dict(rosto={"largura": 1.0, "queixo": 0.002, "queixo_largo": 1.08, "nariz": V2((1.25, 0.95)), "maca": 1.09, "sobrancelha": 1.15, "boca": 1.05, "pescoco_tatuado": True, "piercing": True, "iris": Cor((0.2, 0.11, 0.05))},
                        proporcoes={"cabeca": 1.0, "ombro": 1.08, "quadril": 1.04, "corpo": 1.0, "tronco": 0.98, "pernas": 1.02, "bracos": 1.02,
                                    "grossura_das_pernas": 0.98, "grossura_dos_bracos": 1.02, "maos": 1.1, "pes": 1.14},
                        corpo="feminino", cabelo="Hair_Punk", cor_cabelo=Cor((0.05, 0.045, 0.06)), mecha=Cor((0.35, 0.92, 0.25)),
                        pele=Cor((0.56, 0.35, 0.22)), camisa=Cor((0.24, 0.36, 0.56)), jaqueta_jeans=True, tipo_manga=4,
                        estampa_camisa=4, fundo_das_costas=-0.38, detalhe=Cor((0.85, 0.10, 0.15)), detalhe2=Cor((0.10, 0.10, 0.11)),
                        calca=Cor((0.10, 0.10, 0.12)), calca_justa=True, estampa_calca=1, tenis=Cor((0.12, 0.10, 0.10)), altura_tenis=0.3,
                        sola=Cor((0.30, 0.30, 0.30)), jeito={"ritmo": 1.3, "pose": {"tronco": V3((-5, 0, 0)), "cabeca": V3((-4, 0, 0)), "braco_e": V3((0, 0, 8)), "braco_d": V3((0, 0, -8))},
                               "balanco": {"cabeca": V3((8, 0, 0)), "tronco": V3((2, 3, 0))}},
                        acessorios=["amplificador", "remendos", "tatuagens", "corrente"], escala=0.98)),
]


def gerar_personagens():
    limpar_pasta("dados/personagens")
    for d in PERSONAGENS:
        campos = {"id": SN(d["id"])}
        for chave, valor in d.items():
            if chave == "id":
                continue
            if chave.startswith("cor_"):
                campos[chave] = Cor(valor)
            elif chave.startswith("animacao_") or chave == "conquista":
                campos[chave] = SN(valor)
            elif chave == "atributos":
                campos[chave] = {k: float(v) for k, v in valor.items()}
            else:
                campos[chave] = valor
        escrever_tres("dados/personagens/%s.tres" % d["id"], "DadosDoPersonagem",
                      "res://scripts/jogador/dados_do_personagem.gd", campos)


# ---------------------------------------------------------------------------
# GOLPES A PÉ (luta estilo jogo de luta)
# ---------------------------------------------------------------------------
# id, nome, sequência, dano, alcance, área, repulsão, lançamento, atordoamento, impulso, duração, impacto,
# clipe, vel. clipe, pose, com shape, classe, pontos, inicial, descrição
GOLPES = [
    ("soco", "Soco", ["S"], 1.0, 2.4, False, 4.0, 0.0, 0.0, 0.0, 0.32, 0.35, "soco_jab", 1.9, "", False, 1, 40, True,
     "Jab rápido. O básico de quem desceu do skate."),
    ("direto", "Direto", ["S", "S"], 1.4, 2.5, False, 6.0, 0.0, 0.1, 0.0, 0.38, 0.4, "soco_direto", 1.7, "", False, 1, 70, False,
     "Jab e direto encadeados: aperte SOCO duas vezes."),
    ("chute", "Chute Frontal", ["K"], 1.5, 2.6, False, 9.0, 0.0, 0.0, 1.5, 0.45, 0.45, "", 1.0, "chute", False, 2, 80, False,
     "Chute que empurra o zumbi para longe."),
    ("gancho", "Gancho", ["B", "C", "S"], 2.3, 2.4, False, 4.0, 7.0, 0.4, 0.0, 0.5, 0.45, "gancho", 1.25, "", False, 2, 150, False,
     "↓ ↑ SOCO: arremessa o zumbi para o alto."),
    ("rasteira", "Rasteira", ["B", "K"], 1.3, 2.6, True, 3.0, 0.0, 1.3, 2.5, 0.6, 0.35, "carrinho_inicio", 1.3, "", False, 2, 120, False,
     "↓ CHUTE: derruba e atordoa todo mundo em volta."),
    ("voadora", "Voadora", ["C", "C", "K"], 2.8, 2.8, False, 13.0, 1.5, 0.3, 11.0, 0.62, 0.45, "", 1.0, "voadora", False, 3, 250, False,
     "↑ ↑ CHUTE: avança voando com os dois pés na frente."),
    ("investida", "Ombrada", ["C", "C", "S"], 1.9, 2.6, False, 14.0, 0.0, 0.6, 12.0, 0.6, 0.35, "investida", 1.2, "", False, 3, 200, False,
     "↑ ↑ SOCO: atropela a horda com o ombro."),
    ("giratorio", "Chute Giratório", ["E", "D", "K"], 2.4, 3.1, True, 11.0, 0.0, 0.2, 0.0, 0.62, 0.5, "", 1.0, "giratorio", False, 3, 260, False,
     "← → CHUTE: giro completo que varre tudo em volta."),
    ("shape_na_cara", "Shape na Cara", ["X"], 2.2, 3.0, False, 10.0, 0.0, 0.5, 1.0, 0.62, 0.45, "golpe_amplo", 1.35, "", True, 3, 220, False,
     "SHAPE: tira o skate das costas e acerta de lado."),
    ("sequencia_da_quebrada", "Sequência da Quebrada", ["S", "S", "K"], 3.6, 3.0, False, 16.0, 2.0, 0.6, 2.0, 0.7, 0.5, "", 1.0, "giratorio", False, 4, 500, False,
     "SOCO SOCO CHUTE: jab, direto e um giratório de finalização."),
    ("pisao", "Terremoto de Shape", ["B", "B", "X"], 3.2, 4.2, True, 12.0, 4.0, 1.0, 0.0, 0.95, 0.6, "golpe_c", 1.1, "pisao", True, 5, 600, False,
     "↓ ↓ SHAPE: bate o skate no chão e abre uma cratera."),
]


def gerar_golpes():
    limpar_pasta("dados/golpes")
    for (gid, nome, seq, dano, alcance, area, rep, lanc, atord, imp, dur, imp_t, clipe, vclipe, pose, shape, classe, pts, ini,
         desc) in GOLPES:
        escrever_tres(
            "dados/golpes/%s.tres" % gid, "DadosDoGolpe", "res://scripts/combate/dados_do_golpe.gd",
            {
                "id": SN(gid), "nome": nome, "descricao": desc, "sequencia": seq, "dano": float(dano),
                "alcance": float(alcance), "em_area": area, "repulsao": float(rep), "lancamento": float(lanc),
                "atordoamento": float(atord), "impulso": float(imp), "duracao": float(dur),
                "momento_impacto": float(imp_t), "clipe": SN(clipe), "velocidade_clipe": float(vclipe),
                "pose": pose, "com_shape": shape, "classe": classe, "pontos": pts, "inicial": ini, **fitas_e_efeitos.campos(gid, Cor),
            },
        )


# ---------------------------------------------------------------------------
# CONQUISTAS (trilha permanente: latinhas, skatistas, peças do skate e uma ou outra fita de manobra).
# Uma recompensa forte por conquista; quem libera cada manobra está em fitas_e_efeitos.py.
# ---------------------------------------------------------------------------
# id, nome, estatística, meta, ícone, recompensas, descrição
CONQUISTAS = [
    ("primeiro_sangue", "Primeiro Sangue", "abates", 50, "skull", ["latinhas:60"],
     "Abata 50 zumbis."),
    ("mao_pesada", "Mão Pesada", "golpes_a_pe", 20, "hand", ["latinhas:60"],
     "Acerte 20 golpes a pé."),
    ("na_manha", "Na Manha", "manobras", 25, "arrow_rotate", ["manobra:boneless"],
     "Acerte 25 manobras."),
    ("trilheiro", "Trilheiro", "grinds", 10, "arrow_right", ["manobra:boardslide"],
     "Faça 10 grinds em corrimãos e bordas."),
    ("abatedor", "Abatedor", "abates", 150, "dice_skull", ["latinhas:120"],
     "Abata 150 zumbis."),
    ("chute_de_rua", "Chute de Rua", "golpes_a_pe", 60, "pawn_skip", ["latinhas:120"],
     "Acerte 60 golpes a pé."),
    ("combo_5", "Combo de Cinco", "melhor_combo", 5, "tokens_stack", ["manobra:ollie_180"],
     "Faça um combo de 5 manobras."),
    ("brigao", "Brigão", "abates_a_pe", 20, "dice_sword", ["latinhas:120"],
     "Abata 20 zumbis lutando a pé."),
    ("manobreira", "Manobreira", "manobras", 150, "crown_b", ["personagem:rata", "manobra:impossible"],
     "Acerte 150 manobras. Libera a Rata."),
    ("acougue", "Açougue Ambulante", "abates", 400, "exploding", ["peca:deck_biohazard"],
     "Abata 400 zumbis. Libera o shape Risco Biológico."),
    ("voadora", "Voadora", "abates_a_pe", 50, "arrow_diagonal", ["latinhas:150"],
     "Abata 50 zumbis lutando a pé."),
    ("combo_10", "Combo de Dez", "melhor_combo", 10, "tokens_stack", ["peca:deck_raio"],
     "Faça um combo de 10 manobras. Libera o shape Descarga."),
    ("nao_larga_a_pista", "Não Larga a Pista", "melhor_combo", 15, "extra_corrente", ["personagem:fominha"],
     "Faça um combo de 15 manobras. Libera o Fominha."),
    ("rei_do_corrimao", "Rei do Corrimão", "grinds", 50, "structure_tower", ["peca:trucks_titanio"],
     "Faça 50 grinds. Libera os Trucks de Titânio."),
    ("rasteira", "Rasteira", "golpes_a_pe", 150, "shield", ["latinhas:200"],
     "Acerte 150 golpes a pé."),
    ("girador", "Girador", "manobras", 400, "arrow_clockwise", ["peca:rol_ceramica"],
     "Acerte 400 manobras. Libera os Rolamentos de Cerâmica."),
    ("brigona", "Brigona", "abates_a_pe", 100, "fire", ["personagem:marrom"],
     "Abata 100 zumbis lutando a pé. Libera a Marrom."),
    ("cacador_de_minis", "Caçador de Minichefes", "minichefes", 3, "sword", ["peca:trucks_brasa"],
     "Derrote 3 minichefes. Libera os Trucks de Brasa."),
    ("cacador_de_chefes", "Caçador de Chefes", "chefes", 1, "crown_a", ["personagem:tijolo"],
     "Derrote um chefe de fase. Libera o Tijolo."),
    ("combo_a_pe", "Na Sequência", "melhor_sequencia_a_pe", 8, "puzzle", ["latinhas:250"],
     "Acerte 8 golpes a pé seguidos sem parar."),
    ("maratonista", "Maratonista", "tempo_jogado", 2400, "hourglass", ["personagem:corre"],
     "Jogue 40 minutos no total. Libera o Corre."),
    ("combo_20", "Combo de Vinte", "melhor_combo", 20, "tokens_stack", ["manobra:ollie_360"],
     "Faça um combo de 20 manobras."),
    ("especialista", "Especialista", "combos_especiais", 5, "book_open", ["manobra:inward_heelflip"],
     "Dispare 5 combos especiais."),
    ("terremoto", "Terremoto", "abates_a_pe", 250, "campfire", ["latinhas:400"],
     "Abata 250 zumbis lutando a pé."),
    ("sobrevivente", "Sobrevivente", "fases_concluidas", 5, "flag_triangle", ["peca:deck_bode"],
     "Conclua 5 fases. Libera o Shape do Bode."),
    ("exterminador", "Exterminador", "abates", 1500, "cards_skull", ["peca:deck_raio_x"],
     "Abata 1.500 zumbis. Libera o shape Raio-X."),
    ("elite_da_quebrada", "Elite da Quebrada", "elites", 10, "award", ["latinhas:400"],
     "Abata 10 zumbis de elite."),
    ("sucateiro", "Ferro-Velho", "latinhas_totais", 2500, "resource_iron", ["peca:trucks_latinha"],
     "Junte 2.500 latinhas ao longo das corridas. Libera os Trucks de Latinha."),
    ("pacto_com_o_asfalto", "Pacto com o Asfalto", "combos_15", 25, "cards_skull", ["manobra:skate_or_die"],
     "Feche 25 combos de 15 ou mais. Libera a Maldita Skate or Die."),
    ("chifre_quente", "Chifre Quente", "manobras_fortes_bode", 150, "fire", ["manobra:chifrada_do_capeta"],
     "Com o Bode, acerte 150 Lendárias ou Especialistas. Libera a Chifrada do Capeta."),
    ("coroa_de_esgoto", "Coroa de Esgoto", "variedade_rata", 12, "crown_a", ["manobra:rei_dos_ratos"],
     "Com a Rata, faça um combo com 12 manobras diferentes. Libera o Rei dos Ratos."),
    ("alvara_vencido", "Alvará Vencido", "abates_tijolo", 1000, "dice_skull", ["manobra:embargo_total"],
     "Com o Tijolo, abata 1.000 zumbis. Libera o Embargo Total."),
    ("cinco_estrelas", "Cinco Estrelas", "latinhas_corre", 6000, "award", ["manobra:entrega_final"],
     "Com o Corre, pegue 6.000 latinhas. Libera a Entrega Final."),
    ("ultima_musica", "Última Música", "chefes_a_pe_marrom", 1, "sword", ["manobra:roda_infernal"],
     "Com a Marrom, derrote um chefe terminando a pé. Libera a Roda Infernal."),
    ("mae_ja_chamou", "A Mãe Já Chamou", "combos_15_fominha", 10, "hourglass", ["manobra:so_mais_uma"],
     "Com o Fominha, feche 10 combos de 15 ou mais. Libera a Maldita Só Mais Uma."),
    ("lenda", "Lenda do Apocalipse", "vitorias", 1, "crown_a", ["latinhas:1000"],
     "Vença o Marco Zero."),
]


def gerar_conquistas():
    limpar_pasta("dados/conquistas")
    for ordem, (cid, nome, estat, meta, icone, recompensas, desc) in enumerate(CONQUISTAS):
        escrever_tres(
            "dados/conquistas/%s.tres" % cid, "DadosDaConquista", "res://scripts/progressao/dados_da_conquista.gd",
            {
                "id": SN(cid), "nome": nome, "descricao": desc, "estatistica": estat, "meta": float(meta),
                "icone": icone, "recompensas": recompensas, "ordem": ordem,
            },
        )


if __name__ == "__main__":
    gerar_manobras()
    gerar_combos()
    gerar_inimigos()
    gerar_chefes()
    gerar_melhorias()
    gerar_permanentes()
    gerar_componentes()
    gerar_fases()
    gerar_dificuldades()
    gerar_personagens()
    gerar_golpes()
    gerar_conquistas()
    print("Dados gerados com sucesso em", os.path.join(RAIZ, "dados"))
