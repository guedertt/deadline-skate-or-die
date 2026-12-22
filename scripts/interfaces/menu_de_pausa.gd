class_name MenuDePausa
extends Control
## Menu de pausa como uma PÁGINA DE ZINE xerocada colada por cima do jogo: título recortado,
## opções escritas à mão (a escolhida ganha marca-texto e seta), o "relatório da corrida"
## (skatista, parada, ciclo, nível, abates, latinhas, combo, tempo) e as melhorias pegas como
## adesivos colados na folha. Tudo em cima de uma MESA 3D low-poly (MesaDePausa) com a bagunça de
## quem faz zine; a confirmação de ações destrutivas é um post-it 3D que cai na mesa.
## Opções: Continuar, Lista de golpes (estilo jogo de luta), Configurações, Reiniciar
## corrida, Menu principal (a corrida fica salva no início da fase) e Abandonar corrida.

const TAMANHO_FOLHA := Vector2(930, 610)
const DICAS := [
	"Repetir a mesma manobra rende cada vez menos. Varie e o combo sobe que nem foguete.",
	"No Metrô, quando a luz vermelha piscar, saia do trilho: o trem não freia.",
	"Ctrl a pé é rolamento: por um instante nada te acerta.",
	"Cada skatista tem uma passiva. Leia a sua na ficha e jogue a favor dela.",
	"Algumas paradas do mapa têm saída secreta. A ficha da parada dá a pista.",
	"Zumbi às vezes derruba uma FITA MISTERIOSA: pegue e escolha uma melhoria.",
	"Pista bônus não tem horda: é só você, os corrimões e o relógio.",
	"Duas melhorias no máximo podem virar uma fusão. Fique de olho nas combinações.",
	"Quando o chefão chega, a arena fecha. Guarde fôlego de combo pra essa hora.",
]

var _principal: Control
var _folha: Control
var _controles: Control
var _lista: ListaDeMovimentos
var _confirmacao: PanelContainer
var _mesa: MesaDePausa
var _texto_confirmacao: Label
var _acao_confirmada: Callable
var _configuracoes: Control
var _opcoes: VBoxContainer
var _relatorio: VBoxContainer
var _adesivos: HFlowContainer
var _botao_continuar: Button
var _botao_lista: Button
var _dica: Label
var _indice_dica := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	visible = false
	_mesa = MesaDePausa.new()
	add_child(_mesa)

	_principal = Control.new()
	_principal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_principal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_principal)
	_folha = _criar_folha()
	_principal.add_child(_folha)

	_controles = Control.new()
	_controles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_controles.visible = false
	add_child(_controles)
	_criar_post_it()


# --- Folha -----------------------------------------------------------------------------------------------
func _criar_folha() -> Control:
	var folha := Control.new()
	folha.set_anchors_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(folha, -TAMANHO_FOLHA * 0.5, TAMANHO_FOLHA)
	folha.pivot_offset = TAMANHO_FOLHA * 0.5
	folha.rotation = deg_to_rad(-1.6)
	var sombra := ColorRect.new()
	sombra.color = Color(0, 0, 0, 0.6)
	sombra.position = Vector2(14, 16)
	sombra.size = TAMANHO_FOLHA
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folha.add_child(sombra)
	var papel := ColorRect.new()
	papel.size = TAMANHO_FOLHA
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/papel_xerox.gdshader")
	material.set_shader_parameter("semente", float(Corrida.ciclo * 7 + Corrida.indice_fase))
	papel.material = material
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folha.add_child(papel)
	# Fitas nos cantos e grampo.
	for canto: Array in [[Vector2(-34, 4), -32.0], [Vector2(TAMANHO_FOLHA.x - 84, -18), 28.0], [Vector2(-30, TAMANHO_FOLHA.y - 44), 30.0]]:
		var fita := ColorRect.new()
		fita.color = Color(0.95, 0.92, 0.72, 0.72)
		fita.size = Vector2(110, 28)
		fita.position = canto[0]
		fita.rotation = deg_to_rad(canto[1])
		fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
		folha.add_child(fita)

	var tinta := Constantes.COR_PRETO
	var cabecalho := TemaDaInterface.rotulo_marcador("ZINE DO FIM DO MUNDO · Nº %02d · CÓPIA %d" % [Corrida.fases_concluidas + 1, Corrida.ciclo + 1], 13, tinta, 0)
	cabecalho.position = Vector2(36, 18)
	folha.add_child(cabecalho)
	var aviso := TemaDaInterface.rotulo_marcador("leia, copie, passe adiante", 12, tinta.lightened(0.25), 0)
	aviso.position = Vector2(TAMANHO_FOLHA.x - 230, 20)
	folha.add_child(aviso)
	# Título recortado (letras de revista coladas).
	var titulo := HBoxContainer.new()
	titulo.position = Vector2(34, 42)
	titulo.add_theme_constant_override("separation", 2)
	folha.add_child(titulo)
	var cores := [Constantes.COR_PRETO, Constantes.COR_ROSA, Constantes.COR_PRETO, Constantes.COR_AMARELO, Constantes.COR_PRETO, Constantes.COR_VERDE_ACIDO, Constantes.COR_PRETO]
	var letras := "PAUSADO"
	for i in letras.length():
		titulo.add_child(_letra_recortada(letras[i], cores[i % cores.size()], i))
	var risco := ColorRect.new()
	risco.color = tinta
	risco.position = Vector2(36, 148)
	risco.size = Vector2(TAMANHO_FOLHA.x - 72, 3)
	folha.add_child(risco)

	# Coluna da esquerda: opções escritas à mão.
	_opcoes = VBoxContainer.new()
	_opcoes.position = Vector2(48, 166)
	_opcoes.custom_minimum_size = Vector2(390, 0)
	_opcoes.add_theme_constant_override("separation", 2)
	folha.add_child(_opcoes)
	_botao_continuar = _opcao("CONTINUAR", fechar, Constantes.COR_VERDE_ACIDO, 32)
	_botao_lista = _opcao("LISTA DE GOLPES", _abrir_controles)
	_opcao("CONFIGURAÇÕES", _abrir_configuracoes)
	_opcao("REINICIAR CORRIDA", _confirmar.bind("Reiniciar a corrida do zero? O progresso desta corrida será perdido.", _reiniciar))
	_opcao("MENU PRINCIPAL", _confirmar.bind("Voltar ao menu? Você poderá CONTINUAR do início desta fase.", _ir_ao_menu))
	_opcao("ABANDONAR CORRIDA", _confirmar.bind("Abandonar a corrida? As latinhas coletadas serão guardadas.", _abandonar), Constantes.COR_VERMELHO)
	var dica := TemaDaInterface.rotulo_marcador("Esc volta pro jogo", 12, tinta.lightened(0.3), 0)
	_opcoes.add_child(dica)

	# Coluna da direita: relatório da corrida e adesivos das melhorias.
	var direita := VBoxContainer.new()
	direita.position = Vector2(470, 170)
	direita.custom_minimum_size = Vector2(420, 0)
	direita.add_theme_constant_override("separation", 4)
	folha.add_child(direita)
	direita.add_child(TemaDaInterface.fita("RELATÓRIO DA CORRIDA", 15, Constantes.COR_PRETO, Constantes.COR_PAPEL))
	_relatorio = VBoxContainer.new()
	_relatorio.add_theme_constant_override("separation", 0)
	direita.add_child(_relatorio)
	direita.add_child(TemaDaInterface.espacador(6))
	direita.add_child(TemaDaInterface.fita("PEÇAS NA MOCHILA", 15, Constantes.COR_ROSA, Constantes.COR_PRETO))
	_adesivos = HFlowContainer.new()
	_adesivos.custom_minimum_size = Vector2(420, 0)
	_adesivos.add_theme_constant_override("h_separation", 6)
	_adesivos.add_theme_constant_override("v_separation", 6)
	direita.add_child(_adesivos)
	# Dica do zine (muda a cada pausa).
	_dica = TemaDaInterface.rotulo_marcador("", 14, tinta, 0)
	_dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dica.custom_minimum_size = Vector2(380, 0)
	_dica.size = Vector2(380, 60)
	_dica.position = Vector2(56, TAMANHO_FOLHA.y - 118)
	_dica.rotation = deg_to_rad(-1.2)
	folha.add_child(_dica)
	var selo_dica := TemaDaInterface.fita("DICA DO ZINE", 13, Constantes.COR_AMARELO, Constantes.COR_PRETO)
	selo_dica.position = Vector2(48, TAMANHO_FOLHA.y - 146)
	selo_dica.rotation = deg_to_rad(-3.0)
	folha.add_child(selo_dica)
	# Rabisco de caveira no canto (doodle do zine).
	var caveira := TemaDaInterface.icone("skull", 54, Color(0, 0, 0, 0.75))
	caveira.position = Vector2(TAMANHO_FOLHA.x - 96, TAMANHO_FOLHA.y - 86)
	caveira.rotation = deg_to_rad(12.0)
	folha.add_child(caveira)
	return folha


## Letra de título recortada: quadradinho de papel colorido torto com a letra.
func _letra_recortada(letra: String, cor: Color, indice: int) -> Control:
	var fundo := PanelContainer.new()
	var papel := cor if cor != Constantes.COR_PRETO else Constantes.COR_PRETO
	var estilo := TemaDaInterface.caixa_estilo(papel, Color(0, 0, 0, 0), 0, 0, 10.0)
	estilo.content_margin_top = 0
	estilo.content_margin_bottom = 0
	fundo.add_theme_stylebox_override("panel", estilo)
	var texto_cor := Constantes.COR_PAPEL if cor == Constantes.COR_PRETO else Constantes.COR_PRETO
	var r := TemaDaInterface.rotulo_pixo(letra, 74 if indice % 3 != 1 else 66, texto_cor, 0)
	r.add_theme_constant_override("line_spacing", -20)
	fundo.add_child(r)
	fundo.rotation = deg_to_rad([-6.0, 4.0, -2.0, 7.0, -5.0, 3.0, -4.0][indice % 7])
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fundo


## Opção escrita à mão: tinta preta sobre o papel; com foco ganha marca-texto e uma seta.
func _opcao(texto: String, acao: Callable, cor_marca := Constantes.COR_AMARELO, tamanho := 26) -> Button:
	var b := TemaDaInterface.botao("   " + texto, acao, tamanho)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(380, tamanho * 1.6)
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
	b.add_theme_constant_override("outline_size", 0)
	var seta := TemaDaInterface.rotulo_pixo("→", tamanho, Constantes.COR_PRETO, 0)
	seta.position = Vector2(-6, -2)
	seta.visible = false
	seta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(seta)
	b.focus_entered.connect(func(): seta.visible = true)
	b.focus_exited.connect(func(): seta.visible = false)
	b.mouse_entered.connect(func(): b.grab_focus())
	b.rotation = deg_to_rad([-0.8, 0.6, -0.4, 0.9, -0.6, 0.4][_opcoes.get_child_count() % 6])
	_opcoes.add_child(b)
	return b


func _preencher_relatorio() -> void:
	for filho in _relatorio.get_children():
		_relatorio.remove_child(filho)
		filho.queue_free()
	var dados := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	var minutos := int(Corrida.tempo_total) / 60
	var linhas := [
		["SKATISTA", dados.nome if dados else Corrida.personagem_id],
		["PARADA", Corrida.nome_da_fase_atual()],
		["CICLO", str(Corrida.ciclo + 1)],
		["NÍVEL", str(Corrida.nivel)],
		["ABATES", str(Corrida.abates)],
		["LATINHAS", str(Corrida.latinhas_coletadas)],
		["MELHOR COMBO", "%d" % Corrida.melhor_combo],
		["TEMPO NA RUA", "%d min %02d s" % [minutos, int(Corrida.tempo_total) % 60]],
	]
	for l in linhas:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		var chave := TemaDaInterface.rotulo_marcador(String(l[0]), 13, Constantes.COR_PRETO.lightened(0.2), 0)
		chave.custom_minimum_size = Vector2(130, 0)
		linha.add_child(chave)
		var pontilhado := TemaDaInterface.rotulo_marcador("....", 13, Constantes.COR_PRETO.lightened(0.4), 0)
		linha.add_child(pontilhado)
		linha.add_child(TemaDaInterface.rotulo_pixo(String(l[1]).to_upper(), 18, Constantes.COR_PRETO, 0))
		_relatorio.add_child(linha)
	for filho in _adesivos.get_children():
		_adesivos.remove_child(filho)
		filho.queue_free()
	var i := 0
	for id in Corrida.melhorias:
		var melhoria := BancoDeDados.melhoria(StringName(id))
		if melhoria == null:
			continue
		var adesivo := TemaDaInterface.icone_de_melhoria(melhoria, 40)
		adesivo.rotation = deg_to_rad([-8.0, 5.0, -3.0, 9.0, -6.0, 2.0][i % 6])
		adesivo.tooltip_text = "%s (nível %d)" % [melhoria.nome, int(Corrida.melhorias[id])]
		_adesivos.add_child(adesivo)
		i += 1
	if i == 0:
		_adesivos.add_child(TemaDaInterface.rotulo_marcador("mochila vazia... por enquanto", 13, Constantes.COR_PRETO.lightened(0.3), 0))


# --- Post-it de confirmação ----------------------------------------------------------------------------------
func _criar_post_it() -> void:
	# O papel amarelo e o "CERTEZA?" são o post-it 3D da mesa; aqui ficam a pergunta e os botões,
	# alinhados com ele.
	_confirmacao = PanelContainer.new()
	_confirmacao.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_confirmacao.set_anchors_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(_confirmacao, Vector2(-200, -28), Vector2(400, 170))
	_confirmacao.pivot_offset = Vector2(210, 110)
	_confirmacao.rotation = deg_to_rad(-2.0)
	_confirmacao.visible = false
	add_child(_confirmacao)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	caixa.alignment = BoxContainer.ALIGNMENT_BEGIN
	_confirmacao.add_child(caixa)
	_texto_confirmacao = TemaDaInterface.rotulo_marcador("", 17, Constantes.COR_PRETO, 0)
	_texto_confirmacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto_confirmacao.custom_minimum_size = Vector2(380, 0)
	caixa.add_child(_texto_confirmacao)
	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 24)
	caixa.add_child(botoes)
	botoes.add_child(TemaDaInterface.botao("SIM", func(): _acao_confirmada.call(), 24, Constantes.COR_VERMELHO))
	botoes.add_child(TemaDaInterface.botao("NÃO", _cancelar_confirmacao, 24))


# --- Abrir/fechar ------------------------------------------------------------------------------------------
func abrir() -> void:
	visible = true
	_principal.visible = true
	_controles.visible = false
	_confirmacao.visible = false
	_mesa.mostrar_post_it(false)
	get_tree().paused = true
	_preencher_relatorio()
	_indice_dica = (_indice_dica + 1 + randi() % (DICAS.size() - 1)) % DICAS.size()
	_dica.text = DICAS[_indice_dica]
	Audio.tocar("folha", -2.0)
	Eventos.pausa_alterada.emit(true)
	# A folha entra deslizando de baixo e assenta torta.
	_folha.position.y += 200.0
	_folha.rotation = deg_to_rad(6.0)
	var alvo_y := _folha.position.y - 200.0
	var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_folha, "position:y", alvo_y, 0.28)
	tween.tween_property(_folha, "rotation", deg_to_rad(-1.6), 0.32)
	_focar.call_deferred(_botao_continuar)


func fechar() -> void:
	if _configuracoes and is_instance_valid(_configuracoes):
		_configuracoes.queue_free()
		_configuracoes = null
	visible = false
	get_tree().paused = false
	Eventos.pausa_alterada.emit(false)


func _unhandled_input(evento: InputEvent) -> void:
	if not visible or not evento.is_action_pressed("pausar"):
		return
	get_viewport().set_input_as_handled()
	if _configuracoes and is_instance_valid(_configuracoes):
		return
	if _controles.visible:
		_fechar_controles()
	elif _confirmacao.visible:
		_cancelar_confirmacao()
	else:
		fechar()


func _abrir_configuracoes() -> void:
	var cena: PackedScene = load(Constantes.CENA_CONFIGURACOES)
	_configuracoes = cena.instantiate()
	_configuracoes.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_configuracoes)
	_principal.visible = false
	_configuracoes.tree_exited.connect(_ao_fechar_configuracoes)


func _ao_fechar_configuracoes() -> void:
	_configuracoes = null
	if visible:
		_principal.visible = true
		_focar.call_deferred(_botao_continuar)


func _abrir_controles() -> void:
	if _lista:
		_lista.queue_free()
	_lista = ListaDeMovimentos.new()
	var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	_lista.categoria_inicial = "aereas" if jogador and jogador.no_skate else "pe"
	_lista.voltar_pedido.connect(_fechar_controles)
	_controles.add_child(_lista)
	_principal.visible = false
	_controles.visible = true
	_lista.focar.call_deferred()


func _fechar_controles() -> void:
	_controles.visible = false
	if _lista:
		_lista.queue_free()
		_lista = null
	_principal.visible = true
	_focar.call_deferred(_botao_lista)


func _confirmar(texto: String, acao: Callable) -> void:
	_texto_confirmacao.text = texto
	_acao_confirmada = acao
	_principal.visible = false
	_confirmacao.visible = true
	_mesa.mostrar_post_it(true)
	_confirmacao.modulate.a = 0.0
	create_tween().tween_property(_confirmacao, "modulate:a", 1.0, 0.15).set_delay(0.18)
	Audio.tocar("folha", -8.0)


func _cancelar_confirmacao() -> void:
	_confirmacao.visible = false
	_mesa.mostrar_post_it(false)
	_principal.visible = true


func _reiniciar() -> void:
	get_tree().paused = false
	var personagem := Corrida.personagem_id
	Corrida.encerrar("abandono")
	Salvamento.salvar()
	Cenas.iniciar_nova_corrida(personagem)


func _ir_ao_menu() -> void:
	get_tree().paused = false
	Salvamento.salvar()
	Cenas.ir_para_menu()


func _abandonar() -> void:
	get_tree().paused = false
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	if fase:
		fase.abandonar_corrida()
	else:
		Cenas.ir_para_menu()


## Foco adiado que não reclama se o controle já saiu da tela (menu fechado no mesmo quadro).
func _focar(controle: Control) -> void:
	if is_instance_valid(controle) and controle.is_inside_tree() and controle.is_visible_in_tree():
		controle.grab_focus()
