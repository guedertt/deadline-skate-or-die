class_name CascaDoGlubao
extends Node3D
## O que sobra do Glubão: ele estoura, chove Glub na praça e o pano murcho cai no chão,
## mostrando o cano que leva à Usina.

const CHUVA := 6.0

var _tempo := 0.0


static func criar(pai: Node, posicao: Vector3) -> CascaDoGlubao:
	var c := CascaDoGlubao.new()
	pai.add_child(c)
	c.global_position = posicao
	return c


func _ready() -> void:
	var m := MalhaLowPoly.new()
	var verde := Color(0.36, 0.82, 0.28)
	# Pano amassado: gomos chatos em volta, dobras e os óculos jogados por cima.
	var gomos := 14
	for i in gomos:
		var a0 := TAU * i / gomos
		var a1 := TAU * (i + 1) / gomos
		var r0 := 3.6 + sin(i * 2.7) * 0.9
		var r1 := 3.6 + sin(((i + 1) % gomos) * 2.7) * 0.9
		var h0 := 0.35 + 0.2 * (i % 2)
		var h1 := 0.35 + 0.2 * ((i + 1) % 2)
		var dentro0 := Vector3(cos(a0) * 1.7, h0, sin(a0) * 1.7)
		var dentro1 := Vector3(cos(a1) * 1.7, h1, sin(a1) * 1.7)
		m.quad(dentro0, dentro1, Vector3(cos(a1) * r1, 0.04, sin(a1) * r1), Vector3(cos(a0) * r0, 0.04, sin(a0) * r0), verde.darkened(0.12 * (i % 2)), Vector3.UP)
		m.quad(Vector3(cos(a0) * 1.25, 0.1, sin(a0) * 1.25), Vector3(cos(a1) * 1.25, 0.1, sin(a1) * 1.25), dentro1, dentro0, verde.darkened(0.35), Vector3(-cos(a0), 0.4, -sin(a0)))
	m.caixa(Vector3(2.4, 0.42, 1.6), Vector3(1.5, 0.12, 0.6), Color(0.05, 0.05, 0.07), Vector3(8, 30, 6))
	# O cano da Usina, com a tampa aberta e o símbolo de perigo.
	m.tubo(Vector3(0, -0.2, 0), 1.25, 1.0, 0.9, 12, Color(0.6, 0.62, 0.6))
	m.cilindro(Vector3(0, 0.12, 0), 1.0, 0.04, 12, Color(0.03, 0.06, 0.03))
	m.cilindro(Vector3(-1.5, 0.5, 0), 1.2, 0.1, 12, Color(0.93, 0.75, 0.15), Vector3(0, 0, 65))
	add_child(PontoDoMundo.instancia_de(m))
	var b := MalhaLowPoly.new()
	b.cilindro(Vector3(0, 0.18, 0), 0.85, 0.03, 12, Color.WHITE)
	var brilho := MeshInstance3D.new()
	brilho.mesh = b.construir(Materiais.brilhante(Color(0.45, 1.0, 0.25), 2.2))
	add_child(brilho)
	var placa := PontoDoMundo.placa_pichada("USINA ↓", 90, Constantes.COR_AMARELO)
	placa.position = Vector3(0, 2.1, 0)
	add_child(placa)
	var chuva := CPUParticles3D.new()
	chuva.amount = 90 if not Configuracoes.reduzir_efeitos else 30
	chuva.lifetime = 1.3
	chuva.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	chuva.emission_box_extents = Vector3(12, 0.5, 12)
	chuva.direction = Vector3.DOWN
	chuva.spread = 4.0
	chuva.initial_velocity_min = 8.0
	chuva.initial_velocity_max = 11.0
	chuva.gravity = Vector3(0, -9, 0)
	chuva.color = Color(0.5, 1.0, 0.3)
	chuva.mesh = Materiais.malha_particula(0.22)
	chuva.position = Vector3(0, 15, 0)
	chuva.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chuva.name = "Chuva"
	add_child(chuva)
	EfeitosVisuais.explosao(global_position + Vector3(0, 2.5, 0), 8.0, Color(0.5, 1.0, 0.3))


func _process(delta: float) -> void:
	_tempo += delta
	if _tempo > CHUVA:
		(get_node("Chuva") as CPUParticles3D).emitting = false
		set_process(false)
