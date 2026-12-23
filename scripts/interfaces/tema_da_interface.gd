class_name TemaDaInterface
## Identidade visual da interface (v3): fanzine punk de xerox — preto, concreto, verde ácido,
## vermelho e papel envelhecido. Botões e teclas são peças 3D de sucata (Sucata3D). Fontes livres (OFL/Apache) e as originais "Rua Bode" (letreiro
## de pincel) e "Pixo Bode" em recursos/fontes/; painéis como recortes colados, títulos com sombra de xerox.
## Fábricas de componentes reaproveitadas por todas as telas.

const PASTA_FONTES := "res://recursos/fontes/"
const PASTA_ICONES := "res://recursos/interface/icones/"
## Ícones em pixel art (ferramentas/gerar_icones_pixel.py): melhorias, oficina e conquistas.
const PASTA_ICONES_PIXEL := "res://recursos/interface/icones_pixel/"
## Papel do botão: muda a peça de sucata de que ele é feito.
## COMUM = tábua crua (voltar, opções); PRINCIPAL = tábua com demão de tinta verde (jogar, entrar,
## continuar); PERIGO = placa de rua enferrujada (sair, abandonar, reiniciar, SIM da confirmação).
enum TipoDeBotao { COMUM, PRINCIPAL, PERIGO }
const PECA_DO_TIPO := {
	TipoDeBotao.COMUM: Sucata3D.Peca.TABUA,
	TipoDeBotao.PRINCIPAL: Sucata3D.Peca.TABUA_PINTADA,
	TipoDeBotao.PERIGO: Sucata3D.Peca.PLACA,
}
const ESTADOS_DO_BOTAO := {"normal": "normal", "hover": "foco", "focus": "foco", "pressed": "apertado",
	"hover_pressed": "apertado", "disabled": "desligado"}
const CORES_DA_LETRA := ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]
const CORES_DO_ICONE := ["icon_normal_color", "icon_hover_color", "icon_focus_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_disabled_color"]
const COR_DA_LETRA_PRINCIPAL := Color("15180a")
## Inclinação dos adesivos (etiquetas e painéis).
const INCLINACAO := 0.14

static var _fontes: Dictionary = {}
static var _tema: Theme
static var _texturas: Dictionary = {}


static func _fonte_arquivo(chave: String, arquivo: String, reserva: Array[Font] = []) -> Font:
	if not _fontes.has(chave):
		var fonte: FontFile = load(PASTA_FONTES + arquivo)
		if fonte == null:
			_fontes[chave] = ThemeDB.fallback_font
			return _fontes[chave]
		fonte = fonte.duplicate()
		fonte.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		fonte.hinting = TextServer.HINTING_LIGHT
		fonte.generate_mipmaps = true
		var lista: Array[Font] = reserva.duplicate()
		lista.append(ThemeDB.fallback_font)
		fonte.fallbacks = lista
		_fontes[chave] = fonte
	return _fontes[chave]


## Letreiro de rua pintado a pincel — fonte original "Rua Bode" (títulos de tela, logotipo,
## nomes de combos, etiquetas de destaque).
static func fonte_pixo() -> Font:
	return _fonte_arquivo("rua", "rua_bode.ttf", [fonte_titulo()])


## Condensada pesada (Anton, OFL): botões, números grandes, cabeçalhos.
static func fonte_titulo() -> Font:
	return _fonte_arquivo("titulo", "anton.ttf")


## Tag de grafite (Sedgwick Ave Display, OFL): pichações pintadas nos muros do cenário.
static func fonte_grafite() -> Font:
	return _fonte_arquivo("grafite", "sedgwick_ave_display.ttf", [fonte_titulo()])


## Pixação (fonte original "Pixo Bode"): tags de fundo nos muros e cartazes.
static func fonte_pixacao() -> Font:
	return _fonte_arquivo("pixacao", "pixo_bode.ttf", [fonte_titulo()])


## Carimbo gasto de xerox (Rubik Dirt, OFL): avisos grandes (SUBIU DE NÍVEL, SE FERROU!).
static func fonte_spray() -> Font:
	return _fonte_arquivo("carimbo", "rubik_dirt.ttf", [fonte_titulo()])


## Marcador à mão (Permanent Marker, Apache 2.0): anotações de zine, dicas, descrições curtas.
static func fonte_marcador() -> Font:
	return _fonte_arquivo("marcador", "permanent_marker.ttf", [fonte_texto()])


## Texto corrido condensado (Barlow Condensed SemiBold, OFL): legível em tamanhos pequenos.
static func fonte_texto() -> Font:
	return _fonte_arquivo("texto", "barlow_condensed_semibold.ttf")


## Números (contadores, tabelas).
static func fonte_mono() -> Font:
	return fonte_titulo()


static func caixa_estilo(cor: Color, borda: Color = Color(0, 0, 0, 0), largura_borda: int = 0, raio: int = 2,
		margem: float = 10.0) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.border_color = borda
	estilo.set_border_width_all(largura_borda)
	estilo.set_corner_radius_all(raio)
	estilo.content_margin_left = margem
	estilo.content_margin_right = margem
	estilo.content_margin_top = margem * 0.6
	estilo.content_margin_bottom = margem * 0.6
	estilo.anti_aliasing = true
	return estilo


## Adesivo inclinado com contorno de tinta e sombra deslocada (cartoon).
static func adesivo(cor: Color, borda: Color = Constantes.COR_TINTA, largura_borda: int = 4,
		sombra := 5, inclinacao := INCLINACAO, margem := 16.0) -> StyleBoxFlat:
	var estilo := caixa_estilo(cor, borda, largura_borda, 9, margem)
	estilo.skew = Vector2(inclinacao, 0)
	estilo.shadow_color = Color(0, 0, 0, 0.55)
	estilo.shadow_size = 1
	estilo.shadow_offset = Vector2(sombra, sombra)
	estilo.expand_margin_left = 6
	estilo.expand_margin_right = 6
	return estilo


## Tema global aplicado nas telas.
static func tema() -> Theme:
	if _tema:
		return _tema
	_tema = Theme.new()
	_tema.default_font = fonte_texto()
	_tema.default_font_size = 20
	# Todo botão é uma tábua (quem não pediu tipo nem semente ganha a do seu tamanho).
	for estado: String in ESTADOS_DO_BOTAO:
		var peca := Sucata3D.estilo(Sucata3D.Peca.TABUA, ESTADOS_DO_BOTAO[estado])
		_tema.set_stylebox(estado, "Button", peca)
		_tema.set_stylebox(estado, "OptionButton", Sucata3D.estilo(Sucata3D.Peca.TABUA, ESTADOS_DO_BOTAO[estado], 0, Vector4(20, 4, 20, 7)))
	_tema.set_font("font", "Button", fonte_titulo())
	_tema.set_font_size("font_size", "Button", 26)
	_tema.set_color("font_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_hover_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_focus_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_pressed_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_hover_pressed_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_disabled_color", "Button", Color(0.68, 0.66, 0.62))
	_tema.set_color("font_outline_color", "Button", Constantes.COR_TINTA)
	_tema.set_constant("outline_size", "Button", 7)
	var cartaz := adesivo(Color(0.09, 0.09, 0.09, 0.96), Constantes.COR_TINTA, 4, 7, 0.03, 18)
	_tema.set_stylebox("panel", "PanelContainer", cartaz)
	_tema.set_stylebox("panel", "Panel", cartaz)
	_tema.set_color("font_color", "Label", Constantes.COR_TEXTO)
	_tema.set_color("font_outline_color", "Label", Constantes.COR_TINTA)
	_tema.set_constant("outline_size", "Label", 6)
	_tema.set_stylebox("background", "ProgressBar", caixa_estilo(Constantes.COR_TINTA, Constantes.COR_TINTA, 3, 6, 0))
	_tema.set_stylebox("fill", "ProgressBar", caixa_estilo(Constantes.COR_VERDE_ACIDO, Color(0, 0, 0, 0), 0, 5, 0))
	_tema.set_font_size("font_size", "ProgressBar", 14)
	_tema.set_stylebox("slider", "HSlider", caixa_estilo(Constantes.COR_TINTA, Color(0.3, 0.3, 0.29), 2, 6, 4))
	_tema.set_stylebox("grabber_area", "HSlider", caixa_estilo(Constantes.COR_ROSA, Color(0, 0, 0, 0), 0, 6, 4))
	_tema.set_stylebox("grabber_area_highlight", "HSlider", caixa_estilo(Constantes.COR_AMARELO, Color(0, 0, 0, 0), 0, 6, 4))
	# Pino do volume: preto com miolo claro, para aparecer no papel.
	var pino := Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	pino.fill(Constantes.COR_PRETO)
	pino.fill_rect(Rect2i(4, 4, 8, 16), Constantes.COR_PAPEL)
	for estado: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		_tema.set_icon(estado, "HSlider", ImageTexture.create_from_image(pino))
	_tema.set_stylebox("panel", "TabContainer", papel_colado())
	_tema.set_stylebox("tab_selected", "TabContainer", adesivo(Constantes.COR_AMARELO, Constantes.COR_TINTA, 4, 3, INCLINACAO, 14))
	_tema.set_stylebox("tab_unselected", "TabContainer", adesivo(Color(0.25, 0.25, 0.24), Constantes.COR_TINTA, 3, 3, INCLINACAO, 14))
	_tema.set_stylebox("tab_hovered", "TabContainer", adesivo(Constantes.COR_ROSA, Constantes.COR_TINTA, 3, 3, INCLINACAO, 14))
	_tema.set_font("font", "TabContainer", fonte_titulo())
	_tema.set_font_size("font_size", "TabContainer", 22)
	_tema.set_color("font_selected_color", "TabContainer", Constantes.COR_TINTA)
	_tema.set_color("font_unselected_color", "TabContainer", Constantes.COR_PAPEL)
	_tema.set_color("font_hovered_color", "TabContainer", Constantes.COR_PAPEL)
	# Sem contorno: a aba escolhida tem letra preta no papel (contorno preto a deixaria ilegível).
	_tema.set_constant("outline_size", "TabContainer", 0)
	_tema.set_constant("tab_separation", "TabContainer", 10)
	_tema.set_font("font", "OptionButton", fonte_texto())
	_tema.set_font_size("font_size", "OptionButton", 18)
	_tema.set_color("font_color", "OptionButton", Color.WHITE)
	_tema.set_stylebox("normal", "CheckButton", caixa_estilo(Color(0, 0, 0, 0)))
	_tema.set_stylebox("hover", "CheckButton", caixa_estilo(Color(1, 1, 1, 0.06), Color(0, 0, 0, 0), 0, 6))
	_tema.set_stylebox("focus", "CheckButton", caixa_estilo(Color(1, 1, 1, 0.06), Constantes.COR_ROSA, 2, 6))
	_tema.set_font("font", "CheckButton", fonte_texto())
	_tema.set_font_size("font_size", "CheckButton", 18)
	_tema.set_stylebox("panel", "PopupMenu", caixa_estilo(Color(0.09, 0.09, 0.09), Constantes.COR_VERDE_ACIDO, 3, 6))
	_tema.set_font("font", "PopupMenu", fonte_texto())
	_tema.set_stylebox("normal", "RichTextLabel", caixa_estilo(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, 0))
	_tema.set_color("default_color", "RichTextLabel", Constantes.COR_TEXTO)
	_tema.set_font("normal_font", "RichTextLabel", fonte_texto())
	_tema.set_font("bold_font", "RichTextLabel", fonte_titulo())
	_tema.set_font_size("normal_font_size", "RichTextLabel", 18)
	_tema.set_font_size("bold_font_size", "RichTextLabel", 22)
	_tema.set_color("font_outline_color", "RichTextLabel", Constantes.COR_TINTA)
	_tema.set_constant("outline_size", "RichTextLabel", 4)
	_tema.set_stylebox("panel", "TooltipPanel", caixa_estilo(Constantes.COR_TINTA, Constantes.COR_AMARELO, 2, 6))
	_tema.set_stylebox("scroll", "VScrollBar", caixa_estilo(Color(0, 0, 0, 0.3), Color(0, 0, 0, 0), 0, 6, 2))
	_tema.set_stylebox("grabber", "VScrollBar", caixa_estilo(Constantes.COR_ROSA, Color(0, 0, 0, 0), 0, 6, 2))
	_tema.set_stylebox("grabber_highlight", "VScrollBar", caixa_estilo(Constantes.COR_AMARELO, Color(0, 0, 0, 0), 0, 6, 2))
	return _tema


# --- Fábricas de componentes -------------------------------------------------------------------
static func rotulo(texto: String, tamanho: int = 20, cor: Color = Constantes.COR_TEXTO, titulo := false,
		contorno: int = 6) -> Label:
	var r := Label.new()
	r.text = texto
	r.add_theme_font_override("font", fonte_titulo() if titulo else fonte_texto())
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	r.add_theme_color_override("font_outline_color", Constantes.COR_TINTA)
	r.add_theme_constant_override("outline_size", contorno)
	return r


## Rótulo na fonte pixo (caixa-alta, contorno grosso).
static func rotulo_pixo(texto: String, tamanho: int = 40, cor: Color = Constantes.COR_AMARELO, contorno: int = 10) -> Label:
	var r := rotulo(texto.to_upper(), tamanho, cor, false, contorno)
	r.add_theme_font_override("font", fonte_pixo())
	return r


## Rótulo com outra fonte de rua (grafite, spray, marcador).
static func rotulo_com_fonte(texto: String, fonte: Font, tamanho: int, cor: Color, contorno: int = 8) -> Label:
	var r := rotulo(texto, tamanho, cor, false, contorno)
	r.add_theme_font_override("font", fonte)
	return r


## Título de tela em pixo com tinta escorrendo.
static func titulo_pixo(texto: String, tamanho: int = 72, cor: Color = Constantes.COR_AMARELO) -> TituloPixo:
	return TituloPixo.criar(texto, tamanho, cor)


## Botão de sucata. `tipo` escolhe a peça (ver TipoDeBotao); a semente sai do texto.
static func botao(texto: String, acao: Callable, tamanho: int = 26, tipo := TipoDeBotao.COMUM) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", tamanho)
	b.custom_minimum_size = Vector2(0, tamanho * 2.0)
	vestir_botao(b, tipo)
	b.pressed.connect(func():
		Audio.tocar("madeira_aperta" if tipo != TipoDeBotao.PERIGO else "placa_balanca", -4.0, 0.05)
		acao.call()
	)
	dar_vida(b)
	return b


## Botão de ação principal: tábua pintada de verde ácido com letra preta — JOGAR, DROPAR!, CONTINUAR...
static func botao_principal(texto: String, acao: Callable, tamanho: int = 30) -> Button:
	return botao(texto, acao, tamanho, TipoDeBotao.PRINCIPAL)


## Veste todos os estados do botão com a mesma peça (foco, apertado e desligado não mudam de material).
static func vestir_botao(b: Button, tipo := TipoDeBotao.COMUM, margem := Vector4(30, 9, 30, 13)) -> void:
	var cor := COR_DA_LETRA_PRINCIPAL if tipo == TipoDeBotao.PRINCIPAL else Constantes.COR_PAPEL
	_por_pecas(b, PECA_DO_TIPO[tipo], margem, cor, false)
	b.set_meta("tipo_de_botao", tipo)


## A letra e o ícone passam a ser da peça 3D: os do Button continuam lá, transparentes (sem tela, não há
## peça, e o Button desenha o próprio texto).
static func _por_pecas(b: Button, peca: Sucata3D.Peca, margem: Vector4, cor: Color, apagado: bool) -> void:
	var com_tela := DisplayServer.get_name() != "headless"
	var semente := Sucata3D.semente_do_texto(b.text) + 1
	for estado: String in ESTADOS_DO_BOTAO:
		var estilo := Sucata3D.estilo(peca, "desligado" if apagado else ESTADOS_DO_BOTAO[estado], semente, margem)
		if com_tela:
			estilo.dono = b.get_instance_id()
			estilo.cor_da_letra = cor if estilo.estado != "desligado" else (Color(0.8, 0.78, 0.72) if cor == Constantes.COR_PAPEL else cor)
			estilo.so_foco = estado == "focus"
		b.add_theme_stylebox_override(estado, estilo)
	b.set_meta("cor_da_letra", cor)
	for nome: String in CORES_DA_LETRA + ["font_disabled_color"]:
		b.add_theme_color_override(nome, Color(cor, 0.0) if com_tela else cor)
	for nome: String in CORES_DO_ICONE:
		b.add_theme_color_override(nome, Color(1, 1, 1, 0.0 if com_tela else 1.0))
	b.add_theme_constant_override("outline_size", 0)


## Placa (PanelContainer) com o texto de um Label pregado nela em 3D. O Label continua lá, invisível.
static func pregar_letra(painel: PanelContainer, r: Label, peca: Sucata3D.Peca, semente: int, margem := Vector4(26, 6, 26, 10)) -> void:
	var estilo := Sucata3D.estilo(peca, "normal", semente, margem)
	if DisplayServer.get_name() != "headless":
		estilo.dono = painel.get_instance_id()
		estilo.rotulo = r.get_instance_id()
		estilo.cor_da_letra = r.get_theme_color("font_color")
		r.self_modulate.a = 0.0
		r.item_rect_changed.connect(painel.queue_redraw)
	painel.add_theme_stylebox_override("panel", estilo)


## Pinta um botão como ação principal ou, com `ativo` false, como ação indisponível (madeira
## cinza e apagada). Usado por botões que mudam de estado (COMPRAR com ou sem latinhas).
static func pintar_principal(b: Button, ativo := true) -> void:
	vestir_botao(b, TipoDeBotao.PRINCIPAL if ativo else TipoDeBotao.COMUM)
	if not ativo:
		_por_pecas(b, Sucata3D.Peca.TABUA, Vector4(30, 9, 30, 13), Constantes.COR_PAPEL, true)


## Movimento e som do botão: em foco ele vem para a frente e balança no prego de cima (a tábua, em 3D:
## ver PecaViva; papel e papelão, em 2D).
static func dar_vida(b: Button) -> void:
	b.focus_entered.connect(_acordar_botao.bind(b))
	b.mouse_entered.connect(_acordar_botao.bind(b))
	b.focus_exited.connect(_sossegar_botao.bind(b))
	b.mouse_exited.connect(_sossegar_botao.bind(b))
	# Peça sem volume: o estilo de foco cobre o apertado, então enquanto aperta os dois são o mesmo.
	b.button_down.connect(func():
		if not _e_de_madeira(b):
			b.add_theme_stylebox_override("focus", b.get_theme_stylebox("pressed")))
	b.button_up.connect(func():
		if not _e_de_madeira(b):
			b.add_theme_stylebox_override("focus", b.get_theme_stylebox("hover")))


## O botão é uma peça 3D com a letra pregada? (Etiquetas de papel e papelão se mexem em 2D.)
static func _e_de_madeira(b: Button) -> bool:
	var estilo := b.get_theme_stylebox("normal") as EstiloDeSucata
	return estilo != null and estilo.dono != 0 and b.text != ""


static func _acordar_botao(b: Button) -> void:
	if not b.is_inside_tree() or b.disabled or b.get_meta("acordado", false):
		return
	b.set_meta("acordado", true)
	if not b.has_meta("giro"):
		b.set_meta("giro", b.rotation)
	Audio.tocar("madeira_foco" if b.get_meta("tipo_de_botao", 0) != TipoDeBotao.PERIGO else "placa_balanca", -13.0, 0.07)
	if _e_de_madeira(b):
		Sucata3D.acordar(b)
		return
	b.pivot_offset = Vector2(b.size.x * 0.5, 6.0)
	var t := _movimento_do_botao(b)
	t.tween_property(b, "scale", Vector2.ONE * 1.06, 0.07)
	if Configuracoes.reduzir_efeitos:
		return
	var giro: float = b.get_meta("giro")
	# Placa larga balança menos: o que conta é quanto a ponta anda na tela.
	var amplitude := clampf(6.0 / maxf(b.size.x * 0.5, 40.0), 0.012, 0.05)
	for passo: Array in [[1.0, 0.07], [-0.65, 0.1], [0.35, 0.09], [0.0, 0.09]]:
		t.tween_property(b, "rotation", giro + amplitude * float(passo[0]), passo[1]).set_trans(Tween.TRANS_SINE)


static func _sossegar_botao(b: Button) -> void:
	if not b.is_inside_tree() or b.has_focus() or b.is_hovered() or not b.get_meta("acordado", false):
		return
	b.set_meta("acordado", false)
	if _e_de_madeira(b):
		Sucata3D.sossegar(b)
		return
	var t := _movimento_do_botao(b).set_parallel()
	t.tween_property(b, "scale", Vector2.ONE, 0.1)
	t.tween_property(b, "rotation", float(b.get_meta("giro", 0.0)), 0.1)


static func _movimento_do_botao(b: Button) -> Tween:
	if b.has_meta("movimento"):
		(b.get_meta("movimento") as Tween).kill()
	var t := b.create_tween()
	b.set_meta("movimento", t)
	return t


static func barra(cor: Color, altura: float = 18.0) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.custom_minimum_size = Vector2(0, altura)
	var preenchimento := caixa_estilo(cor, Color(0, 0, 0, 0), 0, 6, 0)
	preenchimento.border_color = cor.lightened(0.35)
	preenchimento.border_width_top = int(maxf(2.0, altura * 0.18))
	p.add_theme_stylebox_override("fill", preenchimento)
	p.add_theme_stylebox_override("background", caixa_estilo(Constantes.COR_TINTA, Constantes.COR_TINTA, 3, 6, 0))
	return p


## Cartaz/lambe-lambe: painel escuro com contorno de tinta e sombra. `borda` colore a faixa.
## Folha de papel colada que cresce com o que tem dentro (o texto vai em preto, sem contorno).
static func folha_colada(cor := Constantes.COR_PAPEL) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", papel_colado(cor))
	return p


static func fundo_escuro(alfa: float = 0.75) -> ColorRect:
	var f := ColorRect.new()
	f.color = Color(0.03, 0.015, 0.05, alfa)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_STOP
	return f


## Muro pichado (fundo das telas sobrepostas).
static func fundo_pixo(alfa: float = 0.94, semente: int = 7) -> FundoPixo:
	var f := FundoPixo.new()
	f.alfa = alfa
	f.semente = semente
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_STOP
	return f


static func espacador(altura: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, altura)
	return c


static func estrelas_texto(quantidade: int, total: int = 3) -> String:
	var texto := ""
	for i in total:
		texto += "★" if i < quantidade else "☆"
	return texto


static func _textura(caminho: String) -> Texture2D:
	if not _texturas.has(caminho):
		_texturas[caminho] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _texturas[caminho]


## Ícone (Kenney, CC0) de recursos/interface/icones/ tingido com `cor`. O nome "latinha" é a
## moeda do jogo (latinha amassada em pixel art, sem tingir).
static func icone(nome: String, tamanho: float = 48.0, cor: Color = Color.WHITE) -> TextureRect:
	if nome == "latinha":
		return icone_latinha(tamanho)
	var t := TextureRect.new()
	t.texture = _textura(PASTA_ICONES + nome + ".png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(tamanho, tamanho)
	t.modulate = cor
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Ícone em pixel art (colorido, com moldura própria; não é tingido). `apagado` escurece
## (conquista ainda não feita). Ampliado sem suavização para manter os pixels nítidos.
static func icone_pixel(nome: String, tamanho: float = 64.0, apagado := false) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _textura(PASTA_ICONES_PIXEL + nome + ".png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.custom_minimum_size = Vector2(tamanho, tamanho)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if apagado:
		t.modulate = Color(0.36, 0.36, 0.36)
	return t


## A moeda: latinha amassada verde ácido (saldo, preços, recompensas).
static func icone_latinha(tamanho: float = 32.0) -> TextureRect:
	return icone_pixel("moeda_latinha", tamanho)


## Põe a latinha como ícone de um botão de compra (o preço fica no texto).
static func com_latinha(botao: Button, tamanho := 26) -> Button:
	botao.icon = textura_latinha()
	# Sem expand_icon: com ele o botão não conta a latinha na largura e o preço sai espremido.
	botao.add_theme_constant_override("icon_max_width", tamanho)
	return botao


## Textura da moeda para usar como ícone de botão (Button.icon).
static func textura_latinha() -> Texture2D:
	return _textura(PASTA_ICONES_PIXEL + "moeda_latinha.png")


## Chinelo, shape quebrado ou caveira: em que dificuldade aquilo foi feito. Quem não conhece o objeto lê o
## nome parando o mouse.
static func icone_de_dificuldade(id: String, tamanho := 26.0) -> TextureRect:
	var d := BancoDeDados.dificuldade(id)
	var r := icone_pixel(ObjetoDeDificuldade.ICONE % d.id, tamanho)
	r.name = "Dificuldade"
	r.tooltip_text = d.nome
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.set_meta("dificuldade", String(d.id))
	return r


static func existe_icone_pixel(nome: String) -> bool:
	return _textura(PASTA_ICONES_PIXEL + nome + ".png") != null


## Ícone de uma melhoria da corrida: pixel art se houver, senão o ícone Kenney tingido.
static func icone_de_melhoria(melhoria: DadosDaMelhoria, tamanho: float = 64.0) -> Control:
	var chave := String(melhoria.id)
	var nome := {"_cura": "cura", "_latinhas": "latinhas"}.get(chave, chave) as String
	if existe_icone_pixel("melhoria_" + nome):
		return icone_pixel("melhoria_" + nome, tamanho)
	return icone(TelaDeMelhorias.icone_da_melhoria(melhoria), tamanho, Constantes.COR_TINTA)


## Ícone de uma conquista (pixel art; apagado enquanto não for feita).
static func icone_de_conquista(conquista: DadosDaConquista, tamanho: float = 64.0, feita := true) -> Control:
	if existe_icone_pixel("conquista_" + String(conquista.id)):
		return icone_pixel("conquista_" + String(conquista.id), tamanho, not feita)
	return icone(conquista.icone if conquista.icone != "" else "award", tamanho,
		Constantes.COR_TINTA if feita else Constantes.COR_TEXTO_SECUNDARIO)


## Tecla 3D da ação (a configurada; vira o botão do controle quando ele está em uso).
static func tecla(acao: String, tamanho: float = 44.0) -> TeclaDeSucata:
	return TeclaDeSucata.criar(acao, tamanho)


static var _fonte_dymo: FontVariation


## Fita de rotuladora (Dymo): plástico colorido com letras brancas em relevo e bem espaçadas,
## brilho na borda de cima e sombra de fita colada. Usada nos nomes dos skatistas.
static func fita_dymo(texto: String, cor_fita: Color, tamanho := 26, rotacao := 0.0) -> PanelContainer:
	if _fonte_dymo == null:
		_fonte_dymo = FontVariation.new()
		_fonte_dymo.base_font = fonte_texto()
		_fonte_dymo.variation_embolden = 0.5
		_fonte_dymo.spacing_glyph = 4  # a rotuladora bate uma letra de cada vez: bem espaçadas
	var fita := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor_fita
	estilo.set_corner_radius_all(3)
	estilo.content_margin_left = tamanho * 0.5
	estilo.content_margin_right = tamanho * 0.5
	estilo.content_margin_top = 0
	estilo.content_margin_bottom = 0
	estilo.border_width_top = 2
	estilo.border_width_bottom = 2
	estilo.border_color = cor_fita.darkened(0.35)
	estilo.shadow_color = Color(0, 0, 0, 0.55)
	estilo.shadow_size = 2
	estilo.shadow_offset = Vector2(2, 3)
	fita.add_theme_stylebox_override("panel", estilo)
	var rotulo := Label.new()
	rotulo.text = texto.to_upper()
	rotulo.add_theme_font_override("font", _fonte_dymo)
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_constant_override("outline_size", 0)
	rotulo.add_theme_color_override("font_color", Color(0.97, 0.97, 0.94))
	# Relevo: sombra escura embaixo e um brilho claro em cima, como letra estampada no plástico.
	rotulo.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	rotulo.add_theme_constant_override("shadow_offset_x", 1)
	rotulo.add_theme_constant_override("shadow_offset_y", 2)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fita.add_child(rotulo)
	fita.rotation = deg_to_rad(rotacao)
	fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fita


## Posiciona um controle relativo às suas âncoras (ex.: PRESET_CENTER) usando offsets, o que
## funciona tanto antes quanto depois de o pai ter tamanho (definir `position` não funciona
## quando o pai já está dimensionado). `tamanho` opcional fixa largura/altura.
static func posicionar_no_centro(controle: Control, deslocamento: Vector2, tamanho := Vector2.ZERO) -> void:
	controle.offset_left = deslocamento.x
	controle.offset_top = deslocamento.y
	controle.offset_right = deslocamento.x + tamanho.x
	controle.offset_bottom = deslocamento.y + tamanho.y


## Ação de cada símbolo de sequência (skate e luta a pé) para mostrar a tecla certa.
const ACAO_DO_TOKEN := {
	"F": "manobra_flip", "G": "manobra_giro", "R": "manobra_grind", "P": "pular", "M": "manobra_maldita",
	"S": "manobra_flip", "K": "manobra_giro", "X": "manobra_grind",
}
const SETA_DO_TOKEN := {"C": "cima", "B": "baixo", "E": "esquerda", "D": "direita"}


## Fileira "[tecla] AÇÃO  [tecla] AÇÃO". `comandos`: lista de [ações (Array ou String), texto].
static func linha_de_comandos(comandos: Array, altura := 26.0, tamanho := 16) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in comandos.size():
		if i > 0:
			var vao := Control.new()
			vao.custom_minimum_size = Vector2(altura * 0.5, 0)
			linha.add_child(vao)
		var acoes: Array = comandos[i][0] if comandos[i][0] is Array else [comandos[i][0]]
		for acao: String in acoes:
			linha.add_child(tecla(acao, altura))
		linha.add_child(rotulo(String(comandos[i][1]), tamanho, Constantes.COR_PAPEL, true, 6))
	return linha


## Tecla de um símbolo de sequência: direções viram setas; botões viram a tecla da ação. O alfa de
## `cor` apaga a tecla (manobra bloqueada).
static func icone_do_token(token: String, tamanho: float = 34.0, cor := Color.WHITE) -> TeclaDeSucata:
	var t := TeclaDeSucata.criar("", tamanho, {"seta": SETA_DO_TOKEN[token]}) if SETA_DO_TOKEN.has(token) \
		else TeclaDeSucata.criar(ACAO_DO_TOKEN.get(token, token), tamanho)
	t.self_modulate.a = 1.0
	if cor.a < 1.0:
		t.acender(false)
	return t


## Fileira de teclas de uma sequência (ex.: ↓ ↑ J). `tokens` aceita PackedStringArray ou Array.
static func teclas_da_sequencia(tokens, tamanho: float = 34.0, cor := Color.WHITE) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", maxi(2, int(tamanho * 0.1)))
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for token in tokens:
		linha.add_child(icone_do_token(String(token), tamanho, cor))
	return linha


## Selo/adesivo com texto em pixo (rótulos de destaque: "RUA ×2", "NV 5", "NOVO!").
static func selo(texto: String, cor: Color, tamanho: int = 22, cor_texto := Constantes.COR_TINTA,
		inclinacao := INCLINACAO) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", adesivo(cor, Constantes.COR_TINTA, 3, 4, inclinacao, 8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := rotulo_pixo(texto, tamanho, cor_texto, 0)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.name = "Texto"
	p.add_child(r)
	return p


## Rótulo de marcador (letra de caneta grossa) para textos curtos de apoio.
static func rotulo_marcador(texto: String, tamanho: int = 18, cor: Color = Constantes.COR_TEXTO, contorno: int = 5) -> Label:
	return rotulo_com_fonte(texto, fonte_marcador(), tamanho, cor, contorno)


## Número/texto "xerox" (zine punk): fonte condensada pesada, contorno preto e sombra preta
## deslocada, como uma cópia fora de registro.
static func rotulo_xerox(texto: String, tamanho: int = 40, cor: Color = Constantes.COR_PAPEL, sombra := 4) -> Label:
	var r := rotulo(texto, tamanho, cor, true, maxi(4, int(tamanho * 0.12)))
	r.add_theme_color_override("font_shadow_color", Constantes.COR_PRETO)
	r.add_theme_constant_override("shadow_offset_x", sombra)
	r.add_theme_constant_override("shadow_offset_y", sombra)
	r.add_theme_constant_override("shadow_outline_size", maxi(4, int(tamanho * 0.12)))
	return r


## Papel que ficou no sol: o mesmo cartão, só que trancado ou ainda por fazer.
const COR_PAPEL_VELHO := Color(0.66, 0.64, 0.6)


## Fundo de papel com borda e sombra duras (cartões de número, tutorial).
static func papel_colado(cor := Constantes.COR_PAPEL) -> StyleBoxFlat:
	var estilo := caixa_estilo(cor, Constantes.COR_PRETO, 3, 1, 12.0)
	estilo.shadow_color = Constantes.COR_PRETO
	estilo.shadow_size = 1
	estilo.shadow_offset = Vector2(6, 6)
	return estilo


## Pedaço de fita-crepe que segura um papel.
static func pedaco_de_fita(lugar: Vector2, graus: float) -> ColorRect:
	var pedaco := ColorRect.new()
	pedaco.color = Color(Constantes.COR_CONCRETO_CLARO, 0.8)
	pedaco.size = Vector2(60, 16)
	pedaco.position = lugar
	pedaco.rotation = deg_to_rad(graus)
	pedaco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pedaco


## Tira de fita/papel com texto na fonte de rua (rótulos curtos do HUD: ABATES, LATINHAS...).
static func fita(texto: String, tamanho: int = 16, cor_papel := Constantes.COR_PAPEL, cor_texto := Constantes.COR_PRETO,
		inclinacao := -0.08) -> PanelContainer:
	var p := PanelContainer.new()
	var estilo := caixa_estilo(cor_papel, Constantes.COR_PRETO, 2, 0, 6.0)
	estilo.skew = Vector2(inclinacao, 0)
	estilo.content_margin_top = 1
	estilo.content_margin_bottom = 0
	estilo.shadow_color = Constantes.COR_PRETO
	estilo.shadow_size = 1
	estilo.shadow_offset = Vector2(3, 3)
	p.add_theme_stylebox_override("panel", estilo)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := rotulo_pixo(texto, tamanho, cor_texto, 0)
	r.name = "Texto"
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(r)
	return p



## Rótulo preso num espaço fixo: a letra diminui de `maximo` até `minimo` para caber (meta "coube").
static func texto_no_lugar(pai: Control, texto: String, lugar: Rect2, fonte: Font, maximo: int, minimo: int, linhas := 1, cor := Constantes.COR_PRETO) -> Label:
	var r := rotulo_com_fonte("", fonte, maximo, cor, 0)
	r.position = lugar.position
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_constant_override("line_spacing", -2)
	if linhas > 1:
		r.autowrap_mode = TextServer.AUTOWRAP_WORD
	r.size = lugar.size
	r.text = texto
	pai.add_child(r)
	r.set_meta("coube", caber(r, lugar.size, maximo, minimo, linhas))
	r.size = lugar.size
	r.set_meta("lugar", lugar)
	return r


## Diminui a letra de um Label até o texto caber em `area` (com quebra por palavra; nenhuma palavra é
## partida). Devolve falso se nem no `minimo` coube.
static func caber(r: Label, area: Vector2, maximo: int, minimo: int, linhas := 9) -> bool:
	var fonte := r.get_theme_font("font")
	var maior_palavra := ""
	for corpo in range(maximo, minimo - 1, -1):
		var largura := 0.0
		for palavra in r.text.split(" "):
			var w := fonte.get_string_size(palavra, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
			if w > largura:
				largura = w
				maior_palavra = palavra
		var total := fonte.get_multiline_string_size(r.text, HORIZONTAL_ALIGNMENT_CENTER, area.x, corpo, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
		var quantas := roundi(total.y / fonte.get_height(corpo))
		if largura <= area.x and quantas <= linhas and quantas * ceilf(fonte.get_height(corpo)) + (quantas - 1) * r.get_theme_constant("line_spacing") <= area.y:
			r.add_theme_font_size_override("font_size", corpo)
			return true
	r.add_theme_font_size_override("font_size", minimo)
	push_warning("Texto não coube: \"%s\" (%s)" % [r.text, maior_palavra])
	return false
