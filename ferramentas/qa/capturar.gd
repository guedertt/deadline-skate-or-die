extends SceneTree
## QA visual: abre cenas com gráficos, simula entradas e salva capturas de tela (PNG).
## Rode por ferramentas/qa/foto_jogo.sh (ROTEIRO=<nome>, veja os roteiros no match abaixo).
## Nunca grava o salvamento do jogador (Salvamento.gravacao_ativa = false).

const ARENA_DE_FOTO := Vector3(0, 0.3, 14)
var _cam_recheio: Camera3D
var passos: Array = []
var indice := 0
var espera := 0.0
var pasta := ""
var pronto := false
var ocupado := false

var _quadros: Array = []

func _ponto_aceso(onde: Vector3, cor: Color, lado: float) -> void:
	var ponto := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(lado, 0.2, lado)
	ponto.mesh = caixa
	var tinta := StandardMaterial3D.new()
	tinta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tinta.no_depth_test = true
	tinta.albedo_color = cor
	ponto.material_override = tinta
	current_scene.add_child(ponto)
	ponto.global_position = onde


func _initialize() -> void:
	pasta = OS.get_environment("PASTA_FOTOS")
	var roteiro := OS.get_environment("ROTEIRO")
	match roteiro:
		"cartas":
			# As quatro raridades juntas (entrada, paradas e escolha) e os piores casos de texto.
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"], ["foto", "cartas_0"],
				["carta", ["lixa_afiada", "fusao_inferno_de_rojao", "giro_mortal", "poder_boombox"]]]
			for k in 7:
				passos.append_array([["esperar", 0.12], ["foto", "cartas_entrada_%d" % k]])
			passos.append_array([["esperar", 1.0], ["foto", "cartas_quatro"], ["foco_carta", 2], ["esperar", 0.3], ["foto", "cartas_foco"], ["escolher_carta", 1]])
			for k in 5:
				passos.append_array([["esperar", 0.09], ["foto", "cartas_escolha_%d" % k]])
			passos.append_array([["esperar", 0.6], ["foto", "cartas_volta"],
				["melhorias", {"aterrissagem_sismica": 2, "rolamentos_turbinados": 4, "folego_de_combo": 2, "corrente_de_combos": 4}],
				["carta", ["aterrissagem_sismica", "rolamentos_turbinados", "folego_de_combo", "corrente_de_combos"]], ["esperar", 1.6], ["foto", "cartas_marcos"],
				["carta", ["poder_trilha_de_gasolina", "joelheiras", "poder_chuva_de_tijolos", "fusao_show_de_alta_tensao"]], ["esperar", 1.6], ["foto", "cartas_nomes"],
				["carta", ["_cura", "_latinhas"]], ["esperar", 1.4], ["foto", "cartas_bonus"], ["sair"]])
		"toque":  # celular (rode com TOQUE=1): na fase, no skate, a pé, com dedos de verdade, o mapa e a pausa
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"], ["foto", "tq_fase"],
				["dedo", 0, Vector2(0.12, 0.8), true], ["mexer", 0, Vector2(0.12, 0.62)], ["esperar", 1.4], ["dedo", 1, Vector2(-98, -98), true], ["esperar", 0.12], ["foto", "tq_ollie"],
				["dedo", 1, Vector2(-98, -98), false], ["dedo", 0, Vector2(0.12, 0.62), false], ["esperar", 1.5], ["escolher"], ["esperar", 1.2], ["metodo_toque", "_oferta", "ABRIR O BAÚ"], ["metodo_toque", "_tem_maldita", true], ["metodo_toque", "_combo", 12],
				["esperar", 0.4], ["foto", "tq_tudo"], ["metodo_toque", "_oferta", ""], ["metodo_toque", "_combo", 0],
				["dedo", 2, Vector2(-306, -290), true], ["esperar", 0.1], ["dedo", 2, Vector2(-306, -290), false], ["esperar", 1.0], ["foto", "tq_a_pe"],
				["mapa_estado", "meio"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 3.0], ["foto", "tq_mapa"], ["sair"]]
		"mochila":
			# Vazia, com 12 e com 25 itens (e todos os que existem).
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"], ["abrir_mochila"], ["esperar", 0.6], ["foto", "mochila_0"], ["abrir_mochila"]]
			for quantos in [12, 25, 46]:
				passos.append_array([["encher_mochila", quantos], ["esperar", 0.4], ["abrir_mochila"], ["esperar", 0.7], ["foto", "mochila_%d" % quantos],
					["item_da_mochila", quantos - 2], ["esperar", 0.5], ["foto", "mochila_%d_b" % quantos], ["abrir_mochila"], ["esperar", 0.2]])
			passos.append_array([["foto", "mochila_hud"], ["pausar_jogo"], ["esperar", 0.7], ["foto", "mochila_pausa"], ["sair"]])
		"o_que_vai":  # fim de fase: a escolha das 3, a manobra nova no topo, a filmadora no respiro e as etiquetas de melhoria sozinha
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"], ["dar_fita", "manobra:hardflip"], ["esperar", 0.7], ["foto", "ov_manobra"],
				["dar_fita", "golpe:gancho"], ["melhorias_sozinhas", 7], ["esperar", 0.25], ["foto", "ov_sozinhas_voando"], ["esperar", 0.6], ["foto", "ov_sozinhas"], ["esperar", 3.0],
				["respiro"], ["esperar", 4.0], ["foto", "ov_filmadora"], ["pular_fitas"], ["esperar", 0.5], ["encher_mochila", 14], ["mochila_da_escolha"], ["esperar", 0.7], ["foto", "ov_escolha_0"],
				["marcar_da_escolha", [0, 3, 7]], ["esperar", 0.5], ["foto", "ov_escolha_3"], ["sair"]]
		"bonito":  # o estilo ESTILO de perto: chuva de noite, zumbis, piscinas do Glub Park e o mar do mapa
			passos = [["sem_fitas"], ["tutorial_visto"], ["qualidade", 3], ["video", "estilo", int(OS.get_environment("ESTILO"))], ["fase", 0], ["esperar", 2.5], ["sem_ondas"], ["zumbis", 5], ["esperar", 0.4], ["congelar"],
				["camera_no_jogador", Vector3(1.6, 1.3, 2.6)], ["esperar", 0.4], ["foto", "bo_perto"], ["chover"], ["hora", 1.0], ["esperar", 1.0], ["foto", "bo_perto_noite"],
				["camera", Vector3(-14, 2.2, 22), Vector3(4, 0.6, 4)], ["esperar", 0.6], ["foto", "bo_chuva"], ["hora", 0.25], ["esperar", 0.6], ["foto", "bo_chuva_dia"],
				["fase", 3], ["esperar", 2.5], ["sem_ondas"], ["camera", Vector3(20, 12, -26), Vector3(-6, -1, -60)], ["esperar", 0.5], ["foto", "bo_piscina"], ["sair"]]
		"bonito_mapa":  # o mar de Glub do mapa no estilo ESTILO
			passos = [["sem_fitas"], ["qualidade", 3], ["video", "estilo", int(OS.get_environment("ESTILO"))], ["mapa_estado", "completo"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 2.0], ["foto", "bo_mapa"], ["sair"]]
		"estilos":  # a FASE cheia nos três estilos, de tarde e de noite (NIVEL = predefinição)
			passos = [["tutorial_visto"], ["qualidade", int(OS.get_environment("NIVEL"))], ["video", "intensidade_retro", 0.5], ["fase", int(OS.get_environment("FASE"))], ["esperar", 3.0], ["sem_ondas"], ["zumbis", 24], ["esperar", 0.6], ["congelar"]]
			for hora_do_dia in [0.0, 1.0]:
				passos.append(["hora", hora_do_dia])
				for e in [1, 2, 0]:
					passos.append_array([["video", "estilo", e], ["esperar", 0.8], ["foto", "es%s_%s_%d" % [OS.get_environment("FASE"), "dia" if hora_do_dia == 0.0 else "noite", e]]])
			passos.append(["sair"])
		"aba_de_video":  # os três cartões, as opções, a pergunta e o detectar
			passos = [["sem_fitas"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0], ["metodo_menu", "_abrir_configuracoes"], ["esperar", 0.5], ["aba", 1], ["esperar", 1.2], ["foto", "av_estilo"],
				["rolar_video", "brilho"], ["foto", "av_tela"], ["rolar_video", "antisserrilhado"], ["foto", "av_qualidade"], ["rolar_video", "mostrar_fps"], ["foto", "av_desempenho"],
				["na_aba_de_video", "_perguntar"], ["esperar", 0.4], ["foto", "av_ficou_bom"], ["na_aba_de_video", "responder", true], ["video", "mostrar_fps", 2],
				["na_aba_de_video", "detectar"], ["esperar", 9.0], ["foto", "av_detectou"], ["medidas_de_video"], ["sair"]]
		"forca":
			# A mesma manobra com a corrida no começo e com a montagem pronta; depois a explosão de nível.
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"]]
			for quando in ["fraco", "forte"]:
				if quando == "forte":
					passos.append(["corrida_forte"])
				passos.append_array([["zumbis_anel", 10], ["esperar", 0.5], ["manobra_direta", "heelflip"], ["esperar", 0.1], ["foto", "forca_%s_1" % quando],
					["esperar", 0.18], ["foto", "forca_%s_2" % quando], ["esperar", 1.2]])
			passos.append_array([["zumbis_anel", 10], ["esperar", 0.5], ["explosao_de_nivel"], ["esperar", 0.1], ["foto", "forca_nivel_1"], ["esperar", 0.15], ["foto", "forca_nivel_2"], ["sair"]])
		"bizarros":  # os seis tipos na FASE, de perto, de noite a 25 m e a horda
			passos = [["sem_fitas"], ["tutorial_visto"], ["fase", int(OS.get_environment("FASE"))], ["esperar", 2.5], ["sem_ondas"], ["um_de_cada", 5.0], ["esperar", 0.5], ["esperar", 0.3], ["foto", "bz%s_perto" % OS.get_environment("FASE")],
				["hora", 1.0], ["esperar", 0.5], ["foto", "bz%s_noite" % OS.get_environment("FASE")], ["um_de_cada", 25.0], ["esperar", 0.5], ["foto", "bz%s_longe" % OS.get_environment("FASE")], ["sair"]]
		"sufoco_atos":  # o vermelho crescendo na FASE e a luz da manhã
			passos = [["sem_fitas"], ["tutorial_visto"], ["fase", int(OS.get_environment("FASE"))], ["esperar", 2.5], ["sem_xp"], ["comecar_sufoco"], ["esperar", 0.6], ["invencivel"]]
			for t in [20, 75, 122, 172]:
				passos.append_array([["ao_sufoco", float(t)], ["esperar", 3.0], ["foto", "sa%s_%d" % [OS.get_environment("FASE"), t]]])
			passos.append_array([["ao_sufoco", 179.9], ["esperar", 2.0], ["foto", "sa%s_manha" % OS.get_environment("FASE")], ["sair"]])
		"sufoco":
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["sem_xp"], ["chefe"], ["esperar", 7.0], ["foto", "sufoco_chefe"], ["matar_chefes"], ["esperar", 2.75], ["foto", "sufoco_caindo"],
				["esperar", 1.0], ["foto", "sufoco_inicio"], ["ao_sufoco", 9.8], ["esperar", 2.0], ["ver_saida"], ["esperar", 0.5], ["foto", "sufoco_portao"],
				["pressionar", "interagir"], ["esperar", 0.6], ["foto", "sufoco_segurando"], ["camera_no_portao"], ["esperar", 0.3], ["foto", "sufoco_portao_perto"], ["camera_do_jogo"], ["soltar", "interagir"],
				["ao_sufoco", 100.0], ["esperar", 1.0], ["foto", "sufoco_meio"], ["ao_sufoco", 165.0], ["esperar", 1.0], ["foto", "sufoco_fim"], ["sair"]]
		"dificuldade":
			passos = [["liberar_alguns"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0], ["metodo_menu", "_abrir_selecao"], ["esperar", 2.5], ["foto", "dificuldade_selecao"],
				["fase", 1], ["esperar", 3.0], ["corrida_forte"], ["melhoria_no_nivel", "lixa_afiada", 2], ["melhoria_no_nivel", "olho_de_lince", 2], ["carta", ["lixa_afiada", "impacto_amplo", "olho_de_lince"]], ["esperar", 1.0], ["foto", "dificuldade_carta"],
				["escolher"], ["esperar", 0.6], ["pausar_jogo"], ["esperar", 1.2], ["foto", "dificuldade_pausa"], ["sair"]]
		"fitas":
			# SO=id mostra só a filmadora daquele movimento.
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 2.0], ["tab"], ["esperar", 0.8]]
			var so := OS.get_environment("SO")
			if so == "":
				passos.append_array([["foto", "fitas_1"], ["fita", "fifty_fifty"], ["esperar", 0.6], ["foto", "fitas_2"], ["fita", "kickflip"], ["esperar", 0.6], ["foto", "fitas_3"]])
			else:
				passos.append(["liberar_manobras"])
				passos.append_array([["tab"], ["esperar", 0.3], ["tab"], ["esperar", 0.5]])
				for id in ["shape_na_cara", "varial_heelflip", "roda_infernal", "smith_grind"]:
					passos.append_array([["fita", id], ["esperar", 0.5], ["foto", "fitas_" + id]])
				passos.append_array([["controles_da_lista"], ["esperar", 0.5], ["foto", "fitas_controles"]])
			for id in (so.split(",") if so != "" else PackedStringArray(["kickflip"])):
				passos.append_array([["fita", id, true], ["esperar", 0.75], ["relogio_da_fita", 0.45], ["foto", "filme_" + id]])
				if OS.get_environment("QUADROS") != "":
					for q in [0.6, 0.8, 1.0, 1.2, 1.5]:
						passos.append_array([["relogio_da_fita", q], ["foto", "filme_%s_%d" % [id, q * 100]]])
			passos.append(["sair"])
		"remar":
			passos = [["fase", 0], ["esperar", 2.5], ["medir_pernas", "parado"], ["pressionar", "mover_frente"], ["seguir_lado", 3.0], ["esperar", 0.2]]
			for i in 9:
				passos.append(["quadro"]); passos.append(["esperar", 0.07])
			passos += [["medir_pernas", "remando"], ["folha", "remar"], ["soltar", "mover_frente"], ["sair"]]
		"ceu":
			var fase_c := int(OS.get_environment("FASE"))
			passos = [["fase", fase_c], ["esperar", 3.0], ["sem_xp"], ["segurar", "mover_frente", 1.2 if fase_c != 3 else 0.2], ["esperar", 0.8]]
			for h in [0.0, 0.25, 0.4, 0.55, 1.0, 1.85]:
				passos += [["hora", h], ["esperar", 0.5], ["foto", "ceu%d_%03d" % [fase_c, int(h * 100)]]]
			passos += [["camera", Vector3(-40, 3, 36), Vector3(40, 1, 32)], ["hora", 1.0], ["esperar", 0.6], ["foto", "ceu%d_rua_noite" % fase_c], ["sair"]]
		"ollie":
			passos = [["fase", 0], ["esperar", 2.5], ["pressionar", "mover_frente"], ["esperar", 1.6], ["seguir_lado", 3.0], ["esperar", 0.1], ["apertar", "pular"]]
			for i in 9:
				passos.append(["quadro"]); passos.append(["esperar", 0.05])
			passos += [["folha", "ollie"], ["soltar", "mover_frente"], ["sair"]]
		"freio":
			passos = [["fase", 0], ["esperar", 2.5], ["pressionar", "mover_frente"], ["pressionar", "acelerar"], ["esperar", 2.2], ["soltar", "acelerar"], ["soltar", "mover_frente"],
				["seguir_lado", 3.0], ["pressionar", "frear"], ["esperar", 0.15]]
			for i in 6:
				passos.append(["quadro"]); passos.append(["esperar", 0.1])
			passos += [["medir_pernas", "freando"], ["soltar", "frear"], ["pressionar", "mover_frente"], ["pressionar", "acelerar"], ["esperar", 2.0], ["soltar", "acelerar"],
				["pressionar", "frear"], ["esperar", 0.15]]
			for i in 6:
				passos.append(["quadro"]); passos.append(["esperar", 0.1])
			passos += [["medir_pernas", "derrapando"], ["folha", "freio"], ["soltar", "frear"], ["soltar", "mover_frente"], ["sair"]]
		"retratos":
			# Folha dos 5 skatistas × todas as expressões e folha dos 4 estágios de estrago.
			passos = [["sem_fitas"], ["liberar_tudo"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 1.0], ["folha_de_retratos", false], ["esperar", 1.0], ["enquadrar_retratos"], ["esperar", 0.2], ["foto", "retratos_expressoes"],
				["folha_de_retratos", true], ["esperar", 1.2], ["foto", "retratos_estrago"], ["sair"]]
		"hud_cheio":
			passos = [["liberar_tudo"], ["fase", 0], ["esperar", 3.6], ["sem_ondas"], ["hud_cheio"], ["esperar", 0.45], ["foto", "hud_cheio"], ["esperar", 0.6], ["foto", "hud_cheio_2"], ["sair"]]
		"sucata":
			# Folha dos 3 tipos de botão × 4 estados, as teclas (teclado e controle) e as chapas.
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 1.0], ["folha_de_sucata"], ["esperar", 0.8], ["foto", "sucata"], ["sair"]]
		"e02":
			passos = [["salvo_demo"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0], ["foto", "e02_loja"], ["tecla", "mover_direita"], ["esperar", 1.5], ["foto", "e02_loja_usou"],
				["tecla", "ui_cancel"], ["esperar", 0.9], ["foto", "e02_esc"], ["metodo_menu", "_abrir_configuracoes"], ["esperar", 0.7], ["foto", "e02_config"], ["aba", 0], ["esperar", 0.4], ["foto", "e02_config_jogo"],
				["aba", 3], ["esperar", 0.4], ["foto", "e02_config_teclas"],
				["cena", "res://cenas/menus/garagem.tscn"], ["esperar", 2.0], ["foto", "e02_garagem"], ["mapa_estado"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 4.0], ["foto", "e02_mapa"], ["sair"]]
		"e02_fase":
			passos = [["sem_tutorial_visto"], ["fase", 0], ["esperar", 4.0], ["foto", "e02_hud"], ["tab"], ["esperar", 0.7], ["foto", "e02_golpes"], ["tab"], ["esperar", 0.3],
				["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.7], ["foto", "e02_pausa"],
				["no_arg", "Interface/MenuDePausa", "_confirmar", "Abandonar a corrida? As latinhas coletadas serão guardadas."], ["esperar", 0.7], ["foto", "e02_confirma"],
				["no", "Interface/MenuDePausa", "_cancelar_confirmacao"], ["no", "Interface/MenuDePausa", "fechar"], ["esperar", 0.4], ["xp"], ["esperar", 1.0], ["foto", "e02_cartas"], ["escolher"],
				["morrer"], ["esperar", 8.0], ["foto", "e02_morte"], ["sair"]]
		"menu":
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 4.0], ["foto", "menu"],
				["metodo_menu", "_abrir_selecao"], ["esperar", 1.0], ["foto", "menu_selecao"],
				["cena", "res://cenas/menus/garagem.tscn"], ["esperar", 2.5], ["foto", "garagem"], ["sair"]]
		"inicio":
			passos = [["cena", "res://cenas/principal/inicializacao.tscn"], ["esperar", 7.0], ["foto", "inicio"], ["sair"]]
		"sair_menu":
			passos = [["cena", "res://cenas/principal/inicializacao.tscn"], ["esperar", 7.0], ["metodo_menu", "_sair"], ["esperar", 5.0], ["sair"]]
		"vazamento":
			# Vinte voltas trocando de fase, de estilo e de tela: objetos, nós, órfãos e memória têm de ficar parados. A
			# conta é sempre na loja em PS1, para comparar igual com igual. As seis primeiras voltas enchem os caches.
			passos = [["tutorial_visto"], ["sem_fitas"]]
			var telas_v := ["conquistas", "desbloqueios", "estatisticas", "cutscenes"]
			for volta in 20:
				passos.append_array([["video", "estilo", 1], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 1.2],
					["abrir_menu", "res://scripts/interfaces/tela_de_%s.gd" % telas_v[volta % 4]], ["esperar", 0.5], ["fechar_sobre"], ["esperar", 0.4], ["contar", "volta %d" % (volta + 1)],
					["cena", "res://cenas/menus/mapa_mundi.tscn"] if volta % 2 == 1 else ["esperar", 0.1], ["esperar", 0.6], ["fase", volta % 6], ["esperar", 1.0],
					["video", "estilo", volta % 3], ["esperar", 0.6]])
			passos.append_array([["video", "estilo", 1], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["contar", "fim"], ["sair"]])
		"menus_da_loja":
			# As telas que abrem dentro da loja.
			passos = [["liberar_tudo"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0]]
			for tela in ["conquistas", "desbloqueios", "estatisticas", "cutscenes"]:
				passos.append_array([["abrir_menu", "res://scripts/interfaces/tela_de_%s.gd" % tela], ["esperar", 1.0], ["foto", "tela_" + tela], ["fechar_sobre"], ["esperar", 0.3]])
			passos.append(["sair"])
		"hud":
			passos = [["fase", 0], ["esperar", 3.0], ["zumbis", 5], ["esperar", 0.3], ["matar_zumbis"], ["esperar", 0.2], ["latinhas_perto", 4], ["esperar", 0.5], ["foto", "hud_abates"],
				["pressionar", "mover_frente"], ["esperar", 1.6], ["apertar", "pular"], ["esperar", 0.12], ["apertar", "manobra_flip"], ["esperar", 0.55], ["foto", "hud_manobra"],
				["apertar", "pular"], ["esperar", 0.12], ["apertar", "manobra_giro"], ["esperar", 0.6], ["foto", "hud_combo"], ["soltar", "mover_frente"], ["esperar", 2.6], ["foto", "hud_combo_fechado"],
				["ferir", 30], ["esperar", 0.12], ["foto", "hud_dor"], ["ferir", 50], ["esperar", 1.6], ["foto", "hud_medo"], ["morrer"], ["esperar", 0.4], ["foto", "hud_morto"], ["sair"]]
		"morte":
			passos = [["fase", 0], ["esperar", 4.0], ["zumbis", 4], ["esperar", 1.5], ["morrer"], ["esperar", 0.25], ["foto", "morte_1"],
				["esperar", 0.7], ["foto", "morte_2"], ["esperar", 0.8], ["foto", "morte_3"], ["esperar", 1.0], ["foto", "morte_4"],
				["esperar", 0.9], ["foto", "morte_5"], ["esperar", 0.6], ["foto", "morte_tela_1"], ["esperar", 1.0], ["foto", "morte_tela_2"],
				["esperar", 1.6], ["foto", "morte_tela_3"], ["sair"]]
		"bloqueada":
			passos = [["fase", 0], ["esperar", 3.0], ["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.4],
				["no", "Interface/MenuDePausa", "_abrir_controles"], ["esperar", 0.5], ["foto", "lista_1"],
				["linha_bloqueada"], ["esperar", 0.4], ["foto", "lista_bloqueada"], ["sair"]]
		"sem_lofi":
			passos = [["fase", 0], ["esperar", 3.0], ["foto", "lofi_ligado"], ["lofi", false], ["esperar", 0.6], ["foto", "lofi_desligado"],
				["lofi", true], ["esperar", 0.6], ["foto", "lofi_religado"], ["sair"]]
		"cortica":  # conquistas: meio do jogo (com uma nova sendo pregada), foco, faltando e tudo feito
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["salvo_demo"], ["a_pregar", "trilheiro"],
				["metodo_menu_arg", "_abrir", "res://scripts/interfaces/tela_de_conquistas.gd"], ["esperar", 0.62], ["foto", "cortica_martelo"],
				["esperar", 1.6], ["foto", "cortica_nova"], ["focar_na_tela", "abatedor"], ["esperar", 1.4], ["foto", "cortica_falta"],
				["focar_na_tela", "mao_pesada"], ["esperar", 1.2], ["foto", "cortica_feita"], ["focar_na_tela", "chifre_quente"], ["esperar", 1.4], ["foto", "cortica_skatistas"],
				["fechar_sobre"], ["liberar_tudo"], ["metodo_menu_arg", "_abrir", "res://scripts/interfaces/tela_de_conquistas.gd"], ["esperar", 1.0], ["focar_na_tela", "brigona"],
				["esperar", 1.3], ["foto", "cortica_cheia"], ["focar_na_tela", "lenda"], ["esperar", 1.3], ["foto", "cortica_fases"], ["sair"]]
		"fliperama", "fliperama_vazio":  # as cinco páginas dos recordes (com dados de exemplo ou save novo)
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["salvo_demo"], ["recordes_demo", roteiro == "fliperama"],
				["metodo_menu_arg", "_abrir", "res://scripts/interfaces/tela_de_estatisticas.gd"], ["esperar", 0.45], ["foto", roteiro + "_contando"], ["esperar", 1.4]]
			for i in 5:
				passos += [["foto", "%s_%d" % [roteiro, i + 1]], ["virar_pagina", 1], ["esperar", 0.12]] + ([["foto", roteiro + "_alavanca"]] if i == 0 else []) + [["esperar", 1.3]]
			passos += [["sair"]]
		"oficina":  # a bancada, a compra em três quadros e a compra sem latinhas
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["salvo_demo"], ["metodo_menu_arg", "_abrir", "res://scripts/interfaces/tela_de_desbloqueios.gd"],
				["esperar", 1.0], ["foto", "oficina"], ["comprar_na_tela", 0], ["esperar", 0.14], ["foto", "oficina_compra_1"], ["esperar", 0.14], ["foto", "oficina_compra_2"],
				["esperar", 0.6], ["foto", "oficina_compra_3"], ["focar_na_tela", "sorte_grande"], ["esperar", 0.8], ["foto", "oficina_travada"],
				["sem_latinhas"], ["focar_na_tela", "treino_de_rua"], ["esperar", 0.8], ["comprar_na_tela", 1], ["esperar", 0.12], ["foto", "oficina_escorrega"], ["sair"]]
		"hud_v4":
			passos = [["fase", 0], ["esperar", 3.0], ["zumbis", 3], ["esperar", 0.3], ["matar_zumbis"], ["esperar", 0.5],
				["pressionar", "mover_frente"], ["esperar", 1.2], ["apertar", "pular"], ["esperar", 0.12], ["apertar", "manobra_flip"], ["esperar", 0.2], ["foto", "hud_v4_seq"],
				["soltar", "mover_frente"], ["esperar", 1.0], ["foto", "hud_v4_caveira"], ["sair"]]
		"garagem_shapes":  # lista cheia, bloqueados, filtros, conjunto e VER EM AÇÃO
			passos = [["garagem_cheia"], ["cena", "res://cenas/menus/garagem.tscn"], ["esperar", 6.0], ["foto", "gs_lista"],
				["garagem", "peca", "deck_boca"], ["esperar", 1.5], ["foto", "gs_boca"],
				["garagem", "peca", "deck_aquario"], ["garagem", "rolar", 99999], ["esperar", 1.5], ["foto", "gs_bloqueado"],
				["garagem", "raridade", 2], ["esperar", 1.0], ["foto", "gs_filtro"], ["garagem", "raridade", 2],
				["garagem", "peca", "deck_asfalto"], ["esperar", 1.0], ["foto", "gs_conjunto"], ["garagem", "acao"], ["esperar", 1.4], ["foto", "gs_acao_1"], ["esperar", 0.3], ["foto", "gs_acao_2"],
				["garagem", "fechar"], ["garagem", "tipo", "lixa"], ["esperar", 2.0], ["foto", "gs_lixa"],
				["garagem", "tipo", "trucks"], ["garagem", "peca", "trucks_corneta"], ["esperar", 2.0], ["foto", "gs_trucks"],
				["garagem", "tipo", "rodas"], ["garagem", "peca", "rodas_tampinha"], ["esperar", 2.0], ["foto", "gs_rodas"], ["sair"]]
		"garagem_pecas":  # SO=ids de qualquer tipo: cada peça sozinha na bancada, com o clima da raridade dela
			passos = [["garagem_cheia"], ["cena", "res://cenas/menus/garagem.tscn"], ["esperar", 4.0]]
			for id in OS.get_environment("SO").split(","):
				passos += [["garagem", "tipo", id.get_slice("_", 0)], ["garagem", "peca", id], ["esperar", 2.4], ["foto", "gp_" + id]]
			passos.append(["sair"])
		"segredos":  # o shape escondido da FASE (1 ou 3), de perto e de longe
			passos = [["tutorial_visto"], ["fase", int(OS.get_environment("FASE"))], ["esperar", 3.0], ["sem_ondas"],
				["olhar_segredo", 4.0], ["esperar", 0.4], ["foto", "seg%s_perto" % OS.get_environment("FASE")],
				["olhar_segredo", 14.0], ["esperar", 0.4], ["foto", "seg%s_longe" % OS.get_environment("FASE")], ["sair"]]
		"fitas_novas":  # aviso na hora, próximas fitas na pausa e na estante, resultado com duas fitas na filmadora
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["desafios_andando"], ["dar_fita", "manobra:hardflip"], ["esperar", 0.7], ["foto", "fn_aviso"],
				["dar_fita", "golpe:gancho"], ["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.8], ["foto", "fn_pausa"], ["no", "Interface/MenuDePausa", "fechar"], ["esperar", 0.4],
				["tab"], ["esperar", 0.8], ["foto", "fn_estante"], ["tab"], ["esperar", 0.4], ["resultado_falso"], ["esperar", 1.8], ["foto", "fn_resultado"],
				["esperar", 0.95], ["foto", "fn_caindo"], ["esperar", 2.3], ["foto", "fn_filmadora_1"], ["confirmar_fita"], ["esperar", 0.45], ["foto", "fn_volta"],
				["esperar", 2.6], ["foto", "fn_filmadora_2"], ["sair"]]
		"fita_escondida":  # a fita escondida da FASE, de perto e de longe
			passos = [["tutorial_visto"], ["sem_fitas"], ["fase", int(OS.get_environment("FASE"))], ["esperar", 3.0], ["sem_ondas"],
				["olhar_segredo", 4.0, "FitaEscondida"], ["esperar", 0.4], ["foto", "fita%s_perto" % OS.get_environment("FASE")],
				["olhar_segredo", 15.0, "FitaEscondida"], ["esperar", 0.4], ["foto", "fita%s_longe" % OS.get_environment("FASE")], ["sair"]]
		"visual_das_fitas":  # SO=ids: o desenho no chão de cada uma, no meio de zumbis (DOMINIO=0..3)
			passos = [["tutorial_visto"], ["liberar_manobras"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"], ["zumbis_anel", 8], ["esperar", 0.4]]
			for id in OS.get_environment("SO").split(","):
				passos += [["desenho_da_fita", id], ["esperar", 0.22], ["foto", "vis_" + id], ["esperar", 0.7]]
			passos.append(["sair"])
		"shape_em_acao":  # SO=id do shape, CONJUNTO=tema (peças iguais): kickflip de verdade em 9 quadros
			passos = [["tutorial_visto"], ["liberar_manobras"], ["montar_skate", OS.get_environment("SO"), OS.get_environment("CONJUNTO")], ["fase", 0], ["esperar", 2.5], ["sem_ondas"], ["sem_xp"],
				["pressionar", "mover_frente"], ["esperar", 1.3], ["seguir_lado", 3.2], ["esperar", 0.1], ["apertar", "pular"], ["esperar", 0.05], ["apertar", "manobra_esquerda"], ["apertar", "manobra_flip"]]
			for i in 9:
				passos.append(["quadro"]); passos.append(["esperar", 0.09])
			passos += [["folha", "acao_%s" % OS.get_environment("SO").replace(",", "_")], ["soltar", "mover_frente"], ["sair"]]
		"shape_nas_telas":  # SO=id: o mesmo shape na loja, na seleção, no mapa, na fase, no golpe e com melhorias
			var sh := OS.get_environment("SO")
			passos = [["tutorial_visto"], ["montar_skate", sh, ""], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.5], ["foto", "tela_loja"],
				["metodo_menu", "_abrir_selecao"], ["esperar", 2.6], ["foto", "tela_selecao"],
				["mapa_estado", "meio"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 3.0], ["foto", "tela_mapa"],
				["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["orbita", 60, 0.9, 2.6], ["esperar", 0.2], ["foto", "tela_fase"],
				["todas_melhorias", 5], ["esperar", 1.2], ["orbita", 60, 0.5, 1.8, 0.15], ["foto", "tela_melhorias"],
				["apertar", "alternar_skate"], ["esperar", 0.9], ["zumbis", 3], ["esperar", 0.3], ["orbita", 60, 1.4, 3.6], ["apertar", "manobra_grind"], ["esperar", 0.2], ["foto", "tela_golpe"], ["sair"]]
		"peca_nova":  # SO=id da peça
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0], ["ganhar_peca", OS.get_environment("SO")],
				["esperar", 0.2], ["foto", "nova_1"], ["esperar", 0.3], ["foto", "nova_2"], ["esperar", 0.8], ["foto", "nova_3"], ["esperar", 1.4], ["foto", "nova_4"], ["sair"]]
		"garagem_v5":
			passos = [["pecas_poucas"], ["cena", "res://cenas/menus/garagem.tscn"], ["esperar", 2.0], ["foto", "g5_shape"],
				["garagem", "tipo", "rodas"], ["esperar", 1.2], ["foto", "g5_rodas"],
				["garagem", "tipo", "trucks"], ["esperar", 1.2], ["foto", "g5_trucks"], ["sair"]]
		"combo_longo":
			passos = [["fase", 0], ["esperar", 3.0], ["combo_longo"], ["esperar", 0.4], ["foto", "combo_longo"], ["sair"]]
		"lata":
			passos = [["fase", 0], ["esperar", 6.5], ["latinhas_perto", 6], ["esperar", 0.3], ["foto", "lata_chao"], ["sair"]]
		"rapido":
			var fase_r := int(OS.get_environment("FASE"))
			passos = [["fase", fase_r], ["esperar", 3.0], ["segurar", "mover_frente", 1.0], ["esperar", 1.0], ["foto", "rapido%d" % fase_r],
				["girar_camera", 1.0], ["esperar", 0.6], ["foto", "rapido%d_b" % fase_r], ["sair"]]
		"telas":
			passos = [["fase", 0], ["esperar", 3.0],
				["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.6], ["foto", "pausa"],
				["no", "Interface/MenuDePausa", "_abrir_controles"], ["esperar", 0.5], ["foto", "pausa_controles"],
				["no", "Interface/MenuDePausa", "_fechar_controles"],
				["no", "Interface/MenuDePausa", "_abrir_configuracoes"], ["esperar", 0.6], ["foto", "configuracoes"],
				["aba", 3], ["esperar", 0.4], ["foto", "configuracoes_controles"],
				["aba", 4], ["esperar", 0.4], ["foto", "configuracoes_manobras"],
				["fechar_config"], ["no", "Interface/MenuDePausa", "fechar"], ["esperar", 0.5],
				["tab"], ["esperar", 0.4], ["foto", "guia_tab"], ["tab"],
				["chefe"], ["esperar", 2.0], ["matar_chefes"], ["esperar", 4.5], ["escolher"], ["esperar", 2.5], ["foto", "fase_concluida"],
				["fase", 1], ["esperar", 3.0], ["morrer"], ["esperar", 4.0], ["foto", "game_over"], ["sair"]]
		"luta":
			passos = [["liberar_tudo"], ["fase", 0], ["esperar", 4.0], ["apertar", "alternar_skate"], ["esperar", 1.0],
				["zumbis", 6], ["esperar", 0.4], ["apertar", "manobra_flip"], ["esperar", 0.12], ["foto", "luta_soco"],
				["esperar", 0.35], ["apertar", "manobra_flip"], ["esperar", 0.1], ["apertar", "manobra_flip"], ["esperar", 0.08], ["apertar", "manobra_giro"],
				["esperar", 0.22], ["foto", "luta_sequencia"], ["esperar", 0.5],
				["apertar", "manobra_cima"], ["apertar", "manobra_cima"], ["apertar", "manobra_giro"], ["esperar", 0.25], ["foto", "luta_voadora"],
				["esperar", 0.6], ["apertar", "manobra_esquerda"], ["apertar", "manobra_direita"], ["apertar", "manobra_giro"], ["esperar", 0.3], ["foto", "luta_giratorio"],
				["esperar", 0.6], ["apertar", "manobra_grind"], ["esperar", 0.2], ["foto", "luta_shape"],
				["esperar", 0.6], ["apertar", "manobra_baixo"], ["apertar", "manobra_baixo"], ["apertar", "manobra_grind"], ["esperar", 0.35], ["foto", "luta_pisao"],
				["conquista"], ["esperar", 0.6], ["foto", "luta_conquista"],
				["tab"], ["esperar", 0.5], ["foto", "lista_golpes"], ["foco_lista", 6], ["esperar", 0.3], ["foto", "lista_golpes_bloqueado"], ["tab"], ["esperar", 0.3],
				["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.6], ["foto", "pausa"],
				["no", "Interface/MenuDePausa", "_abrir_configuracoes"], ["esperar", 0.6], ["foto", "configuracoes"],
				["aba", 4], ["esperar", 0.4], ["foto", "configuracoes_golpes"], ["sair"]]
		"nivel":
			passos = [["fase", 0], ["esperar", 4.0], ["xp"], ["esperar", 0.9], ["foto", "nivel_cartas"],
				["foco_carta", 1], ["esperar", 0.3], ["foto", "nivel_foco"], ["escolher_uma"], ["esperar", 0.35], ["foto", "nivel_escolhida"],
				["xp_muito"], ["esperar", 0.9], ["depurar_nivel"], ["foto", "nivel_cartas2"], ["sair"]]
		"menu2":
			passos = [["salvo_demo"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 4.0], ["foto", "m_menu"],
				["metodo_menu", "_abrir_selecao"], ["esperar", 1.6], ["foto", "m_selecao"],
				["focar_perso", "marrom"], ["esperar", 1.2], ["foto", "m_selecao_marrom"],
				["focar_perso", "corre"], ["esperar", 1.2], ["foto", "m_selecao_corre"],
				["metodo_menu", "_fechar_selecao"], ["esperar", 0.5],
				["abrir_menu", "res://scripts/interfaces/tela_de_conquistas.gd"], ["esperar", 0.6], ["foto", "m_conquistas"], ["fechar_sobre"],
				["abrir_menu", "res://scripts/interfaces/tela_de_desbloqueios.gd"], ["esperar", 0.6], ["foto", "m_oficina"], ["fechar_sobre"],
				["abrir_menu", "res://scripts/interfaces/tela_de_estatisticas.gd"], ["esperar", 0.6], ["foto", "m_estatisticas"], ["sair"]]
		"rostos":
			# Os 5 skatistas de perto, cada um com uma expressão (normal, feliz, medo, raiva, dor).
			passos = [["cena", "res://cenas/cutscenes/cutscene.tscn"], ["esperar", 1.0], ["vitrine_rostos"], ["esperar", 1.2],
				["foto", "rostos"], ["sair"]]
		"loja_estados":
			# Os 7 estados da loja na mesma câmera e a rua em 4 deles (SO=0,3,6 escolhe; QUEM=rata troca o escolhido).
			var quais := OS.get_environment("SO").split(",") if OS.has_environment("SO") else PackedStringArray(["0", "1", "2", "3", "4", "5", "6"])
			for n in quais:
				passos.append_array([["estado_da_loja", int(n)], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.2 if OS.has_environment("NOVO") else 9.0], ["metodo_cenario", "focar_ponto", ""], ["esperar", 0.8], ["foto", "le_%s" % n]])
				if OS.has_environment("PONTOS"):
					for ponto in ["garagem", "continuar", "jogar", "conquistas", "configuracoes", "estatisticas", "oficina"]:
						passos.append_array([["metodo_menu_arg", "_focar_ponto", ponto], ["esperar", 0.7], ["foto", "le_%s_%s" % [n, ponto]]])
				if int(n) in [0, 2, 4, 5, 6]:
					passos.append_array([["metodo_menu", "_abrir_selecao"], ["esperar", 2.4], ["foto", "le_%s_rua" % n]])
			passos.append(["sair"])
		"medir_loja":  # SO=n: tempo de abertura e quadros por segundo da loja no estado n
			passos = [["estado_da_loja", int(OS.get_environment("SO"))], ["cena", "res://cenas/menus/menu_principal.tscn"], ["medir_menu"], ["esperar", 1.0], ["medir", "loja"], ["sair"]]
		"rever_cutscenes":
			passos = [["estado_da_loja", 3], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["rever_cutscenes", 5], ["esperar", 0.6], ["foto", "rever_poucas"],
				["rever_cutscenes", 12], ["esperar", 0.6], ["foto", "rever_todas"], ["sair"]]
		"cutscene":
			# CUTSCENE=id (ver CatalogoDeCutscenes): toca inteira, com as falas avançando sozinhas, e tira uma
			# foto a cada CADA segundos (padrão 1,5). DE=n começa no passo n; ATE=n para nele. RITMO acelera (padrão 2).
			passos = [["cutscene", OS.get_environment("CUTSCENE")], ["cutscene_inteira"], ["sair"]]
		"parque":
			# Glub Park, zona por zona.
			# PARTE=0..2 roda um terço das vistas (dá para abrir as três ao mesmo tempo); sem PARTE, todas.
			passos = [["foto", "pq_entrada"],
				["camera", Vector3(0, 150, 118), Vector3(0, 0, 2)], ["esperar", 0.5], ["foto", "pq_cima"],
				["camera", Vector3(-34, 20, 34), Vector3(-66, -2, -6)], ["esperar", 0.4], ["foto", "pq_piscinas"],
				["camera", Vector3(-82, 7, -28), Vector3(-62, -2, 2)], ["esperar", 0.4], ["foto", "pq_canaleta"],
				["camera", Vector3(-22, 7, 45), Vector3(8, 0, 30)], ["esperar", 0.4], ["foto", "pq_rio"],
				["camera", Vector3(14, 8, 24), Vector3(-2, 2, -14)], ["esperar", 0.4], ["foto", "pq_palco"],
				["camera", Vector3(20, 12, -26), Vector3(-6, -1, -60)], ["esperar", 0.4], ["foto", "pq_ondas"],
				["camera", Vector3(26, 22, -10), Vector3(60, 6, -44)], ["esperar", 0.4], ["foto", "pq_torre"],
				["camera", Vector3(48, 15, -38), Vector3(40, 6, 0)], ["esperar", 0.4], ["foto", "pq_goela"],
				["camera", Vector3(46, 9, 26), Vector3(70, 2, 4)], ["esperar", 0.4], ["foto", "pq_praca"],
				["camera", Vector3(48, 8, 66), Vector3(68, 3, 50)], ["esperar", 0.4], ["foto", "pq_infantil"],
				["camera", Vector3(-10, 5, 68), Vector3(2, 4, 50)], ["esperar", 0.4], ["foto", "pq_portal"]]
			var parte := OS.get_environment("PARTE")
			if parte != "":
				var cortes := [0, 13, 25, passos.size()]
				passos = passos.slice(cortes[int(parte)], cortes[int(parte) + 1])
			passos = [["fase", 3], ["esperar", 4.0], ["sem_ondas"]] + passos + [["sair"]]
		"onda":
			# Onda verde: aviso, no meio da piscina, entrando no palco com o skatista surfando.
			passos = [["fase", 3], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"], ["jogador_em", Vector3(0, 0.3, -30), 0.0], ["zumbis_anel", 8], ["onda", 3.0],
				["camera", Vector3(20, 9, -22), Vector3(-4, 0, -44)], ["esperar", 1.4], ["foto", "onda_aviso"], ["esperar", 2.6], ["foto", "onda_piscina"],
				["esperar", 0.7], ["apertar", "pular"], ["esperar", 0.45], ["foto", "onda_surfe"], ["esperar", 0.6], ["foto", "onda_surfe2"], ["sair"]]
		"ataques_do_chefe":
			# FASE, MINI=1 para o minichefe, ATAQUES="quicada,rolo" e FURIA=1. Três fotos por ataque.
			passos = [["fase", int(OS.get_environment("FASE"))], ["esperar", 3.0], ["sem_ondas"], ["jogador_em", ARENA_DE_FOTO, PI], ["esperar", 0.3], ["minichefe" if OS.get_environment("MINI") != "" else "chefe"], ["esperar", 6.5], ["jogador_em", ARENA_DE_FOTO, PI]]
			for at in OS.get_environment("ATAQUES").split(",", false):
				passos += [["limpar_zumbis"], ["ataque_do_chefe", at]]
				for k in 3:
					passos += [["esperar", float(OS.get_environment("INTERVALO")) if OS.get_environment("INTERVALO") != "" else 0.8], ["seguir_chefe" if OS.get_environment("SEGUIR") != "" else "nada"], ["foto", "at_%s_%d" % [at, k]]]
			if OS.get_environment("DERROTA") != "":
				passos += [["matar_chefes"], ["esperar", 1.0], ["foto", "derrota_0"], ["esperar", 0.8], ["foto", "derrota_1"], ["esperar", 1.5], ["foto", "derrota_2"]]
			passos += [["sair"]]

		"panorama":
			var fase := int(OS.get_environment("FASE"))
			passos = [["fase", fase], ["esperar", 4.0], ["foto", "p%d_jogador" % fase],
				["camera", Vector3(0, 230, 150), Vector3(0, 0, 5)], ["esperar", 0.6], ["foto", "p%d_cima" % fase],
				["camera", Vector3(-120, 60, 120), Vector3(-30, 0, 30)], ["esperar", 0.5], ["foto", "p%d_sudoeste" % fase],
				["camera", Vector3(120, 55, -120), Vector3(30, 0, -30)], ["esperar", 0.5], ["foto", "p%d_nordeste" % fase],
				["camera", Vector3(14, 9, 30), Vector3(-4, 0, 0)], ["esperar", 0.5], ["foto", "p%d_centro" % fase],
				["camera", Vector3(-50, 8, -40), Vector3(-75, 1, -70)], ["esperar", 0.5], ["foto", "p%d_noroeste" % fase],
				["camera", Vector3(60, 8, 40), Vector3(75, 1, 70)], ["esperar", 0.5], ["foto", "p%d_sudeste" % fase],
				["camera", Vector3(-40, 3, 36), Vector3(40, 1, 32)], ["esperar", 0.5], ["foto", "p%d_rua" % fase],
				["camera", Vector3(20, 4, 88), Vector3(0, 2, 120)], ["esperar", 0.5], ["foto", "p%d_borda" % fase], ["sair"]]
		"vista_de_cima":  # a fase inteira vista de cima (FASE=n), sem interface nem zumbis
			passos = [["tutorial_visto"], ["fase", int(OS.get_environment("FASE"))], ["esperar", 4.0], ["sem_ondas"], ["limpar_zumbis"],
				["vista_de_cima"], ["esperar", 0.6], ["foto", "cima_%s" % OS.get_environment("FASE")], ["sair"]]
		"madeira":  # os três tipos de peça nos quatro estados e o foco em seis quadros
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.5], ["foto", "madeira_jogar"], ["bancada_de_madeira"], ["esperar", 0.6], ["foto", "madeira_folha"],
				["foco_da_bancada", 0]]
			for i in 6:
				passos.append_array([["esperar", [0.05, 0.05, 0.08, 0.12, 0.2, 0.6][i]], ["foto", "madeira_foco_%d" % (i + 1)]])
			passos.append_array([["foco_da_bancada", 1], ["esperar", 0.12], ["foto", "madeira_troca"], ["esperar", 0.6], ["foco_da_bancada", 2], ["esperar", 0.7], ["foto", "madeira_perigo"], ["sair"]])
		"madeira_prova":  # foto = ao vivo, navegação rápida entre 20 botões e quanto custa
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 1.5], ["prova_da_madeira"], ["sair"]]
		"teclas":  # rodapé, tutorial, Maldita e tela de Controles, no teclado e no controle
			passos = [["liberar_tudo"], ["fase", 0], ["esperar", 3.5], ["foto", "teclas_tutorial"], ["tutorial_visto"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"],
				["pressionar", "mover_frente"], ["esperar", 1.5], ["soltar", "mover_frente"], ["apertar", "derrapar"], ["esperar", 0.1], ["foto", "teclas_derrapada"], ["esperar", 0.6],
				["tecla_maldita"], ["aparelho", true], ["esperar", 0.3], ["foto", "teclas_maldita_controle"], ["aparelho", false], ["esperar", 0.2], ["foto", "teclas_maldita_teclado"],
				["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.6], ["no", "Interface/MenuDePausa", "_abrir_configuracoes"], ["esperar", 0.5], ["recado_de_controles"], ["aba", 3], ["esperar", 0.4], ["foto", "teclas_config"],
				["sair"]]
		"arena":  # a arena do chefe de cima e a ponta de um trilho cortado (FASE=n)
			var fase_a := OS.get_environment("FASE")
			passos = [["tutorial_visto"], ["fase", int(fase_a)], ["esperar", 3.0], ["sem_ondas"], ["limpar_zumbis"], ["chefe"], ["esperar", 6.5],
				["arena_de_cima"], ["esperar", 0.8], ["foto", "arena%s_cima" % fase_a], ["arena_no_trilho"], ["esperar", 1.4], ["trilho_cortado"], ["esperar", 0.4], ["foto", "arena%s_corte" % fase_a], ["sair"]]
		"entrada":  # a entrada da fase em quatro quadros (FASE=n ou BONUS=id)
			var qual_e := OS.get_environment("BONUS")
			passos = [["tutorial_visto"], ["com_entrada"]]
			passos += [["bonus", qual_e]] if qual_e != "" else [["fase", int(OS.get_environment("FASE"))]]
			var prefixo_e := "entrada_%s" % (qual_e if qual_e != "" else OS.get_environment("FASE"))
			var marcas := [0.1, 0.7, 1.1, 9.0] if qual_e != "" else [0.6, 1.7, 2.6, 9.0]
			for i_e in marcas.size():
				passos += [["entrada_ate", marcas[i_e]], ["foto", "%s_%d" % [prefixo_e, i_e]]]
			passos += [["sair"]]
		"recheio":  # passeia pelo recheio da fase (FASE=n): imagem forte, lugares, linhas, atalhos e acontecimentos
			var fase_r := int(OS.get_environment("FASE"))
			passos = [["tutorial_visto"], ["fase", fase_r], ["esperar", 4.0], ["sem_ondas"], ["sem_xp"], ["olhar_recheio", "forte", 0], ["esperar", 0.5], ["foto", "r%d_forte" % fase_r]]
			for tipo_r in [["lugar", 5], ["linha", 5], ["atalho", 2], ["cartaz", 2], ["acontece", 5]] if OS.get_environment("SO") == "" else [[OS.get_environment("SO"), 4]]:
				for i_r in tipo_r[1]:
					passos += [["olhar_recheio", tipo_r[0], i_r], ["esperar", 0.45 if tipo_r[0] != "acontece" else 2.2], ["foto", "r%d_%s%d" % [fase_r, tipo_r[0], i_r]]]
			passos += [["sair"]]
		"defeitos":  # ronda atrás de defeito (FASE=n ou BONUS=id): térreo, alto e dentro de cada lugar; folhas defeitos_<fase>_<n>
			var bonus_d := OS.get_environment("BONUS")
			passos = [["tutorial_visto"], ["bonus", bonus_d] if bonus_d != "" else ["fase", int(OS.get_environment("FASE"))], ["esperar", 4.0], ["sem_ondas"], ["sem_xp"],
				["limpar_zumbis"], ["ronda_de_defeitos", bonus_d if bonus_d != "" else OS.get_environment("FASE")], ["sair"]]
		"muro":  # a mini cutscene do muro de taguear em 4 quadros + a manobra da vez no muro (FASE=n, PERSONAGEM=id)
			passos = [["tutorial_visto"], ["fase", int(OS.get_environment("FASE"))], ["esperar", 4.0], ["sem_xp"], ["pichar_muro"], ["sair"]]
		"pixos":  # os pixos da fase (FASE=n) de perto e de longe: muro da largada, bomb, tag, turma, frase, topo, horizonte
			passos = [["tutorial_visto"], ["fase", int(OS.get_environment("FASE"))], ["esperar", 4.0], ["sem_ondas"], ["sem_xp"], ["limpar_zumbis"],
				["ronda_de_pixos", OS.get_environment("FASE")], ["sair"]]
		"peso_das_telas":  # quadros por segundo na loja, no mapa, na mochila cheia, na filmadora, na pausa e em Configurações
			passos = [["tutorial_visto"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0], ["medir", "loja"],
				["metodo_menu_arg", "_abrir", "res://scripts/interfaces/tela_de_conquistas.gd"], ["esperar", 3.0], ["medir", "conquistas"], ["fechar_do_menu"], ["esperar", 0.3],
				["metodo_menu_arg", "_abrir", "res://scripts/interfaces/tela_de_desbloqueios.gd"], ["esperar", 1.5], ["medir", "oficina"], ["fechar_do_menu"], ["esperar", 0.3],
				["metodo_menu_arg", "_abrir", "res://scripts/interfaces/tela_de_estatisticas.gd"], ["esperar", 1.5], ["medir", "recordes"], ["fechar_do_menu"], ["esperar", 0.3],
				["mapa_estado"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 3.0], ["medir", "mapa"],
				["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["medir", "fase vazia"], ["tab"], ["esperar", 1.0], ["medir", "filmadora"], ["tab"], ["esperar", 0.5],
				["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.8], ["medir", "pausa"], ["no", "Interface/MenuDePausa", "_abrir_configuracoes"], ["esperar", 0.8], ["medir", "configuracoes"],
				["no", "Interface/MenuDePausa", "fechar"], ["esperar", 0.5], ["encher_mochila", 46], ["esperar", 0.4], ["abrir_mochila"], ["esperar", 0.8], ["medir", "mochila cheia"], ["sair"]]
		"peso_do_shape":  # a fase lotada com o shape SO andando, e a Garagem
			passos = [["tutorial_visto"], ["qualidade", 1], ["montar_skate", OS.get_environment("SO"), ""], ["fase", 0], ["esperar", 4.0], ["sem_ondas"], ["lotar"], ["esperar", 2.5],
				["medir", "parado"], ["pressionar", "mover_frente"], ["medir", "andando"], ["soltar", "mover_frente"], ["garagem_cheia"], ["cena", "res://cenas/menus/garagem.tscn"], ["esperar", 6.0], ["medir", "garagem"], ["sair"]]
		"peso_da_fase":  # quadros por segundo na qualidade média, lotação cheia, em quatro lugares (FASE=n)
			passos = [["tutorial_visto"], ["qualidade", 1], ["fase", int(OS.get_environment("FASE"))], ["esperar", 4.0], ["sem_ondas"], ["lotar"], ["esperar", 2.5],
				["medir", "inicio"], ["passear", 0], ["esperar", 1.0], ["medir", "arena"], ["passear", 1], ["esperar", 1.0], ["medir", "canto a"],
				["passear", 2], ["esperar", 1.0], ["medir", "canto b"], ["sair"]]
		"tutorial":
			passos = [["sem_tutorial_visto"], ["fase", 0], ["esperar", 5.0], ["foto", "tut_1"],
				["tutorial_avancar", 1], ["esperar", 1.2], ["foto", "tut_2_carimbo"],
				["tutorial_avancar", 3], ["esperar", 2.0], ["foto", "tut_soco"], ["medir_cartao"], ["sair"]]
		"garagem":
			passos = [["liberar_tudo"], ["cena", "res://cenas/menus/garagem.tscn"], ["esperar", 2.0], ["foto", "gar_shape"], ["esperar", 3.5], ["foto", "gar_shape_girando"],
				["garagem", "vista", "baixo"], ["esperar", 1.0], ["foto", "gar_shape_baixo"],
				["garagem", "tipo", "trucks"], ["esperar", 1.2], ["foto", "gar_truck"],
				["garagem", "girar", 1.6, 0.4], ["esperar", 0.8], ["foto", "gar_truck_b"],
				["garagem", "tipo", "rodas"], ["esperar", 1.2], ["foto", "gar_roda"],
				["garagem", "tipo", "rolamentos"], ["garagem", "peca", "rol_ceramica"], ["esperar", 1.2], ["foto", "gar_rolamento"],
				["garagem", "girar", 3.14, 0.0], ["esperar", 0.8], ["foto", "gar_rolamento_tras"], ["sair"]]
		"queda":
			passos = [["fase", 0], ["esperar", 2.5], ["segurar", "mover_frente", 1.5], ["camera_lado"],
				["derrubar", 11.0], ["quadro"], ["esperar", 0.1], ["quadro"], ["esperar", 0.1], ["quadro"],
				["esperar", 0.15], ["quadro"], ["esperar", 0.15], ["quadro"], ["esperar", 0.2], ["quadro"],
				["esperar", 0.2], ["quadro"], ["esperar", 0.25], ["quadro"], ["esperar", 0.3], ["quadro"], ["folha", "queda"], ["sair"]]
		"classes":
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 2.5], ["sem_ondas"], ["liberar_manobras"], ["classes"], ["folha", "classes" + OS.get_environment("SO")], ["sair"]]
		"malditas":
			# PERSONAGEM=bode|rata|tijolo|corre|marrom  MALDITA=id da manobra
			var maldita := OS.get_environment("MALDITA")
			passos = [["tutorial_visto"], ["fase", 0], ["esperar", 2.5], ["sem_ondas"], ["liberar_manobras"], ["maldita", maldita], ["folha", "maldita_" + maldita], ["sair"]]
		"derrapadas":
			passos = [["fase", 0], ["esperar", 2.5], ["sem_ondas"], ["derrapada_quadros", "direita"], ["folha", "derrapada_direita"],
				["derrapada_quadros", "tras"], ["folha", "derrapada_tras"], ["derrapada_quadros", "frente"], ["folha", "derrapada_frente"], ["sair"]]
		"linha":
			passos = [["fase", int(OS.get_environment("FASE"))], ["esperar", 2.5], ["sem_ondas"], ["linha_quadros"], ["folha", "linha"], ["sair"]]
		"zumbi_no_trilho":
			passos = [["fase", 0], ["esperar", 2.5], ["sem_ondas"], ["zumbi_no_trilho"], ["folha", "zumbi_no_trilho"], ["sair"]]
		"grind":
			passos = [["fase", 0], ["esperar", 5.5], ["perto_do_trilho", "chao"], ["esperar", 0.8], ["foto", "grind_indicador"],
				["perto_do_trilho", "ar"], ["esperar", 0.25], ["foto", "grind_auto"], ["sair"]]
		"distribuicao":
			passos = [["fase", 0], ["esperar", 1.0], ["adiantar_tempo", 260.0], ["esperar", 9.0], ["marcar_zumbis"],
				["camera", Vector3(0, 230, 60), Vector3(0, 0, 0)], ["esperar", 0.5], ["foto", "distribuicao"], ["sair"]]
		"ossos":
			passos = [["fase", 0], ["esperar", 1.0], ["ossos"], ["sair"]]
		"visual_melhorias":
			passos = [["fase", 0], ["esperar", 2.0], ["todas_melhorias", 1], ["esperar", 0.25], ["orbita", 30, 1.2, 3.2], ["foto", "vm_pulso"], ["esperar", 1.0],
				["orbita", 25, 1.1, 2.6], ["foto", "vm1_frente"], ["orbita", 180, 1.2, 2.6], ["foto", "vm1_costas"],
				["todas_melhorias", 5], ["esperar", 1.2],
				["orbita", 20, 1.1, 2.6], ["foto", "vm5_frente"], ["orbita", 160, 1.3, 2.6], ["foto", "vm5_costas"],
				["orbita", 90, 0.9, 2.4], ["foto", "vm5_lado"], ["orbita", 30, 1.75, 1.1, 1.6], ["foto", "vm5_cabeca"],
				["orbita", 60, 0.5, 1.6, 0.15], ["foto", "vm5_skate"], ["orbita", 200, 0.45, 1.5, 0.2], ["foto", "vm5_skate_tras"],
				["orbita", 40, 4.0, 6.0], ["foto", "vm5_aura"], ["sair"]]
		"policia":
			passos = [["fase", 0], ["esperar", 3.0], ["patrulha", 5.0], ["jogador_em", Vector3(10, 0.6, 108), PI], ["esperar", 1.6], ["foto", "pol_aviso"],
				["patrulha", 0.01], ["jogador_em", Vector3(10, 0.6, 108), PI], ["esperar", 1.0], ["foto", "pol_vindo"],
				["jogador_em", Vector3(10, 0.6, 108), PI], ["esperar", 0.9], ["foto", "pol_vindo2"], ["esperar", 1.5], ["foto", "pol_depois"], ["sair"]]
		"mundo":
			var fase_m := int(OS.get_environment("FASE")) if OS.get_environment("FASE") != "" else 0
			passos = [["fase", fase_m], ["esperar", 3.5]]
			for tipo in [["LinhaDeFio", 12.0, 6.0], ["Lancador", 5.0, 2.5], ["Destrutivel", 5.0, 2.0], ["Gap", 14.0, 8.0],
					["MaquinaDeRefri", 4.0, 1.8], ["Cofre", 4.0, 1.8], ["Esconderijo", 7.0, 3.0], ["Sobrevivente", 7.0, 3.0],
					["Sucateiro", 5.0, 2.0]]:
				passos += [["olhar_ponto", tipo[0], tipo[1], tipo[2]], ["esperar", 0.5], ["foto", "mundo%d_%s" % [fase_m, tipo[0]]]]
			passos += [["sair"]]
		"intro_chefe":
			var fase_i := int(OS.get_environment("FASE")) if OS.get_environment("FASE") != "" else 0
			passos = [["fase", fase_i], ["esperar", 3.0], ["chefe"], ["esperar", 0.35], ["foto", "intro_1"], ["esperar", 0.8], ["foto", "intro_2"],
				["esperar", 0.9], ["foto", "intro_3"], ["esperar", 0.9], ["foto", "intro_4"], ["esperar", 1.2], ["foto", "intro_mini_fila"], ["esperar", 3.5], ["foto", "intro_arena"],
				["camera", Vector3(0, 30, 40), Vector3(0, 0, 0)], ["esperar", 0.3], ["foto", "intro_arena_alto"], ["sair"]]
		"apresentacoes":  # FASE=n: a apresentação do chefe com o skatista em seis lugares da fase
			passos = [["fase", int(OS.get_environment("FASE"))], ["esperar", 2.0], ["sem_ondas"], ["imortal"]]
			for k in 6:
				passos += [["apresentar_de", k], ["esperar", 2.1], ["foto", "apr_%s_%d" % [OS.get_environment("FASE"), k]], ["esperar", 2.6]]
			passos += [["sair"]]
		"formas":  # FASE=n: as duas trocas do chefe, o perigo da arena e um golpe (GOLPE=id) da última forma
			var f_i := int(OS.get_environment("FASE"))
			var n_f := "forma_%d_" % f_i
			passos = [["fase", f_i], ["esperar", 3.0], ["sem_ondas"], ["imortal"], ["chefe"], ["esperar", 7.0], ["foto", n_f + "1"], ["trocar_forma"], ["esperar", 0.55], ["foto", n_f + "troca_a"],
				["esperar", 0.45], ["foto", n_f + "troca_b"], ["esperar", 0.55], ["foto", n_f + "troca_c"], ["esperar", 1.6], ["foto", n_f + "2"], ["esperar", 7.0], ["trocar_forma"], ["esperar", 1.5], ["foto", n_f + "troca_d"],
				["esperar", 2.6], ["foto", n_f + "3_aviso"], ["esperar", 1.7], ["foto", n_f + "3_perigo"], ["esperar", 0.6], ["foto", n_f + "3_perigo_b"], ["sair"]]
		"intro_mini":
			passos = [["fase", 0], ["esperar", 3.0], ["minichefe"], ["esperar", 0.4], ["foto", "mini_1"], ["esperar", 1.4], ["foto", "mini_2"],
				["esperar", 0.6], ["foto", "mini_3"], ["sair"]]
		"poderes":
			passos = [["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["descer"], ["poderes", ["berro_do_bode", "corrente", "latas_bomba", "cachorro_punk", "microfonia", "ratazanas", "chuva_de_tijolos", "shape_bumerangue", "boombox"]],
				["zumbis_anel", 14], ["seguir_lado", 7.0], ["esperar", 1.2], ["foto", "poder_1"], ["esperar", 0.7], ["foto", "poder_2"], ["esperar", 0.9], ["foto", "poder_3"],
				["esperar", 1.3], ["foto", "poder_4"], ["poderes_fusao"], ["esperar", 1.0], ["foto", "poder_5"], ["esperar", 0.8], ["foto", "poder_6"], ["sair"]]
		"pausa_zine":
			passos = [["fase", 1], ["esperar", 3.0], ["sem_ondas"], ["melhorias_visuais", ["mola_no_shape", "capacete_rachado", "energetico", "escudo_de_bueiro", "folego_de_combo", "corrente_de_combos"]],
				["esperar", 0.5], ["no", "Interface/MenuDePausa", "abrir"], ["esperar", 0.7], ["foto", "zine_pausa"],
				["no_arg", "Interface/MenuDePausa", "_confirmar", "Abandonar a corrida? As latinhas coletadas serão guardadas."], ["esperar", 0.6], ["foto", "zine_postit"],
				["no", "Interface/MenuDePausa", "_cancelar_confirmacao"], ["esperar", 0.3], ["no", "Interface/MenuDePausa", "_abrir_controles"], ["esperar", 0.8],
				["foto", "zine_fitas"], ["tecla", "ui_down"], ["esperar", 0.5], ["foto", "zine_fitas_2"], ["sair"]]
		"pecas_poderes":
			passos = [["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["descer"], ["melhorias_visuais", ["poder_berro_do_bode", "poder_spray_toxico", "poder_corrente", "poder_latas_bomba", "poder_trilha_de_gasolina",
				"poder_boombox", "poder_rojao", "poder_ratazanas", "poder_camera_lenta", "poder_cachorro_punk", "poder_shape_bumerangue", "fusao_nuvem_quimica"]],
				["esperar", 1.0], ["retrato_frente"], ["esperar", 0.3], ["foto", "pecas_frente"], ["retrato_costas"], ["esperar", 0.3], ["foto", "pecas_costas"], ["sair"]]
		"pecas_derrapada":
			passos = [["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["melhorias_visuais", ["rastro_de_borracha", "roda_reserva", "freada_brusca"]], ["esperar", 1.6],
				["orbita", 30, 1.1, 2.0, 0.8], ["foto", "pd_frente"], ["orbita", 150, 0.5, 1.3, 0.2], ["foto", "pd_rabeta"], ["sair"]]
		"mapa":  # ESTADO=comeco|meio|completo
			passos = [["mapa_estado", OS.get_environment("ESTADO")], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 1.5], ["foto", "mapa_chegada"], ["medir", "mapa_perto"], ["mapa_alto", true], ["esperar", 1.6], ["medir", "mapa_alto"],
				["foto", "mapa_alto"], ["mapa_alto", false], ["esperar", 1.0], ["sair"]]
		"mapa_ponte":  # a ponte nova se montando na chegada
			passos = [["mapa_estado", "ponte"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 0.75], ["foto", "ponte_1"], ["esperar", 0.7], ["foto", "ponte_2"], ["esperar", 0.7], ["foto", "ponte_3"],
				["esperar", 2.6], ["foto", "ponte_4"], ["sair"]]
		"mapa_tapume":  # ponte fechada: o tapume diz o que falta vencer
			passos = [["mapa_estado", "ponte"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 5.0]]
			for par_t in [["pista_velha>pizzaria", 0], ["pizzaria>metro", 1], ["glub_park>usina", 2]]:
				passos += [["olhar_ponte", par_t[0]], ["esperar", 0.4], ["foto", "tapume_%d" % par_t[1]]]
			passos += [["sair"]]
		"entradas":  # a porta de cada ilha, com o nome e o tapume inteiros (SO=id1,id2)
			passos = [["mapa_estado", "completo"], ["recordes_de_foto"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 1.0]]
			var so_as := OS.get_environment("SO")
			for id: String in load("res://scripts/mapa/mapa_da_corrida.gd").NOS:
				if so_as == "" or id in so_as.split(","):
					passos.append_array([["mapa_na_porta", id], ["esperar", 1.5], ["foto", "porta_" + id]])
			passos.append(["sair"])
		"escolha":  # as três tábuas da dificuldade na porta (SO=id; padrão pista_velha)
			var porta := OS.get_environment("SO") if OS.get_environment("SO") != "" else "pista_velha"
			passos = [["dificuldade_marcada", "quebrada"], ["mapa_estado", "completo"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 1.0], ["mapa_na_porta", porta], ["esperar", 1.2],
				["tecla", "entrar_na_fase"], ["esperar", 0.16], ["foto", "escolha_%s_descendo" % porta], ["esperar", 1.2], ["foto", "escolha_%s_quebrada" % porta], ["tecla", "mover_esquerda"], ["esperar", 0.9],
				["foto", "escolha_%s_role" % porta], ["tecla", "mover_direita"], ["esperar", 0.1], ["tecla", "mover_direita"], ["esperar", 0.9], ["foto", "escolha_%s_deadline" % porta], ["medir", "escolha"], ["tecla", "ui_cancel"],
				["esperar", 1.0], ["foto", "escolha_%s_depois" % porta], ["sair"]]
		"escolha_primeira":  # a primeira vez no jogo: as tábuas logo depois da intro
			passos = [["dificuldade_marcada", "quebrada"], ["mapa_estado", "comeco"], ["perguntar_dificuldade"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 1.8], ["foto", "escolha_primeira"], ["sair"]]
		"recordes":  # a tela de Recordes com a dificuldade de cada um
			passos = [["recordes_falsos"], ["recordes_de_foto"], ["sem_fitas_novas"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0],
				["abrir_menu", "res://scripts/interfaces/tela_de_estatisticas.gd"], ["esperar", 3.0], ["foto", "recordes"], ["sair"]]
		"mapa_vida":  # grind, pulo no vão, conversa e menu
			passos = [["mapa_estado", "meio"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 0.6], ["mapa_embalo", "pista_velha", Vector3(1.4, 0, -2.4), Vector2(-1, 0.13)], ["esperar", 0.62], ["foto", "vida_grind"],
				["mapa_em", "pista_velha", Vector3(-6.4, 0, 9.6), 0.4], ["esperar", 0.5], ["tecla", "interagir"], ["esperar", 0.5], ["foto", "vida_seu_ze"],
				["mapa_em", "pizzaria", Vector3(-3.6, 0, 2.4), 0.2], ["esperar", 0.5], ["tecla", "interagir"], ["esperar", 0.5], ["foto", "vida_motoboy"],
				["mapa_em", "metro", Vector3(-12.2, 0, -0.4), 0.3], ["esperar", 0.5], ["tecla", "interagir"], ["esperar", 0.5], ["foto", "vida_sucateiro"],
				["mapa_em", "glub_park", Vector3(-12.0, 0, 3.6), 0.3], ["esperar", 0.5], ["tecla", "interagir"], ["esperar", 0.5], ["foto", "vida_neide"],
				["mapa_em", "usina", Vector3(8.4, 0, 4.2), 0.0], ["esperar", 0.5], ["tecla", "interagir"], ["esperar", 0.5], ["foto", "vida_fa"],
				["tecla", "pausar"], ["esperar", 1.0], ["foto", "vida_menu"], ["sair"]]
		"mapa_ilhas":  # cada ilha de perto (SO=id1,id2)
			passos = [["mapa_estado", OS.get_environment("ESTADO")], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 1.0]]
			var ids := OS.get_environment("SO").split(",") if OS.has_environment("SO") else PackedStringArray(["pista_velha", "pizzaria", "metro", "glub_park", "usina", "marco_zero",
				"corrimao_sem_fim", "show_de_manobras", "trilho_energizado", "toboga_sem_fim", "revanche_do_rei"])
			for id in ids:
				passos.append_array([["mapa_no", id, false], ["esperar", 1.3], ["foto", "ilha_%s_longe" % id], ["mapa_no", id, true], ["esperar", 1.3], ["foto", "ilha_%s_perto" % id]])
			passos.append(["sair"])
		"bonus":
			var regra_b := OS.get_environment("BONUS")
			passos = [["bonus", regra_b], ["esperar", 4.0], ["foto", "bonus_%s_1" % regra_b], ["segurar", "mover_frente", 1.5], ["esperar", 2.0], ["foto", "bonus_%s_2" % regra_b],
				["camera_alta"], ["esperar", 0.4], ["foto", "bonus_%s_alto" % regra_b], ["sair"]]
		"loja_sem_texto":
			# Menu só com o 3D: D passa por todos os objetos da loja (fotos em cada um).
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0], ["foto", "ls_0_jogar"]]
			for i in 7:
				passos += [["tecla", "mover_direita"], ["esperar", 1.5], ["foto", "ls_%d" % (i + 1)]]
			passos += [["tecla", "ui_cancel"], ["esperar", 1.0], ["foto", "ls_esc"], ["sair"]]
		"loja":
			passos = [["liberar_alguns"], ["corrida_falsa"], ["recordes_falsos"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 3.0],
				["metodo_cenario", "focar_ponto", ""], ["esperar", 0.8], ["foto", "loja_geral"]]
			for ponto in ["garagem", "continuar", "jogar", "conquistas", "configuracoes", "estatisticas", "oficina"]:
				passos.append_array([["metodo_menu_arg", "_focar_ponto", ponto], ["esperar", 0.9], ["foto", "loja_" + ponto]])
			passos.append(["sair"])
		"fominha":  # o anel da batida em quatro momentos, os piões, a Maldita e a morte sentada
			passos = [["tutorial_visto"], ["liberar_tudo"], ["liberar_manobras"], ["fase", 0], ["esperar", 3.0], ["sem_ondas"], ["sem_xp"], ["poderes", ["pioes"]], ["zumbis_anel", 8]]
			for i in 4:
				passos.append_array([["esperar", 0.45], ["foto", "fom_anel_%d" % i]])
			for i in 5:
				passos.append_array([["esperar", 0.5], ["foto", "fom_piao_%d" % i]])
			passos.append_array([["pressionar", "mover_frente"], ["esperar", 1.0], ["apertar", "pular"], ["esperar", 0.05], ["apertar", "manobra_flip"], ["esperar", 0.35], ["foto", "fom_ar"], ["soltar", "mover_frente"],
				["morrer"], ["esperar", 0.9], ["foto", "fom_morte_1"], ["esperar", 1.2], ["foto", "fom_morte_2"], ["esperar", 1.4], ["foto", "fom_morte_3"], ["sair"]])
		"morador":  # QUEM=id: um morador do mapa de perto e de longe
			passos = [["mapa_estado", "meio"], ["sem_fitas_novas"], ["cena", "res://cenas/menus/mapa_mundi.tscn"], ["esperar", 1.5], ["ver_morador", OS.get_environment("QUEM")], ["esperar", 0.8], ["foto", "morador"], ["sair"]]
		"selecao":
			# Cada um escolhido, a ficha com detalhes e um bloqueado.
			passos = [["liberar_tudo"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.5], ["metodo_menu", "_abrir_selecao"], ["esperar", 2.6], ["foto", "sel_bode"]]
			for quem in ["corre", "fominha", "marrom", "rata", "tijolo"]:
				passos.append_array([["focar_perso", quem], ["esperar", 0.4], ["foto", "sel_%s_curta" % quem], ["esperar", 1.0], ["foto", "sel_" + quem]])
			for quem in ["bode", "corre", "fominha", "marrom", "rata", "tijolo"]:
				passos.append_array([["focar_perso", quem], ["pressionar", "detalhes"], ["esperar", 0.3], ["foto", "sel_%s_detalhes" % quem], ["soltar", "detalhes"]])
			passos.append_array([["liberar_alguns"], ["metodo_menu", "_abrir_selecao"], ["focar_perso", "tijolo"], ["esperar", 1.0], ["foto", "sel_bloqueado"], ["sair"]])
		"fichas":  # as cinco fichas, simples e detalhadas, a troca em quatro quadros e uma bloqueada
			passos = [["liberar_tudo"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["metodo_menu", "_abrir_selecao"], ["esperar", 1.0]]
			for quem in ["bode", "corre", "fominha", "marrom", "rata", "tijolo"]:
				passos.append_array([["focar_perso", quem], ["esperar", 0.7], ["foto", "ficha_" + quem], ["pressionar", "detalhes"], ["esperar", 0.3], ["foto", "ficha_%s_detalhes" % quem], ["soltar", "detalhes"], ["esperar", 0.1]])
			for q in 4:
				passos.append_array([["focar_perso", "bode"], ["esperar", 0.6], ["focar_perso", "marrom"], ["esperar", 0.04 + q * 0.06], ["foto", "ficha_troca_%d" % q]])
			passos.append_array([["medir", "seleção"], ["liberar_alguns"], ["metodo_menu", "_abrir_selecao"], ["focar_perso", "tijolo"], ["esperar", 1.0], ["foto", "ficha_bloqueada"], ["sair"]])
		"ficha_e_conquistas":  # ficha bloqueada (botão do preço) e o fim da tela de conquistas
			passos = [["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["liberar_alguns"], ["metodo_menu", "_abrir_selecao"], ["focar_perso", "tijolo"], ["esperar", 1.4], ["foto", "fc_bloqueada"],
				["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.0], ["abrir_menu", "res://scripts/interfaces/tela_de_conquistas.gd"], ["esperar", 1.0], ["foto", "fc_conquistas"],
				["rolar_ate_o_fim"], ["esperar", 0.5], ["foto", "fc_conquistas_fim"], ["sair"]]
		"atuacoes":
			# Quadros das animações (QUAL=completa, exclusivo ou curta) dos seis.
			var qual := OS.get_environment("QUAL") if OS.has_environment("QUAL") else "completa"
			passos = [["liberar_tudo"], ["cena", "res://cenas/menus/menu_principal.tscn"], ["esperar", 2.5], ["metodo_menu", "_abrir_selecao"], ["esperar", 2.6]]
			for quem in ["bode", "corre", "fominha", "marrom", "rata", "tijolo"]:
				passos.append_array([["focar_perso", quem], ["esperar", 0.9]])
				for k in 8:
					passos.append_array([["quadro_da_atuacao", quem, qual, (k + 0.5) / 8.0], ["foto", "at_%s_%s_%d" % [qual, quem, k]]])
			passos.append(["sair"])
		"debug":
			passos = [["fase", 0], ["esperar", 3.0],
				["camera", Vector3(14, 5, 108), Vector3(10, 5, 125)], ["esperar", 0.4], ["foto", "dbg1"],
				["camera", Vector3(-2, 6, 96), Vector3(-60, 3, 112)], ["esperar", 0.4], ["foto", "dbg2"], ["sair"]]
		"fins":
			passos = [["fase", 0], ["esperar", 3.0], ["fim_fase"], ["esperar", 2.0], ["foto", "fim_fase"],
				["fim_bonus"], ["esperar", 1.5], ["foto", "fim_bonus"], ["fim_jogo"], ["esperar", 3.0], ["foto", "fim_jogo"], ["sair"]]
		"jogo":
			var fase := int(OS.get_environment("FASE"))
			passos = [["fase", fase], ["esperar", 4.5], ["foto", "fase%d_inicio" % fase],
				["segurar", "mover_frente", 2.0], ["esperar", 0.3], ["foto", "fase%d_andando" % fase],
				["apertar", "manobra_esquerda"], ["apertar", "manobra_flip"], ["esperar", 0.25], ["foto", "fase%d_kickflip" % fase],
				["esperar", 6.0], ["foto", "fase%d_zumbis" % fase],
				["girar_camera", 2.5], ["esperar", 0.5], ["foto", "fase%d_outro_lado" % fase],
				["xp"], ["esperar", 0.8], ["foto", "fase%d_melhorias" % fase], ["escolher"],
				["chefe"], ["esperar", 5.0], ["foto", "fase%d_chefe" % fase], ["esperar", 3.0], ["foto", "fase%d_chefe2" % fase], ["sair"]]
	process_frame.connect(_quadro)

func _quadro() -> void:
	if not pronto:
		if root.get_node_or_null("Audio") == null:
			return
		pronto = true
		root.get_node("Salvamento").set("gravacao_ativa", false)
		load("res://scripts/fases/entrada_da_fase.gd").ativa = false
	if has_meta("cam_lado") and current_scene and current_scene.get("jogador"):
		var jc = current_scene.jogador
		var camc: Camera3D = get_meta("cam_lado")
		var frente_c: Vector3 = jc.direcao_frente()
		var lado_c: Vector3 = frente_c.cross(Vector3.UP).normalized()
		camc.global_position = jc.global_position - lado_c * float(get_meta("dist_lado")) + Vector3(0, 0.7, 0)
		camc.look_at(jc.global_position + Vector3(0, 0.55, 0), Vector3.UP)
	if ocupado:
		return
	if espera > 0.0:
		espera -= root.get_process_delta_time()
		return
	if indice >= passos.size():
		return
	var p: Array = passos[indice]
	indice += 1
	ocupado = true
	await _executar(p)
	ocupado = false

func _executar(p: Array) -> void:
	match p[0]:
		"cena":
			# A TV de fita nova abre por cima do menu quando o salvamento lido tem fita para mostrar.
			if not OS.get_environment("ROTEIRO").begins_with("fita"):
				await _executar(["sem_fitas_novas"])
			change_scene_to_file(p[1])
			espera = 0.5
		"cutscene":
			root.get_node("Cenas").cutscene_atual = p[1]
			change_scene_to_file("res://cenas/cutscenes/cutscene.tscn")
			espera = 0.0
		"cutscene_inteira":
			await _fotografar_cutscene()
		"fase":
			var quem := OS.get_environment("PERSONAGEM")
			root.get_node("Corrida").nova_corrida(quem if quem != "" else "bode")
			root.get_node("Corrida").indice_fase = p[1]
			change_scene_to_file("res://cenas/principal/jogo.tscn")
			espera = 0.5
		"com_entrada":
			load("res://scripts/fases/entrada_da_fase.gd").ativa = true
		"entrada_ate":
			var limite_e := Time.get_ticks_msec() + 15000
			while Time.get_ticks_msec() < limite_e:
				await process_frame
				if current_scene == null or not "entrada" in current_scene or current_scene.jogador == null:
					continue
				if current_scene.entrada == null or current_scene.entrada._tempo >= p[1]:
					break
			await process_frame
		"esperar":
			espera = p[1]
		"foto":
			await RenderingServer.frame_post_draw
			var imagem := root.get_viewport().get_texture().get_image()
			imagem.save_png(pasta.path_join(p[1] + ".png"))
			print("foto: ", p[1])
		"quadro":
			# Guarda um quadro reduzido para a folha de contato (sequências de animação).
			await RenderingServer.frame_post_draw
			var img := root.get_viewport().get_texture().get_image()
			var largura_q := 640
			img.resize(largura_q, int(largura_q * img.get_height() / float(img.get_width())), Image.INTERPOLATE_BILINEAR)
			_quadros.append(img)
		"folha":
			var cols := 3
			var q0: Image = _quadros[0]
			var linhas_f := int(ceil(_quadros.size() / float(cols)))
			var folha := Image.create(q0.get_width() * cols, q0.get_height() * linhas_f, false, q0.get_format())
			for i in _quadros.size():
				folha.blit_rect(_quadros[i], Rect2i(Vector2i.ZERO, q0.get_size()), Vector2i((i % cols) * q0.get_width(), (i / cols) * q0.get_height()))
			folha.save_png(pasta.path_join(p[1] + ".png"))
			_quadros.clear()
			print("folha: ", p[1])
		"folha_de_retratos":
			var antiga := current_scene.get_node_or_null("FolhaRetratos")
			if antiga:
				antiga.free()
			var camada := CanvasLayer.new()
			camada.name = "FolhaRetratos"
			camada.layer = 90
			current_scene.add_child(camada)
			var pano := ColorRect.new()
			pano.color = Color(0.2, 0.2, 0.23)
			pano.set_anchors_preset(Control.PRESET_FULL_RECT)
			camada.add_child(pano)
			var quem := ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]
			var colunas := 4 if p[1] else 10
			for l in 5:
				root.get_node("Corrida").personagem_id = quem[l]
				for c in colunas:
					var r = load("res://scripts/interfaces/hud/retrato_de_vida.gd").new()
					camada.add_child(r)
					r.scale = Vector2.ONE * (1.0 if p[1] else 0.9)
					r.position = Vector2(6 + c * (230 if p[1] else 127), 4 + l * 143)
					if not p[1]:
						r.get_child(r.get_child_count() - 1).visible = false
						r._rosto.definir(c)
						r.set_process(false)
						r._rosto._process(0.0)
					else:
						r._ao_alterar_vida([100.0, 60.0, 40.0, 10.0][c], 100.0)
						r.get_child(r.get_child_count() - 1).visible = false
						if c < 3:
							r._rosto.definir(0)
		"enquadrar_retratos":
			for r in current_scene.get_node("FolhaRetratos").get_children():
				if r.has_method("_posicionar_camera"):
					r._posicionar_camera(1.0)
		"hud_cheio":
			# Tudo do HUD ao mesmo tempo (também usado pelo teste de sobreposição).
			load("res://testes/interface/hud_cheio.gd").encher(current_scene.get_node("Interface/HUD"))
		"folha_de_sucata":
			var tema = load("res://scripts/interfaces/tema_da_interface.gd")
			var fundo := CanvasLayer.new()
			fundo.layer = 90
			current_scene.add_child(fundo)
			var chao := ColorRect.new()
			chao.color = Color(0.32, 0.32, 0.36)
			chao.set_anchors_preset(Control.PRESET_FULL_RECT)
			fundo.add_child(chao)
			var nomes := [["VOLTAR", "OPÇÃO COM NOME COMPRIDO"], ["DROPAR!", "JOGAR NOVAMENTE"], ["SIM", "ABANDONAR CORRIDA"]]
			for tipo in 3:
				for k in 2:
					for e in 4:
						var b: Button = tema.botao(nomes[tipo][k], func(): pass, 22 if k else 28, tipo)
						b.theme = tema.tema()
						fundo.add_child(b)
						b.position = Vector2(24 + e * 314, 20 + (tipo * 2 + k) * 72)
						b.add_theme_stylebox_override("normal", b.get_theme_stylebox(["normal", "hover", "pressed", "disabled"][e]))
						b.disabled = e == 3
			var x := 24.0
			var y := 470.0
			for controle in [false, true]:
				for acao in ["mover_frente", "pular", "acelerar", "frear", "interagir", "alternar_skate", "manobra_flip", "manobra_giro", "manobra_grind", "manobra_cima", "manobra_baixo", "manobra_esquerda", "manobra_direita", "pausar", "lista_de_golpes", "escolha_1", "ui_accept", "ui_up"]:
					var tq = load("res://scripts/interfaces/tecla_de_sucata.gd").criar("", 40.0, load("res://scripts/interfaces/tecla_de_sucata.gd").simbolo_da_acao(acao, controle))
					if x + tq.size.x > 1250.0:
						x = 24.0
						y += 48.0
					fundo.add_child(tq)
					tq.position = Vector2(x, y)
					x += tq.size.x + 8.0
				x = 24.0
				y += 52.0
		"metodo_menu":
			var menu = current_scene.get_node("Interface/Menu")
			menu.call(p[1])
		"metodo_menu_arg":
			current_scene.get_node("Interface/Menu").call(p[1], p[2])
		"dedo":  # [_, dedo, lugar, encostou]: fração da tela, ou pixels a partir do canto de baixo à direita
			_toque(p[1], _na_tela(p[2]), p[3])
		"mexer":
			var arrasto := InputEventScreenDrag.new()
			arrasto.index = p[1]
			arrasto.position = _na_tela(p[2])
			Input.parse_input_event(arrasto)
		"metodo_toque":
			root.get_node("Toque").set(p[1], p[2])
		"pressionar":
			Input.action_press(p[1])
		"soltar":
			Input.action_release(p[1])
		"seguir_lado":
			# Câmera que acompanha o jogador de lado (para sequências em movimento).
			var cs := Camera3D.new()
			cs.fov = 45.0
			current_scene.add_child(cs)
			cs.current = true
			set_meta("cam_lado", cs)
			set_meta("dist_lado", float(p[1]))
			var hud3 = current_scene.find_child("HUD", true, false)
			if hud3:
				hud3.visible = false
		"medir_pernas":
			var jm = current_scene.jogador
			var rigm = jm.animacoes.rig
			var esq: Skeleton3D = rigm.esqueleto
			await esq.skeleton_updated
			var base_y: float = jm.global_position.y
			var linha := "pernas %s:" % p[1]
			for o in ["pelvis", "foot_l", "ball_l", "foot_r", "ball_r"]:
				var i := esq.find_bone(o)
				var g: Vector3 = esq.global_transform * esq.get_bone_global_pose(i).origin
				var local: Vector3 = jm.animacoes.visual.global_transform.affine_inverse() * g
				linha += " %s=(%.2f, %.3f, %.2f)" % [o, local.x, g.y - base_y, local.z]
			var shape = jm.animacoes.skate_modelo.find_child("Shape", true, false)
			if shape:
				var caixa: AABB = shape.global_transform * shape.mesh.get_aabb()
				linha += " shape_topo=%.3f" % (caixa.end.y - base_y)
			linha += " vel=%.1f emp=%s derr=%s" % [jm.velocidade_horizontal(), jm.skate.empurrando, jm.skate.derrapando]
			print(linha)
		"segurar":
			Input.action_press(p[1])
			await create_timer(p[2]).timeout
			Input.action_release(p[1])
		"tecla":
			# Evento de ação de verdade (passa por _unhandled_input, como uma tecla).
			var ev_acao := InputEventAction.new()
			ev_acao.action = p[1]
			ev_acao.pressed = true
			Input.parse_input_event(ev_acao)
			await physics_frame
			var ev_solta := InputEventAction.new()
			ev_solta.action = p[1]
			ev_solta.pressed = false
			Input.parse_input_event(ev_solta)
		"apertar":
			Input.action_press(p[1])
			await create_timer(0.05).timeout
			Input.action_release(p[1])
			await physics_frame
		"girar_camera":
			var evento := InputEventMouseMotion.new()
			evento.relative = Vector2(900, 0)
			Input.parse_input_event(evento)
			espera = p[1] * 0.1
		"xp":
			current_scene.xp.adicionar(20.0)
		"escolher":
			await create_timer(0.5, true).timeout
			var tela = current_scene.tela_melhorias
			while tela.visible:
				tela._escolher(0)
				await create_timer(0.5, true).timeout
		"apresentar_de":
			for c in root.get_tree().get_nodes_in_group("chefes"):
				c.queue_free()
			var onde := Vector2.from_angle(TAU * float(p[1]) / 6.0) * (14.0 + 9.0 * (int(p[1]) % 3))
			current_scene.jogador.global_position = Vector3(onde.x, 0.6, onde.y)
			current_scene.chefes.chefe_final_invocado = false
			current_scene.chefes.invocar_chefe_final()
		"chefe":
			current_scene.tempo = current_scene.fase.duracao
			current_scene.chefes.invocar_chefe_final()
			current_scene.jogador.atributos.reducao_dano = 1.0
		"sem_ondas":
			current_scene.ondas.ativo = false
			current_scene.jogador.atributos.reducao_dano = 1.0
		"descer":
			if current_scene.jogador.no_skate:
				current_scene.jogador.alternar_modo()
		"poderes":
			for hab in p[1]:
				current_scene.jogador.atributos.habilidades[hab] = 5
		"sem_fitas_novas":
			for chave in root.get_node("Salvamento").dados:
				if "a_mostrar" in chave or "novas" in chave or "pendente" in chave:
					var velho = root.get_node("Salvamento").dados[chave]
					root.get_node("Salvamento").dados[chave] = [] if velho is Array else ""
		"ver_morador":
			for m in current_scene.moradores:
				if m.id == p[1]:
					current_scene.skatista.position = m.position + Vector3(1.6, 0, 2.2)
		"poderes_fusao":
			current_scene.jogador.atributos.habilidades["matilha_fantasma"] = 1
			current_scene.jogador.atributos.habilidades["cachorro_punk"] = 5
			current_scene.jogador.atributos.habilidades["shape_acorrentado"] = 1
		"zumbis_anel":
			var ja = current_scene.jogador
			for i in p[1]:
				var ang2 := TAU * float(i) / float(p[1])
				current_scene.inimigos.gerar(load("res://dados/inimigos/comum.tres"), ja.global_position + Vector3(cos(ang2), 0, sin(ang2)) * (5.0 + (i % 3) * 2.5), false, p[2] if p.size() > 2 else 3.0, 0.0)
		"melhorias_visuais":
			var corrida = root.get_node("Corrida")
			for mid in p[1]:
				var mel = load("res://dados/melhorias/%s.tres" % mid)
				corrida.melhorias[mid] = mel.nivel_maximo
				root.get_node("Eventos").melhoria_escolhida.emit(mel, mel.nivel_maximo)
		"retrato_frente", "retrato_costas":
			var jr = current_scene.jogador
			var cr := Camera3D.new()
			cr.fov = 32.0
			current_scene.add_child(cr)
			var sinal := 1.0 if p[0] == "retrato_frente" else -1.0
			var alvo_r: Vector3 = jr.global_position + Vector3(0, 1.15, 0)
			cr.global_position = alvo_r + jr.direcao_frente() * 3.2 * sinal + Vector3(0, 0.4, 0) + jr.direcao_frente().cross(Vector3.UP) * 0.6
			cr.look_at(alvo_r, Vector3.UP)
			cr.current = true
			var hud_r = current_scene.find_child("HUD", true, false)
			if hud_r:
				hud_r.visible = false
		"dificuldade_marcada":
			root.get_node("Salvamento").dados["dificuldade"] = p[1]
		"perguntar_dificuldade":
			root.get_node("Cenas").perguntar_dificuldade = true
		"recordes_de_foto":
			var quais := ["role", "quebrada", "deadline"]
			var fases_r := ["pista_velha", "pizzaria", "metro", "glub_park", "usina", "marco_zero"]
			for i in 6:
				root.get_node("Salvamento").dados["recordes_por_fase"][fases_r[i]] = {"pontos": 123456 * (i + 1), "dificuldade": quais[i % 3]}
		"mapa_na_porta":
			var mapa_p = current_scene
			var ilha_p = mapa_p.ilhas[p[1]]
			mapa_p.skatista.colocar(ilha_p.no_mapa(ilha_p.chegada), PI)
			mapa_p.camera.colocar(0.6)
		"mapa_estado":
			var qual: String = p[1] if p.size() > 1 and p[1] != "" else "completo"
			var cor_m = root.get_node("Corrida")
			cor_m.nova_corrida("bode")
			var feitos := {"comeco": [], "ponte": ["pista_velha"], "meio": ["pista_velha", "pizzaria"], "completo": ["pista_velha", "pizzaria", "metro", "glub_park", "usina"]}
			cor_m.nos_concluidos = feitos[qual]
			cor_m.saidas_secretas = ["pista_velha", "pizzaria", "metro", "glub_park"] if qual == "completo" else (["pista_velha"] if qual == "ponte" else [])
			var sal_m = root.get_node("Salvamento")
			for id_v in feitos[qual]:
				sal_m.registrar_fase_vencida(id_v)
			sal_m.dados["estrelas"] = {"pista_velha": 3, "pizzaria": 1} if qual != "comeco" else {}
			sal_m.dados["recordes_por_fase"] = {"pista_velha": {"pontos": 92340, "dificuldade": "quebrada"}, "pizzaria": {"pontos": 31870, "dificuldade": "role"}} if qual != "comeco" else {}
			sal_m.dados["fases_amanhecidas"] = ["pista_velha"] if qual != "comeco" else []
			sal_m.dados["latinhas_douradas"] = ["pista_velha:0"] if qual != "comeco" else []
			var regras = load("res://scripts/mapa/mapa_da_corrida.gd")
			cor_m.caminhos_vistos = []
			if qual != "ponte":
				for c_m in regras.CAMINHOS:
					if regras.caminho_aberto(c_m):
						cor_m.caminhos_vistos.append(regras.chave_do_caminho(c_m))
		"medir_menu":  # quanto a loja demora para abrir, 6 vezes (a primeira esquenta o cache)
			var tempos: Array[int] = []
			var primeiros: Array[int] = []
			for i_m in 6:
				var antes_m := Time.get_ticks_usec()
				change_scene_to_file("res://cenas/menus/menu_principal.tscn")
				await process_frame
				await process_frame
				primeiros.append(int((Time.get_ticks_usec() - antes_m) / 1000.0))
				for q_m in 2:
					await process_frame
				tempos.append(int((Time.get_ticks_usec() - antes_m) / 1000.0))
				await create_timer(0.4).timeout
			print("medida abrir a loja, até o 1º quadro e até o 4º (ms): ", primeiros, " ", tempos)
		"medir":  # quadros por segundo sem limite, por 2 s
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0
			var q0 := Engine.get_frames_drawn()
			await create_timer(2.0, true, false, true).timeout
			print("medida %s: %d qps, %d desenhos" % [p[1], (Engine.get_frames_drawn() - q0) / 2, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		"contar":  # objetos vivos, nós, órfãos e memória
			print("contagem %s: %d objetos, %d nós, %d órfãos, %d recursos, %.1f MB, %.1f MB de vídeo" % [p[1], Performance.get_monitor(Performance.OBJECT_COUNT),
				Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
		"qualidade":
			root.get_node("Configuracoes").definir("predefinicao", p[1])
		"video":  # muda uma opção de vídeo na hora: ["video", "estilo", 2]
			root.get_node("Configuracoes").definir(p[1], p[2])
		"lotar":
			var g_l = current_scene.inimigos
			var tipos_l := ["comum", "corredor", "tanque", "cuspidor", "mutante"]
			for i_l in g_l.limite:
				var ang_l: float = TAU * i_l / g_l.limite
				var onde_l: Vector3 = g_l.ponto_navegavel(current_scene.jogador.global_position + Vector3(cos(ang_l), 0, sin(ang_l)) * (8.0 + (i_l % 7) * 5.0))
				g_l.gerar(load("res://dados/inimigos/%s.tres" % tipos_l[i_l % 5]), onde_l + Vector3(0, 0.3, 0), false, 50.0, 0.0)
		"passear":
			var lim_p: Rect2 = current_scene.pista.limites
			var c_p := lim_p.get_center()
			var alvos_p := [current_scene.pista.ponto_arena, Vector3(c_p.x - lim_p.size.x * 0.3, 0, c_p.y - lim_p.size.y * 0.3), Vector3(c_p.x + lim_p.size.x * 0.3, 0, c_p.y + lim_p.size.y * 0.3)]
			current_scene.jogador.global_position = current_scene.inimigos.ponto_navegavel(alvos_p[p[1]]) + Vector3(0, 0.5, 0)
		"olhar_recheio":
			var rec = current_scene.pista.recheio
			var de_r := Vector3(0, 6, 10)
			var alvo_r := Vector3.ZERO
			var n_r: int = p[2]
			match p[1]:
				"forte":
					de_r = rec.vista_forte[0]
					alvo_r = rec.vista_forte[1]
				"lugar":
					var l_r: Dictionary = current_scene.pista.lugares[n_r % current_scene.pista.lugares.size()]
					var porta_r: Vector3 = l_r["portas"][0]
					var centro_r: Vector3 = l_r["centro"]
					alvo_r = centro_r + Vector3(0, 1.2, 0)
					de_r = porta_r.lerp(Vector3(centro_r.x, porta_r.y, centro_r.z), 0.25) + Vector3(0, 2.6, 0)
				"linha":
					var li_r = rec.linhas[n_r % rec.linhas.size()]
					var a_r: Vector3 = li_r.passos[0][1]
					var b_r: Vector3 = li_r.passos[2][2]
					de_r = a_r - (b_r - a_r).normalized() * 7.0 + Vector3(0, 5.5, 0)
					alvo_r = b_r
				"atalho":
					if not rec.atalhos.is_empty():
						alvo_r = rec.atalhos[n_r % rec.atalhos.size()] - Vector3(0, 1.5, 0)
						de_r = alvo_r + Vector3(13, 6, 13)
				"cartaz":
					var ct_r: Array = rec.onde_ha_cartaz[n_r % rec.onde_ha_cartaz.size()]
					alvo_r = ct_r[0] + Vector3(0, 1.7, 0)
					de_r = alvo_r + Vector3(sin(deg_to_rad(ct_r[1])), 0.1, cos(deg_to_rad(ct_r[1]))) * 4.0
				"acontece":
					var ac_r: Dictionary = rec.acontecimentos.lista[n_r % rec.acontecimentos.lista.size()]
					alvo_r = ac_r["no"].global_position + Vector3(0, 1.0, 0)
					de_r = alvo_r + ac_r["no"].global_basis.z.normalized() * 7.5 + Vector3(2.0, 2.5, 0)
					rec.acontecimentos.disparar(ac_r)
			if not is_instance_valid(_cam_recheio):
				_cam_recheio = Camera3D.new()
				_cam_recheio.far = 600.0
				current_scene.add_child(_cam_recheio)
				current_scene.find_child("HUD", true, false).visible = false
			_cam_recheio.global_position = de_r
			_cam_recheio.look_at(alvo_r, Vector3.UP)
			_cam_recheio.current = true
		"ronda_de_defeitos":
			await _ronda_de_defeitos(p[1])
		"fechar_do_menu":
			current_scene.get_node("Interface/Menu")._sobreposicao.queue_free()
		"pichar_muro":
			await _pichar_muro()
		"ronda_de_pixos":
			await _ronda_de_pixos(p[1])
		"arena_de_cima":
			var ar = get_first_node_in_group("arena_do_chefe")
			print("ARENA para fora %.1f m, raio %.0f, trilhos inteiros %d, cortados %d, cerca em obstáculo %d, %.1f ms" % [ar.lugar.para_fora, ar.raio, ar.lugar.inteiros, ar.lugar.cortados, ar.lugar.ruins, ar.lugar.tempo_ms])
			var cam_a := Camera3D.new()
			cam_a.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam_a.size = ar.raio * 2.0 + 10.0
			cam_a.far = 300.0
			current_scene.add_child(cam_a)
			cam_a.global_position = ar.centro + Vector3(0, 90, 0)
			var sol_a := DirectionalLight3D.new()
			sol_a.light_energy = 2.2
			sol_a.rotation_degrees = Vector3(-70, 30, 0)
			current_scene.add_child(sol_a)
			# Os trilhos acesos: verde = inteiro lá dentro, amarelo = cortado, vermelho = fora de uso.
			for tr0 in ar._limitados:
				if tr0.ponto_em(0.5).distance_to(ar.centro) > ar.raio + 25.0:
					continue
				var cor0 := Color.GREEN if tr0.trechos.is_empty() else Color.YELLOW
				for k in int(tr0.comprimento() * 1.5):
					var tk: float = k / (tr0.comprimento() * 1.5)
					_ponto_aceso(tr0.ponto_em(tk), cor0 if tr0.vale_em(tk) else Color.RED, 0.5)
			for k2 in 90:
				_ponto_aceso(ar.centro + Vector3(cos(TAU * k2 / 90.0) * ar.raio, 0.4, sin(TAU * k2 / 90.0) * ar.raio), Color.WHITE, 0.6)
			cam_a.rotation_degrees = Vector3(-90, 0, 0)
			cam_a.current = true
			current_scene.find_child("HUD", true, false).visible = false
		"arena_no_trilho":  # refaz a arena num lugar que corta um corrimão, para ver a chapa
			var velha = get_first_node_in_group("arena_do_chefe")
			velha.remove_from_group("arena_do_chefe")
			velha.free()
			var nova_a = load("res://scripts/chefes/arena_do_chefe.gd").new()
			nova_a.lugar = load("res://scripts/chefes/lugar_da_arena.gd").new()
			var escolhido = null
			for tr in get_nodes_in_group("trilhos"):
				if escolhido == null or tr.comprimento() > escolhido.comprimento():
					escolhido = tr
			var dir_a: Vector3 = escolhido.direcao_em(0.5) * Vector3(1, 0, 1)
			nova_a.lugar.centro = Vector3(escolhido.ponto_em(0.5).x, 0.0, escolhido.ponto_em(0.5).z) - dir_a.normalized() * 20.0
			nova_a.lugar.raio = 20.0
			current_scene.add_child(nova_a)
			nova_a.montar(current_scene.jogador.global_position, current_scene.jogador.global_position)
		"trilho_cortado":
			var ar2 = get_first_node_in_group("arena_do_chefe")
			for tr2 in ar2._limitados:
				if tr2.trechos.is_empty():
					continue
				var t_c: float = tr2.trechos[0].y if tr2.trechos[0].y < 1.0 else tr2.trechos[0].x
				var pc: Vector3 = tr2.ponto_em(t_c)
				var para_dentro: Vector3 = (ar2.centro - pc) * Vector3(1, 0, 1)
				para_dentro = para_dentro.normalized()
				var cam_c := Camera3D.new()
				current_scene.add_child(cam_c)
				cam_c.global_position = pc + para_dentro * 5.0 + para_dentro.cross(Vector3.UP) * 2.2 + Vector3(0, 1.8, 0)
				cam_c.look_at(pc + Vector3(0, 0.4, 0), Vector3.UP)
				cam_c.current = true
				break
		"vista_de_cima":
			var cam_v := Camera3D.new()
			cam_v.projection = Camera3D.PROJECTION_ORTHOGONAL
			var lim_v: Rect2 = current_scene.pista.limites
			cam_v.size = maxf(lim_v.size.y, lim_v.size.x * 9.0 / 16.0) + 6.0
			cam_v.far = 400.0
			current_scene.add_child(cam_v)
			cam_v.global_position = Vector3(lim_v.get_center().x, 150, lim_v.get_center().y)
			cam_v.rotation_degrees = Vector3(-90, 0, 0)
			cam_v.current = true
			current_scene.find_child("HUD", true, false).visible = false
		"mapa_alto":
			Input.action_press("ver_mapa") if p[1] else Input.action_release("ver_mapa")
		"olhar_ponte":
			var lig = current_scene.ligacoes[p[1]]
			var alvo_p: Vector3 = lig._barreiras.get_child(0).global_position if lig._barreiras.get_child_count() > 0 else lig.global_position
			var de_p: Vector3 = current_scene.ilhas[String(p[1]).get_slice(">", 0)].global_position
			var cam_p := Camera3D.new()
			current_scene.add_child(cam_p)
			var volta_p: Vector3 = (de_p - alvo_p) * Vector3(1, 0, 1)
			cam_p.global_position = alvo_p + volta_p.normalized() * 7.0 + Vector3(0, 3.0, 0)
			cam_p.look_at(alvo_p + Vector3(0, 0.8, 0), Vector3.UP)
			cam_p.current = true
		"mapa_no":  # id, na porta (true) ou no canto de baixo da ilha
			var ilha_q = current_scene.ilhas[p[1]]
			current_scene.skatista.colocar(ilha_q.no_mapa(ilha_q.chegada if p[2] else Vector3(0, 0, 0.82 * ilha_q.borda_na_direcao(Vector2(0, 1)).y)), PI)
			current_scene.camera.colocar(0.0)
		"mapa_embalo":  # ilha, ponto local e direção: já embalado e pulando
			var s_e = current_scene.skatista
			var ilha_b = current_scene.ilhas[p[1]]
			s_e.colocar(ilha_b.no_mapa(p[2]), PI)
			s_e.velocidade = (p[3] as Vector2).normalized() * 8.0
			s_e.pular()
			current_scene.camera.colocar(0.6)
		"mapa_em":  # ponto local da ilha e giro da câmera
			var ilha_e = current_scene.ilhas[p[1]]
			current_scene.skatista.colocar(ilha_e.no_mapa(p[2]), p[3] + PI)
			current_scene.camera.colocar(p[3])
		"metodo_mapa":
			current_scene.call(p[1], p[2])
		"bonus":
			var cor_b = root.get_node("Corrida")
			cor_b.nova_corrida("bode")
			cor_b.entrar_no(p[1])
			change_scene_to_file("res://cenas/principal/jogo.tscn")
			espera = 0.5
		"camera_alta":
			var cam_a := Camera3D.new()
			cam_a.far = 400.0
			current_scene.add_child(cam_a)
			cam_a.global_position = Vector3(0, 52, 46)
			cam_a.look_at(Vector3(0, 0, -2), Vector3.UP)
			cam_a.current = true
			var hud_a = current_scene.find_child("HUD", true, false)
			if hud_a:
				hud_a.visible = false
		"metodo_cenario":
			current_scene.get_node("Cenario").call(p[1], p[2])
		"recordes_falsos":
			root.get_node("Salvamento").dados["recordes"] = [{"pontos": 184200, "personagem": "bode", "dificuldade": "deadline"}, {"pontos": 96350, "personagem": "rata", "dificuldade": "quebrada"}, {"pontos": 41080, "personagem": "bode", "dificuldade": "role"}]
		"quadro_da_atuacao":
			# Congela a atuação num ponto (0 a 1), com os efeitos até ali.
			var at = current_scene.get_node("Cenario").fila.skatistas[p[1]]["atuacao"]
			at.set_process(false)
			if at.tocando != p[2]:
				at.tocar(p[2])
			var ate: float = at.duracao() * p[3]
			while at._t < ate:
				at._process(0.02)
			espera = 0.12
		"corrida_falsa":
			root.get_node("Salvamento").dados["corrida_salva"] = {"no_do_mapa": "pizzaria", "indice_fase": 1, "ciclo": 0}
		"pecas_poucas":
			var sal_p = root.get_node("Salvamento")
			sal_p.dados["pecas"] = sal_p._dados_padrao()["pecas"]
			sal_p.dados["latinhas"] = 900
		"combo_longo":
			root.get_node("Eventos").combo_atualizado.emit(9, 2.35, PackedStringArray(["Kickflip", "50-50 Grind", "Heelflip Indy",
				"Manual", "360 Flip", "Boardslide", "Pop Shove-it", "Nosegrind", "Varial Heelflip"]), 48250)
		"liberar_alguns":
			var sal = root.get_node("Salvamento")
			sal.dados["personagens"] = ["bode", "corre", "fominha", "marrom", "rata"]
		"minichefe":
			current_scene.chefes.gerar_minichefe_da_fase()
		"tab":
			var ev := InputEventKey.new()
			ev.physical_keycode = KEY_TAB
			ev.pressed = true
			Input.parse_input_event(ev)
			await physics_frame
			var ev2 := InputEventKey.new()
			ev2.physical_keycode = KEY_TAB
			ev2.pressed = false
			Input.parse_input_event(ev2)
		"no":
			current_scene.get_node(p[1]).call(p[2])
		"no_arg":
			current_scene.get_node(p[1]).call(p[2], p[3], func(): pass)
		"bancada_de_madeira":
			var tema = load("res://scripts/interfaces/tema_da_interface.gd")
			var fundo := ColorRect.new()
			fundo.name = "Bancada"
			fundo.color = Color(0.2, 0.22, 0.27)
			fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
			fundo.theme = tema.tema()
			var camada := CanvasLayer.new()
			camada.layer = 90
			root.add_child(camada)
			camada.add_child(fundo)
			for tipo in 3:
				for estado in 4:
					var b_m: Button = tema.botao(["CONFIGURAÇÕES", "DROPAR!", "ABANDONAR"][tipo] if estado > 0 else ["JOGAR", "CONTINUAR", "APAGAR"][tipo], func(): pass, 32, tipo)
					b_m.position = Vector2(40 + estado * 305, 40 + tipo * 95)
					b_m.size = Vector2(280, 66)
					fundo.add_child(b_m)
					if estado == 0:
						b_m.add_to_group("bancada")
					if estado == 1:
						b_m.add_theme_stylebox_override("normal", b_m.get_theme_stylebox("disabled"))
					elif estado == 2:
						b_m.get_theme_stylebox("normal").dono = 0
						b_m.get_theme_stylebox("normal").estado = "foco"
					elif estado == 3:
						b_m.get_theme_stylebox("normal").dono = 0
						b_m.get_theme_stylebox("normal").estado = "apertado"
			var y_m := 340.0
			for par in [["VOLTAR", 22, 200], ["ABRIR LISTA DE GOLPES", 24, 420], ["REINICIAR A CORRIDA DO COMEÇO", 18, 420], ["NÃO", 24, 120]]:
				var c_m: Button = tema.botao(par[0], func(): pass, par[1], 0)
				c_m.position = Vector2(40, y_m)
				c_m.size = Vector2(par[2], par[1] * 2)
				fundo.add_child(c_m)
				y_m += par[1] * 2 + 24
			var preco: Button = tema.com_latinha(tema.botao_principal("1.500", func(): pass, 24))
			preco.position = Vector2(540, 340)
			preco.size = Vector2(200, 52)
			fundo.add_child(preco)
			var teclas_m := ["W", "Q", "SHIFT", "ESPAÇO"]
			for i_m in 4:
				var tecla_m = load("res://scripts/interfaces/tecla_de_sucata.gd").criar(["mover_frente", "derrapar", "acelerar", "pular"][i_m], 54.0)
				tecla_m.position = Vector2(540 + i_m * 130, 430)
				fundo.add_child(tecla_m)
			var alta := PanelContainer.new()
			alta.add_theme_stylebox_override("panel", load("res://scripts/interfaces/sucata_3d.gd").estilo(0, "normal", 31))
			alta.position = Vector2(540, 520)
			alta.size = Vector2(300, 170)
			fundo.add_child(alta)
			var quadro := Panel.new()
			quadro.add_theme_stylebox_override("panel", load("res://scripts/interfaces/sucata_3d.gd").estilo(6, "normal", 5, Vector4.ZERO))
			quadro.position = Vector2(900, 520)
			quadro.size = Vector2(150, 150)
			fundo.add_child(quadro)
		"prova_da_madeira":
			await _provar_madeira()
		"foco_da_bancada":
			(get_nodes_in_group("bancada")[p[1]] as Button).grab_focus()
		"aparelho":
			root.get_node("Configuracoes").usando_controle = p[1]
			root.get_node("Eventos").dispositivo_alterado.emit(p[1])
		"tecla_maldita":
			var painel_m = current_scene.find_children("*", "PainelDeManobras", true, false)[0]
			for nome_m in 11:
				current_scene.jogador.combos.acrescentar("Teste %d" % nome_m, 100)
			painel_m._tecla_maldita.visible = true
		"recado_de_controles":
			var cfg_r = root.get_node("Configuracoes")
			cfg_r._acoes_usuario["manobra_flip"] = PackedStringArray(["tecla:Q", "joy_botao:2"])
			cfg_r._migrar_teclas_da_v6()
			cfg_r._acoes_usuario["mochila"] = PackedStringArray(["tecla:E", "joy_botao:7"])
			current_scene.find_children("*", "MenuDeConfiguracoes", true, false)[0]._reconstruir_controles()
		"aba":
			var abas: TabContainer = current_scene.find_children("*", "TabContainer", true, false)[0]
			abas.current_tab = p[1]
		"fechar_config":
			var cfgs := current_scene.find_children("*", "MenuDeConfiguracoes", true, false)
			for c in cfgs:
				c.fechar()
		"matar_chefes":
			for c in current_scene.get_tree().get_nodes_in_group("chefes"):
				c.vida = 1.0  # o chefe final tem casca grossa
				c.vestir_forma(9)
				c.receber_dano(999999.0, {})
		"matar_zumbis":
			for inim in current_scene.inimigos.ativos.duplicate():
				inim.receber_dano(99999.0, {})
		"latinhas_perto":
			var j = current_scene.jogador
			for i in p[1]:
				current_scene.recompensas.soltar("latinha", j.global_position + Vector3(0.3 * i, 0.5, 0.2), 1.0)
		"ferir":
			current_scene.jogador.atributos.reducao_dano = 0.0
			current_scene.jogador.receber_dano(float(p[1]), current_scene.jogador.global_position + Vector3(1, 0, 0), true)
		"morrer":
			current_scene.jogador.atributos.reducao_dano = 0.0
			current_scene.jogador.receber_dano(999999.0, current_scene.jogador.global_position, true)
		"lofi":
			var cfg = root.get_node("Configuracoes")
			cfg.estilo = 0 if p[1] else 1
			cfg.aplicar_video()
			cfg.alterado.emit()
		"linha_bloqueada":
			var lista = current_scene.get_node("Interface/MenuDePausa")._lista
			for i in lista.fichas.size():
				if lista.fichas[i].bloqueado:
					lista._escolher(i)
					break
		"sair":
			quit()
		"foco_carta":
			var tela = current_scene.tela_melhorias
			(tela._cartas.get_child(p[1]).get_child(0) as Control).grab_focus()
		"depurar_nivel":
			var tela = current_scene.tela_melhorias
			print("nivel texto=", tela._nivel.get_node("Texto").text, " corrida=", root.get_node("Corrida").nivel, " pend=", tela._sistema.pendentes, " mais=", tela._mais.visible)
		"congelar":  # para todo mundo; clima e câmera seguem
			for no_c in [current_scene.jogador, current_scene.inimigos]:
				no_c.process_mode = Node.PROCESS_MODE_DISABLED
		"rolar_video":
			root.find_child("Vídeo", true, false).controles[p[1]].grab_focus()
			await create_timer(0.4).timeout
		"na_aba_de_video":
			root.find_child("Vídeo", true, false).callv(p[1], p.slice(2))
		"medidas_de_video":
			print("medida: predefinição %d" % root.get_node("Configuracoes").predefinicao)
		"chover":
			var cl = current_scene.clima
			cl.clima = "chuva"
			cl._criar_chuva()
			RenderingServer.global_shader_parameter_set("molhado", 1.0)
		"melhorias_sozinhas":
			var ms = current_scene.melhorias
			root.get_node("Corrida").melhorias = {"lixa_afiada": 1, "joelheiras": 1, "roda_reserva": 1}
			for k in int(p[1]):
				ms.melhorar_sozinho()
		"respiro":
			current_scene._ao_iniciar_respiro(9.0)
		"pular_fitas":
			current_scene.get_node("FitasNovas").pular_todas()
			current_scene._ao_terminar_respiro()
		"mochila_da_escolha":
			root.get_node("Corrida").melhorias["fusao_show_de_alta_tensao"] = 1
			current_scene.mochila.abrir_escolha()
		"marcar_da_escolha":
			for k in p[1]:
				current_scene.mochila.alternar(k)
		"abrir_mochila":
			var moc = current_scene.mochila
			if moc.visible:
				moc.fechar()
			else:
				moc.abrir()
		"item_da_mochila":
			current_scene.mochila.botoes[p[1]].grab_focus()
		"encher_mochila":
			var cm = root.get_node("Corrida")
			cm.melhorias.clear()
			var todos := []
			for arquivo in DirAccess.get_files_at("res://dados/melhorias"):
				var id = arquivo.trim_suffix(".tres")
				if not id in ["poder_ratazanas", "poder_marmitas_bomba", "poder_microfonia", "poder_chuva_de_tijolos"]:
					todos.append(id)
			for k in p[1]:
				var id2 = todos[(k * 17) % todos.size()]
				var dm = load("res://dados/melhorias/%s.tres" % id2)
				cm.melhorias[id2] = dm.nivel_maximo if dm.eh_evolucao() else 1 + k % dm.nivel_maximo
			current_scene.jogador.recalcular_atributos()
		"escolher_carta":
			current_scene.tela_melhorias._escolher(p[1])
		"melhorias":
			for id in p[1]:
				root.get_node("Corrida").melhorias[id] = p[1][id]
		"escolher_uma":
			current_scene.tela_melhorias._escolher(0)
		"xp_muito":
			var corrida = root.get_node("Corrida")
			corrida.melhorias["lixa_afiada"] = 2
			corrida.melhorias["remada_forte"] = 3
			corrida.melhorias["olho_de_lince"] = 1
			current_scene.xp.adicionar(400.0)
		"rever_cutscenes":
			var catalogo: GDScript = load("res://scripts/cutscenes/catalogo_de_cutscenes.gd")
			root.get_node("Salvamento").dados["cutscenes_vistas"] = catalogo.LISTA.slice(0, int(p[1])).map(func(c: Dictionary) -> String: return c["id"])
			var antiga := current_scene.get_node_or_null("ReverQA")
			if antiga:
				antiga.free()
			var camada := CanvasLayer.new()
			camada.name = "ReverQA"
			camada.layer = 90
			current_scene.add_child(camada)
			camada.add_child((load("res://scripts/interfaces/tela_de_cutscenes.gd") as GDScript).new())
		"vitrine_rostos":
			var palco := Node3D.new()
			current_scene.add_child(palco)
			for filho in current_scene.get_children():
				if filho is CanvasLayer:
					filho.visible = false
			var luz := DirectionalLight3D.new()
			luz.rotation = Vector3(deg_to_rad(-30), deg_to_rad(20), 0)
			luz.light_energy = 1.1
			palco.add_child(luz)
			var ids := ["bode", "corre", "fominha", "marrom", "rata", "tijolo"]
			for i in ids.size():
				var dados = load("res://dados/personagens/%s.tres" % ids[i])
				var m := ModeloHumanoide.criar(dados.aparencia_completa())
				palco.add_child(m)
				m.global_position = Vector3((i - 2) * 0.62, 200.0, 0)
				m.tocar(&"parado", 0.0)
				var rosto := RostoExpressivo.prender(m)
				rosto.definir([RostoExpressivo.Expressao.NORMAL, RostoExpressivo.Expressao.FELIZ, RostoExpressivo.Expressao.MEDO,
					RostoExpressivo.Expressao.RAIVA, RostoExpressivo.Expressao.DOR][i])
			var cam_r := Camera3D.new()
			cam_r.fov = 30.0
			palco.add_child(cam_r)
			cam_r.global_position = Vector3(0, 201.7, 3.2)
			cam_r.look_at(Vector3(0, 201.64, 0), Vector3.UP)
			cam_r.current = true
		"onda":
			(current_scene.find_child("OndaVerde", true, false)).agendar(p[1] + 0.0)
		"sem_xp":
			# Nada de subir de nível no meio das fotos.
			current_scene.recompensas.process_mode = Node.PROCESS_MODE_DISABLED
		"imortal":
			current_scene.jogador.atributos.reducao_dano = 1.0
		"trocar_forma":
			var cf = current_scene.chefes.chefes_vivos[0]
			cf.invulneravel = false
			cf._casca = null
			cf.receber_dano(cf.vida_maxima * 9.0, {"tipo": "manobra", "classe": 3})
		"seguir_chefe":
			var cs = current_scene.chefes.chefes_vivos
			if has_meta("cam_chefe") and not cs.is_empty():
				var cv: Camera3D = get_meta("cam_chefe")
				cv.global_position = cs[0].global_position + Vector3(6, 4.5, 9)
				cv.look_at(cs[0].global_position + Vector3(0, 1.5, 0), Vector3.UP)
		"limpar_zumbis":
			current_scene.inimigos.limpar_todos(false)
		"ataque_do_chefe":
			var ch = current_scene.chefes.chefes_vivos[0]
			if ch.ataque_atual:
				ch._terminar_ataque()
			ch.vestir_forma(int(OS.get_environment("FORMA")) if OS.has_environment("FORMA") else int(OS.get_environment("FURIA") != ""))
			ch.global_position = current_scene.jogador.global_position + Vector3(0, 0.1, -9)
			ch._ataque_marcado = p[1]
			ch._iniciar_ataque(9.0)
			if not has_meta("cam_chefe"):
				var cc := Camera3D.new()
				cc.fov = 60.0
				current_scene.add_child(cc)
				cc.global_position = current_scene.jogador.global_position + Vector3(11, 6.5, 9)
				cc.look_at(current_scene.jogador.global_position + Vector3(0, 1.5, -6), Vector3.UP)
				cc.current = true
				set_meta("cam_chefe", cc)
		"camera_no_jogador":  # câmera parada a tantos metros do skatista (lado, altura, frente)
			var cj := Camera3D.new()
			current_scene.add_child(cj)
			cj.global_position = current_scene.jogador.global_position + p[1]
			cj.look_at(current_scene.jogador.global_position + Vector3(0, 0.95, 0), Vector3.UP)
			cj.current = true
		"camera":
			var cam := Camera3D.new()
			cam.far = 600.0
			current_scene.add_child(cam)
			cam.global_position = p[1]
			cam.look_at(p[2], Vector3.UP)
			cam.current = true
			var hud = current_scene.find_child("HUD", true, false)
			if hud:
				hud.visible = false
		"tutorial_visto":
			root.get_node("Salvamento").dados["tutorial_concluido"] = true
		"sem_tutorial_visto":
			root.get_node("Salvamento").dados["tutorial_concluido"] = false
			root.get_node("Configuracoes").mostrar_tutorial = true
		"tutorial_avancar":
			var jogo = get_first_node_in_group("gerenciador_de_fases")
			for i in p[1]:
				jogo.tutorial._avancar()
		"medir_cartao":
			var hud = current_scene.find_child("HUD", true, false)
			var c = hud.find_children("*", "CartaoDoTutorial", true, false)[0]
			for n in c.find_children("*", "Control", true, false):
				print("MEDIR ", n.get_path(), " ", n.get_class(), " min=", n.get_combined_minimum_size(), " tam=", n.size)
		"garagem":
			var pers = current_scene.get_node("Interface/Personalizacao")
			match String(p[1]):
				"tipo": pers._selecionar_tipo(String(p[2]))
				"peca": pers._selecionar_peca(String(p[2]))
				"vista": pers._vista(String(p[2]))
				"raridade": pers._filtrar_raridade(int(p[2]))
				"rolar": pers._rolagem.scroll_vertical = int(p[2])
				"acao": pers._ver_em_acao()
				"fechar": pers._fechar_filmadora()
				"girar": pers._vitrine.girar(float(p[2]), float(p[3]))
		"derrubar":
			var jq = current_scene.jogador
			jq.velocity = jq.direcao_frente() * float(p[1])
			jq.skate.cair("teste")
		"todas_melhorias":
			# Aplica todas as melhorias no nível pedido (dispara o sinal: peças + pulso).
			var corrida2 = root.get_node("Corrida")
			var banco = load("res://scripts/utilidades/banco_de_dados.gd")
			for m in banco.melhorias():
				var alvo: int = mini(int(p[1]), m.nivel_maximo)
				corrida2.melhorias[String(m.id)] = alvo
				root.get_node("Eventos").melhoria_escolhida.emit(m, alvo)
			current_scene.jogador.recalcular_atributos()
		"orbita":
			# Câmera perto do jogador num ângulo (graus, em volta do rumo), altura e distância.
			var jo = current_scene.jogador
			var frente: Vector3 = jo.direcao_frente()
			var angulo := deg_to_rad(float(p[1]))
			var direcao := frente.rotated(Vector3.UP, angulo)
			var cam3: Camera3D = get_meta("cam_orbita") if has_meta("cam_orbita") else null
			if cam3 == null:
				cam3 = Camera3D.new()
				cam3.fov = 40.0
				current_scene.add_child(cam3)
				set_meta("cam_orbita", cam3)
			var alvo_y: float = float(p[4]) if p.size() > 4 else 1.0
			cam3.global_position = jo.global_position + direcao * float(p[3]) + Vector3(0, float(p[2]), 0)
			cam3.look_at(jo.global_position + Vector3(0, alvo_y, 0), Vector3.UP)
			cam3.current = true
			var hud2 = current_scene.find_child("HUD", true, false)
			if hud2:
				hud2.visible = false
		"camera_lado":
			# Câmera fixa ao lado do jogador (olhando de lado para o movimento).
			var jl = current_scene.jogador
			var lado: Vector3 = jl.direcao_frente().cross(Vector3.UP).normalized()
			var cam2 := Camera3D.new()
			current_scene.add_child(cam2)
			cam2.global_position = jl.global_position + lado * 4.5 + jl.direcao_frente() * 2.0 + Vector3(0, 1.4, 0)
			cam2.look_at(jl.global_position + jl.direcao_frente() * 1.5 + Vector3(0, 0.6, 0), Vector3.UP)
			cam2.current = true
		"liberar_manobras":
			var caminho = load("res://scripts/progressao/caminho_das_fitas.gd")
			for m in caminho.todas():
				if not root.get_node("Salvamento").tem_fita(caminho.alvo(m)):
					root.get_node("Salvamento").dados["fitas"].append(caminho.alvo(m))
			if current_scene and current_scene.get("jogador"):
				current_scene.jogador.manobras.atualizar_disponiveis()
		"preparar_salto":
			var js = current_scene.jogador
			for z in current_scene.inimigos.get_children():
				if z.has_method("receber_dano") and z.ativo:
					current_scene.inimigos.devolver(z)
			js.combos.finalizar(false)
			js.velocity = Vector3.ZERO
			js.global_position = current_scene.pista.ponto_inicial
			js.rumo = current_scene.pista.rumo_inicial
			js.camera._yaw = js.rumo + PI
			js.vida = js.atributos.vida_maxima
			await create_timer(0.7).timeout
			await _executar(["zumbis_anel", 16, 400.0])
			await create_timer(0.2).timeout
		"classes":
			for idm in ["boneless", "kickflip", "hardflip", "tre_flip", "kickflip_triplo", "skate_or_die"]:
				if OS.get_environment("SO") not in ["", idm]:
					continue
				await _executar(["preparar_salto"])
				var jc = current_scene.jogador
				var man = load("res://dados/manobras/%s.tres" % idm)
				if man == null:
					continue
				jc.efeitos_de_manobra.recarga_da_lenta = 0.0
				jc.skate.ollie()
				jc.manobras._iniciar_aerea(man)
				for i in 90:
					await physics_frame
					if jc.is_on_floor() and i > 10:
						break
				print("foto: ", idm, " classe ", man.classe, " pousou")
				for espera_c in [0.02, 0.1, 0.16] if OS.get_environment("SO") == "" else [0.02, 0.12, 0.12, 0.12, 0.15, 0.2]:
					await create_timer(espera_c, true, false, true).timeout
					await _executar(["quadro"])
				await create_timer(1.2, true, false, true).timeout
		"maldita":
			await _executar(["preparar_salto"])
			var jm2 = current_scene.jogador
			var mal = load("res://dados/manobras/%s.tres" % p[1])
			for i in 10:
				jm2.combos.registrar(load("res://dados/manobras/kickflip.tres"))
			for t_m in mal.sequencia:
				if t_m == "M":
					jm2.manobras._pressionou_maldita()
				elif t_m in ["F", "G", "R"]:
					jm2.manobras._pressionou_botao(t_m)
				else:
					jm2.manobras._adicionar_direcao(t_m)
				for i in 5:
					await physics_frame
			print("foto: em curso ", jm2.manobras.manobra_atual.id if jm2.manobras.manobra_atual else "nada")
			Engine.time_scale = 0.12
			for alvo_m in [0.3, 0.6, 0.85]:
				for i in 400:
					if jm2.manobras.manobra_atual != mal or jm2.manobras.progresso >= alvo_m:
						break
					await process_frame
				await _executar(["quadro"])
			for i in 400:
				if jm2.manobras.manobra_atual != mal:
					break
				await process_frame
			for i in 6:
				await create_timer(0.17).timeout
				await _executar(["quadro"])
			Engine.time_scale = 1.0
		"derrapada_quadros":
			# Câmera lenta e um quadro a cada 0,045 s do jogo, com a câmera normal atrás do skatista.
			var jd = current_scene.jogador
			jd.velocity = Vector3.ZERO
			jd.global_position = current_scene.pista.ponto_inicial
			jd.rumo = current_scene.pista.rumo_inicial
			jd.camera._yaw = jd.rumo + PI
			await create_timer(0.5).timeout
			Input.action_press("mover_frente")
			Input.action_press("acelerar")
			await create_timer(0.8).timeout
			var frente_d: Vector3 = jd.direcao_frente()
			var para: Vector3 = {"direita": frente_d.cross(Vector3.UP), "tras": -frente_d, "frente": frente_d}[p[1]]
			Engine.time_scale = 0.06
			jd.derrapada.tentar(para)
			for i in 9:
				await create_timer(0.045).timeout
				await _executar(["quadro"])
			Input.action_release("mover_frente")
			Input.action_release("acelerar")
			Engine.time_scale = 1.0
			await create_timer(0.6).timeout
		"linha_quadros":
			var jl2 = current_scene.jogador
			var ligados := 0
			var primeiro = null
			for no in get_nodes_in_group("trilhos"):
				var seg = no.seguinte(1.0)
				if seg:
					ligados += 1
					if no.comprimento() >= 6.0 and seg.comprimento() >= 5.0 and absf(no.direcao().y) < 0.1 and (primeiro == null or no.comprimento() > primeiro.comprimento()):
						primeiro = no
			print("foto: trilhos ", get_nodes_in_group("trilhos").size(), ", ligados ", ligados)
			if primeiro == null:
				print("foto: nenhuma linha boa para fotografar")
				return
			jl2.velocity = primeiro.direcao() * 9.0
			jl2.global_position = primeiro.ponto_em(0.1)
			jl2.rumo = atan2(primeiro.direcao().x, primeiro.direcao().z)
			jl2.camera._yaw = jl2.rumo + PI
			jl2.skate.iniciar_grind(load("res://dados/manobras/fifty_fifty.tres"), primeiro)
			var eq = jl2.corrimao.equilibrio
			jl2.corrimao.carga = 0.4
			eq._proxima = 9.0
			await create_timer(0.1).timeout
			for lado_q in [1, -1]:
				eq.pender(lado_q)
				Engine.time_scale = 0.2
				await create_timer(0.16).timeout
				await _executar(["quadro"])
				await create_timer(0.1).timeout
				await _executar(["quadro"])
				eq._firmar()
				eq._proxima = 9.0
				await create_timer(0.1).timeout
			await _executar(["quadro"])
			Engine.time_scale = 1.0
			while jl2.skate.estado == 2 and jl2.skate._parametro_grind < 1.0 - 3.0 / primeiro.comprimento():
				await physics_frame
			Engine.time_scale = 0.2
			jl2.manobras._pressionou_pulo()
			print("foto: pulou, estado ", jl2.skate.estado)
			print("foto: mirou ", jl2.corrimao.alvo)
			for i in 3:
				await create_timer(0.2).timeout
				await _executar(["quadro"])
			for i in 240:
				if jl2.is_on_floor() or jl2.skate.estado == 2:
					break
				await physics_frame
			print("foto: estado depois do pulo ", jl2.skate.estado, " linha ", jl2.corrimao.trilhos_na_linha)
			await create_timer(0.1).timeout
			await _executar(["quadro"])
			Engine.time_scale = 1.0
		"zumbi_no_trilho":
			var jz = current_scene.jogador
			var maior = null
			for no in get_nodes_in_group("trilhos"):
				if absf(no.direcao().y) < 0.1 and (maior == null or no.comprimento() > maior.comprimento()):
					maior = no
			jz.velocity = maior.direcao() * 8.0
			jz.global_position = maior.ponto_em(0.05)
			jz.rumo = atan2(maior.direcao().x, maior.direcao().z)
			jz.camera._yaw = jz.rumo + PI
			jz.skate.iniciar_grind(load("res://dados/manobras/fifty_fifty.tres"), maior)
			jz.corrimao.equilibrio._proxima = 9.0
			print("foto: agarrou ", jz.corrimao.agarrar_zumbi(maior, 0.05, 1.0, 8.0), " trilho de ", maior.comprimento())
			var zt = jz.corrimao.obstaculo
			Engine.time_scale = 0.2
			for i in 6:
				await create_timer(0.17).timeout
				if zt and i == 3:
					jz.manobras._pressionou_pulo()
				await _executar(["quadro"])
			Engine.time_scale = 1.0
		"perto_do_trilho":
			var jt = current_scene.jogador
			var melhor = null
			for no in get_nodes_in_group("trilhos"):
				if no.comprimento() >= 4.0 and absf(no.direcao().y) < 0.05 and no.a_global().y < 1.4 and no.nome_superficie == "Corrimão":
					if melhor == null or no.ponto_em(0.5).distance_to(jt.global_position) < melhor.ponto_em(0.5).distance_to(jt.global_position):
						melhor = no
			var meio: Vector3 = melhor.ponto_em(0.35)
			var lado: Vector3 = melhor.direcao().cross(Vector3.UP).normalized()
			if p[1] == "chao":
				jt.global_position = Vector3(meio.x, melhor.a_global().y - 0.35, meio.z) + lado * 1.3 - melhor.direcao() * 2.5
				jt.velocity = Vector3.ZERO
				jt.rumo = atan2(melhor.direcao().x, melhor.direcao().z)
			else:
				jt.global_position = meio + Vector3(0, 0.3, 0)
				jt.velocity = melhor.direcao() * 7.0 + Vector3(0, -0.5, 0)
				jt.rumo = atan2(melhor.direcao().x, melhor.direcao().z)
				jt.skate._decolar()
				jt.skate.tempo_no_ar = 0.4
		"hora":
			var gf = get_first_node_in_group("gerenciador_de_fases")
			gf.clima.hora_fixa = float(p[1])
		"corrida_forte":
			var c = root.get_node("Corrida")
			c.melhorias = {"lixa_afiada": 6, "impacto_amplo": 4, "corrente_de_combos": 4, "olho_de_lince": 4, "poder_rojao": 3, "estilo_lendario": 3, "remada_forte": 4}
			c.nivel = 34
			get_first_node_in_group("jogador").recalcular_atributos()
		"manobra_direta":
			var jm = get_first_node_in_group("jogador")
			jm.combate._ao_concluir_manobra(load("res://dados/manobras/%s.tres" % p[1]))
		"explosao_de_nivel":
			get_first_node_in_group("gerenciador_de_fases").xp.explodir()
		"comecar_sufoco":
			var gc = get_first_node_in_group("gerenciador_de_fases")
			gc.vencida = true
			gc._minichefe_chamado = true
			gc.dificuldade.tempo = gc.fase.duracao
			gc.ondas.tempo = gc.fase.duracao
			gc._iniciar_sufoco()
		"invencivel":
			current_scene.jogador.esquivar(600.0)
		"ao_sufoco":
			var gs = get_first_node_in_group("gerenciador_de_fases")
			gs.tempo_sufoco = float(p[1])
			gs.dificuldade.tempo_sufoco = float(p[1])
			gs._proximo_bau = ceilf(float(p[1]) / 30.0) * 30.0 + 0.01
			gs.baus_sufoco = int(float(p[1]) / 30.0)
			gs.jogador.esquivar(60.0)
		"ver_saida":
			var gv = get_first_node_in_group("gerenciador_de_fases")
			var porta = gv.saida_do_sufoco
			gv.jogador.global_position = porta.global_position + porta.global_basis.z * 2.4 + Vector3(0, 0.2, 0)
			gv.jogador.velocity = Vector3.ZERO
			gv.jogador.rumo = porta.rotation.y + PI
		"melhoria_no_nivel":
			root.get_node("Corrida").melhorias[p[1]] = p[2]
		"camera_no_portao":
			var porta2 = get_first_node_in_group("gerenciador_de_fases").saida_do_sufoco
			_executar(["camera", porta2.global_position + porta2.global_basis.z * 8.0 + Vector3(0, 2.6, 0), porta2.global_position + Vector3(0, 1.8, 0)])
		"camera_do_jogo":
			for c3 in current_scene.get_children():
				if c3 is Camera3D and c3.current:
					c3.queue_free()
			current_scene.find_child("HUD", true, false).visible = true
		"carta":
			var gc = get_first_node_in_group("gerenciador_de_fases")
			var cartas := []
			for id in p[1]:
				if String(id).begins_with("_"):
					cartas.append(gc.melhorias._alternativas()[0 if id == "_cura" else 1])
				else:
					cartas.append(load("res://dados/melhorias/%s.tres" % id))
			gc.melhorias.aberta = true
			gc.melhorias.opcoes_atuais = cartas
			gc.tela_melhorias.abrir(cartas, "nivel")
		"pausar_jogo":
			get_first_node_in_group("gerenciador_de_fases").menu_pausa.abrir()
		"adiantar_tempo":
			var jg = get_first_node_in_group("gerenciador_de_fases")
			jg.ondas.tempo = float(p[1])
			jg.dificuldade.tempo = float(p[1])
		"marcar_zumbis":
			var jg2 = get_first_node_in_group("gerenciador_de_fases")
			var contagem = jg2.inimigos.contar_por_estado()
			print("zumbis: perseguindo=", contagem.x, " vagando=", contagem.y, " lotacao=", jg2.ondas._limite_atual())
			for inimigo in jg2.inimigos.ativos:
				if not inimigo.esta_vivo():
					continue
				var marca := MeshInstance3D.new()
				var caixa := BoxMesh.new()
				caixa.size = Vector3(2.2, 14, 2.2)
				marca.mesh = caixa
				var mat := StandardMaterial3D.new()
				mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mat.albedo_color = Color(0.2, 0.5, 1.0) if inimigo.ia.esta_vagando() else Color(1.0, 0.15, 0.1)
				marca.material_override = mat
				current_scene.add_child(marca)
				marca.global_position = inimigo.global_position + Vector3(0, 7, 0)
			var mj := MeshInstance3D.new()
			var cj := BoxMesh.new()
			cj.size = Vector3(4, 20, 4)
			mj.mesh = cj
			var mtj := StandardMaterial3D.new()
			mtj.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mtj.albedo_color = Color(1, 1, 0)
			mj.material_override = mtj
			current_scene.add_child(mj)
			mj.global_position = current_scene.jogador.global_position + Vector3(0, 10, 0)
		"ossos":
			var rig = current_scene.jogador.animacoes.rig
			for o in ["pelvis", "spine_03", "neck_01", "Head", "upperarm_l", "lowerarm_l", "hand_l", "hand_r", "thigh_l", "calf_l", "foot_l", "ball_l"]:
				print("osso ", o, " ", rig.posicao_repouso(o))
			print("osso escala ", rig.scale)
			var caixa := AABB()
			for m in rig.find_children("*", "MeshInstance3D", true, false):
				if m.mesh:
					caixa = caixa.merge(m.mesh.get_aabb()) if caixa.size != Vector3.ZERO else m.mesh.get_aabb()
			print("osso caixa ", caixa)
			for m in rig.find_children("*", "MeshInstance3D", true, false):
				if m.mesh == null or m.name.begins_with("Cabelo"):
					continue
				var arr = m.mesh.surface_get_arrays(0)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				print("osso malha ", m.name, " verts ", vs.size())
				for faixa in [[0.05, 0.12, 0.3], [0.5, 0.58, 0.3], [0.9, 1.0, 0.25], [1.25, 1.35, 0.25], [1.5, 1.56, 0.2], [1.62, 1.66, 0.2], [1.72, 1.76, 0.2], [1.8, 1.9, 0.2]]:
					var zmin := 9.0
					var zmax := -9.0
					var xmax := 0.0
					for v in vs:
						if v.y >= faixa[0] and v.y <= faixa[1] and absf(v.x) < faixa[2]:
							zmin = minf(zmin, v.z)
							zmax = maxf(zmax, v.z)
							xmax = maxf(xmax, absf(v.x))
					print("osso   y", faixa[0], "-", faixa[1], " z ", snappedf(zmin, 0.001), "..", snappedf(zmax, 0.001), " x ", snappedf(xmax, 0.001))
				# antebraço (x 0.46..0.70) e perna esquerda
				for faixa2 in [[0.6, 0.7], [0.45, 0.5]]:
					var ymin := 9.0
					var ymax := -9.0
					var z1 := 9.0
					var z2 := -9.0
					for v in vs:
						if v.x >= faixa2[0] and v.x <= faixa2[1]:
							ymin = minf(ymin, v.y)
							ymax = maxf(ymax, v.y)
							z1 = minf(z1, v.z)
							z2 = maxf(z2, v.z)
					print("osso   braco x", faixa2, " y ", snappedf(ymin, 0.001), "..", snappedf(ymax, 0.001), " z ", snappedf(z1, 0.001), "..", snappedf(z2, 0.001))
				for faixa3 in [[0.5, 0.56], [0.2, 0.25], [0.02, 0.08]]:
					var x1 := 9.0
					var x2 := -9.0
					var z3 := 9.0
					var z4 := -9.0
					for v in vs:
						if v.y >= faixa3[0] and v.y <= faixa3[1] and v.x > 0.0:
							x1 = minf(x1, v.x)
							x2 = maxf(x2, v.x)
							z3 = minf(z3, v.z)
							z4 = maxf(z4, v.z)
					print("osso   perna y", faixa3, " x ", snappedf(x1, 0.001), "..", snappedf(x2, 0.001), " z ", snappedf(z3, 0.001), "..", snappedf(z4, 0.001))
			print("osso cabeca ", rig.cabeca, " olhos ", rig.olhos)
		"olhar_ponto":
			var alvo: Node3D = null
			for no in get_nodes_in_group("interativos"):
				if no.get_script() and no.get_script().get_global_name() == p[1]:
					alvo = no
					break
			if alvo == null:
				print("foto: (sem %s)" % p[1])
			else:
				var cam := Camera3D.new()
				cam.far = 600.0
				current_scene.add_child(cam)
				var frente: Vector3 = alvo.global_basis.z.normalized()
				if p[1] == "LinhaDeFio" or p[1] == "Gap":
					frente = alvo.global_basis.x.normalized()
				var centro := alvo.global_position + (alvo.global_basis.z * 9.0 if p[1] == "LinhaDeFio" else Vector3.ZERO)
				cam.global_position = centro + frente * float(p[2]) + Vector3(0, float(p[3]), 0) + alvo.global_basis.x.normalized() * 1.5
				cam.look_at(centro + Vector3(0, 1.2, 0), Vector3.UP)
				cam.current = true
				var jogo = get_first_node_in_group("gerenciador_de_fases")
				jogo.ondas.ativo = false
				jogo.jogador.global_position = centro + frente * 30.0 + Vector3(0, 1, 0)
		"jogador_em":
			var jogo = get_first_node_in_group("gerenciador_de_fases")
			jogo.jogador.global_position = p[1]
			jogo.jogador.velocity = Vector3.ZERO
			if p.size() > 2:
				jogo.jogador.rumo = p[2]
		"patrulha":
			var jogo = get_first_node_in_group("gerenciador_de_fases")
			jogo.patrulha.restante = p[1]
			jogo.ondas.ativo = false
		"fim_fase":
			var jogo = get_first_node_in_group("gerenciador_de_fases")
			jogo.tela_fase_concluida.abrir({"nome": "A Pista Velha", "estrelas": 2, "estrelas_antes": 1, "tempo": 412.0,
				"metas": "★ 490.000   ★★ 1.210.000   ★★★ 3.000.000 pontos", "tempo_sufoco": 180.0, "saiu": false, "amanheceu": false,
				"latinhas_sufoco": 1599, "baus_sufoco": 6, "latinhas_perdidas": 320, "secreta": true,
				"pontos_bonus": 142500, "latinhas_bonus": 1120, "pontuacao": 1048210, "abates": 1233, "nivel": 44,
				"melhor_combo": 12, "ultima_fase": false, "indice": 0, "ciclo": 0})
		"fim_bonus":
			get_first_node_in_group("gerenciador_de_fases").tela_fase_concluida.abrir({"bonus": true, "sucesso": true, "nome": "Corrimão Sem Fim",
				"regra": "grind", "progresso": 40, "meta": 40, "tempo": 92.0, "pontuacao": 88210, "nivel": 14, "latinhas_bonus": 120, "indice": 0, "ciclo": 0})
		"fim_jogo":
			var jogo = get_first_node_in_group("gerenciador_de_fases")
			jogo.tela_fase_concluida.visible = false
			jogo.tela_game_over.abrir({"pontuacao": 63500, "posicao_recorde": 1, "fase": "Pizzaria 24h", "fases_concluidas": 1,
				"abates": 377, "chefes": 1, "minichefes": 2, "melhor_combo": 15, "nivel": 19, "estrelas": 2, "latinhas_ganhas_agora": 245,
				"latinhas": 245, "tempo_total": 754.0, "maior_multiplicador": 2.35})
		"salvo_demo":
			var salv = root.get_node("Salvamento")
			salv.dados = salv._dados_padrao()
			salv.dados["latinhas"] = 1350
			salv.dados["personagens"] = ["bode", "rata"]
			salv.dados["conquistas"] = ["primeiro_sangue", "mao_pesada", "na_manha", "trilheiro", "manobreira"]
			for k in ["abates", "golpes_a_pe", "manobras", "grinds", "abates_a_pe"]:
				salv.dados["estatisticas"][k] = {"abates": 120, "golpes_a_pe": 45, "manobras": 190, "grinds": 22, "abates_a_pe": 61}[k]
			salv.dados["estatisticas"]["melhor_combo"] = 7
			salv.dados["estatisticas"]["tempo_jogado"] = 1500.0
		"recordes_demo":
			var salv = root.get_node("Salvamento")
			if not p[1]:
				salv.dados = salv._dados_padrao()
				return
			for k in ["elites", "minichefes", "chefes", "melhor_sequencia_a_pe", "combos_especiais", "corridas", "mortes", "fases_concluidas", "vitorias", "latinhas_totais"]:
				salv.dados["estatisticas"][k] = {"elites": 38, "minichefes": 12, "chefes": 9, "melhor_sequencia_a_pe": 14, "combos_especiais": 27, "corridas": 21, "mortes": 13,
					"fases_concluidas": 17, "vitorias": 1, "latinhas_totais": 18450}[k]
			var gente := ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]
			for i in 10:
				salv.registrar_recorde([2960625, 1929946, 1107411, 520043, 492009, 315527, 208828, 99453, 54016, 12000][i], ["Marco Zero", "Usina Nuclear", "Pizzaria 24h"][i % 3], 100, gente[i % 5], ["deadline", "quebrada", "role"][i % 3])
			var ids := []
			for f in load("res://scripts/utilidades/banco_de_dados.gd").fases():
				ids.append(String(f.id))
			for i in 9:
				salv.registrar_estrelas(ids[i % 5], 1 + i % 3, ["quebrada", "role", "deadline"][i / 4])
		"virar_pagina":
			current_scene.get_node("Interface/Menu")._sobreposicao.passar(p[1])
		"a_pregar":
			root.get_node("Salvamento").dados["conquistas_a_pregar"] = [String(p[1])]
		"focar_na_tela":
			current_scene.get_node("Interface/Menu")._sobreposicao.find_child(String(p[1]), true, false).grab_focus()
		"comprar_na_tela":
			var oficina = current_scene.get_node("Interface/Menu")._sobreposicao
			oficina._comprar(oficina.melhorias[p[1]])
		"sem_latinhas":
			root.get_node("Salvamento").dados["latinhas"] = 3
			current_scene.get_node("Interface/Menu")._sobreposicao._preencher()
		"focar_perso":
			var menu = current_scene.get_node("Interface/Menu")
			menu._focar_personagem(load("res://dados/personagens/%s.tres" % p[1]))
		"abrir_menu":
			current_scene.get_node("Interface/Menu")._abrir(p[1])
		"fechar_sobre":
			var menu = current_scene.get_node("Interface/Menu")
			if menu._sobreposicao:
				menu._sobreposicao.queue_free()
		"estado_da_loja":  # vence as fases até este estado, com os cinco liberados
			var salv_l = root.get_node("Salvamento")
			salv_l.dados = salv_l._dados_padrao()
			salv_l.dados["personagens"] = ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]
			salv_l.dados["personagem_selecionado"] = OS.get_environment("QUEM") if OS.has_environment("QUEM") else "bode"
			salv_l.dados["corrida_salva"] = {"no_do_mapa": "pizzaria", "indice_fase": 1, "ciclo": 0}
			salv_l.dados["loja_vista"] = 0 if OS.has_environment("NOVO") else 6
			salv_l.dados["fases_vencidas"] = ["pista_velha", "pizzaria", "metro", "glub_park", "usina", "marco_zero"].slice(0, int(p[1]))
		"garagem_cheia":
			# Peças de loja compradas, o conjunto Fogo quase montado e os achados ainda bloqueados.
			var sg = root.get_node("Salvamento")
			sg.dados = sg._dados_padrao()
			for c in load("res://scripts/utilidades/banco_de_dados.gd").componentes():
				if c.raridade < 2 or c.conjunto == "fogo" or String(c.id) in ["deck_boca", "deck_glub_pura"]:
					sg.dados["pecas"].append(String(c.id))
			sg.dados["latinhas"] = 3120
			sg.dados["equipados"].merge({"deck": "deck_asfalto", "trucks": "trucks_brasa", "rodas": "rodas_fogo"}, true)
		"montar_skate":
			var sm = root.get_node("Salvamento")
			for id_peca in String(p[1]).split(",", false):
				sm.dados["equipados"][id_peca.get_slice("_", 0) if not id_peca.begins_with("rol_") else "rolamentos"] = id_peca
			for c in load("res://scripts/utilidades/banco_de_dados.gd").componentes():
				if p[2] != "" and c.conjunto == p[2] and (c.tipo != "deck" or p[1] == ""):
					sm.dados["equipados"][c.tipo] = String(c.id)
		"desafios_andando":
			root.get_node("Salvamento").dados["fitas"].append_array(["manobra:shove_it", "manobra:kickflip", "manobra:pop_shove_it"])
			root.get_node("Salvamento").dados["desafios"] = {"manobra:varial_kickflip": 9, "manobra:kickflip_duplo": 11, "golpe:direto": 12}
			root.get_node("Salvamento").dados["usos"] = {"manobra:shove_it": 300, "manobra:kickflip": 800, "manobra:ollie": 90}
		"sem_fitas":
			root.get_node("Salvamento").dados["fitas"] = []
			root.get_node("Salvamento").dados["fitas_a_mostrar"] = []
			root.get_node("Salvamento").dados["pecas_a_mostrar"] = []
		"dar_fita":
			root.get_node("Salvamento").ganhar_fita(p[1])
		"resultado_falso":
			current_scene.tela_fase_concluida.abrir({"nome": "Pista Velha", "estrelas": 2, "estrelas_antes": 1, "metas": "30 mil / 120 mil / 900 mil", "tempo": 412.0,
				"abates": 214, "melhor_combo": 17, "nivel": 9, "pontuacao": 184200, "pontos_bonus": 3000, "latinhas_bonus": 60, "indice": 0, "ciclo": 0})
		"confirmar_fita":
			current_scene.get_node("FitasNovas").confirmar()
		"desenho_da_fita":
			var caminho_f = load("res://scripts/progressao/caminho_das_fitas.gd")
			var mf = caminho_f.movimento("manobra:" + String(p[1]))
			var jf = current_scene.jogador
			if OS.get_environment("DOMINIO") != "":
				root.get_node("Salvamento").dados["usos"]["manobra:" + String(p[1])] = [0, 100, 300, 900][int(OS.get_environment("DOMINIO"))]
			jf.proprios.agir(mf, jf.global_position, 5.0, 30.0, [])
		"olhar_segredo":
			var seg = current_scene.find_child(p[2] if p.size() > 2 else "SegredoDeShape", true, false)
			var cs2 := Camera3D.new()
			current_scene.add_child(cs2)
			cs2.global_position = seg.global_position + Vector3(0.75, 0.3, 0.6).normalized() * float(p[1])
			cs2.look_at(seg.global_position, Vector3.UP)
			cs2.current = true
			current_scene.find_child("HUD", true, false).visible = false
		"rolar_ate_o_fim":
			for r in root.find_children("*", "ScrollContainer", true, false):
				r.scroll_vertical = 999999
		"ganhar_peca":
			root.get_node("Salvamento").ganhar_peca(String(p[1]), true)
		"liberar_tudo":
			var salv = root.get_node("Salvamento")
			salv.dados = salv._dados_padrao()
			salv.dados["personagens"] = ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]
			for c in load("res://scripts/utilidades/banco_de_dados.gd").conquistas():
				if c.id != &"primeiro_sangue" and c.id != &"rasteira":
					salv.dados["conquistas"].append(String(c.id))
		"um_de_cada":  # um de cada tipo, em arco, parados olhando para o skatista
			var jg = current_scene.jogador
			current_scene.inimigos.limpar_todos(true)
			jg.atributos.reducao_dano = 1.0
			var tipos := ["corredor", "comum", "cuspidor", "explosivo", "comum", "mutante", "tanque", "comum"]
			var co := Camera3D.new()
			current_scene.add_child(co)
			co.fov = 60.0 if p[1] < 12.0 else 42.0
			co.global_position = jg.global_position + jg.direcao_frente() * 0.6 + Vector3(0, 1.6, 0)
			co.look_at(co.global_position + jg.direcao_frente() * 5.0 + Vector3(0, -0.6 if p[1] < 12.0 else -0.1, 0), Vector3.UP)
			co.current = true
			for i in tipos.size():
				var ang: float = lerpf(-0.62, 0.62, i / float(tipos.size() - 1)) * (1.0 if p[1] < 12.0 else 0.45)
				var onde: Vector3 = jg.global_position + jg.direcao_frente().rotated(Vector3.UP, ang) * p[1]
				var zum = current_scene.inimigos.gerar(load("res://dados/inimigos/%s.tres" % tipos[i]), onde, i == 7, 1.0, 0.0)
				zum.ia.process_mode = Node.PROCESS_MODE_DISABLED
				zum.rumo = atan2(jg.global_position.x - onde.x, jg.global_position.z - onde.z)
		"zumbis":
			var j = current_scene.jogador
			for i in p[1]:
				var ang: float = -0.6 + 1.2 * float(i) / maxf(float(p[1]) - 1.0, 1.0)
				var pos: Vector3 = j.global_position + j.direcao_frente().rotated(Vector3.UP, ang) * (1.8 + (i % 2) * 1.2)
				var inim = current_scene.inimigos.gerar(load("res://dados/inimigos/comum.tres"), pos, i == 2, 1.0, 0.0)
			current_scene.jogador.atributos.reducao_dano = 1.0
			current_scene.jogador.atributos.mult_xp = 0.0
		"conquista":
			root.get_node("Salvamento").incrementar("abates", 60)
		"foco_lista":
			var hud = current_scene.get_node("Interface/HUD")
			if hud._lista == null:
				return
			hud._lista.fitas[mini(p[1], hud._lista.fitas.size() - 1)].grab_focus()
		"fita":
			# ["fita", "kickflip"]: escolhe no TAB aberto; ["fita", "kickflip", true] põe na filmadora.
			var lista = current_scene.get_node("Interface/HUD")._lista
			lista.fechar_filmadora()
			for i in lista.fichas.size():
				if lista.fichas[i].recurso and String(lista.fichas[i].recurso.id) == p[1]:
					lista._escolher(i)
					if p.size() > 2:
						lista.ver_escolhida()
		"controles_da_lista":
			current_scene.get_node("Interface/HUD")._lista.mostrar_categoria("controles")
		"relogio_da_fita":
			var estudio = current_scene.get_node("Interface/HUD")._lista.filmadora.estudio
			var meta: float = estudio.passos[-1]["ini"] + (estudio.passos[-1]["fim"] - estudio.passos[-1]["ini"]) * float(p[1])
			while estudio.relogio < meta - 0.02 and estudio.ciclos == 0:
				await process_frame


## Fotografa a cutscene do começo ao fim em intervalos iguais do tempo dela.
## Fotos fixas da fase: a vista do alto nos quatro cantos, o térreo numa grade e, em cada lugar para entrar, a
## câmera do jogo com o skatista no meio e um olhar para o teto.
func _ronda_de_defeitos(nome: String) -> void:
	var jogo = get_first_node_in_group("gerenciador_de_fases")
	var pista = jogo.pista
	var hud = current_scene.find_child("HUD", true, false)
	if hud:
		hud.visible = false
	var cam := Camera3D.new()
	cam.far = 600.0
	cam.fov = 75.0
	current_scene.add_child(cam)
	var r: Rect2 = pista.limites
	var c := r.get_center()
	var vistas: Array = []
	for s in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var canto := Vector3(c.x + s.x * r.size.x * 0.42, 34.0, c.y + s.y * r.size.y * 0.42)
		vistas.append([canto, Vector3(c.x, 0, c.y)])
	for ix in 3:
		for iz in 3:
			var q := Vector3(r.position.x + r.size.x * (ix + 0.5) / 3.0, 0, r.position.y + r.size.y * (iz + 0.5) / 3.0)
			vistas.append([q + Vector3(9, 6.5, 9), q])
	for v in vistas:
		cam.current = true
		cam.global_position = v[0]
		cam.look_at(v[1], Vector3.UP)
		await create_timer(0.35).timeout
		await _guardar_quadro()
	for l in pista.lugares:
		var centro: Vector3 = l["centro"]
		cam.current = false
		pista.get_viewport().get_camera_3d()
		var j = jogo.jogador
		var porta: Vector3 = l["portas"][0] if not (l["portas"] as Array).is_empty() else centro + Vector3(0, 0, 3)
		var onde := centro.lerp(Vector3(porta.x, centro.y, porta.z), 0.25) + Vector3(0, 0.3, 0)
		j.global_position = onde
		j.velocity = Vector3.ZERO
		var rumo := centro - porta
		j.rumo = atan2(rumo.x, rumo.z)
		var cam_jogo = j.find_children("*", "Camera3D", true, false)
		if cam_jogo.is_empty():
			cam_jogo = current_scene.find_children("*", "Camera3D", true, false)
		for k in cam_jogo:
			if k != cam:
				k.current = true
				break
		await create_timer(1.0).timeout
		await _guardar_quadro()
		cam.current = true
		cam.global_position = centro.lerp(Vector3(porta.x, centro.y, porta.z), 0.55) + Vector3(0, 1.4, 0)
		cam.look_at(Vector3(centro.x, centro.y + 2.6, centro.z), Vector3.UP)
		await create_timer(0.25).timeout
		await _guardar_quadro()
	var n := 0
	while not _quadros.is_empty():
		var parte := _quadros.slice(0, 12)
		var resto := _quadros.slice(12)
		_quadros = parte
		await _executar(["folha", "defeitos_%s_%d" % [nome, n]])
		_quadros = resto
		n += 1


func _pichar_muro() -> void:
	var jogo = get_first_node_in_group("gerenciador_de_fases")
	var muro = null
	for no in get_nodes_in_group("interativos"):
		if "tipo" in no and no.has_method("bloqueado_pelo_chefe") and no.tipo == 1:
			muro = no
			break
	var vez = get_first_node_in_group("manobra_da_vez")
	if vez:
		vez.sortear()
	var j = jogo.jogador
	j.global_position = muro.global_transform * Vector3(0.6, 0.3, 2.2)
	j.velocity = Vector3.ZERO
	for q: Array in [["comum", -3.0, 1.2], ["comum", -2.4, 2.4], ["corredor", 3.2, 1.6], ["tanque", 0.8, 3.4]]:
		jogo.inimigos.gerar(load("res://dados/inimigos/%s.tres" % q[0]), muro.global_transform * Vector3(q[1], 0.1, q[2]))
	await create_timer(0.5).timeout
	await _guardar_quadro()
	var relogio: float = jogo.tempo
	muro.interagir(j)
	for espera in [0.25, 0.55, 0.55, 0.55]:
		await create_timer(espera).timeout
		await _guardar_quadro()
	await create_timer(0.6).timeout
	print("RELÓGIO da fase andou %.3f s durante a cutscene (pausado agora: %s)" % [jogo.tempo - relogio, paused])
	await _guardar_quadro()
	await _executar(["folha", "muro"])


func _ronda_de_pixos(nome: String) -> void:
	var jogo = get_first_node_in_group("gerenciador_de_fases")
	current_scene.find_child("HUD", true, false).visible = false
	var cam := Camera3D.new()
	cam.far = 600.0
	cam.fov = 60.0
	current_scene.add_child(cam)
	cam.current = true
	var por_tipo := {}
	for d in current_scene.find_children("*", "Decal", true, false):
		var tipo := "porta" if d.has_meta("porta_de_aco") else "topo" if d.has_meta("topo") else ("longe" if d.has_meta("longe") else String(d.get_meta("estilo", "")))
		if d.has_meta("velho") or tipo == "tinta" or tipo == "vez":
			continue
		if not por_tipo.has(tipo):
			por_tipo[tipo] = []
		por_tipo[tipo].append(d)
	var contagem := {}
	for t in por_tipo:
		contagem[t] = por_tipo[t].size()
	print("PIXOS fase %s: %s, no total %d decals" % [nome, contagem, current_scene.find_children("*", "Decal", true, false).size()])
	for t in ["bomb", "porta", "tag", "turma", "pixo", "topo", "longe", "chao"]:
		for i in mini({"tag": 3, "turma": 2, "pixo": 3}.get(t, 1), por_tipo.get(t, []).size()):
			var d: Decal = por_tipo[t][i]
			var largo := d.size.x
			var normal := d.global_basis.y.normalized()
			var lado := normal.cross(Vector3.UP).normalized() if absf(normal.y) < 0.5 else Vector3.ZERO
			var vistas := [normal * (largo * 0.75 + 1.0) + lado * 1.0]
			if t in ["tag", "turma"] and i == 0:
				vistas.append(normal * (largo + 7.0) + lado * 5.0 + Vector3(0, 1.0, 0))
			if t == "topo":
				vistas = [normal * 15.0 + lado * 4.0 + Vector3(0, -d.global_position.y + 2.0, 0)]
			elif t == "longe":
				vistas = [normal * 70.0 + Vector3(0, -d.global_position.y + 6.0, 0)]
			elif t == "chao":
				vistas = [Vector3(0, 1.8, 0) + d.global_basis.z.normalized() * 3.2]
			for v in vistas:
				cam.global_position = d.global_position + v
				cam.look_at(d.global_position, Vector3.UP)
				await create_timer(0.35).timeout
				await _guardar_quadro()
	await _executar(["folha", "pixos_%s" % nome])


func _guardar_quadro() -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	img.resize(640, int(640.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_BILINEAR)
	_quadros.append(img)


func _fotografar_cutscene() -> void:
	var espera := 0
	while current_scene == null or not "roteiro" in current_scene or current_scene.roteiro == null:
		await process_frame
		espera += 1
		if espera > 900:
			push_error("A cutscene não montou")
			return
	var cena = current_scene
	cena.automatico = true
	var qual: String = cena.id
	var cada := float(OS.get_environment("CADA")) if OS.get_environment("CADA") != "" else 1.5
	var ritmo := float(OS.get_environment("RITMO")) if OS.get_environment("RITMO") != "" else 2.0
	var de := int(OS.get_environment("DE"))
	var ate := int(OS.get_environment("ATE")) if OS.get_environment("ATE") != "" else 9999
	print("medida: %s montou em %d ms" % [qual, cena.tempo_de_montagem])
	var guarda := 0
	while cena.indice < de and guarda < 60000:
		cena.simular(0.05)
		guarda += 1
	Engine.time_scale = ritmo
	var tempo := 0.0
	var proxima := 0.2
	var quadros: Array[Image] = []
	var marcas := []
	var bracos := {}
	var n := 0
	while is_instance_valid(cena) and cena.is_inside_tree() and not cena.terminando and not cena.pergunta_aberta and cena.indice <= ate:
		await process_frame
		if not is_instance_valid(cena):
			break
		tempo += minf(root.get_process_delta_time(), 0.1)
		# Braço dentro do corpo: o pior de cada ator, antes e depois da GuardaDosBracos.
		for chave: String in cena._atores:
			var g = cena._atores[chave].rig.guarda if cena._atores[chave].visible and cena._atores[chave].rig else null
			if g and g.antes > float(bracos.get(chave, [0.0])[0]):
				bracos[chave] = [snappedf(g.antes, 0.01), snappedf(g.depois, 0.01), cena.indice, n]
		if tempo >= proxima:
			proxima += cada
			await RenderingServer.frame_post_draw
			var imagem := root.get_texture().get_image()
			imagem.resize(QUADRO_DA_FOLHA.x, QUADRO_DA_FOLHA.y, Image.INTERPOLATE_BILINEAR)
			quadros.append(imagem)
			marcas.append(cena.indice)
			n += 1
			if quadros.size() == _por_folha:
				_salvar_folha_da_cutscene(quadros, qual, n)
				quadros.clear()
	if not quadros.is_empty():
		_salvar_folha_da_cutscene(quadros, qual, n)
	print("passos das fotos: ", marcas)
	print("medida: braços dentro do corpo [antes, depois, passo, foto]: ", bracos)
	Engine.time_scale = 1.0
	print("CUTSCENE %s: %.1f s, %d fotos, %d passos" % [qual, tempo, n, cena.roteiro.passos.size() if is_instance_valid(cena) else -1])


## COLUNAS=2 mostra 6 quadros grandes por folha; COLUNAS=6 deixa 48 quadros menores por folha (varrer uma cutscene inteira de 0,25 em 0,25 s).
static var _colunas := clampi(int(OS.get_environment("COLUNAS")), 0, 8) if OS.get_environment("COLUNAS") != "" else 4
static var QUADRO_DA_FOLHA := Vector2i(960, 540) if _colunas <= 2 else (Vector2i(560, 315) if _colunas <= 4 else Vector2i(320, 180))
static var _por_folha := _colunas * 3 if _colunas <= 2 else 20 if _colunas <= 4 else _colunas * 8


## Vinte fotos por folha, quatro por linha, na ordem de leitura.
func _salvar_folha_da_cutscene(quadros: Array[Image], qual: String, ultima: int) -> void:
	var folha := Image.create(QUADRO_DA_FOLHA.x * _colunas, QUADRO_DA_FOLHA.y * int(ceil(quadros.size() / float(_colunas))), false, quadros[0].get_format())
	for i in quadros.size():
		folha.blit_rect(quadros[i], Rect2i(Vector2i.ZERO, QUADRO_DA_FOLHA), Vector2i(i % _colunas, i / _colunas) * QUADRO_DA_FOLHA)
	folha.save_png(pasta.path_join("cs_%s_%02d.png" % [qual, int(ceil(ultima / float(_por_folha)))]))
	print("foto: folha de %s até %d" % [qual, ultima])


## Confere, com a placa de vídeo de verdade, o que os testes sem tela não veem.
func _provar_madeira() -> void:
	var tema = load("res://scripts/interfaces/tema_da_interface.gd")
	var sucata = load("res://scripts/interfaces/sucata_3d.gd")
	var camada := CanvasLayer.new()
	camada.layer = 90
	root.add_child(camada)
	var fundo := ColorRect.new()
	fundo.color = Color(0.2, 0.22, 0.27)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(fundo)
	var sem_botoes := await _medir_tela(60)
	var botoes: Array[Button] = []
	for i in 20:
		var b: Button = tema.botao(["JOGAR", "CONFIGURAÇÕES", "ABANDONAR A CORRIDA", "AÇÃO %d" % i][i % 4], func(): pass, [32, 24, 18, 28][i % 4], i % 3)
		b.position = Vector2(30 + (i % 4) * 310, 30 + (i / 4) * 110)
		b.size = Vector2(280, 62)
		fundo.add_child(b)
		botoes.append(b)
	var quadros := 0
	while botoes.any(func(b: Button) -> bool: return not b.get_theme_stylebox("normal").foto(b.size).pronta) and quadros < 120:
		await process_frame
		quadros += 1
	print("medida: fotos dos 20 botões prontas em %d quadros" % quadros)
	print("medida: custo parado: %.2f ms a mais" % ((await _medir_tela(60)) - sem_botoes))
	# Foto e ao vivo na mesma pose.
	for i in 4:
		var estilo = botoes[i].get_theme_stylebox("normal")
		var viva = load("res://scripts/interfaces/peca_viva.gd").new()
		root.add_child(viva)
		viva.assumir(botoes[i])
		viva.set_process(false)
		viva._peca.posar(viva._peca.repouso)
		await RenderingServer.frame_post_draw
		await process_frame
		await RenderingServer.frame_post_draw
		var ao_vivo: Image = viva.get_texture().get_image()
		var foto: Image = estilo.foto(botoes[i].size).textura.get_image()
		ao_vivo.convert(Image.FORMAT_RGBA8)
		var soma := 0.0
		var a := ao_vivo.get_data()
		var b := foto.get_data()
		if a.size() == b.size():
			for k in range(0, a.size(), 7):
				soma += absf(a[k] - b[k])
			soma /= a.size() / 7.0
		else:
			soma = 999.0
		print("medida: foto x ao vivo (%s): diferença média %.3f de 255" % [botoes[i].text, soma])
		viva.soltar()
		viva.queue_free()
	# Foco pulando de botão em botão, um por quadro, três voltas.
	var maximo := 0
	var vazias := 0
	var pior := 0.0
	for volta in 60:
		botoes[(volta * 7) % 20].grab_focus()
		var t0 := Time.get_ticks_usec()
		await process_frame
		pior = maxf(pior, (Time.get_ticks_usec() - t0) / 1000.0)
		maximo = maxi(maximo, _vistas_ligadas(sucata))
		for b in botoes:
			if sucata.viva_de(b) == null and not b.get_theme_stylebox("normal").foto(b.size).pronta:
				vazias += 1
	print("medida: navegação: %d ao vivo no máximo, %d peças vazias, pior quadro %.1f ms" % [maximo, vazias, pior])
	print("medida: custo com foco: %.2f ms a mais" % ((await _medir_tela(60)) - sem_botoes))
	await create_timer(1.5).timeout
	print("medida: depois de assentar: %d ao vivo" % _vistas_ligadas(sucata))
	fundo.visible = false
	await create_timer(0.2).timeout
	print("medida: com a tela fechada: %d ao vivo" % _vistas_ligadas(sucata))


func _vistas_ligadas(sucata) -> int:
	return sucata._vivas.filter(func(v) -> bool: return is_instance_valid(v) and v.dono != null and v.dono is Button).size()


## Tempo de um quadro (processador e placa) sem esperar o monitor.
func _medir_tela(n: int) -> float:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for i in 10:
		await process_frame
	var tempos: Array[float] = []
	for i in n:
		var t0 := Time.get_ticks_usec()
		await process_frame
		tempos.append((Time.get_ticks_usec() - t0) / 1000.0)
	tempos.sort()
	return tempos[n / 2]


## Pixels da janela: o evento de toque ainda não passou pela escala da interface.
func _na_tela(lugar: Vector2) -> Vector2:
	var tela := Vector2(root.size)
	if lugar.x >= 0.0:
		return lugar * tela
	return tela + lugar * (tela.y / 720.0)


func _toque(dedo: int, onde: Vector2, encostou: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.index = dedo
	t.position = onde
	t.pressed = encostou
	Input.parse_input_event(t)
