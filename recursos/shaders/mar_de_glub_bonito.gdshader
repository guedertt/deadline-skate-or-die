// O mar de Glub Cola do mapa da cidade: verde, grosso, devagar. Cor em degraus (sem degradê), manchas de
// espuma e bolhas que incham e estouram, tudo na grade do mundo para ficar com cara de PS1.
// Versão do estilo Bonito: ondas lisas, molhadas, que refletem a lua e a cidade.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

uniform vec4 fundo : source_color = vec4(0.05, 0.2, 0.09, 1.0);
uniform vec4 corpo : source_color = vec4(0.13, 0.42, 0.13, 1.0);
uniform vec4 brilho : source_color = vec4(0.42, 0.85, 0.2, 1.0);
uniform vec4 espuma : source_color = vec4(0.82, 1.0, 0.5, 1.0);
uniform vec4 neblina : source_color = vec4(0.09, 0.1, 0.16, 1.0);
uniform float ritmo = 0.35;

varying vec3 mundo;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1137));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += (ruido(mundo.xz * 0.11 + TIME * ritmo * 0.4) - 0.5) * 1.1;
}

float altura_da_onda(vec2 p, float t) {
	return ruido(p * 0.35 + vec2(t * 0.8, t * 0.5)) * 0.6 + ruido(p * 1.1 - vec2(t * 1.1, t * 0.4)) * 0.28 + ruido(p * 3.1 + t) * 0.12;
}

void fragment() {
	vec2 p = mundo.xz;
	float t = TIME * ritmo;
	float n = ruido(p * 0.13 + vec2(t * 0.5, t * 0.3)) * 0.65 + ruido(p * 0.42 - vec2(t * 0.6, t * 0.2)) * 0.35;
	vec3 cor = mix(fundo.rgb, corpo.rgb, smoothstep(0.2, 0.6, n));
	cor = mix(cor, brilho.rgb, smoothstep(0.455, 0.475, n) * (1.0 - smoothstep(0.485, 0.51, n)) * 0.6);
	float espumado = 0.0;
	vec2 celula = floor(p / 4.0);
	for (int i = 0; i < 2; i++) {
		vec2 c = celula + vec2(float(i) * 37.0, 0.0);
		float vida = fract(TIME * 0.16 + hash(c) * 7.0);
		vec2 centro = (celula + 0.2 + 0.6 * vec2(hash(c + 3.1), hash(c + 8.7))) * 4.0;
		float raio = vida * (0.35 + hash(c + 1.7) * 0.75);
		float d = distance(p, centro);
		espumado = max(espumado, smoothstep(raio - 0.2, raio - 0.05, d) * (1.0 - smoothstep(raio - 0.04, raio, d)) * step(vida, 0.92) * step(0.45, hash(c + 5.0)));
	}
	cor = mix(cor, espuma.rgb, espumado * 0.8);
	float longe = smoothstep(90.0, 230.0, length(VERTEX));
	float e = 0.12;
	float aqui = altura_da_onda(p, t);
	vec2 rampa = vec2(altura_da_onda(p + vec2(e, 0.0), t) - aqui, altura_da_onda(p + vec2(0.0, e), t) - aqui) / e;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-rampa.x * 0.55, 1.0, -rampa.y * 0.55)), 0.0)).xyz);
	ALBEDO = mix(cor, neblina.rgb, longe) * 0.6;
	EMISSION = mix(cor * 0.42, neblina.rgb, longe);
	ROUGHNESS = 0.09;
	SPECULAR = 0.6 * (1.0 - longe);
}
