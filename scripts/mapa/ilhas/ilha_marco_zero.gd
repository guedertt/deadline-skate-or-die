extends IlhaDoMapa
## Marco Zero: a cratera flutuando em pedaços, com fogo no fundo, o prédio torto, o outro tombado (que
## virou rampa) e os cacos de rua em volta.

const CRATERA := Vector2(-2.0, -5.0)
const RAIO_DA_CRATERA := 6.2


func _init() -> void:
	altura = 13.0
	flutua = true
	cor_da_terra = Color(0.33, 0.22, 0.2)
	cores_do_piso = [Color(0.3, 0.27, 0.29), Color(0.22, 0.2, 0.23)]
	borda_do_lugar = ["entulho", "entulho", "vazio", "barreira", "pneus", "entulho", "vazio"]


func _desenhar_contorno() -> void:
	contorno = contorno_de([20.0, 18.0, 19.5, 17.0, 19.0, 17.5, 20.0, 17.0, 19.0, 20.0, 17.5, 19.0, 18.0, 20.0, 20.5, 18.5], 1.1)


func _circulo(raio: float) -> PackedVector2Array:
	var c := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14
		c.append(CRATERA + Vector2(cos(a), sin(a)) * raio * (1.0 + 0.09 * sin(i * 2.3)))
	return c


## Duas metades (oeste e leste da cratera), para nenhum pedaço ter furo.
func _recortar(poligono: PackedVector2Array, folga: float) -> Array:
	var pedacos: Array = []
	for metade: Array in [[-40.0, CRATERA.x + 0.001], [CRATERA.x, 40.0]]:
		var lado := PackedVector2Array([Vector2(metade[0], -40), Vector2(metade[1], -40), Vector2(metade[1], 40), Vector2(metade[0], 40)])
		for parte: PackedVector2Array in Geometry2D.intersect_polygons(poligono, lado):
			pedacos.append_array(Geometry2D.clip_polygons(parte, _circulo(RAIO_DA_CRATERA + folga)))
	return pedacos


func _montar_lugar() -> void:
	_cratera()
	entrada = Vector3(-2, 0, 3.6)
	lugar_do_tapume = Vector3(4.6, 0, 2.6)
	chegada = Vector3(-2, 0, 7.4)
	# Passarela de chapa até a boca da cratera e a placa do Marco Zero.
	malha.material = MAT_CHAPA
	malha.caixa(Vector3(-2, 0.05, 1.6), Vector3(2.6, 0.1, 3.4), Color(0.55, 0.55, 0.58), Vector3(-3, 4, 0))
	for x: float in [-4.6, 0.6]:
		malha.material = MAT_CONCRETO
		bloco(Vector3(x, 1.5, 2.6), Vector3(0.7, 3.0 if x < 0 else 2.2, 0.7), Color(0.5, 0.47, 0.46), 12)
	malha.caixa(Vector3(-2.4, 3.2, 2.6), Vector3(5.4, 0.9, 0.5), Color(0.5, 0.47, 0.46), Vector3(0, 0, -9))
	letreiro = letra(LetreiroDoLugar.Tipo.CHAPA, "MARCO ZERO", Vector3(-2.4, 3.2, 2.9), 0, 0.86, Color(0.86, 0.3, 0.14), 4.9)
	letreiro.rotation.z = deg_to_rad(-9.0)
	_predio_torto(Vector3(-13.4, 0, -9.0))
	_predio_tombado()
	carro(Vector3(8.6, 0, -8.8), 130, Color(0.5, 0.2, 0.18), true)
	onibus_enterrado(Vector3(-12.6, 0, 7.4))
	poste(Vector3(7.0, 0, 9.4), Color(1.0, 0.6, 0.35), 4.6, 200)
	fogueira(Vector3(12.4, 0.3, -2.8), 0.7)
	fogueira(Vector3(-8.2, 0.3, 12.4), 0.6)
	# Pedaços soltos: um guarda a dourada, os outros são só enfeite.
	pedaco_solto(Vector3(-10.4, 0.0, 19.6), 2.6, Color(0.3, 0.27, 0.29))
	rampinha(Vector3(-7.6, 0, 11.0), -20, 2.6, 2.4, 0.6)
	for p: Vector3 in [Vector3(21.5, -2.0, 11.5), Vector3(-22.0, 1.4, 3.0), Vector3(3.0, -3.4, 23.0), Vector3(-19.0, -4.0, -17.0), Vector3(12.0, 2.4, -23.0)]:
		var s := rng.randf_range(0.8, 1.7)
		malha.material = MAT_ASFALTO
		malha.caixa(p, Vector3(s * 2.0, 0.4, s * 1.7), cores_do_piso[0], Vector3(rng.randf_range(-16, 16), rng.randf() * 90, rng.randf_range(-16, 16)))
		malha.material = MAT_TERRA
		malha.cilindro(p - Vector3(0, s * 1.7, 0), 0.1, s * 1.6, 6, cor_da_terra, Vector3.ZERO, s * 0.8)
	# Piada: o semáforo que continua mandando parar.
	semaforo(Vector3(13.4, 0, 5.6), -30)
	placa(Vector3(13.4, 1.5, 6.1), -10, "OBRAS ATÉ 1999", Color(1.0, 0.6, 0.15), Color(0.1, 0.08, 0.08), 2.6, false, 0.5)
	corrimao(Vector3(1.6, 0, 11.6), Vector3(9.6, 0, 13.2), 0.62)
	banco(Vector3(-6.6, 0, 7.2), 20, 3.4, Color(0.5, 0.46, 0.45))
	latinhas = [Vector3(5.6, 1.0, 12.4), Vector3(3.6, 1.0, 12.0), Vector3(12.0, 2.3, -11.0), Vector3(15.6, 0, 0.0), Vector3(-15.2, 0, 0.8), Vector3(-3.0, 0, 15.4),
		Vector3(-4.0, 0, -15.2), Vector3(-6.6, 0.95, 7.2)]
	douradas = [Vector3(-10.4, 0, 19.6), Vector3(9.0, 4.2, -14.2)]
	rotas = [[Vector3(-1, 0, 13.4), Vector3(6, 0, 15.0)], [Vector3(9.6, 0, 1.0), Vector3(16.6, 0, -2.2)]]


func _cratera() -> void:
	var borda := _circulo(RAIO_DA_CRATERA)
	var n := borda.size()
	var fundo := -4.2
	for i in n:
		var a := borda[i]
		var b := borda[(i + 1) % n]
		var a2 := CRATERA + (a - CRATERA) * 0.72
		var b2 := CRATERA + (b - CRATERA) * 0.72
		var dentro := Vector3(CRATERA.x - a.x, 0.6, CRATERA.y - a.y)
		malha.material = MAT_CONCRETO
		malha.quad(Vector3(a.x, -0.8, a.y), Vector3(b.x, -0.8, b.y), Vector3(b.x, 0, b.y), Vector3(a.x, 0, a.y), Color(0.42, 0.38, 0.38).darkened(rng.randf() * 0.3), dentro)
		malha.material = MAT_TERRA
		malha.quad(Vector3(a2.x, fundo, a2.y), Vector3(b2.x, fundo, b2.y), Vector3(b.x, -0.8, b.y), Vector3(a.x, -0.8, a.y), cor_da_terra.darkened(rng.randf() * 0.4), dentro)
		_malha_brilho(Color(1.0, 0.4, 0.12), 1.6)._triangulo_orientado(Vector3(CRATERA.x, fundo, CRATERA.y), Vector3(b2.x, fundo, b2.y), Vector3(a2.x, fundo, a2.y), Color(1, 1, 1) if i % 2 == 0 else Color(1.0, 0.7, 0.6), Vector3.UP)
		if i % 2 == 0 and a.y < CRATERA.y + 3.0:  # lascas de asfalto empinadas na borda
			var fora := (a - CRATERA).normalized()
			malha.material = MAT_ASFALTO
			malha.caixa(Vector3(a.x + fora.x * 0.3, 0.4, a.y + fora.y * 0.3), Vector3(1.9, 0.3, 1.5), cores_do_piso[0].lightened(0.06), Vector3(32, rad_to_deg(atan2(-fora.x, -fora.y)), 0))
	malha.material = MAT_LISO
	# O caroço: a lata de Glub do tamanho de um caminhão, cravada no fundo.
	malha.cilindro(Vector3(CRATERA.x + 0.6, fundo - 0.5, CRATERA.y - 0.6), 1.7, 5.6, 11, Color(0.3, 0.66, 0.26), Vector3(18, 0, -16))
	malha.cilindro(Vector3(CRATERA.x + 0.6, fundo - 0.5, CRATERA.y - 0.6) + Basis.from_euler(Vector3(18, 0, -16) * (PI / 180.0)).y * 5.6, 1.7, 0.3, 11, Color(0.75, 0.76, 0.8), Vector3(18, 0, -16), 1.4)
	for p: Vector3 in [Vector3(-3.0, 0, 1.4), Vector3(2.6, 0, 1.0), Vector3(-0.4, 0, -3.2)]:
		fogueira(Vector3(CRATERA.x, fundo + 0.3, CRATERA.y) + p, 1.1)
	fumaca(Vector3(CRATERA.x, 0, CRATERA.y), Color(0.3, 0.26, 0.28), 3.2, 16, 2.2)
	luz(Vector3(CRATERA.x, 0.6, CRATERA.y), Color(1.0, 0.42, 0.14), 15.0, 3.4)


func _predio_torto(p: Vector3) -> void:
	var antigo := malha.base
	malha.base = Transform3D(Basis.from_euler(Vector3(deg_to_rad(4.0), deg_to_rad(24.0), deg_to_rad(13.0))), p)
	malha.material = MAT_REBOCO
	malha.caixa(Vector3(0, 5.6, 0), Vector3(5.6, 12.4, 5.0), Color(0.46, 0.4, 0.42))
	malha.material = MAT_LISO
	var fogo := _malha_brilho(Color(1.0, 0.5, 0.15), 1.9)
	fogo.base = malha.base
	for andar in 4:
		for k in 3:
			var alvo := fogo if (andar * 3 + k) % 5 == 1 else malha
			alvo.caixa(Vector3(-1.7 + k * 1.7, 2.2 + andar * 2.7, 2.53), Vector3(1.0, 1.4, 0.06), Color.WHITE if alvo == fogo else Color(0.07, 0.07, 0.09))
	for i in 7:  # topo mordido
		malha.caixa(Vector3(-2.4 + i * 0.8, 12.0 + (i * 37 % 5) * 0.35, 0), Vector3(0.8, 1.6, 4.8), Color(0.42, 0.37, 0.39))
	fogo.base = Transform3D.IDENTITY
	malha.base = antigo
	colisao_caixa(p + Vector3(-1.0, 5.0, 0), Vector3(6.4, 11.0, 6.0), 24)


## O prédio deitado: a fachada virou uma rampa comprida.
func _predio_tombado() -> void:
	var de := Vector3(14.6, 0, -4.2)
	var giro := 212.0
	var comprimento := 12.0
	var h := 4.1
	var t := _transformacao(de, giro)
	malha.material = MAT_REBOCO
	malha.prisma(PackedVector2Array([Vector2(0, 0), Vector2(comprimento, 0), Vector2(comprimento, h)]), 4.4, Color(0.5, 0.42, 0.38), t, Color(0.58, 0.5, 0.45))
	colisao_rampa(de, giro, 4.4, PackedVector2Array([Vector2.ZERO, Vector2(comprimento, h)]))
	malha.material = MAT_LISO
	var inclina := rad_to_deg(atan2(h, comprimento))
	for i in 4:
		for x: float in [-1.2, 1.2]:
			var z := 2.6 + i * 2.6
			malha.caixa(t * Vector3(x, z / comprimento * h + 0.02, z), Vector3(1.1, 0.04, 1.4), Color(0.1, 0.1, 0.13), Vector3(-inclina, giro, 0))


func onibus_enterrado(p: Vector3) -> void:
	var antigo := malha.base
	malha.base = Transform3D(Basis.from_euler(Vector3(deg_to_rad(-34.0), deg_to_rad(28.0), 0)), p + Vector3(0, 0.4, 0))
	malha.material = MAT_LISO
	malha.caixa(Vector3(0, 0.6, 0), Vector3(2.3, 2.5, 7.0), Color(0.85, 0.62, 0.14))
	for lado: float in [-1.0, 1.0]:
		for i in 4:
			malha.caixa(Vector3(lado * 1.16, 1.0, -2.4 + i * 1.6), Vector3(0.04, 0.8, 1.2), Color(0.08, 0.1, 0.12))
	malha.caixa(Vector3(0, 1.0, 3.52), Vector3(1.9, 1.0, 0.05), Color(0.08, 0.1, 0.12))
	malha.base = antigo
	colisao_caixa(p + Vector3(0, 1.4, 0), Vector3(2.5, 3.6, 5.4), 28)
