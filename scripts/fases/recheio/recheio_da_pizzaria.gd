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
		movel(Vector3(37.4 + (i % 3) * 3.0, 0, -34.0 + (i / 3) * 3.4), 0, partes([["v", Vector3(0, 4.0, 0), Vector3(0, 2.9, 0), 0.05, INOX],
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
