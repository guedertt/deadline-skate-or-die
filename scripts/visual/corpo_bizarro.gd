class_name CorpoBizarro
extends RefCounted
## O que há de errado em cada zumbi (v6.3): corpo quase de gente com UMA coisa muito errada, rosto de máscara e material no
## lugar errado (pano, madeira, arame, plástico, borracha). Desenha por cima do CorpoGeometrico, com as primitivas dele.
## `aparencia["bizarro"]` = {"tipo", "erro", "elite"}. Bizarro, sem susto: nada de sangue, víscera ou gente sofrendo.

## Erros dos comuns, um por variação.
const ERROS := ["esticado", "saco_de_pao", "cartaz_glub", "mandibula_no_peito", "pescoco_dobrado", "cabide", "boneco_de_pano", "dois_perfis", "mao_na_boca", "balde"]
## O erro que só existe em cada lugar.
const ERRO_DO_LUGAR := {"pizzaria": "massa", "metro": "janela", "glub_park": "boia", "usina": "mascara", "marco_zero": "brasa"}
## O que o tanque tem enfiado no peito.
const CARCACAS := ["geladeira", "maquina_de_lavar", "porta_de_carro"]
## Erros em que chapéu, touca ou capacete ainda cabem na cabeça.
const COM_CHAPEU := ["esticado", "mandibula_no_peito", "mao_na_boca", "massa", "mascara", "brasa"]

const PANO := 11
const MADEIRA := 12
const PLASTICO := 13
const GARGANTA := 14
const RESPIRA := 15
const BRASA := 16

const BURACO := Color(0.035, 0.03, 0.045)
const DENTE := Color(0.78, 0.72, 0.52)
const ARAME := Color(0.42, 0.4, 0.38)
const PAPELAO := Color(0.62, 0.47, 0.3)

var c: CorpoGeometrico
var erro := ""
var elite := false
var pele: Color
var mascara: Color
var luz: Color
var base := 0.0
## Escala da cabeça (elite: tudo maior).
var k := 1.0


func _init(corpo: CorpoGeometrico) -> void:
	c = corpo
	var b: Dictionary = c.a["bizarro"]
	erro = b.get("erro", "")
	elite = bool(b.get("elite", false))
	pele = c._pele()
	mascara = pele.lerp(Color(0.86, 0.82, 0.7), 0.42)
	luz = c._cor("olhos", Color(1, 0.95, 0.6))
	base = c._p("Head").y - 0.045
	k = 1.18 if elite else 1.0


# --- Peças pequenas --------------------------------------------------------------------------
## Oval de poucos lados, torto de propósito.
func _oval(centro: Vector3, rx: float, ry: float, normal: Vector3, cor: Color, tipo := CorpoGeometrico.TECIDO, osso := "Head", lados := 7, torto := 0.12) -> void:
	normal = normal.normalized()
	var lado := Vector3.UP.cross(normal).normalized() if absf(normal.y) < 0.95 else Vector3.RIGHT
	var cima := normal.cross(lado)
	var ps: Array[Vector3] = []
	for i in lados:
		var ang := TAU * i / lados
		var r := 1.0 + c._rng.randf_range(-torto, torto)
		ps.append(centro + lado * cos(ang) * rx * r + cima * sin(ang) * ry * r)
	for i in lados:
		c._tri(ps[i], ps[(i + 1) % lados], centro, normal, cor, tipo, 0.0, osso)


## Olho: buraco escuro com um ponto de luz lá no fundo.
func _olho(centro: Vector3, r: float, normal := Vector3.BACK, osso := "Head", aberto := 1.25) -> void:
	var n := normal.normalized()
	_oval(centro, r, r * aberto, n, BURACO, CorpoGeometrico.TECIDO, osso, 7, 0.16)
	c.placa(centro + n * 0.004 + Vector3(c._rng.randf_range(-0.2, 0.2) * r, -r * 0.1, 0), r * 0.78, r * 0.78, n, Vector3.UP, luz, osso, CorpoGeometrico.OLHO)


## Boca que não fecha: buraco comprido e dentes desencontrados.
func _boca(centro: Vector3, rx: float, ry: float, normal := Vector3.BACK, osso := "Head", dentes := 5) -> void:
	var n := normal.normalized()
	_oval(centro, rx * 1.18, ry * 1.12, n, pele.darkened(0.35), CorpoGeometrico.PELE, osso)
	_oval(centro + n * 0.004, rx, ry, n, BURACO, CorpoGeometrico.TECIDO, osso)
	for i in dentes:
		var x := lerpf(-0.62, 0.62, (i + 0.5) / dentes) * rx
		var alto := c._rng.randf_range(0.2, 0.42) * ry
		var cima := 1.0 if i % 2 == 0 else -1.0
		c.placa(centro + n * 0.008 + Vector3(x, cima * (ry * 0.84 - alto * 0.5), 0), rx * 0.24, alto, n, Vector3.UP, DENTE.darkened(c._rng.randf() * 0.25), osso, CorpoGeometrico.TECIDO, Rect2(), c._rng.randf_range(-0.15, 0.15))


func _costura(de: Vector3, ate: Vector3, normal: Vector3, osso: String, cor := BURACO, pontos := 5) -> void:
	var eixo := (ate - de).normalized()
	var ang := atan2(eixo.y, eixo.x)
	c.placa((de + ate) * 0.5 + normal * 0.004, de.distance_to(ate), 0.007, normal, Vector3.UP, cor, osso, CorpoGeometrico.TECIDO, Rect2(), ang)
	for i in pontos:
		var p := de.lerp(ate, (i + 0.5) / pontos)
		c.placa(p + normal * 0.006, 0.034, 0.008, normal, Vector3.UP, cor, osso, CorpoGeometrico.TECIDO, Rect2(), ang + PI * 0.5 + (0.3 if i % 2 else -0.3))


func _vara(de: Vector3, ate: Vector3, grossura: float, cor: Color, osso: String, tipo := MADEIRA) -> void:
	c.solido([c.anel(de, grossura, grossura, cor, osso), c.anel(ate, grossura * 0.8, grossura * 0.8, cor, osso)], 4, Vector3.BACK if absf((ate - de).normalized().z) < 0.9 else Vector3.UP, {"tipo": tipo})


## Cabeça comprida e lisa, como um rosto que alguém puxou. Devolve onde fica a frente do rosto.
func _cabeca_lisa(largura := 1.0, comprida := 1.0, tipo := CorpoGeometrico.PELE, cor := Color(0, 0, 0, 0)) -> float:
	var cp := cor if cor.a > 0.0 else pele
	var rx := 0.112 * largura
	var rz := 0.122
	var alto := 0.4 * comprida
	var queixo := base + 0.34 - alto
	c.solido([
		c.anel(Vector3(0, queixo, 0.03), rx * 0.55, rz * 0.6, cp, "Head"),
		c.anel(Vector3(0, queixo + alto * 0.16, 0.018), rx * 0.84, rz * 0.9, cp, "Head"),
		c.anel(Vector3(0, queixo + alto * 0.5, 0.0), rx, rz, cp, "Head"),
		c.anel(Vector3(0, queixo + alto * 0.8, -0.005), rx * 0.98, rz, cp, "Head"),
		c.anel(Vector3(0, queixo + alto * 0.95, -0.01), rx * 0.66, rz * 0.7, cp, "Head"),
		c.anel(Vector3(0, queixo + alto, -0.012), rx * 0.3, rz * 0.32, cp, "Head"),
	], 8, Vector3.BACK, {"tipo": tipo, "ponta_ini": 0.012, "ponta_fim": 0.008})
	return rz * cos(PI / 8.0) + 0.004


## Rosto de máscara: uma casca mais clara, com a beirada aparecendo.
func _casca_do_rosto(z: float, rx: float, y0: float, y1: float) -> void:
	c.solido([c.anel(Vector3(0, y0, z - 0.03), rx * 0.62, 0.034, mascara, "Head"), c.anel(Vector3(0, lerpf(y0, y1, 0.3), z - 0.03), rx * 0.95, 0.04, mascara, "Head"),
		c.anel(Vector3(0, lerpf(y0, y1, 0.75), z - 0.03), rx, 0.04, mascara, "Head"), c.anel(Vector3(0, y1, z - 0.034), rx * 0.7, 0.03, mascara, "Head")],
		6, Vector3.BACK, {"tipo": CorpoGeometrico.PELE, "giro": PI / 6.0})


# --- Pescoço e cabeça (no lugar do CorpoGeometrico._pescoco_e_cabeca) --------------------------
func pescoco_e_cabeca() -> void:
	var tipo: String = c.a["bizarro"]["tipo"]
	match tipo:
		"corredor":
			_pescoco(1.0)
			_escalar_cabeca()
			_cabeca_de_corredor()
		"cuspidor":
			_cabeca_de_cuspidor()
		"explosivo":
			_cabeca_de_bombado()
		"mutante":
			_dois_corpos()
		"tanque":
			_tanque()
		_:
			_cabeca_de_comum()
	c._xf = Transform3D.IDENTITY
	if elite:
		_segundo_rosto()


func _pescoco(gordo: float, cor := Color(0, 0, 0, 0)) -> void:
	var pescoco := c._p("neck_01")
	var cabeca := c._p("Head")
	var cp := cor if cor.a > 0.0 else pele
	c.solido([c.anel(Vector3(0, pescoco.y - 0.06, -0.03), 0.062 * gordo, 0.06 * gordo, cp, "spine_03", "neck_01", 0.4),
		c.anel(Vector3(0, pescoco.y + 0.02, -0.02), 0.046 * gordo, 0.046 * gordo, cp, "neck_01"),
		c.anel(Vector3(0, cabeca.y + 0.02, -0.01), 0.046 * gordo, 0.046 * gordo, cp, "Head", "neck_01", 0.3)], 6, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})


## Cabeça tombada e, na elite, maior.
func _escalar_cabeca(tombo := 0.0) -> void:
	var pivo := Vector3(0, c._p("Head").y, -0.02)
	if tombo == 0.0:
		tombo = c._rng.randf_range(0.1, 0.26) * (1.0 if c._rng.randf() < 0.5 else -1.0)
	var giro := Basis(Vector3.FORWARD, tombo).scaled(Vector3.ONE * k)
	c._xf = Transform3D(giro, pivo - giro * pivo)


func _cabeca_de_comum() -> void:
	if erro != "pescoco_dobrado" and erro != "cabide":
		_pescoco(1.0)
		_escalar_cabeca()
	var z := 0.0
	match erro:
		"saco_de_pao":
			_saco_de_pao()
		"cartaz_glub":
			_cabeca_lisa(1.0, 0.95)
			_cartaz()
		"mandibula_no_peito":
			z = _cabeca_lisa(1.05, 0.9)
			for lado: float in [-1.0, 1.0]:
				_olho(Vector3(0.048 * lado, base + 0.2 + 0.012 * lado, z), 0.026)
			# Onde seria a boca, a pele fechou.
			_costura(Vector3(-0.05, base + 0.07, z - 0.008), Vector3(0.05, base + 0.075, z - 0.008), Vector3.BACK, "Head", pele.darkened(0.45), 4)
		"pescoco_dobrado":
			_pescoco_dobrado()
		"cabide":
			_cabide()
		"boneco_de_pano":
			_boneco_de_pano()
		"dois_perfis":
			_dois_perfis()
		"mao_na_boca":
			_mao_na_boca()
		"balde":
			_balde()
		"massa":
			_massa()
		"janela":
			_janela()
		"boia":
			_boia()
		"mascara":
			_mascara_que_respira()
		"brasa":
			z = _cabeca_lisa(1.0, 1.05, CorpoGeometrico.PELE, Color(0.17, 0.15, 0.15))
			for lado: float in [-1.0, 1.0]:
				_olho(Vector3(0.048 * lado, base + 0.2, z), 0.03)
			_oval(Vector3(0, base + 0.05, z), 0.045, 0.075, Vector3.BACK, BURACO)
			_oval(Vector3(0, base + 0.045, z + 0.004), 0.036, 0.062, Vector3.BACK, Color(1.0, 0.42, 0.08), BRASA)
		_:
			_rosto_esticado()
	if erro in COM_CHAPEU:
		c._cabeca_acessorios(base, 0.124, 0.124, 0.12)


func _rosto_esticado() -> void:
	var z := _cabeca_lisa(0.95, 1.22)
	_casca_do_rosto(z, 0.088, base - 0.07, base + 0.3)
	z += 0.013
	for lado: float in [-1.0, 1.0]:
		_olho(Vector3(0.043 * lado, base + 0.205 + 0.014 * lado, z), 0.024 if lado > 0 else 0.03, Vector3.BACK, "Head", 1.7)
	_boca(Vector3(0.006, base + 0.02, z), 0.038, 0.1)


## Saco de pão amassado, com três rasgos no lugar do rosto e arame no pescoço.
func _saco_de_pao() -> void:
	var cor := Color(0.68, 0.54, 0.36)
	var y0 := base - 0.05
	var aneis: Array = []
	for i in 5:
		var t := i / 4.0
		aneis.append(c.anel(Vector3(c._rng.randf_range(-0.012, 0.012), y0 + t * 0.43, 0.0), 0.15 + (0.02 if i == 2 else 0.0) - (0.04 if i == 0 else 0.0), 0.14 - (0.035 if i == 0 else 0.0), cor.darkened(0.12 if i % 2 else 0.0), "Head"))
	c.solido(aneis, 4, Vector3.BACK, {"tipo": PANO})
	# A boca do saco torcida em cima.
	c.solido([c.anel(Vector3(0, y0 + 0.43, 0), 0.13, 0.05, cor.darkened(0.1), "Head"), c.anel(Vector3(0.02, y0 + 0.5, 0), 0.04, 0.025, cor.darkened(0.2), "Head"), c.anel(Vector3(0.05, y0 + 0.56, 0), 0.1, 0.03, cor, "Head")], 5, Vector3.BACK, {"tipo": PANO})
	var z := 0.108
	_olho(Vector3(-0.055, base + 0.2, z), 0.032)
	_olho(Vector3(0.05, base + 0.225, z), 0.024)
	_oval(Vector3(0.0, base + 0.07, z), 0.06, 0.066, Vector3.BACK, BURACO, CorpoGeometrico.TECIDO, "Head", 9, 0.3)
	for i in 3:
		c.placa(Vector3(0, base + 0.31 - i * 0.018, z + 0.004), 0.12 - i * 0.02, 0.008, Vector3.BACK, Vector3.UP, Color(0.5, 0.2, 0.14), "Head")
	for i in 2:
		c.solido([c.anel(Vector3(0, y0 + 0.02 + i * 0.022, 0), 0.105, 0.1, ARAME, "Head"), c.anel(Vector3(0, y0 + 0.032 + i * 0.022, 0), 0.105, 0.1, ARAME, "Head")], 6, Vector3.BACK, {"tipo": CorpoGeometrico.METAL})


## Cartaz da Glub colado no rosto, sorrindo por ele. Os olhos furaram o papel.
func _cartaz() -> void:
	var z := 0.142
	var papel := Color(0.88, 0.84, 0.7)
	var giro := Basis(Vector3.BACK, 0.08)
	c.caixa(Vector3(0, base + 0.15, z - 0.012), Vector3(0.3, 0.4, 0.012), papel, "Head", giro, PANO)
	c.placa(Vector3(-0.012, base + 0.315, z), 0.26, 0.055, Vector3.BACK, Vector3.UP, Color(0.18, 0.5, 0.16), "Head", PANO, Rect2(), 0.08)
	_oval(Vector3(0, base + 0.15, z), 0.105, 0.115, Vector3.BACK, Color(0.42, 0.72, 0.2), PANO, "Head", 10, 0.02)
	# Sorriso impresso, largo demais.
	for i in 7:
		var t := i / 6.0 * 2.0 - 1.0
		c.placa(Vector3(t * 0.082, base + 0.09 + t * t * 0.035, z + 0.004), 0.03, 0.03, Vector3.BACK, Vector3.UP, Color(0.95, 0.94, 0.88), "Head", CorpoGeometrico.TECIDO, Rect2(), t * 0.75)
		c.placa(Vector3(t * 0.082, base + 0.09 + t * t * 0.035, z + 0.006), 0.004, 0.03, Vector3.BACK, Vector3.UP, BURACO, "Head", CorpoGeometrico.TECIDO, Rect2(), t * 0.75)
	_olho(Vector3(-0.044, base + 0.195, z + 0.005), 0.024)
	_olho(Vector3(0.046, base + 0.185, z + 0.005), 0.029)
	# Fita crepe e um canto descolado.
	c.placa(Vector3(-0.13, base + 0.335, z + 0.004), 0.09, 0.03, Vector3.BACK, Vector3.UP, Color(0.8, 0.74, 0.55), "Head", PANO, Rect2(), 0.7)
	c.caixa(Vector3(0.13, base - 0.04, z + 0.02), Vector3(0.07, 0.07, 0.008), papel.darkened(0.15), "Head", Basis(Vector3.RIGHT, -0.8), PANO)


## O pescoço sobe, dobra e deixa a cabeça pendurada no ombro.
func _pescoco_dobrado() -> void:
	var y := c._p("neck_01").y
	var s := 1.0 if c._rng.randf() < 0.5 else -1.0
	var pontos := [Vector3(0, y - 0.05, -0.03), Vector3(0.0, y + 0.1, -0.02), Vector3(0.05 * s, y + 0.2, 0.0), Vector3(0.15 * s, y + 0.2, 0.03), Vector3(0.21 * s, y + 0.1, 0.06)]
	var aneis: Array = []
	for i in pontos.size():
		aneis.append(c.anel(pontos[i], 0.05 - i * 0.003, 0.05 - i * 0.003, pele, "spine_03" if i == 0 else ("neck_01" if i == 1 else "Head")))
	c.solido(aneis, 6, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	# Anel de pele repuxada na dobra.
	c.solido([c.anel(Vector3(0.05 * s, y + 0.19, 0.0), 0.058, 0.058, pele.darkened(0.3), "Head"), c.anel(Vector3(0.075 * s, y + 0.21, 0.005), 0.058, 0.058, pele.darkened(0.3), "Head")], 6, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	var pivo := Vector3(0, base + 0.02, 0)
	var giro := Basis(Vector3.BACK, PI * 0.86 * s).scaled(Vector3.ONE * k * 0.95)
	c._xf = Transform3D(giro, Vector3(0.22 * s, y + 0.08, 0.075) - giro * pivo)
	var z := _cabeca_lisa(1.0, 1.0)
	_casca_do_rosto(z, 0.09, base - 0.02, base + 0.3)
	z += 0.013
	_olho(Vector3(-0.045, base + 0.19, z), 0.03)
	_olho(Vector3(0.045, base + 0.2, z), 0.022)
	_boca(Vector3(0, base + 0.05, z), 0.042, 0.055)


## Um cabide de madeira atravessado nos ombros; a cabeça fica pendurada no gancho.
func _cabide() -> void:
	var y := c._p("upperarm_l").y + 0.035
	var madeira := Color(0.52, 0.34, 0.18)
	for s: float in [-1.0, 1.0]:
		_vara(Vector3(0, y + 0.1, -0.01), Vector3(0.33 * s, y - 0.03, -0.01), 0.032, madeira, "spine_03")
	var haste: Array = [Vector3(0, y + 0.08, -0.02), Vector3(0, y + 0.42, -0.05), Vector3(0, y + 0.53, 0.0), Vector3(0, y + 0.52, 0.1), Vector3(0, y + 0.43, 0.14)]
	for i in haste.size() - 1:
		_vara(haste[i], haste[i + 1], 0.013, ARAME, "spine_03" if i == 0 else "Head", CorpoGeometrico.METAL)
	# Gola da camisa vazia em volta do gancho.
	c.solido([c.anel(Vector3(0, y - 0.02, -0.01), 0.12, 0.09, c._roupa(c._cor("camisa")).darkened(0.2), "spine_03"), c.anel(Vector3(0, y + 0.07, -0.01), 0.075, 0.06, BURACO, "spine_03")], 7, Vector3.BACK)
	var pivo := Vector3(0, base + 0.34, 0)
	var giro := Basis(Vector3.BACK, 0.22).scaled(Vector3.ONE * k * 0.86)
	c._xf = Transform3D(giro, Vector3(0, y + 0.43, 0.14) - giro * pivo)
	var z := _cabeca_lisa(0.95, 1.1)
	_casca_do_rosto(z, 0.085, base - 0.03, base + 0.3)
	z += 0.013
	for lado: float in [-1.0, 1.0]:
		_olho(Vector3(0.043 * lado, base + 0.19, z), 0.027, Vector3.BACK, "Head", 1.5)
	_boca(Vector3(0, base + 0.045, z), 0.036, 0.06)


## Cabeça de pano estufada: um olho é botão e a boca era costurada.
func _boneco_de_pano() -> void:
	var pano := Color(0.74, 0.66, 0.5)
	c.solido([c.anel(Vector3(0, base - 0.01, 0.0), 0.075, 0.07, pano.darkened(0.2), "Head"), c.anel(Vector3(0, base + 0.06, 0.005), 0.15, 0.135, pano, "Head"), c.anel(Vector3(0, base + 0.19, 0.0), 0.175, 0.155, pano, "Head"),
		c.anel(Vector3(0, base + 0.31, 0.0), 0.14, 0.125, pano.darkened(0.06), "Head"), c.anel(Vector3(0, base + 0.37, 0.0), 0.06, 0.055, pano.darkened(0.12), "Head")], 8, Vector3.BACK, {"tipo": PANO, "ponta_fim": 0.015})
	var z := 0.148
	_oval(Vector3(-0.062, base + 0.21, z), 0.038, 0.038, Vector3(-0.2, 0, 1), Color(0.32, 0.12, 0.3), PLASTICO, "Head", 8, 0.0)
	for i in 4:
		var d := Vector2.from_angle(TAU * i / 4.0 + 0.78) * 0.013
		c.placa(Vector3(-0.063 + d.x, base + 0.21 + d.y, z + 0.007), 0.01, 0.01, Vector3(-0.2, 0, 1), Vector3.UP, luz, "Head", CorpoGeometrico.OLHO)
	_olho(Vector3(0.062, base + 0.2, z), 0.034, Vector3(0.2, 0, 1))
	_oval(Vector3(0.01, base + 0.085, z - 0.004), 0.085, 0.03, Vector3.BACK, BURACO, CorpoGeometrico.TECIDO, "Head", 9, 0.2)
	for i in 6:
		c.placa(Vector3(-0.062 + i * 0.029, base + 0.085, z + 0.003), 0.007, 0.075 if i % 3 else 0.034, Vector3.BACK, Vector3.UP, Color(0.2, 0.12, 0.1), "Head", CorpoGeometrico.TECIDO, Rect2(), 0.2 - i * 0.07)
	_costura(Vector3(0.0, base + 0.25, z - 0.002), Vector3(0.02, base + 0.35, z - 0.05), Vector3(0, 0.35, 1).normalized(), "Head", Color(0.2, 0.12, 0.1), 4)
	# Palha escapando pela nuca e pelo pescoço.
	for i in 7:
		var ang := TAU * i / 7.0
		c.espinho(Vector3(sin(ang) * 0.06, base, cos(ang) * 0.055), Vector3(sin(ang), -0.9, cos(ang)), 0.012, 0.11, Color(0.72, 0.6, 0.3), "Head", MADEIRA)


## A cabeça rachou no meio e colaram torto: uma metade mais alta que a outra.
func _dois_perfis() -> void:
	for lado: float in [-1.0, 1.0]:
		var sobe := 0.045 * lado
		var cp := pele if lado > 0 else mascara.darkened(0.1)
		c.solido([c.anel(Vector3(0.052 * lado, base - 0.04 + sobe, 0.02), 0.04, 0.075, cp, "Head"), c.anel(Vector3(0.062 * lado, base + 0.06 + sobe, 0.012), 0.058, 0.115, cp, "Head"), c.anel(Vector3(0.064 * lado, base + 0.2 + sobe, 0.0), 0.062, 0.124, cp, "Head"),
			c.anel(Vector3(0.06 * lado, base + 0.3 + sobe, -0.005), 0.05, 0.1, cp, "Head"), c.anel(Vector3(0.05 * lado, base + 0.35 + sobe, -0.01), 0.025, 0.05, cp, "Head")], 6, Vector3.BACK, {"tipo": CorpoGeometrico.PELE, "giro": PI / 6.0})
		var z := 0.112
		_olho(Vector3(0.062 * lado, base + 0.2 + sobe, z), 0.03 if lado > 0 else 0.022)
		_boca(Vector3(0.056 * lado, base + 0.055 + sobe, z - 0.002), 0.034, 0.05 if lado > 0 else 0.028, Vector3.BACK, "Head", 3)
	c.caixa(Vector3(0, base + 0.15, 0.0), Vector3(0.022, 0.32, 0.17), BURACO, "Head")
	for i in 4:
		c.caixa(Vector3(0, base + 0.02 + i * 0.085, 0.112), Vector3(0.075, 0.009, 0.009), ARAME, "Head", Basis(Vector3.BACK, 0.35 if i % 2 else -0.35), CorpoGeometrico.METAL)


## Alguém está tentando sair pela boca, com educação.
func _mao_na_boca() -> void:
	var z := _cabeca_lisa(1.12, 1.1)
	for lado: float in [-1.0, 1.0]:
		_olho(Vector3(0.056 * lado, base + 0.235, z - 0.004), 0.024, Vector3(0.15 * lado, 0, 1))
	_boca(Vector3(0, base + 0.06, z), 0.066, 0.085, Vector3.BACK, "Head", 6)
	var braco := mascara.darkened(0.12)
	c.solido([c.anel(Vector3(0, base + 0.045, z - 0.03), 0.03, 0.032, braco, "Head"), c.anel(Vector3(0.01, base + 0.03, z + 0.09), 0.028, 0.028, braco, "Head"), c.anel(Vector3(0.012, base + 0.0, z + 0.15), 0.042, 0.022, braco, "Head"),
		c.anel(Vector3(0.012, base - 0.03, z + 0.18), 0.038, 0.018, braco, "Head")], 6, Vector3.UP, {"tipo": CorpoGeometrico.PELE})
	for i in 4:
		c.solido([c.anel(Vector3(-0.022 + i * 0.022, base - 0.03, z + 0.18), 0.011, 0.011, braco, "Head"), c.anel(Vector3(-0.03 + i * 0.027, base - 0.115 + absf(i - 1.5) * 0.014, z + 0.19), 0.009, 0.009, braco.darkened(0.15), "Head")], 4, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	c.solido([c.anel(Vector3(0.05, base + 0.0, z + 0.145), 0.012, 0.012, braco, "Head"), c.anel(Vector3(0.095, base + 0.03, z + 0.17), 0.009, 0.009, braco, "Head")], 4, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})


## Balde emborcado na cabeça. O fundo derreteu num rosto.
func _balde() -> void:
	var cor := [Color(0.62, 0.2, 0.16), Color(0.24, 0.36, 0.5), Color(0.7, 0.6, 0.24)][c._rng.randi() % 3] as Color
	c.solido([c.anel(Vector3(0, base - 0.03, 0.0), 0.185, 0.18, cor.darkened(0.2), "Head"), c.anel(Vector3(0, base + 0.0, 0.0), 0.18, 0.175, cor, "Head"), c.anel(Vector3(0, base + 0.36, 0.0), 0.135, 0.13, cor, "Head"), c.anel(Vector3(0, base + 0.385, 0.0), 0.138, 0.133, cor.darkened(0.2), "Head")], 9, Vector3.BACK, {"tipo": PLASTICO, "ponta_ini": -0.05})
	var n := Vector3(0, 0.13, 1).normalized()
	_olho(Vector3(-0.058, base + 0.22, 0.146), 0.032, n)
	_olho(Vector3(0.056, base + 0.205, 0.148), 0.026, n)
	_oval(Vector3(0.0, base + 0.085, 0.164), 0.05, 0.06, n, BURACO, CorpoGeometrico.TECIDO, "Head", 8, 0.25)
	for i in 3:
		c.solido([c.anel(Vector3(-0.03 + i * 0.03, base + 0.05, 0.17), 0.008, 0.008, cor.darkened(0.15), "Head"), c.anel(Vector3(-0.03 + i * 0.03, base - 0.015 - 0.03 * (i % 2), 0.183), 0.011, 0.011, cor.darkened(0.15), "Head")], 4, Vector3.BACK, {"tipo": PLASTICO})
	# Alça virou queixo.
	for i in 6:
		var a0 := lerpf(-1.5, 1.5, i / 6.0)
		var a1 := lerpf(-1.5, 1.5, (i + 1) / 6.0)
		_vara(Vector3(sin(a0) * 0.19, base + 0.02 - cos(a0) * 0.13, 0.03 + cos(a0) * 0.1), Vector3(sin(a1) * 0.19, base + 0.02 - cos(a1) * 0.13, 0.03 + cos(a1) * 0.1), 0.007, ARAME, "Head", CorpoGeometrico.METAL)


## Pizzaria: rosto de massa crua, escorrendo pelo peito.
func _massa() -> void:
	var massa := Color(0.86, 0.78, 0.58)
	c.solido([c.anel(Vector3(0, base - 0.16, 0.11), 0.05, 0.028, massa.darkened(0.1), "spine_03", "Head", 0.5), c.anel(Vector3(0.01, base - 0.05, 0.07), 0.1, 0.07, massa, "Head"), c.anel(Vector3(0, base + 0.07, 0.015), 0.155, 0.135, massa, "Head"),
		c.anel(Vector3(0, base + 0.22, 0.0), 0.15, 0.14, massa, "Head"), c.anel(Vector3(0, base + 0.33, -0.01), 0.1, 0.1, massa.darkened(0.05), "Head"), c.anel(Vector3(0, base + 0.36, -0.01), 0.04, 0.04, massa.darkened(0.05), "Head")], 8, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	for s: float in [-1.0, 1.0]:
		c.solido([c.anel(Vector3(0.11 * s, base + 0.05, 0.05), 0.035, 0.035, massa.darkened(0.06), "Head"), c.anel(Vector3(0.14 * s, base - 0.1 - 0.05 * s, 0.06), 0.022, 0.022, massa.darkened(0.12), "Head")], 5, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	_olho(Vector3(-0.06, base + 0.2, 0.13), 0.034)
	_olho(Vector3(0.055, base + 0.155, 0.13), 0.028)
	_oval(Vector3(0.0, base + 0.04, 0.128), 0.058, 0.03, Vector3(0, 0.1, 1), BURACO, CorpoGeometrico.TECIDO, "Head", 8, 0.3)
	for i in 4:
		c.placa(Vector3(-0.09 + i * 0.062, base + 0.275 - 0.05 * (i % 2), 0.125 - absf(i - 1.5) * 0.012), 0.022, 0.022, Vector3(0, 0.1, 1), Vector3.UP, [Color(0.62, 0.22, 0.12), Color(0.25, 0.32, 0.12)][i % 2], "Head", CorpoGeometrico.TECIDO, Rect2(), i * 0.6)


## Metrô: ficou com a cara colada no vidro e trouxe a janela junto.
func _janela() -> void:
	_cabeca_lisa(1.1, 0.95)
	var z := 0.16
	var metal := Color(0.46, 0.48, 0.5)
	for s: float in [-1.0, 1.0]:
		c.caixa(Vector3(0.165 * s, base + 0.15, z), Vector3(0.036, 0.42, 0.04), metal, "Head", Basis.IDENTITY, CorpoGeometrico.METAL)
		c.caixa(Vector3(0, base + 0.15 + 0.2 * s, z), Vector3(0.36, 0.036, 0.04), metal, "Head", Basis.IDENTITY, CorpoGeometrico.METAL)
	c.placa(Vector3(0, base + 0.15, z - 0.008), 0.3, 0.37, Vector3.BACK, Vector3.UP, Color(0.3, 0.4, 0.42), "Head", PLASTICO)
	# O rosto achatado atrás do vidro.
	_oval(Vector3(0, base + 0.14, z - 0.003), 0.12, 0.15, Vector3.BACK, mascara, CorpoGeometrico.PELE, "Head", 9, 0.08)
	_olho(Vector3(-0.055, base + 0.2, z + 0.001), 0.032)
	_olho(Vector3(0.06, base + 0.19, z + 0.001), 0.032)
	_oval(Vector3(0.015, base + 0.07, z + 0.001), 0.062, 0.036, Vector3.BACK, BURACO, CorpoGeometrico.TECIDO, "Head", 8, 0.25)
	c.placa(Vector3(0, base + 0.145, z + 0.002), 0.045, 0.022, Vector3.BACK, Vector3.UP, pele.darkened(0.25), "Head", CorpoGeometrico.PELE)


## Glub Park: a boia derreteu em volta da cabeça e agora faz parte dela.
func _boia() -> void:
	var z := _cabeca_lisa(0.9, 1.1)
	var cores := [Color(0.86, 0.4, 0.34), Color(0.88, 0.84, 0.72)]
	for i in 10:
		var a0 := TAU * i / 10.0
		c.caixa(Vector3(sin(a0) * 0.19, base + 0.16 + cos(a0) * 0.19, 0.035), Vector3(0.14, 0.095, 0.13), cores[i % 2], "Head", Basis(Vector3.BACK, -a0), PLASTICO)
	for lado: float in [-1.0, 1.0]:
		_olho(Vector3(0.04 * lado, base + 0.2, z), 0.025, Vector3.BACK, "Head", 1.5)
	_boca(Vector3(0, base + 0.07, z), 0.034, 0.055)
	for i in 3:
		c.solido([c.anel(Vector3(-0.12 + i * 0.12, base - 0.03 + 0.02 * absf(i - 1), 0.08), 0.02, 0.02, cores[(i + 1) % 2], "Head"), c.anel(Vector3(-0.13 + i * 0.13, base - 0.15 + 0.03 * i, 0.09), 0.012, 0.012, cores[(i + 1) % 2], "Head")], 5, Vector3.BACK, {"tipo": PLASTICO})


## Usina: a máscara de gás respira sozinha, com a mangueira ligada no próprio peito.
func _mascara_que_respira() -> void:
	_cabeca_lisa(1.0, 0.95)
	var borracha := Color(0.17, 0.18, 0.17)
	c.solido([c.anel(Vector3(0, base + 0.0, 0.05), 0.085, 0.09, borracha, "Head"), c.anel(Vector3(0, base + 0.1, 0.04), 0.125, 0.115, borracha, "Head"), c.anel(Vector3(0, base + 0.24, 0.03), 0.125, 0.11, borracha, "Head"), c.anel(Vector3(0, base + 0.3, 0.02), 0.09, 0.08, borracha, "Head")], 8, Vector3.BACK, {"tipo": RESPIRA})
	for lado: float in [-1.0, 1.0]:
		var n := Vector3(0.25 * lado, 0, 1).normalized()
		var p := Vector3(0.056 * lado, base + 0.2, 0.146)
		_oval(p, 0.046, 0.046, n, Color(0.42, 0.42, 0.38), CorpoGeometrico.METAL, "Head", 9, 0.0)
		_olho(p + n * 0.006, 0.036, n, "Head", 1.0)
	c.solido([c.anel(Vector3(0, base + 0.09, 0.13), 0.045, 0.045, borracha.lightened(0.1), "Head"), c.anel(Vector3(0, base + 0.075, 0.2), 0.052, 0.052, borracha.lightened(0.1), "Head")], 8, Vector3.UP, {"tipo": RESPIRA})
	var y := c._p("spine_03").y
	var tubo := [Vector3(0, base + 0.07, 0.2), Vector3(0.03, base - 0.05, 0.25), Vector3(0.05, y + 0.06, 0.23), Vector3(0.04, y - 0.05, 0.14)]
	var aneis: Array = []
	for i in tubo.size():
		aneis.append(c.anel(tubo[i], 0.03, 0.03, borracha.lightened(0.06 if i % 2 else 0.16), "Head" if i < 2 else "spine_03", "", 0.0))
	c.solido(aneis, 6, Vector3.RIGHT, {"tipo": RESPIRA})


# --- Corredor ----------------------------------------------------------------------------------
## Corre de quatro com a barriga para cima; a cabeça girou para continuar olhando. Focinho de velocidade: tudo puxado para trás.
func _cabeca_de_corredor() -> void:
	c.solido([c.anel(Vector3(0, base - 0.03, 0.07), 0.05, 0.05, pele, "Head"), c.anel(Vector3(0, base + 0.07, 0.05), 0.09, 0.1, pele, "Head"), c.anel(Vector3(0, base + 0.19, 0.0), 0.095, 0.13, pele, "Head"), c.anel(Vector3(0, base + 0.29, -0.07), 0.07, 0.11, pele, "Head"), c.anel(Vector3(0, base + 0.34, -0.15), 0.03, 0.05, pele, "Head")], 7, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	var z := 0.128
	for lado: float in [-1.0, 1.0]:
		_olho(Vector3(0.05 * lado, base + 0.19, z - 0.012), 0.027, Vector3(0.4 * lado, 0.1, 1), "Head", 0.7)
		# Bochechas puxadas pelo vento que não existe.
		for i in 3:
			c.placa(Vector3(0.085 * lado, base + 0.06 + i * 0.028, 0.08 - i * 0.01), 0.07, 0.008, Vector3(lado, 0, 0.7), Vector3.UP, pele.darkened(0.4), "Head", CorpoGeometrico.PELE, Rect2(), 0.3 * lado)
	_boca(Vector3(0, base + 0.05, z + 0.014), 0.055, 0.032, Vector3(0, 0.05, 1), "Head", 8)
	# Número de peito costurado na pele da barriga (ele era maratonista).
	var y := c._p("spine_02").y + 0.05
	c.caixa(Vector3(0, y, 0.15), Vector3(0.2, 0.15, 0.01), Color(0.86, 0.83, 0.72), "spine_02", Basis(Vector3.BACK, 0.12), PANO)
	c.placa(Vector3(0, y, 0.158), 0.1, 0.1, Vector3.BACK, Vector3.UP, Color.WHITE, "spine_02", CorpoGeometrico.ESTAMPA, CorpoGeometrico._rect_estampa(2), 0.12)
	# Costelas marcando a pele: a barriga vai virada para cima.
	for i in 4:
		for s: float in [-1.0, 1.0]:
			c.caixa(Vector3(0.1 * s, c._p("spine_03").y - 0.02 + i * 0.035, 0.12), Vector3(0.12, 0.012, 0.02), pele.lightened(0.12), "spine_03", Basis(Vector3.BACK, 0.35 * s) * Basis(Vector3.UP, 0.5 * s), CorpoGeometrico.PELE)


# --- Cuspidor ----------------------------------------------------------------------------------
## Pescoço de mangueira: comprido, mole, e a garganta acende antes da cusparada.
func _cabeca_de_cuspidor() -> void:
	var y := c._p("neck_01").y
	var gosma := c._cor("gosma")
	var comp := 0.46 if not elite else 0.6
	var pontos := [Vector3(0, y - 0.05, -0.03), Vector3(0, y + comp * 0.25, 0.01), Vector3(0.02, y + comp * 0.55, 0.09), Vector3(0, y + comp * 0.85, 0.1), Vector3(0, y + comp, 0.07)]
	var raios := [0.075, 0.055, 0.062, 0.05, 0.05]
	var ossos := [["spine_03", "neck_01", 0.3], ["neck_01", "", 0.0], ["neck_01", "Head", 0.4], ["Head", "", 0.0], ["Head", "", 0.0]]
	var aneis: Array = []
	for i in pontos.size():
		aneis.append(c.anel(pontos[i], raios[i], raios[i], pele, ossos[i][0], ossos[i][1], ossos[i][2]))
	c.solido(aneis, 7, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	# Papo: a bolsa que acende.
	c.solido([c.anel(pontos[1] + Vector3(0, -0.02, 0.04), 0.05, 0.045, gosma.lerp(pele, 0.45), "neck_01"), c.anel(pontos[2] + Vector3(-0.01, -0.03, 0.05), 0.092, 0.08, gosma, "neck_01", "Head", 0.4), c.anel(pontos[3] + Vector3(0, -0.02, 0.035), 0.05, 0.045, gosma.lerp(pele, 0.4), "Head")], 7, Vector3.BACK, {"tipo": GARGANTA})
	for i in 4:
		var p: Vector3 = (pontos[1] as Vector3).lerp(pontos[3], i / 3.0)
		c.solido([c.anel(p + Vector3(0, 0, -0.008), 0.064, 0.064, pele.darkened(0.28), "neck_01" if i < 2 else "Head"), c.anel(p + Vector3(0, 0.014, -0.008), 0.064, 0.064, pele.darkened(0.28), "neck_01" if i < 2 else "Head")], 7, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	var giro := Basis(Vector3.RIGHT, 0.12).scaled(Vector3.ONE * k * 0.95)
	var pivo := Vector3(0, base, 0)
	c._xf = Transform3D(giro, (pontos[4] as Vector3) + Vector3(0, -0.01, 0) - giro * pivo)
	# Cabeça pequena, com a boca em bico de funil.
	c.solido([c.anel(Vector3(0, base, 0.0), 0.07, 0.07, pele, "Head"), c.anel(Vector3(0, base + 0.09, 0.0), 0.108, 0.108, pele, "Head"), c.anel(Vector3(0, base + 0.2, -0.01), 0.105, 0.11, pele, "Head"), c.anel(Vector3(0, base + 0.27, -0.02), 0.06, 0.065, pele, "Head")], 7, Vector3.BACK, {"tipo": CorpoGeometrico.PELE, "ponta_fim": 0.015})
	c.solido([c.anel(Vector3(0, base + 0.07, 0.08), 0.045, 0.045, pele.darkened(0.12), "Head"), c.anel(Vector3(0, base + 0.06, 0.15), 0.036, 0.036, pele.darkened(0.2), "Head"), c.anel(Vector3(0, base + 0.055, 0.19), 0.055, 0.055, pele.darkened(0.3), "Head")], 7, Vector3.UP, {"tipo": CorpoGeometrico.PELE})
	_oval(Vector3(0, base + 0.055, 0.193), 0.043, 0.043, Vector3(0, -0.05, 1), gosma.darkened(0.55), GARGANTA)
	for lado: float in [-1.0, 1.0]:
		_olho(Vector3(0.052 * lado, base + 0.165, 0.098), 0.031, Vector3(0.35 * lado, 0, 1), "Head", 1.0)


# --- Bombado -----------------------------------------------------------------------------------
## Pele esticada como balão, com nó no umbigo e veias de Glub. A cabeça quase sumiu.
func _cabeca_de_bombado() -> void:
	var gosma := c._cor("gosma")
	var y2 := c._p("spine_02").y
	var y3 := c._p("spine_03").y
	var topo := c._p("upperarm_l").y + 0.06
	var g := 1.12 if elite else 1.0
	c.solido([c.anel(Vector3(0, c._p("pelvis").y - 0.05, 0.02), 0.2, 0.17, pele.darkened(0.1), "pelvis"), c.anel(Vector3(0, y2 - 0.08, 0.05), 0.33 * g, 0.31 * g, pele, "spine_01", "spine_02", 0.5), c.anel(Vector3(0, y2 + 0.07, 0.06), 0.375 * g, 0.36 * g, pele.lightened(0.06), "spine_02"),
		c.anel(Vector3(0, y3 + 0.06, 0.04), 0.34 * g, 0.3 * g, pele.lightened(0.03), "spine_03"), c.anel(Vector3(0, topo, 0.0), 0.17, 0.15, pele, "spine_03"), c.anel(Vector3(0, topo + 0.05, 0.0), 0.08, 0.08, pele.darkened(0.15), "spine_03")], 10, Vector3.BACK, {"tipo": PLASTICO})
	# Nó do balão.
	c.solido([c.anel(Vector3(0, y2 - 0.02, 0.42 * g), 0.018, 0.018, pele.darkened(0.3), "spine_02"), c.anel(Vector3(0, y2 - 0.03, 0.47 * g), 0.045, 0.045, pele.darkened(0.2), "spine_02")], 6, Vector3.UP, {"tipo": PLASTICO})
	# Veias, na superfície da barriga.
	for i in 6:
		var ang := lerpf(-1.9, 1.9, i / 5.0)
		var antes := Vector3.ZERO
		for j in 4:
			var t := j / 3.0
			var yy := lerpf(y2 - 0.09, y3 + 0.1, t)
			var r := lerpf(0.335, 0.31, absf(t - 0.4)) * g * (1.03 if j in [1, 2] else 0.97)
			var aa := ang + sin(j * 2.1 + i) * 0.13
			var p := Vector3(sin(aa) * r, yy, 0.05 + cos(aa) * r * 0.94)
			if j > 0:
				c.solido([c.anel(antes, 0.011, 0.011, gosma, "spine_02"), c.anel(p, 0.007, 0.007, gosma, "spine_02")], 3, Vector3(sin(aa), 0, cos(aa)), {"tipo": GARGANTA})
			antes = p
	# O que sobrou da camisa: a gola e um pedaço nas costas.
	c.solido([c.anel(Vector3(0, topo - 0.05, 0.0), 0.225 * g, 0.2 * g, c._roupa(c._cor("camisa")), "spine_03"), c.anel(Vector3(0, topo + 0.02, 0.0), 0.15, 0.135, c._roupa(c._cor("camisa")), "spine_03")], 9, Vector3.BACK, {"tampa_ini": false, "tampa_fim": false, "tipo": PANO})
	# Cabecinha afundada, com a boca espremida num assobio.
	var giro := Basis(Vector3.RIGHT, 0.1).scaled(Vector3.ONE * 0.72 * k)
	c._xf = Transform3D(giro, Vector3(0, topo + 0.03, 0.02) - giro * Vector3(0, base, 0))
	c.solido([c.anel(Vector3(0, base, 0.0), 0.14, 0.12, pele, "Head"), c.anel(Vector3(0, base + 0.1, 0.0), 0.15, 0.13, pele, "Head"), c.anel(Vector3(0, base + 0.2, -0.01), 0.1, 0.1, pele, "Head"), c.anel(Vector3(0, base + 0.25, -0.01), 0.05, 0.05, pele, "Head")], 8, Vector3.BACK, {"tipo": PLASTICO})
	for lado: float in [-1.0, 1.0]:
		_olho(Vector3(0.055 * lado, base + 0.13, 0.122), 0.036, Vector3.BACK, "Head", 1.0)
		_oval(Vector3(0.085 * lado, base + 0.05, 0.108), 0.035, 0.032, Vector3(0.5 * lado, 0, 1), pele.lightened(0.15), PLASTICO)
	_oval(Vector3(0, base + 0.045, 0.126), 0.024, 0.028, Vector3.BACK, BURACO)


# --- Mutante -----------------------------------------------------------------------------------
## Dois corpos costurados um no outro, que não concordam em nada. O da direita usa o braço direito.
func _dois_corpos() -> void:
	_pescoco(0.95)
	_escalar_cabeca(0.3)
	var z := _cabeca_lisa(1.0, 1.0)
	_olho(Vector3(-0.045, base + 0.2, z), 0.03)
	_olho(Vector3(0.045, base + 0.2, z), 0.024)
	_boca(Vector3(0, base + 0.065, z), 0.05, 0.05)
	c._xf = Transform3D.IDENTITY
	var outra := mascara.lerp(Color(0.5, 0.62, 0.5), 0.45)
	var camisa := c._roupa(c._cor("detalhe"))
	var y2 := c._p("spine_02").y
	var ombro := c._p("upperarm_r")
	# O segundo tronco nasce na cintura do primeiro e abre para o lado.
	c.solido([c.anel(Vector3(-0.06, y2 - 0.1, -0.02), 0.13, 0.12, camisa, "spine_02"), c.anel(Vector3(-0.17, y2 + 0.05, -0.03), 0.16, 0.14, camisa, "spine_03", "clavicle_r", 0.5), c.anel(Vector3(-0.27, ombro.y - 0.05, -0.03), 0.165, 0.14, camisa, "clavicle_r"),
		c.anel(Vector3(-0.33, ombro.y + 0.06, -0.03), 0.09, 0.09, camisa.darkened(0.1), "clavicle_r"), c.anel(Vector3(-0.37, ombro.y + 0.13, -0.02), 0.045, 0.045, outra, "clavicle_r")], 7, Vector3.BACK, {"tipo": PANO, "rasgo": 0.1})
	# Um terceiro braço, curto, pendurado do lado de fora.
	c.solido([c.anel(Vector3(-0.4, ombro.y - 0.02, 0.0), 0.06, 0.06, camisa.darkened(0.12), "clavicle_r"), c.anel(Vector3(-0.5, ombro.y - 0.2, 0.05), 0.042, 0.042, outra, "clavicle_r"), c.anel(Vector3(-0.47, ombro.y - 0.42, 0.14), 0.03, 0.03, outra, "clavicle_r"), c.anel(Vector3(-0.45, ombro.y - 0.5, 0.17), 0.042, 0.02, outra, "clavicle_r")], 6, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	# Pontos grossos onde um termina e o outro começa.
	for i in 6:
		var p := Vector3(-0.02 - i * 0.022, y2 - 0.06 + i * 0.062, 0.142 - i * 0.004)
		c.caixa(p, Vector3(0.095, 0.013, 0.02), Color(0.12, 0.1, 0.1), "spine_03", Basis(Vector3.BACK, 0.5 if i % 2 else 0.1))
	# A segunda cabeça olha para outro lado, de boca fechada com zíper.
	var giro := (Basis(Vector3.BACK, 0.5) * Basis(Vector3.UP, -0.55)).scaled(Vector3.ONE * k * 0.95)
	c._xf = Transform3D(giro, Vector3(-0.39, ombro.y + 0.14, -0.02) - giro * Vector3(0, base, 0))
	var antes := pele
	pele = outra
	_cabeca_no_osso("clavicle_r")
	pele = antes


func _cabeca_no_osso(osso: String) -> void:
	c.solido([c.anel(Vector3(0, base, 0.02), 0.075, 0.075, pele, osso), c.anel(Vector3(0, base + 0.09, 0.01), 0.12, 0.115, pele, osso), c.anel(Vector3(0, base + 0.22, 0.0), 0.125, 0.12, pele, osso), c.anel(Vector3(0, base + 0.31, -0.01), 0.07, 0.07, pele, osso)], 8, Vector3.BACK, {"tipo": CorpoGeometrico.PELE, "ponta_fim": 0.012})
	_olho(Vector3(-0.045, base + 0.19, 0.112), 0.022, Vector3.BACK, osso)
	_olho(Vector3(0.045, base + 0.19, 0.112), 0.034, Vector3.BACK, osso)
	for i in 6:
		c.caixa(Vector3(-0.05 + i * 0.02, base + 0.075 + 0.006 * (i % 2), 0.112), Vector3(0.013, 0.018, 0.012), ARAME, osso, Basis.IDENTITY, CorpoGeometrico.METAL)
	c.caixa(Vector3(0.068, base + 0.05, 0.112), Vector3(0.014, 0.045, 0.01), ARAME.lightened(0.15), osso, Basis(Vector3.BACK, 0.2), CorpoGeometrico.METAL)


# --- Tanque ------------------------------------------------------------------------------------
## Sem rosto: um toco com um buraco. No peito, o que ele atravessou ou o que atravessou ele.
func _tanque() -> void:
	var y3 := c._p("spine_03").y
	var topo := c._p("upperarm_l").y + 0.08
	var giro := Basis.IDENTITY.scaled(Vector3.ONE * k)
	c._xf = Transform3D(giro, Vector3(0, topo, 0) - giro * Vector3(0, topo, 0))
	c.solido([c.anel(Vector3(0, topo - 0.1, -0.02), 0.2, 0.16, pele.darkened(0.1), "spine_03"), c.anel(Vector3(0, topo + 0.02, 0.0), 0.165, 0.15, pele, "Head", "spine_03", 0.5), c.anel(Vector3(0, topo + 0.17, 0.02), 0.15, 0.145, pele, "Head"), c.anel(Vector3(0, topo + 0.28, 0.02), 0.12, 0.12, pele, "Head"), c.anel(Vector3(0, topo + 0.32, 0.02), 0.06, 0.06, pele.darkened(0.1), "Head")], 8, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
	_oval(Vector3(0, topo + 0.15, 0.158), 0.105, 0.12, Vector3(0, 0.05, 1), pele.darkened(0.4), CorpoGeometrico.PELE, "Head", 9)
	_oval(Vector3(0, topo + 0.15, 0.163), 0.085, 0.1, Vector3(0, 0.05, 1), BURACO, CorpoGeometrico.TECIDO, "Head", 9)
	c.placa(Vector3(0.01, topo + 0.14, 0.168), 0.03, 0.03, Vector3.BACK, Vector3.UP, luz, "Head", CorpoGeometrico.OLHO)
	c._xf = Transform3D.IDENTITY
	var y := y3 - 0.02
	var ferrugem := Color(0.45, 0.24, 0.12)
	match erro:
		"maquina_de_lavar":
			var branco := Color(0.72, 0.72, 0.68)
			c.caixa(Vector3(0, y, 0.2), Vector3(0.62, 0.66, 0.3), branco, "spine_03", Basis(Vector3.BACK, 0.07), CorpoGeometrico.METAL)
			_oval(Vector3(0, y - 0.03, 0.355), 0.2, 0.2, Vector3.BACK, Color(0.4, 0.4, 0.4), CorpoGeometrico.METAL, "spine_03", 10, 0.0)
			_oval(Vector3(0, y - 0.03, 0.36), 0.155, 0.155, Vector3.BACK, c._cor("gosma").darkened(0.5), GARGANTA, "spine_03", 10, 0.0)
			c.caixa(Vector3(0, y + 0.26, 0.354), Vector3(0.54, 0.09, 0.015), Color(0.3, 0.32, 0.35), "spine_03", Basis(Vector3.BACK, 0.07))
			for i in 3:
				c.caixa(Vector3(0.12 + i * 0.06, y + 0.265, 0.366), Vector3(0.035, 0.035, 0.02), branco.darkened(0.2), "spine_03", Basis.IDENTITY, PLASTICO)
			# A mangueira dá a volta no ombro.
			_vara(Vector3(-0.28, y + 0.2, 0.1), Vector3(-0.36, y + 0.42, -0.06), 0.035, Color(0.5, 0.5, 0.48), "spine_03", PLASTICO)
			_vara(Vector3(-0.36, y + 0.42, -0.06), Vector3(-0.16, y + 0.2, -0.24), 0.035, Color(0.5, 0.5, 0.48), "spine_03", PLASTICO)
		"porta_de_carro":
			var lata := Color(0.3, 0.38, 0.4)
			var b := Basis(Vector3.BACK, -0.22)
			c.caixa(Vector3(0, y - 0.09, 0.2), Vector3(0.84, 0.46, 0.11), lata, "spine_03", b, CorpoGeometrico.METAL)
			for s: float in [-1.0, 1.0]:
				c.caixa(Vector3(0, y - 0.09, 0.2) + b * Vector3(0.36 * s, 0.38, 0), Vector3(0.05, 0.34, 0.05), lata.darkened(0.2), "spine_03", b * Basis(Vector3.BACK, 0.25 * s), CorpoGeometrico.METAL)
			c.caixa(Vector3(0, y - 0.09, 0.2) + b * Vector3(0, 0.55, 0), Vector3(0.6, 0.045, 0.05), lata.darkened(0.2), "spine_03", b, CorpoGeometrico.METAL)
			c.caixa(Vector3(0, y - 0.09, 0.262) + b * Vector3(0.26, 0.13, 0), Vector3(0.15, 0.045, 0.03), Color(0.65, 0.65, 0.62), "spine_03", b, CorpoGeometrico.METAL)
			c.caixa(Vector3(0, y - 0.09, 0.24) + b * Vector3(-0.43, 0.24, 0.02), Vector3(0.17, 0.11, 0.09), Color(0.14, 0.14, 0.15), "spine_03", b, PLASTICO)
			for i in 3:
				c.placa(Vector3(0, y - 0.09, 0.258) + b * Vector3(-0.22 + i * 0.13, -0.15 + 0.05 * (i % 2), 0), 0.15, 0.08, Vector3.BACK, Vector3.UP, ferrugem, "spine_03", CorpoGeometrico.TECIDO, Rect2(), -0.22)
		_:
			var creme := Color(0.76, 0.74, 0.6)
			var b := Basis(Vector3.BACK, 0.12)
			c.caixa(Vector3(0, y - 0.06, 0.2), Vector3(0.58, 0.88, 0.13), creme, "spine_03", b, CorpoGeometrico.METAL)
			c.caixa(Vector3(0, y - 0.06, 0.267) + b * Vector3(0, 0.17, 0), Vector3(0.57, 0.016, 0.01), creme.darkened(0.5), "spine_03", b)
			c.caixa(Vector3(0, y - 0.06, 0.285) + b * Vector3(-0.22, 0.03, 0), Vector3(0.04, 0.22, 0.035), Color(0.6, 0.6, 0.58), "spine_03", b, CorpoGeometrico.METAL)
			c.caixa(Vector3(0, y - 0.06, 0.285) + b * Vector3(-0.22, 0.29, 0), Vector3(0.04, 0.14, 0.035), Color(0.6, 0.6, 0.58), "spine_03", b, CorpoGeometrico.METAL)
			# Ímãs, um bilhete e ferrugem nos cantos.
			c.placa(Vector3(0, y - 0.06, 0.27) + b * Vector3(0.1, -0.03, 0), 0.16, 0.13, Vector3.BACK, Vector3.UP, Color(0.9, 0.86, 0.6), "spine_03", PANO, Rect2(), 0.3)
			for i in 3:
				c.caixa(Vector3(0, y - 0.06, 0.272) + b * Vector3(0.02 + i * 0.09, 0.1 + 0.18 * (i % 2), 0), Vector3(0.04, 0.04, 0.015), [Color(0.75, 0.25, 0.2), Color(0.25, 0.5, 0.65), Color(0.85, 0.7, 0.2)][i], "spine_03", b, PLASTICO)
			for s: float in [-1.0, 1.0]:
				c.placa(Vector3(0, y - 0.06, 0.269) + b * Vector3(0.22 * s, -0.38, 0), 0.13, 0.1, Vector3.BACK, Vector3.UP, ferrugem, "spine_03", CorpoGeometrico.TECIDO, Rect2(), 0.4 * s)
	# Pele que cresceu por cima da lataria.
	for i in 5:
		var s := 1.0 if i % 2 else -1.0
		c.solido([c.anel(Vector3(0.3 * s, y + 0.2 - i * 0.1, 0.1), 0.045, 0.06, pele, "spine_03"), c.anel(Vector3(0.24 * s, y + 0.18 - i * 0.1, 0.3), 0.022, 0.026, pele.darkened(0.15), "spine_03")], 5, Vector3.UP, {"tipo": CorpoGeometrico.PELE})


# --- Tronco dos comuns e segundo rosto da elite --------------------------------------------------
## Erros que moram no tronco.
func no_tronco() -> void:
	var y := c._p("spine_03").y
	match erro:
		"mandibula_no_peito":
			_boca(Vector3(0, y - 0.03, 0.158), 0.125, 0.1, Vector3.BACK, "spine_03", 9)
			c.solido([c.anel(Vector3(0, y - 0.19, 0.1), 0.1, 0.045, pele, "spine_02"), c.anel(Vector3(0, y - 0.13, 0.13), 0.135, 0.055, pele, "spine_03", "spine_02", 0.5)], 7, Vector3.BACK, {"tipo": CorpoGeometrico.PELE})
		"brasa":
			# Oco por dentro, com a brasa ainda acesa.
			_oval(Vector3(0.01, y - 0.05, 0.156), 0.11, 0.15, Vector3.BACK, Color(0.09, 0.07, 0.07), CorpoGeometrico.TECIDO, "spine_03", 9, 0.25)
			_oval(Vector3(0.01, y - 0.07, 0.161), 0.082, 0.11, Vector3.BACK, Color(1.0, 0.4, 0.07), BRASA, "spine_03", 9, 0.3)
			for i in 3:
				c.caixa(Vector3(0, y - 0.13 + i * 0.07, 0.166), Vector3(0.21, 0.016, 0.014), Color(0.13, 0.11, 0.1), "spine_03", Basis(Vector3.BACK, 0.15 - i * 0.14), MADEIRA)
		"cabide", "boneco_de_pano":
			for i in 5:
				var ang := lerpf(-1.4, 1.4, i / 4.0)
				c.espinho(Vector3(sin(ang) * 0.13, c._p("pelvis").y - 0.03, cos(ang) * 0.1), Vector3(sin(ang) * 0.6, -1, cos(ang) * 0.6), 0.014, 0.13, Color(0.7, 0.58, 0.3), "pelvis", MADEIRA)


## Elite: outro rosto, onde não devia, sempre acordado.
func _segundo_rosto() -> void:
	var tipo: String = c.a["bizarro"]["tipo"]
	var y := c._p("spine_03").y - 0.02
	var z := 0.176
	var osso := "spine_03"
	match tipo:
		"explosivo":
			y = c._p("spine_02").y + 0.12
			z = 0.455
		"tanque":
			y = c._p("spine_01").y - 0.02
			z = 0.19
			osso = "spine_01"
		"corredor":
			y = c._p("spine_01").y - 0.02
			osso = "spine_01"
	if erro in ["mandibula_no_peito", "brasa"]:
		y -= 0.24
		osso = "spine_01"
	_oval(Vector3(0, y, z), 0.13, 0.16, Vector3.BACK, mascara.lightened(0.08), CorpoGeometrico.PELE, osso, 9, 0.06)
	_olho(Vector3(-0.05, y + 0.05, z + 0.005), 0.032, Vector3.BACK, osso)
	_olho(Vector3(0.05, y + 0.04, z + 0.005), 0.026, Vector3.BACK, osso)
	_boca(Vector3(0, y - 0.07, z + 0.004), 0.045, 0.05, Vector3.BACK, osso, 5)
