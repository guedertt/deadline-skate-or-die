class_name AvisoDeAreaProibida
extends Control
## Aviso do HUD quando o jogador sai do bairro e entra na avenida isolada: adesivo piscando em
## vermelho e azul (giroflex) com "VOLTA PRA ÁREA!", a viatura e a contagem regressiva até a
## polícia chegar. A borda da tela pisca nas mesmas cores. Ouve Eventos.area_proibida.

const VERMELHO := Color(0.95, 0.15, 0.2)
const AZUL := Color(0.2, 0.4, 1.0)

## Onde o cartão fica (o HUD entrega o espaço dos avisos de perigo).
var lugar: Control
var _borda: ColorRect
var _cartao: PanelContainer
var _estilo: StyleBoxFlat
var _titulo: TituloPixo
var _contagem: Label
var _legenda: Label
var _icone: TextureRect
var _ativo := false
var _alfa := 0.0
var _ultimo_segundo := -1
var _tempo := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_montar()
	Eventos.area_proibida.connect(_ao_mudar)
	modulate.a = 0.0
	visible = false
	_cartao.visible = false


func _montar() -> void:
	_borda = ColorRect.new()
	_borda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_borda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sombreador := Shader.new()
	sombreador.code = """shader_type canvas_item;
uniform vec4 cor : source_color = vec4(1.0, 0.1, 0.1, 1.0);
uniform float forca = 0.0;
void fragment() {
	vec2 d = abs(UV - vec2(0.5)) * 2.0;
	float borda = smoothstep(0.72, 1.0, max(d.x, d.y));
	COLOR = vec4(cor.rgb, borda * forca);
}"""
	var material := ShaderMaterial.new()
	material.shader = sombreador
	_borda.material = material
	add_child(_borda)

	_cartao = PanelContainer.new()
	_estilo = TemaDaInterface.adesivo(VERMELHO, Constantes.COR_TINTA, 5, 7, -0.1, 5.0)
	_cartao.add_theme_stylebox_override("panel", _estilo)
	_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartao.rotation_degrees = -2.5
	if lugar == null:
		lugar = Control.new()
		lugar.set_anchors_preset(Control.PRESET_CENTER_TOP)
		TemaDaInterface.posicionar_no_centro(lugar, Vector2(-270, 100), Vector2(540, 0))
		add_child(lugar)
	lugar.add_child(_cartao)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartao.add_child(linha)
	_icone = TemaDaInterface.icone("extra_viatura", 50.0)
	_icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(_icone)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 0)
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(coluna)
	_titulo = TemaDaInterface.titulo_pixo("VOLTA PRA ÁREA!", 30, Color.WHITE)
	_titulo.escorridos = false
	_titulo.custom_minimum_size = Vector2(230, 36)
	coluna.add_child(_titulo)
	_legenda = TemaDaInterface.rotulo_marcador("a polícia chega em", 15, Constantes.COR_AMARELO, 6)
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(_legenda)
	_contagem = TemaDaInterface.rotulo_pixo("5", 46, Constantes.COR_AMARELO, 10)
	_contagem.custom_minimum_size = Vector2(50, 0)
	_contagem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_contagem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(_contagem)


func _ao_mudar(ativo: bool, restante: float) -> void:
	_ativo = ativo
	if not ativo:
		_ultimo_segundo = -1
		return
	visible = true
	var segundo := int(ceil(restante))
	if restante <= 0.0:
		_titulo.definir_texto("SAI DAÍ!")
		_legenda.text = "a viatura tá vindo!"
		_contagem.text = "!"
	else:
		_titulo.definir_texto("VOLTA PRA ÁREA!")
		_legenda.text = "a polícia chega em"
		_contagem.text = str(segundo)
	if segundo != _ultimo_segundo:
		_ultimo_segundo = segundo
		# Pulinho do número a cada segundo.
		_contagem.pivot_offset = _contagem.size * 0.5
		_contagem.scale = Vector2(1.45, 1.45)
		create_tween().tween_property(_contagem, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_alfa = move_toward(_alfa, 1.0 if _ativo else 0.0, delta * 5.0)
	modulate.a = _alfa
	_cartao.modulate.a = _alfa
	_cartao.position.x = (lugar.size.x - _cartao.size.x) * 0.5
	if _alfa <= 0.0:
		visible = false
		_cartao.visible = false
		return
	_cartao.visible = true
	_tempo += delta
	# Giroflex: alterna vermelho/azul.
	var vermelho := fmod(_tempo * 3.0, 2.0) < 1.0
	var cor := VERMELHO if vermelho else AZUL
	_estilo.bg_color = cor
	(_borda.material as ShaderMaterial).set_shader_parameter("cor", cor)
	(_borda.material as ShaderMaterial).set_shader_parameter("forca", 0.45 + 0.2 * sin(_tempo * 12.0))
	_cartao.pivot_offset = _cartao.size * 0.5
	_cartao.rotation_degrees = -2.5 + sin(_tempo * 9.0) * 1.2
