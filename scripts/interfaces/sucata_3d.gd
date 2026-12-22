class_name Sucata3D
extends Node
## Oficina das peças 3D da interface: tábua, tábua pintada, placa enferrujada, chapa e tecla,
## montadas com MalhaLowPoly e fotografadas em baixa resolução num único SubViewport (ampliadas
## sem filtro, cara de PS1). A foto fica em cache por (peça, tamanho, estado, semente): a mesma
## tábua é sempre a mesma e nunca é fotografada duas vezes.
##
## A forma não estica: cada tamanho de botão ganha a sua própria peça. O texto fica fora daqui
## (Label por cima). Sem tela (--headless), `estilo` devolve um StyleBoxFlat com as mesmas margens.

enum Peca { TABUA, TABUA_PINTADA, PLACA, CHAPA, PAPELAO, TECLA, MOLDURA }

## Estados de uma peça: a foto é uma só; os outros saem dela por contraste, brilho e contorno.
const ESTADOS := ["normal", "foco", "apertado", "desligado"]
## Quantos pixels da tela cada pixel da foto ocupa.
const PIXEL := 2
## Folga em volta da peça (pontas quebradas, sombra e contorno), em pixels da tela.
const FOLGA := 10
const LADO_DA_FOTO := 1024
const MADEIRA := Color("80552f")
const MADEIRA_SOMBRA := Color("4b3018")
const TECLA_COR := Color("cfc4a3")

static var _oficina: Sucata3D
static var _cache: Dictionary = {}
static var fotos_tiradas := 0

var _vista: SubViewport
var _palco: Node3D
var _fila: Array[Dictionary] = []
var _ocupada := false


# --- Uso ---------------------------------------------------------------------------------------
## Estilo de botão/painel feito de uma peça. `margem` = espaço para o texto (esquerda, cima, direita, baixo).
static func estilo(peca: Peca, estado := "normal", semente := 0, margem := Vector4(30, 9, 30, 13)) -> StyleBox:
	if DisplayServer.get_name() == "headless":
		var reserva := StyleBoxFlat.new()
		reserva.bg_color = MADEIRA if estado != "foco" else MADEIRA.lightened(0.15)
		_por_margens(reserva, margem)
		reserva.set_meta("peca", peca)
		return reserva
	var e := EstiloDeSucata.new()
	e.peca = peca
	e.estado = estado
	e.semente = semente
	_por_margens(e, margem)
	e.set_meta("peca", peca)
	return e


static func _por_margens(e: StyleBox, margem: Vector4) -> void:
	e.content_margin_left = margem.x
	e.content_margin_top = margem.y
	e.content_margin_right = margem.z
	e.content_margin_bottom = margem.w


## Textura da peça no tamanho pedido (já com a FOLGA em volta). Vem lisa por um instante e é
## preenchida assim que a foto sai.
static func textura(peca: Peca, tamanho: Vector2, estado := "normal", semente := 0) -> ImageTexture:
	var t := Vector2i(maxi(int(ceilf(tamanho.x / 4.0)) * 4, 8), maxi(int(ceilf(tamanho.y / 4.0)) * 4, 8))
	var base := "%d|%d|%d|%d" % [peca, t.x, t.y, semente]
	if not _cache.has(base):
		var fotos := {}
		var lado := (t + Vector2i.ONE * FOLGA * 2)
		for e: String in ESTADOS:
			var vazia := Image.create(lado.x, lado.y, false, Image.FORMAT_RGBA8)
			vazia.fill_rect(Rect2i(Vector2i.ONE * FOLGA, t if peca != Peca.MOLDURA else Vector2i.ZERO), TECLA_COR if peca == Peca.TECLA else MADEIRA_SOMBRA)
			fotos[e] = ImageTexture.create_from_image(vazia)
		_cache[base] = fotos
		_pedir({"peca": peca, "tamanho": t, "semente": semente, "fotos": fotos})
	return _cache[base][estado]


static func _pedir(pedido: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if _oficina == null or not is_instance_valid(_oficina):
		_oficina = Sucata3D.new()
		_oficina.name = "OficinaDeSucata"
		_oficina.process_mode = Node.PROCESS_MODE_ALWAYS
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_oficina)
	_oficina._fila.append(pedido)


## Semente a partir do texto do botão: tábuas vizinhas saem diferentes, a mesma sai sempre igual.
static func semente_do_texto(texto: String) -> int:
	return absi(hash(texto)) % 9973


# --- Fotografia -----------------------------------------------------------------------------------
func _ready() -> void:
	_vista = SubViewport.new()
	_vista.own_world_3d = true
	_vista.transparent_bg = true
	_vista.size = Vector2i.ONE * LADO_DA_FOTO
	_vista.msaa_3d = Viewport.MSAA_DISABLED
	_vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vista)
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.6, 0.72)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	ambiente.environment = env
	_vista.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.light_color = Color(1.0, 0.95, 0.84)
	luz.light_energy = 1.15
	luz.rotation_degrees = Vector3(-48, -34, 0)
	_vista.add_child(luz)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = LADO_DA_FOTO
	camera.near = 1.0
	camera.far = 900.0
	camera.position = Vector3(LADO_DA_FOTO * 0.5, -LADO_DA_FOTO * 0.5, 400)
	_vista.add_child(camera)
	camera.make_current()


func _process(_delta: float) -> void:
	if _ocupada or _fila.is_empty():
		return
	_ocupada = true
	# Uma unidade do mundo = um pixel da foto. As peças entram em fileiras, como numa gaveta.
	if _palco:
		_palco.free()
	_palco = Node3D.new()
	_vista.add_child(_palco)
	var lote: Array[Dictionary] = []
	var x := 0
	var y := 0
	var altura := 0
	while not _fila.is_empty():
		var pedido: Dictionary = _fila[0]
		var lado: Vector2i = (pedido["tamanho"] + Vector2i.ONE * FOLGA * 2) / PIXEL
		lado = Vector2i(mini(lado.x, LADO_DA_FOTO), mini(lado.y, LADO_DA_FOTO))
		if x + lado.x > LADO_DA_FOTO:
			x = 0
			y += altura + 1
			altura = 0
		if y + lado.y > LADO_DA_FOTO:
			break
		_fila.pop_front()
		pedido["recorte"] = Rect2i(x, y, lado.x, lado.y)
		lote.append(pedido)
		var malha := MeshInstance3D.new()
		malha.mesh = montar(pedido["peca"], Vector2(pedido["tamanho"]) / PIXEL, pedido["semente"])
		malha.position = Vector3(x + lado.x * 0.5, -(y + lado.y * 0.5), 0)
		_palco.add_child(malha)
		x += lado.x + 1
		altura = maxi(altura, lado.y)
	_vista.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var foto := _vista.get_texture().get_image()
	if foto:
		foto.convert(Image.FORMAT_RGBA8)
		for pedido in lote:
			_revelar(foto.get_region(pedido["recorte"]), pedido)
			fotos_tiradas += 1
	_ocupada = false


## Da foto crua saem os quatro estados: sombra dura embaixo, brilho e contorno no foco, sem
## sombra e um pouco afundada quando apertada, cinza quando desligada.
func _revelar(crua: Image, pedido: Dictionary) -> void:
	var w := crua.get_width()
	var h := crua.get_height()
	var tecla: bool = pedido["peca"] == Peca.TECLA
	var sombra := _silhueta(crua, Color(0, 0, 0, 0.55))
	var contorno := _silhueta(crua, Constantes.COR_VERDE_ACIDO)
	var preto := _silhueta(crua, Color(0.05, 0.04, 0.04))
	var tudo := Rect2i(0, 0, w, h)
	var lado: Vector2i = pedido["tamanho"] + Vector2i.ONE * FOLGA * 2
	for estado: String in ESTADOS:
		var tom := crua.duplicate() as Image
		var desce := Vector2i.ZERO
		match estado:
			"foco":
				tom.adjust_bcs(1.22, 1.04, 1.05)
			"apertado":
				tom.adjust_bcs(0.92, 1.0, 1.0)
				desce = Vector2i(0, 1 if tecla else 2)
			"desligado":
				tom.adjust_bcs(0.72, 0.8, 0.22)
		var saida := Image.create(w, h, false, Image.FORMAT_RGBA8)
		if estado != "apertado":
			saida.blend_rect(sombra, tudo, Vector2i(2, 3) if not tecla else Vector2i(1, 2))
		var borda := contorno if estado == "foco" and not tecla else preto
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			saida.blend_rect(borda, tudo, desce + d)
		saida.blend_rect(tom, tudo, desce)
		saida.resize(lado.x, lado.y, Image.INTERPOLATE_NEAREST)
		(pedido["fotos"][estado] as ImageTexture).update(saida)


static func _silhueta(img: Image, cor: Color) -> Image:
	var dados := img.get_data()
	var r := cor.r8
	var g := cor.g8
	var b := cor.b8
	var a := cor.a8
	for i in range(0, dados.size(), 4):
		if dados[i + 3] > 127:
			dados[i] = r
			dados[i + 1] = g
			dados[i + 2] = b
			dados[i + 3] = a
		else:
			dados[i + 3] = 0
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, dados)


# --- Peças -----------------------------------------------------------------------------------------
static var _material: StandardMaterial3D


static func _material_da_oficina() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_material.roughness = 1.0
		_material.metallic_specular = 0.1
		_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _material


## Malha de uma peça centrada na origem, de frente para +Z, no tamanho pedido (em pixels da foto).
static func montar(peca: Peca, tamanho: Vector2, semente: int) -> ArrayMesh:
	var m := MalhaLowPoly.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = semente * 7919 + int(peca) * 131 + 17
	match peca:
		Peca.TABUA:
			_tabua(m, tamanho, rng, false)
		Peca.TABUA_PINTADA:
			_tabua(m, tamanho, rng, true)
		Peca.PLACA:
			_placa(m, tamanho, rng)
		Peca.CHAPA:
			_chapa(m, tamanho, rng)
		Peca.PAPELAO:
			_papelao(m, tamanho, rng)
		Peca.TECLA:
			_tecla(m, tamanho)
		Peca.MOLDURA:
			_moldura(m, tamanho, rng)
	return m.construir(_material_da_oficina())


## Uma ou duas ripas tortas com as pontas quebradas, veios, lascas e quatro pregos.
static func _tabua(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator, pintada: bool) -> void:
	var ripas := clampi(int(round(t.y / 34.0)), 1, 9) if t.y > 26.0 else 1
	var altura := t.y / ripas
	for r in ripas:
		var cy := t.y * 0.5 - altura * (r + 0.5)
		var torto := rng.randf_range(-1.0, 1.0) * minf(1.2, 90.0 / t.x)
		var tom := MADEIRA.lightened(rng.randf_range(-0.02, 0.07)) if r % 2 == 0 else MADEIRA.darkened(rng.randf_range(0.03, 0.12))
		m.base = Transform3D(Basis(Vector3.BACK, deg_to_rad(torto)), Vector3(rng.randf_range(-1.5, 1.5), cy, r * -0.6))
		_ripa(m, Vector2(t.x, altura + 0.6), rng, tom, pintada)
	m.base = Transform3D.IDENTITY
	var recuo := Vector2(minf(8.0, t.x * 0.1), minf(6.0, t.y * 0.24))
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		_prego(m, Vector3(canto.x * (t.x * 0.5 - recuo.x), canto.y * (t.y * 0.5 - recuo.y), 5.0), rng)
	# Resto de rua em cerca de um terço das tábuas, sempre nas pontas (nunca atrás da letra).
	if rng.randf() < 0.36 and t.x > 70.0:
		var lado := -1.0 if rng.randf() < 0.5 else 1.0
		var x := lado * (t.x * 0.5 - 6.0)
		match rng.randi() % 3:
			0:  # pedaço de cartaz
				m.caixa(Vector3(x, t.y * 0.12, 5.3), Vector3(9, t.y * 0.5, 0.4), Constantes.COR_PAPEL.darkened(0.12), Vector3(0, 0, lado * 9.0))
				m.caixa(Vector3(x, t.y * 0.2, 5.7), Vector3(6, 2, 0.3), Constantes.COR_VERMELHO.darkened(0.15), Vector3(0, 0, lado * 9.0))
			1:  # risco de spray
				m.caixa(Vector3(x, 0, 5.3), Vector3(3, t.y * 0.9, 0.3), Constantes.COR_VERMELHO.darkened(0.1) if pintada else Constantes.COR_VERDE_ACIDO.darkened(0.2), Vector3(0, 0, 24))
			2:  # silver tape
				m.caixa(Vector3(x, 0, 5.3), Vector3(7, t.y + 3.0, 0.5), Color(0.62, 0.64, 0.67), Vector3(0, 0, lado * 7.0))
				m.caixa(Vector3(x - 1, 0, 5.7), Vector3(1, t.y + 2.0, 0.3), Color(0.78, 0.8, 0.83), Vector3(0, 0, lado * 7.0))


static func _ripa(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator, cor: Color, pintada: bool) -> void:
	var hx := t.x * 0.5
	var hy := t.y * 0.5
	var faixas := clampi(int(t.y / 4.0), 3, 7)
	var quebra := minf(5.0, t.x * 0.06)
	var esq := PackedFloat32Array()
	var dir := PackedFloat32Array()
	for i in faixas + 1:
		esq.append(-hx + rng.randf_range(-1.0, quebra))
		dir.append(hx - rng.randf_range(-1.0, quebra))
	var fundo := MADEIRA_SOMBRA
	var tinta := Constantes.COR_VERDE_ACIDO.darkened(0.06)
	for i in faixas:
		var y0 := hy - t.y * i / faixas
		var y1 := hy - t.y * (i + 1) / faixas
		var tom := cor.lightened(rng.randf_range(0.0, 0.08)) if i % 2 == 0 else cor.darkened(rng.randf_range(0.0, 0.1))
		if i == 0:
			tom = tom.lightened(0.16)
		elif i == faixas - 1:
			tom = tom.darkened(0.22)
		m.quad(Vector3(esq[i], y0, 4), Vector3(dir[i], y0, 4), Vector3(dir[i + 1], y1, 4), Vector3(esq[i + 1], y1, 4), tom, Vector3.BACK)
		# Demão de tinta falhada: cobre o miolo da ripa e deixa a madeira aparecer nas bordas.
		if pintada:
			var a := esq[i] + rng.randf_range(2.0, 6.0)
			var b := dir[i] - rng.randf_range(2.0, 6.0)
			var c := dir[i + 1] - rng.randf_range(2.0, 6.0)
			var d := esq[i + 1] + rng.randf_range(2.0, 6.0)
			var yy0 := y0 - (1.6 if i == 0 else 0.0)
			var yy1 := y1 + (1.6 if i == faixas - 1 else 0.0)
			m.quad(Vector3(a, yy0, 4.5), Vector3(b, yy0, 4.5), Vector3(c, yy1, 4.5), Vector3(d, yy1, 4.5),
				tinta.darkened(rng.randf_range(0.0, 0.07)).lightened(0.12 if i == 0 else 0.0), Vector3.BACK)
	# Espessura: quina de baixo escura.
	m.quad(Vector3(esq[faixas], -hy, 4), Vector3(dir[faixas], -hy, 4), Vector3(dir[faixas], -hy - 1.6, 1), Vector3(esq[faixas], -hy - 1.6, 1), fundo, Vector3(0, -0.3, 1))
	# Veios e lascas.
	for k in int(t.x / 26.0) + 1:
		var x := rng.randf_range(-hx * 0.9, hx * 0.9)
		var y := rng.randf_range(-hy * 0.75, hy * 0.75)
		var comprimento := rng.randf_range(6.0, 22.0)
		if x + comprimento < hx - 3.0:
			m.quad(Vector3(x, y, 4.7), Vector3(x + comprimento, y + 0.4, 4.7), Vector3(x + comprimento, y - 0.6, 4.7), Vector3(x, y - 0.8, 4.7),
				(tinta.darkened(0.16) if pintada else fundo.lightened(0.08)), Vector3.BACK)
	if pintada:
		for k in 3:  # falhas da tinta, só perto das pontas
			var lado := -1.0 if rng.randf() < 0.5 else 1.0
			var c := Vector3(lado * rng.randf_range(hx * 0.78, hx * 0.92), rng.randf_range(-hy, hy) * 0.7, 4.8)
			m.quad(c + Vector3(-3, 0.8, 0), c + Vector3(2.5, 1.2, 0), c + Vector3(3.4, -0.8, 0), c + Vector3(-2, -1.2, 0), cor, Vector3.BACK)


## Moldura de quatro ripas pregadas nos cantos, com o meio vazado.
static func _moldura(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var g := 6.5
	for lado: float in [-1.0, 1.0]:
		m.base = Transform3D(Basis(Vector3.BACK, PI * 0.5 + deg_to_rad(rng.randf_range(-0.8, 0.8))), Vector3(lado * (t.x * 0.5 - g * 0.5), 0, 0))
		_ripa(m, Vector2(t.y - 2.0, g), rng, MADEIRA.darkened(0.08), false)
	for lado: float in [1.0, -1.0]:
		m.base = Transform3D(Basis(Vector3.BACK, deg_to_rad(rng.randf_range(-1.2, 1.2))), Vector3(0, lado * (t.y * 0.5 - g * 0.5), 6.0))
		_ripa(m, Vector2(t.x + 3.0, g), rng, MADEIRA.lightened(0.05), false)
	m.base = Transform3D.IDENTITY
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		_prego(m, Vector3(canto.x * (t.x * 0.5 - g * 0.6), canto.y * (t.y * 0.5 - g * 0.5), 12.0), rng)


static func _prego(m: MalhaLowPoly, p: Vector3, rng: RandomNumberGenerator) -> void:
	var torto := Vector3(90 + rng.randf_range(-22, 22), 0, rng.randf_range(-22, 22))
	m.cilindro(p + Vector3(0.6, -0.8, -0.5), 2.0, 0.6, 6, Color(0.16, 0.1, 0.07), Vector3(90, 0, 0))
	m.cilindro(p, 1.7, 1.4, 6, Color(0.7, 0.68, 0.66), torto)
	m.caixa(p + Vector3(-0.4, 0.5, 1.7), Vector3(1.0, 0.8, 0.4), Color(0.95, 0.93, 0.88))


## Placa de rua: octógono alongado de lata vermelha, amassado, com ferrugem e borda clara.
static func _placa(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var vermelho := Constantes.COR_VERMELHO.darkened(0.16)
	_octogono(m, t, 0.0, 0.0, Color(0.36, 0.2, 0.13), rng, 0.0)
	_octogono(m, t - Vector2(2, 2), 1.0, 0.0, Constantes.COR_PAPEL.darkened(0.2), rng, 0.0)
	_octogono(m, t - Vector2(7, 7), 2.0, 2.6, vermelho, rng, 0.06)
	for k in int(t.x / 30.0) + 2:
		var lado := -1.0 if rng.randf() < 0.5 else 1.0
		var c := Vector3(lado * rng.randf_range(t.x * 0.36, t.x * 0.47), rng.randf_range(-0.42, 0.42) * t.y, 5.2)
		var r := rng.randf_range(1.5, 3.6)
		var ferrugem := Color(0.45, 0.22, 0.1).lerp(Color(0.6, 0.32, 0.14), rng.randf())
		m.quad(c + Vector3(-r, r * 0.4, 0), c + Vector3(r * 0.3, r, 0), c + Vector3(r, -r * 0.5, 0), c + Vector3(-r * 0.4, -r, 0), ferrugem, Vector3.BACK)
		m.quad(c + Vector3(-0.6, -r, 0), c + Vector3(0.6, -r, 0), c + Vector3(0.3, -r - 4, 0), c + Vector3(-0.3, -r - 4, 0), ferrugem.darkened(0.15), Vector3.BACK)
	for lado: float in [-1.0, 1.0]:
		m.cilindro(Vector3(lado * (t.x * 0.5 - 8.0), 0, 5.0), 1.9, 1.0, 6, Color(0.62, 0.6, 0.58), Vector3(90, 0, 0))


static func _octogono(m: MalhaLowPoly, t: Vector2, z: float, amasso: float, cor: Color, rng: RandomNumberGenerator, variacao: float) -> void:
	var h := t * 0.5
	var c := minf(h.y * 0.62, h.x * 0.3)
	var colunas := clampi(int(t.x / 16.0), 2, 14)
	var cima: Array[Vector3] = []
	var meio: Array[Vector3] = []
	var baixo: Array[Vector3] = []
	for i in colunas + 1:
		var x := lerpf(c - h.x, h.x - c, float(i) / colunas)
		cima.append(Vector3(x, h.y, z))
		baixo.append(Vector3(x, -h.y, z))
		meio.append(Vector3(x, 0, z + rng.randf_range(-amasso, amasso) + amasso))
	for i in colunas:
		for par: Array in [[cima, meio], [meio, baixo]]:
			m.quad(par[0][i], par[0][i + 1], par[1][i + 1], par[1][i], cor.lightened(rng.randf_range(-variacao, variacao)), Vector3.BACK)
	# As duas pontas chanfradas.
	for lx: float in [-1.0, 1.0]:
		for ly: float in [-1.0, 1.0]:
			m.quad(Vector3(lx * h.x, 0, z), Vector3(lx * h.x, ly * (h.y - c), z), Vector3(lx * (h.x - c), ly * h.y, z), Vector3(lx * (h.x - c), 0, z), cor, Vector3.BACK)


## Chapa de ferro-velho com rebites (cartas raras e molduras).
static func _chapa(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var h := t * 0.5
	var nx := clampi(int(t.x / 34.0), 2, 10)
	var ny := clampi(int(t.y / 34.0), 2, 10)
	var pontos: Array = []
	for j in ny + 1:
		var fileira: Array[Vector3] = []
		for i in nx + 1:
			var borda := i == 0 or j == 0 or i == nx or j == ny
			fileira.append(Vector3(lerpf(-h.x, h.x, float(i) / nx) + rng.randf_range(-1.5, 1.5), lerpf(h.y, -h.y, float(j) / ny) + rng.randf_range(-1.5, 1.5),
				0.0 if borda else rng.randf_range(0.0, 7.0)))
		pontos.append(fileira)
	for j in ny:
		for i in nx:
			var cor := Color(0.36, 0.35, 0.39).lightened(rng.randf_range(-0.05, 0.07))
			m.triangulo(pontos[j + 1][i], pontos[j + 1][i + 1], pontos[j][i], cor)
			m.triangulo(pontos[j][i], pontos[j + 1][i + 1], pontos[j][i + 1], cor.lightened(0.04))
	for lx: float in [-1.0, 1.0]:
		for ly: float in [-1.0, 0.0, 1.0]:
			m.cilindro(Vector3(lx * (h.x - 5), ly * (h.y - 5), 6), 2.0, 1.4, 6, Color(0.66, 0.65, 0.68), Vector3(90, 0, 0))


## Papelão de feira: ondulado nas pontas rasgadas, com silver tape nos cantos.
static func _papelao(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var h := t * 0.5
	var cor := Color(0.62, 0.47, 0.29)
	var n := clampi(int(t.x / 9.0), 5, 40)
	var y_cima := h.y
	var y_baixo := -h.y
	for i in n:
		var x0 := lerpf(-h.x, h.x, float(i) / n)
		var x1 := lerpf(-h.x, h.x, float(i + 1) / n)
		var novo_cima := h.y - rng.randf_range(0.0, 2.0)
		var novo_baixo := -h.y + rng.randf_range(0.0, 3.2)
		m.quad(Vector3(x0, y_cima, 0), Vector3(x1, novo_cima, 0), Vector3(x1, novo_baixo, 0), Vector3(x0, y_baixo, 0),
			cor.lightened(0.035) if i % 2 == 0 else cor.darkened(0.03), Vector3.BACK)
		m.quad(Vector3(x0, y_baixo + 2.4, 0.4), Vector3(x1, novo_baixo + 2.4, 0.4), Vector3(x1, novo_baixo, 0.4), Vector3(x0, y_baixo, 0.4), cor.darkened(0.3 if i % 2 == 0 else 0.12), Vector3.BACK)
		y_cima = novo_cima
		y_baixo = novo_baixo
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1)]:
		var c := Vector3(canto.x * (h.x - 4.0), h.y - 4.0, 1.0)
		m.caixa(c, Vector3(20, 6.5, 0.5), Color(0.66, 0.68, 0.7), Vector3(0, 0, -canto.x * 38.0))
		m.caixa(c + Vector3(0, 1.4, 0.4), Vector3(19, 1.0, 0.3), Color(0.82, 0.84, 0.86), Vector3(0, 0, -canto.x * 38.0))


## Tecla de teclado velho: caixa chanfrada bege encardida; as laterais aparecem escuras.
static func _tecla(m: MalhaLowPoly, t: Vector2) -> void:
	var h := t * 0.5
	var b := minf(3.0, t.y * 0.16)
	var desce := b * 0.8  # o tampo fica um pouco para cima: a frente da tecla aparece embaixo
	var fora := [Vector3(-h.x, h.y, 0), Vector3(h.x, h.y, 0), Vector3(h.x, -h.y, 0), Vector3(-h.x, -h.y, 0)]
	var tampo := [Vector3(-h.x + b, h.y - b * 0.6, 4), Vector3(h.x - b, h.y - b * 0.6, 4), Vector3(h.x - b, -h.y + b + desce, 4), Vector3(-h.x + b, -h.y + b + desce, 4)]
	m.quad(tampo[0], tampo[1], tampo[2], tampo[3], TECLA_COR, Vector3.BACK)
	m.quad(fora[0], fora[1], tampo[1], tampo[0], TECLA_COR.lightened(0.25), Vector3.BACK)
	m.quad(fora[1], fora[2], tampo[2], tampo[1], TECLA_COR.darkened(0.38), Vector3.BACK)
	m.quad(fora[2], fora[3], tampo[3], tampo[2], TECLA_COR.darkened(0.5), Vector3.BACK)
	m.quad(fora[3], fora[0], tampo[0], tampo[3], TECLA_COR.darkened(0.2), Vector3.BACK)
	# Encardido de dedo no meio e um risco.
	m.quad(Vector3(-h.x * 0.45, h.y * 0.3, 4.2), Vector3(h.x * 0.4, h.y * 0.36, 4.2), Vector3(h.x * 0.45, -h.y * 0.3, 4.2), Vector3(-h.x * 0.4, -h.y * 0.24, 4.2), TECLA_COR.lightened(0.07), Vector3.BACK)
