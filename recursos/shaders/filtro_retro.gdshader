// Pós-processamento lo-fi (estilo PS1/fita): pixelização em resolução baixa (~270 linhas),
// redução de cores com pontilhado (dithering) Bayer 4x4, granulado animado, leve aberração
// cromática e vinheta. Aplicado num ColorRect em tela cheia abaixo da interface (o HUD fica nítido).
shader_type canvas_item;

uniform sampler2D tela : hint_screen_texture, filter_nearest;
uniform float tamanho_pixel = 2.0;
uniform float niveis_cor = 28.0;
uniform float vinheta : hint_range(0.0, 1.0) = 0.35;
uniform float aberracao = 0.6;
uniform float granulado : hint_range(0.0, 0.2) = 0.04;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 tamanho_tela = 1.0 / SCREEN_PIXEL_SIZE;
	// Tamanho inteiro evita moiré (faixas onduladas) no pontilhado.
	float px = max(1.0, floor(tamanho_pixel + 0.5));
	vec2 celula = floor(FRAGCOORD.xy / px);
	vec2 uv = (celula * px + px * 0.5) / tamanho_tela;
	vec2 desvio = vec2(aberracao * px * 0.5 * SCREEN_PIXEL_SIZE.x, 0.0);
	vec3 cor;
	cor.r = textureLod(tela, uv + desvio, 0.0).r;
	cor.g = textureLod(tela, uv, 0.0).g;
	cor.b = textureLod(tela, uv - desvio, 0.0).b;
	// Granulado de fita: muda 24 vezes por segundo, mais visível nas sombras.
	float g = hash(celula + floor(TIME * 24.0) * vec2(17.0, 31.0)) - 0.5;
	cor += g * granulado * (1.2 - dot(cor, vec3(0.33)));
	int ix = int(mod(celula.x, 4.0));
	int iy = int(mod(celula.y, 4.0));
	float limiar = (BAYER[iy * 4 + ix] / 16.0 - 0.5) / niveis_cor;
	cor = floor((cor + limiar) * niveis_cor + 0.5) / niveis_cor;
	float distancia = length(SCREEN_UV - vec2(0.5)) * 1.25;
	cor *= mix(1.0, smoothstep(0.95, 0.35, distancia), vinheta);
	COLOR = vec4(cor, 1.0);
}
