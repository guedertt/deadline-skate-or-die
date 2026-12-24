class_name ContornoDoCorpo
## Traço preto em volta do boneco, como desenho animado (`aparencia.contorno` = grossura em metros). É a mesma malha
## um pouco inflada e virada do avesso: usa o esqueleto e a pele do corpo, então acompanha qualquer pose.

const COR := Color(0.03, 0.025, 0.04)

static var _material: StandardMaterial3D


static func prender(modelo: ModeloHumanoide, grossura: float) -> MeshInstance3D:
	var corpo := modelo.malhas[0] as MeshInstance3D
	var traco := MeshInstance3D.new()
	traco.name = "Contorno"
	traco.mesh = _inflar(corpo.mesh as ArrayMesh, grossura)
	traco.skin = corpo.skin
	traco.material_override = _preto()
	traco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	corpo.get_parent().add_child(traco)
	traco.skeleton = traco.get_path_to(modelo.esqueleto)
	return traco


static func _preto() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.albedo_color = COR
		_material.cull_mode = BaseMaterial3D.CULL_FRONT
	return _material


## Cada ponto anda pela média das faces que se encontram nele: nenhum canto se abre. Guardado na própria malha.
static func _inflar(malha: ArrayMesh, grossura: float) -> ArrayMesh:
	if malha.has_meta("contorno"):
		return malha.get_meta("contorno")
	var arrays := malha.surface_get_arrays(0)
	var pontos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normais: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var soma := {}
	for i in pontos.size():
		var chave := Vector3i((pontos[i] * 2000.0).round())
		soma[chave] = (soma.get(chave, Vector3.ZERO) as Vector3) + normais[i]
	for i in pontos.size():
		var fora: Vector3 = soma[Vector3i((pontos[i] * 2000.0).round())]
		pontos[i] += (fora.normalized() if fora.length() > 0.01 else normais[i]) * grossura
	var novos := []
	novos.resize(Mesh.ARRAY_MAX)
	novos[Mesh.ARRAY_VERTEX] = pontos
	novos[Mesh.ARRAY_NORMAL] = normais
	novos[Mesh.ARRAY_BONES] = arrays[Mesh.ARRAY_BONES]
	novos[Mesh.ARRAY_WEIGHTS] = arrays[Mesh.ARRAY_WEIGHTS]
	var nova := ArrayMesh.new()
	nova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, novos)
	malha.set_meta("contorno", nova)
	return nova
