class_name TelaDaMochila
extends Control
## A mochila do skatista aberta no chão, vista de cima (tecla I / L3): cada melhoria, poder e fusão da
## corrida é um OBJETO 3D largado em volta dela, na ordem em que foi pego. Escolher um levanta o
## objeto e abre a ficha de papelão (agora, próximo nível, marco e dica de fusão). À direita, o
## skatista com as peças e os atributos que importam, com quanto subiram desde o começo da corrida.
##
## Pausa o jogo. O 3D só existe enquanto ela está aberta.
## Câmera ortográfica: 100 pixels da base 1280×720 por metro, com a origem no meio da tela.

const PIXELS := 100.0
const INCLINACAO := 58.0
const COLUNAS := 10
const LINHAS := 5
const CELULA := Vector2(84, 87)
const CANTO := Vector2(22, 56)
## Células do meio, onde fica a mochila.
const CELULAS_DA_MOCHILA := [Vector2i(4, 1), Vector2i(5, 1), Vector2i(4, 2), Vector2i(5, 2)]
const FICHA := Rect2(20, 502, 846, 208)
const LUGAR_DO_SKATISTA := Rect2(884, 14, 380, 420)
const LUGAR_DOS_ATRIBUTOS := Rect2(902, 436, 350, 216)
const GIZ := Color(0.94, 0.93, 0.86)
const TINTA := Color("1c130a")
## [atributo, nome na tela].
const ATRIBUTOS := [["mult_dano", "DANO"], ["chance_critico", "CRÍTICO"], ["raio_impacto_mult", "ÁREA"], ["velocidade_maxima", "VELOCIDADE"],
	["vida_maxima", "VIDA"], ["reducao_dano", "DEFESA"], ["derrapadas", "DERRAPADAS"]]

var jogador: Jogador
## Ids na ordem em que foram pegos (a mesma dos objetos e botões).
var itens: Array[String] = []
var botoes: Array[Button] = []
var escolhido := -1
## Todo texto da ficha: [Label, espaço] (o teste confere se cabe).
var textos: Array[Array] = []

var _raiz: Control
var _mundo: Node3D
var _objetos: Array[Node3D] = []
var _boneco: BonecoNoSkate
var _ficha: Control
var _tempo := 0.0


func _init() -> void:
	name = "TelaDaMochila"
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()


# --- Contas (sem desenho) ----------------------------------------------------------------------------
## Centro de cada lugar na tela, do mais perto da mochila para o mais longe. Fixos: o primeiro item
## pego fica sempre no mesmo canto. Cabem todas as melhorias que existem.
static func lugares() -> Array[Vector2]:
	var meio := CANTO + CELULA * Vector2(5.0, 2.0)
	var lista: Array[Vector2] = []
	for j in LINHAS:
		for i in COLUNAS:
			if not Vector2i(i, j) in CELULAS_DA_MOCHILA:
				lista.append(CANTO + CELULA * Vector2(i + 0.5, j + 0.5))
	lista.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		var da := snappedf(a.distance_to(meio), 0.1)
		var db := snappedf(b.distance_to(meio), 0.1)
		return a.x < b.x if da == db and a.y == b.y else (a.y < b.y if da == db else da < db))
	return lista


## Efeito somado de uma melhoria no nível dado.
static func efeito_no_nivel(m: DadosDaMelhoria, nivel: int) -> String:
	var partes := PackedStringArray()
	for chave: String in m.efeitos:
		partes.append("%s %s" % [FuncoesAuxiliares.formatar_atributo(chave, float(m.efeitos[chave]) * nivel), String(Constantes.NOMES_ATRIBUTOS.get(chave, chave)).to_lower()])
	var texto := ", ".join(partes)
	if texto != "":
		texto += "."
	if m.habilidade != "":
		var h := HabilidadesEspeciais.descrever(m.habilidade, nivel).trim_prefix("FUSÃO: ")
		texto += (" " if texto != "" else "") + h.left(1).to_upper() + h.substr(1)
	return texto


## O que falta para as fusões desta melhoria. Só fala de fusão com pelo menos uma metade já pega.
static func dica_de_fusao(id: String) -> String:
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		if not id in m.evolucao_de or Corrida.nivel_da_melhoria(id) == 0 or Corrida.nivel_da_melhoria(m.id) > 0:
			continue
		var faltam := PackedStringArray()
		for parte in m.evolucao_de:
			var dados := BancoDeDados.melhoria(StringName(parte))
			if Corrida.nivel_da_melhoria(parte) < dados.nivel_maximo:
				faltam.append(dados.nome)
		if faltam.is_empty():
			return "%s já pode sair na próxima carta!" % m.nome
		return "Falta %s no máximo para liberar %s." % [" e ".join(faltam), m.nome]
	return ""


## Atributos somados: [nome, valor, quanto subiu desde o começo da corrida ("" = nada)].
func atributos_da_corrida() -> Array[Array]:
	var dados := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	var base := AtributosDoJogador.calcular(dados, ConstrutorDeSkate.pecas_equipadas(), {}, true, {}, 1)
	var agora := jogador.atributos if jogador and jogador.atributos else AtributosDoJogador.calcular(dados, ConstrutorDeSkate.pecas_equipadas(), Corrida.melhorias, true, Corrida.bonus_da_corrida, Corrida.nivel)
	var lista: Array[Array] = []
	for par: Array in ATRIBUTOS:
		var de := 0.0
		var ate := 0.0
		var formato := "%d%%"
		if par[0] == "derrapadas":
			formato = "%d"
			de = BancoDeDados.balanceamento().derrapada_cargas
			ate = de + Corrida.nivel_da_melhoria("roda_reserva")
		else:
			de = float(base.get(par[0]))
			ate = float(agora.get(par[0]))
			if par[0] == "vida_maxima":
				formato = "%d"
			else:
				de *= 100.0
				ate *= 100.0
		var subiu := roundi(ate) - roundi(de)
		lista.append([par[1], formato % roundi(ate), ("%+d" % subiu + ("%" if formato != "%d" else "")) if subiu != 0 else ""])
	return lista


# --- Abrir e fechar ------------------------------------------------------------------------------------
func abrir() -> void:
	if visible:
		return
	itens.clear()
	for id in Corrida.melhorias:
		if BancoDeDados.melhoria(StringName(id)) and Corrida.nivel_da_melhoria(id) > 0:
			itens.append(String(id))
	visible = true
	get_tree().paused = true
	Eventos.pausa_alterada.emit(true)
	Eventos.hud_coberto.emit(true)
	Audio.tocar("mochila_abre", -3.0)
	_montar()


func fechar() -> void:
	if not visible:
		return
	visible = false
	_raiz.queue_free()
	_raiz = null
	_boneco = null
	_objetos.clear()
	botoes.clear()
	textos.clear()
	escolhido = -1
	get_tree().paused = false
	Eventos.hud_coberto.emit(false)
	Eventos.pausa_alterada.emit(false)
	Audio.tocar("mochila_fecha", -5.0)


func _input(evento: InputEvent) -> void:
	if visible and (evento.is_action_pressed("mochila") or evento.is_action_pressed("pausar") or evento.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		fechar()


# --- Montagem ---------------------------------------------------------------------------------------------
func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_raiz)
	_mundo = _criar_vista(Rect2(0, 0, 1280, 720), false)
	_montar_camera_de_cima(_mundo)
	_montar_chao(_mundo)
	_montar_mochila(_mundo)
	_montar_skatista()
	var construtor := PecasDasMelhorias.new(_boneco.rig, null, _boneco.skate_modelo)
	var pontos := lugares()
	for i in itens.size():
		_por_objeto(construtor, i, pontos[i % pontos.size()])
	var titulo := TemaDaInterface.titulo_pixo("MEUS ITENS", 38, Constantes.COR_VERDE_SPRAY)
	titulo.position = Vector2(30, 8)
	titulo.rotation = deg_to_rad(-1.5)
	_raiz.add_child(titulo)
	_escrever_atributos()
	var fechar_botao := TemaDaInterface.botao("FECHAR", fechar, 18)
	fechar_botao.name = "Fechar"
	_raiz.add_child(fechar_botao)
	fechar_botao.position = Vector2(1130, 660)
	var tecla := TemaDaInterface.tecla("mochila", 34)
	tecla.position = Vector2(1086, 667)
	_raiz.add_child(tecla)
	if itens.is_empty():
		_montar_vazia()
		fechar_botao.grab_focus()
	else:
		_ficha = Control.new()
		_ficha.position = FICHA.position
		_ficha.size = FICHA.size
		_ficha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_raiz.add_child(_ficha)
		escolher(0)
		botoes[0].grab_focus()
	if not Configuracoes.reduzir_efeitos:
		_raiz.modulate.a = 0.0
		_raiz.create_tween().tween_property(_raiz, "modulate:a", 1.0, 0.12)


## Uma janela 3D em baixa resolução, com luz de poste. Devolve a raiz do mundo dela.
func _criar_vista(r: Rect2, transparente: bool) -> Node3D:
	var quadro := SubViewportContainer.new()
	quadro.stretch = true
	quadro.stretch_shrink = 2
	quadro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	quadro.position = r.position
	quadro.size = r.size
	quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(quadro)
	var vista := SubViewport.new()
	vista.own_world_3d = true
	vista.transparent_bg = transparente
	vista.msaa_3d = Viewport.MSAA_DISABLED
	quadro.add_child(vista)
	var mundo := Node3D.new()
	vista.add_child(mundo)
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0) if transparente else Color(0.08, 0.07, 0.1)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.57, 0.75)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	ambiente.environment = env
	mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.light_color = Color(1.0, 0.86, 0.66)
	luz.light_energy = 1.0
	luz.rotation_degrees = Vector3(-52, -38, 0)
	luz.shadow_enabled = true
	luz.directional_shadow_max_distance = 40.0
	mundo.add_child(luz)
	return mundo


static func _montar_camera_de_cima(mundo: Node3D) -> void:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 720.0 / PIXELS
	camera.far = 40.0
	var a := deg_to_rad(INCLINACAO)
	camera.rotation.x = -a
	camera.position = Vector3(0, sin(a), cos(a)) * 15.0
	mundo.add_child(camera)
	camera.make_current()


## Ponto do chão que aparece neste pixel da tela.
static func no_chao(tela: Vector2) -> Vector3:
	return Vector3((tela.x - 640.0) / PIXELS, 0, (tela.y - 360.0) / PIXELS / sin(deg_to_rad(INCLINACAO)))


## Calçada de placas de concreto, com meio-fio, trinca, chiclete e folha.
func _montar_chao(mundo: Node3D) -> void:
	var m := MalhaLowPoly.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var concreto := Color(0.34, 0.33, 0.36)
	m.caixa(Vector3(0, -0.3, 0), Vector3(16, 0.4, 12), concreto.darkened(0.45))
	for j in 5:
		for i in 7:
			var c := Vector3(-6.6 + i * 2.2, -0.05, -4.4 + j * 2.2)
			m.caixa(c, Vector3(2.14, 0.1, 2.14), concreto.lightened(rng.randf_range(-0.0, 0.06)), Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
	for k in 34:
		var p := Vector3(rng.randf_range(-6.3, 6.3), 0.012, rng.randf_range(-4.2, 4.2))
		if k < 14:
			m.cilindro(p, rng.randf_range(0.03, 0.07), 0.008, 6, concreto.darkened(0.35))
		elif k < 26:
			m.caixa(p, Vector3(rng.randf_range(0.08, 0.3), 0.006, rng.randf_range(0.04, 0.12)), concreto.darkened(rng.randf_range(0.1, 0.25)), Vector3(0, rng.randf_range(0, 180), 0))
		else:
			m.caixa(p, Vector3(0.12, 0.01, 0.06), Color(0.62, 0.38, 0.12).darkened(rng.randf_range(0.0, 0.4)), Vector3(0, rng.randf_range(0, 180), 0))
	var p0 := Vector3(-6.4, 0.012, 1.6)
	for k in 9:
		var p1 := p0 + Vector3(0.55, 0, rng.randf_range(-0.3, 0.26))
		m.viga(p0, p1, Vector2(0.035, 0.01), concreto.darkened(0.6))
		p0 = p1
	mundo.add_child(m.instancia(Materiais.cenario()))


## A mochila deitada, aberta: a tampa jogada para trás, o zíper e o vão escuro com o forro.
func _montar_mochila(mundo: Node3D) -> void:
	var m := MalhaLowPoly.new()
	var pano := Color(0.2, 0.32, 0.24)
	var forro := Color(0.07, 0.06, 0.08)
	# Corpo com cantos cortados, bolso da frente e tampa dobrada.
	m.caixa(Vector3(0, 0.15, 0.1), Vector3(1.36, 0.3, 1.12), pano)
	m.caixa(Vector3(0, 0.15, 0.1), Vector3(1.2, 0.3, 1.28), pano.darkened(0.08))
	m.caixa(Vector3(0, 0.302, 0.0), Vector3(1.1, 0.02, 0.8), forro)
	m.caixa(Vector3(0, 0.306, -0.02), Vector3(0.96, 0.02, 0.6), forro.darkened(0.6))
	m.caixa(Vector3(0, 0.1, -0.86), Vector3(1.2, 0.07, 0.66), pano.lightened(0.1), Vector3(-9, 0, 0))
	m.caixa(Vector3(0, 0.17, 0.72), Vector3(0.94, 0.24, 0.26), pano.lightened(0.06))
	m.caixa(Vector3(0, 0.3, 0.72), Vector3(0.8, 0.02, 0.03), OURO_DO_ZIPER)
	# Dentes do zíper em volta da boca.
	for i in 15:
		var x := lerpf(-0.56, 0.56, i / 14.0)
		for z: float in [-0.42, 0.42]:
			m.caixa(Vector3(x, 0.32, z), Vector3(0.045, 0.02, 0.05), OURO_DO_ZIPER)
	for i in 9:
		var z := lerpf(-0.34, 0.34, i / 8.0)
		for x: float in [-0.57, 0.57]:
			m.caixa(Vector3(x, 0.32, z), Vector3(0.05, 0.02, 0.045), OURO_DO_ZIPER)
	# Alças largadas no chão, remendo com fita e bóton.
	for lado: float in [-1.0, 1.0]:
		var p := [Vector3(0.5 * lado, 0.05, -0.55), Vector3(0.86 * lado, 0.04, -0.4), Vector3(0.93 * lado, 0.04, 0.1), Vector3(0.78 * lado, 0.04, 0.52), Vector3(0.6 * lado, 0.05, 0.6)]
		for i in 4:
			m.viga(p[i], p[i + 1], Vector2(0.13, 0.04), pano.darkened(0.25))
	m.caixa(Vector3(-0.3, 0.142, -0.9), Vector3(0.36, 0.02, 0.14), Color(0.62, 0.64, 0.68), Vector3(-9, 24, 0))
	m.cilindro(Vector3(0.32, 0.13, -0.86), 0.12, 0.03, 10, Constantes.COR_VERMELHO)
	m.cilindro(Vector3(0.32, 0.16, -0.86), 0.07, 0.01, 6, Constantes.COR_PAPEL)
	var no := m.instancia(Materiais.cenario())
	no.name = "Mochila"
	no.position = no_chao(CANTO + CELULA * Vector2(5.0, 2.08))
	no.scale = Vector3.ONE * 0.84
	no.rotation.y = 0.05
	mundo.add_child(no)


const OURO_DO_ZIPER := Color(0.85, 0.7, 0.35)


func _montar_vazia() -> void:
	var lata := ModeloDeLatinha.criar(1.5)
	lata.position = no_chao(CANTO + CELULA * Vector2(5.0, 4.2)) + Vector3(0, 0.12, 0)
	lata.rotation_degrees = Vector3(0, 35, 82)
	lata.scale *= Vector3(1.0, 0.72, 0.6)
	_mundo.add_child(lata)
	var frase := TemaDaInterface.rotulo_marcador("por enquanto, só ar", 30, GIZ, 6)
	frase.name = "Vazia"
	frase.position = Vector2(300, 512)
	frase.rotation = deg_to_rad(-3.0)
	_raiz.add_child(frase)


func _por_objeto(construtor: PecasDasMelhorias, i: int, tela: Vector2) -> void:
	var id := itens[i]
	var m := BancoDeDados.melhoria(StringName(id))
	var nivel := Corrida.nivel_da_melhoria(id)
	var cheio := float(nivel) / maxi(m.nivel_maximo, 1)
	var suporte := Node3D.new()
	suporte.name = "Item%d" % i
	suporte.position = no_chao(tela + Vector2(0, 14))
	_mundo.add_child(suporte)
	# Mancha embaixo: quanto mais usado, mais sujo.
	var mancha := MalhaLowPoly.new()
	mancha.cilindro(Vector3(0.05, 0.004, 0.03), 0.2 + 0.16 * cheio, 0.006, 9, Color(0.25, 0.24, 0.26))
	suporte.add_child(mancha.instancia(Materiais.cenario()))
	var objeto := construtor.objeto(id, nivel)
	objeto.scale = Vector3.ONE * (0.54 + 0.15 * cheio)
	objeto.rotation.y = deg_to_rad(float(hash(id) % 50) - 25.0)
	objeto.set_meta("escala", objeto.scale.x)
	objeto.set_meta("giro", objeto.rotation.y)
	for malha: MeshInstance3D in objeto.find_children("*", "MeshInstance3D", true, false):
		if malha.material_override is ShaderMaterial:
			malha.set_instance_shader_parameter("tinta", Color.WHITE.lerp(Color(0.6, 0.5, 0.4), 0.45 * cheio))
	suporte.add_child(objeto)
	_objetos.append(objeto)
	var b := Button.new()
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	b.position = tela - CELULA * 0.5
	b.size = CELULA
	b.tooltip_text = ""
	b.focus_entered.connect(escolher.bind(i))
	b.mouse_entered.connect(b.grab_focus)
	_raiz.add_child(b)
	botoes.append(b)


## O skatista de pé no shape, com tudo o que pegou pendurado nele.
func _montar_skatista() -> void:
	var mundo := _criar_vista(LUGAR_DO_SKATISTA, true)
	var camera := Camera3D.new()
	camera.fov = 30.0
	camera.position = Vector3(0, 1.32, 5.0)
	camera.rotation_degrees.x = -4.0
	mundo.add_child(camera)
	camera.make_current()
	var dados := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	_boneco = BonecoNoSkate.new()
	mundo.add_child(_boneco)
	_boneco.montar(dados.aparencia_completa(), dados.ajuste_postura, ConstrutorDeSkate.pecas_equipadas())
	_boneco.giro_corpo.rotation.y = 0.0
	var pose := _boneco.pose_base()
	_boneco.pes_no_shape(pose, 0.93)
	_boneco.rig.rotation.y = _boneco.rot_raiz
	_boneco.rig.aplicar_imediato(pose)
	var no_skate := Node3D.new()
	no_skate.position = Vector3(0, -BonecoNoSkate.ALTURA_PIVO, 0)
	_boneco.pivo_skate.add_child(no_skate)
	var construtor := PecasDasMelhorias.new(_boneco.rig, no_skate, _boneco.skate_modelo)
	for id in itens:
		construtor.construir(id, Corrida.nivel_da_melhoria(id))
	var nome := TemaDaInterface.rotulo_pixo(dados.nome.to_upper(), 30, GIZ, 8)
	nome.position = Vector2(LUGAR_DO_SKATISTA.position.x + 8, 16)
	_raiz.add_child(nome)


## Atributos riscados com giz na calçada.
func _escrever_atributos() -> void:
	var lista := atributos_da_corrida()
	var passo := LUGAR_DOS_ATRIBUTOS.size.y / lista.size()
	for i in lista.size():
		var y := LUGAR_DOS_ATRIBUTOS.position.y + passo * i
		for par: Array in [[lista[i][0], 0.0, 18, GIZ, false], [lista[i][1], 168.0, 24, Color.WHITE, true], [lista[i][2], 262.0, 20, Constantes.COR_VERDE_ACIDO, true]]:
			var r := TemaDaInterface.rotulo(par[0], par[2], par[3], par[4], 6) if par[4] else TemaDaInterface.rotulo_marcador(par[0], par[2], par[3], 6)
			r.position = Vector2(LUGAR_DOS_ATRIBUTOS.position.x + float(par[1]), y)
			r.size.y = passo
			r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_raiz.add_child(r)


# --- Ficha ---------------------------------------------------------------------------------------------------
func escolher(i: int) -> void:
	if i == escolhido or i < 0 or i >= itens.size():
		return
	var anterior := escolhido
	escolhido = i
	_tempo = 0.0
	if anterior >= 0:
		_mover_objeto(anterior, false)
		Audio.tocar("selecionar", -12.0)
	_mover_objeto(i, true)
	_escrever_ficha()


func _mover_objeto(i: int, para_cima: bool) -> void:
	var o := _objetos[i]
	if o.has_meta("tween") and is_instance_valid(o.get_meta("tween")):
		(o.get_meta("tween") as Tween).kill()
	var t := o.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	o.set_meta("tween", t)
	var escala: float = o.get_meta("escala")
	t.tween_property(o, "position:y", 0.7 if para_cima else 0.0, 0.18)
	t.tween_property(o, "scale", Vector3.ONE * (0.95 if para_cima else escala), 0.18)
	if not para_cima:
		t.tween_property(o, "rotation:y", float(o.get_meta("giro")), 0.18)


func _escrever(texto: String, lugar: Rect2, fonte: Font, maximo: int, minimo: int, cor := TINTA, linhas := 1, centro := false) -> void:
	var r := TemaDaInterface.rotulo_com_fonte("", fonte, maximo, cor, 0)
	r.position = lugar.position
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_constant_override("line_spacing", -2)
	if linhas > 1:
		r.autowrap_mode = TextServer.AUTOWRAP_WORD
	if centro:
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.size = lugar.size
	r.text = texto
	_ficha.add_child(r)
	r.set_meta("coube", TemaDaInterface.caber(r, lugar.size, maximo, minimo, linhas))
	r.size = lugar.size
	textos.append([r, lugar])


func _escrever_ficha() -> void:
	for filho in _ficha.get_children():
		_ficha.remove_child(filho)
		filho.queue_free()
	textos.clear()
	var m := BancoDeDados.melhoria(StringName(itens[escolhido]))
	var nivel := Corrida.nivel_da_melhoria(m.id)
	var papel := Panel.new()
	papel.add_theme_stylebox_override("panel", Sucata3D.estilo(Sucata3D.Peca.CARTA_COMUM, "normal", 3))
	papel.size = FICHA.size
	papel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ficha.add_child(papel)
	var pixo := TemaDaInterface.fonte_pixo()
	var marcador := TemaDaInterface.fonte_marcador()
	var titulo := TemaDaInterface.fonte_titulo()
	var icone := TemaDaInterface.icone_de_melhoria(m, 64)
	icone.position = Vector2(30, 16)
	icone.size = Vector2(64, 64)
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ficha.add_child(icone)
	_escrever(m.nome, Rect2(102, 12, 178, 46), pixo, 24, 13, TINTA, 2)
	_escrever("%s · NÍVEL %d DE %d" % [CartaDeMelhoria.NOMES[CartaDeMelhoria.tipo_da(m)], nivel, maxi(m.nivel_maximo, nivel)], Rect2(102, 58, 178, 24), titulo, 17, 11, Color("5a1c08"))
	_escrever(m.descricao, Rect2(30, 88, 250, 104), marcador, 16, 11, TINTA, 6)
	var no_talo := nivel >= m.nivel_maximo
	_escrever("AGORA", Rect2(302, 10, 246, 28), titulo, 20, 16, Color("5a1c08"))
	_escrever(efeito_no_nivel(m, nivel), Rect2(302, 38, 246, 88), marcador, 16, 11, TINTA, 6)
	_escrever("NO TALO" if no_talo else "NÍVEL %d" % (nivel + 1), Rect2(570, 10, 252, 28), titulo, 20, 16, Color("5a1c08"))
	_escrever("Não tem mais pra onde subir." if no_talo else efeito_no_nivel(m, nivel + 1), Rect2(570, 38, 252, 88), marcador, 16, 11, TINTA, 6)
	var marco := m.proximo_marco(nivel)
	if not marco.is_empty():
		_escrever("NÍVEL %d MUDA: %s" % [marco["nivel"], marco["texto"]], Rect2(302, 130, 520, 26), marcador, 17, 11, Color("7a1206"))
	var dica := dica_de_fusao(itens[escolhido])
	if dica != "":
		_escrever(dica, Rect2(302, 156, 470, 40), marcador, 17, 11, Color("35186b"), 2)


func _process(delta: float) -> void:
	if not visible or _raiz == null:
		return
	_tempo += delta
	if escolhido >= 0:
		_objetos[escolhido].rotation.y += delta * 1.8
	if _boneco:
		_boneco.rotation.y = -0.9 + sin(Time.get_ticks_msec() * 0.0005) * 0.7
