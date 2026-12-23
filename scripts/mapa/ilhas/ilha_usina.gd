extends IlhaDoMapa
## Usina Nuclear, a mais alta: a torre de resfriamento soltando vapor, a cúpula do reator, a torre de
## transmissão e os canos grossos despejando Glub no mar.


func _init() -> void:
	altura = 15.0
	cor_da_terra = Color(0.36, 0.33, 0.24)
	cores_do_piso = [Color(0.38, 0.4, 0.34), Color(0.31, 0.33, 0.29)]
	material_do_piso = MAT_CONCRETO
	borda_do_lugar = ["grade", "barreira", "cano", "entulho", "grade", "cano"]


func _desenhar_contorno() -> void:
	contorno = contorno_de([22.0, 20.5, 21.0, 22.0, 21.5, 22.0, 20.5, 21.0, 22.0, 21.0, 20.0, 21.5, 22.0, 20.5, 21.5, 21.0])


func _montar_lugar() -> void:
	_torre_de_resfriamento(Vector3(-1.0, 0, -11.4))
	entrada = Vector3(-1.0, 0, -3.4)
	lugar_do_tapume = Vector3(5.0, 0, -4.6)
	chegada = Vector3(-1.0, 0, 0.8)
	# Portal blindado na base da torre.
	malha.material = MAT_LISTRAS
	bloco(Vector3(-3.7, 1.7, -5.2), Vector3(0.7, 3.4, 1.6), Color(1.0, 0.82, 0.2))
	bloco(Vector3(1.7, 1.7, -5.2), Vector3(0.7, 3.4, 1.6), Color(1.0, 0.82, 0.2))
	malha.caixa(Vector3(-1.0, 3.65, -5.2), Vector3(6.4, 0.7, 1.7), Color(1.0, 0.82, 0.2))
	malha.material = MAT_LISO
	malha.caixa(Vector3(-1.0, 1.65, -5.5), Vector3(4.8, 3.3, 0.2), Color(0.05, 0.07, 0.05))
	_malha_brilho(Color(0.5, 1.0, 0.25), 1.8).caixa(Vector3(-1.0, 0.5, -5.36), Vector3(4.0, 0.5, 0.06), Color.WHITE)
	letreiro = letra(LetreiroDoLugar.Tipo.OBRA, "PERIGO: TRABALHO", Vector3(-1.0, 3.68, -4.27), 0, 0.62, Color(0.1, 0.09, 0.08), 5.4)
	# Cúpula do reator e sala de controle.
	malha.material = MAT_CONCRETO
	malha.esfera(Vector3(12.6, 0.4, -6.8), Vector3(4.0, 4.4, 4.0), Color(0.66, 0.68, 0.62), 11, 6)
	colisao_cilindro(Vector3(12.6, 0, -6.8), 4.0, 5.0)
	malha.material = MAT_LISO
	for i in 3:  # símbolo de radiação na cúpula
		var a := TAU * i / 3 + PI * 0.5
		malha.caixa(Vector3(11.2 + cos(a) * 0.75, 2.6 + sin(a) * 0.75, -3.1), Vector3(0.8, 0.62, 0.1), Color(0.1, 0.1, 0.1), Vector3(-26, -20, rad_to_deg(a)))
	bloco(Vector3(-13.6, 1.5, 5.6), Vector3(6.0, 3.0, 4.2), Color(0.5, 0.55, 0.46), 38, Color(0.36, 0.38, 0.34), true, MAT_CHAPA)
	var t := _transformacao(Vector3(-13.6, 0, 5.6), 38)
	_malha_brilho(Color(0.6, 1.0, 0.45), 1.4).caixa(t * Vector3(0, 1.9, 2.13), Vector3(4.6, 0.8, 0.06), Color.WHITE, Vector3(0, 38, 0))
	placa(t * Vector3(0, 3.5, 1.6), 38, "0 DIAS SEM ACIDENTE", Color(0.9, 0.9, 0.85), Color(0.8, 0.12, 0.1), 4.6, false, 0.55)
	_torre_de_transmissao(Vector3(14.2, 0, 9.6))
	# Canos: um atravessa a ilha (dá para deslizar) e três despejam Glub.
	cano(Vector3(-8.0, 0.9, 11.6), Vector3(6.6, 0.9, 12.6), 0.5, Color(0.55, 0.5, 0.3))
	for x: float in [-7.0, -2.2, 3.2]:
		var borda := borda_na_direcao(Vector2(x, 20.0))
		var de := Vector3(borda.x, -1.8, borda.y) * Vector3(0.86, 1, 0.86)
		var fim := Vector3(borda.x, -1.8, borda.y) * Vector3(1.09, 1, 1.09)
		malha.material = MAT_FERRUGEM
		malha.cilindro(de, 1.05, de.distance_to(fim), 9, Color(0.6, 0.55, 0.32), Vector3(90, rad_to_deg(atan2(fim.x - de.x, fim.z - de.z)), 0))
		malha.material = MAT_LISO
		_malha_brilho(Color(0.45, 0.95, 0.2), 1.2).viga(fim + Vector3(0, -0.2, 0), Vector3(fim.x * 1.06, -altura - 0.5, fim.z * 1.06), Vector2(1.5, 0.5), Color.WHITE)
	for p: Vector3 in [Vector3(6.4, 0, 3.0), Vector3(7.3, 0, 3.4), Vector3(6.9, 0, 2.2), Vector3(-7.4, 0, -3.0), Vector3(-8.2, 0, -2.4)]:
		malha.material = MAT_LISO
		barril(p, Color(0.9, 0.75, 0.15))
	# Piada: a vaca de três olhos no gramado proibido.
	_vaca(Vector3(-15.4, 0, -6.2))
	poste_urbano(Vector3(8.8, 0, -1.0), 180, Color(0.8, 1.0, 0.6))
	luz(Vector3(-1, 3.0, -3.0), Color(0.6, 1.0, 0.4), 12.0, 2.2)
	luz(Vector3(-10, 3.4, 8), Color(0.7, 1.0, 0.5), 10.0, 1.4)
	rampinha(Vector3(-11.6, 0, 0.6), 110)
	corrimao(Vector3(-6.6, 0, 3.0), Vector3(2.2, 0, 4.2), 0.62)
	ledge(Vector3(4.2, 0, 7.4), Vector3(10.4, 0, 6.2), 0.5, 0.8, Color(0.55, 0.57, 0.5))
	trilho_curvo(PackedVector3Array([Vector3(-8.8, 0.6, 8.2), Vector3(-10.2, 2.0, 7.0), Vector3(-12.4, 3.4, 6.2)]), Color(0.9, 0.75, 0.15))
	latinhas = [Vector3(-2.2, 1.0, 3.6), Vector3(0.0, 1.85, 12.15), Vector3(-3.0, 1.85, 11.95), Vector3(7.4, 0.95, 6.8), Vector3(17.6, 0, 3.6), Vector3(-17.6, 0, 0.6),
		Vector3(9.6, 0, -14.2), Vector3(-10.4, 0, 15.8)]
	douradas = [Vector3(-14.4, 3.05, 6.2), Vector3(-2.0, 0, -19.2)]
	rotas = [[Vector3(-6, 0, 7.0), Vector3(3, 0, 8.6)], [Vector3(-12, 0, -11.0), Vector3(-9, 0, -3.8)]]


func _torre_de_resfriamento(p: Vector3) -> void:
	var niveis := [[0.0, 5.7], [2.6, 5.0], [5.6, 4.1], [8.6, 3.7], [11.0, 3.9], [12.6, 4.3]]
	for i in niveis.size() - 1:
		malha.material = MAT_LISTRAS if i == 3 else MAT_CONCRETO
		var h: float = niveis[i + 1][0] - niveis[i][0]
		malha.cilindro(p + Vector3(0, niveis[i][0], 0), niveis[i][1], h, 14, Color(0.68, 0.67, 0.62) if i != 3 else Color(0.9, 0.35, 0.25), Vector3.ZERO, niveis[i + 1][1], false)
	malha.material = MAT_LISO
	malha.cilindro(p + Vector3(0, 12.2, 0), 4.0, 0.05, 14, Color(0.12, 0.16, 0.1))
	var antes := p + Vector3(2.0, 8.4, 3.2)
	for q: Vector3 in [Vector3(2.4, 7.2, 3.3), Vector3(1.8, 6.2, 3.7), Vector3(2.7, 4.8, 3.5), Vector3(2.3, 3.6, 4.2)]:
		malha.viga(antes, p + q, Vector2(0.14, 0.2), Color(0.14, 0.15, 0.13))
		antes = p + q
	_malha_brilho(Color(1.0, 0.2, 0.15), 2.6).caixa(p + Vector3(0, 12.9, 4.2), Vector3(0.4, 0.4, 0.4), Color.WHITE)
	colisao_cilindro(p, 5.6, 12.5)
	fumaca(p + Vector3(0, 12.6, 0), Color(0.75, 0.95, 0.68), 4.2, 18, 2.4)


func _torre_de_transmissao(p: Vector3) -> void:
	malha.material = MAT_LISO
	var aco := Color(0.55, 0.57, 0.6)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			malha.viga(p + Vector3(x, 0, z), p + Vector3(x * 0.25, 9.0, z * 0.25), Vector2(0.14, 0.14), aco)
	for i in 5:
		var k := 1.0 - i * 0.16
		var y := 0.6 + i * 1.8
		malha.viga(p + Vector3(-k, y, k), p + Vector3(k * 0.84, y + 1.7, k * 0.84), Vector2(0.08, 0.08), aco)
		malha.viga(p + Vector3(k, y, k), p + Vector3(-k * 0.84, y + 1.7, k * 0.84), Vector2(0.08, 0.08), aco)
	for y: float in [6.6, 8.2]:
		malha.viga(p + Vector3(-2.4, y, 0), p + Vector3(2.4, y, 0), Vector2(0.14, 0.14), aco)
		for x: float in [-2.2, 2.2]:
			malha.caixa(p + Vector3(x, y - 0.35, 0), Vector3(0.18, 0.6, 0.18), Color(0.4, 0.75, 0.7))
	colisao_caixa(p + Vector3(0, 4.5, 0), Vector3(2.1, 9.0, 2.1))


func _vaca(p: Vector3) -> void:
	malha.material = MAT_GRAMA
	malha.caixa(p + Vector3(0, 0.03, 0), Vector3(4.0, 0.06, 3.4), Color(0.4, 0.62, 0.2), Vector3(0, 20, 0))
	var antigo := malha.base
	malha.base = _transformacao(p, 62)
	malha.material = MAT_LISO
	var verde := Color(0.72, 0.85, 0.6)
	malha.caixa(Vector3(0, 1.0, 0), Vector3(0.85, 0.85, 1.7), verde)
	malha.caixa(Vector3(0.05, 1.2, 0.2), Vector3(0.88, 0.5, 0.6), Color(0.2, 0.26, 0.2))
	for x: float in [-0.3, 0.3]:
		for z: float in [-0.65, 0.65]:
			malha.caixa(Vector3(x, 0.3, z), Vector3(0.2, 0.6, 0.2), verde.darkened(0.15))
	malha.caixa(Vector3(0, 1.5, 1.05), Vector3(0.55, 0.55, 0.6), verde)
	malha.caixa(Vector3(0, 1.36, 1.38), Vector3(0.45, 0.28, 0.14), Color(0.92, 0.65, 0.65))
	for x: float in [-0.18, 0.0, 0.18]:
		malha.caixa(Vector3(x, 1.66 + (0.1 if x == 0.0 else 0.0), 1.36), Vector3(0.11, 0.13, 0.05), Color(0.05, 0.05, 0.05))
	malha.base = antigo
	colisao_caixa(p + Vector3(0, 0.8, 0), Vector3(1.0, 1.6, 2.2), 62)
