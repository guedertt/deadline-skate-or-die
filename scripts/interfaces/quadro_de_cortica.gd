class_name QuadroDeCortica
extends Palco3D
## A cortiça da loja vista de perto: uma folha comprida, com um trecho por grupo de conquistas. Feita = o objeto
## dela pregado; faltando = silhueta a giz com a conta riscada embaixo. A escolhida se solta e gira na direita.
## Só desenha; os botões e o papel são da TelaDeConquistas. Câmera reta: 100 pixels por metro.

const PIXELS := 100.0
const COLUNAS := 5
const LINHAS := 3
const PASSO := Vector2(1.6, 1.78)
## Primeira casa e lugar do objeto solto, contados do meio da tela.
const PRIMEIRA := Vector2(-5.3, 1.72)
const SOLTO := Vector3(4.32, 1.42, 3.0)
const TAMANHO := 1.22
const TAMANHO_SOLTO := 2.15
const GIZ := Color(0.98, 0.96, 0.9)
const GIZ_APAGADO := Color(0.98, 0.96, 0.9, 0.62)
## Até esta meta a conta é de palitinho; acima, número.
const MAIOR_PALITO := 12

## Casas na ordem em que foram postas: {id, no, casa (Vector3), giro, feita, solto (0 a 1), pregando}.
var casas: Array[Dictionary] = []
var escolhida := -1

var _pagina := 0.0
var _alvo := 0.0
var _anel: MeshInstance3D
var _fotografo: FotoDaPeca
var _giro := 0.0
var _martelo: MeshInstance3D


func _init() -> void:
	super()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 7.2
	camera.far = 40.0
	ambiente(Color("8a5c36"), Color(0.92, 0.84, 0.76), 0.62)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-48, -34, 0)
	luz.light_color = Color(1.0, 0.93, 0.8)
	luz.light_energy = 0.8
	luz.shadow_enabled = true
	luz.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	luz.directional_shadow_max_distance = 40.0
	vista.add_child(luz)
	_montar_cortica()
	_anel = MeshInstance3D.new()
	_anel.mesh = _anel_de_giz()
	vista.add_child(_anel)
	_fotografo = FotoDaPeca.new()
	_fotografo.size = Vector2i(160, 160)
	_fotografo.pronta.connect(_por_silhueta)
	vista.add_child(_fotografo)  # fora do contêiner: ele mostraria a foto na tela inteira
	por_camera(Vector3(0, 0, 20))


static func largura() -> float:
	return BASE.x / PIXELS


static func casa_de(grupo: int, lugar: int) -> Vector3:
	return Vector3(grupo * largura() + PRIMEIRA.x + (lugar % COLUNAS) * PASSO.x, PRIMEIRA.y - (lugar / COLUNAS) * PASSO.y, 0.0)


func _montar_cortica() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 62
	var m := MalhaLowPoly.new()
	var paginas := TrofeusDasConquistas.GRUPOS.size()
	var de := -largura()
	var ate := largura() * paginas
	var cortica := Color("bd8850")
	m.quad(Vector3(de, -4, -0.3), Vector3(ate, -4, -0.3), Vector3(ate, 4, -0.3), Vector3(de, 4, -0.3), cortica, Vector3.BACK)
	# Grãos da cortiça: lascas chapadas, claras e escuras.
	for i in int((ate - de) * 46):
		var c := Vector2(rng.randf_range(de, ate), rng.randf_range(-3.7, 3.4))
		var r := rng.randf_range(0.03, 0.13)
		var a := rng.randf() * TAU
		var cor := cortica.darkened(rng.randf_range(0.08, 0.3)) if i % 3 else cortica.lightened(rng.randf_range(0.08, 0.2))
		var p: Array[Vector3] = []
		for k in 4:
			var v := c + Vector2.from_angle(a + k * TAU / 4.0) * r * rng.randf_range(0.6, 1.0)
			p.append(Vector3(v.x, v.y, -0.29))
		m.quad(p[0], p[1], p[2], p[3], cor, Vector3.BACK)
	malha(m)
	# Moldura de madeira em cima (onde ficam o título e os grupos) e embaixo.
	m = MalhaLowPoly.new()
	for x in range(int(de), int(ate), 4):
		var cor := Color("6b4527").lightened(rng.randf_range(0.0, 0.08))
		m.caixa(Vector3(x + 2.0, 3.24, 0.0), Vector3(3.97, 0.98, 0.7), cor)
		m.caixa(Vector3(x + 2.0, 2.77, 0.3), Vector3(3.97, 0.09, 0.34), cor.darkened(0.25))
		m.caixa(Vector3(x + 2.0, -3.62, 0.0), Vector3(3.97, 0.3, 0.7), cor)
		m.cilindro(Vector3(x + 0.2, 2.95, 0.36), 0.05, 0.04, 6, OficinaDeObjetos.FERRO, Vector3(90, 0, 0))
	malha(m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m = MalhaLowPoly.new()
	# Restos de quem usou antes: papel rasgado, tachinha solta, pedaço de fita.
	for g in paginas:
		for i in 9:
			var p := Vector3(g * largura() + rng.randf_range(-6.2, 2.4), rng.randf_range(-3.3, 2.5), -0.27)
			match i % 3:
				0:
					m.caixa(p, Vector3(rng.randf_range(0.2, 0.42), rng.randf_range(0.14, 0.3), 0.02), Constantes.COR_PAPEL.darkened(rng.randf_range(0.05, 0.25)), Vector3(0, 0, rng.randf_range(-30, 30)))
				1:
					m.cilindro(p, 0.05, 0.1, 7, [Constantes.COR_VERMELHO, Color("2f7fb8"), OficinaDeObjetos.OURO][rng.randi() % 3], Vector3(90, 0, 0))
				2:
					m.caixa(p, Vector3(0.4, 0.12, 0.02), Color("d8cda0"), Vector3(0, 0, rng.randf_range(-60, 60)))
	malha(m)


## Volta de giz falhada em torno da casa escolhida.
func _anel_de_giz() -> ArrayMesh:
	var m := MalhaLowPoly.new()
	for volta in 2:
		for i in 34:
			if (i * 7 + volta * 3) % 11 == 0:
				continue
			var a := TAU * i / 34.0
			var b := TAU * (i + 0.92) / 34.0
			var r := 0.76 + volta * 0.045 + 0.02 * sin(i * 1.9 + volta)
			m.viga(Vector3(cos(a) * r, sin(a) * r * 1.02, 0), Vector3(cos(b) * r, sin(b) * r * 1.02, 0), Vector2(0.026, 0.004), Color.WHITE)
	return m.construir(_giz(GIZ))


static func _giz(cor: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = cor
	if cor.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


## Põe uma conquista na casa. Devolve o retângulo dela na tela com o quadro na página do grupo.
func por(c: DadosDaConquista, grupo: int, lugar: int, feita: bool, pregar_depois := false) -> Rect2:
	var id := String(c.id)
	var casa := casa_de(grupo, lugar)
	var no: Node3D
	if feita:
		no = TrofeusDasConquistas.construir(id)
		no.scale = Vector3.ONE * TAMANHO
		var prego := MalhaLowPoly.new()  # prego e a marca clara que o objeto deixou
		prego.cilindro(casa + Vector3(0, 0.0, -0.285), 0.5, 0.004, 12, Color("cf9d63"), Vector3(90, 0, 0))
		prego.cilindro(casa + Vector3(0, 0.0, -0.28), 0.028, 0.16, 6, OficinaDeObjetos.FERRO, Vector3(90, 0, 0))
		prego.cilindro(casa + Vector3(0, 0.0, -0.12), 0.06, 0.03, 7, OficinaDeObjetos.FERRO.lightened(0.2), Vector3(90, 0, 0))
		malha(prego)
		no.visible = not pregar_depois
	else:
		var quadro := MeshInstance3D.new()
		var folha := QuadMesh.new()
		folha.size = Vector2.ONE * 1.3
		quadro.mesh = folha
		quadro.visible = false
		no = quadro
		_fotografo.pedir_objeto("trofeu:" + id, TrofeusDasConquistas.construir.bind(id))
		_riscar_conta(c, casa + Vector3(0, -0.78, -0.2))
	vista.add_child(no)
	no.position = casa
	casas.append({"id": id, "no": no, "casa": casa, "giro": Vector3(10, 24, ((lugar * 7 + grupo * 3) % 5 - 2) * 3.0), "feita": feita, "solto": 0.0, "pregando": pregar_depois})
	var pronta := FotoDaPeca.guardada("trofeu:" + id)
	if not feita and pronta:
		_por_silhueta("trofeu:" + id, pronta)
	_arrumar(casas.size() - 1)
	var meio := BASE * 0.5 + Vector2(casa.x - grupo * largura(), -casa.y) * PIXELS
	return Rect2(meio - Vector2(76, 80), Vector2(152, 168))


## Chegou a foto do objeto: vira contorno de giz.
func _por_silhueta(id: String, foto: Texture2D) -> void:
	for c in casas:
		if "trofeu:" + String(c.id) == id and not c.feita:
			var mat := ShaderMaterial.new()
			mat.shader = load("res://recursos/shaders/giz.gdshader")
			mat.set_shader_parameter("foto", foto)
			(c.no as MeshInstance3D).material_override = mat
			(c.no as MeshInstance3D).visible = true


## Conta pequena vira palitinho (riscado = feito, apagado = falta); grande, número.
func _riscar_conta(c: DadosDaConquista, onde: Vector3) -> void:
	var valor := Salvamento.valor_da_conquista(c)
	if c.meta > MAIOR_PALITO:
		var l := letra(TelaDeConquistas.conta(c), 0.25, GIZ)
		l.position = onde
		vista.add_child(l)
		return
	var total := int(c.meta)
	var feitos := mini(int(valor), total)
	var cheios := MalhaLowPoly.new()
	var vazios := MalhaLowPoly.new()
	var x := -(total - 1 + (total - 1) / 5) * 0.055
	for i in total:
		var m := cheios if i < feitos else vazios
		if i % 5 == 4:  # o quinto corta os quatro
			m.viga(onde + Vector3(x - 0.5, -0.07, 0.005), onde + Vector3(x - 0.02, 0.08, 0.005), Vector2(0.044, 0.004), Color.WHITE)
			x += 0.11
		else:
			m.viga(onde + Vector3(x - 0.01, -0.12, 0), onde + Vector3(x + 0.015, 0.12, 0), Vector2(0.044, 0.004), Color.WHITE)
			x += 0.11
	for par: Array in [[cheios, GIZ], [vazios, GIZ_APAGADO]]:
		if not (par[0] as MalhaLowPoly).esta_vazia():
			var no := MeshInstance3D.new()
			no.mesh = (par[0] as MalhaLowPoly).construir(_giz(par[1]))
			vista.add_child(no)


func ir_para(grupo: int, na_hora := false) -> void:
	_alvo = grupo
	if na_hora:
		_pagina = _alvo


## Quanto a cortiça já andou, em pixels.
func andou() -> float:
	return _pagina * BASE.x


func escolher(i: int) -> void:
	escolhida = i


## Empurrão no objeto solto (Enter ou clique).
func rodar() -> void:
	_giro += 5.0


func _process(delta: float) -> void:
	_pagina = lerpf(_pagina, _alvo, 1.0 - exp(-delta * 9.0)) if absf(_pagina - _alvo) > 0.001 else _alvo
	_lugar_da_camera = Vector3(_pagina * largura(), 0, 20)
	_balancar_camera(delta)
	_giro = lerpf(_giro, 0.7, 1.0 - exp(-delta * 2.2))
	for i in casas.size():
		var c := casas[i]
		var alvo := 1.0 if i == escolhida and not c.pregando else 0.0
		if is_equal_approx(c.solto, alvo) and alvo == 0.0:
			continue
		c.solto = move_toward(c.solto, alvo, delta * (20.0 if Configuracoes.reduzir_efeitos else 3.4))
		_arrumar(i, delta)
	_anel.visible = escolhida >= 0
	if escolhida >= 0:
		var destino: Vector3 = casas[escolhida].casa + Vector3(0, 0, -0.22)
		_anel.position = destino if _anel.position.distance_to(destino) > 4.0 else _anel.position.lerp(destino, 1.0 - exp(-delta * 18.0))


func _arrumar(i: int, delta := 0.0) -> void:
	var c := casas[i]
	if c.pregando:
		return
	var no: Node3D = c.no
	var t := ease(float(c.solto), -2.0)
	var casa: Vector3 = c.casa + (Vector3(0, 0, 0.42) if c.feita else Vector3(0, 0, -0.24))
	var fora := Vector3(_lugar_da_camera.x, 0, 0) + SOLTO
	no.position = casa.lerp(fora, t) + Vector3(0, sin(t * PI) * 0.5, sin(t * PI))
	var medida := lerpf(TAMANHO, TAMANHO_SOLTO, t) if c.feita else lerpf(1.0, 1.75, t)
	if c.feita:
		c["volta"] = float(c.get("volta", 0.0)) + delta * _giro if t > 0.0 else 0.0
		var giro: Vector3 = c.giro
		no.basis = (Basis.from_euler(Vector3(deg_to_rad(lerpf(giro.x, 12.0, t)), 0, deg_to_rad(giro.z * (1.0 - t)))) * Basis(Vector3.UP, deg_to_rad(giro.y) + float(c.volta) * t)).scaled(Vector3.ONE * medida)
	else:
		no.basis = Basis(Vector3(0, 0, 1), sin(Time.get_ticks_msec() * 0.0012) * 0.05 * t).scaled(Vector3.ONE * medida)


## O objeto novo chega voando e o martelo prega: pancada, poeira de cortiça e tremida.
func pregar(id: String) -> void:
	for c in casas:
		if c.id != id or not c.pregando:
			continue
		var no: Node3D = c.no
		var giro: Vector3 = c.giro
		var fim: Vector3 = c.casa + Vector3(0, 0, 0.42)
		no.visible = true
		no.position = fim + Vector3(0.6, 1.4, 6)
		no.rotation_degrees = giro + Vector3(0, 0, 50)
		no.scale = Vector3.ONE * TAMANHO * 1.8
		if _martelo == null:
			_martelo = _fazer_martelo()
			vista.add_child(_martelo)
		_martelo.visible = true
		_martelo.position = fim + Vector3(0.9, 0.2, 3)
		_martelo.rotation_degrees = Vector3(0, 0, -70)
		var tw := create_tween()
		tw.tween_property(no, "position", fim, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(no, "rotation_degrees", giro, 0.26)
		tw.parallel().tween_property(no, "scale", Vector3.ONE * TAMANHO, 0.26)
		for batida in 2:
			tw.tween_property(_martelo, "rotation_degrees:z", -80.0, 0.1)
			tw.tween_property(_martelo, "rotation_degrees:z", 8.0, 0.07).set_ease(Tween.EASE_IN)
			tw.tween_callback(_bater.bind(fim, batida))
		tw.tween_property(_martelo, "position", fim + Vector3(3, 3, 4), 0.2)
		tw.tween_callback(func() -> void:
			_martelo.visible = false
			c.pregando = false)
		await tw.finished
		return


func _bater(onde: Vector3, batida: int) -> void:
	Audio.tocar("impacto" if batida == 0 else "impacto_forte", -4.0)
	Audio.tocar("madeira_aperta", -2.0)
	estilhacos(onde + Vector3(0, 0, 0.2), Color("e0b27c"), 14, 0.9, 0.06)
	tremer(0.05 + 0.03 * batida)


func _fazer_martelo() -> MeshInstance3D:
	var o := OficinaDeObjetos.new()
	o.cano(Vector3(120, -10, 0), Vector3(6, 0, 0), 6, OficinaDeObjetos.MADEIRA)
	o.cano(Vector3(0, -26, 0), Vector3(0, 12, 0), 12, OficinaDeObjetos.FERRO_ESCURO, 8)
	o.cano(Vector3(0, 12, 0), Vector3(-8, 36, 0), 9, OficinaDeObjetos.FERRO, 6, 2)
	return o.modelo()
