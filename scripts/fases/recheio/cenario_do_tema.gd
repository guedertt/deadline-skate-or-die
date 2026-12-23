class_name CenarioDoTema
extends RefCounted
## O que diz onde a gente está: orelhão, mesa de bar e carro velho no bairro; moto e caixa de pizza na pizzaria;
## guarda-sol no parque. O RecheioDaFase garante que não falta manobra; aqui se garante que não falta LUGAR:
## nenhum pedaço de chão fica a mais de 8 m de um objeto do tema (régua em testes/vazio_de_cenario.gd).
## Cada tipo é uma malha só, repetida por MultiMesh. Só nasce em chão livre: nunca em cima de peça de skate,
## entrada de rampa, linha de combo ou porta (quem sabe disso é a OcupacaoDoLugar).

## Tamanho da casa da grade e distância a que se quer um objeto (a régua cobra 8 m).
const CASA := 6.0
const ALVO := 6.2
const LIMITE := 290
const NA_PAREDE := 18

var recheio: RecheioDaFase
## [{nome, malhas, solido, folga, encostado, brilho, grande}]
var tipos: Array[Dictionary] = []
var de_parede: Array[Dictionary] = []
## [nome, posição, é peça nova da 6.2?]
var objetos: Array = []
## Pé de cada objeto de parede: ali não vai pixo (eles não têm colisão).
var pendurados: Array[Vector3] = []
var _lugares: Dictionary = {}


func _init(dono: RecheioDaFase) -> void:
	recheio = dono


## `opcoes`: solido (Vector3), folga (m livres em volta), encostado (prefere parede), brilho ([[centro, tamanho,
## cor]]), grande (faz sombra), area (Rect2: só nasce ali dentro).
func tipo(nome: String, lista: Array, cores: Array = [Color.WHITE], opcoes := {}) -> void:
	tipos.append(_novo(nome, lista, cores, opcoes))


## Objeto de parede: desenhado com as costas em z = 0 e pelo menos 12 cm de fundo.
func na_parede(nome: String, lista: Array, cores: Array = [Color.WHITE], opcoes := {}) -> void:
	de_parede.append(_novo(nome, lista, cores, opcoes))


func _novo(nome: String, lista: Array, cores: Array, opcoes: Dictionary) -> Dictionary:
	var malhas: Array[Mesh] = []
	for v in cores.size():
		var m := MalhaLowPoly.new()
		RecheioDaFase.partes(lista, cores).call(m, v)
		malhas.append(m.construir(Materiais.cenario()))
	return {"nome": nome, "malhas": malhas, "solido": opcoes.get("solido", Vector3.ZERO), "folga": opcoes.get("folga", 1.0),
		"encostado": opcoes.get("encostado", false), "brilho": opcoes.get("brilho", []), "grande": opcoes.get("grande", true), "area": opcoes.get("area", Rect2())}


static func _na_area(t: Dictionary, p: Vector3) -> bool:
	var area: Rect2 = t["area"]
	return area.size == Vector2.ZERO or area.has_point(Vector2(p.x, p.z))


func anotar(nome: String, p: Vector3, novo := false) -> void:
	objetos.append([nome, p, novo])


## Põe um objeto de um tipo já declarado num ponto escolhido à mão.
func por(nome: String, p: Vector3, rot: float) -> void:
	for t in tipos + de_parede:
		if t["nome"] == nome:
			_por(t, p, rot)
			return
	push_error("Objeto do tema desconhecido: %s" % nome)


func _por(t: Dictionary, p: Vector3, rot: float) -> void:
	var chave: String = t["nome"]
	if not _lugares.has(chave):
		_lugares[chave] = []
	var onde := recheio.pista._transformacao(p, rot)
	_lugares[chave].append(onde)
	var solido: Vector3 = t["solido"]
	if solido != Vector3.ZERO:
		recheio.pista.colisao_caixa(p + Vector3(0, solido.y * 0.5, 0), solido, rot)
	for b: Array in t["brilho"]:
		var luzes := recheio.pista._malha_brilho(b[2], 2.4)
		var antigo := luzes.base
		luzes.base = onde
		luzes.caixa(b[0], b[1], Color.WHITE)
		luzes.base = antigo
	anotar(chave, p, true)


# --- Espalhar --------------------------------------------------------------------------------------------
func montar() -> void:
	for o: Array in recheio.pista.objetos_da_planta:
		anotar(o[0], o[1])
	_pendurar()
	_encher()
	_encher_alturas()
	for t in tipos + de_parede:
		_construir(t)


## Cobre primeiro os buracos: para cada casa longe de tudo, o objeto que couber mais perto do meio dela.
func _encher() -> void:
	if tipos.is_empty():
		return
	var oc := recheio.oc
	var rng := recheio.rng
	var casas: Array[Vector3] = []
	for z in range(0, oc.fundura, int(CASA)):
		for x in range(0, oc.largura, int(CASA)):
			casas.append(Vector3(oc.origem.x + x + CASA * 0.5, 0, oc.origem.y + z + CASA * 0.5))
	for i in range(casas.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var tmp := casas[i]
		casas[i] = casas[j]
		casas[j] = tmp
	var ordem := 0
	var postos := 0
	for raio: float in [3.0, 5.0, 7.0, 7.5]:
		for c in casas:
			if postos >= LIMITE:
				return
			if not _tem_chao(c) or _mais_perto(c) < ALVO:
				continue
			for tentativa in tipos.size() * 2:
				var t := tipos[(ordem + tentativa) % tipos.size()]
				if not _na_area(t, c) or _igual_perto(t["nome"], c, 13.0 if raio < 7.0 else (7.0 if raio < 7.5 else 4.0)):
					continue
				if _tentar(t, c, raio, 26 if raio < 7.0 else 60):
					ordem += tentativa + 1
					postos += 1
					break


func _tentar(t: Dictionary, c: Vector3, raio: float, tentativas: int) -> bool:
	var oc := recheio.oc
	var rng := recheio.rng
	# Coisa sólida pede um palmo a mais: não pode fechar um beco com o que já está de pé.
	var folga: float = t["folga"] + (0.0 if t["solido"] == Vector3.ZERO else 0.4)
	for k in tentativas:
		var p := c + Vector3(rng.randf_range(-raio, raio), 0, rng.randf_range(-raio, raio))
		if not _na_area(t, p) or not oc.livre(p, Vector2(folga, folga), 0.0):
			continue
		if t["solido"] != Vector3.ZERO and _aberturas(p, folga + 1.4) < 4:
			continue
		var rot := rng.randf() * 360.0
		if oc.encostado(p, ceili(folga) + 1):
			rot = recheio.de_costas(p) + rng.randf_range(-8, 8)
		elif t["encostado"] and k < tentativas / 2:
			continue
		_por(t, p, rot)
		oc.ocupar(p, Vector2(folga, folga) * 0.8, 0.0)
		return true
	return false


## Quantos dos 8 lados continuam abertos em volta do ponto (menos de 4 = canto ou corredor: ali não se põe sólido).
func _aberturas(p: Vector3, raio: float) -> int:
	var abertas := 0
	for k in 8:
		if recheio.oc.casa_livre(p + Vector3(sin(TAU * k / 8.0), 0, cos(TAU * k / 8.0)) * raio):
			abertas += 1
	return abertas


## Paredes de verdade (blocos altos da pista) com chão livre na frente.
func _pendurar() -> void:
	if de_parede.is_empty():
		return
	var oc := recheio.oc
	var rng := recheio.rng
	var usados: Array[Vector3] = []
	for c: Array in recheio.onde_ha_cartaz:
		usados.append(c[0])
	for r in recheio.pista.textos_na_parede():
		usados.append(r * Vector3(1, 0, 1))
	for m: Array in recheio.pista._muros:
		usados.append((m[0] as Vector3) * Vector3(1, 0, 1))
	var postos := 0
	for forma: CollisionShape3D in recheio.pista.corpo.get_children():
		var caixa := forma.shape as BoxShape3D
		if caixa == null or caixa.size.y < 2.8 or absf(forma.position.y - caixa.size.y * 0.5) > 0.3:
			continue
		for face in 4:
			var normal: Vector3 = forma.basis * ([Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT][face] as Vector3)
			var comprimento := caixa.size.x if face < 2 else caixa.size.z
			if comprimento < 3.0 or postos >= NA_PAREDE:
				continue
			var meia := (caixa.size.z if face < 2 else caixa.size.x) * 0.5
			var p := Vector3(forma.position.x, 0, forma.position.z) + normal * meia + normal.cross(Vector3.UP) * rng.randf_range(-0.5, 0.5) * (comprimento - 2.6)
			if oc.casa_livre(p + normal * 1.3) == false or usados.any(func(q: Vector3) -> bool: return q.distance_to(p) < 7.0):
				continue
			_por(de_parede[postos % de_parede.size()], p, rad_to_deg(atan2(normal.x, normal.z)))
			usados.append(p)
			pendurados.append(p)
			postos += 1


## Terraço, plataforma e telhado: a OcupacaoDoLugar só enxerga o chão em y = 0, então aqui se confere sólido a sólido.
func _encher_alturas() -> void:
	if tipos.is_empty():
		return
	var ordem := 0
	for piso: Array in recheio.pista.planta_chao + recheio.pista.pisos_altos:
		var area: Rect2 = piso[0]
		var y: float = piso[1]
		if absf(y) < 0.3 or y > 6.0 or area.size.x < 5.0 or area.size.y < 5.0:
			continue
		var nx := maxi(1, int(area.size.x / 5.0))
		var nz := maxi(1, int(area.size.y / 5.0))
		for ix in nx:
			for iz in nz:
				var p := Vector3(area.position.x + (ix + 0.5) * area.size.x / nx, y, area.position.y + (iz + 0.5) * area.size.y / nz)
				for tentativa in tipos.size():
					var t := tipos[(ordem + tentativa) % tipos.size()]
					if not _na_area(t, p) or _igual_perto(t["nome"], p, 13.0) or not livre_em(p, t["folga"]):
						continue
					_por(t, p, 90.0 * ((ix + iz) % 4))
					ordem += tentativa + 1
					break


## Nada sólido, trilho nem ponto do mundo em volta (na altura de `p`), e nenhum objeto do tema a menos de 7 m.
func livre_em(p: Vector3, raio: float) -> bool:
	if objetos.any(func(o: Array) -> bool: return absf(o[1].y - p.y) < 1.0 and (o[1] as Vector3).distance_to(p) < 7.0):
		return false
	var pista := recheio.pista
	var pisa := false
	for forma: CollisionShape3D in pista.corpo.get_children():
		var centro := forma.position
		var meia := Vector3.ONE
		var giro := forma.basis
		if forma.shape is BoxShape3D:
			meia = (forma.shape as BoxShape3D).size * 0.5
		else:
			var area := OcupacaoDoLugar.caixa_convexa(forma)
			centro = area.get_center()
			meia = area.size * 0.5
			giro = Basis.IDENTITY
		var local := giro.inverse() * (p - centro)
		if absf(local.x) < meia.x - 0.8 and absf(local.z) < meia.z - 0.8 and absf(p.y - centro.y - meia.y) < 0.12:
			pisa = true
			continue
		if absf(local.y + 1.2) < meia.y + 1.0 and absf(local.x) < meia.x + raio * 0.8 and absf(local.z) < meia.z + raio * 0.8:
			return false
	if not pisa:
		return false
	for t: Trilho in pista.find_children("*", "Trilho", true, false):
		for k in 17:
			var q := t.ponto_em(k / 16.0)
			if absf(q.y - p.y) < 2.0 and Vector2(q.x - p.x, q.z - p.z).length() < raio + 0.7:
				return false
	for no: Node3D in pista.find_children("*", "PontoDoMundo", true, false) + pista.find_children("*", "Interativo", true, false):
		if not no is Gap and absf(no.global_position.y - p.y) < 1.5 and no.global_position.distance_to(p) < raio + 1.6:
			return false
	return true


func _tem_chao(c: Vector3) -> bool:
	var quantas := 0
	for z in range(-3, 3):
		for x in range(-3, 3):
			var i := recheio.oc.indice(c + Vector3(x + 0.5, 0, z + 0.5))
			if i >= 0 and recheio.oc.casas[i] & OcupacaoDoLugar.PISO:
				quantas += 1
	return quantas >= 12


func _mais_perto(c: Vector3) -> float:
	var menor := INF
	for o: Array in objetos:
		menor = minf(menor, Vector2(o[1].x - c.x, o[1].z - c.z).length())
	return menor


func _igual_perto(nome: String, c: Vector3, raio: float) -> bool:
	return objetos.any(func(o: Array) -> bool: return o[0] == nome and Vector2(o[1].x - c.x, o[1].z - c.z).length() < raio)


func _construir(t: Dictionary) -> void:
	var lugares: Array = _lugares.get(t["nome"], [])
	var malhas: Array[Mesh] = t["malhas"]
	for v in malhas.size():
		var daqui: Array[Transform3D] = []
		for i in range(v, lugares.size(), malhas.size()):
			daqui.append(lugares[i])
		if daqui.is_empty():
			continue
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = malhas[v]
		multi.instance_count = daqui.size()
		for i in daqui.size():
			multi.set_instance_transform(i, daqui[i])
		var no := MultiMeshInstance3D.new()
		no.name = "Tema_%s_%d" % [String(t["nome"]).validate_node_name(), v]
		no.multimesh = multi
		# A régua das faces roda sem tela, onde o MultiMesh não devolve as posições.
		no.set_meta("primeiro", daqui[0])
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if t["grande"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		recheio.pista.add_child(no)
