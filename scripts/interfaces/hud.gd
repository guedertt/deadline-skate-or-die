class_name HUD
extends Control
## Interface durante o jogo, em estilo zine punk / xerox. Este nó só monta e posiciona os
## componentes (cada um em scripts/interfaces/hud/, ouvindo os eventos reais) e cuida do que é
## transitório (mensagens, chefes, conquistas, lista de golpes):
## - topo esquerdo: MiniPlaneta (cidade em volta do jogador) + nome da fase + BarraDeTempo;
## - topo central: pontuação, Multiplicador de Rua, meta de estrelas e barras dos chefes;
## - topo direito: PainelDeNivel (nível e XP) e os ContadorPunk de abates e latinhas;
## - centro: PainelDeManobras (manobra, histórico e placar do combo), equilíbrio, HITS a pé;
## - embaixo à esquerda: RetratoDeVida (personagem em 3D que muda de cara + barra de vida);
## - embaixo à direita: RodapeDeAcoes ([TAB] LISTA DE GOLPES, [ESC] ABRIR MENU, [Q] SAIR DO SKATE);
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
var _hits: VBoxContainer
var _hits_numero: Label
var _hits_nome: Label
var _sequencia: HBoxContainer
var _equilibrio: Control
var _equilibrio_valor := 0.0
## Medidor do corrimão: [centro, largura, desequilíbrio, embalo, tipo] (vazio no manual).
var _medidor_grind: Array = []
var _equilibrio_tipo := ""
var _equilibrio_titulo: Label
var _interacao: PanelContainer
var _interacao_texto: Label
var _mensagens: VBoxContainer
var _cartao: PanelContainer
var _cartao_coluna: VBoxContainer
var _conquistas: Control
var _guia: Control
var _lista: ListaDeMovimentos
var _dano_tela: ColorRect
var _gerenciador_fase: GerenciadorDeFases
var _barras_chefes: Dictionary = {}
var _tempo_sequencia := 0.0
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
	Eventos.sequencia_digitada.connect(_ao_digitar)
	Eventos.equilibrio_alterado.connect(_ao_alterar_equilibrio)
	Eventos.medidor_de_grind.connect(func(centro, largura, deseq, embalo, tipo):
		_medidor_grind = [centro, largura, deseq, embalo, tipo])
	Eventos.interacao_disponivel.connect(_ao_interacao)
	Eventos.mensagem.connect(mostrar_mensagem)
	Eventos.melhoria_escolhida.connect(_ao_escolher_melhoria)
	Eventos.golpe_executado.connect(_ao_golpe)
	Eventos.conquista_obtida.connect(_ao_obter_conquista)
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
	add_child(CartaoDoTutorial.new())
	add_child(AvisoDeAreaProibida.new())
	_conquistas = Control.new()
	_conquistas.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	TemaDaInterface.posicionar_no_centro(_conquistas, Vector2(-430, -40), Vector2(410, 0))
	_conquistas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_conquistas)
	_montar_lista()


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
	var linha_meta := HBoxContainer.new()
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
	direita.add_child(AdesivoDaManobraDaVez.new())


func _montar_centro() -> void:
	manobras = PainelDeManobras.new()
	manobras.name = "PainelDeManobras"
	add_child(manobras)

	# Contador de HITS da luta a pé (lateral esquerda, como nos jogos de luta).
	_hits = VBoxContainer.new()
	_hits.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	TemaDaInterface.posicionar_no_centro(_hits, Vector2(34, -60), Vector2(420, 0))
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
	TemaDaInterface.posicionar_no_centro(_equilibrio, Vector2(-170, -118), Vector2(340, 66))
	_equilibrio.visible = false
	_equilibrio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_equilibrio.draw.connect(_desenhar_equilibrio)
	add_child(_equilibrio)
	_equilibrio_titulo = TemaDaInterface.rotulo_pixo("EQUILÍBRIO", 18, Constantes.COR_PAPEL, 6)
	_equilibrio_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_equilibrio_titulo.size = Vector2(340, 20)
	_equilibrio_titulo.position = Vector2(0, -6)
	_equilibrio.add_child(_equilibrio_titulo)

	# Sequência digitada (setas/botões da manobra): meio da altura, à direita, logo abaixo do
	# contador de latinhas (fora do caminho do skatista no centro da tela).
	_sequencia = HBoxContainer.new()
	_sequencia.name = "SequenciaDigitada"
	_sequencia.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	TemaDaInterface.posicionar_no_centro(_sequencia, Vector2(-430, -128), Vector2(400, 44))
	_sequencia.alignment = BoxContainer.ALIGNMENT_END
	_sequencia.add_theme_constant_override("separation", 4)
	_sequencia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sequencia)

	# Mensagens rápidas.
	_mensagens = VBoxContainer.new()
	_mensagens.anchor_right = 1.0
	_mensagens.anchor_top = 0.5
	_mensagens.anchor_bottom = 0.5
	_mensagens.offset_top = -170
	_mensagens.offset_bottom = -60
	_mensagens.alignment = BoxContainer.ALIGNMENT_END
	_mensagens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_mensagens)


func _montar_baixo() -> void:
	retrato = RetratoDeVida.new()
	retrato.name = "RetratoDeVida"
	retrato.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	TemaDaInterface.posicionar_no_centro(retrato, Vector2(20, -160), Vector2(470, 146))
	add_child(retrato)
	rodape = RodapeDeAcoes.new()
	rodape.name = "RodapeDeAcoes"
	rodape.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	TemaDaInterface.posicionar_no_centro(rodape, Vector2(-720, -50), Vector2(700, 36))
	add_child(rodape)

	_interacao = PanelContainer.new()
	_interacao.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(Constantes.COR_PAPEL, Constantes.COR_PRETO, 4, 5))
	_interacao.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	TemaDaInterface.posicionar_no_centro(_interacao, Vector2(-260, -104), Vector2(520, 0))
	_interacao.visible = false
	_interacao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_interacao)
	_interacao_texto = TemaDaInterface.rotulo("", 24, Constantes.COR_PRETO, true, 0)
	_interacao_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interacao.add_child(_interacao_texto)


func _montar_cartao() -> void:
	_cartao = TemaDaInterface.painel(Color(0.06, 0.06, 0.06, 0.86), Constantes.COR_PRETO)
	_cartao.set_anchors_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(_cartao, Vector2(-480, -150), Vector2(960, 0))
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
	if _tempo_sequencia > 0.0:
		_tempo_sequencia -= delta
		_sequencia.modulate.a = clampf(_tempo_sequencia / 0.5, 0.0, 1.0)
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
	var cor := TelaDeMelhorias.cor_da_categoria(melhoria)
	var adesivo := PanelContainer.new()
	adesivo.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(cor, Constantes.COR_PRETO, 4, 6, 0.1, 12))
	adesivo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	adesivo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	adesivo.add_child(linha)
	linha.add_child(TemaDaInterface.icone_de_melhoria(melhoria, 48))
	linha.add_child(TemaDaInterface.rotulo_pixo(melhoria.nome, 28, Constantes.COR_PRETO, 0))
	if nivel_melhoria > 1:
		linha.add_child(TemaDaInterface.selo("NV %d" % nivel_melhoria, Constantes.COR_PAPEL, 18))
	_mensagens.add_child(adesivo)
	adesivo.pivot_offset = Vector2(150, 30)
	adesivo.scale = Vector2(0.3, 0.3)
	adesivo.rotation = deg_to_rad(-4.0)
	var tween := adesivo.create_tween()
	tween.tween_property(adesivo, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.6)
	tween.tween_property(adesivo, "modulate:a", 0.0, 0.4)
	tween.tween_callback(adesivo.queue_free)


func _ao_iniciar_fase(fase: DadosDaFase) -> void:
	(_nome_fase.get_node("Texto") as Label).text = Corrida.nome_da_fase_atual().to_upper()
	if Corrida.em_bonus():
		_mostrar_cartao("PISTA BÔNUS", Corrida.nome_da_fase_atual(), MapaDaCorrida.descricao(Corrida.bonus_atual),
			"prêmio: latinhas + 1 melhoria", Constantes.COR_CIANO, 3.2)
		return
	_mostrar_cartao(fase.subtitulo.to_upper(), Corrida.nome_da_fase_atual(), fase.descricao, SistemaDeEstrelas.texto_das_metas(fase),
		Constantes.COR_PAPEL, 3.2)


func _mostrar_cartao(subtitulo: String, nome: String, descricao: String, rodape_texto: String, cor: Color, duracao: float) -> void:
	for filho in _cartao_coluna.get_children():
		filho.queue_free()
	var s := TemaDaInterface.rotulo_marcador(subtitulo, 22, Constantes.COR_VERDE_ACIDO if cor != Constantes.COR_VERMELHO else Constantes.COR_PAPEL, 5)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cartao_coluna.add_child(s)
	var t := TemaDaInterface.titulo_pixo(nome, 70 if nome.length() < 16 else 52, cor)
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_cartao_coluna.add_child(t)
	var d := TemaDaInterface.rotulo(descricao, 19, Constantes.COR_TEXTO, false, 4)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cartao_coluna.add_child(d)
	if rodape_texto != "":
		var r := TemaDaInterface.rotulo(rodape_texto, 18, Constantes.COR_VERDE_ACIDO, true, 5)
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_cartao_coluna.add_child(r)
	_cartao.visible = true
	_cartao.modulate.a = 0.0
	_cartao.pivot_offset = Vector2(480, 100)
	_cartao.scale = Vector2(1.15, 1.15)
	var tween := create_tween()
	tween.tween_property(_cartao, "modulate:a", 1.0, 0.35)
	tween.parallel().tween_property(_cartao, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(duracao)
	tween.tween_property(_cartao, "modulate:a", 0.0, 0.6)
	tween.tween_callback(func(): _cartao.visible = false)


func _ao_surgir_chefe(chefe: Node, dados: DadosDoChefe) -> void:
	if not dados.eh_mini:
		_mostrar_cartao(dados.titulo.to_upper(), dados.nome, dados.descricao, "", Constantes.COR_VERMELHO, 2.4)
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
		Vector2(380 if dados.eh_mini else 480, 12 if dados.eh_mini else 22), 0 if dados.eh_mini else 8, 10.0)
	barra.escorridos = false
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(barra)
	_chefes_caixa.add_child(caixa)
	_barras_chefes[chefe] = caixa
	if chefe.has_signal("vida_alterada"):
		chefe.vida_alterada.connect(func(atual, maxima): barra.definir(atual, maxima))
	chefe.tree_exiting.connect(func():
		_barras_chefes.erase(chefe)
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


func _ao_digitar(tokens: PackedStringArray) -> void:
	for filho in _sequencia.get_children():
		filho.queue_free()
	for token in tokens:
		_sequencia.add_child(TemaDaInterface.icone_do_token(token, 40))
	_tempo_sequencia = 1.4
	_sequencia.modulate.a = 1.0


func _ao_alterar_equilibrio(valor: float, ativo: bool, tipo: String) -> void:
	_equilibrio.visible = ativo
	if not ativo:
		_medidor_grind = []
		return
	_equilibrio_valor = clampf(valor, -1.0, 1.0)
	_equilibrio_tipo = tipo
	var titulo := "EQUILÍBRIO  %s" % ("← →" if tipo == "grind" else "↑ ↓")
	if tipo == "grind" and _medidor_grind.size() == 5:
		match int(_medidor_grind[4]):
			Trilho.TipoDeTrilho.ENFERRUJADO:
				titulo = "ENFERRUJADO · MARTELE %s" % TeclaDeSucata.nome_da_tecla("manobra_grind")
			Trilho.TipoDeTrilho.TORTO:
				titulo = "TORTO · SIGA O VERDE  ← →"
	_equilibrio_titulo.text = titulo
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


func mostrar_mensagem(texto: String, cor: Color = Constantes.COR_TEXTO, duracao: float = 2.0) -> void:
	var rotulo := TemaDaInterface.rotulo_pixo(texto, 30, cor, 8)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mensagens.add_child(rotulo)
	while _mensagens.get_child_count() > 4:
		var velho := _mensagens.get_child(0)
		_mensagens.remove_child(velho)
		velho.queue_free()
	var tween := rotulo.create_tween()
	tween.tween_interval(duracao)
	tween.tween_property(rotulo, "modulate:a", 0.0, 0.5)
	tween.tween_callback(rotulo.queue_free)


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
	linha.add_child(TemaDaInterface.icone_de_conquista(conquista, 64))
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 0)
	linha.add_child(coluna)
	coluna.add_child(TemaDaInterface.rotulo_pixo("CONQUISTA!", 20, Constantes.COR_VERMELHO, 5))
	coluna.add_child(TemaDaInterface.rotulo(conquista.nome.to_upper(), 26, Constantes.COR_PRETO, true, 0))
	var recompensa := TemaDaInterface.rotulo("LIBEROU: " + HUD.texto_das_recompensas(conquista), 15, Constantes.COR_PRETO, false, 0)
	recompensa.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recompensa.custom_minimum_size = Vector2(300, 0)
	coluna.add_child(recompensa)
	_conquistas.add_child(cartao)
	Audio.tocar("estrela", -2.0)
	cartao.modulate.a = 0.0
	cartao.position.x = 300.0
	var tween := cartao.create_tween()
	tween.tween_property(cartao, "modulate:a", 1.0, 0.2)
	tween.parallel().tween_property(cartao, "position:x", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(3.6)
	tween.tween_property(cartao, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func():
		cartao.queue_free()
		_proxima_conquista()
	)
