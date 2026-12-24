class_name BarraDeTempo
extends Control
## Barra de tempo da fase (embaixo do mini planeta). Lê o relógio real do GerenciadorDeFases:
## - ANOITECENDO: enche de 0 a 100% em verde ácido (progresso_do_tempo), com o tempo da fase
##   em MM:SS, a hora do dia (FIM DE TARDE → ANOITECENDO → NOITE) e as marcas do mini-chefe
##   (na fração da fase) e do chefe final (no fim);
## - CHEFE: some (só a barra de vida do chefe importa);
## - SUFOCO: volta caindo com um baque, contando de 3:00 para trás. A cor avermelha
##   junto com o céu, o vidro do relógio racha a cada ato, e cada baú é uma tampinha na barra.

const ALTURA_BARRA := 15.0
const INCLINACAO := 9.0

var _tempo: Label
var _etapa: Label
var _barra: Control
var _fase: GerenciadorDeFases
var _valor := 0.0
var _cor := Constantes.COR_VERDE_ACIDO
var _marca_minichefe := -1.0
const COR_DO_SUFOCO := [Color(1.0, 0.5, 0.1), Color(0.96, 0.2, 0.1), Color(0.85, 0.03, 0.08)]

## A barra está escondida por causa do chefe.
var escondida := false
var _tampinhas := false
## Rachaduras no vidro: uma por ato do Sufoco.
var rachaduras := 0
var _vidro: Control
var _casa := Vector2.INF
var _espera := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.add_theme_constant_override("separation", 1)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(coluna)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(linha)
	_tempo = TemaDaInterface.rotulo_xerox("00:00", 26, Constantes.COR_PAPEL, 3)
	linha.add_child(_tempo)
	_vidro = Control.new()
	_vidro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vidro.show_behind_parent = true
	_vidro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vidro.draw.connect(_desenhar_vidro)
	_tempo.add_child(_vidro)
	_etapa = TemaDaInterface.rotulo_pixo("FIM DE TARDE", 15, Constantes.COR_VERDE_ACIDO, 5)
	_etapa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_etapa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_etapa.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_etapa.clip_text = true
	linha.add_child(_etapa)
	_barra = Control.new()
	_barra.custom_minimum_size = Vector2(0, ALTURA_BARRA + 6)
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra.draw.connect(_desenhar_barra)
	coluna.add_child(_barra)


func _process(delta: float) -> void:
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = 0.1
	if _fase == null or not is_instance_valid(_fase):
		_fase = get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	if _fase == null or _fase.fase == null:
		return
	_atualizar(_fase)


static func mm_ss(segundos: float) -> String:
	var s := maxi(int(segundos), 0)
	return "%02d:%02d" % [s / 60, s % 60]


## Nome da hora do dia conforme o progresso da fase (o céu segue o mesmo relógio).
static func nome_da_hora(progresso: float, fracao_minichefe: float) -> String:
	if progresso < 0.3:
		return "FIM DE TARDE"
	if progresso < fracao_minichefe:
		return "ANOITECENDO"
	return "NOITE"


func _atualizar(g: GerenciadorDeFases) -> void:
	_tempo.text = mm_ss(g.tempo_da_fase())
	_marca_minichefe = g.fase.fracao_minichefe
	_tampinhas = false
	if g.etapa == GerenciadorDeFases.Etapa.CHEFE:
		escondida = true
		visible = false
		return
	if escondida:
		escondida = false
		_cair()
	match g.etapa:
		GerenciadorDeFases.Etapa.ANOITECENDO:
			_valor = g.progresso_do_tempo()
			_cor = Constantes.COR_VERDE_ACIDO
			_etapa.text = nome_da_hora(_valor, g.fase.fracao_minichefe)
			_etapa.add_theme_color_override("font_color", Constantes.COR_VERDE_ACIDO)
		GerenciadorDeFases.Etapa.BONUS:
			_valor = g.progresso_do_tempo()
			_cor = Constantes.COR_CIANO
			_marca_minichefe = -1.0
			if g.bonus:
				_tempo.text = mm_ss(g.bonus.restante)
				_etapa.text = g.bonus.texto_do_progresso()
			_etapa.add_theme_color_override("font_color", Constantes.COR_CIANO)
		GerenciadorDeFases.Etapa.SUFOCO:
			_valor = clampf(g.tempo_sufoco / GerenciadorDeFases.DURACAO_SUFOCO, 0.0, 1.0)
			_cor = cor_do_sufoco(_valor)
			_marca_minichefe = -1.0
			_tampinhas = true
			var falta := int(ceilf(GerenciadorDeFases.DURACAO_SUFOCO - g.tempo_sufoco))
			_tempo.text = "%d:%02d" % [falta / 60, falta % 60]
			_etapa.text = "SUFOCO"
			_rachar(g.dificuldade.ato())
			_etapa.add_theme_color_override("font_color", _cor.lerp(Constantes.COR_PAPEL, 0.55))
	_barra.queue_redraw()


## Laranja → vermelho → sangue de tinta conforme o sufoco passa (0 a 1).
static func cor_do_sufoco(progresso: float) -> Color:
	var p := clampf(progresso, 0.0, 1.0) * 2.0
	return (COR_DO_SUFOCO[0] as Color).lerp(COR_DO_SUFOCO[1], p) if p < 1.0 else (COR_DO_SUFOCO[1] as Color).lerp(COR_DO_SUFOCO[2], p - 1.0)


## O relógio volta caindo do alto e bate no lugar.
func _cair() -> void:
	visible = true
	if _casa == Vector2.INF:
		_casa = position
	position = _casa + Vector2(0, -_casa.y - 90.0)
	var t := create_tween()
	t.tween_property(self, "position", _casa, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		Audio.tocar("impacto_grave", -2.0, 0.0, 0.8)
		Eventos.tremer_camera.emit(0.25))
	t.tween_property(self, "position", _casa + Vector2(0, -12), 0.08)
	t.tween_property(self, "position", _casa, 0.09)


func _rachar(ato: int) -> void:
	if ato == rachaduras:
		return
	if ato > 1 and ato > rachaduras:
		Audio.tocar("impacto_forte", -6.0, 0.0, 1.5)
		if _casa != Vector2.INF and not Configuracoes.reduzir_efeitos:
			var t := create_tween()
			for d: Vector2 in [Vector2(5, -2), Vector2(-4, 3), Vector2(3, 1), Vector2.ZERO]:
				t.tween_property(self, "position", _casa + d, 0.05)
	rachaduras = ato
	_vidro.queue_redraw()


## Cada ato soma um impacto com rachaduras em estrela; os números continuam legíveis embaixo.
func _desenhar_vidro() -> void:
	var t := _vidro.size
	var pontos := [Vector2(0.86, 0.2), Vector2(0.1, 0.85), Vector2(0.52, 0.5)]
	for k in mini(rachaduras, 3):
		var c := Vector2(pontos[k]) * t
		for i in 6 + k:
			var a := TAU * i / (6.0 + k) + k * 0.7
			var meio := c + Vector2(cos(a), sin(a)) * t.y * (0.24 + 0.1 * ((i * 7 + k) % 3))
			var fim := meio + Vector2(cos(a + 0.5 * (1 if i % 2 else -1)), sin(a + 0.5 * (1 if i % 2 else -1))) * t.y * (0.3 + 0.12 * k)
			_vidro.draw_polyline(PackedVector2Array([c, meio, fim]), Color(0, 0, 0, 0.85), 2.6)
			_vidro.draw_polyline(PackedVector2Array([c, meio, fim]), Color(1.0, 0.93, 0.88, 0.95), 1.4)


func _forma(x0: float, x1: float, y0: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0 + INCLINACAO, y0), Vector2(x1 + INCLINACAO, y0), Vector2(x1, y1), Vector2(x0, y1)])


func _desenhar_barra() -> void:
	var largura := _barra.size.x - INCLINACAO - 6.0
	if largura <= 0.0:
		return
	var y0 := 2.0
	var y1 := y0 + ALTURA_BARRA
	# Sombra deslocada, contorno e fundo.
	_barra.draw_colored_polygon(_forma(4, largura + 4, y0 + 4, y1 + 4), Color(0, 0, 0, 0.6))
	_barra.draw_colored_polygon(_forma(-3, largura + 3, y0 - 3, y1 + 3), Constantes.COR_PRETO)
	_barra.draw_colored_polygon(_forma(0, largura, y0, y1), Color(0.16, 0.16, 0.15))
	var cor := _cor
	if _valor > 0.0:
		_barra.draw_colored_polygon(_forma(0, largura * _valor, y0, y1), cor)
		# Faixa clara de cima (brilho de tinta de xerox).
		_barra.draw_colored_polygon(_forma(0, largura * _valor, y0, y0 + 3), cor.lightened(0.35))
	# Hachuras finas a cada 10% (régua).
	for i in range(1, 10):
		var x := largura * i / 10.0
		_barra.draw_line(Vector2(x + INCLINACAO * 0.4, y0 + 1), Vector2(x + INCLINACAO * 0.25, y0 + 5), Color(0, 0, 0, 0.55), 1.5)
	# Marca do mini-chefe e do chefe final.
	if _marca_minichefe > 0.0:
		_marca(largura * _marca_minichefe, y0, y1, Constantes.COR_PAPEL)
	if not _tampinhas:
		_marca(largura, y0, y1, Constantes.COR_VERMELHO)
		return
	for i in range(1, 7):
		var fracao := i * GerenciadorDeFases.INTERVALO_BAU_SUFOCO / GerenciadorDeFases.DURACAO_SUFOCO
		_tampinha(Vector2(largura * fracao + INCLINACAO * 0.5, (y0 + y1) * 0.5), 6.0 + i * 0.6, _valor >= fracao - 0.001, i)


## Tampinha de garrafa: apagada até o baú cair; as dos baús raros e épicos têm a cor da raridade.
func _tampinha(centro: Vector2, raio: float, aberta: bool, numero: int) -> void:
	var garantida := int(SistemaDeMelhorias.BAUS_DO_SUFOCO[numero - 1]["garantida"])
	var cor: Color = Constantes.COR_PAPEL if garantida == 1 else Constantes.CORES_RARIDADE[garantida]
	if not aberta:
		cor = cor.darkened(0.45)
	var borda := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		borda.append(centro + Vector2(cos(a), sin(a)) * (raio + (1.6 if i % 2 == 0 else 0.0)))
	_barra.draw_circle(centro, raio + 3.0, Constantes.COR_PRETO)
	_barra.draw_colored_polygon(borda, cor)
	_barra.draw_circle(centro, raio * 0.6, cor.darkened(0.25))
	if aberta:
		_barra.draw_circle(centro, raio * 0.28, Color.WHITE)


func _marca(x: float, y0: float, y1: float, cor: Color) -> void:
	var topo := Vector2(x + INCLINACAO, y0 - 4)
	_barra.draw_line(topo, Vector2(x, y1 + 2), Constantes.COR_PRETO, 5.0)
	_barra.draw_line(topo, Vector2(x, y1 + 2), cor, 2.0)
	var losango := PackedVector2Array([topo + Vector2(0, -5), topo + Vector2(5, 0), topo + Vector2(0, 5), topo + Vector2(-5, 0)])
	_barra.draw_colored_polygon(losango, cor)
	losango.append(losango[0])
	_barra.draw_polyline(losango, Constantes.COR_PRETO, 2.0)
