// Telinha da filmadora: olho de peixe, linhas de varredura, chiado e cor lavada de fita gasta.
shader_type canvas_item;

uniform float olho_de_peixe = 0.32;
uniform float chiado : hint_range(0.0, 1.0) = 0.0;
uniform float ruido = 0.07;
uniform float linhas = 150.0;

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float r2 = dot(c, c);
	// Barril: o meio cresce e as bordas encolhem.
	vec2 uv = c * (1.0 + olho_de_peixe * r2) / (1.0 + olho_de_peixe * 1.15) * 0.5 + 0.5;
	float linha = floor(UV.y * linhas);
	float tremor = (acaso(vec2(linha, floor(TIME * 18.0))) - 0.5) * (0.002 + chiado * 0.12);
	// Faixa de fita ruim que sobe devagar.
	float faixa = smoothstep(0.06, 0.0, abs(fract(UV.y + TIME * 0.11) - 0.5));
	uv.x += tremor + faixa * 0.006 * sin(TIME * 40.0 + UV.y * 90.0);
	vec3 cor;
	cor.r = texture(TEXTURE, uv + vec2(0.0035, 0.0)).r;
	cor.g = texture(TEXTURE, uv).g;
	cor.b = texture(TEXTURE, uv - vec2(0.0035, 0.0)).b;
	float luz = dot(cor, vec3(0.3, 0.59, 0.11));
	cor = mix(vec3(luz), cor, 0.86) * vec3(1.05, 1.0, 0.94) + 0.02;
	float g = acaso(floor(UV * vec2(240.0, 150.0)) + floor(TIME * 24.0));
	cor += (g - 0.5) * ruido;
	cor = mix(cor, vec3(g * 0.8), chiado * 0.85);
	cor *= 0.93 + 0.07 * step(0.5, fract(UV.y * linhas));
	cor *= 1.0 - smoothstep(0.75, 1.9, r2) * 0.75;
	COLOR = vec4(cor, 1.0);
}
