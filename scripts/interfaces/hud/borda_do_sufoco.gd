class_name BordaDoSufoco
extends ColorRect
## As bordas da tela fechando em vermelho escuro durante o Sufoco, pulsando com a música. Fica atrás do aviso de dano
## (que é mais claro) e nunca chega ao centro. Uma batida sim, outra não: a 204 bpm são 1,7 pulsos por segundo.

const CODIGO := """shader_type canvas_item;
uniform float avanco = 0.0;
uniform float pulso = 0.0;
void fragment() {
	vec2 d = (UV - vec2(0.5)) * 2.0;
	// Beirada irregular, de tinta escorrendo.
	float onda = sin(UV.x * 23.0 + sin(UV.y * 9.0)) * 0.03 + sin(UV.y * 31.0 + UV.x * 7.0) * 0.025;
	float r = length(d * vec2(0.88, 0.94)) + onda;
	float borda = smoothstep(mix(1.15, 0.68, avanco), 1.3, r);
	COLOR = vec4(0.3, 0.0, 0.02, borda * (0.75 * avanco + 0.3 * pulso * avanco));
}"""

var _material := ShaderMaterial.new()


func _init() -> void:
	name = "BordaDoSufoco"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material.shader = Shader.new()
	_material.shader.code = CODIGO
	material = _material
	visible = false


func _process(_delta: float) -> void:
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	var avanco := fase.vermelho_do_sufoco() if fase else 0.0
	visible = avanco > 0.0
	if visible:
		_material.set_shader_parameter("avanco", avanco)
		_material.set_shader_parameter("pulso", 0.0 if Configuracoes.reduzir_efeitos else pulso_da_batida())


## 1 na batida par, caindo até a próxima.
static func pulso_da_batida() -> float:
	return exp(-3.0 * (posmod(Audio.batida_atual, 2) + Audio.fracao_da_batida))
