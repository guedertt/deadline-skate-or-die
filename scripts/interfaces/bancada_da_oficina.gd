class_name BancadaDaOficina
extends Palco3D
## A bancada do Sucateiro, vista de cima e de lado, com a lâmpada balançando. Cada melhoria é uma peça em cima
## de uma chapa: nível comprado = parafuso apertado no furo; o preço fica a giz na madeira. Comprar aperta o
## parafuso com a chave e solta faísca; sem latinhas a chave escorrega e o preço treme.
## Só desenha; botões e textos são da TelaDeDesbloqueios.

const COLUNAS := 4
const PASSO := Vector2(2.12, 2.24)
const GIZ := Color(0.98, 0.96, 0.9)
const GIZ_VERMELHO := Color(1.0, 0.5, 0.42)
const FAISCA := Color("ffd45a")
const ALTURA_DA_PECA := 0.62

## {id, raiz, peca, parafusos (Array), furos, preco (Label3D), travada, alto (0 a 1), volta, tranco}.
var lugares: Array[Dictionary] = []
var escolhido := -1

var _lampada: Node3D
var _foco: SpotLight3D
var _moldura: MeshInstance3D
var _chave: MeshInstance3D
var _tempo := 0.0
var _tween: Tween


func _init() -> void:
	super()
	camera.fov = 36.0
	camera.rotation_degrees = Vector3(-46, 0, 0)
	camera.far = 40.0
	por_camera(Vector3(0, 6.55, 6.5))
	ambiente(Color("0d0f14"), Color(0.5, 0.58, 0.78), 0.42)
	_montar_bancada()
	_montar_lampada()
	_moldura = _riscar_moldura()
	_moldura.visible = false
	_chave = PecasDaBancada.chave()
	_chave.visible = false
	vista.add_child(_chave)


static func lugar_de(i: int) -> Vector3:
	return Vector3((i % COLUNAS - (COLUNAS - 1) * 0.5) * PASSO.x, 0, -1.42 + (i / COLUNAS) * PASSO.y)


func _montar_bancada() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 26
	var m := MalhaLowPoly.new()
	var madeira := Color("5d4a3c")
	for i in 7:  # tampo de tábuas grossas, engraxado
		m.caixa(Vector3(0, -0.12, -2.5 + i * 0.86), Vector3(13.0, 0.24, 0.83), madeira.lightened(rng.randf_range(0.0, 0.09)))
	for i in 26:
		var r := rng.randf_range(0.1, 0.42)
		m.cilindro(Vector3(rng.randf_range(-5.4, 5.4), 0.001, rng.randf_range(-2.6, 2.8)), r, 0.003 + i * 0.0003, 9, madeira.darkened(rng.randf_range(0.2, 0.42)))
	for i in 30:  # cortes de serra
		var p := Vector3(rng.randf_range(-5.4, 5.4), 0.008, rng.randf_range(-2.7, 2.9))
		m.caixa(p, Vector3(rng.randf_range(0.2, 0.7), 0.004, 0.02), madeira.darkened(0.5), Vector3(0, rng.randf_range(-70, 70), 0))
	# Painel de ferramentas no fundo.
	m.caixa(Vector3(0, 1.4, -3.15), Vector3(13.0, 3.2, 0.2), Color("3c4552"))
	for x in 26:
		for y in 4:
			m.caixa(Vector3(-6.2 + x * 0.5, 0.35 + y * 0.42, -3.04), Vector3(0.05, 0.05, 0.02), Color("232a33"))
	malha(m)
	var o := OficinaDeObjetos.new()
	o.m.base = Transform3D(Basis.from_scale(Vector3.ONE * 0.01), Vector3(0, 0, 0))
	# Ferramentas penduradas: serrote, martelo, alicate, chaves.
	o.m.base.origin = Vector3(-4.3, 0.95, -2.95)
	o.placa(OficinaDeObjetos.pontos([-60, 14, 40, 22, 40, -10, -60, 4]), -2, 2, OficinaDeObjetos.FERRO)
	o.caixa(Vector3(56, 4, 0), Vector3(36, 40, 8), OficinaDeObjetos.VERMELHO)
	o.m.base.origin = Vector3(-2.7, 0.9, -2.95)
	o.cano(Vector3(0, -50, 0), Vector3(0, 30, 0), 5, OficinaDeObjetos.MADEIRA)
	o.cano(Vector3(-24, 32, 0), Vector3(24, 32, 0), 10, OficinaDeObjetos.FERRO_ESCURO)
	for i in 4:
		o.m.base.origin = Vector3(0.2 + i * 0.36, 1.05 - i * 0.05, -2.95)
		o.cano(Vector3(0, -40 + i * 6, 0), Vector3(0, 26, 0), 4, OficinaDeObjetos.FERRO.lightened(0.1))
		o.aro(Vector3(0, 34, 0), 9, 4, OficinaDeObjetos.FERRO.lightened(0.1), 7, 0.85, 1.65)
	# Morsa na ponta esquerda da bancada.
	o.m.base = Transform3D(Basis(Vector3.UP, 0.35).scaled(Vector3.ONE * 0.01), Vector3(-4.72, 0.0, -0.3))
	var azul := Color("2c5f86")
	o.caixa(Vector3(0, 12, 0), Vector3(60, 24, 60), azul.darkened(0.2))
	o.caixa(Vector3(0, 42, -22), Vector3(64, 40, 22), azul)
	o.caixa(Vector3(0, 42, 20), Vector3(64, 40, 18), azul)
	o.caixa(Vector3(0, 60, -9), Vector3(60, 12, 6), OficinaDeObjetos.FERRO)
	o.caixa(Vector3(0, 60, 9), Vector3(60, 12, 6), OficinaDeObjetos.FERRO)
	o.cano(Vector3(0, 40, 28), Vector3(0, 40, 62), 6, OficinaDeObjetos.FERRO)
	o.cano(Vector3(-26, 40, 60), Vector3(26, 40, 60), 3.4, OficinaDeObjetos.FERRO)
	# Potes de parafuso na ponta direita.
	for i in 3:
		o.m.base = Transform3D(Basis.from_scale(Vector3.ONE * 0.01), Vector3(4.5 + (i % 2) * 0.42, 0, -2.1 + i * 0.85))
		var cor: Color = [OficinaDeObjetos.LATAO, OficinaDeObjetos.FERRO, OficinaDeObjetos.FERRUGEM][i]
		o.m.cilindro(Vector3.ZERO, 28, 50, 10, Color("9fc0c4").darkened(0.35))
		o.m.cilindro(Vector3(0, 4, 0), 28.6, 34, 10, cor.darkened(0.15))
		o.m.cilindro(Vector3(0, 50, 0), 30, 9, 10, [OficinaDeObjetos.VERMELHO, OficinaDeObjetos.OURO, azul][i])
		for k in 5:
			o.m.base.origin.y = 0.0
			o.m.cilindro(Vector3(-46 + k * 9 + i * 5, 0, 44 + (k * 13) % 17), 4, 5, 6, cor)
	malha(o.m)


func _montar_lampada() -> void:
	_lampada = Node3D.new()
	_lampada.position = Vector3(0, 5.6, -1.3)
	vista.add_child(_lampada)
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, -2.1, 0), 0.02, 2.1, 5, OficinaDeObjetos.TINTA)
	m.cilindro(Vector3(0, -2.35, 0), 0.52, 0.3, 10, Color("2f6b4a"), Vector3.ZERO, 0.12, false)
	malha(m, _lampada).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bulbo := MeshInstance3D.new()
	var esfera := MalhaLowPoly.new()
	esfera.esfera(Vector3(0, -2.36, 0), Vector3.ONE * 0.13, Color.WHITE, 8, 6)
	bulbo.mesh = esfera.construir(Materiais.brilhante(Color("fff0b8"), 1.4))
	_lampada.add_child(bulbo)
	_foco = SpotLight3D.new()
	_foco.position = Vector3(0, -1.2, 0.6)
	_foco.rotation_degrees = Vector3(-80, 0, 0)
	_foco.spot_range = 11.0
	bulbo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_foco.spot_angle = 62.0
	_foco.spot_attenuation = 0.6
	_foco.light_color = Color(1.0, 0.82, 0.55)
	_foco.light_energy = 5.0
	_foco.shadow_enabled = true
	_lampada.add_child(_foco)


func _riscar_moldura() -> MeshInstance3D:
	var m := MalhaLowPoly.new()
	var c := Vector2(PecasDaBancada.CHAPA.x * 0.5 + 0.12, PecasDaBancada.CHAPA.z * 0.5 + 0.1)
	var cantos := [Vector3(-c.x, 0, -c.y), Vector3(c.x, 0, -c.y), Vector3(c.x, 0, c.y), Vector3(-c.x, 0, c.y)]
	for volta in 2:
		for i in 4:
			var de: Vector3 = cantos[i] * (1.0 + volta * 0.05)
			var ate: Vector3 = cantos[(i + 1) % 4] * (1.05 - volta * 0.04)
			m.viga(de.lerp(ate, -0.04), de.lerp(ate, 1.05), Vector2(0.03, 0.005), Color.WHITE)
	var no := MeshInstance3D.new()
	no.mesh = m.construir(QuadroDeCortica._giz(GIZ))
	vista.add_child(no)
	return no


## Põe uma melhoria na bancada e devolve o retângulo dela na tela.
func por(dados: DadosDaMelhoriaPermanente) -> Rect2:
	var i := lugares.size()
	var raiz := Node3D.new()
	raiz.position = lugar_de(i)
	vista.add_child(raiz)
	raiz.add_child(PecasDaBancada.chapa(dados.nivel_maximo))
	var peca := PecasDaBancada.construir(String(dados.id))
	raiz.add_child(peca)
	var preco := letra("", 0.34, GIZ)
	preco.position = Vector3(0, 0.17, 0.82)
	preco.rotation_degrees = Vector3(-62, 0, 0)
	raiz.add_child(preco)
	lugares.append({"id": String(dados.id), "raiz": raiz, "peca": peca, "parafusos": [], "furos": PecasDaBancada.furos(dados.nivel_maximo), "preco": preco,
		"travada": false, "alto": 0.0, "volta": 0.0, "tranco": 0.0, "treme": 0.0})
	_arrumar(i, 0.0)
	return retangulo_de(AABB(lugar_de(i) + Vector3(-0.68, 0, -0.5), Vector3(1.36, 1.0, 1.35))).grow(4)


func atualizar(i: int, nivel: int, preco: String, da_pra: bool, travada: bool) -> void:
	var l := lugares[i]
	while (l.parafusos as Array).size() < nivel:
		_por_parafuso(l)
	(l.preco as Label3D).text = preco
	(l.preco as Label3D).modulate = GIZ if da_pra else GIZ_VERMELHO
	l.travada = travada
	# Travada fica no escuro, só o vulto.
	(l.peca as MeshInstance3D).material_override = _escuro() if travada else null


static func _escuro() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.11, 0.14)
	mat.roughness = 1.0
	return mat


func parafusos_de(i: int) -> int:
	return (lugares[i].parafusos as Array).size()


func _por_parafuso(l: Dictionary) -> MeshInstance3D:
	var no := PecasDaBancada.parafuso_de_nivel()
	no.position = (l.furos as PackedVector3Array)[(l.parafusos as Array).size()]
	no.rotation.y = (l.parafusos as Array).size() * 1.3
	(l.raiz as Node3D).add_child(no)
	(l.parafusos as Array).append(no)
	return no


func escolher(i: int) -> void:
	escolhido = i
	_moldura.visible = i >= 0
	if i >= 0:
		_moldura.position = lugar_de(i) + Vector3(0, 0.02, 0)


## O parafuso desce girando, a chave dá duas voltas e a faísca voa.
func apertar(i: int) -> void:
	var l := lugares[i]
	var no := _por_parafuso(l)
	var fim := no.position
	var onde := (l.raiz as Node3D).position + fim
	_soltar_tween()
	no.position = fim + Vector3(0, 0.9, 0.2)
	_chave.visible = true
	_chave.rotation = Vector3(-PI * 0.5, 0.7, 0)
	_chave.position = onde + Vector3(0, 1.1, 0)
	_tween = create_tween()
	_tween.tween_property(no, "position", fim + Vector3(0, 0.1, 0), 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_tween.parallel().tween_property(_chave, "position", onde + Vector3(0, 0.16, 0), 0.18)
	for volta in 2:
		_tween.tween_callback(_faiscar.bind(onde, volta))
		_tween.tween_property(_chave, "rotation:y", 0.7 - 1.1, 0.13).set_trans(Tween.TRANS_QUAD)
		_tween.parallel().tween_property(no, "rotation:y", no.rotation.y - (volta + 1) * 1.6, 0.13)
		_tween.parallel().tween_property(no, "position", fim + Vector3(0, 0.05 * (1 - volta), 0), 0.13)
		if volta == 0:
			_tween.tween_property(_chave, "rotation:y", 0.7, 0.07)
	_tween.tween_callback(func() -> void:
		l.tranco = 1.0
		Audio.tocar("compra", -3.0))
	_tween.tween_property(_chave, "position", onde + Vector3(1.6, 2.6, 1.0), 0.2).set_ease(Tween.EASE_IN)
	_tween.tween_callback(func() -> void: _chave.visible = false)


func _faiscar(onde: Vector3, volta: int) -> void:
	Audio.tocar("carta_metal", -5.0 + volta * 2.0, 0.05, 1.0 + volta * 0.15)
	estilhacos(onde + Vector3(0, 0.12, 0), FAISCA, 12 + volta * 8, 0.85, 0.035)
	tremer(0.03)


## Sem latinhas (ou sem estrelas): a chave passa direto e o preço treme.
func escorregar(i: int) -> void:
	var l := lugares[i]
	var furos: PackedVector3Array = l.furos
	var onde := (l.raiz as Node3D).position + furos[mini((l.parafusos as Array).size(), furos.size() - 1)]
	_soltar_tween()
	_chave.visible = true
	_chave.position = onde + Vector3(-0.2, 0.2, 0)
	_chave.rotation = Vector3(-PI * 0.5, 0.5, 0)
	l.treme = 1.0
	Audio.tocar("erro", -6.0)
	Audio.tocar("carta_metal", -10.0, 0.05, 0.7)
	_tween = create_tween()
	_tween.tween_property(_chave, "position", onde + Vector3(1.0, 0.14, 0.55), 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_tween.parallel().tween_property(_chave, "rotation", Vector3(-PI * 0.5, -1.0, 0.5), 0.16)
	_tween.tween_property(_chave, "position", onde + Vector3(1.5, 0.7, 0.9), 0.12)
	_tween.tween_property(_chave, "position", onde + Vector3(1.8, -0.4, 2.4), 0.2).set_ease(Tween.EASE_IN)
	_tween.tween_callback(func() -> void: _chave.visible = false)


## Compra em cima de compra: a animação de antes termina na hora.
func _soltar_tween() -> void:
	if _tween and _tween.is_running():
		_tween.kill()
		for l in lugares:
			for k in (l.parafusos as Array).size():
				(l.parafusos[k] as Node3D).position = (l.furos as PackedVector3Array)[k]


func _process(delta: float) -> void:
	_tempo += delta
	_balancar_camera(delta)
	if not Configuracoes.reduzir_efeitos:
		_lampada.rotation.z = sin(_tempo * 1.1) * 0.035
		_lampada.rotation.x = sin(_tempo * 0.8 + 1.0) * 0.02
	for i in lugares.size():
		_arrumar(i, delta)


func _arrumar(i: int, delta: float) -> void:
	var l := lugares[i]
	var alvo := 1.0 if i == escolhido else 0.0
	l.alto = move_toward(l.alto, alvo, delta * 5.0)
	l.tranco = move_toward(l.tranco, 0.0, delta * 3.0)
	l.treme = move_toward(l.treme, 0.0, delta * 2.2)
	l.volta = float(l.volta) + delta * 0.9 if alvo > 0.0 else lerp_angle(l.volta, 0.0, 1.0 - exp(-delta * 6.0))
	var alto: float = ease(float(l.alto), -2.0)
	var pulo: float = sin(float(l.tranco) * PI) * 0.22
	var peca: Node3D = l.peca
	peca.position = Vector3(0, ALTURA_DA_PECA - 0.04 + alto * 0.16 + pulo, -0.14)
	peca.scale = Vector3.ONE * (1.0 + alto * 0.12)
	peca.rotation = Vector3(-0.42, 0.32 + float(l.volta), 0)
	var tremida: float = l.treme
	(l.preco as Label3D).position.x = sin(_tempo * 70.0) * 0.07 * tremida
	(l.preco as Label3D).scale = Vector3.ONE * (1.0 + 0.25 * tremida)
