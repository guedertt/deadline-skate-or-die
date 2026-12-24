class_name Palco3D
extends SubViewportContainer
## Tela inteira em 3D com mundo próprio, atrás dos botões e textos (cortiça das conquistas, bancada da oficina,
## fliperama dos recordes). Só desenha: foco e clique ficam nos controles por cima. As contas usam a base 1280×720.

const BASE := Vector2(1280, 720)

var vista: SubViewport
var camera: Camera3D
var _tremor := 0.0
var _lugar_da_camera := Vector3.ZERO
## A vista em que o cenário de trás foi desligado por este palco.
var _vista_de_tras: Viewport


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	vista = SubViewport.new()
	vista.own_world_3d = true
	vista.msaa_3d = Viewport.MSAA_2X
	add_child(vista)
	camera = Camera3D.new()
	vista.add_child(camera)


## O palco cobre a tela inteira: o 3D de trás (a loja) deixa de ser desenhado enquanto ele estiver aberto.
func _enter_tree() -> void:
	var tras := get_viewport()
	if tras and not tras.disable_3d:
		tras.disable_3d = true
		_vista_de_tras = tras


func _exit_tree() -> void:
	if is_instance_valid(_vista_de_tras):
		_vista_de_tras.disable_3d = false
	_vista_de_tras = null


func ambiente(fundo: Color, claridade: Color, energia: float) -> void:
	var no := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = fundo
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = claridade
	env.ambient_light_energy = energia
	no.environment = env
	EstiloVisual.vestir_ambiente(env)
	vista.add_child(no)


func malha(m: MalhaLowPoly, pai: Node3D = null) -> MeshInstance3D:
	var no := m.instancia()
	if pai:
		pai.add_child(no)
	else:
		vista.add_child(no)
	return no


## Letra de giz ou pincel dentro da cena. `altura` em metros.
func letra(texto: String, altura: float, cor: Color, fonte: Font = null) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font = fonte if fonte else TemaDaInterface.fonte_marcador()
	l.font_size = 48
	l.outline_size = 0
	l.pixel_size = altura / 48.0
	l.modulate = cor
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return l


## Pedacinhos que voam e somem: poeira de martelada (cor de cortiça) ou faísca (cor de fogo).
func estilhacos(onde: Vector3, cor: Color, quantos: int, alcance: float, tamanho := 0.05) -> void:
	if Configuracoes.reduzir_efeitos:
		quantos = quantos / 3
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3.ONE * tamanho, Color.WHITE)
	var pedaco := m.construir(Materiais.brilhante(cor, 0.4))
	for i in quantos:
		var no := MeshInstance3D.new()
		no.mesh = pedaco
		no.position = onde
		vista.add_child(no)
		var rumo := Vector3(randf_range(-1, 1), randf_range(-0.2, 1.0), randf_range(0.1, 0.8)) * alcance * randf_range(0.5, 1.0)
		var tw := no.create_tween().set_parallel(true)
		var tempo := randf_range(0.3, 0.6)
		tw.tween_property(no, "position", onde + rumo + Vector3(0, -alcance * 0.4, 0), tempo).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(no, "scale", Vector3.ONE * 0.05, tempo).set_ease(Tween.EASE_IN)
		tw.tween_property(no, "rotation", Vector3(randf(), randf(), randf()) * 9.0, tempo)
		tw.chain().tween_callback(no.queue_free)


func tremer(forca: float) -> void:
	_tremor = 0.0 if Configuracoes.reduzir_efeitos else forca


func por_camera(lugar: Vector3) -> void:
	_lugar_da_camera = lugar
	camera.position = lugar


func _balancar_camera(delta: float) -> void:
	_tremor = move_toward(_tremor, 0.0, delta * 0.4)
	camera.position = _lugar_da_camera + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _tremor


## Onde um ponto da cena cai na tela, na base 1280×720 (não depende do tamanho da janela).
func na_tela(ponto: Vector3) -> Vector2:
	var p := Transform3D(camera.basis, _lugar_da_camera).affine_inverse() * ponto
	if camera.projection == Camera3D.PROJECTION_ORTHOGONAL:
		return BASE * 0.5 + Vector2(p.x, -p.y) * BASE.y / camera.size
	var f := BASE.y * 0.5 / tan(deg_to_rad(camera.fov) * 0.5)
	return BASE * 0.5 + Vector2(p.x, -p.y) / -p.z * f


func retangulo_de(caixa: AABB) -> Rect2:
	var r := Rect2(na_tela(caixa.position), Vector2.ZERO)
	for i in 8:
		r = r.expand(na_tela(caixa.get_endpoint(i)))
	return r


## Botão que não pinta nada: quem mostra a escolha é a cena 3D.
static func botao_invisivel(lugar: Rect2, nome: String) -> Button:
	var b := Button.new()
	b.name = nome
	b.position = lugar.position
	b.size = lugar.size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for estado: String in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	return b
