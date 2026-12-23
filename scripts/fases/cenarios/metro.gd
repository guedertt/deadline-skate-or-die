extends ConstrutorDeLugar
## Fase 3 — Metrô Linha Final: estação a céu aberto em dois andares. O caminhão da Glub Cola
## desceu por aqui (está de bico na plataforma sul, virou rampa).
##  - Rua (y = 0): praça norte com a estação, a banca e os canteiros (o skatista começa aqui);
##    praça sul com o terminal de ônibus e os táxis. Duas passarelas cruzam a vala.
##  - Vala (y = -5 nas plataformas, -6,2 no leito): duas plataformas compridas, quatro escadas
##    rolantes da rua até elas (corrimãos inclinados para grind), o trem parado na linha 1 (teto
##    grindável) e a linha 2 com o terceiro trilho energizado e o TREM QUE NÃO PARA
##    (TremDaLinha): luzes vermelhas e buzina, depois a composição atravessa de túnel a túnel.
##  - Nas pontas, as bocas dos túneis (escuras) e rampas das plataformas para o leito.

const LEITO := -6.2
const PLATAFORMA := -5.0
const BORDA_DA_VALA := 84.0
const PISO_RUA := Color(0.6, 0.6, 0.64)
const AZULEJO := Color(0.78, 0.84, 0.86)
const CORRIMAO := Color(0.1, 0.1, 0.11)


func _construir() -> void:
	recheio = RecheioDoMetro.new(self)
	paleta.merge({
		"nome": "METRÔ LINHA FINAL",
		"concreto": Color(0.62, 0.62, 0.66), "asfalto": Color(0.22, 0.22, 0.26), "calcada": Color(0.7, 0.7, 0.72),
		"muro": Color(0.5, 0.52, 0.58), "fundo": Color(0.12, 0.12, 0.2), "luz": Color(0.85, 0.92, 1.0),
		"destaques": [Color(1.0, 0.85, 0.15), Color(0.95, 0.25, 0.2), Color(0.25, 0.6, 1.0), VERDE_GLUB],
		"destruicao": 0.3, "janelas": 0.35,
	}, true)
	# Fio elétrico na praça, respiros do metrô soltando vapor (bueiros), postes que tombam e
	# geladeiras de Glub Cola nas plataformas.
	mundo = {"fio_eletrico": 1, "bueiro": 3, "esconderijo": 1, "sobrevivente": 2, "barril": 2, "poste": 3,
		"refri": 3, "cofre": 1, "hidrante": 1, "sucateiro": 1}
	iniciar_lugar(Vector2(90, 55), Vector3(0, 0.4, -36), 0.0)
	fundo_do_lugar(60, Vector2(30, 110))
	cercar(5.0, _cor("muro"), MAT_CONCRETO)
	_ruas()
	_vala()
	_laje_quebrada()
	_trilhos_e_trens()
	_escadas_e_passarelas()
	_praca_norte()
	_praca_sul()
	ponto_arena = Vector3(42, 0, -37)
	fechar_lugar()


# --- Rua: pisos das praças e tampas sobre os túneis ---------------------------------------------------
func _ruas() -> void:
	chao(Rect2(-90, -55, 180, 35), 0.0, PISO_RUA, PISO_RUA.darkened(0.08), 4.0, 1.0, true, MAT_BLOQUETE)
	chao(Rect2(-90, 20, 180, 35), 0.0, PISO_RUA.darkened(0.05), PISO_RUA.darkened(0.12), 4.0, 1.0, true, MAT_BLOQUETE)
	for x: float in [-90.0, BORDA_DA_VALA]:
		chao(Rect2(x, -20, 6, 40), 0.0, PISO_RUA, PISO_RUA.darkened(0.08), 4.0, 1.0, true, MAT_CONCRETO)
	# Faixa de asfalto no norte (carros largados) e no sul (corredor dos ônibus).
	faixa(Vector3(-90, 0, -52), Vector3(90, 0, -52), 5.0, _cor("asfalto"))
	faixa(Vector3(-90, 0, 46), Vector3(90, 0, 46), 7.0, _cor("asfalto"))
	for x in range(-80, 81, 10):
		faixa(Vector3(x, 0, 46), Vector3(x + 5, 0, 46), 0.2, Color(0.95, 0.85, 0.2))


# --- A vala: leito, plataformas, paredes e túneis ------------------------------------------------------
func _vala() -> void:
	chao(Rect2(-BORDA_DA_VALA, -20, BORDA_DA_VALA * 2.0, 40), LEITO, Color(0.32, 0.3, 0.28), Color(0.38, 0.35, 0.32), 4.0, 1.0, true, MAT_TERRA)
	for lado: float in [-1.0, 1.0]:
		# Plataforma (1,2 m acima do leito), faixa amarela e borda grindável.
		plataforma(Vector3(0, LEITO, lado * 14.0), Vector3(156, 1.2, 12), AZULEJO.darkened(0.25), 0.0, MAT_AZULEJO)
		planta_chao.append([Rect2(-78, lado * 14.0 - 6.0, 156, 12), PLATAFORMA, AZULEJO.darkened(0.25)])
		faixa(Vector3(-78, PLATAFORMA, lado * 8.5), Vector3(78, PLATAFORMA, lado * 8.5), 0.5, Color(0.95, 0.8, 0.1))
		malha.viga(Vector3(-78, PLATAFORMA + 0.02, lado * 8.02), Vector3(78, PLATAFORMA + 0.02, lado * 8.02), Vector2(0.08, 0.08), COR_METAL)
		trilho(Vector3(-77, PLATAFORMA + 0.07, lado * 8.02), Vector3(-2, PLATAFORMA + 0.07, lado * 8.02), "Borda da plataforma")
		trilho(Vector3(2, PLATAFORMA + 0.07, lado * 8.02), Vector3(77, PLATAFORMA + 0.07, lado * 8.02), "Borda da plataforma")
		# Rampas nas pontas para descer ao leito.
		for ponta: float in [-1.0, 1.0]:
			rampa_entre(Vector3(ponta * 82.0, LEITO, lado * 14.0), Vector3(ponta * 78.0, PLATAFORMA, lado * 14.0), 12.0,
				AZULEJO.darkened(0.35), MAT_CONCRETO)
		# Paredes da vala: azulejo, faixa azul, cartazes e luminárias.
		var z := lado * 20.3
		var face := z - lado * 0.31
		# A parede norte tem as duas bocas do túnel de serviço.
		var trechos := [Vector2(-BORDA_DA_VALA, BORDA_DA_VALA)] if lado > 0.0 else [Vector2(-BORDA_DA_VALA, -28.0), Vector2(-24.0, 6.0), Vector2(10.0, BORDA_DA_VALA)]
		for t: Vector2 in trechos:
			var meio := (t.x + t.y) * 0.5
			bloco(Vector3(meio, LEITO * 0.5 - 0.02, z), Vector3(t.y - t.x, -LEITO - 0.04, 0.6), Color(0.45, 0.45, 0.48), 0.0, PISO_RUA, true, MAT_CONCRETO)
			# Guia de metal na beirada: fecha o encontro da calçada com a parede.
			malha.caixa(Vector3(meio, -0.02, lado * 20.0), Vector3(t.y - t.x, 0.08, 0.1), COR_METAL)
			var anterior := _mat(MAT_AZULEJO)
			malha.caixa(Vector3(meio, -3.0, face), Vector3(t.y - t.x, 2.6, 0.02), AZULEJO)
			malha.caixa(Vector3(meio, -1.55, face - lado * 0.005), Vector3(t.y - t.x, 0.3, 0.02), Color(0.15, 0.35, 0.75))
			malha.material = anterior
		if lado < 0.0:
			_tunel_de_servico()
		var rot := 0.0 if lado < 0.0 else 180.0
		for i in 7:
			var x := -66.0 + i * 22.0
			if lado < 0.0 and i == 2:
				continue  # boca do túnel de serviço
			if i % 3 == 1:
				placa(Vector3(x, -3.0, face - lado * 0.05), rot, MARCA + " — A SEDE NÃO ESPERA", Color(0.08, 0.3, 0.1), VERDE_GLUB, 7.0, true, 0.9)
			elif i % 3 == 0:
				placa(Vector3(x, -3.0, face - lado * 0.05), rot, "LINHA FINAL", Color(0.12, 0.28, 0.7), Color.WHITE, 6.0, false, 1.1)
			else:
				grafite(Vector3(x, -3.2, face - lado * 0.04), rot, "", 130)
			_malha_brilho(Color(0.85, 0.95, 1.0), 2.2).caixa(Vector3(x + 11.0, -0.9, face - lado * 0.06), Vector3(3.0, 0.12, 0.1), Color.WHITE)
		for x: float in [-55.0, 0.0, 55.0]:
			luz(Vector3(x, -1.5, lado * 14.0), Color(0.85, 0.92, 1.0), 18.0, 1.2)
	# Bocas dos túneis nas pontas (escuras e fechadas lá dentro).
	for ponta: float in [-1.0, 1.0]:
		parede(Vector3(ponta * BORDA_DA_VALA, LEITO, -20), Vector3(ponta * BORDA_DA_VALA, LEITO, 20), -LEITO - 0.04, Color(0.42, 0.42, 0.45),
			[Vector2(12, 28)], 5.0, 0.8, MAT_CONCRETO)
		bloco(Vector3(ponta * (BORDA_DA_VALA + 3.4), LEITO + 2.5, 0), Vector3(6.0, 5.0, 16.0), Color(0.01, 0.01, 0.012), 0.0,
			Color(0, 0, 0, 0), true, MAT_LISO)
		placa(Vector3(ponta * (BORDA_DA_VALA - 0.45), -0.7, 0), -90.0 * ponta, "TÚNEL — NÃO ENTRE", Color(0.75, 0.12, 0.1), Color.WHITE, 6.0)
		for z: float in [-7.0, 7.0]:
			_malha_brilho(Color(1.0, 0.15, 0.1) if z < 0.0 else Color(0.2, 1.0, 0.3), 3.0).caixa(
				Vector3(ponta * (BORDA_DA_VALA - 0.45), -2.0, z), Vector3(0.2, 0.3, 0.3), Color.WHITE)


## A laje que cobria a estação caiu: sobrou o beiço quebrado nas duas beiradas, com o vergalhão para fora, e viga partida.
## O entulho das plataformas é objeto do tema (RecheioDoMetro).
func _laje_quebrada() -> void:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 62
	var concreto := Color(0.5, 0.5, 0.52)
	var anterior := _mat(MAT_CONCRETO)
	var pecas := 0
	for lado: float in [-1.0, 1.0]:
		var vaos := [Vector2(-4, 4), Vector2(56, 64), Vector2(-56, -32), Vector2(24, 48)] if lado < 0.0 else [Vector2(-4, 4), Vector2(56, 64), Vector2(-50, -24), Vector2(32, 56), Vector2(-76, -64)]
		var x := -80.0
		while x < 80.0:
			var largo := sorteio.randf_range(1.8, 4.2)
			var meio := x + largo * 0.5
			x += largo + 0.08
			if vaos.any(func(v: Vector2) -> bool: return meio + largo * 0.5 > v.x and meio - largo * 0.5 < v.y):
				continue
			var fora := sorteio.randf_range(0.5, 1.7)
			malha.caixa(Vector3(meio, -0.36 - 0.012 * (pecas % 4), lado * (19.9 - fora * 0.5)), Vector3(largo, 0.4, fora), concreto.darkened(sorteio.randf_range(0.0, 0.25)), Vector3(lado * sorteio.randf_range(1.0, 7.0), sorteio.randf_range(-5, 5), 0))
			for k in 3:
				var p := Vector3(meio + (k - 1) * largo * 0.3, -0.4, lado * (19.9 - fora))
				malha.viga(p, p + Vector3(sorteio.randf_range(-0.3, 0.3), sorteio.randf_range(-0.7, 0.1), -lado * sorteio.randf_range(0.5, 1.1)), Vector2(0.04, 0.04), Color(0.45, 0.24, 0.14))
			pecas += 1
		for xv: float in ([-14.0, 14.0, 52.0] if lado < 0.0 else [-58.0, -14.0, 14.0]):
			# Viga mestra partida no meio.
			malha.viga(Vector3(xv, -0.75, lado * 20.0), Vector3(xv + 0.4, -1.5, lado * 14.6), Vector2(0.6, 0.7), concreto.darkened(0.15))
			for k in 4:
				malha.viga(Vector3(xv + 0.2 + 0.13 * k, -1.35 - 0.1 * (k % 2), lado * 14.7), Vector3(xv - 0.3 + 0.4 * k, -2.0 - 0.25 * (k % 3), lado * 13.3), Vector2(0.05, 0.05), Color(0.45, 0.24, 0.14))
			pecas += 1
	malha.material = anterior
	desabados.append(["ESTAÇÃO", Rect2(-84, -20, 168, 40), pecas])


## Corredor por trás da parede norte, na altura da plataforma, ligando as duas bocas.
func _tunel_de_servico() -> void:
	var cor := Color(0.36, 0.38, 0.4)
	plataforma(Vector3(-9, LEITO, -23.4), Vector3(40, 1.2, 6.2), cor, 0.0, MAT_CONCRETO)
	bloco(Vector3(-9, LEITO * 0.5 - 0.02, -26.6), Vector3(40.6, -LEITO - 0.04, 0.4), cor, 0.0, cor, true, MAT_TIJOLO)
	for x: float in [-29.2, 11.2]:
		bloco(Vector3(x, LEITO * 0.5 - 0.02, -23.4), Vector3(0.38, -LEITO - 0.04, 6.5), cor, 0.0, cor, true, MAT_TIJOLO)
	for k in 3:
		malha.viga(Vector3(-29, -1.35 - k * 0.3, -26.2), Vector3(11, -1.35 - k * 0.3, -26.2), Vector2(0.16, 0.16), [Color(0.7, 0.3, 0.2), Color(0.3, 0.5, 0.6), COR_METAL][k])
	# O teto do corredor (por cima dele passa a calçada).
	malha.caixa(Vector3(-9, -0.56, -23.4), Vector3(39.9, 0.9, 6.0), cor.darkened(0.25))
	for x in range(-26, 10, 6):
		malha.caixa(Vector3(x, -1.08, -23.4), Vector3(0.4, 0.2, 5.96), cor.lightened(0.05))
	for x: float in [-20.0, 2.0]:
		luz(Vector3(x, -1.6, -23.4), Color(1.0, 0.6, 0.35), 11.0, 1.4)
		_malha_brilho(Color(1.0, 0.7, 0.4), 2.2).caixa(Vector3(x, -1.12, -23.4), Vector3(1.4, 0.1, 0.2), Color.WHITE)
	lugares.append({"nome": "TÚNEL DE SERVIÇO", "centro": Vector3(-9, PLATAFORMA, -23.4), "meia": Vector2(19, 2.8), "rotacao": 0.0,
		"portas": [Vector3(-26, PLATAFORMA, -18.0), Vector3(8, PLATAFORMA, -18.0)]})


# --- Trilhos, o trem parado e o trem que passa ----------------------------------------------------------
func _trilhos_e_trens() -> void:
	var dormente := Color(0.22, 0.17, 0.13)
	for zt: float in [-4.0, 4.0]:
		for x in range(-88, 89, 2):
			malha.caixa(Vector3(x, LEITO + 0.04, zt), Vector3(0.5, 0.08, 2.4), dormente)
		for lado: float in [-0.72, 0.72]:
			malha.caixa(Vector3(0, LEITO + 0.12, zt + lado), Vector3(BORDA_DA_VALA * 2.0 + 12.0, 0.14, 0.12), COR_METAL)
	# Linha 1: trilhos grindáveis fora do trem parado.
	for lado: float in [-0.72, 0.72]:
		trilho(Vector3(-80, LEITO + 0.24, -4.0 + lado), Vector3(-44, LEITO + 0.24, -4.0 + lado), "Trilho")
		trilho(Vector3(16, LEITO + 0.24, -4.0 + lado), Vector3(80, LEITO + 0.24, -4.0 + lado), "Trilho")
	_trem_parado(-42.0, -4.0, 3)
	# Linha 2: terceiro trilho energizado (choque) e o trem que não para.
	malha.caixa(Vector3(0, LEITO + 0.25, 6.3), Vector3(BORDA_DA_VALA * 2.0, 0.3, 0.3), Color(0.3, 0.3, 0.32))
	_malha_brilho(Color(0.3, 0.75, 1.0), 2.5).caixa(Vector3(0, LEITO + 0.42, 6.3), Vector3(BORDA_DA_VALA * 2.0, 0.04, 0.2), Color.WHITE)
	for x in range(-72, 73, 18):
		perigo(Vector3(x, LEITO + 0.1, 6.3), 1.1, 20.0, "eletrico")
	var trem := TremDaLinha.new()
	trem.name = "TremDaLinha"
	trem.position = Vector3(0, LEITO + 0.18, 4.0)
	trem.de_x = -120.0
	trem.ate_x = 120.0
	_objetos.add_child(trem)
	for x in range(-70, 71, 20):
		trem.adicionar_aviso(Vector3(x, PLATAFORMA + 0.08, 8.6))
	# Gap: da plataforma norte, por cima das duas linhas, até a plataforma sul.
	rampa(Vector3(40, PLATAFORMA, -12.2), 0.0, 3.0, 3.0, 1.0, COR_MADEIRA, Color(0.32, 0.3, 0.28))
	gap(Vector3(40, PLATAFORMA, 0), Vector3(8, 7, 16), 180.0, "PULO DA LINHA", 1400)


## Composição parada: vagões com o teto grindável (só se alcança caindo da rua).
func _trem_parado(x_inicio: float, z: float, vagoes: int) -> void:
	var corpo := Color(0.74, 0.76, 0.8)
	var base_y := LEITO + 0.5
	for i in vagoes:
		var cx := x_inicio + i * 16.8 + 8.0
		bloco(Vector3(cx, base_y + 1.7, z), Vector3(16, 3.4, 3.1), corpo, 0.0, corpo.lightened(0.1), true, MAT_CHAPA)
		malha.caixa(Vector3(cx, base_y + 0.8, z), Vector3(16.02, 0.3, 3.2), Color(0.15, 0.35, 0.75))
		malha.caixa(Vector3(cx, base_y - 0.2, z), Vector3(13.0, 0.6, 2.6), Color(0.12, 0.12, 0.13))
		for lado: float in [-1.0, 1.0]:
			for k in 6:
				malha.caixa(Vector3(cx - 6.5 + k * 2.6, base_y + 2.2, z + lado * 1.565), Vector3(1.7, 1.0, 0.02), Color(0.1, 0.12, 0.15))
			trilho(Vector3(cx - 7.6, base_y + 3.45, z + lado * 1.2), Vector3(cx + 7.6, base_y + 3.45, z + lado * 1.2), "Teto do trem")
		grafite(Vector3(cx, base_y + 1.3, z + 1.57), 0.0, "", 110)
	gap(Vector3(-14, 0, -20.5), Vector3(26, 7, 15), 180.0, "SALTO PRO VAGÃO", 900)
	_caixas.append(Vector3(-20, base_y + 3.4, z))


# --- Escadas rolantes e passarelas -------------------------------------------------------------------
func _escadas_e_passarelas() -> void:
	_escada_rolante(-50.0, -18.0, 1.0)
	_escada_rolante(30.0, -18.0, 1.0)
	_escada_rolante(-30.0, 18.0, -1.0)
	_escada_rolante(50.0, 18.0, -1.0)
	for x: float in [0.0, 60.0]:
		bloco(Vector3(x, -0.3, 0), Vector3(5, 0.6, 40), Color(0.5, 0.5, 0.54), 0.0, PISO_RUA, true, MAT_CONCRETO)
		bloco(Vector3(x, (LEITO - 0.6) * 0.5, 0), Vector3(1.0, -LEITO - 0.6, 1.0), Color(0.42, 0.42, 0.45), 0.0)
		for lado: float in [-1.0, 1.0]:
			guarda_corpo(Vector3(x + lado * 2.3, 0, -20), Vector3(x + lado * 2.3, 0, 20), 1.0)
		for lado: float in [-1.0, 1.0]:
			placa(Vector3(x + lado * 2.56, -0.9, 0), 90.0 * lado, "LINHA FINAL ➜ USINA", Color(0.12, 0.28, 0.7), Color.WHITE, 4.6)
	# Guarda-corpo na beira da vala, com vãos nas passarelas, escadas e onde o caminhão caiu.
	guarda_corpo_com_vaos(-BORDA_DA_VALA, BORDA_DA_VALA, -19.9, 0.0, [Vector2(-2.6, 2.6), Vector2(57.4, 62.6), Vector2(-54.5, -49.5),
		Vector2(25.5, 30.5)])
	guarda_corpo_com_vaos(-BORDA_DA_VALA, BORDA_DA_VALA, 19.9, 0.0, [Vector2(-2.6, 2.6), Vector2(57.4, 62.6), Vector2(-30.5, -25.5),
		Vector2(49.5, 54.5), Vector2(-73.5, -66.5)])


## Escada rolante da rua (y 0) até a plataforma, ao longo de X (`sentido` ±1), encostada na parede
## da vala; patamar na altura da rua e corrimãos inclinados grindáveis.
func _escada_rolante(x0: float, z: float, sentido: float) -> void:
	var fim := x0 + sentido * 16.0
	bloco(Vector3(x0 - sentido * 2.0, -0.25, z), Vector3(4.0, 0.5, 4.0), Color(0.3, 0.3, 0.33), 0.0, Color(0.55, 0.55, 0.58), true, MAT_CHAPA)
	rampa_entre(Vector3(fim, PLATAFORMA, z), Vector3(x0, 0.0, z), 4.0, Color(0.22, 0.22, 0.24), MAT_CHAPA)
	for i in 20:
		var t := (i + 0.5) / 20.0
		malha.caixa(Vector3(lerpf(x0, fim, t), lerpf(0.0, PLATAFORMA, t) + 0.01, z), Vector3(0.06, 0.03, 3.4), Color(0.55, 0.55, 0.58))
	for lado: float in [-1.0, 1.0]:
		guarda_corpo(Vector3(x0, 0.0, z + lado * 1.85), Vector3(fim, PLATAFORMA, z + lado * 1.85), 1.0, CORRIMAO)
		malha.viga(Vector3(x0, 0.5, z + lado * 1.95), Vector3(fim, PLATAFORMA + 0.5, z + lado * 1.95), Vector2(0.05, 0.9), Color(0.4, 0.42, 0.45))
	placa(Vector3(x0 - sentido * 2.0, 2.6, z), 90.0 * sentido, "ESCADA ROLANTE", Color(0.12, 0.28, 0.7), Color.WHITE, 3.6)
	malha.viga(Vector3(x0 - sentido * 2.0, 0, z + 1.8), Vector3(x0 - sentido * 2.0, 2.2, z + 1.8), Vector2(0.08, 0.08), COR_METAL)
	gap(Vector3(x0 + sentido * 8.0, 0, z), Vector3(4, 7, 16), -90.0 * sentido, "VOO DA ESCADA ROLANTE", 1000)


# --- Praça norte: estação, banca, canteiros ------------------------------------------------------------
func _praca_norte() -> void:
	# Pavilhão da estação com marquise e catracas.
	comodo("BILHETERIA", Vector3(0, 0, -50.4), 0.0, Vector3(24, 5.0, 7.6), Color(0.35, 0.38, 0.45), [[0, 0.0, 8.0], [1, 0.0, 4.0], [3, 0.0, 4.0]], Color(0.62, 0.66, 0.7))
	malha.caixa(Vector3(0, 5.3, -44.5), Vector3(28, 0.4, 7), Color(0.85, 0.85, 0.88))
	for x: float in [-13.0, 13.0]:
		malha.viga(Vector3(x, 0, -41.5), Vector3(x, 5.1, -41.5), Vector2(0.25, 0.25), COR_METAL)
		colisao_caixa(Vector3(x, 2.5, -41.5), Vector3(0.3, 5.0, 0.3))
	placa(Vector3(0, 6.2, -41.1), 0.0, "ESTAÇÃO LINHA FINAL", Color(0.12, 0.28, 0.7), Color.WHITE, 12.0, true, 1.2)
	for x in range(-9, 10, 3):
		bloco(Vector3(x, 0.5, -45.5), Vector3(0.5, 1.0, 1.2), Color(0.25, 0.25, 0.28), 0.0)
		malha.viga(Vector3(x + 0.25, 0.9, -45.5), Vector3(x + 1.4, 0.9, -45.5), Vector2(0.05, 0.05), COR_METAL)
	trilho(Vector3(-9.2, 1.08, -45.5), Vector3(9.2, 1.08, -45.5), "Catracas")
	comodo("CABINE", Vector3(70, PLATAFORMA, -16), 0.0, Vector3(8, 4.0, 6.6), Color(0.8, 0.62, 0.2), [[0, 0.0, 4.0], [3, 0.0, 3.4]], Color(0.4, 0.42, 0.44), MAT_CHAPA)
	# Banca de jornal, canteiros, bancos e ledges.
	bloco(Vector3(-30, 1.4, -44), Vector3(4.0, 2.8, 2.6), Color(0.15, 0.42, 0.25), 0.0, Color(0.12, 0.3, 0.18), true, MAT_ONDULADO)
	placa(Vector3(-30, 2.4, -42.65), 0.0, "BANCA", Color(0.95, 0.85, 0.2), Color(0.1, 0.1, 0.1), 3.6)
	canteiro(Vector3(-55, 0, -46), Vector2(10, 5))
	canteiro(Vector3(22, 0, -50), Vector2(8, 4))
	ledge(Vector3(-82, 0, -26), Vector3(-66, 0, -26), 0.45, 0.8, _cor("concreto"))
	for x: float in [-20.0, 18.0]:
		banco(Vector3(x, 0, -30), 0.0, 4.0)
	for x: float in [-70.0, -35.0, 10.0, 70.0]:
		poste_urbano(Vector3(x, 0, -23), 0.0, _cor("luz"))
	for x: float in [-75.0, -45.0, 45.0, 75.0]:
		carro_kenney(Vector3(x, 0, -52), 90.0, "", rng.randf() < 0.4)
	ponto_de_onibus(Vector3(60, 0, -48.5), 180.0)
	grafite(Vector3(-50, 2.0, -54.45), 0.0, "PRÓXIMA PARADA: NENHUMA", 150)
	grafite(Vector3(70, 2.0, -54.45), 0.0, "", 150)
	for p: Vector3 in [Vector3(-40, 0, -30), Vector3(70, 0, -44)]:
		_caixas.append(p)
	_muros.append([Vector3(-87.5, 0, -40), 90.0])
	for p: Vector3 in [Vector3(-80, 0, -50.5), Vector3(80, 0, -48)]:
		vaga(p, 0.0)
	vaga(Vector3(-36, 0, -24), 180.0)
	vaga(Vector3(-88, 0, -30), 90.0)
	vaga_de_trecho(Vector3(-82, 0, -36), Vector3.RIGHT)
	vaga_de_trecho(Vector3(-62, 0, -28), Vector3.RIGHT)
	vaga_de_trecho(Vector3(64, 0, -30), Vector3.RIGHT)
	# Plataforma norte: geladeiras, bancos e o trecho livre da ponta oeste.
	for x: float in [-20.0, 20.0, 62.0]:
		vaga(Vector3(x, PLATAFORMA, -19.2), 0.0)
	for x: float in [-10.0, 50.0]:
		banco(Vector3(x, PLATAFORMA, -16.5), 0.0, 3.5)
	_caixas.append(Vector3(-30, PLATAFORMA, -12))
	_muros.append([Vector3(-3, PLATAFORMA, -19.0), 0.0])
	vaga_de_trecho(Vector3(-76, PLATAFORMA, -14), Vector3.RIGHT)


# --- Praça sul: terminal de ônibus, táxis e o caminhão que caiu ------------------------------------------
func _praca_sul() -> void:
	for x: float in [-20.0, 2.0, 24.0]:
		onibus(Vector3(x, 0, 46), 90.0, [Color(0.85, 0.65, 0.12), Color(0.2, 0.5, 0.8), Color(0.75, 0.2, 0.15)][int(x + 20) % 3])
	for x: float in [-30.0, 14.0, 36.0]:
		ponto_de_onibus(Vector3(x, 0, 40.5), 0.0)
	for x: float in [40.0, 48.0, 56.0]:
		carro_kenney(Vector3(x, 0, 52.5), 90.0, "taxi.glb", rng.randf() < 0.3)
	bloco(Vector3(66, 1.4, 44), Vector3(4.5, 2.8, 3.0), Color(0.85, 0.45, 0.15), 0.0, Color(0.6, 0.3, 0.1), true, MAT_ONDULADO)
	placa(Vector3(66, 2.4, 42.45), 180.0, "PASTEL", Color(0.95, 0.85, 0.2), Color(0.5, 0.1, 0.05), 3.6)
	for x: float in [-60.0, -15.0, 30.0, 75.0]:
		poste_urbano(Vector3(x, 0, 23), 180.0, _cor("luz"))
	# O caminhão da Glub Cola de bico na plataforma: o teto vira rampa da rua até lá embaixo.
	_caminhao_no_buraco(Vector3(-70, 0.12, 20.6), Vector3(-70, PLATAFORMA + 0.05, 9.4))
	engradados(Vector3(-64, PLATAFORMA, 12), 30.0, 3, 2)
	engradados(Vector3(-75, PLATAFORMA, 15), -20.0, 2, 3)
	engradados(Vector3(-62, LEITO, 3.5), 80.0, 2, 2)
	engradados(Vector3(-70, 0, 26), 10.0, 3, 2)
	gap(Vector3(-70, 0, 21.5), Vector3(5, 7, 12), 0.0, "MERGULHO DA GLUB", 900)
	# Vagão que saiu dos trilhos e veio parar na rua (aberto nas pontas e nos lados).
	comodo("VAGÃO", Vector3(-44, 0, 27), 0.0, Vector3(16, 4.3, 5.4), Color(0.74, 0.76, 0.8), [[0, 3.6, 3.6], [1, 0.0, 3.8], [2, 3.6, 3.6], [3, 0.0, 3.8]], Color(0.3, 0.32, 0.36), MAT_CHAPA)
	ledge(Vector3(-28, 0, 28), Vector3(-14, 0, 28), 0.45, 0.8, _cor("concreto"))
	grafite(Vector3(-40, 2.0, 54.45), 180.0, "DESCE OU MORRE", 150)
	grafite(Vector3(60, 2.0, 54.45), 180.0, "", 150)
	for p: Vector3 in [Vector3(-20, 0, 36), Vector3(66, 0, 48), Vector3(30, PLATAFORMA, 12), Vector3(63, LEITO, 0)]:
		_caixas.append(p)
	_muros.append([Vector3(87.5, 0, 40), -90.0])
	_muros.append([Vector3(-60, PLATAFORMA, 19.0), 180.0])
	for p: Vector3 in [Vector3(-80, 0, 52), Vector3(10, 0, 53.5), Vector3(80, 0, 24)]:
		vaga(p, 180.0)
	vaga(Vector3(-55, 0, 23), 0.0)
	for x: float in [-52.0, 0.0, 20.0, 74.0]:
		vaga(Vector3(x, PLATAFORMA, 19.2), 180.0)
	for x: float in [-10.0, 26.0]:
		banco(Vector3(x, PLATAFORMA, 16.5), 0.0, 3.5)
	vaga_de_trecho(Vector3(-50, 0, 33), Vector3.RIGHT)
	vaga_de_trecho(Vector3(40, 0, 32), Vector3.RIGHT)
	vaga_de_trecho(Vector3(-10, 0, 31), Vector3.RIGHT)
	vaga_de_trecho(Vector3(52, PLATAFORMA, 14), Vector3.RIGHT)


## Caminhão-baú caído de bico: o teto vai de `topo` (beira da rua) até `base` (plataforma).
func _caminhao_no_buraco(topo: Vector3, base: Vector3) -> void:
	var direcao := (base - topo).normalized()
	var comprimento := topo.distance_to(base)
	var t := Transform3D(Basis.looking_at(direcao, Vector3.UP), (topo + base) * 0.5)
	var antigo := malha.base
	malha.base = t
	malha.caixa(Vector3(0, -1.5, 0.6), Vector3(2.6, 3.0, comprimento - 1.2), Color(0.92, 0.92, 0.88))
	malha.caixa(Vector3(0, -1.9, -comprimento * 0.5 + 0.3), Vector3(2.5, 2.2, 1.6), VERDE_GLUB.darkened(0.35), Vector3(0, 0, 6))
	for lado: float in [-1.0, 1.0]:
		malha.caixa(Vector3(lado * 1.31, -1.4, 0.6), Vector3(0.02, 1.6, comprimento - 3.0), VERDE_GLUB.darkened(0.1))
	malha.base = antigo
	var pontos := PackedVector3Array()
	for sx: float in [-1.3, 1.3]:
		for sy: float in [-3.0, 0.0]:
			for sz: float in [-comprimento * 0.5, comprimento * 0.5]:
				pontos.append(t * Vector3(sx, sy, sz))
	colisao_convexa(pontos)
	planta_volumes.append([(topo + base) * 0.5, Vector3(2.6, 3.0, comprimento), 0.0])
	var rotulo := Label3D.new()
	rotulo.text = MARCA
	rotulo.font = TemaDaInterface.fonte_titulo()
	rotulo.font_size = 64
	rotulo.modulate = VERDE_GLUB.darkened(0.45)
	rotulo.pixel_size = 0.011
	rotulo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_objetos.add_child(rotulo)
	rotulo.global_transform = Transform3D(t.basis * Basis(Vector3.UP, deg_to_rad(90.0)), t * Vector3(1.33, -1.4, 0.6))
