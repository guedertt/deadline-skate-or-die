// Estilo Bonito dos bonecos: a mesma malha, com trama de tecido, fio de cabelo, couro e gosma molhada calculados no UV
// (metros), com relevo e brilho próprios. O EstiloVisual põe este código no lugar do boneco.gdshader.
// Os tipos de superfície (UV2.x) são os mesmos: ver boneco.gdshader.
shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx, cull_back, depth_draw_opaque;

#include "res://recursos/shaders/comum_boneco.gdshaderinc"

global uniform float detalhe_textura;

float ruido_suave(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), f.x), mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Relevo tirado da altura (em metros), sem precisar de tangente na malha.
vec3 com_relevo(vec3 n, vec3 ponto, float altura) {
	vec3 px = dFdx(ponto);
	vec3 py = dFdy(ponto);
	vec3 a = cross(py, n);
	vec3 b = cross(n, px);
	float det = dot(px, a);
	vec3 rampa = sign(det) * (dFdx(altura) * a + dFdy(altura) * b);
	return normalize(abs(det) * n - rampa);
}

void fragment() {
	int tipo = int(tipo_sujeira.x + 0.5);
	vec3 cor = COLOR.rgb;
	vec2 p = UV;
	float s = semente * 13.0;
	// A trama só aparece quando cabe na tela: de longe vira cor lisa, sem cintilar.
	float perto = 1.0 - smoothstep(0.25, 0.8, max(fwidth(p.x), fwidth(p.y)) * 130.0);
	float emissao = 0.0;
	float altura = 0.0;
	float rugoso = 0.88;
	float metal = 0.0;
	float mancha = ruido_suave(p * 9.0 + s);
	if (tipo == 0 || tipo == 7) {
		// Malha de algodão: fio que passa por cima e por baixo.
		vec2 fio = p * 130.0;
		float cruza = step(0.5, fract((floor(fio.x) + floor(fio.y)) * 0.5));
		float bojo = mix(abs(sin(fio.x * PI)), abs(sin(fio.y * PI)), cruza);
		altura = bojo * 0.0012 * perto + ruido_suave(p * 14.0 + s) * 0.006;
		cor *= 0.95 + 0.1 * bojo * perto + 0.08 * (mancha - 0.5);
		if (tipo == 7) {
			vec2 xadrez = smoothstep(vec2(0.46), vec2(0.5), fract(p * 40.0 / 6.0)) * (1.0 - smoothstep(vec2(0.96), vec2(1.0), fract(p * 40.0 / 6.0)));
			cor *= 1.0 - 0.24 * xadrez.x - 0.24 * xadrez.y + 0.1 * xadrez.x * xadrez.y;
		}
	} else if (tipo == 2) {
		// Jeans: sarja na diagonal, desbotada nas dobras.
		float sarja = abs(sin((p.x + p.y) * 200.0));
		altura = sarja * 0.0012 * perto + ruido_suave(p * 12.0 + s) * 0.008;
		cor *= 0.9 + 0.16 * sarja * perto + 0.22 * (mancha - 0.4);
		rugoso = 0.8;
	} else if (tipo == 3) {
		vec4 e = texture(estampas, UV);
		cor = mix(cor, e.rgb, step(0.5, e.a));
		rugoso = mix(0.88, 0.6, step(0.5, e.a));
	} else if (tipo == 4) {
		float noite_zumbi = noite * step(0.5, zumbi);
		cor = mix(cor, vec3(0.72, 1.0, 0.22), noite_zumbi * 0.75);
		emissao = brilho_olhos + noite_zumbi * 3.0;
		rugoso = 0.12;
	} else if (tipo == 5) {
		float caroco = ruido_suave(p * 45.0 + s);
		cor *= 0.75 + 0.5 * caroco;
		altura = caroco * 0.006;
		rugoso = 0.3;
	} else if (tipo == 6) {
		float fios = ruido_suave(vec2(p.x * 170.0, p.y * 7.0) + s);
		cor *= 0.8 + 0.34 * mix(0.5, fios, perto);
		altura = fios * 0.003 * perto;
		rugoso = 0.5;
	} else if (tipo == 1) {
		cor *= 0.96 + 0.08 * mancha;
		altura = ruido_suave(p * 60.0 + s) * 0.0008 * perto + step(0.5, zumbi) * mancha * 0.008;
		rugoso = mix(0.58, 0.5, zumbi);
	} else if (tipo == 8) {
		altura = ruido_suave(p * 70.0 + s) * 0.0012 * perto;
		rugoso = 0.6;
	} else if (tipo == 9) {
		float risco = ruido_suave(vec2(p.x * 12.0, p.y * 150.0) + s);
		cor *= 0.92 + 0.12 * risco * perto;
		rugoso = 0.28 + 0.2 * mancha;
		metal = 0.45;
	} else if (tipo == 10) {
		// Gosma: molhada, com bolha andando devagar.
		float bolha = ruido_suave(p * 16.0 + vec2(TIME * 0.12, -TIME * 0.3) + s);
		cor *= 0.85 + 0.35 * bolha;
		altura = bolha * 0.02;
		emissao = 0.35;
		rugoso = 0.08;
	} else if (tipo == 11) {
		vec2 fio = p * 70.0;
		altura = mix(abs(sin(fio.x * PI)), abs(sin(fio.y * PI)), step(0.5, fract((floor(fio.x) + floor(fio.y)) * 0.5))) * 0.002 * perto + mancha * 0.01;
		cor *= 0.84 + 0.3 * mancha;
	} else if (tipo == 12) {
		float veio = ruido_suave(vec2(p.x * 90.0, p.y * 6.0) + s);
		cor *= 0.72 + 0.46 * veio;
		altura = veio * 0.004 * perto;
		rugoso = 0.75;
	} else if (tipo == 13) {
		cor *= 0.94 + 0.12 * mancha;
		altura = mancha * 0.004;
		rugoso = 0.2;
	} else if (tipo == 14) {
		float bolha = ruido_suave(p * 20.0 + vec2(0.0, -TIME * 0.4) + s);
		cor *= 0.8 + 0.4 * bolha;
		altura = bolha * 0.012;
		emissao = 0.22 + brilho_extra * 5.0;
		rugoso = 0.1;
	} else if (tipo == 15) {
		altura = ruido_suave(p * 60.0 + s) * 0.0015 * perto;
		rugoso = 0.45;
	} else if (tipo == 16) {
		float brasa = ruido_suave(p * 26.0 + vec2(0.0, TIME * 0.15) + s);
		cor *= 0.4 + 1.0 * brasa;
		emissao = 1.1 + 0.3 * sin(TIME * 2.0 + UV.y * 9.0);
		rugoso = 1.0;
	}
	float suj = clamp(tipo_sujeira.y + sujeira * 0.45, 0.0, 1.0);
	if (suj > 0.0 && tipo != 4) {
		float onde = ruido_suave(p * 13.0 + s * 1.7) * 0.7 + ruido_suave(p * 37.0 + s) * 0.3;
		vec3 cor_suja = mix(vec3(0.32, 0.27, 0.2), vec3(0.25, 0.3, 0.18), zumbi);
		float quanto = smoothstep(1.0 - suj * 0.62, 1.12 - suj * 0.62, onde);
		cor = mix(cor, cor * cor_suja * 2.0, quanto * 0.45);
		rugoso = mix(rugoso, 0.9, quanto * 0.6);
	}
	cor *= tinta.rgb;
	if (altura != 0.0 && detalhe_textura > 0.5) {
		NORMAL = com_relevo(NORMAL, VERTEX, altura);
	}
	ALBEDO = mix(cor, vec3(1.0, 0.95, 0.9), clamp(flash, 0.0, 1.0));
	EMISSION = cor * (emissao + brilho_extra) + vec3(1.0, 0.35, 0.25) * flash * 0.7;
	ROUGHNESS = rugoso;
	METALLIC = metal;
	SPECULAR = 0.45;
	RIM = 0.18;
	RIM_TINT = 0.6;
}
