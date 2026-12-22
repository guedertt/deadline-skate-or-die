class_name AdesivoDaManobraDaVez
extends VBoxContainer
## Adesivo do HUD com a "manobra da vez": nome, sequência de teclas e o tempo que falta.
## Some quando não há manobra da vez valendo.

var _nome: Label
var _sequencia: Label
var _tempo: Label
var _restante := 0.0
var _pulso := 0.0


func _ready() -> void:
	name = "ManobraDaVez"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 0)
	visible = false
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_END
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(linha)
	var fita := TemaDaInterface.fita("MANOBRA DA VEZ ×3", 14, Constantes.COR_VERDE_ACIDO, Constantes.COR_PRETO, 0.12)
	fita.rotation = deg_to_rad(2.0)
	linha.add_child(fita)
	_tempo = TemaDaInterface.rotulo("", 16, Constantes.COR_PAPEL, true, 4)
	linha.add_child(_tempo)
	_nome = TemaDaInterface.rotulo_xerox("", 26, Constantes.COR_VERDE_ACIDO, 3)
	_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_nome)
	_sequencia = TemaDaInterface.rotulo("", 15, Constantes.COR_PAPEL, false, 4)
	_sequencia.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_sequencia)
	Eventos.manobra_da_vez.connect(_ao_mudar)


func _ao_mudar(manobra: DadosDaManobra, duracao: float) -> void:
	visible = manobra != null
	if manobra == null:
		return
	_restante = duracao
	_pulso = 1.0
	_nome.text = manobra.nome.to_upper()
	_sequencia.text = "%s · %s" % [manobra.texto_da_sequencia(), manobra.papel()]
	Eventos.mensagem.emit("NOVA MANOBRA DA VEZ: %s" % manobra.nome.to_upper(), Constantes.COR_VERDE_ACIDO, 2.2)
	Audio.tocar("cuspe", -8.0, 0.0, 1.4)


func _process(delta: float) -> void:
	if not visible:
		return
	if not get_tree().paused:
		_restante = maxf(_restante - delta, 0.0)
	_tempo.text = "%ds" % ceili(_restante)
	_tempo.add_theme_color_override("font_color", Constantes.COR_VERMELHO if _restante < 8.0 else Constantes.COR_PAPEL)
	_pulso = move_toward(_pulso, 0.0, delta * 2.0)
	_nome.scale = Vector2.ONE * (1.0 + _pulso * 0.25)
	_nome.pivot_offset = _nome.size * Vector2(1.0, 0.5)
