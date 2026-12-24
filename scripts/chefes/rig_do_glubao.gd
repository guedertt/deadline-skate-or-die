class_name RigDoGlubao
extends RigProcedural
## O Glubão: boneco inflável em forma de gota, com emendas, remendos, óculos escuros e sorriso
## pintado. Além das juntas dos braços e pés, o corpo inteiro infla, murcha, estica e vira bola.
## Chaves extras da pose (além de braco_e/braco_d/pe_e/pe_d/tronco/quadril_pos):
##  - inflar.x: −0,5 (vazio) a 0,6 (estufado)   - esticar.y: achata (−) ou estica (+)
##  - bola.x: 0 a 1 (recolhe braços, pés e topete)   - murcho.x: 0 a 1 (pano no chão)
##  - rolar: graus, sem suavização   - tonto.x: graus de tombo para o lado

const CENTRO := 0.86

var _corpo: Node3D
var _topete: Node3D
var _estado := {"inflar": 0.0, "esticar": 0.0, "bola": 0.0, "murcho": 0.0, "tonto": 0.0}
var _respiro := 0.0
## 0 = cheio; 1 = furado, torto e jorrando; 2 = casca vazia, vestida pelo Glub.
var forma := 0
var _liquido: Node3D


func _init(cor: Color, cor_clara: Color, cor_brilho: Color, nova_forma := 0) -> void:
	super("ModeloChefe")
	forma = nova_forma
	if forma > 0:
		cor = cor.lerp(Color(0.42, 0.5, 0.36), 0.3 * forma)
		cor_clara = cor_clara.darkened(0.12 * forma)
	_corpo = adicionar_junta("tronco", "", Vector3(0, CENTRO, 0))
	var m := MalhaLowPoly.new()
	# Gota: gomos largos embaixo que afinam para cima, com as emendas mais escuras.
	var perfil := [Vector2(0.0, -0.8), Vector2(0.42, -0.76), Vector2(0.72, -0.46), Vector2(0.8, -0.08), Vector2(0.7, 0.3), Vector2(0.48, 0.6), Vector2(0.24, 0.84)]
	var gomos := 12
	for i in gomos:
		var a0 := TAU * i / gomos
		var a1 := TAU * (i + 1) / gomos
		for k in perfil.size() - 1:
			var p: Vector2 = perfil[k]
			var q: Vector2 = perfil[k + 1]
			var fora := Vector3(cos((a0 + a1) * 0.5), 0.3 if q.x < p.x else -0.3, sin((a0 + a1) * 0.5))
			m.quad(Vector3(cos(a0) * p.x, p.y, sin(a0) * p.x), Vector3(cos(a1) * p.x, p.y, sin(a1) * p.x), Vector3(cos(a1) * q.x, q.y, sin(a1) * q.x),
				Vector3(cos(a0) * q.x, q.y, sin(a0) * q.x), cor.darkened(0.1 * (i % 2) + (0.12 if k < 1 else 0.0)), fora)
			if i % 3 == 0 and k > 0:
				m.viga(Vector3(cos(a0) * p.x, p.y, sin(a0) * p.x) * 1.005, Vector3(cos(a0) * q.x, q.y, sin(a0) * q.x) * 1.005, Vector2(0.025, 0.025), cor.darkened(0.45))
	# Remendos com pontos de costura.
	for r: Array in [[Vector3(-0.52, -0.3, 0.56), -40.0, Color(0.92, 0.5, 0.4)], [Vector3(0.66, 0.05, -0.36), 120.0, Color(0.95, 0.76, 0.3)], [Vector3(-0.3, 0.42, -0.5), 205.0, cor_clara]]:
		m.caixa(r[0], Vector3(0.26, 0.22, 0.05), r[2], Vector3(0, r[1], 12))
		for k: float in [-0.1, 0.0, 0.1]:
			var giro := Basis(Vector3.UP, deg_to_rad(r[1]))
			m.caixa((r[0] as Vector3) + giro * Vector3(k, 0.12, 0.02), Vector3(0.015, 0.06, 0.05), Color(0.1, 0.12, 0.08), Vector3(0, r[1], 12))
	# Barriga clara com a marca, óculos escuros e o sorriso pintado.
	m.esfera(Vector3(0, -0.3, 0.42), Vector3(0.46, 0.38, 0.4), cor_clara.lerp(cor, 0.25), 9, 5)
	for lado: float in [-1.0, 1.0]:
		m.cilindro(Vector3(lado * 0.24, 0.34, 0.56), 0.2, 0.1, 9, Color(0.05, 0.05, 0.07), Vector3(80, 0, 0))
		m.caixa(Vector3(lado * 0.19, 0.42, 0.665), Vector3(0.12, 0.03, 0.01), Color(0.6, 0.7, 0.75), Vector3(-10, 0, 20))
		m.viga(Vector3(lado * 0.42, 0.38, 0.52), Vector3(lado * 0.6, 0.38, 0.1), Vector2(0.03, 0.05), Color(0.05, 0.05, 0.07))
	m.caixa(Vector3(0, 0.38, 0.65), Vector3(0.16, 0.04, 0.05), Color(0.05, 0.05, 0.07))
	for i in 7:
		var a := lerpf(-0.75, 0.75, i / 6.0)
		m.caixa(Vector3(sin(a) * 0.36, 0.14 - cos(a) * 0.1, 0.62 + cos(a) * 0.1), Vector3(0.1, 0.075, 0.03), Color(0.95, 0.94, 0.88), Vector3(0, rad_to_deg(a), rad_to_deg(a) * 0.6))
	anexar_malha("tronco", m.construir(), Materiais.personagem())
	var brilho := MalhaLowPoly.new()
	for p: Vector3 in [Vector3(0.36, 0.62, 0.22), Vector3(-0.6, 0.1, 0.42), Vector3(0.55, -0.4, 0.48)]:
		brilho.esfera(p, Vector3(0.05, 0.08, 0.04), Color.WHITE, 5, 3)
	anexar_malha("tronco", brilho.construir(), Materiais.brilhante(cor_brilho, 1.6))
	# O Glub que sobrou dentro dele brilha: dá para ver o chefe de madrugada.
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.65, 1.0, 0.45)
	luz.light_energy = 3.0
	luz.omni_range = 13.0
	luz.shadow_enabled = false
	luz.position = Vector3(0.7, 1.1, 1.9)
	_corpo.add_child(luz)
	var t := MalhaLowPoly.new()
	t.cilindro(Vector3.ZERO, 0.24, 0.36, 7, cor.lightened(0.08), Vector3(0, 0, -14), 0.03)
	t.cilindro(Vector3(0.1, 0.33, 0), 0.05, 0.12, 6, Color(0.9, 0.86, 0.75), Vector3(0, 0, -30))  # válvula
	_topete = adicionar_junta("topete", "tronco", Vector3(0, 0.82, 0), t.construir(), Materiais.personagem())
	for lado: float in [1.0, -1.0]:
		var b := MalhaLowPoly.new()
		b.viga(Vector3.ZERO, Vector3(lado * 0.36, -0.2, 0.05), Vector2(0.2, 0.2), cor)
		b.esfera(Vector3(lado * 0.44, -0.24, 0.07), Vector3(0.17, 0.15, 0.17), Color(0.95, 0.94, 0.88), 7, 4)
		adicionar_junta("braco_e" if lado > 0.0 else "braco_d", "tronco", Vector3(lado * 0.7, 0.05, 0.05), b.construir(), Materiais.personagem())
		if forma == 2:
			_braco_liquido(lado)
		var p := MalhaLowPoly.new()
		p.esfera(Vector3(0, -0.06, 0.12), Vector3(0.24, 0.13, 0.32), Color(0.92, 0.45, 0.36), 7, 4)
		adicionar_junta("pe_e" if lado > 0.0 else "pe_d", "", Vector3(lado * 0.34, 0.14, 0.05), p.construir(), Materiais.personagem())
	if forma == 1:
		_jorro()
	elif forma == 2:
		_vestido_pelo_glub()


## O jorro do furo (forma 2): sai de lado, sem parar.
func _jorro() -> void:
	var furo := MalhaLowPoly.new()
	furo.tubo(Vector3(0.74, 0.12, 0.2), 0.17, 0.1, 0.06, 8, Color(0.12, 0.2, 0.08), Vector3(0, 0, -82))
	for k in 5:
		furo.viga(Vector3(0.76, 0.12, 0.2), Vector3(0.8, 0.12 + cos(k * 1.26) * 0.3, 0.2 + sin(k * 1.26) * 0.3), Vector2(0.03, 0.03), Color(0.12, 0.2, 0.08))
	anexar_malha("tronco", furo.construir(), Materiais.personagem())
	var jato := CPUParticles3D.new()
	jato.amount = 14 if Configuracoes.reduzir_efeitos else 34
	jato.lifetime = 0.8
	jato.position = Vector3(0.8, 0.14, 0.2)
	jato.direction = Vector3(1, 0.5, 0.1)
	jato.spread = 9.0
	jato.initial_velocity_min = 5.0
	jato.initial_velocity_max = 7.5
	jato.gravity = Vector3(0, -12, 0)
	jato.color = Color(0.5, 1.0, 0.25)
	jato.mesh = Materiais.malha_particula(0.24, true)
	jato.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_corpo.add_child(jato)


## O Glub vestindo a casca (forma 3): sai pela gola, com dois buracos no lugar dos olhos e a boca escorrendo.
func _vestido_pelo_glub() -> void:
	var g := MalhaLowPoly.new()
	g.esfera(Vector3(0, 0.98, 0.05), Vector3(0.46, 0.52, 0.44), Color.WHITE, 9, 6)
	g.cilindro(Vector3(0, 0.5, 0.02), 0.36, 0.3, 9, Color.WHITE, Vector3.ZERO, 0.3)
	for k in 6:
		var a := TAU * k / 6.0
		g.viga(Vector3(cos(a) * 0.38, 0.85, sin(a) * 0.36), Vector3(cos(a) * 0.62, 0.18 - 0.2 * (k % 2), sin(a) * 0.6), Vector2(0.13, 0.1), Color(0.85, 0.95, 0.8))
	_liquido = anexar_malha("tronco", g.construir(), Materiais.brilhante(Color(0.36, 0.86, 0.2), 0.5))
	var cara := MalhaLowPoly.new()
	for lado: float in [-1.0, 1.0]:
		cara.esfera(Vector3(lado * 0.17, 1.12, 0.42), Vector3(0.1, 0.15, 0.07), Color(0.02, 0.1, 0.03), 7, 4)
	cara.caixa(Vector3(0, 0.84, 0.46), Vector3(0.36, 0.2, 0.06), Color(0.02, 0.1, 0.03))
	for k in 4:
		cara.viga(Vector3(-0.13 + k * 0.09, 0.93, 0.48), Vector3(-0.13 + k * 0.09, 0.78 + 0.05 * (k % 2), 0.49), Vector2(0.03, 0.02), Color(0.5, 0.95, 0.3))
	anexar_malha("tronco", cara.construir(), Materiais.personagem())


func _braco_liquido(lado: float) -> void:
	var m := MalhaLowPoly.new()
	m.viga(Vector3(lado * 0.36, -0.2, 0.05), Vector3(lado * 0.8, -0.55, 0.3), Vector2(0.17, 0.17), Color.WHITE)
	m.esfera(Vector3(lado * 0.84, -0.6, 0.34), Vector3(0.2, 0.17, 0.2), Color.WHITE, 7, 4)
	anexar_malha("braco_e" if lado > 0.0 else "braco_d", m.construir(), Materiais.brilhante(Color(0.36, 0.86, 0.2), 0.5))


func aplicar(pose: Dictionary, suavidade: float, delta: float) -> void:
	super(pose, suavidade, delta)
	var fator := 1.0 - exp(-suavidade * delta)
	for chave: String in _estado:
		var alvo: Vector3 = pose.get(chave, Vector3.ZERO)
		var meta := alvo.y if chave == "esticar" else alvo.x
		if forma == 1 and chave == "tonto":
			meta += 20.0 + sin(_respiro * 5.0) * 5.0
		elif forma > 0 and chave == "inflar":
			meta -= 0.08
		elif forma > 0 and chave == "esticar":
			meta -= 0.14 if forma == 1 else 0.3
		_estado[chave] = lerpf(_estado[chave], meta, fator)
	_respiro += delta
	var bola: float = _estado["bola"]
	var murcho: float = _estado["murcho"]
	var largo := 1.0 + float(_estado["inflar"]) + sin(_respiro * 3.0) * 0.025
	var alto := largo * (1.0 + float(_estado["esticar"])) * lerpf(1.0, 0.92, bola)
	alto = lerpf(alto, 0.16, murcho)
	largo = lerpf(largo, 1.55, murcho)
	_corpo.scale = Vector3(largo, alto, largo)
	var rolar: Vector3 = pose.get("rolar", Vector3.ZERO)
	_corpo.rotation += rolar * (PI / 180.0) + Vector3(0, 0, deg_to_rad(float(_estado["tonto"])))
	_corpo.position = Vector3(0, CENTRO * alto, 0) + _deslocamento_quadril
	var recolhe := Vector3.ONE * lerpf(1.0, 0.12, maxf(bola, murcho * 0.4))
	for junta_nome: String in ["braco_e", "braco_d", "pe_e", "pe_d"]:
		(juntas[junta_nome] as Node3D).scale = recolhe
	_topete.scale = Vector3(1, lerpf(1.0, 0.25, bola), 1) if forma < 2 else Vector3.ONE * 0.01
	if _liquido:
		_liquido.scale = Vector3(1.0 + sin(_respiro * 4.0) * 0.05, 1.0 + cos(_respiro * 4.0) * 0.07, 1.0 + sin(_respiro * 4.0) * 0.05)
