extends IlhaDoMapa
## Glub Park: a torre de tobogãs coloridos, a cabeça rachada do mascote (a boca é a entrada), a piscina
## de Glub, os guarda-sóis e as luzes da festa que ninguém desligou.

const CORES_DE_FESTA := [Color(1.0, 0.35, 0.45), Color(1.0, 0.85, 0.3), Color(0.35, 0.9, 1.0), Color(0.55, 1.0, 0.35)]


func _init() -> void:
	altura = 10.0
	cor_da_terra = Color(0.5, 0.42, 0.3)
	cores_do_piso = [Color(0.45, 0.58, 0.6), Color(0.38, 0.5, 0.53)]
	material_do_piso = MAT_AZULEJO
	borda_do_lugar = ["grade", "muro", "cano", "cone", "grade", "tapume"]


func _desenhar_contorno() -> void:
	contorno = contorno_de([22.0, 21.0, 20.5, 21.5, 21.0, 20.0, 19.5, 21.0, 22.0, 20.0, 21.5, 20.5, 21.0, 22.0, 22.0, 21.0])


func _montar_lugar() -> void:
	_mascote(Vector3(-4.6, 0, -9.6))
	entrada = Vector3(-4.6, 0, -3.8)
	lugar_do_tapume = Vector3(1.6, 0, -4.0)
	chegada = Vector3(-4.6, 0, 0.4)
	_torre(Vector3(9.4, 0, -10.6))
	# Piscina de Glub com a borda que dá para deslizar.
	var c := Vector3(12.0, 0, 3.4)
	malha.material = MAT_AZULEJO
	for lado: float in [-1.0, 1.0]:
		malha.caixa(c + Vector3(0, 0.25, lado * 3.0), Vector3(9.4, 0.5, 0.7), Color(0.88, 0.9, 0.9))
		malha.caixa(c + Vector3(lado * 4.35, 0.25, 0), Vector3(0.7, 0.5, 5.4), Color(0.88, 0.9, 0.9))
	_malha_brilho(Color(0.42, 0.95, 0.22), 0.9).caixa(c + Vector3(0, 0.3, 0), Vector3(8.0, 0.1, 5.4), Color.WHITE)
	colisao_caixa(c + Vector3(0, 0.7, 0), Vector3(9.4, 1.4, 6.7))
	trilho(c + Vector3(-4.6, 0.55, 3.0), c + Vector3(4.6, 0.55, 3.0))
	malha.material = MAT_LISO
	malha.tubo(c + Vector3(-1.4, 0.34, 0.6), 0.8, 0.42, 0.24, 9, Color(1.0, 0.8, 0.2))
	malha.tubo(c + Vector3(2.2, 0.34, -1.2), 0.7, 0.36, 0.22, 9, Color(1.0, 0.4, 0.6))
	# Piada: um braço segurando o crachá de salva-vidas.
	malha.viga(c + Vector3(0.6, 0.2, -0.6), c + Vector3(0.7, 1.3, -0.5), Vector2(0.2, 0.2), Color(0.55, 0.68, 0.45))
	placa(c + Vector3(0.75, 1.6, -0.45), 0, "ESTOU DE FOLGA", Color(0.95, 0.95, 0.9), Color(0.85, 0.15, 0.12), 2.0, false, 0.36)
	for p: Vector3 in [Vector3(-13.0, 0, 6.6), Vector3(-9.4, 0, 11.4), Vector3(8.4, 0, 12.6)]:
		_guarda_sol(p, CORES_DE_FESTA[int(absf(p.x)) % 4])
	_quiosque(Vector3(-15.0, 0, -3.0))
	_bate_bate(Vector3(-1.6, 0, 11.6))
	var postes := [Vector3(-10, 0, 3.4), Vector3(3.6, 0, 6.6), Vector3(6.4, 0, -4.8), Vector3(-11.4, 0, -6.6)]
	for p: Vector3 in postes:
		malha.material = MAT_LISO
		malha.viga(p, p + Vector3(0, 4.6, 0), Vector2(0.14, 0.14), Color(0.85, 0.85, 0.82))
		colisao_caixa(p + Vector3(0, 2.3, 0), Vector3(0.3, 4.6, 0.3))
	for i in postes.size():
		varal_de_luz(postes[i] + Vector3(0, 4.5, 0), postes[(i + 1) % postes.size()] + Vector3(0, 4.5, 0), CORES_DE_FESTA)
	luz(Vector3(-4.6, 3.2, -3.0), Color(0.55, 1.0, 0.45), 12.0, 2.0)
	luz(Vector3(10, 5, -7), Color(1.0, 0.6, 0.75), 13.0, 1.8)
	luz(Vector3(-4, 4, 8), Color(1.0, 0.85, 0.5), 13.0, 1.5)
	rampinha(Vector3(0.8, 0, 1.6), 90)
	trilho_curvo(PackedVector3Array([Vector3(-8.4, 0.6, 1.6), Vector3(-5.0, 0.8, 3.4), Vector3(-1.4, 0.8, 4.2), Vector3(2.0, 0.6, 3.6)]), Color(1.0, 0.8, 0.25), 1, 0.16)
	latinhas = [Vector3(-3.2, 1.2, 3.8), Vector3(12, 0.95, 6.4), Vector3(14, 0.95, 6.4), Vector3(9.4, 3.1, -8.2), Vector3(17.6, 0, -4.0), Vector3(-17.8, 0, 2.6),
		Vector3(-5.6, 0, 17.2), Vector3(3.0, 0, -15.6)]
	douradas = [Vector3(10.6, 3.1, -9.2), Vector3(-10.6, 0, -13.2)]
	rotas = [[Vector3(-16, 0, 9.6), Vector3(-7, 0, 14.4)], [Vector3(6.0, 0, -1.6), Vector3(16.8, 0, -3.0)]]


## A cabeça do Glubão de fibra: lata sorridente, rachada, com a boca aberta até o chão.
func _mascote(p: Vector3) -> void:
	malha.material = MAT_LISO
	var verde := Color(0.36, 0.78, 0.3)
	malha.cilindro(p, 4.0, 7.0, 12, verde, Vector3.ZERO, 3.9)
	malha.cilindro(p + Vector3(0, 7.0, 0), 3.9, 0.5, 12, Color(0.78, 0.8, 0.82), Vector3.ZERO, 3.2)
	malha.cilindro(p + Vector3(0, 0.0, 0), 4.15, 0.5, 12, Color(0.7, 0.72, 0.75))
	malha.caixa(p + Vector3(0.9, 7.7, 0.4), Vector3(1.7, 0.14, 0.9), Color(0.85, 0.86, 0.88), Vector3(0, 24, 28))
	colisao_cilindro(p, 4.1, 7.5)
	var z := p.z + 3.8
	# Boca: preta, com dentes e a língua de tapete.
	malha.caixa(Vector3(p.x, 1.5, z), Vector3(3.9, 3.0, 0.5), Color(0.06, 0.03, 0.05))
	for i in 4:
		malha.caixa(Vector3(p.x - 1.35 + i * 0.9, 2.75, z + 0.27), Vector3(0.74, 0.6 if i != 2 else 0.25, 0.12), Color(0.95, 0.93, 0.85), Vector3(0, 0, rng.randf_range(-4, 4)))
	malha.caixa(Vector3(p.x, 0.05, z + 1.5), Vector3(2.4, 0.08, 3.2), Color(0.85, 0.25, 0.35))
	for x: float in [-1.35, 1.35]:
		malha.esfera(Vector3(p.x + x, 4.7, z - 0.25), Vector3(0.95, 1.1, 0.5), Color(0.97, 0.96, 0.9), 9, 6)
		malha.esfera(Vector3(p.x + x * 0.86, 4.55, z + 0.18), Vector3(0.38, 0.48, 0.16), Color(0.06, 0.06, 0.08), 7, 4)
		malha.caixa(Vector3(p.x + x * 1.05, 6.05, z - 0.05), Vector3(1.5, 0.28, 0.3), Color(0.12, 0.3, 0.12), Vector3(0, 0, -14 * signf(x)))
	# Rachadura de cima a baixo e o pedaço que caiu.
	var antes := Vector3(p.x + 2.6, 7.0, p.z + 2.9)
	for q: Vector3 in [Vector3(2.9, 6.0, 2.6), Vector3(2.4, 5.1, 3.1), Vector3(3.0, 4.0, 2.6), Vector3(2.6, 2.8, 3.0)]:
		malha.viga(antes, p + q, Vector2(0.16, 0.3), Color(0.08, 0.12, 0.08))
		antes = p + q
	malha.caixa(p + Vector3(5.2, 0.2, 3.0), Vector3(1.4, 0.3, 1.0), verde.darkened(0.15), Vector3(12, 40, 8))


func _torre(p: Vector3) -> void:
	malha.material = MAT_LISO
	var aco := Color(0.9, 0.88, 0.84)
	for x: float in [-1.9, 1.9]:
		for z: float in [-1.9, 1.9]:
			malha.viga(p + Vector3(x, 0, z), p + Vector3(x, 10.4, z), Vector2(0.26, 0.26), aco)
			colisao_caixa(p + Vector3(x, 5.2, z), Vector3(0.3, 10.4, 0.3))
	for y: float in [6.4, 9.2]:
		malha.caixa(p + Vector3(0, y, 0), Vector3(4.6, 0.24, 4.6), Color(0.3, 0.62, 0.7))
	malha.material = MAT_MADEIRA
	bloco(p + Vector3(0, 2.96, 0), Vector3(4.4, 0.24, 4.4), Color(0.55, 0.42, 0.3))
	malha.material = MAT_LISO
	malha.cilindro(p + Vector3(0, 10.4, 0), 3.5, 2.2, 8, Color(1.0, 0.42, 0.35), Vector3.ZERO, 0.1)
	malha.viga(p + Vector3(0, 12.6, 0), p + Vector3(0, 14.0, 0), Vector2(0.1, 0.1), aco)
	malha.caixa(p + Vector3(0.6, 13.6, 0), Vector3(1.1, 0.7, 0.06), Color(0.55, 1.0, 0.35), Vector3(0, 0, 6))
	# Tobogãs: espirais de canaleta que passam por fora da torre.
	_canaleta(p, 9.3, 0.4, 4.0, 1.35, Color(1.0, 0.8, 0.2), 0.6, 18)
	_canaleta(p, 6.5, 3.4, 5.0, 0.8, Color(0.3, 0.7, 1.0), 2.4, 12)
	# Escada até a plataforma de baixo e o tobogã-corrimão que desce dela.
	escada(p + Vector3(-1.0, 0, 2.2), 0, 2.2, 14, 0.22, 0.42, Color(0.75, 0.6, 0.45))
	trilho_curvo(PackedVector3Array([p + Vector3(-2.4, 3.5, -1.0), p + Vector3(-4.6, 2.8, 0.6), p + Vector3(-6.0, 1.8, 3.4), p + Vector3(-6.4, 0.9, 6.6)]), Color(1.0, 0.45, 0.6), 1, 0.2)


func _canaleta(p: Vector3, y0: float, y1: float, raio: float, voltas: float, cor: Color, a0: float, partes: int) -> void:
	for i in partes:
		var t0 := float(i) / partes
		var t1 := float(i + 1) / partes
		var pa := p + Vector3(cos(a0 + TAU * voltas * t0) * raio, lerpf(y0, y1, t0), sin(a0 + TAU * voltas * t0) * raio)
		var pb := p + Vector3(cos(a0 + TAU * voltas * t1) * raio, lerpf(y0, y1, t1), sin(a0 + TAU * voltas * t1) * raio)
		malha.viga(pa, pb, Vector2(1.3, 0.12), cor.darkened(0.08 * (i % 2)))
		var fora := Vector3(pa.x - p.x, 0, pa.z - p.z).normalized() * 0.62
		malha.viga(pa + fora + Vector3(0, 0.25, 0), pb + fora + Vector3(0, 0.25, 0), Vector2(0.14, 0.5), cor.lightened(0.12))
		malha.viga(pa - fora + Vector3(0, 0.25, 0), pb - fora + Vector3(0, 0.25, 0), Vector2(0.14, 0.5), cor.lightened(0.12))


func _guarda_sol(p: Vector3, cor: Color) -> void:
	malha.material = MAT_LISO
	malha.viga(p, p + Vector3(0.2, 2.5, 0), Vector2(0.08, 0.08), Color(0.9, 0.9, 0.86))
	for i in 8:
		var a := TAU * i / 8
		var b := TAU * (i + 1) / 8
		malha._triangulo_orientado(p + Vector3(0.2, 2.8, 0), p + Vector3(0.2 + cos(a) * 1.7, 2.15, sin(a) * 1.7), p + Vector3(0.2 + cos(b) * 1.7, 2.15, sin(b) * 1.7), cor if i % 2 == 0 else Color(0.96, 0.95, 0.9), Vector3(cos(a), 1, sin(a)))
	for lado: float in [-1.0, 1.0]:  # espreguiçadeiras
		malha.caixa(p + Vector3(lado * 1.2, 0.32, 0.4), Vector3(0.7, 0.1, 1.5), Color(0.95, 0.95, 0.92))
		malha.caixa(p + Vector3(lado * 1.2, 0.62, -0.5), Vector3(0.7, 0.1, 0.8), Color(0.95, 0.95, 0.92), Vector3(50, 0, 0))
	colisao_caixa(p + Vector3(0, 0.35, 0), Vector3(3.2, 0.7, 2.0))


func _quiosque(p: Vector3) -> void:
	malha.material = MAT_MADEIRA
	bloco(p + Vector3(0, 0.6, 0), Vector3(3.0, 1.2, 2.4), Color(0.75, 0.55, 0.32), 60)
	for i in 4:
		var a := TAU * i / 4 + 0.8
		malha.viga(p + Vector3(cos(a) * 1.7, 0, sin(a) * 1.7), p + Vector3(cos(a) * 1.7, 2.7, sin(a) * 1.7), Vector2(0.13, 0.13), Color(0.6, 0.42, 0.25))
	for j in 3:
		malha.cilindro(p + Vector3(0, 2.5 + j * 0.5, 0), 2.6 - j * 0.75, 0.8, 9, Color(0.82, 0.68, 0.36).darkened(j * 0.1), Vector3.ZERO, 1.6 - j * 0.7)
	placa(p + Vector3(1.6, 1.0, 1.0), 60, "GLUB GRÁTIS", Color(0.25, 0.65, 0.2), Color.WHITE, 2.6, false, 0.55)


## Cercadinho de bate-bate (os carrinhos se mexem: ver MapaMundi).
func _bate_bate(p: Vector3) -> void:
	malha.material = MAT_CHAPA
	malha.caixa(p + Vector3(0, 0.03, 0), Vector3(6.4, 0.06, 4.8), Color(0.3, 0.32, 0.38))
	malha.material = MAT_LISTRAS
	for lado: float in [-1.0, 1.0]:
		malha.caixa(p + Vector3(0, 0.3, lado * 2.4), Vector3(6.6, 0.6, 0.22), Color(1.0, 0.8, 0.2))
		malha.caixa(p + Vector3(lado * 3.2, 0.3, 0), Vector3(0.22, 0.6, 4.8), Color(1.0, 0.8, 0.2))
	colisao_caixa(p + Vector3(0, 0.8, 0), Vector3(6.6, 1.6, 5.0))
	trilho(p + Vector3(-3.4, 0.64, 2.4), p + Vector3(3.4, 0.64, 2.4))
