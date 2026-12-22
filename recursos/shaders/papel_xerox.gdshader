shader_type canvas_item;
// Folha de zine xerocada: papel amarelado, pontinhos de toner, manchas de cópia gasta nas
// bordas, a dobra do meio e uma faixa de "cópia torta" escura numa das laterais.

uniform vec4 cor_papel : source_color = vec4(0.93, 0.9, 0.82, 1.0);
uniform vec4 cor_toner : source_color = vec4(0.06, 0.06, 0.07, 1.0);
uniform float semente = 3.0;

float ruido(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233)) + semente) * 43758.5453);
}

float ruido_suave(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ruido(i), ruido(i + vec2(1, 0)), f.x), mix(ruido(i + vec2(0, 1)), ruido(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 uv = UV;
	vec3 cor = cor_papel.rgb;
	// Variação do papel e manchas grandes de cópia.
	float manchas = ruido_suave(uv * vec2(7.0, 9.0)) * 0.6 + ruido_suave(uv * 23.0) * 0.4;
	cor *= 0.93 + 0.07 * manchas;
	// Pontinhos de toner espalhados.
	vec2 grao = floor(FRAGCOORD.xy / 2.0);
	float n = ruido(grao);
	cor = mix(cor, cor_toner.rgb, step(0.992, n) * 0.85);
	cor = mix(cor, cor_toner.rgb, step(0.97, n) * 0.12);
	// Bordas escurecidas (cópia de cópia) e faixa torta na lateral direita.
	float borda = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
	cor = mix(cor_toner.rgb, cor, smoothstep(0.0, 0.035, borda) * 0.25 + 0.75);
	float faixa = smoothstep(0.965, 0.995, uv.x + (uv.y - 0.5) * 0.02) * (0.55 + 0.45 * ruido_suave(vec2(uv.y * 40.0, 1.0)));
	cor = mix(cor, cor_toner.rgb, faixa * 0.75);
	// Dobra do meio (horizontal) e marca de grampo.
	float dobra = 1.0 - smoothstep(0.0, 0.004, abs(uv.y - 0.5));
	cor *= 1.0 - dobra * 0.18;
	cor *= 1.0 - (1.0 - smoothstep(0.0, 0.012, abs(uv.y - 0.5 - 0.006))) * 0.06;
	COLOR = vec4(cor, 1.0);
}
