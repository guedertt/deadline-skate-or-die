class_name PersonalizacaoDoSkate
extends Control
## Garagem: escolher, comprar e equipar shapes, trucks, rodas e rolamentos.
## A lista é de etiquetas de papel penduradas (miniatura da peça, nome inteiro e um carimbo:
## EQUIPADO, TENHO, preço, conquista ou estrelas). A peça selecionada aparece SOZINHA na vitrine
## 3D, grande e girando livre (arrastar gira, roda do mouse aproxima); o shape entra mostrando a
## parte de baixo (a estampa), onde a troca aparece mais. À direita, o que muda e o botão de ação.

@export var vitrine_path: NodePath

const CORES_DOS_TIPOS := {
	"deck": Constantes.COR_ROSA, "trucks": Constantes.COR_CIANO,
	"rodas": Constantes.COR_AMARELO, "rolamentos": Constantes.COR_VERDE_SPRAY,
}
const ICONES_DOS_TIPOS := {"deck": "extra_skate", "trucks": "resource_iron", "rodas": "extra_roda", "rolamentos": "token"}

var _vitrine: VitrineDoSkate
var _tipo_atual := "deck"
var _selecionada := ""
var _abas: GridContainer
var _lista: VBoxContainer
var _tipo_da_peca: PanelContainer
var _estado_da_peca: PanelContainer
var _nome: Label
var _descricao: Label
var _comparacao: VBoxContainer
var _perfil: VBoxContainer
var _botao_acao: Button
var _latinhas: Label
var _estrelas: PanelContainer
var _aviso: Label


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = TemaDaInterface.tema()
	_vitrine = get_node_or_null(vitrine_path) as VitrineDoSkate
	_montar()
	_selecionar_tipo("deck")
	Audio.tocar_musica("menu", 1.0)


func _montar() -> void:
	# Topo: título, latinhas, estrelas e voltar.
	var topo := HBoxContainer.new()
	topo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	topo.offset_left = 26
	topo.offset_right = -26
	topo.offset_top = 14
	topo.offset_bottom = 84
	topo.add_theme_constant_override("separation", 14)
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(topo)
	var titulo := TemaDaInterface.titulo_pixo("GARAGEM", 54, Constantes.COR_VERMELHO)
	titulo.rotation = deg_to_rad(-2.5)
	topo.add_child(titulo)
	var dica := TemaDaInterface.rotulo_marcador("escolhe a peça • arrasta pra girar • roda do mouse = zoom", 15, Constantes.COR_TEXTO, 4)
	dica.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dica.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(dica)
	var engrenagem := TemaDaInterface.icone_latinha(34)
	engrenagem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(engrenagem)
	_latinhas = TemaDaInterface.rotulo_pixo("", 34, Color(0.88, 0.9, 0.95), 8)
	_latinhas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(_latinhas)
	_estrelas = TemaDaInterface.selo("", Constantes.COR_AMARELO, 22)
	_estrelas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(_estrelas)
	var voltar := TemaDaInterface.botao("VOLTAR", _voltar, 20)
	voltar.custom_minimum_size = Vector2(150, 46)
	voltar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(voltar)

	_montar_coluna_das_pecas()
	_montar_coluna_dos_detalhes()


func _montar_coluna_das_pecas() -> void:
	# Sem painel atrás: as etiquetas ficam penduradas direto na parede da garagem.
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	coluna.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	coluna.offset_left = 26
	coluna.offset_right = 26 + 330
	coluna.offset_top = 96
	coluna.offset_bottom = -22
	add_child(coluna)
	_abas = GridContainer.new()
	_abas.columns = 2
	_abas.add_theme_constant_override("h_separation", 8)
	_abas.add_theme_constant_override("v_separation", 8)
	coluna.add_child(_abas)
	for tipo: String in Constantes.ORDEM_TIPOS_COMPONENTE:
		var aba := TemaDaInterface.botao(String(Constantes.NOMES_TIPO_COMPONENTE[tipo]).to_upper(), _selecionar_tipo.bind(tipo), 17)
		aba.name = tipo
		aba.icon = TemaDaInterface._textura(TemaDaInterface.PASTA_ICONES + ICONES_DOS_TIPOS[tipo] + ".png")
		aba.expand_icon = false
		aba.add_theme_constant_override("icon_max_width", 22)
		aba.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		aba.custom_minimum_size = Vector2(0, 42)
		_abas.add_child(aba)
	var rolagem := ScrollContainer.new()
	rolagem.follow_focus = true  # teclado e controle: a lista acompanha
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(_lista)


func _montar_coluna_dos_detalhes() -> void:
	var painel := TemaDaInterface.folha_colada()
	painel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	painel.offset_left = -26 - 350
	painel.offset_right = -26
	painel.offset_top = 96
	painel.offset_bottom = -104
	add_child(painel)
	# Os detalhes rolam se não couberem; o botão de ação fica fora, sempre inteiro embaixo.
	var rolagem := ScrollContainer.new()
	rolagem.follow_focus = true  # teclado e controle: a lista acompanha
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	painel.add_child(rolagem)
	var detalhes := VBoxContainer.new()
	detalhes.add_theme_constant_override("separation", 6)
	detalhes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(detalhes)
	var selos := HBoxContainer.new()
	selos.add_theme_constant_override("separation", 8)
	detalhes.add_child(selos)
	_tipo_da_peca = TemaDaInterface.selo("SHAPE", Constantes.COR_ROSA, 16)
	selos.add_child(_tipo_da_peca)
	_estado_da_peca = TemaDaInterface.selo("", Constantes.COR_VERDE_SPRAY, 16)
	selos.add_child(_estado_da_peca)
	_nome = TemaDaInterface.rotulo_pixo("", 34, Constantes.COR_PRETO, 0)
	_nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nome.custom_minimum_size = Vector2(318, 0)
	detalhes.add_child(_nome)
	_descricao = TemaDaInterface.rotulo("", 15, Constantes.COR_CONCRETO_ESCURO, false, 0)
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descricao.custom_minimum_size = Vector2(318, 0)
	detalhes.add_child(_descricao)
	detalhes.add_child(TemaDaInterface.rotulo_marcador("o que muda", 17, Constantes.COR_VERMELHO, 0))
	_comparacao = VBoxContainer.new()
	_comparacao.add_theme_constant_override("separation", 4)
	detalhes.add_child(_comparacao)
	detalhes.add_child(TemaDaInterface.rotulo_marcador("teu skate com ela", 17, Constantes.COR_VERMELHO, 0))
	_perfil = VBoxContainer.new()
	_perfil.add_theme_constant_override("separation", 3)
	detalhes.add_child(_perfil)
	_aviso = TemaDaInterface.rotulo_pixo("", 20, Constantes.COR_VERMELHO, 0)
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.custom_minimum_size = Vector2(318, 0)
	detalhes.add_child(_aviso)
	_botao_acao = TemaDaInterface.botao_principal("EQUIPAR", _acao, 24)
	_botao_acao.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_botao_acao.offset_left = -26 - 350
	_botao_acao.offset_right = -26
	_botao_acao.offset_top = -88
	_botao_acao.offset_bottom = -26
	_botao_acao.clip_text = false
	add_child(_botao_acao)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		_voltar()


func _voltar() -> void:
	Salvamento.salvar()
	Cenas.ir_para_menu()


func _vista(nome: String) -> void:
	if _vitrine:
		_vitrine.vista(nome)


func _selecionar_tipo(tipo: String) -> void:
	_tipo_atual = tipo
	for aba in _abas.get_children():
		var botao := aba as Button
		var ativa := botao.name == tipo
		TemaDaInterface.vestir_botao(botao, TemaDaInterface.TipoDeBotao.PRINCIPAL if ativa else TemaDaInterface.TipoDeBotao.COMUM, Vector4(12, 5, 12, 8))
		botao.add_theme_color_override("icon_normal_color", Constantes.COR_TINTA if ativa else Constantes.COR_PAPEL)
	_selecionada = Salvamento.peca_equipada(tipo)
	_aviso.text = ""
	_preencher_lista()
	_mostrar_detalhes()


func _preencher_lista() -> void:
	_latinhas.text = FuncoesAuxiliares.formatar_numero(Salvamento.latinhas())
	(_estrelas.get_node("Texto") as Label).text = "★ %d" % Salvamento.total_de_estrelas()
	# Teclado e controle: refazer a lista não pode deixar a tela sem nada escolhido.
	var foco := get_viewport().gui_get_focus_owner()
	var na_lista := foco == null or _lista.is_ancestor_of(foco)
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	for c in BancoDeDados.componentes_do_tipo(_tipo_atual):
		var item := _item_da_lista(c as DadosDoComponente)
		_lista.add_child(item)
		if na_lista and String((c as DadosDoComponente).id) == _selecionada:
			item.grab_focus.call_deferred()


## Uma etiqueta de papel pendurada por um barbante: miniatura da peça (nas cores dela), nome
## inteiro e um carimbo com o estado (EQUIPADO, TENHO, preço, conquista ou estrelas que faltam).
func _item_da_lista(comp: DadosDoComponente) -> Button:
	var id := String(comp.id)
	var equipada := Salvamento.peca_equipada(_tipo_atual) == id
	var possui := Salvamento.possui_peca(id) or equipada
	var conquista := SistemaDeComponentes.conquista_da_peca(id)
	var travada := not possui and (conquista != null or Salvamento.total_de_estrelas() < comp.estrelas_necessarias)
	var selecionada := id == _selecionada
	var indice := _lista.get_child_count()
	var botao := TemaDaInterface.botao("", _selecionar_peca.bind(id), 16)
	botao.custom_minimum_size = Vector2(0, 74)
	var papel := Constantes.COR_PAPEL if not travada else TemaDaInterface.COR_PAPEL_VELHO
	var cor_tipo: Color = CORES_DOS_TIPOS[_tipo_atual]
	var normal := TemaDaInterface.caixa_estilo(papel, Constantes.COR_AMARELO if selecionada else Color(0.55, 0.5, 0.42), 4 if selecionada else 1, 3, 8.0)
	normal.shadow_color = Color(0, 0, 0, 0.5)
	normal.shadow_size = 1
	normal.shadow_offset = Vector2(4, 4)
	normal.content_margin_left = 34
	var foco := normal.duplicate() as StyleBoxFlat
	foco.bg_color = papel.lightened(0.08)
	foco.border_color = cor_tipo
	foco.set_border_width_all(4)
	for estado in ["normal", "disabled"]:
		botao.add_theme_stylebox_override(estado, normal)
	for estado in ["hover", "focus", "pressed", "hover_pressed"]:
		botao.add_theme_stylebox_override(estado, foco)
	botao.pivot_offset = Vector2(150, 37)
	botao.rotation = deg_to_rad([-1.2, 0.8, -0.5, 1.1, -0.9][indice % 5])
	# Furo da etiqueta e o barbante saindo dele.
	var barbante := ColorRect.new()
	barbante.color = Color(0.85, 0.82, 0.7)
	barbante.position = Vector2(-10, 35)
	barbante.size = Vector2(24, 2)
	barbante.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botao.add_child(barbante)
	var furo := Panel.new()
	furo.add_theme_stylebox_override("panel", TemaDaInterface.caixa_estilo(Color(0.09, 0.09, 0.09), Color(0.5, 0.45, 0.36), 2, 8))
	furo.position = Vector2(10, 29)
	furo.size = Vector2(14, 14)
	furo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botao.add_child(furo)
	var linha := HBoxContainer.new()
	linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	linha.offset_left = 32
	linha.offset_right = -8
	linha.offset_top = 4
	linha.offset_bottom = -4
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botao.add_child(linha)
	var miniatura := MiniaturaDaPeca.new(_tipo_atual, comp.cor_primaria, comp.cor_secundaria, travada)
	miniatura.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(miniatura)
	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 2)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(coluna)
	var nome := Label.new()
	nome.text = comp.nome
	nome.add_theme_font_override("font", TemaDaInterface.fonte_texto())
	nome.add_theme_font_size_override("font_size", 18)
	nome.add_theme_color_override("font_color", Constantes.COR_PRETO if not travada else Color(0.25, 0.24, 0.22))
	nome.add_theme_constant_override("outline_size", 0)
	nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nome.max_lines_visible = 2
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(nome)
	var carimbo: Control
	if equipada:
		carimbo = _carimbo("EQUIPADO", Constantes.COR_VERDE_SPRAY.darkened(0.25))
	elif possui:
		carimbo = _carimbo("TENHO", Color(0.1, 0.45, 0.75))
	elif conquista != null:
		carimbo = _carimbo("CONQUISTA", Constantes.COR_LARANJA.darkened(0.2))
	elif travada:
		carimbo = _carimbo("★ %d" % comp.estrelas_necessarias, Color(0.35, 0.35, 0.34))
	else:
		var pode := Salvamento.latinhas() >= comp.preco
		carimbo = HBoxContainer.new()
		carimbo.add_theme_constant_override("separation", 4)
		carimbo.add_child(TemaDaInterface.icone_latinha(18))
		carimbo.add_child(_carimbo(FuncoesAuxiliares.formatar_numero(comp.preco), Constantes.COR_SANGUE if pode else Color(0.5, 0.42, 0.35)))
	carimbo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	carimbo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	coluna.add_child(carimbo)
	return botao


## Carimbo de tinta (borda e letra na mesma cor, papel aparecendo por dentro), meio torto.
func _carimbo(texto: String, cor: Color) -> PanelContainer:
	var caixa := PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(Color(cor, 0.08), Color(cor, 0.9), 2, 3, 5.0)
	estilo.content_margin_top = 0
	estilo.content_margin_bottom = 0
	caixa.add_theme_stylebox_override("panel", estilo)
	var r := TemaDaInterface.rotulo_pixo(texto, 15, cor, 0)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(r)
	caixa.rotation = deg_to_rad(-3.0)
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return caixa


func _selecionar_peca(id: String) -> void:
	_selecionada = id
	_aviso.text = ""
	_preencher_lista()
	_mostrar_detalhes()


func _pecas_previa() -> Dictionary:
	var pecas := ConstrutorDeSkate.pecas_equipadas()
	if _selecionada != "":
		pecas[_tipo_atual] = _selecionada
	return pecas


func _atualizar_vitrine() -> void:
	if _vitrine == null or _selecionada == "":
		return
	_vitrine.mostrar_peca(_tipo_atual, _selecionada, _pecas_previa())
	# O shape sempre entra de baixo pra cima: a estampa é o que muda de um para o outro.
	if _tipo_atual == "deck":
		_vitrine.vista("baixo")


func _mostrar_detalhes() -> void:
	var comp := BancoDeDados.componente(StringName(_selecionada))
	if comp == null:
		return
	_atualizar_vitrine()
	var cor_tipo: Color = CORES_DOS_TIPOS[_tipo_atual]
	_definir_selo(_tipo_da_peca, String(Constantes.NOMES_TIPO_COMPONENTE[_tipo_atual]).to_upper(), cor_tipo)
	var equipada := Salvamento.peca_equipada(_tipo_atual) == _selecionada
	if equipada:
		_definir_selo(_estado_da_peca, "EQUIPADA", Constantes.COR_VERDE_SPRAY)
	elif Salvamento.possui_peca(_selecionada):
		_definir_selo(_estado_da_peca, "NA GARAGEM", Constantes.COR_CIANO)
	else:
		_definir_selo(_estado_da_peca, "À VENDA", Constantes.COR_AMARELO)
	_nome.text = comp.nome.to_upper()
	_descricao.text = comp.descricao
	_preencher_comparacao(equipada)
	_preencher_perfil()
	_atualizar_botao(comp)


func _definir_selo(selo: PanelContainer, texto: String, cor: Color) -> void:
	(selo.get_node("Texto") as Label).text = texto
	selo.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(cor, Constantes.COR_TINTA, 3, 4, TemaDaInterface.INCLINACAO, 8))


## Selos verdes (melhora) e vermelhos (piora) com o quanto cada atributo muda.
func _preencher_comparacao(equipada: bool) -> void:
	for filho in _comparacao.get_children():
		_comparacao.remove_child(filho)
		filho.queue_free()
	var diferenca := AtributosDoSkate.diferenca_ao_trocar(ConstrutorDeSkate.pecas_equipadas(), _tipo_atual, _selecionada)
	if diferenca.is_empty():
		var texto := "é a que tá no teu skate" if equipada else "nada muda: igual à equipada"
		_comparacao.add_child(TemaDaInterface.rotulo(texto, 15, Constantes.COR_CONCRETO_ESCURO, false, 0))
		return
	var fluxo := HFlowContainer.new()
	fluxo.add_theme_constant_override("h_separation", 6)
	fluxo.add_theme_constant_override("v_separation", 6)
	_comparacao.add_child(fluxo)
	for chave in diferenca:
		var valor: float = diferenca[chave]
		var melhor := valor > 0.0
		if chave in ["peso"]:
			melhor = not melhor
		var nome: String = Constantes.NOMES_ATRIBUTOS.get(chave, chave)
		var selo := TemaDaInterface.selo("%s %s" % [FuncoesAuxiliares.formatar_atributo(chave, valor), nome.to_upper()],
			Constantes.COR_VERDE_SPRAY if melhor else Constantes.COR_ROSA, 14)
		fluxo.add_child(selo)


## Perfil do skate com a peça: a parte que melhora aparece em verde e a que piora, em vermelho.
func _preencher_perfil() -> void:
	for filho in _perfil.get_children():
		_perfil.remove_child(filho)
		filho.queue_free()
	var atual := AtributosDoSkate.perfil_para_exibicao(ConstrutorDeSkate.pecas_equipadas())
	var previa := AtributosDoSkate.perfil_para_exibicao(_pecas_previa())
	for nome in previa:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		var rotulo := TemaDaInterface.rotulo_marcador(String(nome).to_lower(), 14, Constantes.COR_PRETO, 0)
		rotulo.custom_minimum_size = Vector2(108, 0)
		linha.add_child(rotulo)
		var barra := BarraDeAtributo.new(float(atual[nome]), float(previa[nome]))
		barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		linha.add_child(barra)
		_perfil.add_child(linha)


func _atualizar_botao(comp: DadosDoComponente) -> void:
	var id := String(comp.id)
	_botao_acao.disabled = false
	_botao_acao.icon = null
	var ativo := true
	if Salvamento.peca_equipada(_tipo_atual) == id:
		_botao_acao.text = "TÁ NO SKATE"
		_botao_acao.disabled = true
	elif Salvamento.possui_peca(id):
		_botao_acao.text = "EQUIPAR"
	elif SistemaDeComponentes.conquista_da_peca(id) != null:
		_botao_acao.text = "CONQUISTA: %s" % SistemaDeComponentes.conquista_da_peca(id).nome.to_upper()
		ativo = false
	elif Salvamento.total_de_estrelas() < comp.estrelas_necessarias:
		_botao_acao.text = "PRECISA DE ★ %d" % comp.estrelas_necessarias
		ativo = false
	else:
		_botao_acao.text = "COMPRAR  %s" % FuncoesAuxiliares.formatar_numero(comp.preco)
		TemaDaInterface.com_latinha(_botao_acao)
		ativo = Salvamento.latinhas() >= comp.preco
	TemaDaInterface.pintar_principal(_botao_acao, ativo)


func _acao() -> void:
	var comp := BancoDeDados.componente(StringName(_selecionada))
	if comp == null:
		return
	if Salvamento.possui_peca(_selecionada):
		if SistemaDeComponentes.equipar(_selecionada):
			_aviso.text = "%s no skate!" % comp.nome.to_upper()
			_aviso.add_theme_color_override("font_color", Constantes.COR_PRETO)
			Audio.tocar("compra", -2.0)
	else:
		var resultado := SistemaDeComponentes.comprar(_selecionada)
		_aviso.text = SistemaDeComponentes.mensagem(resultado)
		if resultado == SistemaDeComponentes.Resultado.OK:
			SistemaDeComponentes.equipar(_selecionada)
			_aviso.text = "%s comprada e no skate!" % comp.nome.to_upper()
			_aviso.add_theme_color_override("font_color", Constantes.COR_PRETO)
			Audio.tocar("compra", 0.0)
		else:
			_aviso.add_theme_color_override("font_color", Constantes.COR_ROSA)
			Audio.tocar("erro", -2.0)
	Salvamento.salvar()
	_preencher_lista()
	_mostrar_detalhes()


## Barra inclinada do perfil: parte comum em creme, ganho em verde e perda em vermelho riscado.
class BarraDeAtributo extends Control:
	const INCLINACAO := 6.0
	var atual := 0.5
	var previa := 0.5

	func _init(valor_atual: float, valor_previa: float) -> void:
		atual = clampf(valor_atual, 0.0, 1.0)
		previa = clampf(valor_previa, 0.0, 1.0)
		custom_minimum_size = Vector2(150, 15)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var largura := size.x - INCLINACAO
		_trecho(0.0, largura, Constantes.COR_TINTA)
		_trecho(0.0, largura * minf(atual, previa), Color(0.93, 0.88, 0.78))
		if previa > atual + 0.001:
			_trecho(largura * atual, largura * previa, Constantes.COR_VERDE_SPRAY)
		elif previa < atual - 0.001:
			_trecho(largura * previa, largura * atual, Constantes.COR_SANGUE)
			var x := largura * previa
			while x < largura * atual:
				draw_line(Vector2(x + INCLINACAO, 1), Vector2(x + 3.0, size.y - 1), Color(0, 0, 0, 0.45), 2.0)
				x += 6.0
		# Gomos a cada 10% e contorno.
		for i in range(1, 10):
			var gx := largura * i / 10.0
			draw_line(Vector2(gx + INCLINACAO, 0), Vector2(gx, size.y), Color(0, 0, 0, 0.35), 1.0)
		var contorno := PackedVector2Array([Vector2(INCLINACAO, 0), Vector2(size.x, 0), Vector2(largura, size.y), Vector2(0, size.y), Vector2(INCLINACAO, 0)])
		draw_polyline(contorno, Constantes.COR_TINTA, 2.0)

	func _trecho(x0: float, x1: float, cor: Color) -> void:
		if x1 - x0 < 0.5:
			return
		draw_colored_polygon(PackedVector2Array([Vector2(x0 + INCLINACAO, 0), Vector2(x1 + INCLINACAO, 0),
			Vector2(x1, size.y), Vector2(x0, size.y)]), cor)


## Desenho pequeno da peça nas cores dela: shape (de baixo, com a estampa), truck, roda ou rolamento.
class MiniaturaDaPeca extends Control:
	var tipo := "deck"
	var cor := Color.WHITE
	var cor2 := Color.BLACK
	var travada := false

	func _init(tipo_peca: String, primaria: Color, secundaria: Color, bloqueada: bool) -> void:
		tipo = tipo_peca
		cor = primaria if not bloqueada else Color(0.4, 0.4, 0.39)
		cor2 = secundaria if not bloqueada else Color(0.3, 0.3, 0.29)
		travada = bloqueada
		custom_minimum_size = Vector2(46, 56)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var tinta := Constantes.COR_TINTA
		var c := size * 0.5
		match tipo:
			"deck":
				var r := Rect2(c.x - 11, 3, 22, size.y - 6)
				draw_rect(r.grow(2), tinta)
				draw_rect(r, cor)
				draw_circle(Vector2(c.x, r.position.y + 2), 11, cor)
				draw_circle(Vector2(c.x, r.end.y - 2), 11, cor)
				draw_rect(Rect2(c.x - 11, c.y - 8, 22, 6), cor2)
				draw_rect(Rect2(c.x - 11, c.y + 4, 22, 4), cor2)
			"trucks":
				draw_rect(Rect2(c.x - 18, c.y - 4, 36, 8), tinta)
				draw_rect(Rect2(c.x - 17, c.y - 3, 34, 6), cor)
				draw_rect(Rect2(c.x - 5, c.y - 16, 10, 14), tinta)
				draw_rect(Rect2(c.x - 4, c.y - 15, 8, 12), cor2)
				draw_rect(Rect2(c.x - 3, c.y + 3, 6, 10), cor.darkened(0.3))
			"rodas":
				draw_circle(c, 19, tinta)
				draw_circle(c, 17, cor)
				draw_circle(c, 8, cor2)
				draw_circle(c, 3, tinta)
			_:
				draw_circle(c, 16, tinta)
				draw_circle(c, 14, cor)
				draw_circle(c, 9, cor2)
				draw_circle(c, 5, Color(0.1, 0.1, 0.1))
				for i in 6:
					var a := TAU * i / 6.0
					draw_circle(c + Vector2(cos(a), sin(a)) * 11.5, 1.6, Color(0.85, 0.85, 0.82))
		if travada:
			var cadeado := TemaDaInterface._textura(TemaDaInterface.PASTA_ICONES + "lock_closed.png")
			if cadeado:
				draw_texture_rect(cadeado, Rect2(c - Vector2(12, 12), Vector2(24, 24)), false, tinta)
