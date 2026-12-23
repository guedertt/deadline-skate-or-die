extends ConstrutorDeLugar
## Fase 2 — Pizzaria 24h: a maior pizzaria da cidade, aberta até o fim do mundo. É aqui que o
## Corre fazia entrega, e o estoque está lotado de GLUB COLA.
##  - Sul: estacionamento com motos de entrega, carros, o caminhão da Glub Cola, canteiros
##    grindáveis e quarter pipes no muro. O skatista começa aqui.
##  - Centro: o prédio com o telhado desabado (telha só nas beiradas, para a câmera ver tudo): o salão
##    com mesas e o balcão de inox; atrás, a cozinha gigante com bancadas de inox (grind), mesa
##    da massa e três fornos a lenha que lançam o skatista (Lancador FORNO). A arena do chefe
##    fica no meio da cozinha.
##  - Noroeste: o estoque, com o telhado acessível por uma rampa no beco e a placa gigante da
##    pizza lá em cima.
##  - Norte: o beco de carga (doca, caçambas, engradados). Leste: o drive-thru. Oeste: a
##    varanda com mesas e um half-pipe improvisado.

const PAREDE := Color(0.9, 0.8, 0.62)
const VERMELHO := Color(0.82, 0.16, 0.12)
const INOX := Color(0.72, 0.74, 0.78)
const MADEIRA_MESA := Color(0.62, 0.42, 0.24)


func _construir() -> void:
	recheio = RecheioDaPizzaria.new(self)
	paleta.merge({
		"nome": "PIZZARIA 24H",
		"concreto": Color(0.72, 0.66, 0.58), "asfalto": Color(0.24, 0.23, 0.26), "calcada": Color(0.8, 0.76, 0.68),
		"muro": Color(0.62, 0.3, 0.22), "fundo": Color(0.22, 0.16, 0.24), "luz": Color(1.0, 0.72, 0.42),
		"destaques": [Color(1.0, 0.25, 0.2), Color(1.0, 0.85, 0.2), VERDE_GLUB, Color(1.0, 0.95, 0.85)],
		"destruicao": 0.25, "janelas": 0.25,
	}, true)
	# Fornos (fixos na cozinha), vitrines do salão, botijões de gás, geladeiras de Glub Cola e
	# um varal de luzinhas no drive-thru.
	mundo = {"fio": 1, "colchao": 1, "barril": 3, "hidrante": 2, "vitrine": 4, "refri": 3, "cofre": 1,
		"esconderijo": 1, "sobrevivente": 2, "sucateiro": 1}
	iniciar_lugar(Vector2(75, 65), Vector3(0, 0.4, 56), PI)
	fundo_do_lugar()
	cercar(4.5, _cor("muro"))
	_estacionamento()
	_predio()
	_telhado_desabado()
	_salao()
	_cozinha()
	_estoque()
	_beco()
	_lados()
	ponto_arena = Vector3(12, 0, -10)
	fechar_lugar()


# --- Estacionamento (sul) -------------------------------------------------------------------------
func _estacionamento() -> void:
	var asfalto := _cor("asfalto")
	chao(Rect2(-75, 18, 150, 47), 0.0, asfalto, asfalto.lightened(0.06), 6.0, 1.0, true, MAT_ASFALTO)
	faixa(Vector3(-46, 0, 20), Vector3(46, 0, 20), 4.0, _cor("calcada"))
	var branco := Color(0.9, 0.88, 0.82)
	# Vagas: fileira A (encostada no prédio), B e C (costas com costas, com o canteiro no meio).
	for x in range(-66, 67, 4):
		if absi(x) < 10:
			continue
		faixa(Vector3(x, 0, 23), Vector3(x, 0, 29), 0.15, branco)
		faixa(Vector3(x, 0, 37), Vector3(x, 0, 43), 0.15, branco)
		faixa(Vector3(x, 0, 44), Vector3(x, 0, 50), 0.15, branco)
	for x in range(-64, 65, 4):
		if absi(x) < 12:
			continue
		if rng.randf() < 0.4 and (x < 8 or x > 20):
			carro_kenney(Vector3(x, 0, 26), 0.0 if rng.randf() < 0.5 else 180.0, "", rng.randf() < 0.2)
		if rng.randf() < 0.3 and absi(x + 56) > 8:
			carro_kenney(Vector3(x, 0, 40), 180.0, "", rng.randf() < 0.2)
		if rng.randf() < 0.3:
			carro_kenney(Vector3(x, 0, 47), 0.0, "", rng.randf() < 0.2)
	# Canteiros entre as fileiras B e C: bordas grindáveis, postes nas pontas.
	for lado: float in [-1.0, 1.0]:
		ledge(Vector3(lado * 10, 0, 43.5), Vector3(lado * 62, 0, 43.5), 0.35, 1.0, _cor("concreto"))
		for x: float in [8.5, 63.5]:
			poste_urbano(Vector3(lado * x, 0, 43.5), 90.0 * lado, _cor("luz"), true)
	# Motos de entrega enfileiradas na porta, com a rampinha do "pulo do delivery".
	for i in 5:
		moto(Vector3(10.5 + i * 1.7, 0, 24.5), 8.0 - i * 3.0, VERMELHO if i % 2 == 0 else Color(0.95, 0.75, 0.15))
	rampa(Vector3(14, 0, 34), 180.0, 3.0, 3.0, 1.1, VERMELHO.darkened(0.3), Color(0.35, 0.32, 0.3))
	gap(Vector3(14, 0, 25), Vector3(10, 5, 6), 0.0, "PULO DO DELIVERY", 900)
	# O caminhão da Glub Cola no corredor, com engradados descarregados.
	caminhao_glub(Vector3(-56, 0, 33), 90.0)
	engradados(Vector3(-47, 0, 31), 90.0, 3, 3)
	engradados(Vector3(-47, 0, 35), 70.0, 2, 2)
	# Quarter pipes encostados no muro do fundo, perto da largada.
	for x: float in [-16.0, 16.0]:
		quarter_pipe(Vector3(x, 0, 59.5), 0.0, 8.0, 3.0, 52.0, 3.0, _cor("concreto"))
	# Totem da pizzaria na entrada.
	bloco(Vector3(71, 6, 30), Vector3(0.8, 12, 0.8), Color(0.25, 0.25, 0.28), 0.0)
	bloco(Vector3(71, 12.5, 30), Vector3(1.2, 4.0, 7.0), VERMELHO, 0.0, Color(0, 0, 0, 0), false)
	neon(Vector3(70.3, 13.2, 30), -90.0, "PIZZARIA", Color(1.0, 0.85, 0.3), 0.016)
	neon(Vector3(70.3, 11.6, 30), -90.0, "24H", VERDE_GLUB, 0.02)
	grafite(Vector3(-40, 2.2, 64.45), 180.0, "ENTREGA OU MORRE", 150)
	grafite(Vector3(44, 2.0, 64.45), 180.0, "", 150)
	for c: Vector3 in [Vector3(-20, 0, 33), Vector3(34, 0, 33), Vector3(62, 0, 14)]:
		_caixas.append(c)
	_muros.append([Vector3(-44, 0, 62.5), 180.0])
	# Vagas dos pontos do mundo.
	for x: float in [-60.0, -40.0, 40.0, 60.0]:
		vaga(Vector3(x, 0, 20.5), 0.0)
	vaga(Vector3(-8, 0, 41.5), 180.0)
	vaga(Vector3(8, 0, 45.5), 0.0)
	for t: Array in [[Vector3(-70, 0, 58), Vector3.RIGHT], [Vector3(-40, 0, 58), Vector3.RIGHT],
			[Vector3(22, 0, 58), Vector3.RIGHT], [Vector3(52, 0, 58), Vector3.RIGHT]]:
		vaga_de_trecho(t[0], t[1])


# --- Prédio: paredes, fachada e tesouras do telhado --------------------------------------------------
func _predio() -> void:
	piso_xadrez(Rect2(-46, -36, 92, 54), 0.0, Color(0.9, 0.88, 0.82), Color(0.2, 0.2, 0.22), 3.0)
	# Fachada (sul): porta no meio e quatro vitrines.
	parede(Vector3(-46, 0, 18), Vector3(46, 0, 18), 7.0, PAREDE,
		[Vector2(16, 24), Vector2(28, 36), Vector2(41, 51), Vector2(56, 64), Vector2(68, 76)], 3.0)
	for x: float in [-26.0, -14.0, 14.0, 26.0]:
		_vitrines.append([Vector3(x, 0, 18.0), 0.0])
	# Toldo listrado e o letreiro em cima da porta.
	for i in 8:
		malha.caixa(Vector3(-5.25 + i * 1.5, 3.35, 19.4), Vector3(1.5, 0.08, 2.6), VERMELHO if i % 2 == 0 else Color(0.95, 0.92, 0.85),
			Vector3(-14, 0, 0))
	bloco(Vector3(0, 8.4, 18.1), Vector3(26, 2.8, 0.5), VERMELHO, 0.0, Color(0, 0, 0, 0), false)
	neon(Vector3(0, 8.5, 18.4), 0.0, "PIZZARIA 24H", Color(1.0, 0.9, 0.45), 0.03)
	# Fundos (norte): parte do estoque mais baixa (o telhado dele é andável), porta dos fundos e
	# porta de carga para a doca.
	parede(Vector3(-46, 0, -36), Vector3(-10, 0, -36), 5.0, PAREDE)
	parede(Vector3(-10, 0, -36), Vector3(46, 0, -36), 7.0, PAREDE, [Vector2(2, 8), Vector2(30, 37)], 4.0)
	# Laterais: portas para a varanda (oeste) e para o drive-thru (leste) e a janelinha do drive-thru.
	parede(Vector3(-46, 0, -36), Vector3(-46, 0, -22), 5.0, PAREDE)
	parede(Vector3(-46, 0, -22), Vector3(-46, 0, 18), 7.0, PAREDE, [Vector2(6, 12), Vector2(26, 32)], 3.6)
	parede(Vector3(46, 0, -36), Vector3(46, 0, 18), 7.0, PAREDE, [Vector2(20, 26), Vector2(34, 38), Vector2(44, 50)], 3.6)
	balcao(Vector3(45.0, 0, -2.0), Vector3(45.0, 0, 2.0), 1.0, 1.2, INOX, "Janela do drive-thru")
	# Tesouras do telhado e luminárias penduradas.
	var aco := Color(0.3, 0.3, 0.33)
	for z in range(-27, 18, 9):
		malha.viga(Vector3(-46, 7.0, z), Vector3(46, 7.0, z), Vector2(0.35, 0.35), aco)
		malha.viga(Vector3(-46, 7.0, z), Vector3(0, 9.2, z), Vector2(0.25, 0.25), aco)
		malha.viga(Vector3(46, 7.0, z), Vector3(0, 9.2, z), Vector2(0.25, 0.25), aco)
		for x in range(-36, 37, 12):
			malha.viga(Vector3(x, 7.0, z), Vector3(x, 7.0 + 2.2 * (1.0 - absf(x) / 46.0), z), Vector2(0.15, 0.15), aco)
			malha.viga(Vector3(x, 7.0, z), Vector3(x, 5.6, z), Vector2(0.03, 0.03), Color(0.1, 0.1, 0.1))
			malha.cilindro(Vector3(x, 5.25, z), 0.55, 0.35, 8, VERMELHO.darkened(0.2), Vector3.ZERO, 0.15)
			_malha_brilho(Color(1.0, 0.8, 0.5), 2.5).caixa(Vector3(x, 5.22, z), Vector3(0.6, 0.04, 0.6), Color.WHITE)
	for p: Vector3 in [Vector3(-24, 5, 8), Vector3(24, 5, 8), Vector3(0, 5, -12), Vector3(30, 5, -24), Vector3(-30, 5, -12)]:
		luz(p, Color(1.0, 0.75, 0.45), 16.0, 1.3)


## O telhado veio abaixo no meio: sobraram as telhas das beiradas, chapas penduradas nas tesouras e viga torta. As
## telhas e o entulho do chão são objetos do tema (RecheioDaPizzaria). Tudo acima de 7 m: a câmera nem encosta.
func _telhado_desabado() -> void:
	var ferro := Color(0.3, 0.3, 0.33)
	var telha := Color(0.62, 0.36, 0.26)
	var quedas := rng_do_telhado()
	var anterior := _mat(MAT_ONDULADO)
	var pecas := 0
	var tramos := [[-36.0, -27.0], [-27.0, -18.0], [-18.0, -9.0], [-9.0, 0.0], [0.0, 9.0], [9.0, 17.6]]
	for t in tramos.size():
		var z0: float = tramos[t][0]
		var z1: float = tramos[t][1]
		for i in 16:
			var x := -43.125 + i * 5.75
			if x < -10.0 and z0 < -22.0:
				if z1 < -22.0:
					continue  # o estoque tem a laje dele
				z0 = -21.8
			var y := 7.42 + 2.2 * (1.0 - absf(x) / 46.0)
			var tombo := -signf(x) * 2.74
			var cor := telha.darkened(quedas.randf_range(0.0, 0.35)).lerp(Color(0.5, 0.52, 0.55), 0.6 if quedas.randf() < 0.25 else 0.0)
			var ate_onde := 26.0 + 5.0 * sin(t * 2.1 + signf(x))
			if t == 0 or t == tramos.size() - 1:
				ate_onde -= 9.0
			var fundo := z1 - z0 - 0.12
			if absf(x) > ate_onde:
				malha.caixa(Vector3(x, y, (z0 + z1) * 0.5), Vector3(5.6, 0.08, fundo), cor, Vector3(0, 0, tombo))
				pecas += 1
			elif absf(x) > ate_onde - 6.5 and not (t == 0 and x > -13.0 and x < 1.0):  # ali fica o forro
				# A última de cada fila ficou pendurada pela tesoura.
				var torta := fundo * quedas.randf_range(0.45, 0.8)
				var inclina := quedas.randf_range(22.0, 40.0)
				malha.caixa(Vector3(x, y - 0.1 - sin(deg_to_rad(inclina)) * torta * 0.5, z0 + cos(deg_to_rad(inclina)) * torta * 0.5 + 0.2), Vector3(quedas.randf_range(3.0, 5.0), 0.08, torta), cor.darkened(0.15),
					Vector3(inclina, 0, tombo + quedas.randf_range(-8, 8)))
				pecas += 1
	malha.material = anterior
	# Terças partidas, com a ponta caindo para o buraco.
	for i in 12:
		var x := (22.0 + 5.0 * (i % 3)) * (1.0 if i % 2 else -1.0)
		var z := -22.0 + 3.4 * i
		var y := 7.2 + 2.2 * (1.0 - absf(x) / 46.0)
		malha.viga(Vector3(x, y, z), Vector3(x - signf(x) * 5.0, y - 0.7 - 0.12 * (i % 4), z + 1.2), Vector2(0.14, 0.14), ferro)
		malha.viga(Vector3(x - signf(x) * 5.0, y - 0.7 - 0.12 * (i % 4), z + 1.2), Vector3(x - signf(x) * 6.6, y - 1.7, z + 0.6), Vector2(0.12, 0.12), ferro)
		pecas += 1
	desabados.append(["PIZZARIA", Rect2(-46, -36, 92, 54), pecas])


## Sorteio só do telhado: mexer nele não muda o resto da fase.
static func rng_do_telhado() -> RandomNumberGenerator:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 24
	return sorteio


# --- Salão -----------------------------------------------------------------------------------------
func _salao() -> void:
	# Balcão de inox que separa o salão da cozinha (aberto no meio e nas pontas).
	balcao(Vector3(-32, 0, 1.5), Vector3(-4, 0, 1.5), 0.85, 1.1, INOX)
	balcao(Vector3(4, 0, 1.5), Vector3(32, 0, 1.5), 0.85, 1.1, INOX)
	for x: float in [-20.0, 20.0]:
		malha.caixa(Vector3(x, 1.1, 1.5), Vector3(0.6, 0.45, 0.5), Color(0.15, 0.15, 0.17))
	gap(Vector3(-18, 0, 1.5), Vector3(28, 4, 2.4), 0.0, "PULO DO BALCÃO", 700)
	# Mesas com toalha xadrez (vermelha) e bancos.
	for x: float in [-38.0, -30.0, -22.0, -14.0, 14.0, 22.0, 30.0, 38.0]:
		for z: float in [7.0, 13.0]:
			if rng.randf() < 0.85:
				mesa(Vector3(x, 0, z), rng.randf_range(-6, 6), VERMELHO if rng.randf() < 0.6 else Color(0.95, 0.92, 0.85))
	# Cardápio pendurado e o neon da Glub Cola.
	placa(Vector3(0, 5.4, 1.2), 0.0, "CARDÁPIO  •  MARGUERITA  •  CALABRESA  •  4 QUEIJOS", Color(0.12, 0.1, 0.1), Color(1.0, 0.92, 0.75), 22.0, false, 0.75)
	neon(Vector3(0, 6.4, 1.2), 0.0, MARCA + " — MATA A SEDE", VERDE_GLUB, 0.014)
	grafite(Vector3(-45.65, 3.0, 14.0), 90.0, "", 120)
	grafite(Vector3(45.65, 3.0, 12.0), -90.0, "", 120)
	for p: Vector3 in [Vector3(-44, 0, 15), Vector3(-44, 0, 1.5)]:
		vaga(p, 90.0)
	for p: Vector3 in [Vector3(44, 0, 15), Vector3(44, 0, 8)]:
		vaga(p, -90.0)
	_caixas.append(Vector3(0, 0, 10))


# --- Cozinha gigante ---------------------------------------------------------------------------------
func _cozinha() -> void:
	# Três fornos a lenha encostados nos fundos: lançam quem estiver na pá durante a labareda.
	for x: float in [2.0, 16.0, 30.0]:
		var forno := Lancador.new()
		forno.tipo = Lancador.Tipo.FORNO
		ponto_do_mundo(forno, Vector3(x, 0, -30), 0.0)
	gap(Vector3(4, 0, -20), Vector3(18, 6, 3), 180.0, "VOO DO FORNO", 1100)
	# Bancadas de inox (grind) e a mesa da massa (madeira).
	balcao(Vector3(-4, 0, -20), Vector3(12, 0, -20), 0.85, 1.2, INOX, "Bancada de inox")
	balcao(Vector3(18, 0, -20), Vector3(34, 0, -20), 0.85, 1.2, INOX, "Bancada de inox")
	balcao(Vector3(26, 0, -8), Vector3(42, 0, -8), 0.85, 1.2, INOX, "Bancada de montagem")
	balcao(Vector3(-40, 0, -10), Vector3(-20, 0, -10), 0.85, 1.6, MADEIRA_MESA, "Mesa da massa")
	for x: float in [-36.0, -30.0, -24.0]:
		malha.cilindro(Vector3(x, 0.87, -10), 0.7, 0.12, 10, Color(0.95, 0.88, 0.7))
	# Sacos de farinha empilhados viram um kicker para pular a mesa da massa.
	rampa(Vector3(-30, 0, -4), 180.0, 3.4, 3.5, 1.2, Color(0.9, 0.88, 0.8), Color(0.95, 0.93, 0.86), MAT_LISO)
	gap(Vector3(-30, 0, -10), Vector3(20, 4, 3), 0.0, "PULO DA MASSA", 800)
	# Quarter pipe encostado na parede do estoque.
	quarter_pipe(Vector3(-33, 0, -18.3), 180.0, 12.0, 3.0, 52.0, 1.0, Color(0.85, 0.85, 0.82), true, MAT_AZULEJO)
	# Câmara fria com engradados de Glub Cola na porta.
	comodo("CÂMARA FRIA", Vector3(40.6, 0, -31.8), 0.0, Vector3(10, 4.4, 7.6), Color(0.82, 0.86, 0.9), [[0, 0.0, 4.0]], Color(0.7, 0.8, 0.86), MAT_CHAPA)
	placa(Vector3(40.6, 3.75, -27.7), 0.0, "CÂMARA FRIA", Color(0.15, 0.35, 0.6), Color.WHITE, 4.0)
	engradados(Vector3(36, 0, -26.5), 0.0, 3, 3)
	engradados(Vector3(45, 0, -24), -90.0, 2, 3)
	for p: Vector3 in [Vector3(9, 0, -34.5), Vector3(23, 0, -34.5)]:
		vaga(p, 0.0)
	vaga(Vector3(44, 0, -18), -90.0)
	vaga(Vector3(-44, 0, -2), 90.0)
	for c: Vector3 in [Vector3(-40, 0, -4), Vector3(8, 0, -26), Vector3(40, 0, -14)]:
		_caixas.append(c)


# --- Estoque e telhado com a pizza gigante ----------------------------------------------------------
func _estoque() -> void:
	# Paredes internas do estoque (as externas são do prédio) e a laje andável a 5 m.
	parede(Vector3(-46, 0, -22), Vector3(-10, 0, -22), 5.0, PAREDE.darkened(0.1), [Vector2(30, 34)], 3.4)
	parede(Vector3(-10, 0, -36), Vector3(-10, 0, -22), 5.0, PAREDE.darkened(0.1), [Vector2(6, 10)], 3.4)
	bloco(Vector3(-28, 4.8, -29), Vector3(35.4, 0.4, 13.4), Color(0.5, 0.5, 0.52), 0.0, Color(0.42, 0.42, 0.45), true, MAT_CONCRETO)
	planta_chao.append([Rect2(-46, -36, 36, 14), 5.0, Color(0.42, 0.42, 0.45)])
	engradados(Vector3(-40, 0, -33), 0.0, 4, 4)
	engradados(Vector3(-24, 0, -34), 0.0, 3, 3)
	# Guarda-corpos do telhado (grind); o lado da cozinha fica aberto para cair dentro.
	guarda_corpo(Vector3(-45.6, 5.0, -35.6), Vector3(-33.0, 5.0, -35.6))
	guarda_corpo(Vector3(-27.0, 5.0, -35.6), Vector3(-10.4, 5.0, -35.6))
	guarda_corpo(Vector3(-45.6, 5.0, -35.6), Vector3(-45.6, 5.0, -22.4))
	# Forro em cima da porta dos fundos: só se entra pelo telhado.
	bloco(Vector3(-6, 4.77, -31.8), Vector3(8, 0.4, 7.6), Color(0.5, 0.4, 0.3), 0.0, Color(0.55, 0.45, 0.34), true, MAT_MADEIRA)
	comodo("FORRO", Vector3(-6, 5.0, -31.8), 0.0, Vector3(8, 4.0, 7.6), PAREDE.darkened(0.25), [[3, 0.0, 4.2]], Color(0.55, 0.45, 0.34))
	gap(Vector3(-24, 5.0, -18.5), Vector3(14, 6, 7), 0.0, "TELHADO DA PIZZA", 1000)
	# A placa: uma pizza gigante de pé, virada para o estacionamento.
	var centro := Vector3(-28, 12.5, -34.2)
	for x: float in [-31.0, -25.0]:
		malha.viga(Vector3(x, 5.0, -34.6), Vector3(x, 8.0, -34.6), Vector2(0.35, 0.35), Color(0.3, 0.3, 0.33))
	malha.cilindro(centro, 6.2, 0.6, 18, Color(0.85, 0.55, 0.22), Vector3(90, 0, 0))
	malha.cilindro(centro + Vector3(0, 0, 0.6), 5.4, 0.08, 18, Color(0.98, 0.78, 0.3), Vector3(90, 0, 0))
	var calabresa := Color(0.75, 0.15, 0.1)
	for i in 9:
		var angulo := TAU * i / 9.0 + 0.3
		var raio := 2.0 + (i % 3) * 1.1
		malha.cilindro(centro + Vector3(cos(angulo) * raio, sin(angulo) * raio, 0.68), 0.6, 0.06, 8, calabresa, Vector3(90, 0, 0))
	for i in 6:
		var angulo := TAU * i / 6.0
		malha.viga(centro + Vector3(0, 0, 0.75), centro + Vector3(cos(angulo) * 5.5, sin(angulo) * 5.5, 0.75), Vector2(0.06, 0.03), Color(0.55, 0.32, 0.12))
	neon(Vector3(-28, 5.9, -33.4), 0.0, "PIZZA 24H", Color(1.0, 0.35, 0.25), 0.02)
	luz(centro + Vector3(0, -2, 3), Color(1.0, 0.6, 0.3), 16.0, 1.6)
	_caixas.append(Vector3(-20, 5.0, -26))


# --- Beco de carga (norte) ---------------------------------------------------------------------------
func _beco() -> void:
	var piso := _cor("concreto").darkened(0.15)
	chao(Rect2(-75, -65, 150, 29), 0.0, piso, piso.darkened(0.08), 5.0, 1.0, true, MAT_CONCRETO)
	# Rampa de serviço até o telhado do estoque, com guarda-corpos inclinados.
	rampa_entre(Vector3(-30, 0, -60), Vector3(-30, 5.0, -36.3), 5.0, Color(0.55, 0.55, 0.58), MAT_CHAPA)
	for lado: float in [-1.0, 1.0]:
		guarda_corpo(Vector3(-30 + lado * 2.4, 0, -60), Vector3(-30 + lado * 2.4, 5.0, -36.4), 0.9)
	# Doca de carga com rampa e borda grindável.
	plataforma(Vector3(24, 0, -40), Vector3(20, 1.2, 8), Color(0.55, 0.52, 0.48))
	rampa_entre(Vector3(24, 0, -50), Vector3(24, 1.2, -44), 6.0)
	malha.viga(Vector3(14, 1.22, -44.05), Vector3(34, 1.22, -44.05), Vector2(0.08, 0.08), Color(0.95, 0.78, 0.12))
	trilho(Vector3(14.2, 1.28, -44.05), Vector3(20.8, 1.28, -44.05), "Borda da doca")
	trilho(Vector3(27.2, 1.28, -44.05), Vector3(33.8, 1.28, -44.05), "Borda da doca")
	engradados(Vector3(16, 1.2, -38), 0.0, 3, 3)
	engradados(Vector3(32, 1.2, -38.5), 0.0, 2, 4)
	caminhao_glub(Vector3(46, 0, -48), 90.0)
	# Caçambas, sacos de lixo e o muro pichado do fundo.
	cacamba(Vector3(-4, 0, -40), 0.0)
	cacamba(Vector3(-50, 0, -40), 0.0, Color(0.45, 0.2, 0.12))
	espalhar_entulho(16, Rect2(-74, -64, 148, 26), [Rect2(-34, -62, 8, 28), Rect2(12, -52, 24, 18), Rect2(40, -52, 13, 8),
		Rect2(-73, -57, 22, 14), Rect2(-13, -63, 20, 14), Rect2(49, -62, 14, 22)])
	for x: float in [-60.0, -10.0, 30.0, 60.0]:
		grafite(Vector3(x, 2.2, -64.45), 0.0, "", 150)
	grafite(Vector3(0, 2.4, -36.35), 180.0, "PEDIU, CHEGOU", 140)
	for p: Vector3 in [Vector3(-50, 0, -60), Vector3(24, 1.2, -40)]:
		_caixas.append(p)
	_muros.append([Vector3(-46, 0, -62.5), 0.0])
	_muros.append([Vector3(12, 0, -62.5), 0.0])
	for p: Vector3 in [Vector3(-56, 0, -38.5), Vector3(0, 0, -44.5), Vector3(38, 0, -38.5)]:
		vaga(p, 180.0)
	for x: float in [-20.0, 20.0]:
		vaga(Vector3(x, 0, -63.5), 0.0)
	poste_urbano(Vector3(-40, 0, -45), 0.0, _cor("luz"))
	poste_urbano(Vector3(40, 0, -58), 0.0, _cor("luz"))
	vaga_de_trecho(Vector3(-72, 0, -50), Vector3.RIGHT)
	vaga_de_trecho(Vector3(-12, 0, -56), Vector3.RIGHT)
	vaga_de_trecho(Vector3(56, 0, -60), Vector3.BACK)


# --- Laterais: varanda (oeste) e drive-thru (leste) --------------------------------------------------
func _lados() -> void:
	var piso := _cor("concreto")
	chao(Rect2(-75, -36, 29, 54), 0.0, piso, piso.darkened(0.08), 4.0, 1.0, true, MAT_CALCADA)
	var asfalto := _cor("asfalto")
	chao(Rect2(46, -36, 29, 54), 0.0, asfalto, asfalto.lightened(0.05), 6.0, 1.0, true, MAT_ASFALTO)
	# Varanda: mesas com guarda-sol.
	for x: float in [-58.0, -52.0]:
		for z: float in [4.0, 10.0, 16.0]:
			mesa(Vector3(x, 0, z), 90.0, Color(0.95, 0.92, 0.85))
			malha.viga(Vector3(x, 0.8, z), Vector3(x, 2.6, z), Vector2(0.05, 0.05), Color(0.3, 0.3, 0.3))
			malha.cilindro(Vector3(x, 2.3, z), 1.6, 0.5, 8, VERMELHO if int(z) % 4 == 0 else VERDE_GLUB.darkened(0.3), Vector3.ZERO, 0.05)
	# Half-pipe improvisado atrás da varanda.
	half_pipe(Vector3(-61, 0, -20), 0.0, 10.0, 8.0, 3.2, 52.0, 2.5, Color(0.6, 0.45, 0.3))
	grafite(Vector3(-74.45, 2.2, -20), 90.0, "", 150)
	# Drive-thru: faixa, pórtico com a barra de altura (grind) e o painel do cardápio.
	faixa(Vector3(54, 0, -36), Vector3(54, 0, 18), 0.2, Color(0.95, 0.8, 0.15))
	for x: float in [50.0, 58.0]:
		bloco(Vector3(x, 1.7, 10), Vector3(0.4, 3.4, 0.4), Color(0.95, 0.8, 0.15), 0.0)
	malha.viga(Vector3(49.7, 3.45, 10), Vector3(58.3, 3.45, 10), Vector2(0.18, 0.18), Color(0.95, 0.8, 0.15))
	trilho(Vector3(50.2, 3.6, 10), Vector3(57.8, 3.6, 10), "Barra de altura")
	placa(Vector3(54, 4.2, 10), 0.0, "DRIVE-THRU", VERMELHO, Color(1.0, 0.95, 0.8), 6.0, true)
	bloco(Vector3(60, 1.5, -6), Vector3(0.4, 3.0, 4.0), Color(0.15, 0.15, 0.17), 0.0)
	placa(Vector3(59.75, 2.1, -6), -90.0, "PEÇA AQUI", Color(0.15, 0.15, 0.17), Color(1.0, 0.85, 0.3), 3.6, true)
	comodo("ESCRITÓRIO", Vector3(65, 0, 3), 0.0, Vector3(9, 4.4, 9), PAREDE, [[3, 0.0, 4.0], [2, 0.0, 3.4]], Color(0.5, 0.42, 0.36))
	grafite(Vector3(74.45, 2.2, -14), -90.0, "", 150)
	_muros.append([Vector3(-72.5, 0, -40), 90.0])
	_muros.append([Vector3(72.5, 0, -40), -90.0])
	_caixas.append(Vector3(-61, 0, -20))
	vaga(Vector3(-73, 0, -34), 90.0)
	vaga(Vector3(-48, 0, -4), 90.0)
	for z: float in [-20.0, 4.0]:
		vaga(Vector3(73, 0, z), -90.0)
	poste_urbano(Vector3(-48, 0, -32), -90.0, _cor("luz"))
	poste_urbano(Vector3(48.5, 0, -24), 90.0, _cor("luz"))
	vaga_de_trecho(Vector3(-68, 0, -6), Vector3.BACK)
	vaga_de_trecho(Vector3(66, 0, -32), Vector3.BACK)
