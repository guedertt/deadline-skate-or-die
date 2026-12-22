class_name FolhaDeZine
extends RefCounted
## Peças da identidade "zine xerocado" usadas por mais de uma tela (pausa, menu do Esc da loja,
## lista de cutscenes): a folha de papel com sombra e fitas, o título de letras recortadas de
## revista e a opção escrita à mão que ganha marca-texto e seta quando está em foco.

const CORES_RECORTE := [Constantes.COR_PRETO, Constantes.COR_ROSA, Constantes.COR_PRETO, Constantes.COR_AMARELO,
	Constantes.COR_PRETO, Constantes.COR_VERDE_ACIDO, Constantes.COR_PRETO]


## Folha de papel xerocado (com sombra, três pedaços de fita e grão de toner), torta.
static func folha(tamanho: Vector2, semente: float, rotacao_graus := -1.6) -> Control:
	var folha := Control.new()
	folha.set_anchors_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(folha, -tamanho * 0.5, tamanho)
	folha.pivot_offset = tamanho * 0.5
	folha.rotation = deg_to_rad(rotacao_graus)
	var sombra := ColorRect.new()
	sombra.color = Color(0, 0, 0, 0.6)
	sombra.position = Vector2(14, 16)
	sombra.size = tamanho
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folha.add_child(sombra)
	var papel := ColorRect.new()
	papel.size = tamanho
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/papel_xerox.gdshader")
	material.set_shader_parameter("semente", semente)
	papel.material = material
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folha.add_child(papel)
	for canto: Array in [[Vector2(-34, 4), -32.0], [Vector2(tamanho.x - 84, -18), 28.0], [Vector2(-30, tamanho.y - 44), 30.0]]:
		var fita := ColorRect.new()
		fita.color = Color(0.95, 0.92, 0.72, 0.72)
		fita.size = Vector2(110, 28)
		fita.position = canto[0]
		fita.rotation = deg_to_rad(canto[1])
		fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
		folha.add_child(fita)
	return folha


## Título com letras recortadas de revista (quadradinhos de papel colorido tortos).
static func titulo_recortado(texto: String, tamanho := 74) -> HBoxContainer:
	var titulo := HBoxContainer.new()
	titulo.add_theme_constant_override("separation", 2)
	titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var i := 0
	for letra in texto:
		if letra == " ":
			var vao := Control.new()
			vao.custom_minimum_size = Vector2(tamanho * 0.3, 0)
			titulo.add_child(vao)
			continue
		titulo.add_child(letra_recortada(letra, CORES_RECORTE[i % CORES_RECORTE.size()], i, tamanho))
		i += 1
	return titulo


static func letra_recortada(letra: String, cor: Color, indice: int, tamanho := 74) -> Control:
	var fundo := PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(cor, Color(0, 0, 0, 0), 0, 0, 10.0)
	estilo.content_margin_top = 0
	estilo.content_margin_bottom = 0
	fundo.add_theme_stylebox_override("panel", estilo)
	var texto_cor := Constantes.COR_PAPEL if cor == Constantes.COR_PRETO else Constantes.COR_PRETO
	var r := TemaDaInterface.rotulo_pixo(letra, tamanho if indice % 3 != 1 else int(tamanho * 0.9), texto_cor, 0)
	r.add_theme_constant_override("line_spacing", -20)
	fundo.add_child(r)
	fundo.rotation = deg_to_rad([-6.0, 4.0, -2.0, 7.0, -5.0, 3.0, -4.0][indice % 7])
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fundo


## Opção escrita à mão: tinta preta sobre o papel; com foco ganha marca-texto e uma seta.
static func opcao(texto: String, acao: Callable, indice: int, cor_marca := Constantes.COR_AMARELO, tamanho := 26,
		largura := 380.0) -> Button:
	var b := TemaDaInterface.botao("   " + texto, acao, tamanho)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(largura, tamanho * 1.6)
	b.add_theme_font_override("font", TemaDaInterface.fonte_pixo())
	var vazio := StyleBoxEmpty.new()
	var marca := StyleBoxFlat.new()
	marca.bg_color = Color(cor_marca, 0.85)
	marca.skew = Vector2(-0.18, 0)
	marca.expand_margin_left = 4
	marca.expand_margin_right = 10
	marca.content_margin_left = 0
	for estado in ["normal", "disabled"]:
		b.add_theme_stylebox_override(estado, vazio)
	for estado in ["hover", "focus", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(estado, marca)
	for cor in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(cor, Constantes.COR_PRETO)
	b.add_theme_color_override("font_disabled_color", Color(0, 0, 0, 0.35))
	b.add_theme_constant_override("outline_size", 0)
	var seta := TemaDaInterface.rotulo_pixo("→", tamanho, Constantes.COR_PRETO, 0)
	seta.position = Vector2(-6, -2)
	seta.visible = false
	seta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(seta)
	b.focus_entered.connect(seta.set_visible.bind(true))
	b.focus_exited.connect(seta.set_visible.bind(false))
	b.mouse_entered.connect(b.grab_focus)
	b.rotation = deg_to_rad([-0.8, 0.6, -0.4, 0.9, -0.6, 0.4][indice % 6])
	return b
