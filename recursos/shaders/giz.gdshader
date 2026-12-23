shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Só o contorno de uma foto (alfa), falhado como risco de giz na cortiça, com umas hachuras leves por dentro.

uniform sampler2D foto : filter_linear, repeat_disable;
uniform vec4 cor : source_color = vec4(0.97, 0.95, 0.88, 1.0);
uniform float grossura = 0.02;

float acaso(vec2 p) {
	return fract(sin(dot(floor(p), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	// Mão tremida: o risco não segue a borda certinho.
	vec2 uv = UV + vec2(sin(UV.y * 31.0), cos(UV.x * 27.0)) * 0.006;
	float menor = 1.0;
	float maior = 0.0;
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.785398;
		float v = texture(foto, uv + vec2(cos(a), sin(a)) * grossura).a;
		menor = min(menor, v);
		maior = max(maior, v);
	}
	float risco = smoothstep(0.35, 0.65, maior - menor);
	float dentro = texture(foto, uv).a;
	float hachura = step(0.86, fract((UV.x + UV.y) * 11.0)) * dentro * 0.32;
	float falha = mix(0.45, 1.0, acaso(UV * 90.0));
	ALBEDO = cor.rgb;
	ALPHA = cor.a * clamp(max(risco, hachura) * falha, 0.0, 1.0);
}
