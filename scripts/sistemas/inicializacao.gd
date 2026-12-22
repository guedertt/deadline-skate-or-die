extends Control
## Cena inicial: aplica as configurações salvas, valida os dados do jogo (no modo de
## depuração), mostra a vinheta de abertura e segue para o menu principal.
## Qualquer tecla ou clique pula a abertura.

var _pulou := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Configuracoes.aplicar_video()
	Configuracoes.aplicar_audio()
	if OS.is_debug_build():
		var problemas := Validacoes.validar_tudo()
		for problema in problemas:
			push_warning("[Validação] " + problema)
		print("[Inicialização] Validação dos dados: %d problema(s)." % problemas.size())
	_montar()
	await get_tree().create_timer(2.6).timeout
	_seguir()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = Constantes.COR_PRETO
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(coluna)
	var titulo := TemaDaInterface.rotulo_xerox("DEADLINE:", 54, Constantes.COR_PAPEL, 5)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)
	var titulo2 := TemaDaInterface.rotulo_pixo("SKATE OR DIE", 104, Constantes.COR_VERMELHO, 14)
	titulo2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo2)
	var aviso := TemaDaInterface.rotulo("Use fones de ouvido. Nenhum zumbi foi bem tratado na produção deste jogo.", 18, Constantes.COR_TEXTO_SECUNDARIO)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(aviso)
	coluna.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(coluna, "modulate:a", 1.0, 0.8)
	Audio.tocar("chefe_rugido", -10.0, 0.0, 0.7)


func _input(evento: InputEvent) -> void:
	if (evento is InputEventKey or evento is InputEventMouseButton or evento is InputEventJoypadButton) and evento.is_pressed():
		_seguir()


func _seguir() -> void:
	if _pulou:
		return
	_pulou = true
	Cenas.ir_para_menu()
