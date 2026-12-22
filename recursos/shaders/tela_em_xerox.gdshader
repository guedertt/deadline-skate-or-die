// Tela inteira em xerox por um instante: preto no papel, com pontos de retícula nos meios-tons.
shader_type canvas_item;

uniform sampler2D tela : hint_screen_texture, filter_linear;
uniform vec3 papel : source_color = vec3(0.94, 0.9, 0.79);
uniform vec3 tinta : source_color = vec3(0.05, 0.05, 0.05);
uniform float ponto = 5.0;

void fragment() {
	float luz = dot(textureLod(tela, SCREEN_UV, 0.0).rgb, vec3(0.3, 0.59, 0.11));
	vec2 p = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * FRAGCOORD.xy / ponto;
	float reticula = (cos(p.x * 3.1416) * cos(p.y * 3.1416)) * 0.25;
	float claro = step(0.42, luz + reticula);
	COLOR = vec4(mix(tinta, papel, claro), 1.0);
}
