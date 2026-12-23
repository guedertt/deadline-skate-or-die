class_name MenuDePausa
extends Control
## Menu de pausa como uma PÁGINA DE ZINE xerocada colada por cima do jogo: título recortado,
## opções em tábuas pregadas na folha, o "relatório da corrida"
## (skatista, parada, ciclo, nível, abates, latinhas, combo, tempo). As melhorias pegas ficam na
## mochila (TelaDaMochila, tecla I). Tudo em cima de uma MESA 3D low-poly (MesaDePausa) com a bagunça de
## quem faz zine; a confirmação de ações destrutivas é um post-it 3D que cai na mesa.
## Opções: Continuar, Lista de golpes (estilo jogo de luta), Configurações, Reiniciar
## corrida, Menu principal (a corrida fica salva no início da fase) e Abandonar corrida.

const TAMANHO_FOLHA := Vector2(930, 610)
const DICAS := [
	"Repetir a mesma manobra rende cada vez menos. Varie e o combo sobe que nem foguete.",
	"No Metrô, quando a luz vermelha piscar, saia do trilho: o trem não freia.",
	"{derrapar} derrapa no skate e rola a pé: por um instante nada te acerta.",
	"{frear} freia. Com curva e embalo, vira powerslide.",
	"No corrimão, espere o corpo pender e dê UM toque pro lado contrário.",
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
var _proximas: Control
var _botao_continuar: Button
var _botao_lista: Button
var _botao_nao: Button
var _dica: Label
var _selo_da_dica: Control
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
	var folha := FolhaDeZine.folha(TAMANHO_FOLHA, float(Corrida.ciclo * 7 + Corrida.indice_fase))
	var tinta := Constantes.COR_PRETO
	var cabecalho := TemaDaInterface.rotulo_marcador("ZINE DO FIM DO MUNDO · Nº %02d · CÓPIA %d" % [Corrida.fases_concluidas + 1, Corrida.ciclo + 1], 13, tinta, 0)
	cabecalho.position = Vector2(36, 18)
	folha.add_child(cabecalho)
	var aviso := TemaDaInterface.rotulo_marcador("leia, copie, passe adiante", 12, tinta.lightened(0.25), 0)
	aviso.position = Vector2(TAMANHO_FOLHA.x - 230, 20)
	folha.add_child(aviso)
	# Título recortado (letras de revista coladas).
	var titulo := FolhaDeZine.titulo_recortado("PAUSADO")
	titulo.position = Vector2(34, 42)
	folha.add_child(titulo)
	var risco := ColorRect.new()
	risco.color = tinta
	risco.position = Vector2(36, 148)
	risco.size = Vector2(TAMANHO_FOLHA.x - 72, 3)
	folha.add_child(risco)

	# Coluna da esquerda: opções em tábuas.
	_opcoes = VBoxContainer.new()
	_opcoes.position = Vector2(44, 150)
	_opcoes.custom_minimum_size = Vector2(390, 0)
	_opcoes.add_theme_constant_override("separation", 1)
	folha.add_child(_opcoes)
	_botao_continuar = _opcao("CONTINUAR", fechar, TemaDaInterface.TipoDeBotao.PRINCIPAL, 25)
	_botao_lista = _opcao("LISTA DE GOLPES", _abrir_controles)
	_opcao("CONFIGURAÇÕES", _abrir_configuracoes)
	_opcao("REINICIAR CORRIDA", _confirmar.bind("Reiniciar a corrida do zero? O progresso desta corrida será perdido.", _reiniciar), TemaDaInterface.TipoDeBotao.PERIGO)
	_opcao("MENU PRINCIPAL", _perguntar_do_menu)
	_opcao("ABANDONAR CORRIDA", _confirmar.bind("Abandonar a corrida? As latinhas ficam, mas as pontes do mapa fecham.", _abandonar), TemaDaInterface.TipoDeBotao.PERIGO)

	# Coluna da direita: relatório da corrida, do alto até a caveira.
	var direita := VBoxContainer.new()
	direita.position = Vector2(470, 170)
	direita.custom_minimum_size = Vector2(420, 0)
	direita.add_theme_constant_override("separation", 10)
	folha.add_child(direita)
	direita.add_child(TemaDaInterface.fita("RELATÓRIO DA CORRIDA", 20, Constantes.COR_PRETO, Constantes.COR_PAPEL))
	_relatorio = VBoxContainer.new()
	_relatorio.add_theme_constant_override("separation", 2)
	direita.add_child(_relatorio)
	# Dica do zine (muda a cada pausa).
	_dica = TemaDaInterface.rotulo_marcador("", 14, tinta, 0)
	_dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dica.custom_minimum_size = Vector2(380, 0)
	_dica.size = Vector2(380, 60)
	_dica.position = Vector2(56, TAMANHO_FOLHA.y - 76)
	_dica.rotation = deg_to_rad(-1.2)
	folha.add_child(_dica)
	var selo_dica := TemaDaInterface.fita("DICA DO ZINE", 13, Constantes.COR_AMARELO, Constantes.COR_PRETO)
	selo_dica.position = Vector2(48, TAMANHO_FOLHA.y - 104)
	selo_dica.rotation = deg_to_rad(-3.0)
	folha.add_child(selo_dica)
	_selo_da_dica = selo_dica
	# Rabisco de caveira no canto (doodle do zine).
	var caveira := TemaDaInterface.icone("skull", 54, Color(0, 0, 0, 0.75))
	caveira.position = Vector2(TAMANHO_FOLHA.x - 96, TAMANHO_FOLHA.y - 86)
	caveira.rotation = deg_to_rad(12.0)
	folha.add_child(caveira)
	return folha


func _opcao(texto: String, acao: Callable, tipo := TemaDaInterface.TipoDeBotao.COMUM, tamanho := 21) -> Button:
	var b := FolhaDeZine.opcao(texto, acao, _opcoes.get_child_count(), tipo, tamanho)
	_opcoes.add_child(b)
	return b


func _preencher_relatorio() -> void:
	if _proximas:
		_proximas.queue_free()
	# No lugar da dica enquanto houver fita para buscar.
	_proximas = BilheteDasFitas.criar(2, 384.0)
	_proximas.position = Vector2(46, 466)
	_proximas.rotation = deg_to_rad(-0.8)
	_folha.add_child(_proximas)
	_dica.visible = not _proximas.visible
	_selo_da_dica.visible = _dica.visible
	for filho in _relatorio.get_children():
		_relatorio.remove_child(filho)
		filho.queue_free()
	var dados := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	var minutos := int(Corrida.tempo_total) / 60
	var linhas := [
		["SKATISTA", dados.nome if dados else Corrida.personagem_id],
		["PARADA", Corrida.nome_da_fase_atual()],
		["METAS", _metas_curtas(Corrida.dados_da_fase().metas_de_pontos)],
		["DIFICULDADE", Corrida.dificuldade().nome],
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
		var chave := TemaDaInterface.rotulo_marcador(String(l[0]), 16, Constantes.COR_PRETO.lightened(0.2), 0)
		chave.custom_minimum_size = Vector2(150, 0)
		linha.add_child(chave)
		var pontilhado := TemaDaInterface.rotulo_marcador("....", 13, Constantes.COR_PRETO.lightened(0.4), 0)
		linha.add_child(pontilhado)
		linha.add_child(TemaDaInterface.rotulo_pixo(String(l[1]).to_upper(), 23, Constantes.COR_PRETO, 0))
		_relatorio.add_child(linha)


## "15 / 40 / 80 MIL" ou "260 / 730 MIL / 3,2 MI": as três metas numa linha que cabe na folha.
static func _metas_curtas(metas: Array) -> String:
	if metas.max() >= 1000000:
		# A unidade só aparece na última meta de cada tamanho.
		var curtas: Array = metas.map(TapumeDaFase.meta_curta)
		for i in curtas.size() - 1:
			var unidade: String = " " + String(curtas[i]).get_slice(" ", 1)
			if String(curtas[i + 1]).ends_with(unidade):
				curtas[i] = String(curtas[i]).trim_suffix(unidade)
		return " / ".join(curtas)
	var redondas := metas.all(func(m: int) -> bool: return m % 1000 == 0)
	return " / ".join(metas.map(func(m: int) -> String: return str(m / 1000) if redondas else FuncoesAuxiliares.formatar_numero(m))) + (" MIL" if redondas else "")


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
	botoes.add_child(TemaDaInterface.botao("SIM", func(): _acao_confirmada.call(), 24, TemaDaInterface.TipoDeBotao.PERIGO))
	_botao_nao = TemaDaInterface.botao("NÃO", _cancelar_confirmacao, 24)
	botoes.add_child(_botao_nao)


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
	_dica.text = TeclaDeSucata.com_teclas(DICAS[_indice_dica])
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


## Depois do chefe a fase já está salva: sair só deixa para trás o que o Sufoco rendeu.
func _perguntar_do_menu() -> void:
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	_confirmar("Sair agora? A fase já é sua: CONTINUAR volta pro mapa. Só o que o Sufoco rendeu fica pra trás." if fase and fase.vencida
		else "Voltar ao menu? Você poderá CONTINUAR do início desta fase.", _ir_ao_menu)


func _confirmar(texto: String, acao: Callable) -> void:
	_texto_confirmacao.text = texto
	_acao_confirmada = acao
	_principal.visible = false
	_confirmacao.visible = true
	_mesa.mostrar_post_it(true)
	_confirmacao.modulate.a = 0.0
	create_tween().tween_property(_confirmacao, "modulate:a", 1.0, 0.15).set_delay(0.18)
	Audio.tocar("folha", -8.0)
	_focar.call_deferred(_botao_nao)


func _cancelar_confirmacao() -> void:
	_confirmacao.visible = false
	_mesa.mostrar_post_it(false)
	_principal.visible = true
	_focar.call_deferred(_botao_continuar)


func _reiniciar() -> void:
	get_tree().paused = false
	var personagem := Corrida.personagem_id
	Corrida.encerrar("abandono")
	Salvamento.salvar()
	Cenas.iniciar_nova_corrida(personagem, Corrida.dificuldade_id)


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
