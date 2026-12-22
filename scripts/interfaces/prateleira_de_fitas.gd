class_name PrateleiraDeFitas
extends Control
## Categorias da lista de golpes como FITAS VHS empilhadas numa prateleira 3D (low-poly, cara de
## PS1): cada fita tem a lombada com a etiqueta escrita à mão e a cor da categoria. A fita
## escolhida desliza para fora da pilha e a etiqueta acende.
##
## Por cima do 3D há um botão invisível por fita (mesma altura na tela, câmera ortográfica), que
## recebe foco do teclado/controle e clique do mouse — então a navegação é a mesma de botões.

signal escolhida(id: String)

const ALTURA_FITA := 0.62
const LARGURA_FITA := 3.6
const FUNDO_FITA := 2.0
const CORES := [Color(0.95, 0.3, 0.25), Color(0.25, 0.6, 0.95), Color(0.98, 0.78, 0.2), Color(0.62, 0.95, 0.2),
	Color(0.85, 0.45, 0.95), Color(0.3, 0.9, 0.8)]

## [id, nome] de cada fita, de cima para baixo.
var categorias: Array = []
var botoes: Dictionary = {}
var _fitas: Dictionary = {}
var _etiquetas: Dictionary = {}
var _selecionada := ""
var _vista: SubViewport


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var altura := categorias.size() * 66.0 + 30.0
	custom_minimum_size = Vector2(250, altura)
	var moldura := SubViewportContainer.new()
	moldura.stretch = true
	moldura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(moldura)
	_vista = SubViewport.new()
	_vista.transparent_bg = true
	_vista.own_world_3d = true
	_vista.msaa_3d = Viewport.MSAA_DISABLED
	moldura.add_child(_vista)
	_montar_cena(altura)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.offset_top = 15
	coluna.offset_bottom = -15
	coluna.add_theme_constant_override("separation", 0)
	add_child(coluna)
	for i in categorias.size():
		var id: String = categorias[i][0]
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.tooltip_text = String(categorias[i][1])
		var vazio := StyleBoxEmpty.new()
		for estado in ["normal", "hover", "focus", "pressed", "hover_pressed", "disabled"]:
			b.add_theme_stylebox_override(estado, vazio)
		b.pressed.connect(_escolher.bind(id, true))
		b.focus_entered.connect(_escolher.bind(id, false))
		b.mouse_entered.connect(b.grab_focus)
		coluna.add_child(b)
		botoes[id] = b


func _montar_cena(altura_px: float) -> void:
	var raiz := Node3D.new()
	_vista.add_child(raiz)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	# A pilha ocupa a altura da moldura: uma fita a cada 66 px.
	camera.size = altura_px / 66.0 * ALTURA_FITA * 1.0
	camera.position = Vector3(0.35, 0, 8)
	raiz.add_child(camera)
	camera.make_current()
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.5, 0.6)
	env.ambient_light_energy = 0.8
	ambiente.environment = env
	raiz.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-35, -30, 0)
	luz.light_energy = 1.2
	luz.light_color = Color(1.0, 0.9, 0.75)
	raiz.add_child(luz)
	var n := categorias.size()
	var topo := (n - 1) * 0.5 * ALTURA_FITA
	# Prateleira de compensado (tábua embaixo e lateral).
	var tabua := MalhaLowPoly.new()
	var base_y := topo - (n - 1) * ALTURA_FITA - ALTURA_FITA * 0.5
	tabua.caixa(Vector3(0.2, base_y - 0.08, -0.4), Vector3(LARGURA_FITA + 1.2, 0.16, FUNDO_FITA + 1.0), Color(0.62, 0.45, 0.28))
	tabua.caixa(Vector3(-LARGURA_FITA * 0.5 - 0.5, base_y + n * ALTURA_FITA * 0.5, -0.4), Vector3(0.16, n * ALTURA_FITA + 0.3, FUNDO_FITA + 1.0),
		Color(0.55, 0.4, 0.25))
	var instancia := MeshInstance3D.new()
	instancia.mesh = tabua.construir(Materiais.cenario())
	raiz.add_child(instancia)
	for i in n:
		var id: String = categorias[i][0]
		var fita := Node3D.new()
		fita.position = Vector3(0, topo - i * ALTURA_FITA, -0.6 + (i % 2) * 0.08)
		fita.rotation_degrees = Vector3(0, [-2.0, 1.5, -1.0, 2.5, -1.8, 1.0][i % 6], 0)
		raiz.add_child(fita)
		var m := MalhaLowPoly.new()
		var cor: Color = CORES[i % CORES.size()]
		# Caixinha preta da fita, com a janelinha e os carretéis aparecendo na lombada.
		m.caixa(Vector3.ZERO, Vector3(LARGURA_FITA, ALTURA_FITA - 0.06, FUNDO_FITA), Color(0.08, 0.08, 0.09))
		m.caixa(Vector3(0, 0, FUNDO_FITA * 0.5 + 0.005), Vector3(LARGURA_FITA - 0.3, ALTURA_FITA - 0.2, 0.01), Color(0.95, 0.94, 0.88))
		m.caixa(Vector3(-LARGURA_FITA * 0.5 + 0.28, 0, FUNDO_FITA * 0.5 + 0.012), Vector3(0.32, ALTURA_FITA - 0.2, 0.01), cor)
		m.caixa(Vector3(LARGURA_FITA * 0.5 - 0.2, 0, FUNDO_FITA * 0.5 + 0.012), Vector3(0.16, ALTURA_FITA - 0.2, 0.01), cor.darkened(0.3))
		var corpo := MeshInstance3D.new()
		corpo.mesh = m.construir(Materiais.cenario())
		fita.add_child(corpo)
		var etiqueta := Label3D.new()
		etiqueta.text = String(categorias[i][1])
		etiqueta.font = TemaDaInterface.fonte_marcador()
		etiqueta.font_size = 44
		etiqueta.pixel_size = 0.0062
		etiqueta.modulate = Constantes.COR_PRETO
		etiqueta.outline_size = 0
		etiqueta.position = Vector3(0.12, 0, FUNDO_FITA * 0.5 + 0.03)
		etiqueta.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		etiqueta.shaded = false
		fita.add_child(etiqueta)
		_fitas[id] = fita
		_etiquetas[id] = etiqueta


func _escolher(id: String, clicou: bool) -> void:
	selecionar(id)
	if clicou:
		Audio.tocar("clique", -6.0)
	escolhida.emit(id)


## Puxa a fita escolhida para fora da pilha (as outras voltam).
func selecionar(id: String) -> void:
	if _selecionada == id:
		return
	_selecionada = id
	Audio.tocar("selecionar", -14.0, 0.05)
	for chave in _fitas:
		var fita: Node3D = _fitas[chave]
		var escolhida_agora: bool = chave == id
		var tween := fita.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(fita, "position:x", 0.55 if escolhida_agora else 0.0, 0.22)
		tween.tween_property(fita, "position:z", 0.5 if escolhida_agora else -0.6, 0.22)
		var etiqueta: Label3D = _etiquetas[chave]
		etiqueta.modulate = Constantes.COR_PRETO if not escolhida_agora else Color(0.75, 0.05, 0.25)
