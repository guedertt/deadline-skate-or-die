class_name MenuPrincipal
extends Control
## Menu principal dentro da loja de skate 3D (CenarioDoMenu): a câmera fica na visão geral, com o
## skatista no quadro, e cada opção é um objeto da loja (parede de shapes = GARAGEM, seu skatista =
## CONTINUAR, porta = JOGAR, cortiça = CONQUISTAS, TV = CONFIGURAÇÕES, balcão = OFICINA, caderno =
## RECORDES). A/D (ou setas/analógico) passam de um objeto ao outro (ele acende e a câmera vira um
## pouco), Enter entra e Esc abre o menu da loja (zine com configurações, controles, cutscenes e
## sair do jogo). Uma faixa de fita embaixo ensina os comandos; o mouse clica direto nos objetos.
## JOGAR abre a seleção de skatista lá fora, sob o poste: as etiquetas embaixo trocam o
## skatista em foco (a câmera desliza e ele manda uma manobra; bloqueados são silhuetas de
## xerox) e a ficha de zine à direita mostra estilo, PASSIVA, MOVIMENTO e PODER exclusivos,
## atributos e, para os bloqueados, a conquista que libera (com progresso) ou a compra.

@export var cenario_path: NodePath

## Da esquerda para a direita: parede de shapes, o seu skatista, porta, cortiça, TV, balcão, caderno.
const ORDEM_DOS_PONTOS := ["garagem", "continuar", "jogar", "conquistas", "configuracoes", "oficina", "estatisticas"]

const EIXOS := [
	["VELOCIDADE", "extra_roda"], ["VIDA", "suit_hearts"], ["MANOBRAS", "arrow_rotate"], ["NA MÃO", "hand"], ["SORTE", "suit_clubs"],
]

var _cenario: CenarioDoMenu
var _principal: Control
var _selecao: Control
var _cartas_personagens: HBoxContainer
var _detalhe: VBoxContainer
var _botao_dropar: Button
var _carimbo: PanelContainer
var _personagem_escolhido := ""
var _personagem_em_foco := ""
var _sobreposicao: Control
var _arrastando := false
var _acoes: Dictionary = {}
var _ponto_atual := "jogar"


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
	get_viewport().physics_object_picking = true
	if _cenario:
		_cenario.ponto_clicado.connect(_ao_clicar_ponto)


func _montar() -> void:
	# Sem texto na tela: só a loja 3D. O nome do objeto em foco flutua sobre ele (CenarioDoMenu).
	_principal = Control.new()
	_principal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_principal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_principal)
	_acoes = {
		"jogar": _ao_jogar,
		"continuar": _continuar,
		"garagem": Cenas.ir_para_garagem,
		"conquistas": _abrir.bind("res://scripts/interfaces/tela_de_conquistas.gd"),
		"oficina": _abrir.bind("res://scripts/interfaces/tela_de_desbloqueios.gd"),
		"estatisticas": _abrir.bind("res://scripts/interfaces/tela_de_estatisticas.gd"),
		"configuracoes": _abrir_configuracoes,
	}
	if _cenario:
		var tem_corrida := Salvamento.tem_corrida_salva()
		_cenario.ativar_ponto("continuar", tem_corrida)
		if tem_corrida:
			var salva := Salvamento.corrida_salva()
			var no := String(salva.get("no_do_mapa", MapaDaCorrida.no_da_fase(int(salva.get("indice_fase", 0)))))
			_cenario.definir_rotulo("continuar", "CONTINUAR\n%s · CICLO %d" % [MapaDaCorrida.nome(no).to_upper(), int(salva.get("ciclo", 0)) + 1])

	_principal.add_child(_faixa_de_instrucoes())

	_selecao = _criar_selecao()
	_selecao.visible = false
	add_child(_selecao)
	_focar_ponto("jogar")


## Fita preta colada embaixo da tela: [A] ← → [D] ESCOLHER · [ENTER] ENTRAR · [ESC] MENU.
func _faixa_de_instrucoes() -> Control:
	var faixa := PanelContainer.new()
	# Fita de gaffer preta (as teclas claras aparecem bem em cima dela).
	var estilo := TemaDaInterface.caixa_estilo(Color(0.07, 0.07, 0.08, 0.93), Color(0, 0, 0, 0), 0, 0, 10.0)
	estilo.content_margin_left = 22
	estilo.content_margin_right = 22
	estilo.content_margin_top = 4
	estilo.content_margin_bottom = 4
	faixa.add_theme_stylebox_override("panel", estilo)
	faixa.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	TemaDaInterface.posicionar_no_centro(faixa, Vector2(-410, -74), Vector2(820, 56))
	faixa.pivot_offset = Vector2(410, 28)
	faixa.rotation = deg_to_rad(-1.2)
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 10)
	faixa.add_child(linha)
	var tinta := Constantes.COR_PAPEL
	linha.add_child(TemaDaInterface.tecla("mover_esquerda", 44))
	var setas := TemaDaInterface.icone("arrow_right", 30, tinta)
	setas.flip_h = true
	linha.add_child(setas)
	linha.add_child(TemaDaInterface.icone("arrow_right", 30, tinta))
	linha.add_child(TemaDaInterface.tecla("mover_direita", 44))
	linha.add_child(TemaDaInterface.rotulo_marcador("ESCOLHER", 24, tinta, 0))
	linha.add_child(TemaDaInterface.rotulo_marcador("  ·  ", 24, tinta, 0))
	linha.add_child(TemaDaInterface.tecla("ui_accept", 44))
	linha.add_child(TemaDaInterface.rotulo_marcador("ENTRAR", 24, tinta, 0))
	linha.add_child(TemaDaInterface.rotulo_marcador("  ·  ", 24, tinta, 0))
	linha.add_child(TemaDaInterface.tecla("pausar", 44))
	linha.add_child(TemaDaInterface.rotulo_marcador("MENU", 24, tinta, 0))
	return faixa


## Esc na loja: página de zine com configurações, controles, cutscenes e sair do jogo.
func _abrir_menu_da_loja() -> void:
	_mostrar_sobreposicao(MenuDaLoja.new())


## JOGAR: na primeira vez vai direto para a intro (Bode, Pista Velha); depois, a seleção.
func _ao_jogar() -> void:
	if Salvamento.primeira_vez():
		Cenas.iniciar_primeira_corrida()
		return
	_abrir_selecao()


## Objetos da loja na ordem em que A/D passam por eles (CONTINUAR só com corrida salva).
func _pontos_disponiveis() -> Array:
	var lista := []
	for ponto in ORDEM_DOS_PONTOS:
		if ponto != "continuar" or Salvamento.tem_corrida_salva():
			lista.append(ponto)
	return lista


func _focar_ponto(ponto: String) -> void:
	_ponto_atual = ponto
	if _cenario and not _selecao.visible:
		_cenario.focar_ponto(ponto)


## D/A (ou setas, ou o analógico): passa para o objeto vizinho, dando a volta na loja.
func _navegar(passo: int) -> void:
	var lista := _pontos_disponiveis()
	var i := lista.find(_ponto_atual)
	if i < 0:
		i = lista.find("jogar")
	_focar_ponto(String(lista[wrapi(i + passo, 0, lista.size())]))
	Audio.tocar("clique", -12.0)


## Enter ou clique: faz o que o objeto representa.
func _ativar(ponto: String) -> void:
	if not _acoes.has(ponto):
		return
	if ponto == "continuar" and not Salvamento.tem_corrida_salva():
		Audio.tocar("erro", -4.0)
		return
	Audio.tocar("clique", -6.0)
	(_acoes[ponto] as Callable).call()


func _no_menu() -> bool:
	return _principal.visible and _sobreposicao == null and not _selecao.visible


## Clique num objeto da loja: foca e entra.
func _ao_clicar_ponto(ponto: String) -> void:
	if not _no_menu():
		return
	_focar_ponto(ponto)
	_ativar(ponto)


# --- Seleção de personagem (lá fora, sob o poste) -----------------------------------------------------
func _criar_selecao() -> Control:
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var titulo := TemaDaInterface.titulo_pixo("QUEM VAI DROPAR?", 54, Constantes.COR_AMARELO)
	titulo.centralizado = false
	titulo.position = Vector2(44, 46)
	titulo.rotation = deg_to_rad(-2.0)
	raiz.add_child(titulo)
	var dica := HBoxContainer.new()
	dica.position = Vector2(52, 120)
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
	_focar_ponto("jogar")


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


## Nome em fita de rotuladora (Dymo) colada num pedaço de papelão; a do escolhido tem borda
## amarela e o bloqueado ganha cadeado e fita preta.
func _carta_personagem(dados: DadosDoPersonagem) -> Button:
	var liberado := Salvamento.personagem_liberado(dados.id)
	var escolhido := String(dados.id) == _personagem_escolhido
	var carta := Button.new()
	carta.custom_minimum_size = Vector2(150, 92)
	carta.focus_mode = Control.FOCUS_ALL
	var cor := dados.cor_destaque if liberado else Color(0.45, 0.45, 0.44)
	var papelao := Color(0.36, 0.29, 0.21, 0.92)
	var normal := TemaDaInterface.caixa_estilo(papelao, Constantes.COR_AMARELO if escolhido else Color(0.18, 0.14, 0.1), 5 if escolhido else 2, 3, 8.0)
	var foco := TemaDaInterface.caixa_estilo(papelao.lightened(0.12), cor, 5, 3, 8.0)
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
		linha.add_child(TemaDaInterface.icone("lock_closed", 22, Constantes.COR_PAPEL))
	var cor_fita := dados.cor_destaque.darkened(0.45) if liberado else Color(0.08, 0.08, 0.09)
	linha.add_child(TemaDaInterface.fita_dymo(dados.nome, cor_fita, 24, [-3.0, 2.0, -1.5, 3.0, -2.0][dados.nome.length() % 5]))
	var estilo := TemaDaInterface.rotulo_marcador(dados.estilo if liberado else "???", 13, Constantes.COR_PAPEL, 0)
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
	var cabeca := HBoxContainer.new()
	cabeca.add_child(TemaDaInterface.fita_dymo(dados.nome, dados.cor_destaque.darkened(0.45), 40, -2.0))
	_detalhe.add_child(cabeca)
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
	tela.tree_exited.connect(_ao_fechar_sobreposicao)


func _ao_fechar_sobreposicao() -> void:
	_sobreposicao = null
	if is_inside_tree():
		_principal.visible = true
		_focar_ponto(_ponto_atual)


func _unhandled_input(evento: InputEvent) -> void:
	if _no_menu():
		if evento.is_action_pressed("mover_direita") or evento.is_action_pressed("ui_right"):
			_navegar(1)
		elif evento.is_action_pressed("mover_esquerda") or evento.is_action_pressed("ui_left"):
			_navegar(-1)
		elif evento.is_action_pressed("ui_accept"):
			_ativar(_ponto_atual)
		elif evento.is_action_pressed("ui_cancel"):
			_abrir_menu_da_loja()
		else:
			return
		get_viewport().set_input_as_handled()
		return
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
