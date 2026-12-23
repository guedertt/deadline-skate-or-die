class_name RecheioDoGlubPark
extends RecheioDaFase
## Glub Park: férias que não acabaram. Escorregador de fibra vira rampa, macarrão de piscina vira
## corrimão, prancha vira borda. A imagem forte é a boca do mascote na entrada.

const AZUL := Color(0.42, 0.72, 0.8)
const AMARELO := Color(0.95, 0.78, 0.32)
const CORAL := Color(0.94, 0.48, 0.38)
const CREME := Color(0.93, 0.9, 0.8)
const VERDE := Color(0.42, 0.78, 0.36)
const METAL := Color(0.6, 0.64, 0.66)
const ESCURO := Color(0.16, 0.2, 0.22)
const CORES := [Color(0.94, 0.48, 0.38), Color(0.95, 0.78, 0.32), Color(0.42, 0.72, 0.8), Color(0.42, 0.78, 0.36)]


func nomes_das_linhas() -> PackedStringArray:
	return ["BATERIA DO SALVA-VIDAS", "PÉ DE PATO", "DIGESTÃO DE UMA HORA", "MARCA DE SUNGA"]


func estrago_dos_cartazes() -> int:
	return 3


func quantos_quebraveis() -> int:
	return 74


func fixos() -> void:
	vista_forte = [Vector3(13, 5.0, 68), Vector3(0, 8.5, 51)]
	nome_em = [Vector3(0, 0, 53.7), 0.0]
	# Vestiário: armários, bancos e chuveiro.
	for i in 7:
		movel(Vector3(-74.0 + i * 1.05, 0, 66.2), 180, partes([["x", Vector3(0, 1.0, 0), Vector3(0.98, 2.0, 0.55), null], ["x", Vector3(0.3, 1.0, 0.29), Vector3(0.06, 0.16, 0.04), METAL], ["x", Vector3(0, 1.7, 0.29), Vector3(0.5, 0.05, 0.02), ESCURO]], CORES), Vector3(1.0, 2.0, 0.55), i)
	pista.ledge(Vector3(-73, 0, 62), Vector3(-66, 0, 62), 0.45, 0.7, AMARELO)
	# Acima do palco, na altura de quem pula de um lado ao outro.
	segredo(Vector3(0, 3.9, -12.6))
	achado(Vector3(-74.0, 0, 59.4), 90, AchadoDoLugar.Tipo.ARMARIO, "ESSA SUNGA TEM DONO")
	situacao(Vector3(-69, 0, 62.9), 0, "sentado")
	situacao(Vector3(-63.4, 0, 65.8), 0, "parede")
	# Cozinha do quiosque: chapa, fritadeira.
	movel(Vector3(63, 0, 32.2), 180, partes([["x", Vector3(0, 0.45, 0), Vector3(5.0, 0.9, 0.9), METAL], ["x", Vector3(-1.4, 0.95, 0), Vector3(1.6, 0.06, 0.7), ESCURO], ["x", Vector3(0.6, 1.0, 0), Vector3(0.8, 0.2, 0.6), METAL.darkened(0.3)], ["x", Vector3(1.8, 1.05, 0), Vector3(0.7, 0.35, 0.5), CORAL], ["x", Vector3(-1.6, 1.02, 0.1), Vector3(0.6, 0.06, 0.2), Color(0.5, 0.28, 0.15)]]), Vector3(5.0, 0.95, 0.9))
	achado(Vector3(60.2, 0, 26.2), 0, AchadoDoLugar.Tipo.GELADEIRA, "O SACOLÉ PISCOU PRA MIM")
	situacao(Vector3(62.6, 0, 31.0), 0, "fucando")
	# Casa de máquinas: bombas e canos.
	for i in 3:
		movel(Vector3(34.8 + i * 2.6, 0, -63.6), 0, partes([["c", Vector3.ZERO, 0.8, 1.5, null], ["c", Vector3(0, 1.5, 0), 0.55, 0.4, METAL, 0.2], ["v", Vector3(0, 1.8, 0), Vector3(0, 4.0, 0), 0.25, METAL], ["c", Vector3(0, 0.9, 0.78), 0.2, 0.06, CREME, -1.0, Vector3(90, 0, 0)]], CORES), Vector3(1.6, 2.0, 1.6), i)
	achado(Vector3(34.2, 0, -58.2), 90, AchadoDoLugar.Tipo.MOCHILA, "NÃO PUXE A ALAVANCA (PUXEI)")
	situacao(Vector3(40.6, 0, -58.8), 200, "bobo")
	# Espalhados pelo parque.
	for p: Vector3 in [Vector3(-46.5, 0, 50), Vector3(46, 0, 47), Vector3(-36, 0, 38)]:
		movel(p, 0, partes([["c", Vector3(0, 0.05, 0), 1.0, 0.32, CORAL], ["c", Vector3(0, 0.3, 0), 0.5, 0.09, ESCURO]]))
		situacao(p + Vector3(0, 0.1, 0), rng.randf() * 360.0, "boiando")


## Metade de escorregador de fibra.
func rampa(p: Vector3, rot: float) -> void:
	var cor: Color = CORES[rng.randi() % 3]
	pista.rampa(p, rot, 3.0, 3.0, 0.95, cor.darkened(0.2), cor, ConstrutorDeCenario.MAT_CALCADA)


## Macarrão de piscina enfiado no cano.
func trilho(a: Vector3, b: Vector3) -> void:
	pista.corrimao(a, b, 0.5)
	for i in 4:
		pista.malha.viga(a.lerp(b, 0.12 + i * 0.2) + Vector3(0, 0.42, 0), a.lerp(b, 0.26 + i * 0.2) + Vector3(0, 0.42, 0), Vector2(0.17, 0.17), CORES[i])


## Prancha de surfe comprida em cima de um murinho.
func borda(a: Vector3, b: Vector3) -> void:
	pista.ledge(a, b, 0.45, 0.85, (CORES[rng.randi() % 4] as Color).lerp(CREME, 0.35))


func salto(p: Vector3, rot: float) -> void:
	lombada(p, rot, 0.62, AZUL.darkened(0.1), ConstrutorDeCenario.MAT_AZULEJO)


func _tipo(nome: String, lista: Array, cor: Color, som := "impacto", tom := 1.2) -> void:
	var m := MalhaLowPoly.new()
	partes(lista).call(m, 0)
	quebraveis.tipo(nome, m, cor, som, tom)


func coisas_que_quebram() -> void:
	_tipo("castelo de areia", [["x", Vector3(0, 0.15, 0), Vector3(0.9, 0.3, 0.9), Color(0.9, 0.78, 0.5)], ["c", Vector3(-0.3, 0.3, -0.3), 0.16, 0.35, Color(0.88, 0.75, 0.48), 0.1], ["c", Vector3(0.3, 0.3, -0.3), 0.16, 0.35, Color(0.88, 0.75, 0.48), 0.1], ["c", Vector3(0, 0.3, 0.2), 0.2, 0.5, Color(0.9, 0.78, 0.5), 0.08], ["v", Vector3(0, 0.75, 0.2), Vector3(0, 1.05, 0.2), 0.03, ESCURO], ["x", Vector3(0.1, 0.98, 0.2), Vector3(0.2, 0.13, 0.02), CORAL]], Color(0.9, 0.78, 0.5), "cuspe", 0.6)
	_tipo("bola de praia", [["e", Vector3(0, 0.36, 0), Vector3(0.36, 0.36, 0.36), CREME], ["c", Vector3(0, 0.3, 0), 0.37, 0.12, CORAL], ["c", Vector3(0, 0.66, 0), 0.14, 0.07, AZUL]], CORAL, "impacto", 2.0)
	_tipo("isopor de picolé", [["x", Vector3(0, 0.25, 0), Vector3(0.75, 0.5, 0.5), CREME], ["x", Vector3(0, 0.53, 0), Vector3(0.8, 0.07, 0.55), AZUL], ["x", Vector3(0, 0.28, 0.26), Vector3(0.3, 0.2, 0.02), VERDE]], CREME, "impacto", 1.6)
	_tipo("copo gigante", [["c", Vector3.ZERO, 0.2, 0.7, VERDE, 0.3], ["c", Vector3(0, 0.7, 0), 0.32, 0.05, CREME], ["v", Vector3(0, 0.7, 0), Vector3(0.15, 1.15, 0), 0.05, CORAL]], Color(0.6, 1.0, 0.4), "lata_abrindo", 1.0)


func _regra(texto_curto: Color) -> Callable:
	return partes([["v", Vector3.ZERO, Vector3(0, 1.9, 0), 0.07, METAL], ["x", Vector3(0, 1.75, 0.05), Vector3(1.3, 0.9, 0.05), CREME], ["x", Vector3(0, 2.1, 0.08), Vector3(1.1, 0.16, 0.02), texto_curto]])


func enfeites() -> void:
	var regras := ["PROIBIDO MORRER NA ÁGUA", "NÃO ALIMENTE O RALO", "SORRIA: 3 PONTOS", "PROIBIDO SECAR", "XIXI SÓ NO RIO", "CORRA DEVAGAR"]
	for r: String in regras:
		var p := vaga(true, 1.0)
		if p != Vector3.INF:
			var rot := de_costas(p)
			enfeite_em("placa de regra", p, rot, _regra(CORAL))
			letreiro(p + pista._transformacao(Vector3.ZERO, rot).basis.z * 0.13 + Vector3(0, 1.62, 0), rot, r, 22, Color(0.62, 0.12, 0.1))
	enfeite("boia murcha", 8, true, partes([["c", Vector3(0, 0.02, 0), 0.62, 0.2, null], ["c", Vector3(0, 0.18, 0), 0.3, 0.06, ESCURO]], CORES))
	enfeite("cadeira de piscina", 7, true, partes([["x", Vector3(0, 0.34, 0.2), Vector3(0.7, 0.06, 1.1), null], ["x", Vector3(0, 0.62, -0.55), Vector3(0.7, 0.06, 0.75), null, Vector3(50, 0, 0)], ["v", Vector3(-0.3, 0, 0.6), Vector3(-0.3, 0.32, 0.6), 0.05, CREME], ["v", Vector3(0.3, 0, 0.6), Vector3(0.3, 0.32, 0.6), 0.05, CREME], ["v", Vector3(-0.3, 0, -0.3), Vector3(-0.3, 0.32, -0.3), 0.05, CREME], ["v", Vector3(0.3, 0, -0.3), Vector3(0.3, 0.32, -0.3), 0.05, CREME]], CORES))
	enfeite("chinelo perdido", 14, false, partes([["x", Vector3(0, 0.04, 0), Vector3(0.15, 0.04, 0.34), null], ["v", Vector3(-0.07, 0.06, 0), Vector3(0, 0.1, 0.1), 0.03, CREME], ["v", Vector3(0.07, 0.06, 0), Vector3(0, 0.1, 0.1), 0.03, CREME]], CORES))
	enfeite("toalha estendida", 7, false, partes([["x", Vector3(0, 0.03, 0), Vector3(0.95, 0.02, 1.9), null], ["x", Vector3(0, 0.035, 0.7), Vector3(0.95, 0.02, 0.14), CREME], ["x", Vector3(0, 0.035, -0.7), Vector3(0.95, 0.02, 0.14), CREME]], CORES))
	enfeite("pato inflável", 5, true, partes([["e", Vector3(0, 0.35, 0), Vector3(0.45, 0.32, 0.6), AMARELO], ["e", Vector3(0, 0.85, 0.35), Vector3(0.24, 0.24, 0.24), AMARELO], ["x", Vector3(0, 0.82, 0.62), Vector3(0.18, 0.08, 0.16), CORAL], ["x", Vector3(0.12, 0.92, 0.55), Vector3(0.05, 0.06, 0.05), ESCURO], ["x", Vector3(-0.12, 0.92, 0.55), Vector3(0.05, 0.06, 0.05), ESCURO]]))
	enfeite("chuveiro torto", 4, true, partes([["v", Vector3.ZERO, Vector3(0.1, 2.3, 0), 0.08, METAL], ["v", Vector3(0.1, 2.3, 0), Vector3(0.1, 2.4, 0.5), 0.08, METAL], ["c", Vector3(0.1, 2.25, 0.5), 0.2, 0.08, null], ["x", Vector3(0, 0.03, 0.4), Vector3(1.0, 0.05, 1.0), AZUL]], CORES))
	enfeite("prancha fincada", 5, true, partes([["x", Vector3(0, 0.95, 0), Vector3(0.55, 1.9, 0.08), null, Vector3(-8, 0, 4)], ["x", Vector3(0, 0.95, 0.03), Vector3(0.08, 1.8, 0.08), CREME, Vector3(-8, 0, 4)]], CORES))
	enfeite("balde e pazinha", 7, false, partes([["c", Vector3.ZERO, 0.14, 0.28, null, 0.2], ["v", Vector3(0.35, 0.05, 0), Vector3(0.6, 0.05, 0.2), 0.04, CORAL], ["x", Vector3(0.68, 0.05, 0.27), Vector3(0.15, 0.03, 0.15), CORAL]], CORES))
	enfeite("óculos de mergulho", 6, false, partes([["x", Vector3(0, 0.08, 0), Vector3(0.34, 0.14, 0.12), null], ["x", Vector3(0, 0.08, 0.05), Vector3(0.28, 0.09, 0.05), ESCURO], ["v", Vector3(0.18, 0.05, 0.05), Vector3(0.32, 0.4, 0.05), 0.04, null]], CORES))
	enfeite("caixa de filtro solar", 5, true, partes([["c", Vector3.ZERO, 0.22, 0.75, AMARELO], ["c", Vector3(0, 0.75, 0), 0.12, 0.16, CORAL], ["x", Vector3(0, 0.4, 0.21), Vector3(0.26, 0.26, 0.03), CREME]]))
	enfeite("bandeirinha de perigo", 6, true, partes([["v", Vector3.ZERO, Vector3(0, 2.1, 0), 0.05, CREME], ["x", Vector3(0.32, 1.85, 0), Vector3(0.6, 0.4, 0.03), CORAL, Vector3(0, 0, -6)]]))
	enfeite("bitoca de sorvete", 6, false, partes([["c", Vector3(0, 0.02, 0), 0.4, 0.02, Color(0.95, 0.7, 0.75)], ["c", Vector3(0, 0.05, 0.1), 0.12, 0.3, Color(0.8, 0.58, 0.3), 0.01, Vector3(80, 0, 0)]]))


func coisas_que_acontecem() -> void:
	acontece("balde virando", Acontecimentos.Tipo.JATO, false, partes([["v", Vector3(-1.1, 0, 0), Vector3(-1.1, 3.2, 0), 0.14, CORAL], ["v", Vector3(1.1, 0, 0), Vector3(1.1, 3.2, 0), 0.14, CORAL], ["v", Vector3(-1.1, 3.1, 0), Vector3(1.1, 3.1, 0), 0.12, AMARELO], ["c", Vector3(0, 2.2, 0.1), 0.45, 0.85, AZUL, 0.65, Vector3(35, 0, 0)]]),
		{"dano": 5.0, "alcance": 2.0, "raio": 2.4, "cor": Color(0.5, 1.0, 0.35), "som": "cuspe", "tom": 0.6}, 1.8)
	for i in 2:
		acontece("boia escapando", Acontecimentos.Tipo.CORRE, false, partes([["c", Vector3(-0.3, 1.05, 0), 1.05, 0.6, CORES[i], -1.0, Vector3(0, 0, -90)], ["c", Vector3(-0.34, 1.05, 0), 0.5, 0.68, ESCURO, -1.0, Vector3(0, 0, -90)]]), {"dano": 5.0, "alcance": 9.0, "raio": 1.2, "som": "impacto"}, 2.0)
	acontece_em("som da festa voltando", Acontecimentos.Tipo.ALARME, Vector3(0, 1.5, -11), 0, Callable(), {"cor": Color(1.0, 0.45, 0.8), "som": "acorde", "chama": true})
	acontece("mosquitos do ralo", Acontecimentos.Tipo.REVOADA, false, partes([["c", Vector3.ZERO, 0.5, 0.05, ESCURO]]), {"cor": Color(0.2, 0.25, 0.15), "som": "cuspe"})
	acontece("guarda-sol caindo", Acontecimentos.Tipo.TOMBA, false, partes([["v", Vector3.ZERO, Vector3(0, 2.7, 0), 0.08, CREME], ["c", Vector3(0, 2.3, 0), 1.5, 0.55, CORAL, 0.05]]), {"dano": 4.0, "alcance": 3.2, "raio": 1.4, "som": "impacto"}, 1.6)


# --- Objetos do parque (tema) ---------------------------------------------------------------------------------------
func objetos_do_tema() -> void:
	var madeira := Color(0.6, 0.44, 0.26)
	var sol: Array = [["v", Vector3(0, 0, 0), Vector3(0.1, 2.3, 0), 0.07, CREME], ["c", Vector3(0.1, 2.0, 0), 1.35, 0.5, null, 0.06], ["c", Vector3(0.1, 1.95, 0), 1.37, 0.06, CREME], ["c", Vector3.ZERO, 0.28, 0.12, ESCURO]]
	for lado: float in [-1.0, 1.0]:
		sol.append_array([["x", Vector3(lado * 1.0, 0.32, 0.15), Vector3(0.6, 0.08, 1.2), CREME], ["x", Vector3(lado * 1.0, 0.6, -0.68), Vector3(0.6, 0.08, 0.7), CREME, Vector3(48, 0, 0)], ["x", Vector3(lado * 1.0, 0.37, 0.2), Vector3(0.5, 0.04, 1.0), null]])
		for z: float in [-0.35, 0.65]:
			sol.append(["x", Vector3(lado * 1.0, 0.15, z), Vector3(0.52, 0.3, 0.07), METAL])
	tema.tipo("guarda-sol e espreguiçadeiras", sol, [CORAL, AZUL, AMARELO], {"folga": 1.9, "solido": Vector3(2.6, 0.4, 1.7)})
	var boias: Array = [["v", Vector3(0, 0, 0), Vector3(0, 1.9, 0), 0.1, METAL], ["c", Vector3.ZERO, 0.4, 0.06, METAL]]
	for i in 6:
		var desvio := Vector3(0.05 * sin(i * 2.0), 0.1 + i * 0.27, 0.05 * cos(i * 2.0))
		boias.append(["c", desvio, 0.62, 0.24, CORES[i % 4], 0.56])
		boias.append(["c", desvio + Vector3(0, 0.2, 0), 0.3, 0.06, CREME])
	tema.tipo("pilha de boias", boias, [Color.WHITE], {"folga": 1.2, "solido": Vector3(1.1, 1.7, 1.1)})
	tema.tipo("placa de profundidade", [["v", Vector3(0, 0, 0), Vector3(0, 2.0, 0), 0.09, METAL], ["x", Vector3(0, 1.75, 0), Vector3(1.0, 0.9, 0.1), CREME], ["x", Vector3(0, 2.1, 0), Vector3(1.02, 0.2, 0.12), null], ["v", Vector3(-0.25, 1.4, 0.08), Vector3(-0.25, 1.92, 0.08), 0.05, ESCURO],
		["v", Vector3(-0.36, 1.52, 0.08), Vector3(-0.25, 1.4, 0.08), 0.05, ESCURO], ["v", Vector3(-0.14, 1.52, 0.08), Vector3(-0.25, 1.4, 0.08), 0.05, ESCURO],
		["x", Vector3(0.18, 1.8, 0.07), Vector3(0.36, 0.08, 0.04), null], ["x", Vector3(0.18, 1.6, 0.07), Vector3(0.36, 0.08, 0.04), null], ["x", Vector3(0.18, 1.43, 0.07), Vector3(0.24, 0.08, 0.04), null]], [AZUL, CORAL])
	var toalhas: Array = [["x", Vector3(0, 0.95, 0), Vector3(1.3, 0.07, 0.7), CREME], ["x", Vector3(0, 0.45, 0), Vector3(1.26, 0.07, 0.66), CREME], ["v", Vector3(-0.6, 0.95, 0), Vector3(-0.6, 1.9, 0), 0.06, METAL], ["v", Vector3(0.6, 0.95, 0), Vector3(0.6, 1.9, 0), 0.06, METAL], ["v", Vector3(-0.6, 1.9, 0), Vector3(0.6, 1.9, 0), 0.06, METAL]]
	for i in 3:
		toalhas.append(["x", Vector3(-0.38 + i * 0.38, 1.55, 0), Vector3(0.32, 0.72, 0.09), CORES[(i + 1) % 4]])
		toalhas.append(["x", Vector3(-0.4 + i * 0.4, 0.58, 0), Vector3(0.34, 0.2, 0.55), CORES[i]])
		toalhas.append(["x", Vector3(-0.4 + i * 0.4, 1.06, 0.02), Vector3(0.34, 0.16, 0.5), CORES[(i + 2) % 4]])
	for x: float in [-0.56, 0.56]:
		for z: float in [-0.26, 0.26]:
			toalhas.append(["v", Vector3(x, 0.05, z), Vector3(x, 0.92, z), 0.06, METAL])
	tema.tipo("carrinho de toalhas", toalhas, [Color.WHITE], {"folga": 1.3, "encostado": true, "solido": Vector3(1.3, 1.1, 0.7)})
	var quiosque: Array = [["x", Vector3(0, 0.55, 0), Vector3(1.9, 1.1, 1.0), null], ["x", Vector3(0, 1.14, 0.08), Vector3(2.1, 0.08, 1.2), CREME], ["c", Vector3(0, 2.25, 0), 1.6, 0.75, Color(0.82, 0.68, 0.38), 0.1], ["x", Vector3(0, 0.6, 0.51), Vector3(1.2, 0.5, 0.05), CREME]]
	for x: float in [-0.88, 0.88]:
		for z: float in [-0.42, 0.42]:
			quiosque.append(["v", Vector3(x, 1.0, z), Vector3(x, 2.35, z), 0.08, madeira])
	for i in 4:
		quiosque.append(["c", Vector3(-0.6 + i * 0.4, 1.18, 0.2), 0.08, 0.24, CORES[i], 0.11])
		quiosque.append(["v", Vector3(-0.6 + i * 0.4, 1.35, 0.2), Vector3(-0.52 + i * 0.4, 1.6, 0.2), 0.025, CREME])
	tema.tipo("quiosque de suco", quiosque, [CORAL, VERDE], {"folga": 2.0, "solido": Vector3(2.0, 1.2, 1.1)})
	tema.tipo("mascote quebrado", [["e", Vector3(0, 0.62, 0), Vector3(0.78, 0.7, 0.72), VERDE], ["e", Vector3(0.15, 1.55, 0.05), Vector3(0.6, 0.55, 0.55), VERDE], ["e", Vector3(-0.05, 1.75, 0.45), Vector3(0.18, 0.2, 0.12), CREME], ["e", Vector3(0.4, 1.72, 0.42), Vector3(0.18, 0.2, 0.12), CREME],
		["e", Vector3(-0.05, 1.74, 0.55), Vector3(0.07, 0.09, 0.05), ESCURO], ["x", Vector3(0.18, 1.35, 0.5), Vector3(0.6, 0.14, 0.12), ESCURO, Vector3(0, 0, -6)], ["x", Vector3(0.05, 1.4, 0.55), Vector3(0.12, 0.1, 0.08), CREME],
		["v", Vector3(-0.7, 0.8, 0), Vector3(-1.05, 1.5, 0.1), 0.22, VERDE], ["v", Vector3(0.72, 0.8, 0), Vector3(0.85, 1.15, 0.1), 0.06, METAL], ["v", Vector3(1.0, 0.14, 0.75), Vector3(1.5, 0.14, 0.35), 0.24, VERDE],
		["x", Vector3(0.5, 0.08, 0.95), Vector3(0.34, 0.1, 0.26), VERDE.darkened(0.2), Vector3(0, 30, 8)], ["x", Vector3(-0.5, 0.06, 1.0), Vector3(0.24, 0.08, 0.3), VERDE.darkened(0.1), Vector3(0, -20, 0)]], [Color.WHITE], {"folga": 1.7, "solido": Vector3(1.5, 1.9, 1.3)})
	var cadeirao: Array = [["x", Vector3(0, 1.75, 0), Vector3(0.95, 0.08, 0.8), null], ["x", Vector3(0, 2.2, -0.38), Vector3(0.95, 0.9, 0.07), null], ["c", Vector3(0.52, 1.95, -0.42), 0.3, 0.1, CREME, -1.0, Vector3(90, 0, 0)]]
	for x: float in [-0.5, 0.5]:
		cadeirao.append_array([["v", Vector3(x * 1.5, 0, 0.6), Vector3(x, 1.75, 0.3), 0.09, CREME], ["v", Vector3(x * 1.5, 0, -0.7), Vector3(x, 1.75, -0.3), 0.09, CREME]])
	for i in 4:
		cadeirao.append(["v", Vector3(-0.72 + 0.05 * i, 0.32 + i * 0.36, 0.55 - 0.06 * i), Vector3(0.72 - 0.05 * i, 0.32 + i * 0.36, 0.55 - 0.06 * i), 0.06, CREME])
	tema.tipo("cadeira de salva-vidas", cadeirao, [CORAL, AMARELO], {"folga": 1.6, "solido": Vector3(1.4, 1.8, 1.3)})
	var toalha: Array = [["x", Vector3(0, 0.03, 0), Vector3(1.1, 0.04, 2.0), null], ["x", Vector3(0, 0.05, 0.6), Vector3(1.1, 0.03, 0.24), CREME], ["x", Vector3(0, 0.05, -0.6), Vector3(1.1, 0.03, 0.24), CREME], ["x", Vector3(-0.75, 0.05, 0.7), Vector3(0.12, 0.05, 0.3), CORAL, Vector3(0, 14, 0)],
		["x", Vector3(-0.95, 0.05, 0.62), Vector3(0.12, 0.05, 0.3), CORAL, Vector3(0, -10, 0)], ["c", Vector3(0.9, 0, 0.3), 0.32, 0.5, AZUL, 0.36], ["c", Vector3(0.9, 0.5, 0.3), 0.37, 0.07, CREME], ["e", Vector3(0.7, 0.3, -0.75), Vector3(0.3, 0.3, 0.3), AMARELO], ["x", Vector3(0.7, 0.3, -0.75), Vector3(0.12, 0.62, 0.12), CREME]]
	tema.tipo("toalha, cooler e chinelo", toalha, [AMARELO, AZUL, VERDE], {"folga": 1.6})
	# Paredes.
	var de_frente := Vector3(90, 0, 0)
	tema.na_parede("boia de parede", [["x", Vector3(0, 1.6, 0.07), Vector3(1.2, 1.4, 0.14), CREME], ["c", Vector3(0, 1.65, 0.14), 0.48, 0.12, CORAL, -1.0, de_frente], ["c", Vector3(0, 1.65, 0.2), 0.26, 0.075, CREME, -1.0, de_frente],
		["x", Vector3(0, 2.06, 0.225), Vector3(0.18, 0.22, 0.09), CREME], ["x", Vector3(0, 1.24, 0.22), Vector3(0.18, 0.22, 0.09), CREME], ["x", Vector3(0, 1.0, 0.16), Vector3(0.9, 0.1, 0.05), ESCURO]])
	var regras: Array = [["x", Vector3(0, 1.7, 0.07), Vector3(1.5, 1.8, 0.14), null], ["x", Vector3(0, 1.62, 0.12), Vector3(1.34, 1.4, 0.08), CREME]]
	for i in 5:
		regras.append(["c", Vector3(-0.48, 2.12 - i * 0.25, 0.16), 0.08, 0.04, CORAL, -1.0, de_frente])
		regras.append(["x", Vector3(0.14, 2.12 - i * 0.25, 0.17), Vector3(0.85 - 0.1 * (i % 3), 0.07, 0.03), ESCURO])
	tema.na_parede("regras da piscina", regras, [AZUL, VERDE])
	tema.na_parede("chuveiros", [["x", Vector3(0, 1.4, 0.07), Vector3(2.0, 2.4, 0.14), AZUL.lightened(0.3)], ["v", Vector3(-0.5, 0.9, 0.18), Vector3(-0.5, 2.3, 0.18), 0.07, METAL], ["v", Vector3(0.5, 0.9, 0.18), Vector3(0.5, 2.3, 0.18), 0.07, METAL], ["v", Vector3(-0.5, 2.3, 0.18), Vector3(-0.5, 2.3, 0.5), 0.06, METAL],
		["v", Vector3(0.5, 2.3, 0.18), Vector3(0.55, 2.15, 0.5), 0.06, METAL], ["c", Vector3(-0.5, 2.18, 0.5), 0.15, 0.1, METAL], ["c", Vector3(0.55, 2.02, 0.5), 0.15, 0.1, METAL], ["c", Vector3(-0.5, 1.1, 0.2), 0.09, 0.07, CORAL, -1.0, de_frente], ["c", Vector3(0.5, 1.1, 0.2), 0.09, 0.07, CORAL, -1.0, de_frente]])
	# Largados na descida da piscina de ondas (a água verde fica no fundo).
	for item: Array in [["pilha de boias", -19.0, -41.0], ["placa de profundidade", -7.0, -40.0], ["mascote quebrado", 4.0, -43.0], ["pilha de boias", 18.0, -42.0],
			["placa de profundidade", 12.0, -49.0], ["pilha de boias", -13.0, -50.0]]:
		tema.por(item[0], Vector3(item[1], -2.6 * (-36.0 - item[2]) / 30.0, item[2]), item[1] * 7.0)
