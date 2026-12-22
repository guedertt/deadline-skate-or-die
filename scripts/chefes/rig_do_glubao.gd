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


func _init(cor: Color, cor_clara: Color, cor_brilho: Color) -> void:
	super("ModeloChefe")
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
		var p := MalhaLowPoly.new()
		p.esfera(Vector3(0, -0.06, 0.12), Vector3(0.24, 0.13, 0.32), Color(0.92, 0.45, 0.36), 7, 4)
		adicionar_junta("pe_e" if lado > 0.0 else "pe_d", "", Vector3(lado * 0.34, 0.14, 0.05), p.construir(), Materiais.personagem())


func aplicar(pose: Dictionary, suavidade: float, delta: float) -> void:
	super(pose, suavidade, delta)
	var fator := 1.0 - exp(-suavidade * delta)
	for chave: String in _estado:
		var alvo: Vector3 = pose.get(chave, Vector3.ZERO)
		_estado[chave] = lerpf(_estado[chave], alvo.y if chave == "esticar" else alvo.x, fator)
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
	_topete.scale = Vector3(1, lerpf(1.0, 0.25, bola), 1)
