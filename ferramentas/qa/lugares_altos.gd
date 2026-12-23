extends SceneTree
## Onde dá para esconder coisa numa fase: chão alto a que se chega andando e corrimãos que terminam no alto.
## Uso: FASE=0 "$GODOT" --headless --path . -s ferramentas/qa/lugares_altos.gd
var _n := 0
func _process(_d: float) -> bool:
	_n += 1
	if _n == 3:
		_comecar()
	return false
func _comecar() -> void:
	var s := root.get_node("Salvamento")
	s.gravacao_ativa = false
	s.dados = s._dados_padrao()
	s.dados["tutorial_concluido"] = true
	load("res://scripts/fases/entrada_da_fase.gd").set("ativa", false)
	var p = load("res://testes/partida_simulada.gd").new()
	root.add_child(p)
	current_scene = p
	p.iniciar(int(OS.get_environment("FASE")))
	p.set_physics_process(false)
	await create_timer(1.5).timeout
	var j = p.jogo
	var g = j.inimigos
	var lim: Rect2 = j.pista.limites
	var ini: Vector3 = j.pista.ponto_inicial
	print("inicio ", ini, " limites ", lim)
	var vistos := {}
	var esp = j.get_world_3d().direct_space_state
	for x in range(int(lim.position.x), int(lim.end.x), 3):
		for z in range(int(lim.position.y), int(lim.end.y), 3):
			for y in [10.0, 7.0, 5.0, 3.5]:
				var q: Vector3 = g.ponto_navegavel(Vector3(x, y, z))
				if q.y < 2.4 or Vector2(q.x - x, q.z - z).length() > 1.5:
					continue
				var c: PackedVector3Array = g.calcular_caminho(ini, q)
				if c.is_empty() or c[c.size() - 1].distance_to(q) > 1.0:
					vistos["ILHA %d,%d,%d" % [snappedi(q.x, 6), roundi(q.y), snappedi(q.z, 6)]] = q
				else:
					vistos["anda %d,%d,%d" % [snappedi(q.x, 6), roundi(q.y), snappedi(q.z, 6)]] = q
	for k in vistos:
		print(k, "  ", vistos[k].snapped(Vector3.ONE * 0.1))
	for t in get_nodes_in_group("trilhos"):
		var a: Vector3 = t.ponto_em(0.0)
		var b: Vector3 = t.ponto_em(1.0)
		if maxf(a.y, b.y) > 2.4 and t.comprimento() > 5.0:
			print("trilho %.0f m " % t.comprimento(), a.snapped(Vector3.ONE * 0.1), " -> ", b.snapped(Vector3.ONE * 0.1))
	quit()
