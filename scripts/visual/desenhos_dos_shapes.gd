class_name DesenhosDosShapes
## Pinturas dos shapes da 6.1 e das lixas, em pixel art gerada por código. Quem guarda em cache é
## EstampasDeSkate. A textura cobre o retângulo que envolve a silhueta: x = largura do shape,
## y = 0 na rabeta e no fim da altura no nariz.

const L := 48
const A := 160

## Peixe-zumbi, ossos do pé, cruz... desenhos pequenos ("X" pinta, "o" pinta com a segunda cor).
const OSSOS_DO_PE := [
	"X.X.X.X.X", "X.X.X.X.X", "o.o.o.o.o", "X.X.X.X.X", "X.X.X.X.X", "X.X.X.X.X", "o.o.o.o.o", "XX.X.X.XX", ".XXXXXXX.", ".oXXXXXo.",
	"..XXXXX..", "..XX.XX..", "..XXXXX..", "...XXX...", "..XXXXX..", "..XXXXX..", "...XXX..."]
const FLOR := [".XX.XX.", "XXX.XXX", "XX.o.XX", "..ooo..", "XX.o.XX", "XXX.XXX", ".XX.XX."]
const LARANJA := ["...oo..", "..o....", ".XXXXX.", "XXXXXXX", "XX.XXXX", "XXXXXXX", ".XXXXX."]
const FATIA := ["XXXXXXXXX", "XooooooX.", ".Xo.ooX..", ".XooooX..", "..Xo.X...", "..XooX...", "...XX....", "...X....."]
const BICHO := ["..X...X..", "...X.X...", "..XXXXX..", ".XX.X.XX.", "XXXXXXXXX", "X.XXXXX.X", "X.X...X.X", "...X.X..."]
const CRUZ := ["...XXX...", "...XXX...", "...XXX...", "XXXXXXXXX", "XXXXXXXXX", "...XXX...", "...XXX...", "...XXX...", "...XXX...", "...XXX...", "...XXX...", "...XXX..."]


static func existe(nome: String) -> bool:
	return nome in ["tabua", "geladeira", "placa", "passar", "bandeja", "capo", "caixote", "boia", "neon", "raio_x", "pizza", "vitral",
		"fliperama", "jornal", "disco", "aquario", "lava", "tv", "amplificador", "freezer", "asfalto", "glub_pura", "caixao", "boca", "prazo"]


static func desenhar(nome: String, c1: Color, c2: Color) -> Image:
	var im := Image.create(L, A, false, Image.FORMAT_RGBA8)
	im.fill(c1)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(nome)
	match nome:
		"tabua", "caixote", "caixao":
			_madeira(im, c1, rng)
			if nome == "tabua":
				_ret(im, 5, 128, 16, 12, Color(0.93, 0.9, 0.8))
				_ret(im, 7, 131, 9, 2, Color(0.3, 0.3, 0.3))
				_ret(im, 7, 135, 12, 2, Color(0.3, 0.3, 0.3))
				_ret(im, 28, 20, 14, 8, Color(0.9, 0.86, 0.74))
			elif nome == "caixote":
				for y: int in [30, 120]:
					_arte(im, LARANJA, Vector2i(17, y), 2, c2, c2.darkened(0.2))
			else:
				_arte(im, CRUZ, Vector2i(11, 64), 3, c2, c2)
				for y: int in [3, 4, 155, 156]:
					_ret(im, 0, y, L, 1, c2.darkened(0.2))
		"geladeira":
			_sujeira(im, rng, 160, Color(0.72, 0.7, 0.6))
			_ret(im, 0, 108, L, 2, c1.darkened(0.3))
			_ret(im, 6, 146, 14, 6, c2)
			for i in 16:
				_ret(im, rng.randi_range(0, 6), i * 10, 2, rng.randi_range(2, 7), Color(0.58, 0.32, 0.16))
		"placa":
			_ret(im, 0, 0, L, A, c1)
			for r: Array in [[3, 4, 42, 2], [3, 150, 42, 2], [3, 4, 2, 146], [43, 4, 2, 146]]:
				_ret(im, r[0], r[1], r[2], r[3], c2)
			_sujeira(im, rng, 90, Color(0.5, 0.3, 0.16))
			for i in 5:
				_disco(im, Vector2(rng.randf_range(6, 42), rng.randf_range(8, 150)), 1.6, Color(0.08, 0.08, 0.09))
		"passar":
			im.fill(c2)
			for y in range(4, A, 18):
				for x in 3:
					_arte(im, FLOR, Vector2i(2 + x * 16 + (6 if y / 18 % 2 == 0 else 0), y), 1, c1 if (x + y) % 2 == 0 else Color(0.4, 0.62, 0.72), Color(0.98, 0.8, 0.3))
			for i in 3:
				_disco(im, Vector2(12 + i * 12, 52 + i * 34), 5.0, Color(0.72, 0.5, 0.3))
				_disco(im, Vector2(12 + i * 12, 52 + i * 34), 3.4, Color(0.56, 0.36, 0.2))
		"bandeja":
			for y in A:
				_ret(im, 0, y, L, 1, c1.lightened(0.12 * absf(sin(y * 0.9))))
			for i in 9:
				_disco(im, Vector2(rng.randf_range(4, 44), rng.randf_range(6, 154)), rng.randf_range(2.5, 7.0), c1.lerp(c2, 0.7))
				_disco(im, Vector2(rng.randf_range(4, 44), rng.randf_range(6, 154)), rng.randf_range(1.0, 3.0), c2.darkened(0.25))
		"capo":
			for x: int in [16, 26]:
				_ret(im, x, 0, 6, A, c2)
			for i in 26:
				_disco(im, Vector2(rng.randf_range(0, L), rng.randf_range(0, A)), rng.randf_range(1.0, 4.5), Color(0.44, 0.24, 0.12))
			for y: int in [60, 66, 72]:
				_ret(im, 6, y, 8, 2, c1.darkened(0.6))
				_ret(im, 34, y, 8, 2, c1.darkened(0.6))
		"boia":
			for y in A:
				for x in L:
					var a := atan2(y - A * 0.5, (x - L * 0.5) * 3.0)
					if int((a + PI) / TAU * 12.0) % 2 == 0:
						im.set_pixel(x, y, c2)
			_ret(im, 32, 116, 11, 10, Color(0.34, 0.34, 0.38))
			for i in 4:
				_ret(im, 31, 117 + i * 2, 13, 1, Color(0.9, 0.9, 0.85))
		"neon":
			for y in A:
				if y % 16 == 0:
					_ret(im, 4, y, L - 8, 1, c2.darkened(0.55))
			for x: int in [8, 24, 39]:
				_ret(im, x, 6, 1, A - 12, c2.darkened(0.55))
			for x: int in [0, 1, L - 2, L - 1]:
				_ret(im, x, 0, 1, A, c2)
			for i in 9:
				_ret(im, 10 + i, 66 + i * 3, 12, 2, c2)
				_ret(im, 26 - i, 68 + i * 3 + 6, 3, 2, Color(1.0, 0.3, 0.7))
		"raio_x":
			_arte(im, OSSOS_DO_PE, Vector2i(5, 98), 3, c2, c2.darkened(0.3))
			# O skate dentro da chapa: contorno, eixos e rodas.
			for y in range(14, 82):
				for x: int in [13, 34]:
					_ret(im, x, y, 1, 1, c2.darkened(0.15))
			for x in range(13, 35):
				_ret(im, x, 13, 1, 1, c2.darkened(0.15))
				_ret(im, x, 82, 1, 1, c2.darkened(0.15))
			for y: int in [26, 68]:
				_ret(im, 12, y, 24, 2, c2)
				for x: int in [9, 35]:
					_ret(im, x, y - 3, 4, 8, c2.darkened(0.1))
			_ret(im, 4, 4, 8, 5, c2.darkened(0.45))
		"pizza":
			_sujeira(im, rng, 120, c1.darkened(0.15))
			for y in A:
				for x in L:
					var d := Vector2((x - L * 0.5) / (L * 0.5), (y - A * 0.5) / (A * 0.5)).length()
					if absf(d - 0.94) < 0.025:
						im.set_pixel(x, y, c2)
			var fatia := Image.create(9, 8, false, Image.FORMAT_RGBA8)
			for ly in 8:
				for lx in 9:
					var letra: String = FATIA[ly][lx]
					if letra != ".":
						fatia.set_pixel(lx, ly, Color(0.86, 0.6, 0.24) if letra == "X" else c2)
			# A textura é esticada na caixa quadrada: desenha a fatia mais alta para compensar.
			fatia.resize(22, 60, Image.INTERPOLATE_NEAREST)
			im.blend_rect(fatia, Rect2i(0, 0, 22, 60), Vector2i(13, 50))
		"vitral", "lava", "freezer":
			_cacos(im, nome, c1, c2, rng)
		"fliperama":
			for y in A:
				for x in L:
					if int((x + y * 0.5) / 7.0) % 4 == 0:
						im.set_pixel(x, y, c2)
					elif int((x + y * 0.5) / 7.0) % 4 == 1:
						im.set_pixel(x, y, Color(0.9, 0.2, 0.5))
			_arte(im, BICHO, Vector2i(15, 58), 2, Color(0.98, 0.98, 0.95), Color.WHITE)
			_ret(im, 6, 130, 36, 28, Color(0.02, 0.05, 0.05))
		"jornal":
			_sujeira(im, rng, 260, c1.darkened(0.1))
			for coluna in 3:
				var y := 8
				while y < 150:
					if y > 122 and y < 140 or y > 20 and y < 32:
						y += 1
						continue
					if y > 60 and y < 96 and coluna == 1:
						_ret(im, 17, 62, 14, 32, c2.lerp(c1, 0.35))
						_disco(im, Vector2(24, 76), 5.0, c2)
						y = 98
						continue
					_ret(im, 2 + coluna * 15, y, rng.randi_range(8, 13), 1, c2.lerp(c1, 0.3))
					y += 3
			_ret(im, 0, 142, L, 2, c2)
		"disco":
			for y in A:
				for x in L:
					var d := Vector2((x + 0.5 - L * 0.5) / (L * 0.5), (y + 0.5 - A * 0.5) / (A * 0.5)).length()
					var cor := c1.lightened(0.1 if int(d * 40.0) % 3 == 0 else 0.0)
					if d < 0.34:
						cor = c2 if d > 0.08 else Color(0.02, 0.02, 0.02)
						if d > 0.17 and d < 0.22 and x > L * 0.5:
							cor = Color(0.96, 0.92, 0.8)
					im.set_pixel(x, y, cor)
		"aquario":
			for y in A:
				_ret(im, 0, y, L, 1, c1.lerp(Color(0.05, 0.22, 0.34), 0.5 + 0.5 * cos(y * 0.04)))
			for i in 9:
				var x := rng.randi_range(3, 44)
				var base := 0 if i % 2 == 0 else 120
				for y in 30:
					_ret(im, x + int(2.0 * sin(y * 0.35 + i)), base + y + 4, 2, 1, Color(0.14, 0.5, 0.22))
			for i in 60:
				_ret(im, rng.randi_range(0, 46), rng.randi_range(66, 92), 2, 2, [Color(0.9, 0.72, 0.4), Color(0.78, 0.5, 0.5), Color(0.6, 0.62, 0.7)][i % 3])
		"tv":
			_madeira(im, c1, rng)
			_ret(im, 5, 30, 38, 100, Color(0.1, 0.09, 0.09))
			_ret(im, 8, 36, 32, 88, Color(0.24, 0.32, 0.36))
			for i in 5:
				_ret(im, 8 + i * 7, 140, 4, 12, c1.darkened(0.55))
				_ret(im, 8 + i * 7, 8, 4, 12, c1.darkened(0.55))
			_rosto_de_tv(im)
		"amplificador":
			for y in A:
				for x in L:
					if (x + y) % 3 == 0:
						im.set_pixel(x, y, c1.lightened(0.16))
			_ret(im, 0, 74, L, 12, c2)
			_ret(im, 0, 76, L, 8, c1.darkened(0.3))
		"asfalto":
			_sujeira(im, rng, 900, c1.lightened(0.14))
			_sujeira(im, rng, 500, c1.darkened(0.35))
			for y in A:
				if y % 44 < 28:
					_ret(im, 21, y, 6, 1, c2.darkened(rng.randf() * 0.2))
			for i in 7:
				var p := Vector2(rng.randf_range(4, 44), rng.randf_range(4, 150))
				for k in 16:
					im.set_pixelv(Vector2i(clampi(int(p.x), 0, L - 1), clampi(int(p.y), 0, A - 1)), Color(1.0, 0.42, 0.06))
					p += Vector2(rng.randf_range(-1.2, 1.2), 1.0)
		"glub_pura":
			for y in A:
				for x in L:
					var v := sin(x * 0.25 + sin(y * 0.09) * 2.0) + sin(y * 0.13)
					im.set_pixel(x, y, c1.lerp(c2, clampf(v * 0.35 + 0.35, 0.0, 1.0)))
			for i in 24:
				_disco(im, Vector2(rng.randf_range(2, 46), rng.randf_range(2, 158)), rng.randf_range(0.8, 2.6), c2.lightened(0.3))
		"boca":
			for y in A:
				for x in L:
					im.set_pixel(x, y, c1.lightened(0.12 * sin(x * 0.7 + sin(y * 0.2) * 1.5)))
			# Língua comprida e dois olhos fechados na rabeta.
			for y in range(56, 150):
				var meia := 9.0 - 3.0 * absf(y - 100.0) / 50.0
				_ret(im, int(24 - meia), y, int(meia * 2), 1, Color(0.92, 0.32, 0.36))
				_ret(im, 23, y, 2, 1, Color(0.7, 0.16, 0.2))
			for x: int in [12, 35]:
				_disco(im, Vector2(x, 30), 5.5, c2)
				_disco(im, Vector2(x, 32), 2.4, Color(0.05, 0.02, 0.02))
				_ret(im, x - 6, 36, 13, 2, Color(0.12, 0.02, 0.03))
		"prazo":
			for y in A:
				if y % 7 == 0:
					_ret(im, 0, y, L, 1, c1.lightened(0.16))
			for y in A:
				for x in L:
					var d := Vector2((x + 0.5 - L * 0.5) / (L * 0.5) * 0.27, (y + 0.5) / A * 1.13 - 0.55).length()
					if d < 0.215:
						im.set_pixel(x, y, c2 if d < 0.195 else Color(0.8, 0.64, 0.28))
			for i in 12:
				var a := TAU * i / 12.0
				for r: float in ([0.165, 0.18] if i % 3 != 0 else [0.14, 0.155, 0.17, 0.18]):
					var px := int((sin(a) * r / 0.27 * 0.5 + 0.5) * L)
					var py := int((cos(a) * r + 0.55) / 1.13 * A)
					_ret(im, px - (1 if i % 3 == 0 else 0), py - 1, 2 if i % 3 == 0 else 1, 3, Color(0.1, 0.08, 0.08))
			for i in 6:
				_ret(im, 26 + i, 96 - i * 3, 1, 4, Color(0.35, 0.3, 0.26))
	return im


# --- Lixas ------------------------------------------------------------------------------------------------
static func lixa(nome: String, c1: Color, c2: Color) -> Image:
	var im := Image.create(L, A, false, Image.FORMAT_RGBA8)
	im.fill(c1)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(nome)
	match nome:
		"tabuleiro":
			for y in A:
				for x in L:
					if (x / 8 + y / 8) % 2 == 0:
						im.set_pixel(x, y, c2)
			_sujeira(im, rng, 260, Color(0.4, 0.38, 0.36))
		"tapete":
			for y in A:
				for x in L:
					im.set_pixel(x, y, c1.lerp(c2, (0.5 + 0.5 * sin(x * 1.7 + sin(y * 1.3) * 2.0)) * 0.7 * rng.randf()))
			for y: int in [6, 7, A - 8, A - 7]:
				_ret(im, 0, y, L, 1, c2)
		"brasa":
			for i in 1300:
				var q := rng.randf()
				im.set_pixel(rng.randi_range(0, L - 1), rng.randi_range(0, A - 1), c1.lerp(c2, q * q))
			for i in 40:
				_ret(im, rng.randi_range(0, L - 2), rng.randi_range(0, A - 2), 2, 2, c2.lightened(0.3 * rng.randf()))
		_:
			_sujeira(im, rng, 1500, c2)
			_sujeira(im, rng, 900, c1.darkened(0.3))
			if nome == "furada":
				# Madeira aparecendo onde os pés gastaram.
				for p: Array in [[24, 104, 9.0], [18, 112, 6.0], [25, 48, 10.0], [32, 42, 5.0], [12, 76, 3.0], [38, 130, 3.0]]:
					for y in A:
						for x in L:
							if Vector2(x - float(p[0]), (y - float(p[1])) * 1.1).length() < float(p[2]) + 1.6 * sin(x * 1.9 + y):
								im.set_pixel(x, y, Color(0.66, 0.48, 0.3).darkened(0.12 * (y % 3)))
	return im


# --- Pincéis ----------------------------------------------------------------------------------------------
static func _ret(im: Image, x: int, y: int, largura: int, altura: int, cor: Color) -> void:
	im.fill_rect(Rect2i(x, y, largura, altura).intersection(Rect2i(0, 0, L, A)), cor)


static func _disco(im: Image, c: Vector2, raio: float, cor: Color) -> void:
	for y in range(maxi(int(c.y - raio), 0), mini(int(c.y + raio) + 2, A)):
		for x in range(maxi(int(c.x - raio), 0), mini(int(c.x + raio) + 2, L)):
			if Vector2(x + 0.5, y + 0.5).distance_to(c) <= raio:
				im.set_pixel(x, y, cor)


static func _arte(im: Image, arte: Array, onde: Vector2i, escala: int, cor: Color, cor2: Color) -> void:
	for y in arte.size():
		for x in (arte[y] as String).length():
			var letra: String = arte[y][x]
			if letra != ".":
				# Escrito com o nariz para cima: a primeira linha do desenho é a mais perto do nariz.
				_ret(im, onde.x + x * escala, onde.y + (arte.size() - 1 - y) * escala, escala, escala, cor if letra == "X" else cor2)


static func _sujeira(im: Image, rng: RandomNumberGenerator, quantos: int, cor: Color) -> void:
	for i in quantos:
		var p := Vector2i(rng.randi_range(0, L - 1), rng.randi_range(0, A - 1))
		im.set_pixelv(p, im.get_pixelv(p).lerp(cor, rng.randf_range(0.4, 1.0)))


static func _madeira(im: Image, cor: Color, rng: RandomNumberGenerator) -> void:
	for x in L:
		var tom := rng.randf_range(-0.07, 0.07)
		for y in A:
			var v := tom + 0.05 * sin(y * 0.06 + x * 0.4 + 2.0 * sin(x * 0.2))
			im.set_pixel(x, y, cor.lightened(v) if v > 0.0 else cor.darkened(-v * 1.6))


## Cacos (Voronoi): vidro colorido com chumbo, crosta de lava com brasa nas frestas ou gelo trincado.
static func _cacos(im: Image, nome: String, c1: Color, c2: Color, rng: RandomNumberGenerator) -> void:
	var pontos: Array[Vector2] = []
	var cores: Array[Color] = []
	for i in {"vitral": 22, "lava": 17, "freezer": 12}[nome]:
		pontos.append(Vector2(rng.randf_range(0, L), rng.randf_range(0, A)))
		match nome:
			"vitral": cores.append(Color.from_hsv(fmod(i * 0.381, 1.0), 0.72, 0.95))
			"lava": cores.append(c1.lightened(rng.randf_range(0.0, 0.14)))
			_: cores.append(c1.lerp(c2, rng.randf_range(0.05, 0.5)))
	for y in A:
		for x in L:
			var p := Vector2(x, y)
			var d1 := INF
			var d2 := INF
			var qual := 0
			for i in pontos.size():
				var d := p.distance_squared_to(pontos[i])
				if d < d1:
					d2 = d1
					d1 = d
					qual = i
				elif d < d2:
					d2 = d
			var fresta := sqrt(d2) - sqrt(d1)
			var cor := cores[qual]
			match nome:
				"vitral":
					if fresta < 1.7:
						cor = c1
				"lava":
					if fresta < 3.2:
						cor = c2.lerp(Color(1.0, 0.86, 0.3), 1.0 - fresta / 3.2)
				_:
					if fresta < 1.1:
						cor = Color.WHITE
			im.set_pixel(x, y, cor)


## O skatista escolhido, em cores de tubo, dentro da tela (nariz para cima).
static func _rosto_de_tv(im: Image) -> void:
	var p := BancoDeDados.personagem(StringName(Salvamento.personagem_selecionado()))
	var ap: Dictionary = p.aparencia_completa() if p else {}
	var pele: Color = ap.get("pele", Color(0.8, 0.6, 0.45))
	var cabelo: Color = ap.get("cor_cabelo", Color(0.15, 0.1, 0.08))
	var roupa: Color = ap.get("camisa", Color(0.4, 0.4, 0.4))
	_ret(im, 10, 38, 28, 16, roupa)
	_ret(im, 20, 50, 8, 12, pele.darkened(0.2))
	_ret(im, 14, 58, 20, 44, pele)
	_ret(im, 13, 94, 22, 16, cabelo)
	_ret(im, 12, 84, 3, 20, cabelo)
	_ret(im, 33, 84, 3, 20, cabelo)
	for x: int in [16, 26]:
		_ret(im, x, 78, 7, 9, Color(0.96, 0.95, 0.9))
		_ret(im, x + 3, 79, 2, 6, Color(0.06, 0.05, 0.05))
		_ret(im, x - 1, 89, 8, 3, cabelo.darkened(0.3))
	_ret(im, 23, 70, 3, 9, pele.darkened(0.18))
	_ret(im, 18, 63, 12, 3, Color(0.3, 0.06, 0.08))
