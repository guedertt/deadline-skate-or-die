class_name ProjetilInimigo
extends Node3D
## Projétil de zumbi ou chefe (cusparada ácida, destroço). Reaproveitado por pool.
## Colide com o cenário por raycast e com o jogador por distância.

var ativo := false
var velocidade := Vector3.ZERO
var dano := 10.0
var alcance_restante := 20.0
var gravidade := 2.0
var raio_impacto := 0.0
var gerenciador: Node
var _visual: MeshInstance3D
var _rastro: CPUParticles3D
var _cor := Color.GREEN


func _init() -> void:
	_visual = MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.22
	esfera.height = 0.44
	esfera.radial_segments = 6
	esfera.rings = 3
	_visual.mesh = esfera
	_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_visual)
	_rastro = CPUParticles3D.new()
	_rastro.amount = 12
	_rastro.lifetime = 0.3
	_rastro.local_coords = false
	_rastro.gravity = Vector3(0, -3, 0)
	_rastro.initial_velocity_min = 0.0
	_rastro.initial_velocity_max = 0.5
	_rastro.mesh = Materiais.malha_particula(0.18, true)
	_rastro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rastro)


func disparar(origem: Vector3, direcao: Vector3, rapidez: float, novo_dano: float, alcance: float, cor: Color,
		nova_gravidade: float = 2.0, novo_raio: float = 0.0, tamanho: float = 1.0) -> void:
	global_position = origem
	velocidade = direcao.normalized() * rapidez
	dano = novo_dano
	alcance_restante = alcance
	gravidade = nova_gravidade
	raio_impacto = novo_raio
	ativo = true
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	scale = Vector3.ONE * tamanho
	if cor != _cor or _visual.material_override == null:
		_cor = cor
		_visual.material_override = Materiais.brilhante(cor, 2.0)
		_rastro.color = cor
	_rastro.emitting = true


func desativar() -> void:
	ativo = false
	visible = false
	_rastro.emitting = false
	process_mode = Node.PROCESS_MODE_DISABLED


func _physics_process(delta: float) -> void:
	if not ativo:
		return
	velocidade.y -= gravidade * delta
	var de := global_position
	var ate := de + velocidade * delta
	alcance_restante -= velocidade.length() * delta
	var espaco := get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(de, ate, Constantes.CAMADA_MUNDO | Constantes.CAMADA_ARENA)
	var resultado := espaco.intersect_ray(consulta)
	if not resultado.is_empty():
		_impacto(resultado["position"])
		return
	global_position = ate
	var jogador: Jogador = gerenciador.jogador if gerenciador else null
	if jogador and jogador.pode_agir():
		var centro := jogador.global_position + Vector3(0, 0.9, 0)
		if centro.distance_to(ate) < 0.8 * scale.x + 0.2:
			jogador.receber_dano(dano, de)
			_impacto(ate, false)
			return
	if alcance_restante <= 0.0 or ate.y < -10.0:
		_impacto(ate)


func _impacto(posicao: Vector3, ferir_area: bool = true) -> void:
	EfeitosVisuais.particulas(posicao, _cor, 10, 4.0, 0.16, 0.5, 9.0)
	if raio_impacto > 0.0:
		EfeitosVisuais.onda_de_impacto(posicao, raio_impacto, _cor, 0.3, 1.2)
		if ferir_area:
			SistemaDeDano.ferir_jogador_em_area(get_tree(), posicao, raio_impacto, dano, 2.5)
		Audio.tocar_em("impacto_forte", posicao, -6.0)
	if gerenciador:
		gerenciador.devolver_projetil(self)
	else:
		desativar()
