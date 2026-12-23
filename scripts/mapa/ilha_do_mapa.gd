class_name IlhaDoMapa
extends ConstrutorDeCenario
## Uma ilha de cidade quebrada do mapa: o piso de asfalto recortado, o corte da terra aparecendo na
## encosta (asfalto, concreto, tijolo, cano, ferro torcido, raiz), a borda com muro baixo e entulho e o
## que o lugar tem em cima. Cada lugar está em scripts/mapa/ilhas/ e usa as ferramentas do
## ConstrutorDeCenario; aqui a colisão vira formas do RelevoDoMapa em vez de física.
##
## Coordenadas locais: chão em y = 0, +Z para a câmera. `registrar()` leva tudo para o lugar no mapa.

const MARGEM := 0.55
const CINZA := Color(0.46, 0.46, 0.5)

var id := ""
## Altura do chão acima do mar.
var altura := 4.0
## Ilha que flutua: a encosta termina em ponta, sem tocar o mar.
var flutua := false
var contorno := PackedVector2Array()
## Direções (no plano) por onde saem ligações: ali a borda fica livre.
var saidas: Array[Vector2] = []
## Entrada da fase, para onde ela olha (graus) e onde o tapume fica fincado.
var entrada := Vector3.ZERO
var rumo_da_entrada := 180.0
var lugar_do_tapume := Vector3.ZERO
## O nome do lugar em cima da porta (nulo onde a própria construção diz o que é).
var letreiro: Label3D
## Onde o skatista aparece ao voltar da fase.
var chegada := Vector3.ZERO
var latinhas: Array[Vector3] = []
var douradas: Array[Vector3] = []
## Rotas dos zumbizinhos: listas de pontos.
var rotas: Array = []
var cores_do_piso: Array[Color] = [Color(0.3, 0.29, 0.33), Color(0.24, 0.24, 0.28)]
var cor_da_terra := Color(0.42, 0.29, 0.2)
var material_do_piso := MAT_ASFALTO
## Peças da borda: "muro", "tapume", "pneus", "entulho", "barreira", "grade", "cone", "cano".
var borda_do_lugar: Array[String] = ["muro", "entulho", "tapume", "pneus"]

var _formas: Array = []  # chamadas para o RelevoDoMapa, em coordenadas locais
var _trilhos_locais: Array = []
var _luzes_postas := 0
var _pedido_da_luz: Array = []
var _luz_da_entrada: OmniLight3D
var _acesa := true


func _ready() -> void:
	malha.tamanho_bloco = 0.0
	super()
	var luz_da_entrada := OmniLight3D.new()
	luz_da_entrada.light_color = Color(1.0, 0.82, 0.45)
	luz_da_entrada.omni_range = 7.0
	luz_da_entrada.light_energy = 0.0
	luz_da_entrada.position = entrada + Vector3(0, 2.6, 0)
	add_child(luz_da_entrada)
	_luz_da_entrada = luz_da_entrada


func _paredes_invisiveis() -> void:
	pass


func _construir() -> void:
	_desenhar_contorno()
	_montar_lugar()
	_montar_chao()
	_montar_encosta()
	_montar_borda()


## Sobrescritos por cada lugar: o contorno (e o tamanho) e o que tem em cima.
func _desenhar_contorno() -> void:
	contorno = contorno_de([20.0, 20.0, 20.0, 20.0])


func _montar_lugar() -> void:
	pass


## Contorno a partir de raios igualmente espaçados (do leste, girando para o sul), com quinas quebradas.
func contorno_de(raios: Array, tremor := 0.7) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	var n := raios.size()
	for i in n:
		var a0 := TAU * i / n
		var p0 := Vector2(cos(a0), sin(a0)) * float(raios[i])
		var a1 := TAU * (i + 1) / n
		var p1 := Vector2(cos(a1), sin(a1)) * float(raios[(i + 1) % n])
		var partes := maxi(1, roundi(p0.distance_to(p1) / 2.4))
		for k in partes:
			var p := p0.lerp(p1, float(k) / partes)
			pontos.append(p + p.normalized() * rng.randf_range(-tremor, tremor))
	return pontos


## Ponto da borda na direção pedida (a partir do centro).
func borda_na_direcao(direcao: Vector2) -> Vector2:
	var longe := direcao.normalized() * 100.0
	var melhor := Vector2.ZERO
	for i in contorno.size():
		var c: Variant = Geometry2D.segment_intersects_segment(Vector2.ZERO, longe, contorno[i], contorno[(i + 1) % contorno.size()])
		if c != null and (c as Vector2).length() > melhor.length():
			melhor = c
	return melhor


# --- Colisão → relevo -------------------------------------------------------------------------------
func colisao_caixa(centro: Vector3, tamanho: Vector3, rotacao_y: float = 0.0) -> void:
	_formas.append(["caixa", centro, tamanho, rotacao_y])


func colisao_convexa(_pontos: PackedVector3Array) -> void:
	pass


func colisao_cilindro(base: Vector3, raio: float, h: float) -> void:
	_formas.append(["cilindro", base, raio, h])


func colisao_rampa(inicio: Vector3, rotacao_y: float, largura: float, perfil: PackedVector2Array) -> void:
	_formas.append(["rampa", inicio, rotacao_y, largura, perfil])


func rampa(posicao: Vector3, rotacao_y: float, largura: float, comprimento: float, altura_da_rampa: float,
		cor: Color = COR_MADEIRA, cor_superficie := Color(0.32, 0.3, 0.28), material := MAT_MADEIRA) -> void:
	super(posicao, rotacao_y, largura, comprimento, altura_da_rampa, cor, cor_superficie, material)
	colisao_rampa(posicao, rotacao_y, largura, PackedVector2Array([Vector2.ZERO, Vector2(comprimento, altura_da_rampa)]))


func quarter_pipe(posicao: Vector3, rotacao_y: float, largura: float, raio: float, angulo_max: float = 52.0,
		deck: float = 2.5, cor: Color = COR_CONCRETO, com_trilho := true, material := MAT_CONCRETO) -> void:
	super(posicao, rotacao_y, largura, raio, angulo_max, deck, cor, com_trilho, material)
	var perfil := PackedVector2Array()
	for i in 8:
		var a := deg_to_rad(angulo_max) * i / 7.0
		perfil.append(Vector2(raio * sin(a), raio * (1.0 - cos(a))))
	colisao_rampa(posicao, rotacao_y, largura, perfil)


func escada(posicao: Vector3, rotacao_y: float, largura: float, degraus: int, altura_degrau: float = 0.22,
		profundidade: float = 0.42, cor: Color = COR_CONCRETO) -> void:
	super(posicao, rotacao_y, largura, degraus, altura_degrau, profundidade, cor)
	colisao_rampa(posicao, rotacao_y, largura, PackedVector2Array([Vector2(0, degraus * altura_degrau), Vector2(degraus * profundidade, 0)]))


func trilho(a: Vector3, b: Vector3, nome: String = "Corrimão") -> Trilho:
	_trilhos_locais.append([PackedVector3Array([a, b]), nome])
	return null


## Trilho de vários pontos com o cano desenhado e os pés no chão (`pes` = de quantos em quantos pontos).
func trilho_curvo(pontos: PackedVector3Array, cor := COR_METAL, pes := 1, grossura := 0.1) -> void:
	for i in pontos.size():
		if i < pontos.size() - 1:
			malha.viga(pontos[i], pontos[i + 1], Vector2(grossura, grossura), cor)
		if pes > 0 and i % pes == 0 and pontos[i].y > 0.3 and Geometry2D.is_point_in_polygon(Vector2(pontos[i].x, pontos[i].z), contorno):
			malha.viga(Vector3(pontos[i].x, 0, pontos[i].z), pontos[i], Vector2(0.09, 0.09), cor.darkened(0.3))
	var linha := PackedVector3Array()
	for p in pontos:
		linha.append(p + Vector3(0, grossura * 0.5, 0))
	_trilhos_locais.append([linha, "Trilho"])


func gap(_centro: Vector3, _tamanho: Vector3, _rotacao_y: float, _nome: String, _pontos := 800) -> Gap:
	return null


## No mapa cada ilha tem poucas luzes de verdade; o resto é material que brilha.
func luz(posicao: Vector3, cor: Color, alcance: float, energia: float) -> void:
	if _luzes_postas >= 3:
		return
	_luzes_postas += 1
	var l := OmniLight3D.new()
	l.light_color = cor
	l.omni_range = alcance
	l.light_energy = energia
	l.position = posicao
	add_child(l)
	_pedido_da_luz.append([l, energia])


## Leva chão, paredes e trilhos para o relevo do mapa (chamado depois de a ilha ir para o lugar dela).
func registrar(relevo: RelevoDoMapa) -> void:
	var o := position
	for f: Array in _formas:
		match f[0]:
			"caixa":
				relevo.caixa(f[1] + o, f[2], f[3])
			"cilindro":
				relevo.cilindro(f[1] + o, f[2], f[3])
			"rampa":
				relevo.rampa(f[1] + o, f[2], f[3], f[4])
			"piso":
				var p := PackedVector2Array()
				for q: Vector2 in f[1]:
					p.append(q + Vector2(o.x, o.z))
				relevo.piso(p, float(f[2]) + o.y)
	for t: Array in _trilhos_locais:
		var pontos := PackedVector3Array()
		for q: Vector3 in t[0]:
			pontos.append(q + o)
		relevo.trilho(pontos, "", t[1])


# --- Terra ------------------------------------------------------------------------------------------
func _montar_chao() -> void:
	for parte: PackedVector2Array in _recortar(contorno, 0.0):
		piso(parte, 0.0, cores_do_piso[0], cores_do_piso[1], 3.2, material_do_piso)
	for dentro: PackedVector2Array in Geometry2D.offset_polygon(contorno, -MARGEM):
		for parte: PackedVector2Array in _recortar(dentro, MARGEM):
			_formas.append(["piso", parte, 0.0])


## Tira do piso os buracos do lugar (vala, cratera), com `folga` metros a mais em volta. Devolve pedaços sem furo.
func _recortar(poligono: PackedVector2Array, _folga: float) -> Array:
	return [poligono]


## Quanto a encosta começa abaixo do chão neste ponto (a vala do Metrô abre a borda).
func _recuo_da_encosta(_p: Vector2) -> float:
	return 0.0


## Pedaço solto de rua flutuando perto da borda: dá para pular até ele.
func pedaco_solto(centro: Vector3, raio: float, cor := Color(0.3, 0.29, 0.33)) -> void:
	var pontos := PackedVector2Array()
	for i in 8:
		var a := TAU * i / 8
		pontos.append(Vector2(centro.x, centro.z) + Vector2(cos(a), sin(a)) * raio * rng.randf_range(0.9, 1.1))
	piso(pontos, centro.y, cor, cor.darkened(0.15), 2.0, material_do_piso)
	_formas.append(["piso", (Geometry2D.offset_polygon(pontos, -0.25) as Array)[0], centro.y])
	var anterior := malha.material
	var ponta := centro - Vector3(0, raio * 1.5, 0)
	for i in 8:
		var a := Vector3(pontos[i].x, centro.y, pontos[i].y)
		var b := Vector3(pontos[(i + 1) % 8].x, centro.y, pontos[(i + 1) % 8].y)
		var fora := ((a + b) * 0.5 - centro).normalized()
		var a2 := a.lerp(centro, 0.18) - Vector3(0, raio * 0.4, 0)
		var b2 := b.lerp(centro, 0.18) - Vector3(0, raio * 0.4, 0)
		malha.material = MAT_CONCRETO
		malha.quad(a2, b2, b, a, Color(0.45, 0.43, 0.42).darkened(rng.randf() * 0.25), fora)
		malha.material = MAT_TERRA
		malha._triangulo_orientado(ponta, a2, b2, cor_da_terra.darkened(rng.randf() * 0.3), fora - Vector3(0, 0.5, 0))
	malha.material = anterior


## Piso poligonal em placas quebradas de `lado` metros, cada uma com um tom.
func piso(poligono: PackedVector2Array, y: float, cor_a: Color, cor_b: Color, lado := 3.0, material := MAT_CONCRETO) -> void:
	var anterior := _mat(material)
	var r := Rect2(poligono[0], Vector2.ZERO)
	for p in poligono:
		r = r.expand(p)
	var x := r.position.x
	while x < r.end.x:
		var z := r.position.y
		while z < r.end.y:
			var placa_q := PackedVector2Array([Vector2(x, z), Vector2(x + lado, z), Vector2(x + lado, z + lado), Vector2(x, z + lado)])
			var cor := cor_a.lerp(cor_b, rng.randf())
			if rng.randf() < 0.07:
				cor = cor.lightened(0.07)
			for pedaco: PackedVector2Array in Geometry2D.intersect_polygons(poligono, placa_q):
				var indices := Geometry2D.triangulate_polygon(pedaco)
				for i in range(0, indices.size(), 3):
					var a := pedaco[indices[i]]
					var b := pedaco[indices[i + 1]]
					var c := pedaco[indices[i + 2]]
					malha._triangulo_orientado(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), cor, Vector3.UP)
			z += lado
		x += lado
	malha.material = anterior


## O corte da terra: camadas que entram e saem, com cano, ferro, tijolo e raiz enfiados.
func _montar_encosta() -> void:
	var fundo := -(altura * 0.62 if flutua else altura + 1.2)
	var camadas := [
		[0.0, 1.0, cores_do_piso[1].darkened(0.15), MAT_ASFALTO],
		[-0.35, 1.015, Color(0.5, 0.48, 0.46), MAT_CONCRETO],
		[-0.85, 0.965, cor_da_terra, MAT_TERRA],
		[lerpf(-0.85, fundo, 0.34), 0.985, Color(0.46, 0.25, 0.2), MAT_TIJOLO],
		[lerpf(-0.85, fundo, 0.52), 0.9, cor_da_terra.darkened(0.2), MAT_TERRA],
		[lerpf(-0.85, fundo, 0.78), 0.8 if not flutua else 0.55, Color(0.27, 0.23, 0.24), MAT_PEDRA],
		[fundo, 0.86 if not flutua else 0.12, Color(0.2, 0.2, 0.2), MAT_PEDRA],
	]
	var aneis: Array = []
	for c: Array in camadas:
		var anel := PackedVector3Array()
		for p in contorno:
			var solto := 0.0 if c[0] == 0.0 else rng.randf_range(-0.035, 0.035)
			var q := p * (float(c[1]) + solto)
			var y := float(c[0]) + (rng.randf_range(-0.12, 0.12) if c[0] < -0.5 else 0.0)
			anel.append(Vector3(q.x, minf(y, -_recuo_da_encosta(p)), q.y))
		aneis.append(anel)
	var anterior := malha.material
	for i in camadas.size() - 1:
		malha.material = camadas[i][3]
		var cor: Color = camadas[i][2]
		for k in contorno.size():
			var k2 := (k + 1) % contorno.size()
			var fora := Vector3(contorno[k].x, 0.0, contorno[k].y).normalized()
			malha.quad(aneis[i + 1][k], aneis[i + 1][k2], aneis[i][k2], aneis[i][k], cor.lerp(cor.darkened(0.3), rng.randf()), fora)
	if flutua:
		malha.cilindro(Vector3(0, fundo - 2.0, 0), 0.3, 2.2, 6, Color(0.2, 0.18, 0.18), Vector3.ZERO, contorno[0].length() * 0.13)
	malha.material = MAT_LISO
	for k in contorno.size():
		if rng.randf() > 0.42:
			continue
		var p := contorno[k]
		var fora := Vector3(p.x, 0, p.y).normalized()
		var y := rng.randf_range(-altura * 0.75 if not flutua else -altura * 0.3, -1.0)
		var preso := Vector3(p.x, y, p.y) * Vector3(0.93, 1, 0.93)
		match rng.randi() % 4:
			0:  # Cano cortado; alguns pingam Glub.
				malha.viga(preso, preso + fora * 1.9, Vector2(0.5, 0.5), COR_FERRUGEM.lightened(0.1))
				if rng.randf() < 0.5 and not flutua:
					var boca := preso + fora * 1.8
					_malha_brilho(Color(0.45, 0.95, 0.2), 1.3).viga(boca, Vector3(boca.x, -altura - 0.4, boca.z) + fora * 0.4, Vector2(0.28, 0.12), Color.WHITE)
			1:  # Ferro torcido.
				for j in 3:
					var lado := Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.7, 0.4), rng.randf_range(-0.5, 0.5))
					malha.viga(preso, preso + fora * rng.randf_range(1.3, 2.1) + lado, Vector2(0.07, 0.07), COR_FERRUGEM)
			2:  # Raiz.
				malha.viga(preso, preso + fora * 1.2 - Vector3(0, 0.5, 0), Vector2(0.18, 0.18), Color(0.3, 0.2, 0.13))
				malha.viga(preso + fora * 1.2 - Vector3(0, 0.5, 0), preso + fora * 1.4 - Vector3(0, 1.7, 0), Vector2(0.1, 0.1), Color(0.3, 0.2, 0.13))
			3:  # Tijolos soltos.
				for j in 3:
					malha.caixa(preso + fora * 1.0 + Vector3(0, j * 0.24, 0), Vector3(0.5, 0.22, 0.3), Color(0.62, 0.3, 0.2), Vector3(0, rng.randf() * 60.0, 0))
	malha.material = anterior


## Muro baixo, entulho e tapume em volta (só desenho: quem segura o skatista é a falta de chão).
func _montar_borda() -> void:
	var total := 0.0
	var proximo := 0.0
	for k in contorno.size():
		var a := contorno[k]
		var b := contorno[(k + 1) % contorno.size()]
		var trecho := a.distance_to(b)
		while proximo < total + trecho:
			var p := a.lerp(b, (proximo - total) / trecho)
			var livre := _recuo_da_encosta(p) == 0.0
			for s in saidas:
				if absf(p.angle_to(s)) * p.length() < 3.4:
					livre = false
			var passo := 1.9
			if livre:
				var dir := (b - a).normalized()
				passo = _peca_da_borda(borda_do_lugar[rng.randi() % borda_do_lugar.size()], Vector3(p.x, 0, p.y) * 0.988, rad_to_deg(atan2(-dir.y, dir.x)))
			proximo += passo
		total += trecho


## Desenha a peça e devolve quanto da borda ela ocupa.
func _peca_da_borda(qual: String, p: Vector3, giro: float) -> float:
	var t := Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), p)
	var antigo := malha.base
	malha.base = t
	var anterior := malha.material
	var ocupa := 2.0
	match qual:
		"muro":
			malha.material = MAT_TIJOLO
			var h := rng.randf_range(0.35, 0.85)
			malha.caixa(Vector3(0, h * 0.5, 0), Vector3(1.9, h, 0.34), Color(0.62, 0.36, 0.27).lerp(Color(0.5, 0.48, 0.46), rng.randf()), Vector3(0, 0, rng.randf_range(-3, 3)))
			if rng.randf() < 0.4:
				malha.caixa(Vector3(0.5, h + 0.12, 0), Vector3(0.6, 0.26, 0.34), Color(0.58, 0.32, 0.24), Vector3(0, 12, 6))
		"tapume":
			malha.material = MAT_MADEIRA
			for j in 3:
				var h := rng.randf_range(0.7, 1.35)
				malha.caixa(Vector3(-0.62 + j * 0.62, h * 0.5, 0), Vector3(0.56, h, 0.07), Color(0.62, 0.45, 0.28).darkened(rng.randf() * 0.4), Vector3(rng.randf_range(-7, 7), 0, rng.randf_range(-6, 6)))
			malha.caixa(Vector3(0, 0.55, 0.06), Vector3(1.9, 0.12, 0.06), Color(0.5, 0.36, 0.22), Vector3(0, 0, 3))
		"pneus":
			malha.material = MAT_LISO
			for j in rng.randi_range(1, 3):
				malha.cilindro(Vector3(rng.randf_range(-0.06, 0.06), j * 0.25, 0), 0.42, 0.24, 9, Color(0.11, 0.11, 0.12))
			ocupa = 1.2
		"entulho":
			malha.material = MAT_CONCRETO
			for j in 4:
				var s := rng.randf_range(0.3, 0.75)
				malha.caixa(Vector3(rng.randf_range(-0.7, 0.7), s * 0.3, rng.randf_range(-0.2, 0.2)), Vector3(s, s * 0.7, s * 0.8), COR_CONCRETO.lerp(COR_CONCRETO_ESCURO, rng.randf()),
					Vector3(rng.randf() * 40, rng.randf() * 180, rng.randf() * 30))
			malha.material = MAT_LISO
			malha.viga(Vector3(0, 0.2, 0), Vector3(rng.randf_range(-0.5, 0.5), 1.1, 0.1), Vector2(0.05, 0.05), COR_FERRUGEM)
		"barreira":
			malha.material = MAT_LISTRAS
			malha.caixa(Vector3(0, 0.62, 0), Vector3(1.7, 0.3, 0.1), Color(1.0, 0.72, 0.2), Vector3(0, 0, rng.randf_range(-6, 6)))
			malha.material = MAT_LISO
			for x: float in [-0.7, 0.7]:
				malha.caixa(Vector3(x, 0.4, 0), Vector3(0.08, 0.8, 0.3), Color(0.85, 0.85, 0.82))
		"grade":
			malha.material = MAT_LISO
			var torto := rng.randf_range(-14, 14)
			for y: float in [0.3, 0.95]:
				malha.caixa(Vector3(0, y, 0), Vector3(1.95, 0.06, 0.06), Color(0.42, 0.44, 0.48), Vector3(0, 0, torto * 0.2))
			for j in 6:
				malha.caixa(Vector3(-0.9 + j * 0.36, 0.55, 0), Vector3(0.04, 1.1, 0.04), Color(0.42, 0.44, 0.48), Vector3(torto, 0, 0))
		"cano":
			malha.material = MAT_FERRUGEM
			malha.viga(Vector3(-0.95, 0.3, 0), Vector3(0.95, 0.3, 0), Vector2(0.42, 0.42), COR_FERRUGEM.lightened(0.15))
			malha.caixa(Vector3(0.95, 0.3, 0), Vector3(0.12, 0.6, 0.6), COR_FERRUGEM)
		"cone":
			malha.base = antigo
			malha.material = MAT_LISO
			cone(p)
			ocupa = 1.4
		"vazio":
			pass
	malha.material = anterior
	malha.base = antigo
	return ocupa


# --- Peças que mais de um lugar usa ------------------------------------------------------------------
## Trechos de rua pintados no chão (faixa tracejada).
func rua(de: Vector2, ate: Vector2, cor := Color(0.85, 0.8, 0.55)) -> void:
	var n := int(de.distance_to(ate) / 1.8)
	for i in n:
		if i % 2 == 0:
			var a := de.lerp(ate, float(i) / n)
			var b := de.lerp(ate, float(i + 1) / n)
			malha.material = MAT_LISO
			faixa(Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), 0.16, cor)


## Rampa baixa e larga de tábua, para lançar o ollie.
func rampinha(p: Vector3, giro: float, largura := 2.4, comprimento := 2.6, h := 0.8) -> void:
	rampa(p, giro, largura, comprimento, h, Color(0.55, 0.4, 0.25), Color(0.68, 0.52, 0.34))


## Casinha torta de bairro: paredes, telhado de zinco de duas águas, porta e janelas.
func casinha(centro: Vector3, giro: float, tamanho: Vector3, cor: Color, cor_do_telhado: Color, acesa := true) -> void:
	bloco(centro + Vector3(0, tamanho.y * 0.5, 0), tamanho, cor, giro, cor, true, MAT_REBOCO)
	var antigo := malha.base
	malha.base = _transformacao(centro, giro)
	var anterior := _mat(MAT_ONDULADO)
	var h := tamanho.y
	var perfil := PackedVector2Array([Vector2(-tamanho.z * 0.62, h), Vector2(tamanho.z * 0.62, h), Vector2(0, h + tamanho.z * 0.42)])
	malha.prisma(perfil, tamanho.x * 1.14, cor.darkened(0.2), Transform3D.IDENTITY, cor_do_telhado)
	malha.material = MAT_MADEIRA
	malha.caixa(Vector3(-tamanho.x * 0.22, 0.85, tamanho.z * 0.5 + 0.03), Vector3(0.85, 1.7, 0.08), Color(0.4, 0.26, 0.18))
	malha.material = MAT_LISO
	malha.caixa(Vector3(tamanho.x * 0.22, 1.35, tamanho.z * 0.5 + 0.02), Vector3(1.05, 0.95, 0.06), Color(0.85, 0.82, 0.75))
	malha.material = anterior
	malha.base = antigo
	var t := _transformacao(centro, giro)
	if acesa:
		_malha_brilho(Color(1.0, 0.74, 0.35), 1.6).caixa(t * Vector3(tamanho.x * 0.22, 1.35, tamanho.z * 0.5 + 0.06), Vector3(0.85, 0.75, 0.04), Color.WHITE, Vector3(0, giro, 0))
	else:
		malha.caixa(t * Vector3(tamanho.x * 0.22, 1.35, tamanho.z * 0.5 + 0.06), Vector3(0.85, 0.75, 0.04), Color(0.08, 0.08, 0.1), Vector3(0, giro, 0))


## Letreiro solto (Label3D) preso à ilha.
func letra(texto: String, p: Vector3, giro: float, tamanho: float, cor: Color, fonte: Font = null, contorno_da_letra := 0) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = fonte if fonte else TemaDaInterface.fonte_pixo()
	r.font_size = 96
	r.pixel_size = tamanho / 96.0
	r.modulate = cor
	r.outline_size = contorno_da_letra
	r.outline_modulate = Constantes.COR_PRETO
	r.double_sided = false
	r.rotation = Vector3(0, deg_to_rad(giro), 0)
	r.position = p
	add_child(r)
	return r


## Os quatro cantos do letreiro da porta, em coordenadas da ilha.
func cantos_do_letreiro() -> PackedVector3Array:
	var p := PackedVector3Array()
	if letreiro == null:
		return p
	var meio := letreiro.font.get_string_size(letreiro.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letreiro.font_size) * letreiro.pixel_size * 0.5
	meio.y *= 0.8  # a altura da linha tem folga em cima e embaixo da letra
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		p.append(letreiro.transform * Vector3(meio.x * canto.x, meio.y * canto.y, 0))
	return p


## Varal de lampadazinhas entre dois pontos, com barriga.
func varal_de_luz(a: Vector3, b: Vector3, cores: Array, passo := 1.1, barriga := 0.9) -> void:
	var n := maxi(2, int(a.distance_to(b) / passo))
	var antes := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var p := a.lerp(b, t) - Vector3(0, sin(t * PI) * barriga, 0)
		malha.viga(antes, p, Vector2(0.03, 0.03), Color(0.08, 0.08, 0.08))
		if i < n:
			_malha_brilho(cores[i % cores.size()], 2.6).caixa(p - Vector3(0, 0.1, 0), Vector3(0.16, 0.2, 0.16), Color.WHITE)
		antes = p


func fumaca(p: Vector3, cor: Color, tamanho := 1.0, quantidade := 14, subida := 1.6) -> CPUParticles3D:
	var f := CPUParticles3D.new()
	f.amount = quantidade
	f.lifetime = 4.0
	f.preprocess = 4.0
	f.local_coords = true  # a ilha é montada na origem e só depois vai para o lugar
	f.direction = Vector3.UP
	f.spread = 10.0
	f.gravity = Vector3(0.25, 0.1, 0)
	f.initial_velocity_min = subida * 0.7
	f.initial_velocity_max = subida
	f.scale_amount_min = 0.7
	f.scale_amount_max = 1.5
	var curva := Curve.new()
	curva.add_point(Vector2(0, 0.35))
	curva.add_point(Vector2(1, 1.0))
	f.scale_amount_curve = curva
	var rampa_cor := Gradient.new()
	rampa_cor.set_color(0, Color(cor, 0.3))
	rampa_cor.set_color(1, Color(cor, 0.0))
	f.color_ramp = rampa_cor
	f.mesh = Materiais.malha_particula(tamanho, false)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.position = p
	add_child(f)
	return f


# --- Acesa e apagada ---------------------------------------------------------------------------------
## Apagada = cinza, sem lâmpada, fogo nem fumaça (ilha a que ainda não se chega).
func acender(acesa: bool) -> void:
	_acesa = acesa
	for no in find_children("*", "GeometryInstance3D", true, false):
		var g := no as GeometryInstance3D
		if g is Label3D:
			(g as Label3D).modulate = _cor_do_letreiro(g, acesa)
		elif g is CPUParticles3D:
			g.visible = acesa
		elif g is MeshInstance3D and (g as MeshInstance3D).mesh and (g as MeshInstance3D).mesh.get_surface_count() > 0 \
				and (g as MeshInstance3D).mesh.surface_get_material(0) is StandardMaterial3D:
			g.visible = acesa
		else:
			g.set_instance_shader_parameter("sem_cor", 0.0 if acesa else 1.0)
			g.set_instance_shader_parameter("tinta", Color.WHITE if acesa else CINZA)
	for par: Array in _pedido_da_luz:
		(par[0] as OmniLight3D).light_energy = par[1] if acesa else 0.0


func esta_acesa() -> bool:
	return _acesa


func _cor_do_letreiro(r: Label3D, acesa: bool) -> Color:
	if not r.has_meta("cor"):
		r.set_meta("cor", r.modulate)
	var cor: Color = r.get_meta("cor")
	var v := cor.get_luminance() * 0.35
	return cor if acesa else Color(v, v, v * 1.08)


## A entrada acende quando o skatista chega perto.
func acender_entrada(quanto: float) -> void:
	_luz_da_entrada.light_energy = 3.2 * quanto


## Ponto local → ponto no mapa.
func no_mapa(p: Vector3) -> Vector3:
	return p + position
