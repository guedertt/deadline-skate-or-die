extends SceneTree
## Uma fase do RoboDaVitoria, do começo até o chefe cair (ou ele). Quem chama é ferramentas/qa/medir_vitorias.sh, com
## PERFIL, FASE (0 a 5), DIFICULDADE e SEMENTE. Imprime uma linha "VITORIA {json}".

const RELOGIO := 16.0
var _quadros := 0


func _process(_delta: float) -> bool:
	_quadros += 1
	if _quadros == 3:
		_jogar()
	return false


func _jogar() -> void:
	var salvamento := root.get_node("Salvamento")
	salvamento.gravacao_ativa = false
	salvamento.dados = salvamento._dados_padrao()
	salvamento.dados["tutorial_concluido"] = true
	salvamento.dados["dificuldade"] = OS.get_environment("DIFICULDADE")
	if OS.get_environment("SHAPE") != "":
		salvamento.dados["equipados"]["deck"] = OS.get_environment("SHAPE")
	load("res://scripts/chefes/apresentacao_de_chefe.gd").ativa = false
	var skatista := OS.get_environment("SKATISTA")
	var robo = load("res://testes/robo_da_vitoria.gd").new()
	root.add_child(robo)
	current_scene = robo
	# O passo da física é 1/passos × relógio: 0,05 s de jogo por passo (com menos passos o trilho acaba num só).
	Engine.physics_ticks_per_second = int(20.0 * RELOGIO)
	Engine.max_physics_steps_per_frame = 40
	Engine.time_scale = RELOGIO
	var inicio := Time.get_ticks_msec()
	if OS.get_environment("SAI_DA_FRENTE") != "":  # experimentar outro valor
		robo.PERFIS[OS.get_environment("PERFIL")]["sai_da_frente"] = float(OS.get_environment("SAI_DA_FRENTE"))
	if skatista != "":
		robo.skatista = skatista
	robo.preparar(OS.get_environment("PERFIL"), int(OS.get_environment("FASE")), int(OS.get_environment("SEMENTE")))
	# A câmera lenta do jogo devolve o relógio para 1: aqui ele fica rápido.
	process_frame.connect(func() -> void: Engine.time_scale = RELOGIO if Engine.time_scale >= 1.0 else Engine.time_scale)
	var m: Dictionary = await robo.terminou
	m.merge({"perfil": OS.get_environment("PERFIL"), "fase": int(OS.get_environment("FASE")), "dificuldade": OS.get_environment("DIFICULDADE"), "semente": int(OS.get_environment("SEMENTE")),
		"shape": OS.get_environment("SHAPE"), "skatista": skatista,
		"segundos_reais": (Time.get_ticks_msec() - inicio) / 1000})
	print("VITORIA ", JSON.stringify(m))
	quit()
