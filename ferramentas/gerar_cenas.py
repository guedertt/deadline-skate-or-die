# -*- coding: utf-8 -*-
"""
Gera as cenas (.tscn) do projeto DEADLINE: SKATE OR DIE.

As cenas são simples (a maior parte da montagem acontece nos scripts), então mantê-las
geradas garante consistência de nomes de nós e caminhos. Rode a partir da raiz do projeto:

    python ferramentas/gerar_cenas.py
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

CONTROLE_TELA_CHEIA = (
    "layout_mode = 3\nanchors_preset = 15\nanchor_right = 1.0\nanchor_bottom = 1.0\n"
    "grow_horizontal = 2\ngrow_vertical = 2\n"
)


class Cena:
    def __init__(self):
        self.externos = []  # (tipo, caminho)
        self.subs = []      # (tipo, id, propriedades)
        self.nos = []       # texto

    def ext(self, tipo, caminho):
        for i, (t, c) in enumerate(self.externos):
            if c == caminho:
                return 'ExtResource("%d")' % (i + 1)
        self.externos.append((tipo, caminho))
        return 'ExtResource("%d")' % len(self.externos)

    def sub(self, tipo, ident, propriedades):
        self.subs.append((tipo, ident, propriedades))
        return 'SubResource("%s")' % ident

    def no(self, nome, tipo=None, pai=None, script=None, instancia=None, props="", grupos=None):
        cabecalho = '[node name="%s"' % nome
        if tipo:
            cabecalho += ' type="%s"' % tipo
        if pai is not None:
            cabecalho += ' parent="%s"' % pai
        if instancia:
            cabecalho += " instance=%s" % self.ext("PackedScene", instancia)
        if grupos:
            cabecalho += " groups=[%s]" % ", ".join('"%s"' % g for g in grupos)
        cabecalho += "]\n"
        # O script vem antes das propriedades exportadas dele (mesma ordem que o editor salva).
        corpo = ""
        if script:
            corpo += "script = %s\n" % self.ext("Script", script)
        corpo += props
        self.nos.append(cabecalho + corpo)

    def texto(self):
        partes = ["[gd_scene load_steps=%d format=3]\n" % (len(self.externos) + len(self.subs) + 1)]
        for i, (tipo, caminho) in enumerate(self.externos):
            partes.append('[ext_resource type="%s" path="%s" id="%d"]\n' % (tipo, caminho, i + 1))
        for tipo, ident, propriedades in self.subs:
            partes.append('[sub_resource type="%s" id="%s"]\n%s' % (tipo, ident, propriedades))
        partes.extend(self.nos)
        return "\n".join(partes)


def salvar(caminho, cena):
    completo = os.path.join(RAIZ, caminho)
    os.makedirs(os.path.dirname(completo), exist_ok=True)
    with open(completo, "w", encoding="utf-8", newline="\n") as arquivo:
        arquivo.write(cena.texto())
    print("cena:", caminho)


def cena_simples(caminho, nome, tipo, script, props=""):
    c = Cena()
    c.no(nome, tipo, script=script, props=props)
    salvar(caminho, c)


def main():
    # --- principal ---------------------------------------------------------------------------
    cena_simples("cenas/principal/inicializacao.tscn", "Inicializacao", "Control",
                 "res://scripts/sistemas/inicializacao.gd", CONTROLE_TELA_CHEIA)

    c = Cena()
    c.no("Jogo", "Node3D", script="res://scripts/fases/gerenciador_de_fases.gd")
    c.no("Ambiente", pai=".", instancia="res://cenas/ambientes/ambiente.tscn")
    c.no("GerenciadorDeInimigos", "Node3D", ".", "res://scripts/inimigos/gerenciador_de_inimigos.gd")
    c.no("GerenciadorDeChefes", "Node", ".", "res://scripts/chefes/gerenciador_de_chefes.gd")
    c.no("SistemaDeDificuldade", "Node", ".", "res://scripts/fases/sistema_de_dificuldade.gd")
    c.no("SistemaDeOndas", "Node", ".", "res://scripts/fases/sistema_de_ondas.gd")
    c.no("SistemaDeMelhorias", "Node", ".", "res://scripts/progressao/sistema_de_melhorias.gd")
    c.no("SistemaDeXP", "Node", ".", "res://scripts/progressao/sistema_de_xp.gd")
    c.no("SistemaDePontuacao", "Node", ".", "res://scripts/progressao/sistema_de_pontuacao.gd")
    c.no("SistemaDeRecompensas", "Node3D", ".", "res://scripts/progressao/sistema_de_recompensas.gd")
    c.no("Tutorial", "Node", ".", "res://scripts/fases/tutorial.gd")
    c.no("Efeitos", "Node3D", ".", grupos=["efeitos"])
    c.no("FiltroRetro", pai=".", instancia="res://cenas/efeitos/filtro_retro.tscn")
    c.no("Interface", "CanvasLayer", ".", props="layer = 2\n")
    c.no("HUD", pai="Interface", instancia="res://cenas/interfaces/hud.tscn")
    c.no("TelaDeMelhorias", pai="Interface", instancia="res://cenas/interfaces/tela_de_melhorias.tscn")
    c.no("TelaDeFaseConcluida", pai="Interface", instancia="res://cenas/interfaces/tela_de_fase_concluida.tscn")
    c.no("TelaDeGameOver", pai="Interface", instancia="res://cenas/interfaces/tela_de_game_over.tscn")
    c.no("MenuDePausa", pai="Interface", instancia="res://cenas/menus/menu_de_pausa.tscn")
    salvar("cenas/principal/jogo.tscn", c)

    # --- jogador -------------------------------------------------------------------------------
    c = Cena()
    capsula = c.sub("CapsuleShape3D", "capsula", "radius = 0.32\nheight = 1.7\n")
    c.no("Jogador", "CharacterBody3D", script="res://scripts/jogador/controlador_do_jogador.gd")
    c.no("Colisao", "CollisionShape3D", ".", props="transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.85, 0)\nshape = %s\n" % capsula)
    c.no("Movimentacao", "Node", ".", "res://scripts/jogador/movimentacao.gd")
    c.no("ControladorDoSkate", "Node", ".", "res://scripts/jogador/controlador_do_skate.gd")
    c.no("SistemaDeManobras", "Node", ".", "res://scripts/manobras/sistema_de_manobras.gd")
    c.no("SistemaDeCombos", "Node", ".", "res://scripts/manobras/sistema_de_combos.gd")
    c.no("SistemaDeCombate", "Node", ".", "res://scripts/combate/sistema_de_combate.gd")
    c.no("HabilidadesEspeciais", "Node", ".", "res://scripts/combate/habilidades_especiais.gd")
    c.no("AnimacoesDoJogador", "Node", ".", "res://scripts/jogador/animacoes_do_jogador.gd")
    c.no("CameraDoJogador", "Node3D", ".", "res://scripts/jogador/camera_do_jogador.gd")
    salvar("cenas/jogador/jogador.tscn", c)

    # --- inimigos, chefes, itens -----------------------------------------------------------------
    cena_simples("cenas/inimigos/zumbi.tscn", "Zumbi", "CharacterBody3D", "res://scripts/inimigos/controlador_de_inimigos.gd")
    cena_simples("cenas/inimigos/projetil.tscn", "Projetil", "Node3D", "res://scripts/inimigos/projetil_inimigo.gd")
    cena_simples("cenas/chefes/chefe.tscn", "Chefe", "CharacterBody3D", "res://scripts/chefes/controlador_de_chefes.gd")
    for arquivo, nome, tipo in [("radio_pirata", "RadioPirata", 0), ("caixa_de_suprimentos", "CaixaDeSuprimentos", 1),
                                ("muro_de_grafite", "MuroDeGrafite", 2)]:
        cena_simples("cenas/itens/%s.tscn" % arquivo, nome, "Node3D", "res://scripts/fases/interativo.gd",
                     "tipo = %d\n" % tipo)

    # --- ambiente, pistas, efeitos ---------------------------------------------------------------
    cena_simples("cenas/ambientes/ambiente.tscn", "Ambiente", "Node3D", "res://scripts/fases/sistema_de_clima.gd")
    for arquivo, nome in [("pista_velha", "PistaVelha"), ("cidade_morta", "CidadeMorta"),
                          ("zona_industrial", "ZonaIndustrial"), ("subterraneo", "Subterraneo"),
                          ("ultimo_parque", "UltimoParque")]:
        cena_simples("cenas/pistas/%s.tscn" % arquivo, nome, "Node3D", "res://scripts/fases/cenarios/%s.gd" % arquivo)

    c = Cena()
    material = c.sub("ShaderMaterial", "material_filtro",
                     'shader = %s\nshader_parameter/tamanho_pixel = 2.0\nshader_parameter/niveis_cor = 28.0\n'
                     'shader_parameter/vinheta = 0.35\nshader_parameter/aberracao = 0.6\n'
                     % c.ext("Shader", "res://recursos/shaders/filtro_retro.gdshader"))
    c.no("FiltroRetro", "CanvasLayer", script="res://scripts/visual/filtro_retro.gd", props="layer = -1\n")
    c.no("Tela", "ColorRect", ".", props="material = %s\n%smouse_filter = 2\n" % (material, CONTROLE_TELA_CHEIA))
    salvar("cenas/efeitos/filtro_retro.tscn", c)

    # --- interfaces ----------------------------------------------------------------------------------
    for arquivo, nome, script in [
        ("hud", "HUD", "res://scripts/interfaces/hud.gd"),
        ("tela_de_melhorias", "TelaDeMelhorias", "res://scripts/interfaces/tela_de_melhorias.gd"),
        ("tela_de_fase_concluida", "TelaDeFaseConcluida", "res://scripts/interfaces/tela_de_fase_concluida.gd"),
        ("tela_de_game_over", "TelaDeGameOver", "res://scripts/interfaces/tela_de_game_over.gd"),
    ]:
        cena_simples("cenas/interfaces/%s.tscn" % arquivo, nome, "Control", script, CONTROLE_TELA_CHEIA + "mouse_filter = 2\n")

    cena_simples("cenas/menus/menu_de_pausa.tscn", "MenuDePausa", "Control", "res://scripts/interfaces/menu_de_pausa.gd", CONTROLE_TELA_CHEIA)
    cena_simples("cenas/menus/menu_de_configuracoes.tscn", "MenuDeConfiguracoes", "Control",
                 "res://scripts/interfaces/menu_de_configuracoes.gd", CONTROLE_TELA_CHEIA)

    c = Cena()
    c.no("MenuPrincipal", "Node3D")
    c.no("Ambiente", pai=".", instancia="res://cenas/ambientes/ambiente.tscn")
    c.no("Cenario", "Node3D", ".", "res://scripts/interfaces/cenario_do_menu.gd")
    c.no("FiltroRetro", pai=".", instancia="res://cenas/efeitos/filtro_retro.tscn")
    c.no("Interface", "CanvasLayer", ".", props="layer = 2\n")
    c.no("Menu", "Control", "Interface", "res://scripts/interfaces/menu_principal.gd",
         props=CONTROLE_TELA_CHEIA + 'cenario_path = NodePath("../../Cenario")\n')
    salvar("cenas/menus/menu_principal.tscn", c)

    c = Cena()
    c.no("Garagem", "Node3D")
    c.no("Vitrine", "Node3D", ".", "res://scripts/skate/vitrine_do_skate.gd")
    c.no("FiltroRetro", pai=".", instancia="res://cenas/efeitos/filtro_retro.tscn")
    c.no("Interface", "CanvasLayer", ".", props="layer = 2\n")
    c.no("Personalizacao", "Control", "Interface", "res://scripts/skate/personalizacao_do_skate.gd",
         props=CONTROLE_TELA_CHEIA + 'mouse_filter = 2\nvitrine_path = NodePath("../../Vitrine")\n')
    salvar("cenas/menus/garagem.tscn", c)


if __name__ == "__main__":
    main()
