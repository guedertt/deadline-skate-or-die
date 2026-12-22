class_name MenuPrincipal
extends Control
## Menu principal dentro da loja de skate 3D (CenarioDoMenu): logo em pixo, botões-adesivo e a
## faixa de latinhas/estrelas/recorde. Cada botão tem um objeto na loja (porta, parede de
## shapes, cortiça, balcão, TV...): focar o botão leva a câmera até ele, e clicar no objeto
## faz o mesmo que o botão.
## JOGAR abre a seleção de skatista lá fora, sob o poste: as etiquetas embaixo trocam o
## skatista em foco (a câmera desliza e ele manda uma manobra; bloqueados são silhuetas de
## xerox) e a ficha de zine à direita mostra estilo, PASSIVA, MOVIMENTO e PODER exclusivos,
## atributos e, para os bloqueados, a conquista que libera (com progresso) ou a compra.

@export var cenario_path: NodePath

const EIXOS := [
	["VELOCIDADE", "extra_roda"], ["VIDA", "suit_hearts"], ["MANOBRAS", "arrow_rotate"], ["NA MÃO", "hand"], ["SORTE", "suit_clubs"],
]

var _cenario: CenarioDoMenu
var _principal: Control
var _botoes: VBoxContainer
var _selecao: Control
var _cartas_personagens: HBoxContainer
var _detalhe: VBoxContainer
var _botao_dropar: Button
var _carimbo: PanelContainer
var _personagem_escolhido := ""
var _personagem_em_foco := ""
var _latinhas: Label
var _sobreposicao: Control
var _rodape: HBoxContainer
var _arrastando := false


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = TemaDaInterface.tema()
	_cenario = get_node_or_null(cenario_path) as CenarioDoMenu
	_personagem_escolhido = Salvamento.personagem_selecionado()
	_montar()
	Audio.tocar_musica("menu", 1.0)
	Salvamento.dados_alterados.connect(_atualizar_latinhas)
	get_viewport().physics_object_picking = true
	if _cenario:
		_cenario.ponto_clicado.connect(_ao_clicar_ponto)


func _montar() -> void:
	# Sombra à esquerda para os botões lerem bem sobre o 3D.
	var gradiente := TextureRect.new()
	var textura := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.04, 0.04, 0.04, 0.72))
	g.set_color(1, Color(0.04, 0.04, 0.04, 0.0))
	textura.gradient = g
	textura.fill_from = Vector2(0, 0)
	textura.fill_to = Vector2(0.42, 0)
	gradiente.texture = textura
	gradiente.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gradiente.stretch_mode = TextureRect.STRETCH_SCALE
	gradiente.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gradiente)

	_principal = Control.new()
	_principal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_principal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_principal)
	var coluna := VBoxContainer.new()
	coluna.position = Vector2(56, 22)
	coluna.add_theme_constant_override("separation", 0)
	_principal.add_child(coluna)
	var titulo := TemaDaInterface.titulo_pixo("DEADLINE:", 40, Constantes.COR_AMARELO)
	titulo.centralizado = false
	titulo.rotation = deg_to_rad(-3.0)
	coluna.add_child(titulo)
	var titulo2 := TemaDaInterface.titulo_pixo("SKATE OR DIE", 70, Constantes.COR_ROSA)
	titulo2.centralizado = false
	titulo2.rotation = deg_to_rad(-3.0)
	coluna.add_child(titulo2)
	coluna.add_child(TemaDaInterface.rotulo_marcador("o apocalipse chegou. suas manobras são sua única arma.", 17, Constantes.COR_TEXTO, 5))
	coluna.add_child(TemaDaInterface.espacador(10))
	_botoes = VBoxContainer.new()
	_botoes.custom_minimum_size = Vector2(380, 0)
	_botoes.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_botoes.add_theme_constant_override("separation", 6)
	coluna.add_child(_botoes)
	var jogar := TemaDaInterface.botao_principal("JOGAR", _abrir_selecao, 30)
	_botoes.add_child(jogar)
	_ligar_ponto(jogar, "jogar")
	var continuar := TemaDaInterface.botao("CONTINUAR", _continuar, 20)
	if Salvamento.tem_corrida_salva():
		var salva := Salvamento.corrida_salva()
		var no := String(salva.get("no_do_mapa", MapaDaCorrida.no_da_fase(int(salva.get("indice_fase", 0)))))
		continuar.text = "CONTINUAR  (%s, CICLO %d)" % [MapaDaCorrida.nome(no).to_upper(), int(salva.get("ciclo", 0)) + 1]
	else:
		continuar.disabled = true
		continuar.tooltip_text = "Nenhuma corrida salva. Ao concluir uma fase, escolha \"Salvar e sair\"."
	_botoes.add_child(continuar)
	_ligar_ponto(continuar, "continuar")
	var opcoes := [
		["CONQUISTAS", _abrir.bind("res://scripts/interfaces/tela_de_conquistas.gd"), "conquistas"],
		["GARAGEM (SKATE)", Cenas.ir_para_garagem, "garagem"],
		["OFICINA (MELHORIAS)", _abrir.bind("res://scripts/interfaces/tela_de_desbloqueios.gd"), "oficina"],
		["ESTATÍSTICAS", _abrir.bind("res://scripts/interfaces/tela_de_estatisticas.gd"), "estatisticas"],
		["CONFIGURAÇÕES", _abrir_configuracoes, "configuracoes"],
	]
	for o in opcoes:
		var botao := TemaDaInterface.botao(o[0], o[1], 20)
		_botoes.add_child(botao)
		_ligar_ponto(botao, o[2])
	var sair := TemaDaInterface.botao("SAIR", _sair, 20, Constantes.COR_VERMELHO)
	_botoes.add_child(sair)
	_ligar_ponto(sair, "sair")
	for i in _botoes.get_child_count():
		var b := _botoes.get_child(i) as Control
		b.rotation = deg_to_rad(-1.2 if i % 2 == 0 else 1.0)
		if i > 0:
			b.custom_minimum_size.y = 46
	_focar.call_deferred((_botoes.get_child(0) as Control))

	# Faixa de progresso (ancorada no topo à direita por offsets — funciona em qualquer resolução).
	_rodape = HBoxContainer.new()
	_rodape.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	TemaDaInterface.posicionar_no_centro(_rodape, Vector2(-860, 30), Vector2(820, 44))
	_rodape.alignment = BoxContainer.ALIGNMENT_END
	_rodape.add_theme_constant_override("separation", 12)
	_principal.add_child(_rodape)
	_rodape.add_child(TemaDaInterface.icone_latinha(34))
	_latinhas = TemaDaInterface.rotulo("", 26, Color(0.85, 0.88, 0.92), true, 6)
	_rodape.add_child(_latinhas)
	_rodape.add_child(TemaDaInterface.selo("★ %d / 15" % Salvamento.total_de_estrelas(), Constantes.COR_AMARELO, 18))
	_rodape.add_child(TemaDaInterface.selo("RECORDE %s" % FuncoesAuxiliares.formatar_numero(Salvamento.melhor_pontuacao()), Constantes.COR_ROSA, 18))
	_rodape.add_child(TemaDaInterface.selo("CONQUISTAS %d / %d" % [Salvamento.total_de_conquistas(), BancoDeDados.conquistas().size()], Constantes.COR_CIANO, 18))
	_atualizar_latinhas()
	var info := Engine.get_version_info()
	var versao_jogo: String = ProjectSettings.get_setting("application/config/version", "1.0.0")
	var versao := TemaDaInterface.rotulo_marcador("v%s — feito em Godot %d.%d" % [versao_jogo, info["major"], info["minor"]], 13, Constantes.COR_TEXTO_SECUNDARIO, 4)
	versao.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	versao.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	TemaDaInterface.posicionar_no_centro(versao, Vector2(-420, -34), Vector2(400, 24))
	_principal.add_child(versao)

	_selecao = _criar_selecao()
	_selecao.visible = false
	add_child(_selecao)


## Focar o botão leva a câmera até o objeto dele na loja.
func _ligar_ponto(botao: Control, ponto: String) -> void:
	botao.set_meta("ponto", ponto)
	botao.focus_entered.connect(_focar_ponto.bind(ponto))
	botao.mouse_entered.connect(_focar_ponto.bind(ponto))


func _focar_ponto(ponto: String) -> void:
	if _cenario and not _selecao.visible:
		_cenario.focar_ponto(ponto)


## Clique num objeto da loja = o botão correspondente.
func _ao_clicar_ponto(ponto: String) -> void:
	if _sobreposicao != null or _selecao.visible or not _principal.visible:
		return
	for b in _botoes.get_children():
		if b.get_meta("ponto", "") == ponto and not (b as Button).disabled:
			Audio.tocar("clique", -6.0)
			(b as Button).pressed.emit()
			return


func _atualizar_latinhas() -> void:
	if _latinhas:
		_latinhas.text = FuncoesAuxiliares.formatar_numero(Salvamento.latinhas())


# --- Seleção de personagem (lá fora, sob o poste) -----------------------------------------------------
func _criar_selecao() -> Control:
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var titulo := TemaDaInterface.titulo_pixo("QUEM VAI DROPAR?", 54, Constantes.COR_AMARELO)
	titulo.centralizado = false
	titulo.position = Vector2(40, 16)
	titulo.rotation = deg_to_rad(-2.0)
	raiz.add_child(titulo)
	var dica := HBoxContainer.new()
	dica.position = Vector2(48, 98)
	dica.add_theme_constant_override("separation", 6)
	dica.add_child(TemaDaInterface.icone("arrow_rotate", 24, Constantes.COR_TEXTO))
	dica.add_child(TemaDaInterface.rotulo_marcador("← → troca de skatista · arraste o mouse para girar", 15, Constantes.COR_TEXTO, 4))
	raiz.add_child(dica)

	# Carimbo de bloqueado por cima da silhueta.
	_carimbo = TemaDaInterface.selo("BLOQUEADO", Constantes.COR_SANGUE.lightened(0.15), 40, Color.WHITE)
	_carimbo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(_carimbo, Vector2(-300, -60))
	_carimbo.rotation = deg_to_rad(-12.0)
	_carimbo.visible = false
	raiz.add_child(_carimbo)

	# Ficha de zine à direita: papel xerocado colado com fita.
	var ficha := PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(Constantes.COR_PAPEL, Constantes.COR_PRETO, 3, 2, 18.0)
	estilo.shadow_color = Color(0, 0, 0, 0.65)
	estilo.shadow_size = 1
	estilo.shadow_offset = Vector2(9, 9)
	ficha.add_theme_stylebox_override("panel", estilo)
	ficha.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	ficha.offset_left = -470
	ficha.offset_right = -30
	ficha.offset_top = 30
	ficha.offset_bottom = -170
	ficha.rotation = deg_to_rad(1.0)
	raiz.add_child(ficha)
	_detalhe = VBoxContainer.new()
	_detalhe.add_theme_constant_override("separation", 3)
	ficha.add_child(_detalhe)
	var fita := ColorRect.new()
	fita.color = Color(0.95, 0.92, 0.7, 0.75)
	fita.size = Vector2(130, 30)
	fita.rotation = deg_to_rad(-6.0)
	fita.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fita.position = Vector2(-330, 18)
	fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(fita)

	# Etiquetas dos skatistas embaixo (como preço de vitrine) e os botões.
	var baixo := HBoxContainer.new()
	baixo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	baixo.offset_top = -150
	baixo.offset_bottom = -20
	baixo.offset_left = 30
	baixo.offset_right = -30
	baixo.add_theme_constant_override("separation", 14)
	raiz.add_child(baixo)
	_cartas_personagens = HBoxContainer.new()
	_cartas_personagens.add_theme_constant_override("separation", 10)
	_cartas_personagens.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cartas_personagens.alignment = BoxContainer.ALIGNMENT_CENTER
	baixo.add_child(_cartas_personagens)
	var acoes := VBoxContainer.new()
	acoes.custom_minimum_size = Vector2(300, 0)
	acoes.alignment = BoxContainer.ALIGNMENT_END
	acoes.add_theme_constant_override("separation", 10)
	baixo.add_child(acoes)
	_botao_dropar = TemaDaInterface.botao_principal("DROPAR!", _iniciar_corrida, 34)
	_botao_dropar.name = "Dropar"
	acoes.add_child(_botao_dropar)
	acoes.add_child(TemaDaInterface.botao("VOLTAR PRA LOJA", _fechar_selecao, 20, Constantes.COR_ROSA))
	return raiz


func _abrir_selecao() -> void:
	_principal.visible = false
	_selecao.visible = true
	if _cenario:
		_cenario.focar_ponto("")
		_cenario.modo_selecao(true)
	_preencher_personagens()


func _fechar_selecao() -> void:
	_selecao.visible = false
	_principal.visible = true
	if _cenario:
		_cenario.modo_selecao(false)
		_cenario.mostrar_personagem(_personagem_escolhido)
	_focar.call_deferred((_botoes.get_child(0) as Control))


func _preencher_personagens() -> void:
	for filho in _cartas_personagens.get_children():
		_cartas_personagens.remove_child(filho)
		filho.queue_free()
	var escolhida: Button = null
	_personagem_em_foco = ""
	for p in BancoDeDados.personagens():
		var dados := p as DadosDoPersonagem
		var carta := _carta_personagem(dados)
		_cartas_personagens.add_child(carta)
		if String(dados.id) == _personagem_escolhido:
			escolhida = carta
	_focar_personagem(BancoDeDados.personagem(StringName(_personagem_escolhido)))
	if escolhida:
		_focar.call_deferred(escolhida)


## Etiqueta de papel com o nome (a do escolhido tem borda amarela; bloqueado ganha cadeado).
func _carta_personagem(dados: DadosDoPersonagem) -> Button:
	var liberado := Salvamento.personagem_liberado(dados.id)
	var escolhido := String(dados.id) == _personagem_escolhido
	var carta := Button.new()
	carta.custom_minimum_size = Vector2(150, 92)
	carta.focus_mode = Control.FOCUS_ALL
	var cor := dados.cor_destaque if liberado else Color(0.45, 0.45, 0.44)
	var papel := Constantes.COR_PAPEL if liberado else Color(0.62, 0.6, 0.56)
	var normal := TemaDaInterface.adesivo(papel, Constantes.COR_TINTA if not escolhido else Constantes.COR_AMARELO, 4 if not escolhido else 6, 5, 0.06, 8)
	var foco := TemaDaInterface.adesivo(papel.lightened(0.1), cor, 6, 9, 0.06, 8)
	carta.add_theme_stylebox_override("normal", normal)
	carta.add_theme_stylebox_override("hover", foco)
	carta.add_theme_stylebox_override("focus", foco)
	carta.add_theme_stylebox_override("pressed", foco)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.offset_left = 6
	coluna.offset_right = -6
	coluna.offset_top = 4
	coluna.offset_bottom = -4
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 0)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	carta.add_child(coluna)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 4)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(linha)
	if not liberado:
		linha.add_child(TemaDaInterface.icone("lock_closed", 22, Constantes.COR_PRETO))
	var nome := TemaDaInterface.rotulo_pixo(dados.nome, 26, cor if liberado else Constantes.COR_PRETO, 6 if liberado else 0)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(nome)
	var estilo := TemaDaInterface.rotulo_marcador(dados.estilo if liberado else "???", 13, Constantes.COR_PRETO, 0)
	estilo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	estilo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(estilo)
	carta.focus_entered.connect(_focar_personagem.bind(dados))
	carta.mouse_entered.connect(func(): carta.grab_focus())
	carta.pressed.connect(_selecionar_personagem.bind(String(dados.id)))
	return carta


## Mostra o personagem na calçada (mesmo bloqueado, como silhueta) e preenche a ficha.
func _focar_personagem(dados: DadosDoPersonagem) -> void:
	if dados == null:
		return
	if _personagem_em_foco != String(dados.id) and _cenario:
		_cenario.mostrar_personagem(String(dados.id))
		if not _cenario.em_selecao():
			_cenario.comemorar()
	_personagem_em_foco = String(dados.id)
	var liberado := Salvamento.personagem_liberado(dados.id)
	_carimbo.visible = not liberado
	_botao_dropar.disabled = not liberado
	_botao_dropar.text = "DROPAR!" if liberado else "BLOQUEADO"
	for filho in _detalhe.get_children():
		_detalhe.remove_child(filho)
		filho.queue_free()
	var tinta := Constantes.COR_PRETO
	var nome := TemaDaInterface.titulo_pixo(dados.nome, 46, dados.cor_destaque)
	nome.centralizado = false
	_detalhe.add_child(nome)
	_detalhe.add_child(TemaDaInterface.selo(dados.estilo.to_upper(), dados.cor_destaque, 16))
	if liberado:
		var descricao := TemaDaInterface.rotulo_marcador(dados.descricao, 15, tinta, 0)
		descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		descricao.custom_minimum_size = Vector2(390, 0)
		_detalhe.add_child(descricao)
	_detalhe.add_child(_secao_da_ficha("PASSIVA", dados.nome_passiva, dados.descricao_passiva, Constantes.COR_VERDE_SPRAY))
	var movimento := dados.movimento_exclusivo()
	if movimento:
		var tipo := "GOLPE EXCLUSIVO (A PÉ)" if movimento is DadosDoGolpe else "MANOBRA EXCLUSIVA"
		var secao := _secao_da_ficha(tipo, String(movimento.get("nome")), "", Constantes.COR_ROSA)
		var tokens := HBoxContainer.new()
		tokens.add_theme_constant_override("separation", 3)
		for token in movimento.get("sequencia") as PackedStringArray:
			tokens.add_child(TemaDaInterface.icone_do_token(token, 26, Constantes.COR_PRETO))
		secao.add_child(tokens)
		_detalhe.add_child(secao)
	var poder := BancoDeDados.melhoria(dados.poder)
	if poder:
		_detalhe.add_child(_secao_da_ficha("PODER EXCLUSIVO", poder.nome, SistemaDePoderes.descrever(poder.habilidade, 1), Constantes.COR_LARANJA))
	if not liberado:
		_detalhe.add_child(_como_liberar(dados))
		return
	var valores := MenuPrincipal.eixos_do_personagem(dados)
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 1)
	for i in EIXOS.size():
		var r := TemaDaInterface.rotulo_marcador(EIXOS[i][0], 13, tinta, 0)
		r.custom_minimum_size = Vector2(96, 0)
		grade.add_child(r)
		var barra := BarraSpray.criar(dados.cor_destaque, Vector2(250, 12), 5, 6.0)
		barra.escorridos = false
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barra.definir(valores[i], 1.0)
		grade.add_child(barra)
	_detalhe.add_child(grade)


## Bloco da ficha: título em fita colorida + nome + descrição curta.
func _secao_da_ficha(rotulo: String, nome: String, descricao: String, cor: Color) -> VBoxContainer:
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 0)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 8)
	topo.add_child(TemaDaInterface.fita(rotulo, 14, cor))
	topo.add_child(TemaDaInterface.rotulo_pixo(nome.to_upper(), 20, Constantes.COR_PRETO, 0))
	caixa.add_child(topo)
	if descricao != "":
		var d := TemaDaInterface.rotulo_marcador(descricao, 14, Constantes.COR_PRETO, 0)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(390, 0)
		caixa.add_child(d)
	return caixa


## Cinco eixos (0–1) a partir dos atributos do personagem, para as barras de comparação.
static func eixos_do_personagem(dados: DadosDoPersonagem) -> Array:
	var a := dados.atributos
	var v := func(chave: String) -> float: return float(a.get(chave, 0.0))
	return [
		clampf(0.5 + v.call("velocidade_maxima") * 2.0 + v.call("aceleracao"), 0.1, 1.0),
		clampf(0.5 + v.call("vida_maxima") / 80.0 + v.call("reducao_dano") * 2.0, 0.1, 1.0),
		clampf(0.5 + v.call("manuseio") * 2.5 + v.call("mult_dano") * 1.5, 0.1, 1.0),
		clampf(0.5 + v.call("dano_a_pe") * 1.2 + v.call("chance_critico") * 2.0, 0.1, 1.0),
		clampf(0.5 + v.call("raio_coleta") * 0.4 + v.call("chance_drop_extra") * 2.0, 0.1, 1.0),
	]


func _como_liberar(dados: DadosDoPersonagem) -> Control:
	var caixa := TemaDaInterface.painel(Color(0.06, 0.06, 0.06, 0.96), Constantes.COR_VERMELHO)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	caixa.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 8)
	topo.add_child(TemaDaInterface.icone("lock_closed", 24, Constantes.COR_ROSA))
	topo.add_child(TemaDaInterface.rotulo_pixo("COMO LIBERAR", 20, Constantes.COR_ROSA, 5))
	coluna.add_child(topo)
	var conquista := BancoDeDados.conquista(dados.conquista) if dados.conquista != &"" else Salvamento.conquista_da_recompensa("personagem", dados.id)
	if conquista:
		coluna.add_child(TemaDaInterface.rotulo("CONQUISTA: " + conquista.nome.to_upper(), 17, Constantes.COR_AMARELO, true, 5))
		var d := TemaDaInterface.rotulo(conquista.descricao, 13, Constantes.COR_TEXTO, false, 3)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(340, 0)
		coluna.add_child(d)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		var barra := BarraSpray.criar(Constantes.COR_ROSA, Vector2(220, 14), 0, 6.0)
		barra.escorridos = false
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barra.definir(Salvamento.valor_da_conquista(conquista), conquista.meta)
		linha.add_child(barra)
		linha.add_child(TemaDaInterface.rotulo("%s / %s" % [FuncoesAuxiliares.formatar_numero(int(Salvamento.valor_da_conquista(conquista))),
			FuncoesAuxiliares.formatar_numero(int(conquista.meta))], 15, Constantes.COR_TEXTO_SECUNDARIO, true, 4))
		coluna.add_child(linha)
	if dados.preco > 0:
		coluna.add_child(TemaDaInterface.rotulo_marcador("ou compre agora:", 14, Constantes.COR_TEXTO_SECUNDARIO, 4))
		var pode := Salvamento.latinhas() >= dados.preco
		var comprar := TemaDaInterface.botao("COMPRAR  %s" % FuncoesAuxiliares.formatar_numero(dados.preco), _comprar.bind(dados), 18)
		TemaDaInterface.pintar_principal(comprar, pode)
		TemaDaInterface.com_latinha(comprar)
		comprar.disabled = not pode
		if not pode:
			comprar.tooltip_text = "Faltam %s latinhas." % FuncoesAuxiliares.formatar_numero(dados.preco - Salvamento.latinhas())
		coluna.add_child(comprar)
	return caixa


func _comprar(dados: DadosDoPersonagem) -> void:
	if Salvamento.comprar_personagem(dados):
		Audio.tocar("compra", 0.0)
		_personagem_em_foco = ""
		_selecionar_personagem(String(dados.id))
	else:
		Audio.tocar("erro", -4.0)


func _selecionar_personagem(id: String) -> void:
	if not Salvamento.personagem_liberado(id):
		Audio.tocar("erro", -4.0)
		return
	_personagem_escolhido = id
	Salvamento.selecionar_personagem(id)
	Audio.tocar("compra", -6.0)
	_preencher_personagens()


func _iniciar_corrida() -> void:
	if not Salvamento.personagem_liberado(_personagem_em_foco if _personagem_em_foco != "" else _personagem_escolhido):
		Audio.tocar("erro", -4.0)
		return
	if _personagem_em_foco != "":
		_personagem_escolhido = _personagem_em_foco
		Salvamento.selecionar_personagem(_personagem_escolhido)
	if Salvamento.tem_corrida_salva():
		Salvamento.apagar_corrida_salva()
	Audio.tocar("compra", 0.0)
	Cenas.iniciar_nova_corrida(_personagem_escolhido)


# --- Outras opções -----------------------------------------------------------------------------
func _continuar() -> void:
	if not Cenas.continuar_corrida():
		Audio.tocar("erro")


func _abrir(caminho_script: String) -> void:
	var script: GDScript = load(caminho_script)
	var tela: Control = script.new()
	_mostrar_sobreposicao(tela)


func _abrir_configuracoes() -> void:
	var cena: PackedScene = load(Constantes.CENA_CONFIGURACOES)
	_mostrar_sobreposicao(cena.instantiate())


func _mostrar_sobreposicao(tela: Control) -> void:
	_principal.visible = false
	_sobreposicao = tela
	add_child(tela)
	# Telas criadas por script.new() nascem sem âncoras: ocupa a tela inteira.
	tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tela.tree_exited.connect(func():
		_sobreposicao = null
		if is_inside_tree():
			_principal.visible = true
			_atualizar_latinhas()
			_focar.call_deferred((_botoes.get_child(0) as Control))
	)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") and _selecao.visible and _sobreposicao == null:
		_fechar_selecao()
		get_viewport().set_input_as_handled()
		return
	# Arrastar com o mouse gira o personagem na seleção.
	if not _selecao.visible or _cenario == null:
		return
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		_arrastando = evento.pressed
	elif evento is InputEventMouseMotion and _arrastando:
		_cenario.girar_personagem(evento.relative.x * 0.6)


func _sair() -> void:
	Cenas.sair_do_jogo()


## Foco adiado que não reclama se o controle já saiu da tela (menu fechado no mesmo quadro).
func _focar(controle: Control) -> void:
	if is_instance_valid(controle) and controle.is_inside_tree() and controle.is_visible_in_tree():
		controle.grab_focus()
