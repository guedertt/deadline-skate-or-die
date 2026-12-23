class_name RecheioDaPizzaria
extends RecheioDaFase
## Pizzaria 24h: comida largada no meio do expediente. Caixas empilhadas viram borda, massa vira
## calombo, farinha estoura. A imagem forte é a pizza gigante em cima do estoque.

const VERMELHO := Color(0.82, 0.18, 0.13)
const CREME := Color(0.94, 0.88, 0.74)
const PAPELAO := Color(0.72, 0.54, 0.36)
const INOX := Color(0.7, 0.73, 0.77)
const VERDE := Color(0.35, 0.62, 0.28)
const MADEIRA := Color(0.62, 0.42, 0.24)
const CORES := [Color(0.82, 0.18, 0.13), Color(0.94, 0.88, 0.74), Color(0.35, 0.62, 0.28), Color(0.95, 0.74, 0.25)]


func nomes_das_linhas() -> PackedStringArray:
	return ["MEIA CALABRESA", "ENTREGA EM 30 MINUTOS", "BORDA RECHEADA", "SEM CEBOLA"]


func estrago_dos_cartazes() -> int:
	return 1


func quantos_quebraveis() -> int:
	return 64


func fixos() -> void:
	vista_forte = [Vector3(-12, 11.5, -6), Vector3(-28, 11.2, -34)]
	lugar("ESTOQUE", Vector3(-28, 0, -29), Vector2(17, 6), [Vector3(-14, 0, -19.8), Vector3(-7.8, 0, -28)])
	# Câmara fria: peças penduradas e gelo no chão.
	for i in 6:
		movel(Vector3([36.4, 37.2, 43.9][i % 3], 0, -34.0 + (i / 3) * 3.4), 0, partes([["v", Vector3(0, 4.0, 0), Vector3(0, 2.9, 0), 0.05, INOX],
			["c", Vector3(0, 1.9, 0), 0.2, 1.1, null, 0.34]], [Color(0.75, 0.3, 0.26), Color(0.86, 0.55, 0.42)]), Vector3.ZERO, i)
	achado(Vector3(44.6, 0, -33.6), -90, AchadoDoLugar.Tipo.GELADEIRA, "NÃO É FRANGO")
	situacao(Vector3(38.5, 0, -30), 90, "bobo")
	# Escritório do gerente.
	movel(Vector3(66.5, 0, 4.5), 180, partes([["x", Vector3(0, 0.75, 0), Vector3(2.4, 0.1, 1.1), MADEIRA], ["x", Vector3(-1.0, 0.36, 0), Vector3(0.1, 0.72, 1.0), MADEIRA], ["x", Vector3(1.0, 0.36, 0), Vector3(0.1, 0.72, 1.0), MADEIRA],
		["x", Vector3(0.3, 1.1, -0.1), Vector3(0.6, 0.5, 0.4), CREME.darkened(0.2)], ["x", Vector3(0.3, 1.12, 0.11), Vector3(0.48, 0.36, 0.02), Color(0.2, 0.5, 0.3)], ["x", Vector3(-0.6, 0.86, 0.1), Vector3(0.4, 0.14, 0.3), CREME, Vector3(0, 20, 0)]]), Vector3(2.4, 0.85, 1.1))
	letreiro(Vector3(69.1, 2.6, 3), -90, "FUNCIONÁRIO DO MÊS: NINGUÉM", 40, Color(0.95, 0.8, 0.3))
	achado(Vector3(61.4, 0, 6.3), 90, AchadoDoLugar.Tipo.ARMARIO, "A GORJETA ERA DE VOCÊS")
	situacao(Vector3(66.5, 0, 6.0), 180, "sentado")
	# Estoque e forro.
	for i in 5:
		movel(Vector3(-44.4, 0, -33.5 + i * 2.4), 90, partes([["x", Vector3(0, 1.3, 0), Vector3(2.2, 0.08, 0.6), INOX], ["x", Vector3(0, 0.4, 0), Vector3(2.2, 0.08, 0.6), INOX], ["x", Vector3(-1.05, 1.0, 0), Vector3(0.08, 2.0, 0.6), INOX],
			["c", Vector3(-0.5, 1.34, 0), 0.22, 0.4, null], ["c", Vector3(0.2, 1.34, 0), 0.22, 0.4, null], ["x", Vector3(0.3, 0.65, 0), Vector3(1.0, 0.45, 0.5), PAPELAO]], CORES), Vector3(2.2, 2.0, 0.6), i)
	achado(Vector3(-12.0, 0, -34.4), 0, AchadoDoLugar.Tipo.CAIXA_REGISTRADORA, "TROCO EM TAMPINHA")
	# Flutua em cima da mureta do telhado, virada para a rua: só quem vem no corrimão encosta.
	segredo(Vector3(-20.0, 7.1, -35.6))
	achado(Vector3(-3.4, 5, -31.8), -90, AchadoDoLugar.Tipo.MOCHILA, "ALGUÉM MORAVA AQUI")
	movel(Vector3(-5, 5.04, -34.2), 90, partes([["x", Vector3(0, 0.1, 0), Vector3(0.9, 0.18, 2.0), Color(0.4, 0.45, 0.55)], ["x", Vector3(0, 0.24, -0.8), Vector3(0.6, 0.12, 0.35), CREME]]))
	situacao(Vector3(-24, 0, 0.1), 180, "preso")
	situacao(Vector3(12, 0, 3.0), 180, "preso")
	situacao(Vector3(-20, 0, -31.4), 200, "fucando")


# --- Peças de manobra ------------------------------------------------------------------------------------
## Pá de forno gigante apoiada num saco de farinha.
func rampa(p: Vector3, rot: float) -> void:
	pista.rampa(p, rot, 3.0, 3.0, 0.95, MADEIRA.darkened(0.2), MADEIRA.lightened(0.15))
	pista.malha.viga(pista._transformacao(p, rot) * Vector3(0, 0.75, 2.9), pista._transformacao(p, rot) * Vector3(0, 0.35, 4.6), Vector2(0.18, 0.18), MADEIRA)


## Rolo de macarrão no lugar do corrimão.
func trilho(a: Vector3, b: Vector3) -> void:
	pista.corrimao(a, b, 0.5)
	var d := (b - a).normalized()
	var o := Vector3(0, 0.38, 0)
	pista.malha.viga(a + d * 1.2 + o, b - d * 1.2 + o, Vector2(0.24, 0.24), MADEIRA.lightened(0.2))


## Pilha comprida de caixas de pizza.
func borda(a: Vector3, b: Vector3) -> void:
	pista.ledge(a, b, 0.45, 0.85, PAPELAO.lightened(0.2))
	var rot := rad_to_deg(atan2(b.x - a.x, b.z - a.z))
	for i in 5:
		var p := a.lerp(b, (i + 0.5) / 5.0)
		miuda.caixa(p + Vector3(0, 0.22, 0), Vector3(0.9, 0.03, 1.25), VERMELHO, Vector3(0, rot, 0))


## Disco de massa crescida.
func salto(p: Vector3, rot: float) -> void:
	lombada(p, rot, 0.6, Color(0.95, 0.87, 0.66), ConstrutorDeCenario.MAT_LISO)


# --- Quebra ------------------------------------------------------------------------------------------------
func _tipo(nome: String, lista: Array, cor: Color, som := "impacto", tom := 1.2) -> void:
	var m := MalhaLowPoly.new()
	partes(lista).call(m, 0)
	quebraveis.tipo(nome, m, cor, som, tom)


func coisas_que_quebram() -> void:
	_tipo("saco de farinha", [["e", Vector3(0, 0.3, 0), Vector3(0.36, 0.34, 0.26), CREME.lightened(0.2)], ["x", Vector3(0, 0.66, 0), Vector3(0.3, 0.12, 0.12), CREME], ["x", Vector3(0, 0.32, 0.25), Vector3(0.3, 0.22, 0.03), VERMELHO]], Color(1.0, 0.98, 0.92), "cuspe", 0.7)
	var pilha: Array = []
	for i in 6:
		pilha.append(["x", Vector3(0.03 * sin(i * 2.0), 0.06 + i * 0.11, 0), Vector3(0.75, 0.09, 0.75), PAPELAO.lightened(0.1 * (i % 2)), Vector3(0, i * 7, 0)])
	_tipo("pilha de pizza", pilha, PAPELAO, "impacto", 1.4)
	_tipo("lata de tomate", [["c", Vector3.ZERO, 0.28, 0.6, VERMELHO], ["c", Vector3(0, 0.2, 0), 0.29, 0.22, CREME], ["c", Vector3(0, 0.6, 0), 0.25, 0.03, INOX]], VERMELHO, "lata_abrindo", 0.8)
	_tipo("torre de prato", [["c", Vector3.ZERO, 0.12, 0.5, CREME, 0.3], ["c", Vector3(0.03, 0.12, 0), 0.32, 0.06, Color.WHITE], ["c", Vector3(-0.02, 0.28, 0), 0.32, 0.06, Color.WHITE], ["c", Vector3(0.02, 0.44, 0), 0.32, 0.06, Color.WHITE]], Color(0.98, 0.97, 0.94), "impacto_forte", 2.0)


# --- Enfeites -------------------------------------------------------------------------------------------------
func enfeites() -> void:
	enfeite("rolo de massa", 6, false, partes([["c", Vector3(-0.5, 0.12, 0), 0.12, 1.0, MADEIRA.lightened(0.2), 0.12, Vector3(0, 0, -90)], ["v", Vector3(-0.75, 0.12, 0), Vector3(0.75, 0.12, 0), 0.07, null]], CORES))
	enfeite("cadeira caída", 9, false, partes([["x", Vector3(0, 0.25, 0), Vector3(0.06, 0.5, 0.5), null], ["x", Vector3(0.3, 0.25, -0.24), Vector3(0.6, 0.5, 0.05), null], ["v", Vector3(0, 0.05, 0.2), Vector3(-0.5, 0.05, 0.2), 0.05, MADEIRA], ["v", Vector3(0, 0.45, 0.2), Vector3(-0.5, 0.45, 0.2), 0.05, MADEIRA]], CORES))
	enfeite("capacete de entrega", 5, true, partes([["e", Vector3(0, 0.18, 0), Vector3(0.2, 0.19, 0.22), null], ["x", Vector3(0, 0.17, 0.17), Vector3(0.28, 0.13, 0.08), Color(0.1, 0.12, 0.14)]], CORES))
	enfeite("mochila térmica", 6, true, partes([["x", Vector3(0, 0.35, 0), Vector3(0.7, 0.7, 0.6), null], ["x", Vector3(0, 0.45, 0.31), Vector3(0.4, 0.2, 0.02), CREME], ["x", Vector3(0, 0.72, 0), Vector3(0.74, 0.05, 0.64), Color(0.15, 0.13, 0.14)]], [VERMELHO, VERDE]))
	enfeite("fatia no chão", 10, false, partes([["x", Vector3(0, 0.03, 0), Vector3(0.36, 0.03, 0.4), Color(0.96, 0.76, 0.3), Vector3(0, 45, 0)], ["x", Vector3(0, 0.05, -0.26), Vector3(0.52, 0.07, 0.1), Color(0.76, 0.48, 0.2)], ["c", Vector3(0.05, 0.05, 0), 0.07, 0.02, VERMELHO], ["c", Vector3(-0.1, 0.05, -0.1), 0.07, 0.02, VERMELHO]]))
	enfeite("cavalete cardápio", 5, true, partes([["x", Vector3(0, 0.6, 0.12), Vector3(0.8, 1.2, 0.05), Color(0.14, 0.15, 0.14), Vector3(-12, 0, 0)], ["x", Vector3(0, 0.9, 0.12), Vector3(0.5, 0.06, 0.06), null, Vector3(-12, 0, 0)], ["x", Vector3(0, 0.7, 0.16), Vector3(0.6, 0.04, 0.06), CREME, Vector3(-12, 0, 0)], ["x", Vector3(0, 0.55, 0.19), Vector3(0.4, 0.04, 0.06), CREME, Vector3(-12, 0, 0)], ["x", Vector3(0, 0.6, -0.14), Vector3(0.8, 1.2, 0.05), MADEIRA, Vector3(12, 0, 0)]], CORES))
	enfeite("botijão de molho", 5, true, partes([["c", Vector3.ZERO, 0.34, 0.9, INOX], ["c", Vector3(0, 0.9, 0), 0.36, 0.08, INOX.darkened(0.2)], ["x", Vector3(0.1, 0.5, 0.33), Vector3(0.16, 0.7, 0.03), VERMELHO.darkened(0.15)]]))
	enfeite("balcão de tempero", 4, true, partes([["x", Vector3(0, 0.45, 0), Vector3(1.3, 0.9, 0.55), INOX.darkened(0.1)], ["c", Vector3(-0.4, 0.9, 0), 0.13, 0.12, VERMELHO], ["c", Vector3(0, 0.9, 0), 0.13, 0.12, VERDE], ["c", Vector3(0.4, 0.9, 0), 0.13, 0.12, Color(0.95, 0.8, 0.3)]]), Vector3(1.3, 0.9, 0.55), 1.0)
	enfeite("vassoura no balde", 4, true, partes([["c", Vector3.ZERO, 0.22, 0.36, null, 0.28], ["v", Vector3(0, 0.1, 0), Vector3(0.3, 1.5, -0.2), 0.05, MADEIRA], ["x", Vector3(0.32, 1.55, -0.2), Vector3(0.4, 0.2, 0.1), Color(0.85, 0.7, 0.35)]], CORES))
	enfeite("bicicleta de entrega", 4, true, partes([["c", Vector3(-0.55, 0.35, 0.03), 0.35, 0.06, Color(0.1, 0.1, 0.1), -1.0, Vector3(-90, 0, 0)], ["c", Vector3(0.55, 0.35, 0.03), 0.35, 0.06, Color(0.1, 0.1, 0.1), -1.0, Vector3(-90, 0, 0)], ["v", Vector3(-0.55, 0.35, 0), Vector3(-0.15, 0.85, 0), 0.06, null], ["v", Vector3(-0.15, 0.85, 0), Vector3(0.45, 0.85, 0), 0.06, null], ["v", Vector3(0.45, 1.0, 0), Vector3(0.55, 0.35, 0), 0.06, null], ["x", Vector3(-0.55, 1.05, 0), Vector3(0.55, 0.5, 0.5), VERMELHO]], [Color(0.9, 0.75, 0.2), Color(0.4, 0.5, 0.6)]))
	enfeite("pote de palmito", 6, true, partes([["c", Vector3.ZERO, 0.2, 0.42, Color(0.72, 0.82, 0.6)], ["c", Vector3(0, 0.42, 0), 0.19, 0.08, null], ["x", Vector3(0, 0.22, 0.2), Vector3(0.2, 0.18, 0.02), CREME]], CORES))
	enfeite("tomate esmagado", 8, false, partes([["c", Vector3(0, 0.02, 0), 0.34, 0.02, VERMELHO.darkened(0.2)], ["e", Vector3(0.1, 0.1, 0.05), Vector3(0.14, 0.1, 0.14), VERMELHO], ["x", Vector3(0.1, 0.2, 0.05), Vector3(0.12, 0.03, 0.04), VERDE]]))
	enfeite("cone de drive-thru", 6, false, partes([["x", Vector3(0, 0.03, 0), Vector3(0.45, 0.06, 0.45), VERMELHO], ["c", Vector3(0, 0.06, 0), 0.17, 0.65, VERMELHO, 0.03], ["c", Vector3(0, 0.26, 0), 0.135, 0.14, CREME, 0.1]]))


# --- Acontece sozinho ---------------------------------------------------------------------------------------------
func coisas_que_acontecem() -> void:
	for x: float in [9.0, 23.0]:
		acontece_em("forno cuspindo fogo", Acontecimentos.Tipo.JATO, Vector3(x, 0, -33.5), 0, partes([["x", Vector3(0, 1.3, -1.2), Vector3(3.0, 2.6, 1.6), Color(0.5, 0.26, 0.2)], ["x", Vector3(0, 0.95, -0.38), Vector3(1.5, 1.0, 0.1), Color(0.08, 0.05, 0.05)], ["x", Vector3(0, 0.6, -0.36), Vector3(1.2, 0.2, 0.12), Color(1.0, 0.5, 0.15)]]),
			{"dano": 8.0, "alcance": 5.0, "raio": 2.4, "cor": Color(1.0, 0.5, 0.12), "som": "explosao"})
	var torre: Array = []
	for i in 14:
		torre.append(["x", Vector3(0.05 * sin(i * 1.3), 0.13 + i * 0.24, 0), Vector3(1.4, 0.22, 1.4), PAPELAO.lightened(0.12 * (i % 2)), Vector3(0, i * 5, 0)])
		torre.append(["x", Vector3(0.05 * sin(i * 1.3), 0.13 + i * 0.24, 0.0), Vector3(0.7, 0.23, 1.42), VERMELHO, Vector3(0, i * 5, 0)])
	for i in 2:
		acontece("pilha de caixas caindo", Acontecimentos.Tipo.TOMBA, true, partes(torre), {"dano": 6.0, "alcance": 4.0, "raio": 1.4, "som": "impacto"}, 1.8)
	acontece_em("letreiro falhando", Acontecimentos.Tipo.ALARME, Vector3(0, 7.6, 19.2), 0, Callable(), {"cor": Color(1.0, 0.3, 0.2), "som": "raio"})
	acontece("moto disparada", Acontecimentos.Tipo.CORRE, false, partes([["c", Vector3(-0.08, 0.35, 0.7), 0.35, 0.16, Color(0.08, 0.08, 0.08), -1.0, Vector3(0, 0, -90)], ["c", Vector3(-0.08, 0.35, -0.7), 0.35, 0.16, Color(0.08, 0.08, 0.08), -1.0, Vector3(0, 0, -90)],
		["x", Vector3(0, 0.65, 0), Vector3(0.35, 0.4, 1.1), VERMELHO], ["v", Vector3(0, 0.4, 0.7), Vector3(0, 1.1, 0.4), 0.1, INOX], ["x", Vector3(0, 1.1, 0.4), Vector3(0.8, 0.06, 0.06), INOX], ["x", Vector3(0, 1.1, -0.65), Vector3(0.7, 0.65, 0.65), Color(0.95, 0.75, 0.15)]]),
		{"dano": 6.0, "alcance": 7.0, "raio": 1.2, "som": "batida_viatura"}, 1.8)
	acontece("cardápios ao vento", Acontecimentos.Tipo.REVOADA, false, partes([["x", Vector3(0.2, 0.03, 0.1), Vector3(0.4, 0.02, 0.55), CREME, Vector3(0, 20, 0)], ["x", Vector3(-0.3, 0.05, -0.2), Vector3(0.4, 0.02, 0.55), VERMELHO, Vector3(0, 70, 0)]]), {"cor": CREME, "som": "manobra"})


# --- Objetos da pizzaria (tema) -------------------------------------------------------------------------------------
func objetos_do_tema() -> void:
	var preto := Color(0.1, 0.1, 0.11)
	var queijo := Color(0.96, 0.76, 0.3)
	var glub := Color(0.35, 0.85, 0.3)
	var caixas: Array = []
	for torre in 3:
		var alto: int = [11, 7, 4][torre]
		var x := -0.62 + torre * 0.62
		for i in alto:
			caixas.append(["x", Vector3(x + 0.03 * sin(i * 1.7), 0.05 + i * 0.1, 0.28 * (torre % 2)), Vector3(0.56, 0.09, 0.56), PAPELAO.lightened(0.12 * (i % 2)), Vector3(0, i * 9 * (torre - 1) + i * 3, 0)])
		caixas.append(["x", Vector3(x, 0.03 + alto * 0.1, 0.28 * (torre % 2)), Vector3(0.3, 0.05, 0.3), null, Vector3(0, 20 * torre, 0)])
	caixas.append(["x", Vector3(0.95, 0.04, 0.75), Vector3(0.56, 0.05, 0.56), PAPELAO, Vector3(0, 30, 0)])
	caixas.append(["x", Vector3(1.1, 0.3, 0.55), Vector3(0.56, 0.05, 0.5), PAPELAO.lightened(0.1), Vector3(64, 30, 0)])
	caixas.append(["c", Vector3(0.95, 0.07, 0.75), 0.23, 0.03, queijo])
	tema.tipo("caixas de pizza", caixas, [VERMELHO, VERDE], {"folga": 1.3, "solido": Vector3(1.7, 0.8, 0.8)})
	var deitado := Vector3(0, 0, -90)
	var moto: Array = [["c", Vector3(-0.06, 0.34, 0.72), 0.34, 0.12, preto, -1.0, deitado], ["c", Vector3(-0.06, 0.34, -0.66), 0.34, 0.14, preto, -1.0, deitado],
		["x", Vector3(0, 0.56, 0), Vector3(0.28, 0.36, 0.7), Color(0.32, 0.33, 0.36)], ["x", Vector3(0, 0.84, 0.16), Vector3(0.34, 0.28, 0.5), null], ["x", Vector3(0, 0.86, -0.34), Vector3(0.3, 0.12, 0.66), preto],
		["v", Vector3(0, 0.36, 0.72), Vector3(0, 1.12, 0.42), 0.08, INOX], ["x", Vector3(0, 1.13, 0.42), Vector3(0.74, 0.06, 0.06), preto], ["e", Vector3(0, 0.98, 0.58), Vector3(0.14, 0.14, 0.1), CREME],
		["x", Vector3(0, 1.28, -0.66), Vector3(0.62, 0.62, 0.6), null], ["x", Vector3(0, 1.3, -0.97), Vector3(0.4, 0.3, 0.05), CREME], ["x", Vector3(0, 1.6, -0.66), Vector3(0.66, 0.06, 0.64), preto], ["v", Vector3(0.08, 0.36, 0), Vector3(0.36, 0.0, 0.05), 0.04, INOX]]
	tema.tipo("moto com baú", moto, [VERMELHO, Color(0.95, 0.72, 0.18)], {"folga": 1.4, "solido": Vector3(0.6, 1.4, 1.9)})
	var mesa: Array = [["x", Vector3(0, 0.76, 0), Vector3(1.3, 0.045, 1.0), CREME], ["c", Vector3(0, 0, 0), 0.08, 0.74, preto], ["c", Vector3.ZERO, 0.32, 0.05, preto], ["c", Vector3(-0.15, 0.81, 0), 0.3, 0.05, queijo], ["c", Vector3(-0.15, 0.79, 0), 0.36, 0.03, INOX],
		["c", Vector3(0.42, 0.8, 0.25), 0.05, 0.22, VERMELHO, 0.03], ["c", Vector3(0.42, 0.8, -0.2), 0.06, 0.18, glub]]
	for x in 6:
		for z in 4:
			if (x + z) % 2 == 0:
				mesa.append(["x", Vector3(-0.54 + x * 0.216, 0.803, -0.375 + z * 0.25), Vector3(0.18, 0.012, 0.21), null])
	for lado: float in [-1.0, 1.0]:
		mesa.append_array([["x", Vector3(lado * 1.05, 0.44, 0), Vector3(0.44, 0.06, 0.44), MADEIRA], ["x", Vector3(lado * 1.27, 0.74, 0), Vector3(0.05, 0.6, 0.44), MADEIRA]])
		for z: float in [-0.18, 0.18]:
			mesa.append(["v", Vector3(lado * 0.88, 0, z), Vector3(lado * 0.88, 0.42, z), 0.05, MADEIRA.darkened(0.2)])
			mesa.append(["v", Vector3(lado * 1.24, 0, z), Vector3(lado * 1.24, 0.5, z), 0.05, MADEIRA.darkened(0.2)])
	tema.tipo("mesa posta", mesa, [VERMELHO, VERDE], {"folga": 1.8, "solido": Vector3(1.3, 0.8, 1.0)})
	var farinha: Array = [["x", Vector3(0, 0.07, 0), Vector3(1.5, 0.12, 1.1), MADEIRA]]
	for i in 8:
		var andar := i / 3
		var centro := Vector3(-0.46 + (i % 3) * 0.46 + 0.2 * (andar % 2), 0.32 + andar * 0.32, 0.06 * (i % 2))
		farinha.append(["e", centro, Vector3(0.3, 0.19, 0.44), CREME.lightened(0.25 - 0.08 * (i % 2))])
		farinha.append(["x", Vector3(centro.x, centro.y, 0.42), Vector3(0.24, 0.14, 0.12), null])
	farinha.append(["c", Vector3(0.75, 0.01, 0.7), 0.5, 0.05, Color(0.97, 0.95, 0.9), 0.1])
	tema.tipo("sacos de farinha", farinha, [VERMELHO, Color(0.25, 0.42, 0.65)], {"folga": 1.4, "encostado": true, "solido": Vector3(1.5, 1.1, 1.1)})
	var latas: Array = [["x", Vector3(0, 1.95, 0), Vector3(1.7, 0.06, 0.5), INOX]]
	for x: float in [-0.82, 0.82]:
		latas.append(["x", Vector3(x, 1.0, 0), Vector3(0.06, 2.0, 0.5), INOX.darkened(0.2)])
	for andar in 3:
		latas.append(["x", Vector3(0, 0.2 + andar * 0.6, 0), Vector3(1.6, 0.05, 0.46), INOX])
		for i in 4:
			latas.append(["c", Vector3(-0.58 + i * 0.38, 0.24 + andar * 0.6, 0), 0.15, 0.36, VERMELHO if (i + andar) % 2 else VERDE])
			latas.append(["c", Vector3(-0.58 + i * 0.38, 0.35 + andar * 0.6, 0), 0.165, 0.14, CREME])
	tema.tipo("estante de molho", latas, [Color.WHITE], {"folga": 1.3, "encostado": true, "solido": Vector3(1.7, 2.0, 0.5)})
	var lixo: Array = []
	for i in 5:
		lixo.append(["e", Vector3(0.52 * sin(i * 2.3), 0.28 + 0.1 * (i % 2), 0.46 * cos(i * 1.8)), Vector3(0.38, 0.32, 0.36), [preto, Color(0.85, 0.84, 0.8), VERMELHO][i % 3]])
		lixo.append(["x", Vector3(0.95 * sin(i * 1.4 + 1.0), 0.05, 0.9 * cos(i * 1.4 + 1.0)), Vector3(0.5, 0.06, 0.5), PAPELAO, Vector3(0, i * 38, 0)])
	for i in 4:
		lixo.append(["c", Vector3(1.0 * cos(i * 1.7), 0.06, 1.05 * sin(i * 1.7)), 0.07, 0.2, glub, -1.0, Vector3(90, i * 50, 0)])
	tema.tipo("lixo de delivery", lixo, [Color.WHITE], {"folga": 1.3, "encostado": true})
	var luminoso: Array = [["x", Vector3(0, 0.06, 0), Vector3(1.0, 0.12, 0.6), preto], ["v", Vector3(0, 0.1, 0), Vector3(0, 0.9, 0), 0.12, INOX], ["x", Vector3(0, 1.65, 0), Vector3(1.5, 1.6, 0.24), preto], ["x", Vector3(0, 2.25, 0.03), Vector3(1.3, 0.26, 0.24), null]]
	for i in 4:
		luminoso.append(["x", Vector3(-0.28, 1.92 - i * 0.24, 0.13), Vector3(0.66, 0.09, 0.05), CREME])
		luminoso.append(["x", Vector3(0.46, 1.92 - i * 0.24, 0.13), Vector3(0.24, 0.09, 0.05), CORES[3]])
	tema.tipo("cardápio luminoso", luminoso, [VERMELHO, VERDE], {"folga": 1.3, "solido": Vector3(1.5, 2.4, 0.5),
		"brilho": [[Vector3(0, 2.46, 0), Vector3(1.52, 0.05, 0.27), Color(1.0, 0.75, 0.3)], [Vector3(0, 0.84, 0), Vector3(1.52, 0.05, 0.27), Color(1.0, 0.75, 0.3)]]})
	var carrinho: Array = [["x", Vector3(0, 0.85, 0), Vector3(1.4, 0.06, 0.7), INOX], ["x", Vector3(0, 0.35, 0), Vector3(1.36, 0.06, 0.66), INOX], ["v", Vector3(0.7, 0.85, -0.3), Vector3(0.95, 1.1, -0.3), 0.05, INOX],
		["v", Vector3(0.7, 0.85, 0.3), Vector3(0.95, 1.1, 0.3), 0.05, INOX], ["v", Vector3(0.95, 1.1, -0.32), Vector3(0.95, 1.1, 0.32), 0.06, null]]
	for x: float in [-0.62, 0.62]:
		for z: float in [-0.28, 0.28]:
			carrinho.append(["v", Vector3(x, 0.1, z), Vector3(x, 0.84, z), 0.05, INOX.darkened(0.2)])
			carrinho.append(["c", Vector3(x, 0.02, z), 0.08, 0.1, preto])
	for i in 3:
		carrinho.append(["c", Vector3(-0.42 + i * 0.42, 0.9, 0.05 * i), 0.24, 0.05, Color(0.78, 0.5, 0.22)])
		carrinho.append(["c", Vector3(-0.42 + i * 0.42, 0.94, 0.05 * i), 0.19, 0.04, [queijo, VERMELHO, CREME][i]])
		carrinho.append(["c", Vector3(-0.4 + i * 0.4, 0.4, 0), 0.17, 0.3, CREME])
	tema.tipo("carrinho de pizza", carrinho, [VERMELHO], {"folga": 1.4, "solido": Vector3(1.5, 1.0, 0.7)})
	# O que caiu do telhado: telha torta, caibro e entulho, só dentro do prédio.
	var ferro := Color(0.3, 0.3, 0.33)
	var telha := Color(0.6, 0.34, 0.25)
	var queda: Array = [["c", Vector3(0.1, 0, 0), 0.95, 0.4, Color(0.55, 0.5, 0.45), 0.2], ["x", Vector3(-0.5, 0.36, 0.1), Vector3(1.7, 0.07, 2.1), telha, Vector3(14, 25, 17)], ["x", Vector3(0.55, 0.5, -0.35), Vector3(1.5, 0.07, 1.7), telha.darkened(0.25), Vector3(-26, -30, -12)],
		["x", Vector3(0.7, 0.2, 0.9), Vector3(1.1, 0.07, 0.9), telha.lightened(0.1), Vector3(9, 60, 11)], ["v", Vector3(-1.3, 0.1, -0.7), Vector3(0.7, 1.35, 0.2), 0.14, ferro], ["v", Vector3(0.7, 1.35, 0.2), Vector3(1.2, 1.15, 0.7), 0.13, ferro], ["v", Vector3(-0.9, 0.12, 1.1), Vector3(1.1, 0.3, 1.25), 0.12, MADEIRA]]
	for i in 6:
		queda.append(["x", Vector3(1.25 * sin(i * 1.3 + 0.4), 0.13, 1.25 * cos(i * 1.3 + 0.4)), Vector3(0.36, 0.22, 0.28), Color(0.66, 0.6, 0.52).darkened(0.1 * (i % 3)), Vector3(8 * i, 37 * i, 12)])
	tema.tipo("telhado caído", queda, [Color.WHITE], {"folga": 1.6, "solido": Vector3(1.9, 0.7, 1.7), "area": Rect2(-45, -21, 90, 38)})
	# Paredes.
	var pedidos: Array = [["x", Vector3(0, 1.75, 0.07), Vector3(2.2, 1.3, 0.14), MADEIRA], ["x", Vector3(0, 1.75, 0.11), Vector3(2.05, 1.15, 0.08), Color(0.8, 0.62, 0.42)]]
	for i in 14:
		pedidos.append(["x", Vector3(-0.85 + (i % 7) * 0.285, 1.98 - (i / 7) * 0.5 - 0.04 * (i % 3), 0.17), Vector3(0.2, 0.36, 0.02), [CREME, Color(0.98, 0.95, 0.6), Color(0.98, 0.72, 0.68)][i % 3], Vector3(0, 0, -8 + 5 * (i % 4))])
	tema.na_parede("quadro de pedidos", pedidos)
	var de_frente := Vector3(90, 0, 0)
	var menu: Array = [["x", Vector3(0, 2.0, 0.09), Vector3(2.4, 1.2, 0.18), preto], ["c", Vector3(-0.72, 2.0, 0.18), 0.4, 0.05, Color(0.8, 0.52, 0.22), -1.0, de_frente], ["c", Vector3(-0.72, 2.0, 0.21), 0.32, 0.05, queijo, -1.0, de_frente]]
	for i in 5:
		menu.append(["c", Vector3(-0.72 + 0.18 * cos(i * 1.26), 2.0 + 0.18 * sin(i * 1.26), 0.24), 0.06, 0.04, VERMELHO, -1.0, de_frente])
		menu.append(["x", Vector3(0.3, 2.38 - i * 0.19, 0.19), Vector3(0.9, 0.07, 0.04), CREME])
		menu.append(["x", Vector3(0.98, 2.38 - i * 0.19, 0.19), Vector3(0.2, 0.07, 0.04), CORES[3]])
	tema.na_parede("cardápio na parede", menu, [Color.WHITE], {"brilho": [[Vector3(0, 2.65, 0.14), Vector3(2.4, 0.06, 0.12), Color(1.0, 0.7, 0.3)]]})
	var utensilios: Array = [["x", Vector3(0, 2.0, 0.08), Vector3(1.9, 0.08, 0.16), MADEIRA]]
	for i in 6:
		utensilios.append(["v", Vector3(-0.75 + i * 0.3, 1.98, 0.18), Vector3(-0.75 + i * 0.3, 1.42, 0.18), 0.04, MADEIRA.lightened(0.15)])
		utensilios.append(["c", Vector3(-0.75 + i * 0.3, 1.3, 0.14), 0.12 + 0.03 * (i % 3), 0.04, INOX if i % 2 else preto, -1.0, de_frente])
	tema.na_parede("pás e frigideiras", utensilios)
