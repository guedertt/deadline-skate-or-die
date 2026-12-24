class_name RostoDoChefe
extends Control
## A cara do chefe ao lado da barra de vida, desenhada em traço de caneta. Muda a cada forma: séria, torta e, na última, só dentes.

const TINTA := Color(0.06, 0.06, 0.06)
var modelo := ""
var pele := Color.WHITE
var detalhe := Color.WHITE
var forma := 0


static func criar(dados: DadosDoChefe, lado: float, nova_forma := 0) -> RostoDoChefe:
	var r := RostoDoChefe.new()
	r.modelo = dados.modelo
	r.pele = dados.cor_principal.lerp(Color(0.72, 0.8, 0.6), 0.35 if dados.modelo != "glubao" else 0.0)
	r.detalhe = dados.cor_detalhe
	r.forma = nova_forma
	r.custom_minimum_size = Vector2(lado, lado)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func mudar(nova_forma: int) -> void:
	forma = nova_forma
	queue_redraw()
	if Configuracoes.reduzir_efeitos:
		return
	pivot_offset = size * 0.5
	scale = Vector2.ONE * 1.6
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _p(x: float, y: float) -> Vector2:
	return Vector2(x, y) * size


func _pol(pontos: Array, cor: Color) -> void:
	var v := PackedVector2Array()
	for q: Vector2 in pontos:
		v.append(q * size)
	draw_colored_polygon(v, cor)


func _draw() -> void:
	var torto := 0.05 * forma
	var base: Array = [Vector2(0.22, 0.2), Vector2(0.78, 0.2 + torto), Vector2(0.86, 0.56), Vector2(0.68, 0.94), Vector2(0.32, 0.94 - torto), Vector2(0.14, 0.56)]
	if modelo == "glubao":
		base = [Vector2(0.5 + torto * 2.0, 0.02), Vector2(0.8, 0.36), Vector2(0.92, 0.68), Vector2(0.72, 0.95), Vector2(0.28, 0.95), Vector2(0.08, 0.68), Vector2(0.2, 0.36)]
	_pol(base.map(func(q: Vector2) -> Vector2: return (q - Vector2(0.5, 0.55)) * 1.16 + Vector2(0.5, 0.55)), TINTA)
	_pol(base, pele.lerp(detalhe, 0.16 * forma))
	_chapeu()
	# Olhos: iguais, depois um maior que o outro, depois só brasa.
	for lado: float in [-1.0, 1.0]:
		var r := 0.085 + (0.045 * forma if lado > 0.0 else -0.01 * forma)
		var em := Vector2(0.5 + lado * 0.17, 0.46 + torto * lado * 0.8)
		draw_circle(em * size, r * size.x, TINTA)
		draw_circle(em * size, r * size.x * 0.55, detalhe if forma > 0 else Color(0.95, 0.95, 0.85))
		if forma < 2:
			draw_line(_p(em.x - 0.12, em.y - 0.1 - 0.05 * lado), _p(em.x + 0.12, em.y - 0.1 + 0.05 * lado), TINTA, maxf(size.x * 0.06, 1.5))
	if forma == 0:
		draw_line(_p(0.34, 0.78), _p(0.66, 0.74), TINTA, maxf(size.x * 0.07, 1.5))
		return
	var largo := 0.17 + 0.09 * forma
	_pol([Vector2(0.5 - largo, 0.64), Vector2(0.5 + largo, 0.64 + torto), Vector2(0.5 + largo * 0.7, 0.9), Vector2(0.5 - largo * 0.7, 0.88)], TINTA)
	var n := 2 + forma * 2
	for i in n:
		var x := 0.5 - largo * 0.85 + largo * 1.7 * i / n
		var w := largo * 1.5 / n
		_pol([Vector2(x, 0.65 + torto * 0.5), Vector2(x + w, 0.65 + torto * 0.5), Vector2(x + w * 0.5, 0.76 + 0.03 * (i % 2))], Color(0.95, 0.92, 0.82))


func _chapeu() -> void:
	match modelo:
		"zelador":
			if forma == 0:
				_pol([Vector2(0.16, 0.27), Vector2(0.24, 0.05), Vector2(0.76, 0.05), Vector2(1.0, 0.27)], detalhe.darkened(0.35))
			elif forma == 2:
				for k in 4:
					draw_line(_p(0.3 + k * 0.13, 0.2), _p(0.1 + k * 0.27, 0.0), Color(0.6, 0.42, 0.22), maxf(size.x * 0.06, 1.5))
		"rei_do_transito":
			_pol([Vector2(0.24, 0.24), Vector2(0.5 + 0.14 * forma, 0.0), Vector2(0.76, 0.24)], Color(1.0, 0.45, 0.05))
		"mae_do_metro":
			for lado: float in [0.0, 1.0]:
				_pol([Vector2(absf(lado - 0.12), 0.14), Vector2(absf(lado - 0.32), 0.1), Vector2(absf(lado - 0.16), 0.9), Vector2(absf(lado - 0.04), 0.7)], Color(0.1, 0.08, 0.1))
		"a_prensa":
			_pol([Vector2(0.16, 0.24), Vector2(0.84, 0.24), Vector2(0.84, 0.08), Vector2(0.16, 0.08)], detalhe)
		"pro_morto":
			if forma < 2:
				_pol([Vector2(0.14, 0.28), Vector2(0.26, 0.06), Vector2(0.74, 0.06), Vector2(0.86, 0.28)], detalhe)
		"brutamontes", "acougueiro":
			_pol([Vector2(0.2, 0.24), Vector2(0.28, 0.08), Vector2(0.72, 0.08), Vector2(0.8, 0.24)], TINTA)
