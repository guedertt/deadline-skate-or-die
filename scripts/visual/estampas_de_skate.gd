class_name EstampasDeSkate
## Gera as estampas (grafismos) da parte de baixo dos shapes em pixel art procedural,
## inspiradas em skate punk e no apocalipse. Resultado em cache por combinação.

const LARGURA := 32
const ALTURA := 128

const CAVEIRA := [
	"..XXXXXXX..",
	".XXXXXXXXX.",
	"XXXXXXXXXXX",
	"XXX..X..XXX",
	"XX...X...XX",
	"XXX..X..XXX",
	"XXXXX.XXXXX",
	".XXXX.XXXX.",
	"..XXXXXXX..",
	"..X.X.X.X..",
	"..XXXXXXX..",
]

const BODE := [
	"X...........X",
	"XX.........XX",
	".XX.......XX.",
	"..XXXXXXXXX..",
	"..XXXXXXXXX..",
	"..XX..X..XX..",
	"..X...X...X..",
	"..XX..X..XX..",
	"...XXXXXXX...",
	"....XXXXX....",
	"....X.X.X....",
	"....XXXXX....",
	".....XXX.....",
	"......X......",
]

const BIOHAZARD := [
	"....XXX....",
	"...XXXXX...",
	"...XX.XX...",
	"....XXX....",
	".....X.....",
	"XX..XXX..XX",
	"XXXXX.XXXXX",
	"XXXX...XXXX",
	".XX.....XX.",
]

## Estampas dos shapes de personagem (v4).
const CHIFRES := [
	"XX.........XX",
	"XX.........XX",
	".XX.......XX.",
	".XX.......XX.",
	"..XX.....XX..",
	"..XXX...XXX..",
	"...XXXXXXX...",
	"....XXXXX....",
	"....X.X.X....",
	"....XXXXX....",
	".....X.X.....",
]

const CAIXA_ENTREGA := [
	"XXXXXXXXXXX",
	"X....X....X",
	"X....X....X",
	"XXXXXXXXXXX",
	"X.........X",
	"X..XXXXX..X",
	"X....X....X",
	"X...XXX...X",
	"X..X.X.X..X",
	"X....X....X",
	"XXXXXXXXXXX",
]

const ANARQUIA := [
	"...XXXXX...",
	"..X..X..X..",
	".X..X.X..X.",
	"X..X...X..X",
	"X..XXXXX..X",
	"XXXXXXXXXXX",
	"X.X.....X.X",
	".X.......X.",
	"..XXXXXXX..",
]

const RATO := [
	".XX.....XX.....",
	"XXXX...XXXX....",
	"XXXXXXXXXXX....",
	".XXXXXXXXX.....",
	".XX.XXX.XX.....",
	"..XXXXXXX......",
	"...XXXXX.......",
	"....XXX....XX..",
	"....XXXXXXXX.X.",
	"...XXXXXXXX...X",
	"..XX.X..X.X...X",
	"...........XXX.",
]

const LATINHA := [
	"..XXXXXXX..",
	".X.......X.",
	".XXXXXXXXX.",
	"X.........X",
	"X..XXXXX..X",
	"X.X.......X",
	"X.X..XXX..X",
	"X.X....X..X",
	"X..XXXXX..X",
	"X.........X",
	"XXXXXXXXXXX",
	".X.......X.",
	"..XXXXXXX..",
]

static var _cache: Dictionary = {}


static func gerar(estampa: String, cor1: Color, cor2: Color) -> ImageTexture:
	var chave := "%s_%s_%s" % [estampa, cor1.to_html(), cor2.to_html()]
	if estampa == "tv":
		chave += Salvamento.personagem_selecionado()
	if _cache.has(chave):
		return _cache[chave]
	if DesenhosDosShapes.existe(estampa):
		_cache[chave] = ImageTexture.create_from_image(DesenhosDosShapes.desenhar(estampa, cor1, cor2))
		return _cache[chave]
	var imagem := Image.create(LARGURA, ALTURA, false, Image.FORMAT_RGBA8)
	imagem.fill(cor1)
	match estampa:
		"listras":
			for y in ALTURA:
				for x in LARGURA:
					if int((y + x * 0.5) / 6.0) % 3 == 0:
						imagem.set_pixel(x, y, cor2)
		"xadrez":
			for y in ALTURA:
				for x in LARGURA:
					if (int(x / 8) + int(y / 8)) % 2 == 0:
						imagem.set_pixel(x, y, cor2)
		"caveira":
			_faixas(imagem, cor2)
			_desenhar_pixel_art(imagem, CAVEIRA, cor2, 2)
		"bode":
			_desenhar_pixel_art(imagem, BODE, cor2, 2)
			_faixas(imagem, cor2.darkened(0.3))
		"biohazard":
			for y in ALTURA:
				for x in LARGURA:
					if (y < 16 or y > ALTURA - 17) and int((x + y) / 4) % 2 == 0:
						imagem.set_pixel(x, y, cor2)
			_desenhar_pixel_art(imagem, BIOHAZARD, cor2, 2)
		"chamas":
			var rng := RandomNumberGenerator.new()
			rng.seed = 1337
			for x in LARGURA:
				var altura_chama := int(40 + 30 * abs(sin(x * 0.55)) + rng.randi_range(0, 18))
				for y in range(ALTURA - 1, ALTURA - 1 - altura_chama, -1):
					var t := float(ALTURA - 1 - y) / altura_chama
					imagem.set_pixel(x, y, cor2.lerp(Color(1.0, 0.95, 0.3), t))
		"raio":
			var pontos := [Vector2(20, 6), Vector2(10, 44), Vector2(20, 48), Vector2(8, 92), Vector2(24, 52), Vector2(14, 48), Vector2(22, 6)]
			for i in pontos.size() - 1:
				_linha(imagem, pontos[i], pontos[i + 1], cor2, 2)
			for y in ALTURA:
				if y % 10 < 2:
					imagem.set_pixel(0, y, cor2)
					imagem.set_pixel(LARGURA - 1, y, cor2)
		"chifres":
			_desenhar_pixel_art(imagem, CHIFRES, cor2, 2)
			for y in ALTURA:
				if y % 12 < 2 and (y < 34 or y > ALTURA - 34):
					for x in LARGURA:
						imagem.set_pixel(x, y, cor2.darkened(0.25))
		"entrega":
			for y in ALTURA:
				for x in LARGURA:
					if (y < 20 or y > ALTURA - 21) and int((x - y) / 5) % 2 == 0:
						imagem.set_pixel(x, y, cor2)
			_desenhar_pixel_art(imagem, CAIXA_ENTREGA, cor2, 2)
		"anarquia":
			_desenhar_pixel_art(imagem, ANARQUIA, cor2, 2)
			var rng_pixo := RandomNumberGenerator.new()
			rng_pixo.seed = 77
			for i in 140:
				var px := rng_pixo.randi_range(0, LARGURA - 1)
				var py := rng_pixo.randi_range(0, ALTURA - 1)
				if py < 40 or py > ALTURA - 40:
					imagem.set_pixel(px, py, cor2.darkened(0.2))
		"glub":  # a lata da promoção e bolhas subindo
			_desenhar_pixel_art(imagem, LATINHA, cor2, 2)
			for b: Array in [[7, 12, 4], [20, 24, 3], [12, 32, 2], [23, 100, 4], [9, 110, 3], [17, 92, 2]]:
				for y in ALTURA:
					for x in LARGURA:
						if absf(Vector2(x - b[0], y - b[1]).length() - b[2]) < 0.7:
							imagem.set_pixel(x, y, cor2)
		"amarelinha":  # giz no asfalto: casas de 1 e de 2, o céu arredondado e a pedrinha
			for y in range(6, ALTURA - 6):
				for x in LARGURA:
					var casa := (y - 6) / 13
					var na_casa := (y - 6) % 13
					var dupla := casa % 3 == 1
					var de := 3 if dupla else 9
					var ate := LARGURA - 4 if dupla else LARGURA - 10
					if x < de or x > ate or (x * 7 + y * 13) % 11 == 0:
						continue
					if na_casa == 0 or x == de or x == ate or (dupla and x == LARGURA / 2):
						imagem.set_pixel(x, y, cor2)
			for p: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
				imagem.set_pixelv(Vector2i(LARGURA / 2, 40) + p, Color(0.95, 0.45, 0.2))
		"rato":
			_faixas(imagem, cor2)
			_desenhar_pixel_art(imagem, RATO, cor2, 2)
		"tijolos":
			for y in ALTURA:
				for x in LARGURA:
					var fileira := int(y / 6)
					var deslocado := x + (4 if fileira % 2 == 1 else 0)
					if y % 6 == 0 or deslocado % 9 == 0:
						imagem.set_pixel(x, y, cor2)
		_:
			for y in range(ALTURA / 2 - 3, ALTURA / 2 + 3):
				for x in LARGURA:
					imagem.set_pixel(x, y, cor2)
	# Desgaste: arranhões aleatórios (o shape já viu muito asfalto).
	var rng_desgaste := RandomNumberGenerator.new()
	rng_desgaste.seed = hash(chave)
	for i in 60:
		var px := rng_desgaste.randi_range(0, LARGURA - 1)
		var py := rng_desgaste.randi_range(0, ALTURA - 1)
		imagem.set_pixel(px, py, imagem.get_pixel(px, py).lerp(Color(0.85, 0.8, 0.7), 0.6))
	var textura := ImageTexture.create_from_image(imagem)
	_cache[chave] = textura
	return textura


## Textura da lixa (parte de cima do shape): "lixa", "furada", "tabuleiro", "tapete" ou "brasa".
static func gerar_lixa(nome: String, cor1: Color, cor2: Color) -> ImageTexture:
	var chave := "lixa_%s_%s" % [nome, cor1.to_html()]
	if not _cache.has(chave):
		_cache[chave] = ImageTexture.create_from_image(DesenhosDosShapes.lixa(nome, cor1, cor2))
	return _cache[chave]


static func _desenhar_pixel_art(imagem: Image, arte: Array, cor: Color, escala: int) -> void:
	var largura_arte: int = arte[0].length() * escala
	var altura_arte: int = arte.size() * escala
	var x0 := (LARGURA - largura_arte) / 2
	var y0 := (ALTURA - altura_arte) / 2
	for linha in arte.size():
		for coluna in arte[linha].length():
			if arte[linha][coluna] == "X":
				for dy in escala:
					for dx in escala:
						var px: int = x0 + coluna * escala + dx
						var py: int = y0 + linha * escala + dy
						if px >= 0 and px < LARGURA and py >= 0 and py < ALTURA:
							imagem.set_pixel(px, py, cor)


static func _faixas(imagem: Image, cor: Color) -> void:
	for y in [10, 11, 14, ALTURA - 12, ALTURA - 13, ALTURA - 16]:
		for x in LARGURA:
			imagem.set_pixel(x, y, cor)


static func _linha(imagem: Image, de: Vector2, ate: Vector2, cor: Color, espessura: int) -> void:
	var passos := int(de.distance_to(ate)) + 1
	for i in passos + 1:
		var p := de.lerp(ate, float(i) / passos)
		for dy in espessura:
			for dx in espessura:
				var px := int(p.x) + dx
				var py := int(p.y) + dy
				if px >= 0 and px < LARGURA and py >= 0 and py < ALTURA:
					imagem.set_pixel(px, py, cor)
