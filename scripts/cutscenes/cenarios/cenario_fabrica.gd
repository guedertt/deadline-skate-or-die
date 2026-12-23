class_name CenarioFabrica
extends CenarioDeCutscene
## A linha de engarrafamento da Glub: duas esteiras cheias de lata, a calha por onde o lixo da usina entra nos
## tonéis, o cano que dá no Glub Park e, no fundo, a alavanca geral. O chão é y = 0 e a esteira anda para +Z.

const MEIA := Vector2(15.0, 22.0)
const ALTURA := 9.0
## Boca do cano por onde a turma chega (parede do fundo, z negativo).
const BOCA := Vector3(-8.0, 3.2, -21.0)
const LUGAR_DA_ALAVANCA := Vector3(1.6, 0, 16.4)
const X_DAS_ESTEIRAS := [-4.2, 4.2]
const PASSO := 1.1

var ligada := true
var _latas: Array[Node3D] = []
var _barris: Array[Node3D] = []
var _tempo := 0.0


func construir() -> void:
	var m := MalhaLowPoly.new()
	var concreto := Color(0.42, 0.45, 0.44)
	m.material = ConstrutorDeCenario.MAT_CONCRETO
	m.caixa(Vector3(0, -0.1, 0), Vector3(MEIA.x * 2, 0.2, MEIA.y * 2), concreto)
	m.material = ConstrutorDeCenario.MAT_CHAPA
	for x: float in [-1.0, 1.0]:
		m.caixa(Vector3(x * MEIA.x, ALTURA * 0.5, 0), Vector3(0.3, ALTURA, MEIA.y * 2 - 0.32), Color(0.36, 0.44, 0.42))
	for z: float in [-1.0, 1.0]:
		m.caixa(Vector3(0, ALTURA * 0.5, z * MEIA.y), Vector3(MEIA.x * 2, ALTURA, 0.3), Color(0.33, 0.4, 0.4))
	# Telhado de zinco com claraboias por cima das vigas.
	m.material = ConstrutorDeCenario.MAT_ONDULADO
	for k in 11:
		m.caixa(Vector3(0, ALTURA + 0.12 + 0.03 * (k % 2), -20.0 + k * 4.0), Vector3(MEIA.x * 2 + 0.5 + 0.02 * (k % 2), 0.12, 4.1), Color(0.3, 0.35, 0.36).darkened(0.1 * (k % 2)))
	m.material = -1
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * (MEIA.x - 0.18), 1.3, 0), Vector3(0.05, 0.5, MEIA.y * 2), Color(0.95, 0.76, 0.15))
	for z in range(-18, 19, 6):
		m.viga(Vector3(-MEIA.x, ALTURA - 0.4, z), Vector3(MEIA.x, ALTURA - 0.4, z), Vector2(0.3, 0.45), Color(0.24, 0.27, 0.28))
		for x: float in [-7.0, 0.0, 7.0]:
			m.viga(Vector3(x, ALTURA - 0.4, z), Vector3(x, 6.4, z), Vector2(0.04, 0.04), Color(0.1, 0.1, 0.1))
			m.cilindro(Vector3(x, 6.1, z), 0.5, 0.3, 8, Color(0.3, 0.42, 0.34), Vector3.ZERO, 0.14)
	# Faixas de segurança no piso.
	for i in 18:
		for x: float in [-1.6, 1.6]:
			m.caixa(Vector3(x, 0.006, -20.0 + i * 2.3), Vector3(0.12, 0.012, 1.4), Color(0.95, 0.76, 0.15))
	for x: float in X_DAS_ESTEIRAS:
		_esteira(m, x)
	for z: float in [-12.0, -3.0, 6.0]:
		for lado: float in [-1.0, 1.0]:
			_tonel(m, Vector3(lado * 11.0, 0, z))
	_calha(m)
	_boca_do_cano(m)
	add_child(m.instancia(Materiais.cenario()))
	_brilhos()
	rotulo("SORRIA: O INGREDIENTE\nÉ SECRETO", 84, Color(0.95, 0.95, 0.86), Vector3(0, 5.6, MEIA.y - 0.2), 180.0)
	rotulo("GLUB QUÍMICA", 120, Color(0.7, 1.0, 0.35), Vector3(-MEIA.x + 0.2, 5.4, 2.0), 90.0)
	rotulo("DIAS SEM ACIDENTE: 0", 70, Color(1.0, 0.85, 0.3), Vector3(MEIA.x - 0.2, 4.4, 8.0), -90.0)
	for p: Vector3 in [Vector3(-6, 5.6, -12), Vector3(6, 5.6, -4), Vector3(-6, 5.6, 4), Vector3(3, 5.4, 14)]:
		luz(p, Color(0.95, 1.0, 0.82), 16.0, 2.6)
	for z: float in [-12.0, 6.0]:
		luz(Vector3(9.0, 3.4, z), Color(0.5, 1.0, 0.3), 9.0, 1.5)
		luz(Vector3(-9.0, 3.4, z), Color(0.5, 1.0, 0.3), 9.0, 1.5)
	_encher_as_esteiras()


func _esteira(m: MalhaLowPoly, x: float) -> void:
	m.caixa(Vector3(x, 0.82, 0), Vector3(1.1, 0.12, 36.0), Color(0.1, 0.1, 0.11))
	for lado: float in [-0.62, 0.62]:
		m.caixa(Vector3(x + lado, 0.86, 0), Vector3(0.12, 0.24, 36.0), Color(0.72, 0.74, 0.76))
	for z in range(-17, 18, 3):
		m.caixa(Vector3(x, 0.4, z), Vector3(1.04, 0.8, 0.14), Color(0.3, 0.33, 0.35))
	# A máquina que enche: as latas passam por dentro.
	m.caixa(Vector3(x, 2.3, -2.0), Vector3(1.9, 1.5, 2.6), Color(0.25, 0.55, 0.3), Vector3.ZERO, Color(0.32, 0.66, 0.36))
	for lado: float in [-0.85, 0.85]:
		m.caixa(Vector3(x + lado, 0.8, -2.0), Vector3(0.17, 1.6, 2.56), Color(0.22, 0.46, 0.28))
	m.cilindro(Vector3(x, 3.05, -2.0), 0.35, 5.6, 8, Color(0.62, 0.64, 0.66))


func _tonel(m: MalhaLowPoly, p: Vector3) -> void:
	m.cilindro(p, 1.9, 3.2, 12, Color(0.6, 0.63, 0.64))
	for y: float in [0.5, 1.6, 2.8]:
		m.cilindro(p + Vector3(0, y, 0), 1.96, 0.16, 12, Color(0.4, 0.43, 0.45))
	m.viga(p + Vector3(0, 3.0, 1.2), p + Vector3(0, ALTURA, 1.2), Vector2(0.4, 0.4), Color(0.7, 0.42, 0.18))


## Calha do lixo: barris da usina descem do alto e tombam no tonel da esquerda.
func _calha(m: MalhaLowPoly) -> void:
	m.viga(Vector3(-14.6, 7.4, -3.0), Vector3(-11.4, 4.2, -3.0), Vector2(1.3, 0.12), Color(0.9, 0.7, 0.15))
	for lado: float in [-0.7, 0.7]:
		m.viga(Vector3(-14.6, 7.6, -3.0 + lado), Vector3(-11.4, 4.4, -3.0 + lado), Vector2(0.1, 0.4), Color(0.2, 0.2, 0.2))


func _boca_do_cano(m: MalhaLowPoly) -> void:
	for l in 12:
		var a0 := TAU * l / 12.0
		var a1 := TAU * (l + 1) / 12.0
		m.viga(BOCA + Vector3(sin(a0) * 1.7, cos(a0) * 1.7, -0.3), BOCA + Vector3(sin(a1) * 1.7, cos(a1) * 1.7, -0.3), Vector2(0.4 + 0.02 * (l % 2), 1.4), Color(0.4, 0.5, 0.4))
	m.cilindro(BOCA + Vector3(0, 0, -0.75), 1.6, 0.05, 12, Color(0.02, 0.03, 0.02), Vector3(90, 0, 0))
	# Montanha de papelão, onde eles caem.
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 13
	for i in 16:
		var p := Vector3(BOCA.x + gerador.randf_range(-2.2, 2.2), 0.3 + (0.5 if i > 9 else 0.0), -17.6 + gerador.randf_range(-1.6, 1.6))
		m.caixa(p, Vector3(0.9, 0.6, 0.7), Color(0.74, 0.56, 0.36).darkened(gerador.randf() * 0.2), Vector3(gerador.randf_range(-14, 14), gerador.randf_range(0, 180), gerador.randf_range(-14, 14)))


func _brilhos() -> void:
	var gosma := MalhaLowPoly.new()
	for z: float in [-12.0, -3.0, 6.0]:
		for lado: float in [-1.0, 1.0]:
			gosma.cilindro(Vector3(lado * 11.0, 3.1, z), 1.7, 0.08, 12, Color.WHITE)
			gosma.caixa(Vector3(lado * 9.13, 1.5, z), Vector3(0.05, 1.5, 0.35), Color.WHITE)
	brilho(gosma, VERDE_GLUB, 1.5)
	var lampadas := MalhaLowPoly.new()
	for z in range(-18, 19, 6):
		for x: float in [-7.0, 0.0, 7.0]:
			lampadas.caixa(Vector3(x, 6.08, z), Vector3(0.55, 0.04, 0.55), Color.WHITE)
	brilho(lampadas, Color(1.0, 0.98, 0.82), 2.4)
	# Painel de luzinhas atrás da alavanca.
	var painel := MalhaLowPoly.new()
	for i in 14:
		painel.caixa(Vector3(-6.5 + i * 1.0, 2.2 + 0.5 * (i % 2), MEIA.y - 0.2), Vector3(0.5, 0.24, 0.06), Color.WHITE)
	brilho(painel, Color(1.0, 0.42, 0.18), 1.8)


func _encher_as_esteiras() -> void:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3.ZERO, 0.13, 0.4, 8, VERDE_GLUB)
	m.cilindro(Vector3(0, 0.4, 0), 0.11, 0.03, 8, Color(0.8, 0.82, 0.86))
	m.cilindro(Vector3(0, 0.14, 0), 0.134, 0.13, 8, Color(0.96, 0.95, 0.88))
	var malha := m.construir(Materiais.personagem())
	for x: float in X_DAS_ESTEIRAS:
		for i in 32:
			var no := MeshInstance3D.new()
			no.mesh = malha
			no.position = Vector3(x + (0.2 if i % 2 == 0 else -0.2), 0.88, -17.6 + i * PASSO)
			add_child(no)
			_latas.append(no)
	var b := MalhaLowPoly.new()
	b.cilindro(Vector3(0, -0.45, 0), 0.32, 0.9, 9, Color(0.95, 0.78, 0.12))
	for y: float in [-0.25, 0.2]:
		b.cilindro(Vector3(0, y, 0), 0.335, 0.1, 9, Color(0.12, 0.12, 0.12))
	var malha_do_barril := b.construir(Materiais.personagem())
	for i in 3:
		var no := MeshInstance3D.new()
		no.mesh = malha_do_barril
		add_child(no)
		_barris.append(no)
	# Já na calha: parada, a fábrica também mostra os barris.
	atualizar(0.0)


func atualizar(delta: float) -> void:
	if not ligada:
		return
	_tempo += delta
	for no in _latas:
		no.position.z += delta * 0.9
		if no.position.z > 17.6:
			no.position.z -= 35.2
	for i in _barris.size():
		var t := fposmod(_tempo * 0.4 + i / 3.0, 1.0)
		var no := _barris[i]
		if t < 0.6:
			no.position = Vector3(-14.6, 7.8, -3.0).lerp(Vector3(-11.6, 4.8, -3.0), t / 0.6)
			no.rotation = Vector3(PI * 0.5, 0, 0) + Vector3(0, 0, -t * 9.0)
		else:
			var q := (t - 0.6) / 0.4
			no.position = Vector3(-11.6 + q * 0.6, 4.8 - 3.0 * q * q, -3.0)
			no.rotation = Vector3(PI * 0.5 + q * 2.0, 0, -5.4)
