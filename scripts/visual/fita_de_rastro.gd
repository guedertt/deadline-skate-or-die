class_name FitaDeRastro
extends MeshInstance3D
## Rastro fino de fita que sai do nariz e da rabeta do shape. A cor diz a família da manobra.
## Fica parado no mundo (top_level) e some sozinho pouco depois de desligar.

const DURACAO := 0.3
const MEIA_LARGURA := 0.022
const PONTAS := [Vector3(0, 0, 0.42), Vector3(0, 0, -0.42)]
const MAXIMO := 40

var ligada := false
var cor := Color.WHITE

var _fonte: Node3D
var _malha := ImmediateMesh.new()
## Cada ponto: [idade, ponta 0, ponta 1, cor].
var _pontos: Array = []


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
		_pontos.append([0.0, t * PONTAS[0], t * PONTAS[1], cor])
		if _pontos.size() > MAXIMO:
			_pontos.pop_front()
	_malha.clear_surfaces()
	visible = _pontos.size() >= 2
	if not visible:
		return
	for ponta in 2:
		_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in _pontos.size():
			var aqui: Vector3 = _pontos[i][1 + ponta]
			var antes: Vector3 = _pontos[maxi(i - 1, 0)][1 + ponta]
			var depois: Vector3 = _pontos[mini(i + 1, _pontos.size() - 1)][1 + ponta]
			var lado := (depois - antes).cross(Vector3(0.3, 1.0, 0.2)).normalized() * MEIA_LARGURA
			var c: Color = _pontos[i][3]
			c.a = 0.9 * (1.0 - float(_pontos[i][0]) / DURACAO)
			_malha.surface_set_color(c)
			_malha.surface_add_vertex(aqui + lado)
			_malha.surface_set_color(c)
			_malha.surface_add_vertex(aqui - lado)
		_malha.surface_end()
