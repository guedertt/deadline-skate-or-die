class_name ContadorPunk
extends HBoxContainer
## Contador do HUD no estilo zine (abates, latinhas): número grande com sombra deslocada,
## rótulo curto em fita de papel e um ícone. Quando o valor sobe por um evento real, mostra
## "+N RÓTULO" subindo ao lado e dá um pulinho no ícone (vários seguidos se somam: +3 ABATES).

const JANELA_SOMA := 0.45

var valor := 0
var _numero: Label
var _icone: Control
var _flutuante: Label
var _soma := 0
var _tempo_soma := 0.0
var _singular := ""
var _plural := ""
var _cor := Constantes.COR_PAPEL


static func criar(rotulo: String, singular: String, plural: String, icone: Control, cor: Color, inicial: int) -> ContadorPunk:
	var c := ContadorPunk.new()
	c._singular = singular
	c._plural = plural
	c._cor = cor
	c._icone = icone
	c.valor = inicial
	c._montar(rotulo)
	return c


func _montar(rotulo: String) -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# "+N" flutuante (fora do layout, à esquerda do número).
	var ancora := Control.new()
	ancora.custom_minimum_size = Vector2(0, 0)
	ancora.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ancora)
	_flutuante = TemaDaInterface.rotulo_pixo("", 16, _cor, 5)
	_flutuante.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_flutuante.position = Vector2(-216, 18)
	_flutuante.size = Vector2(210, 30)
	_flutuante.modulate.a = 0.0
	ancora.add_child(_flutuante)
	var fita := TemaDaInterface.fita(rotulo, 14)
	fita.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fita.rotation = deg_to_rad(2.5)
	add_child(fita)
	_numero = TemaDaInterface.rotulo_xerox(FuncoesAuxiliares.formatar_numero(valor), 38, _cor, 4)
	_numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_numero)
	_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_icone)


## Novo valor vindo do sistema real. Se subiu, mostra o "+N" e anima.
func definir(novo: int) -> void:
	var ganho := novo - valor
	valor = novo
	_numero.text = FuncoesAuxiliares.formatar_numero(valor)
	if ganho <= 0:
		return
	_soma = (_soma if _tempo_soma > 0.0 else 0) + ganho
	_tempo_soma = JANELA_SOMA
	_flutuante.text = "+%d %s" % [_soma, _singular if _soma == 1 else _plural]
	_flutuante.modulate.a = 1.0
	_flutuante.position.y = 18.0
	var tween := _flutuante.create_tween()
	tween.tween_property(_flutuante, "position:y", 6.0, 0.7).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_flutuante, "modulate:a", 0.0, 0.35).set_delay(0.45)
	# Pulinho no ícone e no número.
	for alvo: Control in [_icone, _numero]:
		alvo.pivot_offset = alvo.size * 0.5
		alvo.scale = Vector2.ONE * 1.3
		alvo.create_tween().tween_property(alvo, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if _tempo_soma > 0.0:
		_tempo_soma -= delta
