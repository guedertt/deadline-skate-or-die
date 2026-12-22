// Poças tóxicas e ácido: superfície animada e brilhante.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;

uniform vec4 cor_base : source_color = vec4(0.35, 0.85, 0.15, 1.0);
uniform vec4 cor_brilho : source_color = vec4(0.85, 1.0, 0.4, 1.0);
uniform float velocidade = 1.2;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 p = floor(UV * 16.0 + vec2(TIME * velocidade, TIME * velocidade * 0.6));
	float n = hash(p);
	float bolhas = step(0.93, hash(floor(UV * 24.0) + floor(TIME * 3.0)));
	vec3 cor = mix(cor_base.rgb, cor_brilho.rgb, n * 0.5 + bolhas);
	ALBEDO = cor;
	EMISSION = cor * 0.4;
}
