class_name MenuDeConfiguracoes
extends Control
## Configurações (abre por cima do menu principal ou da pausa): Áudio, Vídeo, Jogabilidade
## e Controles (redefinição de teclas com captura, restaurar padrão e guia de manobras).
## Toda alteração é aplicada e salva na hora.

signal fechado

var _abas: TabContainer
var _video: AbaDeVideo
var _lista_controles: VBoxContainer
var _botoes_apertados: Array = []
var _acao_capturando := ""
var _botao_capturando: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	add_child(TemaDaInterface.fundo_pixo(0.9, 23))
	var titulo := TemaDaInterface.titulo_pixo("CONFIGURAÇÕES", 56, Constantes.COR_CIANO)
	titulo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	TemaDaInterface.posicionar_no_centro(titulo, Vector2(-300, 4), Vector2(600, 0))
	titulo.rotation = deg_to_rad(-2.0)
	add_child(titulo)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 14)
	coluna.set_anchors_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(coluna, Vector2(-480, -262), Vector2(960, 594))
	add_child(coluna)
	_abas = TabContainer.new()
	_abas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(_abas)
	_abas.add_child(_aba_audio())
	_video = AbaDeVideo.new()
	_abas.add_child(_video)
	_abas.add_child(_aba_jogabilidade())
	_abas.add_child(_aba_toque() if Configuracoes.no_celular() else _aba_controles())
	_abas.add_child(_aba_manobras())
	var voltar := TemaDaInterface.botao("VOLTAR", fechar, 22)
	coluna.add_child(voltar)
	voltar.grab_focus.call_deferred()


func fechar() -> void:
	fechado.emit()
	queue_free()


func _input(evento: InputEvent) -> void:
	if _acao_capturando != "":
		var valido: bool = (evento is InputEventKey and evento.pressed and not evento.echo) \
			or (evento is InputEventMouseButton and evento.pressed and evento.button_index <= MOUSE_BUTTON_MIDDLE) \
			or evento is InputEventJoypadButton
		if not valido:
			return
		get_viewport().set_input_as_handled()
		if evento is InputEventKey and evento.keycode == KEY_ESCAPE:
			_acao_capturando = ""
			_reconstruir_controles()
			return
		if evento is InputEventJoypadButton:
			# Solta para valer: assim dá para gravar uma combinação (segurar LB e apertar RB).
			if evento.pressed:
				if not _botoes_apertados.has(int(evento.button_index)):
					_botoes_apertados.append(int(evento.button_index))
				_botao_capturando.text = " + ".join(_botoes_apertados.map(func(b: int) -> String: return Configuracoes.nome_do_botao(b)))
				return
			if _botoes_apertados.is_empty():
				return
			Configuracoes.redefinir_com_botoes(_acao_capturando, _botoes_apertados)
			_botoes_apertados.clear()
		else:
			Configuracoes.redefinir_acao(_acao_capturando, evento)
		Audio.tocar("compra", -6.0)
		_acao_capturando = ""
		_reconstruir_controles()
		return
	if evento.is_action_pressed("pausar") or evento.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _video.perguntando():
			_video.responder(false)
			return
		if _lista and is_instance_valid(_lista):
			_lista.voltar_pedido.emit()
			return
		fechar()


# --- Abas ---------------------------------------------------------------------------------------
func _nova_aba(nome: String) -> VBoxContainer:
	var rolagem := ScrollContainer.new()
	rolagem.follow_focus = true  # teclado e controle: a lista acompanha
	rolagem.name = nome
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var caixa := VBoxContainer.new()
	caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caixa.add_theme_constant_override("separation", 12)
	rolagem.add_child(caixa)
	return caixa


func _aba_audio() -> Control:
	var caixa := _nova_aba("Áudio")
	caixa.add_child(_deslizante("Volume geral", "volume_geral", 0.0, 1.0, 0.05, true))
	caixa.add_child(_deslizante("Música", "volume_musica", 0.0, 1.0, 0.05, true))
	caixa.add_child(_deslizante("Efeitos sonoros", "volume_efeitos", 0.0, 1.0, 0.05, true))
	caixa.add_child(_alternador("Som lo-fi (abafado, com grão de fita)", "som_lofi"))
	return caixa.get_parent()


func _aba_jogabilidade() -> Control:
	var caixa := _nova_aba("Jogo")
	caixa.add_child(_deslizante("Sensibilidade da câmera" if Configuracoes.no_celular() else "Sensibilidade do mouse", "sensibilidade_mouse", 0.2, 3.0, 0.05, false))
	caixa.add_child(_alternador("Inverter eixo Y da câmera", "inverter_y"))
	caixa.add_child(_alternador("Câmera segue o skate automaticamente", "camera_automatica"))
	caixa.add_child(_deslizante("Tremor de tela", "tremor_tela", 0.0, 1.5, 0.05, true))
	caixa.add_child(_alternador("Mostrar números de dano", "mostrar_numeros_dano"))
	caixa.add_child(_alternador("Mostrar tutorial na Fase 1", "mostrar_tutorial"))
	caixa.add_child(_alternador("Grind automático (cair em cima do corrimão já encaixa)", "grind_automatico"))
	caixa.add_child(_alternador("Reduzir efeitos (menos tremor, clarão e câmera lenta)", "reduzir_efeitos"))
	caixa.add_child(_seletor("Avisos na tela", "avisos_na_tela", ["Todos", "Só importantes"]))
	return caixa.get_parent()


func _aba_toque() -> Control:
	var caixa := _nova_aba("Toque")
	caixa.add_child(_deslizante("Tamanho dos botões", "tamanho_do_toque", 0.8, 1.2, 0.05, true))
	caixa.add_child(_deslizante("Quanto os botões aparecem", "opacidade_do_toque", 0.3, 1.0, 0.05, true))
	for frase: String in ["MÃO ESQUERDA: encoste e arraste para andar. Até a borda, rema forte. Cada direção também vale para as manobras.",
			"MÃO DIREITA: os botões. Arraste em qualquer lugar vazio para girar a câmera.",
			"MANOBRA: direção na esquerda, botão na direita. Exemplo: dedo para a esquerda e FLIP = Kickflip.",
			"CONTROLE BLUETOOTH: ligou, os botões da tela somem. Tocou na tela, eles voltam."]:
		var r := TemaDaInterface.rotulo(frase, 18, Constantes.COR_PRETO, false, 0)
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.custom_minimum_size.x = 860
		caixa.add_child(r)
	return caixa.get_parent()


func _aba_controles() -> Control:
	var caixa := _nova_aba("Controles")
	caixa.add_child(TemaDaInterface.rotulo("Clique em uma ação e pressione a nova tecla ou botão (ESC cancela). No controle vale também segurar um e apertar outro.", 16, Constantes.COR_CONCRETO_ESCURO, false, 0))
	_lista_controles = VBoxContainer.new()
	_lista_controles.add_theme_constant_override("separation", 4)
	caixa.add_child(_lista_controles)
	caixa.add_child(TemaDaInterface.botao("RESTAURAR PADRÃO", _restaurar_controles, 20))
	_reconstruir_controles()
	return caixa.get_parent()


func _aba_manobras() -> Control:
	var caixa := _nova_aba("Golpes")
	caixa.add_child(TemaDaInterface.rotulo_pixo("COMO SAI NA MÃO E NO SHAPE", 28, Constantes.COR_PRETO, 0))
	caixa.add_child(TemaDaInterface.rotulo(("Aponte as direções com a mão esquerda e finalize no botão." if Configuracoes.no_celular() else "Toque as direções (WASD ou setas) e finalize no botão.") + " O mesmo botão muda de função quando você desce do skate.", 17, Constantes.COR_CONCRETO_ESCURO, false, 0))
	for par in [["manobra_flip", "FLIP", "SOCO"], ["manobra_giro", "GIRO", "CHUTE"], ["manobra_grind", "GRIND", "SHAPE NA MÃO"], ["pular", "OLLIE", "PULO"]]:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 14)
		linha.add_child(TemaDaInterface.tecla(par[0], 48))
		linha.add_child(TemaDaInterface.selo("SKATE: " + par[1], Constantes.COR_CIANO, 17))
		linha.add_child(TemaDaInterface.selo("A PÉ: " + par[2], Constantes.COR_VERMELHO, 17, Constantes.COR_PAPEL))
		caixa.add_child(linha)
	caixa.add_child(TemaDaInterface.rotulo("Começa só com o ollie e o soco. Manobras, golpes e personagens novos saem das CONQUISTAS (abater zumbis, fazer combos, grindar...).", 17, Constantes.COR_PRETO, false, 0))
	caixa.add_child(TemaDaInterface.botao("ABRIR LISTA DE GOLPES", _abrir_lista, 24))
	return caixa.get_parent()


var _lista: ListaDeMovimentos


func _abrir_lista() -> void:
	_lista = ListaDeMovimentos.new()
	var fundo := TemaDaInterface.fundo_pixo(0.97, 41)
	add_child(fundo)
	fundo.add_child(_lista)
	_lista.voltar_pedido.connect(func():
		fundo.queue_free()
		_lista = null
	)
	_lista.focar.call_deferred()


# --- Componentes ---------------------------------------------------------------------------------
func _linha(texto: String) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 16)
	var rotulo := TemaDaInterface.rotulo(texto, 19, Constantes.COR_PRETO, false, 0)
	rotulo.custom_minimum_size = Vector2(430, 0)
	linha.add_child(rotulo)
	return linha


func _deslizante(texto: String, opcao: String, minimo: float, maximo: float, passo: float, percentual: bool) -> Control:
	var linha := _linha(texto)
	var deslizante := HSlider.new()
	deslizante.min_value = minimo
	deslizante.max_value = maximo
	deslizante.step = passo
	deslizante.value = float(Configuracoes.get(opcao))
	deslizante.custom_minimum_size = Vector2(320, 28)
	deslizante.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(deslizante)
	var valor := TemaDaInterface.rotulo("", 18, Constantes.COR_PRETO, true, 0)
	valor.custom_minimum_size = Vector2(80, 0)
	linha.add_child(valor)
	var atualizar := func(v: float):
		valor.text = ("%d%%" % roundi(v * 100.0)) if percentual else (FuncoesAuxiliares.numero_com_virgula(v, 2) + "×")
	atualizar.call(deslizante.value)
	deslizante.value_changed.connect(func(v: float):
		atualizar.call(v)
		Configuracoes.definir(opcao, v)
		if opcao == "volume_efeitos" or opcao == "volume_geral":
			Audio.tocar("selecionar", -6.0)
	)
	return linha


func _alternador(texto: String, opcao: String) -> Control:
	var linha := _linha(texto)
	var botao := CheckButton.new()
	botao.button_pressed = bool(Configuracoes.get(opcao))
	botao.text = "Ligado" if botao.button_pressed else "Desligado"
	botao.toggled.connect(func(ligado: bool):
		botao.text = "Ligado" if ligado else "Desligado"
		Audio.tocar("clique", -6.0)
		Configuracoes.definir(opcao, ligado)
	)
	linha.add_child(botao)
	return linha


func _seletor(texto: String, opcao: String, itens: Array) -> Control:
	var linha := _linha(texto)
	var seletor := OptionButton.new()
	for item in itens:
		seletor.add_item(item)
	seletor.selected = int(Configuracoes.get(opcao))
	seletor.custom_minimum_size = Vector2(240, 40)
	seletor.item_selected.connect(func(indice: int):
		Audio.tocar("clique", -6.0)
		Configuracoes.definir(opcao, indice)
	)
	linha.add_child(seletor)
	return linha


func _reconstruir_controles() -> void:
	for filho in _lista_controles.get_children():
		filho.queue_free()
	var recados: Array = Array(Configuracoes.recados_de_controles)
	for c: Array in Configuracoes.conflitos():
		recados.append("%s faz duas coisas: \"%s\" e \"%s\". Troque uma." % [c[2], Configuracoes.nome_da_acao(c[0]), Configuracoes.nome_da_acao(c[1])])
	for recado: String in recados:
		var aviso := TemaDaInterface.rotulo(recado, 18, Constantes.COR_VERMELHO)
		aviso.name = "Recado"
		aviso.add_theme_constant_override("outline_size", 0)
		aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		aviso.custom_minimum_size.x = 600
		_lista_controles.add_child(aviso)
	for acao in Configuracoes.acoes_redefiniveis():
		var linha := _linha(Configuracoes.nome_da_acao(acao))
		var botao := Button.new()
		botao.custom_minimum_size = Vector2(300, 40)
		botao.add_theme_font_size_override("font_size", 18)
		botao.text = "Pressione..." if _acao_capturando == acao else Configuracoes.texto_da_acao(acao) + ("  ·  " + Configuracoes.texto_do_controle(acao) if Configuracoes.texto_do_controle(acao) != "" else "")
		TemaDaInterface.vestir_botao(botao, TemaDaInterface.TipoDeBotao.COMUM, Vector4(20, 4, 20, 7))
		TemaDaInterface.dar_vida(botao)
		botao.pressed.connect(_capturar.bind(acao, botao))
		linha.add_child(botao)
		_lista_controles.add_child(linha)


func _capturar(acao: String, botao: Button) -> void:
	# Espera um quadro para o próprio clique não ser capturado como a nova tecla.
	await get_tree().process_frame
	_acao_capturando = acao
	_botao_capturando = botao
	_botoes_apertados.clear()
	botao.text = "Pressione uma tecla..."
	Audio.tocar("selecionar", -6.0)


func _restaurar_controles() -> void:
	Configuracoes.restaurar_controles_padrao()
	_reconstruir_controles()
