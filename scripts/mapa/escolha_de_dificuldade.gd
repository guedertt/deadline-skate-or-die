class_name EscolhaDeDificuldade
extends CanvasLayer
## A escolha da dificuldade na porta da fase: três tábuas penduradas em corrente, cada uma com o seu objeto.
## A última usada já vem marcada, então dois Enter seguidos entram. A descida nunca segura o comando.
##
## As tábuas são as da interface (Madeira3D), desenhadas ao vivo numa vista só, por cima do mapa.

signal escolhida(id: String)
signal cancelada

const TABUA := Vector2(286, 214)
const CENTRO_Y := 226.0
const PASSO := 330.0
const FORA := -470.0

var marcada := 0
## Na primeira vez no jogo não há para onde voltar.
var primeira_vez := false
var _dados: Array = []
var _tabuas: Array[Madeira3D] = []
var _objetos: Array[Node3D] = []
var _chamas: Array[MeshInstance3D] = []
var _estado: Array[Dictionary] = []
var _botoes: Array[Button] = []
var _vista: SubViewport
var _camera: Camera3D
var _tempo := 0.0
var _decidido := false
var _indo_embora := false
## Lado para onde o analógico está inclinado (cada inclinada passa uma tábua).
var _analogico := 0


static func criar(primeira := false) -> EscolhaDeDificuldade:
	var e := EscolhaDeDificuldade.new()
	e.primeira_vez = primeira
	return e


func _ready() -> void:
	layer = 3
	_dados = BancoDeDados.dificuldades()
	for i in _dados.size():
		if String(_dados[i].id) == Salvamento.dificuldade_selecionada():
			marcada = i
	var raiz := Control.new()
	raiz.name = "Raiz"
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.theme = TemaDaInterface.tema()
	add_child(raiz)
	# O mapa escurece um pouco: as tábuas saltam e a letra se lê em cima de qualquer ilha.
	var sombra := ColorRect.new()
	sombra.color = Color(0.03, 0.03, 0.06, 0.45)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(sombra)
	_vista = SubViewport.new()
	_vista.own_world_3d = true
	_vista.transparent_bg = true
	_vista.msaa_3d = Viewport.MSAA_4X
	add_child(_vista)
	_camera = Sucata3D.camera_de_foto()
	_vista.add_child(_camera)
	var quadro := TextureRect.new()
	quadro.texture = _vista.get_texture()
	quadro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	quadro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(quadro)
	for i in _dados.size():
		_montar(i)
		var b := Button.new()
		b.name = String(_dados[i].id).to_pascal_case()
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for estado in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
		b.size = Vector2(TABUA.x, TABUA.y + 170.0)
		# Só o mouse que anda escolhe: parado no meio da tela, ele não rouba a marca do teclado.
		b.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseMotion and (e as InputEventMouseMotion).relative != Vector2.ZERO:
				marcar(i))
		b.pressed.connect(func() -> void:
			marcar(i)
			confirmar())
		raiz.add_child(b)
		_botoes.append(b)
	var comandos := [[["mover_esquerda", "mover_direita"], "ESCOLHER"], ["ui_accept", "ENTRAR"]]
	if not primeira_vez:
		comandos.append(["ui_cancel", "VOLTAR"])
	raiz.add_child(GuiaDeComandos.criar(comandos))
	Audio.tocar("placa_balanca", -4.0)
	_arrumar()


func _montar(i: int) -> void:
	var d: DadosDaDificuldade = _dados[i]
	var t := Madeira3D.criar(Sucata3D.Peca.TABUA, TABUA, 40 + i * 7, {}, true)
	_vista.add_child(t)
	var cor := d.cor.lightened(0.12)
	t.pregar_letra({"texto": d.nome.to_upper(), "fonte": TemaDaInterface.fonte_pixo(), "corpo": 46, "cor": cor, "alinhamento": HORIZONTAL_ALIGNMENT_CENTER, "area": Rect2(22, 14, TABUA.x - 44, 62)})
	t.pregar_letra({"texto": d.frase, "fonte": TemaDaInterface.fonte_texto(), "corpo": 21, "cor": Constantes.COR_PAPEL, "alinhamento": HORIZONTAL_ALIGNMENT_CENTER,
		"area": Rect2(24, 82, TABUA.x - 48, 62), "quebrar": true})
	t.pregar_letra({"texto": premio(d), "fonte": TemaDaInterface.fonte_marcador(), "corpo": 25, "cor": Constantes.COR_PAPEL, "alinhamento": HORIZONTAL_ALIGNMENT_CENTER, "area": Rect2(22, 156, TABUA.x - 44, 40)})
	# Correntes: não giram com a tábua.
	var m := MalhaLowPoly.new()
	for lado: float in [-1.0, 1.0]:
		for k in 24:
			m.caixa(Vector3(lado * TABUA.x * 0.36, TABUA.y * 0.5 - 8.0 + k * 15.0, -4), Vector3(9 if k % 2 else 4, 17, 4), Color(0.55, 0.56, 0.62) if k % 2 else Color(0.72, 0.73, 0.78), Vector3(0, 0, 4 if k % 2 else -4))
	t.anexar(m.construir(null), t)
	# O objeto pende de um barbante, na beira de baixo.
	var pino := Node3D.new()
	pino.position = Vector3(0, -TABUA.y * 0.5 + 6.0, 0)
	t.add_child(pino)
	var o := MalhaLowPoly.new()
	o.viga(Vector3.ZERO, Vector3(0, -34, 0), Vector2(2.4, 2.4), Color(0.8, 0.75, 0.58))
	o.base = Transform3D(Basis(Vector3.BACK, deg_to_rad([-9.0, 6.0, 0.0][i])).scaled(Vector3.ONE * 1.12), Vector3(0, -82, 6))
	ObjetoDeDificuldade.desenhar(o, String(d.id))
	if d.golpe_extra:
		for c in 3:
			var fogo := t.anexar(ObjetoDeDificuldade.labareda(c), pino, [Color(0.93, 0.2, 0.05), Color(1.0, 0.55, 0.08), Color(1.0, 0.88, 0.3)][c], true)
			fogo.position = Vector3(0, -114, -26 + c * 4)
			_chamas.append(fogo)
	t.anexar(o.construir(null), pino)
	_tabuas.append(t)
	_objetos.append(pino)
	_estado.append({"y": FORA - i * 40.0, "vy": 0.0, "giro": t.repouso, "vg": Vector2.ZERO, "z": 0.0, "bal": 0.0, "vb": 0.0, "luz": 0.6})


## "LATINHAS ×0,8", lido dos dados da dificuldade.
static func premio(d: DadosDaDificuldade) -> String:
	return "LATINHAS ×%s" % String.num(d.mult_latinhas, 2).trim_suffix(".0").replace(".", ",")


func id_marcada() -> String:
	return String(_dados[marcada].id)


func marcar(i: int) -> void:
	i = clampi(i, 0, _dados.size() - 1)
	if i == marcada or _decidido:
		return
	marcada = i
	Audio.tocar("madeira_foco", -8.0, 0.06)
	if not Configuracoes.reduzir_efeitos:
		_estado[i]["vb"] += 0.75


func confirmar() -> void:
	if _decidido:
		return
	_decidido = true
	Audio.tocar("madeira_aperta", -2.0)
	escolhida.emit(id_marcada())


func voltar() -> void:
	if _decidido or primeira_vez:
		return
	_decidido = true
	Audio.tocar("clique", -8.0)
	cancelada.emit()


## As tábuas sobem e somem (Esc); quem chamou já pode devolver o mapa.
func sumir() -> void:
	_decidido = true
	_indo_embora = true
	var some := create_tween()
	some.tween_interval(0.3)
	some.tween_callback(queue_free)


func _input(evento: InputEvent) -> void:
	if evento.is_echo() or _decidido:
		return
	if evento is InputEventJoypadMotion:
		var m := evento as InputEventJoypadMotion
		if m.axis != JOY_AXIS_LEFT_X:
			return
		var lado := 0 if absf(m.axis_value) < 0.35 else (int(signf(m.axis_value)) if absf(m.axis_value) > 0.6 else _analogico)
		if lado != _analogico:
			_analogico = lado
			if lado != 0:
				marcar(marcada + lado)
	elif evento.is_action_pressed("ui_accept") or evento.is_action_pressed("entrar_na_fase"):
		confirmar()
	elif evento.is_action_pressed("mover_direita") or evento.is_action_pressed("ui_right"):
		marcar(marcada + 1)
	elif evento.is_action_pressed("mover_esquerda") or evento.is_action_pressed("ui_left"):
		marcar(marcada - 1)
	elif evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		voltar()
	elif not (evento is InputEventKey or evento is InputEventJoypadButton):
		return
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_tempo += delta
	var calmo := Configuracoes.reduzir_efeitos
	var passos := clampi(int(ceilf(delta / 0.012)), 1, 6)
	var dt := minf(delta, 0.07) / passos
	for i in _tabuas.size():
		var e := _estado[i]
		var t := _tabuas[i]
		var minha := i == marcada
		var giro := Vector2(-5.0, 0.0) if minha else t.repouso + Vector2(0, 9.0 * (1.0 if i < marcada else -1.0))
		for k in passos:
			e["vy"] += (((FORA * 1.2 if _indo_embora else 0.0) - float(e["y"])) * 17.0 * 17.0 - float(e["vy"]) * 2.0 * (1.0 if calmo else 0.68) * 17.0) * dt
			e["y"] += float(e["vy"]) * dt
			e["vg"] += ((giro - e["giro"]) * 14.0 * 14.0 - (e["vg"] as Vector2) * 2.0 * (1.0 if calmo else 0.6) * 14.0) * dt
			e["giro"] += (e["vg"] as Vector2) * dt
			e["vb"] += (-float(e["bal"]) * 144.0 - float(e["vb"]) * 4.4) * dt
			e["bal"] += float(e["vb"]) * dt
		e["z"] = lerpf(e["z"], 42.0 if minha else -34.0, 1.0 - exp(-12.0 * delta))
		e["luz"] = lerpf(e["luz"], 1.0 if minha else 0.62, 1.0 - exp(-12.0 * delta))
		t.posar(e["giro"], e["z"], 0.0 if calmo else float(e["bal"]), 1.0 if minha else 0.0)
		t.clarear(e["luz"])
		var mexe := 0.0 if calmo else (sin(_tempo * (5.2 if minha else 1.6) + i) * (0.2 if minha else 0.05))
		_objetos[i].rotation = Vector3(0, mexe * 1.6, mexe - float(e["bal"]))
	var forte := id_marcada() == "deadline"
	for c in _chamas.size():
		var ritmo := 0.0 if calmo else sin(_tempo * (13.0 + c * 4.0) + c * 2.0) * 0.12
		_chamas[c].scale = _chamas[c].scale.lerp(Vector3(1.0 + ritmo * 0.5, (1.35 if forte else 0.8) + ritmo, 1.0), 1.0 - exp(-14.0 * delta))
	_arrumar()


## Põe a vista na resolução da janela e as tábuas (e os botões invisíveis) no lugar.
func _arrumar() -> void:
	var tela := get_viewport().get_visible_rect().size
	var escala := Sucata3D.escala_da_tela()
	var lado := Vector2i((tela * escala).round())
	if _vista.size != lado:
		_vista.size = lado
		Sucata3D.enquadrar(_camera, lado)
	for i in _tabuas.size():
		var p := lugar_da_tabua(i, tela)
		_tabuas[i].no_lugar(Vector3(p.x, -(p.y + float(_estado[i]["y"])), 0) * escala, escala)
		_botoes[i].position = p - TABUA * 0.5


func lugar_da_tabua(i: int, tela: Vector2) -> Vector2:
	return Vector2(tela.x * 0.5 + (i - 1) * PASSO, CENTRO_Y)
