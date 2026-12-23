// Estampa que se mexe (ShapeVivo). A textura é a pintura do shape; `modo` escolhe como ela vive.
// uv.x = largura do shape, uv.y = 0 na rabeta e 1 no nariz. `medida` = tamanho em metros.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back;

uniform sampler2D textura : source_color, filter_nearest, repeat_enable;
uniform vec4 cor_viva : source_color = vec4(1.0);
uniform vec2 medida = vec2(0.3, 1.0);
uniform int modo = 0;

instance uniform float flash = 0.0;
instance uniform vec4 tinta : source_color = vec4(1.0, 1.0, 1.0, 1.0);
instance uniform float brilho_extra = 0.0;
instance uniform float sem_cor : hint_range(0.0, 1.0) = 0.0;
// 0 = parado, 1 = no meio da manobra.
instance uniform float atividade = 0.0;
// Combo atual e a pancada do som ou da badalada (volta a 0 sozinha).
instance uniform float combo = 0.0;
instance uniform float pulso = 0.0;

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 m = (UV - 0.5) * medida;
	vec2 uv = UV;
	float t = TIME;
	float luz = 0.0;
	if (modo == 1) { // disco: os sulcos giram; o risco salta
		float a = -t * (2.2 + atividade * 6.0) - step(0.93, fract(t * 0.37)) * 0.5;
		m = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * m;
		uv = m / medida + 0.5;
	} else if (modo == 2) { // água
		uv += vec2(sin(UV.y * 22.0 + t * 2.4), cos(UV.x * 9.0 + t * 1.9)) * vec2(0.035, 0.008) * (1.0 + atividade);
	} else if (modo == 3) { // gosma escorrendo
		uv.y += t * (0.05 + atividade * 0.12);
		uv.x += sin(UV.y * 8.0 + t * 1.6) * 0.06;
	}
	vec3 cor = texture(textura, uv).rgb;
	float claro = max(cor.r, max(cor.g, cor.b));
	if (modo == 1) {
		float brilho = pow(abs(cos(atan(m.y, m.x) + t * 0.15)), 24.0);
		cor += vec3(0.32, 0.36, 0.42) * brilho * step(0.13, length(m));
	} else if (modo == 2) {
		float onda = sin(UV.y * 40.0 + sin(UV.x * 12.0 + t * 2.0) * 2.0 + t * 3.0);
		cor += vec3(0.5, 0.8, 0.8) * smoothstep(0.86, 1.0, onda) * 0.5;
		vec2 b = vec2(floor(UV.x * 9.0), UV.y * 5.0 - t * (0.3 + 0.2 * acaso(vec2(floor(UV.x * 9.0), 1.0))));
		vec2 dentro = fract(vec2(UV.x * 9.0, b.y)) - 0.5;
		cor += step(length(dentro), 0.17 * step(0.6, acaso(vec2(b.x, floor(b.y))))) * vec3(0.4, 0.5, 0.5);
		luz = 0.25;
	} else if (modo == 3) {
		luz = 0.35 + 0.3 * atividade;
	} else if (modo == 4) { // lava: a brasa das frestas respira
		float brasa = smoothstep(0.25, 0.7, cor.r);
		float sopro = 0.6 + 0.4 * sin(t * 2.2 + UV.y * 9.0 + sin(UV.x * 7.0 + t)) + atividade;
		cor = mix(cor, cor * (0.7 + sopro), brasa);
		luz = brasa * (0.9 + sopro);
	} else if (modo == 5) { // TV: chiado e linhas em cima do rosto
		vec2 tela = (UV - vec2(0.1667, 0.225)) / vec2(0.6667, 0.55);
		if (tela.x > 0.0 && tela.x < 1.0 && tela.y > 0.0 && tela.y < 1.0) {
			float chuvisco = acaso(floor(tela * vec2(32.0, 88.0)) + floor(t * 18.0));
			float falha = max(step(0.96, fract(t * 0.23)), clamp(atividade * 0.35 + pulso, 0.0, 1.0));
			float linha = floor(tela.y * 44.0);
			vec3 imagem = texture(textura, UV + vec2((acaso(vec2(linha, floor(t * 12.0))) - 0.5) * 0.12 * falha, 0.0)).rgb;
			cor = mix(imagem, vec3(chuvisco), 0.12 + 0.6 * falha * step(0.35, chuvisco));
			cor *= 0.82 + 0.18 * step(0.5, fract(tela.y * 44.0));
			cor += vec3(0.2, 0.3, 0.35) * smoothstep(0.06, 0.0, abs(tela.y - fract(t * 0.3)));
			luz = 0.75;
		}
	} else if (modo == 6) { // som: anéis saindo dos cones
		float d = min(length(m), min(length(m - vec2(0.0, 0.34)), length(m + vec2(0.0, 0.34))));
		float batida = pow(0.5 + 0.5 * sin(t * 7.5), 4.0) + pulso;
		float anel = smoothstep(0.018, 0.0, abs(d - 0.07 - 0.09 * fract(t * 1.2)));
		cor += cor_viva.rgb * anel * (0.25 + 0.6 * batida);
		luz = anel * 0.6;
	} else if (modo == 7) { // gelo: faísca que passa e pisca
		float brilho = step(0.985, acaso(floor(UV * vec2(24.0, 80.0)) + floor(t * 3.0)));
		float passa = smoothstep(0.1, 0.0, abs(fract(UV.y + UV.x * 0.3 - t * 0.22) - 0.5));
		cor += vec3(0.7, 0.85, 1.0) * (brilho + passa * 0.3);
		luz = 0.2 + brilho;
	} else if (modo == 8) { // asfalto: só as rachaduras (laranja vivo) acendem
		float brasa = smoothstep(0.35, 0.6, cor.r - cor.b) * step(cor.g, cor.r * 0.62);
		luz = brasa * (1.2 + 0.8 * sin(t * 3.0 + UV.y * 12.0) + atividade * 3.0);
	} else if (modo == 9) { // caixão: a cruz e o friso respiram
		luz = smoothstep(0.45, 0.8, claro) * (0.35 + 0.3 * sin(t * 1.6) + atividade);
	} else if (modo == 10) { // boca: carne que pulsa; esquenta com o combo
		float brasa = clamp(combo / 10.0, 0.0, 1.0);
		cor *= 1.0 + 0.14 * sin(t * (3.0 + brasa * 7.0) - length(m) * 14.0);
		cor = mix(cor, cor * vec3(1.7, 0.8, 0.5), brasa * 0.7);
		luz = 0.12 + brasa * 0.7;
	} else if (modo == 11) { // relógio: o mostrador acende conforme o combo chega na hora
		luz = smoothstep(0.55, 0.8, claro) * (0.1 + clamp(combo / 12.0, 0.0, 1.0) * 0.8 + pulso * 1.5);
	} else if (modo == 12) { // neon: os riscos claros brilham em sequência
		float risco = smoothstep(0.25, 0.6, claro);
		luz = risco * (1.0 + 0.9 * sin(UV.y * 16.0 - t * 6.0) + atividade * 1.5);
	} else if (modo == 13) { // raio-X: chapa acesa por trás
		luz = 0.5 + 0.25 * sin(t * 1.4) + atividade * 0.6;
		cor *= 0.94 + 0.06 * step(0.5, fract(UV.y * 80.0));
	} else if (modo == 14) { // vitral: o sol passa pelos cacos
		luz = smoothstep(0.3, 0.7, claro) * (0.35 + 0.5 * pow(0.5 + 0.5 * sin(UV.y * 6.0 + UV.x * 3.0 - t * 1.6), 3.0) + atividade * 0.4);
	} else if (modo == 15) { // fliperama: a tela da ponta joga sozinha
		vec2 tela = (UV - vec2(0.125, 0.8125)) / vec2(0.75, 0.175);
		if (tela.x > 0.0 && tela.x < 1.0 && tela.y > 0.0 && tela.y < 1.0) {
			vec2 p = floor(tela * vec2(16.0, 14.0));
			float bicho = step(0.5, acaso(vec2(floor(p.x / 3.0 - floor(t * 2.0)), floor(p.y / 3.0)))) * step(5.0, p.y) * step(mod(p.x + p.y, 3.0), 1.5);
			float nave = step(abs(p.x - 7.5 - 5.0 * sin(t * 1.7)), 1.5) * step(p.y, 1.5);
			float tiro = step(abs(p.x - 7.5 - 5.0 * sin(t * 1.7)), 0.6) * step(mod(p.y - t * 14.0, 7.0), 1.0);
			cor = vec3(0.02, 0.06, 0.05) + vec3(0.3, 1.0, 0.4) * bicho + vec3(1.0, 0.85, 0.2) * nave + vec3(1.0, 0.3, 0.4) * tiro;
			luz = 1.0;
		}
	} else if (modo == 16) { // ouro: um brilho corre de ponta a ponta
		float faixa = smoothstep(0.09, 0.0, abs(fract(UV.y * 0.7 + UV.x * 0.25 - t * 0.35) - 0.5));
		cor += vec3(1.0, 0.9, 0.6) * faixa * 0.8;
		luz = 0.12 + faixa * 0.6 + atividade * 0.3;
	} else if (modo == 17) { // caixa de pizza: a gordura brilha quando esquenta
		luz = atividade * 0.2;
	}
	cor = mix(cor, vec3(dot(cor, vec3(0.3, 0.55, 0.15))), sem_cor) * tinta.rgb;
	ALBEDO = mix(cor, vec3(1.0, 0.95, 0.9), clamp(flash, 0.0, 1.0));
	EMISSION = cor * (max(luz, 0.0) + brilho_extra) * (1.0 - sem_cor * 0.7) + vec3(1.0, 0.35, 0.25) * flash * 0.7;
	ROUGHNESS = 1.0;
}
