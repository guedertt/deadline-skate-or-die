class_name RecheioDoMetro
extends RecheioDaFase
## Metrô Linha Final: hora do rush interrompida. Bancos de estação viram borda, barras de vagão viram
## corrimão, piso tátil amarelo marca as linhas. A imagem forte é o vagão pendurado sobre a vala.

const AZUL := Color(0.14, 0.32, 0.72)
const AMARELO := Color(0.95, 0.8, 0.15)
const VERMELHO := Color(0.86, 0.24, 0.18)
const CINZA := Color(0.6, 0.62, 0.66)
const ESCURO := Color(0.16, 0.17, 0.2)
const PAPEL := Color(0.9, 0.88, 0.8)
const CORES := [Color(0.14, 0.32, 0.72), Color(0.95, 0.8, 0.15), Color(0.86, 0.24, 0.18), Color(0.3, 0.62, 0.4)]
const P := -5.0


func nomes_das_linhas() -> PackedStringArray:
	return ["LINHA AMARELA", "BALDEAÇÃO", "HORA DO RUSH", "FORA DE OPERAÇÃO"]


func estrago_dos_cartazes() -> int:
	return 2


func quantos_quebraveis() -> int:
	return 60


func fixos() -> void:
	_vagao_pendurado(20.0)
	vista_forte = [Vector3(-3, 5.5, 15), Vector3(20, 5.0, -2)]
	# Bilheteria: guichês e fila.
	for x: float in [-8.0, 8.0]:
		movel(Vector3(x, 0, -52.6), 0, partes([["x", Vector3(0, 0.55, 0), Vector3(4.4, 1.1, 0.8), AZUL], ["x", Vector3(0, 1.8, -0.1), Vector3(4.4, 1.3, 0.06), Color(0.3, 0.42, 0.46)], ["x", Vector3(0, 2.6, 0), Vector3(4.6, 0.3, 0.9), AMARELO], ["x", Vector3(-1.1, 1.5, 0.02), Vector3(0.08, 0.8, 0.1), CINZA], ["x", Vector3(1.1, 1.5, 0.02), Vector3(0.08, 0.8, 0.1), CINZA]]), Vector3(4.4, 2.6, 0.9))
	letreiro(Vector3(0, 3.6, -53.7), 0, "PASSAGEM: 1 CÉREBRO", 70, AMARELO)
	achado(Vector3(-3.6, 0, -52.8), 0, AchadoDoLugar.Tipo.CAIXA_REGISTRADORA, "SEM TROCO PRA 50")
	situacao(Vector3(8, 0, -51.4), 180, "preso")
	situacao(Vector3(-4.4, 0, -46.8), 0, "preso")
	situacao(Vector3(4.6, 0, -46.8), 0, "preso")
	# Cabine do operador, na plataforma.
	movel(Vector3(71.5, P, -18.2), 0, partes([["x", Vector3(0, 0.5, 0), Vector3(4.0, 1.0, 0.8), ESCURO], ["x", Vector3(0, 1.1, -0.1), Vector3(3.8, 0.3, 0.6), CINZA, Vector3(24, 0, 0)], ["x", Vector3(-1.2, 1.3, 0.1), Vector3(0.14, 0.14, 0.1), VERMELHO], ["x", Vector3(-0.8, 1.3, 0.1), Vector3(0.14, 0.14, 0.1), AMARELO], ["x", Vector3(0.6, 1.3, 0.1), Vector3(1.0, 0.14, 0.1), Color(0.3, 0.9, 0.4)]]), Vector3(4.0, 1.2, 0.8))
	achado(Vector3(72.9, P, -14.6), -90, AchadoDoLugar.Tipo.ARMARIO, "O TREM NÃO TEM FREIO, RELAXA")
	# Vagão: bancos de fora a fora (dão grind) e as barras.
	for lado: float in [-1.0, 1.0]:
		pista.ledge(Vector3(-50.4, 0, 27 + lado * 1.9), Vector3(-43.6 if lado > 0 else -44.4, 0, 27 + lado * 1.9), 0.5, 0.7, CORES[1 if lado > 0 else 0])
	for x: float in [-49.0, -44.0, -39.0]:
		movel(Vector3(x, 0, 27), 0, partes([["v", Vector3.ZERO, Vector3(0, 4.0, 0), 0.07, AMARELO]]))
	achado(Vector3(-37.4, 0, 28.8), 180, AchadoDoLugar.Tipo.MOCHILA, "PERDI O PONTO")
	situacao(Vector3(-46, 0, 28.6), 180, "sentado")
	situacao(Vector3(-49, 0, 25.4), 0, "sentado")
	# Túnel de serviço.
	achado(Vector3(-9, P, -25.7), 0, AchadoDoLugar.Tipo.GELADEIRA, "MARMITA DE 1998")
	situacao(Vector3(-15, P, -25.6), 180, "parede")
	pista.corrimao(Vector3(-22, P, -23.4), Vector3(-13, P, -23.4), 0.5)
	pista.corrimao(Vector3(-5, P, -23.4), Vector3(3, P, -23.4), 0.5)
	# Plataformas (o preenchimento automático só cuida da rua).
	for x: float in [-56.0, 14.0]:
		movel(Vector3(x, P, 13), 90, _banco_de_estacao(), Vector3(3.2, 0.5, 0.6))
	movel(Vector3(-60, P, -16), 0, _mapa_de_linhas(), Vector3(2.6, 2.2, 0.2))
	movel(Vector3(28, P, 17.4), 180, _mapa_de_linhas(), Vector3(2.6, 2.2, 0.2), 1)
	for x: float in [-66.0, -44.0, 36.0]:
		movel(Vector3(x, P, 18.6), 180, _maquina_de_recarga(), Vector3(0.9, 1.9, 0.7), absi(int(x)))
	situacao(Vector3(14.8, P, 14), 90, "sentado")


func _vagao_pendurado(x: float) -> void:
	var m := pista.malha
	for z: float in [-22.6, 22.6]:
		for d: float in [-1.6, 1.6]:
			m.viga(Vector3(x + d, 0, z), Vector3(x, 15.0, z), Vector2(0.45, 0.45), AMARELO.darkened(0.15))
		pista.colisao_caixa(Vector3(x, 1.6, z), Vector3(3.4, 3.2, 0.6))
	m.viga(Vector3(x, 15.0, -24), Vector3(x, 15.0, 24), Vector2(0.9, 0.9), AMARELO.darkened(0.1))
	for i in 9:
		m.caixa(Vector3(x, 15.0, -20 + i * 5), Vector3(0.94, 0.94, 1.6), ESCURO)
	var antigo := m.base
	m.base = Transform3D(Basis.from_euler(Vector3(deg_to_rad(24), 0.0, deg_to_rad(5))), Vector3(x, 7.4, 0))
	m.caixa(Vector3.ZERO, Vector3(3.4, 3.4, 17.0), Color(0.74, 0.76, 0.8))
	m.caixa(Vector3(0, -0.7, 0), Vector3(3.44, 0.45, 17.04), AZUL)
	m.caixa(Vector3(0, -1.9, 0), Vector3(2.8, 0.5, 14.0), ESCURO)
	for lado: float in [-1.0, 1.0]:
		for i in 6:
			m.caixa(Vector3(lado * 1.72, 0.5, -6.6 + i * 2.65), Vector3(0.04, 1.1, 1.7), Color(0.1, 0.12, 0.16) if i != 3 else AMARELO)
		for z: float in [-5.4, 5.4]:
			m.cilindro(Vector3(lado * 1.2 - 0.12, -2.1, z), 0.45, 0.24, 8, CINZA.darkened(0.4), Vector3(0, 0, -90))
	m.caixa(Vector3(0, 0.4, 8.52), Vector3(2.4, 1.3, 0.06), Color(0.1, 0.12, 0.16))
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 1.1, -0.9, 8.54), Vector3(0.45, 0.3, 0.06), Color(1.0, 0.9, 0.5))
	var frente := m.base * Vector3(0, 1.7, 6.0)
	var tras := m.base * Vector3(0, 1.7, -6.0)
	m.base = antigo
	for ponta: Vector3 in [frente, tras]:
		m.viga(ponta, Vector3(x, 15.0, ponta.z * 0.8), Vector2(0.09, 0.09), ESCURO)
	letreiro(Vector3(x - 1.95, 7.7, 0.6), -90, "ÚLTIMA VIAGEM", 100, Constantes.COR_VERDE_ACIDO)


# --- Peças de manobra ------------------------------------------------------------------------------------
## Placa de porta de vagão apoiada.
func rampa(p: Vector3, rot: float) -> void:
	pista.rampa(p, rot, 3.0, 3.0, 0.95, CINZA.darkened(0.2), CINZA, ConstrutorDeCenario.MAT_CHAPA)
	miuda.caixa(pista._transformacao(p, rot) * Vector3(0, 0.02, -0.5), Vector3(3.0, 0.04, 0.6), AMARELO, Vector3(0, rot, 0))


func trilho(a: Vector3, b: Vector3) -> void:
	pista.corrimao(a, b, 0.55)
	for t: float in [0.25, 0.5, 0.75]:
		pista.malha.viga(a.lerp(b, t), a.lerp(b, t) + Vector3(0, 0.55, 0), Vector2(0.07, 0.07), AMARELO)


## Banco comprido de plataforma.
func borda(a: Vector3, b: Vector3) -> void:
	pista.ledge(a, b, 0.48, 0.8, (CORES[rng.randi() % 3] as Color).lerp(CINZA, 0.35))


## Calombo de piso tátil.
func salto(p: Vector3, rot: float) -> void:
	lombada(p, rot, 0.62, Color(0.86, 0.72, 0.2), ConstrutorDeCenario.MAT_CONCRETO)


func _tipo(nome: String, lista: Array, cor: Color, som := "impacto", tom := 1.2) -> void:
	var m := MalhaLowPoly.new()
	partes(lista).call(m, 0)
	quebraveis.tipo(nome, m, cor, som, tom)


func coisas_que_quebram() -> void:
	_tipo("cesto de jornal", [["x", Vector3(0, 0.4, 0), Vector3(0.5, 0.8, 0.45), AZUL], ["x", Vector3(0, 0.85, 0.02), Vector3(0.4, 0.14, 0.34), PAPEL, Vector3(0, 8, 4)], ["x", Vector3(0, 0.5, 0.24), Vector3(0.36, 0.3, 0.02), PAPEL]], PAPEL, "impacto", 1.5)
	_tipo("mala largada", [["x", Vector3(0, 0.42, 0), Vector3(0.6, 0.76, 0.32), VERMELHO], ["v", Vector3(-0.15, 0.8, 0), Vector3(-0.15, 1.1, 0), 0.04, CINZA], ["v", Vector3(0.15, 0.8, 0), Vector3(0.15, 1.1, 0), 0.04, CINZA], ["v", Vector3(-0.15, 1.1, 0), Vector3(0.15, 1.1, 0), 0.05, CINZA]], VERMELHO, "impacto", 0.9)
	_tipo("cone da manutenção", [["x", Vector3(0, 0.03, 0), Vector3(0.45, 0.06, 0.45), AMARELO], ["c", Vector3(0, 0.06, 0), 0.17, 0.7, AMARELO, 0.03], ["c", Vector3(0, 0.28, 0), 0.13, 0.14, ESCURO, 0.1]], AMARELO, "impacto", 1.7)
	_tipo("lixeira de estação", [["c", Vector3.ZERO, 0.28, 0.85, Color(0.3, 0.55, 0.4)], ["c", Vector3(0, 0.85, 0), 0.3, 0.12, ESCURO, 0.18]], Color(0.4, 0.62, 0.48), "lata_abrindo", 0.7)


func _banco_de_estacao() -> Callable:
	return partes([["x", Vector3(0, 0.42, 0), Vector3(3.2, 0.08, 0.6), AZUL], ["x", Vector3(0, 0.8, -0.28), Vector3(3.2, 0.5, 0.06), AZUL, Vector3(-8, 0, 0)], ["x", Vector3(-1.3, 0.2, 0), Vector3(0.1, 0.4, 0.5), CINZA], ["x", Vector3(1.3, 0.2, 0), Vector3(0.1, 0.4, 0.5), CINZA]])


## Mapa de linhas inventado: quatro cores que se cruzam e acabam no mesmo X.
func _mapa_de_linhas() -> Callable:
	return partes([["v", Vector3(-1.2, 0, 0), Vector3(-1.2, 2.3, 0), 0.09, CINZA], ["v", Vector3(1.2, 0, 0), Vector3(1.2, 2.3, 0), 0.09, CINZA], ["x", Vector3(0, 1.5, 0), Vector3(2.5, 1.5, 0.08), PAPEL],
		["v", Vector3(-1.1, 1.9, 0.06), Vector3(0.5, 1.9, 0.06), 0.06, AZUL], ["v", Vector3(0.5, 1.9, 0.06), Vector3(0.95, 1.2, 0.06), 0.06, AZUL], ["v", Vector3(-1.1, 1.1, 0.07), Vector3(-0.2, 1.1, 0.07), 0.06, VERMELHO], ["v", Vector3(-0.2, 1.1, 0.07), Vector3(0.95, 1.2, 0.07), 0.06, VERMELHO],
		["v", Vector3(-0.7, 2.15, 0.08), Vector3(-0.7, 1.4, 0.08), 0.06, AMARELO], ["v", Vector3(-0.7, 1.4, 0.08), Vector3(0.95, 1.2, 0.08), 0.06, AMARELO], ["v", Vector3(0.8, 1.35, 0.1), Vector3(1.1, 1.05, 0.1), 0.07, ESCURO], ["v", Vector3(1.1, 1.35, 0.1), Vector3(0.8, 1.05, 0.1), 0.07, ESCURO]])


func _maquina_de_recarga() -> Callable:
	return partes([["x", Vector3(0, 0.95, 0), Vector3(0.9, 1.9, 0.65), null], ["x", Vector3(0, 1.35, 0.33), Vector3(0.6, 0.45, 0.02), Color(0.35, 0.85, 0.55)], ["x", Vector3(0.2, 0.9, 0.33), Vector3(0.24, 0.3, 0.02), CINZA], ["x", Vector3(-0.2, 0.9, 0.33), Vector3(0.2, 0.05, 0.03), ESCURO], ["x", Vector3(0, 1.75, 0.33), Vector3(0.8, 0.2, 0.02), PAPEL]], CORES)


func enfeites() -> void:
	enfeite("banco de estação", 5, true, _banco_de_estacao(), Vector3(3.2, 0.5, 0.6), 1.8)
	enfeite("mapa de linhas", 5, true, _mapa_de_linhas(), Vector3(2.6, 2.2, 0.2), 1.5)
	enfeite("máquina de recarga", 5, true, _maquina_de_recarga(), Vector3(0.9, 1.9, 0.7), 1.0)
	enfeite("carrinho de pipoca", 4, true, partes([["x", Vector3(0, 0.75, 0), Vector3(1.0, 0.7, 0.6), VERMELHO], ["x", Vector3(0, 1.5, 0), Vector3(0.9, 0.8, 0.52), Color(0.95, 0.9, 0.7)], ["x", Vector3(0, 1.98, 0), Vector3(1.2, 0.14, 0.8), null], ["c", Vector3(-0.5, 0.3, 0.32), 0.3, 0.06, ESCURO, -1.0, Vector3(90, 0, 0)], ["c", Vector3(0.5, 0.3, 0.32), 0.3, 0.06, ESCURO, -1.0, Vector3(90, 0, 0)], ["e", Vector3(0.2, 1.2, 0.27), Vector3(0.3, 0.2, 0.06), Color(1.0, 0.95, 0.75)]], CORES), Vector3(1.0, 2.0, 0.7), 1.1)
	enfeite("jornal pisado", 12, false, partes([["x", Vector3(0, 0.03, 0), Vector3(0.6, 0.02, 0.42), PAPEL], ["x", Vector3(0, 0.042, -0.12), Vector3(0.5, 0.01, 0.08), ESCURO], ["x", Vector3(0.12, 0.042, 0.06), Vector3(0.22, 0.01, 0.18), CINZA]]))
	enfeite("guarda-chuva perdido", 6, false, partes([["c", Vector3(0, 0.3, 0), 0.6, 0.35, null, 0.04, Vector3(70, 0, 0)], ["v", Vector3(0, 0.3, 0), Vector3(0, 0.12, -0.75), 0.04, ESCURO]], CORES))
	enfeite("violão do músico", 3, true, partes([["x", Vector3(0, 0.1, 0), Vector3(1.4, 0.18, 0.55), ESCURO], ["c", Vector3(-0.35, 0.2, 0), 0.24, 0.08, Color(0.8, 0.5, 0.25)], ["c", Vector3(0, 0.2, 0), 0.18, 0.08, Color(0.8, 0.5, 0.25)], ["x", Vector3(0.45, 0.25, 0), Vector3(0.7, 0.04, 0.08), Color(0.35, 0.2, 0.12)], ["c", Vector3(0.6, 0.02, 0.6), 0.16, 0.14, ESCURO, 0.2]]))
	enfeite("placa de piso molhado", 6, false, partes([["x", Vector3(0, 0.35, 0.12), Vector3(0.42, 0.72, 0.03), AMARELO, Vector3(-16, 0, 0)], ["x", Vector3(0, 0.35, -0.12), Vector3(0.42, 0.72, 0.03), AMARELO, Vector3(16, 0, 0)], ["x", Vector3(0, 0.4, 0.14), Vector3(0.2, 0.26, 0.03), ESCURO, Vector3(-16, 0, 0)]]))
	enfeite("catraca arrancada", 4, true, partes([["x", Vector3(0, 0.25, 0), Vector3(1.1, 0.5, 0.35), CINZA, Vector3(0, 0, 8)], ["v", Vector3(0.4, 0.5, 0), Vector3(0.8, 0.9, 0.3), 0.06, ESCURO], ["v", Vector3(0.4, 0.5, 0), Vector3(0.9, 0.5, -0.4), 0.06, ESCURO], ["x", Vector3(-0.3, 0.52, 0.1), Vector3(0.2, 0.04, 0.12), VERMELHO]]))
	enfeite("relógio de estação", 4, true, partes([["v", Vector3.ZERO, Vector3(0, 2.9, 0), 0.12, ESCURO], ["c", Vector3(0, 3.1, -0.1), 0.45, 0.2, ESCURO, -1.0, Vector3(90, 0, 0)], ["c", Vector3(0, 3.1, 0.08), 0.38, 0.05, PAPEL, -1.0, Vector3(90, 0, 0)], ["v", Vector3(0, 3.1, 0.15), Vector3(0, 3.38, 0.15), 0.04, ESCURO], ["v", Vector3(0, 3.1, 0.15), Vector3(-0.2, 3.0, 0.15), 0.05, ESCURO]]))
	enfeite("sapato que ficou", 7, false, partes([["x", Vector3(0, 0.07, 0), Vector3(0.14, 0.1, 0.32), null], ["x", Vector3(0, 0.16, -0.1), Vector3(0.12, 0.1, 0.12), null]], [ESCURO, Color(0.5, 0.3, 0.2), VERMELHO]))
	enfeite("pilha de bilhete", 6, true, partes([["x", Vector3(0, 0.05, 0), Vector3(0.5, 0.08, 0.3), null, Vector3(0, 12, 0)], ["x", Vector3(0.2, 0.03, 0.2), Vector3(0.2, 0.02, 0.1), null, Vector3(0, 60, 0)], ["x", Vector3(-0.25, 0.03, 0.2), Vector3(0.2, 0.02, 0.1), null, Vector3(0, -30, 0)]], CORES))
	enfeite("extintor", 5, true, partes([["c", Vector3.ZERO, 0.13, 0.55, VERMELHO], ["x", Vector3(0, 0.62, 0.04), Vector3(0.1, 0.12, 0.2), ESCURO], ["v", Vector3(0.05, 0.6, 0), Vector3(0.2, 0.2, 0.05), 0.04, ESCURO]]))


func coisas_que_acontecem() -> void:
	for x: float in [-10.6, 10.6]:
		acontece_em("catraca girando", Acontecimentos.Tipo.VAIVEM, Vector3(x, 0, -45.2), 0, partes([["c", Vector3.ZERO, 0.12, 1.1, CINZA], ["v", Vector3(-0.75, 0.95, 0), Vector3(0.75, 0.95, 0), 0.07, AMARELO], ["v", Vector3(0, 0.95, -0.75), Vector3(0, 0.95, 0.75), 0.07, AMARELO]]), {"som": "impacto", "graus": 180.0})
	for i in 2:
		acontece("painel soltando faísca", Acontecimentos.Tipo.JATO, true, partes([["x", Vector3(0, 1.1, -0.3), Vector3(1.2, 2.0, 0.4), CINZA.darkened(0.3)], ["x", Vector3(-0.45, 1.1, 0.1), Vector3(0.5, 1.7, 0.05), CINZA, Vector3(0, -55, 0)], ["v", Vector3(0.1, 1.5, -0.08), Vector3(0.4, 0.7, 0.05), 0.05, VERMELHO], ["v", Vector3(-0.1, 1.4, -0.08), Vector3(0.1, 0.6, 0.1), 0.05, AMARELO]]),
			{"dano": 6.0, "alcance": 2.2, "raio": 2.0, "cor": Color(0.5, 0.85, 1.0), "som": "raio"}, 1.6)
	for i in 2:
		acontece("jornal no vento do trem", Acontecimentos.Tipo.REVOADA, false, partes([["x", Vector3(0.3, 0.03, 0), Vector3(0.6, 0.02, 0.4), PAPEL, Vector3(0, 30, 0)], ["x", Vector3(-0.4, 0.04, 0.3), Vector3(0.6, 0.02, 0.4), PAPEL.darkened(0.1), Vector3(0, -20, 0)], ["x", Vector3(0, 0.05, -0.5), Vector3(0.6, 0.02, 0.4), PAPEL, Vector3(0, 80, 0)]]), {"cor": PAPEL, "som": "trem", "vento": Vector3(6, 1, 0)})
	acontece_em("alarme da cabine", Acontecimentos.Tipo.ALARME, Vector3(70, P + 1.0, -12.2), 0, Callable(), {"cor": VERMELHO, "som": "sirene", "chama": true})
	acontece("carrinho desgovernado", Acontecimentos.Tipo.CORRE, false, partes([["x", Vector3(0, 0.6, 0), Vector3(0.9, 0.6, 1.4), CINZA], ["x", Vector3(0, 1.05, 0.1), Vector3(0.7, 0.4, 0.9), Color(0.7, 0.45, 0.25)], ["v", Vector3(0, 0.8, -0.7), Vector3(0, 1.3, -0.95), 0.07, VERMELHO]]), {"dano": 5.0, "alcance": 7.0, "raio": 1.1, "som": "impacto"}, 1.8)
