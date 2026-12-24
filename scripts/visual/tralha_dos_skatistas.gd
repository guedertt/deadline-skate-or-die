class_name TralhaDosSkatistas
extends RefCounted
## O que cada skatista veste e carrega além da roupa básica: capuz de orelhas, capacete de moto, bag térmica, cinto de
## ferramentas, amplificador, cabelo punk, remendos, faixas refletivas... Cada peça é um nome em `aparencia.acessorios`
## (ou `cabelo`) e serve em qualquer corpo. Tudo é desenhado no corpo-padrão pelas primitivas do CorpoGeometrico.

const DA_CABECA := ["capuz_orelhas", "capacete_moto", "bone_aba_alta", "fone_de_latinhas"]
## Cobrem o cabelo desenhado por baixo.
const COBRE_O_CABELO := ["capuz_orelhas", "capacete_moto"]
## Letras de fita adesiva e de adesivo: grade de 3 (ou 5) por 5; a primeira linha do acento é extra.
const LETRAS := {
	"A": [".#.", "#.#", "###", "#.#", "#.#"], "I": ["#", "#", "#", "#", "#"], "J": ["..#", "..#", "..#", "#.#", ".#."],
	"M": ["#...#", "##.##", "#.#.#", "#...#", "#...#"], "O": [".#.", "#.#", "#.#", "#.#", ".#."], "R": ["##.", "#.#", "##.", "#.#", "#.#"],
	"V": ["#.#", "#.#", "#.#", "#.#", ".#."], " ": ["..", "..", "..", "..", ".."],
}
const BAG := Vector3(0.6, 0.62, 0.4)
const BAG_Z := -0.37


## Peça da cabeça; devolve false se o nome não é daqui.
static func na_cabeca(c: CorpoGeometrico, item: String, base: float, rx: float, rz: float) -> bool:
	match item:
		"capuz_orelhas":
			_capuz_orelhas(c, base, rx, rz)
		"capacete_moto":
			_capacete_moto(c, base, rx, rz)
		"bone_aba_alta":
			_bone_aba_alta(c, base, rx, rz)
		"fone_de_latinhas":
			_fone_de_latinhas(c, base, rx)
		_:
			return false
	return true


## Casca aberta na frente (capuz, capacete): copa inclinada, nuca e os dois lados do rosto.
static func _casca(c: CorpoGeometrico, base: float, rx: float, rz: float, grosso: float, cor: Color, tipo: int, desce: float) -> void:
	var testa := base + 0.24
	var aneis := [
		c.anel(Vector3(0, testa, -0.012), rx + grosso, rz + grosso, cor.darkened(0.08), "Head"),
		c.anel(Vector3(0, base + 0.3, -0.014), rx + grosso, rz + grosso, cor, "Head"),
		c.anel(Vector3(0, base + 0.35, -0.018), rx * 0.82 + grosso, rz * 0.84 + grosso, cor, "Head"),
		c.anel(Vector3(0, base + 0.38 + grosso * 0.6, -0.022), rx * 0.42 + grosso * 0.5, rz * 0.44 + grosso * 0.5, cor.lightened(0.04), "Head"),
	]
	aneis[0]["incl"] = 0.05
	aneis[1]["incl"] = 0.025
	c.solido(aneis, 8, Vector3.BACK, {"tipo": tipo, "tampa_ini": false, "ponta_fim": 0.01})
	# Nuca: meia casca que desce até a gola.
	c.solido([c.anel(Vector3(0, base + 0.28, -0.075), rx + grosso, rz * 0.62 + grosso, cor, "Head"), c.anel(Vector3(0, base + 0.12, -0.08), rx + grosso, rz * 0.6 + grosso, cor.darkened(0.05), "Head"),
		c.anel(Vector3(0, base - desce, -0.06), rx * 0.86 + grosso, rz * 0.55 + grosso, cor.darkened(0.12), "Head")], 8, Vector3.BACK, {"tipo": tipo})
	for lado: float in [-1.0, 1.0]:
		c.caixa(Vector3((rx + grosso * 0.6) * lado, base + 0.14, 0.03), Vector3(grosso * 1.2, 0.24, 0.1), cor.darkened(0.04), "Head", Basis(Vector3.UP, 0.14 * lado), tipo)


static func _capuz_orelhas(c: CorpoGeometrico, base: float, rx: float, rz: float) -> void:
	var cor := c._cor("camisa").darkened(0.06)
	var forro := c._cor("detalhe")
	var remendo := c._cor("detalhe2")
	_casca(c, base, rx, rz, 0.034, cor, CorpoGeometrico.TECIDO, 0.03)
	# Franja do cabelo escapando do capuz.
	var cabelo := c._cor("cor_cabelo")
	c.caixa(Vector3(-0.045, base + 0.255, rz * 0.9), Vector3(0.12, 0.055, 0.04), cabelo, "Head", Basis(Vector3.BACK, 0.35), CorpoGeometrico.CABELO)
	c.caixa(Vector3(0.07, base + 0.245, rz * 0.84), Vector3(0.07, 0.075, 0.04), cabelo.darkened(0.1), "Head", Basis(Vector3.BACK, -0.5), CorpoGeometrico.CABELO)
	c._mede = false
	for lado: float in [-1.0, 1.0]:
		var meio := Vector3(0.128 * lado, base + 0.43, -0.03)
		var frente := Vector3(0.12 * lado, 0.0, 1.0).normalized()
		var raio := 0.088 if lado > 0.0 else 0.08
		c.solido([c.anel(meio - frente * 0.02, raio, raio * 1.05, cor.darkened(0.1), "Head"), c.anel(meio + frente * 0.012, raio, raio * 1.05, cor, "Head")], 8, Vector3.UP)
		c.solido([c.anel(meio + frente * 0.01, raio * 0.66, raio * 0.7, forro, "Head"), c.anel(meio + frente * 0.018, raio * 0.6, raio * 0.64, forro, "Head")], 7, Vector3.UP)
		# Remendo costurado com linha grossa: um na ponta, outro na base.
		var onde := meio + frente * 0.021 + Vector3(0.036 * lado, 0.045 if lado > 0.0 else -0.04, 0)
		c.caixa(onde, Vector3(0.062, 0.052, 0.008), remendo, "Head", Basis(Vector3.BACK, 0.3 * lado), CorpoGeometrico.XADREZ if lado > 0.0 else CorpoGeometrico.JEANS)
		for i in 3:
			c.caixa(onde + Vector3((i - 1) * 0.022, -0.028, 0.004), Vector3(0.005, 0.02, 0.006), Color(0.95, 0.93, 0.86), "Head", Basis(Vector3.BACK, 0.25 * (i - 1)))
	c._mede = true
	c._topo = maxf(c._topo, base + 0.52)


static func _capacete_moto(c: CorpoGeometrico, base: float, rx: float, rz: float) -> void:
	var cor := c._cor("detalhe")
	var preto := Color(0.08, 0.08, 0.1)
	_casca(c, base, rx, rz, 0.05, cor, CorpoGeometrico.METAL, -0.02)
	# Faixa no meio, viseira levantada e a tira do queixo.
	c.caixa(Vector3(0, base + 0.4, -0.04), Vector3(0.06, 0.03, 0.24), Color(0.96, 0.95, 0.9), "Head")
	c.caixa(Vector3(0, base + 0.345, rz + 0.045), Vector3(rx * 1.9, 0.09, 0.02), Color(0.16, 0.2, 0.26), "Head", Basis(Vector3.RIGHT, -0.75), CorpoGeometrico.METAL)
	c.caixa(Vector3(0, base + 0.272, rz + 0.034), Vector3(rx * 1.7, 0.022, 0.03), preto, "Head", Basis.IDENTITY, CorpoGeometrico.BORRACHA)
	for lado: float in [-1.0, 1.0]:
		c.solido([c.anel(Vector3((rx + 0.045) * lado, base + 0.235, 0.02), 0.026, 0.026, preto, "Head"), c.anel(Vector3((rx + 0.078) * lado, base + 0.235, 0.02), 0.022, 0.022, preto, "Head")], 6, Vector3.UP)
		c.caixa(Vector3(rx * 0.72 * lado, base - 0.002, 0.05), Vector3(0.016, 0.1, 0.02), preto, "Head", Basis(Vector3.BACK, -0.75 * lado))
	c._topo = maxf(c._topo, base + 0.44)


## Boné com a aba virada para cima, um número maior que a cabeça, e o cabelo escapando na testa.
static func _bone_aba_alta(c: CorpoGeometrico, base: float, rx: float, rz: float) -> void:
	var cor := c._cor("detalhe")
	var testa := base + 0.245
	c.solido([c.anel(Vector3(0, testa, -0.008), rx + 0.036, rz + 0.036, cor.darkened(0.15), "Head"), c.anel(Vector3(0, testa + 0.03, -0.008), rx + 0.037, rz + 0.037, cor, "Head"),
		c.anel(Vector3(0, base + 0.345, -0.014), rx * 0.92 + 0.03, rz * 0.92 + 0.03, cor, "Head"), c.anel(Vector3(0, base + 0.405, -0.018), rx * 0.55, rz * 0.55, cor.lightened(0.05), "Head")],
		8, Vector3.BACK, {"tampa_ini": false, "ponta_fim": 0.012})
	# Aba em pé, com o lado de baixo (mais claro) à mostra.
	var inclina := Basis(Vector3.RIGHT, -1.12)
	c.caixa(Vector3(0, testa + 0.075, rz + 0.068), Vector3(0.24, 0.018, 0.15), cor.darkened(0.12), "Head", inclina)
	c.caixa(Vector3(0, testa + 0.072, rz + 0.08), Vector3(0.21, 0.01, 0.12), cor.lightened(0.28), "Head", inclina)
	c.caixa(Vector3(0, base + 0.415, -0.018), Vector3(0.035, 0.02, 0.035), cor.darkened(0.2), "Head")
	var cabelo := c._cor("cor_cabelo")
	for t: Array in [[-0.06, 0.4, 0.075], [0.012, -0.25, 0.085], [0.075, -0.6, 0.065]]:
		c.caixa(Vector3(t[0], base + 0.238, rz * 0.9), Vector3(0.05, t[2], 0.035), cabelo, "Head", Basis(Vector3.BACK, t[1]), CorpoGeometrico.CABELO)
	c.solido([c.anel(Vector3(0, testa + 0.01, -0.04), rx + 0.014, rz * 0.8 + 0.014, cabelo, "Head"), c.anel(Vector3(0, base + 0.15, -0.045), rx + 0.01, rz * 0.76 + 0.012, cabelo, "Head"),
		c.anel(Vector3(0, base + 0.075, -0.05), rx * 0.8, rz * 0.68, cabelo.darkened(0.1), "Head")], 8, Vector3.BACK, {"tipo": CorpoGeometrico.CABELO, "tampa_ini": false})
	c._topo = maxf(c._topo, base + 0.43)


## Fone feito de duas latinhas e um cabide torto por cima do boné.
static func _fone_de_latinhas(c: CorpoGeometrico, base: float, rx: float) -> void:
	var arame := Color(0.62, 0.64, 0.68)
	var antes := Vector3.ZERO
	for i in 10:
		var a := PI * i / 9.0
		var p := Vector3(cos(a) * (rx + 0.075), base + 0.19 + sin(a) * 0.265, -0.02)
		if i > 0:
			var d := p - antes
			c.caixa((p + antes) * 0.5, Vector3(d.length() + 0.012, 0.02, 0.024), arame, "Head", Basis(Vector3.BACK, atan2(d.y, d.x)), CorpoGeometrico.METAL)
		antes = p
	for lado: float in [-1.0, 1.0]:
		var cor := Color(0.35, 0.8, 0.2) if lado > 0.0 else Color(0.85, 0.2, 0.18)
		var y := base + 0.155
		c.solido([c.anel(Vector3((rx + 0.012) * lado, y, -0.012), 0.066, 0.066, Color(0.12, 0.12, 0.13), "Head"), c.anel(Vector3((rx + 0.032) * lado, y, -0.012), 0.068, 0.068, Color(0.12, 0.12, 0.13), "Head")], 8, Vector3.UP)
		c.solido([c.anel(Vector3((rx + 0.03) * lado, y, -0.012), 0.058, 0.058, cor, "Head"), c.anel(Vector3((rx + 0.128) * lado, y, -0.012), 0.058, 0.058, cor, "Head"),
			c.anel(Vector3((rx + 0.142) * lado, y, -0.012), 0.047, 0.047, arame, "Head")], 8, Vector3.UP, {"tipo": CorpoGeometrico.METAL})
		c.solido([c.anel(Vector3((rx + 0.062) * lado, y, -0.012), 0.0595, 0.0595, Color(0.95, 0.94, 0.88), "Head"), c.anel(Vector3((rx + 0.088) * lado, y, -0.012), 0.0595, 0.0595, Color(0.95, 0.94, 0.88), "Head")],
			8, Vector3.UP, {"tampa_ini": false, "tampa_fim": false})
		c.caixa(Vector3((rx + 0.144) * lado, y + 0.012, -0.012), Vector3(0.006, 0.026, 0.016), arame.darkened(0.3), "Head", Basis.IDENTITY, CorpoGeometrico.METAL)


## Cabelo preto liso e comprido de um lado, raspado do outro, com uma mecha colorida.
static func cabelo_punk(c: CorpoGeometrico, base: float, rx: float, rz: float) -> void:
	var cor := c._cor("cor_cabelo")
	var mecha := c._cor("mecha", Color(0.3, 0.9, 0.3))
	var t := CorpoGeometrico.CABELO
	# Couro cabeludo: entrada na testa e casca rente; do lado direito dela, só o pelo raspado.
	var casca := [c.anel(Vector3(0.006, base + 0.23, -0.014), rx + 0.012, rz + 0.012, cor, "Head"), c.anel(Vector3(0.006, base + 0.29, -0.014), rx * 0.98 + 0.014, rz * 0.98 + 0.014, cor, "Head"),
		c.anel(Vector3(0.01, base + 0.345, -0.016), rx * 0.78 + 0.016, rz * 0.8 + 0.016, cor, "Head"), c.anel(Vector3(0.016, base + 0.382, -0.018), rx * 0.42, rz * 0.46, cor, "Head")]
	casca[0]["incl"] = 0.075
	casca[1]["incl"] = 0.03
	c.solido(casca, 8, Vector3.BACK, {"tipo": t, "tampa_ini": false, "ponta_fim": 0.008})
	var raspado := c._pele().lerp(cor, 0.55)
	c.caixa(Vector3(-(rx + 0.006), base + 0.235, -0.03), Vector3(0.018, 0.13, 0.17), raspado, "Head", Basis(Vector3.BACK, -0.12), t)
	c.caixa(Vector3(-(rx - 0.006), base + 0.23, 0.07), Vector3(0.018, 0.09, 0.05), raspado, "Head", Basis(Vector3.UP, 0.5), t)
	# Franja comprida jogada para o lado esquerdo, em três camadas que descem.
	c.caixa(Vector3(0.0, base + 0.335, rz * 0.74), Vector3(0.17, 0.06, 0.07), cor.lightened(0.03), "Head", Basis(Vector3.BACK, -0.28), t)
	c.caixa(Vector3(0.065, base + 0.298, rz * 0.84), Vector3(0.14, 0.07, 0.055), cor, "Head", Basis(Vector3.BACK, -0.55), t)
	c.caixa(Vector3(0.112, base + 0.23, rz * 0.7), Vector3(0.075, 0.12, 0.06), cor.darkened(0.04), "Head", Basis(Vector3.BACK, -0.3), t)
	c._mede = false
	# Cortina lisa: do alto da cabeça até o peito; acompanha a cabeça em cima e o tronco embaixo.
	c.solido([c.anel(Vector3(0.08, base + 0.31, -0.03), 0.085, 0.12, cor, "Head"), c.anel(Vector3(rx + 0.008, base + 0.19, -0.03), 0.055, 0.115, cor, "Head"),
		c.anel(Vector3(rx + 0.02, base + 0.03, -0.02), 0.058, 0.11, cor, "Head"), c.anel(Vector3(rx + 0.026, base - 0.12, 0.0), 0.06, 0.1, cor.darkened(0.06), "Head", "spine_03", 0.5),
		c.anel(Vector3(rx + 0.02, base - 0.28, 0.05), 0.052, 0.075, cor.darkened(0.1), "spine_03"), c.anel(Vector3(rx + 0.012, base - 0.38, 0.08), 0.02, 0.035, cor.darkened(0.12), "spine_03")],
		7, Vector3.BACK, {"tipo": t, "ponta_fim": 0.02})
	c.solido([c.anel(Vector3(0.015, base + 0.27, -0.1), rx * 0.92, 0.05, cor, "Head"), c.anel(Vector3(0.03, base + 0.08, -0.13), rx * 0.9, 0.045, cor.darkened(0.05), "Head"),
		c.anel(Vector3(0.05, base - 0.08, -0.125), rx * 0.7, 0.035, cor.darkened(0.08), "Head", "spine_03", 0.5)], 7, Vector3.BACK, {"tipo": t})
	# A mecha: desce pela frente, do lado do rosto.
	c.solido([c.anel(Vector3(0.115, base + 0.315, rz * 0.86), 0.022, 0.02, mecha, "Head"), c.anel(Vector3(rx + 0.02, base + 0.2, rz * 0.8), 0.028, 0.024, mecha, "Head"),
		c.anel(Vector3(rx + 0.03, base + 0.02, rz * 0.82), 0.026, 0.024, mecha, "Head"), c.anel(Vector3(rx + 0.03, base - 0.14, rz * 0.95), 0.02, 0.02, mecha.darkened(0.1), "Head", "spine_03", 0.5),
		c.anel(Vector3(rx + 0.02, base - 0.25, rz * 1.05), 0.008, 0.01, mecha.darkened(0.15), "spine_03")], 5, Vector3.BACK, {"tipo": t})
	c._mede = true
	c._topo = maxf(c._topo, base + 0.4)


## Peça do corpo; devolve false se o nome não é daqui.
static func no_corpo(c: CorpoGeometrico, item: String) -> bool:
	match item:
		"bag_entrega":
			_bag(c)
		"capa_de_chuva":
			_capa_de_chuva(c)
		"caixinha_de_som":
			_caixinha_de_som(c)
		"celular_no_braco":
			_celular(c)
		"faixa_refletiva":
			_faixa_refletiva(c)
		"cinto_de_ferramentas":
			_cinto(c)
		"amplificador":
			_amplificador(c)
		"remendos":
			_remendos(c)
		"tatuagens":
			_tatuagens(c)
		_:
			return false
	return true


## Raios do tronco (com folga) na altura `y`.
static func _raio(c: CorpoGeometrico, y: float, folga := 0.008) -> Vector2:
	return c._interpolar_perfil(c._perfil_do_tronco, y) + Vector2(folga, folga)


static func _cinta(c: CorpoGeometrico, y0: float, y1: float, folga: float, cor: Color, tipo := CorpoGeometrico.TECIDO) -> void:
	var r0 := _raio(c, y0, folga)
	var r1 := _raio(c, y1, folga)
	c.solido([c._anel_tronco(y0, r0.x, r0.y, cor), c._anel_tronco(y1, r1.x, r1.y, cor)], 8, Vector3.BACK, {"tipo": tipo, "tampa_ini": false, "tampa_fim": false})


static func escrever(c: CorpoGeometrico, texto: String, meio: Vector3, altura: float, normal: Vector3, cor: Color, osso: String, torto := 0.0) -> void:
	var p := altura / 5.0
	var largura := -1
	for letra in texto:
		largura += (LETRAS[letra][0] as String).length() + 1
	var lado := Vector3.UP.cross(normal).normalized()
	var giro := Basis(normal, torto)
	var x := -largura * 0.5
	for letra in texto:
		var grade: Array = LETRAS[letra]
		var n := (grade[0] as String).length()
		for y in 5:
			var de := 0
			while de < n:
				if grade[y][de] != "#":
					de += 1
					continue
				var ate := de
				while ate < n and grade[y][ate] == "#":
					ate += 1
				var d := lado * ((x + (de + ate) * 0.5) * p) + Vector3.UP * ((2.0 - y) * p)
				c.placa(meio + giro * d, (ate - de) * p, p, normal, Vector3.UP, cor, osso, CorpoGeometrico.TECIDO, Rect2(), torto)
				de = ate
		x += n + 1


## Capa de chuva de adulto num corpo de criança: o tronco já vem largo (`folga_da_camisa`); aqui entram a gola, a
## pala, os botões de pressão, os bolsos e a barra dobrada.
static func _capa_de_chuva(c: CorpoGeometrico) -> void:
	var cor := c._cor("camisa")
	var escura := cor.darkened(0.2)
	var ombro_y := c._p("upperarm_l").y
	var barra: float = c._perfil_do_tronco[0][0]
	_cinta(c, barra - 0.004, barra + 0.05, 0.012, cor.lightened(0.12))
	_cinta(c, ombro_y - 0.17, ombro_y - 0.135, 0.01, escura)
	c.solido([c._anel_tronco(ombro_y + 0.03, 0.14, 0.12, escura), c._anel_tronco(ombro_y + 0.085, 0.155, 0.13, cor), c._anel_tronco(ombro_y + 0.09, 0.12, 0.1, escura)], 8, Vector3.BACK, {"tampa_ini": false})
	# Vista (a tira da frente) com quatro botões.
	for i in 5:
		var y := lerpf(barra + 0.07, ombro_y - 0.05, i / 4.0)
		var z := _raio(c, y, 0.0).y * cos(PI / 8.0)
		var ossos := c._ossos_do_tronco(y)
		c.caixa(Vector3(0, y, z + 0.006), Vector3(0.05, (ombro_y - barra) * 0.23, 0.016), escura, ossos[0], Basis.IDENTITY, CorpoGeometrico.TECIDO, ossos[1], ossos[2])
		c.caixa(Vector3(0, y, z + 0.017), Vector3(0.026, 0.026, 0.01), Color(0.9, 0.92, 0.94), ossos[0], Basis(Vector3.BACK, 0.78), CorpoGeometrico.METAL, ossos[1], ossos[2])
	for lado: float in [-1.0, 1.0]:
		var y := c._p("pelvis").y + 0.02
		var r := _raio(c, y, 0.0)
		c.caixa(Vector3(r.x * 0.55 * lado, y, r.y * 0.86), Vector3(0.11, 0.1, 0.02), cor.lightened(0.06), "pelvis", Basis(Vector3.UP, 0.42 * lado))
		c.caixa(Vector3(r.x * 0.55 * lado, y + 0.045, r.y * 0.86 + 0.006), Vector3(0.12, 0.035, 0.022), escura, "pelvis", Basis(Vector3.UP, 0.42 * lado))


## Caixinha de som nas costas, presa com elástico, com um cone grande e dois botões.
static func _caixinha_de_som(c: CorpoGeometrico) -> void:
	var y := c._p("spine_03").y - 0.05
	var z := -_raio(c, y, 0.0).y - 0.05
	var azul := c._cor("detalhe2")
	c._rigido = true
	c.caixa(Vector3(0, y, z), Vector3(0.3, 0.22, 0.13), azul, "spine_03")
	c.caixa(Vector3(0, y + 0.125, z), Vector3(0.18, 0.025, 0.04), Color(0.1, 0.1, 0.12), "spine_03", Basis.IDENTITY, CorpoGeometrico.BORRACHA)
	c.caixa(Vector3(0, y - 0.005, z - 0.067), Vector3(0.27, 0.18, 0.008), Color(0.1, 0.1, 0.12), "spine_03")
	for x: float in [-0.068, 0.068]:
		c.solido([c.anel(Vector3(x, y - 0.01, z - 0.071), 0.058, 0.058, Color(0.75, 0.77, 0.8), "spine_03"), c.anel(Vector3(x, y - 0.01, z - 0.078), 0.052, 0.052, Color(0.3, 0.3, 0.32), "spine_03")], 9, Vector3.UP)
		c.solido([c.anel(Vector3(x, y - 0.01, z - 0.077), 0.024, 0.024, Color(1.0, 0.45, 0.15), "spine_03"), c.anel(Vector3(x, y - 0.01, z - 0.086), 0.018, 0.018, Color(1.0, 0.45, 0.15), "spine_03")], 7, Vector3.UP)
	_alcas(c, Color(0.1, 0.1, 0.12))
	c._rigido = false


## Bag térmica maior que o tronco. A tampa é peça separada (TampaDaBag), que abre de verdade.
static func _bag(c: CorpoGeometrico) -> void:
	var cor := c._cor("detalhe")
	var preto := c._cor("detalhe2")
	var y := c._p("spine_03").y - 0.06
	var ombro_y := c._p("upperarm_l").y
	c._rigido = true
	c.caixa(Vector3(0, y, BAG_Z), BAG, cor, "spine_03")
	for lado: float in [-1.0, 1.0]:
		# Vinco preto nos cantos e refletivo dos lados.
		for z: float in [-1.0, 1.0]:
			c.caixa(Vector3(BAG.x * 0.5 * lado, y, BAG_Z + BAG.z * 0.5 * z), Vector3(0.03, BAG.y + 0.006, 0.03), preto, "spine_03")
		c.caixa(Vector3((BAG.x * 0.5 + 0.004) * lado, y - 0.12, BAG_Z), Vector3(0.01, 0.05, BAG.z * 0.86), Color(0.86, 0.9, 0.86), "spine_03", Basis.IDENTITY, CorpoGeometrico.METAL)
		c.caixa(Vector3(0.13 * lado, ombro_y - 0.0, -0.02), Vector3(0.055, 0.025, 0.34), preto, "spine_03", Basis(Vector3.RIGHT, 0.12))
	_alcas(c, preto)
	# Marca inventada: JÁ VAI, com a setinha atrasada.
	var atras := BAG_Z - BAG.z * 0.5
	c.caixa(Vector3(0, y + 0.06, atras - 0.004), Vector3(0.5, 0.2, 0.008), Color(0.97, 0.95, 0.88), "spine_03")
	escrever(c, "JA VAI", Vector3(0, y + 0.05, atras - 0.0095), 0.1, Vector3.FORWARD, preto, "spine_03", 0.05)
	c.placa(Vector3(0.09, y + 0.128, atras - 0.0095), 0.036, 0.016, Vector3.FORWARD, Vector3.UP, preto, "spine_03", CorpoGeometrico.TECIDO, Rect2(), 0.6)
	c.caixa(Vector3(0, y - 0.14, atras - 0.004), Vector3(0.5, 0.05, 0.008), Color(0.86, 0.9, 0.86), "spine_03", Basis.IDENTITY, CorpoGeometrico.METAL)
	c._rigido = false


## Alças coladas no peito (acompanham a largura do corpo, ao contrário do que está nas costas).
static func _alcas(c: CorpoGeometrico, cor: Color) -> void:
	c._rigido = false
	var alto := c._p("upperarm_l").y + 0.02
	var baixo := alto - 0.27
	for lado: float in [-1.0, 1.0]:
		var ossos := c._ossos_do_tronco(baixo)
		var z0 := _raio(c, alto, 0.0).y * 0.74
		var z1 := _raio(c, baixo, 0.0).y * 0.74
		c.solido([c.anel(Vector3(0.125 * lado, alto, z0), 0.026, 0.012, cor, "spine_03"), c.anel(Vector3(0.13 * lado, baixo, z1), 0.026, 0.012, cor, ossos[0], ossos[1], ossos[2])], 4, Vector3.BACK, {"giro": PI * 0.25})
	c._rigido = true


static func _celular(c: CorpoGeometrico) -> void:
	var cotovelo := c._p("lowerarm_l")
	var pulso := c._p("hand_l")
	var eixo := (pulso - cotovelo).normalized()
	var meio := cotovelo.lerp(pulso, 0.52)
	c.solido([c.anel(meio - eixo * 0.05, 0.088, 0.088, Color(0.1, 0.1, 0.12), "lowerarm_l"), c.anel(meio + eixo * 0.05, 0.086, 0.086, Color(0.1, 0.1, 0.12), "lowerarm_l")], 6, Vector3.BACK)
	c.caixa(meio + Vector3(0, 0.092, 0), Vector3(0.17, 0.016, 0.092), Color(0.06, 0.06, 0.08), "lowerarm_l", Basis.IDENTITY, CorpoGeometrico.METAL)
	c.caixa(meio + Vector3(0, 0.1015, 0), Vector3(0.148, 0.004, 0.076), Color(0.45, 0.95, 0.85), "lowerarm_l", Basis.IDENTITY, CorpoGeometrico.GOSMA)
	c.caixa(meio + Vector3(0.03, 0.1045, 0.004), Vector3(0.05, 0.003, 0.012), Color(1.0, 0.35, 0.2), "lowerarm_l", Basis(Vector3.UP, 0.7))


static func _faixa_refletiva(c: CorpoGeometrico) -> void:
	var claro := Color(0.9, 0.94, 0.88)
	var borda := c._cor("refletivo", Color(0.85, 0.95, 0.2))
	for y: float in [c._p("spine_01").y + 0.02, c._p("spine_03").y - 0.02]:
		_cinta(c, y - 0.036, y + 0.036, 0.007, borda)
		_cinta(c, y - 0.018, y + 0.018, 0.011, claro, CorpoGeometrico.METAL)
	if int(c.a.get("tipo_manga", 3)) >= 3:
		for s in ["_l", "_r"]:
			var ombro := c._p("upperarm" + s)
			var cotovelo := c._p("lowerarm" + s)
			var meio := ombro.lerp(cotovelo, 0.62)
			var eixo := (cotovelo - ombro).normalized()
			c.solido([c.anel(meio - eixo * 0.022, 0.094, 0.094, claro, "upperarm" + s), c.anel(meio + eixo * 0.022, 0.093, 0.093, claro, "upperarm" + s)], 6, Vector3.BACK, {"tipo": CorpoGeometrico.METAL})
	else:
		# Colete de obra: as alças também refletem.
		_alcas(c, claro)
		c._rigido = false


static func _cinto(c: CorpoGeometrico) -> void:
	var couro := Color(0.42, 0.25, 0.12)
	var y := c._p("pelvis").y + 0.03
	_cinta(c, y - 0.035, y + 0.03, 0.014, couro.darkened(0.2))
	var r := _raio(c, y, 0.02)
	c.caixa(Vector3(0, y, r.y + 0.004), Vector3(0.075, 0.07, 0.016), CorpoGeometrico.COR_METAL, "pelvis", Basis.IDENTITY, CorpoGeometrico.METAL)
	for lado: float in [-1.0, 1.0]:
		var bolsa := Vector3((r.x + 0.03) * lado, y - 0.1, 0.03)
		c.caixa(bolsa, Vector3(0.08, 0.17, 0.17), couro, "pelvis", Basis(Vector3.BACK, 0.08 * lado))
		c.caixa(bolsa + Vector3(0, 0.07, 0), Vector3(0.09, 0.05, 0.18), couro.darkened(0.15), "pelvis", Basis(Vector3.BACK, 0.08 * lado))
	# Martelo num lado, chaves de fenda no outro.
	c.caixa(Vector3(-(r.x + 0.05), y - 0.14, -0.1), Vector3(0.026, 0.28, 0.026), Color(0.8, 0.62, 0.35), "pelvis")
	c.caixa(Vector3(-(r.x + 0.05), y + 0.02, -0.1), Vector3(0.045, 0.045, 0.15), CorpoGeometrico.COR_METAL, "pelvis", Basis.IDENTITY, CorpoGeometrico.METAL)
	for i in 3:
		c.caixa(Vector3(r.x + 0.04, y + 0.045, -0.02 + i * 0.045), Vector3(0.022, 0.08, 0.022), [Color(0.95, 0.8, 0.1), Color(0.85, 0.15, 0.1), Color(0.1, 0.4, 0.8)][i], "pelvis", Basis(Vector3.RIGHT, 0.12 * (i - 1)))


## O primeiro amplificador dela: caixa marrom de feira com MARROM escrito em fita.
static func _amplificador(c: CorpoGeometrico) -> void:
	var y := c._p("spine_03").y - 0.03
	var ombro_y := c._p("upperarm_l").y
	var marrom := Color(0.4, 0.23, 0.12)
	c._rigido = true
	c.caixa(Vector3(0, y, -0.24), Vector3(0.36, 0.38, 0.18), marrom, "spine_03")
	for lado: float in [-1.0, 1.0]:
		for alto: float in [-1.0, 1.0]:
			c.caixa(Vector3(0.17 * lado, y + 0.18 * alto, -0.24), Vector3(0.045, 0.045, 0.195), CorpoGeometrico.COR_METAL, "spine_03", Basis.IDENTITY, CorpoGeometrico.METAL)
		c.caixa(Vector3(0.12 * lado, ombro_y, -0.02), Vector3(0.045, 0.022, 0.3), Color(0.08, 0.08, 0.09), "spine_03", Basis(Vector3.RIGHT, 0.12))
	_alcas(c, Color(0.08, 0.08, 0.09))
	# Tela, alto-falante e botões; a alça em cima.
	c.caixa(Vector3(0, y - 0.045, -0.332), Vector3(0.3, 0.25, 0.008), Color(0.12, 0.1, 0.09), "spine_03")
	c.solido([c.anel(Vector3(0, y - 0.06, -0.335), 0.1, 0.1, Color(0.25, 0.23, 0.2), "spine_03"), c.anel(Vector3(0, y - 0.06, -0.342), 0.095, 0.095, Color(0.2, 0.18, 0.16), "spine_03")], 9, Vector3.UP)
	c.solido([c.anel(Vector3(0, y - 0.06, -0.342), 0.038, 0.038, Color(0.6, 0.56, 0.48), "spine_03"), c.anel(Vector3(0, y - 0.06, -0.35), 0.03, 0.03, Color(0.6, 0.56, 0.48), "spine_03")], 7, Vector3.UP)
	c.caixa(Vector3(0, y + 0.225, -0.24), Vector3(0.17, 0.022, 0.035), Color(0.08, 0.08, 0.09), "spine_03", Basis.IDENTITY, CorpoGeometrico.BORRACHA)
	for i in 3:
		c.caixa(Vector3(0.06 * (i - 1) + 0.09, y + 0.198, -0.29), Vector3(0.026, 0.02, 0.026), Color(0.93, 0.9, 0.8), "spine_03")
	c.caixa(Vector3(0, y + 0.125, -0.334), Vector3(0.31, 0.078, 0.008), Color(0.95, 0.93, 0.84), "spine_03", Basis(Vector3.BACK, 0.04))
	escrever(c, "MARROM", Vector3(0, y + 0.125, -0.3395), 0.05, Vector3.FORWARD, Color(0.1, 0.08, 0.08), "spine_03", -0.04)
	c._rigido = false


## Remendos costurados na jaqueta: peito, costas e mangas.
static func _remendos(c: CorpoGeometrico) -> void:
	var y3 := c._p("spine_03").y
	var z := _raio(c, y3, 0.0).y * cos(PI / 8.0)
	var cores := [c._cor("detalhe"), Color(0.95, 0.92, 0.82), Color(0.3, 0.75, 0.3), Color(0.95, 0.75, 0.15)]
	c.caixa(Vector3(0.115, y3 + 0.02, z + 0.004), Vector3(0.075, 0.075, 0.01), Color(0.08, 0.08, 0.09), "spine_03", Basis(Vector3.BACK, 0.12))
	c.placa(Vector3(0.115, y3 + 0.02, z + 0.0105), 0.066, 0.066, Vector3.BACK, Vector3.UP, Color.WHITE, "spine_03", CorpoGeometrico.ESTAMPA, CorpoGeometrico._rect_estampa(0), 0.12)
	c.caixa(Vector3(-0.12, y3 + 0.05, z + 0.004), Vector3(0.06, 0.045, 0.01), cores[0], "spine_03", Basis(Vector3.BACK, -0.2))
	c.caixa(Vector3(-0.11, y3 - 0.09, z + 0.004), Vector3(0.07, 0.06, 0.01), cores[3], "spine_02", Basis(Vector3.BACK, 0.25), CorpoGeometrico.XADREZ)
	# Bottons na gola.
	for i in 3:
		c.caixa(Vector3(0.07 + i * 0.03, y3 + 0.1 - i * 0.022, z - 0.006), Vector3(0.02, 0.02, 0.012), cores[i], "spine_03", Basis(Vector3.BACK, 0.8), CorpoGeometrico.METAL)
	for lado: float in [-1.0, 1.0]:
		var s := "_l" if lado > 0.0 else "_r"
		var p := c._p("upperarm" + s).lerp(c._p("lowerarm" + s), 0.5)
		c.caixa(p + Vector3(0, 0.083, 0.0), Vector3(0.08, 0.01, 0.075), cores[1 if lado > 0.0 else 2], "upperarm" + s, Basis(Vector3.UP, 0.25), CorpoGeometrico.XADREZ if lado > 0.0 else CorpoGeometrico.TECIDO)


## Tatuagens de skate e punk no antebraço: X, raio e um shape com rodinhas (traço simples, tinta escura).
static func _tatuagens(c: CorpoGeometrico) -> void:
	var tinta := c._cor("cor_tatuagem")
	for lado: float in [-1.0, 1.0]:
		var s := "_l" if lado > 0.0 else "_r"
		var cotovelo := c._p("lowerarm" + s)
		var pulso := c._p("hand" + s)
		var cima := Vector3(0, 0.0475, 0)
		if lado > 0.0:
			for i in 3:
				var p := cotovelo.lerp(pulso, 0.62 + i * 0.12) + cima
				for g: float in [-0.7, 0.7]:
					c.placa(p, 0.034, 0.008, Vector3.UP, Vector3.BACK, tinta, "lowerarm" + s, CorpoGeometrico.TECIDO, Rect2(), g)
		else:
			var p := cotovelo.lerp(pulso, 0.72) + cima
			c.placa(p, 0.1, 0.012, Vector3.UP, Vector3.BACK, tinta, "lowerarm" + s)
			for g: float in [-1.0, 1.0]:
				c.placa(p + Vector3(0.055 * g, 0, 0.007), 0.022, 0.01, Vector3.UP, Vector3.BACK, tinta, "lowerarm" + s, CorpoGeometrico.TECIDO, Rect2(), 0.5 * g)
				c.placa(p + Vector3(0.032 * g, 0, -0.014), 0.014, 0.014, Vector3.UP, Vector3.BACK, tinta, "lowerarm" + s)
