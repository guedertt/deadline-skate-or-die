class_name MapaDeVazios
extends RefCounted
## Régua do vazio: a partir da navegação já assada, divide a pista em células de 5 m e mede quanto
## tempo de skate (9 m/s) separa cada uma da coisa mais próxima para manobrar: trilho, rampa, quarter,
## bowl, lançador, gap ou algo que quebra. Usada pelos testes e por ferramentas/qa/mapa_de_vazios.gd.

const CELULA := 5
const RAPIDEZ := 9.0
## Acima disto a célula é um vazio.
const LIMITE := 3.0
## A manobra tem de estar a até isto do chão alcançável.
const FOLGA := 3

var origem := Vector2i.ZERO
var largura := 0
var fundura := 0
## 1 por metro quadrado alcançável a partir do ponto inicial.
var chao := PackedByteArray()
var distancia := PackedFloat32Array()
var elementos: Array = []
## Célula de 5 m → segundos até a coisa mais próxima.
var tempos: Dictionary = {}


static func medir(pista: ConstrutorDeCenario) -> MapaDeVazios:
	var mapa := MapaDeVazios.new()
	mapa._marcar_chao(pista)
	mapa.elementos = mapa.achar_elementos(pista)
	mapa._espalhar()
	mapa._resumir()
	return mapa


## [tipo, pontos no mundo] de tudo que dá para manobrar.
func achar_elementos(pista: ConstrutorDeCenario) -> Array:
	var lista: Array = []
	for m: Array in pista.manobraveis:
		lista.append([m[0], PackedVector3Array([m[1]])])
	for no: Trilho in pista.find_children("*", "Trilho", true, false):
		var pontos := PackedVector3Array()
		var partes := maxi(1, int(no.comprimento() / 2.0))
		for i in partes + 1:
			pontos.append(no.ponto_em(float(i) / partes))
		lista.append(["trilho", pontos])
	for no in pista.find_children("*", "PontoDoMundo", true, false):
		var p: Vector3 = no.global_position
		if no is Lancador:
			lista.append(["lancador", PackedVector3Array([p])])
		elif no is Destrutivel:
			lista.append(["quebra", PackedVector3Array([p])])
		elif no is Gap:
			var g := no as Gap
			lista.append(["gap", PackedVector3Array([g.to_global(Vector3(0, 0, g.tamanho.z * 0.5)), g.to_global(Vector3(0, 0, -g.tamanho.z * 0.5))])])
	for p: Vector3 in pista.pontos_que_quebram():
		lista.append(["quebra", PackedVector3Array([p])])
	return lista


func celulas() -> int:
	return tempos.size()


func vazias(limite := LIMITE) -> int:
	var soma := 0
	for t: float in tempos.values():
		if t > limite:
			soma += 1
	return soma


func fracao_vazia(limite := LIMITE) -> float:
	return float(vazias(limite)) / maxi(celulas(), 1)


func tempo_medio() -> float:
	var soma := 0.0
	for t: float in tempos.values():
		soma += t
	return soma / maxi(celulas(), 1)


func alcancavel(p: Vector3) -> bool:
	var i := _indice(floori(p.x) - origem.x, floori(p.z) - origem.y)
	return i >= 0 and chao[i] == 1


func _indice(x: int, z: int) -> int:
	return z * largura + x if x >= 0 and z >= 0 and x < largura and z < fundura else -1


## Só os polígonos ligados ao ponto inicial contam: telhado sem acesso não é lugar vazio.
func _marcar_chao(pista: ConstrutorDeCenario) -> void:
	var nav := pista.regiao.navigation_mesh
	var vertices := nav.get_vertices()
	origem = Vector2i(floori(pista.limites.position.x), floori(pista.limites.position.y))
	largura = ceili(pista.limites.size.x)
	fundura = ceili(pista.limites.size.y)
	chao.resize(largura * fundura)
	distancia.resize(largura * fundura)
	for poligono in poligonos_ligados(nav, pista.ponto_inicial):
		var p := nav.get_polygon(poligono)
		for k in range(1, p.size() - 1):
			_pintar(vertices[p[0]], vertices[p[k]], vertices[p[k + 1]])


static func poligonos_ligados(nav: NavigationMesh, de: Vector3) -> PackedInt32Array:
	var vertices := nav.get_vertices()
	var arestas := {}
	var primeiro := 0
	var menor := INF
	for i in nav.get_polygon_count():
		var p := nav.get_polygon(i)
		var centro := Vector3.ZERO
		for k in p.size():
			centro += vertices[p[k]] / p.size()
			var a := vertices[p[k]].snappedf(0.05)
			var b := vertices[p[(k + 1) % p.size()]].snappedf(0.05)
			var chave := [a, b] if a < b else [b, a]
			if arestas.has(chave):
				arestas[chave].append(i)
			else:
				arestas[chave] = [i]
			if vertices[p[k]].distance_to(de) < menor:
				menor = vertices[p[k]].distance_to(de)
				primeiro = i
	var vistos := {primeiro: true}
	var fila := PackedInt32Array([primeiro])
	var lido := 0
	while lido < fila.size():
		var p := nav.get_polygon(fila[lido])
		lido += 1
		for k in p.size():
			var a := vertices[p[k]].snappedf(0.05)
			var b := vertices[p[(k + 1) % p.size()]].snappedf(0.05)
			for vizinho: int in arestas[[a, b] if a < b else [b, a]]:
				if not vistos.has(vizinho):
					vistos[vizinho] = true
					fila.append(vizinho)
	return fila


func _pintar(a: Vector3, b: Vector3, c: Vector3) -> void:
	var pa := Vector2(a.x, a.z)
	var pb := Vector2(b.x, b.z)
	var pc := Vector2(c.x, c.z)
	var x0 := maxi(floori(minf(pa.x, minf(pb.x, pc.x))) - origem.x, 0)
	var x1 := mini(floori(maxf(pa.x, maxf(pb.x, pc.x))) - origem.x, largura - 1)
	var z0 := maxi(floori(minf(pa.y, minf(pb.y, pc.y))) - origem.y, 0)
	var z1 := mini(floori(maxf(pa.y, maxf(pb.y, pc.y))) - origem.y, fundura - 1)
	for z in range(z0, z1 + 1):
		for x in range(x0, x1 + 1):
			if chao[z * largura + x] == 0 and Geometry2D.point_is_inside_triangle(Vector2(x + origem.x + 0.5, z + origem.y + 0.5), pa, pb, pc):
				chao[z * largura + x] = 1


func _espalhar() -> void:
	distancia.fill(INF)
	var baldes: Array = []
	for e: Array in elementos:
		for p: Vector3 in e[1]:
			var x := floori(p.x) - origem.x
			var z := floori(p.z) - origem.y
			for dz in range(-FOLGA, FOLGA + 1):
				for dx in range(-FOLGA, FOLGA + 1):
					var i := _indice(x + dx, z + dz)
					if i >= 0 and chao[i] == 1:
						var d := Vector2(dx, dz).length()
						if d < distancia[i]:
							distancia[i] = d
							_por_no_balde(baldes, d, i)
	var b := 0
	while b < baldes.size():
		for item: Array in baldes[b]:
			var i: int = item[1]
			if item[0] > distancia[i] + 0.001:
				continue
			var x := i % largura
			var z := i / largura
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					var v := _indice(x + dx, z + dz)
					if v < 0 or v == i or chao[v] == 0:
						continue
					var d: float = distancia[i] + (1.4142 if dx != 0 and dz != 0 else 1.0)
					if d < distancia[v] - 0.001:
						distancia[v] = d
						_por_no_balde(baldes, d, v)
		b += 1


## Baldes de meio metro: a fila de prioridade mais barata que serve aqui.
func _por_no_balde(baldes: Array, d: float, i: int) -> void:
	var b := int(d * 2.0)
	while baldes.size() <= b:
		baldes.append([])
	baldes[b].append([d, i])


func _resumir() -> void:
	for cz in ceili(float(fundura) / CELULA):
		for cx in ceili(float(largura) / CELULA):
			var livres := 0
			var soma := 0.0
			for z in CELULA:
				for x in CELULA:
					var i := _indice(cx * CELULA + x, cz * CELULA + z)
					if i >= 0 and chao[i] == 1:
						livres += 1
						soma += minf(distancia[i], 900.0)
			if livres >= CELULA * CELULA * 0.4:
				tempos[Vector2i(cx, cz)] = soma / livres / RAPIDEZ


# --- Desenho ----------------------------------------------------------------------------------------
const COR_DO_TIPO := {"trilho": Color(1, 1, 1), "rampa": Color(1.0, 0.6, 0.15), "quarter": Color(1.0, 0.6, 0.15), "bowl": Color(0.3, 0.7, 1.0),
	"lancador": Color(0.2, 1.0, 1.0), "gap": Color(1.0, 0.3, 1.0), "quebra": Color(1.0, 0.25, 0.2)}


## Vista de cima: relevo em cinza, células tingidas pelo tempo (verde → vermelho) e as manobras.
func desenhar(pista: ConstrutorDeCenario, escala := 5) -> Image:
	var imagem := Image.create(largura * escala, fundura * escala, false, Image.FORMAT_RGB8)
	var espaco := pista.get_world_3d().direct_space_state
	for z in fundura * 2:
		for x in largura * 2:
			var p := Vector3(origem.x + x * 0.5 + 0.25, 60.0, origem.y + z * 0.5 + 0.25)
			var raio := PhysicsRayQueryParameters3D.create(p, p - Vector3(0, 90, 0), Constantes.CAMADA_MUNDO)
			var toque := espaco.intersect_ray(raio)
			var tom := 0.05
			if not toque.is_empty():
				var alto: float = toque["position"].y
				tom = clampf(0.3 + alto * 0.045, 0.12, 0.85) * (0.65 + 0.35 * (toque["normal"] as Vector3).dot(Vector3(0.4, 0.85, 0.3).normalized()))
			var cor := Color(tom, tom, tom)
			var celula := Vector2i(x / (CELULA * 2), z / (CELULA * 2))
			if tempos.has(celula):
				var t: float = tempos[celula]
				var tinta := Color(0.15, 0.8, 0.25)
				if t > LIMITE:
					tinta = Color(1.0, 0.05, 0.05)
				elif t > 2.0:
					tinta = Color(1.0, 0.45, 0.05)
				elif t > 1.0:
					tinta = Color(0.95, 0.85, 0.1)
				cor = cor.lerp(tinta, 0.38 if t <= LIMITE else 0.65)
			imagem.fill_rect(Rect2i(x * escala / 2, z * escala / 2, escala / 2 + 1, escala / 2 + 1), cor)
	for e: Array in elementos:
		var pontos: PackedVector3Array = e[1]
		for i in pontos.size():
			var p := Vector2(pontos[i].x - origem.x, pontos[i].z - origem.y) * escala
			if e[0] == "trilho":
				if i > 0:
					var q := Vector2(pontos[i - 1].x - origem.x, pontos[i - 1].z - origem.y) * escala
					for k in 12:
						imagem.fill_rect(Rect2i(Vector2i(p.lerp(q, k / 12.0)), Vector2i(2, 2)), COR_DO_TIPO["trilho"])
			else:
				imagem.fill_rect(Rect2i(Vector2i(p) - Vector2i(4, 4), Vector2i(8, 8)), Color.BLACK)
				imagem.fill_rect(Rect2i(Vector2i(p) - Vector2i(3, 3), Vector2i(6, 6)), COR_DO_TIPO[e[0]])
	return imagem
