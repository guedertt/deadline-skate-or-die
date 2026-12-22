class_name ModeloDoBode
extends RefCounted
## Cabeça de bode low-poly (o símbolo do jogo): crânio facetado, focinho comprido, chifres
## curvados para trás, orelhas de lado, barbicha e olhos vermelhos brilhando. Tudo gerado por
## código com a MalhaLowPoly (sombreamento plano, cor por vértice — visual PS1).

const PELO := Color(0.86, 0.83, 0.76)
const PELO_SOMBRA := Color(0.7, 0.67, 0.6)
const FOCINHO := Color(0.74, 0.62, 0.6)
const CHIFRE := Color(0.32, 0.27, 0.22)
const BARBA := Color(0.62, 0.6, 0.54)


## Devolve um Node3D com a cabeça (malha do corpo) e os olhos (malha brilhante à parte).
static func criar() -> Node3D:
	var raiz := Node3D.new()
	raiz.name = "Bode"
	var m := MalhaLowPoly.new()
	# Crânio e focinho: anéis hexagonais ao longo de +Z (o focinho aponta para a frente).
	_loft(m, [
		[Vector3(0, 0.04, -0.46), Vector2(0.2, 0.22)],
		[Vector3(0, 0.07, -0.3), Vector2(0.33, 0.34)],
		[Vector3(0, 0.06, -0.05), Vector2(0.36, 0.33)],
		[Vector3(0, 0.0, 0.18), Vector2(0.3, 0.27)],
		[Vector3(0, -0.1, 0.4), Vector2(0.21, 0.21)],
		[Vector3(0, -0.18, 0.6), Vector2(0.17, 0.18)],
		[Vector3(0, -0.23, 0.76), Vector2(0.14, 0.14)],
		[Vector3(0, -0.25, 0.84), Vector2(0.07, 0.07)],
	], 6, [PELO_SOMBRA, PELO, PELO, PELO, PELO, FOCINHO, FOCINHO, FOCINHO.darkened(0.3)])
	# Testa saltada entre os chifres.
	m.esfera(Vector3(0, 0.27, -0.12), Vector3(0.2, 0.1, 0.18), PELO, 6, 3)
	# Chifres: curvam para cima, para trás e um pouco para fora, afinando.
	for lado: float in [-1.0, 1.0]:
		var aneis: Array = []
		var cores: Array = []
		for i in 7:
			var t := i / 6.0
			var centro := Vector3(lado * (0.15 + 0.16 * t + 0.08 * t * t), 0.28 + 0.42 * t - 0.12 * t * t * t, -0.1 - 0.5 * t + 0.08 * t * t * t)
			aneis.append([centro, Vector2.ONE * lerpf(0.085, 0.015, t)])
			cores.append(CHIFRE.lightened(0.08 * (i % 2)))
		_loft(m, aneis, 5, cores)
		# Orelha deitada para o lado.
		_loft(m, [
			[Vector3(lado * 0.3, 0.1, -0.16), Vector2(0.07, 0.03)],
			[Vector3(lado * 0.5, 0.04, -0.12), Vector2(0.09, 0.025)],
			[Vector3(lado * 0.66, -0.04, -0.06), Vector2(0.02, 0.01)],
		], 4, [PELO_SOMBRA, PELO, FOCINHO])
		# Narina.
		m.caixa(Vector3(lado * 0.05, -0.2, 0.86), Vector3(0.04, 0.03, 0.02), Color(0.15, 0.08, 0.08))
		# Argola na orelha (é um bode punk).
		m.tubo(Vector3(lado * 0.52, -0.04, -0.1), 0.045, 0.03, 0.02, 6, Color(0.8, 0.8, 0.82))
	# Barbicha.
	_loft(m, [
		[Vector3(0, -0.28, 0.5), Vector2(0.08, 0.06)],
		[Vector3(0, -0.45, 0.47), Vector2(0.06, 0.045)],
		[Vector3(0, -0.62, 0.42), Vector2(0.015, 0.015)],
	], 5, [BARBA, BARBA.darkened(0.1), BARBA.darkened(0.2)])
	var cabeca := MeshInstance3D.new()
	cabeca.name = "Cabeca"
	cabeca.mesh = m.construir(Materiais.personagem())
	raiz.add_child(cabeca)
	# Olhos: fendas brilhando (malha separada, sem sombra).
	var olhos := MalhaLowPoly.new()
	for lado: float in [-1.0, 1.0]:
		olhos.caixa(Vector3(lado * 0.24, 0.1, 0.13), Vector3(0.1, 0.035, 0.05), Color.WHITE, Vector3(0, lado * 38.0, lado * -12.0))
	var malha_olhos := MeshInstance3D.new()
	malha_olhos.name = "Olhos"
	malha_olhos.mesh = olhos.construir(Materiais.brilhante(Color(1.0, 0.15, 0.12), 3.0))
	malha_olhos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(malha_olhos)
	return raiz


## Liga anéis (centro, raio x/y) com quads e tampa as pontas. A orientação de cada anel segue a
## direção do caminho, então serve para crânio, chifre ou barba.
static func _loft(m: MalhaLowPoly, aneis: Array, lados: int, cores: Array) -> void:
	var pontos: Array = []
	for i in aneis.size():
		var centro: Vector3 = aneis[i][0]
		var raio: Vector2 = aneis[i][1]
		var anterior: Vector3 = aneis[maxi(i - 1, 0)][0]
		var seguinte: Vector3 = aneis[mini(i + 1, aneis.size() - 1)][0]
		var frente := (seguinte - anterior).normalized()
		var cima := Vector3.UP if absf(frente.dot(Vector3.UP)) < 0.9 else Vector3.BACK
		var lado := cima.cross(frente).normalized()
		cima = frente.cross(lado).normalized()
		var anel: Array[Vector3] = []
		for k in lados:
			var a := TAU * k / lados + PI * 0.5
			anel.append(centro + lado * cos(a) * raio.x + cima * sin(a) * raio.y)
		pontos.append(anel)
	for i in aneis.size() - 1:
		var a: Array = pontos[i]
		var b: Array = pontos[i + 1]
		var cor: Color = cores[mini(i, cores.size() - 1)]
		var meio: Vector3 = ((aneis[i][0] as Vector3) + (aneis[i + 1][0] as Vector3)) * 0.5
		for k in lados:
			var k2 := (k + 1) % lados
			var face_meio := ((a[k] as Vector3) + (a[k2] as Vector3) + (b[k] as Vector3) + (b[k2] as Vector3)) * 0.25
			m.quad(a[k], a[k2], b[k2], b[k], cor.darkened(0.06 * (k % 2)), face_meio - meio)
	for ponta in [0, aneis.size() - 1]:
		var anel: Array = pontos[ponta]
		var centro: Vector3 = aneis[ponta][0]
		var fora: Vector3 = centro - (aneis[1][0] as Vector3) if ponta == 0 else centro - (aneis[ponta - 1][0] as Vector3)
		for k in lados:
			m._triangulo_orientado(centro, anel[k], anel[(k + 1) % lados], cores[mini(ponta, cores.size() - 1)], fora)
