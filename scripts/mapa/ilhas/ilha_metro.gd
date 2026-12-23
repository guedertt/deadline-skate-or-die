extends IlhaDoMapa
## Metrô Linha Final: a ilha cortada pela vala, o trem parado com o último vagão pendurado no mar, a boca
## da estação e a torre do relógio que parou às 3h33.

const VALA := Vector2(6.0, 10.2)
const FUNDO := 2.4


func _init() -> void:
	altura = 5.0
	cor_da_terra = Color(0.34, 0.29, 0.28)
	cores_do_piso = [Color(0.4, 0.41, 0.46), Color(0.33, 0.34, 0.39)]
	material_do_piso = MAT_CALCADA
	borda_do_lugar = ["grade", "barreira", "entulho", "grade", "muro"]


func _desenhar_contorno() -> void:
	contorno = contorno_de([22.0, 21.0, 21.5, 20.0, 19.0, 20.5, 21.5, 21.0, 22.0, 21.0, 21.5, 22.5, 22.0, 21.5, 22.0, 21.0])


func _recortar(poligono: PackedVector2Array, folga: float) -> Array:
	var f := folga * 0.6
	return Geometry2D.intersect_polygons(poligono, PackedVector2Array([Vector2(-40, -40), Vector2(40, -40), Vector2(40, VALA.x - f), Vector2(-40, VALA.x - f)])) \
		+ Geometry2D.intersect_polygons(poligono, PackedVector2Array([Vector2(-40, VALA.y + f), Vector2(40, VALA.y + f), Vector2(40, 40), Vector2(-40, 40)]))


func _recuo_da_encosta(p: Vector2) -> float:
	return FUNDO if p.y > VALA.x and p.y < VALA.y else 0.0


func _montar_lugar() -> void:
	_vala_e_trem()
	# Boca da estação.
	malha.material = MAT_AZULEJO
	bloco(Vector3(0, 1.7, -8.4), Vector3(8.4, 3.4, 4.6), Color(0.72, 0.74, 0.78), 0, Color(0.4, 0.42, 0.46))
	malha.material = MAT_LISO
	malha.caixa(Vector3(0, 1.35, -6.06), Vector3(4.6, 2.7, 0.1), Color(0.05, 0.05, 0.07))
	for i in 5:  # degraus que somem no escuro
		malha.caixa(Vector3(0, 0.55 - i * 0.12, -6.0 + 0.05 * i), Vector3(4.4 - i * 0.2, 0.1, 0.12), Color(0.5, 0.5, 0.54).darkened(0.7 - i * 0.14))
	for i in 7:  # teto em arco
		var a := PI * i / 7.0
		var b := PI * (i + 1) / 7.0
		malha.quad(Vector3(-cos(a) * 4.7, 3.3 + sin(a) * 1.7, -10.9), Vector3(-cos(b) * 4.7, 3.3 + sin(b) * 1.7, -10.9), Vector3(-cos(b) * 4.7, 3.3 + sin(b) * 1.7, -4.6), Vector3(-cos(a) * 4.7, 3.3 + sin(a) * 1.7, -4.6),
			Color(0.24, 0.42, 0.62) if i % 2 == 0 else Color(0.3, 0.5, 0.7), Vector3(-cos((a + b) * 0.5), sin((a + b) * 0.5), 0))
		malha._triangulo_orientado(Vector3(0, 3.3, -4.62), Vector3(-cos(a) * 4.6, 3.3 + sin(a) * 1.6, -4.62), Vector3(-cos(b) * 4.6, 3.3 + sin(b) * 1.6, -4.62), Color(0.16, 0.2, 0.3), Vector3.BACK)
	for x: float in [-4.4, 4.4]:
		bloco(Vector3(x, 1.65, -4.9), Vector3(0.3, 3.3, 0.3), Color(0.3, 0.32, 0.38))
	letreiro = letra(LetreiroDoLugar.Tipo.ESTACAO, "LINHA FINAL", Vector3(0, 3.78, -4.44), 0, 0.92, Color(0.96, 0.96, 0.92), 5.4)
	entrada = Vector3(0, 0, -3.2)
	lugar_do_tapume = Vector3(6.4, 0, -3.4)
	chegada = Vector3(0, 0, 0.8)
	luz(Vector3(0, 2.8, -4.0), Color(0.6, 0.8, 1.0), 12.0, 2.2)
	_torre_do_relogio(Vector3(-11.4, 0, -7.2))
	# Banca de pipoca, bancos e a catraca sozinha.
	malha.material = MAT_LISO
	bloco(Vector3(12.4, 0.6, -2.6), Vector3(1.6, 1.2, 1.0), Color(0.85, 0.2, 0.18), -20)
	malha.caixa(Vector3(12.4, 1.65, -2.6), Vector3(1.4, 0.9, 0.8), Color(0.95, 0.9, 0.7), Vector3(0, -20, 0))
	malha.caixa(Vector3(12.4, 2.25, -2.6), Vector3(1.9, 0.14, 1.3), Color(0.9, 0.85, 0.8), Vector3(0, -20, 0))
	for i in 7:
		malha.caixa(Vector3(12.0 + 0.14 * i, 2.1 + 0.05 * (i % 2), -2.1 - 0.05 * i), Vector3(0.12, 0.12, 0.12), Color(0.98, 0.94, 0.78), Vector3(i * 20, i * 35, 0))
	bloco(Vector3(-15.0, 0.55, 2.4), Vector3(0.7, 1.1, 1.1), Color(0.55, 0.57, 0.62), 15, Color(0, 0, 0, 0), true, MAT_CHAPA)
	malha.material = MAT_LISO
	for i in 3:
		malha.viga(Vector3(-14.6, 0.85, 2.4), Vector3(-14.1, 0.85 + 0.45 * cos(TAU * i / 3), 2.4 + 0.45 * sin(TAU * i / 3)), Vector2(0.06, 0.06), Color(0.75, 0.76, 0.8))
	placa(Vector3(-15.0, 1.75, 2.4), 15, "SÓ COM BILHETE", Color(0.95, 0.8, 0.2), Color(0.1, 0.1, 0.1), 2.3, false, 0.4)
	poste_urbano(Vector3(8.6, 0, 2.6), 180, Color(0.75, 0.88, 1.0))
	luz(Vector3(-11.4, 6.4, -5.0), Color(1.0, 0.85, 0.5), 9.0, 1.4)
	banco(Vector3(-5.6, 0, 2.8), 0, 3.6, Color(0.55, 0.57, 0.62))
	banco(Vector3(15.6, 0, 1.6), 75, 3.2, Color(0.55, 0.57, 0.62))
	# Vala: ponte de tábua, rampas para o vão e trilhos soltos servindo de corrimão.
	malha.material = MAT_MADEIRA
	for i in 3:
		malha.caixa(Vector3(-11.2 + i * 1.1, 0.02, 8.1), Vector3(1.0, 0.1, 5.6), Color(0.6, 0.44, 0.28).darkened(0.1 * i), Vector3(0, rng.randf_range(-3, 3), 0))
	colisao_caixa(Vector3(-10.1, -0.1, 8.1), Vector3(3.2, 0.24, 5.8))
	rampinha(Vector3(-4.4, 0, 2.9), 0, 2.4, 2.6, 0.7)
	rampinha(Vector3(-4.4, 0, 13.4), 180, 2.4, 2.6, 0.7)
	rampinha(Vector3(4.6, 0, 2.8), 0, 2.6, 2.6, 0.9)
	trilho_curvo(PackedVector3Array([Vector3(-8.0, 0.55, 3.0), Vector3(-7.6, 0.75, 8.0), Vector3(-7.0, 0.55, 13.2)]), Color(0.7, 0.45, 0.3), 1, 0.13)
	conteiner_de_lixo()
	latinhas = [Vector3(-7.6, 1.15, 8.0), Vector3(-4.4, 1.7, 8.1), Vector3(8.0, 1.25, 8.1), Vector3(-6.0, 0, 16.4), Vector3(4.0, 0, 15.8), Vector3(-17.5, 0, -7.5),
		Vector3(7.6, 0, -14.8), Vector3(17.6, 0, -6.6)]
	douradas = [Vector3(15.8, 1.25, 8.1), Vector3(-1.4, 0, -13.2)]
	rotas = [[Vector3(-14, 0, -1.4), Vector3(-6, 0, -1.2)], [Vector3(-2, 0, 17.0), Vector3(9, 0, 13.6)]]


func conteiner_de_lixo() -> void:
	cacamba(Vector3(11.4, 0, 14.0), 30, Color(0.3, 0.42, 0.5))
	saco_de_lixo(Vector3(9.8, 0, 15.2))


func _vala_e_trem() -> void:
	var meio := (VALA.x + VALA.y) * 0.5
	for parte: PackedVector2Array in Geometry2D.intersect_polygons(contorno, PackedVector2Array([Vector2(-40, VALA.x), Vector2(40, VALA.x), Vector2(40, VALA.y), Vector2(-40, VALA.y)])):
		piso(parte, -FUNDO, Color(0.3, 0.27, 0.26), Color(0.24, 0.22, 0.22), 2.0, MAT_PEDRA)
	malha.material = MAT_TIJOLO
	for par: Array in [[VALA.x, Vector3.BACK], [VALA.y, Vector3.FORWARD]]:
		var x := -22.0
		while x < 22.0:
			var z: float = par[0]
			if Geometry2D.is_point_in_polygon(Vector2(x + 1.0, z), contorno):
				malha.quad(Vector3(x, -FUNDO, z), Vector3(x + 2.0, -FUNDO, z), Vector3(x + 2.0, 0, z), Vector3(x, 0, z), Color(0.5, 0.42, 0.42).darkened(rng.randf() * 0.3), par[1])
			x += 2.0
	malha.material = MAT_LISO
	for z: float in [meio - 0.75, meio + 0.75]:
		malha.viga(Vector3(-21, -FUNDO + 0.18, z), Vector3(21, -FUNDO + 0.18, z), Vector2(0.14, 0.14), Color(0.62, 0.6, 0.6))
	for i in 28:
		malha.caixa(Vector3(-20.5 + i * 1.5, -FUNDO + 0.06, meio), Vector3(0.4, 0.12, 2.4), Color(0.36, 0.25, 0.18))
	_vagao(Transform3D(Basis.IDENTITY, Vector3(9.4, -FUNDO + 0.2, meio)), 16.0)
	colisao_caixa(Vector3(9.4, -0.7, meio), Vector3(16.0, 3.4, 2.7))
	# O último vagão, pendurado.
	_vagao(Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(-48.0))), Vector3(23.2, -FUNDO - 2.7, meio)), 11.0)
	malha.viga(Vector3(17.2, -1.6, meio), Vector3(19.4, -2.2, meio), Vector2(0.3, 0.3), Color(0.2, 0.2, 0.22))


func _vagao(t: Transform3D, comprimento: float) -> void:
	var antigo := malha.base
	malha.base = t
	malha.material = MAT_ONDULADO
	malha.caixa(Vector3(0, 1.75, 0), Vector3(comprimento, 2.6, 2.7), Color(0.72, 0.74, 0.78), Vector3.ZERO, Color(0.5, 0.52, 0.56))
	malha.material = MAT_LISO
	malha.caixa(Vector3(0, 0.95, 0), Vector3(comprimento + 0.06, 0.4, 2.76), Color(0.2, 0.45, 0.8))
	for lado: float in [-1.0, 1.0]:
		var n := int(comprimento / 2.0)
		for i in n:
			var x := -comprimento * 0.5 + (i + 0.5) * comprimento / n
			if i % 3 == 1:
				malha.caixa(Vector3(x, 1.7, lado * 1.37), Vector3(1.1, 2.1, 0.04), Color(0.5, 0.52, 0.56))
			else:
				var alvo := _malha_brilho(Color(0.7, 0.95, 1.0), 1.3) if (i * 7 + int(comprimento)) % 5 == 0 else malha
				var antes := alvo.base
				alvo.base = t
				alvo.caixa(Vector3(x, 2.1, lado * 1.38), Vector3(1.3, 0.85, 0.04), Color.WHITE if alvo != malha else Color(0.08, 0.1, 0.13))
				alvo.base = antes
	malha.base = antigo


func _torre_do_relogio(p: Vector3) -> void:
	malha.material = MAT_TIJOLO
	bloco(p + Vector3(0, 3.4, 0), Vector3(2.4, 6.8, 2.4), Color(0.55, 0.48, 0.46), 0, Color(0.4, 0.4, 0.42))
	malha.material = MAT_CONCRETO
	malha.caixa(p + Vector3(0, 7.6, 0), Vector3(3.0, 2.6, 3.0), Color(0.66, 0.62, 0.58), Vector3(0, 0, 5))
	malha.cilindro(p + Vector3(0, 8.8, 0), 2.1, 2.0, 4, Color(0.22, 0.4, 0.5), Vector3(0, 45, 5), 0.1)
	malha.material = MAT_LISO
	var frente := p + Vector3(0, 7.6, 1.53)
	_malha_brilho(Color(1.0, 0.92, 0.7), 1.4).cilindro(frente, 1.05, 0.06, 12, Color.WHITE, Vector3(90, 0, 0))
	malha.caixa(frente + Vector3(0.22, 0.02, 0.1), Vector3(0.7, 0.13, 0.04), Color(0.1, 0.1, 0.1), Vector3(0, 0, -15))
	malha.caixa(frente + Vector3(0.02, -0.4, 0.1), Vector3(0.1, 0.95, 0.04), Color(0.1, 0.1, 0.1), Vector3(0, 0, 18))
