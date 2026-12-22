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
	_caixa_dagua_de_bode(pista._p(-19.0, 20.0))
	# De lado: a saída do skatista fica livre.
	nome_em = [Vector3(6.1, 0, 20.0), 0.0]
	vista_forte = [Vector3(-3, 6.5, 6), Vector3(-19, 10, 20)]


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
			m.viga(p + Vector3(lado * 1.8, y, -1.8), p + Vector3(lado * 1.8, y, 1.8), Vector2(0.14, 0.14), ConstrutorDeCenario.COR_METAL)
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
	letreiro(p + Vector3(0, 6.6, 0) + pista._transformacao(Vector3.ZERO, 145.0).basis.z * 2.6, 145.0, "PISTA VELHA", 110, Constantes.COR_VERDE_ACIDO)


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
			m.caixa(o + Vector3(0, 0, lado * 0.33), Vector3(0.7, 0.01, 0.05), giz)


func _sofa(m: MalhaLowPoly, v: int) -> void:
	var c: Color = [Color(0.55, 0.3, 0.26), Color(0.42, 0.45, 0.3), Color(0.35, 0.4, 0.5), Color(0.6, 0.5, 0.32)][v]
	m.caixa(Vector3(0, 0.25, 0), Vector3(2.0, 0.42, 0.9), c)
	m.caixa(Vector3(0, 0.7, -0.35), Vector3(2.0, 0.75, 0.24), c.darkened(0.12), Vector3(-8, 0, 0))
	for x: float in [-0.95, 0.95]:
		m.caixa(Vector3(x, 0.45, 0), Vector3(0.2, 0.55, 0.9), c.darkened(0.2))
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
