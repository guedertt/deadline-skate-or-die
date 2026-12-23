shader_type canvas_item;
// Tela de tubo do fliperama em duas camadas: o fundo de fósforo (atrás do texto) e o vidro (na frente, com linhas,
// reflexo e canto escuro). O texto fica no meio, nítido.

uniform bool vidro = false;
uniform vec4 fosforo : source_color = vec4(0.10, 0.32, 0.20, 1.0);
uniform vec2 medida = vec2(860.0, 432.0);
uniform float movimento = 1.0;

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	// Tubo: as bordas são barrigudas e os cantos redondos.
	vec2 b = abs(c) * vec2(1.0 + 0.035 * c.y * c.y, 1.0 + 0.05 * c.x * c.x);
	vec2 q = max(b - vec2(1.0 - 46.0 / medida.x * 2.0, 1.0 - 46.0 / medida.y * 2.0), vec2(0.0)) * medida * 0.5;
	float dentro = 1.0 - smoothstep(44.0, 46.5, length(q));
	float r2 = dot(c, c);
	float linha = 0.5 + 0.5 * cos(UV.y * medida.y * 2.0943951);
	if (!vidro) {
		vec3 cor = fosforo.rgb * (0.52 - 0.24 * r2);
		cor *= 0.86 + 0.14 * linha;
		// Faixa clara que desce devagar e um chiado fraco.
		float faixa = smoothstep(0.16, 0.0, abs(fract(UV.y - TIME * 0.09 * movimento) - 0.5));
		cor += fosforo.rgb * faixa * 0.10 * movimento;
		cor += (acaso(floor(UV * medida * 0.5) + floor(TIME * 20.0 * movimento)) - 0.5) * 0.022;
		COLOR = vec4(cor, dentro);
	} else {
		float escuro = 0.10 * (1.0 - linha) + smoothstep(0.7, 1.95, r2) * 0.55;
		// Reflexo da janela da loja no canto de cima.
		vec2 g = (c - vec2(-0.55 + 0.22 * c.y, -0.66)) / vec2(0.36, 0.2);
		float reflexo = (1.0 - smoothstep(0.75, 1.0, max(abs(g.x), abs(g.y)))) * 0.05;
		float a = max(escuro, reflexo);
		COLOR = vec4(vec3(reflexo > escuro ? 1.0 : 0.0), a * dentro);
	}
}
