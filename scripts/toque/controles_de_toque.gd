extends CanvasLayer
## Autoload "Toque": os controles na tela do celular. Só existe para quem joga com o dedo
## (Configuracoes.usando_toque); no computador fica escondido e parado.
##
## Cada dedo tem um dono, do encostar ao soltar: um botão, o direcional (canto de baixo à esquerda) ou a câmera (o resto
## da tela). Os botões apertam as mesmas ações do teclado, então nenhuma regra do jogo muda.
##
## O que aparece depende do momento: na fase, no skate ou a pé; no mapa; e nada nos menus, que se tocam direto.

enum Momento { NADA, FASE, MAPA }

## Lugar de cada botão, medido do canto de baixo à direita: perto do canto, o que se aperta mais.
const NA_FASE := {
	"pular": Vector2(-98, -98),
	"manobra_flip": Vector2(-250, -76),
	"manobra_giro": Vector2(-226, -210),
	"manobra_grind": Vector2(-88, -240),
	"frear": Vector2(-374, -62),
	"derrapar": Vector2(-358, -180),
	"alternar_skate": Vector2(-336, -306),
	"manobra_maldita": Vector2(-86, -362),
	"interagir": Vector2(-520, -250),
}
const NO_MAPA := {
	"pular": Vector2(-98, -98),
	"frear": Vector2(-236, -72),
	"ver_mapa": Vector2(-90, -236),
	"interagir": Vector2(-290, -190),
}
const NO_SKATE := {"pular": "OLLIE", "manobra_flip": "FLIP", "manobra_giro": "GIRO", "manobra_grind": "GRIND", "derrapar": "DERRAPA", "alternar_skate": "DESCER"}
const A_PE := {"pular": "PULO", "manobra_flip": "SOCO", "manobra_giro": "CHUTE", "manobra_grind": "SHAPE", "derrapar": "ROLA", "alternar_skate": "SKATE"}
## Atalhos do alto da tela.
const ATALHOS := ["pausar", "mochila", "lista_de_golpes"]
## Quanto da tela, a partir da esquerda e de baixo, é do direcional.
const LADO_DO_DIRECIONAL := 0.4
const ALTO_DO_DIRECIONAL := 0.4
## Radianos da câmera por pixel da interface arrastado, com sensibilidade 1.
const GIRO_POR_PIXEL := 0.0052
const COMBO_DA_MALDITA := 10
const ROLA_COM_O_DEDO := "rola_com_o_dedo"
const PASSO_DA_ROLAGEM := 80.0
const PASSO_DA_PINCA := 26.0

var momento := Momento.NADA
var direcional: DirecionalDeToque
var _raiz: Control
var _botoes := {}
var _atalhos := {}
var _dedo_da_camera := -1
var _no_skate := true
var _combo := 0
var _tem_maldita := false
var _oferta := ""
var _fase: GerenciadorDeFases
var _mapa: Node
var _dedos_na_tela := {}
var _andou := 0.0


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().quit_on_go_back = false
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.visible = false
	add_child(_raiz)
	direcional = DirecionalDeToque.new()
	_raiz.add_child(direcional)
	var papel := Constantes.COR_PAPEL
	_novo("pular", Vector2(134, 134), Constantes.COR_VERDE_ACIDO)
	_novo("manobra_flip", Vector2(112, 112), Constantes.COR_VERMELHO)
	_novo("manobra_giro", Vector2(112, 112), Color(0.2, 0.5, 0.85))
	_novo("manobra_grind", Vector2(112, 112), Constantes.COR_OURO)
	_novo("derrapar", Vector2(96, 96), Constantes.COR_LARANJA)
	_novo("frear", Vector2(88, 88), papel, "FREIO")
	_novo("alternar_skate", Vector2(92, 92), papel)
	_novo("manobra_maldita", Vector2(104, 104), Constantes.COR_BRILHO_MALDITO, "MALDITA")
	_novo("interagir", Vector2(190, 72), Constantes.COR_VERDE_ACIDO, "PEGAR")
	_novo("ver_mapa", Vector2(108, 84), papel, "MAPA")
	for par: Array in [["pausar", "MENU"], ["mochila", "ITENS"], ["lista_de_golpes", "GOLPES"]]:
		var b := BotaoDeToque.criar(par[0], par[1], Vector2(82, 62), papel)
		_raiz.add_child(b)
		_atalhos[par[0]] = b
	Eventos.modo_alterado.connect(func(no_skate: bool) -> void:
		_no_skate = no_skate
		_escrever())
	Eventos.combo_atualizado.connect(func(contagem: int, _m: float, _n: PackedStringArray, _p: int) -> void: _combo = contagem)
	Eventos.combo_finalizado.connect(func(_c: int, _p: int, _i: bool) -> void: _combo = 0)
	Eventos.interacao_disponivel.connect(func(texto: String) -> void: _oferta = texto.get_slice("] ", 1) if texto.contains("] ") else texto)
	Eventos.fase_iniciada.connect(func(_f: DadosDaFase) -> void:
		_combo = 0
		_oferta = ""
		_tem_maldita = BancoDeDados.manobras().any(func(m: DadosDaManobra) -> bool: return m.classe == 6 and Salvamento.manobra_desbloqueada(m)))
	Eventos.dispositivo_alterado.connect(func(_c: bool) -> void: _escrever())
	Configuracoes.alterado.connect(_aplicar_opcoes)
	_aplicar_opcoes()
	_escrever()


func _novo(acao: String, medida: Vector2, cor: Color, texto := "") -> void:
	var b := BotaoDeToque.criar(acao, texto, medida, cor)
	_raiz.add_child(b)
	_botoes[acao] = b


func _aplicar_opcoes() -> void:
	_raiz.modulate.a = clampf(Configuracoes.opacidade_do_toque, 0.3, 1.0)


func _escrever() -> void:
	var nomes: Dictionary = NO_SKATE if _no_skate or momento == Momento.MAPA else A_PE
	for acao: String in nomes:
		(_botoes[acao] as BotaoDeToque).escrever(nomes[acao])


# --- O momento -----------------------------------------------------------------------------------
func _process(_delta: float) -> void:
	var agora := _descobrir() if Configuracoes.usando_toque else Momento.NADA
	if agora != momento:
		soltar_tudo()
		momento = agora
		_raiz.visible = momento != Momento.NADA
		if momento == Momento.FASE and is_instance_valid(_fase) and _fase.jogador:
			_no_skate = _fase.jogador.no_skate
		_escrever()
	if momento != Momento.NADA:
		_arrumar()


func _descobrir() -> Momento:
	if get_tree().paused:
		return Momento.NADA
	if not is_instance_valid(_fase) or not _fase.is_inside_tree():
		_fase = get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	if _fase:
		return Momento.FASE if _fase.pode_pausar() else Momento.NADA
	var cena := get_tree().current_scene
	_mapa = cena if cena is MapaMundi else null
	return Momento.MAPA if _mapa and (_mapa as MapaMundi).livre_para_andar() else Momento.NADA


## Bordas que o aparelho come (câmera, cantos redondos), em unidades da interface: esquerda, cima, direita, baixo.
func margens() -> Vector4:
	var minimo := Vector4(14, 10, 14, 10)
	if not OS.has_feature("mobile"):
		return minimo
	var tela := Vector2(DisplayServer.window_get_size())
	var livre := DisplayServer.get_display_safe_area()
	if tela.x < 1.0 or livre.size.x < 1:
		return minimo
	var escala := _raiz.size.x / tela.x
	return Vector4(maxf(livre.position.x * escala, minimo.x), maxf(livre.position.y * escala, minimo.y),
		maxf((tela.x - livre.end.x) * escala, minimo.z), maxf((tela.y - livre.end.y) * escala, minimo.w))


func _arrumar() -> void:
	var tela := _raiz.size
	var m := margens()
	var escala := Configuracoes.tamanho_do_toque
	var lugares: Dictionary = NA_FASE if momento == Momento.FASE else NO_MAPA
	var canto := tela - Vector2(m.z - 14.0, m.w - 10.0)
	for acao: String in _botoes:
		var b: BotaoDeToque = _botoes[acao]
		var serve := lugares.has(acao) and _serve(acao)
		if b.visible != serve:
			if not serve:
				b.soltar()
			b.visible = serve
		if serve:
			b.colocar(canto + (lugares[acao] as Vector2) * escala, escala)
	direcional.escala = escala
	direcional.descanso = Vector2(m.x + 150.0 * escala, tela.y - m.w - 140.0 * escala)
	if direcional.dedo < 0 and direcional.centro != direcional.descanso:
		direcional.centro = direcional.descanso
		direcional.queue_redraw()
	# Atalhos na folga entre os pontos (no meio) e os contadores (à direita).
	var fim := tela.x - m.z - (HUD.LARGURA_DA_DIREITA_NO_TOQUE if momento == Momento.FASE else 0.0) - 12.0
	var folga := fim - (tela.x * 0.5 + 232.0)
	var lado_a_lado := momento == Momento.MAPA or folga >= 270.0
	for i in ATALHOS.size():
		var b: BotaoDeToque = _atalhos[ATALHOS[i]]
		b.visible = momento == Momento.FASE or i == 0
		var x := fim - 41.0 - (i * 90.0 if lado_a_lado else 0.0)
		b.colocar(Vector2(x, m.y + 34.0 + (0.0 if lado_a_lado else i * 70.0)), 1.0)


func _serve(acao: String) -> bool:
	match acao:
		"interagir":
			if momento == Momento.MAPA:
				var texto := (_mapa as MapaMundi).interface.oferta_do_toque()
				(_botoes[acao] as BotaoDeToque).escrever(texto)
				return texto != ""
			(_botoes[acao] as BotaoDeToque).escrever(_oferta.to_upper())
			return _oferta != ""
		"manobra_maldita":
			return _no_skate and _tem_maldita and _combo >= COMBO_DA_MALDITA
		"frear":
			return _no_skate or momento == Momento.MAPA
	return true


# --- Os dedos ----------------------------------------------------------------------------------------
func _input(evento: InputEvent) -> void:
	if momento == Momento.NADA:
		_gestos_nas_telas(evento)
		return
	if evento is InputEventScreenTouch:
		var toque := evento as InputEventScreenTouch
		if toque.pressed and momento == Momento.MAPA and (_mapa as MapaMundi).interface.entrar_com_o_dedo(toque.position):
			soltar_tudo()
		elif toque.pressed:
			encostar(toque.index, toque.position)
		else:
			levantar(toque.index)
		get_viewport().set_input_as_handled()
	elif evento is InputEventScreenDrag:
		var arrasto := evento as InputEventScreenDrag
		arrastar(arrasto.index, arrasto.position, arrasto.relative)
		get_viewport().set_input_as_handled()
	elif evento is InputEventMouse and evento.device == InputEvent.DEVICE_ID_EMULATION:
		# O primeiro dedo também vira mouse, que só serve nas telas: aqui o dedo já fez tudo.
		get_viewport().set_input_as_handled()


## Nas telas: arrastar para cima e para baixo é a roda do mouse (só em quem se inscreveu em ROLA_COM_O_DEDO, porque as
## listas comuns já rolam sozinhas) e abrir ou fechar dois dedos aproxima a peça da Garagem.
func _gestos_nas_telas(evento: InputEvent) -> void:
	if not Configuracoes.usando_toque:
		return
	if evento is InputEventScreenTouch:
		var toque := evento as InputEventScreenTouch
		if toque.pressed:
			_dedos_na_tela[toque.index] = toque.position
		else:
			_dedos_na_tela.erase(toque.index)
		_andou = 0.0
	elif evento is InputEventScreenDrag:
		var arrasto := evento as InputEventScreenDrag
		if _dedos_na_tela.size() == 2 and _dedos_na_tela.has(arrasto.index):
			var antes := _abertura()
			_dedos_na_tela[arrasto.index] = arrasto.position
			_andou += _abertura() - antes
			if absf(_andou) >= PASSO_DA_PINCA:
				_girar_roda(_andou > 0.0, (_dedos_na_tela.values()[0] + _dedos_na_tela.values()[1]) * 0.5)
				_andou = 0.0
			return
		_dedos_na_tela[arrasto.index] = arrasto.position
		if get_tree().get_nodes_in_group(ROLA_COM_O_DEDO).any(func(n: Node) -> bool: return (n as CanvasItem).is_visible_in_tree()):
			_andou += arrasto.relative.y
			if absf(_andou) >= PASSO_DA_ROLAGEM:
				_girar_roda(_andou > 0.0, arrasto.position)
				_andou = 0.0


func _abertura() -> float:
	return (_dedos_na_tela.values()[0] as Vector2).distance_to(_dedos_na_tela.values()[1])


func _girar_roda(para_cima: bool, onde: Vector2) -> void:
	for apertado: bool in [true, false]:
		var roda := InputEventMouseButton.new()
		roda.button_index = MOUSE_BUTTON_WHEEL_UP if para_cima else MOUSE_BUTTON_WHEEL_DOWN
		roda.pressed = apertado
		roda.position = onde
		roda.global_position = onde
		get_viewport().push_input(roda, true)


## O botão ou o direcional que atende neste ponto da tela (nulo = câmera).
func dono_do_ponto(ponto: Vector2) -> Control:
	var perto: BotaoDeToque = null
	var menor := INF
	for b: BotaoDeToque in _botoes.values() + _atalhos.values():
		if b.tem(ponto):
			# Alvos com folga se encostam: vale o de centro mais perto.
			var d := ponto.distance_to(b.position + b.size * 0.5) / b.size.x
			if d < menor:
				menor = d
				perto = b
	if perto:
		return perto
	var tela := _raiz.size
	return direcional if ponto.x < tela.x * LADO_DO_DIRECIONAL and ponto.y > tela.y * ALTO_DO_DIRECIONAL else null


func encostar(dedo: int, ponto: Vector2) -> void:
	levantar(dedo)
	var dono := dono_do_ponto(ponto)
	if dono is BotaoDeToque:
		if (dono as BotaoDeToque).dedo < 0:
			(dono as BotaoDeToque).apertar(dedo)
	elif dono == direcional:
		if direcional.dedo < 0:
			direcional.encostar(dedo, ponto)
	elif _dedo_da_camera < 0:
		_dedo_da_camera = dedo


func arrastar(dedo: int, ponto: Vector2, quanto: Vector2) -> void:
	if dedo == direcional.dedo:
		direcional.arrastar(ponto)
	elif dedo == _dedo_da_camera:
		var giro := quanto * GIRO_POR_PIXEL * Configuracoes.sensibilidade_mouse
		if momento == Momento.FASE and _fase.jogador and _fase.jogador.camera:
			_fase.jogador.camera.girar(giro)
		elif momento == Momento.MAPA:
			(_mapa as MapaMundi).camera.girar(giro)


func levantar(dedo: int) -> void:
	if dedo == direcional.dedo:
		direcional.soltar()
	if dedo == _dedo_da_camera:
		_dedo_da_camera = -1
	for b: BotaoDeToque in _botoes.values() + _atalhos.values():
		if b.dedo == dedo:
			b.soltar()


## Menu, carta ou cutscene abriu com o dedo na tela: nada fica apertado sozinho.
func soltar_tudo() -> void:
	if direcional.dedo >= 0:
		direcional.soltar()
	_dedo_da_camera = -1
	for b: BotaoDeToque in _botoes.values() + _atalhos.values():
		b.soltar()


# --- O aparelho ------------------------------------------------------------------------------------------
func _notification(o_que: int) -> void:
	match o_que:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_voltar()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			# Ligação, notificação, troca de aplicativo: o jogo pausa e guarda o que já foi feito.
			if not is_node_ready() or not OS.has_feature("mobile"):
				return
			soltar_tudo()
			if is_instance_valid(_fase) and _fase.is_inside_tree() and not get_tree().paused and _fase.pode_pausar():
				_fase.menu_pausa.abrir()
			if o_que == NOTIFICATION_APPLICATION_PAUSED:
				if is_instance_valid(_mapa) and _mapa is MapaMundi:
					(_mapa as MapaMundi).guardar()
				Salvamento.salvar()


## O gesto de voltar do Android é o ESC do teclado.
func _voltar() -> void:
	for apertado: bool in [true, false]:
		var tecla := InputEventKey.new()
		tecla.keycode = KEY_ESCAPE
		tecla.physical_keycode = KEY_ESCAPE
		tecla.pressed = apertado
		Input.parse_input_event(tecla)
