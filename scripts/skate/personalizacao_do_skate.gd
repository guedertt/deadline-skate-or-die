class_name PersonalizacaoDoSkate
extends Control
## Garagem: escolher, comprar e equipar shapes, trucks, rodas e rolamentos.
## A peça selecionada aparece SOZINHA na vitrine 3D, grande e girando livre (arrastar gira em
## qualquer ângulo, roda do mouse aproxima, botões levam a vistas prontas). "MONTADO" mostra o
## skate inteiro com a peça no lugar. À direita, o que muda em relação à peça equipada.

@export var vitrine_path: NodePath

const CORES_DOS_TIPOS := {
	"deck": Constantes.COR_ROSA, "trucks": Constantes.COR_CIANO,
	"rodas": Constantes.COR_AMARELO, "rolamentos": Constantes.COR_VERDE_SPRAY,
}
const ICONES_DOS_TIPOS := {"deck": "extra_skate", "trucks": "resource_iron", "rodas": "extra_roda", "rolamentos": "token"}

var _vitrine: VitrineDoSkate
var _tipo_atual := "deck"
var _selecionada := ""
var _montado := false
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
var _botao_montado: Button
var _botao_girar: Button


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
	var voltar := TemaDaInterface.botao("VOLTAR", _voltar, 20, Constantes.COR_ROSA)
	voltar.custom_minimum_size = Vector2(150, 46)
	voltar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(voltar)

	_montar_coluna_das_pecas()
	_montar_coluna_dos_detalhes()
	_montar_controles_da_vista()


func _montar_coluna_das_pecas() -> void:
	var painel := TemaDaInterface.painel(Color(0.09, 0.09, 0.09, 0.94))
	painel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	painel.offset_left = 26
	painel.offset_right = 26 + 330
	painel.offset_top = 96
	painel.offset_bottom = -22
	add_child(painel)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	painel.add_child(coluna)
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
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(_lista)


func _montar_coluna_dos_detalhes() -> void:
	var painel := TemaDaInterface.painel(Color(0.09, 0.09, 0.09, 0.94))
	painel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	painel.offset_left = -26 - 350
	painel.offset_right = -26
	painel.offset_top = 96
	painel.offset_bottom = -22
	add_child(painel)
	var detalhes := VBoxContainer.new()
	detalhes.add_theme_constant_override("separation", 6)
	painel.add_child(detalhes)
	var selos := HBoxContainer.new()
	selos.add_theme_constant_override("separation", 8)
	detalhes.add_child(selos)
	_tipo_da_peca = TemaDaInterface.selo("SHAPE", Constantes.COR_ROSA, 16)
	selos.add_child(_tipo_da_peca)
	_estado_da_peca = TemaDaInterface.selo("", Constantes.COR_VERDE_SPRAY, 16)
	selos.add_child(_estado_da_peca)
	_nome = TemaDaInterface.rotulo_pixo("", 34, Color.WHITE, 8)
	_nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nome.custom_minimum_size = Vector2(318, 0)
	detalhes.add_child(_nome)
	_descricao = TemaDaInterface.rotulo("", 15, Constantes.COR_TEXTO_SECUNDARIO, false, 3)
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descricao.custom_minimum_size = Vector2(318, 0)
	detalhes.add_child(_descricao)
	detalhes.add_child(TemaDaInterface.rotulo_marcador("o que muda", 17, Constantes.COR_VERDE_ACIDO, 4))
	_comparacao = VBoxContainer.new()
	_comparacao.add_theme_constant_override("separation", 4)
	detalhes.add_child(_comparacao)
	detalhes.add_child(TemaDaInterface.rotulo_marcador("teu skate com ela", 17, Constantes.COR_VERDE_ACIDO, 4))
	_perfil = VBoxContainer.new()
	_perfil.add_theme_constant_override("separation", 3)
	detalhes.add_child(_perfil)
	var vao := Control.new()
	vao.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detalhes.add_child(vao)
	_aviso = TemaDaInterface.rotulo_pixo("", 20, Constantes.COR_VERDE_SPRAY, 6)
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.custom_minimum_size = Vector2(318, 0)
	detalhes.add_child(_aviso)
	_botao_acao = TemaDaInterface.botao_principal("EQUIPAR", _acao, 24)
	_botao_acao.custom_minimum_size = Vector2(0, 56)
	detalhes.add_child(_botao_acao)


## Barra de baixo, no centro: vistas prontas, girar sozinho e ver montado.
func _montar_controles_da_vista() -> void:
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 6)
	barra.alignment = BoxContainer.ALIGNMENT_CENTER
	barra.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	barra.offset_left = -260
	barra.offset_right = 260
	barra.offset_top = -66
	barra.offset_bottom = -22
	add_child(barra)
	for par: Array in [["CIMA", "cima"], ["BAIXO", "baixo"], ["LADO", "lado"], ["FRENTE", "frente"]]:
		var b := TemaDaInterface.botao(par[0], _vista.bind(par[1]), 15)
		b.custom_minimum_size = Vector2(74, 40)
		barra.add_child(b)
	_botao_girar = TemaDaInterface.botao("GIRAR", _alternar_giro, 15, Constantes.COR_CIANO)
	_botao_girar.custom_minimum_size = Vector2(80, 40)
	barra.add_child(_botao_girar)
	_botao_montado = TemaDaInterface.botao("MONTADO", _alternar_montado, 15)
	_botao_montado.custom_minimum_size = Vector2(100, 40)
	barra.add_child(_botao_montado)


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


func _alternar_giro() -> void:
	if _vitrine == null:
		return
	_vitrine.girar_sozinho = not _vitrine.girar_sozinho
	_botao_girar.add_theme_stylebox_override("normal", TemaDaInterface.adesivo(
		Constantes.COR_CIANO if _vitrine.girar_sozinho else Color(0.22, 0.22, 0.21)))


func _alternar_montado() -> void:
	_montado = not _montado
	_botao_montado.add_theme_stylebox_override("normal", TemaDaInterface.adesivo(
		Constantes.COR_VERMELHO if _montado else Color(0.22, 0.22, 0.21)))
	_atualizar_vitrine()


func _selecionar_tipo(tipo: String) -> void:
	_tipo_atual = tipo
	for aba in _abas.get_children():
		var botao := aba as Button
		var ativa := botao.name == tipo
		var cor: Color = CORES_DOS_TIPOS[botao.name] if ativa else Color(0.2, 0.2, 0.19)
		botao.add_theme_stylebox_override("normal", TemaDaInterface.adesivo(cor))
		botao.add_theme_color_override("font_color", Color.WHITE if ativa else Constantes.COR_TEXTO_SECUNDARIO)
		botao.add_theme_color_override("icon_normal_color", Constantes.COR_TINTA if ativa else Constantes.COR_TEXTO_SECUNDARIO)
	_selecionada = Salvamento.peca_equipada(tipo)
	_aviso.text = ""
	_preencher_lista()
	_mostrar_detalhes()


func _preencher_lista() -> void:
	_latinhas.text = FuncoesAuxiliares.formatar_numero(Salvamento.latinhas())
	(_estrelas.get_node("Texto") as Label).text = "★ %d" % Salvamento.total_de_estrelas()
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	for c in BancoDeDados.componentes_do_tipo(_tipo_atual):
		_lista.add_child(_item_da_lista(c as DadosDoComponente))


## Uma linha da lista: amostra das cores da peça, nome e um selo com o estado (equipada,
## na garagem, preço ou cadeado com as estrelas que faltam).
func _item_da_lista(comp: DadosDoComponente) -> Button:
	var id := String(comp.id)
	var possui := Salvamento.possui_peca(id)
	var equipada := Salvamento.peca_equipada(_tipo_atual) == id
	var conquista := SistemaDeComponentes.conquista_da_peca(id)
	var travada := not possui and (conquista != null or Salvamento.total_de_estrelas() < comp.estrelas_necessarias)
	var selecionada := id == _selecionada
	var botao := TemaDaInterface.botao("", _selecionar_peca.bind(id), 16)
	botao.custom_minimum_size = Vector2(0, 58)
	var cor_fundo := Color(0.22, 0.22, 0.21) if selecionada else Color(0.14, 0.14, 0.14)
	botao.add_theme_stylebox_override("normal", TemaDaInterface.adesivo(cor_fundo,
		CORES_DOS_TIPOS[_tipo_atual] if selecionada else Constantes.COR_TINTA, 4 if selecionada else 3, 4))
	var linha := HBoxContainer.new()
	linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	linha.offset_left = 12
	linha.offset_right = -10
	linha.add_theme_constant_override("separation", 10)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botao.add_child(linha)
	# Amostra: as duas cores da peça num adesivo inclinado.
	var amostra := PanelContainer.new()
	amostra.custom_minimum_size = Vector2(34, 34)
	amostra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	amostra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := TemaDaInterface.adesivo(comp.cor_primaria if not travada else Color(0.31, 0.31, 0.3), comp.cor_secundaria if not travada else Constantes.COR_TINTA, 5, 2, 0.12, 0)
	amostra.add_theme_stylebox_override("panel", estilo)
	if travada:
		var cadeado := TemaDaInterface.icone("lock_closed", 24, Constantes.COR_TINTA)
		amostra.add_child(cadeado)
	linha.add_child(amostra)
	var nome := TemaDaInterface.rotulo(comp.nome, 17, Constantes.COR_TEXTO if not travada else Constantes.COR_TEXTO_SECUNDARIO, true, 4)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nome.clip_text = true
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(nome)
	var estado: PanelContainer
	if equipada:
		estado = TemaDaInterface.selo("EQUIPADA", Constantes.COR_VERDE_SPRAY, 13)
	elif possui:
		estado = TemaDaInterface.selo("TUA", Constantes.COR_CIANO, 13)
	elif conquista != null:
		estado = TemaDaInterface.selo("CONQUISTA", Constantes.COR_LARANJA, 13)
	elif travada:
		estado = TemaDaInterface.selo("★ %d" % comp.estrelas_necessarias, Color(0.47, 0.47, 0.46), 13)
	else:
		var pode := Salvamento.latinhas() >= comp.preco
		estado = TemaDaInterface.selo("%s LATINHAS" % FuncoesAuxiliares.formatar_numero(comp.preco),
			Constantes.COR_AMARELO if pode else Color(0.62, 0.5, 0.3), 13)
	estado.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(estado)
	return botao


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
	if _montado:
		_vitrine.mostrar(_pecas_previa())
	else:
		_vitrine.mostrar_peca(_tipo_atual, _selecionada, _pecas_previa())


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
	_nome.add_theme_color_override("font_color", comp.cor_primaria.lightened(0.35))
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
		_comparacao.add_child(TemaDaInterface.rotulo(texto, 15, Constantes.COR_TEXTO_SECUNDARIO, false, 3))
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
		var rotulo := TemaDaInterface.rotulo_marcador(String(nome).to_lower(), 14, Constantes.COR_TEXTO, 4)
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
			_aviso.add_theme_color_override("font_color", Constantes.COR_VERDE_SPRAY)
			Audio.tocar("compra", -2.0)
	else:
		var resultado := SistemaDeComponentes.comprar(_selecionada)
		_aviso.text = SistemaDeComponentes.mensagem(resultado)
		if resultado == SistemaDeComponentes.Resultado.OK:
			SistemaDeComponentes.equipar(_selecionada)
			_aviso.text = "%s comprada e no skate!" % comp.nome.to_upper()
			_aviso.add_theme_color_override("font_color", Constantes.COR_VERDE_SPRAY)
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
