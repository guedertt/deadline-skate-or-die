// Shader principal estilo PS1: cores por vértice, sombreamento plano, "tremedeira" de vértices
// (snap em resolução baixa) e granulado de textura procedural no espaço do mundo.
// Com `usar_atlas`, vértices cujo alfa < 1 recebem um ladrilho do atlas do cenário (índice =
// alfa × 16) projetado no espaço do mundo pelo eixo dominante da normal (triplanar simples),
// multiplicado pela cor do vértice. De longe o ladrilho vira cor lisa (sem cintilação).
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;

#include "res://recursos/shaders/comum_cenario.gdshaderinc"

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
