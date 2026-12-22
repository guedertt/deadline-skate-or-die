class_name TelaDeMelhorias
extends Control
## Tela de escolha de melhoria (subir de nível ou baú). Pausa o jogo e mostra 3–4 cartas-adesivo
## que entram voando: ícone grande num borrão de spray (cor da categoria), nome em pixo,
## bolinhas de nível (atual → próximo) e os efeitos em FICHAS (ícone + número grande + palavra
## curta) para ler de relance. Teclas 1–4, setas + Enter ou clique escolhem.

## Mesmas cores das molduras dos ícones em pixel art (ferramentas/gerar_icones_pixel.py).
const CORES_CATEGORIA := [
	Color(0.3, 0.55, 0.78),    # Movimento
	Color(0.85, 0.16, 0.14),   # Combate
	Color(0.55, 0.85, 0.12),   # Sobrevivência
	Color(0.95, 0.75, 0.18),   # Utilidade
	Color(0.58, 0.32, 0.85),   # Habilidade
]
const ICONE_DA_MELHORIA := {
	"aterrissagem_sismica": "exploding", "capacete_rachado": "suit_hearts",
	"corrente_de_combos": "extra_corrente", "energetico": "flask_full", "escudo_de_bueiro": "shield",
	"estilo_lendario": "crown_a", "folego_de_combo": "timer_CW_75", 
	"giro_mortal": "spinner", "ima_de_geladeira": "extra_ima", "impacto_amplo": "hexagon_out",
	"joelheiras": "tag_shield", "leitura_de_rua": "book_open", "lixa_afiada": "sword", "mola_no_shape": "extra_mola",
	"nitro_punk": "arrow_right_curve", "olho_de_lince": "extra_olho", "olho_grande": "latinha",
	"pancada_brutal": "dice_sword", "pe_de_borracha": "rhombus", "pes_ligeiros": "arrow_rotate",
	"remada_forte": "arrow_right", "rodas_eletricas": "extra_raio", "rolamentos_turbinados": "extra_roda",
	"skate_flamejante": "fire", "trevo_podre": "suit_clubs", "trucks_soltos": "arrow_clockwise",
	"rastro_de_borracha": "fire", "roda_reserva": "extra_roda", "freada_brusca": "hand_cross",
	"_cura": "suit_hearts", "_latinhas": "latinha",
}
## Ícone e palavra curta de cada atributo (fichas de efeito).
const FICHA_DO_ATRIBUTO := {
	"vida_maxima": ["suit_hearts", "VIDA"], "regeneracao": ["flask_full", "REGENERA/s"], "reducao_dano": ["shield", "DEFESA"],
	"velocidade_caminhada": ["pawn_right", "A PÉ"], "velocidade_maxima": ["extra_roda", "VELOCIDADE"],
	"aceleracao": ["arrow_right", "REMADA"], "curva": ["arrow_clockwise", "CURVA"], "aderencia": ["hand", "ADERÊNCIA"],
	"frenagem": ["hand_cross", "FREIO"], "controle_aereo": ["extra_asa", "CONTROLE NO AR"], "impulso_pulo": ["extra_mola", "OLLIE"],
	"estabilidade": ["structure_wall", "ATERRISSAGEM"], "equilibrio": ["rhombus", "EQUILÍBRIO"], "manuseio": ["arrow_rotate", "MANOBRA RÁPIDA"],
	"eficiencia": ["hourglass_top", "EMBALO"], "mult_dano": ["sword", "DANO"], "chance_critico": ["card_target", "CRÍTICO"],
	"mult_critico": ["dice_sword", "DANO CRÍTICO"], "crescimento_combo": ["extra_corrente", "COMBO"],
	"janela_combo": ["timer_CW_75", "TEMPO DE COMBO"], "mult_dano_especial": ["crown_a", "MANOBRA DIFÍCIL"],
	"raio_impacto_mult": ["hexagon_out", "ÁREA"], "raio_coleta": ["extra_ima", "ÍMÃ"], "mult_xp": ["book_open", "XP"],
	"mult_latinhas": ["latinha", "LATINHAS"], "chance_drop_extra": ["suit_clubs", "SORTE"],
	"segunda_chance": ["suit_hearts_broken", "VIDA EXTRA"], "rerrolagens": ["dice", "REROLAR"], "dano_a_pe": ["hand", "SOCO"],
}
const TAMANHO_CARTA := Vector2(270, 390)

var _sistema: SistemaDeMelhorias
var _cartas: HBoxContainer
var _titulo: TituloPixo
var _nivel: PanelContainer
var _mais: PanelContainer
var _subtitulo: HBoxContainer
var _botao_rerrolar: Button
var _opcoes: Array = []
var _pode_escolher := false


static func icone_da_melhoria(melhoria: DadosDaMelhoria) -> String:
	if ICONE_DA_MELHORIA.has(String(melhoria.id)):
		return ICONE_DA_MELHORIA[String(melhoria.id)]
	for chave in melhoria.efeitos:
		if FICHA_DO_ATRIBUTO.has(chave):
			return FICHA_DO_ATRIBUTO[chave][0]
	# Poderes da v4 guardam o nome do ícone no próprio recurso.
	if melhoria.icone.is_valid_identifier():
		return melhoria.icone
	return "hexagon_question"


static func cor_da_categoria(melhoria: DadosDaMelhoria) -> Color:
	return CORES_CATEGORIA[clampi(melhoria.categoria, 0, CORES_CATEGORIA.size() - 1)]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	visible = false
	var fundo := TemaDaInterface.fundo_escuro(0.62)
	add_child(fundo)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 10)
	add_child(coluna)
	var linha_titulo := HBoxContainer.new()
	linha_titulo.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_titulo.add_theme_constant_override("separation", 14)
	coluna.add_child(linha_titulo)
	_titulo = TemaDaInterface.titulo_pixo("SUBIU DE NÍVEL!", 66, Constantes.COR_VERDE_SPRAY)
	_titulo.rotation = deg_to_rad(-2.0)
	linha_titulo.add_child(_titulo)
	_nivel = TemaDaInterface.selo("NV 2", Constantes.COR_AMARELO, 34)
	_nivel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_nivel.rotation = deg_to_rad(6.0)
	linha_titulo.add_child(_nivel)
	_subtitulo = HBoxContainer.new()
	_subtitulo.alignment = BoxContainer.ALIGNMENT_CENTER
	_subtitulo.add_theme_constant_override("separation", 8)
	coluna.add_child(_subtitulo)
	for i in 4:
		_subtitulo.add_child(TemaDaInterface.tecla("escolha_%d" % (i + 1), 30))
	_subtitulo.add_child(TemaDaInterface.rotulo_marcador("OU CLIQUE PRA PEGAR", 17, Constantes.COR_TEXTO, 5))
	_mais = TemaDaInterface.selo("+1 ESCOLHA DEPOIS", Constantes.COR_ROSA, 15)
	_mais.visible = false
	_subtitulo.add_child(_mais)
	coluna.add_child(TemaDaInterface.espacador(8))
	_cartas = HBoxContainer.new()
	_cartas.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartas.add_theme_constant_override("separation", 22)
	coluna.add_child(_cartas)
	coluna.add_child(TemaDaInterface.espacador(6))
	var rodape := HBoxContainer.new()
	rodape.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_child(rodape)
	_botao_rerrolar = TemaDaInterface.botao("REROLAR", _rerrolar, 20)
	_botao_rerrolar.icon = TemaDaInterface._textura(TemaDaInterface.PASTA_ICONES + "dice.png")
	_botao_rerrolar.add_theme_constant_override("icon_max_width", 28)
	_botao_rerrolar.custom_minimum_size = Vector2(260, 46)
	rodape.add_child(_botao_rerrolar)


## Título da tela conforme quem pediu a escolha.
const TITULOS_DA_ORIGEM := {
	"nivel": "SUBIU DE NÍVEL!", "bau": "BAÚ DO SUCATEIRO!", "fita": "FITA MISTERIOSA!",
	"cofre": "COFRE ABERTO!", "sobrevivente": "PRESENTE DO SOBREVIVENTE!", "sucateiro": "MERCADORIA DO SUCATEIRO!",
}


func abrir(opcoes: Array, origem: String) -> void:
	if _sistema == null:
		_sistema = get_tree().get_first_node_in_group(Constantes.GRUPO_MELHORIAS) as SistemaDeMelhorias
	var bau := origem != "nivel"
	_titulo.cor = Constantes.COR_AMARELO if bau else Constantes.COR_VERDE_SPRAY
	var numero := SistemaDeMelhorias.numero_do_bau(origem)
	_titulo.definir_texto("BAÚ DO SUFOCO %d!" % numero if numero > 0 else String(TITULOS_DA_ORIGEM.get(origem, "SUBIU DE NÍVEL!")))
	_nivel.visible = not bau
	_atualizar_contagem()
	visible = true
	get_tree().paused = true
	Audio.tocar("nivel_acima", -2.0)
	# Título cai carimbado.
	_titulo.pivot_offset = _titulo.custom_minimum_size * 0.5
	_titulo.scale = Vector2(1.7, 1.7)
	_titulo.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_titulo, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_titulo, "modulate:a", 1.0, 0.12)
	_mostrar(opcoes)
	_pode_escolher = false
	get_tree().create_timer(0.35, true).timeout.connect(func(): _pode_escolher = true)


## Vários níveis de uma vez: mostra o nível desta escolha e quantas ainda faltam.
func _atualizar_contagem() -> void:
	if _sistema == null:
		return
	var faltam := _sistema.pendentes.count("nivel")
	(_nivel.get_node("Texto") as Label).text = "NV %d" % (Corrida.nivel - faltam)
	_mais.visible = not _sistema.pendentes.is_empty()
	if _mais.visible:
		(_mais.get_node("Texto") as Label).text = "+%d ESCOLHA%s DEPOIS" % [_sistema.pendentes.size(), "S" if _sistema.pendentes.size() > 1 else ""]


func _process(_delta: float) -> void:
	if visible:
		_atualizar_contagem()


func _mostrar(opcoes: Array) -> void:
	_opcoes = opcoes
	for filho in _cartas.get_children():
		_cartas.remove_child(filho)
		filho.queue_free()
	for i in opcoes.size():
		var suporte := Control.new()
		suporte.custom_minimum_size = TAMANHO_CARTA
		_cartas.add_child(suporte)
		var carta := _criar_carta(opcoes[i], i)
		suporte.add_child(carta)
		# Entrada: sobe girando, uma depois da outra.
		carta.position = Vector2(0, 520)
		carta.rotation = deg_to_rad(randf_range(-18.0, 18.0))
		var inclinacao := deg_to_rad((i - (opcoes.size() - 1) * 0.5) * 2.5)
		carta.set_meta("inclinacao", inclinacao)
		var t := carta.create_tween()
		t.tween_interval(0.06 + i * 0.07)
		t.tween_property(carta, "position", Vector2.ZERO, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(carta, "rotation", inclinacao, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var restantes := _sistema.rerrolagens_disponiveis() if _sistema else 0
	_botao_rerrolar.visible = restantes > 0
	_botao_rerrolar.text = "REROLAR (%d)" % restantes
	if _cartas.get_child_count() > 0:
		(_cartas.get_child(0).get_child(0) as Control).grab_focus.call_deferred()


func _criar_carta(melhoria: DadosDaMelhoria, indice: int) -> Button:
	var raridade := clampi(melhoria.raridade, 1, 3)
	var cor_raridade: Color = [Color.WHITE, Color(0.9, 0.9, 0.92), Constantes.COR_CIANO, Constantes.COR_ROSA][raridade]
	var cor_categoria := cor_da_categoria(melhoria)
	var recompensa := String(melhoria.id).begins_with("_")
	var carta := Button.new()
	carta.size = TAMANHO_CARTA
	carta.custom_minimum_size = TAMANHO_CARTA
	carta.pivot_offset = TAMANHO_CARTA * 0.5
	carta.focus_mode = Control.FOCUS_ALL
	var normal := TemaDaInterface.adesivo(Color(0.12, 0.12, 0.12, 0.98), cor_raridade, 5, 8, 0.04, 14)
	var foco := TemaDaInterface.adesivo(Color(0.17, 0.17, 0.16, 1.0), Constantes.COR_AMARELO, 7, 14, 0.04, 14)
	carta.add_theme_stylebox_override("normal", normal)
	carta.add_theme_stylebox_override("hover", foco)
	carta.add_theme_stylebox_override("focus", foco)
	carta.add_theme_stylebox_override("pressed", foco)
	carta.pressed.connect(_escolher.bind(indice))
	carta.mouse_entered.connect(func():
		Audio.tocar("selecionar", -14.0)
		carta.grab_focus()
	)
	carta.focus_entered.connect(_destacar.bind(carta, true))
	carta.focus_exited.connect(_destacar.bind(carta, false))

	var conteudo := VBoxContainer.new()
	conteudo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	conteudo.offset_left = 16
	conteudo.offset_right = -16
	conteudo.offset_top = 12
	conteudo.offset_bottom = -12
	conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conteudo.add_theme_constant_override("separation", 6)
	carta.add_child(conteudo)

	# Topo: tecla e raridade.
	var topo := HBoxContainer.new()
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conteudo.add_child(topo)
	var tecla := TemaDaInterface.tecla("escolha_%d" % (indice + 1), 30)
	topo.add_child(tecla)
	var vao := Control.new()
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.add_child(vao)
	topo.add_child(TemaDaInterface.selo("BÔNUS" if recompensa else Constantes.NOMES_RARIDADE[raridade], cor_raridade, 14))

	# Ícone num borrão de spray.
	var mancha := Control.new()
	mancha.custom_minimum_size = Vector2(0, 112)
	mancha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mancha.draw.connect(_desenhar_mancha.bind(mancha, cor_categoria, hash(melhoria.id)))
	conteudo.add_child(mancha)
	var icone := TemaDaInterface.icone_de_melhoria(melhoria, 96)
	icone.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	icone.offset_left = -48
	icone.offset_right = 48
	icone.offset_top = -48
	icone.offset_bottom = 48
	mancha.add_child(icone)

	# Nome e categoria.
	var nome := TemaDaInterface.rotulo_pixo(melhoria.nome, 25 if melhoria.nome.length() < 16 else 20, Color.WHITE, 7)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	conteudo.add_child(nome)
	var nivel_atual := Corrida.nivel_da_melhoria(melhoria.id)
	if not recompensa:
		conteudo.add_child(_bolinhas_de_nivel(nivel_atual, melhoria.nivel_maximo, cor_categoria))

	# Efeitos em fichas.
	var fichas := VBoxContainer.new()
	fichas.add_theme_constant_override("separation", 4)
	fichas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fichas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conteudo.add_child(fichas)
	for chave in melhoria.efeitos:
		fichas.add_child(_ficha(chave, float(melhoria.efeitos[chave]), cor_categoria))
	var texto := melhoria.descricao
	if melhoria.habilidade != "":
		texto = HabilidadesEspeciais.descrever(melhoria.habilidade, nivel_atual + 1)
	var descricao := TemaDaInterface.rotulo(texto, 14 if melhoria.efeitos.is_empty() else 13,
		Constantes.COR_TEXTO if melhoria.efeitos.is_empty() else Constantes.COR_TEXTO_SECUNDARIO, false, 3)
	descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	descricao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	descricao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fichas.add_child(descricao)
	var marco := melhoria.marco_do_nivel(nivel_atual + 1)
	if not marco.is_empty():
		descricao.visible = false  # O marco é a novidade: ele conta a carta sozinho.
		var linha_do_marco := TemaDaInterface.rotulo_marcador("%s: %s" % [String(marco["nome"]).to_upper(), marco["texto"]], 14, Constantes.COR_AMARELO, 4)
		linha_do_marco.name = "Marco"
		linha_do_marco.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		linha_do_marco.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		linha_do_marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fichas.add_child(linha_do_marco)
	return carta


func _bolinhas_de_nivel(atual: int, maximo: int, cor: Color) -> Control:
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 5)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if atual == 0:
		linha.add_child(TemaDaInterface.selo("NOVA!", Constantes.COR_VERDE_SPRAY, 15))
		return linha
	for i in maxi(maximo, atual + 1):
		var ponto := Panel.new()
		ponto.custom_minimum_size = Vector2(22, 14)
		ponto.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var c := Color(0.24, 0.24, 0.23)
		if i < atual:
			c = cor
		elif i == atual:
			c = Color.WHITE
		ponto.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(c, Constantes.COR_TINTA, 2, 2, 0.3, 0))
		linha.add_child(ponto)
		if i == atual:
			# O nível que você vai ganhar pisca.
			var t := ponto.create_tween().set_loops()
			t.tween_property(ponto, "modulate", Color(1, 1, 1, 0.35), 0.35)
			t.tween_property(ponto, "modulate", Color.WHITE, 0.35)
	return linha


func _ficha(chave: String, valor: float, cor: Color) -> Control:
	var dados: Array = FICHA_DO_ATRIBUTO.get(chave, ["hexagon_question", chave.to_upper()])
	var painel := PanelContainer.new()
	painel.add_theme_stylebox_override("panel", TemaDaInterface.caixa_estilo(Color(0.04, 0.02, 0.06, 0.85), Color(cor, 0.6), 2, 8, 6))
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel.add_child(linha)
	linha.add_child(TemaDaInterface.icone(dados[0], 30, cor))
	var numero := TemaDaInterface.rotulo(FuncoesAuxiliares.formatar_atributo(chave, valor), 26, Constantes.COR_VERDE_SPRAY if valor >= 0.0 else Constantes.COR_ROSA, true, 5)
	numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(numero)
	var palavra := TemaDaInterface.rotulo_marcador(dados[1], 14, Constantes.COR_TEXTO, 4)
	palavra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	palavra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(palavra)
	return painel


func _desenhar_mancha(no: Control, _cor: Color, semente: int) -> void:
	# Recorte colado: sombra dura deslocada atrás do ícone, levemente torta.
	var centro := no.size * 0.5
	var meia := 48.0
	var giro := deg_to_rad(float(semente % 7) - 3.0)
	no.draw_set_transform(centro + Vector2(7, 7), giro, Vector2.ONE)
	no.draw_rect(Rect2(-meia, -meia, meia * 2.0, meia * 2.0), Color(0, 0, 0, 0.6))
	no.draw_set_transform_matrix(Transform2D.IDENTITY)


func _destacar(carta: Button, ativo: bool) -> void:
	if not is_instance_valid(carta) or not carta.is_inside_tree():
		return
	var t := carta.create_tween()
	var inclinacao: float = carta.get_meta("inclinacao", 0.0)
	t.tween_property(carta, "position:y", -18.0 if ativo else 0.0, 0.12).set_trans(Tween.TRANS_BACK)
	t.parallel().tween_property(carta, "scale", Vector2.ONE * (1.06 if ativo else 1.0), 0.12)
	t.parallel().tween_property(carta, "rotation", 0.0 if ativo else inclinacao, 0.12)


func _unhandled_input(evento: InputEvent) -> void:
	if not visible:
		return
	for i in 4:
		if evento.is_action_pressed("escolha_%d" % (i + 1)) and i < _opcoes.size():
			_escolher(i)
			get_viewport().set_input_as_handled()
			return


func _escolher(indice: int) -> void:
	if not _pode_escolher or indice >= _opcoes.size() or _sistema == null:
		return
	_pode_escolher = false
	var escolhida: DadosDaMelhoria = _opcoes[indice]
	visible = false
	get_tree().paused = false
	Audio.tocar("compra", -2.0)
	_sistema.escolher(escolhida)


func _rerrolar() -> void:
	if _sistema:
		_mostrar(_sistema.rerrolar())
