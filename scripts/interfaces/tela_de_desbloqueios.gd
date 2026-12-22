class_name TelaDeDesbloqueios
extends Control
## Oficina do Sucateiro: gasta latinhas (moeda permanente) em melhorias permanentes de
## atributos, que valem para todas as corridas. Algumas exigem estrelas das fases.
## (Manobras, golpes e personagens agora saem das CONQUISTAS; personagens também podem ser
## comprados na seleção de skatista.)

var _grade: GridContainer
var _latinhas: Label
var _aviso: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	add_child(TemaDaInterface.fundo_pixo(0.95, 73))
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 28)
	add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	margem.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 16)
	coluna.add_child(topo)
	var titulo := TemaDaInterface.titulo_pixo("OFICINA DO SUCATEIRO", 54, Constantes.COR_VERMELHO)
	titulo.rotation = deg_to_rad(-2.0)
	topo.add_child(titulo)
	var vao := Control.new()
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(vao)
	topo.add_child(TemaDaInterface.icone_latinha(40))
	_latinhas = TemaDaInterface.rotulo_pixo("", 40, Color(0.88, 0.9, 0.95), 8)
	_latinhas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(_latinhas)
	var estrelas := TemaDaInterface.selo("★ %d" % Salvamento.total_de_estrelas(), Constantes.COR_AMARELO, 24)
	estrelas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(estrelas)
	var voltar := TemaDaInterface.botao("VOLTAR", queue_free, 22, Constantes.COR_ROSA)
	voltar.custom_minimum_size = Vector2(200, 52)
	voltar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(voltar)
	var sub := HBoxContainer.new()
	coluna.add_child(sub)
	var explicacao := TemaDaInterface.rotulo_marcador("melhorias pra sempre, em todas as corridas. manobras e skatistas saem das conquistas.", 16, Constantes.COR_TEXTO, 4)
	explicacao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub.add_child(explicacao)
	_aviso = TemaDaInterface.rotulo_pixo("", 24, Constantes.COR_VERDE_SPRAY, 6)
	sub.add_child(_aviso)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)
	_grade = GridContainer.new()
	_grade.columns = 4
	_grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grade.add_theme_constant_override("h_separation", 14)
	_grade.add_theme_constant_override("v_separation", 14)
	rolagem.add_child(_grade)
	_preencher()
	voltar.grab_focus.call_deferred()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		queue_free()


func _preencher() -> void:
	_latinhas.text = FuncoesAuxiliares.formatar_numero(Salvamento.latinhas())
	for filho in _grade.get_children():
		_grade.remove_child(filho)
		filho.queue_free()
	for p in BancoDeDados.melhorias_permanentes():
		_grade.add_child(_cartao(p))


func _cartao(dados: DadosDaMelhoriaPermanente) -> Control:
	var nivel := Salvamento.nivel_permanente(dados.id)
	var maximo := nivel >= dados.nivel_maximo
	var travada := Salvamento.total_de_estrelas() < dados.estrelas_necessarias
	var chave: String = dados.efeitos.keys()[0] if not dados.efeitos.is_empty() else ""
	var ficha: Array = TelaDeMelhorias.FICHA_DO_ATRIBUTO.get(chave, ["hexagon_question", ""])
	var cor := [Constantes.COR_CONCRETO_CLARO, Constantes.COR_VERMELHO, Constantes.COR_VERDE_ACIDO, Constantes.COR_PAPEL][hash(dados.id) % 4] as Color
	var painel := PanelContainer.new()
	painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	painel.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(Color(0.12, 0.12, 0.12, 0.97),
		Constantes.COR_VERDE_SPRAY if maximo else Constantes.COR_TINTA, 5, 7, 0.04, 14))
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	painel.add_child(coluna)
	var mancha := PanelContainer.new()
	mancha.add_theme_stylebox_override("panel", TemaDaInterface.caixa_estilo(cor if not travada else Color(0.31, 0.31, 0.3), Constantes.COR_TINTA, 4, 40, 10))
	mancha.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if TemaDaInterface.existe_icone_pixel("oficina_" + String(dados.id)):
		mancha.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		mancha.add_child(TemaDaInterface.icone_pixel("travado" if travada else "oficina_" + String(dados.id), 64))
	else:
		mancha.add_child(TemaDaInterface.icone(ficha[0] if not travada else "lock_closed", 44, Constantes.COR_TINTA))
	coluna.add_child(mancha)
	# Nome numa linha só (nomes longos diminuem a letra): todos os cartões ficam com a mesma altura.
	var nome := TemaDaInterface.rotulo_pixo(dados.nome, 20 if dados.nome.length() <= 15 else 16, Color.WHITE, 6)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.custom_minimum_size = Vector2(240, 30)
	nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	coluna.add_child(nome)
	# Bolinhas de nível.
	var bolinhas := HBoxContainer.new()
	bolinhas.alignment = BoxContainer.ALIGNMENT_CENTER
	bolinhas.add_theme_constant_override("separation", 4)
	coluna.add_child(bolinhas)
	for i in dados.nivel_maximo:
		var ponto := Panel.new()
		ponto.custom_minimum_size = Vector2(20, 12)
		ponto.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(cor if i < nivel else Color(0.24, 0.24, 0.23), Constantes.COR_TINTA, 2, 2, 0.3, 0))
		bolinhas.add_child(ponto)
	# Efeito por nível.
	for efeito in dados.efeitos:
		var f: Array = TelaDeMelhorias.FICHA_DO_ATRIBUTO.get(efeito, ["hexagon_question", String(efeito).to_upper()])
		var linha := HBoxContainer.new()
		linha.alignment = BoxContainer.ALIGNMENT_CENTER
		linha.add_theme_constant_override("separation", 6)
		linha.add_child(TemaDaInterface.rotulo(FuncoesAuxiliares.formatar_atributo(efeito, float(dados.efeitos[efeito])), 22, Constantes.COR_VERDE_SPRAY, true, 5))
		linha.add_child(TemaDaInterface.rotulo_marcador(f[1] + " / NÍVEL", 13, Constantes.COR_TEXTO, 4))
		coluna.add_child(linha)
	var descricao := TemaDaInterface.rotulo(dados.descricao, 13, Constantes.COR_TEXTO_SECUNDARIO, false, 3)
	descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	descricao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	descricao.custom_minimum_size = Vector2(240, 0)
	coluna.add_child(descricao)
	# Empurra o botão para o pé do cartão (alinhado entre cartões da mesma linha).
	var mola := Control.new()
	mola.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(mola)
	var botao: Button
	if maximo:
		botao = TemaDaInterface.botao("NO MÁXIMO" if dados.nivel_maximo > 1 else "COMPRADO", func(): Audio.tocar("erro", -8.0), 18)
		botao.disabled = true
	elif travada:
		botao = TemaDaInterface.botao("PRECISA ★ %d" % dados.estrelas_necessarias, _comprar.bind(dados), 18)
	else:
		var custo := dados.custo_do_nivel(nivel)
		var pode := Salvamento.latinhas() >= custo
		botao = TemaDaInterface.botao("%s" % FuncoesAuxiliares.formatar_numero(custo), _comprar.bind(dados), 22)
		TemaDaInterface.pintar_principal(botao, pode)
		TemaDaInterface.com_latinha(botao)
	coluna.add_child(botao)
	return painel


func _comprar(dados: DadosDaMelhoriaPermanente) -> void:
	var nivel := Salvamento.nivel_permanente(dados.id)
	if nivel >= dados.nivel_maximo:
		return
	if Salvamento.total_de_estrelas() < dados.estrelas_necessarias:
		_avisar("PRECISA DE %d ESTRELAS" % dados.estrelas_necessarias, false)
		return
	if not Salvamento.gastar_latinhas(dados.custo_do_nivel(nivel)):
		_avisar("FALTAM LATINHAS", false)
		return
	Salvamento.definir_nivel_permanente(dados.id, nivel + 1)
	Salvamento.incrementar("desbloqueios")
	Salvamento.salvar()
	_avisar("%s NÍVEL %d!" % [dados.nome, nivel + 1], true)
	_preencher()


func _avisar(texto: String, sucesso: bool) -> void:
	_aviso.text = texto
	_aviso.add_theme_color_override("font_color", Constantes.COR_VERDE_SPRAY if sucesso else Constantes.COR_ROSA)
	Audio.tocar("compra" if sucesso else "erro", -2.0)
