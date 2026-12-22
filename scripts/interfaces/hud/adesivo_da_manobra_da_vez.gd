class_name AdesivoDaManobraDaVez
extends VBoxContainer
## Adesivo do HUD com a "manobra da vez": nome, tempo que falta e a sequência em teclas, que
## acendem uma a uma conforme a pessoa digita certo e apagam se errar. Acertou: carimbo "×3".
## Quando muda de manobra, pisca e balança por 1 s. Some quando não há manobra da vez valendo.

const ALTURA_DA_TECLA := 24.0

var _fita: PanelContainer
var _nome: Label
var _teclas: HBoxContainer
var _tempo: Label
var _carimbo: PanelContainer
var _manobra: DadosDaManobra
var _restante := 0.0
var _novidade := 0.0
## Quantas teclas da sequência já foram digitadas certo.
var acertos := 0


func _ready() -> void:
	name = "ManobraDaVez"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 2)
	visible = false
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_END
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(linha)
	_tempo = TemaDaInterface.rotulo("", 16, Constantes.COR_PAPEL, true, 4)
	linha.add_child(_tempo)
	_fita = TemaDaInterface.fita("MANOBRA DA VEZ ×3", 14, Constantes.COR_VERDE_ACIDO, Constantes.COR_PRETO, 0.12)
	_fita.rotation = deg_to_rad(2.0)
	linha.add_child(_fita)
	_nome = TemaDaInterface.rotulo_xerox("", 23, Constantes.COR_VERDE_ACIDO, 3)
	_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_nome)
	_teclas = HBoxContainer.new()
	_teclas.alignment = BoxContainer.ALIGNMENT_END
	_teclas.add_theme_constant_override("separation", 3)
	_teclas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_teclas)
	Eventos.manobra_da_vez.connect(_ao_mudar)
	Eventos.sequencia_digitada.connect(_ao_digitar)
	Eventos.manobra_executada.connect(_ao_executar)


func _ao_mudar(manobra: DadosDaManobra, duracao: float) -> void:
	visible = manobra != null
	_manobra = manobra
	if manobra == null:
		return
	_restante = duracao
	_novidade = 1.0
	_nome.text = manobra.nome.to_upper()
	for filho in _teclas.get_children():
		_teclas.remove_child(filho)
		filho.queue_free()
	for token in manobra.sequencia:
		_teclas.add_child(TemaDaInterface.icone_do_token(token, ALTURA_DA_TECLA))
	_acender(0)
	Audio.tocar("cuspe", -8.0, 0.0, 1.4)


## Quantas teclas do começo de `sequencia` são o fim do que foi digitado.
static func progresso(sequencia: PackedStringArray, digitado: PackedStringArray) -> int:
	for n in range(mini(sequencia.size(), digitado.size()), 0, -1):
		if digitado.slice(digitado.size() - n) == sequencia.slice(0, n):
			return n
	return 0


func _ao_digitar(tokens: PackedStringArray) -> void:
	if _manobra:
		_acender(progresso(_manobra.sequencia, tokens))


func _acender(quantas: int) -> void:
	acertos = quantas
	for i in _teclas.get_child_count():
		(_teclas.get_child(i) as TeclaDeSucata).acender(i < quantas)


func _ao_executar(manobra: DadosDaManobra, _dano: float, _pontos: int, _critico: bool) -> void:
	if _manobra == null or manobra.id != _manobra.id:
		return
	_acender(_teclas.get_child_count())
	if _carimbo:
		_carimbo.queue_free()
	_carimbo = TemaDaInterface.selo("×3", Constantes.COR_VERMELHO, 34, Constantes.COR_PAPEL, 0.0)
	_carimbo.top_level = true
	add_child(_carimbo)
	_carimbo.reset_size()
	_carimbo.global_position = _nome.global_position + Vector2(_nome.size.x - 150.0, -6.0)
	_carimbo.pivot_offset = _carimbo.size * 0.5
	_carimbo.rotation = deg_to_rad(-14.0)
	_carimbo.scale = Vector2(2.4, 2.4)
	var t := _carimbo.create_tween()
	t.tween_property(_carimbo, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.7)
	t.tween_property(_carimbo, "modulate:a", 0.0, 0.2)
	t.tween_callback(func() -> void:
		_carimbo.queue_free()
		_carimbo = null
		_acender(0))


func _process(delta: float) -> void:
	if not visible or get_tree().paused:
		return
	_restante = maxf(_restante - delta, 0.0)
	_tempo.text = "%ds" % ceili(_restante)
	_tempo.add_theme_color_override("font_color", Constantes.COR_VERMELHO if _restante < 8.0 else Constantes.COR_PAPEL)
	_novidade = move_toward(_novidade, 0.0, delta)
	var pisca := _novidade > 0.0 and fmod(_novidade, 0.25) > 0.125
	_nome.modulate = Color(1.7, 1.7, 1.7) if pisca else Color.WHITE
	_nome.pivot_offset = _nome.size * Vector2(1.0, 0.5)
	_nome.rotation = 0.0 if Configuracoes.reduzir_efeitos else sin(_novidade * 26.0) * 0.07 * _novidade
