class_name CartaoDoTutorial
extends Control
## Cartão do tutorial no HUD (lado esquerdo, abaixo da vida): papel colado com "TUTORIAL n/total",
## título em pixo, explicação curta, as teclas do passo e o atalho para pular. Ao concluir um
## passo, carimba "BOA!" antes de trocar. Ouve Eventos.tutorial_passo / _passo_concluido / _encerrado.

var _cartao: PanelContainer
var _contador: PanelContainer
var _titulo: Label
var _texto: Label
var _teclas: HBoxContainer
var _carimbo: PanelContainer
var _pontos: HBoxContainer
var _total := 0
var _frase := ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_CENTER_LEFT)
	TemaDaInterface.posicionar_no_centro(self, Vector2(22, -74), Vector2(400, 0))
	if Configuracoes.no_celular():
		# A mão esquerda fica onde o cartão ficava: ele sobe para o lado do planeta.
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		position = Vector2(Toque.margens().x + 312.0, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_montar()
	Eventos.tutorial_passo.connect(_ao_passo)
	Eventos.dispositivo_alterado.connect(func(_c: bool) -> void: _texto.text = TeclaDeSucata.com_teclas(_frase))
	Eventos.tutorial_passo_concluido.connect(_ao_concluir)
	Eventos.tutorial_encerrado.connect(_ao_encerrar)


func _montar() -> void:
	_cartao = PanelContainer.new()
	_cartao.add_theme_stylebox_override("panel", TemaDaInterface.papel_colado())
	_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartao.custom_minimum_size = Vector2(400, 0)
	_cartao.rotation = deg_to_rad(-1.0)
	add_child(_cartao)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 6)
	_cartao.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	coluna.add_child(topo)
	_contador = TemaDaInterface.selo("TUTORIAL 1/8", Constantes.COR_VERDE_SPRAY, 18)
	topo.add_child(_contador)
	_pontos = HBoxContainer.new()
	_pontos.add_theme_constant_override("separation", 4)
	_pontos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(_pontos)
	_titulo = TemaDaInterface.rotulo_pixo("REMA!", 34, Constantes.COR_PRETO, 0)
	coluna.add_child(_titulo)
	_texto = TemaDaInterface.rotulo("", 18, Constantes.COR_PRETO, false, 0)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(360, 0)
	_texto.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	coluna.add_child(_texto)
	_teclas = HBoxContainer.new()
	_teclas.add_theme_constant_override("separation", 6)
	var linha := HBoxContainer.new()
	coluna.add_child(linha)
	linha.add_child(_teclas)
	_teclas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rodape := HBoxContainer.new()
	rodape.add_theme_constant_override("separation", 6)
	rodape.size_flags_vertical = Control.SIZE_SHRINK_END
	linha.add_child(rodape)
	rodape.add_child(TemaDaInterface.tecla("pular_tutorial", 44.0 if Configuracoes.no_celular() else 26.0))
	var pular := TemaDaInterface.rotulo_marcador("pular tutorial", 15, Constantes.COR_CONCRETO_ESCURO, 0)
	pular.visible = not Configuracoes.no_celular()
	pular.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rodape.add_child(pular)
	_carimbo = TemaDaInterface.selo("BOA!", Constantes.COR_VERDE_ACIDO, 40, Constantes.COR_TINTA, -0.2)
	_carimbo.visible = false
	_carimbo.position = Vector2(250, 30)
	add_child(_carimbo)


func _ao_passo(indice: int, total: int, titulo: String, texto: String, acoes: PackedStringArray) -> void:
	visible = true
	_total = total
	(_contador.get_node("Texto") as Label).text = "TUTORIAL %d/%d" % [indice + 1, total]
	_titulo.text = titulo
	_frase = texto
	_texto.text = TeclaDeSucata.com_teclas(texto)
	for filho in _teclas.get_children():
		filho.queue_free()
	for acao in acoes:
		_teclas.add_child(TemaDaInterface.tecla(acao, 34.0))
	for filho in _pontos.get_children():
		filho.queue_free()
	for i in total:
		var ponto := ColorRect.new()
		ponto.custom_minimum_size = Vector2(12, 12)
		ponto.color = Constantes.COR_VERMELHO if i == indice else (Constantes.COR_PRETO if i < indice else Color(Constantes.COR_PRETO, 0.2))
		_pontos.add_child(ponto)
	# Entra deslizando da esquerda.
	_cartao.pivot_offset = Vector2(0, 40)
	_cartao.position.x = -440
	_cartao.modulate.a = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(_cartao, "position:x", 0.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_cartao, "modulate:a", 1.0, 0.2)


## Área ocupada na tela (vazia sem tutorial), para o resto do HUD desviar.
func area() -> Rect2:
	return _cartao.get_global_rect() if visible else Rect2()


func _process(_delta: float) -> void:
	# O PanelContainer só cresce: se sobrou largura de um texto anterior, volta ao mínimo.
	if visible and _cartao.size.x > _cartao.get_combined_minimum_size().x + 1.0:
		_cartao.reset_size()


func _ao_concluir(_indice: int) -> void:
	_carimbo.visible = true
	_carimbo.pivot_offset = _carimbo.size * 0.5
	_carimbo.scale = Vector2(2.2, 2.2)
	_carimbo.modulate.a = 1.0
	_carimbo.rotation_degrees = -12.0
	var tween := create_tween()
	tween.tween_property(_carimbo, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.5)
	tween.tween_property(_carimbo, "modulate:a", 0.0, 0.25)


func _ao_encerrar(_pulado: bool) -> void:
	var tween := create_tween()
	tween.tween_property(_cartao, "position:x", -460.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void: visible = false)
