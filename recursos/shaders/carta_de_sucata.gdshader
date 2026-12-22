shader_type canvas_item;
// Vida das cartas de melhoria por cima da foto da peça (Sucata3D): brilho que atravessa a chapa
// (rara), Glub que pulsa (épica) e solda em brasa (fusão). `tipo`: 0 comum, 1 rara, 2 épica, 3 fusão.

uniform int tipo = 0;
uniform float brilho = -1.0;
uniform float pulso = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (tipo == 1) {
		float d = abs(UV.x + UV.y * 0.45 - brilho);
		c.rgb += step(d, 0.09) * (1.0 - d / 0.09) * 0.42;
	} else if (tipo == 2) {
		float gosma = smoothstep(0.12, 0.3, c.g - max(c.r, c.b));
		c.rgb += c.rgb * gosma * pulso * 0.55;
	} else if (tipo == 3) {
		float brasa = smoothstep(0.3, 0.55, c.r - c.b);
		c.rgb += vec3(0.5, 0.28, 0.05) * brasa * pulso;
	}
	COLOR = c * COLOR;
}
