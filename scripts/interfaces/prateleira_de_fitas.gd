class_name PrateleiraDeFitas
extends SubViewportContainer
## A estante do menu de golpes em 3D low-poly: tábuas de madeira com uma fita VHS por movimento, a capa
## de fita embaixo (onde a ficha é escrita) e a filmadora velha de ombro ao lado. Só desenha: textos,
## foco e clique ficam na ListaDeMovimentos, por cima, nos retângulos que `retangulo()` devolve.
##
## Câmera ortográfica: 100 pixels da base 1280×720 por metro, com a origem no meio da tela.

const PIXELS := 100.0
const TAMANHO := 7.2
const INCLINACAO := 10.0
const FITA := Vector3(4.0, 0.41, 1.5)
const PASSO := 0.46
const COLUNAS := [-4.2, -0.1]
## Onde a prateleira aparece (px); o resto é filmadora e capa.
const JANELA := Rect2(0, 0, 838, 596)
const TOPO := 3.42
const ALTURA_DA_PLACA := 0.52
const VAO_ENTRE_TABUAS := 0.24
const LUGAR_DA_FILMADORA := Vector3(4.32, 1.02, 0.6)
## Telinha aberta (m) e quanto a câmera chega perto.
const TELINHA := Vector2(1.28, 0.8)
const APROXIMACAO := 5.0
const ETIQUETA := Color("b9ad8f")
const ETIQUETA_ACESA := Color("fff8e2")
const PLASTICO := Color("24242b")

var alvo_da_rolagem := 0.0
var rolagem := 0.0
var rolagem_maxima := 0.0
## 0 = estante inteira; 1 = câmera em cima da telinha.
var perto := 0.0

var _vista: SubViewport
var _camera: Camera3D
var _rolo: Node3D
var _fitas: Array[Dictionary] = []
var _y := TOPO
var _coluna := 0
var _escolhida := -1
var _fita_voando: Node3D
var _tabuas: MalhaLowPoly
var _materiais := {}
var _tween: Tween

static var _malhas := {}


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stretch = true
	stretch_shrink = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vista = SubViewport.new()
	_vista.own_world_3d = true
	_vista.msaa_3d = Viewport.MSAA_DISABLED
	add_child(_vista)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_vista.add_child(_camera)
	_rolo = Node3D.new()
	_vista.add_child(_rolo)
	_tabuas = MalhaLowPoly.new()
	_montar_ambiente()
	_montar_filmadora()
	_por_camera(0.0)


func _montar_ambiente() -> void:
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.06, 0.045, 0.04)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.52, 0.55)
	env.ambient_light_energy = 0.55
	ambiente.environment = env
	_vista.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-46, 28, 0)
	luz.light_energy = 0.95
	luz.light_color = Color(1.0, 0.86, 0.66)
	luz.shadow_enabled = true
	luz.directional_shadow_max_distance = 40.0
	_vista.add_child(luz)
	# Fundo: compensado escuro com parafusos, parado enquanto a estante rola.
	var m := MalhaLowPoly.new()
	for i in 5:
		m.caixa(Vector3(-5.6 + i * 2.8, 0, -2.2), Vector3(2.76, 9.0, 0.2), Color(0.27, 0.18, 0.12).lightened([0.0, 0.03, 0.01, 0.05, 0.02][i]))
	# Montante entre a estante e a filmadora, e a prateleira onde ela descansa.
	m.caixa(Vector3(2.28, 0.6, 0.0), Vector3(0.2, 9.0, 3.4), Color(0.44, 0.29, 0.17))
	m.caixa(Vector3(4.5, 0.12, 0.2), Vector3(4.2, 0.2, 2.6), Color(0.5, 0.33, 0.19))
	for x: float in [2.9, 6.0]:
		m.prisma(PackedVector2Array([Vector2(0, 0), Vector2(0.9, 0), Vector2(0, -0.7)]), 0.12, Color(0.4, 0.26, 0.15), Transform3D(Basis.from_euler(Vector3(0, -PI * 0.5, 0)), Vector3(x, 0.02, -0.9)))
	# Capa de fita deitada embaixo: caixa plástica com o encarte claro. A ficha é escrita nele.
	m.caixa(Vector3(0, -2.9, 2.0), Vector3(12.9, 1.76, 0.5), Color(0.16, 0.16, 0.2))
	m.caixa(Vector3(-6.2, -2.62, 2.26), Vector3(0.12, 1.2, 0.06), Color(0.3, 0.3, 0.36))
	var encarte := MalhaLowPoly.new()
	encarte.caixa(Vector3(0.06, -2.62, 2.27), Vector3(12.24, 1.06, 0.04), Color.WHITE)
	var folha := MeshInstance3D.new()
	folha.mesh = encarte.construir(_chapado(Color("e9e3cf")))
	_vista.add_child(folha)
	var no := MeshInstance3D.new()
	no.mesh = m.construir(Materiais.cenario())
	_vista.add_child(no)


## Filmadora de ombro: corpo comprido, lente com para-sol, alça, visor, microfone e telinha aberta.
func _montar_filmadora() -> void:
	var base := Node3D.new()
	base.position = LUGAR_DA_FILMADORA
	_vista.add_child(base)
	var m := MalhaLowPoly.new()
	var preto := Color(0.13, 0.13, 0.15)
	var cinza := Color(0.3, 0.3, 0.34)
	m.caixa(Vector3(0.12, -0.05, -0.75), Vector3(2.5, 1.0, 0.7), preto)
	m.caixa(Vector3(0.12, 0.2, -0.38), Vector3(2.5, 0.07, 0.04), Color(0.75, 0.16, 0.13))
	m.caixa(Vector3(0.95, -0.12, -0.39), Vector3(0.8, 0.46, 0.05), cinza)
	m.caixa(Vector3(0.95, -0.12, -0.36), Vector3(0.6, 0.12, 0.03), Color(0.06, 0.06, 0.07))
	m.caixa(Vector3(0.9, -0.62, -0.75), Vector3(0.95, 0.16, 0.6), cinza.darkened(0.3))
	# Lente.
	m.cilindro(Vector3(-1.13, 0.02, -0.75), 0.36, 0.42, 10, cinza, Vector3(0, 0, 90))
	m.cilindro(Vector3(-1.52, 0.02, -0.75), 0.44, 0.24, 10, preto, Vector3(0, 0, 90))
	m.cilindro(Vector3(-1.75, 0.02, -0.75), 0.33, 0.03, 10, Color(0.3, 0.42, 0.62), Vector3(0, 0, 90))
	# Alça, visor e microfone.
	m.viga(Vector3(-0.7, 0.45, -0.75), Vector3(-0.55, 0.78, -0.75), Vector2(0.12, 0.16), cinza)
	m.viga(Vector3(-0.6, 0.78, -0.75), Vector3(0.7, 0.78, -0.75), Vector2(0.14, 0.2), preto)
	m.viga(Vector3(0.65, 0.78, -0.75), Vector3(0.8, 0.45, -0.75), Vector2(0.12, 0.16), cinza)
	m.cilindro(Vector3(-0.35, 0.99, -0.75), 0.11, 0.9, 8, Color(0.2, 0.2, 0.22), Vector3(0, 0, 90))
	m.caixa(Vector3(1.2, 0.55, -0.6), Vector3(0.5, 0.24, 0.3), cinza)
	# Telinha: moldura com a base mais alta (é onde as teclas acendem).
	m.caixa(Vector3(0, -0.12, -0.06), Vector3(TELINHA.x + 0.16, TELINHA.y + 0.42, 0.1), Color(0.2, 0.2, 0.23))
	m.caixa(Vector3(0, 0, -0.005), Vector3(TELINHA.x + 0.03, TELINHA.y + 0.03, 0.02), Color(0.03, 0.03, 0.04))
	m.caixa(Vector3(-0.735, -0.1, -0.12), Vector3(0.07, 0.7, 0.16), cinza)
	var no := MeshInstance3D.new()
	no.mesh = m.construir(Materiais.cenario())
	base.add_child(no)
	var vidro := MeshInstance3D.new()
	var v := MalhaLowPoly.new()
	v.caixa(Vector3(0, 0, 0.008), Vector3(TELINHA.x, TELINHA.y, 0.01), Color.WHITE)
	vidro.mesh = v.construir(_chapado(Color(0.1, 0.16, 0.2)))
	base.add_child(vidro)


# --- Montagem das prateleiras ------------------------------------------------------------------------
## Nova prateleira (categoria). Devolve o retângulo da plaquinha com o nome, já em posição de rolagem 0.
func nova_prateleira() -> Rect2:
	if _coluna != 0:
		_fechar_linha()
	if not _fitas.is_empty():
		_y -= VAO_ENTRE_TABUAS
	var centro := Vector3(-3.9, _y - ALTURA_DA_PLACA * 0.5, 0.95)
	_tabuas.caixa(Vector3(-2.1, _y - ALTURA_DA_PLACA * 0.5, -0.5), Vector3(8.6, ALTURA_DA_PLACA - 0.06, 2.4), Color(0.5, 0.33, 0.19))
	_tabuas.caixa(centro + Vector3(0, 0, -0.18), Vector3(4.4, ALTURA_DA_PLACA - 0.14, 0.1), Color(0.24, 0.16, 0.1), Vector3(0, 0, 0.6))
	_y -= ALTURA_DA_PLACA
	return _na_tela(centro, Vector2(4.3, ALTURA_DA_PLACA - 0.1))


## Põe a próxima fita (duas por linha) e devolve o índice dela.
func nova_fita(cor: Color, bloqueada: bool, dominio := 0) -> int:
	var i := _fitas.size()
	var no := Node3D.new()
	no.position = Vector3(COLUNAS[_coluna], _y - PASSO * 0.5, 0.0)
	no.rotation_degrees.y = [-0.8, 0.6, -0.4, 1.0, 0.3][i % 5]
	_rolo.add_child(no)
	_por_malha(no, "caixa", null)
	var etiqueta: MeshInstance3D = null
	if not bloqueada:
		etiqueta = _por_malha(no, "etiqueta", _chapado(cor_da_etiqueta(dominio, false)))
		_por_malha(no, "faixa", _chapado(cor))
		if dominio > 0:
			_por_malha(no, "friso", _chapado(CaminhoDasFitas.CORES_DO_DOMINIO[dominio]))
	_fitas.append({"no": no, "etiqueta": etiqueta, "dominio": dominio, "x": no.position.x, "y": no.position.y})
	_coluna += 1
	if _coluna >= COLUNAS.size():
		_fechar_linha()
	return i


## A etiqueta puxa para a cor do metal conforme o domínio (sempre clara: o nome é escrito em preto).
static func cor_da_etiqueta(dominio: int, acesa: bool) -> Color:
	var base := ETIQUETA_ACESA if acesa else ETIQUETA
	return base if dominio == 0 else base.lerp(CaminhoDasFitas.CORES_DO_DOMINIO[dominio], 0.35 if acesa else 0.55)


func _fechar_linha() -> void:
	_coluna = 0
	_y -= PASSO


func fechar_estante() -> void:
	if _coluna != 0:
		_fechar_linha()
	_tabuas.caixa(Vector3(-2.1, _y - 0.1, -0.5), Vector3(8.6, 0.16, 2.4), Color(0.5, 0.33, 0.19))
	for x: float in [-6.42, 2.2]:
		_tabuas.caixa(Vector3(x, (TOPO + _y) * 0.5, -0.5), Vector3(0.14, TOPO - _y + 0.4, 2.4), Color(0.42, 0.27, 0.16))
	var no := MeshInstance3D.new()
	no.mesh = _tabuas.construir(Materiais.cenario())
	_rolo.add_child(no)
	rolagem_maxima = maxf(-2.3 - _y, 0.0)


func _por_malha(pai: Node3D, qual: String, material: Material) -> MeshInstance3D:
	if not _malhas.has(qual):
		var m := MalhaLowPoly.new()
		match qual:
			"caixa":
				m.caixa(Vector3.ZERO, FITA, PLASTICO)
				m.caixa(Vector3(0, FITA.y * 0.5, 0.1), Vector3(FITA.x - 0.3, 0.02, 0.9), PLASTICO.lightened(0.08))
				m.caixa(Vector3(FITA.x * 0.5 - 0.09, 0, FITA.z * 0.5), Vector3(0.08, FITA.y - 0.12, 0.03), PLASTICO.lightened(0.14))
			"etiqueta":
				m.caixa(Vector3(0.05, 0, FITA.z * 0.5), Vector3(FITA.x - 0.3, FITA.y - 0.08, 0.02), Color.WHITE)
			"friso":
				# Domínio: duas ripas de metal em cima e embaixo da etiqueta.
				for y: float in [-1.0, 1.0]:
					m.caixa(Vector3(0.05, y * (FITA.y * 0.5 - 0.03), FITA.z * 0.5 + 0.02), Vector3(FITA.x - 0.2, 0.05, 0.03), Color.WHITE)
			"faixa":
				m.caixa(Vector3(-FITA.x * 0.5 + 0.23, 0, FITA.z * 0.5 + 0.01), Vector3(0.2, FITA.y - 0.08, 0.02), Color.WHITE)
		_malhas[qual] = m.construir(Materiais.cenario())
	var no := MeshInstance3D.new()
	no.mesh = _malhas[qual]
	no.material_override = material
	pai.add_child(no)
	return no


## Cor sem luz: o contraste do texto por cima é sempre o mesmo.
func _chapado(cor: Color) -> StandardMaterial3D:
	if not _materiais.has(cor):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = cor
		_materiais[cor] = m
	return _materiais[cor]


# --- Tela -------------------------------------------------------------------------------------------------
func _na_tela(centro: Vector3, tamanho: Vector2) -> Rect2:
	var a := deg_to_rad(INCLINACAO)
	var meio := Vector2(640.0 + centro.x * PIXELS, 360.0 - (centro.y * cos(a) - centro.z * sin(a)) * PIXELS)
	return Rect2(meio - tamanho * PIXELS * 0.5, tamanho * PIXELS)


## Lombada da fita na tela com a rolagem em zero (a lista soma a rolagem).
func retangulo(i: int) -> Rect2:
	return _na_tela(Vector3(_fitas[i]["x"], _fitas[i]["y"], FITA.z * 0.5), Vector2(FITA.x, FITA.y))


func deslocamento_da_fita(i: int) -> Vector2:
	var no: Node3D = _fitas[i]["no"]
	return Vector2((no.position.x - float(_fitas[i]["x"])) * PIXELS, no.position.z * sin(deg_to_rad(INCLINACAO)) * PIXELS)


func rolagem_em_pixels() -> float:
	return rolagem * cos(deg_to_rad(INCLINACAO)) * PIXELS


## Traz a fita para dentro da janela (rola só o necessário).
func mostrar(i: int, na_hora := false) -> void:
	var r := retangulo(i)
	var px := alvo_da_rolagem * cos(deg_to_rad(INCLINACAO)) * PIXELS
	if r.position.y - px < 74.0:
		px = r.position.y - 74.0
	elif r.end.y - px > JANELA.end.y - 34.0:
		px = r.end.y - JANELA.end.y + 34.0
	rolar_para(px / (cos(deg_to_rad(INCLINACAO)) * PIXELS))
	if na_hora:
		rolagem = alvo_da_rolagem
		_rolo.position.y = rolagem


## Fita nova: fica escondida lá em cima até cair no lugar dela.
func guardar_no_alto(i: int) -> void:
	(_fitas[i]["no"] as Node3D).position.y = float(_fitas[i]["y"]) + 6.0


func derrubar(i: int, pronto: Callable) -> void:
	var no: Node3D = _fitas[i]["no"]
	var t := no.create_tween()
	t.tween_property(no, "position:y", float(_fitas[i]["y"]), 0.1 if Configuracoes.reduzir_efeitos else 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.05 if Configuracoes.reduzir_efeitos else 0.25)
	t.tween_callback(pronto)


func rolar_para(valor: float) -> void:
	alvo_da_rolagem = clampf(valor, 0.0, rolagem_maxima)


func escolher(i: int) -> void:
	if i == _escolhida:
		return
	_mover_fita(_escolhida, false)
	_escolhida = i
	_mover_fita(i, true)


func _mover_fita(i: int, para_fora: bool) -> void:
	if i < 0 or i >= _fitas.size():
		return
	var fita := _fitas[i]
	var no: Node3D = fita["no"]
	if fita["etiqueta"]:
		(fita["etiqueta"] as MeshInstance3D).material_override = _chapado(cor_da_etiqueta(int(fita["dominio"]), para_fora))
	if fita.has("tween"):
		(fita["tween"] as Tween).kill()
	var x: float = fita["x"]
	var t := no.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fita["tween"] = t
	t.tween_property(no, "position:x", x + 0.24 if para_fora else x, 0.18)
	t.tween_property(no, "position:z", 0.62 if para_fora else 0.0, 0.18)


func _process(delta: float) -> void:
	if not is_equal_approx(rolagem, alvo_da_rolagem):
		rolagem = lerpf(rolagem, alvo_da_rolagem, 1.0 - exp(-16.0 * delta))
		if absf(rolagem - alvo_da_rolagem) < 0.002:
			rolagem = alvo_da_rolagem
		_rolo.position.y = rolagem


# --- Filmadora ------------------------------------------------------------------------------------------------
## A fita entra na filmadora e a câmera chega na telinha. Chama `pronto` no fim; aí o 3D da estante
## para de desenhar (só a telinha fica viva).
func aproximar(i: int, pronto: Callable) -> void:
	_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if _tween:
		_tween.kill()
	_soltar_fita_voando()
	var rapido := Configuracoes.reduzir_efeitos
	_tween = create_tween()
	if not rapido:
		_fita_voando = (_fitas[i]["no"] as Node3D).duplicate()
		_vista.add_child(_fita_voando)
		_fita_voando.global_position = (_fitas[i]["no"] as Node3D).global_position + Vector3(0, 0, 1.0)
		var destino := LUGAR_DA_FILMADORA + Vector3(0.95, -0.1, 0.3)
		_tween.set_parallel(true)
		_tween.tween_property(_fita_voando, "global_position", destino, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_property(_fita_voando, "scale", Vector3.ONE * 0.16, 0.28).set_ease(Tween.EASE_IN)
		_tween.chain().tween_callback(_soltar_fita_voando)
		_tween.set_parallel(false)
	_tween.tween_method(_por_camera, perto, 1.0, 0.05 if rapido else 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	# Dois quadros parada antes de congelar a imagem.
	_tween.tween_interval(0.05)
	_tween.tween_callback(func() -> void: _vista.render_target_update_mode = SubViewport.UPDATE_DISABLED)
	_tween.tween_callback(pronto)


func afastar() -> void:
	if _tween:
		_tween.kill()
	_soltar_fita_voando()
	_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_tween = create_tween()
	_tween.tween_method(_por_camera, perto, 0.0, 0.05 if Configuracoes.reduzir_efeitos else 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func _soltar_fita_voando() -> void:
	if is_instance_valid(_fita_voando):
		_fita_voando.queue_free()
	_fita_voando = null


## Vista de perto: a telinha no retângulo `retangulo_da_telinha()`, 5× maior, de frente.
func _por_camera(valor: float) -> void:
	perto = valor
	var a := deg_to_rad(lerpf(INCLINACAO, 0.0, valor))
	var centro := Vector3.ZERO.lerp(LUGAR_DA_FILMADORA + Vector3(0, -0.13, 0), valor)
	_camera.size = lerpf(TAMANHO, TAMANHO / APROXIMACAO, valor)
	_camera.position = centro + Vector3(0, sin(a), cos(a)) * 20.0
	_camera.rotation = Vector3(-a, 0, 0)
	_camera.far = 60.0


static func retangulo_da_telinha() -> Rect2:
	var t := TELINHA * PIXELS * APROXIMACAO
	return Rect2(Vector2(640, 360.0 - 0.13 * PIXELS * APROXIMACAO) - t * 0.5, t)
