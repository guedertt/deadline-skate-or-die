class_name PecasDeCena
extends RefCounted
## Objetos feitos para as cutscenes: caminhão da Glub, moto do Corre, máquina de refri, corrimão, copo, bandeja,
## guitarra, alavanca... Cada função devolve um Node3D novo. O que vai na mão guarda em "pega" como se segura.

const VERDE := CenarioDeCutscene.VERDE_GLUB
const METAL := Color(0.62, 0.64, 0.68)


static func _no(m: MalhaLowPoly) -> Node3D:
	var no := Node3D.new()
	var malha := MeshInstance3D.new()
	malha.mesh = m.construir(Materiais.personagem())
	no.add_child(malha)
	return no


static func _texto(pai: Node3D, texto: String, tamanho: int, cor: Color, pos: Vector3, giro := Vector3.ZERO, ponto := 0.01) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = TemaDaInterface.fonte_titulo()
	r.font_size = tamanho
	r.outline_size = 0
	r.modulate = cor
	r.pixel_size = ponto
	r.double_sided = false
	r.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	r.position = pos
	r.rotation_degrees = giro
	pai.add_child(r)
	return r


## Caminhão-baú da Glub Cola, de frente para +Z, com o motorista zumbi na cabine. Teto do baú em y = 3,5.
static func caminhao(com_motorista := true) -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 2.0, -1.0), Vector3(2.6, 3.0, 7.5), Color(0.92, 0.92, 0.88), Vector3.ZERO, Color(0.74, 0.75, 0.72))
	for z: float in [-4.6, -2.2, 0.2, 2.6]:
		m.caixa(Vector3(0, 3.53, z), Vector3(2.6, 0.07, 0.12), Color(0.5, 0.52, 0.5))
	for x: float in [-1.27, 1.27]:
		m.caixa(Vector3(x, 3.56, -1.0), Vector3(0.08, 0.12, 7.5), Color(0.5, 0.52, 0.5))
	m.caixa(Vector3(0, 1.15, 4.0), Vector3(2.5, 1.5, 2.3), VERDE.darkened(0.3))
	m.caixa(Vector3(0, 2.55, 3.85), Vector3(2.4, 0.16, 2.0), VERDE.darkened(0.42))
	for x: float in [-1.12, 1.12]:
		for z: float in [2.95, 4.75]:
			m.caixa(Vector3(x, 2.2, z), Vector3(0.14, 0.75, 0.14), VERDE.darkened(0.42))
	m.caixa(Vector3(0, 0.75, 5.2), Vector3(2.56, 0.35, 0.25), Color(0.3, 0.31, 0.33))
	for x: float in [-0.85, 0.85]:
		m.caixa(Vector3(x, 1.15, 5.17), Vector3(0.42, 0.28, 0.06), Color(1.0, 0.95, 0.7))
	for i in 4:
		m.caixa(Vector3(0, 0.98 + i * 0.12, 5.17), Vector3(1.1, 0.05, 0.05), Color(0.12, 0.13, 0.13))
	for x: float in [1.31, -1.31]:
		m.caixa(Vector3(x, 2.1, -1.0), Vector3(0.03, 1.7, 6.2), VERDE.darkened(0.12))
		m.caixa(Vector3(x * 1.004, 1.32, -1.0), Vector3(0.03, 0.1, 6.2), Color(0.95, 0.85, 0.3))
	# Portas do baú com travas (a Rata se pendura aqui).
	m.caixa(Vector3(0, 2.0, -4.77), Vector3(0.05, 2.8, 0.04), Color(0.4, 0.42, 0.42))
	for x: float in [-0.75, 0.75]:
		m.viga(Vector3(x, 0.8, -4.82), Vector3(x, 3.2, -4.82), Vector2(0.06, 0.06), METAL)
	m.caixa(Vector3(0, 0.55, -4.85), Vector3(2.4, 0.12, 0.35), Color(0.3, 0.31, 0.33))
	for z: float in [-3.6, -2.4, 3.9]:
		for x: float in [-1.15, 1.15]:
			m.cilindro(Vector3(x - 0.18, 0.5, z), 0.5, 0.36, 9, Color(0.07, 0.07, 0.07), Vector3(0, 0, -90))
			m.cilindro(Vector3(x - 0.2, 0.5, z), 0.2, 0.4, 6, METAL, Vector3(0, 0, -90))
	var no := _no(m)
	var luzes := MalhaLowPoly.new()
	for x: float in [-1.0, 1.0]:
		luzes.caixa(Vector3(x, 0.95, -4.8), Vector3(0.3, 0.16, 0.05), Color.WHITE)
	var vermelhas := MeshInstance3D.new()
	vermelhas.mesh = luzes.construir(Materiais.brilhante(Color(1.0, 0.15, 0.1), 2.0))
	no.add_child(vermelhas)
	for lado: float in [1.0, -1.0]:
		_texto(no, "GLUB COLA", 96, Color(0.97, 0.97, 0.86), Vector3(1.345 * lado, 2.2, -1.0), Vector3(0, 90.0 * lado, 0), 0.011)
	_texto(no, "TUDO DE GRAÇA!", 40, VERDE.darkened(0.45), Vector3(0, 2.6, -4.87), Vector3(0, 180, 0))
	if com_motorista:
		var dados := BancoDeDados.inimigo(&"comum")
		var motorista := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(dados, false, 3), true, true)
		no.add_child(motorista)
		motorista.position = Vector3(0.5, 0.72, 3.6)
		motorista.tocar(&"zumbi_parado")
	return no


## Moto de entrega do Corre (frente para +Z). Selim em y = 0,9.
static func moto() -> Node3D:
	var m := MalhaLowPoly.new()
	var cor := Color(0.2, 0.5, 0.85)
	for z: float in [-0.65, 0.65]:
		m.cilindro(Vector3(-0.06, 0.32, z), 0.32, 0.12, 9, Color(0.08, 0.08, 0.08), Vector3(0, 0, -90))
		m.cilindro(Vector3(-0.07, 0.32, z), 0.13, 0.14, 6, METAL, Vector3(0, 0, -90))
	m.caixa(Vector3(0, 0.62, 0), Vector3(0.32, 0.35, 1.1), cor)
	m.caixa(Vector3(0, 0.86, -0.15), Vector3(0.28, 0.12, 0.6), Color(0.1, 0.1, 0.1))
	m.viga(Vector3(0, 0.35, 0.65), Vector3(0, 1.12, 0.45), Vector2(0.06, 0.06), METAL)
	m.viga(Vector3(-0.32, 1.12, 0.42), Vector3(0.32, 1.12, 0.42), Vector2(0.04, 0.04), METAL)
	m.caixa(Vector3(0, 0.95, 0.55), Vector3(0.22, 0.2, 0.12), Color(1.0, 0.95, 0.75))
	m.caixa(Vector3(0, 1.18, -0.66), Vector3(0.55, 0.5, 0.45), Color(0.95, 0.92, 0.85))
	m.caixa(Vector3(0, 1.2, -0.89), Vector3(0.4, 0.2, 0.01), cor)
	return _no(m)


static func maquina_de_glub() -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.95, 0), Vector3(1.05, 1.9, 0.8), VERDE.darkened(0.25))
	m.caixa(Vector3(0, 1.94, 0), Vector3(1.1, 0.08, 0.86), Color(0.94, 0.94, 0.86))
	m.caixa(Vector3(-0.15, 1.1, 0.41), Vector3(0.6, 1.1, 0.02), Color(0.08, 0.1, 0.1))
	for i in 4:
		for k in 3:
			m.cilindro(Vector3(-0.34 + k * 0.19, 0.62 + i * 0.27, 0.45), 0.055, 0.15, 6, VERDE)
	m.caixa(Vector3(0.34, 1.25, 0.41), Vector3(0.2, 0.45, 0.02), Color(0.9, 0.9, 0.82))
	m.caixa(Vector3(0, 0.25, 0.41), Vector3(0.7, 0.2, 0.03), Color(0.05, 0.05, 0.05))
	var no := _no(m)
	_texto(no, "GLUB", 44, Color(0.98, 0.98, 0.88), Vector3(0, 1.77, 0.42))
	var l := OmniLight3D.new()
	l.light_color = Color(0.6, 1.0, 0.45)
	l.omni_range = 4.5
	l.light_energy = 1.2
	l.shadow_enabled = false
	l.position = Vector3(0, 1.2, 1.0)
	no.add_child(l)
	return no


## Corrimão reto ao longo de Z, com o meio na origem.
static func corrimao(tamanho: float, altura: float, cor := Color(0.92, 0.72, 0.15)) -> Node3D:
	var m := MalhaLowPoly.new()
	m.viga(Vector3(0, altura - 0.04, -tamanho * 0.5), Vector3(0, altura - 0.04, tamanho * 0.5), Vector2(0.09, 0.09), cor)
	var n := maxi(int(tamanho / 1.8), 1)
	for i in n + 1:
		var z := lerpf(-tamanho * 0.5 + 0.2, tamanho * 0.5 - 0.2, float(i) / n)
		m.caixa(Vector3(0, altura * 0.5 - 0.04, z), Vector3(0.08, altura - 0.08, 0.08), cor.darkened(0.3))
	var no := _no(m)
	no.set_meta("trilho", PackedVector3Array([Vector3(0, altura, -tamanho * 0.5), Vector3(0, altura, tamanho * 0.5)]))
	return no


static func caixote() -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.3, 0), Vector3(0.75, 0.6, 0.6), Color(0.72, 0.54, 0.34))
	m.caixa(Vector3(0, 0.605, 0), Vector3(0.75, 0.01, 0.12), Color(0.9, 0.84, 0.62))
	m.caixa(Vector3(0, 0.3, 0.305), Vector3(0.5, 0.3, 0.01), VERDE.darkened(0.1))
	return _no(m)


## Caixa de papelão da Glub com o endereço de entrega.
static func caixa_com_endereco() -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.35, 0), Vector3(1.1, 0.7, 0.7), Color(0.74, 0.56, 0.36))
	m.caixa(Vector3(0, 0.705, 0), Vector3(1.1, 0.01, 0.14), Color(0.92, 0.86, 0.66))
	m.caixa(Vector3(0, 0.36, 0.355), Vector3(0.88, 0.48, 0.01), Color(0.96, 0.95, 0.88))
	m.caixa(Vector3(0, 0.52, 0.361), Vector3(0.88, 0.14, 0.006), VERDE.darkened(0.2))
	var no := _no(m)
	_texto(no, "GLUB COLA", 18, Color(0.98, 0.98, 0.9), Vector3(0, 0.52, 0.366), Vector3.ZERO, 0.006)
	_texto(no, "ENTREGAR EM:\nPIZZARIA 24H", 15, Color(0.1, 0.1, 0.1), Vector3(0, 0.285, 0.364), Vector3.ZERO, 0.006)
	return no


static func copo() -> Node3D:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, -0.07, 0), 0.04, 0.16, 7, Color(0.95, 0.94, 0.9), Vector3.ZERO, 0.055)
	m.cilindro(Vector3(0, 0.085, 0), 0.05, 0.008, 7, VERDE)
	m.viga(Vector3(0.02, 0.0, 0), Vector3(0.05, 0.2, 0), Vector2(0.012, 0.012), Color(0.95, 0.3, 0.3))
	return _no(m)


static func bandeja() -> Node3D:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, -0.015, 0), 0.32, 0.03, 10, METAL)
	m.cilindro(Vector3(0, 0.02, 0), 0.26, 0.03, 10, Color(0.88, 0.62, 0.3))
	m.cilindro(Vector3(0, 0.05, 0), 0.22, 0.012, 10, Color(0.95, 0.8, 0.4))
	for p: Vector3 in [Vector3(0.08, 0.063, 0.05), Vector3(-0.1, 0.063, 0.02), Vector3(0.0, 0.063, -0.11)]:
		m.cilindro(p, 0.045, 0.01, 6, Color(0.8, 0.2, 0.15))
	var no := _no(m)
	no.set_meta("nivelado", true)
	return no


static func caixa_de_pizza() -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(0.46, 0.06, 0.46), Color(0.95, 0.9, 0.78))
	m.caixa(Vector3(0, 0.032, 0), Vector3(0.24, 0.006, 0.24), Color(0.82, 0.18, 0.14), Vector3(0, 45, 0))
	var no := _no(m)
	no.set_meta("nivelado", true)
	return no


## Papel com texto (nota da pizza, nota de entrega). De pé, virado para +Z.
static func papel(texto: String, tamanho := Vector2(0.62, 0.8), letra := 26) -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(tamanho.x, tamanho.y, 0.008), Color(0.96, 0.94, 0.84))
	m.caixa(Vector3(0, tamanho.y * 0.42, 0.006), Vector3(tamanho.x, tamanho.y * 0.14, 0.004), VERDE.darkened(0.2))
	m.caixa(Vector3(tamanho.x * 0.42, -tamanho.y * 0.44, 0.006), Vector3(tamanho.x * 0.18, tamanho.y * 0.14, 0.004), Color(0.8, 0.76, 0.64), Vector3(0, 0, 40))
	var no := _no(m)
	_texto(no, "GLUB COLA", int(letra * 0.8), Color(0.98, 0.98, 0.9), Vector3(0, tamanho.y * 0.42, 0.01), Vector3.ZERO, 0.0035)
	var r := _texto(no, texto, letra, Color(0.1, 0.1, 0.1), Vector3(0, -tamanho.y * 0.06, 0.008), Vector3.ZERO, 0.0035)
	r.font = TemaDaInterface.fonte_marcador()
	no.set_meta("nivelado", true)
	no.set_meta("de_pe", true)
	no.set_meta("escala_na_mao", 0.5)
	return no


static func guitarra() -> Node3D:
	var m := MalhaLowPoly.new()
	var cor := Color(0.85, 0.15, 0.2)
	m.caixa(Vector3(0, 0, 0), Vector3(0.36, 0.3, 0.07), cor)
	m.caixa(Vector3(-0.2, 0.12, 0), Vector3(0.24, 0.14, 0.062), cor, Vector3(0, 0, 28))
	m.caixa(Vector3(-0.2, -0.12, 0), Vector3(0.24, 0.14, 0.056), cor, Vector3(0, 0, -28))
	m.caixa(Vector3(0, 0, 0.04), Vector3(0.2, 0.16, 0.012), Color(0.95, 0.93, 0.85))
	m.caixa(Vector3(0.52, 0, 0.02), Vector3(0.72, 0.065, 0.04), Color(0.42, 0.26, 0.14))
	m.caixa(Vector3(0.94, 0.015, 0.02), Vector3(0.16, 0.11, 0.04), Color(0.12, 0.1, 0.1), Vector3(0, 0, 10))
	return _no(m)


## Alavanca enorme da sala de controle: o cabo é o nó "Cabo" (a cena gira ele).
static func alavanca() -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.5, 0), Vector3(1.0, 1.0, 0.7), Color(0.4, 0.42, 0.44))
	for i in 5:
		m.caixa(Vector3(-0.4 + i * 0.2, 0.9, 0.36), Vector3(0.1, 0.14, 0.01), Color(0.95, 0.78, 0.1) if i % 2 == 0 else Color(0.1, 0.1, 0.1), Vector3(0, 0, 30))
	var no := _no(m)
	var placa := MalhaLowPoly.new()
	placa.caixa(Vector3(0, 0.5, 0.37), Vector3(0.84, 0.34, 0.02), Color(0.95, 0.9, 0.75))
	no.add_child(placa.instancia(Materiais.personagem()))
	_texto(no, "LIGA / DESLIGA", 22, Color(0.7, 0.1, 0.1), Vector3(0, 0.5, 0.385), Vector3.ZERO, 0.0045)
	var c := MalhaLowPoly.new()
	c.viga(Vector3.ZERO, Vector3(0, 1.0, 0), Vector2(0.09, 0.09), METAL)
	c.esfera(Vector3(0, 1.08, 0), Vector3(0.15, 0.15, 0.15), Color(0.9, 0.12, 0.1), 8, 5)
	var cabo := _no(c)
	cabo.name = "Cabo"
	cabo.position = Vector3(0, 1.0, 0)
	cabo.rotation_degrees.x = -30.0
	no.add_child(cabo)
	return no


## Lata esmagada (final) ou vazia e amassada.
static func lata_esmagada() -> Node3D:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, 0, 0), 0.085, 0.022, 9, VERDE)
	m.cilindro(Vector3(0, 0.022, 0), 0.07, 0.006, 9, Color(0.78, 0.8, 0.84))
	m.caixa(Vector3(0.05, 0.015, 0.04), Vector3(0.09, 0.02, 0.05), VERDE.darkened(0.2), Vector3(8, 30, 10))
	return _no(m)


static func caixa_de_som() -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.8, 0), Vector3(1.0, 1.6, 0.8), Color(0.09, 0.09, 0.1))
	m.cilindro(Vector3(0, 0.5, 0.4), 0.36, 0.04, 10, Color(0.25, 0.25, 0.27), Vector3(90, 0, 0))
	m.cilindro(Vector3(0, 1.2, 0.4), 0.22, 0.04, 10, Color(0.25, 0.25, 0.27), Vector3(90, 0, 0))
	return _no(m)


## Barreira de obra listrada.
static func barreira() -> Node3D:
	var m := MalhaLowPoly.new()
	for y: float in [0.45, 0.9]:
		m.caixa(Vector3(0, y, 0), Vector3(2.4, 0.26, 0.08), Color(0.95, 0.93, 0.88))
		for i in 5:
			m.caixa(Vector3(-0.95 + i * 0.48, y, 0.045), Vector3(0.2, 0.26, 0.01), Color(0.92, 0.35, 0.1), Vector3(0, 0, 0))
	for x: float in [-1.0, 1.0]:
		m.caixa(Vector3(x, 0.55, 0), Vector3(0.1, 1.1, 0.4), Color(0.3, 0.3, 0.32))
	return _no(m)


static func carro(cor: Color) -> Node3D:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.62, 0), Vector3(1.75, 0.55, 3.9), cor)
	m.caixa(Vector3(0, 1.12, -0.2), Vector3(1.5, 0.5, 2.0), Color(0.12, 0.16, 0.2))
	m.caixa(Vector3(0, 1.4, -0.2), Vector3(1.45, 0.08, 1.8), cor.darkened(0.08))
	for z: float in [-1.25, 1.25]:
		for x: float in [-0.75, 0.75]:
			m.cilindro(Vector3(x - 0.12, 0.33, z), 0.33, 0.24, 8, Color(0.07, 0.07, 0.07), Vector3(0, 0, -90))
	for x: float in [-0.6, 0.6]:
		m.caixa(Vector3(x, 0.7, 1.96), Vector3(0.35, 0.16, 0.04), Color(1.0, 0.95, 0.75))
		m.caixa(Vector3(x, 0.7, -1.96), Vector3(0.35, 0.16, 0.04), Color(0.8, 0.1, 0.08))
	return _no(m)


## Pedaço de alambrado, a grade da pista.
static func alambrado() -> Node3D:
	var m := MalhaLowPoly.new()
	var ferro := Color(0.42, 0.44, 0.47)
	const LARGO := 2.6
	const ALTO := 2.05
	for x: float in [-LARGO, 0.0, LARGO]:
		m.viga(Vector3(x, 0, 0), Vector3(x, ALTO + 0.05, 0), Vector2(0.06, 0.06), ferro)
	m.viga(Vector3(-LARGO, ALTO, 0), Vector3(LARGO, ALTO, 0), Vector2(0.05, 0.05), ferro)
	for i in range(1, 18):  # losangos: arames a 45 graus nos dois sentidos, cortados na moldura
		var x := -LARGO + i * 0.4
		var de := maxf(x - ALTO, -LARGO)
		var ate := minf(x, LARGO)
		for vira: float in [1.0, -1.0]:
			m.viga(Vector3(de * vira, x - de, 0), Vector3(ate * vira, x - ate, 0), Vector2(0.012, 0.012), ferro.lightened(0.15))
	return m.instancia(Materiais.personagem())
