class_name RodapeDeAcoes
extends HBoxContainer
## Rodapé do HUD com os atalhos: tecla de sucata + o que ela faz. A tecla mostrada é a configurada
## (ou o botão do controle) e clicar num atalho dispara a ação de verdade.

signal lista_pedida

## Atalhos, na ordem da tela. O texto pode depender do modo (skate ou a pé).
const ATALHOS := ["lista_de_golpes", "mochila", "pausar", "alternar_skate"]
const ALTURA_DA_TECLA := 26.0

var _atalhos: Dictionary = {}
var _no_skate := true


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 16)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for acao: String in ATALHOS:
		_atalhos[acao] = _criar_atalho(acao)
	atualizar()
	Eventos.modo_alterado.connect(func(no_skate: bool):
		_no_skate = no_skate
		atualizar())


func _texto_da_acao(acao: String) -> String:
	match acao:
		"lista_de_golpes": return "GOLPES"
		"mochila": return "MEUS ITENS"
		"pausar": return "MENU"
		"alternar_skate": return "SAIR DO SKATE" if _no_skate else "SUBIR NO SKATE"
	return acao.to_upper()


func atualizar() -> void:
	for acao: String in _atalhos:
		(_atalhos[acao].get_node("Texto") as Label).text = _texto_da_acao(acao)


func _criar_atalho(acao: String) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	linha.mouse_filter = Control.MOUSE_FILTER_STOP
	linha.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var tecla := TeclaDeSucata.criar(acao, ALTURA_DA_TECLA)
	tecla.name = "Tecla"
	linha.add_child(tecla)
	var texto := TemaDaInterface.rotulo("", 16, Constantes.COR_PAPEL, true, 6)
	texto.name = "Texto"
	texto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(texto)
	linha.mouse_entered.connect(texto.add_theme_color_override.bind("font_color", Constantes.COR_VERDE_ACIDO))
	linha.mouse_exited.connect(texto.add_theme_color_override.bind("font_color", Constantes.COR_PAPEL))
	linha.gui_input.connect(func(evento: InputEvent):
		if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
			linha.accept_event()
			acionar(acao))
	add_child(linha)
	return linha


## Dispara a ação como se a tecla tivesse sido apertada (passa pelo mesmo caminho de entrada).
func acionar(acao: String) -> void:
	if acao == "lista_de_golpes":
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
