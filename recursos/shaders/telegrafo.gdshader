// Aviso visual (telegrafia) dos ataques de chefes e explosões: área no chão que se enche
// conforme o ataque se aproxima. Circular ou retangular.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform bool retangular = false;
instance uniform float progresso = 0.0;
instance uniform vec4 cor : source_color = vec4(1.0, 0.1, 0.05, 0.8);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float borda;
	float preenchimento;
	if (retangular) {
		borda = max(step(0.86, abs(p.x)), step(0.96, abs(p.y)));
		preenchimento = step(UV.y, progresso);
	} else {
		float d = length(p);
		if (d > 1.0) {
			discard;
		}
		borda = step(0.9, d);
		preenchimento = step(d, progresso);
	}
	float pulso = 0.65 + 0.35 * sin(TIME * 16.0);
	ALBEDO = cor.rgb;
	ALPHA = clamp(borda * 0.95 * pulso + preenchimento * 0.45 + 0.1, 0.0, 1.0) * cor.a;
}
