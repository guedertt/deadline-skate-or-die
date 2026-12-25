class_name MiniaturaDeEstilo
extends TextureRect
## Um pedaço de rua ao vivo num estilo só (Lo-fi, PS1 ou Bonito), seja qual for o que está em uso no jogo. Os
## materiais são cópias com o shader do estilo; nada aqui mexe nos compartilhados.

const TAMANHO := Vector2(262, 138)

var estilo := EstiloVisual.PS1
var _vista: SubViewport
var _boneco: BonecoNoSkate
var _tempo := 0.0


static func criar(qual: int) -> MiniaturaDeEstilo:
	var m := MiniaturaDeEstilo.new()
	m.estilo = qual
	return m


func _init() -> void:
	name = "Miniatura"
	custom_minimum_size = TAMANHO
	size = TAMANHO
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if estilo == EstiloVisual.LOFI else CanvasItem.TEXTURE_FILTER_LINEAR
	_vista = SubViewport.new()
	# O dobro do tamanho na tela, para a textura do Bonito não borrar; o Lo-fi é pequeno de propósito.
	_vista.size = Vector2i(TAMANHO / 3.0) if estilo == EstiloVisual.LOFI else Vector2i(TAMANHO * 2.0)
	_vista.own_world_3d = true
	_vista.msaa_3d = Viewport.MSAA_4X if estilo == EstiloVisual.BONITO else Viewport.MSAA_DISABLED
	_vista.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_vista)
	texture = _vista.get_texture()
	var mundo := Node3D.new()
	_vista.add_child(mundo)
	montar_rua(mundo)
	_boneco = BonecoNoSkate.new()
	mundo.add_child(_boneco)
	var dados := BancoDeDados.personagem(StringName(Salvamento._personagem_em_jogo()))
	_boneco.montar(dados.aparencia_completa(), dados.ajuste_postura, ConstrutorDeSkate.pecas_equipadas())
	_boneco.position = Vector3(-0.5, 0, 0)
	var camera := Camera3D.new()
	camera.fov = 36.0
	mundo.add_child(camera)
	camera.look_at_from_position(Vector3(0.9, 1.35, 3.6), Vector3(0.3, 0.98, 0))
	camera.current = true
	_ambiente(mundo)
	vestir(mundo, estilo == EstiloVisual.BONITO)
	# Antes do primeiro quadro a textura é lixo de memória (no celular ele demora): só aparece pronta.
	self_modulate.a = 0.0
	for i in 3:
		await RenderingServer.frame_post_draw
	self_modulate.a = 1.0


## Calçada, muro, poça de gosma, caixote e um zumbi parado: um pouco de cada material.
static func montar_rua(mundo: Node3D) -> void:
	var m := MalhaLowPoly.new()
	m.material = ConstrutorDeCenario.MAT_CALCADA
	m.caixa(Vector3(0, -0.1, 0), Vector3(9, 0.2, 5), Color(0.72, 0.68, 0.64))
	m.material = ConstrutorDeCenario.MAT_TIJOLO
	m.caixa(Vector3(0, 1.4, -1.9), Vector3(9, 3.2, 0.3), Color(0.62, 0.3, 0.24))
	m.material = ConstrutorDeCenario.MAT_MADEIRA
	m.caixa(Vector3(1.9, 0.4, -0.9), Vector3(0.8, 0.8, 0.8), Color(0.75, 0.52, 0.3), Vector3(0, 22, 0))
	mundo.add_child(m.instancia(Materiais.cenario()))
	var gosma := MeshInstance3D.new()
	var disco := PlaneMesh.new()
	disco.size = Vector2(1.5, 1.0)
	disco.material = Materiais.liquido_toxico()
	gosma.mesh = disco
	gosma.position = Vector3(1.0, 0.02, 0.75)
	gosma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mundo.add_child(gosma)
	var zumbi := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(BancoDeDados.inimigo(&"comum"), false, 1), true, true)
	mundo.add_child(zumbi)
	zumbi.position = Vector3(1.05, 0, -0.35)
	zumbi.rotation.y = -0.5
	zumbi.tocar(&"zumbi_andar")


func _ambiente(mundo: Node3D) -> void:
	var bonito := estilo == EstiloVisual.BONITO
	var no := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.3, 0.2, 0.34)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.66, 0.58, 0.76)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.ssao_enabled = bonito
	env.ssao_intensity = 2.6
	no.environment = env
	mundo.add_child(no)
	var sol := DirectionalLight3D.new()
	sol.light_color = Color(1.0, 0.8, 0.58)
	sol.light_energy = 1.35
	sol.rotation_degrees = Vector3(-42, 38, 0)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 12.0
	mundo.add_child(sol)


## Troca os materiais que mudam de estilo por cópias com o shader pedido.
static func vestir(no: Node, bonito: bool) -> void:
	var feitos := {}
	for filho in no.find_children("*", "MeshInstance3D", true, false):
		var malha := filho as MeshInstance3D
		if malha.material_override:
			malha.material_override = _copia(malha.material_override, bonito, feitos)
			continue
		if malha.mesh == null:
			continue
		for i in malha.mesh.get_surface_count():
			malha.set_surface_override_material(i, _copia(malha.get_active_material(i), bonito, feitos))


static func _copia(material: Material, bonito: bool, feitos: Dictionary) -> Material:
	var nome := EstiloVisual.nome_do_shader(material)
	if nome == "":
		return material
	if not feitos.has(material):
		var copia := material.duplicate() as ShaderMaterial
		copia.shader = EstiloVisual.shader_avulso(nome, bonito)
		if nome == "ps1" and copia.get_shader_parameter("usar_atlas") == true:
			EstiloVisual.vestir_material(copia, bonito)
		feitos[material] = copia
	return feitos[material]


func _process(delta: float) -> void:
	if _boneco and is_visible_in_tree():
		_tempo += delta
		_boneco.rotation.y = -0.5 + sin(_tempo * 0.7) * 0.55
