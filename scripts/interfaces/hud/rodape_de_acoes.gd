class_name RodapeDeAcoes
extends HBoxContainer
## Rodapé do HUD com os atalhos: "[TAB] LISTA DE GOLPES", "[ESC] ABRIR MENU" e
## "[Q] SAIR DO SKATE". A tecla mostrada é a configurada no InputMap (muda se o jogador
## remapear) e clicar num atalho dispara a ação de verdade (o mesmo evento da tecla).

signal lista_pedida

var _chips: Dictionary = {}
var _no_skate := true


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chips["lista"] = _chip("lista")
	_chips["pausar"] = _chip("pausar")
	_chips["alternar_skate"] = _chip("alternar_skate")
	atualizar()
	Eventos.modo_alterado.connect(func(no_skate: bool):
		_no_skate = no_skate
		atualizar())
	# As teclas podem ter sido remapeadas no menu de pausa.
	Eventos.pausa_alterada.connect(func(pausado: bool):
		if not pausado:
			atualizar())


## Nome curto (PT-BR) da primeira tecla/botão configurado para a ação.
static func nome_da_tecla(acao: String) -> String:
	if acao == "lista":
		return "TAB"
	var eventos := InputMap.action_get_events(acao) if InputMap.has_action(acao) else []
	for evento in eventos:
		if evento is InputEventKey:
			var codigo := (evento as InputEventKey).physical_keycode
			if codigo == KEY_NONE:
				codigo = (evento as InputEventKey).keycode
			match codigo:
				KEY_ESCAPE: return "ESC"
				KEY_SPACE: return "ESPAÇO"
				KEY_ENTER: return "ENTER"
				KEY_SHIFT: return "SHIFT"
				KEY_CTRL: return "CTRL"
				KEY_ALT: return "ALT"
				KEY_TAB: return "TAB"
				KEY_BACKSPACE: return "APAGAR"
				KEY_UP: return "↑"
				KEY_DOWN: return "↓"
				KEY_LEFT: return "←"
				KEY_RIGHT: return "→"
			return OS.get_keycode_string(codigo).to_upper()
	for evento in eventos:
		if evento is InputEventMouseButton:
			match (evento as InputEventMouseButton).button_index:
				MOUSE_BUTTON_LEFT: return "MOUSE ESQ."
				MOUSE_BUTTON_RIGHT: return "MOUSE DIR."
				MOUSE_BUTTON_MIDDLE: return "MOUSE MEIO"
	return "?"


func _texto_da_acao(acao: String) -> String:
	match acao:
		"lista": return "LISTA DE GOLPES"
		"pausar": return "ABRIR MENU"
		"alternar_skate": return "SAIR DO SKATE" if _no_skate else "SUBIR NO SKATE"
	return acao.to_upper()


func atualizar() -> void:
	for acao: String in _chips:
		var chip: PanelContainer = _chips[acao]
		(chip.find_child("Tecla", true, false) as Label).text = "[%s]" % nome_da_tecla(acao)
		(chip.find_child("Texto", true, false) as Label).text = _texto_da_acao(acao)


func _chip(acao: String) -> PanelContainer:
	var chip := PanelContainer.new()
	var normal := TemaDaInterface.caixa_estilo(Color(0.05, 0.05, 0.05, 0.78), Constantes.COR_CONCRETO_ESCURO, 2, 0, 8.0)
	normal.skew = Vector2(-0.1, 0)
	var foco := normal.duplicate() as StyleBoxFlat
	foco.border_color = Constantes.COR_VERDE_ACIDO
	foco.bg_color = Color(0.12, 0.14, 0.06, 0.9)
	chip.add_theme_stylebox_override("panel", normal)
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	chip.tooltip_text = ""
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(linha)
	var tecla := TemaDaInterface.rotulo("", 17, Constantes.COR_VERDE_ACIDO, true, 4)
	tecla.name = "Tecla"
	tecla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(tecla)
	var texto := TemaDaInterface.rotulo_pixo("", 15, Constantes.COR_PAPEL, 4)
	texto.name = "Texto"
	texto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(texto)
	chip.mouse_entered.connect(func(): chip.add_theme_stylebox_override("panel", foco))
	chip.mouse_exited.connect(func(): chip.add_theme_stylebox_override("panel", normal))
	chip.gui_input.connect(func(evento: InputEvent):
		if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
			chip.accept_event()
			acionar(acao))
	add_child(chip)
	return chip


## Dispara a ação como se a tecla tivesse sido apertada (passa pelo mesmo caminho de entrada).
func acionar(acao: String) -> void:
	if acao == "lista":
		lista_pedida.emit()
		return
	var apertar := InputEventAction.new()
	apertar.action = acao
	apertar.pressed = true
	Input.parse_input_event(apertar)
	await get_tree().create_timer(0.06, true, false, true).timeout
	var soltar := InputEventAction.new()
	soltar.action = acao
	soltar.pressed = false
	Input.parse_input_event(soltar)
