class_name ChamaMaldita
extends Control
## Chama verde em pixels que acende ao lado do contador quando o combo libera as Malditas.
## Com "Reduzir efeitos" fica parada.

const PIXEL := 3.0
const COLUNAS := 11
const LINHAS := 15
const NUCLEO := Color(0.9, 1.0, 0.7)
const BORDA := Color(0.16, 0.05, 0.24)

var _tempo := 0.0
var _passo := -1


func _init() -> void:
	custom_minimum_size = Vector2(COLUNAS, LINHAS) * PIXEL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _process(delta: float) -> void:
	if not is_visible_in_tree() or Configuracoes.reduzir_efeitos:
		return
	_tempo += delta
	var passo := int(_tempo * 12.0)
	if passo != _passo:
		_passo = passo
		queue_redraw()


func _draw() -> void:
	var fase := _passo * 0.9
	for x in COLUNAS:
		var lado := absf(x - (COLUNAS - 1) * 0.5) / (COLUNAS * 0.5)
		var altura := (1.0 - lado * lado) * LINHAS * (0.72 + 0.24 * sin(fase + x * 1.7) + 0.1 * sin(fase * 1.7 + x * 0.8))
		for y in int(altura):
			var t := y / maxf(altura, 1.0)
			var cor := Constantes.COR_BRILHO_MALDITO
			if y >= int(altura) - 2 or lado > 0.78:
				cor = BORDA
			elif t < 0.42 and lado < 0.42:
				cor = NUCLEO
			draw_rect(Rect2(x * PIXEL, (LINHAS - 1 - y) * PIXEL, PIXEL, PIXEL), cor)
