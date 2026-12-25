class_name PecasVivas
extends Node3D
## O que se mexe nos trucks e nas rodas: mola, mandíbula, faísca do trilho, mãos, corrente, espelhos, pás, anel,
## bolhas e a íris do Olho. Fica dentro do skate montado (e da peça na vitrine), como o ShapeVivo. Só visual.
## Só existe quando a peça tem parte viva: skate comum não paga nada.

const TRUCKS := ["mola", "mandibula", "trilho", "maos", "algema"]
const RODAS := ["globo", "helice", "planeta", "efervescente", "olho"]
const RAIO := ConstrutorDeSkate.RAIO_RODA
## Em que combo a corrente da Algema arrebenta.
const COMBO_DA_CORRENTE := 10

static var _malhas := {}

## Quem diz se há manobra (o rastro da família); sem fonte, as peças só respiram.
var fonte: FitaDeRastro
var atividade := 0.0
var combo := 0
var pulso := 0.0
## Para onde o Olho olha, no mundo. INF = olha em volta sozinho.
var olhar_para := Vector3.INF

## [formato, [{"no": nó, "lado", "i", ...}]].
var _grupos: Array = []
var _tempo := 0.0


static func precisa(trucks: DadosDoComponente, rodas: DadosDoComponente) -> bool:
	return (trucks != null and trucks.formato in TRUCKS) or (rodas != null and rodas.formato in RODAS)


## `eixos` = [[ponto da base, altura do eixo, largura, fora]...]; `lugares` = [[centro da roda, lado]...].
static func criar(raiz: Node3D, trucks: DadosDoComponente, rodas: DadosDoComponente, eixos: Array, lugares: Array) -> PecasVivas:
	var v := PecasVivas.new()
	v.name = "PecasVivas"
	raiz.add_child(v)
	v._tempo = randf() * 5.0
	if trucks and trucks.formato in TRUCKS:
		var partes: Array = []
		for e: Array in eixos:
			v.call("_montar_" + trucks.formato, partes, trucks, e)
		v._grupos.append([trucks.formato, partes])
	if rodas and rodas.formato in RODAS:
		var partes: Array = []
		for i in lugares.size():
			v.call("_montar_" + rodas.formato, partes, rodas, lugares[i], i)
		v._grupos.append([rodas.formato, partes])
	v._mexer(0.0)
	return v


func tem(formato: String) -> bool:
	return _grupos.any(func(g: Array) -> bool: return g[0] == formato)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_tempo += delta
	atividade = move_toward(atividade, 1.0 if fonte != null and is_instance_valid(fonte) and fonte.ligada else 0.0, delta * 7.0)
	pulso = move_toward(pulso, 0.0, delta * 2.5)
	_mexer(delta)


func _mexer(delta: float) -> void:
	for g: Array in _grupos:
		call("_mexer_" + String(g[0]), g[1], delta)


func _parte(chave: String, onde: Vector3, desenho: Callable, brilho := 0.0) -> MeshInstance3D:
	if not _malhas.has(chave):
		var m := MalhaLowPoly.new()
		desenho.call(m)
		_malhas[chave] = m.construir()
	var no := MeshInstance3D.new()
	no.mesh = _malhas[chave]
	no.material_override = Materiais.personagem()
	no.position = onde
	add_child(no)
	no.name = "Viva%d" % no.get_index()
	if brilho > 0.0:
		no.set_instance_shader_parameter("brilho_extra", brilho)
	return no


static func _meia(largura: float) -> float:
	return largura * 0.46 - 0.03


# --- Mola de Colchão: comprime no pouso e quica na manobra ------------------------------------------------------
func _montar_mola(partes: Array, c: DadosDoComponente, e: Array) -> void:
	var alto: float = (e[0] as Vector3).y - float(e[1]) - 0.016
	for lado: float in [-1.0, 1.0]:
		var onde := Vector3(lado * _meia(e[2]) * 0.55, e[0].y - 0.016, e[0].z)
		var no := _parte("mola_%s_%.3f" % [c.id, alto], onde, func(m: MalhaLowPoly) -> void:
			var antes := Vector3(0.024, 0, 0)
			for i in range(1, 25):
				var a := TAU * i / 8.0
				var p := Vector3(cos(a) * 0.024, -alto * i / 24.0, sin(a) * 0.024)
				m.viga(antes, p, Vector2(0.008, 0.008), c.cor_primaria)
				antes = p)
		partes.append({"no": no})


func _mexer_mola(partes: Array, _delta: float) -> void:
	for i in partes.size():
		(partes[i]["no"] as Node3D).scale.y = clampf(1.0 - 0.45 * pulso - 0.16 * atividade * (0.5 + 0.5 * sin(_tempo * 30.0 + i)), 0.4, 1.0)


# --- Mandíbula: rói o ar nas manobras ------------------------------------------------------------------------------
func _montar_mandibula(partes: Array, c: DadosDoComponente, e: Array) -> void:
	var fora: float = e[3]
	var meia := _meia(e[2])
	var no := _parte("mandibula_%s_%.2f_%d" % [c.id, e[2], int(fora)], Vector3(0, float(e[1]) + 0.004, e[0].z - fora * 0.016), func(m: MalhaLowPoly) -> void:
		m.caixa(Vector3(0, -0.006, fora * 0.009), Vector3(meia * 1.66, 0.02, 0.046), c.cor_secundaria)
		m.caixa(Vector3(0, 0.006, fora * 0.014), Vector3(meia * 0.7, 0.008, 0.036), Color(0.86, 0.32, 0.36))
		for i in 5:  # o queixo de osso, visto por baixo
			m.caixa(Vector3(lerpf(-meia, meia, i / 4.0) * 0.66, -0.012, fora * 0.031), Vector3(0.013, 0.014, 0.016), c.cor_primaria)
		TrucksERodas._dentes(m, Vector3(0, 0.002, fora * 0.012), meia * 0.74, fora, 1.0, c.cor_primaria))
	partes.append({"no": no, "fora": fora})


func _mexer_mandibula(partes: Array, _delta: float) -> void:
	# Parada, range os dentes de leve; na manobra, mastiga.
	var abre := 0.05 + 0.03 * sin(_tempo * 2.0) + atividade * (0.16 + 0.16 * sin(_tempo * 24.0)) + pulso * 0.3
	for p: Dictionary in partes:
		(p["no"] as Node3D).rotation.x = clampf(abre, 0.0, 0.36) * float(p["fora"])


# --- Trilho de Trem: o farol corre de ponta a ponta ------------------------------------------------------------------
func _montar_trilho(partes: Array, c: DadosDoComponente, e: Array) -> void:
	for z: float in [-0.03, 0.03]:
		var no := _parte("trilho_faisca", Vector3(0, float(e[1]) - 0.009, e[0].z + z), func(m: MalhaLowPoly) -> void:
			m.caixa(Vector3.ZERO, Vector3(0.034, 0.016, 0.021), Color(1.0, 0.86, 0.45))
			m.caixa(Vector3.ZERO, Vector3(0.018, 0.019, 0.024), Color(1.0, 0.98, 0.86)), 1.6)
		partes.append({"no": no, "ate": _meia(e[2]) * 0.86, "fase": z * 40.0 + e[0].z * 4.0})
	partes[-1]["cor"] = c.cor_primaria


func _mexer_trilho(partes: Array, _delta: float) -> void:
	for p: Dictionary in partes:
		var no := p["no"] as Node3D
		no.position.x = sin(_tempo * lerpf(1.6, 11.0, atividade) + float(p["fase"])) * float(p["ate"])
		no.scale = Vector3(1.0 + atividade * 0.8, 1.0, 1.0)


# --- Mãos de Zumbi: tamborilam os dedos no eixo ---------------------------------------------------------------------------
func _montar_maos(partes: Array, c: DadosDoComponente, e: Array) -> void:
	for lado: float in [-1.0, 1.0]:
		var onde := Vector3(lado * _meia(e[2]) * 0.6, float(e[1]) + 0.004, e[0].z)
		_parte("mao_palma_%s" % c.id, onde, func(m: MalhaLowPoly) -> void:
			m.caixa(Vector3(0, 0.012, 0), Vector3(0.052, 0.02, 0.036), c.cor_primaria)
			m.viga(Vector3(-0.026, 0.01, 0.004), Vector3(-0.034, -0.014, 0.014), Vector2(0.012, 0.012), c.cor_primaria.lightened(0.06)))
		for d in 3:
			var dedo := _parte("mao_dedo_%s" % c.id, onde + Vector3(-0.016 + d * 0.016, 0.014, 0.014), func(m: MalhaLowPoly) -> void:
				m.viga(Vector3.ZERO, Vector3(0, -0.02, 0.01), Vector2(0.012, 0.012), c.cor_primaria.lightened(0.08))
				m.viga(Vector3(0, -0.02, 0.01), Vector3(0, -0.034, -0.004), Vector2(0.011, 0.011), c.cor_primaria)
				m.caixa(Vector3(0, -0.034, 0.002), Vector3(0.009, 0.008, 0.005), Color(0.3, 0.26, 0.16)))
			partes.append({"no": dedo, "i": d + (0 if lado < 0.0 else 4)})


func _mexer_maos(partes: Array, _delta: float) -> void:
	for p: Dictionary in partes:
		var onda := maxf(sin(_tempo * lerpf(3.0, 14.0, atividade) - float(p["i"]) * 0.8), 0.0)
		(p["no"] as Node3D).rotation.x = -onda * 0.45 - pulso * 0.5


# --- Algema: a corrente aguenta até o combo 10 -----------------------------------------------------------------------------
func _montar_algema(partes: Array, c: DadosDoComponente, e: Array) -> void:
	var vao := _meia(e[2]) * 0.72 - 0.034
	var y := float(e[1]) - 0.004
	var inteira := _parte("algema_inteira_%s_%.2f" % [c.id, e[2]], Vector3(0, y, e[0].z), func(m: MalhaLowPoly) -> void:
		for i in 7:
			var k := lerpf(-1.0, 1.0, i / 6.0)
			_elo(m, Vector3(k * vao, -0.02 * (1.0 - k * k), 0.012), i % 2 == 0, c.cor_primaria.lightened(0.15)))
	partes.append({"no": inteira, "inteira": true})
	for lado: float in [-1.0, 1.0]:
		var solta := _parte("algema_solta_%s" % c.id, Vector3(lado * vao, y, e[0].z + 0.012), func(m: MalhaLowPoly) -> void:
			for i in 3:
				_elo(m, Vector3(0, -0.006 - i * 0.012, 0), i % 2 == 0, c.cor_primaria.lightened(0.15), true)
			m.caixa(Vector3(0.003, -0.037, 0), Vector3(0.007, 0.004, 0.005), Color(1.0, 0.5, 0.15)))
		partes.append({"no": solta, "inteira": false, "lado": lado})


static func _elo(m: MalhaLowPoly, p: Vector3, deitado: bool, cor: Color, em_pe := false) -> void:
	var a := Vector3(0, 0.009, 0) if em_pe else Vector3(0.011, 0, 0)
	var b := Vector3(0.006, 0, 0) if em_pe else Vector3(0, 0.006, 0)
	if deitado:
		b = Vector3(0, 0, 0.006)
	for s: float in [-1.0, 1.0]:
		m.viga(p - a + b * s, p + a + b * s, Vector2(0.0045, 0.0045), cor)
		m.viga(p + a * s - b, p + a * s + b, Vector2(0.0045, 0.0045), cor)


func _mexer_algema(partes: Array, _delta: float) -> void:
	var partida := combo >= COMBO_DA_CORRENTE
	for p: Dictionary in partes:
		var no := p["no"] as Node3D
		no.visible = bool(p["inteira"]) != partida
		if p["inteira"]:
			# Estica conforme o combo chega perto de arrebentar.
			no.scale.y = 1.0 - 0.09 * clampf(combo, 0, 9)
			no.rotation.x = sin(_tempo * 20.0) * 0.25 * atividade
		else:
			no.rotation.z = float(p["lado"]) * (0.35 + sin(_tempo * 13.0 + float(p["lado"])) * (0.35 + 0.6 * atividade))


# --- Globo de Festa: gira e pisca espelho -------------------------------------------------------------------------------------
func _montar_globo(partes: Array, c: DadosDoComponente, lugar: Array, i: int) -> void:
	var no := _parte("globo_%s" % c.id, lugar[0], func(m: MalhaLowPoly) -> void:
		var cores := [c.cor_primaria, c.cor_primaria.darkened(0.3), Color(1.0, 0.5, 0.75), Color(0.45, 0.85, 1.0), c.cor_primaria.lightened(0.35), Color(1.0, 0.9, 0.45)]
		for v in 6:
			for h in 10:
				var p: Array[Vector3] = []
				for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
					var lat := PI * ((v + q.y) / 6.0) - PI * 0.5
					var lon := TAU * (h + q.x) / 10.0
					p.append(Vector3(sin(lat), cos(lat) * cos(lon), cos(lat) * sin(lon)) * RAIO)
				var meio := (p[0] + p[1] + p[2] + p[3]) * 0.25
				m.quad(p[0], p[1], p[2], p[3], cores[(v * 7 + h * 3) % 6], meio), 0.35)
	partes.append({"no": no, "i": i})


func _mexer_globo(partes: Array, delta: float) -> void:
	for p: Dictionary in partes:
		(p["no"] as Node3D).rotation.x += delta * lerpf(1.2, 7.0, atividade)


# --- Hélice: as pás ligam na manobra -----------------------------------------------------------------------------------------
func _montar_helice(partes: Array, c: DadosDoComponente, lugar: Array, i: int) -> void:
	var no := _parte("helice_%s" % c.id, lugar[0], func(m: MalhaLowPoly) -> void:
		for k in 4:
			var a := TAU * k / 4.0
			m.caixa(Vector3(0, cos(a), sin(a)) * RAIO * 0.52, Vector3(0.004, RAIO * 0.72, RAIO * 0.46), c.cor_primaria if k % 2 else c.cor_primaria.lightened(0.2), Vector3(rad_to_deg(a), 0, 0))
		TrucksERodas._disco(m, Vector3.ZERO, 0.0, 0.03, RAIO * 0.2, 8, c.cor_primaria.darkened(0.3)))
	partes.append({"no": no, "i": i})


func _mexer_helice(partes: Array, delta: float) -> void:
	# Com "Reduzir efeitos" a hélice só vira devagar.
	var rapido := 6.0 if Configuracoes.reduzir_efeitos else 26.0
	for p: Dictionary in partes:
		(p["no"] as Node3D).rotation.x += delta * lerpf(1.6, rapido, atividade)


# --- Planeta: quatro planetas diferentes, com anel ---------------------------------------------------------------------------------
const PLANETAS := [[Color(0.93, 0.72, 0.42), Color(0.74, 0.42, 0.26)], [Color(0.32, 0.56, 0.95), Color(0.3, 0.75, 0.42)],
	[Color(0.86, 0.36, 0.26), Color(0.56, 0.18, 0.16)], [Color(0.62, 0.42, 0.9), Color(0.95, 0.6, 0.86)]]


func _montar_planeta(partes: Array, c: DadosDoComponente, lugar: Array, i: int) -> void:
	var cores: Array = PLANETAS[i % 4]
	var bola := _parte("planeta_%s_%d" % [c.id, i % 4], lugar[0], func(m: MalhaLowPoly) -> void:
		m.esfera(Vector3.ZERO, Vector3.ONE * RAIO * 0.72, cores[0], 12, 8)
		for f: Array in [[0.3, 0.68, 0.012], [-0.12, 0.735, 0.009], [-0.46, 0.6, 0.008]]:
			m.cilindro(Vector3(0, RAIO * 0.72 * float(f[0]), 0), RAIO * float(f[1]), f[2], 12, cores[1])
		m.esfera(Vector3(RAIO * 0.52, RAIO * 0.12, RAIO * 0.36), Vector3.ONE * RAIO * 0.2, (cores[1] as Color).lightened(0.2), 6, 4))
	var anel := _parte("planeta_anel_%s" % c.id, lugar[0], func(m: MalhaLowPoly) -> void:
		m.tubo(Vector3(0.001, 0, 0), RAIO * 0.99, RAIO * 0.84, 0.002, 18, c.cor_primaria, Vector3(0, 0, 90))
		m.tubo(Vector3(0.0015, 0, 0), RAIO * 0.92, RAIO * 0.88, 0.003, 18, c.cor_secundaria, Vector3(0, 0, 90)))
	partes.append({"bola": bola, "anel": anel, "i": i})


func _mexer_planeta(partes: Array, delta: float) -> void:
	for p: Dictionary in partes:
		(p["bola"] as Node3D).rotation.y += delta * lerpf(0.7, 4.0, atividade)
		(p["anel"] as Node3D).rotation = Vector3(0, 0.42 * sin(_tempo * lerpf(0.9, 5.0, atividade) + float(p["i"])), 0.5)


# --- Glub Efervescente: bolhas subindo da pastilha ------------------------------------------------------------------------------------
func _montar_efervescente(partes: Array, c: DadosDoComponente, lugar: Array, i: int) -> void:
	for k in 3:
		var no := _parte("bolha_%s" % c.id, lugar[0], func(m: MalhaLowPoly) -> void:
			m.esfera(Vector3.ZERO, Vector3.ONE * 0.009, c.cor_secundaria, 6, 4)
			m.esfera(Vector3(0.004, 0.004, 0.005), Vector3.ONE * 0.003, Color.WHITE, 4, 3), 0.4)
		partes.append({"no": no, "centro": lugar[0], "lado": lugar[1], "fase": k / 3.0 + i * 0.17, "k": k})


func _mexer_efervescente(partes: Array, _delta: float) -> void:
	for p: Dictionary in partes:
		var k := fposmod(_tempo * lerpf(0.5, 2.2, atividade) + float(p["fase"]), 1.0)
		var z := (float(p["k"]) - 1.0) * 0.013 + sin(k * 9.0) * 0.004
		(p["no"] as Node3D).position = (p["centro"] as Vector3) + Vector3(float(p["lado"]) * 0.023, lerpf(-0.03, 0.036, k), z)
		(p["no"] as Node3D).scale = Vector3.ONE * (0.4 + 0.7 * sin(k * PI))


# --- Olho: a íris segue o zumbi mais perto ---------------------------------------------------------------------------------------------
func _montar_olho(partes: Array, c: DadosDoComponente, lugar: Array, i: int) -> void:
	# O desenho olha para +Z; o nó vira para o alvo.
	var no := _parte("olho_%s" % c.id, lugar[0], func(m: MalhaLowPoly) -> void:
		m.esfera(Vector3.ZERO, Vector3.ONE * RAIO * 0.97, Color(0.8, 0.77, 0.68), 12, 8)
		for k in 7:
			var a := TAU * k / 7.0 + 0.3
			var d := Vector3(cos(a), sin(a), 0)
			m.viga(d * RAIO * 0.94 + Vector3(0, 0, -0.004), d.rotated(Vector3.BACK, 0.25) * RAIO * 0.74 + Vector3(0, 0, RAIO * 0.62), Vector2(0.0035, 0.0035), Color(0.8, 0.12, 0.14))
		m.cilindro(Vector3(0, 0, RAIO * 0.7), RAIO * 0.62, RAIO * 0.2, 12, c.cor_primaria.darkened(0.45), Vector3(90, 0, 0), RAIO * 0.44)
		m.cilindro(Vector3(0, 0, RAIO * 0.74), RAIO * 0.52, RAIO * 0.2, 12, c.cor_primaria, Vector3(90, 0, 0), RAIO * 0.34)
		m.caixa(Vector3(0, 0, RAIO * 0.93), Vector3(RAIO * 0.17, RAIO * 0.56, RAIO * 0.07), Color(0.04, 0.03, 0.04))
		m.caixa(Vector3(RAIO * 0.17, RAIO * 0.2, RAIO * 0.92), Vector3.ONE * RAIO * 0.11, Color.WHITE))
	partes.append({"no": no, "lado": lugar[1], "i": i})


func _mexer_olho(partes: Array, delta: float) -> void:
	for p: Dictionary in partes:
		var no := p["no"] as Node3D
		var de := Vector3(float(p["lado"]), 0.12, 0.0)
		if olhar_para != Vector3.INF and is_inside_tree():
			de = to_local(olhar_para) - no.position
		else:
			# Sozinho, olha em volta aos trancos, como olho de verdade.
			var passo := floorf(_tempo * 0.9 + float(p["i"]) * 0.35)
			de += Vector3(0, 0.55 * sin(passo * 2.3), 0.8 * sin(passo * 3.7))
		if de.length() < 0.01:
			continue
		de = de.normalized()
		var alvo := Basis.looking_at(-de, Vector3.UP if absf(de.y) < 0.97 else Vector3.BACK)
		no.basis = no.basis.orthonormalized().slerp(alvo, clampf(delta * 14.0, 0.0, 1.0)) if delta > 0.0 else alvo
