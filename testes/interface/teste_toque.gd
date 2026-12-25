extends CasoDeTeste
## Controles na tela do celular: cada dedo tem um dono, aperta a ação certa e solta quando sai.


func _toque_na_fase(tela := Vector2(1600, 720)) -> Node:
	var t: Node = Toque
	t.momento = t.Momento.FASE
	t._raiz.set_anchors_preset(Control.PRESET_TOP_LEFT)
	t._raiz.size = tela
	t._raiz.visible = true
	t._no_skate = true
	t._combo = 99
	t._tem_maldita = true
	t._oferta = "ABRIR O BAÚ"
	t._escrever()
	t._arrumar()
	return t


func _guardar(t: Node) -> void:
	t.soltar_tudo()
	Input.flush_buffered_events()
	t.momento = t.Momento.NADA
	t._combo = 0
	t._tem_maldita = false
	t._oferta = ""
	t._raiz.visible = false
	t._raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _meio(b: Control) -> Vector2:
	return b.position + b.size * 0.5


func _apertada(acao: String) -> bool:
	Input.flush_buffered_events()
	return Input.is_action_pressed(acao)


func teste_escondido_no_computador() -> void:
	verificar(not Configuracoes.usando_toque, "No computador o toque nasce desligado")
	verificar(not Toque._raiz.visible, "No computador nenhum botão de toque aparece")


func teste_botoes_cabem_e_nao_se_cobrem() -> void:
	for tela: Vector2 in [Vector2(1280, 720), Vector2(1600, 720), Vector2(1760, 720), Vector2(1280, 960)]:
		var t := _toque_na_fase(tela)
		var todos: Array = t._botoes.values().filter(func(b: Control) -> bool: return b.visible) + t._atalhos.values()
		verificar(todos.size() >= 11, "%s: todos os botões da fase aparecem (%d)" % [tela, todos.size()])
		for i in todos.size():
			var a := Rect2(todos[i].position, todos[i].size)
			verificar(Rect2(Vector2.ZERO, tela).encloses(a), "%s: %s cabe na tela" % [tela, todos[i].name])
			verificar(minf(a.size.x, a.size.y) >= 60.0, "%s: %s tem tamanho de dedo" % [tela, todos[i].name])
			for j in range(i + 1, todos.size()):
				verificar(not a.intersects(Rect2(todos[j].position, todos[j].size)), "%s: %s não cobre %s" % [tela, todos[i].name, todos[j].name])
		_guardar(t)


func teste_botao_aperta_e_solta() -> void:
	var t := _toque_na_fase()
	var dedo := 0
	for acao: String in ["pular", "manobra_flip", "manobra_giro", "manobra_grind", "frear", "derrapar", "alternar_skate", "manobra_maldita", "interagir"]:
		t.encostar(dedo, _meio(t._botoes[acao]))
		verificar(_apertada(acao), "Dedo em %s aperta" % acao)
		t.levantar(dedo)
		verificar(not _apertada(acao), "Tirar o dedo solta %s" % acao)
		dedo += 1
	_guardar(t)


func teste_dois_dedos_ao_mesmo_tempo() -> void:
	var t := _toque_na_fase()
	var base := Vector2(200, 560)
	t.encostar(0, base)
	t.arrastar(0, base + Vector2(0, -60), Vector2(0, -60))
	t.encostar(1, _meio(t._botoes["pular"]))
	verificar(_apertada("mover_frente") and _apertada("pular"), "Remar com um dedo e dar ollie com o outro")
	verificar(_apertada("manobra_cima"), "O direcional também escreve a seta da manobra")
	verificar(not _apertada("acelerar"), "No meio do caminho ainda não é remada forte")
	t.arrastar(0, base + Vector2(0, -140), Vector2(0, -80))
	verificar(_apertada("acelerar"), "Na borda, rema mais forte")
	t.levantar(1)
	verificar(_apertada("mover_frente") and not _apertada("pular"), "Soltar um dedo não solta o outro")
	t.levantar(0)
	for acao: String in ["mover_frente", "manobra_cima", "acelerar"]:
		verificar(not _apertada(acao), "Soltar o direcional solta %s" % acao)
	_guardar(t)


func teste_mesma_seta_duas_vezes() -> void:
	var t := _toque_na_fase()
	var base := Vector2(200, 560)
	var setas := []
	t.encostar(0, base)
	for ponto: Vector2 in [Vector2(70, 0), Vector2.ZERO, Vector2(70, 0), Vector2(60, 40), Vector2(0, 70)]:
		t.arrastar(0, base + ponto, Vector2.ZERO)
		setas.append(t.direcional.seta)
	verificar_igual(setas, ["direita", "", "direita", "direita", "baixo"], "Volta ao meio repete a seta; desvio pequeno não troca")
	_guardar(t)


func teste_menu_solta_tudo() -> void:
	var t := _toque_na_fase()
	t.encostar(0, Vector2(200, 560))
	t.arrastar(0, Vector2(330, 560), Vector2(130, 0))
	t.encostar(1, _meio(t._botoes["frear"]))
	t.encostar(2, Vector2(900, 200))
	t.soltar_tudo()
	for acao: String in ["mover_direita", "manobra_direita", "acelerar", "frear"]:
		verificar(not _apertada(acao), "Abrir um menu solta %s" % acao)
	verificar_igual(t._dedo_da_camera, -1, "Abrir um menu solta a câmera")
	_guardar(t)


func teste_area_vazia_e_da_camera() -> void:
	var t := _toque_na_fase()
	verificar(t.dono_do_ponto(Vector2(800, 260)) == null, "Meio da tela gira a câmera")
	verificar(t.dono_do_ponto(Vector2(120, 600)) == t.direcional, "Canto de baixo à esquerda anda")
	_guardar(t)


func teste_botoes_a_pe() -> void:
	var t := _toque_na_fase()
	t._no_skate = false
	t._escrever()
	t._arrumar()
	verificar_igual(t._botoes["manobra_flip"].rotulo, "SOCO", "A pé o FLIP vira SOCO")
	verificar_igual(t._botoes["alternar_skate"].rotulo, "SKATE", "A pé o DESCER vira SKATE")
	verificar(not t._botoes["frear"].visible, "A pé não há freio")
	verificar(not t._botoes["manobra_maldita"].visible, "A pé não há Maldita")
	t._no_skate = true
	t._escrever()
	_guardar(t)
