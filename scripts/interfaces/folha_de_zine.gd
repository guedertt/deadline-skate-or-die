class_name FolhaDeZine
extends RefCounted
## Peças da identidade "zine xerocado" usadas por mais de uma tela (pausa, menu do Esc da loja,
## lista de cutscenes): a folha de papel com sombra e fitas, o título de letras recortadas de
## revista e as opções em tábuas pregadas na folha.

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


## Opção do menu: uma tábua pregada torta na folha (alinhada à esquerda). O mouse dá o foco.
static func opcao(texto: String, acao: Callable, indice: int, tipo := TemaDaInterface.TipoDeBotao.COMUM, tamanho := 26,
		largura := 380.0) -> Button:
	var b := TemaDaInterface.botao(texto, acao, tamanho, tipo)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(largura, tamanho * 1.9)
	b.add_theme_font_override("font", TemaDaInterface.fonte_pixo())
	TemaDaInterface.vestir_botao(b, tipo, Vector4(26, 4, 20, 8))
	b.mouse_entered.connect(b.grab_focus)
	b.rotation = deg_to_rad([-0.8, 0.6, -0.4, 0.9, -0.6, 0.4][indice % 6])
	return b
