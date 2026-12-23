class_name RegrasDosInteriores
extends RefCounted
## Régua dos lugares fechados (pista.lugares): tem teto de verdade, ou o teto desabou e as peças estão lá para contar;
## e nada do cenário tampa o skatista na câmera do jogo. Olha os triângulos desenhados, não a colisão.

const PECAS_DO_DESABAMENTO := 8

## Triângulos (a, b, c em sequência) a até 14 m do lugar.
var _triangulos: PackedVector3Array = []
## O último triângulo que tapou (para a mensagem).
var ultimo: PackedVector3Array = []


func _init(pista: Node3D, centro: Vector3) -> void:
	var perto := AABB(centro - Vector3(14, 6, 14), Vector3(28, 20, 28))
	for m: MeshInstance3D in pista.find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree() or not m.mesh is ArrayMesh or not (m.global_transform * m.mesh.get_aabb()).intersects(perto):
			continue
		for s in m.mesh.get_surface_count():
			if (m.mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var listas := m.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = m.global_transform * (listas[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var indices = listas[Mesh.ARRAY_INDEX]
			var com_indice: bool = indices != null and not indices.is_empty()
			for i in range(0, (indices.size() if com_indice else v.size()) - 2, 3):
				var a := v[indices[i]] if com_indice else v[i]
				var b := v[indices[i + 1]] if com_indice else v[i + 1]
				var c := v[indices[i + 2]] if com_indice else v[i + 2]
				if perto.intersects(AABB(a, Vector3.ZERO).expand(b).expand(c).grow(0.01)):
					_triangulos.append_array([a, b, c])


## Há face desenhada entre os dois pontos?
func tapado(de: Vector3, ate: Vector3) -> bool:
	for i in range(0, _triangulos.size(), 3):
		if Geometry3D.segment_intersects_triangle(de, ate, _triangulos[i], _triangulos[i + 1], _triangulos[i + 2]) != null:
			ultimo = _triangulos.slice(i, i + 3)
			return true
	return false


## Cinco pontos do chão do lugar: "" se todos têm teto (ou se o teto dali desabou), senão o que falta.
func falta_teto(pista: ConstrutorDeCenario, lugar: Dictionary) -> String:
	var centro: Vector3 = lugar["centro"]
	for d: Array in pista.desabados:
		if (d[1] as Rect2).has_point(Vector2(centro.x, centro.z)) and int(d[2]) >= PECAS_DO_DESABAMENTO and centro.y < 4.0:
			return ""
	var meia: Vector2 = lugar["meia"]
	for q: Vector2 in [Vector2.ZERO, Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0.7, -0.7), Vector2(-0.7, -0.7)]:
		var p := centro + Vector3(q.x * meia.x, 0, q.y * meia.y).rotated(Vector3.UP, deg_to_rad(lugar["rotacao"]))
		if not tapado(p + Vector3(0, 1.6, 0), p + Vector3(0, 13.0, 0)):
			return "céu aberto em %s" % p
	return ""
