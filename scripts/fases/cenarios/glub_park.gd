extends ConstrutorDeLugar
## Fase 4 — Glub Park: o parque aquático da Glub Cola, fechado desde o recall. Um mapa redondo,
## em volta do rio lento (seco), em que uma zona desemboca na outra:
##  - Entrada (sul, o skatista começa aqui): catracas, bilheteria, fila em zigue-zague e a boca do mascote.
##  - Piscinas secas (oeste): quatro bowls de formas diferentes ligados por canaletas.
##  - Rio lento: canal em anel com as bordas grindáveis e boias que empurram.
##  - Palco (centro, dentro do rio): a arena do chefe.
##  - Piscina de ondas (norte): fundo inclinado; dela sai a ONDA VERDE, que entra até o palco.
##  - Torre dos tobogãs (nordeste): rampa em caracol e quatro tobogãs; o mais alto é a Goela do Glubão.
##  - Praça de alimentação (leste): quiosques de telhado de palha andável.
##  - Parquinho (sudeste): balde gigante e cogumelos trampolim.

const AZUL := Color(0.5, 0.72, 0.76)
const AZUL_ESCURO := Color(0.36, 0.56, 0.62)
const AMARELO := Color(0.93, 0.74, 0.32)
const CORAL := Color(0.92, 0.5, 0.4)
const CREME := Color(0.92, 0.89, 0.79)
const PALHA := Color(0.74, 0.6, 0.34)

const RIO := Rect2(-33, -26, 66, 66)
const RAIO_DO_RIO := 14.0
const LARGURA_DO_RIO := 7.0
const ONDAS := Rect2(-24, -66, 48, 30)
const FUNDO_DAS_ONDAS := 2.6
const TORRE := Vector3(60, 0, -44)
const DEGRAU_DA_TORRE := 2.6

var onda: OndaVerde
var goela: GoelaDoGlubao
var _buracos: Array[Rect2] = []
var _caminho_do_rio: TrilhoCurvo


func _construir() -> void:
	recheio = RecheioDoGlubPark.new(self)
	paleta.merge({
		"nome": "GLUB PARK",
		"concreto": Color(0.76, 0.78, 0.74), "asfalto": Color(0.32, 0.36, 0.37), "calcada": Color(0.8, 0.79, 0.72),
		"muro": Color(0.46, 0.68, 0.72), "fundo": Color(0.1, 0.18, 0.2), "luz": Color(1.0, 0.86, 0.6),
		"destaques": [AMARELO, CORAL, AZUL, VERDE_GLUB], "destruicao": 0.1, "janelas": 0.1, "perigo": "toxico",
	}, true)
	mundo = {"sobrevivente": 1, "guarda_sol": 6, "quiosque": 3, "boia": 3, "sorvete": 2, "refri": 2, "cofre": 2, "sucateiro": 1}
	iniciar_lugar(Vector2(85, 70), Vector3(0, 0.4, 62), PI)
	fundo_do_lugar(34, Vector2(8, 26))
	cercar(5.0, _cor("muro"), MAT_AZULEJO)
	_buracos = buracos_do_canal(RIO, RAIO_DO_RIO, LARGURA_DO_RIO)
	_buracos.append(ONDAS)
	_piscinas_secas()
	chao_com_buracos(limites, _buracos, 0.0, Color(0.86, 0.81, 0.7), Color(0.74, 0.74, 0.67), 5.0, MAT_CONCRETO)
	_rio_lento()
	_piscina_de_ondas()
	_palco()
	_entrada()
	_torre()
	_praca()
	_parquinho()
	_enfeites()
	ponto_arena = Vector3(0, 0, 10)
	fechar_lugar()


func _exit_tree() -> void:
	if is_instance_valid(_caminho_do_rio):
		_caminho_do_rio.free()


func _pode_fincar(p: Vector3) -> bool:
	var ponto := Vector2(p.x, p.z)
	for b in _buracos:
		if b.grow(0.6).has_point(ponto):
			return false
	return not Rect2(TORRE.x - 9.5, TORRE.z - 9.5, 19, 19).has_point(ponto)


# --- Piscinas secas (oeste) ------------------------------------------------------------------------
func _piscinas_secas() -> void:
	var rim := func(a: float) -> float: return 1.0 - 0.3 * exp(-pow(angle_difference(a, 0.0) / 0.6, 2.0))
	var redondo := func(_a: float) -> float: return 1.0
	var gota := func(a: float) -> float: return 0.74 + 0.26 * pow(maxf(cos(a), 0.0), 3.0)
	var raia := func(a: float) -> float: return pow(pow(absf(cos(a)), 5.0) + pow(absf(sin(a)), 5.0), -0.2)
	var fundo := AZUL_ESCURO
	var h := 0.8
	# Centro, meia, fundura, forma, bocas (na borda do retângulo, a partir do centro).
	var lista := [
		[Vector3(-60, 0, -48), Vector2(17, 10), 1.8, raia, [{"de": Vector2(-10, 10), "ate": Vector2(-6, 10), "h": h}]],
		[Vector3(-68, 0, -18), Vector2(10, 10), 2.8, redondo, [{"de": Vector2(-2, -10), "ate": Vector2(2, -10), "h": h}, {"de": Vector2(0, 10), "ate": Vector2(4, 10), "h": h}]],
		[Vector3(-58, 0, 14), Vector2(14, 10), 2.2, rim, [{"de": Vector2(-10, -10), "ate": Vector2(-6, -10), "h": h}, {"de": Vector2(-4, 10), "ate": Vector2(0, 10), "h": h}]],
		[Vector3(-64, 0, 44), Vector2(13, 9), 2.0, gota, [{"de": Vector2(2, -9), "ate": Vector2(6, -9), "h": h}]],
	]
	for p: Array in lista:
		_buracos.append(area_do_bowl(p[0], p[1]))
		piscina(p[0], p[1], p[2], p[3], p[4], AZUL, fundo, CREME)
		luz((p[0] as Vector3) + Vector3(0, 0.6, 0), Color(0.55, 0.95, 0.85), 11.0, 1.1)
	for area: Rect2 in [Rect2(-70, -38, 4, 10), Rect2(-68, -8, 4, 12), Rect2(-62, 24, 4, 11)]:
		_buracos.append(area)
		canaleta(area, h, AZUL, CREME)
	# Raias pintadas, blocos de partida e o mato no ralo.
	for i in 5:
		var z := -53.0 + i * 2.5
		malha.caixa(Vector3(-60, -1.79, z), Vector3(20, 0.02, 0.22), Color(0.16, 0.24, 0.3))
		bloco(Vector3(-42.0, 0.35, z), Vector3(0.9, 0.7, 0.9), CORAL if i % 2 == 0 else AMARELO, 0.0, CREME)
	for c: Vector3 in [Vector3(-68, -2.8, -18), Vector3(-58, -2.2, 14), Vector3(-64, -2.0, 44)]:
		_ralo_com_mato(c + Vector3(1.6, 0, 1.2))
	gap(Vector3(-68, 0, -18), Vector3(20, 7, 20), 0.0, "MERGULHO SEM ÁGUA", 1000)
	gap(Vector3(-60, 0, -48), Vector3(34, 6, 20), 0.0, "CEM METROS RASOS", 1100)
	gap(Vector3(-58, 0, 14), Vector3(28, 6, 20), 90.0, "PULO DO RIM", 900)
	var jato := Lancador.new()
	jato.tipo = Lancador.Tipo.RALO
	ponto_do_mundo(jato, Vector3(-68, -2.78, -18))
	placa(Vector3(-82, 3.2, -18), 90.0, "PROIBIDO CORRER", CREME, Color(0.7, 0.16, 0.12), 9.0)
	placa(Vector3(-82, 3.2, 14), 90.0, "PROIBIDO BOMBINHA", CREME, Color(0.7, 0.16, 0.12), 9.0)
	for z: float in [-30.0, 0.0, 30.0]:
		_muros.append([Vector3(-83.6, 0, z), 90.0])
	_caixas.append(Vector3(-78, 0, -32))
	_caixas.append(Vector3(-76, 0, 24))
	_caixas.append(Vector3(-46, 0, -20))
	for p: Vector3 in [Vector3(-80, 0, -4), Vector3(-48, 0, -32), Vector3(-42, 0, 30), Vector3(-80, 0, 30), Vector3(-42, 0, -8)]:
		vaga(p, 90.0)
	vaga_de_trecho(Vector3(-40, 0, 28), Vector3(0, 0, -1))


func _ralo_com_mato(p: Vector3) -> void:
	malha.cilindro(p, 0.5, 0.03, 8, Color(0.2, 0.22, 0.24))
	for i in 7:
		var d := Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))
		malha.viga(p + d, p + d * 1.4 + Vector3(0, rng.randf_range(0.35, 0.8), 0), Vector2(0.05, 0.05), Color(0.34, 0.5, 0.2))


# --- Rio lento ------------------------------------------------------------------------------------------
func _rio_lento() -> void:
	var meio := canal_em_anel(RIO, RAIO_DO_RIO, LARGURA_DO_RIO, 1.1, 1.35, AZUL, AZUL_ESCURO, CREME)
	_caminho_do_rio = TrilhoCurvo.caminho(meio)
	for i in 7:
		var boia := BoiaDoRio.new()
		boia.trilha = _caminho_do_rio
		boia.t = i / 7.0
		_objetos.add_child(boia)
	# Setas da correnteza no fundo e gaps por cima do canal.
	for i in 16:
		var t := i / 16.0
		var p := _caminho_do_rio.ponto_em(t) + Vector3(0, 0.02, 0)
		var d := _caminho_do_rio.direcao_em(t)
		var lado := Vector3.UP.cross(d)
		for s: float in [-1.0, 1.0]:
			malha.viga(p + d * 0.9 + Vector3(0, 0.01 * s, 0), p - d * 0.3 + lado * s * 0.9 + Vector3(0, 0.01 * s, 0), Vector2(0.2, 0.03), CREME)
	gap(Vector3(0, 0, 36.5), Vector3(14, 5, 7.4), 0.0, "ATRAVESSOU O RIO", 700)
	gap(Vector3(-29.5, 0, 6), Vector3(14, 5, 7.4), 90.0, "PULO DA BOIA", 700)
	gap(Vector3(29.5, 0, 6), Vector3(14, 5, 7.4), 90.0, "RIO QUE NADA", 700)
	for r: Array in [[Vector3(-6, 0, 46), 180.0], [Vector3(38.6, 0, 16), 270.0], [Vector3(-22.4, 0, 20), 270.0], [Vector3(22.4, 0, -2), 90.0]]:
		rampa(r[0], r[1], 3.0, 2.4, 0.75, CORAL, AMARELO)


# --- Piscina de ondas (norte) -----------------------------------------------------------------------------
func _piscina_de_ondas() -> void:
	var a := ONDAS.position
	var b := ONDAS.end
	var f := -FUNDO_DAS_ONDAS
	var anterior := _mat(MAT_AZULEJO)
	var faixas := 6
	for i in faixas:
		var t0 := float(i) / faixas
		var t1 := float(i + 1) / faixas
		var z0 := lerpf(a.y, b.y, t0)
		var z1 := lerpf(a.y, b.y, t1)
		malha.quad(Vector3(a.x, lerpf(f, 0.0, t0), z0), Vector3(b.x, lerpf(f, 0.0, t0), z0), Vector3(b.x, lerpf(f, 0.0, t1), z1), Vector3(a.x, lerpf(f, 0.0, t1), z1),
			AZUL if i % 2 == 0 else AZUL_ESCURO, Vector3.UP)
	for x: float in [a.x, b.x]:
		# Em faixas retas: um triângulo só daria normal zerada (parede preta).
		for i in faixas:
			var t0 := float(i) / faixas
			var t1 := (i + 0.98) / faixas
			malha.quad(Vector3(x, lerpf(f, 0.0, t0), lerpf(a.y, b.y, t0)), Vector3(x, lerpf(f, 0.0, t1), lerpf(a.y, b.y, t1)),
				Vector3(x, 0, lerpf(a.y, b.y, t1)), Vector3(x, 0, lerpf(a.y, b.y, t0)), CREME.darkened(0.1 + 0.05 * (i % 2)), Vector3(-signf(x), 0, 0))
		colisao_caixa(Vector3(x + signf(x) * 0.5, -1.5, ONDAS.get_center().y), Vector3(1.0, 3.0, ONDAS.size.y))
		malha.viga(Vector3(x, 0.03, a.y), Vector3(x, 0.03, b.y), Vector2(0.14, 0.14), CREME)
		trilho(Vector3(x, 0.1, a.y + 1.0), Vector3(x, 0.1, b.y - 1.0), "Borda das ondas")
	malha.material = anterior
	colisao_convexa(PackedVector3Array([Vector3(a.x, f, a.y), Vector3(b.x, f, a.y), Vector3(b.x, 0, b.y), Vector3(a.x, 0, b.y),
		Vector3(a.x, f - 1, a.y), Vector3(b.x, f - 1, a.y), Vector3(b.x, -1, b.y), Vector3(a.x, -1, b.y)]))
	# Casa de máquinas no fundo, com as bocas de onde sai a onda.
	bloco(Vector3(0, 1.2, -68), Vector3(50, 7.6, 4), AZUL_ESCURO, 0.0, CREME, true, MAT_AZULEJO)
	for i in 6:
		var x := -20.0 + i * 8.0
		malha.caixa(Vector3(x, -1.2, -65.98), Vector3(5.6, 1.8, 0.06), Color(0.05, 0.09, 0.09))
		_malha_brilho(VERDE_GLUB, 1.4).caixa(Vector3(x, -2.0, -65.94), Vector3(5.2, 0.12, 0.04), Color.WHITE)
	placa(Vector3(0, 2.9, -65.9), 0.0, "PISCINA DE ONDAS", CREME, Color(0.12, 0.4, 0.44), 16.0, false, 1.4)
	# O Glub parado no fundo.
	var poca := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(ONDAS.size.x, 15.0)
	poca.mesh = plano
	poca.material_override = Materiais.liquido_toxico()
	poca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_objetos.add_child(poca)
	poca.position = Vector3(0, -1.3, a.y + 7.5)
	luz(Vector3(0, 0.4, -58), VERDE_GLUB, 18.0, 1.6)
	onda = OndaVerde.new()
	onda.name = "OndaVerde"
	onda.piscina = 29.0
	onda.comprimento = 61.0
	onda.fundo = FUNDO_DAS_ONDAS
	onda.meia_largura = 22.0
	onda.position = Vector3(0, 0, -65)
	_objetos.add_child(onda)
	for p: Vector3 in [Vector3(-26, 0, 28), Vector3(26, 0, 28), Vector3(-24, 0, 59), Vector3(24, 0, 59)]:
		onda.adicionar_luz(p)
	_cadeira_do_salva_vidas(Vector3(-28.5, 0, -50), 90.0)
	_cadeira_do_salva_vidas(Vector3(28.5, 0, -50), -90.0)
	for x: float in [-28.5, 28.5]:
		for z: float in [-60.0, -42.0]:
			_espreguicadeira(Vector3(x, 0, z), 90.0)
	_caixas.append(Vector3(-30, 0, -62))
	gap(Vector3(0, -1.2, -58), Vector3(48, 6, 14), 90.0, "MARÉ BAIXA", 1000)
	vaga(Vector3(-32, 0, -44), 90.0)
	vaga(Vector3(31, 0, -62), 270.0)
	vaga(Vector3(-32, 0, -34), 90.0)


# --- Palco (centro) ------------------------------------------------------------------------------------------
func _palco() -> void:
	var c := Vector3(0, 0, -13)
	palco(c, 0.0, "GLUB FEST", "BEBE E PULA")
	for x: float in [-10.5, 10.5]:
		for i in 3:
			bloco(Vector3(x, 0.8 + i * 1.5, -13), Vector3(2.2, 1.5, 1.8), Color(0.12, 0.12, 0.14), 0.0, Color(0.2, 0.2, 0.22), i == 0, MAT_LISO)
			malha.cilindro(Vector3(x, 0.8 + i * 1.5, -12.08), 0.55, 0.06, 9, Color(0.3, 0.3, 0.33), Vector3(90, 0, 0))
		colisao_caixa(Vector3(x, 3.0, -13), Vector3(2.2, 3.0, 1.8))
		# Cabos soltos pelo chão.
		malha.viga(Vector3(x, 0.04, -11.8), Vector3(x * 0.55, 0.04, -6), Vector2(0.07, 0.05), Color(0.08, 0.08, 0.09))
		malha.viga(Vector3(x * 0.55, 0.04, -6), Vector3(x * 0.8, 0.04, 0), Vector2(0.07, 0.05), Color(0.08, 0.08, 0.09))
	# Varais de luz de festa entre quatro postes (ainda acesos).
	var postes := [Vector3(-22, 0, -8), Vector3(22, 0, -8), Vector3(22, 0, 28), Vector3(-22, 0, 28)]
	var cores := [Color(1.0, 0.8, 0.3), Color(1.0, 0.45, 0.35), Color(0.4, 0.95, 1.0), Color(0.5, 1.0, 0.35)]
	for i in 4:
		var p: Vector3 = postes[i]
		malha.cilindro(p, 0.12, 5.4, 6, CREME)
		colisao_caixa(p + Vector3(0, 1.5, 0), Vector3(0.3, 3, 0.3))
		var destino: Vector3 = postes[(i + 1) % 4]
		for k in 12:
			var t := (k + 0.5) / 12.0
			var ponto := p.lerp(destino, t) + Vector3(0, 5.3 - sin(t * PI) * 1.4, 0)
			_malha_brilho(cores[k % 4], 2.4).caixa(ponto, Vector3(0.22, 0.28, 0.22), Color.WHITE)
		malha.viga(p + Vector3(0, 5.35, 0), p.lerp(destino, 0.5) + Vector3(0, 4.0, 0), Vector2(0.03, 0.03), Color(0.1, 0.1, 0.1))
		malha.viga(p.lerp(destino, 0.5) + Vector3(0, 4.0, 0), destino + Vector3(0, 5.35, 0), Vector2(0.03, 0.03), Color(0.1, 0.1, 0.1))
		luz(p.lerp(Vector3(0, 0, 10), 0.35) + Vector3(0, 4.4, 0), cores[i], 14.0, 1.3)
	ledge(Vector3(-20, 0, 4), Vector3(-20, 0, 18), 0.45, 0.9, AMARELO)
	ledge(Vector3(20, 0, 4), Vector3(20, 0, 18), 0.45, 0.9, CORAL)
	corrimao(Vector3(-9, 0, 28), Vector3(9, 0, 28), 0.5)
	gap(Vector3(0, 1.4, -13), Vector3(18, 6, 7), 0.0, "MOSH NO PALCO", 900)
	_caixas.append(Vector3(0, 1.4, -14))
	_caixas.append(Vector3(18, 0, 26))
	vaga(Vector3(-18, 0, -12), 0.0)
	vaga(Vector3(18, 0, -14), 0.0)
	vaga(Vector3(-15, 0, 28.5), 180.0)


# --- Entrada (sul) --------------------------------------------------------------------------------------------
func _entrada() -> void:
	# Portal: a cabeça do mascote com a boca aberta (passa por dentro).
	var o := Vector3(0, 0, 51)
	var verde := Color(0.36, 0.82, 0.28)
	for lado: float in [-1.0, 1.0]:
		bloco(o + Vector3(lado * 6.4, 2.4, 0), Vector3(3.14, 4.8, 2.54), verde, 0.0, verde.lightened(0.1), true, MAT_REBOCO)
	bloco(o + Vector3(0, 6.0, 0), Vector3(16.0, 2.4, 2.6), verde, 0.0, verde.lightened(0.1), true, MAT_REBOCO)
	# Cabeça redonda de gota, com o topete.
	malha.esfera(o + Vector3(0, 7.4, -0.4), Vector3(8.0, 4.2, 2.6), verde.lightened(0.05), 12, 6)
	malha.cilindro(o + Vector3(0, 10.8, -0.4), 1.9, 3.0, 8, verde.lightened(0.1), Vector3(0, 0, -12), 0.1)
	for i in 7:
		malha.caixa(o + Vector3(-4.2 + i * 1.4, 4.55, 1.2), Vector3(1.1, 0.7, 0.3), CREME)
	for lado: float in [-1.0, 1.0]:
		malha.cilindro(o + Vector3(lado * 3.1, 7.6, 1.9), 1.9, 0.5, 10, Color(0.06, 0.06, 0.08), Vector3(90, 0, 0))
	malha.caixa(o + Vector3(0, 7.9, 2.15), Vector3(2.2, 0.4, 0.4), Color(0.06, 0.06, 0.08))
	malha.caixa(o + Vector3(-3.4, 8.2, 2.44), Vector3(1.6, 0.3, 0.06), Color(0.4, 0.5, 0.55), Vector3(0, 0, 14))
	malha.caixa(o + Vector3(2.8, 8.2, 2.44), Vector3(1.6, 0.3, 0.06), Color(0.4, 0.5, 0.55), Vector3(0, 0, 14))
	# Rachadura e remendo do mascote.
	malha.viga(o + Vector3(5.2, 7.6, 2.2), o + Vector3(6.6, 5.4, 1.5), Vector2(0.12, 0.08), Color(0.12, 0.25, 0.1))
	neon(o + Vector3(0, 13.2, 1.2), 0.0, "GLUB PARK", VERDE_GLUB, 0.05)
	placa(o + Vector3(0, 5.55, -1.5), 180.0, "JÁ VAI TARDE!", CREME, Color(0.12, 0.4, 0.2), 10.0)
	# Catracas e bilheteria.
	for i in 4:
		var x := -4.2 + i * 2.8
		bloco(Vector3(x, 0.55, 56.5), Vector3(0.5, 1.1, 1.6), AMARELO, 0.0, CREME, true, MAT_CHAPA)
		malha.viga(Vector3(x + 0.25, 0.85, 56.5), Vector3(x + 1.2, 0.7, 56.7), Vector2(0.07, 0.07), COR_METAL)
	trilho(Vector3(-4.2, 1.15, 55.7), Vector3(-4.2, 1.15, 57.3), "Catraca")
	bloco(Vector3(15, 1.6, 58), Vector3(7, 3.2, 4), CORAL, 0.0, CREME, true, MAT_REBOCO)
	malha.caixa(Vector3(15, 1.9, 55.96), Vector3(5.0, 1.1, 0.06), Color(0.12, 0.2, 0.22))
	placa(Vector3(15, 3.9, 56.0), 180.0, "INGRESSO: 3 TAMPINHAS", CREME, Color(0.7, 0.16, 0.12), 7.0)
	malha.caixa(Vector3(15, 3.35, 58), Vector3(7.8, 0.25, 4.8), AMARELO)
	trilho(Vector3(11.2, 3.5, 55.7), Vector3(18.8, 3.5, 55.7), "Telhado da bilheteria")
	# Fila em zigue-zague.
	for i in 4:
		var z := 48.0 + i * 3.4
		var desvio := 3.0 if i % 2 == 0 else 0.0
		corrimao(Vector3(-27 + desvio, 0, z), Vector3(-12 + desvio, 0, z), 0.85)
	placa(Vector3(-20, 3.6, 69.4), 180.0, "FILA: 3 HORAS (OU PRA SEMPRE)", CREME, Color(0.12, 0.4, 0.44), 14.0)
	grafite(Vector3(30, 2.4, 69.4), 180.0, "BEBE E NADA", 150, VERDE_GLUB.darkened(0.2))
	_muros.append([Vector3(-44, 0, 68.4), 180.0])
	gap(Vector3(0, 0, 51), Vector3(9, 4.4, 4), 0.0, "ENGOLIDO", 600)
	caminhao_glub(Vector3(40, 0, 60), 90.0)
	engradados(Vector3(31, 0, 62), 20.0, 3, 3)
	_caixas.append(Vector3(-30, 0, 62))
	for p: Vector3 in [Vector3(24, 0, 48), Vector3(-34, 0, 54), Vector3(8, 0, 46), Vector3(-6, 0, 66)]:
		vaga(p, 180.0)
	vaga_de_trecho(Vector3(-46, 0, 60), Vector3.RIGHT)


# --- Torre dos tobogãs (nordeste) ------------------------------------------------------------------------------
func _torre() -> void:
	var t := TORRE
	var d := DEGRAU_DA_TORRE
	var topo := d * 4.0
	bloco(t + Vector3(0, topo * 0.5, 0), Vector3(10, topo, 10), AZUL, 0.0, CREME, true, MAT_AZULEJO)
	# Caracol: quatro lances em volta do miolo e os patamares nos cantos.
	var cantos := [Vector3(-6.7, 0, 6.7), Vector3(6.7, 0, 6.7), Vector3(6.7, 0, -6.7), Vector3(-6.7, 0, -6.7)]
	for i in 4:
		var de: Vector3 = cantos[i]
		var ate: Vector3 = cantos[(i + 1) % 4]
		var rumo := (ate - de).normalized()
		var base := t + de + rumo * 1.7 + Vector3(0, d * i, 0)
		var fim := t + ate - rumo * 1.7 + Vector3(0, d * (i + 1), 0)
		var giro := rad_to_deg(atan2(rumo.x, rumo.z))
		if i > 0:
			bloco(t + (de + ate) * 0.5 + Vector3(0, d * i * 0.5, 0), Vector3(3.4, d * i, 10.0), AZUL_ESCURO, giro, CREME, true, MAT_AZULEJO)
		rampa_entre(base, fim, 3.4, CREME, MAT_CONCRETO)
		for k in 9:
			malha.caixa(base.lerp(fim, (k + 0.5) / 9.0) + Vector3(0, 0.03, 0), Vector3(3.2, 0.04, 0.12), CORAL if k % 2 == 0 else AMARELO, Vector3(0, giro, 0))
		var fora := rumo.cross(Vector3.UP) * 1.62
		if fora.dot(de + ate) < 0.0:
			fora = -fora
		guarda_corpo(base + fora, fim + fora, 0.95, CREME)
		if i < 3:
			var alto := d * (i + 1)
			bloco(t + ate + Vector3(0, alto * 0.5, 0), Vector3(3.4, alto, 3.4), AZUL_ESCURO, 0.0, CREME, true, MAT_AZULEJO)
	# Convés do topo: cobre o primeiro lance e emenda com o fim do quarto.
	bloco(t + Vector3(-1.7, topo - 0.2, 6.7), Vector3(13.4, 0.4, 3.4), CREME, 0.0, CREME, true, MAT_CONCRETO)
	guarda_corpo(t + Vector3(-8.2, topo, 8.2), t + Vector3(4.8, topo, 8.2), 0.95, CREME)
	guarda_corpo(t + Vector3(4.85, topo, -4.8), t + Vector3(4.85, topo, 8.2), 0.95, CREME)
	# Boca da Goela: rampa curta e a plataforma mais alta.
	rampa_entre(t + Vector3(3.6, topo, 3.0), t + Vector3(-2.0, topo + 1.9, 3.0), 3.4, CORAL, MAT_CALCADA)
	bloco(t + Vector3(-3.4, topo + 0.95, 0), Vector3(3.0, 1.9, 9.6), CORAL, 0.0, CREME, true, MAT_AZULEJO)
	_boca_do_glubao(t + Vector3(-4.9, topo + 1.9, -1.0))
	# Os quatro tobogãs.
	toboga(descida_suave(PackedVector2Array([Vector2(51.7, -50.7), Vector2(46.5, -51), Vector2(42, -46), Vector2(41.5, -34), Vector2(43, -22), Vector2(43, -13)]), d * 3.0, 0.06),
		3.4, AMARELO, CREME, "", 0.0)
	toboga(descida_suave(PackedVector2Array([Vector2(68.3, -50.7), Vector2(73, -51.5), Vector2(79, -54.5), Vector2(80.5, -60.5), Vector2(75.5, -65.5), Vector2(70, -61.5),
		Vector2(71.5, -55.5), Vector2(77, -49.5), Vector2(79, -42)]), d * 2.0, 0.25), 2.4, CORAL, AMARELO, "Tobogã Coral", 1.0)
	toboga(descida_suave(PackedVector2Array([Vector2(68.3, -37.3), Vector2(74, -36.5), Vector2(80, -31.5), Vector2(79.5, -24), Vector2(73, -20), Vector2(66, -22), Vector2(60, -27)]),
		d, 0.25), 2.4, AZUL, CORAL, "Tobogã Azul", 1.0)
	var descida := PackedVector2Array([Vector2(55.4, -45), Vector2(49, -45), Vector2(41.5, -41.5), Vector2(37.5, -34), Vector2(37.2, -22), Vector2(37.4, -8)])
	# Uma volta inteira em espiral no meio do caminho.
	for i in 9:
		var a := PI - TAU * i / 8.0
		descida.append(Vector2(44, 4) + Vector2(cos(a) * 6.6, sin(a) * 6.6))
	descida.append_array(PackedVector2Array([Vector2(37.6, 12), Vector2(38.6, 24), Vector2(42.5, 34), Vector2(42, 44), Vector2(38.5, 52)]))
	var borda := toboga(descida_suave(descida, topo + 1.95, 0.25), 2.8, Color(0.36, 0.82, 0.28), Color(0.85, 0.95, 0.6), "Goela do Glubão", 1.0)
	goela = GoelaDoGlubao.new()
	goela.name = "GoelaDoGlubao"
	goela.trilhos = [borda]
	_objetos.add_child(goela)
	placa(t + Vector3(0, topo * 0.62, 5.06), 0.0, "TOBOGÃS", CREME, Color(0.7, 0.16, 0.12), 8.0, false, 1.4)
	placa(Vector3(47, 2.6, -57), 0.0, "GOELA DO GLUBÃO: DESÇA INTEIRO", Color(0.12, 0.35, 0.14), VERDE_GLUB, 11.0, true)
	luz(t + Vector3(0, topo + 5, 0), VERDE_GLUB, 20.0, 1.6)
	luz(t + Vector3(0, 3, 12), Color(1.0, 0.8, 0.5), 15.0, 1.2)
	_caixas.append(t + Vector3(2.0, topo, -2.5))
	_caixas.append(Vector3(72, 0, -30))
	_muros.append([Vector3(83.6, 0, -14), 270.0])
	gap(Vector3(60, topo, -34.5), Vector3(20, 12, 4), 180.0, "SALTO DO DESESPERO", 1500)
	for p: Vector3 in [Vector3(54, 0, -62), Vector3(50, 0, -30), Vector3(68, 0, -14)]:
		vaga(p, 0.0)


## A cabeça do Glubão na largada: a calha sai de dentro da boca.
func _boca_do_glubao(p: Vector3) -> void:
	var verde := Color(0.4, 0.9, 0.3)
	var m := malha
	for lado: float in [-1.0, 1.0]:
		m.caixa(p + Vector3(0.6, 1.6, lado * 2.2), Vector3(1.8, 3.2, 1.0), verde)
	m.caixa(p + Vector3(0.6, 3.7, 0), Vector3(1.86, 1.2, 5.46), verde)
	m.esfera(p + Vector3(0.6, 4.4, 0), Vector3(1.3, 1.9, 3.0), verde.lightened(0.06), 9, 5)
	m.cilindro(p + Vector3(0.6, 5.9, 0), 0.9, 1.5, 7, verde.lightened(0.12), Vector3.ZERO, 0.1)
	for i in 4:
		m.caixa(p + Vector3(-0.35, 2.95, -1.2 + i * 0.8), Vector3(0.16, 0.42, 0.62), CREME)
	m.caixa(p + Vector3(-0.6, 4.5, 0), Vector3(0.4, 0.9, 4.2), Color(0.06, 0.06, 0.08))
	m.caixa(p + Vector3(-0.82, 4.65, 0.9), Vector3(0.04, 0.16, 1.0), Color(0.5, 0.6, 0.65), Vector3(14, 0, 0))


# --- Praça de alimentação (leste) ---------------------------------------------------------------------------------
func _praca() -> void:
	var nomes := ["PASTEL MOLHADO", "GLUB DOG", "MILHO VERDE GLUB", "AÇAÍ (ERA)"]
	var pontos := [Vector3(60, 0, 0), Vector3(75, 0, 0), Vector3(60, 0, 17), Vector3(75, 0, 17)]
	for i in 4:
		_quiosque(pontos[i], nomes[i], [CORAL, AMARELO, AZUL, CORAL][i])
	# Pranchas ligando os telhados e a rampa que sobe.
	for par: Array in [[pontos[0], pontos[1]], [pontos[2], pontos[3]]]:
		var a: Vector3 = par[0] + Vector3(3.6, 3.0, 0)
		var b: Vector3 = par[1] + Vector3(-3.6, 3.0, 0)
		bloco((a + b) * 0.5 - Vector3(0, 0.1, 0), Vector3(a.distance_to(b), 0.2, 1.6), COR_MADEIRA, 0.0, COR_MADEIRA.lightened(0.15), true, MAT_MADEIRA)
		for lado: float in [-0.8, 0.8]:
			trilho(a + Vector3(0, 0.05, lado), b + Vector3(0, 0.05, lado), "Prancha")
	rampa_entre(Vector3(75, 0, 32), Vector3(75, 3.0, 20.4), 3.2, COR_MADEIRA, MAT_MADEIRA)
	rampa_entre(Vector3(60, 0, -14), Vector3(60, 3.0, -3.4), 3.2, COR_MADEIRA, MAT_MADEIRA)
	gap(Vector3(60, 3.0, 8.5), Vector3(7, 6, 10.4), 0.0, "PULO DO PASTEL", 1000)
	gap(Vector3(75, 3.0, 8.5), Vector3(7, 6, 10.4), 0.0, "GLUB DOG VOADOR", 1000)
	for p: Array in [[Vector3(67.5, 0, 6), 0.0], [Vector3(67.5, 0, 11), 90.0], [Vector3(54.5, 0, 9), 0.0], [Vector3(80, 0, 8), 90.0]]:
		mesa(p[0], p[1], AMARELO)
	for i in 5:
		_espreguicadeira(Vector3(82, 0, -8 + i * 2.6 - 6.0), 90.0)
	luz(Vector3(67.5, 3.6, 8.5), Color(1.0, 0.78, 0.4), 18.0, 1.5)
	_caixas.append(Vector3(75, 3.0, 0))
	_caixas.append(Vector3(80, 0, 28))
	_muros.append([Vector3(83.6, 0, 22), 270.0])
	for p: Array in [[Vector3(54, 0, 22), 90.0], [Vector3(67.5, 0, 24), 180.0], [Vector3(54.5, 0, -8), 90.0], [Vector3(67.5, 0, -7), 0.0], [Vector3(81, 0, 14), 270.0], [Vector3(54.4, 0, 3), 90.0], [Vector3(67.5, 0, 1), 0.0]]:
		vaga(p[0], p[1])


## Quiosque: balcão em volta e telhado de palha com o topo plano (dá para andar em cima).
func _quiosque(c: Vector3, nome: String, cor: Color) -> void:
	bloco(c + Vector3(0, 0.5, 0), Vector3(5.0, 1.0, 5.0), cor, 0.0, CREME, true, MAT_AZULEJO)
	malha.caixa(c + Vector3(0, 1.75, 0), Vector3(3.6, 1.6, 3.6), cor.darkened(0.35))
	for x: float in [-2.9, 2.9]:
		for z: float in [-2.9, 2.9]:
			malha.cilindro(c + Vector3(x, 0, z), 0.13, 2.7, 6, COR_MADEIRA)
			colisao_caixa(c + Vector3(x, 1.3, z), Vector3(0.3, 2.6, 0.3))
	colisao_caixa(c + Vector3(0, 1.9, 0), Vector3(3.6, 1.8, 3.6))
	var anterior := _mat(MAT_GRAMA)
	malha.caixa(c + Vector3(0, 2.8, 0), Vector3(7.2, 0.4, 7.2), PALHA, Vector3.ZERO, PALHA.lightened(0.12))
	for i in 9:
		for lado: float in [-1.0, 1.0]:
			malha.caixa(c + Vector3(-3.2 + i * 0.8, 2.45, lado * 3.65), Vector3(0.7, 0.55 + 0.12 * (i % 3), 0.1), PALHA.darkened(0.08 * (i % 3)))
			malha.caixa(c + Vector3(lado * 3.65, 2.45, -3.2 + i * 0.8), Vector3(0.1, 0.55 + 0.12 * ((i + 1) % 3), 0.7), PALHA.darkened(0.08 * (i % 3)))
	malha.material = anterior
	colisao_caixa(c + Vector3(0, 2.8, 0), Vector3(7.2, 0.4, 7.2))
	planta_volumes.append([c + Vector3(0, 1.5, 0), Vector3(7.2, 3, 7.2), 0.0])
	for lado: float in [-1.0, 1.0]:
		trilho(c + Vector3(lado * 3.53, 3.05, -3.4), c + Vector3(lado * 3.55, 3.05, 3.4), "Telhado de palha")
	placa(c + Vector3(0, 1.75, 2.56), 0.0, nome, CREME, Color(0.7, 0.16, 0.12), 4.6)
	_malha_brilho(Color(1.0, 0.8, 0.45), 1.8).caixa(c + Vector3(0, 2.5, 2.3), Vector3(3.0, 0.1, 0.1), Color.WHITE)


# --- Parquinho (sudeste) -------------------------------------------------------------------------------------------
func _parquinho() -> void:
	var piso := Rect2(52, 38, 30, 28)
	malha.caixa(Vector3(piso.get_center().x, 0.02, piso.get_center().y), Vector3(piso.size.x, 0.03, piso.size.y), Color(0.5, 0.74, 0.72))
	for i in 7:
		malha.cilindro(Vector3(rng.randf_range(55, 79), 0.036, rng.randf_range(41, 63)), rng.randf_range(1.2, 2.4), 0.012, 10, [AMARELO, CORAL, CREME][i % 3])
	ponto_do_mundo(BaldeGigante.new(), Vector3(67, 0, 52), 0.0)
	for p: Vector3 in [Vector3(56, 0, 44), Vector3(60.5, 0, 60), Vector3(77, 0, 44), Vector3(76, 0, 60), Vector3(67, 0, 41)]:
		var c := Lancador.new()
		c.tipo = Lancador.Tipo.COGUMELO
		ponto_do_mundo(c, p, 0.0)
	# Castelinho de tubos: plataforma baixa com rampa e corrimãos.
	plataforma(Vector3(56, 0, 53), Vector3(5, 1.5, 6), CORAL, 0.0, MAT_AZULEJO)
	rampa_entre(Vector3(56, 0, 62), Vector3(56, 1.5, 56), 3.0, AMARELO, MAT_CALCADA)
	guarda_corpo(Vector3(53.7, 1.5, 50.2), Vector3(53.7, 1.5, 55.8), 0.9, AMARELO)
	guarda_corpo(Vector3(58.3, 1.5, 50.2), Vector3(58.3, 1.5, 55.8), 0.9, AMARELO)
	gap(Vector3(67, 0, 52), Vector3(7, 7.5, 5), 90.0, "POR BAIXO DO BALDE", 1200)
	placa(Vector3(67, 3.0, 69.4), 180.0, "SÓ ATÉ 1,20 M", CREME, Color(0.12, 0.4, 0.44), 9.0)
	_caixas.append(Vector3(56, 1.5, 53))
	_caixas.append(Vector3(80, 0, 64))
	vaga(Vector3(80, 0, 52), 270.0)
	vaga(Vector3(48, 0, 62), 90.0)
	vaga(Vector3(68, 0, 64), 180.0)
	vaga(Vector3(50, 0, 42), 90.0)


# --- Enfeites ----------------------------------------------------------------------------------------------------------
func _enfeites() -> void:
	for p: Vector3 in [Vector3(-38, 0, -14), Vector3(-38, 0, 46), Vector3(31, 0, -53), Vector3(48, 0, 30), Vector3(-80, 0, -64), Vector3(-48, 0, 64),
			Vector3(80, 0, 34), Vector3(24, 0, 66), Vector3(-24, 0, 46), Vector3(-10, 0, 22), Vector3(12, 0, 31), Vector3(50, 0, -66)]:
		_palmeira(p)
	for p: Array in [[Vector3(-40, 0, 6), 90.0], [Vector3(36, 0, -10), -90.0], [Vector3(-14, 0, 44), 0.0], [Vector3(20, 0, 44), 0.0], [Vector3(-40, 0, -40), 90.0], [Vector3(54, 0, 34), 0.0]]:
		poste_urbano(p[0], p[1], _cor("luz"), true)
	for p: Vector3 in [Vector3(-40, 0, 20), Vector3(-40, 0, 23)]:
		_espreguicadeira(p, 90.0)
	comodo("VESTIÁRIO", Vector3(-68, 0, 62), 0.0, Vector3(14, 4.4, 10), AZUL, [[2, 0.0, 4.0], [1, 0.0, 4.0]], CREME, MAT_AZULEJO)
	placa(Vector3(-68, 3.8, 56.6), 180.0, "VESTIÁRIO", CREME, Color(0.12, 0.4, 0.44), 7.0)
	comodo("COZINHA DO QUIOSQUE", Vector3(62, 0, 29), 0.0, Vector3(10, 4.4, 8), CORAL, [[3, 0.0, 4.0], [1, 0.0, 3.6]], CREME, MAT_AZULEJO)
	placa(Vector3(62, 3.6, 24.7), 180.0, "SÓ FUNCIONÁRIOS (E ZUMBIS)", CREME, Color(0.7, 0.16, 0.12), 8.0)
	comodo("CASA DE MÁQUINAS", Vector3(38, 0, -61), 0.0, Vector3(10, 4.4, 9), AZUL_ESCURO, [[0, 0.0, 4.0], [1, 0.0, 3.6]], Color(0.4, 0.44, 0.44), MAT_CHAPA)
	placa(Vector3(38, 3.75, -56.15), 0.0, "CASA DE MÁQUINAS", CREME, Color(0.12, 0.4, 0.44), 8.0)
	var cabine := Esconderijo.new()
	cabine.cabine = true
	ponto_do_mundo(cabine, Vector3(-40, 0, -58), 90.0)
	# Azulejos soltos e poças verdes que brilham de noite.
	for i in 60:
		var p := Vector3(rng.randf_range(-83, 83), 0.03, rng.randf_range(-33, 68))
		if _pode_fincar(p):
			malha.caixa(p, Vector3(0.4, 0.05, 0.4), AZUL.darkened(rng.randf() * 0.3), Vector3(rng.randf_range(-6, 6), rng.randf() * 90.0, 0))
	for p: Vector3 in [Vector3(-12, 0, 8), Vector3(9, 0, 18), Vector3(46, 0, 22), Vector3(-44, 0, 36), Vector3(66, 0, 34), Vector3(34.5, 0, -40)]:
		_malha_brilho(VERDE_GLUB, 0.9).cilindro(p, rng.randf_range(0.8, 1.6), 0.025, 9, Color.WHITE)


func _palmeira(p: Vector3) -> void:
	var topo := p + Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(4.6, 6.4), rng.randf_range(-0.8, 0.8))
	var meio := p.lerp(topo, 0.5) + Vector3(0.25, 0, 0.1)
	malha.viga(p, meio, Vector2(0.34, 0.34), Color(0.5, 0.4, 0.27))
	malha.viga(meio, topo, Vector2(0.27, 0.27), Color(0.56, 0.45, 0.3))
	var folha := Color(0.4, 0.52, 0.24)
	for i in 7:
		var a := TAU * i / 7.0 + rng.randf() * 0.3
		var d := Vector3(cos(a), 0, sin(a))
		var lado := Vector3.UP.cross(d) * 0.42
		var m1 := topo + d * 1.3 + Vector3(0, 0.35, 0)
		var ponta := topo + d * 2.6 + Vector3(0, -0.7, 0)
		var tom := folha.darkened(0.1 * (i % 3)) if i != 3 else Color(0.55, 0.45, 0.25)
		malha.triangulo(topo, m1 - lado, m1 + lado, tom)
		malha.triangulo(topo, m1 + lado, m1 - lado, tom.darkened(0.2))
		malha.triangulo(ponta, m1 + lado, m1 - lado, tom.darkened(0.08))
		malha.triangulo(ponta, m1 - lado, m1 + lado, tom.darkened(0.25))
	colisao_caixa(p + Vector3(0, 1.5, 0), Vector3(0.45, 3, 0.45))


func _espreguicadeira(p: Vector3, rotacao: float) -> void:
	var t := _transformacao(p, rotacao)
	bloco(p + Vector3(0, 0.3, 0), Vector3(0.9, 0.16, 2.3), CREME, rotacao, [CORAL, AMARELO, AZUL][absi(int(p.z)) % 3], true, MAT_LISO)
	malha.caixa(t * Vector3(0, 0.62, -1.1), Vector3(0.86, 0.1, 0.9), CREME.darkened(0.08), Vector3(48, rotacao, 0))
	trilho(t * Vector3(0.45, 0.42, -1.1), t * Vector3(0.45, 0.42, 1.15), "Espreguiçadeira")


func _cadeira_do_salva_vidas(p: Vector3, rotacao: float) -> void:
	var t := _transformacao(p, rotacao)
	for x: float in [-0.8, 0.8]:
		for z: float in [-0.8, 0.8]:
			malha.viga(t * Vector3(x * 1.3, 0, z * 1.3), t * Vector3(x, 2.8, z), Vector2(0.14, 0.14), CREME)
	malha.caixa(t * Vector3(0, 2.85, 0), Vector3(2.0, 0.14, 2.0), CORAL, Vector3(0, rotacao, 0))
	malha.caixa(t * Vector3(0, 3.5, -0.8), Vector3(1.6, 1.2, 0.12), CORAL, Vector3(0, rotacao, 0))
	colisao_caixa(p + Vector3(0, 1.5, 0), Vector3(2.0, 3.0, 2.0), rotacao)
