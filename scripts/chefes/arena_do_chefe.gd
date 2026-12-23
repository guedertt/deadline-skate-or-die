class_name ArenaDoChefe
extends Node3D
## Quando o chefe da fase aparece, uma barricada de sucata sobe do chão num círculo em volta
## do jogador e do chefe: alambrado com arame farpado, pneus, tambores pegando fogo e carcaças
## de carro. Ninguém entra nem sai (paredes sólidas) até o chefe cair; então tudo afunda.

## Alta o bastante para o maior ollie; acima dela, uma parede invisível vai até o topo da fase.
const ALTURA := 4.4
const TOPO := 60.0
const SUBIDA := 1.4
## Os trilhos cortados acabam isto antes da cerca.
const FOLGA_DO_CORTE := 1.0
## Zumbi do lado de fora a esta distância da cerca pula para dentro.
const ALCANCE_DO_PULO := 1.5
const PULO_DO_ZUMBI := 13.5

var centro := Vector3.ZERO
var raio := 22.0
## Como o lugar foi escolhido (trilhos inteiros, cortados, tempo da conta).
var lugar: LugarDaArena
## Quantas vezes alguém precisou ser devolvido para dentro.
var devolvidos := 0
var _visual: Node3D
var _corpo: StaticBody3D
var _tempo := 0.0
var _descendo := false
var _chao_minimo := 0.0
var _quadro := 0
var _limitados: Array[Trilho] = []
var _cortes := PackedVector3Array()


func _init() -> void:
	# Depois do skatista, do chefe e dos acontecimentos: quem saiu volta no mesmo quadro.
	process_physics_priority = 100


## Monta a arena em volta do jogador e do chefe (os dois ficam dentro, com folga).
func montar(jogador_pos: Vector3, chefe_pos: Vector3, raio_do_chefe := 1.0) -> void:
	add_to_group(Constantes.GRUPO_ARENA)
	var trilhos := get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS)
	if lugar == null:
		lugar = LugarDaArena.procurar(get_world_3d(), trilhos, _no_chao(jogador_pos), _no_chao(chefe_pos), raio_do_chefe, _limites_da_fase())
	centro = lugar.centro
	raio = lugar.raio
	global_position = Vector3(centro.x, centro.y - 0.2, centro.z)
	_chao_minimo = centro.y
	var segmentos := int(TAU * raio / 3.0)
	var m := MalhaLowPoly.new()
	var metal := Color(0.42, 0.44, 0.46)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(centro.x * 13.0 + centro.z * 7.0)
	_corpo = StaticBody3D.new()
	_corpo.collision_layer = Constantes.CAMADA_ARENA
	_corpo.collision_mask = 0
	# Cada poste nasce do chão que houver embaixo dele.
	var pes := PackedVector3Array()
	for i in segmentos:
		var a := TAU * i / segmentos
		var p := Vector3(cos(a), 0, sin(a)) * raio
		p.y = _altura_do_chao(global_position + p, centro.y) - global_position.y - 0.1
		_chao_minimo = minf(_chao_minimo, global_position.y + p.y)
		pes.append(p)
	for i in segmentos:
		var a0 := TAU * i / segmentos
		var p0 := pes[i]
		var p1 := pes[(i + 1) % segmentos]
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
		var dentro := Vector3(meio.x * (1.0 - 0.9 / raio), minf(p0.y, p1.y), meio.z * (1.0 - 0.9 / raio))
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
		caixa.size = Vector3(Vector2(p1.x - p0.x, p1.z - p0.z).length() + 0.3, TOPO + 10.0, 0.5)
		forma.shape = caixa
		forma.transform = Transform3D(Basis(Vector3.UP, -atan2(p1.z - p0.z, p1.x - p0.x)), Vector3(meio.x, TOPO * 0.5 - 5.0, meio.z))
		_corpo.add_child(forma)
	_visual = Node3D.new()
	add_child(_visual)
	var instancia := MeshInstance3D.new()
	instancia.mesh = m.construir(Materiais.cenario())
	_visual.add_child(instancia)
	add_child(_corpo)
	_cortar_trilhos(trilhos)
	# Fogo em alguns tambores (luz e partículas), longe das pontas cortadas.
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		for passo in 6:
			if _longe_dos_cortes(Vector3(cos(a), 0, sin(a)) * (raio - 1.2)):
				break
			a += 2.6 / raio
		var p := Vector3(cos(a), 0, sin(a)) * (raio - 1.2)
		p.y = pes[int(a / TAU * segmentos) % segmentos].y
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


# --- O lugar ------------------------------------------------------------------------------------------
func _altura_do_chao(p: Vector3, padrao: float) -> float:
	var consulta := PhysicsRayQueryParameters3D.create(Vector3(p.x, padrao + 2.4, p.z), Vector3(p.x, padrao - 6.0, p.z), Constantes.CAMADA_MUNDO)
	var bateu := get_world_3d().direct_space_state.intersect_ray(consulta)
	return padrao if bateu.is_empty() else float(bateu["position"].y)


func _limites_da_fase() -> Rect2:
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	return g.pista.limites if g and g.pista else Rect2()


func _no_chao(p: Vector3) -> Vector3:
	var consulta := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.5, 0), p - Vector3(0, 25.0, 0), Constantes.CAMADA_MUNDO)
	var bateu := get_world_3d().direct_space_state.intersect_ray(consulta)
	return p if bateu.is_empty() else bateu["position"]


## Trilho que cruza a cerca vale só por dentro, com uma chapa fechando a ponta; o de fora não vale.
func _cortar_trilhos(trilhos: Array) -> void:
	var chapas := MalhaLowPoly.new()
	for no: Variant in trilhos:
		var trilho := no as Trilho
		if trilho == null:
			continue
		_limitados.append(trilho)
		for t in trilho.limitar(centro, raio - FOLGA_DO_CORTE):
			_chapa(chapas, trilho, t)
	if chapas.esta_vazia():
		return
	var instancia := MeshInstance3D.new()
	instancia.name = "Chapas"
	instancia.mesh = chapas.construir(Materiais.cenario())
	_visual.add_child(instancia)


func _longe_dos_cortes(p: Vector3) -> bool:
	for corte in _cortes:
		if FuncoesAuxiliares.distancia_horizontal(corte, p) < 2.6:
			return false
	return true


func _chapa(m: MalhaLowPoly, trilho: Trilho, t: float) -> void:
	var p := trilho.ponto_em(t) - global_position
	_cortes.append(p)
	var dir := FuncoesAuxiliares.achatar(trilho.direcao_em(t)).normalized()
	# Um palmo para o lado de fora do corte: o skate para antes de encostar.
	p += dir * signf(dir.dot(Vector3(p.x, 0, p.z))) * 0.45
	var giro := rad_to_deg(atan2(dir.x, dir.z))
	m.caixa(p + Vector3(0, 0.35, 0), Vector3(1.7, 1.5, 0.09), Color(0.5, 0.33, 0.24), Vector3(0, giro, 6))
	m.caixa(p + Vector3(0, 0.62, 0), Vector3(1.75, 0.26, 0.13), Color(0.92, 0.72, 0.12), Vector3(0, giro, -9))
	m.caixa(p + Vector3(0, 0.2, 0), Vector3(1.75, 0.2, 0.13), Color(0.82, 0.16, 0.12), Vector3(0, giro, 11))


func dentro(ponto: Vector3) -> bool:
	return FuncoesAuxiliares.distancia_horizontal(ponto, centro) < raio


# --- Ninguém fica do lado de fora -----------------------------------------------------------------------
func _physics_process(_delta: float) -> void:
	if _descendo:
		return
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_JOGADOR):
		var j := no as Jogador
		if j and j.pode_agir() and _fugiu(j, 0.0):
			_devolver_jogador(j)
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES):
		var c := no as Chefe
		if c and c.esta_vivo() and _fugiu(c, minf(c.raio_de_acerto(), 1.5)):
			devolvidos += 1
			c.global_position = _ponto_livre(c.global_position, c.raio_de_acerto() + 1.5)
			c.velocity = Vector3.ZERO
			_baque(c.global_position)
	_quadro += 1
	if _quadro % 8 == 0:
		_deixar_zumbis_pularem()


func _fugiu(quem: CharacterBody3D, corpo: float) -> bool:
	var p := quem.global_position
	if Vector2(p.x - centro.x, p.z - centro.z).length() > raio - 0.1 - corpo:
		return true
	# Mais baixo que a cerca só é queda se não houver chão nenhum embaixo (bowl e piscina contam como chão).
	return p.y < _chao_minimo - 4.0 and not quem.is_on_floor() and _no_chao(p) == p


func _devolver_jogador(j: Jogador) -> void:
	devolvidos += 1
	if j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		j.skate.sair_do_grind(false)
	j.global_position = _ponto_livre(j.global_position, 2.5)
	var dentro := FuncoesAuxiliares.achatar(centro - j.global_position).normalized()
	j.velocity = dentro * 6.0
	j.rumo = FuncoesAuxiliares.rumo_da_direcao(dentro)
	j.esquivar(1.0)
	_baque(j.global_position)


func _baque(p: Vector3) -> void:
	Audio.tocar("impacto_forte", -3.0, 0.1, 0.8)
	Eventos.tremer_camera.emit(0.3)
	EfeitosVisuais.poeira(p, 10)


## Chão livre do lado de dentro mais perto de `p`, a `folga` metros da cerca.
func _ponto_livre(p: Vector3, folga: float) -> Vector3:
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
	var dir := FuncoesAuxiliares.achatar(p - centro)
	var longe := minf(dir.length(), raio - folga)
	dir = dir.normalized() if dir.length() > 0.1 else Vector3.RIGHT
	for fracao: float in [1.0, 0.85, 0.7, 0.5, 0.3, 0.0]:
		var ideal := centro + dir * longe * fracao
		var livre := g.ponto_navegavel(ideal) if g else ideal
		if FuncoesAuxiliares.distancia_horizontal(livre, ideal) < 2.0 and FuncoesAuxiliares.distancia_horizontal(livre, centro) < raio - folga + 0.5:
			return livre + Vector3(0, 0.3, 0)
	return centro + Vector3(0, 0.4, 0)


## A cerca não segura zumbi: quem chega nela por fora toma impulso e cai do lado de dentro.
func _deixar_zumbis_pularem() -> void:
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
	if g == null:
		return
	for z in g.ativos:
		if not z.esta_vivo() or not z.is_on_floor() or z.ia.esta_vagando():
			continue
		var d := Vector2(z.global_position.x - centro.x, z.global_position.z - centro.z).length()
		if d > raio and d < raio + ALCANCE_DO_PULO:
			z.velocity.y = PULO_DO_ZUMBI
			z.aplicar_repulsao(FuncoesAuxiliares.achatar(centro - z.global_position).normalized() * 6.5)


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
	_soltar_trilhos()
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "A ARENA ABRIU!", {})


func _soltar_trilhos() -> void:
	for trilho in _limitados:
		if is_instance_valid(trilho):
			trilho.liberar()
	_limitados.clear()


func _exit_tree() -> void:
	_soltar_trilhos()
