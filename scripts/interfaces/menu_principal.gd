class_name MenuPrincipal
extends Control
## Menu principal dentro da loja de skate 3D (CenarioDoMenu): cada opção é um objeto da loja, e só o
## escolhido mostra o nome, numa plaquinha de madeira. A/D (setas, analógico) passam de um ao outro na
## ordem da tela, o mouse aponta (vale o último que foi usado), Enter ou clique entra e Esc abre o menu
## da loja. Uma tábua embaixo (GuiaDeComandos) ensina os comandos.
##
## JOGAR abre a seleção na calçada (FilaDeSkatistas): A/D ou clique no boneco (ou no nome pichado)
## escolhem, W/S trocam a dificuldade, Enter dropa (o skatista faz a graça dele antes; Enter de novo
## pula) e segurar SHIFT abre os detalhes da ficha (FichaDoSkatista).

@export var cenario_path: NodePath

## Da esquerda para a direita, como a câmera vê.
const ORDEM_DOS_PONTOS := ["garagem", "continuar", "jogar", "conquistas", "configuracoes", "estatisticas", "oficina"]
const NOMES_DOS_PONTOS := {"garagem": "GARAGEM", "continuar": "CONTINUAR", "jogar": "JOGAR", "conquistas": "CONQUISTAS",
	"configuracoes": "CONFIGURAÇÕES", "estatisticas": "RECORDES", "oficina": "OFICINA"}

var _cenario: CenarioDoMenu
var _principal: Control
var _plaquinha: PanelContainer
var _nome_na_plaquinha: Label
var _selecao: Control
var _ficha: FichaDoSkatista
var _dificuldades: PichacoesDeDificuldade
var _botao_dropar: Button
var _personagem_escolhido := ""
var _personagem_em_foco := ""
var _dropando := false
var _sobreposicao: Control
var _arrastando := false
var _acoes: Dictionary = {}
var _ponto_atual := ""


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
		_cenario.ponto_apontado.connect(_ao_apontar_ponto)
		_cenario.fila.skatista_clicado.connect(_ao_clicar_skatista)
		_cenario.fila.completa_terminou.connect(_trocar_de_cena)


func _montar() -> void:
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
		_cenario.ativar_ponto("continuar", Salvamento.tem_corrida_salva())
	_plaquinha = PanelContainer.new()
	_plaquinha.name = "Plaquinha"
	_plaquinha.add_theme_stylebox_override("panel", Sucata3D.estilo(Sucata3D.Peca.TABUA, "normal", 31, Vector4(26, 6, 26, 10)))
	_plaquinha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nome_na_plaquinha = TemaDaInterface.rotulo_pixo("", 26, Constantes.COR_PAPEL, 6)
	_nome_na_plaquinha.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_plaquinha.add_child(_nome_na_plaquinha)
	_principal.add_child(_plaquinha)

	_principal.add_child(_guia_de_comandos())

	_selecao = _criar_selecao()
	_selecao.visible = false
	add_child(_selecao)
	# Com uma corrida andando, ENTER continua: ninguém perde as pontes por reflexo.
	_focar_ponto("continuar" if Salvamento.tem_corrida_salva() else "jogar")


## Tábua com as teclas pregadas: some depois do uso e volta se a pessoa ficar parada.
func _guia_de_comandos() -> Control:
	return GuiaDeComandos.criar([[["mover_esquerda", "mover_direita"], "ESCOLHER"], ["ui_accept", "ENTRAR"], ["pausar", "MENU"]])


## Esc na loja: página de zine com configurações, controles, cutscenes e sair do jogo.
func _abrir_menu_da_loja() -> void:
	_mostrar_sobreposicao(MenuDaLoja.new())


## JOGAR: na primeira vez vai direto para a intro (Bode, Pista Velha); depois, a seleção. Com uma corrida que
## já andou, pergunta antes: começar outra fecha as pontes.
func _ao_jogar() -> void:
	if Salvamento.primeira_vez():
		Cenas.iniciar_primeira_corrida()
	elif _corrida_andou():
		var aviso := AvisoDeCorridaAberta.new()
		aviso.continuar_pedido.connect(_continuar)
		aviso.nova_pedida.connect(_abrir_selecao)
		_mostrar_sobreposicao(aviso)
	else:
		_abrir_selecao()


## A corrida salva tem algo a perder?
func _corrida_andou() -> bool:
	var salva := Salvamento.corrida_salva()
	return not (salva.get("nos_concluidos", []) as Array).is_empty() or int(salva.get("ciclo", 0)) > 0 or int(salva.get("nivel", 1)) > 1


## Objetos da loja na ordem em que A/D passam por eles (CONTINUAR só com corrida salva).
func _pontos_disponiveis() -> Array:
	var lista := []
	for ponto in ORDEM_DOS_PONTOS:
		if ponto != "continuar" or Salvamento.tem_corrida_salva():
			lista.append(ponto)
	return lista


func _focar_ponto(ponto: String) -> void:
	var novo := ponto != _ponto_atual
	_ponto_atual = ponto
	if _cenario and not _selecao.visible:
		_cenario.focar_ponto(ponto)
	_nome_na_plaquinha.text = _nome_do_ponto(ponto)
	if novo and is_inside_tree():
		_plaquinha.reset_size()
		_plaquinha.pivot_offset = Vector2(_plaquinha.size.x * 0.5, 0)
		var t := _plaquinha.create_tween()
		_plaquinha.rotation = deg_to_rad(7.0)
		t.tween_property(_plaquinha, "rotation", deg_to_rad(-1.5), 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## CONTINUAR diz também em que parada a corrida está.
func _nome_do_ponto(ponto: String) -> String:
	if ponto != "continuar" or not Salvamento.tem_corrida_salva():
		return NOMES_DOS_PONTOS[ponto]
	var salva := Salvamento.corrida_salva()
	var no := String(salva.get("no_do_mapa", MapaDaCorrida.no_da_fase(int(salva.get("indice_fase", 0)))))
	return "CONTINUAR\n%s · CICLO %d" % [MapaDaCorrida.nome(no).to_upper(), int(salva.get("ciclo", 0)) + 1]


## A plaquinha acompanha o objeto escolhido, sem sair da tela.
func _process(_delta: float) -> void:
	if _cenario == null:
		return
	if _principal.visible:
		_plaquinha.visible = _cenario.ponto_em_foco() != ""
		var p := _cenario.lugar_da_plaquinha() - Vector2(_plaquinha.size.x * 0.5, _plaquinha.size.y + 6.0)
		_plaquinha.position = p.clamp(Vector2(16, 16), size - _plaquinha.size - Vector2(16, 90))
	elif _selecao.visible and not _dropando:
		_ficha.abrir_detalhes(Input.is_action_pressed("detalhes"))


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


## O mouse andou até outro objeto: ele passa a ser o escolhido (A/D seguem daí).
func _ao_apontar_ponto(ponto: String) -> void:
	if _no_menu():
		_focar_ponto(ponto)
		Audio.tocar("clique", -14.0)


# --- Seleção de personagem (lá fora, sob o poste) -----------------------------------------------------
func _criar_selecao() -> Control:
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var titulo := TemaDaInterface.titulo_pixo("QUEM VAI DROPAR?", 50, Constantes.COR_AMARELO)
	titulo.centralizado = false
	titulo.position = Vector2(40, 34)
	titulo.rotation = deg_to_rad(-2.0)
	raiz.add_child(titulo)
	_ficha = FichaDoSkatista.new()
	_ficha.comprar.connect(_comprar)
	raiz.add_child(_ficha)
	_ficha.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_KEEP_SIZE)
	_ficha.offset_left -= 16
	_ficha.offset_right -= 16
	_ficha.offset_top += 20
	_ficha.offset_bottom += 20
	_dificuldades = PichacoesDeDificuldade.new()
	_dificuldades.name = "Dificuldades"
	_dificuldades.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dificuldades.offset_left = 34
	_dificuldades.offset_top = -62
	_dificuldades.offset_bottom = -20
	raiz.add_child(_dificuldades)
	var acoes := HBoxContainer.new()
	acoes.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	acoes.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	acoes.grow_vertical = Control.GROW_DIRECTION_BEGIN
	acoes.offset_right = -18
	acoes.offset_bottom = -16
	acoes.offset_left = -18
	acoes.offset_top = -16
	acoes.add_theme_constant_override("separation", 14)
	raiz.add_child(acoes)
	var voltar := TemaDaInterface.botao("VOLTAR", _fechar_selecao, 22)
	voltar.focus_mode = Control.FOCUS_NONE
	acoes.add_child(voltar)
	_botao_dropar = TemaDaInterface.botao_principal("DROPAR!", _iniciar_corrida, 34)
	_botao_dropar.name = "Dropar"
	_botao_dropar.focus_mode = Control.FOCUS_NONE
	acoes.add_child(_botao_dropar)
	return raiz


func _abrir_selecao() -> void:
	_principal.visible = false
	_selecao.visible = true
	_dropando = false
	if _cenario:
		_cenario.focar_ponto("")
		_cenario.modo_selecao(true)
	_personagem_em_foco = ""
	_focar_personagem(BancoDeDados.personagem(StringName(_personagem_escolhido)))


func _fechar_selecao() -> void:
	if _dropando:
		return
	_selecao.visible = false
	_principal.visible = true
	if _cenario:
		_cenario.modo_selecao(false)
		_cenario.mostrar_personagem(_personagem_escolhido)
	_focar_ponto("jogar")


## Põe um skatista (mesmo bloqueado) no foco: ele dá o passo à frente e a ficha muda.
func _focar_personagem(dados: DadosDoPersonagem) -> void:
	if dados == null or _dropando:
		return
	_personagem_em_foco = String(dados.id)
	if _cenario:
		_cenario.fila.focar(_personagem_em_foco)
	var liberado := Salvamento.personagem_liberado(dados.id)
	if liberado:
		_personagem_escolhido = _personagem_em_foco
	_botao_dropar.disabled = not liberado
	_ficha.mostrar(dados)


func _passar_personagem(sentido: int) -> void:
	var lista := BancoDeDados.personagens()
	var i := lista.find(BancoDeDados.personagem(StringName(_personagem_em_foco)))
	Audio.tocar("selecionar", -10.0)
	_focar_personagem(lista[wrapi(i + sentido, 0, lista.size())])


func _ao_clicar_skatista(id: String) -> void:
	if _selecao.visible and id != _personagem_em_foco:
		Audio.tocar("selecionar", -10.0)
		_focar_personagem(BancoDeDados.personagem(StringName(id)))


func _comprar(dados: DadosDoPersonagem) -> void:
	if not Salvamento.comprar_personagem(dados):
		Audio.tocar("erro", -4.0)
		return
	Audio.tocar("compra", 0.0)
	if _cenario:
		_cenario.fila.montar()
	_focar_personagem(dados)


## Enter: dropa, ou insiste na compra de quem está bloqueado.
func _confirmar() -> void:
	if _dropando:
		_trocar_de_cena()
	elif Salvamento.personagem_liberado(_personagem_em_foco):
		_iniciar_corrida()
	else:
		_ficha.pedir_compra()


## DROPAR: o skatista faz a comemoração inteira e só então a cena troca.
func _iniciar_corrida() -> void:
	if _dropando:
		_trocar_de_cena()
		return
	if not Salvamento.personagem_liberado(_personagem_em_foco):
		Audio.tocar("erro", -4.0)
		return
	_dropando = true
	_personagem_escolhido = _personagem_em_foco
	Salvamento.selecionar_personagem(_personagem_escolhido)
	Audio.tocar("compra", 0.0)
	_ficha.abrir_detalhes(false)
	if _cenario:
		_cenario.fila.confirmar()
	else:
		_trocar_de_cena()


func _trocar_de_cena() -> void:
	if not _dropando:
		return
	_dropando = false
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
	# Arrastar com o mouse gira o escolhido.
	if not _na_selecao() or _cenario == null:
		return
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		_arrastando = evento.pressed
	elif evento is InputEventMouseMotion and _arrastando:
		_cenario.fila.girar(evento.relative.x * 0.6)


func _na_selecao() -> bool:
	return _selecao.visible and _sobreposicao == null


## Na seleção não existe foco de botão: cada tecla tem um papel só.
func _input(evento: InputEvent) -> void:
	if not _na_selecao() or evento.is_echo():
		return
	if evento.is_action_pressed("ui_accept"):
		_confirmar()
	elif _dropando:
		return
	elif evento.is_action_pressed("mover_direita") or evento.is_action_pressed("ui_right"):
		_passar_personagem(1)
	elif evento.is_action_pressed("mover_esquerda") or evento.is_action_pressed("ui_left"):
		_passar_personagem(-1)
	elif evento.is_action_pressed("mover_tras") or evento.is_action_pressed("ui_down"):
		_dificuldades.passar(1)
	elif evento.is_action_pressed("mover_frente") or evento.is_action_pressed("ui_up"):
		_dificuldades.passar(-1)
	elif evento.is_action_pressed("ui_cancel"):
		_fechar_selecao()
	else:
		return
	get_viewport().set_input_as_handled()
