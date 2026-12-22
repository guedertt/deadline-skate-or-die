shader_type spatial;
// Tela de tubo: cor de fundo com linhas; `chiado` (0 a 1) troca a imagem por estática e rola a faixa.
render_mode unshaded, cull_back, shadows_disabled;

uniform vec4 cor : source_color = vec4(0.4, 0.62, 0.85, 1.0);
instance uniform float chiado = 0.12;

float ruido(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 g = floor(UV * vec2(44.0, 34.0));
	float t = floor(TIME * 18.0);
	float n = ruido(g + vec2(t * 1.7, t * 0.9));
	float faixa = smoothstep(0.16, 0.0, abs(fract(UV.y - TIME * 0.35) - 0.5));
	vec3 imagem = cor.rgb * (0.75 + 0.25 * sin(UV.y * 60.0));
	// Barras de cor de fim de transmissão, bem apagadas.
	float barra = floor(UV.x * 6.0);
	imagem = mix(imagem, vec3(mod(barra, 2.0), mod(floor(barra / 2.0), 2.0), step(3.0, barra)), 0.18);
	vec3 estatica = vec3(n) * (0.55 + 0.6 * faixa);
	ALBEDO = mix(imagem, estatica, clamp(chiado + faixa * chiado, 0.0, 0.92));
}
