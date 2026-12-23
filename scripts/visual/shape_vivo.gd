class_name ShapeVivo
extends Node3D
## O que faz um shape raro, épico, lendário ou maldito parecer vivo: a estampa que se mexe
## (shape_vivo.gdshader) e as partes soltas (tampa, peixe, placas, boca, ponteiros). Fica dentro do skate
## montado, então vai junto para a loja, a seleção, o mapa, a fase, as cutscenes e a mão do skatista.
## Só visual: nada aqui passa por cima de onde vão os pés enquanto o skate está no chão.

const MODOS := {"disco": 1, "aquario": 2, "glub_pura": 3, "lava": 4, "tv": 5, "amplificador": 6, "freezer": 7, "asfalto": 8, "caixao": 9,
	"boca": 10, "prazo": 11, "neon": 12, "raio_x": 13, "vitral": 14, "fliperama": 15, "ouro": 16, "lata": 16, "pizza": 17}
const TOPO := FormasDeShape.TOPO

static var _malhas := {}

## Quem diz se há manobra acontecendo (o rastro da família); sem fonte, o shape só respira.
var fonte: FitaDeRastro
var deck: DadosDoComponente
## 0 = parado, 1 = no meio da manobra.
var atividade := 0.0
## Combo da partida (EfeitosDoShape avisa); reagem o relógio e a boca.
var combo := 0
var pulso := 0.0

var _estampa: MeshInstance3D
var _lixa := ""
var _partes: Array[Node3D] = []
var _tempo := 0.0
var _mexer := Callable()


static func material(dados: DadosDoComponente, textura: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://recursos/shaders/shape_vivo.gdshader")
	m.set_shader_parameter("textura", textura)
	m.set_shader_parameter("modo", MODOS.get(dados.vida, 0))
	m.set_shader_parameter("cor_viva", dados.cor_secundaria)
	m.set_shader_parameter("medida", FormasDeShape.medida(dados.formato).size)
	return m


func montar(dados: DadosDoComponente, lixa: String) -> void:
	deck = dados
	_lixa = lixa
	_estampa = get_parent().get_node_or_null("Estampa") as MeshInstance3D
	_tempo = randf() * 5.0
	if has_method("_montar_" + deck.vida):
		call("_montar_" + deck.vida)
	if has_method("_mexer_" + deck.vida):
		_mexer = Callable(self, "_mexer_" + deck.vida)
		_mexer.call(0.0)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_tempo += delta
	atividade = move_toward(atividade, 1.0 if fonte != null and is_instance_valid(fonte) and fonte.ligada else 0.0, delta * 7.0)
	pulso = move_toward(pulso, 0.0, delta * 2.5)
	if _estampa:
		_avisar(_estampa)
	if _mexer.is_valid():
		_mexer.call(delta)


func _avisar(no: MeshInstance3D) -> void:
	no.set_instance_shader_parameter("atividade", atividade)
	no.set_instance_shader_parameter("combo", float(combo))
	no.set_instance_shader_parameter("pulso", pulso)


## Parte solta com eixo próprio. `desenho` preenche a malha uma vez só (reaproveitada).
func _parte(nome: String, onde: Vector3, desenho: Callable) -> Node3D:
	var chave := "%s_%s" % [deck.id, nome]
	if not _malhas.has(chave):
		var m := MalhaLowPoly.new()
		desenho.call(m)
		_malhas[chave] = m.construir(Materiais.personagem())
	var no := MeshInstance3D.new()
	no.name = nome
	no.mesh = _malhas[chave]
	no.position = onde
	add_child(no)
	_partes.append(no)
	return no


# --- Neon: tubos acesos na beirada, um de cada cor ------------------------------------------------------------
func _montar_neon() -> void:
	var beira: PackedVector2Array = FormasDeShape.forma("neon")["contornos"][0]
	var f := FormasDeShape.forma("neon")
	for lado: float in [-1.0, 1.0]:
		var tubo := _parte("Tubo%d" % int(lado), Vector3.ZERO, func(m: MalhaLowPoly) -> void:
			for i in beira.size():
				var a := beira[i]
				var b := beira[(i + 1) % beira.size()]
				if (a.x + b.x) * lado >= 0.0 and a.distance_to(b) > 0.004:
					m.viga(Vector3(a.x, FormasDeShape.altura(f, a.y) - 0.004, a.y), Vector3(b.x, FormasDeShape.altura(f, b.y) - 0.004, b.y), Vector2(0.013, 0.013), Color.WHITE)) as MeshInstance3D
		tubo.material_override = Materiais.brilhante(deck.cor_secundaria if lado < 0.0 else Color(1.0, 0.3, 0.75), 1.8)


func _mexer_neon(_delta: float) -> void:
	# Um tubo falha de vez em quando, como letreiro velho.
	_partes[0].visible = not (fmod(_tempo, 3.7) > 3.5 and fmod(_tempo, 0.1) < 0.05) or Configuracoes.reduzir_efeitos


# --- Caixa de pizza: a tampa bate ------------------------------------------------------------------------
func _montar_pizza() -> void:
	_parte("Tampa", Vector3(0, TOPO, -0.3), func(m: MalhaLowPoly) -> void:
		m.caixa(Vector3(0, 0, -0.12), Vector3(0.6, 0.012, 0.24), deck.cor_primaria.lightened(0.08))
		m.caixa(Vector3(0, 0.008, -0.12), Vector3(0.34, 0.004, 0.12), deck.cor_secundaria)
		m.caixa(Vector3(0, -0.012, -0.236), Vector3(0.6, 0.03, 0.01), deck.cor_primaria))


func _mexer_pizza(_delta: float) -> void:
	_partes[0].rotation.x = deg_to_rad(16.0 + 3.0 * sin(_tempo * 1.4) + atividade * (28.0 + 26.0 * sin(_tempo * 26.0)))


# --- Aquário: o peixe-zumbi olha para os lados ------------------------------------------------------------
func _montar_aquario() -> void:
	_parte("Peixe", Vector3(0, TOPO + 0.028, 0.385), func(m: MalhaLowPoly) -> void:
		var pele := Color(0.55, 0.78, 0.4)
		m.esfera(Vector3.ZERO, Vector3(0.026, 0.026, 0.046), pele, 7, 5)
		m.prisma(PackedVector2Array([Vector2(-0.04, 0), Vector2(-0.078, 0.028), Vector2(-0.068, 0), Vector2(-0.078, -0.022)]), 0.008, deck.cor_secundaria)
		m.prisma(PackedVector2Array([Vector2(0.015, 0.022), Vector2(-0.02, 0.022), Vector2(-0.025, 0.046)]), 0.006, deck.cor_secundaria)
		for x: float in [-0.022, 0.022]:
			m.esfera(Vector3(x, 0.01, 0.024), Vector3.ONE * 0.011, Color(0.98, 0.96, 0.8), 6, 4)
			m.esfera(Vector3(x * 1.35, 0.01, 0.028), Vector3.ONE * 0.005, Color(0.06, 0.05, 0.05), 5, 3)
		for x: float in [-0.008, 0.0, 0.008]:
			m.caixa(Vector3(x, -0.012, 0.043), Vector3(0.005, 0.009, 0.004), Color(0.98, 0.97, 0.9)))


func _mexer_aquario(_delta: float) -> void:
	# Olha para um lado, para, olha para o outro.
	var olhar := clampf(sin(_tempo * 0.9) * 3.0, -1.0, 1.0)
	_partes[0].rotation = Vector3(sin(_tempo * 2.1) * 0.12, olhar * 1.1 + sin(_tempo * 9.0) * 0.06 * (1.0 + atividade * 4.0), 0)
	_partes[0].position.y = TOPO + 0.028 + sin(_tempo * 1.7) * 0.006 + atividade * 0.03


# --- Lava: pedaços da crosta sobem e descem --------------------------------------------------------------
func _montar_lava() -> void:
	for i in 4:
		_parte("Crosta%d" % i, Vector3([-0.09, 0.08, -0.07, 0.05][i], TOPO, [0.41, 0.4, -0.42, -0.39][i]), func(m: MalhaLowPoly) -> void:
			m.cilindro(Vector3(0, -0.01, 0), 0.036 + 0.006 * i, 0.03, 5, deck.cor_primaria.lightened(0.08), Vector3(0, 30 * i, 0), 0.026)
			m.cilindro(Vector3(0, -0.012, 0), 0.043 + 0.006 * i, 0.012, 5, Color(1.0, 0.5, 0.1), Vector3(0, 30 * i, 0)))


func _mexer_lava(_delta: float) -> void:
	for i in _partes.size():
		_partes[i].position.y = FormasDeShape.altura({"nose": 12.0, "tail": 14.0}, _partes[i].position.z) + 0.006 * sin(_tempo * 1.8 + i * 1.9) + atividade * 0.05 * absf(sin(_tempo * 5.0 + i))


# --- Amplificador: os cones pulsam -------------------------------------------------------------------------
func _montar_amplificador() -> void:
	for i in 3:
		_parte("Cone%d" % i, [Vector3(0, TOPO + 0.001, 0), Vector3(0, TOPO - 0.041, 0), Vector3(0, TOPO - 0.041, 0.34)][i], func(m: MalhaLowPoly) -> void:
			var lado := 1.0 if i == 0 else -1.0
			m.tubo(Vector3.ZERO if lado > 0.0 else Vector3(0, -0.006, 0), 0.088, 0.074, 0.006, 14, Color(0.32, 0.31, 0.33))
			m.cilindro(Vector3.ZERO, 0.074, 0.004, 14, Color(0.2, 0.19, 0.2), Vector3(0 if lado > 0.0 else 180, 0, 0), 0.05)
			m.cilindro(Vector3.ZERO, 0.03, 0.01, 10, deck.cor_secundaria, Vector3(0 if lado > 0.0 else 180, 0, 0), 0.018))


func _mexer_amplificador(_delta: float) -> void:
	var batida := pow(0.5 + 0.5 * sin(_tempo * 7.5), 4.0) * (0.5 + atividade * 0.5) + pulso
	for i in _partes.size():
		_partes[i].scale = Vector3(1.0 + batida * 0.07, 1.0 + batida * 1.1, 1.0 + batida * 0.07)


# --- Asfalto Vivo: três placas que se soltam e se remontam -----------------------------------------------
func _montar_asfalto() -> void:
	for i in 3:
		var chave := "asfalto_%d" % i
		if not _malhas.has(chave):
			_malhas[chave] = FormasDeShape.malhas("asfalto", deck.cor_primaria.darkened(0.25), [FormasDeShape.pedaco(i)])
		var eixo := Node3D.new()
		eixo.name = "Placa%d" % i
		eixo.position = Vector3(0, TOPO, (i - 1) * 0.31)
		add_child(eixo)
		for parte: String in ["corpo", "estampa", "lixa"]:
			var no := MeshInstance3D.new()
			no.mesh = _malhas[chave][parte]
			no.material_override = {"corpo": Materiais.personagem(), "estampa": ConstrutorDeSkate.material_da_estampa(deck), "lixa": ConstrutorDeSkate.material_da_lixa(_lixa)}[parte]
			no.position = -eixo.position
			eixo.add_child(no)
		_partes.append(eixo)


func _mexer_asfalto(_delta: float) -> void:
	for i in 3:
		var lado := float(i - 1)
		_partes[i].position = Vector3(0.05 * sin(_tempo * 9.0 + i * 2.0) * atividade, TOPO + atividade * 0.05 * sin(_tempo * 7.0 + i * 1.7), lado * (0.31 + 0.11 * atividade))
		_partes[i].rotation = Vector3(lado * 0.3, 0.35 * sin(_tempo * 6.0 + i * 2.4), 0.4 * sin(_tempo * 8.0 + i)) * atividade
		for no in _partes[i].get_children():
			if (no as MeshInstance3D).material_override == ConstrutorDeSkate.material_da_estampa(deck):
				_avisar(no as MeshInstance3D)


# --- Glub Pura e lata premiada: esticam e voltam --------------------------------------------------------------
func _montar_glub_pura() -> void:
	for i in 5:
		_parte("Pingo%d" % i, Vector3([-0.16, 0.17, -0.12, 0.12, 0.0][i], TOPO - 0.03, [0.2, 0.06, -0.33, -0.28, 0.44][i]), func(m: MalhaLowPoly) -> void:
			m.cilindro(Vector3(0, -0.05, 0), 0.004, 0.05, 6, deck.cor_primaria.lightened(0.1), Vector3.ZERO, 0.015)
			m.esfera(Vector3(0, -0.052, 0), Vector3(0.01, 0.013, 0.01), deck.cor_secundaria, 6, 4))


func _mexer_glub_pura(_delta: float) -> void:
	for i in _partes.size():
		_partes[i].scale.y = 0.55 + 0.45 * sin(_tempo * (1.3 + i * 0.23) + i * 1.7) + atividade * 0.9
	_esticar(0.2, 9.0)


func _mexer_lata(_delta: float) -> void:
	_esticar(0.12, 14.0)


func _esticar(quanto: float, rapidez: float) -> void:
	var s := sin(_tempo * rapidez) * quanto * atividade
	var ondula := 0.012 * sin(_tempo * 1.9) if quanto > 0.15 else 0.0
	for nome: String in ["Shape", "Estampa", "Lixa"]:
		var no := get_parent().get_node_or_null(nome) as Node3D
		if no:
			no.scale = Vector3(1.0 - s * 0.8 + ondula, 1.0, 1.0 + s)


# --- Caixão: a tampa do nariz abre e a mão aparece -----------------------------------------------------------------
func _montar_caixao() -> void:
	_parte("Fundo", Vector3(0, TOPO + 0.003, 0.43), func(m: MalhaLowPoly) -> void:
		m.caixa(Vector3.ZERO, Vector3(0.24, 0.004, 0.19), Color(0.03, 0.02, 0.03)))
	_parte("Mao", Vector3(0, TOPO - 0.02, 0.41), func(m: MalhaLowPoly) -> void:
		var osso := Color(0.9, 0.87, 0.76)
		m.caixa(Vector3(0, 0.02, 0), Vector3(0.03, 0.05, 0.016), osso)
		for i in 4:
			m.viga(Vector3(-0.018 + i * 0.012, 0.044, 0), Vector3(-0.024 + i * 0.016, 0.078, 0.01), Vector2(0.008, 0.008), osso))
	_parte("Tampa", Vector3(0, TOPO + 0.006, 0.535), func(m: MalhaLowPoly) -> void:
		m.prisma(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0, 0.016), Vector2(-0.215, 0.016), Vector2(-0.215, 0.0)]), 0.25, deck.cor_primaria.lightened(0.05))
		m.caixa(Vector3(0, 0.019, -0.11), Vector3(0.026, 0.006, 0.15), deck.cor_secundaria)
		m.caixa(Vector3(0, 0.019, -0.13), Vector3(0.1, 0.006, 0.026), deck.cor_secundaria))


func _mexer_caixao(_delta: float) -> void:
	# Parada, ela só treme de vez em quando.
	var treme := 0.06 * absf(sin(_tempo * 22.0)) * (1.0 if fmod(_tempo, 4.0) > 3.6 else 0.0)
	_partes[2].rotation.x = treme + atividade * (1.5 + 0.25 * sin(_tempo * 11.0))
	_partes[1].position.y = TOPO - 0.05 + atividade * 0.05
	_partes[1].rotation.z = 0.4 * sin(_tempo * 8.0) * atividade


# --- Boca do Inferno: boceja, baba, ruge ---------------------------------------------------------------------------
func _montar_boca() -> void:
	for cima: bool in [true, false]:
		_parte("Cima" if cima else "Baixo", Vector3(0, TOPO - (0.0 if cima else 0.034), 0.295), func(m: MalhaLowPoly) -> void:
			var s := 1.0 if cima else -1.0
			m.prisma(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0, -0.017 * s), Vector2(0.19, -0.017 * s), Vector2(0.2, -0.002 * s), Vector2(0.15, 0.012 * s)]), 0.32, deck.cor_primaria.lightened(0.06))
			m.caixa(Vector3(0, -0.018 * s, 0.1), Vector3(0.28, 0.003, 0.17), Color(0.16, 0.01, 0.03))
			for i in 6:
				m.cilindro(Vector3(-0.13 + i * 0.052, -0.016 * s, 0.182), 0.013, 0.04, 4, deck.cor_secundaria, Vector3(180.0 if cima else 0.0, 0, 0), 0.001)
			for x: float in [-0.145, 0.145]:
				for z: float in [0.06, 0.12]:
					m.cilindro(Vector3(x, -0.016 * s, z), 0.011, 0.028, 4, deck.cor_secundaria, Vector3(180.0 if cima else 0.0, 0, 0), 0.001)
			if cima:
				for x: float in [-0.07, 0.07]:
					m.esfera(Vector3(x, 0.016, 0.06), Vector3(0.026, 0.018, 0.026), Color(1.0, 0.82, 0.2), 6, 4)
					m.esfera(Vector3(x, 0.026, 0.074), Vector3(0.007, 0.012, 0.01), Color(0.05, 0.02, 0.02), 5, 3))
	for i in 3:
		_parte("Baba%d" % i, Vector3(-0.08 + i * 0.08, TOPO - 0.03, 0.44), func(m: MalhaLowPoly) -> void:
			m.cilindro(Vector3(0, -0.08, 0), 0.003, 0.08, 5, Color(0.7, 0.95, 0.6), Vector3.ZERO, 0.008)
			m.esfera(Vector3(0, -0.08, 0), Vector3.ONE * 0.009, Color(0.8, 1.0, 0.7), 5, 4))


func _mexer_boca(_delta: float) -> void:
	var boceja := smoothstep(0.0, 1.0, sin(clampf((fmod(_tempo, 6.0) - 3.6) / 2.2, 0.0, 1.0) * PI)) * 0.55
	var abre := maxf(boceja, atividade * (0.4 + 0.3 * absf(sin(_tempo * 13.0))))
	if combo >= 10:
		abre = 0.75 + 0.12 * sin(_tempo * 34.0)
	elif combo >= 5:
		abre = maxf(abre, 0.28 + 0.08 * sin(_tempo * 5.0))
	abre = maxf(abre, pulso)
	_partes[0].rotation.x = -abre * 0.75
	_partes[1].rotation.x = abre * 0.5
	for i in 3:
		_partes[2 + i].visible = combo >= 5
		_partes[2 + i].scale.y = 0.6 + 0.5 * sin(_tempo * 2.3 + i * 2.0)


# --- O Prazo: os ponteiros andam com o combo ---------------------------------------------------------------------------
func _montar_prazo() -> void:
	for baixo: bool in [false, true]:
		for longo: bool in [true, false]:
			var tamanho := (0.165 if longo else 0.1) if baixo else (0.092 if longo else 0.066)
			_parte("Ponteiro_%s_%s" % [baixo, longo], Vector3(0, TOPO + 0.006 if not baixo else TOPO - 0.036, 0), func(m: MalhaLowPoly) -> void:
				m.viga(Vector3(0, 0, -0.02), Vector3(0, 0, tamanho), Vector2(0.012 if longo else 0.018, 0.005), Color(0.75, 0.08, 0.1) if longo else Color(0.08, 0.07, 0.08))
				m.cilindro(Vector3(0, -0.004, 0), 0.014, 0.009, 8, Color(0.86, 0.72, 0.36)))


func _mexer_prazo(_delta: float) -> void:
	# Quebrado: parado ele só tremelica; o combo empurra o ponteiro até a hora marcada (12).
	var hora := TAU * minf(combo, 12.0) / 12.0
	var tique := 0.05 * sin(_tempo * 21.0) * (1.0 if fmod(_tempo, 1.0) < 0.2 else 0.0)
	var alvo := hora + atividade * 0.12 * sin(_tempo * 18.0) + pulso * TAU * 2.0 + tique
	for i in _partes.size():
		var angulo := alvo if i % 2 == 0 else alvo / 12.0 + 0.6
		_partes[i].rotation.y = lerp_angle(_partes[i].rotation.y, angulo, 0.35)
