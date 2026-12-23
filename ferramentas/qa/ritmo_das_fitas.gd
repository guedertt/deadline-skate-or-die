extends SceneTree
## Quando cada fita sai: o robô joga as 6 fases em ordem, VOLTAS vezes (padrão 2), só com as fitas que já ganhou, no
## mesmo salvamento de mentira. PERFIL=iniciante, medio ou bom; SEMENTE. Imprime "FITA volta fase minuto alvo forma".
##
## Verdade: desafios de skate, conquistas e chefes. Faz de conta: a fita escondida é achada na segunda visita à fase, a
## pista bônus é vencida logo depois da fase vizinha e, a cada 20 s, o robô dá uma sequência a pé com os golpes que tem.

const RELOGIO := 16.0
var _quadros := 0
var _volta := 1
var _fase := 0
var _robo
var _inicio := 0.0
var _a_pe := 0.0


func _process(_delta: float) -> bool:
	_quadros += 1
	if _quadros == 3:
		_jogar()
	return false


func _jogar() -> void:
	var s := root.get_node("Salvamento")
	s.gravacao_ativa = false
	s.dados = s._dados_padrao()
	s.dados["tutorial_concluido"] = true
	s.dados["dificuldade"] = "quebrada"
	load("res://scripts/chefes/apresentacao_de_chefe.gd").ativa = false
	load("res://scripts/fases/entrada_da_fase.gd").ativa = false
	root.get_node("Eventos").fita_nova.connect(_anotar)
	Engine.physics_ticks_per_second = int(20.0 * RELOGIO)
	Engine.max_physics_steps_per_frame = 40
	process_frame.connect(func() -> void: Engine.time_scale = RELOGIO if Engine.time_scale >= 1.0 else Engine.time_scale)
	physics_frame.connect(_golpear)
	var caminho = load("res://scripts/progressao/caminho_das_fitas.gd")
	var banco = load("res://scripts/utilidades/banco_de_dados.gd")
	var vizinhas := {0: "corrimao_sem_fim", 1: "show_de_manobras", 2: "trilho_energizado", 3: "toboga_sem_fim", 4: "revanche_do_rei"}
	var voltas := int(OS.get_environment("VOLTAS")) if OS.get_environment("VOLTAS") != "" else 2
	for v in voltas:
		_volta = v + 1
		for f in 6:
			_fase = f
			Engine.time_scale = RELOGIO
			_robo = load("res://testes/robo_de_pontos.gd").new()
			_robo.so_com_fita = true
			root.add_child(_robo)
			current_scene = _robo
			_robo.preparar(OS.get_environment("PERFIL"), f, int(OS.get_environment("SEMENTE")) + v * 10 + f)
			var m: Dictionary = await _robo.terminou
			if _volta >= 2:
				caminho.entregar("fita:" + String(banco.fase(f).id))
			if vizinhas.has(f):
				caminho.entregar("bonus:" + String(vizinhas[f]))
			print("FASE %d.%d fitas %d total %d melhor combo %d" % [_volta, f + 1, s.dados["fitas"].size() + 3, m["total"], m["melhor_combo"]])
			if is_instance_valid(_robo):
				_robo.queue_free()
			await create_timer(1.0).timeout
	var faltam := PackedStringArray()
	for m in caminho.todas():
		if m.forma != "inicial" and m.forma != "skatista" and m.classe != 6 and not s.tem_fita(caminho.alvo(m)):
			faltam.append("%s %s" % [caminho.alvo(m), caminho.contagem(m)])
	print("FALTAM ", ", ".join(faltam))
	quit()


func _anotar(alvo: String) -> void:
	var forma: String = load("res://scripts/progressao/caminho_das_fitas.gd").movimento(alvo).forma
	var minuto: float = _robo.jogo.tempo / 60.0 if is_instance_valid(_robo) and _robo.jogo else 0.0
	print("FITA %d.%d %4.1f min  %s  (%s)" % [_volta, _fase + 1, minuto, alvo, forma])


func _golpear() -> void:
	if not is_instance_valid(_robo) or _robo.jogo == null or _robo.jogo.jogador == null or paused:
		return
	var j = _robo.jogo.jogador
	if j.tempo < _a_pe:
		_a_pe = minf(_a_pe, j.tempo + 20.0)
		return
	_a_pe = j.tempo + 20.0
	var perto: int = _robo.jogo.inimigos.alvos_no_raio(j.global_position, 3.0, 2.0).size()
	if perto == 0:
		return
	for i in 4:
		var g = j.combate.luta._disponiveis.pick_random()
		j.fitas.ao_golpear(g, perto if g.em_area else mini(perto, 2), i + 1)
