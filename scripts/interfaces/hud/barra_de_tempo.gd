class_name BarraDeTempo
extends Control
## Barra de tempo da fase (embaixo do mini planeta). Lê o relógio real do GerenciadorDeFases:
## - ANOITECENDO: enche de 0 a 100% em verde ácido (progresso_do_tempo), com o tempo da fase
##   em MM:SS, a hora do dia (FIM DE TARDE → ANOITECENDO → NOITE) e as marcas do mini-chefe
##   (na fração da fase) e do chefe final (no fim);
## - CHEFE: barra cheia piscando, "MADRUGADA — CHEFE!";
## - SUFOCO: vira vermelha e enche até o amanhecer, mostrando quanto falta.

const ALTURA_BARRA := 15.0
const INCLINACAO := 9.0

var _tempo: Label
var _etapa: Label
var _barra: Control
var _fase: GerenciadorDeFases
var _valor := 0.0
var _cor := Constantes.COR_VERDE_ACIDO
var _marca_minichefe := -1.0
var _piscar := false
var _relogio := 0.0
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
	_relogio += delta
	if _piscar:
		_barra.queue_redraw()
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
	_piscar = false
	match g.etapa:
		GerenciadorDeFases.Etapa.ANOITECENDO:
			_valor = g.progresso_do_tempo()
			_cor = Constantes.COR_VERDE_ACIDO
			_etapa.text = nome_da_hora(_valor, g.fase.fracao_minichefe)
			_etapa.add_theme_color_override("font_color", Constantes.COR_VERDE_ACIDO)
		GerenciadorDeFases.Etapa.CHEFE:
			_valor = 1.0
			_cor = Constantes.COR_VERDE_ACIDO
			_piscar = true
			_etapa.text = "MADRUGADA — CHEFE!"
			_etapa.add_theme_color_override("font_color", Constantes.COR_VERMELHO)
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
			_cor = Constantes.COR_VERMELHO
			_marca_minichefe = -1.0
			_tempo.text = mm_ss(GerenciadorDeFases.DURACAO_SUFOCO - g.tempo_sufoco)
			_etapa.text = "SUFOCO — ATÉ AMANHECER"
			_etapa.add_theme_color_override("font_color", Constantes.COR_VERMELHO)
	_barra.queue_redraw()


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
	if _piscar and fmod(_relogio, 0.6) < 0.3:
		cor = Constantes.COR_VERMELHO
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
	_marca(largura, y0, y1, Constantes.COR_VERMELHO)


func _marca(x: float, y0: float, y1: float, cor: Color) -> void:
	var topo := Vector2(x + INCLINACAO, y0 - 4)
	_barra.draw_line(topo, Vector2(x, y1 + 2), Constantes.COR_PRETO, 5.0)
	_barra.draw_line(topo, Vector2(x, y1 + 2), cor, 2.0)
	var losango := PackedVector2Array([topo + Vector2(0, -5), topo + Vector2(5, 0), topo + Vector2(0, 5), topo + Vector2(-5, 0)])
	_barra.draw_colored_polygon(losango, cor)
	losango.append(losango[0])
	_barra.draw_polyline(losango, Constantes.COR_PRETO, 2.0)
