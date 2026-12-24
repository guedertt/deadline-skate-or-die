// Estilo Bonito do cenário: a mesma malha e a mesma cor por vértice do PS1, com textura de cor, relevo e rugosidade
// para cada ladrilho, chão molhado na chuva e luz com brilho. O EstiloVisual põe este código no lugar do ps1.gdshader.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back, depth_draw_opaque;

#include "res://recursos/shaders/comum_cenario.gdshaderinc"

uniform sampler2DArray bonito_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2DArray bonito_relevo : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
// Opção Textura: 0 baixa (sem relevo), 1 média, 2 alta.
global uniform float detalhe_textura;
// Chão molhado: 0 seco, 1 chuva.
global uniform float molhado;

float ruido_no_chao(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash13(vec3(i, 1.0));
	float b = hash13(vec3(i + vec2(1.0, 0.0), 1.0));
	float c = hash13(vec3(i + vec2(0.0, 1.0), 1.0));
	float d = hash13(vec3(i + vec2(1.0, 1.0), 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec3 cor = pow(COLOR.rgb, vec3(2.2));
	if (usar_textura) {
		cor *= texture(textura, UV).rgb;
	}
	vec3 geometria = normalize(normal_mundo);
	vec3 n = geometria;
	vec3 eixo = abs(geometria);
	float distancia = length(VERTEX);
	float rugoso = usar_atlas ? 0.62 : 0.5;
	float metal = 0.0;
	// O plano em que o material é desenhado: o chão, ou a parede mais próxima.
	vec2 uv;
	vec3 tangente;
	vec3 descida = vec3(0.0, -1.0, 0.0);
	if (eixo.y >= eixo.x && eixo.y >= eixo.z) {
		uv = posicao_mundo.xz;
		tangente = vec3(1.0, 0.0, 0.0);
		descida = vec3(0.0, 0.0, 1.0);
	} else if (eixo.x >= eixo.z) {
		uv = vec2(posicao_mundo.z, -posicao_mundo.y);
		tangente = vec3(0.0, 0.0, 1.0);
	} else {
		uv = vec2(posicao_mundo.x, -posicao_mundo.y);
		tangente = vec3(1.0, 0.0, 0.0);
	}
	if (usar_atlas) {
		// Manchas largas: quebram a repetição e dão idade às superfícies grandes.
		float mancha = ruido_no_chao(uv * 0.21) * 0.6 + ruido_no_chao(uv * 0.93 + 7.0) * 0.4;
		cor *= 0.88 + 0.24 * mancha;
		if (COLOR.a < 0.995) {
			float id = floor(COLOR.a * 16.0 + 0.5);
			float perto = 1.0 - smoothstep(70.0, 150.0, distancia);
			float borrado = detalhe_textura < 0.5 ? 1.6 : 0.0;
			vec3 lugar = vec3(uv * escala_atlas, id);
			cor *= mix(vec3(1.0), texture(bonito_cor, lugar, borrado).rgb / 0.692, perto);
			if (detalhe_textura > 0.5) {
				vec3 relevo = texture(bonito_relevo, lugar).rgb;
				vec2 inclina = (relevo.rg * 2.0 - 1.0) * perto * (detalhe_textura > 1.5 ? 1.0 : 0.7);
				n = normalize(n + tangente * inclina.x + descida * inclina.y);
				rugoso = relevo.b;
			}
			if (id == 6.0 || id == 9.0 || id == 15.0) {
				metal = 0.45 * (1.0 - rugoso);
			}
		}
	}
	float grao = ruido_no_chao(uv * 34.0) * 0.6 + ruido_no_chao(uv * 90.0) * 0.4 - 0.5;
	cor *= 1.0 + grao * intensidade_grao * 1.6 * (1.0 - smoothstep(4.0, 16.0, distancia));
	// Chuva: o chão escurece e junta poça onde é plano.
	if (molhado > 0.0 && usar_atlas) {
		float plano = smoothstep(0.8, 0.97, geometria.y);
		float poca = smoothstep(0.52, 0.62, ruido_no_chao(posicao_mundo.xz * 0.33) * 0.7 + ruido_no_chao(posicao_mundo.xz * 1.3) * 0.3) * plano * molhado;
		cor *= mix(1.0, 0.68, molhado * (0.4 + 0.6 * plano));
		rugoso = mix(rugoso, rugoso * 0.45, molhado * (0.35 + 0.65 * plano));
		rugoso = mix(rugoso, 0.04, poca);
		cor *= 1.0 - 0.4 * poca;
		vec2 onda = vec2(sin(posicao_mundo.x * 9.0 + TIME * 5.0), cos(posicao_mundo.z * 11.0 - TIME * 4.4)) * 0.012;
		n = normalize(mix(n, geometria + vec3(onda.x, 0.0, onda.y), poca));
	}
	cor = mix(cor, vec3(dot(cor, vec3(0.3, 0.55, 0.15))), sem_cor);
	cor *= tinta.rgb;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = mix(cor, vec3(1.0, 0.95, 0.9), clamp(flash, 0.0, 1.0));
	EMISSION = cor * (emissao + brilho_extra) + vec3(1.0, 0.35, 0.25) * flash * 0.7;
	ROUGHNESS = clamp(rugoso, 0.04, 1.0);
	METALLIC = metal;
	SPECULAR = 0.45;
}
