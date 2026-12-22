class_name TemaDaInterface
## Identidade visual da interface (v3): fanzine punk de xerox — preto, concreto, verde ácido,
## vermelho e papel envelhecido. Fontes livres (OFL/Apache) e as originais "Rua Bode" (letreiro
## de pincel) e "Pixo Bode" em recursos/fontes/; botões como adesivos inclinados com contorno
## grosso e sombra dura, painéis como recortes colados, títulos com sombra de xerox.
## Fábricas de componentes reaproveitadas por todas as telas.

const PASTA_FONTES := "res://recursos/fontes/"
const PASTA_ICONES := "res://recursos/interface/icones/"
const PASTA_TECLAS := "res://recursos/interface/teclas/"
## Ícones em pixel art (ferramentas/gerar_icones_pixel.py): melhorias, oficina e conquistas.
const PASTA_ICONES_PIXEL := "res://recursos/interface/icones_pixel/"
## Inclinação dos adesivos (botões e painéis).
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
	# Botões comuns: placa de lixa (grip) preta com quatro parafusos; no foco a borda acende rosa.
	var normal := placa_de_grip("normal")
	var foco := placa_de_grip("foco")
	var pressionado := placa_de_grip("apertado")
	var desabilitado := placa_de_grip("desligado")
	for estado in [["normal", normal], ["hover", foco], ["focus", foco], ["pressed", pressionado], ["disabled", desabilitado],
			["hover_pressed", pressionado]]:
		_tema.set_stylebox(estado[0], "Button", estado[1])
	_tema.set_font("font", "Button", fonte_titulo())
	_tema.set_font_size("font_size", "Button", 26)
	_tema.set_color("font_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_hover_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_focus_color", "Button", Constantes.COR_PAPEL)
	# Pressionado: fundo verde ácido com letra de papel e o mesmo contorno preto (letra preta com
	# contorno preto virava um borrão ilegível).
	_tema.set_color("font_pressed_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_hover_pressed_color", "Button", Constantes.COR_PAPEL)
	_tema.set_color("font_disabled_color", "Button", Color(0.5, 0.48, 0.52))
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
	_tema.set_stylebox("panel", "TabContainer", adesivo(Color(0.09, 0.09, 0.09, 0.97), Constantes.COR_TINTA, 4, 6, 0.0, 16))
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
	_tema.set_stylebox("normal", "OptionButton", normal)
	_tema.set_stylebox("hover", "OptionButton", foco)
	_tema.set_stylebox("focus", "OptionButton", foco)
	_tema.set_stylebox("pressed", "OptionButton", pressionado)
	_tema.set_font("font", "OptionButton", fonte_texto())
	_tema.set_font_size("font_size", "OptionButton", 18)
	_tema.set_color("font_color", "OptionButton", Color.WHITE)
	_tema.set_stylebox("normal", "CheckButton", caixa_estilo(Color(0, 0, 0, 0)))
	_tema.set_stylebox("hover", "CheckButton", caixa_estilo(Color(1, 1, 1, 0.06), Color(0, 0, 0, 0), 0, 6))
	_tema.set_stylebox("focus", "CheckButton", caixa_estilo(Color(1, 1, 1, 0.06), Constantes.COR_ROSA, 2, 6))
	_tema.set_font("font", "CheckButton", fonte_texto())
	_tema.set_font_size("font_size", "CheckButton", 18)
	_tema.set_stylebox("panel", "PopupMenu", caixa_estilo(Color(0.09, 0.09, 0.09), Constantes.COR_ROSA, 3, 6))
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


## Botão adesivo. `cor` opcional pinta o adesivo (ex.: verde para "confirmar", vermelho para "sair").
static func botao(texto: String, acao: Callable, tamanho: int = 26, cor: Color = Color(0, 0, 0, 0)) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", tamanho)
	b.custom_minimum_size = Vector2(0, tamanho * 2.0)
	if cor.a > 0.0:
		b.add_theme_stylebox_override("normal", adesivo(cor))
	b.pressed.connect(func():
		Audio.tocar("clique", -4.0)
		acao.call()
	)
	b.mouse_entered.connect(func(): Audio.tocar("selecionar", -14.0, 0.05))
	# Pulinho de adesivo ao ganhar foco.
	b.focus_entered.connect(func(): _pulinho(b))
	b.mouse_entered.connect(func(): _pulinho(b))
	return b


## Botão de ação principal (zine): adesivo verde ácido com letra preta — JOGAR, DROPAR!, CONTINUAR...
static func botao_principal(texto: String, acao: Callable, tamanho: int = 30) -> Button:
	var b := botao(texto, acao, tamanho)
	pintar_principal(b)
	return b


## Pinta um botão como ação principal (verde ácido) ou, com `ativo` false, como ação indisponível
## (concreto apagado). Usado também por botões que mudam de estado (COMPRAR com ou sem latinhas).
static func pintar_principal(b: Button, ativo := true) -> void:
	var cores := ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]
	if not ativo:
		for estado in ["hover", "focus", "pressed", "hover_pressed"]:
			b.remove_theme_stylebox_override(estado)
		for cor in cores:
			b.remove_theme_color_override(cor)
		b.remove_theme_constant_override("outline_size")
		b.add_theme_stylebox_override("normal", adesivo_com_fita(Color(0.34, 0.34, 0.33)))
		return
	var verde := adesivo_com_fita(Constantes.COR_VERDE_ACIDO)
	var claro := adesivo_com_fita(Constantes.COR_VERDE_ACIDO.lightened(0.35), true)
	var apertado := adesivo_com_fita(Constantes.COR_PAPEL, false, true)
	b.add_theme_stylebox_override("normal", verde)
	b.add_theme_stylebox_override("hover", claro)
	b.add_theme_stylebox_override("focus", claro)
	b.add_theme_stylebox_override("pressed", apertado)
	b.add_theme_stylebox_override("hover_pressed", apertado)
	for cor in cores:
		b.add_theme_color_override(cor, Constantes.COR_PRETO)
	b.add_theme_constant_override("outline_size", 0)


# --- Botões com personalidade -------------------------------------------------------------------
## Placa de lixa de skate (grip) com contorno grosso e quatro parafusos nos cantos. Os cantos não
## esticam (9 fatias) e a lixa do meio se repete, então serve para qualquer largura de botão.
## Estados: "normal", "foco" (borda rosa e lixa um pouco mais clara), "apertado" (borda verde ácido)
## e "desligado" (lixa gasta, parafusos apagados).
static func placa_de_grip(estado := "normal") -> StyleBoxTexture:
	var chave := "grip_" + estado
	if not _texturas.has(chave):
		_texturas[chave] = _desenhar_grip(estado)
	var estilo := StyleBoxTexture.new()
	estilo.texture = _texturas[chave]
	estilo.texture_margin_left = 22
	estilo.texture_margin_right = 22
	estilo.texture_margin_top = 20
	estilo.texture_margin_bottom = 22
	estilo.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	estilo.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	estilo.content_margin_left = 30
	estilo.content_margin_right = 30
	estilo.content_margin_top = 10
	estilo.content_margin_bottom = 14
	return estilo


static func _desenhar_grip(estado: String) -> ImageTexture:
	var w := 120
	var h := 60
	var sombra := 5
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4711
	var lixa := Color(0.1, 0.1, 0.11)
	var borda := Constantes.COR_TINTA
	var parafuso := Color(0.78, 0.8, 0.84)
	match estado:
		"foco":
			lixa = Color(0.16, 0.13, 0.17)
			borda = Constantes.COR_ROSA
		"apertado":
			lixa = Color(0.12, 0.15, 0.1)
			borda = Constantes.COR_VERDE_ACIDO
		"desligado":
			lixa = Color(0.22, 0.22, 0.22, 0.92)
			borda = Color(0.12, 0.12, 0.13)
			parafuso = Color(0.42, 0.42, 0.44)
	var pw := w - sombra
	var ph := h - sombra
	# Sombra dura (deslocada para baixo e para a direita).
	for y in range(sombra, h):
		for x in range(sombra, w):
			if _dentro_arredondado(x - sombra, y - sombra, pw, ph, 7):
				img.set_pixel(x, y, Color(0, 0, 0, 0.55))
	for y in ph:
		for x in pw:
			if not _dentro_arredondado(x, y, pw, ph, 7):
				continue
			var na_borda := not _dentro_arredondado(x, y, pw, ph, 7, 3)
			var cor := borda
			if not na_borda:
				var grao := rng.randf()
				cor = lixa.lightened(0.12) if grao < 0.12 else (lixa.darkened(0.3) if grao > 0.86 else lixa)
				if y == 3 or y == 4:
					cor = cor.lightened(0.1)  # quina de cima pegando luz
				elif y == ph - 5:
					cor = cor.darkened(0.25)
			img.set_pixel(x, y, cor)
	for c: Vector2i in [Vector2i(11, 11), Vector2i(pw - 12, 11), Vector2i(11, ph - 12), Vector2i(pw - 12, ph - 12)]:
		_parafuso(img, c, parafuso)
	return ImageTexture.create_from_image(img)


static func _dentro_arredondado(x: int, y: int, w: int, h: int, raio: int, recuo := 0) -> bool:
	var x0 := recuo
	var y0 := recuo
	var x1 := w - 1 - recuo
	var y1 := h - 1 - recuo
	if x < x0 or y < y0 or x > x1 or y > y1:
		return false
	var r := maxi(raio - recuo, 1)
	var cx := clampi(x, x0 + r, x1 - r)
	var cy := clampi(y, y0 + r, y1 - r)
	return Vector2(x - cx, y - cy).length() <= r + 0.3


## Parafuso de base de truck: cabeça prateada com contorno e fenda em cruz.
static func _parafuso(img: Image, c: Vector2i, cor: Color) -> void:
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			var d := Vector2(dx, dy).length()
			if d <= 4.3:
				var tom := cor.lightened(0.25) if dx + dy < -2 else (cor.darkened(0.3) if dx + dy > 2 else cor)
				img.set_pixel(c.x + dx, c.y + dy, Constantes.COR_TINTA if d > 3.3 else tom)
	for k in range(-2, 3):
		img.set_pixel(c.x + k, c.y, Color(0.15, 0.15, 0.17))
		img.set_pixel(c.x, c.y + k, Color(0.15, 0.15, 0.17))


## Adesivo de ação principal: recorte com borda branca de vinil, contorno preto, sombra dura e
## dois pedaços de fita crepe segurando nos cantos. `realce` engrossa a sombra (foco) e
## `apertado` tira a sombra (o adesivo "afunda").
static func adesivo_com_fita(cor: Color, realce := false, apertado := false) -> StyleBoxTexture:
	var chave := "fita_%s_%s_%s" % [cor.to_html(), realce, apertado]
	if not _texturas.has(chave):
		_texturas[chave] = _desenhar_adesivo(cor, realce, apertado)
	var estilo := StyleBoxTexture.new()
	estilo.texture = _texturas[chave]
	estilo.texture_margin_left = 30
	estilo.texture_margin_right = 30
	estilo.texture_margin_top = 22
	estilo.texture_margin_bottom = 24
	estilo.content_margin_left = 30
	estilo.content_margin_right = 30
	estilo.content_margin_top = 10
	estilo.content_margin_bottom = 14
	return estilo


static func _desenhar_adesivo(cor: Color, realce: bool, apertado: bool) -> ImageTexture:
	var w := 140
	var h := 64
	var sombra := 0 if apertado else (8 if realce else 6)
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var pw := w - 8
	var ph := h - 8
	var ox := 0 if not apertado else 3
	var oy := 0 if not apertado else 3
	if sombra > 0:
		for y in ph:
			for x in pw:
				if _dentro_arredondado(x, y, pw, ph, 10):
					img.set_pixel(x + sombra, y + sombra, Color(0, 0, 0, 0.6))
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for y in ph:
		for x in pw:
			if not _dentro_arredondado(x, y, pw, ph, 10):
				continue
			var pixel := Constantes.COR_TINTA
			if _dentro_arredondado(x, y, pw, ph, 10, 6):
				# Miolo do adesivo com um pouco de grão de impressão.
				pixel = cor.darkened(0.06) if rng.randf() < 0.08 else cor
				if y < 10:
					pixel = pixel.lightened(0.08)
			elif _dentro_arredondado(x, y, pw, ph, 10, 2):
				pixel = Color(0.97, 0.96, 0.92)  # borda branca do recorte
			img.set_pixel(x + ox, y + oy, pixel)
	# Fita crepe nos cantos (de cima à esquerda e de baixo à direita), meio transparente.
	_fita_crepe(img, Vector2(14 + ox, 8 + oy), -0.6)
	_fita_crepe(img, Vector2(pw - 14 + ox, ph - 9 + oy), -0.6)
	return ImageTexture.create_from_image(img)


static func _fita_crepe(img: Image, centro: Vector2, angulo: float) -> void:
	var eixo := Vector2(cos(angulo), sin(angulo))
	var normal := Vector2(-eixo.y, eixo.x)
	var tom := Color(0.93, 0.88, 0.68, 0.8)
	for y in img.get_height():
		for x in img.get_width():
			var d := Vector2(x, y) - centro
			var ao_longo := d.dot(eixo)
			var de_lado := d.dot(normal)
			if absf(ao_longo) <= 13.0 and absf(de_lado) <= 5.0:
				# Pontas serrilhadas (fita rasgada com a mão).
				if absf(ao_longo) > 11.0 and (int(de_lado) % 2 == 0):
					continue
				var base := img.get_pixel(x, y)
				var mistura := tom if base.a < 0.05 else base.lerp(Color(tom, 1.0), tom.a)
				img.set_pixel(x, y, Color(mistura, maxf(base.a, tom.a)))


static func _pulinho(controle: Control) -> void:
	if not controle.is_inside_tree():
		return
	controle.pivot_offset = controle.size * 0.5
	var t := controle.create_tween()
	t.tween_property(controle, "scale", Vector2(1.06, 1.06), 0.06)
	t.tween_property(controle, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK)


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
static func painel(cor: Color = Color(0.09, 0.09, 0.09, 0.96), borda: Color = Constantes.COR_TINTA) -> PanelContainer:
	var p := PanelContainer.new()
	var estilo := adesivo(cor, borda, 4, 7, 0.03, 18)
	p.add_theme_stylebox_override("panel", estilo)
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
	botao.expand_icon = true
	botao.add_theme_constant_override("icon_max_width", tamanho)
	return botao


## Textura da moeda para usar como ícone de botão (Button.icon).
static func textura_latinha() -> Texture2D:
	return _textura(PASTA_ICONES_PIXEL + "moeda_latinha.png")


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


## Textura da tecla/botão principal de uma ação (teclado por padrão; controle se `controle`).
static func textura_da_acao(acao: String, controle := false) -> Texture2D:
	for evento in InputMap.action_get_events(acao) if InputMap.has_action(acao) else []:
		var nome := _nome_da_tecla(evento, controle)
		if nome != "":
			var tex := _textura(PASTA_TECLAS + nome + ".png")
			if tex:
				return tex
	return null


static func _nome_da_tecla(evento: InputEvent, controle: bool) -> String:
	if controle:
		if evento is InputEventJoypadButton:
			match (evento as InputEventJoypadButton).button_index:
				JOY_BUTTON_A: return "xbox_button_a"
				JOY_BUTTON_B: return "xbox_button_b"
				JOY_BUTTON_X: return "xbox_button_x"
				JOY_BUTTON_Y: return "xbox_button_y"
				JOY_BUTTON_LEFT_SHOULDER: return "xbox_lb"
				JOY_BUTTON_RIGHT_SHOULDER: return "xbox_rb"
				JOY_BUTTON_DPAD_UP: return "xbox_dpad_up"
				JOY_BUTTON_DPAD_DOWN: return "xbox_dpad_down"
				JOY_BUTTON_DPAD_LEFT: return "xbox_dpad_left"
				JOY_BUTTON_DPAD_RIGHT: return "xbox_dpad_right"
				JOY_BUTTON_START: return "xbox_button_menu"
				JOY_BUTTON_BACK: return "xbox_button_view"
		elif evento is InputEventJoypadMotion:
			var eixo := (evento as InputEventJoypadMotion).axis
			if eixo == JOY_AXIS_TRIGGER_LEFT:
				return "xbox_lt"
			if eixo == JOY_AXIS_TRIGGER_RIGHT:
				return "xbox_rt"
			return "xbox_stick_l" if eixo <= JOY_AXIS_LEFT_Y else "xbox_stick_r"
		return ""
	if evento is InputEventKey:
		var codigo := (evento as InputEventKey).physical_keycode
		if codigo == KEY_NONE:
			codigo = (evento as InputEventKey).keycode
		match codigo:
			KEY_SPACE: return "keyboard_space"
			KEY_SHIFT: return "keyboard_shift"
			KEY_CTRL: return "keyboard_ctrl"
			KEY_ALT: return "keyboard_alt"
			KEY_ESCAPE: return "keyboard_escape"
			KEY_ENTER: return "keyboard_enter"
			KEY_TAB: return "keyboard_tab"
			KEY_BACKSPACE: return "keyboard_backspace"
			KEY_UP: return "keyboard_arrow_up"
			KEY_DOWN: return "keyboard_arrow_down"
			KEY_LEFT: return "keyboard_arrow_left"
			KEY_RIGHT: return "keyboard_arrow_right"
		var texto := OS.get_keycode_string(codigo).to_lower()
		if texto.length() == 1:
			return "keyboard_" + texto
	elif evento is InputEventMouseButton:
		match (evento as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: return "mouse_left"
			MOUSE_BUTTON_RIGHT: return "mouse_right"
	return ""


## Ícone da tecla de uma ação; sem ícone, cai para um adesivo com o nome da tecla.
static func tecla(acao: String, tamanho: float = 44.0, controle := false) -> Control:
	var tex := textura_da_acao(acao, controle)
	if tex:
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(tamanho, tamanho)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return t
	var nome := acao
	for evento in InputMap.action_get_events(acao) if InputMap.has_action(acao) else []:
		nome = evento.as_text().replace(" (Physical)", "")
		break
	var r := rotulo(nome.to_upper(), int(tamanho * 0.45), Constantes.COR_TINTA, true, 0)
	var caixa := PanelContainer.new()
	caixa.add_theme_stylebox_override("panel", caixa_estilo(Color(0.95, 0.93, 0.9), Constantes.COR_TINTA, 3, 6, 6))
	caixa.add_child(r)
	return caixa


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
	"F": "manobra_flip", "G": "manobra_giro", "R": "manobra_grind", "P": "pular",
	"S": "manobra_flip", "K": "manobra_giro", "X": "manobra_grind",
}
const SETA_DO_TOKEN := {"C": "keyboard_arrow_up", "B": "keyboard_arrow_down", "E": "keyboard_arrow_left", "D": "keyboard_arrow_right"}


## Ícone de um símbolo de sequência: direções viram setas; botões viram a tecla da ação.
static func icone_do_token(token: String, tamanho: float = 34.0, cor := Color.WHITE) -> Control:
	if SETA_DO_TOKEN.has(token):
		var t := TextureRect.new()
		t.texture = _textura(PASTA_TECLAS + SETA_DO_TOKEN[token] + ".png")
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(tamanho, tamanho)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.modulate = cor
		return t
	var controle := tecla(ACAO_DO_TOKEN.get(token, token), tamanho)
	controle.modulate = cor
	return controle


## Fileira de teclas de uma sequência (ex.: ↓ ↑ J). `tokens` aceita PackedStringArray ou Array.
static func teclas_da_sequencia(tokens, tamanho: float = 34.0, cor := Color.WHITE) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", int(tamanho * 0.08))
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
