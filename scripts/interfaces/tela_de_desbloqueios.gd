class_name TelaDeDesbloqueios
extends Control
## Oficina do Sucateiro: gasta latinhas (moeda permanente) em melhorias que valem para todas as corridas.
## A bancada 3D (BancadaDaOficina) mostra uma peça por melhoria; o papelão de baixo conta a escolhida.
## Algumas exigem estrelas das fases. Manobras vêm em fita; skatistas, de conquista ou compra na seleção.

const PAPELAO := Rect2(150, 582, 980, 126)

var bancada: BancadaDaOficina
var melhorias: Array[DadosDaMelhoriaPermanente] = []
var botoes: Array[Button] = []

var _escolhida := 0
var _latinhas: Label
var _nome: Label
var _descricao: Label
var _efeito: Label
var _comprar_botao: Button


func _ready() -> void:
	BaseFixa.prender(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	bancada = BancadaDaOficina.new()
	add_child(bancada)
	for p: DadosDaMelhoriaPermanente in BancoDeDados.melhorias_permanentes():
		var b := Palco3D.botao_invisivel(bancada.por(p), String(p.id))
		b.focus_entered.connect(_escolher.bind(melhorias.size()))
		b.mouse_entered.connect(b.grab_focus)
		b.pressed.connect(_comprar.bind(p))
		add_child(b)
		melhorias.append(p)
		botoes.append(b)
	var voltar := _montar_topo()
	_montar_papelao()
	_ligar_vizinhos(voltar)
	_preencher()
	botoes[0].grab_focus.call_deferred()


func _montar_topo() -> Button:
	var titulo := TemaDaInterface.titulo_pixo("OFICINA", 50, Constantes.COR_VERMELHO)
	titulo.position = Vector2(22, 8)
	titulo.size = Vector2(260, 70)
	titulo.rotation = deg_to_rad(-2.0)
	add_child(titulo)
	var conta := HBoxContainer.new()
	conta.alignment = BoxContainer.ALIGNMENT_END
	conta.position = Vector2(700, 14)
	conta.size = Vector2(390, 52)
	conta.add_theme_constant_override("separation", 12)
	conta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(conta)
	conta.add_child(TemaDaInterface.icone_latinha(40))
	_latinhas = TemaDaInterface.rotulo_pixo("", 38, Constantes.COR_PAPEL, 8)
	conta.add_child(_latinhas)
	var estrelas := TemaDaInterface.selo("★ %d" % Salvamento.total_de_estrelas(), Constantes.COR_AMARELO, 22)
	estrelas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	conta.add_child(estrelas)
	var voltar := TemaDaInterface.botao("VOLTAR", queue_free, 18)
	voltar.position = Vector2(1112, 16)
	voltar.custom_minimum_size = Vector2(150, 50)
	add_child(voltar)
	return voltar


func _montar_papelao() -> void:
	var papelao := TemaDaInterface.folha_colada(Color("c39a63"))
	papelao.position = PAPELAO.position
	papelao.custom_minimum_size = PAPELAO.size
	papelao.size = PAPELAO.size
	add_child(papelao)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 20)
	papelao.add_child(linha)
	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 0)
	linha.add_child(coluna)
	_nome = TemaDaInterface.rotulo("", 28, Constantes.COR_TINTA, true, 0)
	coluna.add_child(_nome)
	_descricao = TemaDaInterface.rotulo("", 17, Constantes.COR_TINTA, false, 0)
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(_descricao)
	_efeito = TemaDaInterface.rotulo_marcador("", 20, Color(0.62, 0.07, 0.05), 0)
	coluna.add_child(_efeito)
	_comprar_botao = TemaDaInterface.botao_principal("APERTAR", func() -> void: _comprar(melhorias[_escolhida]), 22)
	_comprar_botao.custom_minimum_size = Vector2(290, 66)
	_comprar_botao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(_comprar_botao)


func _ligar_vizinhos(voltar: Button) -> void:
	var n := botoes.size()
	for i in n:
		var b := botoes[i]
		var coluna := i % BancadaDaOficina.COLUNAS
		b.focus_neighbor_left = b.get_path_to(botoes[i - 1] if coluna > 0 else b)
		b.focus_neighbor_right = b.get_path_to(botoes[i + 1] if coluna < BancadaDaOficina.COLUNAS - 1 and i + 1 < n else b)
		b.focus_neighbor_top = b.get_path_to(botoes[i - BancadaDaOficina.COLUNAS] if i >= BancadaDaOficina.COLUNAS else voltar)
		b.focus_neighbor_bottom = b.get_path_to(botoes[i + BancadaDaOficina.COLUNAS] if i + BancadaDaOficina.COLUNAS < n else _comprar_botao)
	voltar.focus_neighbor_bottom = voltar.get_path_to(botoes[BancadaDaOficina.COLUNAS - 1])


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		queue_free()


func _escolher(i: int) -> void:
	if i != _escolhida:
		Audio.tocar("madeira_foco", -10.0)
	_escolhida = i
	bancada.escolher(i)
	# Subindo do botão de comprar, volta para a mesma peça.
	_comprar_botao.focus_neighbor_top = _comprar_botao.get_path_to(botoes[i])
	_escrever()


func _preencher() -> void:
	_latinhas.text = FuncoesAuxiliares.formatar_numero(Salvamento.latinhas())
	for i in melhorias.size():
		var d := melhorias[i]
		var nivel := Salvamento.nivel_permanente(d.id)
		bancada.atualizar(i, nivel, _preco_a_giz(d, nivel), _da_pra(d, nivel), travada(d))
	_escrever()


static func travada(d: DadosDaMelhoriaPermanente) -> bool:
	return Salvamento.total_de_estrelas() < d.estrelas_necessarias


static func _da_pra(d: DadosDaMelhoriaPermanente, nivel: int) -> bool:
	return nivel >= d.nivel_maximo or (not travada(d) and Salvamento.latinhas() >= d.custo_do_nivel(nivel))


static func _preco_a_giz(d: DadosDaMelhoriaPermanente, nivel: int) -> String:
	if nivel >= d.nivel_maximo:
		return "PRONTO"
	return "★ %d" % d.estrelas_necessarias if travada(d) else FuncoesAuxiliares.formatar_numero(d.custo_do_nivel(nivel))


func _escrever() -> void:
	var d := melhorias[_escolhida]
	var nivel := Salvamento.nivel_permanente(d.id)
	_nome.text = "%s  ·  NÍVEL %d DE %d" % [d.nome.to_upper(), nivel, d.nivel_maximo]
	_descricao.text = d.descricao
	_efeito.text = texto_do_efeito(d, nivel)
	if nivel >= d.nivel_maximo:
		_comprar_botao.text = "NO MÁXIMO"
	elif travada(d):
		_comprar_botao.text = "PRECISA DE ★ %d" % d.estrelas_necessarias
	else:
		_comprar_botao.text = "APERTAR  ·  %s" % FuncoesAuxiliares.formatar_numero(d.custo_do_nivel(nivel))
	TemaDaInterface.pintar_principal(_comprar_botao, _da_pra(d, nivel) and nivel < d.nivel_maximo)


## "HOJE +20 VIDA → +30": o que já tem e o que o próximo parafuso dá.
static func texto_do_efeito(d: DadosDaMelhoriaPermanente, nivel: int) -> String:
	var partes: PackedStringArray = []
	for efeito: String in d.efeitos:
		var quanto := float(d.efeitos[efeito])
		var nome: String = (TelaDeMelhorias.FICHA_DO_ATRIBUTO.get(efeito, ["", efeito.to_upper()]) as Array)[1]
		if nivel >= d.nivel_maximo:
			partes.append("%s %s" % [FuncoesAuxiliares.formatar_atributo(efeito, quanto * nivel), nome])
		elif nivel == 0:
			partes.append("VAI DAR %s %s" % [FuncoesAuxiliares.formatar_atributo(efeito, quanto), nome])
		else:
			partes.append("HOJE %s %s, DEPOIS %s" % [FuncoesAuxiliares.formatar_atributo(efeito, quanto * nivel), nome, FuncoesAuxiliares.formatar_atributo(efeito, quanto * (nivel + 1))])
	return " · ".join(partes)


func _comprar(dados: DadosDaMelhoriaPermanente) -> void:
	var i := melhorias.find(dados)
	var nivel := Salvamento.nivel_permanente(dados.id)
	if nivel >= dados.nivel_maximo:
		Audio.tocar("erro", -10.0)
		return
	if travada(dados) or not Salvamento.gastar_latinhas(dados.custo_do_nivel(nivel)):
		bancada.escorregar(i)
		return
	Salvamento.definir_nivel_permanente(dados.id, nivel + 1)
	Salvamento.incrementar("desbloqueios")
	Salvamento.salvar()
	bancada.apertar(i)
	_preencher()
