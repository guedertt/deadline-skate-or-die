shader_type spatial;
// Silhueta de xerox (skatista bloqueado na seleção): preto chapado, granulado de cópia
// estourada e um contorno claro de papel nas bordas.
render_mode unshaded, cull_back;

uniform vec4 cor_tinta : source_color = vec4(0.03, 0.03, 0.035, 1.0);
uniform vec4 cor_papel : source_color = vec4(0.93, 0.9, 0.82, 1.0);

float ruido(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 grao = floor(FRAGCOORD.xy / 2.0);
	float n = ruido(grao + floor(TIME * 6.0));
	float borda = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec3 cor = cor_tinta.rgb + vec3(step(0.93, n) * 0.18);
	cor = mix(cor, cor_papel.rgb, step(0.55, borda) * step(0.35, n));
	ALBEDO = cor;
}
