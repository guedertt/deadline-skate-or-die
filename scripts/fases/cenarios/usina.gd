extends ConstrutorDeLugar
## Fase 5 — Usina Nuclear: a usina da Glub Química, onde se fazia o "ingrediente secreto" do
## refrigerante. Um mapa vertical, para ir pulando de um lugar para outro:
##  - Portão no sul (o skatista começa aqui), com a guarita e os caminhões da Glub.
##  - Circuito alto: rampa até o telhado do vestiário → passarela → três tanques (pule de um para
##    o outro) → passarela até o laboratório → esteira subindo até a sala de controle (8 m) → o cano
##    comprido que desce grindando até a torre de resfriamento.
##  - Torre de resfriamento (nordeste): base aberta em colunas e, dentro, um bowl redondo gigante.
##  - Reator com cúpula (oeste), chaminés listradas, piscinas verdes (tóxicas), contêineres,
##    canos no chão e linhas de alta tensão (fios elétricos).

const CONCRETO := Color(0.66, 0.66, 0.62)
const AMARELO := Color(0.95, 0.78, 0.12)
const AZUL_TANQUE := Color(0.62, 0.68, 0.72)
const TORRE := Vector3(40, 0, -40)


func _construir() -> void:
	recheio = RecheioDaUsina.new(self)
	paleta.merge({
		"nome": "USINA NUCLEAR",
		"concreto": CONCRETO, "asfalto": Color(0.26, 0.27, 0.26), "calcada": Color(0.6, 0.6, 0.56),
		"muro": Color(0.55, 0.57, 0.54), "fundo": Color(0.1, 0.14, 0.1), "luz": Color(0.85, 1.0, 0.7),
		"destaques": [AMARELO, VERDE_GLUB, Color(1.0, 0.5, 0.15), Color(0.95, 0.95, 0.9)],
		"destruicao": 0.2, "janelas": 0.1, "perigo": "toxico",
	}, true)
	# Linhas de alta tensão (fios elétricos), respiros de vapor, barris tóxicos e cofres de galpão.
	mundo = {"fio_eletrico": 2, "bueiro": 2, "barril": 6, "esconderijo": 1, "sobrevivente": 1, "poste": 1,
		"refri": 2, "cofre": 2, "hidrante": 1, "sucateiro": 1}
	iniciar_lugar(Vector2(80, 80), Vector3(0, 0.4, 66), PI)
	fundo_do_lugar(40, Vector2(10, 40))
	cercar(6.0, _cor("muro"), MAT_CONCRETO)
	chao_com_buraco(limites, area_do_bowl(TORRE, Vector2(13, 13)), 0.0, CONCRETO, CONCRETO.darkened(0.1), 5.0, MAT_CONCRETO)
	_portao()
	_circuito_alto()
	_torre_de_resfriamento()
	_reator_e_chamines()
	_patio()
	ponto_arena = Vector3(18, 0, 6)
	fechar_lugar()


# --- Portão (sul) --------------------------------------------------------------------------------------
func _portao() -> void:
	faixa(Vector3(0, 0, 80), Vector3(0, 0, -20), 8.0, _cor("asfalto"))
	for i in 14:
		faixa(Vector3(-4.2, 0, 78 - i * 7.0), Vector3(-4.2, 0, 75 - i * 7.0), 0.3, AMARELO)
	bloco(Vector3(12, 1.5, 72), Vector3(4, 3, 4), Color(0.85, 0.85, 0.8), 0.0, Color(0.3, 0.3, 0.32), true, MAT_REBOCO)
	malha.caixa(Vector3(10.0, 1.8, 72), Vector3(0.05, 1.0, 3.0), Color(0.15, 0.2, 0.25))
	# Cancela listrada (grind).
	malha.viga(Vector3(-4.5, 1.05, 60), Vector3(4.5, 1.05, 60), Vector2(0.15, 0.15), Color(0.95, 0.95, 0.9))
	for i in 4:
		malha.caixa(Vector3(-3.4 + i * 2.2, 1.05, 60), Vector3(1.0, 0.17, 0.17), Color(0.85, 0.15, 0.1))
	bloco(Vector3(5, 0.6, 60), Vector3(0.6, 1.2, 0.6), Color(0.3, 0.3, 0.32), 0.0)
	trilho(Vector3(-4.4, 1.2, 60), Vector3(4.4, 1.2, 60), "Cancela")
	# Placa da usina e os caminhões da Glub.
	for x: float in [-27.0, -13.0]:
		malha.viga(Vector3(x, 0, 58), Vector3(x, 7, 58), Vector2(0.3, 0.3), COR_METAL)
		colisao_caixa(Vector3(x, 3.5, 58), Vector3(0.35, 7, 0.35))
	placa(Vector3(-20, 6.4, 58.1), 0.0, "GLUB QUÍMICA — USINA 3", Color(0.08, 0.28, 0.12), VERDE_GLUB, 15.0, true, 1.3)
	placa(Vector3(-20, 5.2, 58.1), 0.0, "INGREDIENTE SECRETO DESDE 1979", Color(0.08, 0.28, 0.12), Color(0.95, 0.95, 0.85), 15.0, false, 0.8)
	caminhao_glub(Vector3(-32, 0, 70), 90.0)
	caminhao_glub(Vector3(30, 0, 74), 90.0)
	engradados(Vector3(-24, 0, 66), 0.0, 3, 3)
	for x: float in [-45.0, 45.0]:
		poste_urbano(Vector3(x, 0, 62), 180.0, _cor("luz"), true)
	grafite(Vector3(-50, 2.5, 79.45), 180.0, "NÃO BEBA", 150)
	grafite(Vector3(55, 2.5, 79.45), 180.0, "", 150)
	_caixas.append(Vector3(0, 0, 54))
	_caixas.append(Vector3(-60, 0, 58))
	_caixas.append(Vector3(62, 0, 50))
	_muros.append([Vector3(-36, 0, 77.5), 180.0])
	for x: float in [-20.0, 24.0]:
		vaga(Vector3(x, 0, 78), 180.0)
	vaga_de_trecho(Vector3(-70, 0, 70), Vector3.RIGHT)
	vaga_de_trecho(Vector3(40, 0, 66), Vector3.RIGHT)
	vaga_de_trecho(Vector3(2, 0, 46), Vector3.RIGHT)


# --- Circuito alto: casa de bombas, tanques, galpão, esteira e sala de controle ---------------------------
func _circuito_alto() -> void:
	# Rampa até a casa de bombas (4 m).
	rampa_entre(Vector3(52, 0, 56), Vector3(52, 4, 38), 5.0, CONCRETO.darkened(0.1))
	for lado: float in [-1.0, 1.0]:
		guarda_corpo(Vector3(52 + lado * 2.4, 0, 56), Vector3(52 + lado * 2.4, 4, 38.2))
	_casa(Vector3(52, 0, 32), Vector3(16, 4, 12), Color(0.5, 0.55, 0.6), "VESTIÁRIO", "nl", [[3, -3.0, 4.0], [2, -4.0, 4.0]])
	# Passarela até o primeiro tanque.
	_passarela(Vector3(44, 4, 32), Vector3(26, 4, 32))
	# Três tanques (topo andável a 4 m) com vãos de 4 m entre eles.
	for x: float in [20.0, 4.0, -12.0]:
		_tanque(Vector3(x, 0, 32), 6.0, 4.0, AZUL_TANQUE if x != 4.0 else Color(0.85, 0.85, 0.82))
	gap(Vector3(12, 4, 32), Vector3(10, 6, 4.5), 90.0, "PULO DOS TANQUES", 900)
	gap(Vector3(-4, 4, 32), Vector3(10, 6, 4.5), 90.0, "PULO RADIOATIVO", 1000)
	# Passarela até o galpão das esteiras (também tem rampa do chão, pelo oeste).
	_passarela(Vector3(-12, 4, 26), Vector3(-12, 4, 8))
	_casa(Vector3(-12, 0, 2), Vector3(16, 4, 12), Color(0.62, 0.5, 0.38), "LABORATÓRIO", "l", [[0, 4.6, 4.0], [1, 0.0, 4.0]])
	rampa_entre(Vector3(-38, 0, 2), Vector3(-20, 4, 2), 4.0, CONCRETO.darkened(0.1))
	# Esteira subindo até a sala de controle (8 m), com pernas e corrimãos.
	rampa_entre(Vector3(-12, 4, -4), Vector3(-12, 8, -22), 3.0, Color(0.12, 0.12, 0.13), MAT_LISO)
	for i in 18:
		var t := (i + 0.5) / 18.0
		malha.caixa(Vector3(-12, lerpf(4.0, 8.0, t) + 0.02, lerpf(-4.0, -22.0, t)), Vector3(2.6, 0.03, 0.08), Color(0.35, 0.35, 0.37))
	for z: float in [-8.0, -14.0, -20.0]:
		var y := lerpf(4.0, 8.0, (-4.0 - z) / 18.0)
		for lado: float in [-1.0, 1.0]:
			malha.viga(Vector3(-12 + lado * 1.3, 0, z), Vector3(-12 + lado * 1.3, y, z), Vector2(0.2, 0.2), AMARELO.darkened(0.3))
		colisao_caixa(Vector3(-12, y * 0.5, z), Vector3(2.8, y, 0.3))
	for lado: float in [-1.0, 1.0]:
		guarda_corpo(Vector3(-12 + lado * 1.45, 4, -4), Vector3(-12 + lado * 1.45, 8, -22), 0.9)
	_casa(Vector3(-12, 0, -28), Vector3(20, 8, 12), Color(0.82, 0.82, 0.78), "SALA DE CONTROLE", "no", [[0, -6.0, 4.0], [3, 0.0, 4.0]])
	for x in range(-20, -3, 3):
		_malha_brilho(VERDE_GLUB, 1.8).caixa(Vector3(x, 5.5, -21.95), Vector3(2.0, 1.2, 0.05), Color.WHITE)
	malha.viga(Vector3(-18, 8, -30), Vector3(-18, 14, -30), Vector2(0.12, 0.12), COR_METAL)
	_malha_brilho(Color(1.0, 0.15, 0.1), 3.0).caixa(Vector3(-18, 14.1, -30), Vector3(0.3, 0.3, 0.3), Color.WHITE)
	gap(Vector3(2, 8, -28), Vector3(12, 9, 8), -90.0, "QUEDA DO CONTROLE", 1100)
	# O cano comprido: sai da sala de controle e desce grindando até perto da torre.
	var de := Vector3(-2.5, 8.7, -28)
	var ate := Vector3(16, 1.2, -36)
	malha.viga(de, ate, Vector2(0.75, 0.75), Color(0.55, 0.3, 0.18))
	for i in range(1, 4):
		var p := de.lerp(ate, i / 4.0)
		malha.viga(Vector3(p.x, 0, p.z), p - Vector3(0, 0.4, 0), Vector2(0.25, 0.25), COR_METAL.darkened(0.3))
		colisao_caixa(Vector3(p.x, (p.y - 0.4) * 0.5, p.z), Vector3(0.3, p.y - 0.4, 0.3))
	trilho(de + Vector3(0, 0.42, 0), ate + Vector3(0, 0.42, 0), "Cano da usina")
	for p: Vector3 in [Vector3(52, 4, 32), Vector3(4, 4, 32), Vector3(-12, 8, -28)]:
		_caixas.append(p)
	_muros.append([Vector3(46, 4, 36.5), 180.0])
	# Respiros de vapor ao lado das passarelas (atalho para subir).
	for p: Vector3 in [Vector3(36, 0, 28), Vector3(-6, 0, 20)]:
		var respiro := Lancador.new()
		respiro.tipo = Lancador.Tipo.BUEIRO
		ponto_do_mundo(respiro, p, 0.0)
	vaga(Vector3(50, 0, 24), 180.0)
	vaga(Vector3(-17, 0, 9.5), 0.0)
	vaga(Vector3(-12, 0, 40), 0.0)
	vaga(Vector3(-4, 0, -20.5), 0.0)
	vaga(Vector3(34, 0, 22), 180.0)
	vaga_de_trecho(Vector3(-40, 0, 16), Vector3.RIGHT)


## Prédio baixo de teto andável, com portas para entrar, com o nome pintado na frente (+Z) e guarda-corpo nas bordas
## pedidas ("n", "s", "l", "o"); as outras ficam livres para as rampas e passarelas.
func _casa(centro_base: Vector3, tamanho: Vector3, cor: Color, nome: String, bordas := "", portas: Array = []) -> void:
	comodo(nome, centro_base, 0.0, tamanho, cor, portas, Color(0.56, 0.6, 0.56))
	malha.caixa(centro_base + Vector3(0, tamanho.y - 0.25, tamanho.z * 0.5 + 0.27), Vector3(tamanho.x, 0.3, 0.04), AMARELO)
	placa(centro_base + Vector3(0, tamanho.y * 0.62 if portas[0][0] != 0 or tamanho.y > 6.0 else tamanho.y - 0.45, tamanho.z * 0.5 + 0.34), 0.0, nome, Color(0.12, 0.12, 0.13), AMARELO, minf(tamanho.x - 2.0, 10.0))
	var mx := tamanho.x * 0.5 - 0.15
	var mz := tamanho.z * 0.5 - 0.15
	var y := tamanho.y
	var c := centro_base
	if "n" in bordas:
		guarda_corpo(Vector3(c.x - mx, y, c.z - mz), Vector3(c.x + mx, y, c.z - mz), 0.9)
	if "s" in bordas:
		guarda_corpo(Vector3(c.x - mx, y, c.z + mz), Vector3(c.x + mx, y, c.z + mz), 0.9)
	if "o" in bordas:
		guarda_corpo(Vector3(c.x - mx, y, c.z - mz), Vector3(c.x - mx, y, c.z + mz), 0.9)
	if "l" in bordas:
		guarda_corpo(Vector3(c.x + mx, y, c.z - mz), Vector3(c.x + mx, y, c.z + mz), 0.9)


## Passarela de grade (3 m de largura) entre dois pontos na mesma altura, com pernas e corrimãos.
func _passarela(de: Vector3, ate: Vector3) -> void:
	var direcao := ate - de
	var comprimento := direcao.length()
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	# A chapa fica 2 cm acima da laje em que se apoia; a colisão continua rente.
	bloco((de + ate) * 0.5 - Vector3(0, 0.18, 0), Vector3(comprimento, 0.4, 3.0), Color(0.4, 0.42, 0.44), rotacao,
		Color(0.5, 0.52, 0.5), false, MAT_CHAPA)
	colisao_caixa((de + ate) * 0.5 - Vector3(0, 0.2, 0), Vector3(comprimento, 0.4, 3.0), rotacao)
	var lateral := direcao.normalized().cross(Vector3.UP) * 1.4
	for lado: float in [-1.0, 1.0]:
		guarda_corpo(de + lateral * lado, ate + lateral * lado, 0.95)
	var passos := maxi(1, int(comprimento / 6.0))
	for i in passos + 1:
		var p := de.lerp(ate, float(i) / passos)
		malha.viga(Vector3(p.x, 0, p.z), p - Vector3(0, 0.4, 0), Vector2(0.25, 0.25), AMARELO.darkened(0.35))


## Tanque cilíndrico de topo andável (colisão convexa), com faixa e escadinha.
func _tanque(base: Vector3, raio: float, altura: float, cor: Color) -> void:
	var lados := 14
	malha.cilindro(base, raio, altura, lados, cor)
	malha.cilindro(base + Vector3(0, altura * 0.55, 0), raio + 0.03, 0.5, lados, AMARELO, Vector3.ZERO, -1.0, false)
	malha.tubo(base + Vector3(0, altura, 0), raio + 0.05, raio - 0.25, 0.12, lados, COR_METAL)
	var pontos := PackedVector3Array()
	for i in lados:
		var a := TAU * i / lados
		var p := base + Vector3(cos(a) * raio, 0, sin(a) * raio)
		pontos.append(p)
		pontos.append(p + Vector3(0, altura, 0))
	colisao_convexa(pontos)
	planta_volumes.append([base + Vector3(0, altura * 0.5, 0), Vector3(raio * 2.0, altura, raio * 2.0), 0.0])
	for k in 6:
		malha.caixa(base + Vector3(0, 0.4 + k * 0.6, raio + 0.12), Vector3(0.7, 0.05, 0.05), COR_METAL)
	# Borda grindável (quatro trechos retos inscritos no aro).
	for i in 4:
		var a0 := TAU * (i + 0.15) / 4.0
		var a1 := TAU * (i + 0.85) / 4.0
		trilho(base + Vector3(cos(a0) * (raio - 0.1), altura + 0.16, sin(a0) * (raio - 0.1)),
			base + Vector3(cos(a1) * (raio - 0.1), altura + 0.16, sin(a1) * (raio - 0.1)), "Aro do tanque")


# --- Torre de resfriamento com o bowl --------------------------------------------------------------------
func _torre_de_resfriamento() -> void:
	bowl(TORRE, Vector2(13, 13), 12.9, 3.2, Color(0.55, 0.58, 0.55), Color(0.42, 0.45, 0.42), Color(0.7, 0.72, 0.68))
	# Base aberta: pares de colunas inclinadas (dá para passar entre elas).
	var colunas := 24
	var raio_base := 22.0
	for i in colunas:
		var a := TAU * i / colunas
		var topo := TORRE + Vector3(cos(a) * raio_base, 6.0, sin(a) * raio_base)
		for d: float in [-0.09, 0.09]:
			var pe := TORRE + Vector3(cos(a + d) * raio_base, 0, sin(a + d) * raio_base)
			malha.viga(pe, topo, Vector2(0.45, 0.45), Color(0.62, 0.62, 0.6))
		colisao_caixa(TORRE + Vector3(cos(a) * raio_base, 1.5, sin(a) * raio_base), Vector3(1.2, 3.0, 1.2), rad_to_deg(-a))
	# Casca hiperbólica (só visual): raio 22 na base (6 m), 13 na garganta (26 m), 15 no topo.
	var aneis := 8
	var lados := 28
	var concreto := Color(0.74, 0.74, 0.7)
	for k in aneis:
		var y0 := 6.0 + 30.0 * k / aneis
		var y1 := 6.0 + 30.0 * (k + 1) / aneis
		var r0 := 13.0 + 9.0 * pow((y0 - 26.0) / 20.0, 2.0)
		var r1 := 13.0 + 9.0 * pow((y1 - 26.0) / 20.0, 2.0)
		var cor := concreto.darkened(0.04 * (k % 2) + (0.12 if k == 0 else 0.0))
		for i in lados:
			var a0 := TAU * i / lados
			var a1 := TAU * (i + 1) / lados
			var p00 := TORRE + Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p01 := TORRE + Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p10 := TORRE + Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var p11 := TORRE + Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var fora := Vector3(cos((a0 + a1) * 0.5), 0, sin((a0 + a1) * 0.5))
			malha.quad(p00, p01, p11, p10, cor, fora)
			malha.quad(p00, p10, p11, p01, cor.darkened(0.35), -fora)
	# Faixa listrada e o nome lá no alto.
	neon(TORRE + Vector3(0, 30, 14.6), 0.0, "GLUB", VERDE_GLUB, 0.06)
	# Vapor saindo do topo.
	var vapor := CPUParticles3D.new()
	vapor.amount = 40
	vapor.lifetime = 7.0
	vapor.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	vapor.emission_sphere_radius = 10.0
	vapor.direction = Vector3.UP
	vapor.spread = 20.0
	vapor.gravity = Vector3(0.6, 0.8, 0)
	vapor.initial_velocity_min = 1.5
	vapor.initial_velocity_max = 3.0
	vapor.scale_amount_min = 12.0
	vapor.scale_amount_max = 22.0
	vapor.color = Color(0.85, 0.95, 0.85, 0.35)
	vapor.mesh = Materiais.malha_particula(0.6)
	vapor.position = TORRE + Vector3(0, 36, 0)
	vapor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_objetos.add_child(vapor)
	luz(TORRE + Vector3(0, 4, 0), Color(0.7, 1.0, 0.6), 22.0, 1.4)
	_caixas.append(TORRE + Vector3(0, -3.2, 0))
	gap(TORRE + Vector3(0, 0, 13.5), Vector3(26, 6, 4), 0.0, "MERGULHO NA TORRE", 800)
	vaga(Vector3(30, 0, -76), 0.0)
	vaga(Vector3(10, 0, -60), 0.0)


# --- Reator, chaminés e piscinas verdes -----------------------------------------------------------------
func _reator_e_chamines() -> void:
	var centro := Vector3(-50, 0, 40)
	var raio := 14.0
	malha.cilindro(centro, raio, 14.0, 18, Color(0.8, 0.8, 0.76))
	malha.esfera(centro + Vector3(0, 14.0, 0), Vector3(raio, 9.0, raio), Color(0.86, 0.86, 0.82), 18, 6)
	var pontos := PackedVector3Array()
	for i in 16:
		var a := TAU * i / 16.0
		pontos.append(centro + Vector3(cos(a) * raio, 0, sin(a) * raio))
		pontos.append(centro + Vector3(cos(a) * raio, 14.0, sin(a) * raio))
		pontos.append(centro + Vector3(cos(a) * raio * 0.6, 21.0, sin(a) * raio * 0.6))
	colisao_convexa(pontos)
	planta_volumes.append([centro + Vector3(0, 10, 0), Vector3(raio * 2.0, 20, raio * 2.0), 0.0])
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		_malha_brilho(VERDE_GLUB, 2.2).caixa(centro + Vector3(cos(a) * (raio + 0.05), 9.0, sin(a) * (raio + 0.05)),
			Vector3(0.3, 4.0, 0.3), Color.WHITE)
	placa(centro + Vector3(0, 11.0, raio + 0.1), 0.0, "REATOR 3", Color(0.12, 0.12, 0.13), AMARELO, 7.0)
	malha.caixa(centro + Vector3(0, 6.0, raio + 0.06), Vector3(5.0, 5.0, 0.05), AMARELO)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		malha.caixa(centro + Vector3(cos(a) * 1.2, 6.0 + sin(a) * 1.2, raio + 0.1), Vector3(1.6, 1.6, 0.04), Color(0.1, 0.1, 0.1), Vector3(0, 0, rad_to_deg(a) + 45.0))
	# Chaminés listradas com luz vermelha no topo.
	for c: Vector3 in [Vector3(-62, 0, -55), Vector3(-46, 0, -66)]:
		for k in 9:
			malha.cilindro(c + Vector3(0, k * 5.0, 0), 3.0 - k * 0.12, 5.0, 12, Color(0.85, 0.15, 0.1) if k % 2 == 0 else Color(0.95, 0.95, 0.9),
				Vector3.ZERO, 3.0 - (k + 1) * 0.12)
		_malha_brilho(Color(1.0, 0.1, 0.05), 4.0).caixa(c + Vector3(0, 45.3, 0), Vector3(0.5, 0.5, 0.5), Color.WHITE)
		var anel := PackedVector3Array()
		for i in 10:
			var a := TAU * i / 10.0
			anel.append(c + Vector3(cos(a) * 3.0, 0, sin(a) * 3.0))
			anel.append(c + Vector3(cos(a) * 2.0, 45.0, sin(a) * 2.0))
		colisao_convexa(anel)
	# Piscinas verdes (tóxicas) com borda grindável.
	for dados: Array in [[Vector3(-50, 0, -8), Vector2(10, 6)], [Vector3(50, 0, 4), Vector2(8, 8)], [Vector3(-38, 0, 60), Vector2(8, 6)]]:
		var p: Vector3 = dados[0]
		var t: Vector2 = dados[1]
		for lado: float in [-1.0, 1.0]:
			ledge(p + Vector3(-t.x * 0.5, 0, lado * t.y * 0.5), p + Vector3(t.x * 0.5, 0, lado * t.y * 0.5), 0.4, 0.5, CONCRETO.darkened(0.15))
		_malha_brilho(VERDE_GLUB.darkened(0.2), 1.2).caixa(p + Vector3(0, 0.03, 0), Vector3(t.x, 0.02, t.y - 0.5), Color.WHITE)
		for k in 2:
			perigo(p + Vector3((k - 0.5) * t.x * 0.45, 0.04, 0), minf(t.x, t.y) * 0.42, 14.0, "toxico")
	_muros.append([Vector3(-77.5, 0, 0), 90.0])
	_caixas.append(Vector3(-40, 0, -60))
	_caixas.append(Vector3(-46, 0, 16))
	vaga(Vector3(-78, 0, -60), 90.0)
	vaga(Vector3(-78, 0, 24), 90.0)
	vaga(Vector3(-40, 0, -40), 90.0)
	vaga(Vector3(-56, 0, -30), 90.0)
	vaga(Vector3(-10, 0, -78), 0.0)
	vaga_de_trecho(Vector3(-30, 0, -56), Vector3.RIGHT)


# --- Pátio leste: contêineres, canos e torres de luz ------------------------------------------------------
func _patio() -> void:
	for i in 6:
		var base := Vector3(64 + (i % 2) * 6.0, 0, -72 + (i / 2) * 9.0)
		conteiner(base, 0.0, i)
		if i % 3 == 0:
			conteiner(base + Vector3(0, 2.6, 0), 0.0, i + 2)
	comodo("DUTO", Vector3(-10, 0, -66), 90.0, Vector3(5.4, 4.0, 18), Color(0.55, 0.58, 0.6), [[0, 0.0, 4.2], [2, 0.0, 4.2]], Color(0.34, 0.36, 0.36), MAT_CHAPA)
	cano(Vector3(-62, 0.6, -44), Vector3(-62, 0.6, 18), 0.45)
	cano(Vector3(26, 0.6, -10), Vector3(60, 0.6, -10), 0.45, Color(0.2, 0.45, 0.25))
	for p: Vector3 in [Vector3(-74, 0, -74), Vector3(74, 0, 74), Vector3(-74, 0, 74), Vector3(74, 0, -20)]:
		malha.viga(p, p + Vector3(0, 14, 0), Vector2(0.4, 0.4), COR_METAL)
		malha.caixa(p + Vector3(0, 14.3, 0), Vector3(2.4, 1.0, 0.6), Color(0.2, 0.2, 0.22), Vector3(0, rad_to_deg(atan2(-p.x, -p.z)), 0))
		_malha_brilho(Color(1.0, 0.95, 0.8), 3.0).caixa(p + Vector3(0, 14.3, 0) - p.normalized() * 0.35, Vector3(2.0, 0.6, 0.1),
			Color.WHITE, Vector3(0, rad_to_deg(atan2(-p.x, -p.z)), 0))
		colisao_caixa(p + Vector3(0, 7, 0), Vector3(0.5, 14, 0.5))
		luz(p + Vector3(0, 12, 0) - p.normalized() * 4.0, Color(1.0, 0.95, 0.8), 26.0, 1.4)
	for x: float in [-30.0, 30.0]:
		poste_urbano(Vector3(x, 0, 20), 0.0, _cor("luz"))
	grafite(Vector3(79.45, 2.5, 30), -90.0, "", 150)
	grafite(Vector3(-79.45, 2.5, -30), 90.0, "RADIOATIVO É O SKATE", 150)
	grafite(Vector3(10, 2.5, -79.45), 0.0, "", 150)
	_muros.append([Vector3(77.5, 0, 20), -90.0])
	_muros.append([Vector3(0, 0, -77.5), 0.0])
	_caixas.append(Vector3(66, 0, -20))
	vaga(Vector3(78, 0, 40), -90.0)
	vaga(Vector3(78, 0, -36), -90.0)
	vaga_de_trecho(Vector3(68, 0, -10), Vector3.BACK)
	vaga_de_trecho(Vector3(-72, 0, -30), Vector3.BACK)
