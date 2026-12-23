class_name OcupacaoDoLugar
extends RefCounted
## Grade de 1 m do chão da fase (y perto de 0): onde há piso, o que já está ocupado (colisões,
## trilhos, entradas e saídas de rampa, pontos do mundo) e a distância até a manobra mais próxima.
## O recheio usa para pôr coisas novas sem entupir as rotas nem criar canto que prende.

const PISO := 1
const OCUPADO := 2

var origem := Vector2i.ZERO
var largura := 0
var fundura := 0
var casas := PackedByteArray()
var distancia := PackedFloat32Array()


func _init(pista: ConstrutorDeCenario) -> void:
	origem = Vector2i(floori(pista.limites.position.x), floori(pista.limites.position.y))
	largura = ceili(pista.limites.size.x)
	fundura = ceili(pista.limites.size.y)
	casas.resize(largura * fundura)
	distancia.resize(largura * fundura)
	distancia.fill(INF)
	var solidos: Array = []
	for forma: CollisionShape3D in pista.corpo.get_children():
		if forma.shape is BoxShape3D:
			var t := (forma.shape as BoxShape3D).size
			var topo := forma.position.y + t.y * 0.5
			var pe := forma.position.y - t.y * 0.5
			var caixa := [forma.position, Vector2(t.x, t.z) * 0.5, forma.rotation.y]
			if topo > -0.15 and topo < 0.12:
				_pintar(caixa[0], caixa[1], caixa[2], PISO)
			elif topo >= 0.12 and pe < 2.6:
				solidos.append(caixa)
		else:
			var area := _area_de(forma)
			if area[1] > 0.15 and area[2] < 2.6:
				solidos.append(area[0])
	for s: Array in solidos:
		_pintar(s[0], (s[1] as Vector2) + Vector2(0.4, 0.4), s[2], OCUPADO)
	for m: Array in pista.manobraveis:
		if m[0] != "bowl" and absf((m[1] as Vector3).y) < 0.5:
			_reservar_rampa(m)
	for no: Trilho in pista.find_children("*", "Trilho", true, false):
		no.atualizar()
		_reservar_trilho(no)
	for no in pista.find_children("*", "PontoDoMundo", true, false):
		var p: Vector3 = no.global_position
		if absf(p.y) < 1.0 and not no is Gap:
			var folga := 3.4 if no is Esconderijo or no is Sobrevivente else 1.8
			if no is Destrutivel and (no as Destrutivel).tipo == Destrutivel.Tipo.VITRINE:
				ocupar(p, Vector2(4.2, 1.6), (no as Node3D).rotation.y)
			else:
				ocupar(p, Vector2(folga, folga), 0.0)
	for no in pista.find_children("*", "Interativo", true, false):
		ocupar((no as Node3D).global_position, Vector2(1.8, 1.8), 0.0)
	for no in pista.find_children("*", "ZonaDePerigo", true, false):
		var z := no as ZonaDePerigo
		ocupar(z.global_position, Vector2.ONE * (z.raio + 0.8), 0.0)
	ocupar(pista.ponto_inicial, Vector2(5, 5), 0.0)
	if absf(pista.ponto_arena.y) < 1.0:
		ocupar(pista.ponto_arena, Vector2(7, 7), 0.0)


## [[centro, meia, 0], topo, pé] do retângulo que envolve uma forma convexa.
func _area_de(forma: CollisionShape3D) -> Array:
	var minimo := Vector3.INF
	var maximo := -Vector3.INF
	for p in (forma.shape as ConvexPolygonShape3D).points:
		var q := forma.transform * p
		minimo = minimo.min(q)
		maximo = maximo.max(q)
	return [[(minimo + maximo) * 0.5, Vector2(maximo.x - minimo.x, maximo.z - minimo.z) * 0.5, 0.0], maximo.y, minimo.y]


## A caixa (AABB) no mundo de uma forma convexa.
static func caixa_convexa(forma: CollisionShape3D) -> AABB:
	var pontos := (forma.shape as ConvexPolygonShape3D).points
	var caixa := AABB(forma.transform * pontos[0], Vector3.ZERO)
	for p in pontos:
		caixa = caixa.expand(forma.transform * p)
	return caixa


## Corrida de entrada e pouso livres.
func _reservar_rampa(m: Array) -> void:
	var giro := deg_to_rad(m[2])
	var frente := Vector3(sin(giro), 0, cos(giro))
	var comprimento: float = m[3]
	if m[0] == "quarter":
		ocupar((m[1] as Vector3) - frente * 3.0, Vector2(2.0, 3.0), giro)
		return
	ocupar((m[1] as Vector3) - frente * 2.5, Vector2(1.6, 2.5), giro)
	ocupar((m[1] as Vector3) + frente * (comprimento + 3.0), Vector2(1.6, 3.0), giro)


func _reservar_trilho(t: Trilho) -> void:
	var partes := maxi(1, int(t.comprimento() / 4.0))
	for i in partes:
		var a := t.ponto_em(float(i) / partes)
		var b := t.ponto_em(float(i + 1) / partes)
		if minf(a.y, b.y) > 2.2 or maxf(a.y, b.y) < -0.5:
			continue
		var d := b - a
		ocupar((a + b) * 0.5, Vector2(0.9, Vector2(d.x, d.z).length() * 0.5 + (2.0 if partes == 1 or i == 0 or i == partes - 1 else 0.0)), atan2(d.x, d.z))


func ocupar(centro: Vector3, meia: Vector2, giro: float) -> void:
	_pintar(centro, meia, giro, OCUPADO)


func _pintar(centro: Vector3, meia: Vector2, giro: float, marca: int) -> void:
	var c := absf(cos(giro))
	var s := absf(sin(giro))
	var alcance := Vector2(meia.x * c + meia.y * s, meia.x * s + meia.y * c)
	var x0 := maxi(floori(centro.x - alcance.x) - origem.x, 0)
	var x1 := mini(floori(centro.x + alcance.x) - origem.x, largura - 1)
	var z0 := maxi(floori(centro.z - alcance.y) - origem.y, 0)
	var z1 := mini(floori(centro.z + alcance.y) - origem.y, fundura - 1)
	var reto := c < 0.01 or s < 0.01
	# Piso só conta quando cobre o meio da casa; sólido, quando encosta nela.
	var folga := 0.0 if marca == PISO else 0.5
	for z in range(z0, z1 + 1):
		for x in range(x0, x1 + 1):
			if not reto or marca == PISO:
				var d := Vector2(x + origem.x + 0.5 - centro.x, z + origem.y + 0.5 - centro.z).rotated(giro)
				if absf(d.x) > meia.x + folga or absf(d.y) > meia.y + folga:
					continue
			casas[z * largura + x] |= marca


func indice(p: Vector3) -> int:
	var x := floori(p.x) - origem.x
	var z := floori(p.z) - origem.y
	return z * largura + x if x >= 0 and z >= 0 and x < largura and z < fundura else -1


func casa_livre(p: Vector3) -> bool:
	var i := indice(p)
	return i >= 0 and casas[i] == PISO


## O retângulo (meia largura em X local, meio comprimento em Z local) está todo em piso livre?
func livre(centro: Vector3, meia: Vector2, giro: float) -> bool:
	var nx := maxi(1, ceili(meia.x * 2.0))
	var nz := maxi(1, ceili(meia.y * 2.0))
	var c := cos(giro)
	var s := sin(giro)
	for iz in nz + 1:
		var z := -meia.y + 2.0 * meia.y * iz / nz
		for ix in nx + 1:
			var x := -meia.x + 2.0 * meia.x * ix / nx
			if not casa_livre(Vector3(centro.x + x * c + z * s, 0, centro.z - x * s + z * c)):
				return false
	return true


## Perto (até `raio` casas) de uma parede ou outra coisa sólida: bom para encostar enfeite.
func encostado(p: Vector3, raio := 2) -> bool:
	for d: Vector3 in [Vector3(raio, 0, 0), Vector3(-raio, 0, 0), Vector3(0, 0, raio), Vector3(0, 0, -raio)]:
		var i := indice(p + d)
		if i < 0 or casas[i] != PISO:
			return true
	return false


## Espalha a distância a partir de `pontos` (só diminui; pode ser chamado de novo a cada peça nova).
func aproximar(pontos: PackedVector3Array) -> void:
	var fila := PackedInt32Array()
	for p in pontos:
		for dz in range(-2, 3):
			for dx in range(-2, 3):
				var i := indice(p + Vector3(dx, 0, dz))
				var d := Vector2(dx, dz).length()
				if i >= 0 and casas[i] & PISO and d < distancia[i]:
					distancia[i] = d
					fila.append(i)
	var lido := 0
	while lido < fila.size():
		var i := fila[lido]
		lido += 1
		var x := i % largura
		var z := i / largura
		for v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
			var nx := x + v.x
			var nz := z + v.y
			if nx < 0 or nz < 0 or nx >= largura or nz >= fundura:
				continue
			var j := nz * largura + nx
			if casas[j] & PISO == 0:
				continue
			var d := distancia[i] + (1.4142 if v.x != 0 and v.y != 0 else 1.0)
			if d < distancia[j] - 0.01:
				distancia[j] = d
				fila.append(j)


func ponto(i: int) -> Vector3:
	return Vector3(i % largura + origem.x + 0.5, 0, i / largura + origem.y + 0.5)
