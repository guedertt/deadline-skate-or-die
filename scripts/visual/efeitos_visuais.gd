class_name EfeitosVisuais
## Biblioteca de efeitos visuais de combate e atmosfera: ondas de impacto, explosões,
## sangue estilizado, faíscas, raios elétricos, números de dano e avisos de ataque.
## Os efeitos são criados no nó do grupo "efeitos" da cena atual e se destroem sozinhos.

const MAXIMO_NUMEROS := 48
const MAXIMO_ANEIS := 28
## Avisos de golpe no chão (somem de uma vez quando o chefe troca de forma ou cai).
const GRUPO_TELEGRAFOS := "telegrafos"

static var _pool_numeros: Array[Label3D] = []
static var _indice_numero := 0
static var _pool_aneis: Array = []
static var _malha_anel: Mesh
static var _malha_esfera: Mesh
static var _malha_disco: Mesh
static var _malha_plano: Mesh


## Para onde vão os efeitos enquanto a filmadora do menu está ligada (o estúdio dela); null = a fase.
static var destino: Node


static func container(arvore: SceneTree) -> Node:
	if is_instance_valid(destino):
		return destino
	if arvore == null:
		return null
	var no := arvore.get_first_node_in_group(Constantes.GRUPO_EFEITOS)
	return no if no else arvore.current_scene


static func _arvore() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


static func _anel() -> Mesh:
	if _malha_anel == null:
		var toro := TorusMesh.new()
		toro.inner_radius = 0.82
		toro.outer_radius = 1.0
		toro.rings = 20
		toro.ring_segments = 3
		_malha_anel = toro
	return _malha_anel


static func _esfera() -> Mesh:
	if _malha_esfera == null:
		var esfera := SphereMesh.new()
		esfera.radius = 1.0
		esfera.height = 2.0
		esfera.radial_segments = 10
		esfera.rings = 6
		_malha_esfera = esfera
	return _malha_esfera


static func _disco() -> Mesh:
	if _malha_disco == null:
		var plano := PlaneMesh.new()
		plano.size = Vector2(2, 2)
		_malha_disco = plano
	return _malha_disco


# --- Impactos -------------------------------------------------------------------------
## Anel que se expande no chão: o "golpe" visível de cada manobra.
static func onda_de_impacto(posicao: Vector3, raio: float, cor: Color, duracao: float = 0.35, espessura: float = 1.0) -> void:
	var pai := container(_arvore())
	if pai == null:
		return
	var anel := _proximo_anel(pai)
	anel.material_override = Materiais.translucido(cor)
	anel.global_position = posicao + Vector3(0, 0.15, 0)
	anel.scale = Vector3(0.3, espessura, 0.3)
	var tween := anel.create_tween().set_parallel(true)
	anel.set_meta("tween", tween)
	tween.tween_property(anel, "scale", Vector3(raio, espessura * 0.4, raio), duracao).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(anel, "transparency", 1.0, duracao).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(anel.queue_free if is_instance_valid(destino) else anel.hide)


## Anel livre (escondido) da reserva, ou o mais antigo quando todos estão em uso.
static func _proximo_anel(pai: Node) -> MeshInstance3D:
	if pai == destino:
		# No estúdio nada entra na reserva da fase.
		var solto := MeshInstance3D.new()
		solto.mesh = _anel()
		solto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(solto)
		return solto
	_pool_aneis = _pool_aneis.filter(func(a) -> bool: return is_instance_valid(a) and a.is_inside_tree())
	var anel: MeshInstance3D = null
	for a in _pool_aneis:
		if not a.visible:
			anel = a
			break
	if anel == null and _pool_aneis.size() < MAXIMO_ANEIS:
		anel = MeshInstance3D.new()
		anel.mesh = _anel()
		anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(anel)
	else:
		if anel == null:
			anel = _pool_aneis[0]
		if anel.has_meta("tween"):
			(anel.get_meta("tween") as Tween).kill()
	_pool_aneis.erase(anel)
	_pool_aneis.append(anel)
	anel.visible = true
	anel.transparency = 0.0
	return anel


## Explosão: esfera de luz, anel, partículas e uma luz rápida.
static func explosao(posicao: Vector3, raio: float, cor: Color = Color(1.0, 0.55, 0.15)) -> void:
	var pai := container(_arvore())
	if pai == null:
		return
	var esfera := MeshInstance3D.new()
	esfera.mesh = _esfera()
	esfera.material_override = Materiais.translucido(cor)
	esfera.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(esfera)
	esfera.global_position = posicao + Vector3(0, 0.5, 0)
	esfera.scale = Vector3.ONE * 0.3
	var tween := esfera.create_tween().set_parallel(true)
	tween.tween_property(esfera, "scale", Vector3.ONE * raio * 0.75, 0.25).set_ease(Tween.EASE_OUT)
	tween.tween_property(esfera, "transparency", 1.0, 0.35)
	tween.chain().tween_callback(esfera.queue_free)
	onda_de_impacto(posicao, raio * 1.2, cor, 0.45, 1.5)
	particulas(posicao + Vector3(0, 0.5, 0), cor, 28, 9.0, 0.35, 0.8, 8.0, true)
	particulas(posicao + Vector3(0, 0.3, 0), Color(0.15, 0.13, 0.12), 14, 4.0, 0.5, 1.2, -1.0, false)
	luz_rapida(posicao + Vector3(0, 1.5, 0), cor, raio * 2.5, 0.3)


static func luz_rapida(posicao: Vector3, cor: Color, alcance: float, duracao: float) -> void:
	var pai := container(_arvore())
	if pai == null:
		return
	var luz := OmniLight3D.new()
	luz.light_color = cor
	luz.omni_range = alcance
	luz.light_energy = 3.0
	luz.shadow_enabled = false
	pai.add_child(luz)
	luz.global_position = posicao
	var tween := luz.create_tween()
	tween.tween_property(luz, "light_energy", 0.0, duracao)
	tween.tween_callback(luz.queue_free)


# --- Partículas -----------------------------------------------------------------------
static func particulas(posicao: Vector3, cor: Color, quantidade: int, velocidade: float, tamanho: float,
		duracao: float, gravidade: float = 9.8, aditivo: bool = false) -> void:
	var pai := container(_arvore())
	if pai == null:
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = max(quantidade, 1)
	p.lifetime = duracao
	p.mesh = Materiais.malha_particula(tamanho, aditivo)
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = velocidade * 0.4
	p.initial_velocity_max = velocidade
	p.gravity = Vector3(0, -gravidade, 0)
	p.damping_min = 1.0
	p.damping_max = 3.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	p.color = cor
	var rampa := Gradient.new()
	rampa.set_color(0, Color(1, 1, 1, 1))
	rampa.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = rampa
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(p)
	p.global_position = posicao
	p.emitting = true
	p.finished.connect(p.queue_free)


## Sangue estilizado (vermelho escuro, gotas que caem) — ou gosma verde em mutantes.
## Gosma cartunesca (verde/roxa) no lugar de sangue realista.
static func sangue(posicao: Vector3, intensidade: float = 1.0, cor: Color = Color(0.45, 0.95, 0.2)) -> void:
	particulas(posicao, cor, int(10 * intensidade) + 4, 5.0 * intensidade, 0.16, 0.7, 16.0, true)
	particulas(posicao, cor.darkened(0.35), int(4 * intensidade) + 2, 2.5, 0.28, 0.9, 12.0)


static func faiscas(posicao: Vector3, cor: Color = Color(1.0, 0.85, 0.3), quantidade: int = 8) -> void:
	particulas(posicao, cor, quantidade, 6.0, 0.07, 0.35, 14.0, true)


static func poeira(posicao: Vector3, quantidade: int = 8) -> void:
	particulas(posicao + Vector3(0, 0.1, 0), Color(0.55, 0.5, 0.45, 0.7), quantidade, 2.5, 0.3, 0.6, 1.0)


# --- Raio elétrico -----------------------------------------------------------------------
static func raio_eletrico(de: Vector3, ate: Vector3, cor: Color = Color(0.5, 0.85, 1.0)) -> void:
	var pai := container(_arvore())
	if pai == null:
		return
	var malha := ImmediateMesh.new()
	malha.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, Materiais.brilhante(cor, 3.0))
	var segmentos := 7
	for i in segmentos + 1:
		var t := float(i) / segmentos
		var ponto := de.lerp(ate, t)
		if i > 0 and i < segmentos:
			ponto += Vector3(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4), randf_range(-0.4, 0.4))
		malha.surface_set_color(Color.WHITE)
		malha.surface_add_vertex(ponto)
	malha.surface_end()
	var instancia := MeshInstance3D.new()
	instancia.mesh = malha
	instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(instancia)
	var tween := instancia.create_tween()
	tween.tween_interval(0.12)
	tween.tween_callback(instancia.queue_free)
	faiscas(ate, cor, 5)


# --- Números de dano -----------------------------------------------------------------------
static func numero_de_dano(posicao: Vector3, valor: float, critico: bool, cor: Color = Color.WHITE) -> void:
	if not Configuracoes.mostrar_numeros_dano:
		return
	var pai := container(_arvore())
	if pai == null:
		return
	var rotulo := _proximo_rotulo(pai)
	rotulo.text = str(int(round(valor))) + ("!" if critico else "")
	rotulo.modulate = Color(1.0, 0.9, 0.2) if critico else cor
	rotulo.font_size = 64 if critico else 44
	rotulo.outline_modulate = Color(0.1, 0.0, 0.05) if critico else Color(0.05, 0.05, 0.05)
	rotulo.global_position = posicao + Vector3(randf_range(-0.4, 0.4), 1.6, randf_range(-0.4, 0.4))
	rotulo.scale = Vector3.ONE * (1.5 if critico else 1.0)
	rotulo.visible = true
	var tween := rotulo.create_tween().set_parallel(true)
	tween.tween_property(rotulo, "global_position", rotulo.global_position + Vector3(0, 1.4, 0), 0.7).set_ease(Tween.EASE_OUT)
	tween.tween_property(rotulo, "scale", Vector3.ONE * 0.7, 0.7)
	tween.tween_property(rotulo, "modulate:a", 0.0, 0.3).set_delay(0.4)
	tween.chain().tween_callback(func(): rotulo.visible = false)


static func texto_flutuante(posicao: Vector3, texto: String, cor: Color, tamanho: int = 40) -> void:
	var pai := container(_arvore())
	if pai == null:
		return
	var rotulo := _proximo_rotulo(pai)
	rotulo.text = texto
	rotulo.modulate = cor
	rotulo.font_size = tamanho
	rotulo.scale = Vector3.ONE
	rotulo.global_position = posicao + Vector3(0, 2.2, 0)
	rotulo.visible = true
	var tween := rotulo.create_tween().set_parallel(true)
	tween.tween_property(rotulo, "global_position", rotulo.global_position + Vector3(0, 1.2, 0), 1.0)
	tween.tween_property(rotulo, "modulate:a", 0.0, 0.4).set_delay(0.6)
	tween.chain().tween_callback(func(): rotulo.visible = false)


static func _proximo_rotulo(pai: Node) -> Label3D:
	# Remove rótulos de cenas anteriores.
	if not _pool_numeros.is_empty() and not is_instance_valid(_pool_numeros[0]):
		_pool_numeros.clear()
	if _pool_numeros.size() < MAXIMO_NUMEROS:
		var novo := Label3D.new()
		novo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		novo.no_depth_test = true
		novo.fixed_size = false
		novo.pixel_size = 0.01
		novo.outline_size = 12
		novo.render_priority = 10
		novo.outline_render_priority = 9
		novo.double_sided = true
		novo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		var fonte := TemaDaInterface.fonte_titulo()
		if fonte:
			novo.font = fonte
		pai.add_child(novo)
		_pool_numeros.append(novo)
		return novo
	_indice_numero = (_indice_numero + 1) % _pool_numeros.size()
	var rotulo := _pool_numeros[_indice_numero]
	if rotulo.get_parent() != pai:
		rotulo.reparent(pai)
	return rotulo


# --- Telegrafia (avisos de ataque) ----------------------------------------------------------
## Círculo vermelho no chão que se enche até o momento do golpe.
static func telegrafo_circulo(posicao: Vector3, raio: float, duracao: float, cor: Color = Color(1.0, 0.12, 0.05, 0.85)) -> MeshInstance3D:
	var pai := container(_arvore())
	if pai == null:
		return null
	var disco := MeshInstance3D.new()
	disco.mesh = _disco()
	disco.material_override = Materiais.telegrafo(false)
	disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(disco)
	disco.add_to_group(GRUPO_TELEGRAFOS)
	disco.global_position = posicao + Vector3(0, 0.06, 0)
	disco.scale = Vector3(raio, 1.0, raio)
	disco.set_instance_shader_parameter("cor", cor)
	disco.set_instance_shader_parameter("progresso", 0.0)
	var tween := disco.create_tween()
	tween.tween_method(func(v: float): disco.set_instance_shader_parameter("progresso", v), 0.0, 1.0, duracao)
	tween.tween_callback(disco.queue_free)
	return disco


## Retângulo de aviso (investidas, golpes em linha). `direcao` no plano XZ.
static func telegrafo_retangulo(origem: Vector3, direcao: Vector3, comprimento: float, largura: float,
		duracao: float, cor: Color = Color(1.0, 0.12, 0.05, 0.85)) -> MeshInstance3D:
	var pai := container(_arvore())
	if pai == null:
		return null
	var faixa := MeshInstance3D.new()
	faixa.mesh = _disco()
	faixa.material_override = Materiais.telegrafo(true)
	faixa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(faixa)
	faixa.add_to_group(GRUPO_TELEGRAFOS)
	var dir := FuncoesAuxiliares.achatar(direcao).normalized()
	if dir == Vector3.ZERO:
		dir = Vector3.FORWARD
	var centro := origem + dir * comprimento * 0.5 + Vector3(0, 0.06, 0)
	faixa.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP), centro)
	faixa.scale = Vector3(largura * 0.5, 1.0, comprimento * 0.5)
	faixa.set_instance_shader_parameter("cor", cor)
	faixa.set_instance_shader_parameter("progresso", 0.0)
	var tween := faixa.create_tween()
	tween.tween_method(func(v: float): faixa.set_instance_shader_parameter("progresso", v), 0.0, 1.0, duracao)
	tween.tween_callback(faixa.queue_free)
	return faixa
