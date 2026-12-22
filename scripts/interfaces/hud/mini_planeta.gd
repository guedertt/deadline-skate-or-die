class_name MiniPlaneta
extends Control
## Mini planeta 3D do HUD (canto superior esquerdo): a cidade da fase colada na superfície de
## uma esfera, com o jogador sempre no topo, no centro do disco. Conforme o jogador anda, o
## chão, os prédios e os marcadores "rolam" pela esfera: tudo é reposicionado em volta dele
## (projeção azimutal equidistante: direção e distância até o jogador são preservadas) e a
## frente da câmera fica para cima.
##
## Marcadores: zumbis (vermelho), elites (vermelho maior), chefes (pilar vermelho pulsando, com
## seta na borda quando estão do outro lado do planeta), caixas (papel), muros de grafite
## (concreto) e o jogador (seta verde ácido). Visual de zine/xerox: chão em três tons com
## retícula, prédios com contorno preto.
##
## `congelar()` para de acompanhar o jogo e faz o marcador do jogador piscar em vermelho (tela
## de morte). A planta da cidade vem do ConstrutorDeCenario (planta_chao e planta_volumes).

const METROS_POR_RADIANO := 55.0
## Além deste ângulo (radianos a partir do jogador) nada é posicionado.
const ANGULO_MAXIMO := 2.3
const EXAGERO_ALTURA := 1.7
const RESOLUCAO := 320
const INTERVALO := 1.0 / 30.0
const MAX_MARCADORES := 220
## Câmera: inclinação (graus a partir da vertical), distância até o topo do planeta e abertura.
const INCLINACAO_CAMERA := 20.0
const DISTANCIA_CAMERA := 7.0
const ABERTURA_CAMERA := 19.5
const COR_ZUMBI := Color(0.95, 0.14, 0.12)
const COR_ELITE := Color(1.0, 0.42, 0.34)
const COR_CAIXA := Color(0.96, 0.92, 0.8)
const COR_VAZIO := Color(0.1, 0.1, 0.1)

const SHADER_CHAO := """shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D planta : source_color, filter_nearest, repeat_disable;
uniform vec4 area = vec4(-100.0, -100.0, 200.0, 200.0);
uniform vec2 origem = vec2(0.0);
uniform float yaw = 0.0;
uniform float metros_por_radiano = 55.0;
uniform vec4 cor_vazio : source_color = vec4(0.1, 0.1, 0.1, 1.0);
uniform vec4 cor_escura : source_color = vec4(0.07, 0.07, 0.07, 1.0);
uniform vec4 cor_media : source_color = vec4(0.42, 0.42, 0.4, 1.0);
uniform vec4 cor_clara : source_color = vec4(0.8, 0.78, 0.71, 1.0);
varying vec3 ponto;
void vertex() { ponto = VERTEX; }
void fragment() {
	vec3 n = normalize(ponto);
	float a = acos(clamp(n.y, -1.0, 1.0));
	float s = length(n.xz);
	vec2 g = s > 0.00001 ? n.xz / s * a * metros_por_radiano : vec2(0.0);
	float c = cos(-yaw);
	float si = sin(-yaw);
	vec2 r = vec2(g.x * c - g.y * si, g.x * si + g.y * c);
	vec2 uv = (origem + r - area.xy) / area.zw;
	vec3 cor = cor_vazio.rgb;
	if (uv.x >= 0.0 && uv.y >= 0.0 && uv.x <= 1.0 && uv.y <= 1.0) {
		cor = texture(planta, uv).rgb;
	}
	// Xerox: luminância em três tons, com retícula de pontos nos meios-tons.
	float l = sqrt(dot(cor, vec3(0.299, 0.587, 0.114)));
	l *= 0.72 + 0.38 * clamp(dot(n, normalize(vec3(-0.45, 1.0, 0.55))), 0.0, 1.0);
	vec2 celula = fract(FRAGCOORD.xy / 4.0) - 0.5;
	float retic = length(celula);
	vec3 saida;
	if (l < 0.3) {
		saida = cor_escura.rgb;
	} else if (l < 0.46) {
		saida = retic < (l - 0.3) * 3.2 ? cor_media.rgb : cor_escura.rgb;
	} else if (l < 0.66) {
		saida = cor_media.rgb;
	} else {
		saida = retic < 0.42 ? cor_clara.rgb : cor_media.rgb;
	}
	ALBEDO = saida;
}
"""

## Caixas (prédios e marcadores): cor por instância, lados sombreados e arestas pretas com
## espessura constante na tela (fwidth das UVs de cada face).
const SHADER_CAIXA := """shader_type spatial;
render_mode unshaded, cull_back%s;
varying vec3 normal_modelo;
varying vec4 cor;
vec3 linear(vec3 c) { return pow(c, vec3(2.2)); }
void vertex() { normal_modelo = NORMAL; cor = COLOR; }
void fragment() {
	vec2 largura = max(fwidth(UV), vec2(0.0001));
	vec2 d = min(UV, 1.0 - UV) / largura;
	float borda = min(d.x, d.y);
	vec3 base = cor.rgb;
	if (normal_modelo.y < 0.5) {
		float lado = dot(normalize(normal_modelo.xz + vec2(0.0001)), normalize(vec2(-0.55, 0.8)));
		base *= lado > 0.0 ? 0.8 : 0.52;
	}
	ALBEDO = borda < %s ? vec3(0.004) : linear(base);
	%s
}
"""

static var _malha_caixa: ArrayMesh
static var _malha_seta: ArrayMesh
static var _malha_pino: ArrayMesh
const MAX_PINOS := 96

var congelado := false
var _viewport: SubViewport
var _tela: TextureRect
var _sobreposicao: Control
var _camera: Camera3D
var _material_chao: ShaderMaterial
var _volumes: MultiMesh
var _marcadores: MultiMesh
## Pinos flutuantes dos pontos de interesse (caixas, muros, máquinas...), por cima de tudo.
var _pinos: MultiMesh
var _seta: MeshInstance3D
var _material_seta: StandardMaterial3D
## [centro xz, tamanho, rotação (rad), base y, cor]
var _planta: Array = []
var _planta_pronta := false
var _origem := Vector2.ZERO
var _yaw := 0.0
var _rumo := 0.0
var _espera := 0.0
var _tempo := 0.0
var _chefes_fora: Array[Vector2] = []
var _direcao_camera := Vector3.UP


func _ready() -> void:
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(200, 200)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_montar_cena()
	_tela = TextureRect.new()
	_tela.texture = _viewport.get_texture()
	_tela.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tela.stretch_mode = TextureRect.STRETCH_SCALE
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.material = _material_mascara()
	add_child(_tela)
	_sobreposicao = Control.new()
	_sobreposicao.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sobreposicao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sobreposicao.draw.connect(_desenhar_sobreposicao)
	add_child(_sobreposicao)
	resized.connect(queue_redraw)


## Recorta o planeta no disco (prédios no horizonte não vazam para fora do adesivo).
func _material_mascara() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader_canvas("mascara", """shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = length(UV - vec2(0.5));
	c.a *= 1.0 - smoothstep(0.478, 0.488, d);
	COLOR = c;
}""")
	return m


static func _shader_canvas(chave: String, codigo: String) -> Shader:
	return _shader(chave, codigo)


## Para de acompanhar o jogo (posição congelada) e faz o jogador piscar em vermelho.
func congelar() -> void:
	if not _planta_pronta:
		_preparar_planta()
	_atualizar()
	congelado = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_tempo += delta
	if congelado:
		var aceso := fmod(_tempo, 0.5) < 0.3
		_material_seta.albedo_color = Constantes.COR_VERMELHO if aceso else Color(0.25, 0.02, 0.02)
		_seta.scale = Vector3.ONE * (1.25 if aceso else 1.0)
		return
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = INTERVALO
	if not _planta_pronta:
		_preparar_planta()
	_atualizar()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


# --- Cena 3D ---------------------------------------------------------------------------------
func _montar_cena() -> void:
	_viewport = SubViewport.new()
	_viewport.name = "Planeta"
	_viewport.size = Vector2i(RESOLUCAO, RESOLUCAO)
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	# Só redesenha quando os dados mudam (a cada INTERVALO): ver _process.
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_viewport)
	_camera = Camera3D.new()
	_camera.fov = ABERTURA_CAMERA
	var t := deg_to_rad(INCLINACAO_CAMERA)
	# Mira um pouco abaixo do topo: o planeta fica centrado no disco e o jogador logo acima do centro.
	var alvo := Vector3(0, 0.8, 0)
	var posicao := alvo + Vector3(0, cos(t), sin(t)) * DISTANCIA_CAMERA
	_camera.transform = Transform3D(Basis.looking_at(alvo - posicao, Vector3.UP), posicao)
	_direcao_camera = posicao.normalized()
	_viewport.add_child(_camera)
	# Chão: esfera com a planta da cidade projetada no shader, contorno preto (casco invertido).
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = 64
	esfera.rings = 32
	_material_chao = ShaderMaterial.new()
	_material_chao.shader = _shader("chao", SHADER_CHAO)
	_material_chao.set_shader_parameter("metros_por_radiano", METROS_POR_RADIANO)
	_material_chao.set_shader_parameter("cor_vazio", COR_VAZIO)
	_material_chao.next_pass = ModeloDeLatinha.material_de_contorno(0.035)
	var chao := MeshInstance3D.new()
	chao.mesh = esfera
	chao.material_override = _material_chao
	_viewport.add_child(chao)
	# Prédios e volumes grandes.
	_volumes = MultiMesh.new()
	_volumes.transform_format = MultiMesh.TRANSFORM_3D
	_volumes.use_colors = true
	_volumes.mesh = malha_caixa()
	var volumes := MultiMeshInstance3D.new()
	volumes.multimesh = _volumes
	volumes.material_override = _material_caixa(false)
	_viewport.add_child(volumes)
	# Marcadores (desenhados por cima dos prédios).
	_marcadores = MultiMesh.new()
	_marcadores.transform_format = MultiMesh.TRANSFORM_3D
	_marcadores.use_colors = true
	_marcadores.mesh = malha_caixa()
	_marcadores.instance_count = MAX_MARCADORES
	_marcadores.visible_instance_count = 0
	var marcadores := MultiMeshInstance3D.new()
	marcadores.multimesh = _marcadores
	marcadores.material_override = _material_caixa(true)
	_viewport.add_child(marcadores)
	_pinos = MultiMesh.new()
	_pinos.transform_format = MultiMesh.TRANSFORM_3D
	_pinos.use_colors = true
	_pinos.mesh = malha_pino()
	_pinos.instance_count = MAX_PINOS
	_pinos.visible_instance_count = 0
	var pinos := MultiMeshInstance3D.new()
	pinos.name = "Pinos"
	pinos.multimesh = _pinos
	var material_pinos := _material_caixa(true)
	material_pinos.render_priority = 2
	pinos.material_override = material_pinos
	_viewport.add_child(pinos)
	# Jogador.
	_seta = MeshInstance3D.new()
	_seta.mesh = malha_seta()
	_material_seta = StandardMaterial3D.new()
	_material_seta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material_seta.albedo_color = Constantes.COR_VERDE_ACIDO
	_material_seta.no_depth_test = true
	_material_seta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material_seta.render_priority = 2
	var contorno := ModeloDeLatinha.material_de_contorno(0.03)
	contorno.no_depth_test = true
	contorno.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	contorno.render_priority = 1
	_material_seta.next_pass = contorno
	_seta.material_override = _material_seta
	_seta.position = Vector3(0, 1.0, 0)
	_viewport.add_child(_seta)


static var _shaders: Dictionary = {}


static func _shader(chave: String, codigo: String) -> Shader:
	if not _shaders.has(chave):
		var s := Shader.new()
		s.code = codigo
		_shaders[chave] = s
	return _shaders[chave]


func _material_caixa(por_cima: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	# Por cima: sem teste de profundidade e no passe transparente (depois dos prédios).
	var codigo := SHADER_CAIXA % [", depth_test_disabled" if por_cima else "", "1.1" if por_cima else "1.25",
		"ALPHA = 1.0;" if por_cima else ""]
	m.shader = _shader("caixa_por_cima" if por_cima else "caixa", codigo)
	if por_cima:
		m.render_priority = 1
	return m


## Cubo unitário com a base na origem (x/z de -0,5 a 0,5; y de 0 a 1), sem o fundo, com UV 0–1
## em cada face (as arestas pretas do shader dependem disso).
static func malha_caixa() -> ArrayMesh:
	if _malha_caixa:
		return _malha_caixa
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := [
		[Vector3.UP, [Vector3(-0.5, 1, 0.5), Vector3(0.5, 1, 0.5), Vector3(0.5, 1, -0.5), Vector3(-0.5, 1, -0.5)]],
		[Vector3.BACK, [Vector3(-0.5, 0, 0.5), Vector3(0.5, 0, 0.5), Vector3(0.5, 1, 0.5), Vector3(-0.5, 1, 0.5)]],
		[Vector3.FORWARD, [Vector3(0.5, 0, -0.5), Vector3(-0.5, 0, -0.5), Vector3(-0.5, 1, -0.5), Vector3(0.5, 1, -0.5)]],
		[Vector3.RIGHT, [Vector3(0.5, 0, 0.5), Vector3(0.5, 0, -0.5), Vector3(0.5, 1, -0.5), Vector3(0.5, 1, 0.5)]],
		[Vector3.LEFT, [Vector3(-0.5, 0, -0.5), Vector3(-0.5, 0, 0.5), Vector3(-0.5, 1, 0.5), Vector3(-0.5, 1, -0.5)]],
	]
	var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	for face in faces:
		var normal: Vector3 = face[0]
		var p: Array = face[1]
		for i in [0, 2, 1, 0, 3, 2]:
			st.set_normal(normal)
			st.set_uv(uvs[i])
			st.add_vertex(p[i])
	_malha_caixa = st.commit()
	return _malha_caixa


## Pino de ponto de interesse: losango (dois cones de 4 lados) com a ponta de baixo na origem.
static func malha_pino() -> ArrayMesh:
	if _malha_pino:
		return _malha_pino
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var baixo := Vector3(0, 0, 0)
	var cima := Vector3(0, 0.2, 0)
	var meio := 0.12
	var r := 0.07
	var anel: Array[Vector3] = []
	for k in 4:
		var a := TAU * k / 4.0
		anel.append(Vector3(cos(a) * r, meio, sin(a) * r))
	for k in 4:
		var a := anel[k]
		var b := anel[(k + 1) % 4]
		for tri in [[a, b, cima], [b, a, baixo]]:
			var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(0.5, 0)]
			for i in 3:
				st.set_uv(uvs[i])
				st.add_vertex(tri[i])
	st.generate_normals()
	_malha_pino = st.commit()
	return _malha_pino


## Seta achatada do jogador (aponta para -Z).
static func malha_seta() -> ArrayMesh:
	if _malha_seta:
		return _malha_seta
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ponta := Vector3(0, 0, -0.11)
	var esquerda := Vector3(-0.075, 0, 0.07)
	var direita := Vector3(0.075, 0, 0.07)
	var meio := Vector3(0, 0, 0.03)
	var alto := Vector3(0, 0.05, 0)
	var contorno := [ponta, direita, meio, esquerda]
	# Topo.
	for tri in [[ponta, direita, meio], [ponta, meio, esquerda]]:
		for v: Vector3 in tri:
			st.add_vertex(v + alto)
	# Lados.
	for i in contorno.size():
		var a: Vector3 = contorno[i]
		var b: Vector3 = contorno[(i + 1) % contorno.size()]
		st.add_vertex(a)
		st.add_vertex(b + alto)
		st.add_vertex(b)
		st.add_vertex(a)
		st.add_vertex(a + alto)
		st.add_vertex(b + alto)
	st.generate_normals()
	_malha_seta = st.commit()
	return _malha_seta


# --- Planta da cidade ------------------------------------------------------------------------
func _cenario() -> ConstrutorDeCenario:
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	return fase.pista if fase and is_instance_valid(fase.pista) else null


func _preparar_planta() -> void:
	var cenario := _cenario()
	if cenario == null or cenario.planta_chao.is_empty():
		return
	_planta_pronta = true
	var area := cenario.limites.grow(cenario.margem_externa + 36.0)
	var lado := 512
	var img := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	img.fill(COR_VAZIO)
	var escala := Vector2(lado / area.size.x, lado / area.size.y)
	var para_pixel := func(r: Rect2) -> Rect2i:
		var recorte := r.intersection(area)
		if recorte.size.x <= 0.0 or recorte.size.y <= 0.0:
			return Rect2i()
		var p0 := ((recorte.position - area.position) * escala).floor()
		var p1 := ((recorte.end - area.position) * escala).ceil()
		return Rect2i(Vector2i(p0), Vector2i(p1 - p0))
	var pisos := cenario.planta_chao.duplicate()
	pisos.sort_custom(func(a, b): return float(a[1]) < float(b[1]))
	for piso in pisos:
		var r: Rect2i = para_pixel.call(piso[0])
		if r.size.x > 0 and r.size.y > 0:
			img.fill_rect(r, piso[2])
	# Volumes: pegada preta (vira o contorno da base no planeta) e a lista para as caixas 3D.
	_planta.clear()
	for v in cenario.planta_volumes:
		var centro: Vector3 = v[0]
		var tamanho: Vector3 = v[1]
		var rotacao := deg_to_rad(float(v[2]))
		var meia := Vector2(absf(cos(rotacao)) * tamanho.x + absf(sin(rotacao)) * tamanho.z,
			absf(sin(rotacao)) * tamanho.x + absf(cos(rotacao)) * tamanho.z) * 0.5 + Vector2(0.7, 0.7)
		var r: Rect2i = para_pixel.call(Rect2(Vector2(centro.x, centro.z) - meia, meia * 2.0))
		if r.size.x > 0 and r.size.y > 0:
			img.fill_rect(r, Color(0.03, 0.03, 0.03))
		var cor := Constantes.COR_CONCRETO
		if tamanho.y >= 8.0:
			cor = Constantes.COR_PAPEL
		elif tamanho.y >= 3.0:
			cor = Constantes.COR_CONCRETO_CLARO
		_planta.append([Vector2(centro.x, centro.z), tamanho, rotacao, centro.y - tamanho.y * 0.5, cor])
	_material_chao.set_shader_parameter("planta", ImageTexture.create_from_image(img))
	_material_chao.set_shader_parameter("area", Vector4(area.position.x, area.position.y, area.size.x, area.size.y))
	_volumes.instance_count = _planta.size()
	_volumes.visible_instance_count = 0


# --- Atualização -----------------------------------------------------------------------------
## Ponto (normal unitária) da esfera onde fica um ponto do mundo; Vector3.ZERO se longe demais.
func no_planeta(ponto: Vector2) -> Vector3:
	var g := (ponto - _origem).rotated(_yaw)
	var d := g.length()
	if d < 0.0001:
		return Vector3.UP
	var a := d / METROS_POR_RADIANO
	if a > ANGULO_MAXIMO:
		return Vector3.ZERO
	var s := sin(a) / d
	return Vector3(g.x * s, cos(a), g.y * s)


## Base que deita um objeto na superfície (em pé ao longo da normal), girado `giro` em volta dela.
static func base_na_superficie(n: Vector3, giro: float) -> Basis:
	var b := Basis(Vector3.UP, giro)
	var eixo := Vector3.UP.cross(n)
	if eixo.length_squared() > 1e-8:
		b = Basis(eixo.normalized(), Vector3.UP.angle_to(n)) * b
	return b


func _atualizar() -> void:
	var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if jogador:
		_origem = Vector2(jogador.global_position.x, jogador.global_position.z)
		_yaw = jogador.camera.yaw() if jogador.camera else 0.0
		_rumo = jogador.rumo
	_material_chao.set_shader_parameter("origem", _origem)
	_material_chao.set_shader_parameter("yaw", _yaw)
	# Seta do jogador: rumo relativo à câmera.
	var h := Vector2(sin(_rumo), cos(_rumo)).rotated(_yaw)
	_seta.basis = Basis(Vector3.UP, atan2(-h.x, -h.y))
	# Prédios.
	var n_volumes := 0
	for v in _planta:
		var n := no_planeta(v[0])
		if n == Vector3.ZERO:
			continue
		var tamanho: Vector3 = v[1]
		var escala := Vector3(tamanho.x / METROS_POR_RADIANO, tamanho.y / METROS_POR_RADIANO * EXAGERO_ALTURA,
			tamanho.z / METROS_POR_RADIANO)
		var base := base_na_superficie(n, float(v[2]) - _yaw)
		var altura := maxf(float(v[3]), 0.0) / METROS_POR_RADIANO * EXAGERO_ALTURA
		_volumes.set_instance_transform(n_volumes, Transform3D(base * Basis.from_scale(escala), n * (0.996 + altura)))
		_volumes.set_instance_color(n_volumes, v[4])
		n_volumes += 1
	_volumes.visible_instance_count = n_volumes
	# Pontos de interesse: pino flutuante (losango) que sobe e desce, na cor do tipo.
	var n_pinos := 0
	var balanco := 0.05 + 0.025 * sin(_tempo * 4.0)
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
		if n_pinos >= MAX_PINOS or not (no is Node3D):
			continue
		# Pontos do mundo (lançadores, gaps, NPCs...) dizem se aparecem; o resto, se dá para usar.
		var aparece: bool = no.aparece_no_mapa() if no.has_method("aparece_no_mapa") \
			else (no.has_method("pode_interagir") and no.pode_interagir())
		if not aparece:
			continue
		var cor: Color = no.cor_no_mapa() if no.has_method("cor_no_mapa") else COR_CAIXA
		n_pinos = _marcar_pino(n_pinos, (no as Node3D).global_position, cor, balanco)
	_pinos.visible_instance_count = n_pinos
	# Marcadores.
	var n_marcadores := 0
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
	if gerenciador:
		for inimigo in gerenciador.ativos:
			if n_marcadores >= MAX_MARCADORES:
				break
			if not is_instance_valid(inimigo) or not inimigo.esta_vivo():
				continue
			if inimigo.elite:
				n_marcadores = _marcar(n_marcadores, inimigo.global_position, Vector3(0.085, 0.13, 0.085), COR_ELITE, 0.0)
			else:
				n_marcadores = _marcar(n_marcadores, inimigo.global_position, Vector3(0.055, 0.085, 0.055), COR_ZUMBI, 0.0)
	_chefes_fora.clear()
	var pulso := 1.0 + 0.18 * sin(_tempo * 7.0)
	for chefe in get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES):
		if not (chefe is Node3D) or not chefe.has_method("esta_vivo") or not chefe.esta_vivo():
			continue
		var posicao := (chefe as Node3D).global_position
		var n := no_planeta(Vector2(posicao.x, posicao.z))
		if n == Vector3.ZERO or n.dot(_direcao_camera) < 0.12:
			var g := (Vector2(posicao.x, posicao.z) - _origem).rotated(_yaw)
			_chefes_fora.append(g.normalized())
		elif n_marcadores < MAX_MARCADORES:
			n_marcadores = _marcar(n_marcadores, posicao, Vector3(0.13, 0.3 * pulso, 0.13), Constantes.COR_VERMELHO, PI * 0.25)
	_marcadores.visible_instance_count = n_marcadores
	_sobreposicao.queue_redraw()


func _marcar_pino(indice: int, posicao: Vector3, cor: Color, altura: float) -> int:
	var n := no_planeta(Vector2(posicao.x, posicao.z))
	if n == Vector3.ZERO or n.dot(_direcao_camera) < 0.12:
		return indice
	var base := base_na_superficie(n, _tempo * 2.0)
	_pinos.set_instance_transform(indice, Transform3D(base * Basis.from_scale(Vector3.ONE * 1.3), n * (1.0 + altura)))
	_pinos.set_instance_color(indice, cor)
	return indice + 1


func _marcar(indice: int, posicao: Vector3, tamanho: Vector3, cor: Color, giro: float) -> int:
	var n := no_planeta(Vector2(posicao.x, posicao.z))
	# Só o lado do planeta virado para a câmera (os marcadores ignoram a profundidade).
	if n == Vector3.ZERO or n.dot(_direcao_camera) < 0.12:
		return indice
	_marcadores.set_instance_transform(indice, Transform3D(base_na_superficie(n, giro) * Basis.from_scale(tamanho), n))
	_marcadores.set_instance_color(indice, cor)
	return indice + 1


# --- Desenho 2D ------------------------------------------------------------------------------
## Fundo: disco preto com retícula e sombra deslocada (adesivo xerox).
func _draw() -> void:
	var centro := size * 0.5
	var raio := minf(size.x, size.y) * 0.5
	draw_circle(centro + Vector2(5, 6), raio, Color(0, 0, 0, 0.7))
	draw_circle(centro, raio, Constantes.COR_PRETO)
	var passo := 7.0
	var y := -raio
	while y <= raio:
		var x := -raio
		while x <= raio:
			var p := Vector2(x, y)
			var dist := p.length()
			if dist < raio - 6.0:
				# Retícula mais forte embaixo à direita (como um degradê de xerox).
				var forca := clampf((p.x + p.y) / (raio * 2.0) + 0.35, 0.0, 1.0)
				if forca > 0.25:
					draw_circle(centro + p, 1.3 * forca, Color(0.3, 0.3, 0.29, 0.8))
			x += passo
		y += passo
	draw_arc(centro, raio - 1.5, 0, TAU, 72, Constantes.COR_CONCRETO_ESCURO, 3.0, true)


func _desenhar_sobreposicao() -> void:
	var centro := size * 0.5
	var raio := minf(size.x, size.y) * 0.5 - 4.0
	for direcao in _chefes_fora:
		var ponta := centro + direcao * raio
		var lado := Vector2(-direcao.y, direcao.x)
		var base := ponta - direcao * 15.0
		var pontos := PackedVector2Array([ponta, base + lado * 8.0, base - lado * 8.0])
		_sobreposicao.draw_colored_polygon(pontos, Constantes.COR_VERMELHO)
		pontos.append(ponta)
		_sobreposicao.draw_polyline(pontos, Constantes.COR_PRETO, 2.5, true)
