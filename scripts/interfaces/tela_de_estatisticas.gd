class_name TelaDeEstatisticas
extends Control
## Recordes e estatísticas no fliperama da loja (GabineteDeFliperama). O tubo passa cinco páginas sozinho, como
## máquina esperando ficha; o jogador troca com as setas, os botões do painel, os ombros do controle ou a roda, e
## para numa página com Enter ou clicando.

const PAGINAS := ["COMBATE", "SKATE", "CORRIDA", "ESTRELAS", "RECORDES"]
## Página → [nome na tela, chave da estatística].
const NUMEROS := {
	"COMBATE": [["ZUMBIS ABATIDOS", "abates"], ["NA MÃO", "abates_a_pe"], ["ELITES", "elites"], ["MINICHEFES", "minichefes"], ["CHEFES", "chefes"],
		["SEQUÊNCIA A PÉ", "melhor_sequencia_a_pe"]],
	"SKATE": [["MANOBRAS", "manobras"], ["GRINDS", "grinds"], ["MAIOR COMBO", "melhor_combo"], ["COMBOS ESPECIAIS", "combos_especiais"]],
	"CORRIDA": [["CORRIDAS", "corridas"], ["MORTES", "mortes"], ["FASES VENCIDAS", "fases_concluidas"], ["CICLOS", "vitorias"], ["LATINHAS", "latinhas_totais"],
		["TEMPO DE RUA", "tempo_jogado"]],
}
## Cor do fósforo e do realce de cada página.
const FOSFORO := [Color("ff7a6b"), Color("6fd6ff"), Color("ffcf5a"), Color("a6f25a"), Color("e39bff")]
const REALCE := Color("fff6dc")
const TEMPO_DA_PAGINA := 7.0
const TEMPO_DA_CONTA := 0.8
const DIFICULDADES := ["role", "quebrada", "deadline"]

var gabinete: GabineteDeFliperama
var pagina := -1
var parada := false
var botoes: Array[Button] = []
## Label → [valor final, chave]: o que ainda está contando.
var _contando := {}
var _conta := 0.0
var _faltam := TEMPO_DA_PAGINA
var _tubo: ColorRect
var _tela: Control
var _nome: Label
var _estado: Label
var _miolo: Control
var _parar: Button
var _trocando := false


func _ready() -> void:
	add_to_group(Toque.ROLA_COM_O_DEDO)
	BaseFixa.prender(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	gabinete = GabineteDeFliperama.new()
	add_child(gabinete)
	_tubo = _camada_do_tubo(false)
	_tela = Control.new()
	_tela.position = GabineteDeFliperama.TUBO.position
	_tela.size = GabineteDeFliperama.TUBO.size
	_tela.mouse_filter = Control.MOUSE_FILTER_STOP
	_tela.gui_input.connect(_clique_na_tela)
	add_child(_tela)
	_nome = TemaDaInterface.rotulo_pixo("", 34, REALCE, 0)
	_nome.position = Vector2(40, 16)
	_tela.add_child(_nome)
	_estado = TemaDaInterface.rotulo_pixo("", 20, REALCE, 0)
	_estado.position = Vector2(500, 26)
	_estado.size = Vector2(320, 28)
	_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tela.add_child(_estado)
	_miolo = Control.new()
	_miolo.position = Vector2(40, 72)
	_miolo.size = GabineteDeFliperama.TUBO.size - Vector2(80, 92)
	_miolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.add_child(_miolo)
	_camada_do_tubo(true)
	_montar_painel()
	ir_para(0)
	botoes[0].grab_focus.call_deferred()


func _camada_do_tubo(vidro: bool) -> ColorRect:
	var r := ColorRect.new()
	r.position = GabineteDeFliperama.TUBO.position
	r.size = GabineteDeFliperama.TUBO.size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://recursos/shaders/tubo_de_fliperama.gdshader")
	mat.set_shader_parameter("vidro", vidro)
	mat.set_shader_parameter("medida", r.size)
	mat.set_shader_parameter("movimento", 0.0 if Configuracoes.reduzir_efeitos else 1.0)
	r.material = mat
	add_child(r)
	return r


func _montar_painel() -> void:
	var titulo := TemaDaInterface.titulo_pixo("RECORDES", 46, Constantes.COR_VERDE_ACIDO)
	titulo.position = Vector2(440, 4)
	titulo.size = Vector2(400, 70)
	add_child(titulo)
	var voltar := TemaDaInterface.botao("VOLTAR", queue_free, 18)
	voltar.position = Vector2(1112, 12)
	voltar.custom_minimum_size = Vector2(150, 50)
	add_child(voltar)
	for i in PAGINAS.size():
		var b := _botao_do_painel(i, PAGINAS[i])
		b.focus_entered.connect(_ao_focar.bind(i))
		b.pressed.connect(alternar_parada)
		botoes.append(b)
	_parar = _botao_do_painel(-1, "PARAR")
	_parar.pressed.connect(alternar_parada)
	for i in botoes.size():
		var b := botoes[i]
		b.focus_neighbor_left = b.get_path_to(botoes[maxi(i - 1, 0)])
		b.focus_neighbor_right = b.get_path_to(botoes[i + 1] if i + 1 < botoes.size() else _parar)
		b.focus_neighbor_top = b.get_path_to(voltar)
		b.focus_neighbor_bottom = b.get_path_to(b)
	_parar.focus_neighbor_left = _parar.get_path_to(botoes[-1])
	_parar.focus_neighbor_right = _parar.get_path_to(_parar)
	_parar.focus_neighbor_top = _parar.get_path_to(voltar)
	voltar.focus_neighbor_bottom = voltar.get_path_to(_parar)
	voltar.focus_neighbor_left = voltar.get_path_to(botoes[0])


func _botao_do_painel(i: int, nome: String) -> Button:
	var b := Palco3D.botao_invisivel(GabineteDeFliperama.retangulo_do_botao(i), "Botao" + nome.capitalize())
	# O foco é uma fita clara com o nome embaixo do botão 3D.
	var letra := TemaDaInterface.rotulo_marcador(nome, 16, Constantes.COR_TINTA, 0)
	letra.name = "Letra"
	letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letra.position = Vector2(4, 104)
	letra.size = Vector2(b.size.x - 8, 28)
	letra.add_theme_stylebox_override("normal", TemaDaInterface.caixa_estilo(Color("d8cba4"), Color(0, 0, 0, 0), 0, 1, 2.0))
	letra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(letra)
	b.focus_entered.connect(func() -> void: letra.modulate = Color(1.25, 1.2, 0.75))
	b.focus_exited.connect(func() -> void: letra.modulate = Color(0.78, 0.76, 0.74))
	letra.modulate = Color(0.78, 0.76, 0.74)
	add_child(b)
	return b


# --- Páginas ----------------------------------------------------------------------------------------------
func ir_para(i: int, sentido := 0) -> void:
	i = posmod(i, PAGINAS.size())
	if i == pagina:
		return
	pagina = i
	_faltam = TEMPO_DA_PAGINA
	gabinete.pagina(i, sentido)
	Audio.tocar("tecla_velha", -10.0)
	var cor: Color = FOSFORO[i]
	(_tubo.material as ShaderMaterial).set_shader_parameter("fosforo", Color(cor.r * 0.34, cor.g * 0.34, cor.b * 0.36))
	_nome.text = {"ESTRELAS": "TAMPINHAS POR FASE", "RECORDES": "MAIORES PONTUAÇÕES"}.get(PAGINAS[i], PAGINAS[i])
	_nome.add_theme_color_override("font_color", cor)
	_contando.clear()
	_conta = 0.0
	for filho in _miolo.get_children():
		_miolo.remove_child(filho)
		filho.queue_free()
	match PAGINAS[i]:
		"ESTRELAS":
			_pagina_de_estrelas(cor)
		"RECORDES":
			_pagina_de_recordes(cor)
		_:
			_pagina_de_numeros(NUMEROS[PAGINAS[i]], cor)
	_escrever_estado()
	_contar(0.0)


## Troca pelo jogador ou sozinha; o foco acompanha se estava num botão de página.
func passar(sentido: int) -> void:
	var destino := posmod(pagina + sentido, PAGINAS.size())
	if get_viewport().gui_get_focus_owner() in botoes:
		_trocando = true
		botoes[destino].grab_focus()
		_trocando = false
	ir_para(destino, sentido)


func _ao_focar(i: int) -> void:
	if not _trocando:
		ir_para(i, signi(i - pagina))


func alternar_parada() -> void:
	parada = not parada
	_faltam = TEMPO_DA_PAGINA
	gabinete.parar(parada)
	Audio.tocar("clique", -4.0)
	(_parar.get_node("Letra") as Label).text = "SOLTAR" if parada else "PARAR"
	_escrever_estado()


func _escrever_estado() -> void:
	_estado.text = ("PARADA  " if parada else "") + "%d / %d" % [pagina + 1, PAGINAS.size()]


func _pagina_de_numeros(lista: Array, cor: Color) -> void:
	var linhas := ceili(lista.size() / 2.0)
	var alto := _miolo.size.y / linhas
	for i in lista.size():
		var canto := Vector2((i % 2) * _miolo.size.x * 0.5, (i / 2) * alto)
		var lado := minf(alto * 0.72, 92.0)
		var sprite := SpriteDePlacar.criar(lista[i][1], lado, cor, REALCE)
		sprite.position = canto + Vector2(4, (alto - lado) * 0.5)
		_miolo.add_child(sprite)
		var numero := TemaDaInterface.rotulo_pixo("", 54 if linhas < 3 else 46, REALCE, 0)
		numero.name = "Numero_" + String(lista[i][1])
		numero.position = canto + Vector2(lado + 24, alto * 0.5 - (56 if linhas < 3 else 48))
		_miolo.add_child(numero)
		var nome := TemaDaInterface.rotulo(lista[i][0], 20, cor, true, 0)
		nome.position = canto + Vector2(lado + 26, alto * 0.5 + 12)
		_miolo.add_child(nome)
		_contando[numero] = [float(Salvamento.estatistica(lista[i][1])), lista[i][1]]


## Uma linha por fase e uma coluna por dificuldade, com até três tampinhas de Glub.
func _pagina_de_estrelas(cor: Color) -> void:
	var colunas := [372.0, 502.0, 632.0]
	for k in 3:
		var icone := TemaDaInterface.icone_de_dificuldade(DIFICULDADES[k], 32)
		icone.position = Vector2(colunas[k] + 6, -4)
		_miolo.add_child(icone)
		var nome := TemaDaInterface.rotulo(BancoDeDados.dificuldade(DIFICULDADES[k]).nome.to_upper(), 16, cor, true, 0)
		nome.position = Vector2(colunas[k] + 42, 2)
		_miolo.add_child(nome)
	var fases := BancoDeDados.fases()
	var passo := (_miolo.size.y - 34.0) / fases.size()
	for i in fases.size():
		var fase: DadosDaFase = fases[i]
		var y := 36.0 + i * passo
		var nome := TemaDaInterface.rotulo("%d  %s" % [fase.indice + 1, fase.nome.to_upper()], 23, REALCE, true, 0)
		nome.position = Vector2(4, y + 4)
		_miolo.add_child(nome)
		for k in 3:
			var t := TampinhasDePlacar.new()
			t.name = "Tampinhas_%s_%s" % [fase.id, DIFICULDADES[k]]
			t.cheias = Salvamento.estrelas_na_dificuldade(String(fase.id), DIFICULDADES[k])
			t.cor = cor
			t.position = Vector2(colunas[k], y)
			t.size = Vector2(110, passo)
			_miolo.add_child(t)


## Lista de recordes do fliperama: posição, pontos, skatista, fase e dificuldade.
func _pagina_de_recordes(cor: Color) -> void:
	var recordes := Salvamento.recordes()
	if recordes.is_empty():
		var vazio := TemaDaInterface.rotulo_pixo("SEM RECORDE", 58, cor, 0)
		vazio.name = "Vazio"
		vazio.size = Vector2(_miolo.size.x, 180)
		vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vazio.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_miolo.add_child(vazio)
		var convite := TemaDaInterface.rotulo("VAI PRA RUA E PÕE O PRIMEIRO", 22, REALCE, true, 0)
		convite.position = Vector2(0, 190)
		convite.size = Vector2(_miolo.size.x, 30)
		convite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_miolo.add_child(convite)
		return
	var quantos := mini(recordes.size(), 10)
	var passo := minf(_miolo.size.y / quantos, 56.0)
	var corpo := int(clampf(passo * 0.62, 20.0, 30.0))
	for i in quantos:
		var r: Dictionary = recordes[i]
		var skatista := BancoDeDados.personagem(StringName(String(r.get("personagem", ""))))
		var linha := HBoxContainer.new()
		linha.name = "Recorde%d" % (i + 1)
		linha.position = Vector2(4, i * passo)
		linha.size = Vector2(_miolo.size.x - 8, passo)
		linha.add_theme_constant_override("separation", 14)
		linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_miolo.add_child(linha)
		var tinta: Color = REALCE if i == 0 else cor
		var posicao := TemaDaInterface.rotulo_pixo("%dº" % (i + 1), corpo, tinta, 0)
		posicao.custom_minimum_size.x = 58
		linha.add_child(posicao)
		var pontos := TemaDaInterface.rotulo_pixo("", corpo, tinta, 0)
		pontos.name = "Pontos"
		pontos.custom_minimum_size.x = 186
		pontos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		linha.add_child(pontos)
		_contando[pontos] = [float(r.get("pontos", 0)), "pontos"]
		if skatista:
			linha.add_child(MiniaturaDeObjeto.da_recompensa("personagem:" + String(skatista.id), passo))
		var quem := TemaDaInterface.rotulo((skatista.nome if skatista else "?").to_upper(), corpo - 3, tinta, true, 0)
		quem.custom_minimum_size.x = 122
		linha.add_child(quem)
		var onde := TemaDaInterface.rotulo(String(r.get("fase", "?")).to_upper(), corpo - 5, tinta, false, 0)
		onde.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		onde.clip_text = true
		linha.add_child(onde)
		linha.add_child(TemaDaInterface.icone_de_dificuldade(String(r.get("dificuldade", Constantes.DIFICULDADE_PADRAO)), passo * 0.8))
		for filho: Control in linha.get_children():
			filho.size_flags_vertical = Control.SIZE_SHRINK_CENTER


static func texto_do_numero(chave: String, valor: float) -> String:
	if chave == "tempo_jogado":
		return "%dh%02d" % [int(valor / 3600.0), int(fmod(valor, 3600.0) / 60.0)]
	var texto := FuncoesAuxiliares.formatar_numero(int(valor))
	return "x" + texto if chave in ["melhor_combo", "melhor_sequencia_a_pe"] else texto


# --- A cada quadro -------------------------------------------------------------------------------------------
func _process(delta: float) -> void:
	_contar(delta)
	if not parada:
		_faltam -= delta
		if _faltam <= 0.0:
			passar(1)
	if not Configuracoes.reduzir_efeitos:  # tremidinha de tubo velho
		_tela.position = GabineteDeFliperama.TUBO.position + (Vector2(0, 1) if randf() < 0.03 else Vector2.ZERO)


## Os números sobem de 0 até o valor, rápido no começo.
func _contar(delta: float) -> void:
	if _contando.is_empty() or _conta >= 1.0 and delta > 0.0:
		return
	_conta = minf(_conta + delta / TEMPO_DA_CONTA, 1.0)
	var t := 1.0 - pow(1.0 - _conta, 3.0)
	for numero: Label in _contando:
		numero.text = texto_do_numero(_contando[numero][1], floorf(float(_contando[numero][0]) * t) if _conta < 1.0 else float(_contando[numero][0]))


# --- Entrada ---------------------------------------------------------------------------------------------------
func _clique_na_tela(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed and (evento as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		alternar_parada()


func _input(evento: InputEvent) -> void:
	var salto := 0
	if evento is InputEventMouseButton and evento.pressed:
		var roda := (evento as InputEventMouseButton).button_index
		salto = -1 if roda == MOUSE_BUTTON_WHEEL_UP else (1 if roda == MOUSE_BUTTON_WHEEL_DOWN else 0)
	elif evento is InputEventJoypadButton and evento.pressed:
		var botao := (evento as InputEventJoypadButton).button_index
		salto = -1 if botao == JOY_BUTTON_LEFT_SHOULDER else (1 if botao == JOY_BUTTON_RIGHT_SHOULDER else 0)
	elif evento.is_action_pressed("ui_page_down"):
		salto = 1
	elif evento.is_action_pressed("ui_page_up"):
		salto = -1
	if salto != 0:
		get_viewport().set_input_as_handled()
		passar(salto)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		queue_free()
