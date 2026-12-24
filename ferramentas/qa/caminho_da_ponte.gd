extends Node
## O caminho que abre uma ponte, inteiro e sem atalho, com teclas de verdade e o salvamento gravando em disco:
## porta da fase → chefe → Sufoco → resultado → (loja) → cutscene de ligação → mapa → atravessar rolando.
## Roda no projeto (rodar_robo.gd) ou no executável exportado (autoload por override.cfg numa cópia). Só com
## APPDATA temporário (use caminho_da_ponte.sh).
## Variáveis: FASE (0–5), FIM (amanheceu, saiu, caiu, fechou, salvo), BOTAO (mapa, sair), VOLTA (continuar, enter),
## CUTSCENE (pular, assistir).

var _fase := 0
var _fim := "amanheceu"
var _botao := "mapa"
var _volta := "continuar"
var _cutscene := "pular"
var _erros: PackedStringArray = []
var _no_portao: Node3D
const ORDEM := ["pista_velha", "pizzaria", "metro", "glub_park", "usina", "marco_zero"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fase = int(_ler("FASE", "0"))
	_fim = _ler("FIM", _fim)
	_botao = _ler("BOTAO", _botao)
	_volta = _ler("VOLTA", _volta)
	_cutscene = _ler("CUTSCENE", _cutscene)
	if not OS.get_user_data_dir().contains("jornada_bode"):
		push_error("caminho_da_ponte.gd só roda com APPDATA numa pasta temporária 'jornada_bode'.")
		get_tree().quit(1)
		return
	_comecar.call_deferred()


func _ler(nome: String, padrao: String) -> String:
	return OS.get_environment(nome) if OS.has_environment(nome) else padrao


func _comecar() -> void:
	for i in 3:
		await get_tree().process_frame
	await _percorrer()
	print("CAMINHO %s · %s · %s · %s · %s: %s" % [ORDEM[_fase], _fim, _botao, _volta, _cutscene,
		"PONTE ABERTA E ATRAVESSADA" if _erros.is_empty() else "FALHOU — " + "; ".join(_erros)])
	get_tree().quit(0 if _erros.is_empty() else 1)


func _percorrer() -> void:
	var salvamento := get_tree().root.get_node("Salvamento")
	var corrida := get_tree().root.get_node("Corrida")
	var configuracoes := get_tree().root.get_node("Configuracoes")
	configuracoes.mostrar_tutorial = false
	if _fim == "salvo":
		await _abrir_o_salvo()
		return
	if _fase == 0:
		get_tree().change_scene_to_file("res://cenas/menus/menu_principal.tscn")
		if not await _cena("menu_principal"):
			return
		await _tecla(KEY_ENTER)
		if not await _cena("cutscene"):
			return
		await _tecla(KEY_ESCAPE, 1.6)
		await _ate(func() -> bool: return get_tree().current_scene.get("pergunta_aberta") == true, 8.0, "pergunta do tutorial")
		get_tree().current_scene.escolher_tutorial(false)
	else:
		salvamento.marcar_primeira_corrida_feita()
		salvamento.marcar_tutorial_concluido()
		corrida.nova_corrida("bode")
		for i in _fase:
			corrida.entrar_no(ORDEM[i])
			corrida.concluir_no({})
			salvamento.registrar_fase_vencida(ORDEM[i])
			for quando in ["ligacao_", ""]:
				salvamento.marcar_cutscene_vista(quando + ORDEM[i])
			if i < _fase - 1:
				corrida.caminhos_vistos.append("%s>%s" % [ORDEM[i], ORDEM[i + 1]])
		corrida.salvar_checkpoint()
		get_tree().change_scene_to_file("res://cenas/menus/menu_principal.tscn")
		if not await _cena("menu_principal"):
			return
		await _continuar()
		if not await _mapa_pronto():
			return
		await _atravessar(ORDEM[_fase])
		await _tecla(KEY_ENTER)
		await _esperar(0.3)
		if get_tree().get_first_node_in_group("gerenciador_de_fases") == null:
			await _dificuldade_se_houver()
		await _ate(func() -> bool: return _nome_da_cena() in ["cutscene", "jogo"], 15.0, "entrar na fase")
		if _nome_da_cena() == "cutscene":
			await _esperar(0.8)
			await _tecla(KEY_ESCAPE, 1.6)
	await _dificuldade_se_houver()
	if not await _cena("jogo"):
		return
	await _jogar()
	if _erros.size() > 0:
		return
	# --- de volta ao mapa
	if _fim == "fechou":
		# Fechar a janela no Sufoco e abrir o jogo de novo: só vale o que está no arquivo.
		salvamento.carregar()
		corrida.ativa = false
		get_tree().paused = false
		get_tree().change_scene_to_file("res://cenas/menus/menu_principal.tscn")
		if not await _cena("menu_principal"):
			return
		await _continuar()
	elif _botao == "mapa":
		await _apertar_botao("VOLTAR AO MAPA")
	else:
		await _ver_novidades()
		await _apertar_botao("SALVAR E SAIR")
		if not await _cena("menu_principal"):
			return
		await _esperar(1.0)
		if _volta == "continuar":
			await _continuar()
		else:
			# Quem só aperta ENTER até o jogo andar.
			print("  a loja abriu com o foco em: ", _menu()._ponto_atual if _menu() else "?")
			for i in 40:
				if _nome_da_cena() != "menu_principal":
					break
				await _tecla(KEY_ENTER)
				await _esperar(1.0)
	await _chegar_ao_mapa_e_atravessar(corrida)


## Um salvamento que já existe (variável SALVAMENTO): loja, CONTINUAR, o que estiver pendente, mapa e travessia da FASE.
func _abrir_o_salvo() -> void:
	get_tree().change_scene_to_file("res://cenas/menus/menu_principal.tscn")
	if await _cena("menu_principal"):
		# Peça ganha ao abrir cai na tela, e o primeiro Enter só a pula.
		var vezes := 0
		while _nome_da_cena() == "menu_principal" and vezes < 8:
			await _continuar()
			await _esperar(1.0)
			vezes += 1
		print("  CONTINUAR respondeu no Enter número ", vezes)
		await _chegar_ao_mapa_e_atravessar(get_tree().root.get_node("Corrida"))


func _chegar_ao_mapa_e_atravessar(corrida: Node) -> void:
	await _ate(func() -> bool: return _nome_da_cena() in ["cutscene", "mapa_mundi"], 20.0, "sair do resultado")
	await _esperar(0.8)
	if _nome_da_cena() == "cutscene":
		print("  cutscene: ", get_tree().current_scene.id)
		if _cutscene == "assistir":
			get_tree().current_scene.automatico = true
			Engine.time_scale = 6.0
			await _ate(func() -> bool: return _nome_da_cena() != "cutscene", 150.0, "fim da cutscene")
			Engine.time_scale = 1.0
		else:
			await _tecla(KEY_ESCAPE, 1.6)
	if not await _mapa_pronto():
		return
	if _fase == ORDEM.size() - 1:
		if corrida.ciclo != 1:
			_erros.append("o Marco Zero vencido não fechou o ciclo (ciclo %d)" % corrida.ciclo)
		return
	var chave := "%s>%s" % [ORDEM[_fase], ORDEM[_fase + 1]]
	var ligacao = get_tree().current_scene.ligacoes[chave]
	if not corrida.nos_concluidos.has(ORDEM[_fase]):
		_erros.append("a corrida não tem %s como concluída" % ORDEM[_fase])
	if ligacao._barreiras.visible:
		_erros.append("a barreira continua na frente")
	for t in ligacao._tramos:
		if not t.visible:
			_erros.append("falta um pedaço da ponte")
			break
	if get_tree().current_scene.relevo.fechado(chave):
		_erros.append("a ponte não tem chão")
	if _erros.is_empty():
		await _atravessar(ORDEM[_fase + 1])


func _menu() -> Node:
	for no in get_tree().current_scene.find_children("*", "Control", true, false):
		if no.has_method("_focar_ponto"):
			return no
	return null


func _continuar() -> void:
	var menu = _menu()
	if menu == null:
		_erros.append("loja sem menu")
		return
	await _ver_novidades()
	menu._focar_ponto("continuar")
	await _esperar(0.3)
	await _tecla(KEY_ENTER)


func _dificuldade_se_houver() -> void:
	await _esperar(1.2)
	var escolha = get_tree().current_scene.get("escolha_de_dificuldade") if get_tree().current_scene else null
	if escolha != null and is_instance_valid(escolha):
		await _tecla(KEY_ENTER)


## A fase de verdade, com o relógio adiantado e o chefe quase no fim da vida.
func _jogar() -> void:
	var jogo = get_tree().current_scene
	await _ate(func() -> bool: return jogo.jogador != null and jogo.entrada == null, 15.0, "a fase começar")
	jogo.jogador.atributos.reducao_dano = 0.99
	jogo.pontuacao.adicionar(30000)
	jogo._minichefe_chamado = true
	jogo.tempo = jogo.fase.duracao
	Engine.time_scale = 5.0
	await _cartas_ate(func() -> bool: return _chefe() != null and not _chefe().invulneravel and not get_tree().paused, 40.0, "chefe na arena")
	if _chefe() == null:
		return
	_chefe().vida = 1.0
	_chefe().vestir_forma(9)
	_chefe().receber_dano(999999.0, {"tipo": "manobra", "classe": 5})
	await _cartas_ate(func() -> bool: return jogo.etapa == 2, 40.0, "Sufoco")
	jogo.jogador.atributos.reducao_dano = 1.0
	await _cartas_ate(func() -> bool: return jogo.saida_do_sufoco != null, 60.0, "portão do Sufoco")
	match _fim:
		"amanheceu":
			jogo.tempo_sufoco = 178.0
		"saiu":
			# Segura a tecla sem ser empurrado pela horda.
			_no_portao = jogo.saida_do_sufoco
			Input.action_press("interagir")
		"caiu":
			jogo.jogador.atributos.reducao_dano = 0.0
			jogo.jogador.receber_dano(999999.0, jogo.jogador.global_position, true)
		"fechou":
			Engine.time_scale = 1.0
			return
	await _cartas_ate(func() -> bool: return jogo.tela_fase_concluida.visible, 60.0, "resultado da fase")
	_no_portao = null
	Input.action_release("interagir")
	Engine.time_scale = 1.0
	await _esperar(1.5)


func _physics_process(_delta: float) -> void:
	if is_instance_valid(_no_portao):
		var j: Node3D = get_tree().get_first_node_in_group("jogador")
		if j:
			j.global_position = _no_portao.global_position + _no_portao.global_basis.z * 1.2 + Vector3(0, 0.1, 0)
			j.velocity = Vector3.ZERO


func _chefe() -> Node:
	for c in get_tree().current_scene.chefes.chefes_vivos:
		if is_instance_valid(c) and not c.dados.eh_mini and c.vida > 0.0:
			return c
	return null


func _cartas_ate(condicao: Callable, limite: float, nome: String) -> void:
	var fim := Time.get_ticks_msec() + int(limite * 1000.0)
	while Time.get_ticks_msec() < fim:
		if condicao.call():
			return
		if get_tree().current_scene.tela_melhorias.visible:
			await _tecla(KEY_ENTER)
			await _esperar(0.3)
		await get_tree().process_frame
	_erros.append("não chegou: " + nome)


func _apertar_botao(texto: String) -> void:
	for b: Button in get_tree().current_scene.find_children("*", "Button", true, false):
		if b.text == texto and b.is_visible_in_tree():
			b.grab_focus()
			await _esperar(0.2)
			await _tecla(KEY_ENTER)
			return
	_erros.append("não há botão " + texto)


func _mapa_pronto() -> bool:
	if not await _cena("mapa_mundi"):
		return false
	var acabou := await _ate(func() -> bool: return not get_tree().current_scene.em_cena(), 20.0, "fim da cena da ponte")
	if acabou:
		await _ver_novidades()
	return acabou


## Fitas e peças novas: confirma uma por uma, como a pessoa, até a fila acabar.
func _ver_novidades() -> void:
	var dados: Dictionary = get_tree().root.get_node("Salvamento").dados
	var inicio := Time.get_ticks_msec()
	var fim := inicio + 200000
	print("  novidades: ", dados["fitas_a_mostrar"], dados["pecas_a_mostrar"])
	while Time.get_ticks_msec() < fim:
		var fitas = get_tree().root.find_child("FitasNovas", true, false)
		var peca = get_tree().root.find_child("PecaNova", true, false)
		var mostrando: bool = (fitas != null and fitas.mostrando != "") or (peca != null and peca.mostrando != null)
		if not mostrando and (dados["fitas_a_mostrar"] as Array).is_empty() and (dados["pecas_a_mostrar"] as Array).is_empty():
			print("  novidades vistas em %.0f s" % ((Time.get_ticks_msec() - inicio) / 1000.0))
			return
		if mostrando:
			await _tecla(KEY_ENTER)
		await _esperar(0.4)
	_erros.append("as fitas e peças novas não terminaram: %s %s" % [dados["fitas_a_mostrar"], dados["pecas_a_mostrar"]])


## Rola de verdade (W A S D pela câmera) até a porta do nó.
func _atravessar(id: String) -> void:
	var mapa = get_tree().current_scene
	var s = mapa.skatista
	var ilha = mapa.ilhas[id]
	var alvo: Vector3 = ilha.no_mapa(ilha.chegada)
	var alcance: Dictionary = mapa.relevo.alcance_rolando(s.position)
	var pontos: PackedVector2Array = mapa.relevo.caminho_ate(alcance, alvo)
	if pontos.is_empty():
		_erros.append("não há caminho rolando até " + id)
		return
	var i := 0
	var fim := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < fim and mapa.entrada_perto != id:
		while i < pontos.size() - 1 and s.plano().distance_to(pontos[i]) < 1.6:
			i += 1
		var quer: Vector2 = (pontos[i] - s.plano()).normalized()
		# O comando é da tela: procura a tecla que mais leva para lá.
		var melhor := Vector2.ZERO
		for c in [Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0), Vector2(-1, -1)]:
			if mapa.camera.para_o_mundo(c.normalized()).dot(quer) > (mapa.camera.para_o_mundo(melhor).dot(quer) if melhor != Vector2.ZERO else -2.0):
				melhor = c.normalized()
		_direcao(melhor)
		await get_tree().physics_frame
	_direcao(Vector2.ZERO)
	if mapa.entrada_perto != id:
		_erros.append("não atravessou rolando até " + id)
	await _esperar(0.3)


func _direcao(c: Vector2) -> void:
	for par in [["mover_esquerda", c.x < -0.3], ["mover_direita", c.x > 0.3], ["mover_frente", c.y < -0.3], ["mover_tras", c.y > 0.3]]:
		if par[1]:
			Input.action_press(par[0])
		else:
			Input.action_release(par[0])


# --- Ajudas -----------------------------------------------------------------------------------------
func _nome_da_cena() -> String:
	return get_tree().current_scene.scene_file_path.get_file().get_basename() if get_tree().current_scene else ""


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos, true, false, true).timeout


func _tecla(codigo: Key, segurar := 0.08) -> void:
	for apertada: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertada
		Input.parse_input_event(e)
		await _esperar(segurar if apertada else 0.05)


func _ate(condicao: Callable, limite: float, nome: String) -> bool:
	var fim := Time.get_ticks_msec() + int(limite * 1000.0)
	while Time.get_ticks_msec() < fim:
		if get_tree().current_scene != null and condicao.call():
			return true
		await get_tree().process_frame
	_erros.append("não chegou: " + nome)
	return false


func _cena(nome: String) -> bool:
	var chegou := await _ate(func() -> bool: return _nome_da_cena() == nome, 25.0, "cena " + nome)
	await _esperar(0.9)
	return chegou
