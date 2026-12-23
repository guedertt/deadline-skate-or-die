class_name Sucata3D
extends Node
## Oficina das peças 3D da interface, montadas com MalhaLowPoly e fotografadas num SubViewport só. A foto
## fica em cache (peça, tamanho, estado, semente, letra): a mesma peça nunca é fotografada duas vezes.
##
## - **Com volume** (tábua, tábua pintada, placa, tecla, moldura): montadas pela Madeira3D, em perspectiva e
##   na resolução da janela, com a letra pregada. O botão em foco é desenhado ao vivo (PecaViva).
## - **De frente** (papelão, chapa, cartas): pixel grande, com sombra e contorno feitos na própria foto.
##
## A forma não estica: cada tamanho ganha a sua própria peça. Sem tela (--headless), `estilo` devolve um
## StyleBoxFlat com as mesmas margens.

enum Peca { TABUA, TABUA_PINTADA, PLACA, CHAPA, PAPELAO, TECLA, MOLDURA, CARTA_COMUM, CARTA_RARA, CARTA_EPICA, CARTA_FUSAO }

## Estados de uma peça: a foto é uma só; os outros saem dela por contraste, brilho e contorno.
const ESTADOS := ["normal", "foco", "apertado", "desligado"]
## Quantos pixels da tela cada pixel da foto ocupa.
const PIXEL := 2
## Folga em volta da peça (pontas quebradas, sombra e contorno), em pixels da tela.
const FOLGA := 10
## Folga das tábuas e placas: elas se inclinam e vêm para a frente.
const FOLGA_COM_VOLUME := 24
const LADO_DA_FOTO := 1024
const MADEIRA := Madeira3D.MADEIRA
const MADEIRA_SOMBRA := Color("4b3018")
const TECLA_COR := Color("cfc4a3")

static var _oficina: Sucata3D
static var _cache: Dictionary = {}
static var fotos_tiradas := 0

## Foto de uma peça com volume. Enquanto não fica pronta, é um retângulo cor de madeira.
class Foto:
	var textura: ImageTexture
	var pronta := false
	var _esperando: Array[int] = []

	## Pede para o controle se redesenhar quando a foto sair.
	func avisar(quem: CanvasItem) -> void:
		if not _esperando.has(quem.get_instance_id()):
			_esperando.append(quem.get_instance_id())

	func revelar(imagem: Image, tamanho_na_tela: Vector2i) -> void:
		textura.set_image(imagem)
		textura.set_size_override(tamanho_na_tela)
		pronta = true
		for id in _esperando:
			if is_instance_id_valid(id):
				(instance_from_id(id) as CanvasItem).queue_redraw()
		_esperando.clear()


static var _fotos: Dictionary = {}
static var _vivas: Array[PecaViva] = []

var _vista: SubViewport
var _vista_de_volume: SubViewport
var _camera_de_volume: Camera3D
var _palco_de_volume: Node3D
var _fila_de_volume: Array[Dictionary] = []
var _ocupada_com_volume := false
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
	if Madeira3D.tem_volume(peca):
		var solto := EstiloDeSucata.new()
		solto.peca = peca
		solto.semente = semente
		return foto(solto, tamanho, estado).textura
	var t := Vector2i(maxi(int(ceilf(tamanho.x / 4.0)) * 4, 8), maxi(int(ceilf(tamanho.y / 4.0)) * 4, 8))
	var base := "%d|%d|%d|%d" % [peca, t.x, t.y, semente]
	if not _cache.has(base):
		var fotos := {}
		var lado := (t + Vector2i.ONE * FOLGA * 2)
		for e: String in ESTADOS:
			var vazia := Image.create(lado.x, lado.y, false, Image.FORMAT_RGBA8)
			vazia.fill_rect(Rect2i(Vector2i.ONE * FOLGA, t), MADEIRA_SOMBRA)
			fotos[e] = ImageTexture.create_from_image(vazia)
		_cache[base] = fotos
		_pedir({"peca": peca, "tamanho": t, "semente": semente, "fotos": fotos})
	return _cache[base][estado]


static func _pedir(pedido: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_abrir_oficina()
	(_oficina._fila_de_volume if pedido.has("foto") else _oficina._fila).append(pedido)


static func _abrir_oficina() -> void:
	if _oficina == null or not is_instance_valid(_oficina):
		_oficina = Sucata3D.new()
		_oficina.name = "OficinaDeSucata"
		_oficina.process_mode = Node.PROCESS_MODE_ALWAYS
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_oficina)


# --- Peças com volume --------------------------------------------------------------------------------
## Quantos pixels da janela cabem num pixel da interface: a foto sai na resolução em que será vista.
static func escala_da_tela() -> float:
	var arvore := Engine.get_main_loop() as SceneTree
	if arvore == null or DisplayServer.get_name() == "headless":
		return 1.0
	return clampf(snappedf(arvore.root.get_final_transform().get_scale().x, 0.05), 1.0, 2.0)


static func folga(peca: Peca) -> int:
	return FOLGA_COM_VOLUME if peca in [Peca.TABUA, Peca.TABUA_PINTADA, Peca.PLACA] else FOLGA


## Tamanho da foto, em pixels da janela (sempre par, para o centro cair entre dois pixels).
static func lado_da_foto(peca: Peca, tamanho: Vector2, escala: float) -> Vector2i:
	return Vector2i(((tamanho + Vector2.ONE * folga(peca) * 2.0) * escala * 0.5).ceil()) * 2


## Onde a foto cai na tela: o centro dela é o centro do controle.
static func lugar_da_foto(peca: Peca, area: Rect2) -> Rect2:
	var lado := Vector2(lado_da_foto(peca, area.size, escala_da_tela())) / escala_da_tela()
	return Rect2(area.get_center() - lado * 0.5, lado)


## Foto da peça deste estilo, no tamanho pedido. Vem na hora; `pronta` diz se já é a imagem de verdade.
static func foto(estilo_da_peca: EstiloDeSucata, tamanho: Vector2, estado := "normal") -> Foto:
	var chave := estilo_da_peca.chave(tamanho) + "|" + estado
	var f: Foto = _fotos.get(chave)
	if f == null:
		f = Foto.new()
		var lado := Vector2i(tamanho) + Vector2i.ONE * folga(estilo_da_peca.peca) * 2
		var vazia := Image.create(lado.x, lado.y, false, Image.FORMAT_RGBA8)
		if estilo_da_peca.peca != Peca.MOLDURA:
			vazia.fill_rect(Rect2i(Vector2i.ONE * folga(estilo_da_peca.peca), Vector2i(tamanho)), TECLA_COR if estilo_da_peca.peca == Peca.TECLA else Madeira3D.cor_da_frente(estilo_da_peca.peca))
		f.textura = ImageTexture.create_from_image(vazia)
		_fotos[chave] = f
		if DisplayServer.get_name() != "headless":
			var escala := escala_da_tela()
			var peca := Madeira3D.criar(estilo_da_peca.peca, tamanho, estilo_da_peca._semente(tamanho), estilo_da_peca.letra(tamanho), estilo_da_peca._inclinada(), estado == "apertado")
			if estado == "foco":
				peca.posar(peca.repouso, 0.0, 0.0, 1.0)
			elif estado == "apertado" and estilo_da_peca.peca != Peca.TECLA:
				peca.posar(peca.repouso, -peca.espessura * 2.0)
			elif estado == "desligado":
				peca.desligar()
			_pedir({"foto": f, "peca": peca, "lado": lado_da_foto(estilo_da_peca.peca, tamanho, escala), "escala": escala, "tamanho": lado})
	return f


## Desenho ao vivo deste botão (nulo = usar a foto).
static func viva_de(b: Control) -> PecaViva:
	for v in _vivas:
		if is_instance_valid(v) and v.dono == b and v.pronta:
			return v
	return null


## O botão ganhou o foco (ou a placa mudou de nome): a peça passa a ser desenhada ao vivo. Nunca há mais de duas; faltando vaga,
## sai a que já estava indo embora.
static func acordar(b: Control) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_abrir_oficina()
	_vivas = _vivas.filter(func(v: Variant) -> bool: return is_instance_valid(v))
	var escolhida: PecaViva
	for v in _vivas:
		if v.dono == b:
			escolhida = v
	if escolhida == null:
		for v in _vivas:
			if v.dono == null or (v.saindo and escolhida == null):
				escolhida = v
	if escolhida == null and _vivas.size() < 2:
		escolhida = PecaViva.new()
		_vivas.append(escolhida)
		_oficina.add_child(escolhida)
	if escolhida == null:
		escolhida = _vivas[0]
	for v in _vivas:
		if v != escolhida and v.dono != null:
			v.saindo = not (v.dono.has_focus() or (v.dono is Button and (v.dono as Button).is_hovered()))
	escolhida.assumir(b)


static func sossegar(b: Control) -> void:
	for v in _vivas:
		if is_instance_valid(v) and v.dono == b:
			v.saindo = true


static func camera_de_foto() -> Camera3D:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 1.0
	camera.far = 1600.0
	return camera


## Um pixel da foto = uma unidade do mundo; o canto de cima à esquerda é a origem.
static func enquadrar(camera: Camera3D, lado: Vector2i) -> void:
	camera.size = lado.y
	camera.position = Vector3(lado.x * 0.5, -lado.y * 0.5, 800)


func _fotografar_volumes() -> void:
	_ocupada_com_volume = true
	if _palco_de_volume:
		_palco_de_volume.free()
	_palco_de_volume = Node3D.new()
	_vista_de_volume.add_child(_palco_de_volume)
	var lote: Array[Dictionary] = []
	var lugar := Vector2i.ZERO
	var altura := 0
	var folha := Vector2i(LADO_DA_FOTO, 0)
	while not _fila_de_volume.is_empty():
		var pedido := _fila_de_volume[0]
		var lado: Vector2i = pedido["lado"]
		if lugar.x > 0 and lugar.x + lado.x > folha.x:
			lugar = Vector2i(0, lugar.y + altura)
			altura = 0
		if not lote.is_empty() and lugar.y + lado.y > LADO_DA_FOTO:
			break
		_fila_de_volume.pop_front()
		pedido["recorte"] = Rect2i(lugar, lado)
		lote.append(pedido)
		lugar.x += lado.x
		altura = maxi(altura, lado.y)
		folha = Vector2i(maxi(folha.x, lugar.x), maxi(folha.y, lugar.y + altura))
	_vista_de_volume.size = folha
	enquadrar(_camera_de_volume, folha)
	for pedido in lote:
		var r: Rect2i = pedido["recorte"]
		var peca: Madeira3D = pedido["peca"]
		_palco_de_volume.add_child(peca)
		peca.no_lugar(Vector3(r.position.x + r.size.x * 0.5, -(r.position.y + r.size.y * 0.5), 0), pedido["escala"])
	_vista_de_volume.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var imagem := _vista_de_volume.get_texture().get_image()
	if imagem:
		imagem.convert(Image.FORMAT_RGBA8)
		for pedido in lote:
			(pedido["foto"] as Foto).revelar(imagem.get_region(pedido["recorte"]), pedido["tamanho"])
			fotos_tiradas += 1
	_palco_de_volume.free()
	_palco_de_volume = null
	_ocupada_com_volume = false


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
	_vista_de_volume = SubViewport.new()
	_vista_de_volume.own_world_3d = true
	_vista_de_volume.transparent_bg = true
	_vista_de_volume.msaa_3d = Viewport.MSAA_4X
	_vista_de_volume.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vista_de_volume)
	_camera_de_volume = camera_de_foto()
	_vista_de_volume.add_child(_camera_de_volume)


func _process(_delta: float) -> void:
	if not _ocupada_com_volume and not _fila_de_volume.is_empty():
		_fotografar_volumes()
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
			if (pedido["recorte"] as Rect2i).get_area() > 20000:
				await get_tree().process_frame  # peça grande: uma por quadro, sem engasgo
	_ocupada = false


## Da foto crua saem os quatro estados: sombra dura embaixo, brilho e contorno no foco, sem
## sombra e um pouco afundada quando apertada, cinza quando desligada.
func _revelar(crua: Image, pedido: Dictionary) -> void:
	var w := crua.get_width()
	var h := crua.get_height()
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
				desce = Vector2i(0, 2)
			"desligado":
				tom.adjust_bcs(0.72, 0.8, 0.22)
		var saida := Image.create(w, h, false, Image.FORMAT_RGBA8)
		if estado != "apertado":
			saida.blend_rect(sombra, tudo, Vector2i(2, 3))
		var borda := contorno if estado == "foco" else preto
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
		Peca.CHAPA:
			_chapa(m, tamanho, rng)
		Peca.PAPELAO:
			_papelao(m, tamanho, rng)
		Peca.CARTA_COMUM:
			_carta_comum(m, tamanho, rng)
		Peca.CARTA_RARA:
			_carta_rara(m, tamanho, rng)
		Peca.CARTA_EPICA:
			_carta_epica(m, tamanho, rng)
		Peca.CARTA_FUSAO:
			_carta_fusao(m, tamanho, rng)
	return m.construir(_material_da_oficina())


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


# --- Cartas de melhoria ------------------------------------------------------------------------------
const PAPELAO_DA_CARTA := Color("d3b384")
const ROXO_DA_CARTA := Color("63349a")
const FERRO_DA_CARTA := Color("596069")
const GLUB := Color("6fdc1e")


## Comum: papelão de feira com ondulado aparecendo, ponta rasgada, manchas e silver tape.
static func _carta_comum(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var h := t * 0.5
	var n := 27
	var cima := h.y
	var baixo := -h.y
	for i in n:
		var x0 := lerpf(-h.x, h.x, float(i) / n)
		var x1 := lerpf(-h.x, h.x, float(i + 1) / n)
		# A ponta de baixo, à direita, foi arrancada.
		var rasgo := clampf((x1 - h.x + 30.0) * 0.7, 0.0, 21.0)
		var novo_cima := h.y - rng.randf_range(0.0, 1.6)
		var novo_baixo := -h.y + rasgo + rng.randf_range(0.0, 2.6)
		var tom := PAPELAO_DA_CARTA.lightened(0.03) if i % 2 == 0 else PAPELAO_DA_CARTA.darkened(0.035)
		m.quad(Vector3(x0, cima, 0), Vector3(x1, novo_cima, 0), Vector3(x1, novo_baixo, 0), Vector3(x0, baixo, 0), tom, Vector3.BACK)
		m.quad(Vector3(x0, baixo + 3.0, 0.4), Vector3(x1, novo_baixo + 3.0, 0.4), Vector3(x1, novo_baixo, 0.4), Vector3(x0, baixo, 0.4),
			PAPELAO_DA_CARTA.darkened(0.42 if i % 2 == 0 else 0.18), Vector3.BACK)
		cima = novo_cima
		baixo = novo_baixo
	# Vinco da caixa e sujeira de feira (gordura e pneu), longe do miolo do texto.
	m.quad(Vector3(-h.x, h.y * 0.3, 0.5), Vector3(h.x, h.y * 0.32, 0.5), Vector3(h.x, h.y * 0.31, 0.5), Vector3(-h.x, h.y * 0.285, 0.5), PAPELAO_DA_CARTA.darkened(0.16), Vector3.BACK)
	for k in 7:
		var lado := -1.0 if k % 2 == 0 else 1.0
		var c := Vector3(lado * rng.randf_range(h.x * 0.6, h.x * 0.95), rng.randf_range(-h.y, h.y) * 0.9, 0.6)
		var r := rng.randf_range(4.0, 11.0)
		m.cilindro(c, r, 0.1, 7, PAPELAO_DA_CARTA.darkened(rng.randf_range(0.09, 0.2)), Vector3(90, 0, rng.randf_range(0, 90)))
	for par: Array in [[Vector3(-h.x + 7.0, h.y - 5.0, 1.5), 42.0], [Vector3(-h.x + 8.0, -h.y + 6.0, 1.5), -38.0]]:
		var giro := Vector3(0, 0, par[1])
		m.caixa(par[0], Vector3(30, 10, 0.6), Color(0.6, 0.62, 0.66), giro)
		m.caixa(par[0] + Vector3(0, 1.8, 0.5), Vector3(29, 1.4, 0.3), Color(0.82, 0.84, 0.88), giro)
		m.caixa(par[0] + Vector3(0, -2.4, 0.5), Vector3(29, 1.0, 0.3), Color(0.46, 0.48, 0.52), giro)


## Chapa torta em grade: as quinas de dentro sobem e descem, como lata amassada. `tinta` pinta por cima.
static func _lata_amassada(m: MalhaLowPoly, r: Rect2, z: float, amasso: float, cor: Color, rng: RandomNumberGenerator) -> void:
	var nx := clampi(int(r.size.x / 27.0), 2, 8)
	var ny := clampi(int(r.size.y / 27.0), 2, 10)
	var pontos: Array = []
	for j in ny + 1:
		var fileira: Array[Vector3] = []
		for i in nx + 1:
			var borda := i == 0 or j == 0 or i == nx or j == ny
			fileira.append(Vector3(r.position.x + r.size.x * i / nx + rng.randf_range(-1.6, 1.6), r.end.y - r.size.y * j / ny + rng.randf_range(-1.6, 1.6),
				z + (0.0 if borda else rng.randf_range(0.0, amasso))))
		pontos.append(fileira)
	for j in ny:
		for i in nx:
			var tom := cor.lightened(rng.randf_range(0.0, 0.05))
			m.triangulo(pontos[j + 1][i], pontos[j + 1][i + 1], pontos[j][i], tom)
			m.triangulo(pontos[j][i], pontos[j + 1][i + 1], pontos[j][i + 1], tom.lightened(0.04))


## Lasca de tinta que caiu: mostra o metal com uma beirada de ferrugem.
static func _descascado(m: MalhaLowPoly, c: Vector3, r: float, rng: RandomNumberGenerator, metal := Color(0.62, 0.62, 0.67)) -> void:
	for par: Array in [[1.35, Color(0.42, 0.22, 0.12), 0.0], [1.0, metal, 0.4]]:
		var p: Array[Vector3] = []
		for i in 5:
			var a := TAU * i / 5.0 + rng.randf_range(-0.3, 0.3)
			p.append(c + Vector3(cos(a) * r * par[0] * rng.randf_range(0.7, 1.2), sin(a) * r * par[0] * rng.randf_range(0.6, 1.0), par[2]))
		for i in range(1, 4):
			m.triangulo(p[0], p[i], p[i + 1], par[1])


static func _rebite(m: MalhaLowPoly, p: Vector3, cor := Color(0.72, 0.71, 0.76)) -> void:
	m.cilindro(p + Vector3(0.7, -0.9, -0.6), 3.4, 0.5, 7, Color(0.09, 0.07, 0.1), Vector3(90, 0, 0))
	m.cilindro(p, 2.9, 1.6, 7, cor, Vector3(90, 0, 0), 2.0)
	m.caixa(p + Vector3(-0.7, 0.8, 1.8), Vector3(1.4, 1.2, 0.3), Color(0.97, 0.96, 1.0))


## Rara: chapa de metal amassada, pintada de roxo descascado, com rebites.
static func _carta_rara(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var h := t * 0.5
	_lata_amassada(m, Rect2(-h, t), 0.0, 0.0, Color(0.55, 0.55, 0.6), rng)
	_lata_amassada(m, Rect2(-h + Vector2(2, 2), t - Vector2(4, 4)), 2.0, 8.0, ROXO_DA_CARTA, rng)
	for k in 16:  # a tinta cai primeiro nas beiradas
		var na_lateral := k % 2 == 0
		var lado := -1.0 if rng.randf() < 0.5 else 1.0
		var c := Vector3(lado * rng.randf_range(h.x * 0.88, h.x * 0.97), rng.randf_range(-h.y, h.y) * 0.95, 11.0) if na_lateral \
			else Vector3(rng.randf_range(-h.x, h.x) * 0.9, lado * rng.randf_range(h.y * 0.93, h.y * 0.98), 11.0)
		_descascado(m, c, rng.randf_range(2.5, 6.5), rng)
	for lx: float in [-1.0, 1.0]:
		for ly: float in [-1.0, 0.0, 1.0]:
			_rebite(m, Vector3(lx * (h.x - 7.0), ly * (h.y - 7.0), 12.0))


## Contorno de placa de ferro com cantos arredondados.
static func _contorno_redondo(t: Vector2, raio: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	var h := t * 0.5
	var centros := [Vector2(h.x - raio, h.y - raio), Vector2(raio - h.x, h.y - raio), Vector2(raio - h.x, raio - h.y), Vector2(h.x - raio, raio - h.y)]
	for q in 4:
		for i in 5:
			var a := PI * 0.5 * (q + i / 4.0)
			p.append(centros[q] + Vector2(cos(a), sin(a)) * raio)
	return p


static func _placa_redonda(m: MalhaLowPoly, t: Vector2, raio: float, z: float, cor: Color) -> void:
	var p := _contorno_redondo(t, raio)
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		m.triangulo(Vector3(0, 0, z), Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), cor)


## Raio de rachadura em zigue-zague: vão preto com Glub dentro.
static func _rachadura(m: MalhaLowPoly, de: Vector2, ate: Vector2, largura: float, rng: RandomNumberGenerator) -> void:
	var passos := 6
	var anterior := de
	var normal := (ate - de).orthogonal().normalized()
	for i in range(1, passos + 1):
		var p := de.lerp(ate, float(i) / passos) + (normal * rng.randf_range(-5.0, 5.0) if i < passos else Vector2.ZERO)
		var g := largura * (1.0 - 0.7 * i / passos)
		m.viga(Vector3(anterior.x, anterior.y, 8.0), Vector3(p.x, p.y, 8.0), Vector2(1.0, g + 2.4), Color(0.05, 0.06, 0.05))
		m.viga(Vector3(anterior.x, anterior.y, 9.0), Vector3(p.x, p.y, 9.0), Vector2(1.0, g), GLUB)
		anterior = p


## Épica: tampa de bueiro de ferro, rachada, com Glub verde vazando pelos cantos.
static func _carta_epica(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var h := t * 0.5
	_placa_redonda(m, t, 24.0, 0.0, FERRO_DA_CARTA.lightened(0.2))
	_placa_redonda(m, t - Vector2(5, 5), 22.0, 2.0, FERRO_DA_CARTA.darkened(0.45))
	_placa_redonda(m, t - Vector2(10, 10), 20.0, 4.0, FERRO_DA_CARTA)
	# Gomos em relevo da tampa: só em volta, o miolo gasto fica liso para o texto.
	var passo := 12.0
	for j in int(t.y / passo):
		for i in int(t.x / passo):
			var p := Vector2(-h.x + passo * (i + 0.75), -h.y + passo * (j + 0.75))
			var fora := maxf(absf(p.x) / h.x, absf(p.y) / h.y)
			if fora < 0.8 or fora > 0.95 or (absf(p.x) > h.x - 22 and absf(p.y) > h.y - 22):
				continue
			m.caixa(Vector3(p.x, p.y, 5.0), Vector3(7, 3, 2.0), FERRO_DA_CARTA.lightened(rng.randf_range(0.08, 0.18)), Vector3(0, 0, 45 if (i + j) % 2 == 0 else -45))
	# Furos de içar e ferrugem.
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 14.0, h.y - 9.0, 6.0), Vector3(12, 4, 0.6), Color(0.03, 0.03, 0.04))
	for k in 5:
		_descascado(m, Vector3(rng.randf_range(-h.x, h.x) * 0.85, rng.randf_range(-h.y, h.y) * 0.9, 5.5), rng.randf_range(2.0, 4.0), rng, Color(0.4, 0.22, 0.12))
	# Rachaduras que nascem nos cantos e Glub acumulado neles.
	_rachadura(m, Vector2(h.x - 5, h.y * 0.62), Vector2(h.x * 0.3, h.y * 0.3), 4.4, rng)
	_rachadura(m, Vector2(h.x - 8, h.y * 0.5), Vector2(h.x * 0.72, h.y * -0.3), 3.2, rng)
	_rachadura(m, Vector2(-h.x + 5, -h.y * 0.5), Vector2(-h.x * 0.55, h.y * 0.12), 3.8, rng)
	_rachadura(m, Vector2(-h.x * 0.5, -h.y + 4), Vector2(h.x * 0.2, -h.y * 0.8), 3.4, rng)
	for par: Array in [[Vector2(h.x - 9, h.y * 0.6), 11.0], [Vector2(h.x - 5, h.y * 0.48), 7.0], [Vector2(-h.x + 8, -h.y * 0.52), 10.0], [Vector2(-h.x * 0.5, -h.y + 5), 9.0], [Vector2(-h.x * 0.25, -h.y + 3), 6.0]]:
		var c: Vector2 = par[0]
		m.cilindro(Vector3(c.x, c.y, 9.5), par[1], 0.4, 8, GLUB.darkened(0.25), Vector3(90, 0, 0))
		m.cilindro(Vector3(c.x - 0.6, c.y + 0.8, 10.2), float(par[1]) * 0.76, 0.4, 8, GLUB, Vector3(90, 0, 0))
		m.caixa(Vector3(c.x - float(par[1]) * 0.3, c.y + float(par[1]) * 0.35, 11.0), Vector3(2.4, 1.6, 0.3), Color(0.9, 1.0, 0.7))


## Fusão: metade placa de rua enferrujada, metade chapa de aço, unidas por um cordão de solda em brasa.
static func _carta_fusao(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var h := t * 0.5
	var corte := h.y * 0.31  # a solda passa entre o ícone e o nome
	_lata_amassada(m, Rect2(-h.x, corte - 6.0, t.x, h.y - corte + 6.0), 0.0, 5.0, Color("8a2b1c"), rng)
	m.base = Transform3D(Basis(Vector3.BACK, deg_to_rad(-1.8)), Vector3(1.0, 0, 0))
	_lata_amassada(m, Rect2(-h.x + 1.0, -h.y + 1.0, t.x - 4.0, h.y + corte), 5.0, 6.0, Color("3c434f"), rng)
	m.base = Transform3D.IDENTITY
	# Beirada da placa de cima e listras de perigo na de baixo.
	m.caixa(Vector3(0, h.y - 3.0, 7.0), Vector3(t.x - 8.0, 2.0, 0.6), Constantes.COR_PAPEL.darkened(0.25))
	for i in 8:
		m.caixa(Vector3(lerpf(-h.x + 11.0, h.x - 11.0, i / 7.0), -h.y + 6.5, 13.0), Vector3(8.5, 7.0, 0.5), Color(0.85, 0.65, 0.08) if i % 2 == 0 else Color(0.07, 0.07, 0.07), Vector3(0, 0, 0))
	for k in 8:
		var lado := -1.0 if k % 2 == 0 else 1.0
		_descascado(m, Vector3(lado * rng.randf_range(h.x * 0.86, h.x * 0.96), rng.randf_range(-h.y * 0.8, h.y * 0.9), 13.0), rng.randf_range(2.5, 5.5), rng)
	# Chamuscado e cordão de solda.
	var gomos := 23
	for i in gomos:
		var x := lerpf(-h.x + 1.0, h.x - 1.0, float(i) / (gomos - 1))
		var y := corte + sin(i * 1.7) * 1.4 - x * 0.03
		m.caixa(Vector3(x, y, 12.5), Vector3(7.5, 13.0 + rng.randf_range(-2.0, 3.0), 0.4), Color(0.09, 0.06, 0.05))
		m.cilindro(Vector3(x, y, 14.0), 4.4, 1.2, 6, Color(0.95, 0.36, 0.05), Vector3(90, 0, 0))
		m.cilindro(Vector3(x - 0.3, y + 0.5, 15.4), 2.6, 0.8, 6, Color(1.0, 0.74, 0.2) if i % 3 != 0 else Color(1.0, 0.92, 0.55), Vector3(90, 0, 0))
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -0.86), Vector2(1, -0.86)]:
		_rebite(m, Vector3(canto.x * (h.x - 7.0), canto.y * (h.y - 9.0), 14.0))
