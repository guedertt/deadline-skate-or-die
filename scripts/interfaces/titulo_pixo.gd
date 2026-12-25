class_name TituloPixo
extends Control
## Letreiro de título na fonte original "Rua Bode" (pincel chato), com contorno grosso e sombra
## dura deslocada, como xerox de fanzine fora de registro. Os escorridos de tinta (estilo
## pixação da v2) continuam disponíveis, mas desligados por padrão.

## Escrever aqui já mede e redesenha.
var texto := "":
	set(novo):
		texto = novo.to_upper()
		_medir()
		queue_redraw()
var tamanho := 72
var cor := Constantes.COR_PAPEL
var cor_contorno := Constantes.COR_PRETO
var escorridos := false
var centralizado := true
var _fonte: Font
var _gotas: Array = []
var _largura_texto := 0.0


static func criar(novo_texto: String, novo_tamanho: int = 72, nova_cor: Color = Constantes.COR_PAPEL) -> TituloPixo:
	var t := TituloPixo.new()
	t.tamanho = novo_tamanho
	t.texto = novo_texto
	t.cor = nova_cor
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Diminui a letra até o texto caber em `largura`.
func caber_em(largura: float) -> TituloPixo:
	while custom_minimum_size.x > largura and tamanho > 24:
		tamanho -= 2
		_medir()
	return self


func _medir() -> void:
	_fonte = TemaDaInterface.fonte_pixo()
	var medida := _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho)
	_largura_texto = medida.x
	var contorno := _contorno()
	custom_minimum_size = Vector2(medida.x + contorno * 2.0 + 8.0, _fonte.get_ascent(tamanho) + tamanho * 0.42)
	_gotas.clear()
	if not escorridos:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(texto)
	var quantidade := maxi(1, texto.length() / 3)
	for i in quantidade:
		_gotas.append({
			"x": rng.randf_range(0.04, 0.96) * medida.x,
			"comprimento": rng.randf_range(0.12, 0.38) * tamanho,
			"largura": rng.randf_range(0.045, 0.075) * tamanho,
		})


func _contorno() -> int:
	return maxi(4, int(tamanho * 0.14))


func _draw() -> void:
	if _fonte == null:
		_medir()
	var contorno := _contorno()
	var x := float(contorno) + 4.0
	if centralizado:
		x = (size.x - _largura_texto) * 0.5
	var base := Vector2(x, _fonte.get_ascent(tamanho) + 2.0)
	# Sombra dura deslocada (xerox fora de registro): uma cópia preta e outra no tom da cor.
	var sombra := Vector2(tamanho * 0.07, tamanho * 0.08)
	draw_string_outline(_fonte, base + sombra, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, contorno, cor_contorno)
	draw_string(_fonte, base + sombra, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor_contorno)
	draw_string(_fonte, base + sombra * 0.45, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor.darkened(0.55))
	# Escorridos: contorno primeiro, depois a tinta.
	var topo_gota := base.y - tamanho * 0.08
	for passo in 2:
		var c := cor_contorno if passo == 0 else cor
		var extra := contorno * 0.5 if passo == 0 else 0.0
		for g in _gotas:
			var gx: float = base.x + g["x"]
			var w: float = g["largura"] + extra * 2.0
			draw_rect(Rect2(gx - w * 0.5, topo_gota, w, g["comprimento"]), c)
			draw_circle(Vector2(gx, topo_gota + g["comprimento"]), w * 0.62, c)
	draw_string_outline(_fonte, base, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, contorno, cor_contorno)
	draw_string(_fonte, base, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)

