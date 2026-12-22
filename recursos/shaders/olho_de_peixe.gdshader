shader_type canvas_item;
// Lente olho de peixe dos vídeos de skate: incha o meio da imagem e escurece a borda.
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_nearest;
uniform float forca = 0.0;

void fragment() {
	vec2 p = SCREEN_UV * 2.0 - 1.0;
	float proporcao = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 q = vec2(p.x * proporcao, p.y);
	float r2 = dot(q, q) / (proporcao * proporcao + 1.0);
	vec2 uv = p * mix(1.0, 0.62 + 0.38 * r2, forca) * 0.5 + 0.5;
	vec3 cor = texture(tela, uv).rgb;
	cor *= 1.0 - forca * smoothstep(0.62, 1.05, r2) * 0.85;
	COLOR = vec4(cor, 1.0);
}
