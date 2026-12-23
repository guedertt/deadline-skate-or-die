class_name FormasDeShape
## A silhueta de cada shape: contorno visto de cima (x = largura, z = comprimento, +z = nariz), curvatura
## das pontas, grossura e os enfeites presos nele. É só desenho: o tampo fica sempre na mesma altura e é
## reto onde vão os pés, então as poses, a física e a colisão não mudam com a forma.

const TOPO := ConstrutorDeSkate.ALTURA_SHAPE + 0.0125
## Até aqui (em z, para os dois lados) o tampo é reto; depois vem a curva da ponta.
const MEIO := 0.2945
## Onde a lixa aparece nos shapes cujo desenho precisa ser visto por cima.
const LIXA_DOS_PES := [Rect2(-0.5, 0.1, 1.0, 0.2), Rect2(-0.5, -0.33, 1.0, 0.2)]
const PADRAO := {"nose": 14.0, "tail": 16.0, "grossura": 0.025, "lixa": "toda", "eixo": 0.27}


## {"contornos": Array[PackedVector2Array], "nose", "tail" (graus), "grossura", "lixa" ("toda", "pes" ou
## "meio"), "eixo" (largura dos trucks), "textos": [[texto, x, z, giro, altura, cor, relevo], ...]}.
static func forma(nome: String) -> Dictionary:
	var f := PADRAO.duplicate()
	f["textos"] = []
	match nome:
		"old_school":
			f.merge({"contornos": [_p([[-0.1, -0.475], [0.0, -0.435], [0.1, -0.475], [0.15, -0.4], [0.165, -0.1], [0.165, 0.2], [0.13, 0.38], [0.05, 0.47], [-0.05, 0.47], [-0.13, 0.38], [-0.165, 0.2], [-0.165, -0.1], [-0.15, -0.4]])],
				"nose": 6.0, "tail": 20.0, "eixo": 0.31}, true)
		"cruiser":
			f.merge({"contornos": [_p([[-0.115, -0.44], [0.115, -0.44], [0.145, -0.2], [0.145, 0.1], [0.11, 0.32], [0.05, 0.44], [0.0, 0.46], [-0.05, 0.44], [-0.11, 0.32], [-0.145, 0.1], [-0.145, -0.2]])],
				"nose": 4.0, "tail": 12.0, "eixo": 0.28}, true)
		"tabua":
			f.merge({"contornos": [_p([[-0.14, -0.5], [-0.05, -0.5], [-0.03, -0.47], [0.02, -0.5], [0.14, -0.49], [0.14, 0.31], [0.12, 0.34], [0.14, 0.38], [0.14, 0.46], [0.08, 0.5], [0.04, 0.47], [-0.02, 0.51], [-0.14, 0.49], [-0.14, -0.18], [-0.125, -0.21], [-0.14, -0.25]])],
				"nose": 0.0, "tail": 0.0, "textos": [["TOMATE", 0.0, 0.06, 0.0, 0.1, Color(0.95, 0.93, 0.86)], ["3,99 KG", 0.0, -0.06, 0.0, 0.08, Color(0.98, 0.9, 0.3)]]}, true)
		"geladeira":
			f.merge({"contornos": [_redondo(0.4, 1.0, 0.055)], "nose": 0.0, "tail": 0.0, "grossura": 0.034, "eixo": 0.33,
				"textos": [["LEVA O LIXO", 0.02, 0.16, 9.0, 0.045, Color(0.16, 0.2, 0.5)], ["-MÃE", 0.05, 0.1, 9.0, 0.04, Color(0.16, 0.2, 0.5)]]}, true)
		"placa":
			f.merge({"contornos": [_p([[-0.15, -0.44], [0.15, -0.44], [0.15, 0.32], [0.0, 0.54], [-0.15, 0.32]])], "nose": 9.0, "tail": 12.0, "grossura": 0.014,
				"textos": [["RUA SEM", 0.035, 0.0, 90.0, 0.08, Color(0.96, 0.96, 0.92)], ["SAÍDA", -0.055, 0.0, 90.0, 0.08, Color(0.96, 0.96, 0.92)]]}, true)
		"passar":
			f.merge({"contornos": [_p([[-0.13, -0.6], [0.13, -0.6], [0.15, -0.56], [0.155, 0.1], [0.135, 0.34], [0.08, 0.54], [0.03, 0.64], [-0.03, 0.64], [-0.08, 0.54], [-0.135, 0.34], [-0.155, 0.1], [-0.15, -0.56]])],
				"nose": 5.0, "tail": 0.0, "grossura": 0.03, "eixo": 0.3}, true)
		"bandeja":
			f.merge({"contornos": [_redondo(0.38, 0.9, 0.09)], "nose": 6.0, "tail": 6.0, "grossura": 0.014, "eixo": 0.32}, true)
		"capo":
			f.merge({"contornos": [_p([[-0.15, -0.46], [0.15, -0.46], [0.17, -0.2], [0.21, 0.24], [0.21, 0.36], [0.15, 0.46], [0.05, 0.5], [-0.05, 0.5], [-0.15, 0.46], [-0.21, 0.36], [-0.21, 0.24], [-0.17, -0.2]])],
				"nose": -9.0, "tail": 12.0, "grossura": 0.016, "eixo": 0.32}, true)
		"caixote":
			f.merge({"contornos": [_p([[-0.17, -0.47], [-0.075, -0.48], [-0.07, 0.49], [-0.165, 0.47]]), _p([[-0.05, -0.5], [0.05, -0.49], [0.045, 0.48], [-0.045, 0.5]]), _p([[0.075, -0.46], [0.17, -0.48], [0.165, 0.5], [0.07, 0.49]])],
				"nose": 0.0, "tail": 0.0, "grossura": 0.02, "eixo": 0.31, "textos": [["LARANJA", 0.0, 0.0, 0.0, 0.048, Color(0.97, 0.9, 0.7), 0.01]]}, true)
		"boia":
			f.merge({"contornos": _com_furo(_elipse(0.2, 0.49, 20), _elipse(0.075, 0.115, 10)), "nose": 8.0, "tail": 10.0, "grossura": 0.04, "eixo": 0.31}, true)
		"raio_x":
			f.merge({"contornos": [_p([[-0.155, -0.48], [0.155, -0.48], [0.155, 0.4], [0.075, 0.49], [-0.155, 0.49]])], "nose": 7.0, "tail": 9.0, "grossura": 0.012, "eixo": 0.3, "lixa": "pes"}, true)
		"pizza":
			f.merge({"contornos": [_p([[-0.3, -0.3], [0.3, -0.3], [0.3, 0.3], [-0.3, 0.3]])], "nose": 0.0, "tail": 0.0, "grossura": 0.036, "eixo": 0.34,
				"textos": [["PIZZARIA 24H", 0.0, 0.125, 0.0, 0.07, Color(0.82, 0.14, 0.1)], ["QUENTE COMO O FIM", 0.0, -0.13, 0.0, 0.04, Color(0.82, 0.14, 0.1)]]}, true)
		"vitral":
			f.merge({"contornos": [_p([[0.0, -0.54], [0.13, -0.36], [0.17, -0.12], [0.17, 0.12], [0.13, 0.36], [0.0, 0.54], [-0.13, 0.36], [-0.17, 0.12], [-0.17, -0.12], [-0.13, -0.36]])], "nose": 10.0, "tail": 10.0, "grossura": 0.02, "eixo": 0.31, "lixa": "pes"}, true)
		"fliperama":
			f.merge({"contornos": [_p([[-0.13, -0.47], [0.13, -0.47], [0.14, 0.26], [0.2, 0.32], [0.2, 0.52], [-0.2, 0.52], [-0.2, 0.32], [-0.14, 0.26]])], "nose": 20.0, "tail": 10.0, "grossura": 0.028, "lixa": "meio"}, true)
		"jornal":
			f.merge({"contornos": [_p([[-0.15, -0.46], [-0.09, -0.49], [-0.04, -0.465], [0.03, -0.5], [0.09, -0.47], [0.15, -0.485], [0.14, -0.3], [0.158, -0.16], [0.142, 0.02], [0.156, 0.2], [0.14, 0.36], [0.155, 0.47], [0.07, 0.5], [0.01, 0.47], [-0.06, 0.505], [-0.15, 0.475], [-0.156, 0.3], [-0.14, 0.14], [-0.158, -0.04], [-0.142, -0.22]])],
				"nose": 11.0, "tail": 13.0, "eixo": 0.29, "textos": [["FIM DO MUNDO", 0.0, 0.31, 0.0, 0.05, Color(0.1, 0.09, 0.09)], ["PÃO SOBE DE NOVO", 0.0, -0.31, 0.0, 0.034, Color(0.1, 0.09, 0.09)]]}, true)
		"disco":
			f.merge({"contornos": [_elipse(0.35, 0.35, 28)], "nose": 0.0, "tail": 0.0, "grossura": 0.014, "eixo": 0.34, "lixa": "pes"}, true)
		"aquario":
			f.merge({"contornos": [_p([[-0.1, -0.46], [0.1, -0.46], [0.13, -0.4], [0.2, -0.28], [0.225, -0.05], [0.225, 0.1], [0.2, 0.3], [0.13, 0.42], [0.1, 0.48], [-0.1, 0.48], [-0.13, 0.42], [-0.2, 0.3], [-0.225, 0.1], [-0.225, -0.05], [-0.2, -0.28], [-0.13, -0.4]])],
				"nose": 5.0, "tail": 6.0, "grossura": 0.045, "eixo": 0.34, "lixa": "pes"}, true)
		"lava":
			f.merge({"contornos": [_p([[-0.1, -0.48], [0.02, -0.44], [0.08, -0.5], [0.16, -0.4], [0.13, -0.28], [0.19, -0.18], [0.16, -0.02], [0.2, 0.1], [0.155, 0.24], [0.17, 0.36], [0.1, 0.44], [0.06, 0.52], [-0.03, 0.46], [-0.12, 0.48], [-0.18, 0.36], [-0.15, 0.22], [-0.2, 0.08], [-0.16, -0.08], [-0.19, -0.24], [-0.14, -0.34]])],
				"nose": 12.0, "tail": 14.0, "grossura": 0.036, "eixo": 0.32, "lixa": "pes"}, true)
		"tv":
			f.merge({"contornos": [_redondo(0.42, 0.8, 0.07)], "nose": 0.0, "tail": 0.0, "grossura": 0.04, "eixo": 0.34, "lixa": "meio"}, true)
		"amplificador":
			f.merge({"contornos": [_p([[-0.19, -0.44], [0.19, -0.44], [0.19, 0.44], [-0.19, 0.44]])], "nose": 0.0, "tail": 0.0, "grossura": 0.04, "eixo": 0.34, "lixa": "pes"}, true)
		"freezer":
			f.merge({"contornos": [_p([[-0.17, -0.45], [-0.06, -0.44], [0.0, -0.47], [0.1, -0.445], [0.17, -0.46], [0.2, -0.3], [0.185, -0.1], [0.205, 0.1], [0.19, 0.3], [0.2, 0.43], [0.09, 0.45], [0.03, 0.5], [-0.05, 0.445], [-0.12, 0.485], [-0.2, 0.42], [-0.185, 0.24], [-0.205, 0.04], [-0.19, -0.18], [-0.2, -0.34]])],
				"nose": 5.0, "tail": 5.0, "grossura": 0.045, "eixo": 0.34, "lixa": "pes"}, true)
		"asfalto":
			f.merge({"contornos": [], "nose": 0.0, "tail": 0.0, "grossura": 0.036, "eixo": 0.33, "lixa": "pes"}, true)
		"glub_pura":
			f.merge({"contornos": [_p([[0.0, -0.5], [0.07, -0.42], [0.12, -0.47], [0.15, -0.36], [0.2, -0.3], [0.165, -0.18], [0.2, -0.04], [0.17, 0.08], [0.215, 0.2], [0.17, 0.32], [0.15, 0.43], [0.08, 0.41], [0.03, 0.53], [-0.05, 0.43], [-0.12, 0.48], [-0.16, 0.36], [-0.21, 0.27], [-0.17, 0.12], [-0.2, 0.0], [-0.165, -0.14], [-0.205, -0.26], [-0.14, -0.36], [-0.09, -0.46], [-0.05, -0.42]])],
				"nose": 8.0, "tail": 8.0, "grossura": 0.034, "eixo": 0.33, "lixa": "pes"}, true)
		"caixao":
			f.merge({"contornos": [_p([[-0.11, -0.56], [0.11, -0.56], [0.21, 0.22], [0.12, 0.54], [-0.12, 0.54], [-0.21, 0.22]])], "nose": 0.0, "tail": 0.0, "grossura": 0.03, "eixo": 0.31}, true)
		"boca":
			f.merge({"contornos": [_p([[-0.1, -0.47], [0.0, -0.43], [0.1, -0.47], [0.17, -0.3], [0.19, 0.0], [0.2, 0.2], [0.17, 0.3], [-0.17, 0.3], [-0.2, 0.2], [-0.19, 0.0], [-0.17, -0.3]])], "nose": 0.0, "tail": 16.0, "grossura": 0.034, "eixo": 0.33, "lixa": "pes"}, true)
		"prazo":
			f.merge({"contornos": [_p([[-0.11, -0.55], [0.11, -0.55], [0.115, -0.3], [0.21, -0.22], [0.27, -0.09], [0.27, 0.09], [0.21, 0.22], [0.115, 0.3], [0.11, 0.5], [0.0, 0.58], [-0.11, 0.5], [-0.115, 0.3], [-0.21, 0.22], [-0.27, 0.09], [-0.27, -0.09], [-0.21, -0.22], [-0.115, -0.3]])],
				"nose": 14.0, "tail": 14.0, "grossura": 0.03, "eixo": 0.31, "lixa": "pes"}, true)
		_:
			f["contornos"] = [_redondo(0.27, 0.95, 0.12)]
	return f


## Retângulo que envolve o desenho todo (base das coordenadas da estampa).
static func medida(nome: String) -> Rect2:
	var r := Rect2()
	var primeira := true
	for c: PackedVector2Array in (forma(nome)["contornos"] if nome != "asfalto" else PEDACOS_DO_ASFALTO.map(func(p: Array) -> PackedVector2Array: return _p(p))):
		for ponto in c:
			r = Rect2(ponto, Vector2.ZERO) if primeira else r.expand(ponto)
			primeira = false
	return r


## Altura do tampo em z, com a curva das pontas.
static func altura(f: Dictionary, z: float) -> float:
	if z > MEIO:
		return TOPO + (z - MEIO) * tan(deg_to_rad(float(f["nose"])))
	if z < -MEIO:
		return TOPO + (-z - MEIO) * tan(deg_to_rad(float(f["tail"])))
	return TOPO


# --- Contornos ---------------------------------------------------------------------------------------
static func _p(pontos: Array) -> PackedVector2Array:
	var lista := PackedVector2Array()
	for p: Array in pontos:
		lista.append(Vector2(p[0], p[1]))
	return lista


static func _redondo(largura: float, comprimento: float, raio: float) -> PackedVector2Array:
	var lista := PackedVector2Array()
	var h := Vector2(largura * 0.5 - raio, comprimento * 0.5 - raio)
	for canto in 4:
		var c: Vector2 = h * [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][canto]
		for i in 5:
			var a := (canto + i / 4.0) * PI * 0.5
			lista.append(c + Vector2(cos(a), sin(a)) * raio)
	return lista


static func _elipse(rx: float, rz: float, lados: int) -> PackedVector2Array:
	var lista := PackedVector2Array()
	for i in lados:
		var a := TAU * i / lados
		lista.append(Vector2(cos(a) * rx, sin(a) * rz))
	return lista


## Duas metades (esquerda e direita) em volta de um furo no meio.
static func _com_furo(fora: PackedVector2Array, furo: PackedVector2Array) -> Array:
	var metades: Array = []
	for lado: Rect2 in [Rect2(-1, -1, 1, 2), Rect2(0, -1, 1, 2)]:
		for parte in Geometry2D.intersect_polygons(fora, _do_retangulo(lado)):
			metades.append_array(Geometry2D.clip_polygons(parte, furo))
	return metades


static func _do_retangulo(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


# --- Malhas --------------------------------------------------------------------------------------------
## Placas soltas do Asfalto Vivo: juntas formam um pedaço de rua; no ar elas se afastam.
const PEDACOS_DO_ASFALTO := [
	[[-0.17, -0.48], [-0.02, -0.51], [0.15, -0.46], [0.18, -0.3], [0.13, -0.16], [0.02, -0.12], [-0.15, -0.17], [-0.19, -0.33]],
	[[-0.15, -0.17], [0.02, -0.12], [0.13, -0.16], [0.2, -0.02], [0.18, 0.14], [0.05, 0.17], [-0.08, 0.13], [-0.18, 0.16], [-0.2, 0.0]],
	[[-0.18, 0.16], [-0.08, 0.13], [0.05, 0.17], [0.18, 0.14], [0.19, 0.3], [0.15, 0.44], [0.04, 0.5], [-0.1, 0.46], [-0.17, 0.49], [-0.2, 0.32]],
]


static func pedaco(i: int) -> PackedVector2Array:
	return _p(PEDACOS_DO_ASFALTO[i])


## Malhas do shape: {"corpo" (lados e beirada, cor por vértice), "estampa" (por baixo e, se o desenho
## aparece por cima, em cima também), "lixa"}. `contornos` vazio usa os da forma.
static func malhas(nome: String, cor_do_lado: Color, contornos: Array = []) -> Dictionary:
	var f := forma(nome)
	var corpo := MalhaLowPoly.new()
	var estampa := MalhaLowPoly.new()
	var lixa := MalhaLowPoly.new()
	var medidas := medida(nome)
	for c: PackedVector2Array in (contornos if not contornos.is_empty() else f["contornos"]):
		_placa(corpo, estampa, c, f, medidas, cor_do_lado)
		for interno in Geometry2D.offset_polygon(c, -0.012, Geometry2D.JOIN_MITER):
			var areas: Array = [interno]
			if f["lixa"] != "toda":
				areas = []
				for r: Rect2 in (LIXA_DOS_PES if f["lixa"] == "pes" else [Rect2(-0.5, -0.4, 1.0, 0.7)]):
					areas.append_array(Geometry2D.intersect_polygons(interno, _do_retangulo(r)))
			for area: PackedVector2Array in areas:
				_face(lixa, area, f, 0.0018, Vector3.UP, Rect2(-0.25, -0.6, 0.5, 1.2), Color.WHITE)
	_enfeites(nome, corpo, f, cor_do_lado)
	return {"corpo": corpo.construir(), "estampa": estampa.construir(), "lixa": lixa.construir()}


static func _placa(corpo: MalhaLowPoly, estampa: MalhaLowPoly, contorno: PackedVector2Array, f: Dictionary, medidas: Rect2, cor: Color) -> void:
	var grossura: float = f["grossura"]
	_face(estampa, contorno, f, -grossura, Vector3.DOWN, medidas, Color.WHITE)
	if f["lixa"] in ["pes", "meio"]:
		_face(estampa, contorno, f, 0.0, Vector3.UP, medidas, Color.WHITE)
	else:
		_face(corpo, contorno, f, 0.0, Vector3.UP, medidas, cor.lightened(0.08))
	# Beirada: cada aresta vira uma parede (partida onde a ponta começa a subir).
	for i in contorno.size():
		var a := contorno[i]
		var b := contorno[(i + 1) % contorno.size()]
		var cortes := [0.0]
		for z: float in [-MEIO, MEIO]:
			if (a.y - z) * (b.y - z) < 0.0:
				cortes.append((z - a.y) / (b.y - a.y))
		cortes.append(1.0)
		cortes.sort()
		var para_fora := Vector2(b.y - a.y, a.x - b.x).normalized()
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + para_fora * 0.002, contorno):
			para_fora = -para_fora
		for k in cortes.size() - 1:
			var p := a.lerp(b, cortes[k])
			var q := a.lerp(b, cortes[k + 1])
			var yp := altura(f, p.y)
			var yq := altura(f, q.y)
			corpo.quad(Vector3(p.x, yp, p.y), Vector3(q.x, yq, q.y), Vector3(q.x, yq - grossura, q.y), Vector3(p.x, yp - grossura, p.y), cor, Vector3(para_fora.x, 0, para_fora.y))


## Face de cima ou de baixo, dobrada nas pontas.
static func _face(m: MalhaLowPoly, contorno: PackedVector2Array, f: Dictionary, desvio: float, normal: Vector3, medidas: Rect2, cor: Color) -> void:
	for faixa: Rect2 in [Rect2(-1, -1, 2, 1.0 - MEIO), Rect2(-1, -MEIO, 2, MEIO * 2.0), Rect2(-1, MEIO, 2, 1.0 - MEIO)]:
		for parte in Geometry2D.intersect_polygons(contorno, _do_retangulo(faixa)):
			var indices := Geometry2D.triangulate_polygon(parte)
			for t in range(0, indices.size(), 3):
				var v: Array[Vector3] = []
				var uv: Array[Vector2] = []
				for k in 3:
					var p := parte[indices[t + k]]
					v.append(Vector3(p.x, altura(f, p.y) + desvio, p.y))
					uv.append((p - medidas.position) / medidas.size)
				if (v[1] - v[0]).cross(v[2] - v[0]).dot(normal) < 0.0:
					m.triangulo(v[0], v[2], v[1], cor, uv[0], uv[2], uv[1])
				else:
					m.triangulo(v[0], v[1], v[2], cor, uv[0], uv[1], uv[2])


## O que é relevo de verdade em cada shape. Nada passa por cima de onde vão os pés (|z| entre 0,1 e 0,33) nem
## atrapalha as rodas.
static func _enfeites(nome: String, m: MalhaLowPoly, f: Dictionary, cor: Color) -> void:
	var baixo := TOPO - float(f["grossura"])
	match nome:
		"tabua":
			m.caixa(Vector3(0, baixo - 0.003, 0.0), Vector3(0.2, 0.004, 0.2), Color(0.86, 0.24, 0.18), Vector3(0, 4, 0))
			for z: float in [-0.44, 0.43]:
				for x: float in [-0.1, 0.1]:
					m.cilindro(Vector3(x, TOPO - 0.001, z), 0.008, 0.005, 6, Color(0.42, 0.36, 0.32))
		"geladeira":
			m.viga(Vector3(-0.17, TOPO + 0.02, 0.36), Vector3(-0.17, TOPO + 0.02, 0.47), Vector2(0.022, 0.03), Color(0.55, 0.57, 0.58))
			m.caixa(Vector3(0.02, baixo - 0.002, 0.13), Vector3(0.24, 0.003, 0.18), Color(0.98, 0.92, 0.5), Vector3(0, 9, 0))
			for i in 5:
				m.cilindro(Vector3([-0.12, 0.13, 0.02, -0.1, 0.12][i], baixo - 0.012, [-0.1, -0.2, 0.22, -0.4, 0.38][i]), 0.018, 0.012, 6,
					[Color(0.9, 0.2, 0.2), Color(0.95, 0.8, 0.2), Color(0.2, 0.6, 0.9), Color(0.3, 0.8, 0.3), Color(0.95, 0.45, 0.6)][i])
		"placa":
			for z: float in [-0.38, 0.36]:
				m.cilindro(Vector3(0, altura(f, z) - 0.001, z), 0.013, 0.006, 6, Color(0.7, 0.7, 0.72))
			m.viga(Vector3(-0.14, altura(f, -0.42) + 0.006, -0.42), Vector3(0.1, altura(f, -0.4) + 0.012, -0.4), Vector2(0.02, 0.012), cor.lightened(0.25))
		"passar":
			m.viga(Vector3(-0.1, TOPO + 0.012, -0.585), Vector3(0.1, TOPO + 0.012, -0.585), Vector2(0.02, 0.02), Color(0.75, 0.76, 0.78))
			for x: float in [-0.09, 0.09]:
				m.viga(Vector3(x, baixo - 0.006, -0.56), Vector3(-x * 0.4, baixo - 0.006, -0.36), Vector2(0.016, 0.012), Color(0.75, 0.76, 0.78))
		"bandeja":
			var beira := _redondo(0.38, 0.9, 0.09)
			for i in beira.size():
				var a := beira[i]
				var b := beira[(i + 1) % beira.size()]
				if a.distance_to(b) < 0.004:
					continue
				m.viga(Vector3(a.x, altura(f, a.y) + 0.01, a.y), Vector3(b.x, altura(f, b.y) + 0.01, b.y), Vector2(0.014, 0.026), cor.lightened(0.18))
		"capo":
			m.viga(Vector3(-0.06, altura(f, 0.4) + 0.006, 0.4), Vector3(0.06, altura(f, 0.4) + 0.006, 0.4), Vector2(0.014, 0.014), Color(0.85, 0.86, 0.88))
			m.caixa(Vector3(0, altura(f, 0.49) + 0.008, 0.49), Vector3(0.05, 0.02, 0.02), Color(0.85, 0.86, 0.88))
		"caixote":
			for z: float in [-0.42, 0.0, 0.42]:
				m.caixa(Vector3(0, baixo - 0.006, z), Vector3(0.34, 0.014, 0.055), cor.darkened(0.12))
				for x: float in [-0.12, 0.0, 0.12]:
					m.cilindro(Vector3(x, TOPO - 0.001, z), 0.006, 0.003, 5, Color(0.35, 0.35, 0.36))
		"boia":
			m.caixa(Vector3(0.15, altura(f, 0.36) + 0.002, 0.36), Vector3(0.07, 0.008, 0.06), Color(0.3, 0.3, 0.34), Vector3(0, 20, 0))
			m.cilindro(Vector3(-0.13, altura(f, -0.36), -0.36), 0.012, 0.03, 6, Color(0.95, 0.95, 0.9))
		"pizza":
			m.caixa(Vector3(0, TOPO + 0.006, 0.292), Vector3(0.6, 0.014, 0.014), cor.darkened(0.15))
		"vitral":
			for par: Array in [[-0.36, 0.13], [-0.12, 0.17], [0.12, 0.17], [0.36, 0.13]]:
				m.viga(Vector3(-par[1], altura(f, par[0]) + 0.001, par[0]), Vector3(par[1], altura(f, par[0]) + 0.001, par[0]), Vector2(0.01, 0.008), Color(0.13, 0.12, 0.13))
		"fliperama":
			var y := altura(f, 0.36)
			m.cilindro(Vector3(-0.1, y, 0.345), 0.012, 0.04, 6, Color(0.2, 0.2, 0.22))
			m.esfera(Vector3(-0.1, y + 0.05, 0.345), Vector3.ONE * 0.02, Color(0.95, 0.15, 0.15))
			for i in 4:
				m.cilindro(Vector3(0.02 + (i % 2) * 0.045, y, 0.33 + (i / 2) * 0.035), 0.014, 0.012, 7, [Color(1.0, 0.8, 0.1), Color(0.2, 0.8, 1.0), Color(0.3, 0.95, 0.3), Color(1.0, 0.3, 0.5)][i])
		"disco":
			m.cilindro(Vector3(0, TOPO, 0), 0.012, 0.006, 8, Color(0.75, 0.76, 0.78))
		"aquario":
			for z: float in [-0.45, 0.465]:
				m.viga(Vector3(-0.1, altura(f, z) + 0.004, z), Vector3(0.1, altura(f, z) + 0.004, z), Vector2(0.022, 0.02), Color(0.9, 0.96, 0.98))
			m.caixa(Vector3(0, baixo + 0.014, 0.0), Vector3(0.3, 0.008, 0.2), Color(0.86, 0.66, 0.36))
		"tv":
			for x: float in [-1.0, 1.0]:
				m.viga(Vector3(x * 0.03, TOPO, -0.38), Vector3(x * 0.16, TOPO + 0.15, -0.5), Vector2(0.008, 0.008), Color(0.75, 0.76, 0.78))
				m.esfera(Vector3(x * 0.16, TOPO + 0.15, -0.5), Vector3.ONE * 0.012, Color(0.85, 0.2, 0.15))
			for z: float in [-0.06, 0.06]:
				m.cilindro(Vector3(0.205, TOPO - 0.02, z), 0.018, 0.02, 8, Color(0.86, 0.82, 0.7), Vector3(0, 0, -90))
		"amplificador":
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]:
					m.caixa(Vector3(x * 0.178, TOPO - 0.018, z * 0.428), Vector3(0.036, 0.05, 0.036), Color(0.72, 0.6, 0.3))
			m.viga(Vector3(-0.08, TOPO + 0.02, -0.4), Vector3(0.08, TOPO + 0.02, -0.4), Vector2(0.02, 0.014), Color(0.2, 0.2, 0.21))
			for i in 4:
				m.cilindro(Vector3(-0.09 + i * 0.06, TOPO, 0.4), 0.012, 0.014, 7, Color(0.85, 0.8, 0.66))
		"freezer":
			for i in 9:
				var x := -0.17 + i * 0.0425
				var tamanho := 0.035 + 0.03 * absf(sin(i * 2.3))
				for z: float in [-0.44, 0.44]:
					m.cilindro(Vector3(x, altura(f, z) - 0.04 - tamanho, z), 0.001, tamanho, 4, Color(0.75, 0.92, 1.0), Vector3.ZERO, 0.014)
			m.viga(Vector3(0.196, TOPO - 0.012, -0.1), Vector3(0.196, TOPO - 0.012, 0.1), Vector2(0.02, 0.016), Color(0.6, 0.64, 0.68))
		"caixao":
			for z: float in [-0.35, 0.0, 0.3]:
				for x: float in [-1.0, 1.0]:
					var borda := 0.155 + 0.05 * (1.0 - absf(z - 0.2) / 0.55)
					m.viga(Vector3(x * borda, TOPO - 0.014, z - 0.04), Vector3(x * borda, TOPO - 0.014, z + 0.04), Vector2(0.014, 0.012), Color(0.86, 0.72, 0.36))
		"boca":
			for i in 6:
				for x: float in [-1.0, 1.0]:
					m.cilindro(Vector3(x * (0.186 - 0.004 * absf(i - 3.0)), TOPO - 0.012, -0.24 + i * 0.075), 0.014, 0.03, 4, Color(0.95, 0.9, 0.78), Vector3(0, 0, -90.0 * x), 0.001)
		"prazo":
			m.cilindro(Vector3(0.275, TOPO - 0.015, 0), 0.02, 0.025, 8, Color(0.86, 0.72, 0.36), Vector3(0, 0, -90))
			for z: float in [-0.44, 0.44]:
				m.viga(Vector3(-0.08, altura(f, z) + 0.003, z), Vector3(0.08, altura(f, z) + 0.003, z), Vector2(0.016, 0.008), Color(0.86, 0.72, 0.36))
