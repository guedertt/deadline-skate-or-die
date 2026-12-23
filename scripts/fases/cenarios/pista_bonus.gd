extends ConstrutorDeLugar
## Pistas bônus do mapa-múndi: arenas curtas e fechadas, montadas conforme a regra do nó em jogo
## (Corrida.bonus_atual). Cada uma tem o visual do lugar mais perto no mapa (a "fase" do nó):
## Pista Velha (cores do bairro), Pizzaria (tijolo, motos, engradados de Glub), Metrô (azulejo
## azul, vagão, terceiro trilho) e Usina (concreto, faixas amarelas, barris verdes).
##   grind     — "Corrimão Sem Fim" / "Trilho Energizado": corrimãos em série com vãos, pirâmide
##               com escadas, bordas no muro e fios altos com colchão (o ModoBonus põe latinhas
##               em cima de tudo que dá grind);
##               No Glub Park é o "Tobogã Sem Fim": duas espirais e uma calha dando a volta na pista;
##   manobras  — "Show de Manobras": o skatepark inteiro, com palco e plateia (morta-viva);
##   revanche  — arena redonda pintada no asfalto, quarter pipes nos cantos e barris pegando fogo.

var _regra := "grind"
var _fase_base := ""


func _construir() -> void:
	var id := Corrida.bonus_atual
	var dados := MapaDaCorrida.no(id)
	_regra = String(dados.get("regra", "grind"))
	_fase_base = String(dados.get("fase", ""))
	paleta["nome"] = MapaDaCorrida.nome(id).to_upper() if not dados.is_empty() else "BÔNUS"
	match _fase_base:
		"pizzaria":
			paleta.merge({"concreto": Color(0.72, 0.66, 0.58), "muro": Color(0.62, 0.3, 0.22), "fundo": Color(0.22, 0.16, 0.24),
				"luz": Color(1.0, 0.72, 0.42), "destaques": [Color(1.0, 0.25, 0.2), Color(1.0, 0.85, 0.2), VERDE_GLUB]}, true)
		"metro":
			paleta.merge({"concreto": Color(0.62, 0.66, 0.72), "muro": Color(0.5, 0.52, 0.58), "fundo": Color(0.12, 0.12, 0.2),
				"luz": Color(0.85, 0.92, 1.0), "janelas": 0.3, "destaques": [Color(1.0, 0.85, 0.15), Color(0.25, 0.6, 1.0), Color(0.95, 0.25, 0.2)]}, true)
		"glub_park":
			paleta.merge({"concreto": Color(0.74, 0.8, 0.78), "muro": Color(0.42, 0.66, 0.7), "fundo": Color(0.12, 0.2, 0.22),
				"luz": Color(0.75, 1.0, 0.8), "janelas": 0.1, "destaques": [Color(0.96, 0.76, 0.3), Color(0.94, 0.5, 0.4), VERDE_GLUB]}, true)
		"usina":
			paleta.merge({"concreto": Color(0.66, 0.66, 0.62), "muro": Color(0.55, 0.57, 0.54), "fundo": Color(0.1, 0.14, 0.1),
				"luz": Color(0.85, 1.0, 0.7), "janelas": 0.05, "destaques": [Color(0.95, 0.78, 0.12), VERDE_GLUB, Color(1.0, 0.5, 0.15)]}, true)
	malha.tamanho_bloco = 40.0
	match _regra:
		"manobras":
			_montar_show()
		"revanche":
			_montar_revanche()
		_:
			if _fase_base == "glub_park":
				_montar_toboga()
			else:
				_montar_grind()


# --- Comum --------------------------------------------------------------------------------------
func _cercar(meia: float, altura := 3.2) -> void:
	limites = Rect2(-meia, -meia, meia * 2.0, meia * 2.0)
	margem_externa = 0.0
	var cor := _cor("muro")
	var cantos := [Vector3(-meia, 0, -meia), Vector3(meia, 0, -meia), Vector3(meia, 0, meia), Vector3(-meia, 0, meia)]
	for i in 4:
		var a: Vector3 = cantos[i]
		var b: Vector3 = cantos[(i + 1) % 4]
		muro(a, b, altura, cor)
		var meio := (a + b) * 0.5
		var para_dentro := -meio.normalized()
		var rotacao := rad_to_deg(atan2(para_dentro.x, para_dentro.z))
		grafite(meio + para_dentro * 0.25 + Vector3(0, altura * 0.55, 0), rotacao, paleta["nome"] if i % 2 == 0 else "", 170, _destaque())
		poste_urbano(a + (Vector3.ZERO - a).normalized() * 2.0, rad_to_deg(atan2(-a.x, -a.z)), _cor("luz"))
	# Prédios em volta (fora da arena) e chão até o horizonte.
	var principal := malha
	malha = MalhaLowPoly.new()
	malhas_extras.append(malha)
	chao_sem_colisao_em_moldura(Rect2(-420, -420, 840, 840), Rect2(-meia, -meia, meia * 2.0, meia * 2.0))
	for i in 40:
		var angulo := TAU * float(i) / 40.0 + rng.randf_range(-0.05, 0.05)
		var distancia := rng.randf_range(meia + 16.0, meia + 70.0)
		var centro := Vector3(cos(angulo) * distancia, 0, sin(angulo) * distancia)
		var tamanho := Vector3(rng.randf_range(10, 20), rng.randf_range(10, 46), rng.randf_range(10, 20))
		malha.caixa(centro + Vector3(0, tamanho.y * 0.5, 0), tamanho, _cor("fundo").lerp(_cor_predio(), 0.25).darkened(rng.randf_range(0.0, 0.35)),
			Vector3(0, rad_to_deg(-angulo), 0))
		for j in 4:
			if rng.randf() < 0.35:
				var p := centro + Vector3(rng.randf_range(-0.3, 0.3) * tamanho.x, rng.randf_range(3.0, tamanho.y - 2.0), 0)
				_malha_brilho(Color(1.0, 0.75, 0.4), 1.4).caixa(p, Vector3(1.2, 1.4, tamanho.z + 0.24), Color.WHITE, Vector3(0, rad_to_deg(-angulo), 0))
	malha = principal
	ponto_inicial = Vector3(0, 0.4, meia - 6.0)
	rumo_inicial = PI


# --- Só grind -------------------------------------------------------------------------------------
func _montar_grind() -> void:
	var meia := 32.0
	var c := _cor("concreto")
	chao(Rect2(-meia, -meia, meia * 2.0, meia * 2.0), 0.0, c, c.darkened(0.08), 4.0, 1.0, true, MAT_CONCRETO)
	_cercar(meia)
	var eletrico := _fase_base == "metro"
	# Corrimãos em série, com vãos para pular de um para o outro.
	for x: float in [-22.0, -8.0, 8.0, 22.0]:
		var z := -24.0
		var trecho := 0
		while z < 14.0:
			var comprimento := 9.0 + float((trecho + int(x)) % 3) * 2.0
			corrimao(Vector3(x, 0, z), Vector3(x, 0, minf(z + comprimento, 16.0)), 0.55 + 0.1 * (trecho % 2))
			z += comprimento + 2.2
			trecho += 1
	# Pirâmide no meio: escadas com corrimão nos dois lados e bordas em cima.
	var degraus := 8
	var topo := degraus * 0.22
	plataforma(Vector3(0, 0, 0), Vector3(9, topo, 7), c.lightened(0.05))
	escada(Vector3(0, 0, 3.5), 0.0, 5.0, degraus)
	escada(Vector3(0, 0, -3.5), 180.0, 5.0, degraus)
	trilho(Vector3(-4.5, topo + 0.05, -3.5), Vector3(-4.5, topo + 0.05, 3.5), "Borda")
	trilho(Vector3(4.5, topo + 0.05, -3.5), Vector3(4.5, topo + 0.05, 3.5), "Borda")
	# Bordas compridas ao longo dos muros do fundo e da frente.
	ledge(Vector3(-28, 0, -29.5), Vector3(28, 0, -29.5), 0.5, 0.8, _destaque())
	ledge(Vector3(-28, 0, 22.0), Vector3(-12, 0, 22.0), 0.45, 0.8, _destaque())
	ledge(Vector3(12, 0, 22.0), Vector3(28, 0, 22.0), 0.45, 0.8, _destaque())
	# Fios altos: colchão na ponta para subir.
	for lado: float in [-1.0, 1.0]:
		var fio := LinhaDeFio.new()
		fio.comprimento = 20.0
		fio.altura = 4.4
		fio.afastamento = 3.4
		fio.eletrico = eletrico
		ponto_do_mundo(fio, Vector3(lado * 15.0, 0, -22.0 if lado < 0 else 18.0), 0.0 if lado < 0 else 180.0)
		var colchao := Lancador.new()
		colchao.tipo = Lancador.Tipo.COLCHAO
		ponto_do_mundo(colchao, Vector3(lado * 15.0, 0, -25.5 if lado < 0 else 21.5), 180.0 if lado < 0 else 0.0)
	rampa(Vector3(0, 0, 14), 0.0, 3.0, 3.0, 1.0, _destaque(), _destaque())
	rampa(Vector3(0, 0, -14), 180.0, 3.0, 3.0, 1.0, _destaque(), _destaque())
	if eletrico:
		vagao(Vector3(-27.5, 0, 0), 0.0)
		malha.caixa(Vector3(27.5, 0.2, 0), Vector3(0.3, 0.3, 50), Color(0.3, 0.3, 0.32))
		_malha_brilho(Color(0.3, 0.75, 1.0), 2.5).caixa(Vector3(27.5, 0.37, 0), Vector3(0.2, 0.04, 50), Color.WHITE)
		placa(Vector3(0, 2.6, -31.6), 0.0, "LINHA FINAL", Color(0.12, 0.28, 0.7), Color.WHITE, 8.0, true)
	else:
		carro(Vector3(27.0, 0, 4.0), 10.0, Color(0.5, 0.2, 0.15), true)
	_adornos_do_lugar(meia)
	barril(Vector3(-28, 0, 26), Color(0.5, 0.18, 0.1), true)
	barril(Vector3(28, 0, -26), Color(0.5, 0.18, 0.1), true)


# --- Tobogã Sem Fim (Glub Park) ---------------------------------------------------------------------
## Um deque no meio, duas espirais que descem dele e a calha comprida que dá a volta na pista inteira.
func _montar_toboga() -> void:
	var meia := 34.0
	var c := _cor("concreto")
	chao(Rect2(-meia, -meia, meia * 2.0, meia * 2.0), 0.0, c, c.darkened(0.08), 4.0, 1.0, true, MAT_AZULEJO)
	_cercar(meia)
	var alto := 4.2
	plataforma(Vector3(0, 0, -4), Vector3(9, alto, 7), Color(0.5, 0.72, 0.76), 0.0, MAT_AZULEJO)
	rampa_entre(Vector3(0, 0, 13), Vector3(0, alto, -0.5), 4.0, _destaque(), MAT_CONCRETO)
	rampa_entre(Vector3(0, 0, -21), Vector3(0, alto, -7.5), 4.0, _destaque(), MAT_CONCRETO)
	var verde := Color(0.36, 0.82, 0.28)
	var creme := Color(0.92, 0.89, 0.79)
	for lado: float in [-1.0, 1.0]:
		var caminho := PackedVector2Array([Vector2(lado * 4.6, -4), Vector2(lado * 8.0, -4)])
		# Duas voltas que vão fechando.
		for i in 17:
			var a := -PI * 0.5 + TAU * i / 8.0
			var raio := lerpf(8.0, 4.6, i / 16.0)
			caminho.append(Vector2(lado * (15.5 + cos(a) * raio), 3.0 + sin(a) * raio))
		toboga(descida_suave(caminho, alto + 0.05, 0.25), 2.2, verde if lado < 0.0 else Color(0.92, 0.5, 0.4), creme, "Espiral", 1.0)
	# A volta inteira: começa no deque do canto e só acaba do lado dele.
	var b := meia - 4.0
	plataforma(Vector3(-b, 0, b - 3.0), Vector3(4, 2.6, 4), Color(0.93, 0.74, 0.32), 0.0, MAT_AZULEJO)
	rampa_entre(Vector3(-b + 12.0, 0, b - 3.0), Vector3(-b + 2.0, 2.6, b - 3.0), 3.4, _destaque(), MAT_CONCRETO)
	toboga(descida_suave(PackedVector2Array([Vector2(-b, b - 5.2), Vector2(-b, 10), Vector2(-b, -10), Vector2(-b, -b + 8), Vector2(-b + 8, -b), Vector2(-10, -b), Vector2(10, -b),
		Vector2(b - 8, -b), Vector2(b, -b + 8), Vector2(b, -10), Vector2(b, 10), Vector2(b, b - 10)]), 2.65, 0.3), 2.4, Color(0.93, 0.74, 0.32), verde, "Tobogã Sem Fim", 1.0)
	for x: float in [-22.0, 22.0]:
		corrimao(Vector3(x, 0, -24), Vector3(x, 0, -12), 0.55)
		corrimao(Vector3(x, 0, 17), Vector3(x, 0, 25), 0.65)
	ledge(Vector3(-8, 0, 21), Vector3(8, 0, 21), 0.45, 0.8, _destaque())
	for x: float in [-8.0, 8.0]:
		corrimao(Vector3(x, 0, -26), Vector3(x, 0, -13), 0.55)
	for p: Vector3 in [Vector3(-6, 0, 14), Vector3(6, 0, 14), Vector3(0, 0, -25)]:
		var cogumelo := Lancador.new()
		cogumelo.tipo = Lancador.Tipo.COGUMELO
		ponto_do_mundo(cogumelo, p)
	_adornos_do_lugar(meia)


# --- Show de manobras -----------------------------------------------------------------------------
func _montar_show() -> void:
	var meia := 36.0
	var c := _cor("concreto")
	# Moldura de chão em volta do quarteirão do skatepark (que cobre ±28).
	for faixa_chao: Rect2 in [Rect2(-meia, -meia, meia * 2.0, meia - 28.0), Rect2(-meia, 28.0, meia * 2.0, meia - 28.0),
			Rect2(-meia, -28.0, meia - 28.0, 56.0), Rect2(28.0, -28.0, meia - 28.0, 56.0)]:
		chao(faixa_chao, 0.0, _cor("asfalto"), _cor("asfalto").lightened(0.05), 4.0, 1.0, true, MAT_ASFALTO)
	_zc = Vector3.ZERO
	_zr = 0.0
	zona_skatepark()
	_cercar(meia, 3.6)
	palco(Vector3(0, 0, -32.6), 0.0)
	_adornos_do_lugar(meia)
	for x: float in [-30.0, 30.0]:
		quarter_pipe(Vector3(x, 0, 31.0), 0.0, 8.0, 3.2, 52.0, 2.0, _destaque())
	ponto_arena = Vector3(0, 0, 12)


# --- Revanche -------------------------------------------------------------------------------------
func _montar_revanche() -> void:
	var meia := 30.0
	var asfalto := _cor("asfalto")
	chao(Rect2(-meia, -meia, meia * 2.0, meia * 2.0), 0.0, asfalto, asfalto.lightened(0.05), 6.0, 1.0, true, MAT_ASFALTO)
	_cercar(meia, 3.8)
	# Círculo pintado (ringue) e um X no meio.
	var pontos := 28
	var raio := 15.0
	for i in pontos:
		var a := TAU * float(i) / pontos
		var b := TAU * float(i + 1) / pontos
		faixa(Vector3(cos(a) * raio, 0, sin(a) * raio), Vector3(cos(b) * raio, 0, sin(b) * raio), 0.7, Color(0.95, 0.2, 0.25))
	faixa(Vector3(-3, 0, -3), Vector3(3, 0, 3), 0.6, Color(0.95, 0.85, 0.2))
	faixa(Vector3(-3, 0, 3), Vector3(3, 0, -3), 0.6, Color(0.95, 0.85, 0.2))
	for i in 4:
		var angulo := PI * 0.25 + i * PI * 0.5
		var canto := Vector3(cos(angulo), 0, sin(angulo)) * 34.0
		canto = canto.limit_length(36.0)
		var p := Vector3(signf(canto.x) * (meia - 4.0), 0, signf(canto.z) * (meia - 4.0))
		quarter_pipe(p, rad_to_deg(atan2(-p.x, -p.z)) + 180.0, 7.0, 3.0, 52.0, 1.5, _destaque())
		barril(Vector3(signf(p.x) * 18.0, 0, signf(p.z) * 24.0), Color(0.5, 0.18, 0.1), true)
	for lado: float in [-1.0, 1.0]:
		corrimao(Vector3(lado * 22.0, 0, -10.0), Vector3(lado * 22.0, 0, 10.0), 0.55)
		banco(Vector3(0, 0, lado * 22.0), 0.0, 6.0)
	carro(Vector3(-24.0, 0, 20.0), 35.0, Color(0.3, 0.3, 0.6), true)
	carro(Vector3(24.0, 0, -20.0), 200.0, Color(0.6, 0.5, 0.15), true)
	_adornos_do_lugar(meia)
	ponto_arena = Vector3.ZERO


## Detalhes do lugar mais perto (encostados nos muros, longe das linhas de manobra).
func _adornos_do_lugar(meia: float) -> void:
	var junto := meia - 1.6
	match _fase_base:
		"pizzaria":
			for i in 4:
				moto(Vector3(-junto + 2.0 + i * 1.8, 0, junto), 180.0 + i * 6.0, Color(0.82, 0.16, 0.12) if i % 2 == 0 else Color(0.95, 0.75, 0.15))
			engradados(Vector3(junto - 1.0, 0, junto - 1.0), 0.0, 3, 3)
			engradados(Vector3(-junto + 1.0, 0, -junto + 1.5), 90.0, 2, 3)
			neon(Vector3(0, 3.0, -meia + 0.35), 0.0, "PIZZA 24H", Color(1.0, 0.4, 0.25), 0.014)
		"metro":
			for x: float in [-meia * 0.5, meia * 0.5]:
				placa(Vector3(x, 2.2, meia - 0.3), 180.0, MARCA + " — A SEDE NÃO ESPERA", Color(0.08, 0.3, 0.1), VERDE_GLUB, 7.0, true, 0.9)
		"glub_park":
			neon(Vector3(0, 3.0, -meia + 0.35), 0.0, "TOBOGÃ SEM FIM", VERDE_GLUB, 0.014)
			placa(Vector3(9.0, 2.4, meia - 0.3), 180.0, "PROIBIDO DESCER EM PÉ", Color(0.92, 0.89, 0.79), Color(0.7, 0.16, 0.12), 7.0, false, 0.9)
		"usina":
			for p: Vector3 in [Vector3(-junto, 0, junto), Vector3(junto, 0, -junto), Vector3(junto, 0, junto)]:
				for k in 3:
					barril(p + Vector3((k - 1) * 0.9, 0, 0), Color(0.3, 0.6, 0.2), false)
			neon(Vector3(0, 3.0, -meia + 0.35), 0.0, "GLUB QUÍMICA", VERDE_GLUB, 0.014)
