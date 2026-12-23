shader_type spatial;
render_mode depth_draw_never, cull_back, shadows_disabled;
// A tag sendo pintada: cada ponto aparece quando o jato passa por ele (mapa de tempo de gerar_pixos.py).
uniform sampler2D tinta : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D quando : filter_nearest, repeat_disable;
uniform vec4 cor : source_color = vec4(0.05, 0.045, 0.055, 1.0);
uniform float andou = 0.0;

void fragment() {
	float hora = texture(quando, UV).r;
	ALBEDO = cor.rgb;
	ROUGHNESS = 0.8;
	ALPHA = texture(tinta, UV).a * cor.a * (1.0 - smoothstep(andou - 0.012, andou + 0.004, hora));
}
