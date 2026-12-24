// O que os estilos PS1 e Bonito têm em comum no cenário: parâmetros do material, tremedeira de vértices e posição no mundo.
// Fator da grade de vértices relativo à global (220 = igual à global; maior = treme menos).
uniform float resolucao_snap = 220.0;
uniform float intensidade_grao : hint_range(0.0, 1.0) = 0.10;
uniform float escala_grao = 3.0;
uniform sampler2D textura : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform bool usar_textura = false;
uniform float emissao = 0.0;
uniform sampler2D atlas : filter_nearest, repeat_disable, hint_default_white;
uniform bool usar_atlas = false;
uniform float escala_atlas = 0.5;

instance uniform float flash = 0.0;
instance uniform vec4 tinta : source_color = vec4(1.0, 1.0, 1.0, 1.0);
instance uniform float brilho_extra = 0.0;
// 1 = preto e branco (ilhas fechadas do mapa da cidade).
instance uniform float sem_cor : hint_range(0.0, 1.0) = 0.0;

// Visual lo-fi (definidos pelas Configuracoes): linhas da grade de vértices (0 = sem tremedeira)
// e quanto a textura entorta no espaço da tela, como no PS1 (0 = correção de perspectiva).
global uniform float grade_vertices;
global uniform float textura_afim;
varying vec3 uv_afim;
varying vec3 posicao_mundo;
varying vec3 normal_mundo;

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	posicao_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	uv_afim = vec3(UV * clip.w, clip.w);
	// Tremedeira: a grade global (visual lo-fi) vezes o fator relativo do material.
	float snap = grade_vertices * (resolucao_snap / 220.0);
	if (snap > 0.0) {
		vec2 grade = vec2(snap * (VIEWPORT_SIZE.x / max(VIEWPORT_SIZE.y, 1.0)), snap);
		clip.xy = round(clip.xy / clip.w * grade) / grade * clip.w;
	}
	// POSITION sempre escrito: escrito só num ramo, o vértice some quando o lo-fi está desligado.
	POSITION = clip;
}
