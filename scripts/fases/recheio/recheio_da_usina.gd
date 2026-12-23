class_name RecheioDaUsina
extends RecheioDaFase
## Usina: turno que nunca bateu o ponto de saída. Grade de passarela vira rampa, cano vira corrimão,
## barreira de concreto vira borda. A imagem forte é o Reator 3, rachado e aceso por dentro.

const AMARELO := Color(0.95, 0.78, 0.12)
const PRETO := Color(0.13, 0.13, 0.14)
const VERDE := Color(0.45, 0.95, 0.3)
const METAL := Color(0.56, 0.6, 0.62)
const BRANCO := Color(0.9, 0.91, 0.86)
const LARANJA := Color(0.92, 0.45, 0.15)
const FERRUGEM := Color(0.5, 0.28, 0.16)
const CORES := [Color(0.95, 0.78, 0.12), Color(0.92, 0.45, 0.15), Color(0.56, 0.6, 0.62), Color(0.3, 0.5, 0.36)]


func nomes_das_linhas() -> PackedStringArray:
	return ["MEIA-VIDA", "HORA EXTRA", "TURNO DA NOITE", "VAZAMENTO CONTROLADO"]


func estrago_dos_cartazes() -> int:
	return 4


func quantos_quebraveis() -> int:
	return 68


func fixos() -> void:
	_rachadura_do_reator(Vector3(-50, 0, 40))
	vista_forte = [Vector3(-34, 5, 68), Vector3(-50, 10.5, 40)]
	# Sala de controle: consoles acesos e o quadro.
	for i in 4:
		movel(Vector3(-17.5 + i * 3.6, 0, -32.6), 0, partes([["x", Vector3(0, 0.5, 0), Vector3(3.2, 1.0, 0.9), METAL.darkened(0.3)], ["x", Vector3(0, 1.15, -0.1), Vector3(3.1, 0.4, 0.6), METAL, Vector3(28, 0, 0)], ["x", Vector3(-0.9, 1.3, 0.12), Vector3(0.6, 0.2, 0.08), VERDE, Vector3(28, 0, 0)], ["x", Vector3(0.1, 1.3, 0.12), Vector3(0.3, 0.2, 0.08), null, Vector3(28, 0, 0)], ["x", Vector3(0.9, 1.3, 0.12), Vector3(0.6, 0.2, 0.08), PRETO, Vector3(28, 0, 0)]], CORES), Vector3(3.2, 1.2, 0.9), i)
	letreiro(Vector3(-12, 4.4, -33.6), 0, "DIAS SEM ACIDENTE: 0", 90, Color(1.0, 0.4, 0.25))
	achado(Vector3(-3.4, 0, -31.0), -90, AchadoDoLugar.Tipo.ARMARIO, "MANUAL: PÁGINA 1 DE 0")
	situacao(Vector3(-14, 0, -31.4), 180, "preso")
	situacao(Vector3(-6, 0, -25), 30, "bobo")
	# Laboratório: bancada com tubos verdes.
	movel(Vector3(-13.5, 0, -2.4), 0, partes([["x", Vector3(0, 0.45, 0), Vector3(6.0, 0.9, 1.0), BRANCO], ["c", Vector3(-2.2, 0.9, 0), 0.16, 0.7, VERDE], ["c", Vector3(-1.6, 0.9, 0.1), 0.12, 0.45, VERDE], ["c", Vector3(-0.8, 0.9, 0), 0.3, 0.4, Color(0.7, 0.85, 0.8), 0.08], ["x", Vector3(0.9, 1.1, 0), Vector3(0.6, 0.45, 0.4), METAL], ["c", Vector3(2.2, 0.9, 0), 0.2, 0.55, AMARELO]]), Vector3(6.0, 1.0, 1.0))
	pista.ledge(Vector3(-17, 0, 3), Vector3(-10.5, 0, 3), 0.45, 0.8, BRANCO.darkened(0.15))
	achado(Vector3(-18.8, 0, -0.4), 90, AchadoDoLugar.Tipo.GELADEIRA, "INGREDIENTE SECRETO: RATO")
	situacao(Vector3(-12.4, 0, -1.2), 180, "fucando")
	# Vestiário: armários de turno.
	for i in 6:
		movel(Vector3(48.0 + i * 1.1, 0, 37.0), 180, partes([["x", Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 0.6), METAL.darkened(0.1 * (i % 2))], ["x", Vector3(0, 1.6, 0.31), Vector3(0.5, 0.2, 0.02), null], ["x", Vector3(0.32, 1.0, 0.32), Vector3(0.05, 0.18, 0.04), PRETO]], CORES), Vector3(1.05, 2.0, 0.6), i)
	pista.ledge(Vector3(48, 0, 32.4), Vector3(55, 0, 32.4), 0.45, 0.7, AMARELO.darkened(0.1))
	achado(Vector3(58.6, 0, 34.4), -90, AchadoDoLugar.Tipo.ARMARIO, "O JALECO ANDA SOZINHO")
	situacao(Vector3(51, 0, 33.2), 0, "sentado")
	# Duto: anéis por dentro e corrimão no meio.
	for i in 4:
		movel(Vector3(-17.0 + i * 4.6, 0, -66), 90, partes([["x", Vector3(-2.3, 1.9, 0), Vector3(0.2, 3.7, 0.4), null], ["x", Vector3(2.3, 1.9, 0), Vector3(0.2, 3.7, 0.4), null], ["x", Vector3(0, 3.6, 0), Vector3(4.8, 0.2, 0.4), null]], [AMARELO, PRETO]), Vector3.ZERO, i)
	pista.corrimao(Vector3(-15, 0, -66), Vector3(-5, 0, -66), 0.5)
	achado(Vector3(-10, 0, -68.0), 0, AchadoDoLugar.Tipo.MOCHILA, "SE ACHOU ISSO, VOLTE")
	situacao(Vector3(-4, 0, -64.4), 180, "parede")


func _rachadura_do_reator(c: Vector3) -> void:
	var brilho := pista._malha_brilho(VERDE, 3.0)
	for lado: Array in [[60.0, 1.0], [150.0, 0.8], [-60.0, 0.9]]:
		var a := deg_to_rad(lado[0])
		var antes := c + Vector3(sin(a), 0, cos(a)) * 14.12 + Vector3(0, 1.0, 0)
		for k in 6:
			a += (0.09 if k % 2 == 0 else -0.05) * float(lado[1])
			var p := c + Vector3(sin(a), 0, cos(a)) * 14.12 + Vector3(0, 1.0 + (k + 1) * 2.1, 0)
			brilho.viga(antes, p, Vector2(0.5 - k * 0.05, 0.3), Color.WHITE)
			antes = p
	for i in 5:
		var a := TAU * i / 5.0
		pista.malha.viga(c + Vector3(cos(a) * 9.0, 20.5, sin(a) * 9.0), c + Vector3(cos(a) * 11.0, 25.0 + i % 3, sin(a) * 11.0), Vector2(0.4, 0.4), FERRUGEM)
	pista.luz(c + Vector3(12, 6, 16), VERDE, 20.0, 1.8)


## Pedaço de passarela de grade tombado.
func rampa(p: Vector3, rot: float) -> void:
	pista.rampa(p, rot, 3.0, 3.0, 0.95, METAL.darkened(0.25), METAL, ConstrutorDeCenario.MAT_CHAPA)
	for lado: float in [-1.0, 1.0]:
		miuda.caixa(pista._transformacao(p, rot) * Vector3(lado * 1.45, 0.06, 0.1), Vector3(0.12, 0.1, 0.6), AMARELO, Vector3(0, rot, 0))


func trilho(a: Vector3, b: Vector3) -> void:
	pista.corrimao(a, b, 0.5)
	pista.malha.viga(a + Vector3(0, 0.28, 0), b + Vector3(0, 0.28, 0), Vector2(0.16, 0.16), FERRUGEM)
	pista.malha.cilindro(a.lerp(b, 0.5), 0.1, 0.5, 6, LARANJA)


## Barreira de concreto com faixa de aviso.
func borda(a: Vector3, b: Vector3) -> void:
	pista.ledge(a, b, 0.48, 0.85, Color(0.62, 0.62, 0.57))
	var rot := rad_to_deg(atan2(b.x - a.x, b.z - a.z))
	for i in 6:
		miuda.caixa(a.lerp(b, (i + 0.5) / 6.0) + Vector3(0, 0.3, 0), Vector3(0.88, 0.14, 0.5), AMARELO if i % 2 == 0 else PRETO, Vector3(0, rot, 0))


func salto(p: Vector3, rot: float) -> void:
	lombada(p, rot, 0.62, Color(0.85, 0.7, 0.16), ConstrutorDeCenario.MAT_CHAPA)


func _tipo(nome: String, lista: Array, cor: Color, som := "impacto", tom := 1.2) -> void:
	var m := MalhaLowPoly.new()
	partes(lista).call(m, 0)
	quebraveis.tipo(nome, m, cor, som, tom)


func coisas_que_quebram() -> void:
	_tipo("lata sem rótulo", [["c", Vector3.ZERO, 0.2, 0.42, METAL], ["c", Vector3(0.38, 0, 0.1), 0.2, 0.42, METAL.lightened(0.1)], ["c", Vector3(0.18, 0.42, 0.05), 0.2, 0.42, METAL.darkened(0.1)]], METAL, "lata_abrindo", 1.0)
	_tipo("caixa de amostra", [["x", Vector3(0, 0.25, 0), Vector3(0.7, 0.5, 0.5), BRANCO], ["c", Vector3(-0.18, 0.5, 0), 0.07, 0.25, VERDE], ["c", Vector3(0, 0.5, 0), 0.07, 0.25, VERDE], ["c", Vector3(0.18, 0.5, 0), 0.07, 0.25, AMARELO]], VERDE, "impacto_forte", 2.0)
	_tipo("tambor pequeno", [["c", Vector3.ZERO, 0.32, 0.8, AMARELO], ["c", Vector3(0, 0.3, 0), 0.33, 0.18, PRETO], ["c", Vector3(0, 0.8, 0), 0.28, 0.03, PRETO]], AMARELO, "impacto", 0.7)
	_tipo("cavalete de aviso", [["x", Vector3(0, 0.75, 0), Vector3(1.0, 0.22, 0.05), LARANJA], ["x", Vector3(0, 0.45, 0), Vector3(1.0, 0.16, 0.05), BRANCO], ["v", Vector3(-0.42, 0, 0.2), Vector3(-0.42, 0.85, 0), 0.05, PRETO], ["v", Vector3(0.42, 0, 0.2), Vector3(0.42, 0.85, 0), 0.05, PRETO], ["v", Vector3(-0.42, 0, -0.2), Vector3(-0.42, 0.85, 0), 0.05, PRETO], ["v", Vector3(0.42, 0, -0.2), Vector3(0.42, 0.85, 0), 0.05, PRETO]], LARANJA, "impacto", 1.4)


func enfeites() -> void:
	enfeite("jaleco no gancho", 6, true, partes([["v", Vector3.ZERO, Vector3(0, 1.8, 0), 0.06, METAL], ["x", Vector3(0, 1.2, 0.065), Vector3(0.55, 1.0, 0.16), BRANCO], ["x", Vector3(-0.34, 1.3, 0.05), Vector3(0.14, 0.75, 0.14), BRANCO, Vector3(0, 0, -8)], ["x", Vector3(0.34, 1.3, 0.05), Vector3(0.14, 0.75, 0.14), BRANCO, Vector3(0, 0, 8)], ["x", Vector3(0.12, 1.4, 0.15), Vector3(0.14, 0.1, 0.02), null]], CORES))
	for i in 3:
		var p := vaga(true, 1.2)
		if p != Vector3.INF:
			var rot := de_costas(p)
			enfeite_em("quadro de dias sem acidente", p, rot, partes([["v", Vector3(-0.8, 0, 0), Vector3(-0.8, 2.2, 0), 0.08, METAL], ["v", Vector3(0.8, 0, 0), Vector3(0.8, 2.2, 0), 0.08, METAL], ["x", Vector3(0, 1.6, 0.04), Vector3(1.9, 1.1, 0.06), Color(0.15, 0.35, 0.22)]]))
			letreiro(p + pista._transformacao(Vector3.ZERO, rot).basis.z * 0.14 + Vector3(0, 1.6, 0), rot, "DIAS SEM\nACIDENTE: 0", 34, BRANCO)
	enfeite("máscara de gás", 6, false, partes([["e", Vector3(0, 0.15, 0), Vector3(0.18, 0.16, 0.16), PRETO], ["c", Vector3(0, 0.1, 0.12), 0.09, 0.14, METAL, -1.0, Vector3(80, 0, 0)], ["x", Vector3(-0.08, 0.2, 0.13), Vector3(0.09, 0.08, 0.04), VERDE], ["x", Vector3(0.08, 0.2, 0.13), Vector3(0.09, 0.08, 0.04), VERDE]]))
	enfeite("capacete de obra", 7, false, partes([["e", Vector3(0, 0.1, 0), Vector3(0.18, 0.15, 0.2), null], ["x", Vector3(0, 0.06, 0.08), Vector3(0.3, 0.03, 0.4), null]], CORES))
	enfeite("válvula gigante", 5, true, partes([["c", Vector3.ZERO, 0.22, 1.1, FERRUGEM], ["c", Vector3(0, 1.1, 0), 0.5, 0.1, null], ["c", Vector3(0, 1.16, 0), 0.3, 0.06, PRETO], ["x", Vector3(0, 1.22, 0), Vector3(0.9, 0.06, 0.1), null]], [Color(0.86, 0.2, 0.15), AMARELO]), Vector3(0.6, 1.2, 0.6))
	enfeite("bota de borracha", 7, false, partes([["x", Vector3(0, 0.08, 0.08), Vector3(0.16, 0.15, 0.36), null], ["x", Vector3(0, 0.3, -0.04), Vector3(0.16, 0.36, 0.18), null]], [AMARELO, PRETO]))
	enfeite("prancheta de ronda", 7, false, partes([["x", Vector3(0, 0.03, 0), Vector3(0.34, 0.02, 0.48), FERRUGEM], ["x", Vector3(0, 0.045, 0.02), Vector3(0.28, 0.01, 0.4), BRANCO], ["x", Vector3(0, 0.055, -0.2), Vector3(0.12, 0.03, 0.05), METAL]]))
	enfeite("medidor de radiação", 5, true, partes([["v", Vector3.ZERO, Vector3(0, 1.3, 0), 0.08, METAL], ["x", Vector3(0, 1.45, 0.05), Vector3(0.6, 0.5, 0.2), AMARELO], ["x", Vector3(0, 1.5, 0.16), Vector3(0.44, 0.26, 0.02), BRANCO], ["v", Vector3(0, 1.4, 0.18), Vector3(0.16, 1.58, 0.18), 0.03, Color(0.85, 0.15, 0.1)]]))
	enfeite("carretel de cabo", 5, true, partes([["c", Vector3(0, 0.55, -0.4), 0.55, 0.08, FERRUGEM, -1.0, Vector3(90, 0, 0)], ["c", Vector3(0, 0.55, -0.32), 0.34, 0.6, PRETO, -1.0, Vector3(90, 0, 0)], ["c", Vector3(0, 0.55, 0.28), 0.55, 0.08, FERRUGEM, -1.0, Vector3(90, 0, 0)]]), Vector3(1.0, 1.1, 0.8), 1.0)
	enfeite("lava-olhos", 4, true, partes([["v", Vector3.ZERO, Vector3(0, 1.1, 0), 0.1, VERDE.darkened(0.4)], ["c", Vector3(0, 1.0, 0.1), 0.2, 0.14, METAL, 0.34], ["v", Vector3(0, 1.1, 0), Vector3(0, 2.4, 0), 0.07, VERDE.darkened(0.4)], ["c", Vector3(0, 2.3, 0.3), 0.24, 0.08, AMARELO]]))
	enfeite("palete de lata", 5, true, partes([["x", Vector3(0, 0.08, 0), Vector3(1.2, 0.14, 1.0), FERRUGEM], ["c", Vector3(-0.35, 0.15, -0.2), 0.2, 0.42, METAL], ["c", Vector3(0.1, 0.15, -0.2), 0.2, 0.42, METAL], ["c", Vector3(-0.3, 0.15, 0.25), 0.2, 0.42, METAL], ["c", Vector3(0.15, 0.15, 0.25), 0.2, 0.42, VERDE], ["c", Vector3(-0.1, 0.57, 0), 0.2, 0.42, METAL]]), Vector3(1.2, 0.5, 1.0), 1.1)
	enfeite("cano solto", 7, true, partes([["v", Vector3(-0.9, 0.12, 0), Vector3(0.9, 0.12, 0.1), 0.22, null], ["v", Vector3(-0.6, 0.12, 0.3), Vector3(0.8, 0.12, 0.45), 0.18, FERRUGEM]], CORES))
	enfeite("poça que brilha", 7, false, partes([["c", Vector3(0, 0.02, 0), 0.6, 0.02, VERDE], ["c", Vector3(0.6, 0.02, 0.3), 0.28, 0.02, VERDE]]))


func coisas_que_acontecem() -> void:
	for i in 2:
		acontece("cano estourando", Acontecimentos.Tipo.JATO, true, partes([["v", Vector3(-1.4, 1.1, -0.4), Vector3(1.4, 1.1, -0.4), 0.4, FERRUGEM], ["v", Vector3(-1.2, 0, -0.4), Vector3(-1.2, 1.1, -0.4), 0.25, METAL], ["v", Vector3(1.2, 0, -0.4), Vector3(1.2, 1.1, -0.4), 0.25, METAL], ["c", Vector3(0, 1.1, -0.3), 0.16, 0.3, VERDE, 0.24, Vector3(90, 0, 0)]]),
			{"dano": 7.0, "alcance": 3.2, "raio": 2.2, "cor": VERDE, "som": "cuspe", "tom": 0.5}, 1.8)
	acontece("carrinho da esteira", Acontecimentos.Tipo.CORRE, false, partes([["x", Vector3(0, 0.7, 0), Vector3(1.3, 0.8, 1.8), AMARELO.darkened(0.1)], ["x", Vector3(0, 1.0, 0), Vector3(1.1, 0.3, 1.6), PRETO], ["c", Vector3(-0.4, 1.0, 0.3), 0.22, 0.45, METAL], ["c", Vector3(0.3, 1.0, -0.2), 0.22, 0.45, METAL], ["c", Vector3(0.2, 1.0, 0.5), 0.22, 0.45, VERDE]]), {"dano": 6.0, "alcance": 9.0, "raio": 1.3, "som": "batida_viatura"}, 2.0)
	acontece_em("luz de alerta", Acontecimentos.Tipo.ALARME, Vector3(-12, 5.8, -21), 0, Callable(), {"cor": Color(1.0, 0.25, 0.1), "som": "sirene", "chama": true})
	acontece("comporta batendo", Acontecimentos.Tipo.VAIVEM, true, partes([["v", Vector3.ZERO, Vector3(0, 2.2, 0), 0.16, PRETO], ["x", Vector3(0.75, 1.1, 0), Vector3(1.4, 2.0, 0.12), AMARELO], ["x", Vector3(0.75, 1.1, 0.07), Vector3(0.3, 2.0, 0.03), PRETO, Vector3(0, 0, 30)]]), {"som": "impacto_grave", "graus": 75.0}, 1.6)
	acontece("relatórios voando", Acontecimentos.Tipo.REVOADA, false, partes([["x", Vector3(0, 0.05, 0), Vector3(0.4, 0.1, 0.5), BRANCO]]), {"cor": BRANCO, "som": "manobra"})


# --- Objetos da usina (tema) ----------------------------------------------------------------------------------------
func objetos_do_tema() -> void:
	var vermelho := Color(0.8, 0.15, 0.12)
	var de_frente := Vector3(90, 0, 0)
	var deitado := Vector3(0, 0, -90)
	var barris: Array = []
	for o: Vector3 in [Vector3(-0.62, 0, 0), Vector3(0.1, 0, -0.3), Vector3(0.72, 0, 0.2), Vector3(0.02, 0.92, 0)]:
		barris.append_array([["c", o, 0.34, 0.9, null], ["c", o + Vector3(0, 0.3, 0), 0.355, 0.28, PRETO], ["c", o + Vector3(0, 0.88, 0), 0.3, 0.05, METAL], ["x", o + Vector3(0, 0.44, 0.35), Vector3(0.2, 0.2, 0.04), AMARELO, Vector3(0, 0, 45)]])
	barris.append(["c", Vector3(0.5, 0.01, 0.8), 0.65, 0.04, VERDE])
	tema.tipo("barris tóxicos", barris, [AMARELO, LARANJA], {"folga": 1.5, "solido": Vector3(1.8, 1.3, 1.1)})
	var perigo: Array = [["v", Vector3(-0.5, 0, 0), Vector3(-0.5, 1.6, 0), 0.08, METAL], ["v", Vector3(0.5, 0, 0), Vector3(0.5, 1.6, 0), 0.08, METAL], ["x", Vector3(0, 1.7, 0), Vector3(1.4, 1.3, 0.1), AMARELO], ["c", Vector3(0, 1.75, 0.04), 0.1, 0.06, PRETO, -1.0, de_frente], ["x", Vector3(0, 1.17, 0.06), Vector3(1.1, 0.12, 0.04), PRETO]]
	for i in 3:
		var a := TAU * i / 3.0 + PI / 2.0
		perigo.append(["x", Vector3(cos(a) * 0.29, 1.75 + sin(a) * 0.29, 0.06), Vector3(0.3, 0.3, 0.04), PRETO, Vector3(0, 0, rad_to_deg(a) + 45)])
	tema.tipo("placa de radiação", perigo, [Color.WHITE], {"folga": 1.1})
	var painel: Array = [["x", Vector3(0, 1.0, 0), Vector3(1.8, 2.0, 0.6), METAL.darkened(0.25)], ["x", Vector3(0, 0.55, 0.3), Vector3(1.6, 0.8, 0.06), METAL], ["x", Vector3(-0.42, 1.45, 0.3), Vector3(0.7, 0.6, 0.06), PRETO]]
	for i in 3:
		painel.append(["c", Vector3(0.2 + i * 0.26, 1.58, 0.3), 0.1, 0.05, BRANCO, -1.0, de_frente])
		painel.append(["v", Vector3(0.2 + i * 0.26, 1.2, 0.33), Vector3(0.2 + i * 0.26, 1.36, 0.42), 0.05, LARANJA])
	tema.tipo("painel elétrico", painel, [Color.WHITE], {"folga": 1.4, "encostado": true, "solido": Vector3(1.8, 2.0, 0.6),
		"brilho": [[Vector3(-0.42, 1.45, 0.345), Vector3(0.6, 0.06, 0.02), Color(0.3, 1.0, 0.35)], [Vector3(-0.42, 1.6, 0.345), Vector3(0.6, 0.03, 0.02), Color(0.3, 1.0, 0.35)], [Vector3(0.72, 1.82, 0.31), Vector3(0.1, 0.1, 0.04), Color(1.0, 0.25, 0.15)], [Vector3(0.52, 1.82, 0.31), Vector3(0.1, 0.1, 0.04), Color(1.0, 0.75, 0.2)]]})
	var empilhadeira: Array = [["x", Vector3(0, 0.65, -0.3), Vector3(1.1, 0.7, 1.7), null], ["x", Vector3(0, 0.95, -0.9), Vector3(1.0, 0.5, 0.5), PRETO], ["x", Vector3(0, 1.08, -0.2), Vector3(0.6, 0.14, 0.5), PRETO], ["x", Vector3(0, 1.36, -0.45), Vector3(0.6, 0.5, 0.12), PRETO], ["x", Vector3(0, 2.1, -0.3), Vector3(1.1, 0.08, 1.3), null],
		["v", Vector3(0, 0.95, 0.25), Vector3(0, 1.4, 0.05), 0.06, PRETO], ["x", Vector3(0, 0.62, 1.35), Vector3(1.1, 0.1, 1.1), Color(0.62, 0.46, 0.28)], ["x", Vector3(0, 0.98, 1.35), Vector3(0.9, 0.62, 0.85), METAL.darkened(0.1)]]
	for x: float in [-0.5, 0.5]:
		empilhadeira.append_array([["v", Vector3(x, 0.9, -0.9), Vector3(x, 2.1, -0.85), 0.08, PRETO], ["v", Vector3(x, 0.9, 0.4), Vector3(x, 2.1, 0.25), 0.08, PRETO], ["v", Vector3(x * 0.6, 0.1, 0.68), Vector3(x * 0.6, 2.4, 0.68), 0.12, METAL.darkened(0.3)], ["x", Vector3(x * 0.6, 0.5, 1.3), Vector3(0.14, 0.06, 1.2), METAL]])
		for z: float in [-0.85, 0.3]:
			empilhadeira.append(["c", Vector3(x * 1.05 - 0.11, 0.3, z), 0.3, 0.22, PRETO, -1.0, deitado])
	tema.tipo("empilhadeira", empilhadeira, [AMARELO, LARANJA], {"folga": 2.0, "solido": Vector3(1.2, 2.0, 3.0)})
	var carrinho: Array = [["x", Vector3(0, 0.28, 0), Vector3(0.8, 0.07, 1.4), METAL], ["v", Vector3(-0.35, 0.28, -0.68), Vector3(-0.35, 1.15, -0.95), 0.06, null], ["v", Vector3(0.35, 0.28, -0.68), Vector3(0.35, 1.15, -0.95), 0.06, null], ["v", Vector3(-0.35, 1.15, -0.95), Vector3(0.35, 1.15, -0.95), 0.06, null],
		["c", Vector3(0, 0.32, 0.25), 0.33, 0.85, AMARELO], ["c", Vector3(0, 0.6, 0.25), 0.345, 0.26, PRETO], ["x", Vector3(0, 0.5, -0.35), Vector3(0.6, 0.36, 0.36), Color(0.3, 0.5, 0.36)]]
	for x: float in [-0.42, 0.35]:
		for z: float in [-0.5, 0.5]:
			carrinho.append(["c", Vector3(x, 0.13, z), 0.13, 0.07, PRETO, -1.0, deitado])
	tema.tipo("carrinho com barril", carrinho, [LARANJA, Color(0.3, 0.5, 0.6)], {"folga": 1.4, "solido": Vector3(0.8, 1.1, 1.5)})
	var canos: Array = []
	for i in 3:
		var x := -0.7 + i * 0.7
		var alto := 1.2 + 0.3 * i
		var cor: Color = [FERRUGEM, METAL, LARANJA][i]
		canos.append_array([["c", Vector3(x, 0, 0), 0.2, alto + 0.1, cor], ["c", Vector3(x, 0.5, 0), 0.27, 0.12, METAL.darkened(0.3)], ["c", Vector3(x, alto, -0.2), 0.2, 1.1, cor, -1.0, de_frente], ["c", Vector3(x, alto, 0.55), 0.27, 0.12, METAL.darkened(0.3), -1.0, de_frente]])
	canos.append_array([["v", Vector3(0, 0.95, 0.2), Vector3(0, 0.95, 0.45), 0.07, METAL], ["c", Vector3(0, 0.95, 0.45), 0.26, 0.05, vermelho, -1.0, de_frente], ["x", Vector3(0, 1.0, -0.05), Vector3(2.1, 0.1, 0.1), METAL.darkened(0.2)]])
	tema.tipo("tubulação", canos, [Color.WHITE], {"folga": 1.6, "encostado": true, "solido": Vector3(2.0, 1.8, 1.0)})
	var cabide: Array = [["v", Vector3(-1.1, 0, 0), Vector3(-1.1, 2.1, 0), 0.08, METAL], ["v", Vector3(1.1, 0, 0), Vector3(1.1, 2.1, 0), 0.08, METAL], ["v", Vector3(-1.1, 2.1, 0), Vector3(1.1, 2.1, 0), 0.08, METAL], ["x", Vector3(-1.1, 0.04, 0), Vector3(0.12, 0.08, 0.7), METAL], ["x", Vector3(1.1, 0.04, 0), Vector3(0.12, 0.08, 0.7), METAL]]
	for i in 3:
		var x := -0.68 + i * 0.68
		var capacete: Color = [AMARELO, BRANCO, LARANJA][i]
		cabide.append_array([["x", Vector3(x, 1.5, 0), Vector3(0.46, 0.7, 0.2), null], ["x", Vector3(x - 0.12, 0.85, 0), Vector3(0.18, 0.7, 0.18), null], ["x", Vector3(x + 0.12, 0.85, 0), Vector3(0.18, 0.7, 0.18), null], ["v", Vector3(x - 0.2, 1.8, 0), Vector3(x - 0.36, 1.15, 0.05), 0.13, null],
			["v", Vector3(x + 0.2, 1.8, 0), Vector3(x + 0.36, 1.15, 0.05), 0.13, null], ["x", Vector3(x, 1.5, 0.02), Vector3(0.48, 0.07, 0.2), BRANCO], ["e", Vector3(x, 2.24, 0), Vector3(0.19, 0.15, 0.22), capacete], ["x", Vector3(x, 2.18, 0.1), Vector3(0.36, 0.04, 0.34), capacete]])
	tema.tipo("cabideiro de macacão", cabide, [AMARELO, LARANJA], {"folga": 1.5, "encostado": true, "solido": Vector3(2.3, 2.1, 0.5)})
	var barreira: Array = [["x", Vector3(0, 0.9, 0), Vector3(2.2, 0.3, 0.08), BRANCO], ["x", Vector3(0, 0.45, 0), Vector3(2.2, 0.2, 0.08), BRANCO], ["c", Vector3(-0.9, 1.05, 0), 0.1, 0.18, LARANJA], ["c", Vector3(0.9, 1.05, 0), 0.1, 0.18, LARANJA]]
	for i in 5:
		barreira.append(["x", Vector3(-0.88 + i * 0.44, 0.9, 0), Vector3(0.2, 0.33, 0.12), vermelho])
	for x: float in [-0.9, 0.9]:
		barreira.append_array([["v", Vector3(x, 0, -0.35), Vector3(x, 1.05, 0), 0.07, METAL], ["v", Vector3(x, 0, 0.35), Vector3(x, 1.05, 0), 0.077, METAL]])
	tema.tipo("barreira com sinal", barreira, [Color.WHITE], {"folga": 1.4, "solido": Vector3(2.2, 1.0, 0.5), "brilho": [[Vector3(-0.9, 1.26, 0), Vector3(0.12, 0.05, 0.12), Color(1.0, 0.45, 0.1)], [Vector3(0.9, 1.26, 0), Vector3(0.12, 0.05, 0.12), Color(1.0, 0.45, 0.1)]]})
	# Paredes.
	var quadro: Array = [["x", Vector3(0, 1.6, 0.1), Vector3(1.9, 1.5, 0.2), METAL.darkened(0.3)], ["x", Vector3(0, 1.6, 0.18), Vector3(1.7, 1.3, 0.08), PRETO]]
	var luzes: Array = []
	for i in 8:
		quadro.append(["x", Vector3(-0.6 + (i % 4) * 0.4, 1.3 + (i / 4) * 0.3, 0.23), Vector3(0.2, 0.16, 0.06), [LARANJA, BRANCO, METAL][i % 3]])
	for i in 4:
		luzes.append([Vector3(-0.55 + i * 0.35, 2.05, 0.235), Vector3(0.12, 0.12, 0.04), [Color(1.0, 0.25, 0.15), Color(0.3, 1.0, 0.35), Color(1.0, 0.75, 0.2), Color(0.3, 1.0, 0.35)][i]])
	tema.na_parede("painel com luzes", quadro, [Color.WHITE], {"brilho": luzes})
	var na_parede: Array = []
	for i in 3:
		na_parede.append(["v", Vector3(-1.4, 2.0 + i * 0.28, 0.16), Vector3(1.4, 2.0 + i * 0.28, 0.16), 0.17, [FERRUGEM, METAL, LARANJA][i]])
	for x: float in [-1.0, 1.0]:
		na_parede.append(["x", Vector3(x, 2.28, 0.14), Vector3(0.12, 0.95, 0.28), PRETO])
	na_parede.append_array([["v", Vector3(0.3, 2.0, 0.16), Vector3(0.3, 0.7, 0.16), 0.14, FERRUGEM], ["c", Vector3(0.3, 1.3, 0.24), 0.2, 0.05, vermelho, -1.0, de_frente]])
	tema.na_parede("canos na parede", na_parede)
	tema.na_parede("aviso de emergência", [["x", Vector3(0, 1.7, 0.07), Vector3(1.2, 1.5, 0.14), AMARELO], ["x", Vector3(0, 2.2, 0.12), Vector3(1.05, 0.3, 0.08), PRETO], ["x", Vector3(0, 1.75, 0.13), Vector3(0.4, 0.4, 0.06), PRETO, Vector3(0, 0, 45)], ["x", Vector3(0, 1.3, 0.12), Vector3(0.9, 0.08, 0.07), PRETO], ["x", Vector3(0, 1.14, 0.12), Vector3(0.7, 0.08, 0.07), PRETO]])
