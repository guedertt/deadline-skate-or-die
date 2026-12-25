class_name LegendaDeCutscene
extends CanvasLayer
## O que aparece por cima da cutscene: faixas de cinema, fala (fita Dymo com o nome + papel xerocado),
## narração, quadro de zine, créditos, círculo de pular e as passagens de uma cena para outra.

const FAIXA := 74.0
const LETRAS_POR_SEGUNDO := 46.0
const LARGURA_DA_FALA := 860.0
const TEMPO_DO_AVISO := 1.8

var raiz: Control
## Quanto do círculo de pular já encheu (0 a 1).
var pulando := 0.0

var _fala: PanelContainer
var _cabeca: HBoxContainer
var _texto: Label
var _narracao: PanelContainer
var _narracao_texto: Label
var _tecla: Control
var _quadro: Control
var _credito: Control
var _clarao: ColorRect
var _vidro: ColorRect
var _passagem: TextureRect
var _risco: ColorRect
var _circulo: Control
var _aviso := 0.0
var _escrevendo: Label
var _letras := 0.0
var _tom := 1.0
var _tempo := 0.0
var _t_clarao := 0.0
var _dur_clarao := 1.0
var _t_passagem := 0.0
var _dur_passagem := 0.0
var _tipo_da_passagem := ""
var _ultima_letra := 0


func _init() -> void:
	layer = 5
	name = "Legenda"


func montar() -> void:
	# Vidro do olho de peixe: distorce só a imagem 3D, por baixo de todo o resto.
	_vidro = ColorRect.new()
	_vidro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vidro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/olho_de_peixe.gdshader")
	_vidro.material = material
	_vidro.visible = false
	add_child(_vidro)
	raiz = Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = TemaDaInterface.tema()
	add_child(raiz)
	_passagem = TextureRect.new()
	_passagem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_passagem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_passagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_passagem.visible = false
	var corte := ShaderMaterial.new()
	corte.shader = load("res://recursos/shaders/cortina_de_xerox.gdshader")
	_passagem.material = corte
	raiz.add_child(_passagem)
	_clarao = ColorRect.new()
	_clarao.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clarao.modulate.a = 0.0
	raiz.add_child(_clarao)
	_faixa(true)
	_faixa(false)
	_montar_fala()
	_montar_narracao()
	_circulo = Control.new()
	_circulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_circulo.anchor_left = 1.0
	_circulo.anchor_right = 1.0
	_circulo.offset_left = -330
	_circulo.offset_right = -24
	_circulo.offset_top = 10
	_circulo.offset_bottom = FAIXA - 8
	_circulo.modulate.a = 0.0
	_circulo.draw.connect(_desenhar_circulo)
	raiz.add_child(_circulo)
	var linha := HBoxContainer.new()
	linha.name = "Aviso"
	linha.alignment = BoxContainer.ALIGNMENT_END
	linha.add_theme_constant_override("separation", 8)
	linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	linha.offset_right = -58
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_circulo.add_child(linha)
	linha.add_child(TemaDaInterface.rotulo("SEGURE", 16, Constantes.COR_PAPEL, true, 5))
	linha.add_child(TemaDaInterface.tecla("pausar", 60.0 if Configuracoes.no_celular() else 28.0))
	linha.add_child(TemaDaInterface.rotulo("PARA PULAR", 16, Constantes.COR_PAPEL, true, 5))


func _montar_fala() -> void:
	_fala = PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(Constantes.COR_PAPEL, Constantes.COR_PRETO, 3, 2, 18.0)
	estilo.shadow_color = Color(0, 0, 0, 0.55)
	estilo.shadow_offset = Vector2(7, 7)
	estilo.shadow_size = 1
	_fala.add_theme_stylebox_override("panel", estilo)
	_fala.anchor_left = 0.5
	_fala.anchor_right = 0.5
	_fala.anchor_top = 1.0
	_fala.anchor_bottom = 1.0
	_fala.offset_left = -LARGURA_DA_FALA * 0.5 - 20
	_fala.offset_right = LARGURA_DA_FALA * 0.5 + 20
	_fala.offset_top = -154
	_fala.offset_bottom = -14
	_fala.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_fala.rotation = deg_to_rad(-0.8)
	_fala.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fala.visible = false
	raiz.add_child(_fala)
	var linha := VBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	_fala.add_child(linha)
	_cabeca = HBoxContainer.new()
	linha.add_child(_cabeca)
	_texto = TemaDaInterface.rotulo_marcador("", 25, Constantes.COR_PRETO, 0)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(LARGURA_DA_FALA - 40, 66)
	_texto.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	linha.add_child(_texto)
	_tecla = TemaDaInterface.tecla("ui_accept", 30.0)
	_tecla.anchor_left = 0.5
	_tecla.anchor_top = 1.0
	_tecla.visible = false
	raiz.add_child(_tecla)


## Caixa amarela de gibi no alto, à esquerda.
func _montar_narracao() -> void:
	_narracao = PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(Constantes.COR_AMARELO, Constantes.COR_PRETO, 3, 0, 14.0)
	estilo.shadow_color = Color(0, 0, 0, 0.5)
	estilo.shadow_offset = Vector2(6, 6)
	estilo.shadow_size = 1
	_narracao.add_theme_stylebox_override("panel", estilo)
	_narracao.position = Vector2(56, FAIXA + 22)
	_narracao.rotation = deg_to_rad(-1.4)
	_narracao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_narracao.visible = false
	raiz.add_child(_narracao)
	_narracao_texto = TemaDaInterface.rotulo_marcador("", 23, Constantes.COR_PRETO, 0)
	_narracao_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narracao_texto.custom_minimum_size = Vector2(600, 0)
	_narracao_texto.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_narracao.add_child(_narracao_texto)


func _faixa(cima: bool) -> void:
	var faixa := ColorRect.new()
	faixa.color = Color(0.02, 0.02, 0.02)
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.anchor_right = 1.0
	if cima:
		faixa.offset_bottom = FAIXA
	else:
		faixa.anchor_top = 1.0
		faixa.anchor_bottom = 1.0
		faixa.offset_top = -FAIXA
	raiz.add_child(faixa)


# --- Fala e narração ------------------------------------------------------------------------------------
func falar(quem: String, nome: String, texto: String) -> void:
	esconder_texto()
	Audio.tocar("folha", -16.0, 0.15)
	_letras = 0.0
	_ultima_letra = 0
	var skatista := _skatista(quem)
	_tom = skatista.tom_da_voz if skatista else 0.9
	if quem == "":
		_narracao_texto.text = texto
		_narracao_texto.visible_characters = 0
		_narracao.visible = true
		_narracao.reset_size()
		_escrevendo = _narracao_texto
		return
	for filho in _cabeca.get_children():
		_cabeca.remove_child(filho)
		filho.queue_free()
	_cabeca.add_child(TemaDaInterface.fita_dymo(nome.to_upper(), skatista.cor_da_fala if skatista else Constantes.COR_CIANO, 21, -3.0))
	_texto.text = texto
	_texto.visible_characters = 0
	_fala.visible = true
	_escrevendo = _texto


func terminou_de_escrever() -> bool:
	return _escrevendo == null or _escrevendo.visible_characters < 0


func completar_texto() -> void:
	if _escrevendo:
		_escrevendo.visible_characters = -1


func esconder_texto() -> void:
	_fala.visible = false
	_narracao.visible = false
	_tecla.visible = false
	_escrevendo = null


## Linhas que a fala atual ocupa (testes).
func linhas_da_fala() -> int:
	return _texto.get_line_count()


# --- Quadro de zine -----------------------------------------------------------------------------------------
## Página inteira (título de letras recortadas + linha escrita à mão). Devolve a coluna, para a pergunta do tutorial.
func mostrar_quadro(titulo: String, linha: String) -> VBoxContainer:
	esconder_quadro()
	esconder_texto()
	Audio.tocar("folha", -8.0, 0.1)
	_quadro = Control.new()
	_quadro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_quadro)
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.03, 0.04, 0.72)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quadro.add_child(fundo)
	var folha := FolhaDeZine.folha(Vector2(860, 360), float(titulo.length()) * 0.37, -1.8 if titulo.length() % 2 == 0 else 1.6)
	_quadro.add_child(folha)
	var coluna := VBoxContainer.new()
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 26)
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.offset_left = 50
	coluna.offset_right = -50
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folha.add_child(coluna)
	var linhas := quebrar_titulo(titulo)
	var maior := 1
	for l: String in linhas:
		maior = maxi(maior, l.length())
	var tamanho := mini(64, int(740.0 / (1.15 * maior)))
	for l: String in linhas:
		var recortado := FolhaDeZine.titulo_recortado(l, tamanho)
		recortado.alignment = BoxContainer.ALIGNMENT_CENTER
		coluna.add_child(recortado)
	if linha != "":
		var texto := TemaDaInterface.rotulo_marcador("", 24, Constantes.COR_PRETO, 0)
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto.text = linha
		coluna.add_child(texto)
	folha.scale = Vector2(1.08, 1.08)
	create_tween().tween_property(folha, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return coluna


## Títulos com mais de 13 letras quebram em duas linhas, no espaço mais perto do meio.
static func quebrar_titulo(titulo: String) -> PackedStringArray:
	if titulo.length() <= 13 or not titulo.contains(" "):
		return PackedStringArray([titulo])
	var meio := titulo.length() / 2
	var melhor := -1
	for i in titulo.length():
		if titulo[i] == " " and (melhor < 0 or absi(i - meio) < absi(melhor - meio)):
			melhor = i
	return PackedStringArray([titulo.substr(0, melhor), titulo.substr(melhor + 1)])


func esconder_quadro() -> void:
	if _quadro and is_instance_valid(_quadro):
		_quadro.queue_free()
	_quadro = null


# --- Créditos --------------------------------------------------------------------------------------------------
## Tira de papel no canto: a cena continua aparecendo atrás.
func mostrar_credito(titulo: String, linha: String) -> void:
	if is_instance_valid(_credito):
		_credito.queue_free()
	_credito = null
	if titulo == "":
		return
	var tira := VBoxContainer.new()
	tira.add_theme_constant_override("separation", 8)
	tira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(tira)
	var cabeca := TemaDaInterface.fita_dymo(titulo, Constantes.COR_VERMELHO, 24, -2.0)
	cabeca.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tira.add_child(cabeca)
	var papel := TemaDaInterface.fita(linha, 20, Constantes.COR_PAPEL, Constantes.COR_PRETO)
	papel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tira.add_child(papel)
	tira.position = Vector2(64, 720 - FAIXA - 128)
	_credito = tira


# --- Clarão, lente e passagens ------------------------------------------------------------------------------
func clarao(cor: Color, duracao: float) -> void:
	_clarao.color = cor
	_dur_clarao = maxf(duracao, 0.05)
	_t_clarao = _dur_clarao


func definir_peixe(valor: float) -> void:
	_vidro.visible = valor > 0.01
	(_vidro.material as ShaderMaterial).set_shader_parameter("forca", valor)


## Guarda a imagem que está na tela e a desmancha por cima da próxima cena. tipo: "fusao", "xerox" ou "preto".
func passar_cena(tipo: String, duracao: float) -> void:
	_tipo_da_passagem = tipo
	_dur_passagem = duracao
	_t_passagem = duracao
	var material := _passagem.material as ShaderMaterial
	material.set_shader_parameter("modo", {"fusao": 0, "xerox": 1, "preto": 2}.get(tipo, 0))
	material.set_shader_parameter("andamento", 0.0)
	_passagem.texture = null
	if DisplayServer.get_name() != "headless" and tipo != "preto":
		RenderingServer.force_draw(false)  # sem a última fala na imagem
		var imagem := get_viewport().get_texture().get_image()
		if imagem and not imagem.is_empty():
			_passagem.texture = ImageTexture.create_from_image(imagem)
	if _passagem.texture == null:
		material.set_shader_parameter("modo", 2)
		_passagem.texture = ImageTexture.create_from_image(Image.create(4, 4, false, Image.FORMAT_RGB8))
	_passagem.visible = true
	if tipo == "xerox":
		Audio.tocar("folha", -6.0, 0.05, 0.7)


# --- Pular --------------------------------------------------------------------------------------------------------
func avisar_como_pular() -> void:
	_aviso = TEMPO_DO_AVISO


func _desenhar_circulo() -> void:
	var c := Vector2(_circulo.size.x - 24, _circulo.size.y * 0.5)
	_circulo.draw_arc(c, 17.0, 0.0, TAU, 28, Color(0, 0, 0, 0.7), 9.0)
	_circulo.draw_arc(c, 17.0, 0.0, TAU, 28, Color(1, 1, 1, 0.25), 4.0)
	if pulando > 0.0:
		_circulo.draw_arc(c, 17.0, -PI * 0.5, -PI * 0.5 + TAU * pulando, 28, Constantes.COR_VERDE_ACIDO, 6.0)


# --- Quadro a quadro -------------------------------------------------------------------------------------------
func atualizar(delta: float, pode_avancar: bool) -> void:
	_tempo += delta
	if _escrevendo and _escrevendo.visible_characters >= 0:
		_letras += delta * LETRAS_POR_SEGUNDO
		var total := _escrevendo.text.length()
		_escrevendo.visible_characters = mini(int(_letras), total)
		if _escrevendo == _texto and int(_letras) - _ultima_letra >= 4:
			_ultima_letra = int(_letras)
			Audio.tocar("clique", -21.0, 0.12, _tom)
		if int(_letras) >= total:
			_escrevendo.visible_characters = -1
	_tecla.visible = pode_avancar and terminou_de_escrever() and _escrevendo != null
	if _tecla.visible:
		var caixa := _fala if _escrevendo == _texto else _narracao
		_tecla.position = caixa.position + caixa.size - Vector2(20, 16)
		_tecla.scale = Vector2.ONE * (1.0 + 0.1 * sin(_tempo * 6.0))
	_t_clarao = maxf(_t_clarao - delta, 0.0)
	var luz := _t_clarao / _dur_clarao
	_clarao.modulate.a = luz * luz * (0.35 if Configuracoes.reduzir_efeitos else 1.0)
	if _passagem.visible:
		_t_passagem -= delta
		(_passagem.material as ShaderMaterial).set_shader_parameter("andamento", clampf(1.0 - _t_passagem / maxf(_dur_passagem, 0.01), 0.0, 1.0))
		if _t_passagem <= 0.0:
			_passagem.visible = false
			_passagem.texture = null
	_aviso = maxf(_aviso - delta, 0.0)
	_circulo.modulate.a = move_toward(_circulo.modulate.a, 1.0 if pulando > 0.0 or _aviso > 0.0 or Configuracoes.usando_toque else 0.0, delta * 6.0)
	_circulo.queue_redraw()


## Os dados de quem fala, se for skatista (cor do nome e tom do murmúrio saem de lá).
static func _skatista(quem: String) -> DadosDoPersonagem:
	for p: DadosDoPersonagem in BancoDeDados.personagens():
		if String(p.id) == quem:
			return p
	return null
