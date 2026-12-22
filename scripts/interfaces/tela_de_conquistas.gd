class_name TelaDeConquistas
extends Control
## Trilha de conquistas permanentes: cada uma mostra ícone, nome, o que fazer, o progresso e o
## que libera (manobras, golpes, personagens ou latinhas). As feitas ficam douradas com carimbo.

const ICONE_DO_TIPO := {"manobra": "arrow_rotate", "golpe": "hand", "personagem": "character", "latinhas": "latinha"}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	add_child(TemaDaInterface.fundo_pixo(0.95, 57))
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 28)
	add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	margem.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 18)
	coluna.add_child(topo)
	var titulo := TemaDaInterface.titulo_pixo("CONQUISTAS", 60, Constantes.COR_AMARELO)
	titulo.rotation = deg_to_rad(-2.0)
	topo.add_child(titulo)
	var total := BancoDeDados.conquistas().size()
	var feitas := Salvamento.total_de_conquistas()
	var resumo := VBoxContainer.new()
	resumo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resumo.alignment = BoxContainer.ALIGNMENT_CENTER
	topo.add_child(resumo)
	resumo.add_child(TemaDaInterface.rotulo_pixo("%d / %d" % [feitas, total], 34, Constantes.COR_VERDE_SPRAY, 7))
	var barra := BarraSpray.criar(Constantes.COR_VERDE_SPRAY, Vector2(320, 16), total, 8.0)
	barra.definir(feitas, total)
	resumo.add_child(barra)
	var voltar := TemaDaInterface.botao("VOLTAR", queue_free, 22, Constantes.COR_ROSA)
	voltar.custom_minimum_size = Vector2(200, 52)
	voltar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(voltar)
	coluna.add_child(TemaDaInterface.rotulo_marcador("cada conquista é pra sempre: libera manobras, golpes a pé e skatistas novos", 16, Constantes.COR_TEXTO, 4))
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)
	var grade := GridContainer.new()
	grade.columns = 2
	grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grade.add_theme_constant_override("h_separation", 16)
	grade.add_theme_constant_override("v_separation", 12)
	rolagem.add_child(grade)
	for c in BancoDeDados.conquistas():
		grade.add_child(_cartao(c))
	voltar.grab_focus.call_deferred()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		queue_free()


func _cartao(c: DadosDaConquista) -> Control:
	var feita := Salvamento.conquista_obtida(c.id)
	var cor_fundo := Constantes.COR_AMARELO if feita else Color(0.11, 0.11, 0.11, 0.95)
	var cor_texto := Constantes.COR_TINTA if feita else Constantes.COR_TEXTO
	var painel := PanelContainer.new()
	painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	painel.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(cor_fundo, Constantes.COR_TINTA, 4, 6, 0.04, 14))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	painel.add_child(linha)
	var icone := TemaDaInterface.icone_de_conquista(c, 64, feita)
	icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(icone)
	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.add_theme_constant_override("separation", 2)
	linha.add_child(coluna)
	var topo := HBoxContainer.new()
	coluna.add_child(topo)
	var nome := TemaDaInterface.rotulo(c.nome.to_upper(), 24, cor_texto, true, 0 if feita else 5)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(nome)
	if feita:
		var carimbo := TemaDaInterface.selo("FEITO!", Constantes.COR_VERDE_SPRAY, 16)
		carimbo.rotation = deg_to_rad(6.0)
		topo.add_child(carimbo)
	var d := TemaDaInterface.rotulo(c.descricao, 15, cor_texto if feita else Constantes.COR_TEXTO_SECUNDARIO, false, 0 if feita else 3)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(d)
	if not feita:
		var progresso := HBoxContainer.new()
		progresso.add_theme_constant_override("separation", 8)
		coluna.add_child(progresso)
		var barra := BarraSpray.criar(Constantes.COR_ROSA, Vector2(260, 12), 0, 6.0)
		barra.escorridos = false
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barra.definir(Salvamento.valor_da_conquista(c), c.meta)
		progresso.add_child(barra)
		progresso.add_child(TemaDaInterface.rotulo("%s / %s" % [FuncoesAuxiliares.formatar_numero(int(Salvamento.valor_da_conquista(c))),
			FuncoesAuxiliares.formatar_numero(int(c.meta))], 14, Constantes.COR_TEXTO_SECUNDARIO, true, 3))
	var premios := HFlowContainer.new()
	premios.add_theme_constant_override("h_separation", 6)
	premios.add_theme_constant_override("v_separation", 4)
	coluna.add_child(premios)
	for r in c.recompensas:
		var tipo := r.get_slice(":", 0)
		var id := StringName(r.get_slice(":", 1))
		var texto := String(id)
		match tipo:
			"manobra":
				var m := BancoDeDados.manobra(id)
				texto = m.nome if m else texto
			"golpe":
				var g := BancoDeDados.golpe(id)
				texto = g.nome if g else texto
			"personagem":
				texto = BancoDeDados.personagem(id).nome
			"latinhas":
				texto = "+" + String(id)
		var ficha := PanelContainer.new()
		ficha.add_theme_stylebox_override("panel", TemaDaInterface.caixa_estilo(Color(0.06, 0.06, 0.06, 0.9) if not feita else Color(0, 0, 0, 0.12),
			Color(0, 0, 0, 0), 0, 6, 5))
		var l := HBoxContainer.new()
		l.add_theme_constant_override("separation", 4)
		ficha.add_child(l)
		var cor_ficha := {"manobra": Constantes.COR_CONCRETO_CLARO, "golpe": Constantes.COR_VERMELHO, "personagem": Constantes.COR_PAPEL,
			"latinhas": Constantes.COR_VERDE_ACIDO}.get(tipo, Color.WHITE) as Color
		l.add_child(TemaDaInterface.icone(ICONE_DO_TIPO.get(tipo, "award"), 18, Constantes.COR_TINTA if feita else cor_ficha))
		l.add_child(TemaDaInterface.rotulo(texto.to_upper(), 14, Constantes.COR_TINTA if feita else cor_ficha, true, 0 if feita else 3))
		premios.add_child(ficha)
	return painel
