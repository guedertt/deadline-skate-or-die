class_name ContadorDeFps
extends CanvasLayer
## Quadros por segundo no canto de cima, no meio-esquerda: só o número, ou o detalhado (tempo de quadro, o pior do último
## segundo e zumbis na tela). Criado pelas Configuracoes; some quando a opção é "Não".

const INTERVALO := 0.5

var _texto: Label
var _tempo := 0.0
var _quadros := 0
var _pior := 0.0


func _init() -> void:
	name = "ContadorDeFps"
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_texto = Label.new()
	_texto.name = "Texto"
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.position = Vector2(236, 6)
	_texto.add_theme_font_size_override("font_size", 16)
	_texto.add_theme_color_override("font_color", Constantes.COR_VERDE_ACIDO)
	_texto.add_theme_color_override("font_outline_color", Color.BLACK)
	_texto.add_theme_constant_override("outline_size", 5)
	add_child(_texto)


func _process(delta: float) -> void:
	# O tempo do motor muda na câmera lenta; aqui vale o relógio.
	var real := delta / maxf(Engine.time_scale, 0.001)
	_tempo += real
	_quadros += 1
	_pior = maxf(_pior, real)
	if _tempo < INTERVALO:
		return
	var fps := roundi(_quadros / _tempo)
	_texto.text = "%d FPS" % fps
	if Configuracoes.mostrar_fps == 2:
		_texto.text += " · %s ms · pior %s ms · %d zumbis" % [FuncoesAuxiliares.numero_com_virgula(1000.0 * _tempo / _quadros, 1),
			FuncoesAuxiliares.numero_com_virgula(_pior * 1000.0, 1), get_tree().get_node_count_in_group(Constantes.GRUPO_INIMIGOS)]
	_tempo = 0.0
	_quadros = 0
	_pior = 0.0
