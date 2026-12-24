class_name BarraSpray
extends Control
## Barra "pintada com spray": paralelogramo inclinado com contorno de tinta, brilho no topo,
## gomos, escorridos de tinta embaixo e um rastro claro que acompanha a perda (dano recente).
## Usada para vida, XP, Ameaça, chefes e tempo de combo.

var valor := 1.0
var cor := Constantes.COR_VERMELHO
var cor_fundo := Color(0.06, 0.06, 0.06, 0.92)
## Deslocamento horizontal do topo em relação à base (px): dá a inclinação de adesivo.
var inclinacao := 10.0
var contorno := 3.0
var gomos := 0
## Marcas grossas em partes da barra (0 a 1): onde o chefe troca de forma.
var riscos: Array = []
var escorridos := true
var piscar := false
var _fantasma := 1.0
var _espera_fantasma := 0.0
var _gotas: Array = []
var _primeira := true


static func criar(nova_cor: Color, tamanho: Vector2, novos_gomos := 0, nova_inclinacao := 10.0) -> BarraSpray:
	var b := BarraSpray.new()
	b.cor = nova_cor
	b.custom_minimum_size = tamanho
	b.gomos = novos_gomos
	b.inclinacao = nova_inclinacao
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = int(nova_cor.to_rgba32()) ^ int(tamanho.x)
	for i in 3:
		b._gotas.append({"x": rng.randf_range(0.1, 0.9), "c": rng.randf_range(0.25, 0.8), "w": rng.randf_range(2.5, 4.0)})
	return b


func definir(atual: float, maximo: float) -> void:
	var novo := clampf(atual / maxf(maximo, 0.0001), 0.0, 1.0)
	# A primeira definição é o estado inicial: sem rastro de "dano".
	if _primeira:
		_primeira = false
		valor = novo
		_fantasma = novo
		queue_redraw()
		return
	if novo < valor:
		_espera_fantasma = 0.35
	else:
		_fantasma = maxf(_fantasma, novo)
	valor = novo
	queue_redraw()


func _process(delta: float) -> void:
	var redesenhar := piscar
	if _fantasma > valor:
		_espera_fantasma -= delta
		if _espera_fantasma <= 0.0:
			_fantasma = move_toward(_fantasma, valor, delta * 0.9)
		redesenhar = true
	elif _fantasma < valor:
		_fantasma = valor
	if redesenhar:
		queue_redraw()


func _forma(x0: float, x1: float, y0: float, y1: float) -> PackedVector2Array:
	var inc := inclinacao * (y1 - y0) / maxf(size.y, 1.0)
	return PackedVector2Array([Vector2(x0 + inc, y0), Vector2(x1 + inc, y0), Vector2(x1, y1), Vector2(x0, y1)])


func _draw() -> void:
	var largura := size.x - inclinacao
	var altura := size.y
	if largura <= 0.0:
		return
	var tinta := Color(0.06, 0.06, 0.06)
	# Sombra e contorno.
	draw_colored_polygon(_forma(4, size.x - inclinacao + 4, 4, altura + 4), Color(0, 0, 0, 0.45))
	draw_colored_polygon(_forma(-contorno, largura + contorno, -contorno, altura + contorno), tinta)
	draw_colored_polygon(_forma(0, largura, 0, altura), cor_fundo)
	# Rastro de dano.
	if _fantasma > valor:
		draw_colored_polygon(_forma(largura * valor, largura * _fantasma, 0, altura), Color(1, 1, 1, 0.85))
	var c := cor
	if piscar:
		c = cor.lerp(Color.WHITE, 0.35 + 0.35 * sin(Time.get_ticks_msec() * 0.012))
	if valor > 0.0:
		var fim := largura * valor
		draw_colored_polygon(_forma(0, fim, 0, altura), c)
		# Sombra embaixo e brilho em cima (volume de tinta).
		draw_colored_polygon(_forma(0, fim, altura * 0.68, altura), c.darkened(0.28))
		draw_colored_polygon(_forma(2, maxf(fim - 4, 2), altura * 0.12, altura * 0.3), Color(1, 1, 1, 0.35))
	# Gomos.
	if gomos > 1:
		for i in range(1, gomos):
			var x := largura * float(i) / gomos
			var p := _forma(x - 1.5, x + 1.5, 0, altura)
			draw_colored_polygon(p, Color(tinta, 0.75))
	for r: float in riscos:
		draw_colored_polygon(_forma(largura * r - 5.0, largura * r + 5.0, -contorno - 3.0, altura + contorno + 3.0), tinta)
		draw_colored_polygon(_forma(largura * r - 2.0, largura * r + 2.0, -contorno - 1.0, altura + contorno + 1.0), Constantes.COR_PAPEL)
	# Escorridos de tinta saindo da parte pintada.
	if escorridos and valor > 0.0:
		for g in _gotas:
			var gx: float = largura * float(g["x"])
			if gx > largura * valor:
				continue
			var comp: float = altura * float(g["c"])
			var w: float = g["w"]
			draw_rect(Rect2(gx - w * 0.5, altura - 1, w, comp), c.darkened(0.28))
			draw_circle(Vector2(gx, altura - 1 + comp), w * 0.7, c.darkened(0.28))
