class_name ConstrutorDeLugar
extends ConstrutorDeBairro
## Base dos lugares da v5 (Pizzaria 24h, Metrô Linha Final, Usina Nuclear e Marco Zero): mapas
## desenhados à mão, cada um com a sua planta, em vez da grade de quarteirões da Pista Velha.
## O lugar chama iniciar_lugar(), monta o que quiser com as ferramentas do ConstrutorDeCenario e
## do ConstrutorDeBairro (com _zc/_zr zerados, _p() é a posição no mundo), marca as vagas dos
## pontos do mundo (vaga_de_trecho / vaga) e termina com fechar_lugar(): muro em volta, fundo
## distante, caixas de suprimento, muros de grafite e os pontos do mundo da fase.
##
## A marca de refrigerante que liga a história (a lata verde do Bode) é a GLUB COLA.

const MARCA := "GLUB COLA"
const VERDE_GLUB := Color(0.35, 0.95, 0.25)

var _trechos_do_lugar: Array = []
var _vagas_do_lugar: Array = []


## `meio` = metade do tamanho do mapa em x e z (o tamanho depende do lugar).
func iniciar_lugar(meio: Vector2, inicio: Vector3, rumo := PI) -> void:
	malha.tamanho_bloco = 40.0
	limites = Rect2(-meio.x, -meio.y, meio.x * 2.0, meio.y * 2.0)
	margem_externa = 0.0
	ponto_inicial = inicio
	rumo_inicial = rumo
	_zc = Vector3.ZERO
	_zr = 0.0


## Trecho de chão livre (18 m a partir de `inicio` na `direcao`) para um ponto grande: fio com
## lançadores, lançador, esconderijo ou sobrevivente. Longe do ponto inicial.
func vaga_de_trecho(inicio: Vector3, direcao: Vector3) -> void:
	if (inicio + direcao * 9.0).distance_to(ponto_inicial) < 16.0:
		return
	_trechos_do_lugar.append([inicio, direcao.normalized()])


## Vaga pequena (refri, cofre, hidrante, barril, poste, sucateiro), virada para `rotacao` graus.
func vaga(ponto: Vector3, rotacao: float) -> void:
	_vagas_do_lugar.append([ponto, rotacao])


func fechar_lugar() -> void:
	_distribuir_interativos()
	_distribuir_mundo(_trechos_do_lugar, _vagas_do_lugar)


## Muro alto em volta de todo o mapa (o fim visível do lugar), com colisão.
func cercar(altura: float, cor: Color, material := MAT_TIJOLO, espessura := 1.0) -> void:
	var r := limites
	var meia := espessura * 0.5
	bloco(Vector3(r.get_center().x, altura * 0.5, r.position.y - meia), Vector3(r.size.x + espessura * 2.0, altura, espessura), cor, 0.0, Color(0, 0, 0, 0), true, material)
	bloco(Vector3(r.get_center().x, altura * 0.5, r.end.y + meia), Vector3(r.size.x + espessura * 2.0, altura, espessura), cor, 0.0, Color(0, 0, 0, 0), true, material)
	bloco(Vector3(r.position.x - meia, altura * 0.5, r.get_center().y), Vector3(espessura, altura, r.size.y), cor, 0.0, Color(0, 0, 0, 0), true, material)
	bloco(Vector3(r.end.x + meia, altura * 0.5, r.get_center().y), Vector3(espessura, altura, r.size.y), cor, 0.0, Color(0, 0, 0, 0), true, material)


## Chão até o horizonte e silhuetas ao longe (malha à parte, sem sombra), fora dos limites.
func fundo_do_lugar(silhuetas := 48, alturas := Vector2(20, 80)) -> void:
	var principal := malha
	malha = MalhaLowPoly.new()
	malhas_extras.append(malha)
	var longe := 480.0
	chao_sem_colisao_em_moldura(Rect2(-longe, -longe, longe * 2.0, longe * 2.0), limites.grow(1.0))
	var raio := maxf(limites.size.x, limites.size.y) * 0.5
	for i in silhuetas:
		var angulo := rng.randf() * TAU
		var distancia := rng.randf_range(raio + 60.0, raio + 170.0)
		var centro := Vector3(cos(angulo) * distancia, 0, sin(angulo) * distancia)
		var tamanho := Vector3(rng.randf_range(16, 34), rng.randf_range(alturas.x, alturas.y), rng.randf_range(16, 34))
		var cor := _cor("fundo").darkened(rng.randf_range(0.1, 0.4))
		malha.caixa(centro + Vector3(0, tamanho.y * 0.5, 0), tamanho, cor, Vector3(0, rad_to_deg(-angulo), 0))
		for j in 5:
			if rng.randf() < float(paleta["janelas"]) * 2.0:
				var p := centro + Vector3(rng.randf_range(-0.4, 0.4) * tamanho.x, rng.randf_range(4.0, tamanho.y - 2.0), 0)
				_malha_brilho(Color(1.0, 0.75, 0.4), 1.4).caixa(p, Vector3(1.4, 1.6, tamanho.z + 0.1), Color.WHITE, Vector3(0, rad_to_deg(-angulo), 0))
	malha = principal


## Piso de ladrilhos em xadrez (cozinha, salão, estação), com uma colisão só.
func piso_xadrez(area: Rect2, y: float, cor_a: Color, cor_b: Color, ladrilho := 3.0, material := MAT_AZULEJO) -> void:
	planta_chao.append([area, y, cor_a.lerp(cor_b, 0.5)])
	var anterior := _mat(material)
	var nx := int(ceil(area.size.x / ladrilho))
	var nz := int(ceil(area.size.y / ladrilho))
	for ix in nx:
		for iz in nz:
			var x0 := area.position.x + ix * ladrilho
			var z0 := area.position.y + iz * ladrilho
			var x1 := minf(x0 + ladrilho, area.end.x)
			var z1 := minf(z0 + ladrilho, area.end.y)
			var cor := (cor_a if (ix + iz) % 2 == 0 else cor_b).darkened(rng.randf() * 0.08)
			malha.quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), cor, Vector3.UP)
	malha.material = anterior
	colisao_caixa(Vector3(area.get_center().x, y - 0.5, area.get_center().y), Vector3(area.size.x, 1.0, area.size.y))


## Parede reta de `de` a `ate` (pontos no chão) com vãos [início, fim] em metros a partir de
## `de`. Acima de cada vão fica uma verga a partir de `altura_vao`.
func parede(de: Vector3, ate: Vector3, altura: float, cor: Color, vaos: Array = [], altura_vao := 3.6,
		espessura := 0.6, material := MAT_REBOCO) -> void:
	var direcao := ate - de
	var comprimento := direcao.length()
	direcao /= comprimento
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	var cortes: Array[float] = [0.0]
	for v: Vector2 in vaos:
		cortes.append(v.x)
		cortes.append(v.y)
	cortes.append(comprimento)
	for i in range(0, cortes.size(), 2):
		var a := cortes[i]
		var b := cortes[i + 1]
		if b - a > 0.05:
			var meio := de + direcao * (a + b) * 0.5
			bloco(meio + Vector3(0, altura * 0.5, 0), Vector3(b - a, altura, espessura), cor, rotacao, cor.lightened(0.1), true, material)
	for v: Vector2 in vaos:
		var meio := de + direcao * (v.x + v.y) * 0.5
		bloco(meio + Vector3(0, (altura + altura_vao) * 0.5, 0), Vector3(v.y - v.x, altura - altura_vao, espessura), cor,
			rotacao, cor.lightened(0.1), true, material)


## Balcão comprido (inox, concreto...) com as duas bordas grindáveis.
func balcao(de: Vector3, ate: Vector3, altura := 0.8, largura := 1.0, cor := Color(0.7, 0.72, 0.75), nome := "Balcão de inox") -> void:
	var meio := (de + ate) * 0.5
	var direcao := ate - de
	var comprimento := Vector2(direcao.x, direcao.z).length()
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	bloco(meio + Vector3(0, altura * 0.5, 0), Vector3(comprimento, altura, largura), cor.darkened(0.25), rotacao, cor, true, MAT_CHAPA)
	var t := _transformacao(meio, rotacao)
	for lado: float in [-1.0, 1.0]:
		var a := t * Vector3(-comprimento * 0.5, altura + 0.02, lado * (largura * 0.5 - 0.03))
		var b := t * Vector3(comprimento * 0.5, altura + 0.02, lado * (largura * 0.5 - 0.03))
		malha.viga(a, b, Vector2(0.05, 0.05), cor.lightened(0.2))
		trilho(a + Vector3(0, 0.04, 0), b + Vector3(0, 0.04, 0), nome)


## Rampa (kicker comprido) de `de` (chão, y de `de`) até `ate` (topo), com largura; serve de
## acesso a plataformas para o skatista e para os zumbis (a navegação passa por ela).
func rampa_entre(de: Vector3, ate: Vector3, largura: float, cor := COR_CONCRETO, material := MAT_CONCRETO) -> void:
	var horizontal := Vector3(ate.x - de.x, 0, ate.z - de.z)
	var rotacao := rad_to_deg(atan2(horizontal.x, horizontal.z))
	var base := Vector3(de.x, de.y, de.z)
	var t := _transformacao(base, rotacao)
	var comprimento := horizontal.length()
	var altura := ate.y - de.y
	var perfil := PackedVector2Array([Vector2(0, 0), Vector2(comprimento, 0), Vector2(comprimento, altura)])
	var anterior := _mat(material)
	malha.prisma(perfil, largura, cor, t, cor.lightened(0.08))
	malha.material = anterior
	var pontos := PackedVector3Array()
	for p in perfil:
		pontos.append(t * Vector3(-largura * 0.5, p.y, p.x))
		pontos.append(t * Vector3(largura * 0.5, p.y, p.x))
	colisao_convexa(pontos)


## Guarda-corpo grindável na borda de uma plataforma (postes + cano).
func guarda_corpo(de: Vector3, ate: Vector3, altura := 0.95, cor := Color(0.95, 0.78, 0.12)) -> void:
	var a := de + Vector3(0, altura, 0)
	var b := ate + Vector3(0, altura, 0)
	malha.viga(a, b, Vector2(0.06, 0.06), cor)
	var passos := maxi(1, int(de.distance_to(ate) / 2.5))
	for i in passos + 1:
		var p := de.lerp(ate, float(i) / passos)
		malha.viga(p, p + Vector3(0, altura, 0), Vector2(0.05, 0.05), COR_METAL.darkened(0.2))
	trilho(a + Vector3(0, 0.05, 0), b + Vector3(0, 0.05, 0), "Guarda-corpo")


## Guarda-corpo ao longo de X (de x0 a x1, em `z` e altura `y`) com vãos [início, fim] em X.
func guarda_corpo_com_vaos(x0: float, x1: float, z: float, y: float, vaos: Array, cor := Color(0.95, 0.78, 0.12)) -> void:
	var cortes: Array[float] = [x0]
	var ordenados := vaos.duplicate()
	ordenados.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	for v: Vector2 in ordenados:
		cortes.append(v.x)
		cortes.append(v.y)
	cortes.append(x1)
	for i in range(0, cortes.size(), 2):
		if cortes[i + 1] - cortes[i] > 1.0:
			guarda_corpo(Vector3(cortes[i], y, z), Vector3(cortes[i + 1], y, z), 0.95, cor)


# --- Adereços dos lugares ---------------------------------------------------------------------
## Moto de entrega com o baú da pizzaria (sem colisão grande: dá para passar raspando).
func moto(base: Vector3, rotacao_y: float, cor := Color(0.85, 0.12, 0.1)) -> void:
	var t := _transformacao(base, rotacao_y)
	var antigo := malha.base
	malha.base = t
	for z: float in [-0.65, 0.65]:
		malha.cilindro(Vector3(0, 0.32, z), 0.32, 0.12, 8, Color(0.08, 0.08, 0.08), Vector3(0, 0, 90))
	malha.caixa(Vector3(0, 0.62, 0), Vector3(0.32, 0.35, 1.1), cor)
	malha.caixa(Vector3(0, 0.86, -0.15), Vector3(0.28, 0.12, 0.6), Color(0.1, 0.1, 0.1))
	malha.viga(Vector3(0, 0.7, 0.55), Vector3(0, 1.15, 0.6), Vector2(0.05, 0.05), COR_METAL)
	malha.viga(Vector3(-0.32, 1.15, 0.6), Vector3(0.32, 1.15, 0.6), Vector2(0.04, 0.04), COR_METAL)
	malha.caixa(Vector3(0, 1.18, -0.55), Vector3(0.55, 0.5, 0.5), Color(0.95, 0.92, 0.85))
	malha.caixa(Vector3(0, 1.2, -0.81), Vector3(0.4, 0.2, 0.01), cor)
	malha.base = antigo
	colisao_caixa(base + Vector3(0, 0.6, 0), Vector3(0.6, 1.2, 1.6), rotacao_y)


## Pilha de engradados de GLUB COLA (garrafinhas verdes aparecendo).
func engradados(base: Vector3, rotacao_y: float, colunas := 2, altura := 3) -> void:
	var t := _transformacao(base, rotacao_y)
	for c in colunas:
		for h in altura - (c % 2):
			var p := t * Vector3(c * 0.62 - colunas * 0.31 + 0.31, 0.2 + h * 0.4, 0)
			malha.caixa(p, Vector3(0.6, 0.38, 0.45), Color(0.15, 0.5, 0.18), Vector3(0, rotacao_y + rng.randf_range(-6, 6), 0))
			malha.caixa(p + Vector3(0, 0.2, 0), Vector3(0.5, 0.04, 0.36), VERDE_GLUB.darkened(0.2), Vector3(0, rotacao_y, 0))
	colisao_caixa(base + Vector3(0, altura * 0.2, 0), Vector3(colunas * 0.62, altura * 0.4, 0.5), rotacao_y)


## Caminhão-baú da GLUB COLA (a carga da história). O teto é grindável.
func caminhao_glub(centro: Vector3, rotacao_y: float, tombado := false) -> void:
	var t := _transformacao(centro, rotacao_y)
	var antigo := malha.base
	malha.base = t * Transform3D(Basis(Vector3.BACK, deg_to_rad(80.0 if tombado else 0.0)), Vector3(0, 1.3 if tombado else 0.0, 0))
	malha.caixa(Vector3(0, 2.0, -1.0), Vector3(2.6, 3.0, 7.5), Color(0.92, 0.92, 0.88))
	malha.caixa(Vector3(0, 1.4, 4.0), Vector3(2.5, 2.2, 2.2), VERDE_GLUB.darkened(0.3))
	malha.caixa(Vector3(0, 1.9, 5.05), Vector3(2.2, 0.9, 0.05), Color(0.15, 0.2, 0.25))
	malha.caixa(Vector3(1.31, 2.1, -1.0), Vector3(0.03, 1.6, 5.5), VERDE_GLUB.darkened(0.1))
	malha.caixa(Vector3(-1.31, 2.1, -1.0), Vector3(0.03, 1.6, 5.5), VERDE_GLUB.darkened(0.1))
	for z: float in [-3.5, -2.2, 3.8]:
		for x: float in [-1.2, 1.2]:
			malha.cilindro(Vector3(x, 0.5, z), 0.5, 0.3, 8, Color(0.06, 0.06, 0.06), Vector3(0, 0, 90))
	malha.base = antigo
	if tombado:
		colisao_caixa(centro + Vector3(0, 1.3, 0), Vector3(3.4, 2.6, 10.0), rotacao_y)
	else:
		colisao_caixa(centro + Vector3(0, 1.75, 0), Vector3(2.6, 3.5, 10.0), rotacao_y)
		trilho(t * Vector3(1.1, 3.58, -4.6), t * Vector3(1.1, 3.58, 2.6), "Teto do caminhão")
	for lado: float in [1.0, -1.0]:
		var rotulo := Label3D.new()
		rotulo.text = MARCA
		rotulo.font = TemaDaInterface.fonte_titulo()
		rotulo.font_size = 64
		rotulo.outline_size = 0
		rotulo.modulate = VERDE_GLUB.darkened(0.45)
		rotulo.pixel_size = 0.012
		rotulo.double_sided = false
		rotulo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_objetos.add_child(rotulo)
		if tombado:
			rotulo.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(rotacao_y + 90.0 * lado)) * Basis(Vector3.RIGHT, deg_to_rad(-80.0 * lado)),
				t * Vector3(0, 2.8 + lado * 0.0, -1.0))
			break
		rotulo.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(rotacao_y + 90.0 * lado)), t * Vector3(1.34 * lado, 2.2, -1.0))


## Mesa com dois bancos (salão, praça de alimentação).
func mesa(centro: Vector3, rotacao_y: float, cor := Color(0.85, 0.15, 0.12)) -> void:
	var t := _transformacao(centro, rotacao_y)
	bloco(centro + Vector3(0, 0.75, 0), Vector3(1.6, 0.08, 0.9), cor, rotacao_y, Color(0, 0, 0, 0), true, MAT_LISO)
	malha.viga(centro, centro + Vector3(0, 0.72, 0), Vector2(0.1, 0.1), COR_METAL)
	for lado: float in [-1.0, 1.0]:
		bloco(t * Vector3(0, 0.23, lado * 0.85), Vector3(1.6, 0.46, 0.4), cor.darkened(0.3), rotacao_y, Color(0, 0, 0, 0), true, MAT_LISO)


## Letreiro de neon solto (texto brilhando), sem colisão.
func neon(posicao: Vector3, rotacao_y: float, texto: String, cor: Color, tamanho := 0.012) -> void:
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font = TemaDaInterface.fonte_titulo()
	rotulo.font_size = 64
	rotulo.outline_size = 8
	rotulo.outline_modulate = cor.darkened(0.6)
	rotulo.modulate = cor.lightened(0.2)
	rotulo.pixel_size = tamanho
	rotulo.double_sided = false
	rotulo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	rotulo.shaded = false
	_objetos.add_child(rotulo)
	rotulo.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(rotacao_y)), posicao)
	luz(posicao + Basis(Vector3.UP, deg_to_rad(rotacao_y)) * Vector3(0, 0, 1.2), cor, 10.0, 1.2)
