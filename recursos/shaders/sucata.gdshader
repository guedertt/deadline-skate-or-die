shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Peças de sucata da interface: perspectiva própria (cada peça tem o seu ponto de fuga, mesmo várias na
// mesma foto) e luz por face, contada aqui para a foto e o desenho ao vivo saírem idênticos.

uniform sampler2D figura : filter_nearest, repeat_disable;
uniform bool tem_figura = false;
instance uniform vec3 centro = vec3(0.0);
instance uniform float escala = 1.0;
instance uniform float distancia = 600.0;
instance uniform vec4 tinta : instance_index(3) = vec4(1.0);
instance uniform vec4 lado : instance_index(4) = vec4(0.0);
instance uniform float chapada : instance_index(5) = 0.0;
instance uniform float cinza : instance_index(6) = 0.0;
instance uniform float brilho : instance_index(7) = 1.0;
instance uniform float faixa : instance_index(8) = -99999.0;

varying flat vec3 face;
varying flat float frente;
varying vec2 lugar;

const vec3 LUZ = vec3(-0.459, 0.699, 0.549);

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - centro;
	float d = distancia * escala;
	p.xy *= d / (d - p.z);
	lugar = p.xy / escala;
	face = normalize(mat3(MODEL_MATRIX) * NORMAL);
	frente = NORMAL.z;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(centro + p, 1.0);
}

vec3 para_linear(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

void fragment() {
	vec3 cor = (chapada > 0.5 ? vec3(1.0) : COLOR.rgb) * tinta.rgb;
	if (tem_figura) {
		vec4 f = texture(figura, UV);
		if (f.a < 0.5) {
			discard;
		}
		cor = f.rgb * tinta.rgb;
	}
	if (chapada < 0.5) {
		if (lado.a > 0.5 && frente < 0.5) {
			cor = lado.rgb;
		}
		vec3 n = normalize(face);
		float l = 0.36 + 0.76 * max(dot(n, LUZ), 0.0);
		cor *= l * mix(vec3(0.94, 0.94, 1.08), vec3(1.0, 1.0, 0.97), clamp(l, 0.0, 1.0));
		// Contraluz verde fraca, vinda de baixo à direita.
		cor += vec3(0.42, 0.62, 0.05) * max(dot(n, vec3(0.68, -0.7, 0.2)), 0.0) * 0.16;
		// Reflexo que corre pelas faces quando a peça é escolhida.
		cor *= brilho + 0.42 * smoothstep(46.0, 0.0, abs(lugar.x - lugar.y * 0.7 - faixa));
	}
	else {
		cor *= brilho;
	}
	cor = mix(cor, vec3(dot(cor, vec3(0.3, 0.59, 0.11))) * 0.8, cinza);
	ALBEDO = para_linear(clamp(cor, 0.0, 1.0));
}
