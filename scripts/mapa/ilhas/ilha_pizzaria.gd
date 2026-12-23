extends IlhaDoMapa
## Pizzaria 24h: a pizza gigante em pé no telhado, a chaminé do forno, as motos paradas e a torre torta
## de caixas do pedido que ninguém entregou.


func _init() -> void:
	altura = 7.0
	cor_da_terra = Color(0.48, 0.27, 0.18)
	cores_do_piso = [Color(0.37, 0.33, 0.33), Color(0.3, 0.27, 0.29)]
	material_do_piso = MAT_BLOQUETE
	borda_do_lugar = ["muro", "cone", "barreira", "entulho", "tapume", "muro"]


func _desenhar_contorno() -> void:
	contorno = contorno_de([19.0, 18.5, 17.0, 19.5, 18.0, 16.5, 18.5, 20.0, 19.5, 18.5, 19.5, 17.5, 17.0, 18.5, 19.5, 18.0])


func _montar_lugar() -> void:
	var c := Vector3(0, 0, -9.2)
	bloco(c + Vector3(0, 2.4, 0), Vector3(11.0, 4.8, 6.0), Color(0.72, 0.28, 0.2), 0, Color(0.34, 0.3, 0.3), true, MAT_TIJOLO)
	malha.material = MAT_LISO
	_malha_brilho(Color(1.0, 0.78, 0.4), 1.6).caixa(Vector3(-3.3, 1.55, -6.16), Vector3(3.6, 1.9, 0.06), Color.WHITE)
	_malha_brilho(Color(1.0, 0.78, 0.4), 1.6).caixa(Vector3(3.6, 1.55, -6.16), Vector3(3.0, 1.9, 0.06), Color.WHITE)
	malha.caixa(Vector3(0, 1.3, -6.14), Vector3(1.9, 2.6, 0.1), Color(0.1, 0.08, 0.08))
	for i in 11:  # toldo listrado
		malha.material = MAT_LISO
		malha.caixa(Vector3(-5.0 + i, 3.0, -5.4), Vector3(1.0, 0.12, 1.7), Color(0.85, 0.16, 0.13) if i % 2 == 0 else Color(0.95, 0.92, 0.84), Vector3(18, 0, 0))
	letreiro = letra(LetreiroDoLugar.Tipo.LUMINOSO, "PIZZARIA 24H", Vector3(0, 4.0, -6.02), 0, 1.05, Color(1.0, 0.3, 0.16), 8.0)
	_pizza_gigante(Vector3(-0.6, 4.8, -9.6))
	# Chaminé do forno.
	malha.material = MAT_TIJOLO
	bloco(Vector3(4.4, 6.0, -11), Vector3(1.3, 2.6, 1.3), Color(0.5, 0.26, 0.2))
	fumaca(Vector3(4.4, 7.5, -11), Color(0.75, 0.7, 0.72), 1.6)
	entrada = Vector3(0, 0, -4.4)
	lugar_do_tapume = Vector3(6.6, 0, -3.4)
	chegada = Vector3(0, 0, 0.4)
	luz(Vector3(0, 3.0, -3.4), Color(1.0, 0.6, 0.3), 12.0, 2.2)
	# Forno a lenha na calçada, motos, van e mesas.
	malha.material = MAT_TIJOLO
	malha.esfera(Vector3(-11.4, 0.7, 4.4), Vector3(2.0, 1.9, 2.0), Color(0.62, 0.36, 0.26), 9, 5)
	colisao_cilindro(Vector3(-11.4, 0, 4.4), 1.9, 2.4)
	malha.material = MAT_LISO
	_malha_brilho(Color(1.0, 0.45, 0.12), 2.4).caixa(Vector3(-10.2, 0.9, 6.0), Vector3(1.1, 0.8, 0.2), Color.WHITE, Vector3(0, 38, 0))
	fogueira(Vector3(-10.0, 1.0, 6.2), 0.5)
	for i in 3:
		_moto(Vector3(-8.6 + i * 1.7, 0, -2.6), 24.0 + i * 6.0, [Color(0.85, 0.2, 0.15), Color(0.2, 0.45, 0.7), Color(0.9, 0.7, 0.2)][i])
	carro_kenney(Vector3(9.8, 0, 6.4), -52, "delivery.glb")
	for p: Vector3 in [Vector3(-4.6, 0, 7.4), Vector3(0.4, 0, 9.8)]:
		_mesa(p)
	_torre_de_caixas(Vector3(12.8, 0, -5.6))
	varal_de_luz(Vector3(-5.5, 3.6, -6), Vector3(-13.5, 3.2, -3.5), [Color(1.0, 0.8, 0.4), Color(1.0, 0.45, 0.3)])
	malha.viga(Vector3(-13.5, 0, -3.5), Vector3(-13.5, 3.2, -3.5), Vector2(0.12, 0.12), Color(0.3, 0.3, 0.32))
	rua(Vector2(-17, 1.6), Vector2(17, 3.2))
	# Engradados em escada até o telhado.
	for i in 5:
		var h := 0.9 * (i + 1)
		malha.material = MAT_MADEIRA
		bloco(Vector3(6.7, h * 0.5, -6.6 - i * 1.55), Vector3(1.9, h, 1.5), Color(0.62, 0.45, 0.28).darkened(0.08 * (i % 3)), 0, Color(0.72, 0.55, 0.36))
	rampinha(Vector3(3.0, 0, 6.0), 90)
	ledge(Vector3(-2.6, 0, 3.8), Vector3(-8.2, 0, 1.6), 0.5, 0.8, Color(0.6, 0.55, 0.5))
	corrimao(Vector3(4.0, 0, 12.6), Vector3(-5.0, 0, 13.4), 0.62)
	latinhas = [Vector3(-5.4, 0.95, 2.7), Vector3(-0.6, 1.0, 13.0), Vector3(-2.6, 1.0, 13.2), Vector3(-7.4, 0, -14.6), Vector3(14.5, 0, 0.4), Vector3(6.7, 1.8, -8.15),
		Vector3(-14.4, 0, 8.0), Vector3(8.6, 0, 12.2)]
	douradas = [Vector3(3.2, 4.8, -7.4), Vector3(1.4, 0, -14.4)]
	rotas = [[Vector3(-8, 0, 11.0), Vector3(3, 0, 15.2)], [Vector3(-14.5, 0, -6.0), Vector3(-8.5, 0, -8.0)]]


func _pizza_gigante(p: Vector3) -> void:
	var antigo := malha.base
	malha.base = Transform3D(Basis.from_euler(Vector3(deg_to_rad(64.0), 0, deg_to_rad(-7.0))), p + Vector3(0, 3.7, 0))
	malha.material = MAT_LISO
	var n := 12
	for i in n:
		if i == 10:
			continue  # a fatia que alguém comeu
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var pa := Vector3(cos(a), 0, sin(a))
		var pb := Vector3(cos(b), 0, sin(b))
		malha._triangulo_orientado(Vector3(0, 0.2, 0), pb * 3.7 + Vector3(0, 0.2, 0), pa * 3.7 + Vector3(0, 0.2, 0), Color(0.98, 0.76, 0.28) if i % 2 == 0 else Color(0.94, 0.68, 0.24), Vector3.UP)
		malha._triangulo_orientado(Vector3(0, -0.2, 0), pa * 4.2 - Vector3(0, 0.2, 0), pb * 4.2 - Vector3(0, 0.2, 0), Color(0.55, 0.33, 0.16), Vector3.DOWN)
		malha.viga(pa * 3.95 + Vector3(0, 0.1, 0), pb * 3.95 + Vector3(0, 0.1, 0), Vector2(0.62, 0.62), Color(0.78, 0.5, 0.24))
		malha.quad(pa * 4.0 - Vector3(0, 0.2, 0), pb * 4.0 - Vector3(0, 0.2, 0), pb * 4.0 + Vector3(0, 0.2, 0), pa * 4.0 + Vector3(0, 0.2, 0), Color(0.7, 0.44, 0.2), pa + pb)
	for q: Vector2 in [Vector2(1.6, 0.8), Vector2(-1.5, 1.3), Vector2(-2.4, -0.7), Vector2(0.5, -0.9), Vector2(-0.5, 2.8), Vector2(2.5, 1.9), Vector2(-0.9, -2.4), Vector2(0.4, 1.5)]:
		malha.cilindro(Vector3(q.x, 0.18, q.y), 0.52, 0.14, 8, Color(0.75, 0.14, 0.1))
	for q: Vector2 in [Vector2(0.9, 2.3), Vector2(-1.9, 0.3), Vector2(-0.4, -1.5)]:
		malha.cilindro(Vector3(q.x, 0.18, q.y), 0.24, 0.16, 6, Color(0.14, 0.13, 0.14))
	# Queijo derretido escorrendo da borda de baixo.
	for x: float in [-1.6, -0.5, 1.1, 1.9]:
		malha.caixa(Vector3(x, 0.24, 3.9), Vector3(0.36, 0.12, 1.3 + 0.5 * absf(x)), Color(0.99, 0.8, 0.36))
	malha.base = antigo
	for x: float in [-2.2, 2.2]:
		malha.viga(p + Vector3(x, 0, -1.6), p + Vector3(x, 3.4, -0.7), Vector2(0.24, 0.24), Color(0.32, 0.32, 0.35))


func _moto(p: Vector3, giro: float, cor: Color) -> void:
	var antigo := malha.base
	malha.base = _transformacao(p, giro) * Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(10.0))), Vector3.ZERO)
	malha.material = MAT_LISO
	for z: float in [-0.62, 0.62]:
		malha.cilindro(Vector3(-0.08, 0.34, z), 0.34, 0.16, 9, Color(0.08, 0.08, 0.09), Vector3(0, 0, -90))
	malha.caixa(Vector3(0, 0.62, 0.05), Vector3(0.26, 0.34, 0.9), cor)
	malha.caixa(Vector3(0, 0.84, -0.3), Vector3(0.28, 0.12, 0.7), Color(0.1, 0.1, 0.1))
	malha.viga(Vector3(0, 0.4, 0.62), Vector3(0, 1.12, 0.42), Vector2(0.08, 0.08), Color(0.6, 0.62, 0.65))
	malha.caixa(Vector3(0, 1.12, 0.42), Vector3(0.7, 0.06, 0.06), Color(0.15, 0.15, 0.16))
	malha.caixa(Vector3(0, 1.12, -0.62), Vector3(0.56, 0.5, 0.52), Color(0.95, 0.9, 0.8))
	malha.caixa(Vector3(0, 1.12, -0.62), Vector3(0.58, 0.16, 0.54), Color(0.85, 0.16, 0.12))
	malha.base = antigo
	colisao_caixa(p + Vector3(0, 0.6, 0), Vector3(0.7, 1.2, 1.7), giro)


func _mesa(p: Vector3) -> void:
	malha.material = MAT_LISO
	malha.cilindro(p, 0.08, 0.8, 6, Color(0.3, 0.3, 0.32))
	malha.cilindro(p + Vector3(0, 0.8, 0), 0.85, 0.08, 9, Color(0.9, 0.88, 0.82))
	malha.cilindro(p + Vector3(0, 0.8, 0), 0.05, 1.7, 5, Color(0.85, 0.85, 0.8))
	for i in 8:
		var a := TAU * i / 8
		var b := TAU * (i + 1) / 8
		malha._triangulo_orientado(p + Vector3(0, 2.75, 0), p + Vector3(cos(a) * 1.5, 2.2, sin(a) * 1.5), p + Vector3(cos(b) * 1.5, 2.2, sin(b) * 1.5), Color(0.85, 0.2, 0.15) if i % 2 == 0 else Color(0.95, 0.92, 0.85), Vector3(cos(a), 1, sin(a)))
	colisao_cilindro(p, 0.85, 0.88)


## Piada: o pedido nº 1, até hoje esperando.
func _torre_de_caixas(p: Vector3) -> void:
	malha.material = MAT_LISO
	for i in 17:
		malha.caixa(p + Vector3(sin(i * 0.55) * 0.16 + i * 0.02, 0.1 + i * 0.2, cos(i * 0.8) * 0.1), Vector3(1.2, 0.18, 1.2), Color(0.8, 0.62, 0.42) if i % 3 else Color(0.9, 0.85, 0.75), Vector3(0, i * 13.0, 0))
	colisao_caixa(p + Vector3(0, 1.7, 0), Vector3(1.3, 3.4, 1.3))
	placa(p + Vector3(-0.2, 1.1, 1.0), -14, "PEDIDO Nº 1", Color(0.95, 0.92, 0.85), Color(0.75, 0.12, 0.1), 1.7, false, 0.42)
