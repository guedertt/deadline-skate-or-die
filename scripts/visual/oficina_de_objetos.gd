class_name OficinaDeObjetos
extends RefCounted
## Ferramentas para desenhar objeto pequeno em low-poly: troféus das conquistas, peças da bancada e o fliperama.
## Tudo em unidades de −50 a 50, de frente para +Z; `modelo()` devolve 1 m de lado. Diferente de Madeira3D.bloco,
## as peças daqui têm costas, porque o objeto escolhido gira.

const TINTA := Color("1d1a1f")
const FERRO := Color("8d919c")
const FERRO_ESCURO := Color("565a66")
const FERRUGEM := Color("a4552b")
const LATAO := Color("d9a93a")
const OURO := Color("ffcf3a")
const OSSO := Color("efe3c0")
const GOSMA := Color("8fdc2a")
const VERMELHO := Color("d8322c")
const COURO := Color("6e4426")
const MADEIRA := Color("b9814a")
const PAPELAO := Color("c79a62")
const PAPEL := Color("efe6cd")
const FOGO := [Color("ff5a1c"), Color("ff9a1f"), Color("ffe45c")]

var m: MalhaLowPoly


func _init() -> void:
	m = MalhaLowPoly.new()
	m.base = Transform3D(Basis.from_scale(Vector3.ONE * 0.01), Vector3.ZERO)


func modelo() -> MeshInstance3D:
	return m.instancia()


## Pontos soltos (x, y, x, y...) viram um contorno.
static func pontos(numeros: Array) -> PackedVector2Array:
	var lista := PackedVector2Array()
	for i in range(0, numeros.size(), 2):
		lista.append(Vector2(numeros[i], numeros[i + 1]))
	return lista


## Chapa recortada, com frente, costas e lados.
func placa(contorno: PackedVector2Array, z0: float, z1: float, cor: Color, lado := Color(0, 0, 0, 0)) -> void:
	var beira := lado if lado.a > 0.0 else cor.darkened(0.25)
	var faces := Geometry2D.triangulate_polygon(contorno)
	for i in range(0, faces.size(), 3):
		var a := contorno[faces[i]]
		var b := contorno[faces[i + 1]]
		var c := contorno[faces[i + 2]]
		if (b - a).cross(c - a) < 0.0:
			var troca := b
			b = c
			c = troca
		m.triangulo(Vector3(a.x, a.y, z1), Vector3(b.x, b.y, z1), Vector3(c.x, c.y, z1), cor)
		m.triangulo(Vector3(a.x, a.y, z0), Vector3(c.x, c.y, z0), Vector3(b.x, b.y, z0), cor.darkened(0.12))
	var sentido := -1.0 if Geometry2D.is_polygon_clockwise(contorno) else 1.0
	for i in contorno.size():
		var a := contorno[i]
		var b := contorno[(i + 1) % contorno.size()]
		var fora := Vector3(b.y - a.y, a.x - b.x, 0) * sentido
		m.quad(Vector3(a.x, a.y, z1), Vector3(b.x, b.y, z1), Vector3(b.x, b.y, z0), Vector3(a.x, a.y, z0), beira, fora)


func caixa(centro: Vector3, tamanho: Vector3, cor: Color, giro := Vector3.ZERO) -> void:
	m.caixa(centro, tamanho, cor, giro)


func bola(centro: Vector3, raio: Vector3, cor: Color, em_volta := 9, de_pe := 6) -> void:
	m.esfera(centro, raio, cor, em_volta, de_pe)


## Cano (ou cone, com `raio_fim`) entre dois pontos.
func cano(de: Vector3, ate: Vector3, raio: float, cor: Color, lados := 8, raio_fim := -1.0) -> void:
	var y := (ate - de).normalized()
	var x := (Vector3.UP if absf(y.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT).cross(y).normalized()
	var antes := m.base
	m.base = antes * Transform3D(Basis(x, y, x.cross(y)), de)
	m.cilindro(Vector3.ZERO, raio, de.distance_to(ate), lados, cor, Vector3.ZERO, raio_fim)
	m.base = antes


## Cano dobrado: vários pontos, com uma bola em cada curva.
func cano_torto(caminho: Array, raio: float, cor: Color, lados := 8) -> void:
	for i in caminho.size() - 1:
		cano(caminho[i], caminho[i + 1], raio, cor, lados)
		if i > 0:
			bola(caminho[i], Vector3.ONE * raio, cor, lados, 4)


## Roda, moeda, botão: cilindro deitado, de frente para quem olha.
func disco(centro: Vector3, raio: float, grossura: float, cor: Color, lados := 12) -> void:
	cano(centro - Vector3(0, 0, grossura * 0.5), centro + Vector3(0, 0, grossura * 0.5), raio, cor, lados)


## Aro de pé, de frente para quem olha. `de` e `ate` em voltas (0 a 1) para fazer só um pedaço.
func aro(centro: Vector3, raio: float, grossura: float, cor: Color, lados := 12, de := 0.0, ate := 1.0, achatado := 1.0) -> void:
	var antes := Vector3.ZERO
	for i in lados + 1:
		var a := TAU * lerpf(de, ate, float(i) / lados)
		var ponto := centro + Vector3(cos(a) * raio, sin(a) * raio * achatado, 0)
		if i > 0:
			cano(antes, ponto, grossura, cor, 6)
		antes = ponto


func coroa(centro: Vector3, raio: float, altura: float, cor: Color, pontas := 7, pedra := VERMELHO) -> void:
	m.tubo(centro, raio, raio * 0.88, altura * 0.45, pontas * 2, cor)
	for i in pontas:
		var a := TAU * i / pontas + PI * 0.5
		var antes := m.base
		m.base = antes * Transform3D(Basis(Vector3.UP, PI * 0.5 - a), centro + Vector3(cos(a), 0, sin(a)) * raio * 0.94)
		var l := raio * sin(PI / pontas) * 0.98
		placa(PackedVector2Array([Vector2(-l, altura * 0.4), Vector2(l, altura * 0.4), Vector2(0, altura)]), -raio * 0.06, raio * 0.06, cor.lightened(0.08))
		bola(Vector3(0, altura, 0), Vector3.ONE * raio * 0.1, pedra, 5, 4)
		bola(Vector3(0, altura * 0.2, raio * 0.08), Vector3.ONE * raio * 0.09, pedra, 5, 4)
		m.base = antes


func parafuso(centro: Vector3, raio: float, cor := FERRO) -> void:
	disco(centro, raio, raio * 0.7, cor, 6)
	caixa(centro + Vector3(0, 0, raio * 0.38), Vector3(raio * 1.4, raio * 0.3, raio * 0.1), TINTA, Vector3(0, 0, 35))


func chama(pe: Vector3, altura: float) -> void:
	for i in 3:
		var k: float = [1.0, 0.68, 0.38][i]
		var l := altura * 0.34 * k
		var h := altura * k
		var c := pontos([-l * 0.7, 0, l * 0.7, 0, l, h * 0.3, l * 0.55, h * 0.62, l * 0.15, h, -l * 0.2, h * 0.6, -l * 0.6, h * 0.72, -l, h * 0.32])
		for k2 in c.size():
			c[k2] += Vector2(pe.x, pe.y)
		var fundo: float = 3.0 + i * 1.6
		placa(c, pe.z - fundo, pe.z + fundo, FOGO[i])


func dente(topo: Vector3, altura: float, largura: float, cor := OSSO) -> void:
	bola(topo - Vector3(0, altura * 0.22, 0), Vector3(largura * 0.52, altura * 0.26, largura * 0.45), cor, 7, 5)
	for lado: float in [-1.0, 1.0]:
		cano(topo + Vector3(lado * largura * 0.2, -altura * 0.3, 0), topo + Vector3(lado * largura * 0.34, -altura, 0), largura * 0.22, cor.darkened(0.1), 6, largura * 0.06)


func lata(centro: Vector3, raio: float, altura: float, cor: Color, faixa := TINTA) -> void:
	var y0 := centro - Vector3(0, altura * 0.5, 0)
	m.cilindro(y0, raio * 0.86, altura * 0.07, 12, FERRO, Vector3.ZERO, raio)
	m.cilindro(y0 + Vector3(0, altura * 0.07, 0), raio, altura * 0.3, 12, cor)
	m.cilindro(y0 + Vector3(0, altura * 0.37, 0), raio * 1.01, altura * 0.24, 12, faixa)
	m.cilindro(y0 + Vector3(0, altura * 0.61, 0), raio, altura * 0.29, 12, cor)
	m.cilindro(y0 + Vector3(0, altura * 0.9, 0), raio, altura * 0.07, 12, FERRO, Vector3.ZERO, raio * 0.82)
	bola(centro + Vector3(raio * 0.2, altura * 0.48, 0), Vector3(raio * 0.32, raio * 0.05, raio * 0.2), FERRO.lightened(0.2), 6, 4)


func coracao(centro: Vector3, tamanho: float, fundo: float, cor: Color) -> void:
	var c := PackedVector2Array()
	for i in 18:
		var t := TAU * i / 18.0
		c.append(Vector2(16.0 * pow(sin(t), 3.0), 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)) / 17.0 * tamanho + Vector2(centro.x, centro.y))
	placa(c, centro.z - fundo, centro.z + fundo, cor)
	var menor := PackedVector2Array()
	for p in c:
		menor.append((p - Vector2(centro.x, centro.y)) * 0.8 + Vector2(centro.x, centro.y))
	placa(menor, centro.z - fundo * 1.35, centro.z + fundo * 1.35, cor.lightened(0.1))


static func estrela(centro: Vector2, raio: float) -> PackedVector2Array:
	var c := PackedVector2Array()
	for i in 10:
		var a := PI * 0.5 + TAU * i / 10.0
		c.append(centro + Vector2(cos(a), sin(a)) * raio * (1.0 if i % 2 == 0 else 0.45))
	return c


## Fita VHS: a recompensa das conquistas que dão manobra.
func fita(cor: Color) -> void:
	caixa(Vector3.ZERO, Vector3(92, 52, 13), Color("26262e"))
	caixa(Vector3(0, 7, 6.6), Vector3(80, 27, 1.2), PAPEL)
	caixa(Vector3(0, 17, 7.2), Vector3(80, 7, 1.2), cor)
	for x: float in [-20.0, 20.0]:
		disco(Vector3(x, 1, 7.4), 8.0, 1.4, TINTA, 10)
		disco(Vector3(x, 1, 8.2), 4.0, 1.2, PAPEL.darkened(0.1), 6)
	caixa(Vector3(0, -20, 6.6), Vector3(70, 3, 1), FERRO_ESCURO)
