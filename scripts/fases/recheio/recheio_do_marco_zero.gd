class_name RecheioDoMarcoZero
extends RecheioDaFase
## Marco Zero: o que sobrou. Tem um pedaço de cada fase anterior queimado aqui no meio. Porta de carro
## vira rampa, viga vira corrimão. A imagem forte é a lata gigante de Glub amassada na beira da cratera.

const CINZA := Color(0.42, 0.4, 0.38)
const PRETO := Color(0.12, 0.1, 0.1)
const FERRUGEM := Color(0.5, 0.27, 0.14)
const BRASA := Color(1.0, 0.45, 0.12)
const PAPEL := Color(0.78, 0.7, 0.55)
const VERDE := Color(0.35, 0.75, 0.25)
const CORES := [Color(0.55, 0.3, 0.2), Color(0.42, 0.4, 0.38), Color(0.6, 0.48, 0.22), Color(0.3, 0.4, 0.45)]


func nomes_das_linhas() -> PackedStringArray:
	return ["FIM DA LINHA", "CINZA E ASFALTO", "ÚLTIMO ROLÊ", "NADA PRA PERDER"]


func estrago_dos_cartazes() -> int:
	return 5


func quantos_quebraveis() -> int:
	return 76


func fixos() -> void:
	_lata_gigante(Vector3(22, 0, -27))
	nome_em = [Vector3(7, -0.4, 21.5), 0.0]
	vista_forte = [Vector3(6, 2.6, -9), Vector3(20, 3.0, -25)]
	# Loja de skate destruída: parede de shapes, corrimão de amostra e o caixa.
	for i in 7:
		movel(Vector3(23.0 + i * 1.5, 0, 73.6), 180, partes([["x", Vector3(0, 1.9, 0), Vector3(0.42, 1.5, 0.08), null, Vector3(0, 0, 4 if i % 3 == 0 else 0)], ["x", Vector3(0, 1.9, 0.05), Vector3(0.2, 0.7, 0.03), PAPEL]], [VERDE, Color(0.8, 0.25, 0.2), Color(0.9, 0.7, 0.2), Color(0.35, 0.45, 0.7)]), Vector3.ZERO, i)
	pista.corrimao(Vector3(25, 0, 67.4), Vector3(31.5, 0, 67.4), 0.5)
	achado(Vector3(33.8, 0, 70.6), -90, AchadoDoLugar.Tipo.CAIXA_REGISTRADORA, "TUDO COM 100% DE DESCONTO")
	letreiro(Vector3(34.6, 3.0, 67), -90, "SKATE NÃO MORRE", 60, Constantes.COR_VERDE_ACIDO)
	situacao(Vector3(27, 0, 72.7), 0, "bobo")
	# Ônibus tombado: bancos na parede.
	for i in 5:
		movel(Vector3(21.0 + i * 2.6, 0, -44.0), 0, partes([["x", Vector3(0, 1.0, 0), Vector3(0.9, 0.9, 0.35), null], ["x", Vector3(0, 1.0, 0.3), Vector3(0.3, 0.9, 0.5), null]], [Color(0.25, 0.35, 0.55), FERRUGEM]), Vector3.ZERO, i)
	achado(Vector3(26, 0, -43.4), 0, AchadoDoLugar.Tipo.MOCHILA, "LIÇÃO DE CASA. ESCAPEI DESSA")
	situacao(Vector3(30.4, 0, -41), 250, "fucando")
	# Metrô exposto: o trilho segue até sumir na terra.
	for z: float in [5.3, 6.7]:
		pista.malha.caixa(Vector3(-44, 0.1, z), Vector3(22, 0.12, 0.12), ConstrutorDeCenario.COR_METAL)
	pista.trilho(Vector3(-54.5, 0.2, 5.3), Vector3(-33.5, 0.2, 5.3), "Trilho")
	achado(Vector3(-46.5, 0, 3.8), 0, AchadoDoLugar.Tipo.ARMARIO, "PRÓXIMA PARADA: AQUI MESMO")
	situacao(Vector3(-41, 0, 3.9), 180, "parede")
	# Pedaços das outras fases.
	movel(Vector3(-24, 0, 62), 30, partes([["c", Vector3(0, 0.9, -0.2), 2.0, 0.3, Color(0.6, 0.38, 0.18), -1.0, Vector3(58, 0, 0)], ["c", Vector3(0, 1.0, 0.0), 1.7, 0.1, Color(0.7, 0.5, 0.2), -1.0, Vector3(58, 0, 0)], ["c", Vector3(0.4, 1.4, 0.35), 0.3, 0.08, FERRUGEM, -1.0, Vector3(58, 0, 0)], ["c", Vector3(-0.6, 1.0, 0.6), 0.3, 0.08, FERRUGEM, -1.0, Vector3(58, 0, 0)]]), Vector3(3.2, 1.6, 1.6))
	movel(Vector3(62, 0, -18), -40, partes([["x", Vector3(0, 1.0, 0), Vector3(4.6, 0.9, 0.2), Color(0.16, 0.28, 0.55), Vector3(0, 0, 14)], ["v", Vector3(-1.8, 0, 0), Vector3(-1.8, 0.9, 0), 0.14, CINZA], ["v", Vector3(1.8, 0, 0), Vector3(1.8, 1.6, 0), 0.14, CINZA]]), Vector3(4.4, 1.6, 0.5))
	letreiro(Vector3(62, 1.05, -18) + pista._transformacao(Vector3.ZERO, -40).basis.z * 0.16, -40, "LINHA FINAL", 60, PAPEL)
	movel(Vector3(-20, 0, -44), 60, partes([["e", Vector3(0, 0.7, 0), Vector3(1.9, 1.0, 1.4), Color(0.3, 0.6, 0.25)], ["c", Vector3(-0.7, 0.9, 1.1), 0.5, 0.2, PRETO, -1.0, Vector3(80, 0, 0)], ["c", Vector3(0.7, 0.9, 1.1), 0.5, 0.2, PRETO, -1.0, Vector3(80, 0, 0)], ["x", Vector3(0, 0.3, 1.35), Vector3(1.4, 0.25, 0.1), PAPEL]]), Vector3(3.4, 1.5, 2.4))
	situacao(Vector3(44, 0, 33.6), 20, "sentado")
	situacao(Vector3(48.4, 0, 38), 230, "sentado")


func _lata_gigante(p: Vector3) -> void:
	var m := pista.malha
	var antigo := m.base
	var t := Transform3D(Basis(Vector3.UP, deg_to_rad(-45)) * Basis(Vector3.RIGHT, deg_to_rad(-62)), p + Vector3(0, 2.2, 0))
	m.base = t
	var prata := Color(0.66, 0.68, 0.66)
	var aneis := [[-7.0, 3.6], [-6.2, 4.4], [-2.4, 4.3], [-0.6, 3.1], [1.0, 4.1], [5.6, 4.4], [6.6, 3.7]]
	var lados := 14
	for k in aneis.size() - 1:
		for i in lados:
			var cantos := PackedVector3Array()
			for q: Array in [[k, i], [k, i + 1], [k + 1, i + 1], [k + 1, i]]:
				var a := TAU * float(q[1] % lados) / lados
				var amasso := 1.0 - 0.16 * float(((q[1] % lados) * 7 + int(q[0]) * 3) % 4 == 0)
				cantos.append(Vector3(cos(a) * aneis[q[0]][1] * amasso, aneis[q[0]][0], sin(a) * aneis[q[0]][1] * amasso))
			var cor := prata if k == 0 or k == aneis.size() - 2 else (VERDE.darkened(0.12 * ((i + k) % 3)) if k != 3 else Color(0.88, 0.86, 0.74))
			m.quad(cantos[0], cantos[1], cantos[2], cantos[3], cor, Vector3(cos(TAU * (i + 0.5) / lados), 0, sin(TAU * (i + 0.5) / lados)))
	m.cilindro(Vector3(0, 6.55, 0), 3.7, 0.1, lados, prata.darkened(0.15))
	m.cilindro(Vector3(0, 6.6, 1.6), 1.3, 0.12, 9, PRETO)
	m.caixa(Vector3(0, 6.85, -0.6), Vector3(1.3, 0.12, 2.4), prata.lightened(0.15), Vector3(14, 0, 0))
	m.base = antigo
	var pontos := PackedVector3Array()
	for y: float in [-7.0, 6.6]:
		for i in 10:
			var a := TAU * i / 10.0
			pontos.append(t * Vector3(cos(a) * 4.1, y, sin(a) * 4.1))
	pista.colisao_convexa(pontos)
	var r := PontoDoMundo.placa_pichada("GLUB COLA", 260, Color(0.94, 0.92, 0.82), true)
	r.double_sided = false
	pista._objetos.add_child(r)
	r.global_transform = t * Transform3D(Basis(Vector3.UP, deg_to_rad(180)) * Basis(Vector3.BACK, deg_to_rad(90)), Vector3(0, 0, -4.7))
	pista.luz(p + Vector3(-5, 4, 5), BRASA, 16.0, 1.6)
	pista._malha_brilho(VERDE, 1.6).cilindro(p + Vector3(-5.5, 0.03, 4.5), 2.2, 0.02, 10, Color.WHITE)


## Porta de carro apoiada no entulho.
func rampa(p: Vector3, rot: float) -> void:
	var cor: Color = CORES[rng.randi() % 4]
	pista.rampa(p, rot, 3.0, 3.0, 0.95, cor.darkened(0.3), cor, ConstrutorDeCenario.MAT_CHAPA)


func trilho(a: Vector3, b: Vector3) -> void:
	pista.corrimao(a, b, 0.5)
	for t: float in [0.3, 0.7]:
		pista.malha.caixa(a.lerp(b, t) + Vector3(0, 0.18, 0), Vector3(0.5, 0.36, 0.5), CINZA, Vector3(rng.randf_range(-8, 8), rng.randf() * 90, 0))


func borda(a: Vector3, b: Vector3) -> void:
	pista.ledge(a, b, 0.48, 0.9, CINZA.lightened(0.12))
	for t: float in [0.02, 0.98]:
		miuda.viga(a.lerp(b, t) + Vector3(0, 0.3, 0), a.lerp(b, t) + Vector3(0.1, 0.95, 0.1), Vector2(0.04, 0.04), FERRUGEM)


func salto(p: Vector3, rot: float) -> void:
	lombada(p, rot, 0.65, Color(0.36, 0.33, 0.32), ConstrutorDeCenario.MAT_ASFALTO)


func _tipo(nome: String, lista: Array, cor: Color, som := "impacto", tom := 1.2) -> void:
	var m := MalhaLowPoly.new()
	partes(lista).call(m, 0)
	quebraveis.tipo(nome, m, cor, som, tom)


func coisas_que_quebram() -> void:
	_tipo("tevê queimada", [["x", Vector3(0, 0.35, 0), Vector3(0.8, 0.65, 0.55), Color(0.3, 0.24, 0.2)], ["x", Vector3(-0.08, 0.37, 0.28), Vector3(0.52, 0.46, 0.03), Color(0.35, 0.45, 0.42)], ["v", Vector3(0, 0.68, 0), Vector3(-0.3, 1.1, 0), 0.03, CINZA], ["v", Vector3(0, 0.68, 0), Vector3(0.3, 1.1, 0), 0.03, CINZA]], Color(0.5, 0.6, 0.58), "impacto_forte", 1.7)
	_tipo("caixote queimado", [["x", Vector3(0, 0.3, 0), Vector3(0.65, 0.6, 0.65), Color(0.26, 0.18, 0.13)], ["x", Vector3(0, 0.3, 0), Vector3(0.7, 0.1, 0.7), Color(0.36, 0.25, 0.17)], ["x", Vector3(0.1, 0.62, 0), Vector3(0.3, 0.03, 0.3), BRASA]], Color(0.4, 0.26, 0.16), "impacto", 1.0)
	_tipo("boneco sem cabeça", [["x", Vector3(0, 0.85, 0), Vector3(0.42, 0.6, 0.24), PAPEL], ["v", Vector3(0, 0, 0), Vector3(0, 0.6, 0), 0.07, CINZA], ["c", Vector3.ZERO, 0.24, 0.05, CINZA], ["x", Vector3(0, 1.2, 0), Vector3(0.12, 0.12, 0.12), PAPEL.darkened(0.2)]], PAPEL, "impacto", 1.6)
	_tipo("pilha de tijolo", [["x", Vector3(-0.2, 0.1, 0), Vector3(0.36, 0.18, 0.18), Color(0.62, 0.3, 0.2), Vector3(0, 10, 0)], ["x", Vector3(0.2, 0.1, 0.05), Vector3(0.36, 0.18, 0.18), Color(0.56, 0.27, 0.18), Vector3(0, -15, 0)], ["x", Vector3(0, 0.28, 0), Vector3(0.36, 0.18, 0.18), Color(0.66, 0.33, 0.22), Vector3(0, 40, 0)], ["x", Vector3(0.02, 0.46, 0), Vector3(0.36, 0.18, 0.18), Color(0.58, 0.28, 0.19), Vector3(0, 5, 0)]], Color(0.62, 0.3, 0.2), "impacto_forte", 1.2)


func enfeites() -> void:
	enfeite("barraca rasgada", 4, true, partes([["x", Vector3(-0.55, 0.6, 0), Vector3(0.05, 1.5, 1.9), null, Vector3(0, 0, -38)], ["x", Vector3(0.55, 0.5, 0.2), Vector3(0.05, 1.3, 1.3), null, Vector3(0, 0, 42)], ["v", Vector3(0, 0, 0.9), Vector3(0, 1.2, 0.9), 0.05, CINZA], ["x", Vector3(0, 0.06, 0), Vector3(0.7, 0.1, 1.6), PAPEL]], [Color(0.25, 0.4, 0.6), Color(0.6, 0.45, 0.2), Color(0.3, 0.48, 0.3)]), Vector3.ZERO, 1.3)
	enfeite("foto queimada", 12, false, partes([["x", Vector3(0, 0.03, 0), Vector3(0.34, 0.01, 0.42), PAPEL], ["x", Vector3(0, 0.038, 0.03), Vector3(0.26, 0.01, 0.26), null], ["x", Vector3(0.13, 0.042, -0.17), Vector3(0.14, 0.01, 0.12), PRETO, Vector3(0, 30, 0)]], [Color(0.5, 0.6, 0.65), Color(0.65, 0.5, 0.4), VERDE.darkened(0.3)]))
	enfeite("vela acesa", 8, true, partes([["c", Vector3.ZERO, 0.07, 0.25, PAPEL], ["e", Vector3(0, 0.32, 0), Vector3(0.04, 0.08, 0.04), BRASA], ["c", Vector3(0.2, 0, 0.1), 0.06, 0.14, PAPEL], ["e", Vector3(0.2, 0.2, 0.1), Vector3(0.04, 0.07, 0.04), BRASA]]))
	enfeite("pizza carbonizada", 4, false, partes([["c", Vector3(0, 0.02, 0), 0.45, 0.05, Color(0.24, 0.15, 0.1)], ["c", Vector3(0.1, 0.07, 0.1), 0.09, 0.02, FERRUGEM], ["c", Vector3(-0.15, 0.07, -0.05), 0.09, 0.02, FERRUGEM], ["x", Vector3(0.5, 0.06, -0.2), Vector3(0.5, 0.1, 0.5), Color(0.4, 0.28, 0.18), Vector3(0, 30, 0)]]))
	enfeite("banco de metrô arrancado", 4, true, partes([["x", Vector3(0, 0.35, 0), Vector3(1.6, 0.08, 0.55), Color(0.16, 0.28, 0.55), Vector3(0, 0, 14)], ["x", Vector3(0, 0.7, -0.25), Vector3(1.6, 0.45, 0.06), Color(0.16, 0.28, 0.55), Vector3(-8, 0, 14)], ["v", Vector3(0.6, 0, 0), Vector3(0.6, 0.45, 0), 0.07, CINZA]]))
	enfeite("boia derretida", 4, false, partes([["c", Vector3(0, 0.02, 0), 0.65, 0.1, Color(0.7, 0.34, 0.26)], ["c", Vector3(0.1, 0.1, 0), 0.3, 0.05, PRETO], ["c", Vector3(0.6, 0.02, 0.2), 0.25, 0.04, Color(0.7, 0.34, 0.26)]]))
	enfeite("tambor da usina", 5, true, partes([["c", Vector3(-0.45, 0.34, 0), 0.34, 0.95, Color(0.7, 0.56, 0.12), -1.0, Vector3(0, 0, -90)], ["c", Vector3(0.7, 0.02, 0.1), 0.45, 0.02, VERDE], ["c", Vector3(-0.1, 0.34, 0), 0.35, 0.2, PRETO, -1.0, Vector3(0, 0, -90)]]))
	enfeite("skate quebrado", 8, false, partes([["x", Vector3(-0.25, 0.12, 0), Vector3(0.42, 0.04, 0.24), null, Vector3(0, 0, -14)], ["x", Vector3(0.3, 0.1, 0.1), Vector3(0.36, 0.04, 0.24), null, Vector3(0, 35, 16)], ["c", Vector3(-0.35, 0.02, 0.1), 0.05, 0.08, PAPEL], ["c", Vector3(0.6, 0.0, -0.2), 0.05, 0.08, PAPEL]], [VERDE, Color(0.8, 0.25, 0.2), Color(0.85, 0.65, 0.2)]))
	enfeite("cruz de shape", 5, true, partes([["x", Vector3(0, 0.75, 0), Vector3(0.24, 1.5, 0.06), null], ["x", Vector3(0, 1.0, 0.04), Vector3(0.9, 0.2, 0.06), null], ["c", Vector3.ZERO, 0.35, 0.16, CINZA, 0.2]], CORES))
	enfeite("rádio de pilha", 5, true, partes([["x", Vector3(0, 0.2, 0), Vector3(0.55, 0.34, 0.2), PRETO], ["c", Vector3(-0.13, 0.2, 0.09), 0.1, 0.03, CINZA, -1.0, Vector3(90, 0, 0)], ["x", Vector3(0.13, 0.26, 0.11), Vector3(0.18, 0.08, 0.02), VERDE], ["v", Vector3(0.2, 0.36, 0), Vector3(0.4, 0.85, 0), 0.02, CINZA]]))
	enfeite("poltrona no meio do nada", 4, false, partes([["x", Vector3(0, 0.28, 0), Vector3(0.95, 0.42, 0.85), null], ["x", Vector3(0, 0.75, -0.36), Vector3(0.95, 0.8, 0.2), null, Vector3(-8, 0, 0)], ["x", Vector3(-0.45, 0.5, 0), Vector3(0.16, 0.5, 0.8), null], ["x", Vector3(0.45, 0.5, 0), Vector3(0.16, 0.5, 0.8), null], ["x", Vector3(0.2, 0.5, 0.2), Vector3(0.3, 0.02, 0.2), PRETO]], CORES), Vector3(1.0, 0.9, 0.9), 1.0)
	enfeite("porta sem parede", 4, true, partes([["v", Vector3(-0.55, 0, 0), Vector3(-0.55, 2.2, 0), 0.12, PAPEL], ["v", Vector3(0.55, 0, 0), Vector3(0.55, 2.2, 0), 0.12, PAPEL], ["v", Vector3(-0.6, 2.2, 0), Vector3(0.6, 2.2, 0), 0.12, PAPEL], ["x", Vector3(-0.2, 1.05, 0.4), Vector3(0.95, 2.05, 0.06), null, Vector3(0, -50, 0)]], CORES), Vector3(1.2, 2.2, 0.3), 1.2)
	enfeite("ferro retorcido", 9, true, partes([["v", Vector3.ZERO, Vector3(0.3, 1.1, 0.1), 0.06, FERRUGEM], ["v", Vector3(0.3, 1.1, 0.1), Vector3(0.9, 1.3, -0.2), 0.05, FERRUGEM], ["v", Vector3(0.2, 0, 0.2), Vector3(-0.3, 1.5, 0.3), 0.05, FERRUGEM], ["x", Vector3(0, 0.15, 0), Vector3(0.7, 0.3, 0.6), CINZA, Vector3(6, 20, 0)]]))


func coisas_que_acontecem() -> void:
	acontece("placa caindo", Acontecimentos.Tipo.TOMBA, false, partes([["v", Vector3(-1.2, 0, 0), Vector3(-1.2, 3.8, 0), 0.16, FERRUGEM], ["v", Vector3(1.2, 0, 0), Vector3(1.2, 3.8, 0), 0.16, FERRUGEM], ["x", Vector3(0, 3.0, 0), Vector3(3.2, 1.6, 0.12), Color(0.2, 0.42, 0.24)], ["x", Vector3(0, 3.0, 0.08), Vector3(2.4, 0.2, 0.03), PAPEL], ["x", Vector3(-0.4, 2.6, 0.08), Vector3(1.6, 0.14, 0.03), PAPEL]]), {"dano": 8.0, "alcance": 4.6, "raio": 1.8}, 2.2)
	for i in 2:
		acontece("poste apagando", Acontecimentos.Tipo.ALARME, true, partes([["v", Vector3.ZERO, Vector3(0.3, 4.4, 0), 0.16, CINZA.darkened(0.2)], ["v", Vector3(0.3, 4.4, 0), Vector3(0.4, 4.5, 1.2), 0.12, CINZA.darkened(0.2)], ["x", Vector3(0.4, 4.4, 1.2), Vector3(0.4, 0.14, 0.6), PAPEL]]), {"cor": Color(1.0, 0.7, 0.35), "som": "raio"}, 1.4)
	for i in 2:
		acontece("chão afundando", Acontecimentos.Tipo.AFUNDA, false, partes([["x", Vector3(0, 0.1, 0), Vector3(3.4, 0.16, 3.0), Color(0.26, 0.24, 0.24), Vector3(0, 8, 0)], ["x", Vector3(1.2, 0.12, 1.0), Vector3(1.4, 0.16, 1.2), Color(0.32, 0.29, 0.28), Vector3(0, 30, 0)]]), {"som": "impacto_grave"}, 2.0)
	acontece("cinza levantando", Acontecimentos.Tipo.REVOADA, false, partes([["c", Vector3.ZERO, 1.0, 0.14, Color(0.3, 0.28, 0.27), 0.3]]), {"cor": Color(0.45, 0.42, 0.4), "som": "manobra", "vento": Vector3(3, 2, 1)})
	acontece("gás pegando fogo", Acontecimentos.Tipo.JATO, false, partes([["v", Vector3(0, 0, 0), Vector3(0, 0.7, 0.2), 0.24, FERRUGEM], ["x", Vector3(0, 0.1, 0), Vector3(1.0, 0.2, 0.8), CINZA, Vector3(0, 20, 0)]]), {"dano": 8.0, "alcance": 1.6, "raio": 2.4, "cor": BRASA, "som": "explosao"}, 1.8)


# --- Objetos do fim do mundo (tema) ---------------------------------------------------------------------------------
func objetos_do_tema() -> void:
	var entulho: Array = [["c", Vector3(0, 0, 0), 1.5, 0.6, CINZA.darkened(0.25), 0.3]]
	for i in 9:
		entulho.append(["x", Vector3(1.05 * sin(i * 2.2), 0.3 + 0.12 * (i % 4), 0.95 * cos(i * 1.6)), Vector3(0.75 - 0.05 * i, 0.3 + 0.05 * (i % 3), 0.6), CINZA.lightened(0.08 * (i % 3)), Vector3(25 * sin(i), 40 * i, 22 * cos(i * 1.3))])
	for i in 6:
		entulho.append(["v", Vector3(0.5 * sin(i * 1.9), 0.4, 0.5 * cos(i * 1.9)), Vector3(1.0 * sin(i * 1.9 + 0.4), 1.3 + 0.18 * (i % 3), 1.0 * cos(i * 1.9 + 0.4)), 0.05, FERRUGEM])
	tema.tipo("entulho com vergalhão", entulho, [Color.WHITE], {"folga": 1.8, "solido": Vector3(2.2, 0.9, 1.9)})
	var carro: Array = [["x", Vector3(0, 0.5, 0), Vector3(1.75, 0.55, 3.9), null, Vector3(0, 0, 5)], ["x", Vector3(0.1, 0.92, -0.2), Vector3(1.5, 0.4, 1.9), null, Vector3(6, 4, 9)], ["x", Vector3(0.1, 0.92, 0.72), Vector3(1.2, 0.3, 0.1), PRETO, Vector3(6, 4, 9)],
		["x", Vector3(-0.1, 0.95, 1.45), Vector3(1.6, 0.07, 1.1), FERRUGEM, Vector3(-34, 8, 0)], ["x", Vector3(0.95, 0.36, 0.5), Vector3(0.07, 0.66, 1.1), null, Vector3(0, -28, 60)], ["x", Vector3(0, 0.02, 0), Vector3(2.4, 0.03, 4.4), PRETO]]
	for p: Vector3 in [Vector3(-0.8, 0.26, -1.25), Vector3(0.8, 0.26, -1.25), Vector3(-0.8, 0.26, 1.2)]:
		carro.append(["c", p - Vector3(0.1, 0, 0), 0.3, 0.2, PRETO, -1.0, Vector3(0, 0, -80)])
	tema.tipo("carro amassado", carro, [Color(0.42, 0.24, 0.18), Color(0.32, 0.38, 0.4), Color(0.5, 0.42, 0.24)], {"folga": 2.4, "solido": Vector3(1.9, 1.1, 4.0)})
	var barraca: Array = [["x", Vector3(-0.62, 0.72, 0), Vector3(0.06, 1.75, 2.3), null, Vector3(0, 0, -38)], ["x", Vector3(0.62, 0.72, 0), Vector3(0.06, 1.75, 2.3), null, Vector3(0, 0, 38)], ["v", Vector3(0, 1.42, -1.3), Vector3(0, 1.42, 1.3), 0.07, FERRUGEM], ["v", Vector3(0, 0, 1.2), Vector3(0, 1.42, 1.2), 0.07, FERRUGEM],
		["v", Vector3(0, 0, -1.2), Vector3(0, 1.42, -1.2), 0.07, FERRUGEM], ["x", Vector3(0, 0.12, 0), Vector3(0.9, 0.16, 1.9), Color(0.35, 0.4, 0.5)], ["x", Vector3(0, 0.24, -0.7), Vector3(0.6, 0.14, 0.4), PAPEL],
		["x", Vector3(0.62, 0.8, 0.4), Vector3(0.09, 0.4, 0.5), PAPEL, Vector3(0, 0, 38)], ["c", Vector3(1.45, 0, 1.2), 0.16, 0.36, CINZA], ["x", Vector3(-1.45, 0.16, 1.1), Vector3(0.45, 0.32, 0.4), Color(0.6, 0.46, 0.28)]]
	tema.tipo("barraca de sobrevivente", barraca, [Color(0.3, 0.42, 0.3), Color(0.55, 0.32, 0.2), Color(0.28, 0.36, 0.5)], {"folga": 1.9, "solido": Vector3(1.9, 1.3, 2.3)})
	var varal: Array = [["v", Vector3(-1.8, 0, 0), Vector3(-1.7, 2.1, 0), 0.09, FERRUGEM], ["v", Vector3(1.8, 0, 0), Vector3(1.9, 2.2, 0), 0.09, FERRUGEM], ["v", Vector3(-1.7, 2.05, 0), Vector3(1.9, 2.15, 0), 0.03, PAPEL]]
	for i in 5:
		varal.append(["x", Vector3(-1.25 + i * 0.66, 1.7 - 0.06 * (i % 3), 0.02 * (i % 2)), Vector3(0.5, 0.7 + 0.16 * (i % 3), 0.04), [PAPEL, Color(0.5, 0.24, 0.2), Color(0.3, 0.38, 0.45)][i % 3], Vector3(0, 0, -4 + 3 * (i % 3))])
	tema.tipo("varal dos sobreviventes", varal, [Color.WHITE], {"folga": 1.9})
	var tombo := Vector3(-38, 0, 7)
	var outdoor: Array = [["x", Vector3(0, 0.75, 0), Vector3(3.6, 1.7, 0.14), null, tombo], ["x", Vector3(0.1, 0.85, 0.1), Vector3(3.2, 1.35, 0.1), PAPEL, tombo], ["v", Vector3(-1.4, 0.1, -0.9), Vector3(-1.2, 1.2, -0.1), 0.14, FERRUGEM], ["v", Vector3(1.3, 0.1, -1.2), Vector3(1.4, 1.5, -0.3), 0.14, FERRUGEM],
		["x", Vector3(-0.8, 0.9, 0.18), Vector3(1.0, 0.8, 0.08), VERDE, tombo], ["x", Vector3(0.75, 1.1, 0.14), Vector3(1.4, 0.2, 0.08), PRETO, tombo], ["x", Vector3(0.7, 0.75, 0.36), Vector3(1.0, 0.14, 0.08), PRETO, tombo]]
	tema.tipo("outdoor caído", outdoor, [CINZA, FERRUGEM], {"folga": 2.1, "solido": Vector3(3.4, 1.0, 1.6)})
	tema.tipo("tambor com fogo", [["c", Vector3.ZERO, 0.34, 0.9, null], ["c", Vector3(0, 0.3, 0), 0.355, 0.06, PRETO], ["c", Vector3(0, 0.6, 0), 0.355, 0.06, PRETO], ["c", Vector3(0, 0.86, 0), 0.3, 0.05, BRASA], ["v", Vector3(-0.1, 0.8, 0), Vector3(-0.35, 1.25, 0.1), 0.08, FERRUGEM], ["v", Vector3(0.1, 0.8, 0.1), Vector3(0.3, 1.2, -0.1), 0.08, PRETO],
		["x", Vector3(0.85, 0.2, 0.3), Vector3(0.45, 0.4, 0.45), FERRUGEM, Vector3(0, 20, 0)], ["x", Vector3(-0.7, 0.2, 0.65), Vector3(0.5, 0.38, 0.4), CINZA, Vector3(0, -30, 0)]], [FERRUGEM, Color(0.3, 0.36, 0.34)],
		{"folga": 1.3, "solido": Vector3(0.7, 0.9, 0.7), "brilho": [[Vector3(0, 1.08, 0), Vector3(0.3, 0.44, 0.3), Color(1.0, 0.5, 0.12)], [Vector3(0.05, 1.36, 0.03), Vector3(0.16, 0.36, 0.16), Color(1.0, 0.75, 0.25)]]})
	tema.tipo("placa de rua torta", [["v", Vector3.ZERO, Vector3(0.55, 2.5, 0.2), 0.09, CINZA], ["x", Vector3(0.5, 2.3, 0.24), Vector3(1.3, 0.32, 0.07), null, Vector3(0, 0, -14)], ["x", Vector3(0.5, 2.3, 0.26), Vector3(0.95, 0.1, 0.07), PAPEL, Vector3(0, 0, -14)], ["x", Vector3(0.42, 1.85, 0.2), Vector3(1.0, 0.3, 0.07), null, Vector3(0, 40, 9)],
		["x", Vector3(0.2, 0.1, 0.3), Vector3(0.6, 0.2, 0.5), CINZA, Vector3(8, 20, 0)]], [Color(0.16, 0.3, 0.5), Color(0.2, 0.42, 0.28)])
	var pneus: Array = []
	for i in 7:
		var c := Vector3(-0.55 + 0.66 * (i % 3) + 0.2 * (i / 3), 0.02 + 0.24 * (i / 3), 0.15 * (i % 2))
		pneus.append_array([["c", c, 0.34, 0.22, PRETO.lightened(0.05 * (i % 2))], ["c", c + Vector3(0, 0.2, 0), 0.17, 0.03, CINZA.darkened(0.3)]])
	pneus.append_array([["x", Vector3(0.1, 0.62, -0.75), Vector3(1.9, 1.1, 0.22), PAPEL.darkened(0.1), Vector3(-16, 4, 0)], ["x", Vector3(0.2, 0.7, -0.62), Vector3(0.5, 0.4, 0.2), FERRUGEM, Vector3(-16, 4, 10)]])
	tema.tipo("pneus e colchão", pneus, [Color.WHITE], {"folga": 1.6, "encostado": true, "solido": Vector3(1.9, 1.0, 1.4)})
	# Paredes.
	var procurados: Array = [["x", Vector3(0, 1.6, 0.07), Vector3(2.0, 1.4, 0.14), FERRUGEM.darkened(0.2)]]
	for i in 8:
		var c := Vector3(-0.72 + (i % 4) * 0.48, 1.88 - (i / 4) * 0.6, 0.15)
		procurados.append(["x", c, Vector3(0.36, 0.48, 0.03), PAPEL.darkened(0.08 * (i % 3)), Vector3(0, 0, -7 + 5 * (i % 4))])
		procurados.append(["e", c + Vector3(0, 0.05, 0.02), Vector3(0.1, 0.12, 0.03), PRETO])
	tema.na_parede("mural de desaparecidos", procurados)
	var tapume: Array = [["x", Vector3(0, 1.5, 0.07), Vector3(1.5, 1.7, 0.14), PRETO]]
	for i in 4:
		tapume.append(["x", Vector3(0.05 * (i % 2), 0.95 + i * 0.38, 0.17), Vector3(1.8, 0.24, 0.06), Color(0.45, 0.32, 0.2).lightened(0.08 * (i % 2)), Vector3(0, 0, [-9, 6, -4, 11][i])])
	tema.na_parede("janela com tábua", tapume)
	tema.na_parede("cano estourado", [["v", Vector3(-0.3, 0.1, 0.14), Vector3(-0.3, 2.6, 0.14), 0.17, FERRUGEM], ["v", Vector3(-0.3, 1.5, 0.14), Vector3(0.7, 1.3, 0.3), 0.15, FERRUGEM], ["x", Vector3(-0.3, 2.2, 0.14), Vector3(0.36, 0.1, 0.28), PRETO], ["x", Vector3(-0.3, 0.7, 0.14), Vector3(0.36, 0.1, 0.28), PRETO], ["c", Vector3(0.7, 0.02, 0.4), 0.45, 0.03, PRETO]])
