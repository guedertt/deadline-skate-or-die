class_name TelaDoSucateiro
extends Control
## Banca do sucateiro: pausa o jogo e mostra até 3 mercadorias (adesivos com ícone, nome,
## efeito e preço em latinhas). Teclas 1–3 ou clique compram; Esc ou E saem.

var _sucateiro: Sucateiro
var _cartas: HBoxContainer
var _saldo: Label
var _pausou := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	add_child(TemaDaInterface.fundo_escuro(0.66))
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 12)
	add_child(coluna)
	var titulo := TemaDaInterface.titulo_pixo("SUCATEIRO", 64, Constantes.COR_AMARELO)
	titulo.rotation = deg_to_rad(-2.0)
	titulo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.add_child(titulo)
	var fala := TemaDaInterface.rotulo_marcador("\"Tudo original, garoto. Só aceito latinha.\"", 20, Constantes.COR_PAPEL, 5)
	fala.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(fala)
	var linha_saldo := HBoxContainer.new()
	linha_saldo.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_saldo.add_theme_constant_override("separation", 8)
	coluna.add_child(linha_saldo)
	linha_saldo.add_child(TemaDaInterface.icone_latinha(34))
	_saldo = TemaDaInterface.rotulo_xerox("", 30, Constantes.COR_VERDE_ACIDO, 3)
	linha_saldo.add_child(_saldo)
	coluna.add_child(TemaDaInterface.espacador(6))
	_cartas = HBoxContainer.new()
	_cartas.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartas.add_theme_constant_override("separation", 22)
	coluna.add_child(_cartas)
	coluna.add_child(TemaDaInterface.espacador(8))
	var sair := TemaDaInterface.botao("SAIR", fechar, 24)
	sair.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sair.custom_minimum_size = Vector2(240, 48)
	coluna.add_child(sair)


func abrir(sucateiro: Sucateiro) -> void:
	_sucateiro = sucateiro
	_pausou = not get_tree().paused
	get_tree().paused = true
	Audio.tocar("selecionar", -4.0)
	_montar_cartas()


func _montar_cartas() -> void:
	for filho in _cartas.get_children():
		filho.queue_free()
	_saldo.text = str(Corrida.latinhas_coletadas)
	var i := 0
	for id: String in _sucateiro.estoque:
		i += 1
		_cartas.add_child(_carta(id, i))
	if _sucateiro.estoque.is_empty():
		_cartas.add_child(TemaDaInterface.rotulo_marcador("Acabou a mercadoria. Volta depois.", 22, Constantes.COR_PAPEL))


func _carta(id: String, numero: int) -> Button:
	var dados: Array = Sucateiro.MERCADORIAS[id]
	var preco := Sucateiro.preco(id)
	var da_pra := Corrida.latinhas_coletadas >= preco
	var b := Button.new()
	b.custom_minimum_size = Vector2(260, 300)
	b.focus_mode = Control.FOCUS_ALL
	for estado: String in TemaDaInterface.ESTADOS_DO_BOTAO:
		var nome_do_estado: String = TemaDaInterface.ESTADOS_DO_BOTAO[estado]
		b.add_theme_stylebox_override(estado, Sucata3D.estilo(Sucata3D.Peca.PAPELAO, nome_do_estado if da_pra or nome_do_estado != "normal" else "desligado", numero))
	TemaDaInterface.dar_vida(b)
	b.rotation = deg_to_rad([-2.0, 1.5, -1.0][(numero - 1) % 3])
	b.pressed.connect(_comprar.bind(id, b))
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.offset_left = 14
	coluna.offset_right = -14
	coluna.offset_top = 12
	coluna.offset_bottom = -12
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 8)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(coluna)
	var tecla := TemaDaInterface.selo(str(numero), Constantes.COR_PRETO, 18, Constantes.COR_PAPEL)
	tecla.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	coluna.add_child(tecla)
	var icone := TemaDaInterface.icone_pixel(String(dados[3]), 72, not da_pra) if TemaDaInterface.existe_icone_pixel(String(dados[3])) \
		else TemaDaInterface.icone(String(dados[3]), 64, Constantes.COR_TINTA)
	icone.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.add_child(icone)
	var nome := TemaDaInterface.rotulo(String(dados[0]), 22, Constantes.COR_TINTA, true, 0)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(nome)
	var descricao := TemaDaInterface.rotulo(String(dados[1]), 16, Constantes.COR_TINTA, false, 0)
	descricao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(descricao)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(TemaDaInterface.icone_latinha(28))
	linha.add_child(TemaDaInterface.rotulo(str(preco), 26, Constantes.COR_TINTA if da_pra else Constantes.COR_VERMELHO, true, 0))
	coluna.add_child(linha)
	return b


func _comprar(id: String, carta: Button) -> void:
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if j == null or _sucateiro == null:
		return
	if _sucateiro.vender(id, j):
		Audio.tocar("compra", 0.0)
		_montar_cartas()
		# Fitas abrem a escolha de melhoria: fecha a banca para a tela de melhorias aparecer.
		if id.begins_with("fita"):
			fechar()
	else:
		Audio.tocar("erro", -4.0)
		var t := carta.create_tween()
		var x := carta.position.x
		for k in 4:
			t.tween_property(carta, "position:x", x + (8.0 if k % 2 == 0 else -8.0), 0.04)
		t.tween_property(carta, "position:x", x, 0.04)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausar") or evento.is_action_pressed("interagir"):
		get_viewport().set_input_as_handled()
		fechar()
		return
	for i in 3:
		if evento.is_action_pressed("escolha_%d" % (i + 1)) and _sucateiro and i < _sucateiro.estoque.size():
			get_viewport().set_input_as_handled()
			var carta := _cartas.get_child(i) as Button
			_comprar(_sucateiro.estoque[i], carta)
			return


func fechar() -> void:
	if _pausou:
		get_tree().paused = false
	Audio.tocar("clique", -4.0)
	queue_free()
