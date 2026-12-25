class_name GuiaDeComandos
extends PanelContainer
## Tábua com as teclas pregadas, no centro embaixo da tela: "[A] [D] ESCOLHER  [ENTER] ENTRAR".
## Depois que a pessoa usa os comandos, a tábua desce e some; volta se passarem 5 s sem nada.

const ESPERA_PARA_VOLTAR := 5.0

var _parado := 0.0
var _usou := false
var _escondida := false
var _altura := 62.0


## `comandos`: lista de [ações (Array ou String), texto].
static func criar(comandos: Array) -> GuiaDeComandos:
	var g := GuiaDeComandos.new()
	g.add_theme_stylebox_override("panel", Sucata3D.estilo(Sucata3D.Peca.TABUA, "normal", 77, Vector4(34, 8, 34, 12)))
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	g.grow_horizontal = Control.GROW_DIRECTION_BOTH
	g.grow_vertical = Control.GROW_DIRECTION_BEGIN
	g.offset_top = -10
	g.offset_bottom = -10
	var linha := TemaDaInterface.linha_de_comandos(comandos, 56.0 if Configuracoes.no_celular() else 34.0, 21)
	for t in linha.find_children("*", "TeclaDeSucata", true, false):
		(t as TeclaDeSucata).com_som = true
	# Pintado na tábua: sem contorno, só uma sombra curta.
	for r in linha.find_children("*", "Label", true, false):
		if not r.get_parent() is TeclaDeSucata:
			(r as Label).add_theme_constant_override("outline_size", 0)
			(r as Label).add_theme_color_override("font_shadow_color", Color(0.13, 0.07, 0.03))
			(r as Label).add_theme_constant_override("shadow_offset_x", 1)
			(r as Label).add_theme_constant_override("shadow_offset_y", 2)
	g.add_child(linha)
	return g


func escondida() -> bool:
	return _escondida


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if Configuracoes.usando_toque:
		return  # aqui a tábua não é lembrete, são os botões
	_parado += delta
	if _usou and not _escondida and _parado > 0.25:
		_mover(true)
	elif _escondida and _parado >= ESPERA_PARA_VOLTAR:
		_usou = false
		_mover(false)


func _input(evento: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if evento is InputEventMouseMotion:
		return
	if evento is InputEventJoypadMotion and absf((evento as InputEventJoypadMotion).axis_value) < 0.5:
		return
	_parado = 0.0
	if evento.is_pressed() or evento is InputEventJoypadMotion:
		_usou = true


func _mover(esconder: bool) -> void:
	_escondida = esconder
	var alvo := _altura + 30.0 if esconder else -10.0
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN if esconder else Tween.EASE_OUT)
	t.tween_property(self, "offset_top", alvo, 0.3)
	t.tween_property(self, "offset_bottom", alvo, 0.3)
