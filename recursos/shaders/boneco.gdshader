// Shader dos bonecos geométricos (humanos e zumbis da direção de arte v4, ver CorpoGeometrico).
// Cor por vértice + "textura" de baixa resolução calculada no UV (texels de ~2,5 cm): granulado,
// trama de jeans, xadrez de flanela, fios de cabelo, sujeira em manchas. Estampas (caveira, raio,
// número...) vêm de um atlas de pixel art. Visual PS1: vértices tremidos e luz com contorno suave.
//   COLOR.rgb = cor da peça
//   UV        = coordenadas da superfície em metros (ou do atlas, nas estampas)
//   UV2.x     = tipo (0 tecido, 1 pele, 2 jeans, 3 estampa, 4 olho, 5 ferida, 6 cabelo, 7 xadrez,
//               8 borracha, 9 metal, 10 gosma, 11 pano, 12 madeira, 13 plástico, 14 garganta, 15 borracha que respira,
//               16 brasa)
//   UV2.y     = sujeira local (0–1)
shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, cull_back, depth_draw_opaque;

#include "res://recursos/shaders/comum_boneco.gdshaderinc"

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
		// Ferida: gosma velha, com caroços.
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
	} else if (tipo == 11) {
		// Pano grosso ou papel: trama de xadrez miúdo.
		cor *= 0.9 + 0.14 * step(0.5, fract((texel.x + texel.y) * 0.5)) * step(0.3, h);
	} else if (tipo == 12) {
		// Madeira e palha: veio comprido.
		cor *= 0.78 + 0.32 * hash12(vec2(texel.x, floor(texel.y * 0.2)) + semente);
	} else if (tipo == 13) {
		// Plástico esticado: brilho duro em cima.
		cor *= 0.88 + 0.3 * step(0.93, fract(UV.x * 1.7 + UV.y * 0.6));
		grao *= 0.3;
	} else if (tipo == 14) {
		// Garganta, papo e veias de Glub: acendem com o preparo do golpe.
		emissao = 0.22 + brilho_extra * 5.0;
	} else if (tipo == 15) {
		grao *= 0.6;
	} else if (tipo == 16) {
		// Brasa por dentro.
		cor *= 0.55 + 0.75 * h;
		emissao = 1.1 + 0.3 * sin(TIME * 2.0 + UV.y * 9.0);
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
