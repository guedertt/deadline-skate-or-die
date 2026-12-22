class_name CartazDaGlub
extends RefCounted
## O cartaz que está em todas as fases: o Pro (o skatista mais famoso da cidade, antes de virar o Pro
## Morto) vivo, sorrindo, com uma lata de Glub Cola. A cada fase ele aparece mais rasgado; no Marco
## Zero sobra o sorriso. Personagem inventado, desenhado com triângulos.

const PAPEL := Color(0.9, 0.87, 0.74)
const VERDE := Color(0.3, 0.72, 0.26)
const PELE := Color(0.82, 0.6, 0.42)


## `p` no pé da parede, `rot` para onde o cartaz olha, `estrago` de 0 (novo) a 5 (quase nada).
static func desenhar(recheio: RecheioDaFase, p: Vector3, rot: float, escala: float, estrago: int) -> void:
	na_malha(recheio.miuda, recheio.letreiro, p, rot, escala, estrago)


## O mesmo desenho em qualquer malha (cutscenes). `letreiro`: Callable(posição, giro, texto, tamanho, cor).
static func na_malha(m: MalhaLowPoly, letreiro: Callable, p: Vector3, rot: float, escala: float, estrago: int) -> void:
	var antigo := m.base
	var anterior := m.material
	m.material = -1
	var t := Transform3D(Basis(Vector3.UP, deg_to_rad(rot)).scaled(Vector3.ONE * escala), p + Vector3(0, 1.75 * escala, 0))
	m.base = t
	var gasto := 0.06 * estrago
	# Lista de um item: a função anônima guarda cópia das variáveis soltas.
	var camada := [0.0]
	var por := func(x: float, y: float, l: float, a: float, cor: Color, giro := 0.0) -> void:
		camada[0] += 0.009
		_retangulo(m, x, y, l, a, cor.darkened(gasto), camada[0], giro)
	if estrago < 5:
		por.call(0.0, 0.0, 2.3, 2.9, PAPEL)
		por.call(0.0, 0.05, 2.1, 2.6, VERDE)
		# Raios de sol atrás da cabeça.
		for i in 7:
			var a := -70.0 + i * 23.0
			camada[0] += 0.009
			_raio(m, Vector2(0, -0.1), deg_to_rad(a), 1.25, Color(0.72, 0.9, 0.3).darkened(gasto), camada[0])
		# Camiseta, braço com a lata e o shape debaixo do outro.
		por.call(0.0, -0.78, 1.15, 0.75, Color(0.16, 0.16, 0.2))
		por.call(-0.66, -0.7, 0.26, 1.15, Color(0.86, 0.2, 0.2), 8.0)
		por.call(0.68, -0.42, 0.24, 0.7, PELE, -24.0)
		por.call(0.8, 0.02, 0.26, 0.42, Color(0.55, 1.0, 0.35))
		por.call(0.8, 0.02, 0.26, 0.12, PAPEL)
		# Cabelo comprido, cabeça e boné para trás.
		por.call(0.0, 0.1, 0.98, 0.92, Color(0.22, 0.15, 0.1))
		por.call(0.0, 0.18, 0.72, 0.86, PELE)
		por.call(0.0, 0.62, 0.8, 0.26, Color(0.86, 0.2, 0.2))
		por.call(-0.46, 0.55, 0.3, 0.1, Color(0.7, 0.14, 0.16), 10.0)
		for x: float in [-0.17, 0.17]:
			por.call(x, 0.3, 0.13, 0.16, Color(0.97, 0.96, 0.92))
			por.call(x + 0.02, 0.29, 0.06, 0.09, Color(0.08, 0.07, 0.08))
	else:
		por.call(-0.2, 0.0, 1.0, 0.6, PAPEL.darkened(0.2), 5.0)
		por.call(-0.2, 0.02, 0.85, 0.45, PELE)
	# O sorriso de propaganda (nunca sai inteiro da parede).
	var sx := 0.0 if estrago < 5 else -0.2
	por.call(sx, -0.03, 0.46, 0.2, Color(0.35, 0.08, 0.1))
	for i in 5:
		por.call(sx - 0.17 + i * 0.085, 0.01, 0.07, 0.1, Color(1.0, 1.0, 0.95))
	# Rasgos: a parede aparece, com a beirada branca do papel.
	var parede := Color(0.27, 0.25, 0.25)
	var rasgos := [[], [[0.95, 1.2, 0.5, 0.4, 35.0]], [[0.95, 1.2, 0.7, 0.5, 35.0], [-0.95, -1.1, 0.6, 0.7, 40.0]],
		[[0.8, 1.05, 1.1, 0.7, 28.0], [-0.85, -0.95, 0.9, 1.0, 38.0], [0.85, -0.9, 0.35, 1.2, 8.0]],
		[[0.75, 0.8, 1.2, 1.3, 24.0], [-0.8, -0.95, 1.1, 1.2, 38.0], [0.6, -1.0, 1.3, 0.8, -12.0], [-0.95, 0.9, 0.5, 1.4, -8.0]], []]
	for r: Array in rasgos[clampi(estrago, 0, 5)]:
		por.call(r[0], r[1], float(r[2]) + 0.12, float(r[3]) + 0.12, PAPEL.lightened(0.2), r[4])
		por.call(r[0], r[1], r[2], r[3], parede, r[4])
	m.base = antigo
	m.material = anterior
	if estrago < 4:
		letreiro.call(t * Vector3(0, 1.12, 0.42), rot, "GLUB COLA", int(42 * escala), Color(0.96, 0.95, 0.85))
	if estrago < 5:
		letreiro.call(t * Vector3(0, -1.28, 0.42), rot, "O PRO BEBE.", int(34 * escala), Color(0.98, 0.9, 0.3))


static func _retangulo(m: MalhaLowPoly, x: float, y: float, l: float, a: float, cor: Color, z: float, giro: float) -> void:
	var c := cos(deg_to_rad(giro))
	var s := sin(deg_to_rad(giro))
	var ponto := func(dx: float, dy: float) -> Vector3:
		return Vector3(clampf(x + dx * c - dy * s, -1.18, 1.18), clampf(y + dx * s + dy * c, -1.48, 1.48), z)
	m.quad(ponto.call(-l * 0.5, -a * 0.5), ponto.call(l * 0.5, -a * 0.5), ponto.call(l * 0.5, a * 0.5), ponto.call(-l * 0.5, a * 0.5), cor, Vector3(0, 0, 1))


static func _raio(m: MalhaLowPoly, centro: Vector2, angulo: float, tamanho: float, cor: Color, z: float) -> void:
	var a := centro + Vector2(sin(angulo - 0.09), cos(angulo - 0.09)) * tamanho
	var b := centro + Vector2(sin(angulo + 0.09), cos(angulo + 0.09)) * tamanho
	m.quad(Vector3(centro.x, centro.y, z), Vector3(clampf(b.x, -1.05, 1.05), b.y, z), Vector3(clampf(a.x, -1.05, 1.05), a.y, z), Vector3(centro.x, centro.y, z), cor, Vector3(0, 0, 1))
