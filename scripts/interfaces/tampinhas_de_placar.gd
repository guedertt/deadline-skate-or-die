class_name TampinhasDePlacar
extends Control
## Três tampinhas de Glub no tubo do fliperama: acesas as conquistadas, só o contorno as que faltam.

var cheias := 0
var cor := Color.WHITE


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var raio := minf(size.y * 0.4, 15.0)
	for i in 3:
		var centro := Vector2(raio + 4 + i * raio * 2.4, size.y * 0.5)
		var borda := PackedVector2Array()
		for k in 24:  # beirada serrilhada
			borda.append(centro + Vector2.from_angle(TAU * k / 24.0) * raio * (1.0 if k % 2 == 0 else 0.84))
		if i < cheias:
			draw_colored_polygon(borda, cor)
			draw_circle(centro, raio * 0.6, cor.darkened(0.55))
			draw_arc(centro, raio * 0.34, 0.6, TAU - 0.2, 12, TelaDeEstatisticas.REALCE, raio * 0.18)  # o G da Glub
			draw_line(centro, centro + Vector2(raio * 0.36, 0), TelaDeEstatisticas.REALCE, raio * 0.18)
		else:
			borda.append(borda[0])
			draw_polyline(borda, Color(cor, 0.4), 1.5)
