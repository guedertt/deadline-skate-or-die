class_name PersonalizacaoDoSkate
extends Control
## Garagem: escolher, comprar e equipar shapes, trucks, rodas, rolamentos e lixas.
## A lista é um mural de etiquetas de papel, duas por linha: foto 3D da peça, nome, raridade escrita na cor dela e
## um carimbo (NO SKATE, TENHO, preço...). O que não é teu nem está à venda aparece em silhueta, com a dica de
## como conseguir. Dois filtros: raridade e "tenho / não tenho". A peça escolhida aparece SOZINHA na vitrine 3D
## (arrastar gira, roda do mouse aproxima); à direita, o que muda, o conjunto dela, VER EM AÇÃO e o botão.

@export var vitrine_path: NodePath

const CORES_DOS_TIPOS := {
	"deck": Constantes.COR_ROSA, "trucks": Constantes.COR_CIANO,
	"rodas": Constantes.COR_AMARELO, "rolamentos": Constantes.COR_VERDE_SPRAY, "lixa": Constantes.COR_LARANJA,
}
const ICONES_DOS_TIPOS := {"deck": "extra_skate", "trucks": "resource_iron", "rodas": "extra_roda", "rolamentos": "token", "lixa": "campfire"}
enum Posse { TODAS, TENHO, FALTA }
const NOME_DA_POSSE := ["TENHO E NÃO TENHO", "SÓ O QUE TENHO", "SÓ O QUE FALTA"]
## Manobra que a filmadora mostra em VER EM AÇÃO: gira o shape inteiro, então dá para ver rastro e partes soltas.
const MANOBRA_DA_FITA := &"kickflip"

var _vitrine: VitrineDoSkate
var _tipo_atual := "deck"
var _selecionada := ""
var _abas: GridContainer
var _lista: GridContainer
var _rolagem: ScrollContainer
var _filtros: HBoxContainer
var _filtro_da_posse: Button
var _vazia: Label
var _raridade := -1
var _posse := Posse.TODAS
var _fotografo: FotoDaPeca
var _raridade_da_peca: Label
var _conjunto: VBoxContainer
var _ver: Button
var _filmadora: Filmadora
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
	_fotografo = FotoDaPeca.new()
	add_child(_fotografo)
	_fotografo.pronta.connect(_por_foto)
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
	var dica := TemaDaInterface.rotulo_marcador("escolhe a peça • arrasta pra girar • " + ("dois dedos = zoom" if Configuracoes.no_celular() else "roda do mouse = zoom"), 15, Constantes.COR_TEXTO, 4)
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
	coluna.add_theme_constant_override("separation", 7)
	coluna.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	coluna.offset_left = 26
	coluna.offset_right = 26 + 360
	coluna.offset_top = 96
	coluna.offset_bottom = -22
	add_child(coluna)
	_abas = GridContainer.new()
	_abas.columns = 3
	_abas.add_theme_constant_override("h_separation", 6)
	_abas.add_theme_constant_override("v_separation", 6)
	coluna.add_child(_abas)
	for tipo: String in Constantes.ORDEM_TIPOS_COMPONENTE:
		var aba := TemaDaInterface.botao(String(Constantes.NOMES_TIPO_COMPONENTE[tipo]).to_upper(), _selecionar_tipo.bind(tipo), 15)
		aba.name = tipo
		aba.icon = TemaDaInterface._textura(TemaDaInterface.PASTA_ICONES + ICONES_DOS_TIPOS[tipo] + ".png")
		aba.expand_icon = false
		aba.add_theme_constant_override("icon_max_width", 18)
		aba.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		aba.custom_minimum_size = Vector2(0, 38)
		_abas.add_child(aba)
	# Filtros: um tampão de tinta por raridade (com a inicial dela) e o de posse.
	_filtros = HBoxContainer.new()
	_filtros.add_theme_constant_override("separation", 5)
	coluna.add_child(_filtros)
	for r in DadosDoComponente.NOME_DA_RARIDADE.size():
		var f := TemaDaInterface.botao(String(DadosDoComponente.NOME_DA_RARIDADE[r]).to_upper(), _filtrar_raridade.bind(r), 12)
		f.custom_minimum_size = Vector2(0, 28)
		f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_filtros.add_child(f)
	_filtro_da_posse = TemaDaInterface.botao("", _trocar_posse, 14)
	_filtro_da_posse.custom_minimum_size = Vector2(0, 28)
	coluna.add_child(_filtro_da_posse)
	_rolagem = ScrollContainer.new()
	_rolagem.follow_focus = true  # teclado e controle: a lista acompanha
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(_rolagem)
	var dentro := VBoxContainer.new()
	dentro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(dentro)
	_lista = GridContainer.new()
	_lista.columns = 2
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("h_separation", 8)
	_lista.add_theme_constant_override("v_separation", 8)
	dentro.add_child(_lista)
	_vazia = TemaDaInterface.rotulo_marcador("nada aqui com esse filtro", 18, Constantes.COR_PAPEL, 5)
	_vazia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dentro.add_child(_vazia)


func _montar_coluna_dos_detalhes() -> void:
	var painel := TemaDaInterface.folha_colada()
	painel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	painel.offset_left = -26 - 350
	painel.offset_right = -26
	painel.offset_top = 96
	painel.offset_bottom = -150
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
	_raridade_da_peca = TemaDaInterface.rotulo_pixo("", 20, Constantes.COR_PRETO, 0)
	detalhes.add_child(_raridade_da_peca)
	_descricao = TemaDaInterface.rotulo("", 15, Constantes.COR_CONCRETO_ESCURO, false, 0)
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descricao.custom_minimum_size = Vector2(318, 0)
	detalhes.add_child(_descricao)
	detalhes.add_child(TemaDaInterface.rotulo_marcador("o que muda", 17, Constantes.COR_VERMELHO, 0))
	_comparacao = VBoxContainer.new()
	_comparacao.add_theme_constant_override("separation", 4)
	detalhes.add_child(_comparacao)
	_conjunto = VBoxContainer.new()
	_conjunto.add_theme_constant_override("separation", 2)
	detalhes.add_child(_conjunto)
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
	_ver = TemaDaInterface.botao("VER EM AÇÃO", _ver_em_acao, 19)
	_ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_ver.offset_left = -26 - 350
	_ver.offset_right = -26
	_ver.offset_top = -140
	_ver.offset_bottom = -96
	add_child(_ver)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		if _filmadora:
			_fechar_filmadora()
		else:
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
	_selecionada = Salvamento.peca_equipada(tipo)
	_aviso.text = ""
	_preencher_lista()
	_mostrar_detalhes()


func _filtrar_raridade(qual: int) -> void:
	_raridade = -1 if _raridade == qual else qual
	_preencher_lista()


func _trocar_posse() -> void:
	_posse = (_posse + 1) % Posse.size() as Posse
	_preencher_lista()


## Peças da aba que passam nos filtros, da mais comum à mais rara.
func pecas_na_lista() -> Array[DadosDoComponente]:
	var lista: Array[DadosDoComponente] = []
	for c: DadosDoComponente in BancoDeDados.componentes_do_tipo(_tipo_atual):
		var tenho := Salvamento.possui_peca(c.id)
		if (_raridade >= 0 and c.raridade != _raridade) or (_posse == Posse.TENHO and not tenho) or (_posse == Posse.FALTA and tenho):
			continue
		lista.append(c)
	var ordem := {}
	for i in lista.size():
		ordem[lista[i].id] = lista[i].raridade * 1000000 + (0 if lista[i].inicial else 1) + mini(lista[i].preco, 99999) * 5 + i
	lista.sort_custom(func(a: DadosDoComponente, b: DadosDoComponente) -> bool: return ordem[a.id] < ordem[b.id])
	return lista


func _vestir_filtros() -> void:
	for r in _filtros.get_child_count():
		var f := _filtros.get_child(r) as Button
		var cor: Color = DadosDoComponente.COR_DA_RARIDADE[r]
		var ligado := _raridade == r
		var estilo := TemaDaInterface.caixa_estilo(cor if ligado else Constantes.COR_PAPEL, cor.darkened(0.25), 3, 2, 3.0)
		for estado in ["normal", "hover", "pressed", "hover_pressed"]:
			f.add_theme_stylebox_override(estado, estilo)
		var aceso := estilo.duplicate() as StyleBoxFlat
		aceso.border_color = Constantes.COR_AMARELO
		f.add_theme_stylebox_override("focus", aceso)
		var tinta := Constantes.COR_PRETO if ligado and cor.get_luminance() > 0.35 or not ligado else Constantes.COR_PAPEL
		for nome in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			f.add_theme_color_override(nome, tinta)
	_filtro_da_posse.text = NOME_DA_POSSE[_posse]


func _preencher_lista() -> void:
	_latinhas.text = FuncoesAuxiliares.formatar_numero(Salvamento.latinhas())
	(_estrelas.get_node("Texto") as Label).text = "★ %d" % Salvamento.total_de_estrelas()
	_vestir_filtros()
	# Teclado e controle: refazer a lista não pode deixar a tela sem nada escolhido.
	var foco := get_viewport().gui_get_focus_owner()
	var na_lista := foco == null or _lista.is_ancestor_of(foco)
	_fotografo.esvaziar()
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	for c in pecas_na_lista():
		var item := _item_da_lista(c)
		_lista.add_child(item)
		if na_lista and String(c.id) == _selecionada:
			item.grab_focus.call_deferred()
	_vazia.visible = _lista.get_child_count() == 0
	_ligar_setas()


## Precisa de conquista, achado ou estrelas, então não dá para comprar agora.
static func _travada(comp: DadosDoComponente) -> bool:
	return not Salvamento.possui_peca(comp.id) and (comp.eh_achado() or SistemaDeComponentes.conquista_da_peca(String(comp.id)) != null
		or Salvamento.total_de_estrelas() < comp.estrelas_necessarias)


## Uma etiqueta de papel presa com fita: foto 3D da peça sobre a cor da raridade, nome, raridade e o carimbo do
## estado (NO SKATE, TENHO, preço, DESAFIO, SEGREDO ou estrelas que faltam).
func _item_da_lista(comp: DadosDoComponente) -> Button:
	var id := String(comp.id)
	var travada := _travada(comp)
	var botao := TemaDaInterface.botao("", _selecionar_peca.bind(id), 16)
	botao.name = id
	botao.custom_minimum_size = Vector2(168, 142)
	botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	botao.pivot_offset = Vector2(84, 71)
	botao.rotation = deg_to_rad([-0.9, 0.7, 0.5, -0.6, 0.9][_lista.get_child_count() % 5])
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
	coluna.add_theme_constant_override("separation", 0)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botao.add_child(coluna)
	var quadro := PanelContainer.new()
	var cor := comp.cor_da_raridade()
	quadro.add_theme_stylebox_override("panel", TemaDaInterface.caixa_estilo(cor.lerp(Constantes.COR_PAPEL, 0.45) if not travada else cor.lerp(Color(0.42, 0.4, 0.38), 0.6), cor.darkened(0.2), 2, 2, 2.0))
	quadro.custom_minimum_size = Vector2(0, 76)
	quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(quadro)
	var foto := TextureRect.new()
	foto.name = "Foto"
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foto.modulate = Color(0.07, 0.06, 0.08) if travada else Color.WHITE
	quadro.add_child(foto)
	botao.set_meta("foto", foto)
	var guardada := FotoDaPeca.guardada(id)
	if guardada:
		foto.texture = guardada
	else:
		var reserva := MiniaturaDaPeca.new(_tipo_atual, comp.cor_primaria, comp.cor_secundaria, travada)
		reserva.name = "Reserva"
		quadro.add_child(reserva)
		_fotografo.pedir(comp)
	var nome := TemaDaInterface.rotulo(comp.nome, 15, Constantes.COR_PRETO, false, 0)
	nome.clip_text = true
	nome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(nome)
	var pe := HBoxContainer.new()
	pe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(pe)
	var raridade := TemaDaInterface.rotulo_pixo(comp.nome_da_raridade().to_upper(), 12, cor.darkened(0.35), 0)
	raridade.clip_text = true
	raridade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	raridade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pe.add_child(raridade)
	pe.add_child(_carimbo_do_estado(comp))
	_vestir_item(botao, comp)
	return botao


func _carimbo_do_estado(comp: DadosDoComponente) -> Control:
	var id := String(comp.id)
	if Salvamento.peca_equipada(_tipo_atual) == id:
		return _carimbo("NO SKATE", Constantes.COR_VERDE_SPRAY.darkened(0.45))
	if Salvamento.possui_peca(id):
		return _carimbo("TENHO", Color(0.1, 0.4, 0.68))
	if comp.eh_achado():
		return _carimbo("SEGREDO", Color(0.3, 0.26, 0.28))
	if SistemaDeComponentes.conquista_da_peca(id) != null:
		return _carimbo("DESAFIO", Constantes.COR_LARANJA.darkened(0.35))
	if Salvamento.total_de_estrelas() < comp.estrelas_necessarias:
		return _carimbo("★ %d" % comp.estrelas_necessarias, Color(0.35, 0.35, 0.34))
	var preco := HBoxContainer.new()
	preco.add_theme_constant_override("separation", 3)
	preco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preco.add_child(TemaDaInterface.icone_latinha(16))
	preco.add_child(_carimbo(FuncoesAuxiliares.formatar_numero(comp.preco), Constantes.COR_SANGUE if Salvamento.latinhas() >= comp.preco else Color(0.5, 0.42, 0.35)))
	return preco


## Papel da etiqueta: a escolhida ganha a borda grossa amarela.
func _vestir_item(botao: Button, comp: DadosDoComponente) -> void:
	var escolhida := String(comp.id) == _selecionada
	var papel := TemaDaInterface.COR_PAPEL_VELHO if _travada(comp) else Constantes.COR_PAPEL
	var normal := TemaDaInterface.caixa_estilo(papel, Constantes.COR_AMARELO if escolhida else Color(0.55, 0.5, 0.42), 4 if escolhida else 1, 2, 5.0)
	normal.shadow_color = Color(0, 0, 0, 0.5)
	normal.shadow_size = 1
	normal.shadow_offset = Vector2(4, 4)
	var foco := normal.duplicate() as StyleBoxFlat
	foco.bg_color = papel.lightened(0.08)
	foco.border_color = CORES_DOS_TIPOS[_tipo_atual]
	foco.set_border_width_all(4)
	for estado in ["normal", "disabled"]:
		botao.add_theme_stylebox_override(estado, normal)
	for estado in ["hover", "focus", "pressed", "hover_pressed"]:
		botao.add_theme_stylebox_override(estado, foco)


func _por_foto(id: String, foto: Texture2D) -> void:
	var item := _lista.get_node_or_null(id)
	if item:
		var quadro := item.get_meta("foto") as TextureRect
		quadro.texture = foto
		var reserva := quadro.get_parent().get_node_or_null("Reserva")
		if reserva:
			reserva.queue_free()


## Carimbo de tinta (borda e letra na mesma cor, papel aparecendo por dentro), meio torto.
func _carimbo(texto: String, cor: Color) -> PanelContainer:
	var caixa := PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(Color(cor, 0.08), Color(cor, 0.9), 2, 3, 5.0)
	estilo.content_margin_top = 0
	estilo.content_margin_bottom = 0
	caixa.add_theme_stylebox_override("panel", estilo)
	var r := TemaDaInterface.rotulo_pixo(texto, 12, cor, 0)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(r)
	caixa.rotation = deg_to_rad(-3.0)
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return caixa


func _selecionar_peca(id: String) -> void:
	_selecionada = id
	_aviso.text = ""
	for item in _lista.get_children():
		_vestir_item(item as Button, BancoDeDados.componente(StringName(item.name)))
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
	# O shape sempre entra de baixo pra cima: a estampa é o que muda de um para o outro. A lixa, por cima.
	if _tipo_atual in ["deck", "lixa"]:
		_vitrine.vista("baixo" if _tipo_atual == "deck" else "cima")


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
	elif _travada(comp):
		_definir_selo(_estado_da_peca, "NÃO ACHOU" if comp.eh_achado() else "TRANCADA", Constantes.COR_LARANJA)
	else:
		_definir_selo(_estado_da_peca, "À VENDA", Constantes.COR_AMARELO)
	_nome.text = comp.nome.to_upper()
	# A palavra mais comprida cabe inteira na linha (EFERVESCENTE).
	var tamanho := 34
	for palavra in _nome.text.split(" "):
		while tamanho > 20 and _nome.get_theme_font("font").get_string_size(palavra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x > 296.0:
			tamanho -= 1
	_nome.add_theme_font_size_override("font_size", tamanho)
	_raridade_da_peca.text = comp.nome_da_raridade().to_upper()
	_raridade_da_peca.add_theme_color_override("font_color", comp.cor_da_raridade().darkened(0.35))
	var dica := SistemaDeComponentes.como_conseguir(comp) if _travada(comp) else ""
	_descricao.text = comp.descricao if dica == "" else "%s\n%s" % [comp.descricao, dica]
	_ver.visible = _tipo_atual != "rolamentos"
	_preencher_conjunto(comp)
	_preencher_comparacao(equipada)
	_preencher_perfil()
	_atualizar_botao(comp)
	_ligar_setas()


## Da coluna da direita do mural, a seta vai para o botão da peça (ou VER EM AÇÃO, se não há o que fazer com
## ela); de lá, volta para a peça escolhida.
func _ligar_setas() -> void:
	var itens := _lista.get_children()
	if itens.is_empty():
		return
	var volta := _lista.get_node_or_null(NodePath(_selecionada)) as Control
	if volta == null:
		volta = itens[0]
	var destino: Control = _ver if _botao_acao.disabled and _ver.visible else _botao_acao
	for i in itens.size():
		if i % 2 == 1 or i == itens.size() - 1:
			(itens[i] as Control).focus_neighbor_right = itens[i].get_path_to(destino)
	for botao: Button in [_ver, _botao_acao]:
		botao.focus_neighbor_left = botao.get_path_to(volta)
	_ver.focus_neighbor_bottom = _ver.get_path_to(_ver if _botao_acao.disabled else _botao_acao)
	_botao_acao.focus_neighbor_top = _botao_acao.get_path_to(_ver if _ver.visible else _botao_acao)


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
			Constantes.COR_VERDE_SPRAY if melhor else Constantes.COR_ROSA, 14 if nome.length() < 24 else 11)
		fluxo.add_child(selo)


## Conjunto da peça: o nome, o bônus e o que ainda falta pôr no skate para ele acender.
func _preencher_conjunto(comp: DadosDoComponente) -> void:
	for filho in _conjunto.get_children():
		_conjunto.remove_child(filho)
		filho.queue_free()
	_conjunto.visible = comp.conjunto != ""
	if comp.conjunto == "":
		return
	var dados: Dictionary = ConjuntosDePecas.CONJUNTOS[comp.conjunto]
	var bonus: Dictionary = dados["bonus"]
	var chave: String = bonus.keys()[0]
	_conjunto.add_child(TemaDaInterface.rotulo_marcador("conjunto %s: %s %s" % [String(dados["nome"]).to_lower(), FuncoesAuxiliares.formatar_atributo(chave, bonus[chave]),
		String(Constantes.NOMES_ATRIBUTOS[chave]).to_lower()], 15, Constantes.COR_VERMELHO, 0))
	var faltam := ConjuntosDePecas.faltam(comp.conjunto, _pecas_previa())
	if faltam.is_empty():
		_conjunto.add_child(TemaDaInterface.rotulo("completo: as rodas acendem!", 15, Constantes.COR_PRETO, true, 0))
	for item in faltam:
		var peca: DadosDoComponente = item["peca"]
		_conjunto.add_child(TemaDaInterface.rotulo("falta: %s%s" % [peca.nome, " (tenho)" if item["tenho"] else ""], 14, Constantes.COR_CONCRETO_ESCURO, false, 0))


# --- VER EM AÇÃO --------------------------------------------------------------------------------------------------
## Filmadora com o skatista mandando uma manobra em cima da peça escolhida, antes de comprar.
func _ver_em_acao() -> void:
	if _filmadora:
		return
	# É propaganda da peça: mostra a manobra mesmo de quem ainda não sabe.
	var ficha := FichaDeMovimento.da_manobra(BancoDeDados.manobra(MANOBRA_DA_FITA))
	ficha.bloqueado = false
	_filmadora = Filmadora.new()
	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.04, 0.05, 0.86)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filmadora.add_child(fundo)
	add_child(_filmadora)
	_filmadora.ligar(ficha, _pecas_previa())
	# Sem a moldura da pausa em volta, a telinha vai para o meio.
	_filmadora.position.x = size.x * 0.5 - PrateleiraDeFitas.retangulo_da_telinha().get_center().x
	fundo.position.x = -_filmadora.position.x
	var fechar := TemaDaInterface.botao_principal("VOLTAR", _fechar_filmadora, 22)
	fechar.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	fechar.offset_left = -230 - _filmadora.position.x
	fechar.offset_right = -26 - _filmadora.position.x
	fechar.offset_top = -84
	fechar.offset_bottom = -26
	_filmadora.add_child(fechar)
	fechar.grab_focus.call_deferred()


func _fechar_filmadora() -> void:
	if _filmadora == null:
		return
	_filmadora.queue_free()
	_filmadora = null
	_ver.grab_focus()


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
		_botao_acao.text = "DESAFIO: %s" % SistemaDeComponentes.conquista_da_peca(id).nome.to_upper()
		ativo = false
	elif comp.eh_achado():
		_botao_acao.text = "TEM QUE ACHAR"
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
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER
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
			"lixa":
				draw_rect(Rect2(c.x - 13, 3, 26, size.y - 6), tinta)
				draw_rect(Rect2(c.x - 11, 5, 22, size.y - 10), cor)
				for i in 24:
					draw_rect(Rect2(c.x - 10 + (i * 7) % 19, 6 + (i * 11) % int(maxf(size.y - 14, 1.0)), 2, 2), cor2)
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
