class_name PainelDeNivel
extends HBoxContainer
## Nível e XP do HUD (canto superior direito): rótulo "NÍVEL" em fita de papel, barra de XP e
## o número do nível bem grande. Ao subir de nível o número cresce, pisca em verde ácido e a
## barra recomeça. Só mostra o que o SistemaDeXP informa (Eventos.xp_alterada / subiu_de_nivel).

var nivel := 1
var _numero: Label
var _barra: BarraSpray
var _texto_xp: Label


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(coluna)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_END
	linha.add_theme_constant_override("separation", 6)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(linha)
	_texto_xp = TemaDaInterface.rotulo("", 14, Constantes.COR_TEXTO_SECUNDARIO, false, 4)
	_texto_xp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(_texto_xp)
	var fita := TemaDaInterface.fita("NÍVEL", 16)
	fita.rotation = deg_to_rad(-3.0)
	linha.add_child(fita)
	_barra = BarraSpray.criar(Constantes.COR_PAPEL, Vector2(170, 12), 0, 7.0)
	_barra.escorridos = false
	_barra.definir(0, 1)
	coluna.add_child(_barra)
	_numero = TemaDaInterface.rotulo_xerox("1", 62, Constantes.COR_PAPEL, 5)
	_numero.custom_minimum_size = Vector2(58, 0)
	_numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_numero)


func definir_xp(atual: float, necessaria: float, novo_nivel: int) -> void:
	_barra.definir(atual, necessaria)
	_texto_xp.text = "%d / %d XP" % [int(atual), int(necessaria)]
	if novo_nivel != nivel:
		nivel = novo_nivel
		_numero.text = str(nivel)


## Animação de subir de nível: número cresce e pisca em verde ácido.
func subir(novo_nivel: int) -> void:
	nivel = novo_nivel
	_numero.text = str(nivel)
	_numero.pivot_offset = _numero.size * 0.5
	_numero.scale = Vector2.ONE * 1.6
	_numero.add_theme_color_override("font_color", Constantes.COR_VERDE_ACIDO)
	var tween := _numero.create_tween()
	tween.tween_property(_numero, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.35)
	tween.tween_callback(func(): _numero.add_theme_color_override("font_color", Constantes.COR_PAPEL))
	var antes := _barra.cor
	_barra.cor = Constantes.COR_VERDE_ACIDO
	_barra.queue_redraw()
	var volta := _barra.create_tween()
	volta.tween_interval(0.7)
	volta.tween_callback(func():
		_barra.cor = antes
		_barra.queue_redraw())
