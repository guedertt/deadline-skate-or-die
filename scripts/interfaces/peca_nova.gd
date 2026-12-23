class_name PecaNova
extends CanvasLayer
## Mostra a peça que acabou de ser ganha: ela cai girando na tela, com a luz da raridade, por até 2 segundos
## (qualquer botão pula). A fila mora no salvamento, então nada se perde se a pessoa fechar o jogo.
## Na fase, só o que veio do chefe ou de um segredo aparece na hora (o jogo para); peça de desafio espera o
## resultado, a loja ou o mapa, para não cortar uma manobra no meio.

const DURACAO := 2.0
const ESPERA_PARA_PULAR := 0.3

## Devolve se agora pode aparecer uma peça ganha na hora / uma peça de desafio.
var pode_agora := Callable()
var pode_qualquer := Callable()

var mostrando: DadosDoComponente
var _tempo := 0.0
var _fundo: Control
var _eixo: Node3D
var _papel: Control
var _pausei := false


static func criar(pai: Node, qualquer: Callable, agora := Callable()) -> PecaNova:
	var tela := PecaNova.new()
	tela.name = "PecaNova"
	tela.layer = 90
	tela.pode_qualquer = qualquer
	tela.pode_agora = agora
	tela.process_mode = Node.PROCESS_MODE_ALWAYS
	pai.add_child(tela)
	return tela


func _exit_tree() -> void:
	_soltar_pausa()


func _process(delta: float) -> void:
	if mostrando == null:
		# As fitas novas passam na frente (FitasNovas).
		var qualquer: bool = pode_qualquer.is_valid() and pode_qualquer.call() and Salvamento.proxima_fita_a_mostrar() == ""
		var agora: bool = pode_agora.is_valid() and pode_agora.call()
		if qualquer or agora:
			var id := Salvamento.proxima_peca_a_mostrar(not qualquer)
			if id != "":
				_abrir(BancoDeDados.componente(StringName(id)))
		return
	_tempo += delta / maxf(Engine.time_scale, 0.01)
	_animar()
	if _tempo >= DURACAO:
		fechar()


func _input(evento: InputEvent) -> void:
	if mostrando == null:
		return
	var apertou: bool = (evento is InputEventKey or evento is InputEventMouseButton or evento is InputEventJoypadButton) and evento.is_pressed() and not evento.is_echo()
	if evento is InputEventMouse and not apertou:
		return
	get_viewport().set_input_as_handled()
	if apertou and _tempo > ESPERA_PARA_PULAR:
		fechar()


func _abrir(peca: DadosDoComponente) -> void:
	if peca == null:
		return
	mostrando = peca
	_tempo = 0.0
	if not get_tree().paused:
		get_tree().paused = true
		_pausei = true
	_fundo = Raios.new(peca.cor_da_raridade())
	add_child(_fundo)
	if DisplayServer.get_name() != "headless":
		_montar_peca(peca)
	_papel = VBoxContainer.new()
	_papel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_papel.offset_left = -330
	_papel.offset_right = 330
	_papel.offset_top = -190
	_papel.offset_bottom = -40
	_papel.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_papel)
	for par: Array in [[peca.nome_da_raridade().to_upper(), 26, peca.cor_da_raridade()], [peca.nome.to_upper(), 54, Constantes.COR_PAPEL]]:
		var l := TemaDaInterface.rotulo_pixo(par[0], par[1], par[2], 12)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_papel.add_child(l)
	var onde := TemaDaInterface.rotulo_marcador("tá na garagem", 20, Constantes.COR_PAPEL, 6)
	onde.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_papel.add_child(onde)
	_papel.pivot_offset = Vector2(330, 75)
	Audio.tocar("combo_especial", -4.0, 0.0)
	_animar()


func _montar_peca(peca: DadosDoComponente) -> void:
	var caixa := SubViewportContainer.new()
	caixa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caixa.stretch = true
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fundo.add_child(caixa)
	var tela := SubViewport.new()
	tela.own_world_3d = true
	tela.transparent_bg = true
	tela.gui_disable_input = true
	caixa.add_child(tela)
	tela.add_child(FotoDaPeca.luzes())
	var camera := Camera3D.new()
	camera.fov = 40.0
	camera.position = Vector3(0, 0, 2.6)
	tela.add_child(camera)
	_eixo = Node3D.new()
	tela.add_child(_eixo)
	var modelo := ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas().merged({peca.tipo: String(peca.id)}, true))
	modelo.position = Vector3(0, -0.12, 0)
	_eixo.add_child(modelo)


func _animar() -> void:
	var entra := clampf(_tempo / 0.45, 0.0, 1.0)
	var sai := clampf((_tempo - DURACAO + 0.25) / 0.25, 0.0, 1.0)
	if _eixo:
		var quica := 1.0 - pow(1.0 - entra, 3.0)
		_eixo.position.y = lerpf(2.2, 0.12, quica) + 0.08 * sin(clampf((_tempo - 0.45) * 9.0, 0.0, PI))
		# Cai rodando e termina com a estampa virada para quem olha.
		_eixo.rotation = Vector3(-PI * 0.5 + 0.25, 0, 0) + Vector3(TAU * 1.5 * (1.0 - quica), 0.5 * sin(_tempo * 2.0), 0.35)
	_papel.scale = Vector2.ONE * lerpf(1.6, 1.0, entra)
	_papel.modulate.a = entra * (1.0 - sai)
	_fundo.modulate.a = minf(entra * 2.0, 1.0) * (1.0 - sai)
	(_fundo as Raios).giro = 0.0 if Configuracoes.reduzir_efeitos else _tempo * 0.25
	_fundo.queue_redraw()


func fechar() -> void:
	if mostrando == null:
		return
	Salvamento.peca_mostrada(String(mostrando.id))
	mostrando = null
	_eixo = null
	for filho in get_children():
		filho.queue_free()
	_soltar_pausa()


func _soltar_pausa() -> void:
	if _pausei and is_inside_tree():
		get_tree().paused = false
	_pausei = false


## Papel rasgado escuro com raios de tinta na cor da raridade.
class Raios extends Control:
	var cor := Color.WHITE
	var giro := 0.0

	func _init(da_raridade: Color) -> void:
		cor = da_raridade
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.06, 0.07, 0.94))
		var c := size * Vector2(0.5, 0.42)
		for i in 14:
			var a := TAU * i / 14.0 + giro
			var l := 0.11 + 0.05 * (i % 3)
			var longe := size.length()
			draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a - l), sin(a - l)) * longe, c + Vector2(cos(a + l), sin(a + l)) * longe]), Color(cor, 0.2 + 0.08 * (i % 2)))
