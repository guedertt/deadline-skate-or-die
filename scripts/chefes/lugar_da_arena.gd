class_name LugarDaArena
extends RefCounted
## Escolhe onde a arena do chefe sobe: centro e raio perto do ideal, com corrimãos inteiros do lado de dentro e a
## cerca longe de trilho, rampa, bowl e prédio. Sem lugar perfeito, fica o melhor.
##
## Duas peneiras, para caber em poucos milissegundos: a primeira só faz conta com os trilhos; a segunda usa a física
## em volta dos melhores candidatos.

const RAIOS := [18.0, 20.0, 22.0, 24.0, 27.0, 30.0]
const VOLTAS := [0.0, 4.0, 8.0, 12.0, 16.0]
const FOLGA_DO_JOGADOR := 4.0
const FOLGA_DO_CHEFE := 2.5
const PONTOS_DA_CERCA := 28
const FINALISTAS := 7
## Quanto um trilho pode chegar perto da cerca e ainda contar como inteiro lá dentro.
const FOLGA_DO_TRILHO := 1.4

var centro := Vector3.ZERO
var raio := 22.0
var nota := -INF
var inteiros := 0
var cortados := 0
## Pontos da cerca que caem em rampa, parede ou buraco.
var ruins := 0
## Metros de arena que sobram para fora do mapa.
var para_fora := 0.0
var tempo_ms := 0.0


static func procurar(mundo: World3D, trilhos: Array, jogador: Vector3, chefe: Vector3, raio_do_chefe: float,
		limites_da_fase := Rect2()) -> LugarDaArena:
	var inicio := Time.get_ticks_usec()
	var meio := Vector3((jogador.x + chefe.x) * 0.5, minf(jogador.y, chefe.y), (jogador.z + chefe.z) * 0.5)
	var plano := Vector2(meio.x, meio.z)
	var dj := Vector2(jogador.x, jogador.z)
	var dc := Vector2(chefe.x, chefe.z)
	# Trilhos por perto, como listas de pontos no plano.
	var linhas: Array[PackedVector2Array] = []
	for no: Variant in trilhos:
		var t := no as Trilho
		if t == null or t.comprimento() < 1.5:
			continue
		var linha := PackedVector2Array()
		var passos := 1 if not t is TrilhoCurvo else clampi(int(t.comprimento() / 3.0), 2, 24)
		var perto := false
		for i in passos + 1:
			var p := t.ponto_em(float(i) / passos)
			linha.append(Vector2(p.x, p.z))
			perto = perto or (i > 0 and Geometry2D.get_closest_point_to_segment(plano, linha[i - 1], linha[i]).distance_squared_to(plano) < 44.0 * 44.0)
		if perto:
			linhas.append(linha)
	var candidatos: Array[LugarDaArena] = []
	for volta: float in VOLTAS:
		for k in (1 if volta == 0.0 else 8):
			var c := plano + Vector2.from_angle(TAU * (k + 0.5 * fmod(volta / 4.0, 2.0)) / 8.0) * volta
			var preciso := maxf(c.distance_to(dj) + FOLGA_DO_JOGADOR, c.distance_to(dc) + FOLGA_DO_CHEFE + raio_do_chefe)
			if preciso > RAIOS[-1] and volta > 0.0:
				continue
			var limites := PackedVector2Array()
			for linha in linhas:
				var menor := INF
				var maior := c.distance_squared_to(linha[0])
				for i in range(1, linha.size()):
					maior = maxf(maior, c.distance_squared_to(linha[i]))
					menor = minf(menor, Geometry2D.get_closest_point_to_segment(c, linha[i - 1], linha[i]).distance_squared_to(c))
				limites.append(Vector2(sqrt(menor), sqrt(maior)))
			for r: float in RAIOS:
				if r < preciso and not (volta == 0.0 and r == RAIOS[-1]):
					continue
				var l := LugarDaArena.new()
				l.centro = Vector3(c.x, meio.y, c.y)
				l.raio = r
				for d in limites:
					if d.y < r - FOLGA_DO_TRILHO:
						l.inteiros += 1
					elif d.x < r + 0.8:
						l.cortados += 1
				l.nota = 7.0 * mini(l.inteiros, 2) + 0.8 * clampi(l.inteiros - 2, 0, 5) - 3.0 * l.cortados - 0.14 * volta - 0.1 * absf(r - 22.0)
				if limites_da_fase.has_area():
					l.para_fora = maxf(limites_da_fase.position.x - (c.x - r), 0.0) + maxf(c.x + r - limites_da_fase.end.x, 0.0) \
						+ maxf(limites_da_fase.position.y - (c.y - r), 0.0) + maxf(c.y + r - limites_da_fase.end.y, 0.0)
					l.nota -= 1.7 * l.para_fora
				candidatos.append(l)
	candidatos.sort_custom(func(a: LugarDaArena, b: LugarDaArena) -> bool: return a.nota > b.nota)
	var melhor: LugarDaArena = null
	var espaco := mundo.direct_space_state
	for i in mini(candidatos.size(), FINALISTAS):
		var l := candidatos[i]
		if melhor and l.nota <= melhor.nota:
			break
		l._conferir_cerca(espaco)
		l._conferir_caminho(mundo.navigation_map, jogador, chefe)
		if melhor == null or l.nota > melhor.nota:
			melhor = l
	melhor.tempo_ms = (Time.get_ticks_usec() - inicio) / 1000.0
	return melhor


func _conferir_cerca(espaco: PhysicsDirectSpaceState3D) -> void:
	var raio_do_chao := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, Constantes.CAMADA_MUNDO)
	for i in PONTOS_DA_CERCA:
		var a := TAU * i / PONTOS_DA_CERCA
		var p := centro + Vector3(cos(a), 0, sin(a)) * raio
		raio_do_chao.from = p + Vector3(0, 2.4, 0)
		raio_do_chao.to = p - Vector3(0, 3.0, 0)
		var bateu := espaco.intersect_ray(raio_do_chao)
		if bateu.is_empty() or absf(float(bateu["position"].y) - centro.y) > 0.45 or float(bateu["normal"].y) < 0.97:
			ruins += 1
	nota -= 0.7 * ruins


## O caminho entre os dois não pode precisar sair do círculo.
func _conferir_caminho(mapa: RID, jogador: Vector3, chefe: Vector3) -> void:
	for p in NavigationServer3D.map_get_path(mapa, jogador, chefe, true):
		if Vector2(p.x - centro.x, p.z - centro.z).length() > raio - 0.8:
			nota -= 9.0
			return
