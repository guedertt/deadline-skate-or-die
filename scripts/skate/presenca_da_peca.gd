class_name PresencaDaPeca
extends Node3D
## O clima da peça na Garagem, conforme a raridade: comum só levanta poeira; raro tem um brilho leve; épico solta as
## partículas do tema; lendário acende uma luz e o chão responde em ondas; maldito tem dedos saindo do prato.
## O tema vem do rastro da peça (RastroDoShape.RASTROS) ou, sem ele, das cores dela.

const DEDOS := 5
const ONDAS := 3

var peca: DadosDoComponente
var raridade := 0

var _dedos: Array[Node3D] = []
var _ondas: Array[MeshInstance3D] = []
var _luz: OmniLight3D
var _tempo := 0.0


## `chao` = altura do prato em relação ao centro da peça (negativo).
static func criar(pai: Node3D, dados: DadosDoComponente, chao: float) -> PresencaDaPeca:
	var p := PresencaDaPeca.new()
	p.name = "Presenca"
	p.peca = dados
	p.raridade = dados.raridade
	pai.add_child(p)
	p._montar(chao)
	return p


func cores() -> Array:
	var estilo: Dictionary = RastroDoShape.RASTROS.get(peca.rastro, {})
	return estilo["cores"] if not estilo.is_empty() else [peca.cor_primaria.lightened(0.2), peca.cor_secundaria.lightened(0.2)]


func _montar(chao: float) -> void:
	var r := DadosDoComponente.Raridade
	var c: Array = cores()
	var cor: Color = c[0]
	var cor_2: Color = c[c.size() - 1]
	var tema: Array = (RastroDoShape.RASTROS.get(peca.rastro, {}) as Dictionary).get("p", [14, 0.05, 0.6, 0.3, 1.0, cor, cor_2, true, 0.0])
	match raridade:
		r.COMUM:
			_emissor([7, 0.03, 0.14, -0.05, 2.6, Color(0.75, 0.7, 0.62, 0.6), Color(0.5, 0.47, 0.42, 0.5), false, 30.0], 0.6)
		r.RARO:
			_emissor([8, 0.026, 0.12, 0.05, 1.6, cor.lightened(0.4), cor_2.lightened(0.4), true, 0.0], 0.55)
		r.EPICO:
			_emissor(_calmo(tema, 1.0), 0.5)
		_:
			_emissor(_calmo(tema, 1.3), 0.55)
	if raridade >= r.LENDARIO:
		_luz = OmniLight3D.new()
		_luz.light_color = cor.lightened(0.2)
		_luz.omni_range = 3.2
		_luz.light_energy = 1.1
		_luz.position = Vector3(0, chao + 0.35, 0.3)
		add_child(_luz)
		for i in ONDAS:
			var onda := MeshInstance3D.new()
			var aro := TorusMesh.new()
			aro.inner_radius = 0.94
			aro.outer_radius = 1.0
			aro.rings = 24
			aro.ring_segments = 4
			onda.mesh = aro
			onda.material_override = (Materiais.translucido(Color(cor, 0.5), true) as StandardMaterial3D).duplicate()
			onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			onda.position = Vector3(0, chao + 0.02, 0)
			add_child(onda)
			_ondas.append(onda)
	if raridade == r.MALDITO:
		for i in DEDOS:
			var a := TAU * i / DEDOS + 0.4
			var dedo := Node3D.new()
			dedo.position = Vector3(cos(a) * 0.6, chao, sin(a) * 0.6)
			dedo.rotation.y = -a + PI * 0.5
			add_child(dedo)
			var falange := dedo
			for k in 3:
				var malha := MalhaLowPoly.new()
				var grosso := 0.05 - k * 0.011
				malha.cilindro(Vector3.ZERO, grosso, 0.14, 6, peca.cor_secundaria.lerp(Color(0.3, 0.36, 0.22), 0.5), Vector3.ZERO, grosso * 0.8)
				if k == 2:
					malha.caixa(Vector3(0, 0.12, 0.03), Vector3(0.036, 0.06, 0.014), Color(0.85, 0.78, 0.5))
				var parte := malha.instancia(Materiais.personagem())
				falange.add_child(parte)
				if k > 0:
					parte.position = Vector3(0, 0.13, 0)
				falange = parte
			_dedos.append(dedo)


## As partículas do tema, mais lentas: a peça está parada na bancada.
static func _calmo(p: Array, quantas: float) -> Array:
	var q := p.duplicate()
	q[0] = int(float(p[0]) * quantas)
	q[1] = float(p[1]) * 0.7
	q[2] = float(p[2]) * 0.45
	q[3] = float(p[3]) * 0.12
	q[4] = float(p[4]) * 1.8
	q[7] = false  # somando luz, as cores claras virariam branco sob o holofote
	return q


func _emissor(p: Array, raio: float) -> void:
	var e := RastroDoShape.montar_emissor(p, Vector3(raio, 0.22, raio * 0.6))
	e.preprocess = 1.0
	add_child(e)
	if is_inside_tree():
		e.emitting = true
	else:
		e.ready.connect(e.set_emitting.bind(true), CONNECT_ONE_SHOT)


func _process(delta: float) -> void:
	_tempo += delta
	var calmo := Configuracoes.reduzir_efeitos
	if _luz:
		_luz.light_energy = 1.1 + (0.0 if calmo else 0.3 * sin(_tempo * 1.8))
	for i in _ondas.size():
		var k := fposmod(_tempo * (0.12 if calmo else 0.3) + float(i) / ONDAS, 1.0)
		_ondas[i].scale = Vector3(0.25 + k * 0.6, 1.0, 0.25 + k * 0.6)
		var cor: Color = cores()[0]
		(_ondas[i].material_override as StandardMaterial3D).albedo_color = Color(cor, 0.45 * (1.0 - k))
	for i in _dedos.size():
		# Sobem devagar, tateiam e descem: nada de susto.
		var sobe := smoothstep(-0.4, 0.7, sin(_tempo * 0.7 + i * 1.3))
		_dedos[i].scale = Vector3(1.0, maxf(sobe, 0.02), 1.0)
		_dedos[i].visible = sobe > 0.03
		var dobra := 0.35 + 0.22 * sin(_tempo * 2.1 + i * 2.0)
		var parte := _dedos[i].get_child(0) as Node3D
		while parte:
			parte.rotation.x = -dobra
			parte = parte.get_child(0) as Node3D if parte.get_child_count() > 0 else null
