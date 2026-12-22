// Shader dos bonecos geométricos (humanos e zumbis da direção de arte v4, ver CorpoGeometrico).
// Cor por vértice + "textura" de baixa resolução calculada no UV (texels de ~2,5 cm): granulado,
// trama de jeans, xadrez de flanela, fios de cabelo, sujeira em manchas. Estampas (caveira, raio,
// número...) vêm de um atlas de pixel art. Visual PS1: vértices tremidos e luz com contorno suave.
//   COLOR.rgb = cor da peça
//   UV        = coordenadas da superfície em metros (ou do atlas, nas estampas)
//   UV2.x     = tipo (0 tecido, 1 pele, 2 jeans, 3 estampa, 4 olho, 5 ferida, 6 cabelo, 7 xadrez,
//               8 borracha, 9 metal, 10 gosma)
//   UV2.y     = sujeira local (0–1)
shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, cull_back, depth_draw_opaque;

// Fator da grade de vértices relativo à global (220 = igual à global; maior = treme menos).
uniform float resolucao_snap = 300.0;
uniform float intensidade_grao : hint_range(0.0, 1.0) = 0.07;
// Texels por metro da "textura" calculada (baixa resolução de propósito).
uniform float texels_por_metro = 40.0;
uniform sampler2D estampas : source_color, filter_nearest, repeat_disable, hint_default_transparent;
// 0 vivo, 1 zumbi (olhos acendem de noite, sujeira mais escura e esverdeada).
uniform float zumbi : hint_range(0.0, 1.0) = 0.0;
uniform float sujeira : hint_range(0.0, 1.0) = 0.0;
uniform float brilho_olhos = 0.0;
uniform float semente = 0.0;

instance uniform float flash = 0.0;
instance uniform vec4 tinta : source_color = vec4(1.0, 1.0, 1.0, 1.0);
instance uniform float brilho_extra = 0.0;

global uniform float grade_vertices;
global uniform float noite;

varying vec2 tipo_sujeira;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	tipo_sujeira = UV2;
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	float snap = grade_vertices * (resolucao_snap / 220.0);
	if (snap > 0.0) {
		vec2 grade = vec2(snap * (VIEWPORT_SIZE.x / max(VIEWPORT_SIZE.y, 1.0)), snap);
		clip.xy = round(clip.xy / clip.w * grade) / grade * clip.w;
	}
	POSITION = clip;
}

void fragment() {
	int tipo = int(tipo_sujeira.x + 0.5);
	vec3 cor = COLOR.rgb;
	vec2 texel = floor(UV * texels_por_metro);
	float h = hash12(texel + semente * 13.0);
	float emissao = 0.0;
	float grao = intensidade_grao;
	if (tipo == 2) {
		// Jeans: trama diagonal clara/escura.
		float trama = step(0.5, fract((texel.x + texel.y) * 0.5));
		cor *= 0.9 + 0.12 * trama;
		grao *= 1.4;
	} else if (tipo == 3) {
		vec4 e = texture(estampas, UV);
		cor = mix(cor, e.rgb, step(0.5, e.a));
		grao *= 0.6;
	} else if (tipo == 4) {
		// Olho: zumbi brilha (e acende em verde ácido de noite, para a horda ser legível no escuro).
		float noite_zumbi = noite * step(0.5, zumbi);
		cor = mix(cor, vec3(0.72, 1.0, 0.22), noite_zumbi * 0.75);
		emissao = brilho_olhos + noite_zumbi * 3.0;
		grao = 0.0;
	} else if (tipo == 5) {
		// Ferida: vermelho escuro com coágulos.
		cor *= 0.75 + 0.5 * h;
	} else if (tipo == 6) {
		// Cabelo: fios em faixas.
		cor *= 0.82 + 0.22 * step(0.5, fract(texel.x * 0.5 + h * 0.3));
	} else if (tipo == 7) {
		// Xadrez de flanela: listras escuras cruzadas.
		vec2 xadrez = step(vec2(0.5), fract(texel / 6.0));
		cor *= 1.0 - 0.22 * xadrez.x - 0.22 * xadrez.y + 0.1 * xadrez.x * xadrez.y;
	} else if (tipo == 1) {
		// Pele: lisa (o granulado fica para a roupa).
		grao *= 0.4;
	} else if (tipo == 9) {
		grao *= 0.5;
	} else if (tipo == 10) {
		emissao = 0.35;
	}
	cor *= 1.0 + (h - 0.5) * grao * 2.0;
	// Sujeira em manchas de texels maiores (mais escura e esverdeada nos zumbis).
	float suj = clamp(tipo_sujeira.y + sujeira * 0.45, 0.0, 1.0);
	if (suj > 0.0 && tipo != 4) {
		float mancha = hash12(floor(UV * texels_por_metro * 0.5) + semente);
		vec3 cor_suja = mix(vec3(0.32, 0.27, 0.2), vec3(0.25, 0.3, 0.18), zumbi);
		cor = mix(cor, cor * cor_suja * 2.0, step(1.0 - suj * 0.5, mancha) * 0.35);
	}
	cor *= tinta.rgb;
	ALBEDO = mix(cor, vec3(1.0, 0.95, 0.9), clamp(flash, 0.0, 1.0));
	EMISSION = cor * (emissao + brilho_extra) + vec3(1.0, 0.35, 0.25) * flash * 0.7;
	ROUGHNESS = 1.0;
}
