class_name EfeitosMalditos
## O efeito único de cada Maldita (classe 6): objetos low-poly que contam a piada em cerca de 1 s e
## somem. Só visual e som (o dano já saiu no SistemaDeCombate). Nada cobre os avisos de ataque dos
## chefes, que são desenhados no chão: por isso as peças ficam de pé e o chão continua à mostra.
## Eixos da raiz: +Z = para onde a câmera olha (o que é grande fica lá na frente, sem tampar o skatista).

const DURACAO := 1.0
const VERDE := Constantes.COR_BRILHO_MALDITO
const SOMBRA := Color(0.1, 0.03, 0.14)


## `olhar`: para onde a câmera aponta (só a direção no chão importa).
static func soltar(id: StringName, centro: Vector3, olhar: Vector3) -> void:
	var pai := EfeitosVisuais.container(Engine.get_main_loop() as SceneTree)
	if pai == null:
		return
	var raiz := Node3D.new()
	raiz.name = "Maldita_%s" % id
	pai.add_child(raiz)
	raiz.global_position = centro
	raiz.rotation.y = atan2(olhar.x, olhar.z)
	match id:
		&"skate_or_die": _caveira(raiz)
		&"chifrada_do_capeta": _bode(raiz)
		&"rei_dos_ratos": _ratos(raiz)
		&"embargo_total": _muro(raiz)
		&"entrega_final": _entrega(raiz)
		&"roda_infernal": _roda(raiz)
		&"so_mais_uma": _piao(raiz)
	EfeitosVisuais.luz_rapida(centro + Vector3(0, 2.0, 0), VERDE, 8.0, 0.4)
	Audio.tocar("maldita_impacto", 0.0, 0.0)
	var t := raiz.create_tween()
	t.tween_interval(DURACAO + 0.25)
	t.tween_callback(raiz.queue_free)


static func _tremer(forca: float) -> void:
	if EfeitosVisuais.destino == null:
		Eventos.tremer_camera.emit(forca)


static func _peca(pai: Node3D, malha: MalhaLowPoly, material: Material = null) -> MeshInstance3D:
	var no := malha.instancia(material)
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(no)
	return no


static func _brilho() -> Material:
	return Materiais.brilhante(VERDE, 1.6)


## Fumaça verde translúcida (um pouco de volume, sem estourar).
static func _fumaca() -> Material:
	return Materiais.translucido(Color(VERDE.r, VERDE.g, VERDE.b, 0.5), true)


static func _sumir(no: Node3D, t: Tween, duracao := 0.2) -> void:
	t.tween_property(no, "scale", Vector3.ONE * 0.01, duracao).set_ease(Tween.EASE_IN)


# --- Skate or Die ---------------------------------------------------------------------------------
## Caveira montada com shapes quebrados: duas mandíbulas abertas sobem do chão e se fecham.
static func _caveira(raiz: Node3D) -> void:
	var cima := Node3D.new()
	var baixo := Node3D.new()
	# Na frente do skatista, de cara para a câmera.
	var base := Node3D.new()
	raiz.add_child(base)
	base.position = Vector3(0, 0, 7.5)
	base.rotation.y = PI
	base.add_child(cima)
	base.add_child(baixo)
	var osso := Color(0.86, 0.82, 0.7)
	var fundo := Color(0.05, 0.03, 0.06)
	var decks: Array[Color] = [Color(0.72, 0.16, 0.13), Color(0.8, 0.56, 0.16), Color(0.2, 0.4, 0.42), Color(0.5, 0.32, 0.18)]
	var m := MalhaLowPoly.new()
	# Crânio facetado por dentro e, por cima, shapes quebrados pregados de qualquer jeito.
	m.esfera(Vector3(0, 3.1, -0.3), Vector3(2.35, 2.0, 2.1), osso, 9, 6)
	m.caixa(Vector3(0, 1.55, 0.55), Vector3(2.5, 1.5, 2.2), osso.darkened(0.08))
	for i in 9:
		var a := deg_to_rad(-80.0 + i * 20.0)
		var baixo_da_tabua := Vector3(sin(a) * 2.35, 3.35 + 0.25 * (i % 2), cos(a) * 2.0 - 0.3)
		var topo := Vector3(sin(a) * 1.0, 5.15 + 0.45 * ((i * 7) % 3), cos(a) * 0.5 - 0.4)
		m.viga(baixo_da_tabua, topo, Vector2(0.72, 0.14), decks[i % 4])
	for lado: float in [-1.0, 1.0]:
		# Maçãs do rosto e olheiras fundas.
		m.viga(Vector3(lado * 0.55, 1.75, 1.75), Vector3(lado * 2.25, 2.35, 0.9), Vector2(0.5, 0.18), decks[1 if lado > 0 else 2])
		m.caixa(Vector3(lado * 0.95, 2.75, 1.5), Vector3(1.15, 1.0, 0.6), fundo, Vector3(-8, lado * 20.0, lado * 14.0))
	m.caixa(Vector3(0, 1.9, 1.72), Vector3(0.5, 0.5, 0.3), fundo, Vector3(0, 0, 45))
	for i in 7:
		m.caixa(Vector3(-0.96 + i * 0.32, 0.6, 1.5 - absf(i - 3.0) * 0.1), Vector3(0.27, 0.65 + 0.12 * (i % 2), 0.24), Color(0.97, 0.94, 0.85), Vector3(0, 0, (i - 3) * 2.0))
	_peca(cima, m)
	var olhos := MalhaLowPoly.new()
	for lado: float in [-1.0, 1.0]:
		olhos.caixa(Vector3(lado * 0.92, 2.72, 1.86), Vector3(0.36, 0.36, 0.1), Color.WHITE, Vector3(0, lado * 20.0, 45))
	_peca(cima, olhos, _brilho())
	var q := MalhaLowPoly.new()
	q.caixa(Vector3(0, -0.45, 1.2), Vector3(2.3, 0.6, 1.0), osso.darkened(0.15))
	for lado: float in [-1.0, 1.0]:
		q.viga(Vector3(lado * 1.15, -0.4, 1.2), Vector3(lado * 1.55, 0.9, -0.6), Vector2(0.45, 0.3), osso.darkened(0.25))
	q.viga(Vector3(-1.3, -0.55, 1.74), Vector3(1.3, -0.4, 1.74), Vector2(0.45, 0.12), decks[0])
	for i in 7:
		q.caixa(Vector3(-0.9 + i * 0.3, 0.05, 1.5 - absf(i - 3.0) * 0.1), Vector3(0.25, 0.55 + 0.1 * (i % 2), 0.22), Color(0.97, 0.94, 0.85))
	_peca(baixo, q)
	base.scale = Vector3.ONE * 0.88
	cima.position.y = -6.0
	cima.rotation.x = deg_to_rad(-22)
	baixo.position.y = -2.0
	var t := cima.create_tween()
	t.tween_property(cima, "position:y", 2.3, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.12)
	t.tween_property(cima, "position:y", 1.05, 0.09).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(cima, "rotation:x", 0.0, 0.09)
	t.tween_callback(func() -> void:
		_tremer(0.45)
		EfeitosVisuais.particulas(base.global_position + Vector3(0, 0.6, 0), osso, 26, 9.0, 0.22, 0.7, 14.0))
	t.tween_interval(0.35)
	_sumir(cima, t)
	var b := baixo.create_tween()
	b.tween_property(baixo, "position:y", 0.75, 0.26)
	b.tween_interval(0.56)
	_sumir(baixo, b)


# --- Chifrada do Capeta (Bode) ----------------------------------------------------------------------
static func _bode(raiz: Node3D) -> void:
	var bode := ModeloDoBode.criar()
	raiz.add_child(bode)
	(bode.get_node("Cabeca") as MeshInstance3D).material_override = Materiais.translucido(Color(0.16, 0.62, 0.08, 0.5), false)
	var solido := MeshInstance3D.new()
	solido.mesh = (bode.get_node("Cabeca") as MeshInstance3D).mesh
	solido.material_override = Materiais.personagem()
	solido.scale = Vector3.ONE * 0.95
	bode.add_child(solido)
	for no: Node in bode.get_children():
		(no as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Entra pela esquerda da tela e atravessa a rua logo à frente do skatista.
	bode.scale = Vector3.ONE * 4.6
	bode.position = Vector3(11.0, 3.2, 6.5)
	bode.rotation = Vector3(deg_to_rad(-18), -PI * 0.5 - 0.35, 0)
	var rastro := _emissor_de_fumaca(bode, 40, 0.6)
	rastro.position = Vector3(0, 0, -0.4)
	var t := bode.create_tween()
	t.tween_property(bode, "position:x", 6.0, 0.24).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(bode, "rotation:x", deg_to_rad(-34), 0.24)
	# Cabeçada: abaixa a testa e atravessa a rua.
	t.tween_property(bode, "position", Vector3(-13.0, 2.2, 6.5), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(bode, "rotation:x", deg_to_rad(42), 0.16)
	t.tween_callback(func() -> void:
		_tremer(0.4))
	t.tween_property(bode, "scale", Vector3.ONE * 0.05, 0.2)
	Audio.tocar("bode", -2.0, 0.0, 0.7)


static func _emissor_de_fumaca(pai: Node3D, quantidade: int, tamanho: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = quantidade
	p.lifetime = 0.5
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.35
	p.direction = Vector3.UP
	p.initial_velocity_max = 1.5
	p.gravity = Vector3(0, 2, 0)
	p.mesh = Materiais.malha_particula(tamanho, true)
	p.color = Color(VERDE.r, VERDE.g, VERDE.b, 0.35)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(p)
	return p


# --- Rei dos Ratos (Rata) -----------------------------------------------------------------------------
static func _malha_do_rato() -> ArrayMesh:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.2, 0), Vector3(0.32, 0.28, 0.66), Color(0.38, 0.36, 0.38))
	m.caixa(Vector3(0, 0.25, 0.4), Vector3(0.2, 0.2, 0.26), Color(0.46, 0.43, 0.44))
	m.caixa(Vector3(0, 0.4, 0.33), Vector3(0.34, 0.13, 0.04), Color(0.85, 0.6, 0.6))
	m.caixa(Vector3(0, 0.29, 0.53), Vector3(0.16, 0.04, 0.02), VERDE)
	m.viga(Vector3(0, 0.16, -0.33), Vector3(0.1, 0.22, -0.95), Vector2(0.05, 0.05), Color(0.85, 0.55, 0.6))
	return m.construir(Materiais.personagem())


## Maré: 54 ratos numa malha múltipla, em espiral que abre e termina saltando para o alto.
static func _ratos(raiz: Node3D) -> void:
	var n := 54
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _malha_do_rato()
	mm.instance_count = n
	var no := MultiMeshInstance3D.new()
	no.multimesh = mm
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.custom_aabb = AABB(Vector3(-11, -1, -11), Vector3(22, 9, 22))
	raiz.add_child(no)
	var mover := func(p: float) -> void:
		for i in n:
			var volta := float(i) / n
			var raio := lerpf(1.2, 8.0, smoothstep(0.0, 0.75, p)) * (0.45 + 0.55 * fmod(i * 0.618, 1.0))
			var angulo := volta * TAU * 3.0 + p * 9.0
			# Do lado da câmera os ratos correm rente ao chão, sem saltar na lente.
			var perto := sin(angulo) < -0.15
			raio = minf(raio, 3.6) if perto else raio
			var salto := 0.0 if perto else maxf(p - 0.62, 0.0) / 0.38
			var altura := absf(sin(p * 26.0 + i)) * 0.18 + sin(minf(salto, 1.0) * PI) * (2.5 + 2.5 * fmod(i * 0.37, 1.0))
			var tamanho := 1.0 - smoothstep(0.9, 1.0, p)
			var base := Basis(Vector3.UP, -angulo).rotated(Vector3(cos(angulo), 0, sin(angulo)), salto * 4.0)
			mm.set_instance_transform(i, Transform3D(base.scaled(Vector3.ONE * maxf(tamanho, 0.01) * 1.3), Vector3(cos(angulo) * raio, altura, sin(angulo) * raio)))
	mover.call(0.0)
	no.create_tween().tween_method(mover, 0.0, 1.0, DURACAO)
	Audio.tocar("zumbi_ataque", -8.0, 0.0, 2.4)


# --- Embargo Total (Tijolo) ---------------------------------------------------------------------------
## Parede redonda de tijolos que sobe fiada por fiada, com faixa de obra, e desaba para fora.
static func _muro(raiz: Node3D) -> void:
	var por_fiada := 22
	var fiadas := 7
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(1.14, 0.45, 0.5), Color(0.7, 0.29, 0.18), Vector3.ZERO, Color(0.8, 0.42, 0.28))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m.construir(Materiais.personagem())
	mm.instance_count = por_fiada * fiadas
	var no := MultiMeshInstance3D.new()
	no.multimesh = mm
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.custom_aabb = AABB(Vector3(-11, -4, -11), Vector3(22, 12, 22))
	raiz.add_child(no)
	var mover := func(p: float) -> void:
		var tombo := maxf(p - 0.52, 0.0) / 0.48
		for i in por_fiada * fiadas:
			var fiada := i / por_fiada
			var a := TAU * (i % por_fiada + (0.5 if fiada % 2 else 0.0)) / por_fiada
			var fora := Vector3(cos(a), 0, sin(a))
			if fora.z < -0.25 and fiada > 1:
				# Do lado da câmera o muro é baixo, para o skatista continuar à mostra.
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), fora * 4.4))
				continue
			var subida := smoothstep(fiada * 0.045, fiada * 0.045 + 0.16, p)
			var y := lerpf(-1.5, 0.28 + fiada * 0.53, subida)
			var solto := fmod(i * 0.618, 1.0)
			var caido := clampf(tombo * 1.35 - solto * 0.25, 0.0, 1.0)
			var raio := 4.4 + caido * (1.2 + fiada * 0.55 + solto * 1.4)
			y = maxf(y + sin(caido * PI) * 0.5 - caido * caido * (fiada * 0.53), 0.2 if subida >= 1.0 else y)
			var base := Basis(Vector3.UP, -a + PI * 0.5).rotated(fora.cross(Vector3.UP), -caido * (2.0 + solto * 5.0))
			var tamanho := 1.0 - smoothstep(0.92, 1.0, p)
			mm.set_instance_transform(i, Transform3D(base.scaled(Vector3.ONE * maxf(tamanho, 0.01)), fora * raio + Vector3(0, y, 0)))
	mover.call(0.0)
	no.create_tween().tween_method(mover, 0.0, 1.0, DURACAO + 0.1)
	# Placa de embargo com brilho verde, de pé no meio da fachada.
	var placa := MalhaLowPoly.new()
	placa.caixa(Vector3(0, 0, 0), Vector3(2.6, 1.1, 0.12), Color(0.93, 0.72, 0.1))
	for i in 5:
		placa.caixa(Vector3(-1.1 + i * 0.55, -0.42, 0.07), Vector3(0.24, 0.24, 0.03), Color(0.06, 0.06, 0.06), Vector3(0, 0, 25))
	var p_no := _peca(raiz, placa)
	p_no.position = Vector3(0, -1.0, 4.0)
	p_no.rotation.y = PI
	var letra := Label3D.new()
	letra.text = "EMBARGADO"
	letra.font = TemaDaInterface.fonte_titulo()
	letra.font_size = 64
	letra.pixel_size = 0.0062
	letra.modulate = Color(0.06, 0.06, 0.06)
	letra.outline_size = 0
	letra.position = Vector3(0, 0.12, 0.08)
	p_no.add_child(letra)
	var t := p_no.create_tween()
	t.tween_property(p_no, "position:y", 2.9, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.24)
	t.tween_callback(func() -> void:
		_tremer(0.5)
		EfeitosVisuais.poeira(raiz.global_position + Vector3(0, 0.3, 0), 30))
	t.tween_property(p_no, "rotation:x", deg_to_rad(85), 0.25).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(p_no, "position:y", 0.2, 0.25).set_ease(Tween.EASE_IN)


# --- Entrega Final (Corre) ------------------------------------------------------------------------------
static func _entrega(raiz: Node3D) -> void:
	# Moto fantasma (só o contorno do que já foi uma moto).
	var m := MalhaLowPoly.new()
	for z: float in [-0.95, 0.95]:
		m.tubo(Vector3(-0.09, 0.5, z), 0.5, 0.36, 0.18, 9, Color.WHITE, Vector3(0, 0, -90))
	m.viga(Vector3(0, 0.55, -0.9), Vector3(0, 0.95, 0.1), Vector2(0.22, 0.2), Color.WHITE)
	m.caixa(Vector3(0, 0.95, 0.05), Vector3(0.4, 0.34, 0.8), Color.WHITE)
	m.caixa(Vector3(0, 1.0, -0.6), Vector3(0.36, 0.16, 0.8), Color.WHITE)
	m.viga(Vector3(0, 0.5, 0.95), Vector3(0, 1.3, 0.55), Vector2(0.14, 0.14), Color.WHITE)
	m.viga(Vector3(-0.45, 1.35, 0.5), Vector3(0.45, 1.35, 0.5), Vector2(0.08, 0.08), Color.WHITE)
	m.caixa(Vector3(0, 1.15, 0.8), Vector3(0.3, 0.26, 0.16), Color.WHITE)
	var moto := _peca(raiz, m, _fumaca())
	moto.scale = Vector3.ONE * 1.7
	moto.position = Vector3(1.6, 0, -2.5)
	_emissor_de_fumaca(moto, 50, 0.45).position = Vector3(0, 0.4, -1.0)
	var tm := moto.create_tween()
	tm.tween_property(moto, "position:z", 13.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tm.parallel().tween_property(moto, "rotation:x", deg_to_rad(-24), 0.3)
	_sumir(moto, tm, 0.12)
	# Bag térmica no alto: incha e estoura em marmitas.
	var bag := MalhaLowPoly.new()
	bag.caixa(Vector3.ZERO, Vector3(1.4, 1.4, 1.4), Color(0.95, 0.4, 0.1))
	bag.caixa(Vector3(0, 0.74, 0), Vector3(1.46, 0.12, 1.46), Color(0.95, 0.85, 0.3))
	bag.caixa(Vector3(0, 0, 0.72), Vector3(0.9, 0.5, 0.04), Constantes.COR_PAPEL)
	var b := _peca(raiz, bag)
	b.position = Vector3(0, 1.2, 0)
	b.scale = Vector3.ONE * 0.4
	var marmita := MalhaLowPoly.new()
	marmita.caixa(Vector3.ZERO, Vector3(0.55, 0.22, 0.42), Color(0.75, 0.77, 0.8), Vector3.ZERO, Color(0.92, 0.9, 0.82))
	marmita.caixa(Vector3(0.1, 0.13, 0), Vector3(0.2, 0.08, 0.26), Color(0.42, 0.2, 0.1))
	marmita.caixa(Vector3(-0.13, 0.13, 0.05), Vector3(0.18, 0.06, 0.2), Color(0.55, 0.85, 0.2))
	var n := 34
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = marmita.construir(Materiais.personagem())
	mm.instance_count = n
	var chuva := MultiMeshInstance3D.new()
	chuva.multimesh = mm
	chuva.visible = false
	chuva.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chuva.custom_aabb = AABB(Vector3(-11, -1, -11), Vector3(22, 12, 22))
	raiz.add_child(chuva)
	var voar := func(p: float) -> void:
		for i in n:
			var a := i * 2.399
			var alcance := (2.5 + 6.5 * fmod(i * 0.618, 1.0)) * p
			var y := maxf(3.4 + (4.0 + 4.0 * fmod(i * 0.37, 1.0)) * p - 13.5 * p * p, 0.15)
			var base := Basis.from_euler(Vector3(p * (6.0 + i % 5), a, p * (4.0 + i % 3)))
			var tamanho := 1.35 * (1.0 - smoothstep(0.88, 1.0, p))
			mm.set_instance_transform(i, Transform3D(base.scaled(Vector3.ONE * maxf(tamanho, 0.01)), Vector3(cos(a) * alcance, y, sin(a) * alcance)))
	voar.call(0.0)
	var t := b.create_tween()
	t.tween_property(b, "position:y", 3.6, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(b, "scale", Vector3.ONE * 1.5, 0.24)
	t.parallel().tween_property(b, "rotation:y", 5.0, 0.24)
	t.tween_callback(func() -> void:
		b.visible = false
		chuva.visible = true
		EfeitosVisuais.explosao(raiz.global_position + Vector3(0, 3.0, 0), 5.0, Color(1.0, 0.55, 0.15))
		_tremer(0.45))
	t.tween_method(voar, 0.0, 1.0, 0.85)
	Audio.tocar("buzina", -6.0, 0.0, 1.2)


# --- Só Mais Uma (Fominha) --------------------------------------------------------------------------------
## Pião do tamanho de um carro que varre a rua em zigue-zague, com a corda ainda chicoteando atrás.
static func _piao(raiz: Node3D) -> void:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, 0, 0), 0.06, 0.7, 6, Color(0.75, 0.77, 0.8), Vector3.ZERO, 0.16)
	m.cilindro(Vector3(0, 0.55, 0), 0.25, 1.5, 10, Color(0.88, 0.22, 0.18), Vector3.ZERO, 1.75)
	m.cilindro(Vector3(0, 2.05, 0), 1.75, 0.45, 10, Color(1.0, 0.8, 0.12))
	m.cilindro(Vector3(0, 2.5, 0), 1.75, 0.8, 10, Color(0.16, 0.42, 0.82), Vector3.ZERO, 0.5)
	m.cilindro(Vector3(0, 3.3, 0), 0.3, 0.45, 8, Color(0.62, 0.42, 0.24))
	for i in 5:
		var a := TAU * i / 5.0
		m.caixa(Vector3(cos(a), 0, sin(a)) * 1.66 + Vector3(0, 2.28, 0), Vector3(0.42, 0.42, 0.2), Constantes.COR_PAPEL, Vector3(0, 90.0 - rad_to_deg(a), 0))
	var piao := Node3D.new()
	raiz.add_child(piao)
	var corpo := _peca(piao, m)
	var aro := MalhaLowPoly.new()
	aro.tubo(Vector3(0, 2.2, 0), 1.86, 1.7, 0.16, 14, Color.WHITE)
	_peca(corpo, aro, _brilho())
	_emissor_de_fumaca(piao, 44, 0.5).position = Vector3(0, 0.3, 0)
	var varrer := func(p: float) -> void:
		var x := lerpf(9.5, -9.5, p)
		piao.position = Vector3(x, absf(sin(p * PI * 3.0)) * 0.5, 5.6 + sin(p * TAU * 1.5) * 1.6)
		corpo.rotation = Vector3(sin(p * 15.0) * 0.12, p * 46.0, cos(p * 15.0) * 0.12)
		piao.scale = Vector3.ONE * (smoothstep(0.0, 0.14, p) * (1.0 - smoothstep(0.9, 1.0, p)) + 0.01)
	varrer.call(0.0)
	piao.create_tween().tween_method(varrer, 0.0, 1.0, DURACAO)
	var t := raiz.create_tween()
	for k in 3:
		t.tween_interval(DURACAO / 3.4)
		t.tween_callback(func() -> void:
			EfeitosVisuais.onda_de_impacto(piao.global_position + Vector3(0, 0.2, 0), 3.4, VERDE, 0.3, 1.2)
			EfeitosVisuais.poeira(piao.global_position, 12)
			_tremer(0.25))
	Audio.tocar("manobra", -4.0, 0.0, 0.5)


# --- Roda Infernal (Marrom) -------------------------------------------------------------------------------
static func _roda(raiz: Node3D) -> void:
	# Sombras de gente pulando em roda, todas na mesma malha.
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 1.75, 0.05), Vector3(0.42, 0.44, 0.4), SOMBRA)
	for i in 4:
		m.caixa(Vector3(0, 2.08, -0.18 + i * 0.13), Vector3(0.05, 0.3, 0.09), VERDE)
	m.caixa(Vector3(0, 1.15, 0), Vector3(0.55, 0.75, 0.32), SOMBRA)
	m.viga(Vector3(0.28, 1.4, 0), Vector3(0.75, 1.95, 0.2), Vector2(0.16, 0.16), SOMBRA)
	m.viga(Vector3(-0.28, 1.4, 0), Vector3(-0.7, 1.05, 0.35), Vector2(0.16, 0.16), SOMBRA)
	m.viga(Vector3(0.15, 0.8, 0), Vector3(0.3, 0.45, 0.45), Vector2(0.2, 0.2), SOMBRA)
	m.viga(Vector3(-0.15, 0.8, 0), Vector3(-0.25, 0.05, -0.3), Vector2(0.2, 0.2), SOMBRA)
	var n := 16
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m.construir(Materiais.personagem())
	mm.instance_count = n
	var roda := MultiMeshInstance3D.new()
	roda.multimesh = mm
	roda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	roda.custom_aabb = AABB(Vector3(-11, -1, -11), Vector3(22, 8, 22))
	raiz.add_child(roda)
	var girar := func(p: float) -> void:
		for i in n:
			var a := TAU * i / n + p * p * 11.0
			var raio := lerpf(2.5, 6.8, smoothstep(0.0, 0.8, p)) + sin(i * 1.9) * 0.6
			var tamanho := 1.45 * smoothstep(0.0, 0.12, p) * (1.0 - smoothstep(0.85, 1.0, p))
			if sin(a) < -0.05:
				tamanho = 0.0  # Passando atrás da câmera: não tampa o skatista.
			var pulo := absf(sin(p * 14.0 + i * 1.7)) * 0.9
			var base := Basis(Vector3.UP, -a).rotated(Vector3(cos(a), 0, sin(a)), sin(p * 20.0 + i) * 0.25)
			mm.set_instance_transform(i, Transform3D(base.scaled(Vector3.ONE * maxf(tamanho, 0.01)), Vector3(cos(a) * raio, pulo, sin(a) * raio)))
	girar.call(0.0)
	roda.create_tween().tween_method(girar, 0.0, 1.0, DURACAO + 0.05)
	# Amplificador que incha com o som até estourar.
	var a := MalhaLowPoly.new()
	a.caixa(Vector3(0, 0.95, 0), Vector3(1.7, 1.9, 0.9), Color(0.1, 0.1, 0.11))
	a.caixa(Vector3(0, 0.78, 0.46), Vector3(1.45, 1.3, 0.04), Color(0.28, 0.25, 0.22))
	a.caixa(Vector3(0, 1.66, 0.46), Vector3(1.45, 0.26, 0.05), Color(0.75, 0.62, 0.3))
	for i in 5:
		a.caixa(Vector3(-0.52 + i * 0.26, 1.66, 0.5), Vector3(0.1, 0.1, 0.06), Color(0.08, 0.08, 0.08))
	var amp := _peca(raiz, a)
	var cones := MalhaLowPoly.new()
	for x: float in [-0.36, 0.36]:
		for y: float in [0.48, 1.08]:
			cones.cilindro(Vector3(x, y, 0.48), 0.24, 0.05, 10, Color.WHITE, Vector3(90, 0, 0))
	_peca(amp, cones, _brilho())
	amp.position = Vector3(0, 0, 3.6)
	amp.rotation.y = PI
	amp.scale = Vector3.ONE * 0.1
	var t := amp.create_tween()
	t.tween_property(amp, "scale", Vector3.ONE * 1.3, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in 4:
		t.tween_property(amp, "scale", Vector3(1.55, 1.2, 1.55), 0.05)
		t.tween_callback(func() -> void: EfeitosVisuais.onda_de_impacto(amp.global_position + Vector3(0, 0.8, 0), 3.5, VERDE, 0.25, 1.4))
		t.tween_property(amp, "scale", Vector3(1.3, 1.45, 1.3), 0.07)
	t.tween_callback(func() -> void:
		amp.visible = false
		EfeitosVisuais.explosao(amp.global_position + Vector3(0, 1.0, 0), 4.5, VERDE)
		EfeitosVisuais.particulas(amp.global_position + Vector3(0, 1.2, 0), Color(0.1, 0.1, 0.11), 24, 11.0, 0.3, 0.8, 14.0)
		_tremer(0.5))
