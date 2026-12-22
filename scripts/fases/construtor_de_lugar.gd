class_name ConstrutorDeLugar
extends ConstrutorDeBairro
## Base dos lugares (Pizzaria 24h, Metrô Linha Final, Glub Park, Usina Nuclear e Marco Zero): mapas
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


# --- Buracos, piscinas, canais e tobogãs (v6) ---------------------------------------------------
## Chão com quantos buracos retangulares forem precisos (piscinas, canais). Os buracos não se cruzam.
func chao_com_buracos(area: Rect2, buracos: Array[Rect2], y: float, cor_a: Color, cor_b: Color, ladrilho := 4.0,
		material := MAT_CONCRETO) -> void:
	for f in faixas_livres(area, buracos):
		chao(f, y, cor_a, cor_b, ladrilho, 1.0, true, material)


## Retângulos que cobrem a área sem os buracos (faixas em z, juntando as iguais que se encostam).
static func faixas_livres(area: Rect2, buracos: Array[Rect2]) -> Array[Rect2]:
	var cortes: Array[float] = [area.position.y, area.end.y]
	for b in buracos:
		for c: float in [b.position.y, b.end.y]:
			if c > area.position.y and c < area.end.y and not cortes.has(c):
				cortes.append(c)
	cortes.sort()
	var abertas: Dictionary = {}
	var prontas: Array[Rect2] = []
	for i in cortes.size() - 1:
		var z0 := cortes[i]
		var z1 := cortes[i + 1]
		if z1 - z0 < 0.02:
			continue
		var meio := (z0 + z1) * 0.5
		var ocupados: Array[Vector2] = []
		for b in buracos:
			if b.position.y < meio and b.end.y > meio:
				ocupados.append(Vector2(b.position.x, b.end.x))
		ocupados.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var livres: Dictionary = {}
		var x := area.position.x
		for o in ocupados:
			if o.x - x > 0.02:
				livres[Vector2(x, o.x)] = true
			x = maxf(x, o.y)
		if area.end.x - x > 0.02:
			livres[Vector2(x, area.end.x)] = true
		for chave: Vector2 in abertas.keys():
			if not livres.has(chave):
				prontas.append(abertas[chave])
				abertas.erase(chave)
		for chave: Vector2 in livres:
			if abertas.has(chave):
				abertas[chave] = (abertas[chave] as Rect2).merge(Rect2(chave.x, z0, chave.y - chave.x, z1 - z0))
			else:
				abertas[chave] = Rect2(chave.x, z0, chave.y - chave.x, z1 - z0)
	for r: Rect2 in abertas.values():
		prontas.append(r)
	return prontas


## Triângulo ou quadrilátero plano de chão com colisão grossa por baixo.
func _laje(pontos: PackedVector3Array, cor: Color, grossura := 1.0) -> void:
	for i in range(1, pontos.size() - 1):
		malha.quad(pontos[0], pontos[i], pontos[i + 1], pontos[0], cor, Vector3.UP)
	var solido := pontos.duplicate()
	for p in pontos:
		solido.append(p - Vector3(0, grossura, 0))
	colisao_convexa(solido)


func trilho_curvo(pontos: PackedVector3Array, nome: String) -> TrilhoCurvo:
	var novo := TrilhoCurvo.criar(pontos, nome)
	novo.name = "Trilho_%d" % _objetos.get_child_count()
	_objetos.add_child(novo)
	return novo


## Piscina seca de contorno livre. `forma` devolve o raio (0 a 1) em cada ângulo; `meia` é a metade do
## retângulo em volta (o buraco do chão). `aberturas` são as bocas das canaletas: {"de": Vector2,
## "ate": Vector2} (pontos da borda do retângulo, em x/z a partir do centro) e "h" (fundura da boca).
func piscina(centro: Vector3, meia: Vector2, prof: float, forma: Callable, aberturas: Array, cor_parede: Color,
		cor_fundo: Color, cor_borda: Color, angulo_max := 42.0) -> void:
	var th := deg_to_rad(angulo_max)
	var r := prof / (1.0 - cos(th))
	var transicao := r * sin(th)
	# Ângulos do contorno: os regulares mais os cantos exatos de cada abertura.
	var bocas: Array = []
	for a: Dictionary in aberturas:
		var pontas := [_angulo_da_piscina(a["de"], meia), _angulo_da_piscina(a["ate"], meia)]
		if fposmod(pontas[1] - pontas[0], TAU) > PI:
			pontas.reverse()
		bocas.append([pontas[0], fposmod(pontas[1] - pontas[0], TAU), float(a["h"])])
	var angulos: Array[float] = []
	for b: Array in bocas:
		angulos.append(b[0])
		angulos.append(fposmod(b[0] + b[1] * 0.5, TAU))
		angulos.append(fposmod(b[0] + b[1], TAU))
	for i in 28:
		var novo := TAU * i / 28.0
		var longe := true
		for b: Array in bocas:
			if fposmod(novo - b[0] + 0.07, TAU) < b[1] + 0.14:
				longe = false
		if longe:
			angulos.append(novo)
	angulos.sort()
	var n := angulos.size()
	var ponto := func(angulo: float, teta: float) -> Vector3:
		var rho: float = forma.call(angulo)
		var recuo := transicao - r * sin(teta)
		return centro + Vector3((meia.x * rho - recuo) * cos(angulo), -prof + r * (1.0 - cos(teta)), (meia.y * rho - recuo) * sin(angulo))
	var beira := func(p: Vector3, y: float) -> Vector3:
		var d := Vector2(p.x - centro.x, p.z - centro.z)
		var s := minf(meia.x / maxf(absf(d.x), 0.001), meia.y / maxf(absf(d.y), 0.001))
		return Vector3(centro.x + d.x * s, centro.y + y, centro.z + d.y * s)
	var fundura := func(j: int) -> float:
		var meio := angulos[j] + fposmod(angulos[(j + 1) % n] - angulos[j], TAU) * 0.5
		for b: Array in bocas:
			if fposmod(meio - b[0], TAU) < b[1]:
				return b[2]
		return 0.0
	var anterior := malha.material
	var perfis := 5
	var fundo := centro - Vector3(0, prof, 0)
	var corrida := PackedVector3Array()
	for j in n:
		var a0 := angulos[j]
		var a1 := angulos[(j + 1) % n]
		var h: float = fundura.call(j)
		var teto := acos(1.0 - (prof - h) / r)
		for k in perfis:
			var t0 := teto * k / perfis
			var t1 := teto * (k + 1) / perfis
			var p := [ponto.call(a0, t0), ponto.call(a1, t0), ponto.call(a1, t1), ponto.call(a0, t1)]
			var topo := k == perfis - 1
			malha.material = MAT_AZULEJO
			malha.quad(p[0], p[1], p[2], p[3], cor_borda.lightened(0.12) if topo else cor_parede.darkened(0.05 * (j % 2)), Vector3.UP)
			var solido := PackedVector3Array(p)
			for q: Vector3 in p:
				solido.append(q - Vector3(0, 0.7, 0))
			colisao_convexa(solido)
		# Fundo em leque e o piso da borda até o retângulo.
		_laje(PackedVector3Array([fundo, ponto.call(a0, 0.0), ponto.call(a1, 0.0)]), cor_fundo)
		var b0: Vector3 = ponto.call(a0, teto)
		var b1: Vector3 = ponto.call(a1, teto)
		var q0: Vector3 = beira.call(b0, -h)
		var q1: Vector3 = beira.call(b1, -h)
		malha.material = MAT_AZULEJO if h > 0.0 else MAT_CALCADA
		var piso := PackedVector3Array([b0, b1, q1])
		if absf(q0.x - q1.x) > 0.05 and absf(q0.z - q1.z) > 0.05:
			piso.append(Vector3(centro.x + signf(q0.x + q1.x - 2.0 * centro.x) * meia.x, q0.y, centro.z + signf(q0.z + q1.z - 2.0 * centro.z) * meia.y))
		piso.append(q0)
		_laje(piso, cor_parede if h > 0.0 else cor_borda)
		# Paredes dos lados de cada boca.
		var antes: float = fundura.call((j - 1 + n) % n)
		if (h > 0.0) != (antes > 0.0):
			var fundo_boca := maxf(h, antes)
			var pe: Vector3 = ponto.call(a0, acos(1.0 - (prof - fundo_boca) / r))
			var boca: Vector3 = ponto.call(a0, th)
			var fora: Vector3 = beira.call(pe, -fundo_boca)
			var fora_alto: Vector3 = beira.call(boca, 0.0)
			for lado: float in [1.0, -1.0]:
				var normal := (fora - pe).cross(Vector3.UP) * lado
				malha.quad(pe, fora, fora_alto, boca, cor_borda.darkened(0.12), normal)
		# Borda: cano de metal e trilhos entre uma boca e outra.
		if h > 0.0:
			if corrida.size() > 2:
				trilho_curvo(corrida, "Borda da piscina")
			corrida = PackedVector3Array()
			continue
		malha.material = MAT_LISO
		malha.viga(b0 + Vector3(0, 0.03, 0), b1 + Vector3(0, 0.03, 0), Vector2(0.12, 0.12), Color(0.86, 0.84, 0.76))
		if corrida.is_empty():
			corrida.append(b0 + Vector3(0, 0.1, 0))
		corrida.append(b1 + Vector3(0, 0.1, 0))
		if corrida.size() > n / 3:
			trilho_curvo(corrida, "Borda da piscina")
			corrida = PackedVector3Array()
	if corrida.size() > 2:
		trilho_curvo(corrida, "Borda da piscina")
	malha.material = anterior


static func _angulo_da_piscina(p: Vector2, meia: Vector2) -> float:
	return fposmod(atan2(p.y / meia.y, p.x / meia.x), TAU)


## Canaleta reta ao longo de Z ligando duas piscinas (paredes baixas dos lados).
func canaleta(area: Rect2, h: float, cor: Color, cor_borda: Color) -> void:
	var anterior := _mat(MAT_AZULEJO)
	var a := area.position
	var b := area.end
	malha.quad(Vector3(a.x, -h, a.y), Vector3(b.x, -h, a.y), Vector3(b.x, -h, b.y), Vector3(a.x, -h, b.y), cor, Vector3.UP)
	colisao_caixa(Vector3(area.get_center().x, -h - 0.5, area.get_center().y), Vector3(area.size.x, 1.0, area.size.y))
	for lado: float in [-1.0, 1.0]:
		var x := a.x if lado < 0.0 else b.x
		malha.quad(Vector3(x, -h, a.y), Vector3(x, -h, b.y), Vector3(x, 0, b.y), Vector3(x, 0, a.y), cor_borda.darkened(0.12), Vector3(-lado, 0, 0))
		malha.viga(Vector3(x, 0.03, a.y), Vector3(x, 0.03, b.y), Vector2(0.12, 0.12), Color(0.86, 0.84, 0.76))
		trilho(Vector3(x, 0.1, a.y), Vector3(x, 0.1, b.y), "Canaleta")
	malha.material = anterior


## Canal em anel (rio seco) de cantos redondos: barrancos inclinados dos dois lados, fundo plano e as
## duas bordas grindáveis. Devolve os buracos do chão que ele ocupa.
static func buracos_do_canal(fora: Rect2, raio: float, largura: float) -> Array[Rect2]:
	var a := fora.position
	var b := fora.end
	return [Rect2(a.x, a.y, raio, raio), Rect2(b.x - raio, a.y, raio, raio), Rect2(b.x - raio, b.y - raio, raio, raio), Rect2(a.x, b.y - raio, raio, raio),
		Rect2(a.x + raio, a.y, fora.size.x - raio * 2.0, largura), Rect2(a.x + raio, b.y - largura, fora.size.x - raio * 2.0, largura),
		Rect2(a.x, a.y + raio, largura, fora.size.y - raio * 2.0), Rect2(b.x - largura, a.y + raio, largura, fora.size.y - raio * 2.0)]


## `contorno` devolvido: pontos do meio do canal (fechado), para as boias.
func canal_em_anel(fora: Rect2, raio: float, largura: float, fundo: float, barranco: float, cor: Color, cor_fundo: Color,
		cor_borda: Color) -> PackedVector3Array:
	var perfil := [Vector2(0, 0), Vector2(barranco, -fundo), Vector2(largura - barranco, -fundo), Vector2(largura, 0)]
	var centros := [Vector2(fora.end.x - raio, fora.end.y - raio), Vector2(fora.position.x + raio, fora.end.y - raio),
		Vector2(fora.position.x + raio, fora.position.y + raio), Vector2(fora.end.x - raio, fora.position.y + raio)]
	var quinas := [fora.end, Vector2(fora.position.x, fora.end.y), fora.position, Vector2(fora.end.x, fora.position.y)]
	var meio := PackedVector3Array()
	var anterior := malha.material
	var passos := 6
	for i in 4:
		var o: Vector2 = centros[i]
		var secoes: Array = []
		for k in passos + 1:
			var a := PI * 0.5 * (i + float(k) / passos)
			secoes.append([o + Vector2(cos(a), sin(a)) * raio, -Vector2(cos(a), sin(a))])
		var borda_fora := PackedVector3Array()
		var borda_dentro := PackedVector3Array()
		malha.material = MAT_CALCADA
		for k in secoes.size():
			var p: Vector2 = secoes[k][0]
			var d: Vector2 = secoes[k][1]
			var p2 := p + d * largura
			borda_fora.append(Vector3(p.x, 0.1, p.y))
			borda_dentro.append(Vector3(p2.x, 0.1, p2.y))
			meio.append(Vector3(p.x + d.x * largura * 0.5, -fundo, p.y + d.y * largura * 0.5))
			if k > 0:
				var q: Vector2 = quinas[i]
				var ant: Vector2 = secoes[k - 1][0]
				var ant2: Vector2 = ant + (secoes[k - 1][1] as Vector2) * largura
				_laje(PackedVector3Array([Vector3(q.x, 0, q.y), Vector3(ant.x, 0, ant.y), Vector3(p.x, 0, p.y)]), cor_borda)
				_laje(PackedVector3Array([Vector3(o.x, 0, o.y), Vector3(ant2.x, 0, ant2.y), Vector3(p2.x, 0, p2.y)]), cor_borda)
		for k in passos:
			_trecho_de_canal(secoes[k], secoes[k + 1], perfil, cor, cor_fundo)
		trilho_curvo(borda_fora, "Borda do rio")
		trilho_curvo(borda_dentro, "Borda do rio")
		# Reta até o próximo canto.
		var prox: Vector2 = centros[(i + 1) % 4]
		var fim: Array = secoes[passos]
		var comeco := [prox - (fim[1] as Vector2) * raio, fim[1]]
		var partes := maxi(1, int((comeco[0] as Vector2).distance_to(fim[0]) / 10.0))
		for k in partes:
			_trecho_de_canal([(fim[0] as Vector2).lerp(comeco[0], float(k) / partes), fim[1]],
				[(fim[0] as Vector2).lerp(comeco[0], float(k + 1) / partes), fim[1]], perfil, cor, cor_fundo)
		for d: float in [0.0, largura]:
			var a: Vector2 = (fim[0] as Vector2) + (fim[1] as Vector2) * d
			var b: Vector2 = (comeco[0] as Vector2) + (fim[1] as Vector2) * d
			var corte := (b - a).normalized() * 1.5
			trilho(Vector3(a.x + corte.x, 0.1, a.y + corte.y), Vector3(b.x - corte.x, 0.1, b.y - corte.y), "Borda do rio")
	malha.material = anterior
	meio.append(meio[0])
	return meio


func _trecho_de_canal(a: Array, b: Array, perfil: Array, cor: Color, cor_fundo: Color) -> void:
	for i in perfil.size() - 1:
		var pontos: Array[Vector3] = []
		for par: Array in [[a, perfil[i]], [b, perfil[i]], [b, perfil[i + 1]], [a, perfil[i + 1]]]:
			var p: Vector2 = (par[0][0] as Vector2) + (par[0][1] as Vector2) * (par[1] as Vector2).x
			pontos.append(Vector3(p.x, (par[1] as Vector2).y, p.y))
		malha.material = MAT_AZULEJO
		malha.quad(pontos[0], pontos[1], pontos[2], pontos[3], cor_fundo if i == 1 else cor, Vector3.UP)
		var solido := PackedVector3Array(pontos)
		for p in pontos:
			solido.append(p - Vector3(0, 0.8, 0))
		colisao_convexa(solido)
	malha.material = MAT_LISO
	for d: float in [0.0, (perfil[perfil.size() - 1] as Vector2).x]:
		var p: Vector2 = (a[0] as Vector2) + (a[1] as Vector2) * d
		var q: Vector2 = (b[0] as Vector2) + (b[1] as Vector2) * d
		malha.viga(Vector3(p.x, 0.03, p.y), Vector3(q.x, 0.03, q.y), Vector2(0.14, 0.14), Color(0.86, 0.84, 0.76))


## Caminho suave (Catmull-Rom) pelos pontos (x, z), descendo de `y0` a `y1` por igual no comprimento.
static func descida_suave(controle: PackedVector2Array, y0: float, y1: float, passo := 2.0) -> PackedVector3Array:
	var planos := PackedVector2Array()
	for i in controle.size() - 1:
		var p0 := controle[maxi(i - 1, 0)]
		var p1 := controle[i]
		var p2 := controle[i + 1]
		var p3 := controle[mini(i + 2, controle.size() - 1)]
		var partes := maxi(2, int(p1.distance_to(p2) / passo))
		for k in partes:
			planos.append(p1.cubic_interpolate(p2, p0, p3, float(k) / partes))
	planos.append(controle[controle.size() - 1])
	var total := 0.0
	for i in planos.size() - 1:
		total += planos[i].distance_to(planos[i + 1])
	var pontos := PackedVector3Array()
	var andou := 0.0
	for i in planos.size():
		if i > 0:
			andou += planos[i].distance_to(planos[i - 1])
		pontos.append(Vector3(planos[i].x, lerpf(y0, y1, andou / total), planos[i].y))
	return pontos


## Calha de tobogã pelo caminho (descendo). `grind` = lado da borda grindável (1, −1) ou 0 (só rolar,
## com paredes de verdade). Devolve o trilho da borda (null se não houver).
func toboga(pontos: PackedVector3Array, largura: float, cor: Color, cor_listra: Color, nome: String, grind := 0.0,
		pilares := 7) -> TrilhoCurvo:
	var secao := [Vector2(-0.5, 0.75), Vector2(-0.42, 0.2), Vector2(-0.24, 0.0), Vector2(0.24, 0.0), Vector2(0.42, 0.2), Vector2(0.5, 0.75)]
	var lados: Array[Vector3] = []
	for i in pontos.size():
		var d := pontos[mini(i + 1, pontos.size() - 1)] - pontos[maxi(i - 1, 0)]
		lados.append(Vector3.UP.cross(Vector3(d.x, 0, d.z).normalized()))
	var anterior := _mat(MAT_LISO)
	var borda := PackedVector3Array()
	for i in pontos.size():
		borda.append(pontos[i] + lados[i] * grind * largura * 0.5 + Vector3(0, 0.86, 0))
		if i == pontos.size() - 1:
			break
		var tom := cor if (i / 2) % 4 != 0 else cor_listra
		for k in secao.size() - 1:
			var s0: Vector2 = secao[k]
			var s1: Vector2 = secao[k + 1]
			var a := pontos[i] + lados[i] * s0.x * largura + Vector3(0, s0.y, 0)
			var b := pontos[i + 1] + lados[i + 1] * s0.x * largura + Vector3(0, s0.y, 0)
			var c := pontos[i + 1] + lados[i + 1] * s1.x * largura + Vector3(0, s1.y, 0)
			var e := pontos[i] + lados[i] * s1.x * largura + Vector3(0, s1.y, 0)
			var dentro := Vector3.UP - lados[i] * (s0.x + s1.x) * 3.0
			malha.quad(a, b, c, e, tom, dentro)
			malha.quad(a, b, c, e, tom.darkened(0.28), -dentro)
		for lado: float in [-0.5, 0.5]:
			malha.viga(pontos[i] + lados[i] * lado * largura + Vector3(0, 0.78, 0), pontos[i + 1] + lados[i + 1] * lado * largura + Vector3(0, 0.78, 0),
				Vector2(0.12, 0.12), cor_listra.lightened(0.15) if signf(lado) == grind else cor.darkened(0.15))
		var piso := PackedVector3Array()
		for f: float in [0.0, -0.3]:
			for lado: float in [-0.45, 0.45]:
				piso.append(pontos[i] + lados[i] * lado * largura + Vector3(0, f, 0))
				piso.append(pontos[i + 1] + lados[i + 1] * lado * largura + Vector3(0, f, 0))
		colisao_convexa(piso)
		if grind == 0.0:
			for lado: float in [-0.5, 0.5]:
				var muro := PackedVector3Array()
				for y: float in [0.0, 1.0]:
					for grosso: float in [0.0, 0.08]:
						muro.append(pontos[i] + lados[i] * (lado * largura + signf(lado) * grosso) + Vector3(0, y, 0))
						muro.append(pontos[i + 1] + lados[i + 1] * (lado * largura + signf(lado) * grosso) + Vector3(0, y, 0))
				colisao_convexa(muro)
		if i % pilares == pilares / 2 and pontos[i].y > 1.6 and _pode_fincar(pontos[i]):
			var pe := Vector3(pontos[i].x, 0, pontos[i].z)
			malha.cilindro(pe, 0.22, pontos[i].y - 0.05, 6, Color(0.86, 0.84, 0.76))
			malha.viga(pontos[i] - lados[i] * largura * 0.5 - Vector3(0, 0.12, 0), pontos[i] + lados[i] * largura * 0.5 - Vector3(0, 0.12, 0),
				Vector2(0.16, 0.16), Color(0.86, 0.84, 0.76))
			colisao_caixa(pe + Vector3(0, minf(pontos[i].y * 0.5, 1.5), 0), Vector3(0.44, minf(pontos[i].y, 3.0), 0.44))
	malha.material = anterior
	return trilho_curvo(borda, nome) if grind != 0.0 else null


## Pode ter um pilar aqui? (o lugar sobrescreve para não fincar em canal, piscina ou outro tobogã)
func _pode_fincar(_ponto: Vector3) -> bool:
	return true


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
