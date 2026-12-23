shader_type spatial;
render_mode unshaded, cull_disabled;
// Folha velha pregada no tapume: levemente ondulada, com poucas manchas grandes, duas dobras e borda
// gasta. Só a ponta de baixo, à direita, levanta com o vento; onde tem texto a folha não sai do lugar.

uniform vec4 papel : source_color = vec4(0.86, 0.76, 0.62, 1.0);
uniform vec2 medida = vec2(3.36, 5.3);
uniform float vento : hint_range(0.0, 1.0) = 1.0;

varying vec3 posicao;

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(acaso(i), acaso(i + vec2(1, 0)), f.x), mix(acaso(i + vec2(0, 1)), acaso(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	vec2 canto = vec2(medida.x, -medida.y) * 0.5;
	float k = 1.0 - smoothstep(0.0, 0.85, distance(VERTEX.xy, canto));
	float sopro = 0.5 + vento * (0.32 * sin(TIME * 2.3) + 0.18 * sin(TIME * 5.1 + 1.0));
	VERTEX.z += 0.03 + 0.022 * sin(VERTEX.x * 2.3 + VERTEX.y * 1.1) + k * k * (0.16 + 0.34 * sopro);
	VERTEX.xy += vec2(-0.75, 1.0) * k * k * (0.1 + 0.2 * sopro);
	posicao = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Contas em quadradinhos de 1,5 cm: a borda e as manchas ficam no mesmo grão do resto do jogo.
	vec2 p = floor(UV * medida / 0.015) * 0.015;
	vec2 da_borda = min(p, medida - p);
	float borda = min(da_borda.x, da_borda.y);
	float dente = ruido(p * 7.0) * 0.045 + ruido(p * 23.0) * 0.02;
	if (borda < dente) {
		discard;
	}
	vec3 cor = papel.rgb;
	// Manchas: três no máximo, grandes e quase da cor do papel; a beirada delas é mais escura, como café.
	vec2 torto = vec2(ruido(p * 1.7), ruido(p * 1.7 + 31.0)) + 0.4 * vec2(ruido(p * 4.3 + 7.0), ruido(p * 4.3 + 53.0));
	float m = ruido(p * 0.62 + torto * 0.7 + vec2(3.7, 9.2));
	cor *= 1.0 - 0.1 * smoothstep(0.62, 0.66, m);
	cor *= 1.0 - 0.08 * (smoothstep(0.6, 0.63, m) - smoothstep(0.65, 0.7, m));
	// Borda amarelada.
	cor *= mix(vec3(0.72, 0.6, 0.46), vec3(1.0), smoothstep(0.0, 0.2 + 0.12 * ruido(p * 3.0), borda));
	// Foi dobrada em quatro: um vinco em cada sentido, claro de um lado e escuro do outro.
	vec2 vinco = p - medida * vec2(0.5, 0.52);
	cor *= 1.0 + 0.07 * (smoothstep(0.03, 0.0, abs(vinco.y - 0.02)) - smoothstep(0.03, 0.0, abs(vinco.y + 0.02)));
	cor *= 1.0 + 0.05 * (smoothstep(0.03, 0.0, abs(vinco.x - 0.02)) - smoothstep(0.03, 0.0, abs(vinco.x + 0.02)));
	vec3 n = normalize(cross(dFdx(posicao), dFdy(posicao)));
	n *= sign(n.z);
	cor *= 0.42 + 0.62 * clamp(dot(n, normalize(vec3(-0.45, 0.62, 0.9))) * 1.22, 0.0, 1.15);
	ALBEDO = cor;
}
