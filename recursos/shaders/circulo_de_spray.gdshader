shader_type spatial;
// Círculo pintado com spray no chão, em volta dos pés: `progresso` (0 a 1) pinta a volta inteira.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 cor : source_color = vec4(0.69, 1.0, 0.1, 1.0);
uniform float progresso = 0.0;

float ruido(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 p = (floor(UV * 96.0) + 0.5) / 96.0 - 0.5;
	float volta = fract(atan(p.x, p.y) / 6.28318 + 0.62);
	float raio = 0.36 + 0.015 * sin(volta * 19.0) + 0.02 * volta;
	float longe = abs(length(p) - raio);
	float grao = ruido(floor(UV * 96.0));
	float traco = step(longe, 0.024 + 0.012 * grao);
	float nevoa = step(longe, 0.075) * step(0.8, grao);
	// O começo e o fim da volta se cruzam, como quem pinta de uma vez.
	float pintado = step(volta, progresso * 1.02);
	ALBEDO = cor.rgb;
	ALPHA = max(traco, nevoa * 0.8) * pintado * cor.a;
	ALPHA_SCISSOR_THRESHOLD = 0.3;
}
