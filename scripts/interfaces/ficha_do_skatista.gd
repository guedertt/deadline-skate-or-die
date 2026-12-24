class_name FichaDoSkatista
extends Control
## Ficha do skatista na seleção: um TAPUME 3D com a folha pregada e um objeto dele pendurado no prego.
## Uma cor só (a do skatista); o resto é madeira, preto e papel. De cima para baixo: apelido, uma frase,
## três ícones com até cinco palavras (sempre, golpe ou manobra, poder) e os cinco atributos em parafusos.
## Trocar de skatista arranca a folha e a próxima cai no lugar.
## Segurar SHIFT (LT no controle) troca a folha pelos textos completos, números e sequência de teclas.
## Bloqueado: o que falta para liberar, com progresso, e o preço em latinhas.

signal comprar(dados: DadosDoPersonagem)

const TAMANHO := Vector2(376, 580)
const EIXOS := ["VELOCIDADE", "VIDA", "MANOBRAS", "NA MÃO", "SORTE"]
const TINTA := Color("15110e")
const LIMITE_DA_FRASE := 70
const PALAVRAS_DO_RESUMO := 5
const PARAFUSOS := 5
## Distância da média para o atributo ser o forte ou o fraco do skatista.
const DESTAQUE_MINIMO := 0.04
const TROCA := 0.25
## O desenho em 3D passa da folha para os lados e vai até embaixo da tela (é por onde a folha arrancada cai).
const QUADRO := Rect2(-30, -20, 426, 740)
const DISTANCIA_DA_CAMERA := 14.0
const PREGO_DO_OBJETO := Vector3(1.53, 2.68, 0.0)
const MEIO := Vector2(188, 290)

var dados: DadosDoPersonagem
## Todo texto da folha (o teste confere se cabe).
var textos: Array[Label] = []
var botao_comprar: Button

var _vista: SubViewport
var _camera: Camera3D
var _mundo: Node3D
## A folha que está no prego: os textos e o papel em 3D andam juntos.
var _textos: Control
var _papel: Node3D
var _parafusos: Node3D
var _chegada: Tween
var _papel_liso: ShaderMaterial
var _objeto: Node3D
var _simples: Control
var _detalhes: Control
var _tempo := 0.0
var _certeza := false


func _init() -> void:
	custom_minimum_size = TAMANHO
	size = TAMANHO
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_montar_tapume()


static var _liso: ShaderMaterial


static func liberado(d: DadosDoPersonagem) -> bool:
	return Salvamento.personagem_liberado(d.id)


func mostrar(novos: DadosDoPersonagem) -> void:
	dados = novos
	_certeza = false
	botao_comprar = null
	textos.clear()
	_trocar_a_folha()
	_simples = _folha()
	_detalhes = _folha()
	_detalhes.visible = false
	if liberado(dados):
		_escrever_simples()
		_escrever_detalhes()
	else:
		_escrever_bloqueado()
	_pendurar_objeto()


func detalhes_abertos() -> bool:
	return _detalhes != null and _detalhes.visible


func abrir_detalhes(abertos: bool) -> void:
	if dados == null or not liberado(dados) or abertos == _detalhes.visible:
		return
	_detalhes.visible = abertos
	_simples.visible = not abertos
	_parafusos.visible = not abertos
	Audio.tocar("folha", -14.0)


func _folha() -> Control:
	var f := Control.new()
	f.size = TAMANHO
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_textos.add_child(f)
	return f


## Arranca a folha de agora (ela cai girando) e põe outra em branco, que assenta no prego.
func _trocar_a_folha() -> void:
	var animar := _textos != null and is_visible_in_tree() and not Configuracoes.reduzir_efeitos and DisplayServer.get_name() != "headless"
	if _textos:
		if _chegada:
			_chegada.kill()
		var velhos := _textos
		var velha := _papel
		_por_folha(velhos, velha, Vector2.ZERO, 0.0, 1.0)
		if animar:
			velha.position.z = 0.7
			var saida := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			saida.tween_method(func(q: float) -> void: _por_folha(velhos, velha, Vector2(-26.0 * q, 760.0 * q), -0.5 * q, 1.0), 0.0, 1.0, TROCA)
			saida.tween_callback(velhos.queue_free)
			saida.tween_callback(velha.queue_free)
			Audio.tocar("folha", -9.0, 0.08, 1.15)
		else:
			velhos.queue_free()
			velha.queue_free()
	_textos = Control.new()
	_textos.size = TAMANHO
	_textos.pivot_offset = MEIO
	_textos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_textos)
	_papel = Node3D.new()
	_mundo.add_child(_papel)
	_papel.add_child(_folha_de_papel())
	_parafusos = Node3D.new()
	_papel.add_child(_parafusos)
	_por_folha(_textos, _papel, Vector2.ZERO, 0.0, 1.0)
	if animar:
		var nova := _textos
		var folha := _papel
		_por_folha(nova, folha, Vector2(0, -10), -0.07, 1.14)
		# Em branco até a velha sair da frente: dois textos por cima um do outro não se leem.
		nova.modulate.a = 0.0
		_parafusos.visible = false
		var parafusos_novos := _parafusos
		_chegada = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		_chegada.set_parallel()
		_chegada.tween_property(nova, "modulate:a", 1.0, TROCA * 0.3).set_delay(TROCA * 0.7)
		_chegada.tween_callback(func() -> void: parafusos_novos.visible = not detalhes_abertos()).set_delay(TROCA * 0.75)
		_chegada.tween_method(func(q: float) -> void: _por_folha(nova, folha, Vector2(0, -10.0 * (1.0 - q)), -0.07 * (1.0 - q), lerpf(1.14, 1.0, q)), 0.0, 1.0, TROCA)


## Textos e papel no mesmo lugar: `desvio` em pixels da interface, `giro` em radianos.
static func _por_folha(textos_da_folha: Control, papel: Node3D, desvio: Vector2, giro: float, escala: float) -> void:
	if not is_instance_valid(textos_da_folha) or not is_instance_valid(papel):
		return
	var torta := deg_to_rad(0.6)
	textos_da_folha.position = desvio
	textos_da_folha.rotation = torta + giro
	textos_da_folha.scale = Vector2.ONE * escala
	papel.position = Vector3(desvio.x, -desvio.y, papel.position.z * 100.0) / 100.0
	papel.rotation.z = -torta - giro
	papel.scale = Vector3(escala, escala, 1.0)


## Ponto da folha (pixels da interface) no mundo do tapume.
static func _no_mundo(p: Vector2, z := 0.0) -> Vector3:
	return Vector3((p.x - MEIO.x) / 100.0, (MEIO.y - p.y) / 100.0, z)


# --- Tapume em 3D -------------------------------------------------------------------------------------------
func _montar_tapume() -> void:
	_vista = SubViewport.new()
	_vista.own_world_3d = true
	_vista.transparent_bg = true
	_vista.msaa_3d = Viewport.MSAA_4X
	add_child(_vista)
	var quadro := TextureRect.new()
	quadro.texture = _vista.get_texture()
	quadro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	quadro.position = QUADRO.position
	quadro.size = QUADRO.size
	quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(quadro)
	_mundo = Node3D.new()
	_vista.add_child(_mundo)
	# Perspectiva leve (as tábuas mostram a grossura), exata na altura do papel: os textos caem em cima.
	_camera = Camera3D.new()
	_camera.fov = rad_to_deg(2.0 * atan(QUADRO.size.y / 200.0 / DISTANCIA_DA_CAMERA))
	_camera.position = _no_mundo(QUADRO.get_center(), DISTANCIA_DA_CAMERA)
	_mundo.add_child(_camera)
	_camera.make_current()
	_na_resolucao_da_tela()
	get_viewport().size_changed.connect(_na_resolucao_da_tela)
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.58, 0.72)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	ambiente.environment = env
	_mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.light_color = Color(1.0, 0.88, 0.68)
	luz.rotation_degrees = Vector3(-48, -34, 0)
	luz.shadow_enabled = true
	luz.directional_shadow_max_distance = 30.0
	_mundo.add_child(luz)
	var m := MalhaLowPoly.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 5:
		var alto := 5.62 + rng.randf_range(-0.16, 0.1)
		var tom := Madeira3D.MADEIRA.darkened(rng.randf_range(0.0, 0.2))
		var giro := Basis(Vector3.BACK, PI * 0.5 + deg_to_rad(rng.randf_range(-0.5, 0.5)))
		Madeira3D.prancha(m, Transform3D(giro, Vector3(-1.5 + i * 0.75, rng.randf_range(-0.05, 0.05), -0.26 - 0.05 * (i % 2))), Vector3(alto, 0.74, 0.34), tom, rng)
	for y: float in [2.35, -2.5]:
		Madeira3D.prancha(m, Transform3D(Basis.IDENTITY, Vector3(0, y, -0.52)), Vector3(3.95, 0.34, 0.2), Madeira3D.MADEIRA.darkened(0.3), rng)
	for p: Vector2 in [Vector2(-1.52, 2.52), Vector2(-1.55, -2.5)]:
		m.cilindro(Vector3(p.x, p.y, 0.04), 0.06, 0.09, 7, Color(0.62, 0.62, 0.66), Vector3(90, 0, 0))
	m.cilindro(PREGO_DO_OBJETO, 0.045, 0.5, 6, Color(0.6, 0.6, 0.64), Vector3(90, 0, 0))
	_mundo.add_child(m.instancia(_material_liso()))


## O 3D é desenhado na resolução da janela, como o resto da madeira.
func _na_resolucao_da_tela() -> void:
	_vista.size = Vector2i(QUADRO.size * Sucata3D.escala_da_tela())


## O material dos bonecos sem o granulado em quadrados, que de perto parece defeito de textura.
static func _material_liso() -> ShaderMaterial:
	if _liso == null:
		_liso = Materiais.personagem().duplicate() as ShaderMaterial
		_liso.set_shader_parameter("intensidade_grao", 0.0)
	return _liso


func _folha_de_papel() -> MeshInstance3D:
	if _papel_liso == null:
		_papel_liso = ShaderMaterial.new()
		_papel_liso.shader = load("res://recursos/shaders/papel_pregado.gdshader")
		_papel_liso.set_shader_parameter("papel", Constantes.COR_PAPEL)
	_papel_liso.set_shader_parameter("vento", 0.0 if Configuracoes.reduzir_efeitos else 1.0)
	var plano := PlaneMesh.new()
	plano.orientation = PlaneMesh.FACE_Z
	plano.size = Vector2(3.36, 5.3)
	plano.subdivide_width = 14
	plano.subdivide_depth = 22
	plano.material = _papel_liso
	var folha := MeshInstance3D.new()
	folha.mesh = plano
	folha.position = Vector3(0, 0.05, 0)
	return folha


func _pendurar_objeto() -> void:
	if _objeto:
		_objeto.queue_free()
	var m := MalhaLowPoly.new()
	m.viga(Vector3.ZERO, Vector3(0, -0.22, 0), Vector2(0.025, 0.025), Color(0.75, 0.7, 0.55))
	_desenhar_objeto(m, String(dados.id))
	_objeto = m.instancia(_material_liso())
	_objeto.position = PREGO_DO_OBJETO + Vector3(0, 0, 0.42)
	if not liberado(dados):
		var preto := StandardMaterial3D.new()
		preto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		preto.albedo_color = Color(0.05, 0.05, 0.06)
		(_objeto as MeshInstance3D).material_override = preto
	_mundo.add_child(_objeto)


## O objeto de cada um, pendurado com a origem no prego.
static func _desenhar_objeto(m: MalhaLowPoly, id: String) -> void:
	match id:
		"bode":  # chifre
			var p := Vector3(-0.17, -0.27, 0)
			m.viga(Vector3(0, -0.2, 0), p, Vector2(0.03, 0.03), Color(0.75, 0.7, 0.55))
			var a := -90.0
			for i in 8:
				var q := p + Vector3(cos(deg_to_rad(a)), sin(deg_to_rad(a)), 0) * 0.115
				var g := 0.16 - i * 0.018
				m.viga(p, q, Vector2(g, g), Color(0.86, 0.78, 0.6).darkened(0.09 * (i % 2)))
				p = q
				a += 25.0
		"rata":  # ratoeira
			m.caixa(Vector3(0, -0.52, 0), Vector3(0.4, 0.62, 0.06), Color(0.72, 0.52, 0.32))
			m.viga(Vector3(-0.15, -0.5, 0.05), Vector3(0.15, -0.5, 0.05), Vector2(0.045, 0.045), Color(0.75, 0.75, 0.78))
			for x: float in [-0.15, 0.15]:
				m.viga(Vector3(x, -0.5, 0.05), Vector3(x, -0.28, 0.1), Vector2(0.025, 0.025), Color(0.75, 0.75, 0.78))
			m.viga(Vector3(-0.15, -0.28, 0.1), Vector3(0.15, -0.28, 0.1), Vector2(0.025, 0.025), Color(0.75, 0.75, 0.78))
			m.caixa(Vector3(0, -0.7, 0.06), Vector3(0.15, 0.12, 0.08), Color(0.98, 0.8, 0.2), Vector3(0, 0, 12))
		"tijolo":
			m.caixa(Vector3(0, -0.42, 0), Vector3(0.62, 0.34, 0.26), Color(0.7, 0.28, 0.18), Vector3(0, 18, -5))
			for k in 3:
				m.caixa(Vector3(-0.17 + k * 0.17, -0.42, 0.13), Vector3(0.1, 0.16, 0.04), Color(0.3, 0.1, 0.07), Vector3(0, 18, -5))
			m.viga(Vector3(-0.2, -0.24, 0), Vector3(0, -0.02, 0), Vector2(0.025, 0.025), Color(0.75, 0.7, 0.55))
		"fominha":  # pião pendurado pela fieira
			m.viga(Vector3(0, -0.02, 0), Vector3(0, -0.2, 0), Vector2(0.022, 0.022), Color(0.95, 0.92, 0.8))
			m.cilindro(Vector3(0, -0.28, 0), 0.05, 0.1, 8, Color(0.62, 0.42, 0.24))
			m.cilindro(Vector3(0, -0.4, 0), 0.3, 0.13, 10, Color(0.16, 0.42, 0.82), Vector3.ZERO, 0.08)
			m.cilindro(Vector3(0, -0.48, 0), 0.3, 0.08, 10, Color(1.0, 0.8, 0.12))
			m.cilindro(Vector3(0, -0.8, 0), 0.05, 0.32, 10, Color(0.9, 0.25, 0.2), Vector3.ZERO, 0.3)
			m.cilindro(Vector3(0, -0.9, 0), 0.012, 0.11, 6, Color(0.75, 0.77, 0.8), Vector3.ZERO, 0.035)
		"corre":  # bag térmica
			m.caixa(Vector3(0, -0.56, 0), Vector3(0.56, 0.56, 0.36), Color(0.92, 0.3, 0.12), Vector3(0, 20, 0))
			m.caixa(Vector3(0, -0.29, 0), Vector3(0.6, 0.05, 0.4), Color(0.16, 0.14, 0.15), Vector3(0, 20, 0))
			m.caixa(Vector3(0.06, -0.58, 0.18), Vector3(0.34, 0.16, 0.02), Constantes.COR_PAPEL, Vector3(0, 20, 0))
		"marrom":  # palheta de guitarra gasta, no cordão
			var verde := Color(0.35, 0.85, 0.25)
			m.viga(Vector3(0, -0.02, 0), Vector3(0.02, -0.3, 0), Vector2(0.022, 0.022), Color(0.12, 0.11, 0.12))
			for i in 6:  # triângulo de cantos cheios, em faixas que afinam até a ponta
				var y := -0.36 - i * 0.075
				m.caixa(Vector3(0, y, 0), Vector3([0.46, 0.5, 0.44, 0.34, 0.22, 0.1][i], 0.077, 0.05), verde.darkened(0.05 * (i % 2)))
			for g: float in [-42.0, 42.0]:
				m.caixa(Vector3(0, -0.5, 0.03), Vector3(0.26, 0.045, 0.014), Color(0.08, 0.08, 0.09), Vector3(0, 0, g))


func _process(delta: float) -> void:
	_tempo += delta
	if _objeto and is_instance_valid(_objeto):
		_objeto.rotation = Vector3(0, sin(_tempo * 0.9) * 0.35, sin(_tempo * 1.7) * 0.07)


# --- Textos ---------------------------------------------------------------------------------------------------
func _texto(folha: Control, texto: String, lugar: Rect2, fonte: Font, maximo: int, minimo: int, linhas := 1, cor := TINTA) -> Label:
	var r := TemaDaInterface.texto_no_lugar(folha, texto, lugar, fonte, maximo, minimo, linhas, cor)
	textos.append(r)
	return r


## Tarja da cor do skatista com o texto em preto.
func _tarja(folha: Control, texto: String) -> void:
	var cor := dados.cor_destaque if liberado(dados) else Color(0.62, 0.62, 0.6)
	var faixa := Polygon2D.new()
	faixa.polygon = PackedVector2Array([Vector2(30, 48), Vector2(306, 43), Vector2(310, 84), Vector2(122, 87), Vector2(34, 86)])
	faixa.color = cor
	folha.add_child(faixa)
	_texto(folha, texto.to_upper(), Rect2(42, 44, 256, 42), TemaDaInterface.fonte_pixo(), 28, 18).vertical_alignment = VERTICAL_ALIGNMENT_CENTER


## Desenho em duas cores: tinta e a cor do skatista.
func _icone(folha: Control, nome: String, lugar: Vector2, lado: float) -> void:
	var t := TemaDaInterface.icone_pixel(nome, lado)
	t.position = lugar
	t.size = Vector2(lado, lado)
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/duas_cores.gdshader")
	material.set_shader_parameter("cor", dados.cor_destaque)
	t.material = material
	folha.add_child(t)


func _escrever_simples() -> void:
	_tarja(_simples, dados.estilo)
	_texto(_simples, dados.frase, Rect2(34, 92, 256, 62), TemaDaInterface.fonte_marcador(), 19, 14, 3)
	var golpe := dados.movimento_exclusivo() is DadosDoGolpe
	var linhas := [["passiva", "SEMPRE", dados.resumo_passiva], ["movimento", "GOLPE" if golpe else "MANOBRA", dados.resumo_exclusivo], ["poder", "PODER", dados.resumo_poder]]
	for i in 3:
		var y := 156.0 + i * 82.0
		_icone(_simples, "skatista_%s_%s" % [dados.id, linhas[i][0]], Vector2(34, y), 78)
		_texto(_simples, linhas[i][1], Rect2(126, y + 1, 220, 20), TemaDaInterface.fonte_marcador(), 12, 11, 1, Color(TINTA, 0.62))
		_texto(_simples, linhas[i][2], Rect2(126, y + 19, 220, 57), TemaDaInterface.fonte_pixo(), 23, 16, 2).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_escrever_atributos()
	# A tecla e o texto dela na mesma linha, com a margem dos outros lados.
	var tecla := TemaDaInterface.tecla("detalhes", 24)
	tecla.position = Vector2(34, 510)
	_simples.add_child(tecla)
	_texto(_simples, "segure para ver tudo", Rect2(102, 510, 190, 24), TemaDaInterface.fonte_marcador(), 13, 11).vertical_alignment = VERTICAL_ALIGNMENT_CENTER


## Cinco parafusos por atributo. O forte do skatista vai pintado com a cor dele; o fraco, apagado.
func _escrever_atributos() -> void:
	var cheios := parafusos(dados)
	var marcados := destaques(dados)
	var m := MalhaLowPoly.new()
	for i in EIXOS.size():
		var y := 408.0 + i * 19.6
		if i == marcados.x:
			var demao := Polygon2D.new()
			demao.polygon = PackedVector2Array([Vector2(29, y + 1), Vector2(134, y), Vector2(138, y + 18), Vector2(31, y + 19)])
			demao.color = dados.cor_destaque
			_simples.add_child(demao)
		_texto(_simples, EIXOS[i], Rect2(36, y, 96, 19), TemaDaInterface.fonte_marcador(), 13, 10, 1, Color(TINTA, 0.42) if i == marcados.y else TINTA).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var metal := Color(0.8, 0.79, 0.78)
		if i == marcados.x:
			metal = dados.cor_destaque
		elif i == marcados.y:
			metal = Color(0.5, 0.48, 0.47)
		for k in PARAFUSOS:
			_parafuso(m, _no_mundo(Vector2(160.0 + k * 25.0, y + 10.0), 0.05), clampf(cheios[i] - k, 0.0, 1.0), metal, i * 7 + k)
	_parafusos.add_child(m.instancia(_material_liso()))


## Um lugar de parafuso: furo escuro sempre; por cima a cabeça inteira, meia cabeça ou nada.
static func _parafuso(m: MalhaLowPoly, lugar: Vector3, quanto: float, metal: Color, semente: int) -> void:
	const R := 0.082
	m.cilindro(lugar, R * 0.72, 0.012, 8, Color(0.1, 0.07, 0.05), Vector3(90, 0, 0))
	if quanto < 0.25:
		return
	var inteiro := quanto > 0.75
	var de := 0.0 if inteiro else PI * 0.5
	var ate := TAU if inteiro else PI * 1.5
	var gomos := 8 if inteiro else 4
	var alto := 0.075
	for g in gomos:
		var a := lerpf(de, ate, float(g) / gomos)
		var b := lerpf(de, ate, float(g + 1) / gomos)
		var pa := Vector3(cos(a), sin(a), 0) * R
		var pb := Vector3(cos(b), sin(b), 0) * R
		var topo := Vector3(0, 0, alto)
		var brilho := maxf(Vector2(cos((a + b) * 0.5), sin((a + b) * 0.5)).dot(Vector2(-0.6, 0.8)), 0.0)
		m.quad(lugar + pa, lugar + pb, lugar + pb * 0.72 + topo, lugar + pa * 0.72 + topo, metal.darkened(0.25).lerp(Color.WHITE, brilho * 0.45), (pa + pb) * 4.0 + Vector3.BACK * 0.4)
		m.triangulo(lugar + topo, lugar + pa * 0.72 + topo, lugar + pb * 0.72 + topo, metal.lerp(Color.WHITE, brilho * 0.35))
	if inteiro:
		m.caixa(lugar + Vector3(0, 0, alto), Vector3(R * 1.25, 0.022, 0.012), Color(0.14, 0.11, 0.1), Vector3(0, 0, (semente * 47) % 180))
	else:
		m.caixa(lugar + Vector3(-R * 0.02, 0, alto * 0.5), Vector3(0.012, R * 1.8, alto), metal.darkened(0.55))


func _escrever_detalhes() -> void:
	_tarja(_detalhes, dados.estilo)
	var marcador := TemaDaInterface.fonte_marcador()
	var pixo := TemaDaInterface.fonte_pixo()
	_texto(_detalhes, dados.descricao, Rect2(34, 92, 262, 78), marcador, 15, 11, 4)
	_texto(_detalhes, dados.nome_passiva, Rect2(34, 172, 312, 26), pixo, 21, 15)
	_texto(_detalhes, dados.descricao_passiva, Rect2(34, 198, 312, 58), marcador, 15, 11, 3)
	var movimento := dados.movimento_exclusivo()
	_texto(_detalhes, String(movimento.get("nome")) + (" (a pé)" if movimento is DadosDoGolpe else " (no ar)"), Rect2(34, 262, 312, 26), pixo, 21, 13)
	var teclas := TemaDaInterface.teclas_da_sequencia(movimento.get("sequencia"), 28)
	teclas.position = Vector2(34, 290)
	_detalhes.add_child(teclas)
	_texto(_detalhes, resumo_do_movimento(movimento), Rect2(142, 290, 204, 58), marcador, 14, 10, 4)
	var poder := BancoDeDados.melhoria(dados.poder)
	_texto(_detalhes, poder.nome, Rect2(34, 354, 312, 26), pixo, 21, 15)
	_texto(_detalhes, SistemaDePoderes.descrever(poder.habilidade, 1), Rect2(34, 380, 312, 62), marcador, 15, 11, 4)
	var numeros := PackedStringArray()
	for chave: String in dados.atributos:
		numeros.append("%s %s" % [FuncoesAuxiliares.formatar_atributo(chave, float(dados.atributos[chave])), String(Constantes.NOMES_ATRIBUTOS.get(chave, chave)).to_lower()])
	_texto(_detalhes, " · ".join(numeros) if not numeros.is_empty() else "Tudo na média: nenhum bônus, nenhuma fraqueza.", Rect2(34, 450, 312, 76), marcador, 15, 11, 4)


## O que o movimento faz, sem repetir a sequência (que já está em teclas).
static func resumo_do_movimento(movimento: Resource) -> String:
	var texto := String(movimento.get("descricao"))
	if texto.contains(": exclusivo"):
		return texto.substr(texto.find(". ") + 2)
	return texto.substr(texto.find(": ") + 2)


func _escrever_bloqueado() -> void:
	_tarja(_simples, "Como liberar")
	var marcador := TemaDaInterface.fonte_marcador()
	var pixo := TemaDaInterface.fonte_pixo()
	var cadeado := TemaDaInterface.icone("lock_closed", 92, TINTA)
	cadeado.position = Vector2(142, 104)
	cadeado.size = Vector2(92, 92)
	_simples.add_child(cadeado)
	var conquista := BancoDeDados.conquista(dados.conquista) if dados.conquista != &"" else Salvamento.conquista_da_recompensa("personagem", dados.id)
	if conquista:
		_texto(_simples, conquista.nome.to_upper(), Rect2(34, 210, 312, 34), pixo, 26, 16)
		_texto(_simples, conquista.descricao, Rect2(34, 248, 312, 66), marcador, 18, 13, 3)
		var valor := Salvamento.valor_da_conquista(conquista)
		var fundo := ColorRect.new()
		fundo.position = Vector2(34, 326)
		fundo.size = Vector2(308, 16)
		fundo.color = Color(TINTA, 0.18)
		_simples.add_child(fundo)
		var cheio := ColorRect.new()
		cheio.position = fundo.position
		cheio.size = Vector2(308.0 * clampf(valor / maxf(conquista.meta, 1.0), 0.0, 1.0), 16)
		cheio.color = TINTA
		_simples.add_child(cheio)
		_texto(_simples, "%s de %s" % [FuncoesAuxiliares.formatar_numero(int(valor)), FuncoesAuxiliares.formatar_numero(int(conquista.meta))], Rect2(34, 346, 308, 26), marcador, 18, 13)
	if dados.preco > 0:
		var falta := dados.preco - Salvamento.latinhas()
		_texto(_simples, "ou compre:" if falta <= 0 else "ou junte mais %s latinhas:" % FuncoesAuxiliares.formatar_numero(falta), Rect2(34, 400, 312, 26), marcador, 18, 13)
		botao_comprar = TemaDaInterface.botao(FuncoesAuxiliares.formatar_numero(dados.preco), pedir_compra, 24)
		botao_comprar.focus_mode = Control.FOCUS_NONE
		TemaDaInterface.com_latinha(botao_comprar)
		TemaDaInterface.pintar_principal(botao_comprar, falta <= 0)
		botao_comprar.disabled = falta > 0
		botao_comprar.position = Vector2(34, 432)
		_simples.add_child(botao_comprar)


## Dois toques para gastar: o primeiro pergunta no próprio botão.
func pedir_compra() -> void:
	if botao_comprar == null or botao_comprar.disabled:
		Audio.tocar("erro", -4.0)
		return
	if not _certeza:
		_certeza = true
		botao_comprar.text = "GASTAR %s?" % FuncoesAuxiliares.formatar_numero(dados.preco)
		Audio.tocar("clique", -6.0)
		return
	comprar.emit(dados)


## Quantos parafusos cheios (de meio em meio, até 5) em cada atributo: a média do jogo é 3.
static func parafusos(d: DadosDoPersonagem) -> Array[float]:
	var saida: Array[float] = []
	for valor: float in eixos(d):
		saida.append(clampf(snappedf(3.0 + (valor - 0.5) * 4.0, 0.5), 0.5, PARAFUSOS))
	return saida


## (forte, fraco): o que mais passa da média e o que mais fica abaixo dela; -1 quando não tem.
static func destaques(d: DadosDoPersonagem) -> Vector2i:
	var valores := eixos(d)
	var forte := valores.find(valores.max())
	var fraco := valores.find(valores.min())
	return Vector2i(forte if valores[forte] > 0.5 + DESTAQUE_MINIMO else -1, fraco if valores[fraco] < 0.5 - DESTAQUE_MINIMO else -1)


## Cinco eixos (0–1, média 0,5) a partir dos atributos do personagem.
static func eixos(d: DadosDoPersonagem) -> Array:
	var a := d.atributos
	var v := func(chave: String) -> float: return float(a.get(chave, 0.0))
	return [
		clampf(0.5 + v.call("velocidade_maxima") * 2.0 + v.call("aceleracao"), 0.1, 1.0),
		clampf(0.5 + v.call("vida_maxima") / 80.0 + v.call("reducao_dano") * 2.0, 0.1, 1.0),
		clampf(0.5 + v.call("manuseio") * 2.5 + v.call("mult_dano") * 1.5, 0.1, 1.0),
		clampf(0.5 + v.call("dano_a_pe") * 1.2 + v.call("chance_critico") * 2.0, 0.1, 1.0),
		clampf(0.5 + v.call("raio_coleta") * 0.4 + v.call("chance_drop_extra") * 2.0, 0.1, 1.0),
	]
