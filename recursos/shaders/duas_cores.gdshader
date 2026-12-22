shader_type canvas_item;
// Impressão em duas cores (tinta preta + a cor do skatista) por cima do papel.
uniform vec4 cor : source_color = vec4(0.95, 0.45, 0.1, 1.0);

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float luz = dot(t.rgb, vec3(0.35, 0.5, 0.15));
	vec3 tinta = vec3(0.07, 0.06, 0.055);
	vec3 saida = luz < 0.3 ? tinta : (luz < 0.72 ? cor.rgb : mix(cor.rgb, vec3(1.0), 0.75));
	COLOR = vec4(saida, t.a);
}
