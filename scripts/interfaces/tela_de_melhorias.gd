class_name TelaDeMelhorias
extends Control
## Tela de escolha de melhoria (subir de nível, baú, fita...). Pausa o jogo, esconde o HUD e deixa
## cair 2 a 4 cartas (CartaDeMelhoria), da mais comum para a mais rara. Qualquer tecla completa a
## entrada; depois de 0,2 s vale a escolha (teclas 1 a 4 pela posição, setas + Enter ou clique).
## A escolhida é amassada e o ícone dela voa até o skatista; as outras quebram.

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
## Segundos entre o começo de uma carta e o da seguinte (quatro cartas entram em menos de 1 s).
const PASSO_DA_ENTRADA := 0.13
## Espera depois da entrada: ninguém escolhe sem querer.
const ESPERA_PARA_ESCOLHER := 0.2
const DURACAO_DA_ESCOLHA := 0.55
const PROTECAO_NA_VOLTA := 0.5

## Sem entrada nem saída animadas (testes que só querem a escolha feita).
static var instantanea := false

var _sistema: SistemaDeMelhorias
var _cartas: HBoxContainer
var _titulo: TituloPixo
var _nivel: PanelContainer
var _mais: PanelContainer
var _escuro: ColorRect
var _botao_rerrolar: Button
var _opcoes: Array = []
var _pode_escolher := false
var _entrando := false
var _espera := 0.0
var _escolhida: DadosDaMelhoria
var _voo: Control
var _tremor := 0.0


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
	CartaDeMelhoria.preparar()
	add_child(TemaDaInterface.fundo_escuro(0.66))
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 12)
	add_child(coluna)
	var linha_titulo := HBoxContainer.new()
	linha_titulo.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_titulo.add_theme_constant_override("separation", 14)
	coluna.add_child(linha_titulo)
	_titulo = TemaDaInterface.titulo_pixo("SUBIU DE NÍVEL!", 44, Constantes.COR_VERDE_SPRAY)
	_titulo.rotation = deg_to_rad(-1.5)
	linha_titulo.add_child(_titulo)
	_nivel = TemaDaInterface.selo("NV 2", Constantes.COR_AMARELO, 26)
	_nivel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_nivel.rotation = deg_to_rad(5.0)
	linha_titulo.add_child(_nivel)
	_mais = TemaDaInterface.selo("+1 ESCOLHA DEPOIS", Constantes.COR_ROSA, 15)
	_mais.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mais.visible = false
	linha_titulo.add_child(_mais)
	coluna.add_child(TemaDaInterface.espacador(14))
	_cartas = HBoxContainer.new()
	_cartas.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartas.add_theme_constant_override("separation", 30)
	coluna.add_child(_cartas)
	coluna.add_child(TemaDaInterface.espacador(22))
	var rodape := HBoxContainer.new()
	rodape.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_child(rodape)
	_botao_rerrolar = TemaDaInterface.botao("REROLAR", _rerrolar, 20)
	_botao_rerrolar.icon = TemaDaInterface._textura(TemaDaInterface.PASTA_ICONES + "dice.png")
	_botao_rerrolar.add_theme_constant_override("icon_max_width", 28)
	_botao_rerrolar.custom_minimum_size = Vector2(260, 46)
	rodape.add_child(_botao_rerrolar)
	# Pano preto da fusão: cobre tudo menos os dois ícones que se batem.
	_escuro = TemaDaInterface.fundo_escuro(1.0)
	_escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_escuro.modulate.a = 0.0
	_escuro.z_index = 5
	add_child(_escuro)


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
	Eventos.hud_coberto.emit(true)
	Audio.tocar("nivel_acima", -2.0)
	# Título cai carimbado.
	_titulo.pivot_offset = _titulo.custom_minimum_size * 0.5
	_titulo.scale = Vector2(1.7, 1.7)
	_titulo.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_titulo, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_titulo, "modulate:a", 1.0, 0.12)
	_mostrar(opcoes)


## Vários níveis de uma vez: mostra o nível desta escolha e quantas ainda faltam.
func _atualizar_contagem() -> void:
	if _sistema == null:
		return
	var faltam := _sistema.pendentes.count("nivel")
	(_nivel.get_node("Texto") as Label).text = "NV %d" % (Corrida.nivel - faltam)
	_mais.visible = not _sistema.pendentes.is_empty()
	if _mais.visible:
		(_mais.get_node("Texto") as Label).text = "+%d ESCOLHA%s DEPOIS" % [_sistema.pendentes.size(), "S" if _sistema.pendentes.size() > 1 else ""]


func _process(delta: float) -> void:
	if not visible:
		return
	_atualizar_contagem()
	if _tremor > 0.0:
		_tremor = maxf(_tremor - delta * 3.4, 0.0)
		var forca := 13.0 * _tremor * Configuracoes.forca_do_tremor()
		position = Vector2(randf_range(-forca, forca), randf_range(-forca, forca)).round()
	if _entrando:
		_entrando = not cartas().all(_ja_pousou)
		if not _entrando:
			_espera = ESPERA_PARA_ESCOLHER
	elif _espera > 0.0:
		_espera -= delta
		if _espera <= 0.0:
			_pode_escolher = true


static func _ja_pousou(carta: CartaDeMelhoria) -> bool:
	return carta.pousou


func cartas() -> Array[CartaDeMelhoria]:
	var lista: Array[CartaDeMelhoria] = []
	for suporte in _cartas.get_children():
		lista.append(suporte.get_child(0) as CartaDeMelhoria)
	return lista


## Posições na ordem de entrada: da mais comum para a mais rara; fusão por último.
static func ordem_de_entrada(opcoes: Array) -> Array[int]:
	var ordem: Array[int] = []
	for tipo in CartaDeMelhoria.Tipo.size():
		for i in opcoes.size():
			if CartaDeMelhoria.tipo_da(opcoes[i]) == tipo:
				ordem.append(i)
	return ordem


func _mostrar(opcoes: Array) -> void:
	_opcoes = opcoes
	_pode_escolher = false
	_espera = 0.0
	_tremor = 0.0
	position = Vector2.ZERO
	_escuro.modulate.a = 0.0
	_soltar_o_voo()
	for filho in _cartas.get_children():
		_cartas.remove_child(filho)
		filho.queue_free()
	for i in opcoes.size():
		var suporte := Control.new()
		suporte.custom_minimum_size = CartaDeMelhoria.TAMANHO
		_cartas.add_child(suporte)
		var melhoria: DadosDaMelhoria = opcoes[i]
		var carta := CartaDeMelhoria.criar(melhoria, i, Corrida.nivel_da_melhoria(melhoria.id))
		carta.inclinacao = deg_to_rad((i - (opcoes.size() - 1) * 0.5) * 2.2)
		carta.pressed.connect(_escolher.bind(i))
		suporte.add_child(carta)
	var restantes := _sistema.rerrolagens_disponiveis() if _sistema else 0
	_botao_rerrolar.visible = restantes > 0
	_botao_rerrolar.text = "REROLAR (%d)" % restantes
	_entrando = true
	var atraso := 0.03
	for i in ordem_de_entrada(opcoes):
		var carta := cartas()[i]
		if instantanea:
			carta.completar()
			continue
		carta.esperar_a_vez(atraso)
		if carta.tipo == CartaDeMelhoria.Tipo.EPICA:
			carta.create_tween().tween_callback(_tremer).set_delay(atraso + CartaDeMelhoria.ENTRADA[carta.tipo])
		elif carta.tipo == CartaDeMelhoria.Tipo.FUSAO:
			_encenar_fusao(carta, atraso)
		atraso += PASSO_DA_ENTRADA
	if not cartas().is_empty():
		cartas()[0].grab_focus.call_deferred()


func _tremer() -> void:
	_tremor = 1.0


## Fusão: tudo escurece, os ícones das duas metades vêm dos lados, batem no meio da carta e explodem.
func _encenar_fusao(carta: CartaDeMelhoria, atraso: float) -> void:
	var batida: float = CartaDeMelhoria.ENTRADA[CartaDeMelhoria.Tipo.FUSAO] - 0.14
	var t := carta.create_tween()
	t.tween_interval(atraso)
	t.tween_property(_escuro, "modulate:a", 0.86, 0.08)
	t.tween_interval(batida)
	t.tween_property(_escuro, "modulate:a", 0.0, 0.12)
	for lado in 2:
		var parte := BancoDeDados.melhoria(StringName(carta.melhoria.evolucao_de[lado]))
		var icone := TemaDaInterface.icone_de_melhoria(parte, 96)
		icone.z_index = 6
		icone.size = Vector2(96, 96)
		icone.visible = false
		carta.get_parent().add_child(icone)
		var meio := CartaDeMelhoria.TAMANHO * 0.5 - Vector2(48, 48)
		var fora := meio + Vector2(-330.0 if lado == 0 else 330.0, 0)
		var v := icone.create_tween()
		v.tween_interval(atraso)
		v.tween_callback(icone.show)
		v.tween_method(func(k: float) -> void: icone.position = fora.lerp(meio, k), 0.0, 1.0, batida).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		v.tween_callback(icone.queue_free)
	carta.create_tween().tween_callback(_tremer).set_delay(atraso + batida)


## Qualquer tecla põe todas as cartas na mesa de uma vez.
func completar_entrada() -> void:
	for carta in cartas():
		for irmao in carta.get_parent().get_children():
			if irmao != carta:
				irmao.queue_free()
		carta.completar()
	_escuro.modulate.a = 0.0
	_entrando = false
	_espera = ESPERA_PARA_ESCOLHER


func _input(evento: InputEvent) -> void:
	if not visible or not _entrando or not evento.is_pressed() or evento.is_echo():
		return
	if evento is InputEventKey or evento is InputEventMouseButton or evento is InputEventJoypadButton or evento is InputEventAction:
		completar_entrada()
		get_viewport().set_input_as_handled()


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
	_escolhida = _opcoes[indice]
	Audio.tocar("compra", -2.0)
	if instantanea:
		_concluir()
		return
	Audio.tocar("carta_quebra", -4.0)
	_botao_rerrolar.visible = false
	var lista := cartas()
	for i in lista.size():
		if i == indice:
			_voar_ate_o_skatista(lista[i])
			lista[i].esmagar()
		else:
			lista[i].quebrar()
	create_tween().tween_callback(_concluir).set_delay(DURACAO_DA_ESCOLHA)


## O ícone sai da carta amassada e vai até onde o skatista está na tela.
func _voar_ate_o_skatista(carta: CartaDeMelhoria) -> void:
	var de := carta.icone_na_tela().get_center()
	var alvo := Vector2(640, 400)
	var camera := get_viewport().get_camera_3d()
	var jogador := _sistema.jogador
	if camera and jogador and not camera.is_position_behind(jogador.global_position):
		alvo = camera.unproject_position(jogador.global_position + Vector3(0, 1.0, 0))
	var icone := TemaDaInterface.icone_de_melhoria(carta.melhoria, 88)
	icone.size = Vector2(88, 88)
	icone.pivot_offset = Vector2(44, 44)
	icone.z_index = 6
	add_child(icone)
	_voo = icone
	var curva := (de + alvo) * 0.5 + Vector2(0, -170)
	var t := icone.create_tween().set_parallel(true)
	t.tween_method(func(k: float) -> void:
		icone.position = de.lerp(curva, k).lerp(curva.lerp(alvo, k), k) - Vector2(44, 44), 0.0, 1.0, DURACAO_DA_ESCOLHA - 0.03).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(icone, "scale", Vector2.ONE * 0.4, DURACAO_DA_ESCOLHA - 0.03).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)


func _soltar_o_voo() -> void:
	if is_instance_valid(_voo):
		_voo.queue_free()
	_voo = null


## Volta ao jogo: a peça aparece no skatista, protegido por meio segundo.
func _concluir() -> void:
	visible = false
	_soltar_o_voo()
	position = Vector2.ZERO
	get_tree().paused = false
	Eventos.hud_coberto.emit(false)
	if _sistema.jogador:
		_sistema.jogador.esquivar(PROTECAO_NA_VOLTA)
	_sistema.escolher(_escolhida)


func _rerrolar() -> void:
	if _sistema and _pode_escolher:
		_mostrar(_sistema.rerrolar())
