extends ConstrutorDeLugar
## Fase 6 — Marco Zero: o dia seguinte. A usina explodiu e o centro da cidade virou isto:
##  - No meio, a CRATERA: um bowl redondo gigante (6 m de fundo) onde o Pro Morto espera; a
##    borda é um anel de entulho com passagens nas avenidas.
##  - Quatro avenidas rachadas chegam à cratera (o skatista vem pela do sul).
##  - Noroeste: prédio tombado encostado no telhado de outro — uma rampa de 14 m de altura.
##  - Nordeste: o viaduto quebrado — sobe pela ponta que desabou, pula o vão do meio e desce
##    pela laje caída do lado.
##  - Sudeste: o acampamento dos sobreviventes (barracas, sacos de areia, fogueira), o caminhão
##    da Glub queimado e o outdoor caído que virou rampa.
##  - Sudoeste: uma torre inteira deitada no chão (anda por cima dela, 50 m de grind).
##  Fogo por todo lado, carros amassados e, lá longe, a torre da usina partida ao meio.

const CRATERA := Vector3(0, 0, -6)
const MEIA_CRATERA := 26.0
const CINZA := Color(0.42, 0.4, 0.38)
const FERRUGEM := Color(0.45, 0.24, 0.12)


func _construir() -> void:
	recheio = RecheioDoMarcoZero.new(self)
	paleta.merge({
		"nome": "MARCO ZERO",
		"concreto": Color(0.5, 0.47, 0.44), "asfalto": Color(0.17, 0.16, 0.17), "calcada": Color(0.48, 0.45, 0.42),
		"muro": Color(0.36, 0.32, 0.3), "fundo": Color(0.16, 0.08, 0.08), "luz": Color(1.0, 0.55, 0.25),
		"destaques": [Color(1.0, 0.35, 0.1), Color(1.0, 0.8, 0.2), VERDE_GLUB, Color(0.95, 0.2, 0.15)],
		"destruicao": 0.9, "janelas": 0.06, "arvores": "morta",
	}, true)
	# Cidade destruída: carros capotados viram rampa, hidrantes estourados, sobreviventes
	# cercados, esconderijos e barris pegando fogo.
	mundo = {"fio": 1, "carro_capotado": 3, "esconderijo": 2, "sobrevivente": 2, "barril": 6, "poste": 2,
		"refri": 1, "cofre": 2, "hidrante": 3, "sucateiro": 1}
	iniciar_lugar(Vector2(87.5, 87.5), Vector3(0, 0.4, 74), PI)
	fundo_do_lugar(60, Vector2(8, 55))
	_usina_ao_longe()
	cercar(5.0, _cor("muro"), MAT_TIJOLO)
	_chao_e_avenidas()
	_cratera()
	_noroeste()
	_nordeste()
	_sudeste()
	_sudoeste()
	_espalhados()
	ponto_arena = CRATERA + Vector3(0, -6.0, 0)
	fechar_lugar()


# --- Chão rachado, avenidas e a cratera ---------------------------------------------------------------
func _chao_e_avenidas() -> void:
	var buraco := area_do_bowl(CRATERA, Vector2(MEIA_CRATERA, MEIA_CRATERA))
	chao_com_buraco(limites, buraco, 0.0, Color(0.3, 0.28, 0.27), Color(0.38, 0.34, 0.3), 5.0, MAT_TERRA)
	var asfalto := _cor("asfalto")
	faixa(Vector3(0, 0, 20), Vector3(0, 0, 87), 12.0, asfalto)
	faixa(Vector3(0, 0, -32), Vector3(0, 0, -87), 12.0, asfalto)
	faixa(Vector3(26, 0, -6), Vector3(87, 0, -6), 12.0, asfalto)
	faixa(Vector3(-26, 0, -6), Vector3(-87, 0, -6), 12.0, asfalto)
	# Faixas pintadas interrompidas e rachaduras saindo da cratera.
	for i in 7:
		var d := 30.0 + i * 8.0
		for dir: Vector3 in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
			if rng.randf() < 0.75:
				faixa(CRATERA + dir * d, CRATERA + dir * (d + 3.0), 0.25, Color(0.85, 0.75, 0.3))
	for i in 14:
		var a := TAU * i / 14.0 + rng.randf_range(-0.1, 0.1)
		var p := CRATERA + Vector3(cos(a), 0, sin(a)) * (MEIA_CRATERA + 1.0)
		var ponta := p
		for k in 3:
			var nova := ponta + Vector3(cos(a + rng.randf_range(-0.5, 0.5)), 0, sin(a + rng.randf_range(-0.5, 0.5))) * rng.randf_range(4, 8)
			faixa(ponta, nova, 0.35 - k * 0.08, Color(0.06, 0.05, 0.05))
			ponta = nova


func _cratera() -> void:
	bowl(CRATERA, Vector2(MEIA_CRATERA, MEIA_CRATERA), MEIA_CRATERA - 0.1, 6.0, Color(0.3, 0.26, 0.24),
		Color(0.2, 0.18, 0.17), Color(0.4, 0.36, 0.33), 46.0)
	# Gosma verde da usina no fundo (pequena) e brasas.
	_malha_brilho(VERDE_GLUB.darkened(0.25), 1.5).cilindro(CRATERA + Vector3(4, -5.97, 3), 2.6, 0.02, 10, Color.WHITE)
	perigo(CRATERA + Vector3(4, -5.95, 3), 2.4, 12.0, "toxico")
	luz(CRATERA + Vector3(0, -2, 0), Color(1.0, 0.5, 0.2), 30.0, 1.6)
	# Anel de entulho na borda, aberto nas avenidas e nas diagonais.
	for i in 40:
		var graus := 360.0 * i / 40.0
		var aberto := false
		for a: float in [0.0, 90.0, 180.0, 270.0, 45.0, 225.0]:
			if absf(wrapf(graus - a, -180.0, 180.0)) < 10.0:
				aberto = true
		if aberto:
			continue
		var a := deg_to_rad(graus)
		var r := MEIA_CRATERA + rng.randf_range(1.5, 3.5)
		var tamanho := Vector3(rng.randf_range(2.5, 4.5), rng.randf_range(0.8, 2.4), rng.randf_range(1.5, 3.0))
		bloco(CRATERA + Vector3(cos(a) * r, tamanho.y * 0.5, sin(a) * r), tamanho, CINZA.darkened(rng.randf_range(0.0, 0.3)),
			rad_to_deg(-a) + rng.randf_range(-20, 20), Color(0, 0, 0, 0), true, MAT_CONCRETO)
		if i % 3 == 0:
			var base := CRATERA + Vector3(cos(a) * r, tamanho.y, sin(a) * r)
			malha.viga(base, base + Vector3(rng.randf_range(-0.8, 0.8), 1.6, rng.randf_range(-0.8, 0.8)), Vector2(0.06, 0.06), FERRUGEM)
	for p: Vector3 in [Vector3(30, 0, 22), Vector3(-31, 0, -36), Vector3(-30, 0, 20)]:
		perigo(p, 1.8, 14.0, "fogo")
		fogueira(p + Vector3(0, 0.1, 0), 0.8)
	gap(CRATERA + Vector3(0, 0, MEIA_CRATERA + 1.0), Vector3(14, 8, 5), 0.0, "PULO NA CRATERA", 900)
	_caixas.append(CRATERA + Vector3(-6, -6.0, -6))


# --- Noroeste: prédio tombado encostado em outro ---------------------------------------------------------
func _noroeste() -> void:
	_ruina(Vector3(-51, 0, -61), Vector3(22, 14, 18), Color(0.55, 0.5, 0.45), true)
	_predio_caido(Vector3(-51, 0, -23), Vector3(-51, 14, -52.2), 12.0, 6.0, Color(0.62, 0.5, 0.42))
	gap(Vector3(-51, 14, -53), Vector3(14, 16, 6), 0.0, "TOPO DO TOMBADO", 1500)
	_ruina(Vector3(-79, 0, -36), Vector3(14, 22, 14), Color(0.45, 0.42, 0.45), true)
	_ruina(Vector3(-31, 0, -81), Vector3(16, 9, 12), Color(0.5, 0.45, 0.4), false)
	rampa(Vector3(-27, 0, -37), 90.0, 4.0, 4.5, 1.3, CINZA, CINZA.lightened(0.1), MAT_CONCRETO)
	for p: Vector3 in [Vector3(-41, 14, -65), Vector3(-21, 0, -81)]:
		_caixas.append(p)
	_muros.append([Vector3(-85.2, 0, -17), 90.0])


# --- Nordeste: viaduto quebrado --------------------------------------------------------------------------
func _nordeste() -> void:
	var asfalto := _cor("asfalto")
	# Ponta que desabou: rampa do chão até o tabuleiro (7 m).
	rampa_entre(Vector3(53, 0, -25), Vector3(53, 7, -45), 12.0, asfalto, MAT_ASFALTO)
	for tabuleiro: Array in [[-53.0, 16.0], [-77.0, 20.0]]:
		var z: float = tabuleiro[0]
		var comprimento: float = tabuleiro[1]
		bloco(Vector3(53, 6.7, z), Vector3(12, 0.6, comprimento), asfalto, 0.0, asfalto.lightened(0.05), true, MAT_ASFALTO)
		planta_chao.append([Rect2(47, z - comprimento * 0.5, 12, comprimento), 7.0, asfalto])
		for x: float in [48.0, 58.0]:
			bloco(Vector3(x, 3.2, z), Vector3(1.4, 6.4, 1.4), CINZA, 0.0)
		faixa(Vector3(53, 7.0, z - comprimento * 0.5), Vector3(53, 7.0, z + comprimento * 0.5), 0.2, Color(0.9, 0.85, 0.75))
	# Muretas (grind) dos dois lados; do lado oeste do segundo trecho a laje caída desce.
	ledge(Vector3(58.6, 7.0, -45), Vector3(58.6, 7.0, -61), 0.8, 0.5, CINZA)
	ledge(Vector3(47.4, 7.0, -45), Vector3(47.4, 7.0, -61), 0.8, 0.5, CINZA)
	ledge(Vector3(58.6, 7.0, -67), Vector3(58.6, 7.0, -87), 0.8, 0.5, CINZA)
	ledge(Vector3(47.4, 7.0, -67), Vector3(47.4, 7.0, -72), 0.8, 0.5, CINZA)
	ledge(Vector3(47.4, 7.0, -82), Vector3(47.4, 7.0, -87), 0.8, 0.5, CINZA)
	rampa_entre(Vector3(31, 0, -77), Vector3(47, 7, -77), 8.0, CINZA, MAT_CONCRETO)
	gap(Vector3(53, 7, -62), Vector3(12, 8, 8), 0.0, "PULO DO VIADUTO", 1600)
	carro_kenney(Vector3(55, 7.0, -51), 15.0, "", true)
	carro_kenney(Vector3(51, 7.0, -83), -160.0, "", true)
	placa(Vector3(53, 9.4, -46.5), 0.0, "CENTRO ➜", Color(0.1, 0.4, 0.2), Color.WHITE, 6.0)
	malha.viga(Vector3(49.5, 7.0, -46.5), Vector3(49.5, 9.4, -46.5), Vector2(0.15, 0.15), COR_METAL)
	_ruina(Vector3(76, 0, -71), Vector3(16, 18, 18), Color(0.5, 0.46, 0.5), true)
	_ruina(Vector3(18, 0, -58), Vector3(14, 10, 14), Color(0.55, 0.48, 0.42), false)
	_caixas.append(Vector3(53, 7.0, -77))
	_caixas.append(Vector3(75, 0, -31))
	_muros.append([Vector3(22, 0, -85.2), 0.0])


# --- Sudeste: acampamento dos sobreviventes ----------------------------------------------------------------
func _sudeste() -> void:
	var lona := [Color(0.2, 0.4, 0.7), Color(0.75, 0.55, 0.2), Color(0.3, 0.55, 0.3), Color(0.7, 0.25, 0.2)]
	var i := 0
	for x: float in [41.0, 51.0]:
		for z: float in [30.0, 42.0]:
			_barraca(Vector3(x, 0, z), lona[i % lona.size()])
			i += 1
	fogueira(Vector3(46, 0.1, 36), 0.9)
	luz(Vector3(46, 2.5, 36), Color(1.0, 0.6, 0.3), 14.0, 1.4)
	# Sacos de areia em volta (ledges baixas), abertos no meio.
	var areia := Color(0.62, 0.55, 0.4)
	for z: float in [22.0, 50.0]:
		ledge(Vector3(31, 0, z), Vector3(41, 0, z), 0.7, 1.0, areia)
		ledge(Vector3(51, 0, z), Vector3(61, 0, z), 0.7, 1.0, areia)
	ledge(Vector3(63, 0, 24), Vector3(63, 0, 48), 0.7, 1.0, areia)
	for x: float in [27.0, 67.0]:
		barreira(Vector3(x, 0, 18), 0.0)
	# Caminhão da Glub queimado e o outdoor caído (rampa).
	caminhao_glub(Vector3(75, 0, 30), 20.0, true)
	fogueira(Vector3(75, 1.5, 30), 0.8)
	rampa(Vector3(69, 0, 66), 180.0, 9.0, 10.0, 3.5, Color(0.2, 0.2, 0.22), VERDE_GLUB.darkened(0.45), MAT_CHAPA)
	var rotulo := Label3D.new()
	rotulo.text = MARCA
	rotulo.font = TemaDaInterface.fonte_titulo()
	rotulo.font_size = 64
	rotulo.modulate = Color(0.95, 0.95, 0.9)
	rotulo.pixel_size = 0.022
	rotulo.double_sided = false
	rotulo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_objetos.add_child(rotulo)
	rotulo.global_transform = Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(90.0 - rad_to_deg(atan2(3.5, 10.0)))), Vector3(69, 1.8, 61))
	gap(Vector3(69, 3.5, 52), Vector3(10, 8, 6), 0.0, "OUTDOOR VOADOR", 1000)
	_ruina(Vector3(79, 0, 79), Vector3(12, 12, 12), Color(0.48, 0.42, 0.4), true)
	_caixas.append(Vector3(46, 0, 46))
	_caixas.append(Vector3(21, 0, 78))
	_muros.append([Vector3(85.2, 0, 50), -90.0])
	vaga(Vector3(55, 0, 26), 180.0)
	vaga_de_trecho(Vector3(71, 0, 82), Vector3.LEFT)


## Barraca de lona (prisma) com colisão.
func _barraca(centro: Vector3, cor: Color) -> void:
	var t := _transformacao(centro - Vector3(0, 0, 2.5), 0.0)
	var antigo := malha.base
	malha.base = t
	for k in 2:
		var z := k * 5.0
		malha.triangulo(Vector3(-2.0, 0, z), Vector3(2.0, 0, z), Vector3(0, 2.4, z), cor.darkened(0.2))
		malha.triangulo(Vector3(2.0, 0, z), Vector3(-2.0, 0, z), Vector3(0, 2.4, z), cor.darkened(0.2))
	malha.quad(Vector3(-2.0, 0, 0), Vector3(0, 2.4, 0), Vector3(0, 2.4, 5), Vector3(-2.0, 0, 5), cor, Vector3(-1, 0.8, 0))
	malha.quad(Vector3(2.0, 0, 0), Vector3(2.0, 0, 5), Vector3(0, 2.4, 5), Vector3(0, 2.4, 0), cor.lightened(0.08), Vector3(1, 0.8, 0))
	malha.base = antigo
	colisao_caixa(centro + Vector3(0, 1.0, 0), Vector3(3.6, 2.0, 5.0))
	planta_volumes.append([centro + Vector3(0, 1.2, 0), Vector3(4, 2.4, 5), 0.0])


# --- Sudoeste: a torre deitada --------------------------------------------------------------------------------
func _sudoeste() -> void:
	var centro := Vector3(-53, 0, 42)
	var rotacao := 35.0
	var cor := Color(0.58, 0.6, 0.66)
	bloco(centro + Vector3(0, 4, 0), Vector3(10, 8, 50), cor, rotacao, cor.lightened(0.08), true, MAT_REBOCO)
	var t := _transformacao(centro, rotacao)
	for k in 16:
		for j in 3:
			var p := t * Vector3(-3.0 + j * 3.0, 8.02, -23.0 + k * 3.0)
			var acesa := rng.randf() < 0.12
			var alvo := _malha_brilho(Color(1.0, 0.55, 0.2), 1.8) if acesa else malha
			alvo.caixa(p, Vector3(1.8, 0.02, 1.6), Color.WHITE if acesa else Color(0.08, 0.09, 0.1), Vector3(0, rotacao, 0))
	for lado: float in [-1.0, 1.0]:
		trilho(t * Vector3(lado * 4.9, 8.06, -24.5), t * Vector3(lado * 4.9, 8.06, 24.5), "Quina da torre")
		malha.viga(t * Vector3(lado * 4.98, 8.0, -25.03), t * Vector3(lado * 4.98, 8.0, 25.03), Vector2(0.1, 0.1), COR_METAL)
	# Entulho do pé da torre vira a rampa de subida (sul).
	var direcao := Vector3(sin(deg_to_rad(rotacao)), 0, cos(deg_to_rad(rotacao)))
	var topo := centro + direcao * 24.5 + Vector3(0, 8, 0)
	rampa_entre(topo + direcao * 20.0 - Vector3(0, 8, 0), topo, 8.0, CINZA, MAT_CONCRETO)
	gap(centro - direcao * 27.0 + Vector3(0, 8, 0), Vector3(10, 10, 6), rotacao, "QUEDA DA TORRE", 1200)
	_ruina(Vector3(-78, 0, 77), Vector3(14, 18, 14), Color(0.5, 0.44, 0.42), true)
	_caixas.append(centro + Vector3(0, 8, 0))
	_caixas.append(Vector3(-80, 0, 10))
	_muros.append([Vector3(-55, 0, 85.2), 180.0])
	vaga_de_trecho(Vector3(-80, 0, 16), Vector3.BACK)


# --- Carros, fogo e as vagas das avenidas ------------------------------------------------------------------
func _espalhados() -> void:
	comodo("LOJA DE SKATE", Vector3(28, 0, 68), 0.0, Vector3(14, 4.6, 12), Color(0.5, 0.36, 0.44), [[3, 0.0, 4.6], [2, 3.0, 4.0]], Color(0.4, 0.36, 0.34))
	placa(Vector3(28, 3.9, 61.65), 180.0, "SKATE SHOP (FOI)", Color(0.12, 0.1, 0.1), Constantes.COR_VERDE_ACIDO, 9.0, true)
	comodo("ÔNIBUS TOMBADO", Vector3(26, 0, -42), 90.0, Vector3(5.4, 4.2, 14), Color(0.62, 0.48, 0.16), [[0, 0.0, 3.8], [2, 0.0, 3.8], [3, 0.0, 3.6]], Color(0.2, 0.2, 0.2), MAT_CHAPA)
	comodo("METRÔ EXPOSTO", Vector3(-44, 0, 6), 0.0, Vector3(16, 4.4, 6), Color(0.56, 0.6, 0.64), [[1, 0.0, 4.2], [3, 0.0, 4.2], [0, 4.0, 3.6]], Color(0.36, 0.36, 0.38), MAT_AZULEJO)
	for dados: Array in [[Vector3(12, 0, 60), 30.0], [Vector3(-12, 0, 44), -70.0], [Vector3(14, 0, -60), 100.0],
			[Vector3(-14, 0, -72), 10.0], [Vector3(40, 0, 8), 80.0], [Vector3(-46, 0, -20), -20.0],
			[Vector3(76, 0, 6), 170.0], [Vector3(-78, 0, -18), 95.0], [Vector3(12, 0, 30), -10.0]]:
		carro_kenney(dados[0], dados[1], "", true)
	for p: Vector3 in [Vector3(-40, 0, 30), Vector3(40, 0, -40), Vector3(-70, 0, -20), Vector3(78, 0, 14)]:
		perigo(p, 2.2, 14.0, "fogo")
		fogueira(p + Vector3(0, 0.1, 0), 1.0)
	# Vagas dos pontos pequenos (beira das avenidas).
	for z: float in [28.0, 46.0, 66.0]:
		vaga(Vector3(9, 0, z), -90.0)
		vaga(Vector3(-9, 0, z + 6.0), 90.0)
	for z: float in [-40.0, -58.0, -76.0]:
		vaga(Vector3(9, 0, z), -90.0)
		vaga(Vector3(-9, 0, z - 6.0), 90.0)
	for x: float in [40.0, 66.0]:
		vaga(Vector3(x, 0, 3), 180.0)
	for x: float in [-40.0, -66.0]:
		vaga(Vector3(x, 0, -15), 0.0)
	for p: Vector3 in [Vector3(-20, 0, 82), Vector3(20, 0, 83), Vector3(-83, 0, 0), Vector3(83, 0, -20)]:
		vaga(p, rad_to_deg(atan2(-p.x, -p.z)))
	vaga_de_trecho(Vector3(0, 0, 30), Vector3.BACK)
	vaga_de_trecho(Vector3(0, 0, 49), Vector3.BACK)
	vaga_de_trecho(Vector3(0, 0, -40), Vector3.FORWARD)
	vaga_de_trecho(Vector3(0, 0, -61), Vector3.FORWARD)
	vaga_de_trecho(Vector3(34, 0, -6), Vector3.RIGHT)
	vaga_de_trecho(Vector3(58, 0, -6), Vector3.RIGHT)
	vaga_de_trecho(Vector3(-34, 0, -6), Vector3.LEFT)
	vaga_de_trecho(Vector3(-58, 0, -6), Vector3.LEFT)


# --- Peças --------------------------------------------------------------------------------------------------
## Prédio em ruínas: bloco principal (teto andável) com pedaços quebrados em cima, janelas escuras
## (algumas pegando fogo) e ferros retorcidos.
func _ruina(centro_base: Vector3, tamanho: Vector3, cor: Color, com_fogo: bool) -> void:
	bloco(centro_base + Vector3(0, tamanho.y * 0.5, 0), tamanho, cor, 0.0, cor.darkened(0.25), true, MAT_REBOCO)
	paredes[-1][3] = [1.0, -1.0, 2.0, -2.0]
	paredes[-1][4] = 2.6 + (int(tamanho.y / 3.4) - 1) * 3.4
	for i in 4:
		var canto := Vector3((0.5 if i % 2 == 0 else -0.5) * tamanho.x * 0.7, 0, (0.5 if i < 2 else -0.5) * tamanho.z * 0.7)
		var t := Vector3(rng.randf_range(2, 4), rng.randf_range(1, 3.5), rng.randf_range(2, 4))
		bloco(centro_base + canto + Vector3(0, tamanho.y + t.y * 0.5, 0), t, cor.darkened(0.1), rng.randf_range(0, 40))
	var andares := int(tamanho.y / 3.4)
	for face in 4:
		var normal: Vector3 = [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)][face]
		var largura := tamanho.x if face < 2 else tamanho.z
		var tangente := Vector3(normal.z, 0, -normal.x)
		var meia := (tamanho.z if face < 2 else tamanho.x) * 0.5
		var colunas := int(largura / 3.2)
		for a in andares:
			for c in colunas:
				var p := centro_base + normal * (meia + 0.02) + tangente * ((c + 0.5) * largura / colunas - largura * 0.5) \
					+ Vector3(0, 1.8 + a * 3.4, 0)
				var fogo := com_fogo and rng.randf() < 0.1
				var alvo := _malha_brilho(Color(1.0, 0.5, 0.15), 2.2) if fogo else malha
				var tam := Vector3(1.6, 1.5, 0.04) if face < 2 else Vector3(0.04, 1.5, 1.6)
				alvo.caixa(p, tam, Color.WHITE if fogo else Color(0.06, 0.06, 0.07))
	for i in 6:
		var p := centro_base + Vector3(rng.randf_range(-0.45, 0.45) * tamanho.x, tamanho.y, rng.randf_range(-0.45, 0.45) * tamanho.z)
		malha.viga(p, p + Vector3(rng.randf_range(-1, 1), rng.randf_range(1.2, 2.6), rng.randf_range(-1, 1)), Vector2(0.07, 0.07), FERRUGEM)
	if com_fogo:
		fogueira(centro_base + Vector3(0, tamanho.y + 0.1, tamanho.z * 0.25), 1.1)


## Prédio tombado encostado: a fachada vira uma rampa do `base` (chão) até o `topo`.
func _predio_caido(base: Vector3, topo: Vector3, largura: float, espessura: float, cor: Color) -> void:
	var direcao := (topo - base).normalized()
	var comprimento := base.distance_to(topo)
	var t := Transform3D(Basis.looking_at(direcao, Vector3.UP), (base + topo) * 0.5)
	var antigo := malha.base
	malha.base = t
	malha.caixa(Vector3(0, -espessura * 0.5, 0), Vector3(largura, espessura, comprimento), cor)
	var andares := int(comprimento / 3.4)
	for k in andares:
		for j in 3:
			var acesa := rng.randf() < 0.1
			var alvo := _malha_brilho(Color(1.0, 0.5, 0.15), 2.0) if acesa else malha
			var antigo_alvo := alvo.base
			alvo.base = t
			alvo.caixa(Vector3(-largura * 0.33 + j * largura * 0.33, 0.02, -comprimento * 0.5 + 1.7 + k * 3.4),
				Vector3(2.2, 0.03, 1.6), Color.WHITE if acesa else Color(0.08, 0.08, 0.09))
			alvo.base = antigo_alvo
	malha.base = antigo
	var pontos := PackedVector3Array()
	for sx: float in [-largura * 0.5, largura * 0.5]:
		for sy: float in [-espessura, 0.0]:
			for sz: float in [-comprimento * 0.5, comprimento * 0.5]:
				pontos.append(t * Vector3(sx, sy, sz))
	colisao_convexa(pontos)
	planta_volumes.append([(base + topo) * 0.5, Vector3(largura, 4.0, comprimento), 0.0])
	for lado: float in [-1.0, 1.0]:
		trilho(t * Vector3(lado * (largura * 0.5 - 0.1), 0.06, comprimento * 0.5 - 0.5),
			t * Vector3(lado * (largura * 0.5 - 0.1), 0.06, -comprimento * 0.5 + 0.5), "Quina do prédio")


## A torre de resfriamento da usina partida ao meio, lá longe (só silhueta, com brilho verde).
func _usina_ao_longe() -> void:
	var principal := malha
	malha = MalhaLowPoly.new()
	malhas_extras.append(malha)
	var c := Vector3(150, 0, -260)
	for k in 5:
		var y0 := k * 9.0
		var r0 := 34.0 - k * 2.5
		var r1 := 34.0 - (k + 1) * 2.5
		var lados := 20
		for i in lados:
			if k >= 3 and i > 11:
				continue
			var a0 := TAU * i / lados
			var a1 := TAU * (i + 1) / lados
			var topo_extra := rng.randf_range(-4, 4) if k == 4 else 0.0
			malha.quad(c + Vector3(cos(a0) * r0, y0, sin(a0) * r0), c + Vector3(cos(a1) * r0, y0, sin(a1) * r0),
				c + Vector3(cos(a1) * r1, y0 + 9.0 + topo_extra, sin(a1) * r1), c + Vector3(cos(a0) * r1, y0 + 9.0, sin(a0) * r1),
				Color(0.2, 0.16, 0.15), Vector3(cos(a0), 0, sin(a0)))
	_malha_brilho(VERDE_GLUB, 1.6).esfera(c + Vector3(0, 6, 0), Vector3(26, 10, 26), Color.WHITE, 10, 3)
	malha = principal
