extends SceneTree
## A jornada do jogador novo, do começo ao fim, com teclas de verdade e o salvamento gravando em disco:
## abertura → loja → JOGAR → intro → tutorial → Pista Velha → chefe → Sufoco → ligação → mapa → Pizzaria →
## cartas → mochila → morte → loja mudada → seleção → nova corrida. Uma foto por passo.
## Com COMPLETA=1, em vez de morrer na Pizzaria joga a corrida inteira: as seis fases, a escolha das três melhorias pelo teclado,
## as cinco pistas bônus, o final e a virada de ciclo.
## Só roda com APPDATA temporário (use ferramentas/qa/jornada.sh): nunca encosta no salvamento do jogador.

var _pasta := ""
var _numero := 0
var _robo: Node
var _faltou := 0


func _initialize() -> void:
	_pasta = OS.get_environment("PASTA_FOTOS")
	if not OS.get_user_data_dir().contains("jornada_bode"):
		push_error("jornada.gd só roda com APPDATA numa pasta temporária 'jornada_bode'.")
		quit(1)
		return
	_comecar.call_deferred()


func _comecar() -> void:
	for i in 3:
		await process_frame
	print("salvamento em: ", OS.get_user_data_dir())
	await _jornada()
	print("JORNADA: ", "INCOMPLETA (%d)" % _faltou if _faltou > 0 else "COMPLETA", " fotos=", _numero)
	quit()


func _jornada() -> void:
	# --- abertura, loja, intro
	change_scene_to_file("res://cenas/principal/inicializacao.tscn")
	await _esperar(1.8)
	await _foto("abertura")
	await _tecla(KEY_SPACE)
	if not await _cena("menu_principal"):
		return
	await _esperar(3.0)
	await _foto("loja_primeira_vez")
	await _tecla(KEY_ENTER)
	if not await _cena("cutscene"):
		return
	await _esperar(6.0)
	await _foto("intro_a")
	for i in 14:
		await _tecla(KEY_ENTER)
		await _esperar(0.7)
	await _foto("intro_b")
	await _pular_cutscene()
	await _ate(func() -> bool: return current_scene.pergunta_aberta, 8.0, "pergunta do tutorial")
	await _esperar(0.8)
	await _foto("pergunta_do_tutorial")
	await _tecla(KEY_ENTER)
	if not await _cena("mapa_mundi"):
		return
	await _esperar(1.6)
	await _foto("primeira_dificuldade")
	await _tecla(KEY_ENTER)
	# --- fase 1
	if not await _cena("jogo"):
		return
	await _esperar(1.2)
	await _foto("entrada_da_pista_velha")
	await _ate(func() -> bool: return current_scene.tutorial != null and current_scene.tutorial.passo == 0, 15.0, "tutorial começa")
	await _esperar(0.6)
	await _foto("tutorial_rema")
	await _tecla(KEY_W, 4.0)
	await _ate(func() -> bool: return current_scene.tutorial.passo >= 1, 6.0, "tutorial: remou")
	await _esperar(0.5)
	await _foto("tutorial_ollie")
	for i in 3:
		await _tecla(KEY_SPACE)
		await _esperar(1.1)
	await _ate(func() -> bool: return current_scene.tutorial.passo >= 2, 6.0, "tutorial: ollies")
	await _esperar(0.5)
	await _foto("tutorial_grind")
	await _tecla(KEY_BACKSPACE)
	await _ate(func() -> bool: return not current_scene.tutorial.ativo, 5.0, "tutorial pulado")
	await _jogar_ate(func() -> bool: return current_scene.melhorias.aberta, 60.0, "primeira subida de nível", true)
	await _esperar(1.4)
	await _foto("primeiras_cartas")
	await _tecla(KEY_ENTER)
	await _jogar_ate(func() -> bool: return current_scene.tempo > 60.0, 60.0, "um minuto de fase")
	await _foto("fase_1_um_minuto")
	await _taguear()
	await _jogar_ate(func() -> bool: return not current_scene.chefes.chefes_vivos.is_empty(), 120.0, "minichefe")
	await _esperar(1.6)
	await _foto("minichefe")
	await _jogar_ate(func() -> bool: return current_scene.etapa == 1 or current_scene.tempo >= current_scene.fase.duracao - 2.0, 900.0, "relógio da fase")
	await _jogar_ate(func() -> bool: return _chefe_final() != null, 60.0, "chefe", true)
	await _esperar(1.8)
	await _foto("chefe_apresentacao")
	var inicio: float = current_scene.tempo
	await _jogar_ate(func() -> bool: return current_scene.tempo > inicio + 14.0, 40.0, "luta com o chefe")
	await _foto("chefe_luta")
	await _jogar_ate(func() -> bool: return current_scene.chefes.chefe_final_morto, 220.0, "chefe derrubado")
	print("chefe caiu em %.0f s de jogo, nível %d" % [current_scene.tempo - inicio, current_scene.xp.nivel])
	await _jogar_ate(func() -> bool: return current_scene.tempo_sufoco > 8.0, 60.0, "Sufoco")
	await _foto("sufoco")
	await _jogar_ate(func() -> bool: return current_scene.saida_do_sufoco != null, 120.0, "portão do Sufoco")
	await _foto("sufoco_portao")
	await _jogar_ate(func() -> bool: return current_scene.tela_fase_concluida.visible, 900.0, "amanhecer")
	_soltar_robo()
	await _esperar(1.9)
	await _foto("fase_concluida")
	await _fitas_novas()
	await _esperar(2.0)
	await _foto("resultado_depois_das_fitas")
	await _tecla(KEY_ENTER)
	await _escolher_a_mochila()
	# --- ligação, mapa, Pizzaria
	if not await _cena("cutscene"):
		return
	await _esperar(5.0)
	await _foto("ligacao")
	await _pular_cutscene()
	if not await _cena("mapa_mundi"):
		return
	await _esperar(2.0)
	await _foto("mapa_ponte_nova")
	await _esperar(5.0)
	await _foto("mapa")
	var entrada = current_scene.get("skatista")
	await _tecla(KEY_W, 1.2)
	print("mapa: andou até ", entrada.position)
	await _foto("mapa_andando")
	_ir_para_a_entrada("pizzaria")
	await _ate(func() -> bool: return current_scene.entrada_perto == "pizzaria", 6.0, "porta da Pizzaria")
	await _esperar(0.6)
	await _foto("mapa_porta_da_pizzaria")
	await _tecla(KEY_ENTER)
	await _esperar(0.9)
	await _foto("dificuldade_na_pizzaria")
	await _tecla(KEY_ENTER)
	if not await _cena("cutscene"):
		return
	await _esperar(6.0)
	await _foto("cutscene_pizzaria")
	await _pular_cutscene()
	if not await _cena("jogo"):
		return
	await _esperar(1.4)
	await _foto("entrada_da_pizzaria")
	if OS.get_environment("COMPLETA") == "1":
		await _corrida_inteira()
		return
	await _jogar_ate(func() -> bool: return current_scene.melhorias.aberta, 90.0, "cartas na Pizzaria", true)
	await _esperar(1.4)
	await _foto("cartas_pizzaria")
	await _tecla(KEY_ENTER)
	await _jogar_ate(func() -> bool: return current_scene.tempo > 50.0, 90.0, "Pizzaria andando")
	await _foto("pizzaria_jogo")
	_soltar_robo()
	await _ate(func() -> bool: return not current_scene.melhorias.aberta and not paused, 4.0, "")
	await _tecla(_tecla_da_acao("mochila"))
	await _esperar(1.3)
	await _foto("mochila")
	current_scene.mochila.fechar()
	await _esperar(0.8)
	await _tecla(KEY_ESCAPE)
	await _esperar(1.6)
	await _foto("pausa")
	await _tecla(KEY_ESCAPE)
	await _esperar(1.0)
	# --- morte, loja mudada, seleção
	current_scene.jogador.atributos.reducao_dano = 0.0
	current_scene.jogador.receber_dano(999999.0, current_scene.jogador.global_position, true)
	await _ate(func() -> bool: return current_scene.tela_game_over.visible, 12.0, "fim de jogo")
	await _esperar(5.0)
	await _foto("morte")
	current_scene.tela_game_over._voltar_ao_menu()
	if not await _cena("menu_principal"):
		return
	await _esperar(2.0)
	await _foto("loja_mudada_espanto")
	await _fitas_novas()
	await _esperar(5.0)
	await _foto("loja_mudada")
	await _tecla(KEY_ENTER)
	await _esperar(2.8)
	await _foto("selecao")
	await _tecla(KEY_D)
	await _esperar(1.4)
	await _foto("selecao_outro")
	await _tecla(KEY_A)
	await _esperar(1.0)
	await _tecla(KEY_ENTER)
	await _esperar(0.8)
	await _foto("selecao_dropar")
	if not await _cena("mapa_mundi"):
		return
	await _esperar(2.5)
	await _foto("mapa_nova_corrida")
	await _tecla(KEY_ENTER)
	await _esperar(0.4)
	await _tecla(KEY_ENTER)
	if not await _cena("jogo"):
		return
	await _esperar(5.0)
	await _foto("nova_corrida")
	var dados: Dictionary = root.get_node("Salvamento").dados
	print("fases vencidas: ", dados["fases_vencidas"], " cutscenes: ", dados["cutscenes_vistas"], " latinhas: ", dados["latinhas"], " conquistas: ", dados["conquistas"].size())


# --- A corrida inteira ------------------------------------------------------------------------------
func _corrida_inteira() -> void:
	var corrida := root.get_node("Corrida")
	# A Pizzaria já está aberta. Cada fase, e a pista bônus que sai dela.
	var ordem := [["pizzaria", "corrimao_sem_fim"], ["metro", "show_de_manobras"], ["glub_park", "trilho_energizado"], ["usina", "toboga_sem_fim"], ["marco_zero", "revanche_do_rei"]]
	for i in ordem.size():
		var id: String = ordem[i][0]
		if i > 0:
			# As saídas secretas pedem três estrelas, combo de 20 e a Goela inteira: o robô não faz isso sempre.
			for origem in ["pista_velha", "pizzaria", "metro", "glub_park"].slice(0, i):
				if not corrida.saidas_secretas.has(origem):
					corrida.saidas_secretas.append(origem)
					print("saída secreta aberta à mão: ", origem)
			await _pista_bonus(ordem[i - 1][1])
			if i == ordem.size() - 1:
				await _pista_bonus(ordem[i][1])
			if not await _entrar_pelo_mapa(id):
				return
		if not await _fase_inteira(id):
			return
	print("ciclo depois do final: ", corrida.ciclo, "  no mapa: ", corrida.nos_concluidos, "  bônus vencidos: ", root.get_node("Salvamento").dados.get("bonus_vencidos", []))
	if corrida.ciclo < 1:
		_faltou += 1
		print("NÃO CHEGOU: virada de ciclo")
	await _esperar(2.0)
	await _foto("mapa_ciclo_2")
	if await _entrar_pelo_mapa("pista_velha"):
		await _jogar_ate(func() -> bool: return current_scene.tempo > 30.0, 60.0, "ciclo 2 andando")
		await _foto("ciclo_2_fase_1")


func _entrar_pelo_mapa(id: String) -> bool:
	if current_scene.scene_file_path.get_file() != "mapa_mundi.tscn" and not await _cena("mapa_mundi"):
		return false
	await _ate(func() -> bool: return not current_scene.em_cena(), 14.0, "ponte de " + id)
	_ir_para_a_entrada(id)
	if not await _ate(func() -> bool: return current_scene.entrada_perto == id, 6.0, "porta de " + id):
		return false
	await _esperar(0.6)
	await _foto("porta_" + id)
	await _tecla(KEY_ENTER)
	await _esperar(1.0)
	await _tecla(KEY_ENTER)
	for i in 6:
		await _ate(func() -> bool: return current_scene.scene_file_path.get_file() in ["cutscene.tscn", "jogo.tscn"], 15.0, "entrada de " + id)
		if current_scene.scene_file_path.get_file() == "jogo.tscn":
			break
		await _esperar(3.0)
		await _pular_cutscene()
		await _esperar(1.5)
	return await _cena("jogo")


func _pista_bonus(id: String) -> void:
	if not await _entrar_pelo_mapa(id):
		return
	await _jogar_ate(func() -> bool: return current_scene.tempo > 15.0, 60.0, id + " andando")
	await _foto("bonus_" + id)
	await _jogar_ate(func() -> bool: return current_scene.tela_fase_concluida.visible, 900.0, "fim de " + id)
	print("bônus ", id, ": ", current_scene._resultado.get("progresso"), " de ", current_scene._resultado.get("meta"), "  venceu: ", current_scene._resultado.get("sucesso"))
	await _do_resultado_ao_mapa(id)


func _fase_inteira(id: String) -> bool:
	var fase := current_scene
	await _jogar_ate(func() -> bool: return current_scene.tempo > 60.0, 90.0, id + " um minuto")
	await _foto("jogo_" + id)
	await _jogar_ate(func() -> bool: return _chefe_final() != null, 400.0, "chefe de " + id, true)
	await _esperar(1.8)
	await _foto("chefe_" + id)
	var inicio: float = fase.tempo
	await _jogar_ate(func() -> bool: return current_scene.chefes.chefe_final_morto, 900.0, "chefe derrubado em " + id)
	print("%s: chefe caiu em %.0f s, nível %d" % [id, fase.tempo - inicio, fase.xp.nivel])
	await _jogar_ate(func() -> bool: return current_scene.tela_fase_concluida.visible, 900.0, "amanhecer em " + id)
	await _do_resultado_ao_mapa(id)
	var levou: Dictionary = root.get_node("Corrida").melhorias
	print("%s: leva %s no nível %d" % [id, levou, root.get_node("Corrida").nivel])
	if levou.size() > 3 or root.get_node("Corrida").nivel != 1:
		_faltou += 1
		print("RUIM: devia levar no máximo três coisas e voltar ao nível 1")
	return current_scene.scene_file_path.get_file() == "mapa_mundi.tscn"


func _do_resultado_ao_mapa(id: String) -> void:
	_soltar_robo()
	await _ate(func() -> bool: return current_scene.tela_fase_concluida.visible, 15.0, "resultado de " + id)
	await _esperar(2.0)
	await _foto("resultado_" + id)
	await _fitas_novas()
	await _esperar(1.5)
	await _tecla(KEY_ENTER)
	if not id in ["corrimao_sem_fim", "show_de_manobras", "trilho_energizado", "toboga_sem_fim", "revanche_do_rei"]:
		await _escolher_a_mochila()
	# Ligações, final, créditos: pula até o mapa.
	for i in 12:
		await _esperar(2.5)
		var onde: String = current_scene.scene_file_path.get_file() if current_scene else ""
		if onde == "mapa_mundi.tscn":
			return
		if i > 0:
			print("  passando por ", onde)
		if onde == "cutscene.tscn":
			await _pular_cutscene()
		else:
			await _fitas_novas()
			await _tecla(KEY_ENTER)
	_faltou += 1
	print("NÃO CHEGOU: mapa depois de ", id)


## "O que vai na mochila?" só com o teclado: marca os três primeiros e anda até o BORA.
func _escolher_a_mochila() -> void:
	_soltar_robo()
	var tela = current_scene.mochila
	if not tela.escolhendo:
		await _ate(func() -> bool: return not is_instance_valid(tela) or tela.escolhendo, 6.0, "")
	if not is_instance_valid(tela) or not tela.escolhendo:
		print("sem nada para escolher na mochila")
		return
	await _esperar(1.0)
	await _foto("o_que_vai_na_mochila")
	if not tela.so_mostra():
		for i in 14:
			if tela.levando.size() >= 3:
				break
			var antes: int = tela.levando.size()
			await _tecla(KEY_ENTER)
			await _esperar(0.15)
			if tela.levando.size() < antes:  # desmarcou uma que já ia: marca de novo
				await _tecla(KEY_ENTER)
			await _tecla(KEY_RIGHT if i % 3 != 2 else KEY_DOWN)
			await _esperar(0.12)
	await _foto("tres_escolhidas")
	for tecla: Key in [KEY_DOWN, KEY_RIGHT]:
		for i in 12:
			var foco := root.gui_get_focus_owner()
			if foco != null and foco.name == "Bora":
				break
			await _tecla(tecla)
	var no_bora := root.gui_get_focus_owner()
	if no_bora == null or no_bora.name != "Bora":
		_faltou += 1
		print("RUIM: o teclado não chegou no BORA")
		tela.confirmar()
	else:
		await _tecla(KEY_ENTER)
	await _ate(func() -> bool: return not is_instance_valid(tela) or not tela.escolhendo, 5.0, "mochila fechada")


# --- Ajudas -----------------------------------------------------------------------------------------
func _esperar(segundos: float) -> void:
	await create_timer(segundos, true, false, true).timeout


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	_numero += 1
	root.get_viewport().get_texture().get_image().save_png(_pasta.path_join("%02d_%s.png" % [_numero, nome]))
	print("foto: %02d_%s" % [_numero, nome])


func _tecla(codigo: Key, segurar := 0.08) -> void:
	for apertada: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertada
		Input.parse_input_event(e)
		await _esperar(segurar if apertada else 0.05)


func _tecla_da_acao(acao: String) -> Key:
	for e in InputMap.action_get_events(acao):
		if e is InputEventKey:
			return e.physical_keycode if e.physical_keycode != KEY_NONE else e.keycode
	return KEY_NONE


func _ate(condicao: Callable, limite: float, nome: String) -> bool:
	var fim := Time.get_ticks_msec() + int(limite * 1000.0)
	while Time.get_ticks_msec() < fim:
		if current_scene != null and condicao.call():
			return true
		await process_frame
	if nome != "":
		_faltou += 1
		print("NÃO CHEGOU: ", nome)
	return false


func _cena(nome: String) -> bool:
	var chegou := await _ate(func() -> bool: return current_scene.scene_file_path.get_file() == nome + ".tscn", 90.0, "cena " + nome)
	await _esperar(0.8)
	if chegou and nome == "jogo":
		await _ate(func() -> bool: return current_scene.jogador != null, 5.0, "jogador na fase")
	return chegou


func _pular_cutscene() -> void:
	await _tecla(KEY_ESCAPE, 2.5)


## Um robô joga (30 passos por segundo, acelerado) até a condição; com `para_na_carta`, a carta fica na tela.
func _jogar_ate(condicao: Callable, limite: float, nome: String, para := false) -> void:
	if _robo == null or not is_instance_valid(_robo):
		_robo = load("res://testes/partida_simulada.gd").new()
		root.add_child(_robo)
		_robo.limite = 1.0e9
	_robo.assumir(current_scene)
	_robo.set_physics_process(true)
	Engine.physics_ticks_per_second = 30
	Engine.max_physics_steps_per_frame = 64
	Engine.time_scale = 8.0
	await _ate(condicao, limite, nome)
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	Engine.max_physics_steps_per_frame = 8
	if para:
		_robo.set_physics_process(false)
		Input.action_release("mover_frente")


## Vai até o muro mais perto e usa a tecla de verdade; a mini cutscene para o jogo e devolve sozinha.
func _taguear() -> void:
	_soltar_robo()
	await _ate(func() -> bool: return not current_scene.melhorias.aberta and not paused, 4.0, "")
	var j: Node3D = current_scene.jogador
	var muro: Node3D = null
	for m: Node3D in current_scene.find_children("*", "Node3D", true, false):
		if m.has_method("texto_interacao") and m.has_method("pode_interagir") and m.pode_interagir() and m.texto_interacao().begins_with("Taguear") and (muro == null or m.global_position.distance_to(j.global_position) < muro.global_position.distance_to(j.global_position)):
			muro = m
	if muro == null:
		print("RUIM: nenhum muro de taguear aberto na fase")
		return
	j.global_position = muro.global_transform * Vector3(0, 0.2, 1.6)
	j.velocity = Vector3.ZERO
	await _esperar(0.5)
	await _tecla(_tecla_da_acao("interagir"))
	await _ate(func() -> bool: return paused, 2.0, "o muro começa")
	await _esperar(1.2)
	await _foto("muro_de_taguear")
	await _ate(func() -> bool: return not paused or current_scene.melhorias.aberta, 6.0, "o muro termina")


## No resultado ou na loja, cada fita nova passa na filmadora e só sai com a confirmação.
func _fitas_novas() -> void:
	var tela = root.find_child("FitasNovas", true, false)
	var salvamento := root.get_node("Salvamento")
	var quantas: int = (salvamento.dados["fitas_a_mostrar"] as Array).size()
	print("fitas novas: ", quantas, "  ", salvamento.dados["fitas"])
	for i in quantas:
		await _ate(func() -> bool: return tela.filmadora != null and tela._botao != null, 25.0, "fita na filmadora")
		await _esperar(1.5)
		if i < 2:
			await _foto("fita_nova_%d" % (i + 1))
		await _tecla(KEY_ENTER)
		await _esperar(0.8)
	await _ate(func() -> bool: return tela.mostrando == "", 8.0, "fitas guardadas")
	# As peças ganhas em conquista vêm depois das fitas e saem sozinhas.
	var peca = root.find_child("PecaNova", true, false)
	print("peças novas: ", salvamento.dados["pecas_a_mostrar"])
	await _ate(func() -> bool: return peca == null or (peca.mostrando == null and (salvamento.dados["pecas_a_mostrar"] as Array).is_empty()), 40.0, "peças novas")


func _soltar_robo() -> void:
	if is_instance_valid(_robo):
		_robo.free()
	_robo = null


func _chefe_final() -> Node:
	for c in current_scene.chefes.chefes_vivos:
		if is_instance_valid(c) and not c.dados.eh_mini:
			return c
	return null


func _ir_para_a_entrada(id: String) -> void:
	var ilha = current_scene.ilhas[id]
	current_scene.skatista.colocar(ilha.no_mapa(ilha.chegada), PI)
	current_scene.camera.colocar(0.0)
