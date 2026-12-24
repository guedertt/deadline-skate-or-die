class_name PixosDaFase
extends RefCounted
## Espalha a pichação que o construtor não pôs à mão: tag dos skatistas, turmas rivais, pixo de topo de prédio e
## as camadas (velho desbotado, atropelo, tinta cinza da prefeitura). Só pinta em parede sólida e inteira, com a
## frente livre: nada atravessa porta, rampa ou placa. Tudo com semente fixa.

## [skatistas do pedaço, turma dona, nome em letra gorda] por lugar. Os outros skatistas passam uma vez só.
const DONOS := {
	"pista_velha": [["bode", "fominha", "tijolo"], "insones", "pista_velha"],
	"pizzaria": [["corre", "corre", "bode"], "insones", "pizzaria_24h"],
	"metro": [["rata", "rata", "rata"], "laje_fria", "metro_linha_final"],
	"glub_park": [["marrom", "marrom", "corre"], "mao_suja", "glub_park"],
	"usina": [["tijolo", "tijolo", "rata"], "mao_suja", "usina_nuclear"],
	"marco_zero": [["bode", "rata", "marrom"], "resto_de_nada", "marco_zero"],
}
const SKATISTAS := ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]
const LIMITE := 64

var pista: ConstrutorDeCenario
var rng := RandomNumberGenerator.new()
## Paredes: [centro da face, normal, comprimento, pé, topo, parede dona]
var _faces: Array = []
var _caixas: Array = []
## Lugares já pintados ou com placa: [ponto, raio].
var _usados: Array = []
var postos := 0


func _init(nova_pista: ConstrutorDeCenario) -> void:
	pista = nova_pista
	rng.seed = hash("pixo" + String(pista.name))


func _levantar_solidos() -> void:
	for forma: CollisionShape3D in pista.corpo.get_children():
		if forma.shape is BoxShape3D:
			var t := (forma.shape as BoxShape3D).size
			_caixas.append([forma.transform.affine_inverse(), t * 0.5, forma.transform * AABB(-t * 0.5, t)])
		elif forma.shape is ConvexPolygonShape3D:
			var caixa := OcupacaoDoLugar.caixa_convexa(forma)
			_caixas.append([Transform3D(Basis(), -caixa.get_center()), caixa.size * 0.5, caixa])
	for p: Array in pista.paredes:
		var giro := Basis(Vector3.UP, deg_to_rad(p[2]))
		var t: Vector3 = p[1]
		for face in 4:
			var normal: Vector3 = giro * ([Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT][face] as Vector3)
			var comprimento := t.x if face < 2 else t.z
			if comprimento < 2.4:
				continue
			var pe: float = p[0].y - t.y * 0.5
			var topo: float = p[0].y + t.y * 0.5
			# Fachada com janela: sobra a faixa de cima (a de baixo é estreita demais).
			if (p[3] as Array).has([1.0, -1.0, 2.0, -2.0][face]):
				pe += float(p[4])
			_faces.append([p[0] + normal * (t.z if face < 2 else t.x) * 0.5, normal, comprimento, pe, topo, p])


## Os pixos postos à mão ficam dentro da parede: encolhe, desce ou muda para a face sem janela do mesmo prédio.
func _ajustar_os_de_mao() -> void:
	for d: Decal in pista._objetos.find_children("*", "Decal", true, false):
		if not d.has_meta("principal") or d.size.y > Pixo.FUNDURA + 0.01:
			continue
		var normal := d.global_basis.y.normalized()
		var minha: Array = []
		for f: Array in _faces:
			if (f[1] as Vector3).dot(normal) < 0.98:
				continue
			var v: Vector3 = d.global_position - (f[0] as Vector3)
			var de_lado := absf(v.dot(Vector3.UP.cross(normal)))
			if absf(v.dot(normal)) < 0.6 and de_lado < float(f[2]) * 0.5 + 0.2 and d.global_position.y > float(f[5][0].y) - float(f[5][1].y) * 0.5 - 0.2 and d.global_position.y < float(f[4]) + 0.3:
				minha = f
				break
		if minha.is_empty():
			continue
		if float(minha[3]) > d.global_position.y:  # caiu em cima das janelas
			for f: Array in _faces:
				if is_same(f[5], minha[5]) and float(f[3]) < 1.0 and float(f[2]) > 3.0 and livre((f[0] as Vector3) * Vector3(1, 0, 1) + Vector3(0, float(f[3]) + 1.8, 0), f[1], Vector2(2.6, 1.6)):
					minha = f
					break
		if estilo_de_uma_cor(d) and escura(minha) and d.modulate.get_luminance() < 0.2:
			d.modulate = Pixo.BRANCO
		var estilo := String(d.get_meta("estilo"))
		var id := String(d.get_meta("id"))
		var m := Vector2(d.size.x, d.size.z)
		var area := Vector2(float(minha[2]) - 0.2, minf(float(minha[4]) - float(minha[3]) - 0.2, 4.4))
		var fator := minf(1.0, minf(area.x / m.x, area.y / m.y))
		m *= fator
		d.size = Vector3(m.x, d.size.y, m.y)
		var lado := Vector3.UP.cross(minha[1] as Vector3)
		var meio: Vector3 = minha[0]
		var x := clampf((d.global_position - meio).dot(lado), -(area.x - m.x) * 0.5, (area.x - m.x) * 0.5) if normal.dot(minha[1]) > 0.98 else 0.0
		var y := clampf(d.global_position.y, float(minha[3]) + 0.1 + m.y * 0.5, maxf(float(minha[3]) + 0.1 + m.y * 0.5, float(minha[4]) - 0.05 - m.y * 0.5))
		d.global_transform = Transform3D(Pixo.base_da_parede(rad_to_deg(atan2(minha[1].x, minha[1].z)), 0.0 if estilo == "bomb" or fator < 1.0 else 1.5),
			Vector3(meio.x, y, meio.z) + lado * x)
		if id == "":
			d.queue_free()


## O retângulo na parede está livre? (nada sólido até 0,9 m na frente e a parede dá para dentro da pista)
func livre(centro: Vector3, normal: Vector3, area: Vector2) -> bool:
	if not pista.limites.grow(-0.5).has_point(Vector2(centro.x + normal.x, centro.z + normal.z)):
		return false
	for u: Array in _usados:
		if (u[0] as Vector3).distance_to(centro) < float(u[1]) + area.x * 0.5:
			return false
	var lado := Vector3.UP.cross(normal)
	var zona := AABB(centro, Vector3.ZERO)
	for x: float in [-0.5, 0.5]:
		for y: float in [-0.5, 0.5]:
			for f: float in [0.06, 0.9]:
				zona = zona.expand(centro + lado * area.x * x + Vector3.UP * area.y * y + normal * f)
	for c: Array in _caixas:
		if not zona.intersects(c[2]):
			continue
		for ix in 7:
			for iy in 3:
				for f: float in [0.1, 0.45, 0.9]:
					var p: Vector3 = (c[0] as Transform3D) * (centro + lado * area.x * (ix / 6.0 - 0.5) + Vector3.UP * area.y * (iy * 0.5 - 0.5) + normal * f)
					var m: Vector3 = c[1]
					if absf(p.x) < m.x and absf(p.y) < m.y and absf(p.z) < m.z:
						return false
	return true


func espalhar(lugar: String) -> void:
	if pista.paredes.is_empty() or pista is IlhaDoMapa:
		return
	_levantar_solidos()
	_ajustar_os_de_mao()
	for r: Node3D in pista.find_children("*", "Label3D", true, false) + pista.find_children("*", "Decal", true, false):
		_usados.append([r.global_position, 2.2])
	for m: Array in (pista.get("_muros") if pista.get("_muros") else []):
		_usados.append([m[0], 4.0])
	if pista.recheio:
		for c: Array in pista.recheio.onde_ha_cartaz:
			_usados.append([(c[0] as Vector3) + Vector3.UP * 1.6, 2.0])
		for p: Vector3 in (pista.recheio.tema.pendurados if pista.recheio.tema else []):
			_usados.append([p + Vector3.UP * 1.6, 1.4])
	postos = pista._objetos.find_children("*", "Decal", true, false).size()
	if not DONOS.has(lugar):
		return  # pista bônus, loja e vitrine: só o que foi posto à mão
	var turma: String = DONOS[lugar][1]
	# O nome do lugar em letra gorda: um ou dois muros grandes, nunca nenhum.
	if pista._objetos.find_children("Pixo_bomb_%s*" % DONOS[lugar][2], "Decal", true, false).is_empty():
		_na_altura_da_mao("bomb", DONOS[lugar][2])
	var lista: Array = []
	for s: String in DONOS[lugar][0]:
		lista.append(["tag", s])
	for s: String in SKATISTAS:
		if not s in DONOS[lugar][0]:
			lista.append(["tag", s])
	for i in 5:
		lista.append(["turma", turma])
	for i in 6:
		lista.append(["pixo", ""])
	for i in 4:
		_no_topo(turma if i % 2 == 0 else "")
	# Um de cada: tag, turma, frase... para nada se juntar num canto só.
	for i in range(lista.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var tmp: Array = lista[i]
		lista[i] = lista[j]
		lista[j] = tmp
	for item: Array in lista:
		_na_altura_da_mao(item[0], item[1])
	_ao_longe(turma)


func _frase() -> String:
	return Pixo.apelido(ConstrutorDeCenario.FRASES_GRAFITE[rng.randi() % ConstrutorDeCenario.FRASES_GRAFITE.size()])


func estilo_de_uma_cor(d: Decal) -> bool:
	return String(d.get_meta("estilo")) != "bomb"


## Parede escura demais para tinta preta.
func escura(face: Array) -> bool:
	return (face[5][5] as Color).get_luminance() < 0.2


## Quase sempre preto; às vezes vermelho, branco ou prata.
func cor() -> Color:
	var s := rng.randf()
	return Pixo.PRETO if s < 0.62 else (Pixo.VERMELHO if s < 0.78 else (Pixo.BRANCO if s < 0.9 else Pixo.PRATA))


func _na_altura_da_mao(estilo: String, id: String) -> bool:
	if id == "":
		id = _frase()
	for tentativa in 160:
		if postos >= LIMITE or _faces.is_empty():
			return false
		var f: Array = _faces[rng.randi() % _faces.size()]
		var alto := minf(float(f[4]) - 0.2, float(f[3]) + 3.4) - (float(f[3]) + 0.25)
		if alto < 1.2:
			continue
		var area := Vector2(float(f[2]) - 0.3, alto)
		var letra := Pixo.letra_que_cabe(estilo, id, rng.randf_range(0.8, 1.35) * float({"tag": 0.9, "bomb": 1.35}.get(estilo, 1.0)), area)
		if letra < 0.45:
			continue
		var m := Pixo.medida(estilo, id, letra)
		var folga := Vector2(area.x - m.x, area.y - m.y) * 0.5
		var lado := Vector3.UP.cross(f[1] as Vector3)
		var c: Vector3 = f[0]
		c.y = float(f[3]) + 0.25 + alto * 0.5 + folga.y * rng.randf_range(-0.8, 0.8)
		c += lado * folga.x * rng.randf_range(-1.0, 1.0)
		if not livre(c, f[1], m + Vector2(0.1, 0.0)):
			continue
		var tinta := Color.WHITE if estilo == "bomb" else cor()
		if escura(f) and tinta == Pixo.PRETO:
			tinta = Pixo.BRANCO
		elif estilo != "bomb" and (f[5][5] as Color).get_luminance() > 0.5 and tinta in [Pixo.BRANCO, Pixo.PRATA]:
			tinta = Pixo.PRETO
		_pintar(estilo, id, letra, c, f[1], tinta, rng.randf_range(-3.0, 3.0))
		_usados.append([c, m.x * 0.5 + 1.2])
		_camadas(estilo, c, f[1], m)
		return true
	return false


## O jeito clássico de São Paulo: letra grande lá em cima, onde ninguém sabe como a pessoa subiu.
func _no_topo(turma: String) -> void:
	var altas := _faces.filter(func(f: Array) -> bool: return float(f[4]) > 4.6 and float(f[4]) - float(f[3]) > 0.9 and float(f[2]) > 4.0)
	for tentativa in 120:
		if altas.is_empty():
			return
		var f: Array = altas[rng.randi() % altas.size()]
		var estilo := "turma" if turma != "" else "pixo"
		var id := turma if turma != "" else _frase()
		var letra := Pixo.letra_que_cabe(estilo, id, rng.randf_range(1.3, 1.9), Vector2(float(f[2]) - 0.4, minf(3.2, float(f[4]) - float(f[3]) - 0.15)))
		if letra < 0.5:
			continue
		var m := Pixo.medida(estilo, id, letra)
		var c: Vector3 = f[0]
		c.y = float(f[4]) - m.y * 0.5 - 0.1
		c += Vector3.UP.cross(f[1] as Vector3) * (float(f[2]) - m.x - 0.3) * 0.5 * rng.randf_range(-1.0, 1.0)
		if not livre(c, f[1], m):
			continue
		var d := _pintar(estilo, id, letra, c, f[1], Pixo.PRETO if rng.randf() < 0.75 else Pixo.BRANCO, 0.0)
		d.distance_fade_begin = 95.0
		d.set_meta("topo", true)
		_usados.append([c, m.x * 0.5 + 6.0])
		return


## Os prédios do horizonte também têm dono (sem colisão: a frente é sempre livre).
func _ao_longe(turma: String) -> void:
	var feitos := 0
	for p: Array in pista.predios_do_horizonte:
		if feitos >= 4:
			return
		var centro: Vector3 = p[0]
		var tamanho: Vector3 = p[1]
		var distancia := Vector2(centro.x, centro.z).length()
		if tamanho.y > 48.0 or distancia > 185.0:
			continue
		var normal := -Vector3(centro.x, 0, centro.z).normalized()
		var estilo := "turma" if feitos % 2 == 0 else "pixo"
		var id := turma if feitos % 2 == 0 else _frase()
		var letra := Pixo.letra_que_cabe(estilo, id, 5.5, Vector2(tamanho.z * 0.86, 12.0))
		var m := Pixo.medida(estilo, id, letra)
		var c := Vector3(centro.x, tamanho.y - m.y * 0.5 - 0.8, centro.z) + normal * tamanho.x * 0.5
		var d := _pintar(estilo, id, letra, c, normal, [Pixo.BRANCO, Pixo.PRATA][feitos % 2], 0.0)
		d.size.y = 2.0
		d.distance_fade_enabled = false
		d.set_meta("longe", true)
		feitos += 1


func _pintar(estilo: String, id: String, letra: float, onde: Vector3, normal: Vector3, tinta: Color, giro: float, forca := 1.0) -> Decal:
	var d := Pixo.criar(estilo, id, letra, tinta, forca)
	pista._objetos.add_child(d)
	d.global_transform = Transform3D(Pixo.base_da_parede(rad_to_deg(atan2(normal.x, normal.z)), giro), onde)
	postos += 1
	return d


## O que já estava na parede antes (e o que veio depois) deste pixo.
func _camadas(estilo: String, onde: Vector3, normal: Vector3, m: Vector2) -> void:
	var sorte := rng.randf()
	var lado := Vector3.UP.cross(normal)
	if sorte < 0.3:
		camada_velha(self, onde, normal, m)
	elif sorte < 0.48 and estilo == "turma":  # atropelo: outra turma riscou por cima
		var letra := Pixo.letra_que_cabe("tinta", "risco_%d" % (rng.randi() % 2), 9.0, Vector2(m.x * 0.9, m.y * 0.7))
		var d := _pintar("tinta", "risco_%d" % (rng.randi() % 2), letra, onde + normal * 0.01, normal, Pixo.VERMELHO, rng.randf_range(-5, 5))
		d.sorting_offset = 3.0
	elif sorte < 0.62:  # a prefeitura passou cinza num pedaço
		var letra := Pixo.letra_que_cabe("tinta", "cinza_0", 9.0, Vector2(m.x * 0.45, m.y * 0.6))
		var p := onde + lado * m.x * 0.27 * (1 if rng.randf() < 0.5 else -1)
		var d := _pintar("tinta", "cinza_%d" % (rng.randi() % 3), letra, p, normal, Color(0.56, 0.56, 0.55), 0.0, 0.94)
		d.sorting_offset = 2.0


## Pixo antigo, desbotado, por baixo do novo.
static func camada_velha(quem: PixosDaFase, onde: Vector3, normal: Vector3, m: Vector2) -> void:
	var id := quem._frase()
	var letra := Pixo.letra_que_cabe("pixo", id, 1.2, Vector2(m.x * 0.95, m.y * 1.05))
	var d := quem._pintar("pixo", id, letra, onde + Vector3(0, quem.rng.randf_range(-0.12, 0.12), 0), normal, Color(0.25, 0.24, 0.27), quem.rng.randf_range(-2, 2), 0.32)
	d.sorting_offset = -3.0
	d.set_meta("velho", true)
