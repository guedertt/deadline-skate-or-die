// Shader principal estilo PS1: cores por vértice, sombreamento plano, "tremedeira" de vértices
// (snap em resolução baixa) e granulado de textura procedural no espaço do mundo.
// Com `usar_atlas`, vértices cujo alfa < 1 recebem um ladrilho do atlas do cenário (índice =
// alfa × 16) projetado no espaço do mundo pelo eixo dominante da normal (triplanar simples),
// multiplicado pela cor do vértice. De longe o ladrilho vira cor lisa (sem cintilação).
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;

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

void fragment() {
	vec3 cor = pow(COLOR.rgb, vec3(2.2));
	if (usar_textura) {
		cor *= texture(textura, mix(UV, uv_afim.xy / uv_afim.z, textura_afim)).rgb;
	}
	float grao = intensidade_grao;
	if (usar_atlas && COLOR.a < 0.995) {
		float id = floor(COLOR.a * 16.0 + 0.5);
		vec3 n = abs(normal_mundo);
		vec2 uv;
		if (n.y >= n.x && n.y >= n.z) {
			uv = posicao_mundo.xz;
		} else if (n.x >= n.z) {
			uv = vec2(posicao_mundo.z, -posicao_mundo.y);
		} else {
			uv = vec2(posicao_mundo.x, -posicao_mundo.y);
		}
		vec2 ladrilho = vec2(mod(id, 4.0), floor(id / 4.0));
		vec2 dentro = clamp(fract(uv * escala_atlas), vec2(0.002), vec2(0.998));
		float t = texture(atlas, (ladrilho + dentro) * 0.25).r;
		t = mix(0.85, t, 1.0 - smoothstep(45.0, 95.0, length(VERTEX)));
		cor *= t / 0.85;
		grao *= 0.5;
	}
	float ruido = hash13(floor(posicao_mundo * escala_grao)) * 2.0 - 1.0;
	cor *= 1.0 + ruido * grao;
	cor = mix(cor, vec3(dot(cor, vec3(0.3, 0.55, 0.15))), sem_cor);
	cor *= tinta.rgb;
	ALBEDO = mix(cor, vec3(1.0, 0.95, 0.9), clamp(flash, 0.0, 1.0));
	EMISSION = cor * (emissao + brilho_extra) + vec3(1.0, 0.35, 0.25) * flash * 0.7;
	ROUGHNESS = 1.0;
}
