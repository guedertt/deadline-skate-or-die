class_name CenaDeCutscene
extends Node3D
## As cutscenes da história (o id vem de Cenas.cutscene_atual; a lista está no CatalogoDeCutscenes).
##
## Cada uma acontece no cenário de verdade da fase (a pista é montada inteira, com o céu do lugar)
## com os bonecos dos skatistas e dos zumbis, e mistura três coisas:
##  - planos de câmera com os bonecos andando, acenando, agachando...;
##  - falas em legenda de zine (fita Dymo com o nome de quem fala + papel xerocado);
##  - quadros de página inteira (letras recortadas de revista), como num zine.
##
## Tudo é uma linha do tempo de eventos (tempo em segundos → Callable). ENTER/ESPAÇO/clique pulam
## para a próxima fala; ESC pula a cutscene inteira. No fim chama Cenas.cutscene_terminou()
## — antes, na primeira intro, pergunta se o jogador quer o tutorial.
##
## As posições são escritas no referencial do lugar: origem no ponto inicial da pista, +Z para
## onde o skatista olha ao começar a fase (rumo_inicial), +X para a esquerda dele.

const FAIXA := 74.0
const COR_FALA := Constantes.COR_PAPEL
const SKATISTAS := ["bode", "rata", "tijolo", "corre", "marrom"]
const CORES_DOS_NOMES := {"bode": Color(1.0, 0.82, 0.2), "rata": Color(1.0, 0.45, 0.65), "tijolo": Color(0.95, 0.45, 0.25),
	"corre": Color(0.35, 0.75, 1.0), "marrom": Color(0.7, 0.95, 0.35)}

var id := ""
## Lida pelo SistemaDeClima (acende as luzes da pista).
var pista: ConstrutorDeCenario
var _origem := Transform3D.IDENTITY
var _rumo := 0.0
var _clima: SistemaDeClima
var _camera: Camera3D
var _olhar := Vector3.ZERO
var _tremor := 0.0
var _atores: Dictionary = {}
var _rostos: Dictionary = {}
var _eventos: Array = []
var _paradas: Array[float] = []
var _proximo := 0
var _tempo := 0.0
var _duracao := 1.0
var _terminando := false
var _pergunta_aberta := false

var _interface: Control
var _faixa_cima: ColorRect
var _faixa_baixo: ColorRect
var _fala: PanelContainer
var _fala_cabeca: HBoxContainer
var _fala_texto: Label
var _narracao: PanelContainer
var _narracao_texto: Label
var _quadro: Control
var _clarao: ColorRect


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	id = Cenas.cutscene_atual if Cenas.cutscene_atual != "" else "intro"
	_camera = Camera3D.new()
	_camera.fov = 48.0
	_camera.far = 600.0
	add_child(_camera)
	_camera.make_current()
	_montar_interface()
	match id:
		"pizzaria": _roteiro_pizzaria()
		"metro": _roteiro_metro()
		"glub_park": _roteiro_glub_park()
		"usina": _roteiro_usina()
		"marco_zero": _roteiro_marco_zero()
		"final": _roteiro_final()
		_: _roteiro_intro()
	_eventos.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_paradas.sort()
	_executar_ate(0.0)


func _process(delta: float) -> void:
	if _terminando or _pergunta_aberta:
		_atualizar_camera(delta)
		return
	_tempo += delta
	_executar_ate(_tempo)
	_atualizar_camera(delta)
	if _tempo >= _duracao:
		_terminar()


func _executar_ate(t: float) -> void:
	while _proximo < _eventos.size() and _eventos[_proximo][0] <= t:
		var acao: Callable = _eventos[_proximo][1]
		_proximo += 1
		if acao.is_valid():
			acao.call()


func _atualizar_camera(delta: float) -> void:
	_tremor = move_toward(_tremor, 0.0, delta * 1.5)
	var tremida := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _tremor * 0.12
	if _camera.global_position.distance_to(_olhar) > 0.01:
		_camera.look_at(_olhar + tremida, Vector3.UP)


func _unhandled_input(evento: InputEvent) -> void:
	if _terminando or _pergunta_aberta:
		return
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		_terminar()
	elif evento.is_action_pressed("ui_accept") or evento.is_action_pressed("pular") \
			or (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		avancar()


## Pula para a próxima fala (ou para o fim).
func avancar() -> void:
	for t in _paradas:
		if t > _tempo + 0.05:
			_tempo = t
			_executar_ate(_tempo)
			return
	_terminar()


func _terminar() -> void:
	if _terminando:
		return
	_terminando = true
	_fala.visible = false
	_narracao.visible = false
	if id == "intro" and Cenas.perguntar_tutorial:
		_perguntar_tutorial()
		return
	Cenas.cutscene_terminou()


# --- Lugar, câmera e bonecos -------------------------------------------------------------------------------
## Monta a pista da fase e o céu na hora pedida (0 fim de tarde · 0.55 noite · 2 amanhecer).
func _lugar(id_fase: String, hora: float, clima := "limpo") -> void:
	var fase := BancoDeDados.fase(BancoDeDados.indice_da_fase(id_fase))
	if fase == null:
		return
	AparenciaDeZumbis.lugar = String(fase.id)
	var cena := load(fase.cena_pista) as PackedScene
	if cena:
		pista = cena.instantiate() as ConstrutorDeCenario
		add_child(pista)
		_rumo = pista.rumo_inicial
		_origem = Transform3D(Basis(Vector3.UP, _rumo), Vector3(pista.ponto_inicial.x, 0.0, pista.ponto_inicial.z))
	_clima = SistemaDeClima.new()
	_clima.name = "Ambiente"
	_clima.hora_fixa = hora
	add_child(_clima)
	_clima.configurar(fase, clima)


func _g(local: Vector3) -> Vector3:
	return _origem * local


func _angulo(de: Vector3, para: Vector3) -> float:
	var d := _g(para) - _g(de)
	return atan2(d.x, d.z)


func _ator(chave: String, pos: Vector3, olhando: Vector3, aparencia := {}) -> ModeloHumanoide:
	var dados_aparencia := aparencia
	if dados_aparencia.is_empty():
		var dados := BancoDeDados.personagem(StringName(chave))
		dados_aparencia = dados.aparencia_completa() if dados else ModeloHumanoide.aparencia_padrao()
	var modelo := ModeloHumanoide.criar(dados_aparencia)
	add_child(modelo)
	modelo.global_position = _g(pos)
	modelo.rotation.y = _angulo(pos, olhando)
	modelo.tocar(&"parado", 0.0, randf_range(0.9, 1.1))
	_atores[chave] = modelo
	if aparencia.is_empty():
		_rostos[chave] = RostoExpressivo.prender(modelo)
	return modelo


func _zumbi(chave: String, tipo: String, pos: Vector3, olhando: Vector3, escala := 1.0, variante := 0) -> ModeloHumanoide:
	var dados := BancoDeDados.inimigo(StringName(tipo))
	var modelo := _ator(chave, pos, olhando, AparenciaDeZumbis.gerar(dados, false, variante) if dados else {"pele": Color(0.5, 0.6, 0.45)})
	modelo.scale = Vector3.ONE * escala
	modelo.tocar(&"zumbi_parado", 0.0, randf_range(0.8, 1.1))
	modelo.set_meta("andar", AparenciaDeZumbis.clipe_andar(dados) if dados else &"andar")
	return modelo


## O shape nas costas (preso ao tronco).
func _skate_nas_costas(chave: String) -> void:
	var modelo: ModeloHumanoide = _atores[chave]
	var skate := ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
	modelo.junta("tronco").add_child(skate)
	skate.position = Vector3(0.0, 1.12, -0.24)
	skate.rotation_degrees = Vector3(90, 0, 0)
	skate.scale = Vector3.ONE * 0.9


## Latinha de Glub Cola no chão (devolve o nó para ser pega depois).
func _latinha(pos: Vector3) -> Node3D:
	var lata := ModeloDeLatinha.criar(0.36)
	add_child(lata)
	lata.global_position = _g(pos) + Vector3(0, 0.09, 0)
	lata.rotation_degrees = Vector3(0, 30, 82)
	return lata


# --- Eventos ----------------------------------------------------------------------------------------------
func _em(t: float, acao: Callable) -> void:
	_eventos.append([t, acao])
	_duracao = maxf(_duracao, t)


func _fim(t: float) -> void:
	_duracao = t


## Câmera: vai (ou corta, com duracao 0) para a posição e o alvo (referencial do lugar).
func _cam(t: float, pos: Vector3, alvo: Vector3, duracao := 0.0) -> void:
	_em(t, _mover_camera.bind(_g(pos), _g(alvo), duracao))


func _cam_global(t: float, pos: Vector3, alvo: Vector3, duracao := 0.0) -> void:
	_em(t, _mover_camera.bind(pos, alvo, duracao))


func _mover_camera(pos: Vector3, alvo: Vector3, duracao: float) -> void:
	if duracao <= 0.0:
		_camera.global_position = pos
		_olhar = alvo
		return
	var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_camera, "global_position", pos, duracao)
	tween.tween_property(self, "_olhar", alvo, duracao)


## Fala com o nome de quem fala (ou narração, com quem = "").
func _fala_em(t: float, quem: String, texto: String, duracao := 2.8) -> void:
	_paradas.append(t)
	_em(t, _mostrar_fala.bind(quem, texto))
	_em(t + duracao, _esconder_fala.bind(texto))


func _narra(t: float, texto: String, duracao := 3.0) -> void:
	_fala_em(t, "", texto, duracao)


func _mostrar_fala(quem: String, texto: String) -> void:
	Audio.tocar("folha", -14.0, 0.15)
	if quem == "":
		_fala.visible = false
		_narracao_texto.text = texto
		_narracao.visible = true
		_pop(_narracao)
		return
	_narracao.visible = false
	var nome := quem.to_upper()
	var dados := BancoDeDados.personagem(StringName(quem))
	if dados:
		nome = dados.nome.to_upper()
	for filho in _fala_cabeca.get_children():
		_fala_cabeca.remove_child(filho)
		filho.queue_free()
	_fala_cabeca.add_child(TemaDaInterface.fita_dymo(nome, CORES_DOS_NOMES.get(quem, Constantes.COR_CIANO), 22, -3.0))
	_fala_texto.text = texto
	_fala.visible = true
	_pop(_fala)


func _esconder_fala(texto: String) -> void:
	if _fala_texto.text == texto:
		_fala.visible = false
	if _narracao_texto.text == texto:
		_narracao.visible = false


func _pop(controle: Control) -> void:
	controle.pivot_offset = controle.size * 0.5
	controle.scale = Vector2(0.92, 0.92)
	create_tween().tween_property(controle, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Página inteira de zine (título de letras recortadas + linha escrita à mão).
func _quadro_em(t: float, titulo: String, linha := "", duracao := 3.0) -> void:
	_paradas.append(t)
	_em(t, _mostrar_quadro.bind(titulo, linha))
	_em(t + duracao, _esconder_quadro)


func _mostrar_quadro(titulo: String, linha: String) -> void:
	_esconder_quadro()
	Audio.tocar("folha", -8.0, 0.1)
	_quadro = Control.new()
	_quadro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interface.add_child(_quadro)
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.03, 0.04, 0.9)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quadro.add_child(fundo)
	var folha := FolhaDeZine.folha(Vector2(860, 380), float(titulo.length()) * 0.37, randf_range(-2.4, 2.4))
	_quadro.add_child(folha)
	var coluna := VBoxContainer.new()
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 26)
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.offset_left = 50
	coluna.offset_right = -50
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folha.add_child(coluna)
	var linhas := _quebrar_titulo(titulo)
	var maior := 1
	for l: String in linhas:
		maior = maxi(maior, l.length())
	var tamanho := mini(64, int(740.0 / (1.15 * maior)))
	for l: String in linhas:
		var recortado := FolhaDeZine.titulo_recortado(l, tamanho)
		recortado.alignment = BoxContainer.ALIGNMENT_CENTER
		coluna.add_child(recortado)
	if linha != "":
		var texto := TemaDaInterface.rotulo_marcador(linha, 24, Constantes.COR_PRETO, 0)
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		coluna.add_child(texto)
	folha.scale = Vector2(1.08, 1.08)
	create_tween().tween_property(folha, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Títulos com mais de 13 letras quebram em duas linhas, no espaço mais perto do meio.
static func _quebrar_titulo(titulo: String) -> PackedStringArray:
	if titulo.length() <= 13 or not titulo.contains(" "):
		return PackedStringArray([titulo])
	var meio := titulo.length() / 2
	var melhor := -1
	for i in titulo.length():
		if titulo[i] == " " and (melhor < 0 or absi(i - meio) < absi(melhor - meio)):
			melhor = i
	return PackedStringArray([titulo.substr(0, melhor), titulo.substr(melhor + 1)])


func _esconder_quadro() -> void:
	if _quadro and is_instance_valid(_quadro):
		_quadro.queue_free()
	_quadro = null


func _andar(t: float, chave: String, ate: Vector3, duracao: float, correndo := false) -> void:
	_em(t, _andar_agora.bind(chave, ate, duracao, correndo))


func _andar_agora(chave: String, ate: Vector3, duracao: float, correndo: bool) -> void:
	var modelo: ModeloHumanoide = _atores.get(chave)
	if modelo == null:
		return
	var destino := _g(ate)
	var d := destino - modelo.global_position
	if Vector2(d.x, d.z).length() > 0.05:
		modelo.rotation.y = atan2(d.x, d.z)
	modelo.definir_influencia_pose(0.0)
	var clipe: StringName = modelo.get_meta("andar", &"correr" if correndo else &"andar")
	modelo.tocar(clipe, 0.2, 1.0)
	var tween := create_tween()
	tween.tween_property(modelo, "global_position", destino, duracao)
	tween.tween_callback(_parar.bind(chave))


func _parar(chave: String) -> void:
	var modelo: ModeloHumanoide = _atores.get(chave)
	if modelo:
		modelo.tocar(&"zumbi_parado" if modelo.has_meta("andar") else &"parado", 0.25)


func _virar(t: float, chave: String, para: Vector3) -> void:
	_em(t, _virar_agora.bind(chave, para))


func _virar_agora(chave: String, para: Vector3) -> void:
	var modelo: ModeloHumanoide = _atores.get(chave)
	if modelo == null:
		return
	var d := _g(para) - modelo.global_position
	create_tween().tween_property(modelo, "rotation:y", modelo.rotation.y + wrapf(atan2(d.x, d.z) - modelo.rotation.y, -PI, PI), 0.3)


## Pose procedural (dicionário de juntas); `pose` vazio solta a pose e volta ao clipe.
func _pose(t: float, chave: String, pose: Dictionary, suavidade := 8.0) -> void:
	_em(t, _pose_agora.bind(chave, pose, suavidade))


func _pose_agora(chave: String, pose: Dictionary, suavidade: float) -> void:
	var modelo: ModeloHumanoide = _atores.get(chave)
	if modelo == null:
		return
	if pose.is_empty():
		modelo.definir_influencia_pose(0.0)
		return
	if modelo.influencia_pose() < 0.5:
		modelo.definir_influencia_pose(1.0)
		modelo.aplicar_imediato({})
	modelo.aplicar(pose, suavidade)


## Tchau: braço direito para cima, balançando o antebraço.
func _acenar(t: float, chave: String, duracao := 1.6) -> void:
	var passos := int(duracao / 0.28)
	for i in passos:
		_pose(t + i * 0.28, chave, {"braco_d": Vector3(0, 0, -150), "antebraco_d": Vector3(0, 0, -30.0 if i % 2 == 0 else 25.0),
			"braco_e": Vector3(0, 0, 8), "cabeca": Vector3(0, 0, 6)}, 14.0)
	_pose(t + passos * 0.28, chave, {})


func _expressao(t: float, chave: String, expressao: RostoExpressivo.Expressao) -> void:
	_em(t, _expressao_agora.bind(chave, expressao))


func _expressao_agora(chave: String, expressao: RostoExpressivo.Expressao) -> void:
	var rosto: RostoExpressivo = _rostos.get(chave)
	if rosto:
		rosto.definir(expressao)


func _clipe(t: float, chave: String, clipe: StringName, velocidade := 1.0) -> void:
	_em(t, _clipe_agora.bind(chave, clipe, velocidade))


func _clipe_agora(chave: String, clipe: StringName, velocidade: float) -> void:
	var modelo: ModeloHumanoide = _atores.get(chave)
	if modelo:
		modelo.definir_influencia_pose(0.0)
		modelo.tocar(clipe, 0.15, velocidade, true)


func _som(t: float, nome: String, volume := -4.0) -> void:
	_em(t, Audio.tocar.bind(nome, volume, 0.05))


func _tremer(t: float, intensidade: float) -> void:
	_em(t, func() -> void: _tremor = intensidade)


func _flash(t: float, cor: Color, duracao: float) -> void:
	_em(t, _flash_agora.bind(cor, duracao))


func _flash_agora(cor: Color, duracao: float) -> void:
	_clarao.color = cor
	_clarao.modulate.a = 1.0
	create_tween().tween_property(_clarao, "modulate:a", 0.0, duracao).set_ease(Tween.EASE_IN)


func _musica(t: float, nome: String) -> void:
	_em(t, Audio.tocar_musica.bind(nome, 1.2))


## Prende um nó na mão direita de um ator (a latinha, por exemplo).
func _segurar(t: float, chave: String, objeto: Node3D) -> void:
	_em(t, _segurar_agora.bind(chave, objeto))


func _segurar_agora(chave: String, objeto: Node3D) -> void:
	var modelo: ModeloHumanoide = _atores.get(chave)
	if modelo == null or objeto == null:
		return
	var mao := modelo.junta("mao_d")
	objeto.get_parent().remove_child(objeto)
	mao.add_child(objeto)
	objeto.position = modelo.posicao_repouso("hand_r") + Vector3(-0.02, -0.06, 0.04)
	objeto.rotation = Vector3.ZERO


func _soltar(t: float, objeto: Node3D, pos: Vector3) -> void:
	_em(t, _soltar_agora.bind(objeto, pos))


func _soltar_agora(objeto: Node3D, pos: Vector3) -> void:
	if objeto == null or not is_instance_valid(objeto):
		return
	var global := objeto.global_position
	objeto.get_parent().remove_child(objeto)
	add_child(objeto)
	objeto.global_position = global
	var destino := _g(pos) + Vector3(0, 0.09, 0)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(objeto, "global_position", destino, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(objeto, "rotation_degrees", Vector3(0, 200, 82), 0.5)


# --- Poses prontas -----------------------------------------------------------------------------------------
const POSE_AGACHADO := {
	"quadril_pos": Vector3(0, -0.4, 0.04), "tronco": Vector3(34, 0, 0), "cabeca": Vector3(12, 0, 0),
	"perna_e": Vector3(-96, 0, 10), "canela_e": Vector3(118, 0, 0),
	"perna_d": Vector3(-70, 0, -10), "canela_d": Vector3(128, 0, 0),
	"braco_d": Vector3(-62, 0, -6), "antebraco_d": Vector3(-18, 0, 0),
	"braco_e": Vector3(-20, 0, 16), "antebraco_e": Vector3(-50, 0, 0),
}
const POSE_AGACHADO_OLHANDO := {
	"quadril_pos": Vector3(0, -0.4, 0.04), "tronco": Vector3(14, 0, 0), "cabeca": Vector3(-28, 0, 0),
	"perna_e": Vector3(-96, 0, 10), "canela_e": Vector3(118, 0, 0),
	"perna_d": Vector3(-70, 0, -10), "canela_d": Vector3(128, 0, 0),
	"braco_d": Vector3(-40, 0, -8), "antebraco_d": Vector3(-60, 0, 0),
	"braco_e": Vector3(-20, 0, 16), "antebraco_e": Vector3(-50, 0, 0),
}
const POSE_SUSTO := {
	"tronco": Vector3(-12, 0, 0), "cabeca": Vector3(-6, 0, 0),
	"braco_e": Vector3(-55, 0, 38), "antebraco_e": Vector3(-75, 0, 0),
	"braco_d": Vector3(-55, 0, -38), "antebraco_d": Vector3(-75, 0, 0),
	"perna_e": Vector3(-6, 0, 6), "perna_d": Vector3(8, 0, -6),
}
const POSE_COMEMORA := {
	"braco_e": Vector3(0, 0, 150), "antebraco_e": Vector3(0, 0, 20),
	"braco_d": Vector3(0, 0, -150), "antebraco_d": Vector3(0, 0, -20), "cabeca": Vector3(-14, 0, 0),
}
const POSE_BRACOS_CRUZADOS := {
	"braco_e": Vector3(-28, 0, 8), "antebraco_e": Vector3(-20, 70, 0),
	"braco_d": Vector3(-28, 0, -8), "antebraco_d": Vector3(-20, -70, 0), "cabeca": Vector3(-4, 0, 0),
}
const POSE_APONTA := {
	"braco_d": Vector3(-85, 0, -10), "antebraco_d": Vector3(0, 0, 0), "tronco": Vector3(4, 0, 0),
}
const POSE_SENTADO := {
	"quadril_pos": Vector3(0, -0.72, -0.05), "tronco": Vector3(-6, 0, 0), "cabeca": Vector3(-8, 0, 0),
	"perna_e": Vector3(-86, 0, 10), "canela_e": Vector3(40, 0, 0),
	"perna_d": Vector3(-80, 0, -12), "canela_d": Vector3(70, 0, 0),
	"braco_e": Vector3(28, 0, 22), "antebraco_e": Vector3(-10, 0, 0),
	"braco_d": Vector3(28, 0, -22), "antebraco_d": Vector3(-10, 0, 0),
}
const POSE_BEBENDO := {
	"braco_d": Vector3(-70, 0, -30), "antebraco_d": Vector3(-110, 0, 0), "cabeca": Vector3(-30, 0, 0), "tronco": Vector3(-6, 0, 0),
}
const POSE_ARREMESSO := {
	"braco_d": Vector3(0, 0, -160), "antebraco_d": Vector3(-30, 0, 0), "tronco": Vector3(-10, 25, 0), "cabeca": Vector3(-12, 0, 0),
}


# --- Roteiros ----------------------------------------------------------------------------------------------
## Intro — A LATINHA: fim de tarde na Pista Velha. O Bode se despede da turma, pega as coisas, acha
## uma Glub Cola fechada no chão... e dá de cara com o primeiro zumbi.
func _roteiro_intro() -> void:
	_lugar("pista_velha", 0.12, "por_do_sol")
	_musica(0.0, "menu")
	_ator("bode", Vector3(0, 0, 0), Vector3(0, 0, -3))
	_ator("rata", Vector3(-2.2, 0, -3.0), Vector3(0, 0, 0))
	_ator("tijolo", Vector3(1.6, 0, -3.6), Vector3(0, 0, 0))
	_ator("corre", Vector3(3.2, 0, -2.0), Vector3(0, 0, 0))
	_ator("marrom", Vector3(-3.6, 0, -1.4), Vector3(0, 0, 0))
	var mochila := MalhaLowPoly.new()
	mochila.caixa(Vector3(0, 0.22, 0), Vector3(0.42, 0.44, 0.26), Color(0.2, 0.32, 0.55))
	mochila.caixa(Vector3(0, 0.26, 0.15), Vector3(0.3, 0.22, 0.06), Color(0.85, 0.3, 0.2))
	var bolsa := MeshInstance3D.new()
	bolsa.mesh = mochila.construir(Materiais.personagem())
	add_child(bolsa)
	bolsa.global_position = _g(Vector3(0.7, 0, 0.6))
	var lata := _latinha(Vector3(0.4, 0, 14.0))
	var zumbi := _zumbi("zumbi", "comum", Vector3(0.5, 0, 19.5), Vector3(0.4, 0, 14))
	zumbi.visible = false

	_quadro_em(0.0, "PISTA VELHA", "fim de tarde. o último rolê do dia.", 2.6)
	_cam(0.0, Vector3(-7, 4.2, -9), Vector3(0, 1, -1.5))
	_cam(2.6, Vector3(-4.5, 2.2, -7.5), Vector3(0, 1.0, -1.6), 6.0)
	_fala_em(3.0, "rata", "Amanhã cedo de novo, hein? Sem atraso!", 2.6)
	_expressao(3.0, "rata", RostoExpressivo.Expressao.FELIZ)
	_fala_em(5.8, "tijolo", "E leva o shape dessa vez. Ninguém vai te emprestar.", 2.8)
	_pose(5.8, "tijolo", POSE_BRACOS_CRUZADOS)
	_fala_em(8.8, "bode", "Tá, tá. Falou, galera!", 2.2)
	_expressao(8.8, "bode", RostoExpressivo.Expressao.FELIZ)
	_virar(8.6, "bode", Vector3(0, 0, -3))
	_acenar(8.8, "bode", 1.8)
	_acenar(9.3, "rata", 1.6)
	_acenar(9.5, "corre", 1.6)
	_acenar(9.7, "marrom", 1.4)
	_expressao(9.3, "marrom", RostoExpressivo.Expressao.FELIZ)
	# Pega as coisas: agacha na mochila, o shape vai pras costas.
	_cam(11.0, Vector3(2.6, 1.3, 2.4), Vector3(0.4, 0.5, 0.3), 1.0)
	_virar(11.0, "bode", Vector3(0.7, 0, 0.6))
	_pose(11.4, "bode", POSE_AGACHADO)
	_em(12.4, bolsa.queue_free)
	_em(12.4, _skate_nas_costas.bind("bode"))
	_pose(12.6, "bode", {})
	_narra(12.6, "Mochila. Shape. Fone. Partiu casa.", 2.4)
	# Vai embora andando; a latinha no caminho.
	_expressao(14.8, "bode", RostoExpressivo.Expressao.NORMAL)
	_andar(15.0, "bode", Vector3(0.2, 0, 11.6), 6.0)
	_cam(15.0, Vector3(-3.4, 1.9, -2.6), Vector3(0, 1.1, 2.0), 0.0)
	_cam(15.2, Vector3(-2.6, 1.7, 6.8), Vector3(0.3, 0.9, 12.0), 5.6)
	_cam(21.0, Vector3(1.8, 0.45, 15.2), Vector3(0.4, 0.15, 14.0), 0.0)
	_narra(21.0, "...uma Glub Cola. Fechada. Geladinha.", 2.6)
	_cam(23.6, Vector3(-1.6, 1.4, 10.4), Vector3(0.3, 1.0, 12.4), 0.0)
	_expressao(23.6, "bode", RostoExpressivo.Expressao.FELIZ)
	_fala_em(23.8, "bode", "Opa! Dia de sorte!", 2.0)
	_pose(23.8, "bode", POSE_COMEMORA)
	_pose(24.8, "bode", {})
	_andar(25.4, "bode", Vector3(0.4, 0, 13.4), 1.4)
	# Agacha para pegar... e olha para frente.
	_cam(26.8, Vector3(2.2, 0.7, 12.6), Vector3(0.4, 0.55, 13.6), 0.0)
	_pose(26.8, "bode", POSE_AGACHADO)
	_segurar(27.6, "bode", lata)
	_em(27.4, func() -> void: zumbi.visible = true)
	_pose(28.4, "bode", POSE_AGACHADO_OLHANDO)
	_cam(28.4, Vector3(0.6, 0.55, 11.6), Vector3(0.5, 1.4, 19.0), 1.6)
	_som(29.4, "zumbi_gemido", -2.0)
	_expressao(29.6, "bode", RostoExpressivo.Expressao.MEDO)
	_cam(30.4, Vector3(-0.4, 1.2, 15.6), Vector3(0.4, 0.9, 13.4), 0.0)
	_fala_em(30.6, "bode", "...ih.", 1.8)
	_som(32.0, "berro", -1.0)
	_tremer(32.0, 0.8)
	_andar(32.0, "zumbi", Vector3(0.45, 0, 16.0), 1.6)
	_cam(32.0, Vector3(1.6, 1.6, 10.6), Vector3(0.5, 1.2, 16.2), 0.6)
	_musica(32.0, "tensao")
	_quadro_em(33.6, "E FOI ASSIM QUE COMEÇOU", "", 2.6)
	_fim(36.4)


## Pizzaria — ENTREGA ATRASADA: o Corre está fazendo entrega na pizzaria 24h. O estoque inteiro
## chegou hoje: Glub Cola. E os zumbis vêm atrás do refri.
func _roteiro_pizzaria() -> void:
	_lugar("pizzaria", 0.35)
	_musica(0.0, "tensao")
	_ator("bode", Vector3(0, 0, -4), Vector3(0, 0, 10))
	_skate_nas_costas("bode")
	_ator("corre", Vector3(1.2, 0, 15.5), Vector3(0, 0, 0))
	var engradados := MalhaLowPoly.new()
	for i in 6:
		var p := Vector3(-2.0 + (i % 3) * 0.62, 0.2 + (i / 3) * 0.4, 0)
		engradados.caixa(p, Vector3(0.58, 0.38, 0.42), Color(0.2, 0.62, 0.2))
		engradados.caixa(p + Vector3(0, 0.08, 0.215), Vector3(0.4, 0.12, 0.01), Color(0.95, 0.95, 0.88))
	var pilha := MeshInstance3D.new()
	pilha.mesh = engradados.construir(Materiais.personagem())
	add_child(pilha)
	pilha.global_transform = Transform3D(Basis(Vector3.UP, _rumo + PI), _g(Vector3(-1.0, 0, 16.6)))
	for i in 5:
		var lado := -1.0 if i % 2 == 0 else 1.0
		_zumbi("z%d" % i, "comum" if i % 2 == 0 else "corredor", Vector3(lado * (20.0 + i * 1.5), 0, 2.0 + i * 1.2), Vector3(0, 0, 6), 1.0, i)

	_quadro_em(0.0, "ENTREGA ATRASADA", "na mesma noite, do outro lado do bairro...", 2.8)
	_cam(0.0, Vector3(5, 2.4, -10), Vector3(0, 1, 4))
	_andar(2.8, "bode", Vector3(0.2, 0, 11.8), 4.4, true)
	_cam(2.8, Vector3(4, 1.8, 4), Vector3(0.6, 1.2, 12.0), 4.0)
	_acenar(3.4, "corre", 2.2)
	_expressao(3.4, "corre", RostoExpressivo.Expressao.FELIZ)
	_fala_em(3.4, "corre", "BODE! Aqui! A pizzaria é 24 horas, tá aberta!", 3.0)
	_cam(7.4, Vector3(-2.4, 1.7, 9.6), Vector3(0.8, 1.3, 14.4), 0.0)
	_virar(7.2, "bode", Vector3(1.2, 0, 15.5))
	_virar(7.2, "corre", Vector3(0.2, 0, 11.8))
	_fala_em(7.4, "bode", "Corre?! Tu não tava de folga hoje?", 2.6)
	_expressao(7.4, "corre", RostoExpressivo.Expressao.NORMAL)
	_fala_em(10.2, "corre", "Entrega atrasada. Sempre tem uma entrega atrasada.", 3.0)
	_cam(13.4, Vector3(3.4, 1.5, 12.2), Vector3(-0.8, 0.7, 16.6), 1.2)
	_pose(13.4, "corre", POSE_APONTA)
	_virar(13.2, "corre", Vector3(-1.0, 0, 16.6))
	_fala_em(13.6, "corre", "Chegou o estoque inteiro de Glub Cola hoje. Tudo verde. Tudo... borbulhando.", 3.6)
	_pose(16.8, "corre", {})
	_cam(17.4, Vector3(-0.6, 1.5, 9.4), Vector3(0.2, 1.1, 11.8), 0.0)
	_virar(17.2, "bode", Vector3(0, 0, -10))
	_narra(17.4, "O Bode olha pra latinha no bolso. Ainda fechada.", 2.8)
	_som(20.2, "zumbi_gemido", -2.0)
	_cam(20.2, Vector3(2, 2.2, 14), Vector3(-16, 1, 4), 0.0)
	for i in 5:
		var lado := -1.0 if i % 2 == 0 else 1.0
		_andar(20.2, "z%d" % i, Vector3(lado * (7.0 + i), 0, 6.0 + i * 0.8), 7.0)
	_cam(20.4, Vector3(-2, 2.6, 15.5), Vector3(4, 1, 5), 4.0)
	_expressao(20.6, "bode", RostoExpressivo.Expressao.MEDO)
	_expressao(20.6, "corre", RostoExpressivo.Expressao.MEDO)
	_fala_em(21.0, "corre", "Eles tão vindo atrás do refri! Tranca a porta!", 2.6)
	_fala_em(23.8, "bode", "Que porta? Essa pizzaria nem tem teto!", 2.8)
	_quadro_em(26.8, "PIZZARIA 24H", "fase 2 — sobreviva até o amanhecer", 2.6)
	_fim(29.4)


## Metrô — ÚLTIMA COMPOSIÇÃO: o caminhão da Glub fugiu e despencou na vala do metrô. A Rata
## seguiu ele até ali. O trem que não para passa por cima da carga.
func _roteiro_metro() -> void:
	_lugar("metro", 0.5)
	_musica(0.0, "tensao")
	_ator("bode", Vector3(-1.0, 0, 10.6), Vector3(-1.0, 0, 20))
	_skate_nas_costas("bode")
	_ator("rata", Vector3(1.2, 0, 11.2), Vector3(1.2, 0, 20))
	for i in 4:
		_zumbi("z%d" % i, "comum", Vector3(-10.0 + i * 6.0, -5.0, 24.0 + (i % 2) * 2.0), Vector3(0, -5, 40), 1.0, i)
	_em(0.0, _agendar_trem.bind(13.0))

	_quadro_em(0.0, "ÚLTIMA COMPOSIÇÃO", "o caminhão da glub fugiu da pizzaria. a rata foi atrás.", 3.0)
	_cam(0.0, Vector3(-6, 3.0, 4), Vector3(0, 1.2, 11))
	_fala_em(3.0, "rata", "Ele desceu a avenida a mil e caiu direto na vala do metrô.", 3.0)
	_cam(3.0, Vector3(-4, 2.2, 6.5), Vector3(0, 1.3, 11), 3.0)
	_fala_em(6.0, "bode", "E a carga?", 1.6)
	_cam(7.6, Vector3(0.2, 3.6, 14.0), Vector3(0, -5.0, 26), 0.0)
	_pose(7.6, "rata", POSE_APONTA)
	_fala_em(7.8, "rata", "Espalhada pelos trilhos. Os bichos tão lambendo o chão.", 3.0)
	_pose(10.8, "rata", {})
	_cam(10.8, Vector3(3.6, 1.6, 8.6), Vector3(0, 1.3, 11.4), 0.0)
	_fala_em(11.0, "bode", "Que nojo. E aquela luz vermelha piscando?", 2.4)
	_cam(13.6, Vector3(-10, 1.0, 21.0), Vector3(30, -4.0, 40.0), 0.0)
	_fala_em(13.8, "rata", "Último trem da noite. Ele não para em estação nenhuma.", 3.0)
	_cam(16.8, Vector3(0.0, 2.6, 13.0), Vector3(0, -4.0, 40), 0.0)
	_tremer(16.8, 0.5)
	_expressao(17.0, "bode", RostoExpressivo.Expressao.MEDO)
	_fala_em(18.6, "rata", "Nem pra zumbi.", 1.8)
	_expressao(18.6, "rata", RostoExpressivo.Expressao.FELIZ)
	_som(20.4, "zumbi_gemido", -2.0)
	_cam(20.4, Vector3(2.8, 1.6, 8.0), Vector3(0, 1.2, 11), 0.0)
	_virar(20.4, "bode", Vector3(0, 0, -10))
	_virar(20.4, "rata", Vector3(0, 0, -10))
	_fala_em(20.6, "bode", "...e esses aí sobem escada rolante?", 2.4)
	_quadro_em(23.2, "METRÔ LINHA FINAL", "fase 3 — fique longe do trilho quando a luz piscar", 2.8)
	_fim(26.0)


func _agendar_trem(segundos: float) -> void:
	for no in pista.find_children("*", "TremDaLinha", true, false):
		(no as TremDaLinha).agendar(segundos)


## Glub Park: a festa de lançamento acabou mal, e a Marrom ainda está no palco.
func _roteiro_glub_park() -> void:
	_lugar("glub_park", 0.45)
	_musica(0.0, "tensao")
	_ator("bode", Vector3(1, 0, 58), Vector3(0, 0, 75))
	_skate_nas_costas("bode")
	_ator("marrom", Vector3(-1.6, 1.4, 73.6), Vector3(0, 0, 52))
	for i in 5:
		_zumbi("z%d" % i, "comum", Vector3(-9.0 + i * 4.5, 0, 38.0 - (i % 2) * 3.0), Vector3(0, 0, 62), 1.0, i)

	_quadro_em(0.0, "GLUB DE GRAÇA", "a nota de entrega dizia: glub park, hoje, festa de lançamento.", 3.0)
	_cam(0.0, Vector3(-10, 4, 48), Vector3(0, 2.2, 72))
	_fala_em(3.0, "bode", "Ô de casa! A festa ainda tá rolando?", 2.4)
	_cam(3.0, Vector3(-4.5, 2.4, 53), Vector3(0.5, 1.8, 68), 3.0)
	_cam(5.6, Vector3(1.4, 2.6, 68.4), Vector3(-1.6, 2.6, 73.6), 0.0)
	_fala_em(5.6, "marrom", "Acabou no primeiro gole. Todo mundo brindou junto.", 3.0)
	_expressao(8.6, "marrom", RostoExpressivo.Expressao.RAIVA)
	_fala_em(8.6, "marrom", "Eu só não bebi porque tava passando o som.", 2.6)
	_cam(11.2, Vector3(-1.4, 1.6, 61.4), Vector3(1, 1.4, 58), 0.0)
	_fala_em(11.2, "bode", "E a multidão foi pra onde?", 2.0)
	_som(13.2, "zumbi_gemido", -2.0)
	_cam(13.2, Vector3(0, 2, 61), Vector3(0, 0.9, 38), 0.0)
	_virar(13.2, "bode", Vector3(0, 0, 38))
	for i in 5:
		_andar(13.2, "z%d" % i, Vector3(-5.0 + i * 2.5, 0, 48.0), 6.0)
	_expressao(13.4, "bode", RostoExpressivo.Expressao.MEDO)
	_fala_em(13.4, "bode", "...aquilo é uma boia de patinho?", 2.4)
	_cam(16.0, Vector3(0.6, 2.4, 69.4), Vector3(-1.6, 2.7, 73.6), 0.0)
	_pose(16.0, "marrom", POSE_APONTA)
	_fala_em(16.0, "marrom", "Se a sirene tocar, sobe em alguma coisa. Ou pula.", 2.8)
	_quadro_em(18.8, "GLUB PARK", "fase 4 — piscina vazia, tobogã e uma onda que ninguém desligou", 2.8)
	_fim(21.6)


## Usina — INGREDIENTE SECRETO: os trilhos levam até a usina da Glub Química. O Tijolo descobre
## o que é o "sabor exclusivo".
func _roteiro_usina() -> void:
	_lugar("usina", 0.4)
	_musica(0.0, "tensao")
	_ator("bode", Vector3(-1.0, 0, 3), Vector3(0, 0, 12))
	_skate_nas_costas("bode")
	_ator("tijolo", Vector3(1.4, 0, 3.6), Vector3(0, 0, 12))
	for i in 3:
		_zumbi("z%d" % i, "comum", Vector3(-6.0 + i * 6.0, 0, 26.0 + i), Vector3(0, 0, 0), 1.0, i)

	_quadro_em(0.0, "INGREDIENTE SECRETO", "os trilhos só iam para um lugar.", 2.8)
	_cam(0.0, Vector3(0.2, 1.6, -3.4), Vector3(0, 2.6, 16))
	_cam(2.8, Vector3(0.2, 2.2, -1.4), Vector3(0, 4.0, 20), 3.0)
	_fala_em(3.0, "tijolo", "Glub Química. Olha a placa.", 2.4)
	_fala_em(5.4, "bode", "Química? Não era uma fábrica de refri?", 2.6)
	_cam(8.0, Vector3(3.6, 1.6, 1.0), Vector3(-30, 14, 90), 2.4)
	_pose(8.0, "tijolo", POSE_APONTA)
	_virar(8.0, "tijolo", Vector3(-12, 0, 40))
	_fala_em(8.2, "tijolo", "A Glub não faz refri. Faz ISSO. O refri é só o jeito de vender.", 3.6)
	_pose(11.8, "tijolo", {})
	_cam(11.8, Vector3(2.6, 1.6, 7.6), Vector3(0, 1.4, 3.2), 0.0)
	_virar(11.8, "bode", Vector3(1.4, 0, 3.6))
	_expressao(11.8, "bode", RostoExpressivo.Expressao.RAIVA)
	_fala_em(12.0, "bode", "O ingrediente secreto é lixo radioativo?!", 2.6)
	_fala_em(14.6, "tijolo", "\"Sabor exclusivo\". Tá escrito no rótulo.", 2.6)
	_pose(14.6, "tijolo", POSE_BRACOS_CRUZADOS)
	_som(17.2, "sirene", -6.0)
	_cam(17.2, Vector3(0, 1.8, 4), Vector3(0, 1.2, 24), 0.0)
	for i in 3:
		_andar(17.2, "z%d" % i, Vector3(-3.0 + i * 3.0, 0, 14.0), 6.0)
	_expressao(17.6, "tijolo", RostoExpressivo.Expressao.MEDO)
	_fala_em(17.8, "tijolo", "Ih, sirene. Até os zumbis daqui usam máscara.", 2.8)
	_quadro_em(20.8, "USINA NUCLEAR", "fase 5 — passarelas, tanques e muita gosma verde", 2.8)
	_fim(23.6)


## Marco Zero — O DIA SEGUINTE: a usina não aguentou. O centro da cidade virou uma cratera, e o
## Pro Morto espera lá no fundo.
func _roteiro_marco_zero() -> void:
	_lugar("marco_zero", 0.3)
	_musica(0.0, "tensao")
	_ator("bode", Vector3(-1.0, 0, 30), Vector3(0, 0, 60))
	_skate_nas_costas("bode")
	_ator("marrom", Vector3(1.3, 0, 30.6), Vector3(0, 0, 60))
	var chefe := _zumbi("chefe", "tanque", Vector3(0, -6.0, 86), Vector3(0, -6, 60), 2.1, 2)
	chefe.definir_brilho(0.6)
	var lata := ModeloDeLatinha.criar(0.36)
	add_child(lata)

	_quadro_em(0.0, "A USINA NÃO AGUENTOU", "", 2.4)
	_cam(0.0, Vector3(0, 30, 10), Vector3(0, 0, 80))
	_som(2.4, "explosao", 0.0)
	_flash(2.4, Color(0.85, 1.0, 0.7), 2.2)
	_tremer(2.4, 1.2)
	_quadro_em(4.6, "O DIA SEGUINTE", "", 2.4)
	_cam(4.6, Vector3(-3, 1.4, 22), Vector3(0, 1.5, 34))
	_cam(7.0, Vector3(-3.6, 1.8, 25), Vector3(0, 1.4, 31.6), 3.0)
	_fala_em(7.2, "marrom", "Era aqui o centro?", 2.0)
	_fala_em(9.2, "bode", "Era. Tinha uma loja de skate bem ali.", 2.6)
	_expressao(9.2, "bode", RostoExpressivo.Expressao.DOR)
	_andar(11.8, "bode", Vector3(-1.0, 0, 56), 7.0)
	_andar(11.8, "marrom", Vector3(1.3, 0, 56.6), 7.0)
	_cam(11.8, Vector3(5, 3, 38), Vector3(0, 1, 56), 6.0)
	_cam(18.8, Vector3(-3, 3.6, 52), Vector3(0, -5.0, 86), 0.0)
	_cam(19.0, Vector3(-1.4, 2.4, 55), Vector3(0, -3.6, 86), 3.0)
	_som(19.4, "chefe_rugido", -2.0)
	_tremer(19.4, 0.6)
	_fala_em(19.6, "marrom", "Lá embaixo. Tá esperando a gente.", 2.6)
	_cam(22.2, Vector3(2.4, 1.6, 59), Vector3(-1.0, 1.3, 56), 0.0)
	_virar(22.2, "bode", Vector3(1.3, 0, 56.6))
	_em(22.2, _segurar_agora.bind("bode", lata))
	_pose(22.4, "bode", {"braco_d": Vector3(-60, 0, -14), "antebraco_d": Vector3(-50, 0, 0), "cabeca": Vector3(14, 0, 0)})
	_narra(22.4, "A Glub Cola da Pista Velha. Ainda fechada.", 2.6)
	_expressao(25.0, "bode", RostoExpressivo.Expressao.RAIVA)
	_fala_em(25.0, "bode", "Nunca mais bebo refri.", 2.2)
	_pose(26.4, "bode", {})
	_soltar(26.6, lata, Vector3(-0.6, 0, 57.4))
	_expressao(27.2, "marrom", RostoExpressivo.Expressao.FELIZ)
	_fala_em(27.4, "marrom", "Bora acabar com isso. Último bowl da cidade.", 2.6)
	_quadro_em(30.0, "MARCO ZERO", "fase 6 — o último chefe espera no fundo da cratera", 2.8)
	_fim(32.8)


## Final — AMANHECEU: a turma toda na beira da cratera, o sol nascendo. Depois, os créditos.
func _roteiro_final() -> void:
	_lugar("marco_zero", 1.95)
	_musica(0.0, "menu")
	var lugares := [Vector3(-3.2, 0, 56), Vector3(-1.6, 0, 56.4), Vector3(0, 0, 56.2), Vector3(1.6, 0, 56.6), Vector3(3.2, 0, 56)]
	for i in SKATISTAS.size():
		var chave: String = SKATISTAS[i]
		_ator(chave, lugares[i], lugares[i] + Vector3(0, 0, 10))
		_pose(0.0, chave, POSE_SENTADO, 30.0)
	var lata := ModeloDeLatinha.criar(0.36)
	add_child(lata)
	_em(0.0, _segurar_agora.bind("bode", lata))

	_quadro_em(0.0, "AMANHECEU", "", 2.4)
	_cam(0.0, Vector3(0, 1.4, 66), Vector3(0, 0.8, 56.4))
	_cam(2.4, Vector3(0, 1.8, 64), Vector3(0, 0.6, 56.2), 6.0)
	_expressao(2.4, "corre", RostoExpressivo.Expressao.FELIZ)
	_fala_em(2.6, "bode", "E agora?", 1.8)
	_fala_em(4.4, "rata", "Agora? A cidade inteira virou pista.", 2.6)
	_expressao(4.4, "rata", RostoExpressivo.Expressao.FELIZ)
	_fala_em(7.0, "tijolo", "E os zumbis que sobraram?", 2.2)
	_fala_em(9.2, "corre", "Eles que aprendam a andar de skate.", 2.4)
	_expressao(9.2, "marrom", RostoExpressivo.Expressao.FELIZ)
	_fala_em(11.6, "marrom", "Hahaha! Amanhã cedo, então?", 2.4)
	_cam(14.0, Vector3(-4.6, 1.2, 52), Vector3(-1.6, 1.0, 58), 0.0)
	_pose(14.2, "bode", POSE_ARREMESSO, 12.0)
	_expressao(14.2, "bode", RostoExpressivo.Expressao.FELIZ)
	_fala_em(14.2, "bode", "Amanhã cedo. Sem atraso.", 2.4)
	_soltar(15.4, lata, Vector3(-0.4, -6.0, 76))
	_pose(15.8, "bode", POSE_SENTADO, 10.0)
	_cam(16.6, Vector3(0, 6, 46), Vector3(0, 2, 90), 4.0)
	_quadro_em(20.6, "FIM", "(ou só o começo do rolê)", 3.0)
	_creditos(23.6)


func _creditos(t: float) -> void:
	var linhas := [
		["DEADLINE: SKATE OR DIE", "uma história da turma do Bode"],
		["ROTEIRO, FASES E MANOBRAS", "feitos com carinho e muito ollie"],
		["ARTE, MODELOS E SONS", "gerados por código · pacotes livres CC0"],
		["FONTES", "originais e licença OFL"],
		["MOTOR", "Godot Engine (licença MIT)"],
		["OBRIGADO POR JOGAR", "agora vai lá andar de skate de verdade"],
	]
	for i in linhas.size():
		_quadro_em(t + i * 2.6, linhas[i][0], linhas[i][1], 2.6)
	_fim(t + linhas.size() * 2.6)


# --- Primeira vez: quer tutorial? ----------------------------------------------------------------------
func _perguntar_tutorial() -> void:
	_pergunta_aberta = true
	_mostrar_quadro("QUER APRENDER O BÁSICO?", "")
	var folha := _quadro.get_child(1) as Control
	var coluna := folha.get_child(folha.get_child_count() - 1) as VBoxContainer
	var opcoes := VBoxContainer.new()
	opcoes.alignment = BoxContainer.ALIGNMENT_CENTER
	opcoes.add_theme_constant_override("separation", 6)
	coluna.add_child(opcoes)
	var sim := FolhaDeZine.opcao("SIM, ME ENSINA O BÁSICO", escolher_tutorial.bind(true), 0, TemaDaInterface.TipoDeBotao.PRINCIPAL, 28, 520.0)
	var nao := FolhaDeZine.opcao("NÃO, JÁ SEI ANDAR", escolher_tutorial.bind(false), 1, TemaDaInterface.TipoDeBotao.COMUM, 28, 520.0)
	opcoes.add_child(sim)
	opcoes.add_child(nao)
	sim.grab_focus.call_deferred()


func escolher_tutorial(quer: bool) -> void:
	if not _pergunta_aberta:
		return
	_pergunta_aberta = false
	Cenas.perguntar_tutorial = false
	if quer:
		Configuracoes.mostrar_tutorial = true
		Salvamento.dados["tutorial_concluido"] = false
	else:
		Salvamento.marcar_tutorial_concluido()
	Audio.tocar("selecionar", -4.0)
	Cenas.cutscene_terminou()


# --- Interface ----------------------------------------------------------------------------------------------
func _montar_interface() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 5
	add_child(camada)
	_interface = Control.new()
	_interface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_interface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interface.theme = TemaDaInterface.tema()
	camada.add_child(_interface)
	_clarao = ColorRect.new()
	_clarao.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clarao.modulate.a = 0.0
	_interface.add_child(_clarao)
	_faixa_cima = _faixa(true)
	_faixa_baixo = _faixa(false)
	# Fala: papel xerocado embaixo, com a fita do nome.
	_fala = PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(COR_FALA, Constantes.COR_PRETO, 3, 2, 18.0)
	estilo.shadow_color = Color(0, 0, 0, 0.55)
	estilo.shadow_offset = Vector2(7, 7)
	estilo.shadow_size = 1
	_fala.add_theme_stylebox_override("panel", estilo)
	_fala.anchor_left = 0.5
	_fala.anchor_right = 0.5
	_fala.anchor_top = 1.0
	_fala.anchor_bottom = 1.0
	_fala.offset_left = -440
	_fala.offset_right = 440
	_fala.offset_top = -FAIXA - 132
	_fala.offset_bottom = -FAIXA - 22
	_fala.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_fala.rotation = deg_to_rad(-0.8)
	_fala.visible = false
	_interface.add_child(_fala)
	var linha := VBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	_fala.add_child(linha)
	_fala_cabeca = HBoxContainer.new()
	linha.add_child(_fala_cabeca)
	_fala_texto = TemaDaInterface.rotulo_marcador("", 26, Constantes.COR_PRETO, 0)
	_fala_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	linha.add_child(_fala_texto)
	# Narração: caixa amarela de gibi no alto, à esquerda.
	_narracao = PanelContainer.new()
	var estilo_n := TemaDaInterface.caixa_estilo(Constantes.COR_AMARELO, Constantes.COR_PRETO, 3, 0, 14.0)
	estilo_n.shadow_color = Color(0, 0, 0, 0.5)
	estilo_n.shadow_offset = Vector2(6, 6)
	estilo_n.shadow_size = 1
	_narracao.add_theme_stylebox_override("panel", estilo_n)
	_narracao.position = Vector2(60, FAIXA + 26)
	_narracao.custom_minimum_size = Vector2(420, 0)
	_narracao.rotation = deg_to_rad(-1.4)
	_narracao.visible = false
	_interface.add_child(_narracao)
	_narracao_texto = TemaDaInterface.rotulo_marcador("", 24, Constantes.COR_PRETO, 0)
	_narracao_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narracao_texto.custom_minimum_size = Vector2(560, 0)
	_narracao.add_child(_narracao_texto)
	# Dica nos cantos da faixa de baixo.
	var dica := TemaDaInterface.linha_de_comandos([["ui_accept", "AVANÇAR"], ["pausar", "PULAR"]], 24.0, 15)
	dica.modulate.a = 0.75
	dica.anchor_left = 1.0
	dica.anchor_right = 1.0
	dica.anchor_top = 1.0
	dica.anchor_bottom = 1.0
	dica.offset_left = -320
	dica.offset_right = -30
	dica.offset_top = -FAIXA * 0.5 - 12
	dica.offset_bottom = -FAIXA * 0.5 + 12
	dica.alignment = BoxContainer.ALIGNMENT_END
	_interface.add_child(dica)
	var titulo := CatalogoDeCutscenes.dados(id)
	var selo := TemaDaInterface.fita_dymo(String(titulo.get("titulo", "")), Constantes.COR_VERMELHO, 18, -2.0)
	selo.position = Vector2(30, FAIXA * 0.5 - 18)
	_interface.add_child(selo)


func _faixa(cima: bool) -> ColorRect:
	var faixa := ColorRect.new()
	faixa.color = Color(0.02, 0.02, 0.02)
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.anchor_right = 1.0
	if cima:
		faixa.offset_bottom = FAIXA
	else:
		faixa.anchor_top = 1.0
		faixa.anchor_bottom = 1.0
		faixa.offset_top = -FAIXA
	_interface.add_child(faixa)
	return faixa
