class_name MesaDePausa
extends SubViewportContainer
## Fundo da pausa: uma MESA de madeira em 3D low-poly (renderizada em baixa resolução e ampliada
## sem filtro, cara de PS1), vista de cima, com a bagunça de quem faz zine: lata de spray,
## Glub Cola, fita VHS, caneca, lápis, rolamentos, fita crepe e uma luminária quente.
## A folha do zine (2D) fica "em cima" dela. A confirmação vira um POST-IT 3D que cai na mesa
## (a pergunta e os botões ficam por cima, em 2D).

## Câmera ortográfica: 10 m de altura na tela (72 px por metro na base 1280×720).
const TAMANHO_CAMERA := 10.0
const INCLINACAO := 70.0

var _vista: SubViewport
var _post_it: Node3D
var _titulo_post_it: Label3D


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stretch = true
	stretch_shrink = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vista = SubViewport.new()
	_vista.own_world_3d = true
	_vista.msaa_3d = Viewport.MSAA_DISABLED
	add_child(_vista)
	_montar()


func _montar() -> void:
	var raiz := Node3D.new()
	_vista.add_child(raiz)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = TAMANHO_CAMERA
	camera.rotation_degrees = Vector3(-INCLINACAO, 0, 0)
	camera.position = Vector3(0, 20.0 * sin(deg_to_rad(INCLINACAO)), 20.0 * cos(deg_to_rad(INCLINACAO)))
	raiz.add_child(camera)
	camera.make_current()
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.04, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.4, 0.55)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.environment = env
	raiz.add_child(ambiente)
	var luminaria := SpotLight3D.new()
	luminaria.light_color = Color(1.0, 0.78, 0.5)
	luminaria.light_energy = 6.0
	luminaria.spot_range = 30.0
	luminaria.spot_angle = 50.0
	luminaria.shadow_enabled = true
	luminaria.position = Vector3(-6, 9, -2)
	raiz.add_child(luminaria)
	luminaria.look_at(Vector3(0.5, 0, 0.5), Vector3.UP)
	var m := MalhaLowPoly.new()
	var dado := RandomNumberGenerator.new()
	dado.seed = 11
	# Tampo de madeira com tábuas.
	for i in 9:
		var z := -9.0 + i * 2.25
		var tom := Madeira3D.MADEIRA.darkened(0.3).lightened([0.0, 0.05, -0.03, 0.03, 0.0, 0.06, -0.02, 0.02, 0.04][i])
		Madeira3D.prancha(m, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, -0.56, z)), Vector3(34, 2.24, 1.0), tom, dado)
	# Esquerda: lata de spray deitada, Glub Cola em pé, lápis e rolo de fita crepe.
	m.cilindro(Vector3(-7.6, 0.45, -1.8), 0.45, 2.6, 10, Constantes.COR_ROSA, Vector3(0, 0, 90))
	m.cilindro(Vector3(-10.2, 0.45, -1.8), 0.45, 0.5, 10, Color(0.85, 0.85, 0.88), Vector3(0, 0, 90), 0.28)
	m.viga(Vector3(-8.2, 0.12, 2.6), Vector3(-6.7, 0.12, 4.4), Vector2(0.16, 0.16), Color(0.95, 0.75, 0.2))
	m.viga(Vector3(-6.7, 0.12, 4.4), Vector3(-6.5, 0.12, 4.65), Vector2(0.1, 0.1), Color(0.95, 0.8, 0.65))
	m.cilindro(Vector3(-7.4, 0, 1.0), 0.75, 0.42, 14, Color(0.9, 0.84, 0.62))
	m.cilindro(Vector3(-7.4, 0, 1.0), 0.45, 0.43, 14, Color(0.25, 0.17, 0.1))
	# Direita: fita VHS, caneca de café, rolamentos e um truck velho.
	m.caixa(Vector3(7.8, 0.15, -2.6), Vector3(2.4, 0.3, 1.4), Color(0.08, 0.08, 0.09), Vector3(0, -14, 0))
	m.caixa(Vector3(7.8, 0.31, -2.6), Vector3(1.5, 0.02, 0.8), Color(0.95, 0.94, 0.88), Vector3(0, -14, 0))
	m.cilindro(Vector3(7.4, 0, 1.6), 0.65, 1.0, 12, Color(0.85, 0.25, 0.2))
	m.cilindro(Vector3(7.4, 0.02, 1.6), 0.5, 1.0, 12, Color(0.18, 0.1, 0.06))
	m.caixa(Vector3(8.15, 0.5, 1.6), Vector3(0.18, 0.55, 0.2), Color(0.85, 0.25, 0.2))
	for p: Vector3 in [Vector3(8.6, 0, 3.6), Vector3(9.2, 0, 3.3), Vector3(8.9, 0, 4.1)]:
		m.cilindro(p, 0.28, 0.14, 10, Color(0.75, 0.76, 0.8))
		m.cilindro(p, 0.12, 0.15, 8, Color(0.15, 0.15, 0.17))
	m.caixa(Vector3(9.4, 0.2, -5.0), Vector3(2.0, 0.3, 0.5), Color(0.7, 0.72, 0.76), Vector3(0, 25, 0))
	m.cilindro(Vector3(8.5, 0.25, -5.4), 0.3, 0.3, 10, Color(0.95, 0.92, 0.85), Vector3(90, 25, 0))
	m.cilindro(Vector3(10.3, 0.25, -4.6), 0.3, 0.3, 10, Color(0.95, 0.92, 0.85), Vector3(90, 25, 0))
	# Embaixo e em cima: folhas soltas de zine e um adesivo.
	m.caixa(Vector3(-3.0, 0.01, 6.0), Vector3(5.0, 0.02, 3.6), Constantes.COR_PAPEL.darkened(0.1), Vector3(0, 8, 0))
	m.caixa(Vector3(4.6, 0.02, -6.2), Vector3(4.2, 0.02, 3.0), Color(0.95, 0.88, 0.5), Vector3(0, -12, 0))
	var mesa := MeshInstance3D.new()
	mesa.mesh = m.construir(Materiais.cenario())
	raiz.add_child(mesa)
	var lata := ModeloDeLatinha.criar(1.6)
	lata.position = Vector3(-8.6, 0.0, -4.4)
	raiz.add_child(lata)
	_montar_post_it(raiz)


## Post-it amarelo com o canto levantado e um pedaço de fita; o título vem escrito nele.
func _montar_post_it(raiz: Node3D) -> void:
	_post_it = Node3D.new()
	_post_it.visible = false
	raiz.add_child(_post_it)
	var m := MalhaLowPoly.new()
	var amarelo := Color(1.0, 0.9, 0.32)
	m.caixa(Vector3(0, 0.02, 0), Vector3(6.4, 0.03, 4.4), amarelo)
	m.caixa(Vector3(0, 0.035, -2.0), Vector3(6.4, 0.01, 0.4), amarelo.darkened(0.08))
	# Canto de baixo à direita levantando.
	m.quad(Vector3(2.4, 0.04, 2.2), Vector3(3.2, 0.04, 1.4), Vector3(3.0, 0.5, 2.0), Vector3(2.4, 0.04, 2.2), amarelo.lightened(0.15), Vector3(0.3, 1, 0.3))
	m.caixa(Vector3(0, 0.06, -2.15), Vector3(2.2, 0.02, 0.6), Color(0.92, 0.88, 0.7), Vector3(0, 4, 0))
	var folha := MeshInstance3D.new()
	folha.mesh = m.construir(Materiais.cenario())
	_post_it.add_child(folha)
	_titulo_post_it = Label3D.new()
	_titulo_post_it.text = "CERTEZA?"
	_titulo_post_it.font = TemaDaInterface.fonte_pixo()
	_titulo_post_it.font_size = 160
	_titulo_post_it.pixel_size = 0.0042
	_titulo_post_it.modulate = Constantes.COR_PRETO
	_titulo_post_it.outline_size = 0
	_titulo_post_it.shaded = false
	_titulo_post_it.rotation_degrees = Vector3(-90, 0, 0)
	_titulo_post_it.position = Vector3(0, 0.06, -1.35)
	_post_it.add_child(_titulo_post_it)


## Mostra (cai girando na mesa) ou esconde o post-it de confirmação.
func mostrar_post_it(visivel: bool, titulo := "CERTEZA?") -> void:
	_post_it.visible = visivel
	if not visivel:
		return
	_titulo_post_it.text = titulo
	_post_it.position = Vector3(0, 3.0, -0.6)
	_post_it.rotation_degrees = Vector3(0, 14, 0)
	_post_it.scale = Vector3.ONE * 1.15
	var tween := _post_it.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_post_it, "position", Vector3(0, 0.0, 0.2), 0.22)
	tween.tween_property(_post_it, "rotation_degrees", Vector3(0, -3, 0), 0.26)
	tween.tween_property(_post_it, "scale", Vector3.ONE, 0.22)
