class_name FotoDaPeca
extends SubViewport
## Fotografa peças do skate (lista da Garagem) e objetos soltos (conquistas, recompensas, placar) em 3D: monta, tira
## uma foto e guarda. Uma por vez, então nem quarenta shapes pesam na tela. Em headless não há foto (a lista usa o desenho de reserva).

signal pronta(id: String, foto: Texture2D)

const TAMANHO := Vector2i(176, 104)
## Quanto a peça tomba para quem olha e quanto gira em pé (graus). O shape mostra a estampa; a lixa, o tampo.
const LADO := {"deck": Vector2(-68, 90), "lixa": Vector2(68, 90), "trucks": Vector2(24, 38), "rodas": Vector2(12, 52), "rolamentos": Vector2(12, 40)}

static var _fotos := {}

## Cada pedido: {id, montar (devolve o Node3D), giro (Vector2, graus)}.
var _fila: Array[Dictionary] = []
var _esperando := 0
var _eixo: Node3D
var _camera: Camera3D


func _init() -> void:
	name = "FotoDaPeca"
	size = TAMANHO
	own_world_3d = true
	transparent_bg = true
	gui_disable_input = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED


func _ready() -> void:
	add_child(luzes())
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.position = Vector3(0, 0, 4)
	add_child(_camera)
	_eixo = Node3D.new()
	add_child(_eixo)


## Luz neutra para peça solta (também usada pela tela da peça nova).
static func luzes() -> Node3D:
	var raiz := Node3D.new()
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.84, 0.9)
	env.ambient_light_energy = 0.85
	ambiente.environment = env
	raiz.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-38, 28, 0)
	luz.light_color = Color(1.0, 0.95, 0.86)
	raiz.add_child(luz)
	return raiz


static func guardada(id: String) -> Texture2D:
	return _fotos.get(id)


func pedir(peca: DadosDoComponente) -> void:
	pedir_objeto(String(peca.id), PecasDoSkate.construir.bind(peca.tipo, String(peca.id), {}), LADO[peca.tipo])


## Qualquer coisa em 3D: `montar` só é chamada na vez dela. `recorte` enquadra só um pedaço (o busto de alguém).
func pedir_objeto(id: String, montar: Callable, giro := Vector2(12, 24), recorte := AABB()) -> void:
	if DisplayServer.get_name() == "headless" or _fotos.has(id) or _fila.any(func(p: Dictionary) -> bool: return p.id == id):
		return
	_fila.append({"id": id, "montar": montar, "giro": giro, "recorte": recorte})


## Quem saiu da vista não precisa mais de foto.
func esvaziar() -> void:
	if not _fila.is_empty():
		_fila = _fila.slice(0, 1) if _esperando > 0 else [] as Array[Dictionary]


func _process(_delta: float) -> void:
	if _fila.is_empty():
		return
	if _esperando == 0:
		_montar(_fila[0])
		render_target_update_mode = SubViewport.UPDATE_ONCE
		_esperando = 1
		return
	_esperando += 1
	if _esperando < 4:
		return
	var pedido: Dictionary = _fila.pop_front()
	_esperando = 0
	var foto := ImageTexture.create_from_image(get_texture().get_image())
	_fotos[pedido.id] = foto
	pronta.emit(pedido.id, foto)


func _montar(pedido: Dictionary) -> void:
	for filho in _eixo.get_children():
		_eixo.remove_child(filho)
		filho.queue_free()
	var modelo := Node3D.new()
	modelo.add_child(pedido.montar.call())
	var recorte: AABB = pedido.recorte
	var caixa := recorte if recorte.has_volume() else PecasDoSkate.caixa_envolvente(modelo)
	modelo.position = -caixa.get_center()
	_eixo.add_child(modelo)
	var lado: Vector2 = pedido.giro
	_eixo.basis = Basis(Vector3.RIGHT, deg_to_rad(lado.x)) * Basis(Vector3.UP, deg_to_rad(lado.y))
	var maior := maxf(caixa.size.x, maxf(caixa.size.y, caixa.size.z))
	_camera.size = maxf(maior * size.y / size.x * 1.045, minf(caixa.size.x, maior)) * 1.06
