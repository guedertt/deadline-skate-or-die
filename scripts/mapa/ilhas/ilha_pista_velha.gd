extends IlhaDoMapa
## Pista Velha, a mais baixa: loja de skate com o shape gigante no telhado, o bowl de quarter pipes
## atrás do portão, a quadra e as casinhas do bairro.


func _init() -> void:
	altura = 3.0
	cor_da_terra = Color(0.45, 0.3, 0.2)
	cores_do_piso = [Color(0.36, 0.34, 0.37), Color(0.29, 0.28, 0.32)]
	borda_do_lugar = ["muro", "tapume", "pneus", "entulho", "grade", "muro"]


func _desenhar_contorno() -> void:
	contorno = contorno_de([21.0, 19.5, 21.5, 19.0, 20.0, 21.5, 19.5, 21.0, 20.5, 18.5, 20.0, 21.5, 21.0, 20.0, 21.0, 20.0])


func _montar_lugar() -> void:
	# Bowl: três quarter pipes em U, pintados, com o portão na frente.
	quarter_pipe(Vector3(-2, 0, -12.4), 180, 10.0, 3.2, 52, 1.6, Color(0.55, 0.62, 0.68))
	quarter_pipe(Vector3(-7.4, 0, -8.6), -90, 6.4, 3.0, 50, 1.4, Color(0.62, 0.52, 0.66))
	quarter_pipe(Vector3(3.4, 0, -9.6), 90, 4.4, 2.6, 48, 1.2, Color(0.6, 0.6, 0.45))
	malha.material = MAT_LISO
	for i in 14:
		var a := TAU * i / 14
		var b := TAU * (i + 1) / 14
		var c := Vector3(-2, 0.03, -9.6)
		malha._triangulo_orientado(c, c + Vector3(cos(b), 0, sin(b)) * 2.7, c + Vector3(cos(a), 0, sin(a)) * 2.7, Color(0.92, 0.42, 0.18) if i % 2 == 0 else Color(0.95, 0.8, 0.3), Vector3.UP)
	entrada = Vector3(-2, 0, -6.2)
	lugar_do_tapume = Vector3(4.0, 0, -5.3)
	chegada = Vector3(-2, 0, -2.2)
	_portao()
	_loja()
	_quadra()
	casinha(Vector3(14.6, 0, -8.2), -62, Vector3(4.6, 2.8, 4.0), Color(0.86, 0.5, 0.36), Color(0.5, 0.25, 0.2))
	casinha(Vector3(14.4, 0, 9.2), -38, Vector3(5.0, 3.1, 4.2), Color(0.5, 0.66, 0.6), Color(0.45, 0.42, 0.42))
	casinha(Vector3(-13.4, 0, 12.0), 34, Vector3(4.4, 2.7, 3.8), Color(0.88, 0.74, 0.4), Color(0.42, 0.24, 0.22), false)
	# Rua do bairro, poste, carro sem roda e o muro pichado.
	rua(Vector2(-6, 2.0), Vector2(18, -0.6))
	poste(Vector3(8.5, 0, -4.2), Color(1.0, 0.72, 0.4), 5.4, 180)
	carro(Vector3(9.8, 0, 3.6), 78, Color(0.75, 0.68, 0.25), true)
	arvore_morta(Vector3(-15.2, 0, -8.0), 4.2)
	orelhao(Vector3(-5.4, 0, 3.2), 20)
	luz(Vector3(-2, 4.0, -8), Color(1.0, 0.65, 0.35), 13.0, 2.0)
	# Para brincar: rampinha → corrimão → borda, e o corrimão que leva ao telhado da loja.
	rampinha(Vector3(8.4, 0, 6.6), -90)
	corrimao(Vector3(3.6, 0, 6.6), Vector3(-3.6, 0, 6.6), 0.62)
	banco(Vector3(5.2, 0, 1.4), 0, 3.4, Color(0.62, 0.58, 0.5))
	trilho_curvo(PackedVector3Array([Vector3(-2.6, 0.5, -1.4), Vector3(-6.6, 2.5, -0.4), Vector3(-10.4, 5.0, 0.9)]), Color(0.85, 0.25, 0.2))
	# Piada: a lápide do joelho.
	bloco(Vector3(-17.0, 0.6, 5.6), Vector3(1.3, 1.2, 0.3), Color(0.55, 0.55, 0.58), 62, Color(0.6, 0.6, 0.62), true, MAT_PEDRA)
	letra(LetreiroDoLugar.Tipo.PEDRA, "AQUI JAZ\nMEU JOELHO\n1987-2003", Vector3(-17.0, 0.68, 5.6) + Vector3(sin(deg_to_rad(62.0)), 0, cos(deg_to_rad(62.0))) * 0.155, 62, 0.2, Color(0.12, 0.12, 0.14), 1.15, TemaDaInterface.fonte_marcador())
	latinhas = [Vector3(6, 0, -14.5), Vector3(0, 1.0, 6.6), Vector3(-2.4, 1.0, 6.6), Vector3(-2, 1.3, -15.6), Vector3(15.5, 0, 4.0), Vector3(-9, 0, 15.4),
		Vector3(1.5, 0, 16.6), Vector3(11.4, 0, -12.6)]
	douradas = [Vector3(-13.6, 4.75, 2.4), Vector3(-6.0, 0, -18.2)]
	rotas = [[Vector3(-2, 0, 10.5), Vector3(8.5, 0, 12.5)], [Vector3(10.5, 0, -3.0), Vector3(16.5, 0, -2.6)]]


func _portao() -> void:
	for x: float in [-5.4, 1.4]:
		malha.material = MAT_FERRUGEM
		bloco(Vector3(x, 1.8, -6.36), Vector3(0.34, 3.6, 0.34), Color(0.7, 0.38, 0.25))
	malha.material = MAT_ONDULADO
	malha.caixa(Vector3(-2, 3.7, -6.2), Vector3(7.6, 1.15, 0.16), Color(0.2, 0.2, 0.24), Vector3(0, 0, -2.5))
	malha.material = MAT_LISO
	for lado: float in [-1.0]:  # uma folha do portão, aberta e torta (a outra alguém levou)
		var dobra := Vector3(-2 + 3.3 * lado, 0, -6.2)
		for j in 6:
			var p := dobra + Vector3(0.35 * lado, 0, 0.42) * j * 0.8
			malha.viga(p + Vector3(0, 0.1, 0), p + Vector3(0, 2.1 - j * 0.05, 0), Vector2(0.05, 0.05), Color(0.5, 0.52, 0.56))
		for y: float in [0.3, 1.9]:
			malha.viga(dobra + Vector3(0, y, 0), dobra + Vector3(1.4 * lado, y - 0.1, 1.68), Vector2(0.05, 0.05), Color(0.5, 0.52, 0.56))
	letreiro = letra(LetreiroDoLugar.Tipo.CHAPA, "PISTA VELHA", Vector3(-2, 3.7, -6.02), 0, 1.1, Color(1.0, 0.74, 0.16), 7.0)
	letreiro.rotation.z = deg_to_rad(-2.5)


func _loja() -> void:
	var giro := 42.0
	var c := Vector3(-13.2, 0, 2.6)
	var t := _transformacao(c, giro)
	bloco(c + Vector3(0, 2.3, 0), Vector3(7.2, 4.6, 5.6), Color(0.6, 0.32, 0.26), giro, Color(0.32, 0.3, 0.32), true, MAT_TIJOLO)
	malha.material = MAT_LISO
	_malha_brilho(Color(1.0, 0.8, 0.45), 1.5).caixa(t * Vector3(-1.2, 1.5, 2.83), Vector3(3.4, 1.9, 0.06), Color.WHITE, Vector3(0, giro, 0))
	malha.caixa(t * Vector3(2.2, 1.15, 2.84), Vector3(1.2, 2.3, 0.08), Color(0.12, 0.12, 0.14), Vector3(0, giro, 0))
	for x: float in [-2.4, -1.2, 0.0]:  # shapes na vitrine
		malha.caixa(t * Vector3(x, 1.5, 2.9), Vector3(0.36, 1.4, 0.05), [Color(0.9, 0.3, 0.4), Color(0.3, 0.75, 0.8), Color(0.2, 0.2, 0.22)][int(x / 1.2) + 2], Vector3(0, giro, 8))
	malha.material = MAT_ONDULADO
	malha.caixa(t * Vector3(0, 3.0, 3.4), Vector3(7.4, 0.14, 1.5), Color(0.2, 0.55, 0.45), Vector3(16, giro, 0))
	# O shape gigante em pé no telhado, com as quatro rodas para a rua.
	malha.material = MAT_MADEIRA
	var s := _transformacao(t * Vector3(0.4, 4.6, 0.6), giro)
	var antigo := malha.base
	malha.base = s * Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(-24.0))), Vector3(0, 2.6, 0))
	malha.caixa(Vector3(0, 0, 0), Vector3(1.7, 4.4, 0.22), Color(0.88, 0.28, 0.2))
	malha.caixa(Vector3(0, 2.6, -0.22), Vector3(1.66, 1.1, 0.22), Color(0.88, 0.28, 0.2), Vector3(-24, 0, 0))
	malha.caixa(Vector3(0, -2.6, -0.22), Vector3(1.66, 1.1, 0.22), Color(0.88, 0.28, 0.2), Vector3(24, 0, 0))
	malha.material = MAT_LISO
	for y: float in [-1.5, 1.5]:
		malha.caixa(Vector3(0, y, 0.25), Vector3(1.5, 0.22, 0.3), Color(0.7, 0.72, 0.75))
		for x: float in [-0.72, 0.72]:
			malha.cilindro(Vector3(x - 0.17, y, 0.42), 0.36, 0.34, 9, Color(0.95, 0.92, 0.8), Vector3(0, 0, -90))
	malha.base = antigo
	letra(LetreiroDoLugar.Tipo.CAIXA_DE_LUZ, "LOJA DO SEU ZÉ", t * Vector3(0, 3.55, 2.95), giro, 0.72, Color(0.62, 0.1, 0.08), 5.6)


func _quadra() -> void:
	malha.material = MAT_CONCRETO
	malha.caixa(Vector3(1.5, 0.015, 12.2), Vector3(12, 0.03, 6.6), Color(0.27, 0.45, 0.42))
	malha.material = MAT_LISO
	for z: float in [9.1, 15.3]:
		malha.caixa(Vector3(1.5, 0.04, z), Vector3(11.6, 0.02, 0.12), Color(0.85, 0.85, 0.8))
	malha.caixa(Vector3(1.5, 0.04, 12.2), Vector3(0.12, 0.02, 6.2), Color(0.85, 0.85, 0.8))
	for x: float in [-4.4, 7.4]:  # traves
		var lado := signf(x - 1.5)
		for z: float in [11.0, 13.4]:
			bloco(Vector3(x, 0.9, z), Vector3(0.12, 1.8, 0.12), Color(0.88, 0.88, 0.86))
		malha.caixa(Vector3(x, 1.8, 12.2), Vector3(0.12, 0.12, 2.5), Color(0.88, 0.88, 0.86))
		for j in 5:
			malha.viga(Vector3(x, 1.75, 11.0 + j * 0.6), Vector3(x + lado * 0.8, 0.05, 11.0 + j * 0.6), Vector2(0.03, 0.03), Color(0.7, 0.7, 0.7))
	malha.esfera(Vector3(4.6, 0.25, 13.6), Vector3.ONE * 0.24, Color(0.92, 0.9, 0.85), 7, 5)
