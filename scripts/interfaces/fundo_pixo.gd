class_name FundoPixo
extends Control
## Muro pichado usado como fundo das telas sobrepostas: tijolos escuros, tags em pixo de várias
## cores e tamanhos, escorridos e respingos de spray. Desenhado uma vez (só redesenha ao mudar
## de tamanho). Determinístico pela `semente`.

const TAGS := ["BODE", "DEADLINE", "SKT", "ZUMBI", "RATA", "CORRE", "MARROM", "TIJOLO", "ZL", "CREW", "OLLIE",
	"RUA", "GOSMA", "VIVOS", "FUGA", "SP", "GRIND", "KICKFLIP", "ZN", "LESTE", "PISTA", "ROLÊ"]

var alfa := 0.94
var semente := 7
var cor_muro := Color(0.11, 0.11, 0.11)


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	draw_rect(area, Color(cor_muro, alfa))
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	# Tijolos.
	var altura_tijolo := 34.0
	var linha := 0
	var y := 0.0
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0, 0, 0, 0.22 * alfa), 2.0)
		var deslocamento := 0.0 if linha % 2 == 0 else 60.0
		var x := deslocamento
		while x < size.x:
			draw_line(Vector2(x, y), Vector2(x, y + altura_tijolo), Color(0, 0, 0, 0.18 * alfa), 2.0)
			x += 120.0
		y += altura_tijolo
		linha += 1
	# Tags em pixo.
	var fonte := TemaDaInterface.fonte_pixacao()
	var quantidade := int(size.x * size.y / 52000.0) + 6
	for i in quantidade:
		var palavra: String = TAGS[rng.randi() % TAGS.size()]
		var tamanho := rng.randi_range(36, 150)
		var cor: Color = Constantes.CORES_SPRAY[rng.randi() % Constantes.CORES_SPRAY.size()]
		cor.a = rng.randf_range(0.14, 0.32) * alfa
		var pos := Vector2(rng.randf_range(-60, size.x), rng.randf_range(40, size.y + 40))
		draw_set_transform(pos, rng.randf_range(-0.14, 0.1), Vector2.ONE)
		draw_string(fonte, Vector2.ZERO, palavra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
		# Escorridos da tag.
		var largura := fonte.get_string_size(palavra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
		for g in rng.randi_range(1, 3):
			var gx := rng.randf_range(0, largura)
			var comprimento := rng.randf_range(0.2, 0.7) * tamanho
			draw_rect(Rect2(gx, -tamanho * 0.1, tamanho * 0.05, comprimento), cor)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Respingos de spray.
	for i in quantidade * 6:
		var cor: Color = Constantes.CORES_SPRAY[rng.randi() % Constantes.CORES_SPRAY.size()]
		cor.a = rng.randf_range(0.1, 0.3) * alfa
		draw_circle(Vector2(rng.randf_range(0, size.x), rng.randf_range(0, size.y)), rng.randf_range(1.5, 5.0), cor)
	# Vinheta: escurece as bordas para o conteúdo central se destacar.
	var faixa := 140.0
	for k in 6:
		var a := 0.07 * alfa
		var r := Rect2(Vector2.ZERO, Vector2(size.x, faixa * (1.0 - k / 6.0)))
		draw_rect(r, Color(0, 0, 0, a))
		draw_rect(Rect2(Vector2(0, size.y - r.size.y), r.size), Color(0, 0, 0, a))
