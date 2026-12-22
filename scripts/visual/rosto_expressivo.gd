class_name RostoExpressivo
extends Node3D
## Rosto cartunesco em pixel art (olhos, sobrancelhas e boca) preso à cabeça de um
## ModeloHumanoide. Troca de expressão conforme a ação — normal, feliz, dor, raiva, medo,
## concentrado e morto (olhos em X) — e pisca sozinho. Usado no retrato 3D do HUD e na cena
## de morte. Duas plaquinhas na frente do rosto (olhos e boca), com texturas geradas por código
## uma vez para cada combinação de cores (cache estático).

enum Expressao { NORMAL, FELIZ, DOR, RAIVA, MEDO, CONCENTRADO, MORTO }

const LARGURA_OLHOS := 26
const ALTURA_OLHOS := 10
const LARGURA_BOCA := 14
const ALTURA_BOCA := 8
const CONTORNO := Color(0.08, 0.05, 0.06)
const BRANCO := Color(0.96, 0.95, 0.92)
const BOCA_DENTRO := Color(0.33, 0.04, 0.07)
const LINGUA := Color(0.92, 0.42, 0.46)

static var _texturas: Dictionary = {}

var expressao := Expressao.NORMAL
var _olhos: MeshInstance3D
var _boca: MeshInstance3D
var _pele := Color(0.78, 0.56, 0.42)
var _cabelo := Color(0.12, 0.08, 0.06)
var _iris := Color(0.25, 0.16, 0.1)
var _piscar := 3.0
var _piscando := 0.0


## Cria e prende o rosto na cabeça do modelo (coordenadas do modelo em repouso).
static func prender(modelo: ModeloHumanoide) -> RostoExpressivo:
	var rosto := RostoExpressivo.new()
	rosto.name = "RostoExpressivo"
	var aparencia := modelo.aparencia
	rosto._pele = aparencia.get("pele", rosto._pele)
	rosto._cabelo = aparencia.get("cor_cabelo", rosto._cabelo)
	modelo.anexo("Head").add_child(rosto)
	rosto._montar(modelo)
	return rosto


func _montar(modelo: ModeloHumanoide) -> void:
	var olhos := modelo.olhos
	var e := modelo.escala_rosto
	_olhos = _placa(Vector2(0.115, 0.044) * e, olhos + Vector3(0, 0.006, 0.01))
	_boca = _placa(Vector2(0.056, 0.032) * e, olhos + Vector3(0, -modelo.queda_da_boca, 0.008))
	# Os traços fixos do boneco (superfície 1) saem: o rosto desenhado tem os seus.
	for m in modelo.malhas:
		var instancia := m as MeshInstance3D
		if instancia and instancia.mesh and instancia.mesh.get_surface_count() > 1:
			instancia.set_surface_override_material(1, _material_invisivel())
	definir(Expressao.NORMAL)


static var _invisivel: ShaderMaterial


static func _material_invisivel() -> ShaderMaterial:
	if _invisivel == null:
		var sh := Shader.new()
		sh.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nvoid fragment() { discard; }\n"
		_invisivel = ShaderMaterial.new()
		_invisivel.shader = sh
	return _invisivel


func _placa(tamanho: Vector2, posicao: Vector3) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = tamanho
	var instancia := MeshInstance3D.new()
	instancia.mesh = quad
	instancia.position = posicao
	instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instancia)
	return instancia


## Centro do rosto no mundo (entre os olhos e a boca) e para onde ele olha (cena de morte).
func centro_do_rosto() -> Vector3:
	return (_olhos.global_position + _boca.global_position) * 0.5


func frente_do_rosto() -> Vector3:
	return _olhos.global_transform.basis.z.normalized()


func cima_do_rosto() -> Vector3:
	return _olhos.global_transform.basis.y.normalized()


func definir(nova: Expressao) -> void:
	expressao = nova
	_aplicar(_piscando > 0.0)


func _aplicar(fechados: bool) -> void:
	_olhos.material_override = _material(_textura_olhos(expressao, fechados))
	_boca.material_override = _material(_textura_boca(expressao))


func _process(delta: float) -> void:
	# Piscadas automáticas (não pisca morto, feliz ou de dor: os olhos já estão fechados).
	if expressao in [Expressao.MORTO, Expressao.FELIZ, Expressao.DOR]:
		return
	if _piscando > 0.0:
		_piscando -= delta
		if _piscando <= 0.0:
			_aplicar(false)
		return
	_piscar -= delta
	if _piscar <= 0.0:
		_piscar = randf_range(2.2, 4.8)
		_piscando = 0.12
		_aplicar(true)


func _material(textura: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = textura
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.roughness = 0.9
	return m


# --- Texturas ------------------------------------------------------------------------------
func _textura_olhos(e: Expressao, fechados: bool) -> Texture2D:
	var chave := "olhos|%d|%s|%s|%s" % [e, fechados, _pele.to_html(), _cabelo.to_html()]
	if _texturas.has(chave):
		return _texturas[chave]
	var img := Image.create(LARGURA_OLHOS, ALTURA_OLHOS, false, Image.FORMAT_RGBA8)
	for lado in [-1, 1]:
		var cx := 6 if lado < 0 else 19
		_olho(img, cx, lado, e, fechados)
	_texturas[chave] = ImageTexture.create_from_image(img)
	return _texturas[chave]


## Um olho centrado em `cx` (lado -1 = esquerdo na imagem). Sobrancelha nas linhas 0–2,
## olho nas linhas 3–8.
func _olho(img: Image, cx: int, lado: int, e: Expressao, fechados: bool) -> void:
	var p := func(x: int, y: int, cor: Color) -> void:
		if x >= 0 and y >= 0 and x < LARGURA_OLHOS and y < ALTURA_OLHOS:
			img.set_pixel(x, y, cor)
	# "dentro" = direção do nariz.
	var dentro := -lado
	match e:
		Expressao.MORTO:
			for i in 5:
				p.call(cx - 2 + i, 3 + i, CONTORNO)
				p.call(cx + 2 - i, 3 + i, CONTORNO)
				p.call(cx - 1 + i, 3 + i, CONTORNO)
			return
		Expressao.FELIZ:
			for i in 5:
				var y := 6 - (2 - absi(i - 2))
				p.call(cx - 2 + i, y, CONTORNO)
				p.call(cx - 2 + i, y + 1, CONTORNO)
			for x in range(cx - 3, cx + 3):
				p.call(x, 1, _cabelo)
			return
		Expressao.DOR:
			# > <
			for i in 3:
				p.call(cx + lado * (2 - i), 3 + i, CONTORNO)
				p.call(cx + lado * (2 - i), 7 - i, CONTORNO)
			p.call(cx + lado * 2, 4, CONTORNO)
			p.call(cx + lado * 2, 6, CONTORNO)
			for i in 5:
				p.call(cx - 2 + i, 1 + (1 if (i - 2) * dentro > 0 else 0) - (1 if (i - 2) * dentro > 1 else 0), _cabelo)
			return
	if fechados:
		for x in range(cx - 2, cx + 3):
			p.call(x, 6, CONTORNO)
			p.call(x, 5, _pele)
		for x in range(cx - 3, cx + 3):
			p.call(x, 1, _cabelo)
		return
	# Olho aberto: contorno oval, branco e pupila; o formato muda com a expressão.
	var topo := 3
	var base := 8
	var meia := 2
	if e == Expressao.MEDO:
		topo = 2
		meia = 3
	elif e == Expressao.CONCENTRADO:
		topo = 5
	elif e == Expressao.RAIVA:
		topo = 4
	for y in range(topo, base + 1):
		var largura := meia if y > topo and y < base else meia - 1
		for x in range(cx - largura - 1, cx + largura + 2):
			p.call(x, y, CONTORNO)
	for y in range(topo + 1, base):
		var largura := meia if y > topo + 1 and y < base - 1 else meia - 1
		for x in range(cx - largura, cx + largura + 1):
			p.call(x, y, BRANCO)
	# Pupila (olha levemente para dentro); no medo ela encolhe.
	var px := cx + dentro * (0 if e == Expressao.MEDO else 1) - (1 if dentro < 0 else 0)
	var py := (topo + base) / 2
	if e == Expressao.MEDO:
		p.call(cx, py, CONTORNO)
	else:
		for y in range(maxi(py - 1, topo + 1), mini(py + 1, base - 1) + 1):
			p.call(px, y, CONTORNO)
			p.call(px + 1, y, CONTORNO)
	# Sobrancelhas.
	for i in 6:
		var x := cx - 3 + i
		var y := 1
		var rel := (x - cx) * dentro  # positivo = perto do nariz
		match e:
			Expressao.RAIVA:
				y = 2 if rel >= 1 else (1 if rel >= -1 else 0)
			Expressao.MEDO:
				y = 0 if rel >= 1 else 1
			Expressao.CONCENTRADO:
				y = 3
		p.call(x, y, _cabelo)
		if e == Expressao.RAIVA:
			p.call(x, y + 1 if rel >= 1 else y, _cabelo)


func _textura_boca(e: Expressao) -> Texture2D:
	var chave := "boca|%d" % e
	if _texturas.has(chave):
		return _texturas[chave]
	var img := Image.create(LARGURA_BOCA, ALTURA_BOCA, false, Image.FORMAT_RGBA8)
	var p := func(x: int, y: int, cor: Color) -> void:
		if x >= 0 and y >= 0 and x < LARGURA_BOCA and y < ALTURA_BOCA:
			img.set_pixel(x, y, cor)
	var ret := func(x0: int, y0: int, x1: int, y1: int, cor: Color) -> void:
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				p.call(x, y, cor)
	match e:
		Expressao.FELIZ:
			ret.call(2, 2, 11, 2, CONTORNO)
			ret.call(2, 3, 11, 4, BOCA_DENTRO)
			ret.call(3, 5, 10, 5, BOCA_DENTRO)
			ret.call(3, 3, 10, 3, BRANCO)
			ret.call(5, 5, 8, 5, LINGUA)
			p.call(1, 3, CONTORNO)
			p.call(12, 3, CONTORNO)
			p.call(2, 5, CONTORNO)
			p.call(11, 5, CONTORNO)
			ret.call(3, 6, 10, 6, CONTORNO)
		Expressao.DOR:
			ret.call(2, 2, 11, 6, CONTORNO)
			ret.call(3, 3, 10, 5, BRANCO)
			for x in [4, 6, 8]:
				ret.call(x, 3, x, 5, CONTORNO)
			ret.call(3, 4, 10, 4, CONTORNO)
		Expressao.RAIVA:
			ret.call(2, 1, 11, 7, CONTORNO)
			ret.call(3, 2, 10, 6, BOCA_DENTRO)
			ret.call(3, 2, 10, 2, BRANCO)
			ret.call(4, 6, 9, 6, BRANCO)
		Expressao.MEDO:
			ret.call(5, 2, 8, 6, CONTORNO)
			ret.call(6, 3, 7, 5, BOCA_DENTRO)
		Expressao.CONCENTRADO:
			ret.call(3, 4, 9, 4, CONTORNO)
			ret.call(9, 5, 10, 6, LINGUA)
			p.call(11, 5, CONTORNO)
			p.call(10, 7, CONTORNO)
		Expressao.MORTO:
			for i in 9:
				p.call(2 + i, 3 + (i % 2), CONTORNO)
			ret.call(7, 5, 8, 6, LINGUA)
			ret.call(7, 7, 8, 7, CONTORNO)
		_:
			ret.call(4, 4, 9, 4, CONTORNO)
			p.call(3, 3, CONTORNO)
			p.call(10, 3, CONTORNO)
	_texturas[chave] = ImageTexture.create_from_image(img)
	return _texturas[chave]
