class_name GosmaNoChao
extends MultiMeshInstance3D
## As poças de gosma que os zumbis deixam: ficam alguns segundos no chão e encolhem. Todas num desenho só.

const MAXIMO := 48
const DURACAO := 6.5
const ENCOLHE := 1.6

static var _atual: GosmaNoChao

var _pocas: Array = []  # [transform, idade, raio]
var _proxima := 0


static func pingar(posicao: Vector3, cor: Color, raio: float) -> void:
	if not is_instance_valid(_atual) or not _atual.is_inside_tree():
		var pai := EfeitosVisuais.container(Engine.get_main_loop() as SceneTree)
		if pai == null:
			return
		_atual = GosmaNoChao.new()
		pai.add_child(_atual)
	_atual._por(posicao, cor, raio)


func _init() -> void:
	name = "GosmaNoChao"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var malha := MalhaLowPoly.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 63
	# Uma poça torta e três respingos.
	for parte: Array in [[Vector3.ZERO, 0.72, 10], [Vector3(0.95, 0, 0.2), 0.16, 6], [Vector3(-0.5, 0, 0.85), 0.2, 6], [Vector3(-0.35, 0, -0.95), 0.12, 5]]:
		var lados: int = parte[2]
		var pontos: Array[Vector3] = []
		for i in lados:
			var ang := TAU * i / lados
			pontos.append((parte[0] as Vector3) + Vector3(cos(ang), 0, sin(ang)) * float(parte[1]) * rng.randf_range(0.72, 1.25))
		for i in lados:
			malha.triangulo(parte[0], pontos[i], pontos[(i + 1) % lados], Color.WHITE)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.25
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = malha.construir(material)
	multimesh.instance_count = MAXIMO
	multimesh.visible_instance_count = 0
	# As poças andam pela fase inteira: sem recorte por caixa.
	custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 160, 800))


func _por(posicao: Vector3, cor: Color, raio: float) -> void:
	var consulta := PhysicsRayQueryParameters3D.create(posicao + Vector3(0, 0.3, 0), posicao - Vector3(0, 3.0, 0), Constantes.CAMADA_MUNDO)
	var chao := get_world_3d().direct_space_state.intersect_ray(consulta)
	if chao.is_empty():
		return
	var normal: Vector3 = chao["normal"]
	if normal.y < 0.5:
		return
	var lado := normal.cross(Vector3.FORWARD).normalized()
	var base := Basis(lado, normal, lado.cross(normal)).rotated(normal, randf() * TAU)
	var poca := [Transform3D(base, (chao["position"] as Vector3) + normal * (0.012 + 0.0006 * _proxima)), 0.0, raio]
	if _proxima < _pocas.size():
		_pocas[_proxima] = poca
	else:
		_pocas.append(poca)
	multimesh.visible_instance_count = _pocas.size()
	multimesh.set_instance_color(_proxima, cor.darkened(0.2))
	_proxima = (_proxima + 1) % MAXIMO
	set_process(true)


func _process(delta: float) -> void:
	var vivas := false
	for i in _pocas.size():
		var poca: Array = _pocas[i]
		if poca[1] > DURACAO:
			continue
		vivas = true
		poca[1] += delta
		var tamanho: float = poca[2] * smoothstep(0.0, 0.25, poca[1]) * (1.0 - smoothstep(DURACAO - ENCOLHE, DURACAO, poca[1]))
		var t: Transform3D = poca[0]
		multimesh.set_instance_transform(i, Transform3D(t.basis.scaled(Vector3.ONE * maxf(tamanho, 0.0001)), t.origin))
	set_process(vivas)
