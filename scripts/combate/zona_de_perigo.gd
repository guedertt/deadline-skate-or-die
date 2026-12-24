class_name ZonaDePerigo
extends Node3D
## Área que fere o jogador enquanto ele estiver dentro e no chão: poça tóxica (chefes e
## cenário), fogo, chão eletrificado. Pular, grindar ou passar rápido por cima é a resposta.

@export var raio := 2.5
@export var dano_por_segundo := 12.0
## 0 = permanente.
@export var duracao := 0.0
@export_enum("toxico", "fogo", "eletrico") var tipo := "toxico"
## Altura acima da zona em que o jogador ainda é atingido.
@export var altura_efetiva := 0.9

var _tempo := 0.0
var _tique := 0.0
var _visual: MeshInstance3D
var _particulas: CPUParticles3D


func _ready() -> void:
	add_to_group(Constantes.GRUPO_PERIGOS)
	_visual = MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = raio
	disco.bottom_radius = raio
	disco.height = 0.04
	disco.radial_segments = 14
	disco.rings = 1
	_visual.mesh = disco
	_visual.position.y = 0.04
	_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	match tipo:
		"toxico":
			_visual.material_override = Materiais.liquido_toxico()
		"fogo":
			_visual.material_override = Materiais.translucido(Color(1.0, 0.35, 0.05, 0.35))
		"eletrico":
			_visual.material_override = Materiais.translucido(Color(0.4, 0.7, 1.0, 0.25))
	add_child(_visual)
	_particulas = CPUParticles3D.new()
	_particulas.amount = int(clampf(raio * 5.0, 6.0, 40.0))
	_particulas.lifetime = 0.9
	_particulas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_particulas.emission_box_extents = Vector3(raio * 0.7, 0.05, raio * 0.7)
	_particulas.direction = Vector3.UP
	_particulas.spread = 15.0
	_particulas.gravity = Vector3(0, 0.6, 0)
	_particulas.initial_velocity_min = 0.3
	_particulas.initial_velocity_max = 1.1
	var cores := {"toxico": Color(0.55, 1.0, 0.2), "fogo": Color(1.0, 0.45, 0.08), "eletrico": Color(0.55, 0.8, 1.0)}
	_particulas.color = cores.get(tipo, Color.WHITE)
	_particulas.mesh = Materiais.malha_particula(0.2, true)
	_particulas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_particulas)
	if duracao > 0.0:
		scale = Vector3(0.2, 1.0, 0.2)
		create_tween().tween_property(self, "scale", Vector3.ONE, 0.3)


func _physics_process(delta: float) -> void:
	_tempo += delta
	if duracao > 0.0 and _tempo >= duracao:
		sumir()
		return
	_tique -= delta
	if _tique > 0.0:
		return
	_tique = 0.25
	var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if jogador == null or not jogador.pode_agir():
		return
	var altura := jogador.global_position.y - global_position.y
	if altura > altura_efetiva or altura < -1.0:
		return
	if FuncoesAuxiliares.distancia_horizontal(jogador.global_position, global_position) > raio:
		return
	if jogador.no_skate and jogador.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		return
	# Respeita a invencibilidade pós-dano: na prática, um acerto a cada ~0,55 s.
	jogador.receber_dano(dano_por_segundo * 0.55, Vector3.INF)
	if tipo == "eletrico" and randf() < 0.5:
		EfeitosVisuais.raio_eletrico(global_position + Vector3(0, 0.1, 0), jogador.global_position + Vector3(0, 1, 0))


func sumir() -> void:
	set_physics_process(false)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3(0.05, 1.0, 0.05), 0.4)
	tween.tween_callback(queue_free)


## Cria uma zona temporária na árvore de efeitos.
static func criar(arvore: SceneTree, posicao: Vector3, novo_raio: float, dps: float, nova_duracao: float,
		novo_tipo: String = "toxico") -> ZonaDePerigo:
	var pai := EfeitosVisuais.container(arvore)
	if pai == null:
		return null
	var zona := ZonaDePerigo.new()
	zona.raio = novo_raio
	zona.dano_por_segundo = dps
	zona.duracao = nova_duracao
	zona.tipo = novo_tipo
	pai.add_child(zona)
	zona.global_position = posicao
	return zona
