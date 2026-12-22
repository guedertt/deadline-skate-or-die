shader_type canvas_item;
// Passagem entre cenas: a imagem antiga some em fusão, atrás da barra de luz da copiadora ou num preto.
uniform int modo = 0;
uniform float andamento = 0.0;

float ruido(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 antiga = texture(TEXTURE, UV);
	if (modo == 1) {
		float barra = andamento * 1.3 - 0.15;
		float d = UV.x - barra;
		float sujeira = ruido(floor(UV * vec2(320.0, 180.0)));
		// A folha antiga vira cópia em preto e branco antes de a luz passar.
		float cinza = dot(antiga.rgb, vec3(0.3, 0.59, 0.11));
		float copia = step(0.32 + sujeira * 0.25, cinza);
		vec3 cor = mix(antiga.rgb, vec3(copia) * vec3(0.93, 0.91, 0.84), smoothstep(0.0, 0.2, andamento));
		float luz = exp(-abs(d) * 26.0);
		cor = mix(cor, vec3(0.85, 1.0, 0.8), luz);
		COLOR = vec4(cor, max(step(0.0, d), luz));
	} else if (modo == 2) {
		COLOR = vec4(0.02, 0.02, 0.02, 1.0 - andamento);
	} else {
		COLOR = vec4(antiga.rgb, 1.0 - smoothstep(0.0, 1.0, andamento));
	}
}
