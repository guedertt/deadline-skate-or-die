class_name ArenaDoChefe
extends Node3D
## Quando o chefe da fase aparece, uma barricada de sucata sobe do chão num círculo em volta
## do jogador e do chefe: alambrado com arame farpado, pneus, tambores pegando fogo e carcaças
## de carro. Ninguém entra nem sai (paredes sólidas) até o chefe cair; então tudo afunda.

const ALTURA := 3.2
const SUBIDA := 1.4

var centro := Vector3.ZERO
var raio := 22.0
var _visual: Node3D
var _corpo: StaticBody3D
var _tempo := 0.0
var _descendo := false


## Monta a arena entre o jogador e o chefe (os dois ficam dentro, com folga).
func montar(jogador_pos: Vector3, chefe_pos: Vector3) -> void:
	add_to_group(Constantes.GRUPO_ARENA)
	centro = Vector3((jogador_pos.x + chefe_pos.x) * 0.5, minf(jogador_pos.y, chefe_pos.y), (jogador_pos.z + chefe_pos.z) * 0.5)
	raio = clampf(FuncoesAuxiliares.distancia_horizontal(jogador_pos, chefe_pos) * 0.5 + 11.0, 18.0, 30.0)
	global_position = Vector3(centro.x, centro.y - 0.2, centro.z)
	var segmentos := int(TAU * raio / 3.0)
	var m := MalhaLowPoly.new()
	var metal := Color(0.42, 0.44, 0.46)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(centro.x * 13.0 + centro.z * 7.0)
	_corpo = StaticBody3D.new()
	_corpo.collision_layer = Constantes.CAMADA_MUNDO
	_corpo.collision_mask = 0
	for i in segmentos:
		var a0 := TAU * i / segmentos
		var a1 := TAU * (i + 1) / segmentos
		var p0 := Vector3(cos(a0), 0, sin(a0)) * raio
		var p1 := Vector3(cos(a1), 0, sin(a1)) * raio
		var meio := (p0 + p1) * 0.5
		# Alambrado: postes, travessas, tela e arame farpado em cima.
		m.cilindro(p0, 0.07, ALTURA, 5, metal)
		m.viga(p0 + Vector3(0, ALTURA, 0), p1 + Vector3(0, ALTURA, 0), Vector2(0.05, 0.05), metal)
		m.viga(p0 + Vector3(0, 0.15, 0), p1 + Vector3(0, 0.15, 0), Vector2(0.05, 0.05), metal)
		for k in 7:
			var p := p0.lerp(p1, (k + 0.5) / 7.0)
			m.viga(p + Vector3(0, 0.15, 0), p + Vector3(0, ALTURA, 0), Vector2(0.015, 0.015), metal.darkened(0.25))
		for k in 3:
			var q0 := p0.lerp(p1, k / 3.0) + Vector3(0, ALTURA + 0.15 + (k % 2) * 0.1, 0)
			var q1 := p0.lerp(p1, (k + 1) / 3.0) + Vector3(0, ALTURA + 0.15 + ((k + 1) % 2) * 0.1, 0)
			m.viga(q0, q1, Vector2(0.025, 0.025), Color(0.25, 0.22, 0.2))
		# Sucata na frente da cerca (do lado de dentro), alternando.
		var dentro := meio * (1.0 - 0.9 / raio)
		match rng.randi() % 5:
			0:
				for k in 3:
					m.cilindro(dentro + Vector3(0, k * 0.26, 0), 0.42, 0.25, 8, Color(0.1, 0.1, 0.1))
			1:
				m.cilindro(dentro, 0.34, 0.95, 8, Color(0.55, 0.22, 0.1))
			2:
				m.caixa(dentro + Vector3(0, 0.5, 0), Vector3(1.6, 1.0, 1.0), Color(0.35, 0.3, 0.28),
					Vector3(0, rad_to_deg(-a0), rng.randf_range(-12, 12)))
			_:
				pass
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(p0.distance_to(p1) + 0.3, ALTURA + 1.0, 0.5)
		forma.shape = caixa
		forma.transform = Transform3D(Basis(Vector3.UP, -atan2(p1.z - p0.z, p1.x - p0.x)), meio + Vector3(0, (ALTURA + 1.0) * 0.5, 0))
		_corpo.add_child(forma)
	_visual = Node3D.new()
	add_child(_visual)
	var instancia := MeshInstance3D.new()
	instancia.mesh = m.construir(Materiais.cenario())
	_visual.add_child(instancia)
	add_child(_corpo)
	# Fogo em alguns tambores (luz e partículas).
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		var p := Vector3(cos(a), 0, sin(a)) * (raio - 1.2)
		var fogo := MalhaLowPoly.new()
		fogo.cilindro(p, 0.34, 0.95, 8, Color(0.45, 0.2, 0.1))
		var tambor := MeshInstance3D.new()
		tambor.mesh = fogo.construir(Materiais.cenario())
		_visual.add_child(tambor)
		var chamas := CPUParticles3D.new()
		chamas.amount = 10
		chamas.lifetime = 0.6
		chamas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		chamas.emission_sphere_radius = 0.25
		chamas.direction = Vector3.UP
		chamas.gravity = Vector3(0, 3, 0)
		chamas.initial_velocity_min = 0.6
		chamas.initial_velocity_max = 1.4
		chamas.color = Color(1.0, 0.5, 0.12)
		chamas.mesh = Materiais.malha_particula(0.35, true)
		chamas.position = p + Vector3(0, 1.05, 0)
		_visual.add_child(chamas)
		var luz := OmniLight3D.new()
		luz.light_color = Color(1.0, 0.55, 0.2)
		luz.omni_range = 6.0
		luz.light_energy = 1.2
		luz.shadow_enabled = false
		luz.position = p + Vector3(0, 1.6, 0)
		_visual.add_child(luz)
	_visual.position.y = -ALTURA - 1.0
	Eventos.chefe_derrotado.connect(_ao_derrotar_chefe)
	Audio.tocar("impacto_forte", -2.0, 0.0, 0.6)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "A ARENA SE FECHOU!", {})


func dentro(ponto: Vector3) -> bool:
	return FuncoesAuxiliares.distancia_horizontal(ponto, centro) < raio


func _process(delta: float) -> void:
	_tempo += delta
	if _descendo:
		_visual.position.y = move_toward(_visual.position.y, -ALTURA - 1.0, delta * 3.0)
		if _visual.position.y <= -ALTURA - 0.99:
			queue_free()
		return
	if _visual.position.y < 0.0:
		_visual.position.y = minf(_visual.position.y + delta * (ALTURA + 1.0) / SUBIDA, 0.0)
		if Engine.get_process_frames() % 6 == 0:
			var a := randf() * TAU
			EfeitosVisuais.poeira(global_position + Vector3(cos(a), 0.2, sin(a)) * raio, 4)


func _ao_derrotar_chefe(dados: DadosDoChefe) -> void:
	if dados.eh_mini:
		return
	abrir()


func abrir() -> void:
	if _descendo:
		return
	_descendo = true
	if is_instance_valid(_corpo):
		_corpo.queue_free()
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "A ARENA ABRIU!", {})
