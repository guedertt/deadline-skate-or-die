class_name FitaDeRastro
extends MeshInstance3D
## Rastro fino de fita que sai do nariz e da rabeta do shape. A cor e o jeito são da manobra (DadosDeMovimento).
## Fica parado no mundo (top_level) e some sozinho pouco depois de desligar.

const DURACAO := 0.3
const MEIA_LARGURA := 0.022
const PONTAS := [Vector3(0, 0, 0.42), Vector3(0, 0, -0.42)]
const MAXIMO := 40
## Jeitos de rastro (DadosDeMovimento.rastro): multiplicador da largura e desvio lateral.
const JEITOS := {"fio": 1.0, "grosso": 2.6, "duplo": 1.0, "pontilhado": 1.9, "onda": 1.5}

var ligada := false
var cor := Color.WHITE
var jeito := "fio"

var _fonte: Node3D
var _malha := ImmediateMesh.new()
## Cada ponto: [idade, ponta 0, ponta 1, cor, jeito, número].
var _pontos: Array = []
var _passo := 0


func _ready() -> void:
	_fonte = get_parent() as Node3D
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = _malha
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	var material := Materiais.translucido(Color(1, 1, 1, 0.999), false).duplicate() as StandardMaterial3D
	material.vertex_color_use_as_albedo = true
	material_override = material
	visible = false


## Cor e jeito próprios da manobra (nula = voo sem manobra).
func seguir(m: DadosDaManobra) -> void:
	cor = m.cor_propria if m else DadosDaManobra.COR_DA_FAMILIA[DadosDaManobra.Familia.OLLIE]
	jeito = m.rastro if m else "fio"


func limpar() -> void:
	_pontos.clear()
	visible = false


func _process(delta: float) -> void:
	if not ligada and _pontos.is_empty():
		return
	for ponto: Array in _pontos:
		ponto[0] += delta
	while not _pontos.is_empty() and float(_pontos[0][0]) > DURACAO:
		_pontos.pop_front()
	if ligada:
		var t := _fonte.global_transform
		_passo += 1
		_pontos.append([0.0, t * PONTAS[0], t * PONTAS[1], cor, jeito, _passo])
		if _pontos.size() > MAXIMO:
			_pontos.pop_front()
	_malha.clear_surfaces()
	visible = _pontos.size() >= 2
	if not visible:
		return
	for ponta in 2:
		_tira(ponta, 0.0)
		if String(_pontos[-1][4]) == "duplo":
			_tira(ponta, 0.09)


## Uma tira de uma ponta do shape, deslocada `ao_lado` metros.
func _tira(ponta: int, ao_lado: float) -> void:
	_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _pontos.size():
		var aqui: Vector3 = _pontos[i][1 + ponta]
		var antes: Vector3 = _pontos[maxi(i - 1, 0)][1 + ponta]
		var depois: Vector3 = _pontos[mini(i + 1, _pontos.size() - 1)][1 + ponta]
		var lado := (depois - antes).cross(Vector3(0.3, 1.0, 0.2)).normalized()
		var como: String = _pontos[i][4]
		var numero: int = _pontos[i][5]
		aqui += lado * (ao_lado + (0.05 * sin(numero * 1.3) if como == "onda" else 0.0))
		lado *= MEIA_LARGURA * float(JEITOS[como])
		if como == "pontilhado" and numero % 4 >= 2:
			lado *= 0.1
		var c: Color = _pontos[i][3]
		c.a = 0.9 * (1.0 - float(_pontos[i][0]) / DURACAO)
		_malha.surface_set_color(c)
		_malha.surface_add_vertex(aqui + lado)
		_malha.surface_set_color(c)
		_malha.surface_add_vertex(aqui - lado)
	_malha.surface_end()
