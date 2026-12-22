class_name EfeitosDoCorrimao
extends Node3D
## O que se vê no corrimão além do boneco: luz e faíscas que crescem com a carga (mais fortes do lado
## para onde o corpo pende) e a setinha nos pés que confirma o toque: verde = perfeito, amarela =
## ainda dá. A seta encolhe com a janela.

var jogador: Jogador
var _luz: OmniLight3D
var _seta: MeshInstance3D
var _material: StandardMaterial3D
var _tempo := 0.0


func _ready() -> void:
	top_level = true
	_luz = OmniLight3D.new()
	_luz.omni_range = 5.0
	_luz.shadow_enabled = false
	_luz.visible = false
	add_child(_luz)
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.no_depth_test = true
	_material.vertex_color_use_as_albedo = true
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.render_priority = 12
	_seta = MeshInstance3D.new()
	_seta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_seta.mesh = _malha_da_seta()
	_seta.material_override = _material
	_seta.visible = false
	add_child(_seta)


## Seta grossa apontando para +X, com contorno preto.
static func _malha_da_seta() -> ArrayMesh:
	var forma := [Vector2(-0.2, 0.09), Vector2(0.02, 0.09), Vector2(0.02, 0.2), Vector2(0.26, 0.0), Vector2(0.02, -0.2), Vector2(0.02, -0.09), Vector2(-0.2, -0.09)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for camada in 2:
		var cor := Color.BLACK if camada == 0 else Color.WHITE
		var pontos := PackedVector2Array()
		for p: Vector2 in forma:
			pontos.append(p)
		if camada == 0:
			pontos = Geometry2D.offset_polygon(pontos, 0.045)[0]
		for i in Geometry2D.triangulate_polygon(pontos):
			st.set_color(cor)
			st.add_vertex(Vector3(pontos[i].x, pontos[i].y, 0.01 * camada))
	return st.commit()


func _process(delta: float) -> void:
	_tempo += delta
	var corrimao := jogador.corrimao
	var ativo := corrimao.no_trilho() and jogador.pode_agir()
	_luz.visible = ativo
	_seta.visible = ativo and corrimao.equilibrio.pendendo != 0
	if not ativo:
		return
	var carga := corrimao.carga
	var pes := jogador.global_position + Vector3(0, 0.12, 0)
	var quente := Color(1.0, 0.62, 0.2).lerp(Color(0.7, 0.92, 1.0), carga)
	_luz.global_position = pes + Vector3(0, 0.3, 0)
	_luz.light_color = quente
	_luz.light_energy = lerpf(0.5, 3.2, carga) * (0.85 + 0.15 * sin(_tempo * 37.0))
	var frente := FuncoesAuxiliares.achatar(jogador.velocity).normalized()
	if randf() < lerpf(0.35, 1.0, carga) * minf(delta * 60.0, 1.0):
		var lado := frente.cross(Vector3.UP) * corrimao.inclinacao * 0.28
		EfeitosVisuais.faiscas(pes + lado, quente, int(lerpf(2.0, 6.0, carga)) + (3 if absf(corrimao.inclinacao) > 0.3 else 0))
	if _seta.visible:
		var camera := get_viewport().get_camera_3d()
		if camera == null:
			return
		var e := corrimao.equilibrio
		var para := float(-e.pendendo)
		var resta := clampf(e.restante / maxf(e.janela, 0.01), 0.0, 1.0)
		var tamanho := lerpf(0.75, 1.25, resta)
		_seta.global_transform = Transform3D(camera.global_basis.orthonormalized() * Basis.from_scale(Vector3(para * tamanho, tamanho, 1.0)),
			pes + camera.global_basis.x * para * 0.85)
		_material.albedo_color = Constantes.COR_VERDE_ACIDO if e.no_ponto() else Constantes.COR_AMARELO
