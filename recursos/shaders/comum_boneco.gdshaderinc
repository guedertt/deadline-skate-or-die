// O que os estilos PS1 e Bonito têm em comum nos bonecos: parâmetros do material e tremedeira de vértices.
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
	if (UV2.x > 14.5 && UV2.x < 15.5) {
		// Máscara e mangueira que respiram: enchem e murcham devagar.
		VERTEX += NORMAL * 0.014 * sin(TIME * 2.4);
	}
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	float snap = grade_vertices * (resolucao_snap / 220.0);
	if (snap > 0.0) {
		vec2 grade = vec2(snap * (VIEWPORT_SIZE.x / max(VIEWPORT_SIZE.y, 1.0)), snap);
		clip.xy = round(clip.xy / clip.w * grade) / grade * clip.w;
	}
	POSITION = clip;
}
