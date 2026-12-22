class_name Lancador
extends PontoDoMundo
## Lançadores: jogam o skatista (ou quem estiver a pé) para o alto. Servem para alcançar as
## linhas de grind altas (fios, telhados) e para encaixar manobras grandes.
##  - COLCHAO: colchão velho; quica sempre.
##  - BUEIRO: tampa de bueiro com vapor; só lança durante o jato (a cada poucos segundos).
##  - CARRO_CAPOTADO: carro de cabeça para baixo servindo de rampa; lança para a frente.
##  - FORNO: forno de pizza gigante (pizzaria); de tempos em tempos solta uma labareda pela boca
##    e quem estiver na pá na frente dele sobe junto (como o bueiro, mas com fogo).
##  - COGUMELO: cogumelo de borracha do parquinho (Glub Park); trampolim macio, quica sempre.
##  - RALO: ralo de piscina entupido de Glub; o jato sobe a cada poucos segundos, como o bueiro.

enum Tipo { COLCHAO, BUEIRO, CARRO_CAPOTADO, FORNO, COGUMELO, RALO }

const IMPULSO := {Tipo.COLCHAO: 13.0, Tipo.BUEIRO: 14.5, Tipo.CARRO_CAPOTADO: 10.0, Tipo.FORNO: 15.5,
	Tipo.COGUMELO: 13.5, Tipo.RALO: 15.0}
const RAIO := {Tipo.COLCHAO: 1.15, Tipo.BUEIRO: 0.9, Tipo.CARRO_CAPOTADO: 1.1, Tipo.FORNO: 1.3,
	Tipo.COGUMELO: 1.6, Tipo.RALO: 1.0}
const CICLO_BUEIRO := 4.2
const JATO_BUEIRO := 1.3

@export var tipo: Tipo = Tipo.COLCHAO

var _recarga := 0.0
var _ciclo := 0.0
var _visual: Node3D
var _tampa: Node3D
var _vapor: CPUParticles3D
var _jato_ativo := false


func _ready() -> void:
	super()
	_ciclo = randf() * CICLO_BUEIRO
	_visual = Node3D.new()
	add_child(_visual)
	match tipo:
		Tipo.COLCHAO:
			_montar_colchao()
		Tipo.BUEIRO:
			_montar_bueiro()
		Tipo.CARRO_CAPOTADO:
			_montar_carro()
		Tipo.FORNO:
			_montar_forno()
		Tipo.COGUMELO:
			_montar_cogumelo()
		Tipo.RALO:
			_montar_bueiro()
			_vapor.color = Color(0.5, 1.0, 0.3, 0.75)


func _ciclico() -> bool:
	return tipo in [Tipo.BUEIRO, Tipo.FORNO, Tipo.RALO]


func cor_no_mapa() -> Color:
	return COR_LANCADOR


func _montar_colchao() -> void:
	var m := MalhaLowPoly.new()
	# Dois pneus de base e o colchão listrado, manchado e com uma mola saltando.
	for x: float in [-0.55, 0.55]:
		m.cilindro(Vector3(x, 0, 0), 0.42, 0.26, 8, Color(0.12, 0.12, 0.13))
	m.caixa(Vector3(0, 0.42, 0), Vector3(1.9, 0.32, 1.35), Color(0.9, 0.88, 0.8))
	for i in 5:
		m.caixa(Vector3(-0.76 + i * 0.38, 0.585, 0), Vector3(0.12, 0.01, 1.36), Color(0.25, 0.4, 0.75))
	m.caixa(Vector3(0.35, 0.59, 0.25), Vector3(0.5, 0.012, 0.4), Color(0.62, 0.5, 0.25))
	m.caixa(Vector3(-0.5, 0.59, -0.3), Vector3(0.3, 0.012, 0.25), Color(0.55, 0.45, 0.3))
	m.cilindro(Vector3(-0.2, 0.58, 0.1), 0.05, 0.18, 5, Color(0.6, 0.6, 0.62))
	_visual.add_child(instancia_de(m))


func _montar_cogumelo() -> void:
	var m := MalhaLowPoly.new()
	var cor: Color = [Color(0.92, 0.45, 0.36), Color(0.95, 0.75, 0.28), Color(0.4, 0.7, 0.78)][absi(hash(global_position.round())) % 3]
	m.cilindro(Vector3.ZERO, 0.5, 0.5, 8, Color(0.94, 0.9, 0.78), Vector3.ZERO, 0.4)
	m.cilindro(Vector3(0, 0.42, 0), 1.6, 0.2, 10, cor.darkened(0.15), Vector3.ZERO, 1.5)
	m.cilindro(Vector3(0, 0.62, 0), 1.5, 0.22, 10, cor, Vector3.ZERO, 0.9)
	for i in 6:
		var a := TAU * i / 6.0
		m.cilindro(Vector3(cos(a) * 1.05, 0.71, sin(a) * 1.05), 0.2, 0.06, 6, Color(0.95, 0.93, 0.86))
	_visual.add_child(instancia_de(m))


func _montar_bueiro() -> void:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, 0, 0), 0.82, 0.05, 10, Color(0.22, 0.22, 0.24))
	_visual.add_child(instancia_de(m, false))
	var tampa := MalhaLowPoly.new()
	tampa.cilindro(Vector3.ZERO, 0.66, 0.06, 10, Color(0.3, 0.3, 0.32))
	for i in 3:
		tampa.caixa(Vector3(0, 0.065, -0.3 + i * 0.3), Vector3(1.0 - absf(i - 1) * 0.3, 0.015, 0.06), Color(0.42, 0.42, 0.44))
	_tampa = Node3D.new()
	_tampa.position = Vector3(0, 0.04, 0)
	_tampa.add_child(instancia_de(tampa, false))
	_visual.add_child(_tampa)
	_vapor = CPUParticles3D.new()
	_vapor.amount = 26
	_vapor.lifetime = 1.1
	_vapor.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_vapor.emission_sphere_radius = 0.4
	_vapor.direction = Vector3.UP
	_vapor.spread = 12.0
	_vapor.gravity = Vector3(0, 1.5, 0)
	_vapor.initial_velocity_min = 1.0
	_vapor.initial_velocity_max = 2.0
	_vapor.scale_amount_min = 1.5
	_vapor.scale_amount_max = 3.0
	_vapor.color = Color(0.92, 0.92, 0.95, 0.5)
	_vapor.mesh = Materiais.malha_particula(0.4)
	_vapor.position = Vector3(0, 0.2, 0)
	_vapor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_vapor)


## Forno a lenha gigante: cúpula de tijolo atrás, boca acesa, chaminé e a pá de metal no chão
## (a pá é o lugar que lança).
func _montar_forno() -> void:
	var m := MalhaLowPoly.new()
	var tijolo := Color(0.62, 0.3, 0.2)
	m.caixa(Vector3(0, 0.6, -2.6), Vector3(4.2, 1.2, 3.4), Color(0.5, 0.48, 0.45))
	m.esfera(Vector3(0, 1.2, -2.6), Vector3(1.9, 1.7, 1.6), tijolo, 10, 4)
	m.caixa(Vector3(0, 1.6, -1.05), Vector3(1.6, 1.0, 0.3), tijolo.darkened(0.25))
	m.cilindro(Vector3(0.6, 2.6, -3.2), 0.3, 2.2, 6, tijolo.darkened(0.1))
	# Pá de metal no chão, na frente da boca.
	m.caixa(Vector3(0, 0.03, 0), Vector3(1.6, 0.06, 1.6), Color(0.62, 0.64, 0.66))
	m.caixa(Vector3(0, 0.05, 1.3), Vector3(0.12, 0.06, 1.2), Color(0.45, 0.3, 0.15))
	_visual.add_child(instancia_de(m))
	var boca := MalhaLowPoly.new()
	boca.caixa(Vector3(0, 1.5, -1.18), Vector3(1.1, 0.65, 0.05), Color(1.0, 0.55, 0.15))
	var acesa := MeshInstance3D.new()
	acesa.mesh = boca.construir(Materiais.brilhante(Color(1.0, 0.5, 0.12), 3.0))
	_visual.add_child(acesa)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	corpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(4.2, 2.8, 3.4)
	forma.shape = caixa
	forma.position = Vector3(0, 1.4, -2.6)
	corpo.add_child(forma)
	add_child(corpo)
	_vapor = CPUParticles3D.new()
	_vapor.amount = 30
	_vapor.lifetime = 0.8
	_vapor.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_vapor.emission_box_extents = Vector3(0.6, 0.2, 0.6)
	_vapor.direction = Vector3(0, 1, 0.4)
	_vapor.spread = 18.0
	_vapor.gravity = Vector3(0, 2.0, 0)
	_vapor.initial_velocity_min = 1.0
	_vapor.initial_velocity_max = 2.0
	_vapor.scale_amount_min = 1.2
	_vapor.scale_amount_max = 2.6
	_vapor.color = Color(1.0, 0.55, 0.15, 0.7)
	_vapor.mesh = Materiais.malha_particula(0.35, true)
	_vapor.position = Vector3(0, 0.3, -0.4)
	_vapor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_vapor)


func _montar_carro() -> void:
	# Carro de cabeça para baixo apoiado numa ponta: o fundo (chassi) vira a rampa.
	var inclinacao := atan2(1.3, 4.4)
	var m := MalhaLowPoly.new()
	var cor: Color = [Color(0.6, 0.15, 0.12), Color(0.2, 0.35, 0.55), Color(0.75, 0.7, 0.62)][absi(hash(global_position)) % 3]
	var base := Transform3D(Basis(Vector3.RIGHT, -inclinacao), Vector3(0, 0.62, 0))
	m.base = base
	m.caixa(Vector3(0, 0.05, 0), Vector3(1.9, 0.5, 4.6), cor.darkened(0.25))
	m.caixa(Vector3(0, -0.45, -0.2), Vector3(1.7, 0.5, 2.3), cor.darkened(0.4))
	m.caixa(Vector3(0, 0.31, 0), Vector3(1.6, 0.04, 4.2), Color(0.2, 0.2, 0.22))
	for x: float in [-0.95, 0.95]:
		for z: float in [-1.5, 1.5]:
			m.cilindro(Vector3(x, 0.45, z), 0.34, 0.25, 8, Color(0.1, 0.1, 0.1), Vector3(0, 0, 90))
	m.caixa(Vector3(0, 0.33, 2.1), Vector3(1.8, 0.03, 0.3), Constantes.COR_AMARELO)
	m.base = Transform3D.IDENTITY
	_visual.add_child(instancia_de(m))
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	corpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.9, 0.5, 4.7)
	forma.shape = caixa
	forma.transform = Transform3D(Basis(Vector3.RIGHT, -inclinacao), Vector3(0, 0.62, 0))
	corpo.add_child(forma)
	add_child(corpo)


func _physics_process(delta: float) -> void:
	_recarga = maxf(_recarga - delta, 0.0)
	if _ciclico():
		_atualizar_bueiro(delta)
	var j := jogador()
	if j == null or not j.pode_agir() or _recarga > 0.0:
		return
	var local := to_local(j.global_position)
	if tipo == Tipo.CARRO_CAPOTADO:
		# Só lança quem sobe a rampa no sentido certo e chega na ponta alta.
		if absf(local.x) > 1.2 or local.z < 1.0 or local.z > 2.8 or local.y < 0.5 or local.y > 2.4:
			return
		var frente := global_basis.z.normalized()
		if not j.no_skate or j.velocity.dot(frente) < 3.0:
			return
	else:
		if Vector2(local.x, local.z).length() > RAIO[tipo] or local.y < -0.4 or local.y > 1.3:
			return
		if _ciclico() and not _jato_ativo:
			return
	lancar(j)


func _atualizar_bueiro(delta: float) -> void:
	_ciclo = fmod(_ciclo + delta, CICLO_BUEIRO)
	var ativo := _ciclo > CICLO_BUEIRO - JATO_BUEIRO
	var aviso := _ciclo > CICLO_BUEIRO - JATO_BUEIRO - 0.8
	if ativo != _jato_ativo:
		_jato_ativo = ativo
		_vapor.amount = 26
		_vapor.initial_velocity_min = 7.0 if ativo else 1.0
		_vapor.initial_velocity_max = 10.0 if ativo else 2.0
		if ativo and distancia_ao_jogador() < 30.0:
			Audio.tocar("cuspe" if tipo != Tipo.FORNO else "explosao", -10.0, 0.1, 0.5 if tipo != Tipo.FORNO else 1.6)
	if _tampa == null:
		return
	# Antes do jato a tampa treme; durante, flutua girando.
	if _jato_ativo:
		_tampa.position.y = lerpf(_tampa.position.y, 0.9, 0.2)
		_tampa.rotation.y += delta * 9.0
	elif aviso:
		_tampa.position.y = 0.04 + randf() * 0.05
	else:
		_tampa.position.y = lerpf(_tampa.position.y, 0.04, 0.3)


func lancar(j: Jogador) -> void:
	_recarga = 0.8
	var impulso: float = IMPULSO[tipo] * (1.08 if j.no_skate else 0.92)
	var horizontal := Vector3(j.velocity.x, 0.0, j.velocity.z)
	if tipo == Tipo.CARRO_CAPOTADO:
		var frente := FuncoesAuxiliares.achatar(global_basis.z).normalized()
		horizontal = frente * maxf(horizontal.length(), 8.0) * 1.15
	if j.no_skate:
		if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
			return
		j.skate._decolar()
	j.global_position.y += 0.15
	j.velocity = horizontal + Vector3.UP * impulso
	Audio.tocar("ollie", -2.0, 0.1, 0.7 if tipo in [Tipo.COLCHAO, Tipo.COGUMELO] else 1.0)
	EfeitosVisuais.poeira(global_position + Vector3(0, 0.3, 0), 8)
	if tipo in [Tipo.COLCHAO, Tipo.COGUMELO]:
		_visual.scale = Vector3(1.15, 0.5, 1.15)
		var t := create_tween()
		t.tween_property(_visual, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 1.8, 0), "BOING!", COR_LANCADOR, 26)
	elif tipo in [Tipo.BUEIRO, Tipo.RALO]:
		EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 2.2, 0), "FSSSH!", Color(0.9, 0.9, 1.0), 26)
	elif tipo == Tipo.FORNO:
		EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 2.4, 0), "FUUUM!", Color(1.0, 0.55, 0.15), 28)
	Salvamento.incrementar("lancamentos")
