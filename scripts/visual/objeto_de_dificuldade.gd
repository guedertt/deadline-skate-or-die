class_name ObjetoDeDificuldade
## O objeto de cada dificuldade: chinelo velho (Rolê), shape ralado e quebrado na ponta (Quebrada) e caveira
## (Deadline). O mesmo desenho pende das tábuas da escolha e fica pregado no tapume do mapa.
## Cabe em 60 × 100 unidades, centrado, de frente para +Z (quem chama escala com `m.base`).

const ICONE := "dificuldade_%s"


static func desenhar(m: MalhaLowPoly, id: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	match id:
		"role":
			_chinelo(m, rng)
		"deadline":
			_caveira(m)
		_:
			_shape(m, rng)


static func _chinelo(m: MalhaLowPoly, rng: RandomNumberGenerator) -> void:
	var sola := PackedVector2Array([Vector2(-10, 46), Vector2(8, 47), Vector2(21, 34), Vector2(22, 14), Vector2(15, -8), Vector2(17, -34), Vector2(8, -47),
		Vector2(-8, -47), Vector2(-17, -34), Vector2(-14, -8), Vector2(-20, 14), Vector2(-20, 34)])
	Madeira3D.bloco(m, sola, -6, 1, 2.0, Color(0.93, 0.92, 0.86), Color(0.75, 0.74, 0.7), rng, 0.0)
	var palmilha := PackedVector2Array()
	for p in sola:
		palmilha.append(p * 0.93)
	Madeira3D.bloco(m, palmilha, 0, 4, 1.4, Color(0.3, 0.62, 0.86), Color(0.18, 0.4, 0.6), rng, 0.8)
	# Marca do pé: calcanhar e dedão gastos.
	m.cilindro(Vector3(0, -30, 4.6), 9.0, 0.4, 7, Color(0.22, 0.47, 0.68), Vector3(90, 0, 0))
	m.cilindro(Vector3(-8, 32, 4.6), 5.0, 0.4, 6, Color(0.22, 0.47, 0.68), Vector3(90, 0, 0))
	for lado: float in [-1.0, 1.0]:
		m.viga(Vector3(0, 28, 6), Vector3(lado * 11, 12, 15), Vector2(6, 4), Color(0.97, 0.96, 0.9))
		m.viga(Vector3(lado * 11, 12, 15), Vector3(lado * 18, -8, 3), Vector2(7, 4), Color(0.97, 0.96, 0.9))


static func _shape(m: MalhaLowPoly, rng: RandomNumberGenerator) -> void:
	# De baixo para cima: a ponta de baixo partiu e mostra a madeira crua.
	var deck := PackedVector2Array([Vector2(-8, 50), Vector2(8, 50), Vector2(16, 42), Vector2(17, 26), Vector2(17, -30), Vector2(10, -24), Vector2(6, -38),
		Vector2(-1, -29), Vector2(-7, -43), Vector2(-11, -31), Vector2(-17, -36), Vector2(-17, 26), Vector2(-16, 42)])
	Madeira3D.bloco(m, deck, -4, 2, 1.6, Color(0.93, 0.76, 0.5), Color(0.72, 0.5, 0.3), rng, 0.6)
	var pintura := PackedVector2Array([Vector2(-7, 47), Vector2(7, 47), Vector2(13.5, 40), Vector2(14.5, 25), Vector2(14.5, -14), Vector2(6, -8), Vector2(0, -17), Vector2(-8, -9),
		Vector2(-14.5, -19), Vector2(-14.5, 25), Vector2(-13.5, 40)])
	Madeira3D.bloco(m, pintura, 2, 3.4, 0.8, Color(0.5, 0.78, 0.12), Color(0.3, 0.5, 0.08), rng, 0.4)
	for r: Array in [[-6.0, 8.0, 26.0, 12.0], [2.0, 14.0, 30.0, -9.0], [7.0, 0.0, 16.0, 16.0]]:  # ralado de corrimão
		m.caixa(Vector3(r[0], r[1], 4.4), Vector3(2.6, r[2], 0.5), Color(0.95, 0.86, 0.66), Vector3(0, 0, r[3]))
	m.caixa(Vector3(0, 30, 7), Vector3(20, 9, 5), Color(0.62, 0.64, 0.7))
	m.caixa(Vector3(0, 30, 11), Vector3(40, 4.5, 4.5), Color(0.8, 0.82, 0.86))
	for x: float in [-19.0, 19.0]:
		m.cilindro(Vector3(x - 4, 30, 12), 7.0, 8.0, 8, Color(0.95, 0.92, 0.82), Vector3(0, 0, -90))


static func _caveira(m: MalhaLowPoly) -> void:
	var osso := Color(0.95, 0.9, 0.78)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var cranio := PackedVector2Array([Vector2(-14, 32), Vector2(12, 33), Vector2(25, 22), Vector2(28, 4), Vector2(22, -9), Vector2(13, -14), Vector2(-13, -14), Vector2(-22, -9),
		Vector2(-28, 5), Vector2(-25, 22)])
	Madeira3D.bloco(m, cranio, -14, 10, 7.0, osso, osso.darkened(0.25), rng, 1.5)
	var dentes := PackedVector2Array([Vector2(-13, -11), Vector2(13, -11), Vector2(11, -27), Vector2(-11, -27)])
	Madeira3D.bloco(m, dentes, -8, 7, 2.5, osso.darkened(0.08), osso.darkened(0.3), rng, 0.5)
	for lado: float in [-1.0, 1.0]:
		m.cilindro(Vector3(lado * 11.5, 3, 11.4), 8.0, 1.0, 6, Color(0.07, 0.03, 0.03), Vector3(90, 0, 0))
		m.cilindro(Vector3(lado * 11.5, 2, 12.5), 2.6, 0.8, 5, Color(1.0, 0.35, 0.1), Vector3(90, 0, 0))
		m.caixa(Vector3(lado * 11, 13.5, 13), Vector3(17, 3.5, 5), osso.darkened(0.12), Vector3(0, 0, lado * 16))
	_tri_escuro(m)
	for i in 5:
		m.caixa(Vector3(-8 + i * 4.0, -19, 8), Vector3(0.9, 13, 1.2), Color(0.2, 0.12, 0.08))


static func _tri_escuro(m: MalhaLowPoly) -> void:
	m.triangulo(Vector3(0, -3, 12.6), Vector3(-4, -10, 12.6), Vector3(4, -10, 12.6), Color(0.07, 0.03, 0.03))


## Labaredas atrás da caveira: três cores, cada uma uma peça solta para quem chama animar.
static func labareda(cor: int) -> ArrayMesh:
	var m := MalhaLowPoly.new()
	var largura: float = [47.0, 38.0, 28.0][cor]
	var altura: float = [98.0, 78.0, 58.0][cor]
	for i in 5:
		var x := lerpf(-largura, largura, i / 4.0)
		var h: float = altura * [0.55, 0.85, 1.0, 0.78, 0.6][i]
		var l := largura * 0.34
		m.triangulo(Vector3(x - l, 0, cor), Vector3(x + l, 0, cor), Vector3(x + l * (0.3 if i % 2 else -0.3), h, cor), Color.WHITE)
	return m.construir(null)
