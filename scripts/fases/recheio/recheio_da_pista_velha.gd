class_name RecheioDaPistaVelha
extends RecheioDaFase
## Pista Velha: bairro de domingo à tarde largado no meio. Cadeira na calçada, gol de chinelo, varal,
## pipa enroscada. A imagem forte é a caixa d'água pintada de bode. A mobília da padaria, do bar, da
## garagem e da quadra fica nas zonas (ConstrutorDeBairro).

const CORES := [Color(0.92, 0.36, 0.3), Color(0.95, 0.76, 0.28), Color(0.3, 0.62, 0.72), Color(0.45, 0.68, 0.34)]
const MADEIRITE := Color(0.62, 0.46, 0.3)


func nomes_das_linhas() -> PackedStringArray:
	return ["VOLTA DO CARTEIRO", "ROLÊ DA PADARIA", "DOMINGO NA RUA", "FIM DE FEIRA"]


func fixos() -> void:
	_caixa_dagua_de_bode(pista._p(-14.6, 15.0))
	# De lado: a saída do skatista fica livre.
	nome_em = [Vector3(6.1, 0, 16.4), 0.0]
	vista_forte = [Vector3(1, 6.5, 1), Vector3(-14.6, 10, 15)]


func palcos_das_cutscenes() -> Array:
	return [[Vector3(0.2, 0, 12.8), Vector2(4.6, 3.8)], [Vector3(7.8, 0, 17.0), Vector2(1.8, 2.8)], [Vector3(3.8, 0, 19.0), Vector2(1.6, 1.6)], [Vector3(10.0, 0, 23.0), Vector2(8.0, 1.6)]]


func _caixa_dagua_de_bode(p: Vector3) -> void:
	var m := pista.malha
	var claro := Color(0.93, 0.9, 0.8)
	for x: float in [-1.6, 1.6]:
		for z: float in [-1.6, 1.6]:
			m.viga(p + Vector3(x * 1.25, 0, z * 1.25), p + Vector3(x, 8.0, z), Vector2(0.3, 0.3), ConstrutorDeCenario.COR_FERRUGEM)
			pista.colisao_caixa(p + Vector3(x * 1.2, 1.6, z * 1.2), Vector3(0.4, 3.2, 0.4))
	for y: float in [2.8, 5.4]:
		for lado: float in [-1.0, 1.0]:
			m.viga(p + Vector3(-1.8, y, lado * 1.8), p + Vector3(1.8, y, lado * 1.8), Vector2(0.14, 0.14), ConstrutorDeCenario.COR_METAL)
			m.viga(p + Vector3(lado * 1.8, y + 0.04, -1.8), p + Vector3(lado * 1.8, y + 0.04, 1.8), Vector2(0.14, 0.14), ConstrutorDeCenario.COR_METAL)
	m.cilindro(p + Vector3(0, 8.0, 0), 2.9, 4.2, 12, claro)
	m.cilindro(p + Vector3(0, 12.2, 0), 2.9, 1.1, 12, claro.darkened(0.15), Vector3.ZERO, 0.6)
	# O bode olha para a pista (norte-nordeste).
	var antigo := m.base
	m.base = pista._transformacao(p + Vector3(0, 10.0, 0), 145.0)
	for lado: float in [-1.0, 1.0]:
		var pontas := [Vector3(lado * 1.2, 2.6, 0.6), Vector3(lado * 2.6, 4.2, 0.2), Vector3(lado * 3.9, 4.0, -0.6), Vector3(lado * 4.4, 2.7, -0.4)]
		for i in 3:
			m.viga(pontas[i], pontas[i + 1], Vector2(0.75 - i * 0.18, 0.75 - i * 0.18), Color(0.5, 0.4, 0.3).lightened(0.08 * i))
		m.caixa(Vector3(lado * 3.1, 1.1, 0.6), Vector3(1.6, 0.5, 0.25), claro.darkened(0.12), Vector3(0, lado * -20, lado * -22))
		m.caixa(Vector3(lado * 1.05, 0.7, 2.75), Vector3(0.95, 0.75, 0.3), Color(0.98, 0.82, 0.25), Vector3(0, lado * 20, 0))
		m.caixa(Vector3(lado * 1.05, 0.7, 2.95), Vector3(0.7, 0.16, 0.2), Color(0.08, 0.07, 0.07), Vector3(0, lado * 20, 0))
		m.caixa(Vector3(lado * 0.35, -0.75, 3.35), Vector3(0.2, 0.2, 0.1), Color(0.2, 0.12, 0.12))
	m.caixa(Vector3(0, -0.6, 2.9), Vector3(1.5, 1.2, 0.8), Color(0.84, 0.72, 0.62))
	m.caixa(Vector3(0, -1.35, 3.0), Vector3(1.2, 0.14, 0.7), Color(0.3, 0.12, 0.12))
	m.cilindro(Vector3(0, -3.3, 2.6), 0.08, 1.5, 6, Color(0.55, 0.5, 0.44), Vector3.ZERO, 0.6)
	m.base = antigo
	letreiro(p + Vector3(0, 6.6, 0) + pista._transformacao(Vector3.ZERO, 145.0).basis.z * 2.6, 145.0, "PISTA VELHA", 110, Constantes.COR_VERDE_ACIDO)  # placa entre as pernas; o pixo está no tanque
	pista.grafite(p + Vector3(0, 10.1, 0) + pista._transformacao(Vector3.ZERO, -20.0).basis.z * 2.4, -20.0, "NÃO PARE DE REMAR", 130, Pixo.PRETO, 2.6)


# --- Peças de manobra ------------------------------------------------------------------------------------
func rampa(p: Vector3, rot: float) -> void:
	pista.rampa(p, rot, 3.0, 3.0, 0.95, MADEIRITE.darkened(0.2), MADEIRITE)
	for lado: float in [-1.0, 1.0]:
		miuda.cilindro(pista._transformacao(p, rot) * Vector3(lado * 1.0, 0, 2.7), 0.3, 0.2, 7, Color(0.08, 0.08, 0.09))


func trilho(a: Vector3, b: Vector3) -> void:
	pista.corrimao(a, b, 0.5)
	pista.malha.viga(a.lerp(b, 0.5), a.lerp(b, 0.5) + Vector3(0, 0.5, 0), Vector2(0.06, 0.06), ConstrutorDeCenario.COR_METAL.darkened(0.25))


## Banco de praça comprido de concreto, com a faixa pintada pelo bairro.
func borda(a: Vector3, b: Vector3) -> void:
	var cor: Color = CORES[rng.randi() % 4]
	pista.ledge(a, b, 0.45, 0.8, cor.lerp(Color(0.7, 0.66, 0.6), 0.45))


func salto(p: Vector3, rot: float) -> void:
	lombada(p, rot, 0.65, MADEIRITE, ConstrutorDeCenario.MAT_MADEIRA)


# --- Quebra ------------------------------------------------------------------------------------------------
func coisas_que_quebram() -> void:
	var caixote := MalhaLowPoly.new()
	for y: float in [0.08, 0.28, 0.48]:
		for lado: float in [-1.0, 1.0]:
			caixote.caixa(Vector3(0, y, lado * 0.27), Vector3(0.8, 0.13, 0.04), Color(0.72, 0.54, 0.34))
			caixote.caixa(Vector3(lado * 0.38, y, 0), Vector3(0.04, 0.13, 0.5), Color(0.66, 0.48, 0.3))
	for i in 5:
		caixote.esfera(Vector3(-0.24 + i * 0.12, 0.52, -0.1 + 0.2 * (i % 2)), Vector3(0.11, 0.1, 0.11), [Color(0.95, 0.5, 0.15), Color(0.85, 0.2, 0.15)][i % 2], 5, 3)
	quebraveis.tipo("caixote de feira", caixote, Color(0.72, 0.54, 0.34), "impacto", 1.2)
	var vaso := MalhaLowPoly.new()
	vaso.cilindro(Vector3.ZERO, 0.2, 0.42, 7, Color(0.75, 0.38, 0.24), Vector3.ZERO, 0.32)
	for i in 5:
		var a := TAU * i / 5.0
		vaso.viga(Vector3(0, 0.4, 0), Vector3(cos(a) * 0.35, 0.95, sin(a) * 0.35), Vector2(0.1, 0.04), Color(0.35, 0.62, 0.25))
	quebraveis.tipo("vaso", vaso, Color(0.75, 0.38, 0.24), "impacto_forte", 1.8)
	var lixo := MalhaLowPoly.new()
	lixo.cilindro(Vector3.ZERO, 0.27, 0.75, 8, Color(0.5, 0.53, 0.55), Vector3.ZERO, 0.33)
	lixo.cilindro(Vector3(0.05, 0.75, 0), 0.36, 0.07, 8, Color(0.4, 0.42, 0.45), Vector3(0, 0, 8))
	quebraveis.tipo("lata de lixo", lixo, Color(0.55, 0.58, 0.6), "impacto", 0.9)
	var placa := MalhaLowPoly.new()
	for lado: float in [-1.0, 1.0]:
		placa.caixa(Vector3(0, 0.45, lado * 0.17), Vector3(0.65, 0.95, 0.04), Color(0.94, 0.9, 0.76), Vector3(lado * -18, 0, 0))
	placa.caixa(Vector3(0, 0.55, 0.19), Vector3(0.45, 0.1, 0.02), Color(0.85, 0.2, 0.15), Vector3(-18, 0, 0))
	quebraveis.tipo("placa de promoção", placa, Color(0.94, 0.9, 0.76), "impacto", 1.5)


# --- Enfeites -------------------------------------------------------------------------------------------------
func enfeites() -> void:
	enfeite("pipa enroscada", 6, true, _pipa)
	enfeite("cadeira de praia", 9, true, _cadeira)
	enfeite("banca de jornal", 2, true, _banca, Vector3(2.4, 2.4, 1.6), 1.8)
	enfeite("gol de chinelo", 5, false, _gol)
	enfeite("bacia de roupa", 5, true, _bacia)
	enfeite("bola murcha", 7, false, _bola)
	enfeite("gaiola vazia", 4, true, _gaiola)
	enfeite("caixa de som do churrasco", 4, true, _som)
	enfeite("bicicleta sem roda", 5, true, _bicicleta)
	enfeite("amarelinha", 4, false, _amarelinha, Vector3.ZERO, 1.6)
	enfeite("sofá na calçada", 4, true, _sofa, Vector3(2.0, 0.8, 0.9), 1.5)
	enfeite("churrasqueira de roda", 3, true, _churrasqueira)
	enfeite("carrinho de feira", 5, true, _carrinho)
	enfeite("tênis na pilha", 6, true, _tenis)


func _pipa(m: MalhaLowPoly, v: int) -> void:
	m.viga(Vector3.ZERO, Vector3(0, 4.2, 0), Vector2(0.06, 0.06), Color(0.4, 0.4, 0.42))
	for i in 3:
		m.viga(Vector3(-0.6, 3.5 + i * 0.3, 0), Vector3(0.6, 3.5 + i * 0.3, 0), Vector2(0.03, 0.03), Color(0.6, 0.6, 0.62))
	var c: Color = CORES[v]
	var o := Vector3(0.3, 4.0, 0.1)
	for n: Vector3 in [Vector3.BACK, Vector3.FORWARD]:
		m.quad(o + Vector3(0, 0.6, 0), o + Vector3(0.45, 0, 0), o + Vector3(0, -0.6, 0), o + Vector3(-0.45, 0, 0), c, n)
	for i in 5:
		m.caixa(o + Vector3(0.12 * sin(i * 1.7), -0.8 - i * 0.28, 0), Vector3(0.22, 0.1, 0.02), CORES[(v + i) % 4], Vector3(0, 0, i * 40))


func _cadeira(m: MalhaLowPoly, v: int) -> void:
	var metal := Color(0.75, 0.75, 0.74)
	for x: float in [-0.32, 0.32]:
		m.viga(Vector3(x, 0, 0.3), Vector3(x, 0.55, -0.3), Vector2(0.04, 0.04), metal)
		m.viga(Vector3(x, 0, -0.3), Vector3(x, 0.4, 0.3), Vector2(0.04, 0.04), metal)
		m.viga(Vector3(x, 0.4, -0.15), Vector3(x, 1.0, -0.42), Vector2(0.04, 0.04), metal)
	for i in 5:
		m.caixa(Vector3(-0.26 + i * 0.13, 0.36, 0.06), Vector3(0.12, 0.03, 0.5), CORES[v] if i % 2 == 0 else Color(0.94, 0.92, 0.84))
		m.caixa(Vector3(-0.26 + i * 0.13, 0.7, -0.27), Vector3(0.12, 0.62, 0.03), CORES[v] if i % 2 == 0 else Color(0.94, 0.92, 0.84), Vector3(-24, 0, 0))


func _banca(m: MalhaLowPoly, v: int) -> void:
	m.caixa(Vector3(0, 1.2, -0.1), Vector3(2.4, 2.4, 1.4), CORES[(v + 2) % 4].darkened(0.25))
	m.caixa(Vector3(0, 2.5, 0.2), Vector3(2.7, 0.14, 2.1), CORES[v])
	for l in 3:
		for c in 6:
			m.caixa(Vector3(-0.95 + c * 0.38, 0.6 + l * 0.52, 0.63), Vector3(0.3, 0.42, 0.03), CORES[(l * 2 + c) % 4].lightened(0.15 * (c % 2)))
			m.caixa(Vector3(-0.95 + c * 0.38, 0.7 + l * 0.52, 0.65), Vector3(0.24, 0.08, 0.02), Color(0.1, 0.09, 0.1))


func _gol(m: MalhaLowPoly, v: int) -> void:
	for x: float in [-1.1, 1.1]:
		m.caixa(Vector3(x, 0.05, 0), Vector3(0.14, 0.05, 0.34), CORES[v], Vector3(0, 14 * x, 0))
		m.caixa(Vector3(x + 0.2, 0.05, 0.05), Vector3(0.14, 0.05, 0.34), CORES[v], Vector3(0, -10 * x, 0))
	m.caixa(Vector3(0, 0.03, 0), Vector3(2.0, 0.01, 0.07), Color(0.95, 0.95, 0.9))
	m.esfera(Vector3(0.4, 0.14, 1.2), Vector3(0.15, 0.14, 0.15), Color(0.92, 0.9, 0.84), 6, 4)


func _bacia(m: MalhaLowPoly, v: int) -> void:
	m.cilindro(Vector3.ZERO, 0.32, 0.28, 9, CORES[(v + 1) % 4], Vector3.ZERO, 0.45)
	for i in 4:
		m.caixa(Vector3(-0.15 + i * 0.1, 0.3, 0.08 * (i % 2)), Vector3(0.28, 0.12, 0.22), CORES[(v + i) % 4].lightened(0.2), Vector3(20 * i, 30 * i, 10))
	m.caixa(Vector3(0.7, 0.1, 0.1), Vector3(0.22, 0.12, 0.12), Color(0.4, 0.6, 0.9))


func _bola(m: MalhaLowPoly, v: int) -> void:
	m.esfera(Vector3(0, 0.1, 0), Vector3(0.19, 0.11, 0.19), [Color(0.95, 0.5, 0.15), Color(0.92, 0.9, 0.85), CORES[0], CORES[2]][v], 7, 4)
	m.caixa(Vector3(0, 0.2, 0), Vector3(0.12, 0.02, 0.12), Color(0.1, 0.1, 0.1))


func _gaiola(m: MalhaLowPoly, _v: int) -> void:
	m.viga(Vector3.ZERO, Vector3(0, 1.9, 0), Vector2(0.05, 0.05), Color(0.45, 0.33, 0.2))
	for i in 8:
		var a := TAU * i / 8.0
		m.viga(Vector3(cos(a) * 0.25, 1.35, 0.3 + sin(a) * 0.25), Vector3(cos(a) * 0.25, 1.85, 0.3 + sin(a) * 0.25), Vector2(0.02, 0.02), Color(0.8, 0.78, 0.6))
	for y: float in [1.33, 1.86]:
		m.cilindro(Vector3(0, y, 0.3), 0.28, 0.04, 8, Color(0.6, 0.45, 0.25))
	m.caixa(Vector3(0.24, 1.55, 0.55), Vector3(0.18, 0.3, 0.02), Color(0.8, 0.78, 0.6), Vector3(0, 60, 0))


func _som(m: MalhaLowPoly, v: int) -> void:
	m.caixa(Vector3(0, 0.55, 0), Vector3(0.7, 1.1, 0.5), Color(0.13, 0.12, 0.14))
	for y: float in [0.34, 0.8]:
		m.cilindro(Vector3(0, y, 0.24), 0.2, 0.04, 9, CORES[v], Vector3(90, 0, 0))
		m.cilindro(Vector3(0, y, 0.27), 0.08, 0.04, 6, Color(0.05, 0.05, 0.05), Vector3(90, 0, 0))
	m.cilindro(Vector3(0.15, 1.1, 0), 0.05, 0.2, 5, Color(0.35, 0.8, 0.3))


func _bicicleta(m: MalhaLowPoly, v: int) -> void:
	var c: Color = CORES[v]
	m.tubo(Vector3(-0.5, 0.33, -0.03), 0.33, 0.27, 0.06, 10, Color(0.1, 0.1, 0.1), Vector3(90, 0, 0))
	var a := Vector3(-0.5, 0.33, 0)
	var b := Vector3(-0.15, 0.8, 0)
	var d := Vector3(0.35, 0.78, 0)
	for par: Array in [[a, b], [b, d], [a, Vector3(0, 0.3, 0)], [Vector3(0, 0.3, 0), d], [d, Vector3(0.5, 0.05, 0)], [b, Vector3(0, 0.3, 0)]]:
		m.viga(par[0], par[1], Vector2(0.05, 0.05), c)
	m.caixa(b + Vector3(0, 0.08, 0), Vector3(0.24, 0.06, 0.12), Color(0.1, 0.1, 0.1))
	m.viga(d + Vector3(0, 0.15, -0.25), d + Vector3(0, 0.15, 0.25), Vector2(0.04, 0.04), Color(0.7, 0.7, 0.7))


func _amarelinha(m: MalhaLowPoly, v: int) -> void:
	var giz: Color = [Color(0.95, 0.95, 0.9), Color(0.95, 0.75, 0.8), Color(0.75, 0.9, 0.95), Color(0.95, 0.92, 0.6)][v]
	var casas := [Vector2(0, 0), Vector2(0, 1), Vector2(-0.5, 2), Vector2(0.5, 2), Vector2(0, 3), Vector2(-0.5, 4), Vector2(0.5, 4), Vector2(0, 5)]
	for c: Vector2 in casas:
		var o := Vector3(c.x * 0.75, 0.035, c.y * 0.7 - 1.75)
		for lado: float in [-1.0, 1.0]:
			m.caixa(o + Vector3(lado * 0.34, 0, 0), Vector3(0.05, 0.01, 0.68), giz)
			m.caixa(o + Vector3(0, 0, lado * 0.33), Vector3(0.7, 0.016, 0.032), giz)


func _sofa(m: MalhaLowPoly, v: int) -> void:
	var c: Color = [Color(0.55, 0.3, 0.26), Color(0.42, 0.45, 0.3), Color(0.35, 0.4, 0.5), Color(0.6, 0.5, 0.32)][v]
	m.caixa(Vector3(0, 0.25, 0), Vector3(1.98, 0.42, 0.9), c)
	m.caixa(Vector3(0, 0.7, -0.35), Vector3(1.96, 0.75, 0.24), c.darkened(0.12), Vector3(-8, 0, 0))
	for x: float in [-0.95, 0.95]:
		m.caixa(Vector3(x, 0.45, 0), Vector3(0.22, 0.55, 0.96), c.darkened(0.2))
	m.caixa(Vector3(-0.4, 0.49, 0.08), Vector3(0.75, 0.12, 0.6), c.lightened(0.1), Vector3(0, 0, 4))
	m.caixa(Vector3(0.45, 0.5, 0.1), Vector3(0.3, 0.05, 0.25), Color(0.9, 0.85, 0.7), Vector3(0, 25, 0))


func _churrasqueira(m: MalhaLowPoly, _v: int) -> void:
	m.cilindro(Vector3(0, 0.55, 0), 0.28, 0.3, 8, Color(0.2, 0.2, 0.22), Vector3.ZERO, 0.42)
	for i in 3:
		var a := TAU * i / 3.0
		m.viga(Vector3(cos(a) * 0.35, 0, sin(a) * 0.35), Vector3(cos(a) * 0.15, 0.6, sin(a) * 0.15), Vector2(0.04, 0.04), Color(0.4, 0.4, 0.42))
	for i in 5:
		m.caixa(Vector3(-0.25 + i * 0.12, 0.88, 0), Vector3(0.02, 0.02, 0.7), Color(0.6, 0.6, 0.6))
	for i in 3:
		m.caixa(Vector3(-0.15 + i * 0.16, 0.91, 0.05), Vector3(0.08, 0.06, 0.24), Color(0.35, 0.16, 0.1))


func _carrinho(m: MalhaLowPoly, v: int) -> void:
	var c: Color = CORES[v]
	for i in 5:
		m.caixa(Vector3(-0.22 + i * 0.11, 0.55, 0.16), Vector3(0.02, 0.7, 0.02), c)
		m.caixa(Vector3(-0.22 + i * 0.11, 0.55, -0.16), Vector3(0.02, 0.7, 0.02), c)
	for y: float in [0.22, 0.55, 0.88]:
		m.caixa(Vector3(0, y, 0.16), Vector3(0.48, 0.02, 0.02), c)
		m.caixa(Vector3(0, y, -0.16), Vector3(0.48, 0.02, 0.02), c)
	m.viga(Vector3(0, 0.88, -0.16), Vector3(0, 1.15, -0.4), Vector2(0.04, 0.04), c.darkened(0.2))
	for x: float in [-0.26, 0.26]:
		m.cilindro(Vector3(x, 0.12, -0.1), 0.12, 0.04, 8, Color(0.1, 0.1, 0.1), Vector3(0, 0, 90))
	m.caixa(Vector3(0, 0.6, 0), Vector3(0.36, 0.6, 0.24), Color(0.4, 0.62, 0.28), Vector3(4, 0, 6))


func _tenis(m: MalhaLowPoly, v: int) -> void:
	for i in 4:
		var c: Color = CORES[(v + i) % 4]
		var o := Vector3(0.2 * sin(i * 2.0), 0.07 + 0.12 * (i / 2), 0.2 * cos(i * 2.0))
		m.caixa(o, Vector3(0.13, 0.09, 0.34), c, Vector3(0, i * 70, 0))
		m.caixa(o - Vector3(0, 0.05, 0), Vector3(0.15, 0.04, 0.37), Color(0.94, 0.93, 0.88), Vector3(0, i * 70, 0))


# --- Acontece sozinho ---------------------------------------------------------------------------------------------
func coisas_que_acontecem() -> void:
	var carro := acontece("alarme de carro", Acontecimentos.Tipo.ALARME, false, _carro, {"cor": Color(1.0, 0.6, 0.1), "som": "sirene", "chama": true}, 2.4)
	if carro != Vector3.INF:
		pista.colisao_caixa(carro + Vector3(0, 0.7, 0), Vector3(1.8, 1.4, 4.0), acontecimentos.lista[-1]["no"].rotation_degrees.y)
	for i in 2:
		acontece("pombos", Acontecimentos.Tipo.REVOADA, false, _pombos, {"cor": Color(0.62, 0.64, 0.7), "som": "manobra"}, 1.6)
	acontece("varal caindo", Acontecimentos.Tipo.TOMBA, false, _varal, {"dano": 4.0, "alcance": 2.8, "raio": 1.8, "som": "impacto"}, 2.0)
	acontece("portão batendo", Acontecimentos.Tipo.VAIVEM, true, _portao, {"som": "impacto", "graus": 80.0}, 1.6)


func _carro(m: MalhaLowPoly, _v: int) -> void:
	var c := Color(0.75, 0.68, 0.3)
	m.caixa(Vector3(0, 0.6, 0), Vector3(1.8, 0.65, 4.0), c)
	m.caixa(Vector3(0, 1.15, -0.2), Vector3(1.6, 0.55, 2.1), c.darkened(0.12))
	for z: float in [0.86, -1.26]:
		m.caixa(Vector3(0, 1.15, z), Vector3(1.45, 0.4, 0.04), Color(0.14, 0.18, 0.22))
	for x: float in [-0.86, 0.86]:
		m.caixa(Vector3(x * 0.94, 1.15, -0.2), Vector3(0.03, 0.36, 1.8), Color(0.14, 0.18, 0.22))
		for z: float in [-1.25, 1.25]:
			m.cilindro(Vector3(x, 0.32, z), 0.32, 0.2, 8, Color(0.07, 0.07, 0.07), Vector3(0, 0, 90))
		m.caixa(Vector3(x * 0.65, 0.66, 2.0), Vector3(0.34, 0.18, 0.04), Color(1.0, 0.75, 0.3))


func _pombos(m: MalhaLowPoly, _v: int) -> void:
	for i in 9:
		var o := Vector3(sin(i * 2.4) * 1.3, 0, cos(i * 1.7) * 1.3)
		var c := Color(0.5, 0.52, 0.58).lightened(0.1 * (i % 3))
		m.esfera(o + Vector3(0, 0.15, 0), Vector3(0.1, 0.1, 0.17), c, 5, 3)
		m.esfera(o + Vector3(0, 0.29, 0.13), Vector3(0.06, 0.07, 0.06), Color(0.3, 0.45, 0.42), 4, 3)


func _varal(m: MalhaLowPoly, _v: int) -> void:
	for x: float in [-2.0, 2.0]:
		m.viga(Vector3(x, 0, 0), Vector3(x, 2.4, 0), Vector2(0.08, 0.08), Color(0.5, 0.36, 0.22))
	m.viga(Vector3(-2.0, 2.3, 0), Vector3(2.0, 2.3, 0), Vector2(0.02, 0.02), Color(0.9, 0.9, 0.9))
	for i in 6:
		m.caixa(Vector3(-1.6 + i * 0.64, 1.85 - 0.12 * (i % 2), 0), Vector3(0.5, 0.75 + 0.2 * (i % 2), 0.03), CORES[i % 4].lightened(0.12))


func _portao(m: MalhaLowPoly, _v: int) -> void:
	m.viga(Vector3.ZERO, Vector3(0, 2.0, 0), Vector2(0.12, 0.12), Color(0.35, 0.35, 0.37))
	for i in 6:
		m.viga(Vector3(0.25 + i * 0.26, 0.15, 0), Vector3(0.25 + i * 0.26, 1.8, 0), Vector2(0.04, 0.04), Color(0.3, 0.5, 0.35))
	for y: float in [0.2, 1.0, 1.75]:
		m.viga(Vector3(0.05, y, 0), Vector3(1.6, y, 0), Vector2(0.05, 0.05), Color(0.3, 0.5, 0.35))


# --- Objetos do bairro (tema) ---------------------------------------------------------------------------------------
func objetos_do_tema() -> void:
	var plastico := Color(0.92, 0.9, 0.84)
	var preto := Color(0.1, 0.1, 0.11)
	var ferro := Color(0.42, 0.42, 0.45)
	var tijolo := Color(0.72, 0.36, 0.24)
	tema.tipo("orelhão", [["c", Vector3(0, 0, -0.1), 0.07, 2.0, ferro], ["e", Vector3(0, 1.75, 0.05), Vector3(0.52, 0.55, 0.5), null], ["e", Vector3(0, 1.62, 0.22), Vector3(0.42, 0.42, 0.42), preto],
		["x", Vector3(0, 1.45, 0.42), Vector3(0.34, 0.5, 0.2), Color(0.3, 0.4, 0.6)], ["x", Vector3(-0.1, 1.5, 0.54), Vector3(0.08, 0.34, 0.08), preto], ["v", Vector3(-0.1, 1.34, 0.56), Vector3(0.12, 0.7, 0.6), 0.03, preto]],
		[Color(0.95, 0.62, 0.12), Color(0.2, 0.5, 0.82)], {"solido": Vector3(0.7, 2.0, 0.7), "encostado": true})
	var mesa: Array = [["x", Vector3(0, 0.72, 0), Vector3(0.95, 0.06, 0.95), null], ["x", Vector3(0, 0.76, 0), Vector3(0.5, 0.02, 0.5), plastico]]
	for lado in 4:
		var a := TAU * lado / 4.0
		var d := Vector3(sin(a), 0, cos(a))
		var canto := d.rotated(Vector3.UP, 0.78)
		mesa.append(["v", canto * 0.6, canto * 0.5 + Vector3(0, 0.7, 0), 0.07, null])
		if lado == 3:
			# A quarta cadeira caiu.
			mesa.append(["x", d * 1.35 + Vector3(0, 0.22, 0), Vector3(0.46, 0.44, 0.06), plastico, Vector3(78, 90, 0)])
			mesa.append(["x", d * 1.2 + Vector3(0, 0.2, 0), Vector3(0.44, 0.06, 0.44), plastico, Vector3(0, 0, 84)])
			continue
		mesa.append(["x", d * 0.95 + Vector3(0, 0.42, 0), Vector3(0.46, 0.06, 0.46), plastico, Vector3(0, rad_to_deg(a), 0)])
		mesa.append(["x", d * 1.19 + Vector3(0, 0.68, 0), Vector3(0.46, 0.5, 0.06), plastico, Vector3(8, rad_to_deg(a), 0)])
		for l: float in [-0.19, 0.19]:
			var pe := d.cross(Vector3.UP) * l
			mesa.append(["v", d * 0.95 + pe, d * 1.0 + pe + Vector3(0, 0.4, 0), 0.06, plastico])
	for g: Vector2 in [Vector2(-0.2, 0.15), Vector2(0.12, -0.22), Vector2(0.25, 0.1)]:
		mesa.append(["c", Vector3(g.x, 0.78, g.y), 0.05, 0.24, Color(0.42, 0.24, 0.08), 0.03])
	tema.tipo("mesa de bar", mesa, [Color(0.95, 0.76, 0.16), Color(0.86, 0.2, 0.16)], {"solido": Vector3(1.0, 0.8, 1.0), "folga": 1.7})
	var varal: Array = [["v", Vector3(-1.9, 0, 0), Vector3(-1.9, 2.3, 0), 0.09, Color(0.5, 0.36, 0.22)], ["v", Vector3(1.9, 0, 0), Vector3(1.9, 2.3, 0), 0.09, Color(0.5, 0.36, 0.22)],
		["v", Vector3(-1.9, 2.2, 0), Vector3(1.9, 2.2, 0), 0.025, plastico]]
	for i in 6:
		varal.append(["x", Vector3(-1.45 + i * 0.58, 1.82 - 0.1 * (i % 3), 0.02 * (i % 2)), Vector3(0.46, 0.7 + 0.2 * (i % 3), 0.04), (CORES[(i * 3 + 1) % 4] as Color).lightened(0.15 * (i % 2))])
	tema.tipo("varal de quintal", varal, [Color.WHITE], {"folga": 2.0, "encostado": true})
	var fusca: Array = [["x", Vector3(0, 0.72, 0), Vector3(1.6, 0.5, 3.7), null], ["x", Vector3(0, 1.2, -0.15), Vector3(1.4, 0.55, 1.8), null], ["x", Vector3(0, 1.2, 0.77), Vector3(1.2, 0.4, 0.06), preto],
		["x", Vector3(0, 1.2, -1.07), Vector3(1.2, 0.4, 0.06), preto], ["x", Vector3(0.71, 1.2, -0.15), Vector3(0.05, 0.38, 1.5), preto], ["x", Vector3(-0.71, 1.2, -0.15), Vector3(0.05, 0.38, 1.5), preto],
		["x", Vector3(0.1, 1.02, 1.42), Vector3(1.35, 0.06, 0.95), Color(0.5, 0.3, 0.18), Vector3(-24, 3, 0)], ["x", Vector3(0, 0.52, 1.92), Vector3(1.6, 0.14, 0.12), ferro], ["x", Vector3(0, 0.52, -1.9), Vector3(1.6, 0.14, 0.12), ferro]]
	for x: float in [-0.62, 0.62]:
		fusca.append(["c", Vector3(x, 0.78, 1.86), 0.14, 0.05, Color(0.95, 0.92, 0.7), -1.0, Vector3(90, 0, 0)])
		for z: float in [-1.15, 1.15]:
			for k in 2:
				fusca.append(["x", Vector3(x, 0.12 + k * 0.22, z), Vector3(0.42, 0.2, 0.3), tijolo, Vector3(0, k * 14, 0)])
	tema.tipo("carro no tijolo", fusca, [Color(0.36, 0.56, 0.62), Color(0.78, 0.66, 0.36), Color(0.62, 0.3, 0.24)], {"solido": Vector3(1.7, 1.4, 3.9), "folga": 2.3})
	var madeira := Color(0.45, 0.33, 0.22)
	var poste: Array = [["c", Vector3.ZERO, 0.16, 6.6, Color(0.56, 0.54, 0.5), 0.11], ["x", Vector3(0, 6.0, 0), Vector3(1.9, 0.12, 0.12), madeira], ["x", Vector3(0, 5.4, 0), Vector3(1.5, 0.12, 0.12), madeira],
		["c", Vector3(0.36, 4.3, 0.1), 0.24, 0.7, ferro], ["x", Vector3(0, 1.5, 0.17), Vector3(0.26, 0.4, 0.06), Color(0.95, 0.9, 0.55), Vector3(0, 0, 6)], ["x", Vector3(0, 2.05, 0.16), Vector3(0.3, 0.42, 0.06), Color(0.9, 0.5, 0.5), Vector3(0, 0, -5)]]
	for i in 7:
		# O bolo de fio que ninguém sabe de quem é.
		poste.append(["v", Vector3(0.5 * sin(i * 1.9), 4.9 + 0.12 * i, 0.32 * cos(i * 2.3)), Vector3(0.52 * sin(i * 1.9 + 2.2), 5.1 + 0.08 * i, 0.34 * cos(i * 2.3 + 2.0)), 0.04, preto])
	for i in 4:
		poste.append(["v", Vector3(-0.8 + i * 0.5, 6.1, 0), Vector3(-1.5 + i * 0.95, 3.2 + 0.5 * i, 0.5), 0.03, preto])
	tema.tipo("poste com fio embolado", poste, [Color.WHITE], {"solido": Vector3(0.35, 5.0, 0.35), "encostado": true})
	var lixo: Array = [["x", Vector3(0, 0.55, 0), Vector3(1.5, 0.9, 0.8), null], ["x", Vector3(0, 1.05, -0.2), Vector3(1.56, 0.08, 0.85), null, Vector3(-26, 0, 0)], ["x", Vector3(0, 0.7, 0.42), Vector3(0.5, 0.3, 0.04), plastico]]
	for i in 5:
		lixo.append(["e", Vector3(-1.1 + i * 0.52, 0.24, 0.72 - 0.2 * (i % 2)), Vector3(0.32, 0.28 + 0.06 * (i % 2), 0.3), [preto, Color(0.2, 0.32, 0.5)][i % 2]])
	tema.tipo("lixeira com sacos", lixo, [Color(0.24, 0.42, 0.28), Color(0.55, 0.34, 0.2)], {"solido": Vector3(1.6, 1.1, 0.9), "folga": 1.4, "encostado": true})
	var obra: Array = [["c", Vector3(-0.5, 0, 0), 1.15, 0.75, Color(0.82, 0.7, 0.48), 0.1], ["c", Vector3(0.75, 0, -0.35), 0.75, 0.5, Color(0.5, 0.48, 0.46), 0.08],
		["v", Vector3(-0.6, 0.5, 0.1), Vector3(-0.1, 1.55, -0.35), 0.06, Color(0.6, 0.42, 0.24)], ["x", Vector3(-0.63, 0.5, 0.12), Vector3(0.26, 0.34, 0.05), ferro, Vector3(24, 24, 0)]]
	for i in 9:
		obra.append(["x", Vector3(0.75 + 0.26 * (i % 3), 0.1 + 0.18 * (i / 3), 0.75), Vector3(0.24, 0.16, 0.5), tijolo.darkened(0.12 * (i % 2)), Vector3(0, 6 * (i / 3), 0)])
	tema.tipo("entulho de obra", obra, [Color.WHITE], {"folga": 1.7})
	var feira: Array = [["x", Vector3(0, 0.8, 0), Vector3(2.44, 0.1, 1.13), Color(0.62, 0.44, 0.28)], ["x", Vector3(0, 0.45, 0.5), Vector3(2.3, 0.6, 0.05), null]]
	for x: float in [-1.15, 1.15]:
		for z: float in [-0.5, 0.5]:
			feira.append(["v", Vector3(x, 0, z), Vector3(x, 2.15, z), 0.076, Color(0.6, 0.42, 0.26)])
	for i in 6:
		feira.append(["x", Vector3(-1.1 + i * 0.44, 2.22, 0), Vector3(0.44, 0.06, 1.7), null if i % 2 == 0 else plastico, Vector3(12, 0, 0)])
	var frutas := [Color(0.95, 0.52, 0.12), Color(0.82, 0.18, 0.14), Color(0.4, 0.66, 0.24), Color(0.96, 0.82, 0.24)]
	for i in 8:
		feira.append(["e", Vector3(-0.95 + (i % 4) * 0.62, 0.95, -0.2 + 0.4 * (i / 4)), Vector3(0.2, 0.14, 0.17), frutas[i % 4]])
	tema.tipo("barraca de feira", feira, [Color(0.86, 0.24, 0.18), Color(0.2, 0.52, 0.7)], {"solido": Vector3(2.4, 0.9, 1.1), "folga": 1.9})
	# Miudezas que cabem em qualquer canto.
	var esquina: Array = [["x", Vector3(-0.25, 0.16, 0), Vector3(0.5, 0.3, 0.38), null], ["x", Vector3(-0.22, 0.47, 0.02), Vector3(0.5, 0.3, 0.38), null, Vector3(0, 9, 0)], ["c", Vector3(0.42, 0, 0.1), 0.17, 0.5, ferro, 0.2], ["c", Vector3(0.42, 0.5, 0.1), 0.22, 0.06, Color(0.62, 0.44, 0.28)]]
	for i in 6:
		esquina.append(["c", Vector3(-0.38 + (i % 3) * 0.16, 0.62, -0.06 + (i / 3) * 0.16), 0.045, 0.24, Color(0.42, 0.24, 0.08), 0.03])
	tema.tipo("engradado e banquinho", esquina, [Color(0.86, 0.2, 0.16), Color(0.95, 0.76, 0.16)], {"folga": 0.6})
	var saco: Array = []
	for i in 4:
		saco.append(["e", Vector3(0.36 * sin(i * 1.8), 0.27 + 0.16 * (i / 3), 0.3 * cos(i * 1.8)), Vector3(0.32, 0.3, 0.3), [preto, Color(0.2, 0.32, 0.5), Color(0.75, 0.74, 0.7)][i % 3]])
		saco.append(["x", Vector3(0.36 * sin(i * 1.8), 0.6 + 0.16 * (i / 3), 0.3 * cos(i * 1.8)), Vector3(0.12, 0.1, 0.12), preto])
	saco.append(["x", Vector3(0.5, 0.35, -0.35), Vector3(0.06, 0.8, 0.5), Color(0.5, 0.36, 0.22), Vector3(0, 0, 18)])
	tema.tipo("sacos de lixo", saco, [Color.WHITE], {"folga": 0.6})
	# Paredes.
	var portao: Array = [["x", Vector3(0, 1.3, 0.07), Vector3(2.5, 2.6, 0.14), ferro.darkened(0.3)], ["x", Vector3(0, 2.62, 0.14), Vector3(2.7, 0.34, 0.3), ferro]]
	for i in 11:
		portao.append(["x", Vector3(0, 0.2 + i * 0.22, 0.15), Vector3(2.3, 0.17, 0.05), null])
	tema.na_parede("porta de aço", portao, [Color(0.5, 0.56, 0.58), Color(0.32, 0.46, 0.6), Color(0.62, 0.5, 0.34)])
	var relogios: Array = [["x", Vector3(0, 1.5, 0.08), Vector3(1.3, 0.95, 0.16), ferro.lightened(0.2)], ["v", Vector3(0.5, 1.95, 0.1), Vector3(0.5, 3.0, 0.1), 0.08, ferro]]
	for i in 6:
		relogios.append(["x", Vector3(-0.42 + (i % 3) * 0.42, 1.28 + (i / 3) * 0.44, 0.17), Vector3(0.3, 0.34, 0.04), Color(0.2, 0.24, 0.26)])
		relogios.append(["c", Vector3(-0.42 + (i % 3) * 0.42, 1.31 + (i / 3) * 0.44, 0.18), 0.1, 0.04, plastico, -1.0, Vector3(90, 0, 0)])
	tema.na_parede("relógios de luz", relogios)
	var janela: Array = [["x", Vector3(0, 1.75, 0.07), Vector3(1.6, 1.3, 0.14), plastico], ["x", Vector3(0, 1.75, 0.13), Vector3(1.4, 1.1, 0.06), Color(0.2, 0.26, 0.3)]]
	for i in 7:
		janela.append(["x", Vector3(-0.6 + i * 0.2, 1.75, 0.2), Vector3(0.04, 1.2, 0.04), null])
	for i in 3:
		janela.append(["c", Vector3(-0.5 + i * 0.5, 1.1, 0.26), 0.13, 0.2, tijolo, 0.17])
		janela.append(["e", Vector3(-0.5 + i * 0.5, 1.42, 0.26), Vector3(0.17, 0.18, 0.16), Color(0.32, 0.58, 0.26)])
	tema.na_parede("janela com grade", janela, [Color(0.25, 0.45, 0.4), Color(0.6, 0.26, 0.2)])
