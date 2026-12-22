class_name RodinhasDaDerrapada
extends Control
## Cargas da derrapada: uma rodinha de skate por carga, junto da barra de vida. Pronta = roda clara
## com miolo de metal; gasta = só o aro escuro, que se completa enquanto ela volta.

const RAIO := 11.0
const PASSO := 27.0

var cargas := 2
var maximo := 2
var fracao := 0.0
## Pulinho da rodinha que acabou de voltar (ou de ser gasta).
var _pulo := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_definir_tamanho()
	Eventos.cargas_da_derrapada.connect(_ao_alterar)


func _definir_tamanho() -> void:
	custom_minimum_size = Vector2(PASSO * maximo, RAIO * 2.0 + 2.0)


func _ao_alterar(novas: int, total: int, volta: float) -> void:
	if novas != cargas:
		_pulo = 1.0
	cargas = novas
	fracao = volta
	if total != maximo:
		maximo = total
		_definir_tamanho()
	queue_redraw()


func _process(delta: float) -> void:
	if _pulo > 0.0:
		_pulo = maxf(_pulo - delta * 4.0, 0.0)
		queue_redraw()


func _draw() -> void:
	for i in maximo:
		var centro := Vector2(RAIO + 1.0 + PASSO * i, RAIO + 1.0)
		var pronta := i < cargas
		var raio := RAIO * (1.0 + (0.25 * _pulo if i == cargas - 1 or i == cargas else 0.0))
		draw_circle(centro, raio, Constantes.COR_PRETO)
		if pronta:
			draw_circle(centro, raio - 2.0, Constantes.COR_PAPEL)
			draw_arc(centro, raio - 4.5, 0.4, 2.2, 8, Constantes.COR_CONCRETO_CLARO, 1.5)
			draw_circle(centro, raio * 0.42, Constantes.COR_PRETO)
			draw_circle(centro, raio * 0.26, Constantes.COR_VERDE_ACIDO)
		else:
			draw_circle(centro, raio - 2.0, Color(0.2, 0.2, 0.21, 0.9))
			if i == cargas and fracao > 0.0:
				draw_arc(centro, raio - 3.5, -PI * 0.5, -PI * 0.5 + TAU * fracao, 20, Constantes.COR_CONCRETO_CLARO, 3.0)
			draw_circle(centro, raio * 0.3, Constantes.COR_PRETO)
