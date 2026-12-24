// Poças tóxicas e ácido: superfície animada e brilhante. Versão do estilo Bonito: lisa, molhada e com bolhas redondas.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

uniform vec4 cor_base : source_color = vec4(0.35, 0.85, 0.15, 1.0);
uniform vec4 cor_brilho : source_color = vec4(0.85, 1.0, 0.4, 1.0);
uniform float velocidade = 1.2;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * 9.0 + vec2(TIME * velocidade, TIME * velocidade * 0.6) * 0.3;
	float n = ruido(p) * 0.65 + ruido(p * 2.3 + 5.0) * 0.35;
	vec2 c = floor(UV * 11.0);
	float vida = fract(TIME * 0.6 + hash(c) * 9.0);
	float d = distance(fract(UV * 11.0), vec2(0.5)) / 0.42;
	float bolha = smoothstep(vida - 0.2, vida - 0.06, d) * (1.0 - smoothstep(vida - 0.05, vida, d)) * step(0.55, hash(c + 3.0));
	vec3 cor = mix(cor_base.rgb, cor_brilho.rgb, n * 0.55 + bolha);
	ALBEDO = cor * 0.7;
	EMISSION = cor * 0.75;
	ROUGHNESS = 0.07;
	vec3 px = dFdx(VERTEX);
	vec3 py = dFdy(VERTEX);
	vec3 a = cross(py, NORMAL);
	vec3 b = cross(NORMAL, px);
	float det = dot(px, a);
	float altura = n * 0.09 + bolha * 0.03;
	NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dFdx(altura) * a + dFdy(altura) * b));
}
