// Céu procedural: degradê (topo → horizonte → chão), sol/lua, nuvens em movimento (fbm)
// e estrelas à noite. As cores vêm dos dados de cada fase e do clima sorteado.
shader_type sky;

uniform vec3 cor_topo : source_color = vec3(0.18, 0.12, 0.3);
uniform vec3 cor_horizonte : source_color = vec3(1.0, 0.48, 0.22);
uniform vec3 cor_chao : source_color = vec3(0.1, 0.08, 0.07);
uniform vec3 cor_sol : source_color = vec3(1.0, 0.62, 0.35);
uniform vec3 cor_nuvens : source_color = vec3(0.35, 0.25, 0.3);
uniform float cobertura_nuvens : hint_range(0.0, 1.0) = 0.45;
uniform float velocidade_nuvens = 0.006;
uniform float tamanho_sol = 0.035;
uniform float brilho_estrelas : hint_range(0.0, 1.0) = 0.0;
// Fim do Sufoco: as nuvens giram em volta do alto (giro em radianos, vem do jogo).
uniform float redemoinho : hint_range(0.0, 1.0) = 0.0;
uniform float giro = 0.0;
uniform float clarao : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float valor = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 5; i++) {
		valor += ruido(p) * amplitude;
		p *= 2.03;
		amplitude *= 0.5;
	}
	return valor;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float h = d.y;
	vec3 cor = mix(cor_horizonte, cor_topo, smoothstep(-0.02, 0.55, h));
	if (h < 0.0) {
		cor = mix(cor_horizonte, cor_chao, smoothstep(0.0, 0.12, -h));
	}
	// Sol (ou lua) com halo.
	if (LIGHT0_ENABLED) {
		float angulo = acos(clamp(dot(d, LIGHT0_DIRECTION), -1.0, 1.0));
		float disco = smoothstep(tamanho_sol, tamanho_sol * 0.75, angulo);
		float halo = pow(max(dot(d, LIGHT0_DIRECTION), 0.0), 18.0) * 0.45;
		cor += cor_sol * (disco * 2.5 + halo);
	}
	// Estrelas (somente acima do horizonte).
	if (brilho_estrelas > 0.0 && h > 0.0) {
		vec2 grade = floor(d.xz / max(h, 0.15) * 140.0);
		float estrela = step(0.998, hash(grade));
		cor += vec3(estrela) * brilho_estrelas * smoothstep(0.0, 0.3, h);
	}
	// Nuvens projetadas num plano acima da câmera.
	if (h > 0.0) {
		vec2 uv = d.xz / (h + 0.12) * 1.6 + vec2(TIME * velocidade_nuvens, TIME * velocidade_nuvens * 0.4);
		if (redemoinho > 0.0) {
			float a = giro + redemoinho * 3.4 * (1.0 - length(d.xz));
			uv = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * (d.xz / (h + 0.12) * 1.6);
		}
		float n = fbm(uv);
		float mascara = smoothstep(1.0 - cobertura_nuvens, 1.0 - cobertura_nuvens + 0.35, n);
		vec3 tom = mix(cor_nuvens, cor_horizonte * 0.8, 0.35 * (1.0 - h));
		if (LIGHT0_ENABLED) {
			tom += cor_sol * pow(max(dot(d, LIGHT0_DIRECTION), 0.0), 6.0) * 0.5;
		}
		cor = mix(cor, tom, mascara * smoothstep(0.0, 0.18, h) * 0.92);
	}
	cor += vec3(0.75, 0.8, 1.0) * clarao;
	COLOR = cor;
}
