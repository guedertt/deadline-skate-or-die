class_name TelaDeGameOver
extends Control
## Tela de fim de jogo (zine punk), aberta depois da cena de morte:
## "SE FERROU!" carimbado, "FIM DE JOGO / PARTIDA ENCERRADA", uma frase sorteada, as seis
## estatísticas da partida em adesivos de papel tortos (com contagem subindo), o mini planeta
## congelado onde o skatista caiu (marcador piscando em vermelho) e os botões
## JOGAR NOVAMENTE (verde ácido, em destaque) e VOLTAR AO MENU (discreto).
## Só números reais da corrida (o resumo de `Corrida.encerrar`). Entra em etapas; os botões só
## aceitam clique depois que tudo entrou (ninguém sai sem querer apertando o que estava segurando).

## Frases sorteadas a cada morte (editáveis na cena).
@export var frases: PackedStringArray = PackedStringArray([
	"ESSA FOI FEIA.",
	"ATÉ OS ZUMBIS ANDAM MELHOR DE SKATE.",
	"CAIU FEIO, HEIN?",
	"A CIDADE NÃO PERDOA.",
	"ERA SÓ MAIS UMA MANOBRA...",
	"SEU SKATE NÃO VAI TE SALVAR.",
])

const ATRASO_DOS_BOTOES := 1.9
## [ícone pixel, título, inclinação (graus), deslocamento vertical]
const CARTOES := [
	["estat_tempo", "TEMPO SOBREVIVIDO", -2.5, 0.0],
	["estat_zumbis", "ZUMBIS ELIMINADOS", 1.8, 10.0],
	["moeda_latinha", "LATINHAS COLETADAS", -1.2, -4.0],
	["estat_nivel", "NÍVEL ALCANÇADO", 2.4, 6.0],
	["estat_pontos", "PONTUAÇÃO TOTAL", -1.6, -2.0],
	["estat_multiplicador", "MAIOR MULTIPLICADOR", 1.2, 12.0],
]
const TAMANHO_DO_CARTAO := Vector2(268, 96)

var _fundo: Control
var _conteudo: Control
var _botoes: Array[Button] = []
var _planeta: MiniPlaneta
var _frase_atual := ""
var _tempo := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	visible = false
	_fundo = Control.new()
	_fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	_fundo.draw.connect(_desenhar_fundo)
	add_child(_fundo)
	_conteudo = Control.new()
	_conteudo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_conteudo)


func _process(delta: float) -> void:
	if visible and _tempo < 1.0:
		_tempo += delta
		_fundo.queue_redraw()


## Fundo: preto de xerox por cima do rosto congelado, retícula nos cantos, faixa vermelha
## rasgada atrás do título e riscos de caneta.
func _desenhar_fundo() -> void:
	var t := _fundo.size
	var entrada := clampf(_tempo / 0.5, 0.0, 1.0)
	_fundo.draw_rect(Rect2(Vector2.ZERO, t), Color(Constantes.COR_PRETO, 0.86 * entrada))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1313
	# Retícula (pontos de meio-tom) que engrossa para os cantos.
	var passo := 14.0
	var y := 0.0
	var linha := 0
	while y < t.y:
		var x := passo * 0.5 * (linha % 2)
		while x < t.x:
			var p := Vector2(x, y)
			var canto := minf(p.length(), p.distance_to(t)) / t.length()
			var raio := (0.42 - canto) * 9.0
			if raio > 0.4:
				_fundo.draw_circle(p, raio, Color(Constantes.COR_CONCRETO_ESCURO, 0.6 * entrada))
			x += passo
		y += passo
		linha += 1
	# Faixa vermelha rasgada atrás do título (entra varrendo da esquerda).
	var largura := minf(t.x * 0.6, 820.0) * clampf((_tempo - 0.1) / 0.35, 0.0, 1.0)
	if largura > 10.0:
		var topo := 38.0
		var pontos := PackedVector2Array([Vector2(0, topo + 6)])
		var x2 := 0.0
		while x2 < largura:
			pontos.append(Vector2(x2, topo + rng.randf_range(-5.0, 5.0) - x2 * 0.03))
			x2 += 26.0
		pontos.append(Vector2(largura, topo - largura * 0.03 + 60.0))
		var x3 := largura
		while x3 > 0.0:
			pontos.append(Vector2(x3, topo + 126.0 + rng.randf_range(-6.0, 6.0) - x3 * 0.03))
			x3 -= 22.0
		pontos.append(Vector2(0, topo + 130))
		var sombra := PackedVector2Array()
		for p in pontos:
			sombra.append(p + Vector2(7, 7))
		_fundo.draw_colored_polygon(sombra, Constantes.COR_PRETO)
		_fundo.draw_colored_polygon(pontos, Constantes.COR_VERMELHO)
	# Riscos de caneta.
	for i in 6:
		var a := Vector2(rng.randf_range(0.0, t.x), rng.randf_range(0.0, t.y))
		var b := a + Vector2(rng.randf_range(-260, 260), rng.randf_range(-30, 30))
		_fundo.draw_line(a, b, Color(Constantes.COR_CONCRETO, 0.14 * entrada), 2.0)


func abrir(resumo: Dictionary) -> void:
	for filho in _conteudo.get_children():
		_conteudo.remove_child(filho)
		filho.queue_free()
	_botoes.clear()
	visible = true
	_tempo = 0.0
	get_tree().paused = true
	_frase_atual = sortear_frase()
	_montar_titulo()
	_montar_estatisticas(resumo)
	_montar_planeta(resumo)
	_montar_botoes()


func sortear_frase() -> String:
	if frases.is_empty():
		return ""
	return frases[randi() % frases.size()]


func frase_atual() -> String:
	return _frase_atual


func _montar_titulo() -> void:
	var titulo := TemaDaInterface.rotulo_com_fonte("SE FERROU!", TemaDaInterface.fonte_spray(), 108, Constantes.COR_PAPEL, 14)
	titulo.add_theme_color_override("font_shadow_color", Constantes.COR_PRETO)
	titulo.add_theme_constant_override("shadow_offset_x", 7)
	titulo.add_theme_constant_override("shadow_offset_y", 7)
	titulo.add_theme_constant_override("shadow_outline_size", 14)
	titulo.position = Vector2(50, 24)
	titulo.rotation = deg_to_rad(-2.0)
	titulo.pivot_offset = Vector2(270, 70)
	_conteudo.add_child(titulo)
	titulo.scale = Vector2.ONE * 2.4
	titulo.modulate.a = 0.0
	var carimbo := create_tween().set_parallel()
	carimbo.tween_property(titulo, "scale", Vector2.ONE, 0.22).set_delay(0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	carimbo.tween_property(titulo, "modulate:a", 1.0, 0.12).set_delay(0.15)
	carimbo.chain().tween_callback(func():
		Audio.tocar("impacto_forte", -6.0, 0.05, 0.7)
		_tremer(titulo, 10.0))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	linha.position = Vector2(64, 184)
	_conteudo.add_child(linha)
	var fim := TemaDaInterface.fita("FIM DE JOGO", 30, Constantes.COR_PAPEL, Constantes.COR_PRETO, -0.12)
	fim.rotation = deg_to_rad(-1.5)
	linha.add_child(fim)
	var encerrada := TemaDaInterface.rotulo_xerox("PARTIDA ENCERRADA", 22, Constantes.COR_CONCRETO_CLARO, 3)
	encerrada.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(encerrada)
	_entrar(linha, 0.45, Vector2(-40, 0))
	var frase := TemaDaInterface.rotulo_com_fonte(_frase_atual, TemaDaInterface.fonte_pixo(), 30, Constantes.COR_VERDE_ACIDO, 8)
	frase.name = "Frase"
	frase.position = Vector2(68, 236)
	frase.rotation = deg_to_rad(-1.2)
	_conteudo.add_child(frase)
	_entrar(frase, 0.6, Vector2(0, 14))


func _montar_estatisticas(resumo: Dictionary) -> void:
	var cabecalho := TemaDaInterface.fita("ESTATÍSTICAS DA PARTIDA", 20, Constantes.COR_CONCRETO_CLARO, Constantes.COR_PRETO, 0.1)
	cabecalho.position = Vector2(64, 294)
	cabecalho.rotation = deg_to_rad(1.0)
	_conteudo.add_child(cabecalho)
	_entrar(cabecalho, 0.75, Vector2(0, -10))
	var valores := valores_das_estatisticas(resumo)
	for i in CARTOES.size():
		var dados: Array = CARTOES[i]
		var cartao := _cartao(dados[0], dados[1], valores[i], i == 4)
		cartao.name = "Cartao%d" % i
		cartao.position = Vector2(60 + (i % 3) * 282, 344 + (i / 3) * 118 + float(dados[3]))
		cartao.rotation = deg_to_rad(float(dados[2]))
		_conteudo.add_child(cartao)
		_entrar(cartao, 0.85 + i * 0.09, Vector2(0, 30), true)


## Textos das seis estatísticas, na ordem dos cartões (só dados reais do resumo).
static func valores_das_estatisticas(resumo: Dictionary) -> Array[String]:
	return [
		BarraDeTempo.mm_ss(float(resumo.get("tempo_total", 0.0))),
		FuncoesAuxiliares.formatar_numero(int(resumo.get("abates", 0))),
		FuncoesAuxiliares.formatar_numero(int(resumo.get("latinhas", 0))),
		str(int(resumo.get("nivel", 1))),
		FuncoesAuxiliares.formatar_numero(int(resumo.get("pontuacao", 0))),
		"×" + PainelDeManobras.numero_com_virgula(float(resumo.get("maior_multiplicador", 1.0)), 2),
	]


## Adesivo de papel com um pedaço de fita no topo: ícone pixel, número grande e o nome.
func _cartao(icone: String, titulo: String, valor: String, destaque: bool) -> Control:
	var cartao := Control.new()
	cartao.size = TAMANHO_DO_CARTAO
	cartao.pivot_offset = TAMANHO_DO_CARTAO * 0.5
	cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cartao.set_meta("valor_final", valor)
	var papel := PanelContainer.new()
	papel.size = TAMANHO_DO_CARTAO
	papel.custom_minimum_size = TAMANHO_DO_CARTAO
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := TemaDaInterface.caixa_estilo(Constantes.COR_VERDE_ACIDO if destaque else Constantes.COR_PAPEL,
		Constantes.COR_PRETO, 3, 1, 12.0)
	estilo.shadow_color = Constantes.COR_PRETO
	estilo.shadow_size = 1
	estilo.shadow_offset = Vector2(6, 6)
	papel.add_theme_stylebox_override("panel", estilo)
	cartao.add_child(papel)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	papel.add_child(linha)
	var figura := TemaDaInterface.icone_pixel(icone, 48)
	figura.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(figura)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", -8)
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_child(coluna)
	var numero := TemaDaInterface.rotulo(valor, 42, Constantes.COR_PRETO, true, 0)
	numero.name = "Valor"
	coluna.add_child(numero)
	coluna.add_child(TemaDaInterface.rotulo_pixo(titulo, 14, Constantes.COR_CONCRETO_ESCURO, 0))
	var fita := ColorRect.new()
	fita.color = Color(Constantes.COR_CONCRETO_CLARO, 0.8)
	fita.size = Vector2(60, 16)
	fita.position = Vector2(TAMANHO_DO_CARTAO.x * 0.5 - 30, -8)
	fita.rotation = deg_to_rad(-4.0)
	fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cartao.add_child(fita)
	return cartao


func _montar_planeta(resumo: Dictionary) -> void:
	var bloco := Control.new()
	bloco.name = "Planeta"
	bloco.anchor_left = 1.0
	bloco.anchor_right = 1.0
	bloco.offset_left = -384
	bloco.offset_right = -24
	bloco.offset_top = 40
	bloco.offset_bottom = 560
	bloco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_conteudo.add_child(bloco)
	_planeta = MiniPlaneta.new()
	_planeta.custom_minimum_size = Vector2(310, 310)
	_planeta.size = Vector2(310, 310)
	_planeta.position = Vector2(30, 44)
	bloco.add_child(_planeta)
	_planeta.congelar()
	var rotulo := TemaDaInterface.fita("ONDE VOCÊ CAIU", 22, Constantes.COR_PAPEL, Constantes.COR_PRETO, -0.1)
	rotulo.position = Vector2(34, 18)
	rotulo.rotation = deg_to_rad(-3.0)
	bloco.add_child(rotulo)
	var fase := TemaDaInterface.rotulo_xerox(String(resumo.get("fase", "")).to_upper(), 28, Constantes.COR_PAPEL, 3)
	fase.position = Vector2(46, 366)
	fase.rotation = deg_to_rad(1.5)
	bloco.add_child(fase)
	var posicao := int(resumo.get("posicao_recorde", 0))
	var selo: Control = null
	if posicao == 1:
		selo = TemaDaInterface.fita("NOVO RECORDE!", 26, Constantes.COR_VERDE_ACIDO, Constantes.COR_PRETO, -0.14)
	elif posicao > 0:
		selo = TemaDaInterface.fita("%dº NO RANKING" % posicao, 22, Constantes.COR_PAPEL, Constantes.COR_PRETO, -0.14)
	if selo:
		selo.name = "Recorde"
		selo.position = Vector2(190, 300)
		selo.rotation = deg_to_rad(7.0)
		bloco.add_child(selo)
	var oficina := HBoxContainer.new()
	oficina.add_theme_constant_override("separation", 6)
	oficina.position = Vector2(48, 412)
	bloco.add_child(oficina)
	oficina.add_child(TemaDaInterface.icone_latinha(30))
	var ganhas := int(resumo.get("latinhas_ganhas_agora", 0))
	oficina.add_child(TemaDaInterface.rotulo_xerox("+%s PRA OFICINA" % FuncoesAuxiliares.formatar_numero(ganhas), 20,
		Constantes.COR_VERDE_ACIDO, 2))
	bloco.modulate.a = 0.0
	create_tween().tween_property(bloco, "modulate:a", 1.0, 0.4).set_delay(0.5)


func _montar_botoes() -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 30)
	linha.anchor_top = 1.0
	linha.anchor_bottom = 1.0
	linha.offset_left = 66
	linha.offset_top = -100
	linha.offset_bottom = -28
	_conteudo.add_child(linha)
	var de_novo := TemaDaInterface.botao_principal("JOGAR NOVAMENTE", _jogar_novamente, 34)
	de_novo.name = "JogarNovamente"
	de_novo.custom_minimum_size = Vector2(390, 72)
	# Enquanto a tela entra, o botão já aparece verde (travado, mas sem cara de desativado).
	de_novo.add_theme_stylebox_override("disabled", de_novo.get_theme_stylebox("normal"))
	de_novo.add_theme_color_override("font_disabled_color", Constantes.COR_PRETO)
	de_novo.rotation = deg_to_rad(-1.5)
	linha.add_child(de_novo)
	var menu := TemaDaInterface.botao("VOLTAR AO MENU", _voltar_ao_menu, 20)
	menu.name = "VoltarAoMenu"
	menu.custom_minimum_size = Vector2(220, 46)
	menu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cinza := TemaDaInterface.adesivo(Constantes.COR_CONCRETO_ESCURO, Constantes.COR_PRETO, 3, 3)
	menu.add_theme_stylebox_override("normal", cinza)
	menu.add_theme_stylebox_override("disabled", cinza)
	menu.add_theme_color_override("font_color", Constantes.COR_CONCRETO_CLARO)
	menu.add_theme_color_override("font_disabled_color", Constantes.COR_CONCRETO_CLARO)
	menu.rotation = deg_to_rad(1.0)
	linha.add_child(menu)
	_botoes = [de_novo, menu]
	for b in _botoes:
		b.disabled = true
		b.focus_mode = Control.FOCUS_NONE
	_entrar(linha, ATRASO_DOS_BOTOES - 0.35, Vector2(0, 40))
	get_tree().create_timer(ATRASO_DOS_BOTOES, true, false, true).timeout.connect(_liberar_botoes)


func _liberar_botoes() -> void:
	for b in _botoes:
		if is_instance_valid(b):
			b.disabled = false
			b.focus_mode = Control.FOCUS_ALL
	if not _botoes.is_empty() and is_instance_valid(_botoes[0]):
		_botoes[0].grab_focus()


func botoes_liberados() -> bool:
	return not _botoes.is_empty() and is_instance_valid(_botoes[0]) and not _botoes[0].disabled


## Entrada em etapa: aparece deslizando de `de` até o lugar. Cartões contam o número subindo.
func _entrar(no: Control, atraso: float, de: Vector2, contar := false) -> void:
	var destino := no.position
	no.position = destino + de
	no.modulate.a = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(no, "position", destino, 0.3).set_delay(atraso).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(no, "modulate:a", 1.0, 0.18).set_delay(atraso)
	if not contar:
		return
	tween.chain().tween_callback(func(): Audio.tocar("clique", -10.0, 0.1, 0.8))
	var rotulo := no.find_child("Valor", true, false) as Label
	var texto: String = no.get_meta("valor_final", "")
	var alvo := numero_simples(texto)
	if rotulo == null or alvo <= 0:
		return
	rotulo.text = "0"
	var contagem := create_tween()
	contagem.tween_interval(atraso)
	contagem.tween_method(func(v: float): rotulo.text = FuncoesAuxiliares.formatar_numero(int(v)), 0.0, float(alvo), 0.55)
	contagem.tween_callback(func(): rotulo.text = texto)


## Valor de um texto feito só de dígitos e pontos de milhar (para a contagem); 0 se não for.
static func numero_simples(texto: String) -> int:
	var limpo := texto.replace(".", "")
	return int(limpo) if limpo.is_valid_int() else 0


func _tremer(no: Control, forca: float) -> void:
	var base := no.position
	var tween := create_tween()
	for i in 5:
		var desvio := Vector2(randf_range(-forca, forca), randf_range(-forca, forca)) * (1.0 - i / 5.0)
		tween.tween_property(no, "position", base + desvio, 0.03)
	tween.tween_property(no, "position", base, 0.03)


func _jogar_novamente() -> void:
	if not botoes_liberados():
		return
	get_tree().paused = false
	Cenas.iniciar_nova_corrida(Corrida.personagem_id)


func _voltar_ao_menu() -> void:
	if not botoes_liberados():
		return
	get_tree().paused = false
	Cenas.ir_para_menu()
