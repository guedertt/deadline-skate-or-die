class_name HUD
extends Control
## Interface durante o jogo, em estilo zine punk / xerox. Este nó só monta e posiciona os
## componentes (cada um em scripts/interfaces/hud/, ouvindo os eventos reais) e cuida do que é
## transitório (chefes, conquistas, lista de golpes):
## - topo esquerdo: MiniPlaneta (cidade em volta do jogador) + nome da fase + BarraDeTempo;
## - topo central: pontuação, Multiplicador de Rua, meta de estrelas e barras dos chefes;
## - topo direito: PainelDeNivel (nível e XP) e os ContadorPunk de abates e latinhas;
## - centro: PainelDeManobras (manobra, histórico e placar do combo), equilíbrio, HITS a pé;
## - embaixo à esquerda: RetratoDeVida (personagem em 3D que muda de cara + barra de vida);
## - embaixo à direita: RodapeDeAcoes ([TAB] LISTA DE GOLPES, [ESC] ABRIR MENU, [Q] SAIR DO SKATE);
## - CentralDeAvisos (perigo no topo, prêmio à direita, dica no rodapé) e PertoDoSkatista (teclas
##   digitadas e adesivo de manobra ao lado do corpo): o terço central da tela fica livre;
## - avisos de conquista deslizando pela direita; TAB abre a lista de golpes (pausa o jogo).

var planeta: MiniPlaneta
var tempo: BarraDeTempo
var nivel: PainelDeNivel
var abates: ContadorPunk
var latinhas: ContadorPunk
var manobras: PainelDeManobras
var retrato: RetratoDeVida
var rodape: RodapeDeAcoes
var _nome_fase: PanelContainer
var _pontos: Label
var _mult_rua: PanelContainer
var _recorde: Label
var _meta: Label
var _chefes_caixa: VBoxContainer
var _linha_meta: HBoxContainer
var _hits: VBoxContainer
var _hits_numero: Label
var _hits_nome: Label
var avisos: CentralDeAvisos
var perto: PertoDoSkatista
var vez: AdesivoDaManobraDaVez
var _equilibrio: Control
var _equilibrio_valor := 0.0
## Medidor do corrimão: [centro, largura, desequilíbrio, embalo, tipo] (vazio no manual).
var _medidor_grind: Array = []
var _equilibrio_tipo := ""
var _interacao: PanelContainer
var _interacao_texto: Label
var _dica: Label
var _cartao: PanelContainer
var _cartao_coluna: VBoxContainer
var _conquistas: Control
var _viatura: AvisoDeAreaProibida
var _topo: VBoxContainer
var _direita: VBoxContainer
var _guia: Control
var _lista: ListaDeMovimentos
var _dano_tela: ColorRect
var _gerenciador_fase: GerenciadorDeFases
var _barras_chefes: Dictionary = {}
var _tempo_hits := 0.0
var _vida_anterior := -1.0
var _fila_conquistas: Array = []
var _mostrando_conquista := false
var _forca_dano := 0.0
var _espera_meta := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Sempre ativo: a lista de golpes (TAB) pausa o jogo e precisa fechar com o jogo pausado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = TemaDaInterface.tema()
	_montar()
	_conectar()


func _conectar() -> void:
	Eventos.vida_alterada.connect(_ao_alterar_vida)
	Eventos.xp_alterada.connect(nivel.definir_xp)
	Eventos.subiu_de_nivel.connect(nivel.subir)
	Eventos.pontuacao_alterada.connect(_ao_alterar_pontuacao)
	Eventos.latinhas_alterados.connect(latinhas.definir)
	Eventos.abates_alterados.connect(abates.definir)
	Eventos.fase_iniciada.connect(_ao_iniciar_fase)
	Eventos.chefe_surgiu.connect(_ao_surgir_chefe)
	Eventos.equilibrio_alterado.connect(_ao_alterar_equilibrio)
	Eventos.medidor_de_grind.connect(func(centro, largura, deseq, embalo, tipo):
		_medidor_grind = [centro, largura, deseq, embalo, tipo])
	Eventos.interacao_disponivel.connect(_ao_interacao)
	Eventos.melhoria_escolhida.connect(_ao_escolher_melhoria)
	Eventos.golpe_executado.connect(_ao_golpe)
	Eventos.conquista_obtida.connect(_ao_obter_conquista)
	Eventos.area_proibida.connect(func(ativo: bool, _r: float): avisos.perigo_ocupado = ativo)
	rodape.lista_pedida.connect(alternar_lista)


# --- Montagem -----------------------------------------------------------------------------------
func _montar() -> void:
	_dano_tela = ColorRect.new()
	_dano_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dano_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sombreador := Shader.new()
	sombreador.code = """shader_type canvas_item;
uniform float forca = 0.0;
void fragment() {
	vec2 d = (UV - vec2(0.5)) * vec2(1.6, 1.0);
	float borda = smoothstep(0.35, 0.95, length(d));
	COLOR = vec4(0.9, 0.08, 0.06, borda * forca);
}"""
	var material := ShaderMaterial.new()
	material.shader = sombreador
	_dano_tela.material = material
	add_child(_dano_tela)
	_montar_canto_esquerdo()
	_montar_topo()
	_montar_canto_direito()
	_montar_centro()
	_montar_baixo()
	_montar_cartao()
	var tutorial := CartaoDoTutorial.new()
	add_child(tutorial)
	_viatura = AvisoDeAreaProibida.new()
	_viatura.lugar = _lugar_no_topo()
	add_child(_viatura)
	perto = PertoDoSkatista.new()
	perto.name = "PertoDoSkatista"
	perto.tutorial = tutorial
	add_child(perto)
	avisos = CentralDeAvisos.new()
	avisos.name = "CentralDeAvisos"
	avisos.lugar_do_perigo = _lugar_no_topo()
	avisos.lugar_do_perigo.name = "LugarDoPerigo"
	_direita.add_child(TemaDaInterface.espacador(10))
	avisos.lugar_do_premio = _lugar_na_direita(46.0)
	avisos.lugar_do_premio.name = "LugarDoPremio"
	avisos.rotulo_da_dica = _dica
	avisos.perto_do_skatista = perto
	avisos.painel_de_manobras = manobras
	add_child(avisos)
	_conquistas = _lugar_na_direita(112.0)
	_conquistas.name = "Conquistas"
	_montar_lista()


## Espaço reservado na coluna do topo, abaixo dos pontos e das barras de chefe (largura fixa).
func _lugar_no_topo() -> Control:
	var lugar := Control.new()
	lugar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_topo.add_child(lugar)
	lugar.size.x = _topo.size.x
	return lugar


func _lugar_na_direita(altura: float) -> Control:
	var lugar := Control.new()
	lugar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lugar.custom_minimum_size = Vector2(0, altura)
	_direita.add_child(lugar)
	return lugar


func _montar_canto_esquerdo() -> void:
	planeta = MiniPlaneta.new()
	planeta.name = "MiniPlaneta"
	planeta.custom_minimum_size = Vector2(196, 196)
	planeta.position = Vector2(18, 12)
	planeta.size = Vector2(196, 196)
	add_child(planeta)
	_nome_fase = TemaDaInterface.fita("", 15, Constantes.COR_PAPEL)
	_nome_fase.position = Vector2(26, 196)
	_nome_fase.rotation = deg_to_rad(-3.0)
	add_child(_nome_fase)
	tempo = BarraDeTempo.new()
	tempo.name = "BarraDeTempo"
	tempo.position = Vector2(20, 222)
	tempo.size = Vector2(236, 56)
	add_child(tempo)


func _montar_topo() -> void:
	var topo := VBoxContainer.new()
	_topo = topo
	topo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	TemaDaInterface.posicionar_no_centro(topo, Vector2(-270, 6), Vector2(540, 0))
	topo.add_theme_constant_override("separation", 0)
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(topo)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 10)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.add_child(linha)
	var fita := TemaDaInterface.fita("PONTOS", 14)
	fita.rotation = deg_to_rad(-4.0)
	fita.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(fita)
	_pontos = TemaDaInterface.rotulo_xerox("0", 40, Constantes.COR_PAPEL, 4)
	linha.add_child(_pontos)
	_mult_rua = TemaDaInterface.fita("RUA ×1,0", 15, Constantes.COR_VERMELHO, Constantes.COR_PAPEL, 0.1)
	_mult_rua.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mult_rua.rotation = deg_to_rad(3.0)
	linha.add_child(_mult_rua)
	_linha_meta = HBoxContainer.new()
	var linha_meta := _linha_meta
	linha_meta.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_meta.add_theme_constant_override("separation", 14)
	linha_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.add_child(linha_meta)
	_meta = TemaDaInterface.rotulo("", 17, Constantes.COR_PAPEL, true, 5)
	linha_meta.add_child(_meta)
	_recorde = TemaDaInterface.rotulo("RECORDE %s" % FuncoesAuxiliares.formatar_numero(Salvamento.melhor_pontuacao()), 15,
		Constantes.COR_TEXTO_SECUNDARIO, false, 4)
	_recorde.visible = Salvamento.melhor_pontuacao() > 0
	linha_meta.add_child(_recorde)
	_chefes_caixa = VBoxContainer.new()
	_chefes_caixa.add_theme_constant_override("separation", 4)
	_chefes_caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.add_child(_chefes_caixa)


func _montar_canto_direito() -> void:
	var direita := VBoxContainer.new()
	_direita = direita
	direita.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	TemaDaInterface.posicionar_no_centro(direita, Vector2(-330, 8), Vector2(310, 0))
	direita.add_theme_constant_override("separation", 2)
	direita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(direita)
	nivel = PainelDeNivel.new()
	nivel.name = "PainelDeNivel"
	direita.add_child(nivel)
	direita.add_child(TemaDaInterface.espacador(2))
	abates = ContadorPunk.criar("ABATES", "ABATE", "ABATES", IconesDoHUD.caveira_3d(50), Constantes.COR_VERMELHO, Corrida.abates)
	abates.name = "Abates"
	direita.add_child(abates)
	latinhas = ContadorPunk.criar("LATINHAS", "LATINHA", "LATINHAS", IconesDoHUD.latinha(46), Constantes.COR_VERDE_ACIDO,
		Corrida.latinhas_coletadas)
	latinhas.name = "Latinhas"
	direita.add_child(latinhas)
	vez = AdesivoDaManobraDaVez.new()
	direita.add_child(vez)


func _montar_centro() -> void:
	manobras = PainelDeManobras.new()
	manobras.name = "PainelDeManobras"
	add_child(manobras)

	# Contador de HITS da luta a pé (lateral esquerda, como nos jogos de luta).
	_hits = VBoxContainer.new()
	_hits.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	TemaDaInterface.posicionar_no_centro(_hits, Vector2(34, -60), Vector2(300, 0))
	_hits.add_theme_constant_override("separation", -6)
	_hits.modulate.a = 0.0
	_hits.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hits)
	var linha_hits := HBoxContainer.new()
	linha_hits.add_theme_constant_override("separation", 8)
	_hits.add_child(linha_hits)
	_hits_numero = TemaDaInterface.rotulo_xerox("1", 78, Constantes.COR_VERMELHO, 6)
	linha_hits.add_child(_hits_numero)
	var palavra_hits := TemaDaInterface.rotulo_pixo("HITS", 36, Constantes.COR_PAPEL, 8)
	palavra_hits.name = "PalavraHits"
	palavra_hits.size_flags_vertical = Control.SIZE_SHRINK_END
	linha_hits.add_child(palavra_hits)
	_hits_nome = TemaDaInterface.rotulo_pixo("", 28, Constantes.COR_PAPEL, 8)
	_hits.add_child(_hits_nome)

	# Equilíbrio (grind/manual), acima da cabeça do skatista.
	_equilibrio = Control.new()
	_equilibrio.set_anchors_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(_equilibrio, Vector2(-170, -130), Vector2(340, 50))
	_equilibrio.visible = false
	_equilibrio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_equilibrio.draw.connect(_desenhar_equilibrio)
	add_child(_equilibrio)

func _montar_baixo() -> void:
	retrato = RetratoDeVida.new()
	retrato.name = "RetratoDeVida"
	retrato.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	TemaDaInterface.posicionar_no_centro(retrato, Vector2(20, -160), Vector2(470, 146))
	add_child(retrato)
	rodape = RodapeDeAcoes.new()
	rodape.name = "RodapeDeAcoes"
	rodape.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	TemaDaInterface.posicionar_no_centro(rodape, Vector2(-440, -46), Vector2(424, 34))
	add_child(rodape)
	_dica = TemaDaInterface.rotulo("", 16, Constantes.COR_PAPEL, false, 5)
	_dica.name = "Dica"
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dica.clip_text = true
	_dica.modulate.a = 0.0
	_dica.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	TemaDaInterface.posicionar_no_centro(_dica, Vector2(-440, -76), Vector2(424, 24))
	add_child(_dica)

	_interacao = PanelContainer.new()
	_interacao.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(Constantes.COR_PAPEL, Constantes.COR_PRETO, 4, 5))
	_interacao.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	TemaDaInterface.posicionar_no_centro(_interacao, Vector2(-140, -60), Vector2(280, 0))
	_interacao.visible = false
	_interacao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interacao.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_interacao)
	_interacao_texto = TemaDaInterface.rotulo("", 19, Constantes.COR_PRETO, true, 0)
	_interacao_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interacao.add_child(_interacao_texto)


func _montar_cartao() -> void:
	_cartao = PanelContainer.new()
	_cartao.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_cartao.set_anchors_preset(Control.PRESET_CENTER_TOP)
	TemaDaInterface.posicionar_no_centro(_cartao, Vector2(-270, 74), Vector2(540, 0))
	_cartao.visible = false
	_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cartao)
	_cartao_coluna = VBoxContainer.new()
	_cartao_coluna.add_theme_constant_override("separation", 4)
	_cartao.add_child(_cartao_coluna)


func _montar_lista() -> void:
	_guia = Control.new()
	_guia.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_guia.visible = false
	add_child(_guia)
	_guia.add_child(TemaDaInterface.fundo_pixo(0.9, 31))


# --- Lista de golpes (TAB) --------------------------------------------------------------------------
func alternar_lista() -> void:
	if _guia.visible:
		_fechar_lista()
	elif not get_tree().paused:
		_abrir_lista()


func _abrir_lista() -> void:
	var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if _lista:
		_lista.queue_free()
	_lista = ListaDeMovimentos.new()
	_lista.categoria_inicial = "aereas" if jogador and jogador.no_skate else "pe"
	_lista.voltar_pedido.connect(_fechar_lista)
	_guia.add_child(_lista)
	_guia.visible = true
	get_tree().paused = true
	Eventos.pausa_alterada.emit(true)
	Audio.tocar("selecionar", -4.0)
	_lista.focar.call_deferred()


func _fechar_lista() -> void:
	_guia.visible = false
	if _lista:
		_lista.queue_free()
		_lista = null
	get_tree().paused = false
	Eventos.pausa_alterada.emit(false)


func _input(evento: InputEvent) -> void:
	if not _guia.visible:
		return
	if evento.is_action_pressed("lista_de_golpes") or evento.is_action_pressed("pausar") or evento.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_fechar_lista()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("lista_de_golpes"):
		# No controle, o mesmo botão pula o tutorial: enquanto ele está na tela, vale para ele.
		if evento is InputEventJoypadButton and _gerenciador_fase and _gerenciador_fase.tutorial and _gerenciador_fase.tutorial.ativo:
			return
		alternar_lista()


# --- Atualização por quadro --------------------------------------------------------------------
func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_espera_meta -= delta
	if _espera_meta <= 0.0:
		_espera_meta = 0.25
		_atualizar_meta()
	if _tempo_hits > 0.0:
		_tempo_hits -= delta
		_hits.modulate.a = clampf(_tempo_hits / 0.4, 0.0, 1.0)
		_hits_numero.pivot_offset = _hits_numero.size * 0.5
		_hits_numero.scale = _hits_numero.scale.lerp(Vector2.ONE, 1.0 - exp(-16.0 * delta))
	if _forca_dano > 0.0:
		_forca_dano = move_toward(_forca_dano, 0.0, delta * 0.9)
		(_dano_tela.material as ShaderMaterial).set_shader_parameter("forca", _forca_dano)


## Meta de estrelas da fase: quanto falta para a próxima (pontos feitos nesta fase).
func _atualizar_meta() -> void:
	if _gerenciador_fase == null:
		_gerenciador_fase = get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	if _gerenciador_fase == null or _gerenciador_fase.fase == null:
		return
	var g := _gerenciador_fase
	if g.bonus:
		_meta.text = "BÔNUS · " + g.bonus.texto_da_meta()
		return
	var meta := SistemaDeEstrelas.proxima_meta(g.fase, Corrida.pontuacao - g.pontos_no_inicio)
	if int(meta["estrelas"]) > 0:
		_meta.text = "%s  FALTAM %s" % [TemaDaInterface.estrelas_texto(meta["estrelas"]), FuncoesAuxiliares.formatar_numero(meta["faltam"])]
	else:
		_meta.text = "★★★  FASE GABARITADA"


# --- Reações a eventos --------------------------------------------------------------------------
func _ao_alterar_vida(atual: float, maxima: float) -> void:
	if _vida_anterior >= 0.0 and atual < _vida_anterior - 0.5:
		_forca_dano = clampf(0.35 + (_vida_anterior - atual) / maxima * 2.0, 0.35, 0.9)
	_vida_anterior = atual


func _ao_alterar_pontuacao(pontos: int, multiplicador: float) -> void:
	_pontos.text = FuncoesAuxiliares.formatar_numero(pontos)
	(_mult_rua.get_node("Texto") as Label).text = "RUA ×%s" % PainelDeManobras.numero_com_virgula(multiplicador)
	if pontos > Salvamento.melhor_pontuacao() and Salvamento.melhor_pontuacao() > 0:
		_recorde.text = "NOVO RECORDE!"
		_recorde.add_theme_color_override("font_color", Constantes.COR_VERDE_ACIDO)


func _ao_interacao(texto: String) -> void:
	_interacao_texto.text = texto
	_interacao.visible = texto != ""


func _ao_escolher_melhoria(melhoria: DadosDaMelhoria, nivel_melhoria: int) -> void:
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, melhoria.nome.to_upper(), {"melhoria": melhoria, "nivel": nivel_melhoria})


func _ao_iniciar_fase(fase: DadosDaFase) -> void:
	(_nome_fase.get_node("Texto") as Label).text = Corrida.nome_da_fase_atual().to_upper()
	_mostrar_cartao("PISTA BÔNUS" if Corrida.em_bonus() else fase.subtitulo.to_upper(), Corrida.nome_da_fase_atual())


## Nome do lugar na entrada da fase: no alto, para o meio da tela ficar livre.
func _mostrar_cartao(subtitulo: String, nome: String) -> void:
	for filho in _cartao_coluna.get_children():
		filho.queue_free()
	var s := TemaDaInterface.rotulo_marcador(subtitulo, 18, Constantes.COR_VERDE_ACIDO, 5)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cartao_coluna.add_child(s)
	var t := TemaDaInterface.titulo_pixo(nome, 54 if nome.length() < 16 else 42, Constantes.COR_PAPEL)
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_cartao_coluna.add_child(t)
	_cartao.visible = true
	_cartao.modulate.a = 0.0
	_cartao.pivot_offset = Vector2(270, 50)
	_cartao.scale = Vector2(1.15, 1.15)
	var tween := create_tween()
	tween.tween_property(_cartao, "modulate:a", 1.0, 0.3)
	tween.parallel().tween_property(_cartao, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(2.4)
	tween.tween_property(_cartao, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func(): _cartao.visible = false)


func _ao_surgir_chefe(chefe: Node, dados: DadosDoChefe) -> void:
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 0)
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var titulo := TemaDaInterface.rotulo_pixo("%s — %s" % [dados.nome, dados.titulo], 16 if dados.eh_mini else 20,
		Constantes.COR_PAPEL if dados.eh_mini else Constantes.COR_VERMELHO, 5)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(titulo)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 6)
	caixa.add_child(linha)
	linha.add_child(IconesDoHUD.caveira(24 if dados.eh_mini else 30))
	var barra := BarraSpray.criar(Constantes.COR_CONCRETO_CLARO if dados.eh_mini else Constantes.COR_VERMELHO,
		Vector2(340 if dados.eh_mini else 420, 12 if dados.eh_mini else 22), 0 if dados.eh_mini else 8, 10.0)
	barra.escorridos = false
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(barra)
	_cartao.visible = false
	_chefes_caixa.add_child(caixa)
	_barras_chefes[chefe] = caixa
	# Na luta com chefe a meta de pontos dá lugar às barras (o topo não invade o meio da tela).
	_linha_meta.visible = false
	if chefe.has_signal("vida_alterada"):
		chefe.vida_alterada.connect(func(atual, maxima): barra.definir(atual, maxima))
	chefe.tree_exiting.connect(func():
		_barras_chefes.erase(chefe)
		_linha_meta.visible = _barras_chefes.is_empty()
		caixa.queue_free()
	)
	if chefe.has_signal("derrotado"):
		chefe.derrotado.connect(func(_c): titulo.text = "%s — DERROTADO" % dados.nome.to_upper())


func _ao_golpe(golpe: DadosDoGolpe, _acertos: int, sequencia: int) -> void:
	_hits_numero.text = str(sequencia)
	(_hits.find_child("PalavraHits", true, false) as Label).text = "HIT" if sequencia == 1 else "HITS"
	_hits_nome.text = golpe.nome.to_upper()
	_hits_nome.add_theme_color_override("font_color", Constantes.COR_VERDE_ACIDO if golpe.classe >= 3 else Constantes.COR_PAPEL)
	_hits.modulate.a = 1.0
	_hits_numero.pivot_offset = _hits_numero.size * 0.5
	_hits_numero.scale = Vector2.ONE * (1.4 + minf(sequencia, 10) * 0.04)
	_hits_numero.rotation = deg_to_rad(randf_range(-5.0, 5.0))
	_tempo_hits = 1.6


func _ao_alterar_equilibrio(valor: float, ativo: bool, tipo: String) -> void:
	_equilibrio.visible = ativo
	if not ativo:
		_medidor_grind = []
		return
	_equilibrio_valor = clampf(valor, -1.0, 1.0)
	_equilibrio_tipo = tipo
	_equilibrio.queue_redraw()


func _desenhar_equilibrio() -> void:
	var largura := 340.0
	var y := 22.0
	var altura := 16.0
	var inclinado := func(x0: float, x1: float, y0: float, y1: float) -> PackedVector2Array:
		return PackedVector2Array([Vector2(x0 + 6, y0), Vector2(x1 + 6, y0), Vector2(x1, y1), Vector2(x0, y1)])
	_equilibrio.draw_colored_polygon(inclinado.call(-3, largura + 3, y - 3, y + altura + 3), Constantes.COR_PRETO)
	_equilibrio.draw_colored_polygon(inclinado.call(0, largura, y, y + altura), Constantes.COR_VERMELHO)
	var grind := _equilibrio_tipo == "grind" and _medidor_grind.size() == 5
	if grind:
		# Zona verde do corrimão (encolhe ou passeia) e, embaixo, o desequilíbrio que derruba.
		var centro: float = _medidor_grind[0]
		var meia: float = _medidor_grind[1]
		var x0 := largura * 0.5 + clampf(centro - meia, -1.0, 1.0) * largura * 0.5
		var x1 := largura * 0.5 + clampf(centro + meia, -1.0, 1.0) * largura * 0.5
		_equilibrio.draw_colored_polygon(inclinado.call(x0, x1, y, y + altura), Constantes.COR_VERDE_ACIDO)
		var deseq: float = clampf(_medidor_grind[2], 0.0, 1.0)
		var yb := y + altura + 7.0
		_equilibrio.draw_rect(Rect2(-2, yb - 2, largura + 4, 10), Constantes.COR_PRETO)
		if deseq > 0.0:
			var cor_d := Constantes.COR_AMARELO.lerp(Constantes.COR_VERMELHO, deseq)
			if deseq > 0.7 and int(Time.get_ticks_msec() / 90) % 2 == 0:
				cor_d = Constantes.COR_PAPEL
			_equilibrio.draw_rect(Rect2(0, yb, largura * deseq, 6), cor_d)
		if int(_medidor_grind[4]) == Trilho.TipoDeTrilho.ENFERRUJADO:
			var embalo: float = clampf(_medidor_grind[3], 0.0, 1.0)
			var ye := yb + 10.0
			_equilibrio.draw_rect(Rect2(-2, ye - 2, largura + 4, 10), Constantes.COR_PRETO)
			_equilibrio.draw_rect(Rect2(0, ye, largura * embalo, 6), Trilho.COR_FERRUGEM.lightened(0.25))
	else:
		_equilibrio.draw_colored_polygon(inclinado.call(largura * 0.22, largura * 0.78, y, y + altura), Constantes.COR_CONCRETO_CLARO)
		_equilibrio.draw_colored_polygon(inclinado.call(largura * 0.35, largura * 0.65, y, y + altura), Constantes.COR_VERDE_ACIDO)
	var x := largura * 0.5 + _equilibrio_valor * largura * 0.5
	_equilibrio.draw_rect(Rect2(x - 5, y - 9, 10, altura + 18), Constantes.COR_PRETO)
	_equilibrio.draw_rect(Rect2(x - 2.5, y - 6.5, 5, altura + 13), Constantes.COR_PAPEL)


# --- Conquistas ------------------------------------------------------------------------------------
func _ao_obter_conquista(conquista: DadosDaConquista) -> void:
	_fila_conquistas.append(conquista)
	if not _mostrando_conquista:
		_proxima_conquista()


static func texto_das_recompensas(conquista: DadosDaConquista) -> String:
	var partes: PackedStringArray = []
	for r in conquista.recompensas:
		var tipo := r.get_slice(":", 0)
		var id := StringName(r.get_slice(":", 1))
		match tipo:
			"manobra":
				var m := BancoDeDados.manobra(id)
				partes.append(m.nome if m else String(id))
			"golpe":
				var g := BancoDeDados.golpe(id)
				partes.append(g.nome if g else String(id))
			"personagem":
				partes.append("personagem " + BancoDeDados.personagem(id).nome.to_upper())
			"latinhas":
				partes.append("+%s latinhas" % String(id))
	return ", ".join(partes)


func _proxima_conquista() -> void:
	if _fila_conquistas.is_empty():
		_mostrando_conquista = false
		return
	_mostrando_conquista = true
	var conquista: DadosDaConquista = _fila_conquistas.pop_front()
	var cartao := PanelContainer.new()
	cartao.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(Constantes.COR_PAPEL, Constantes.COR_PRETO, 5, 7, 0.08, 14))
	cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	cartao.add_child(linha)
	linha.add_child(TemaDaInterface.icone_de_conquista(conquista, 52))
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 0)
	linha.add_child(coluna)
	coluna.add_child(TemaDaInterface.rotulo_pixo("CONQUISTA!", 16, Constantes.COR_VERMELHO, 5))
	coluna.add_child(TemaDaInterface.rotulo(conquista.nome.to_upper(), 21, Constantes.COR_PRETO, true, 0))
	var recompensa := TemaDaInterface.rotulo("LIBEROU: " + HUD.texto_das_recompensas(conquista), 13, Constantes.COR_PRETO, false, 0)
	recompensa.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recompensa.custom_minimum_size = Vector2(210, 0)
	recompensa.max_lines_visible = 2
	recompensa.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	coluna.add_child(recompensa)
	_conquistas.add_child(cartao)
	Audio.tocar("estrela", -2.0)
	cartao.modulate.a = 0.0
	cartao.position.x = 330.0
	var tween := cartao.create_tween()
	tween.tween_property(cartao, "modulate:a", 1.0, 0.2)
	tween.parallel().tween_property(cartao, "position:x", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(3.6)
	tween.tween_property(cartao, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func():
		cartao.queue_free()
		_proxima_conquista()
	)
