class_name MalhaLowPoly
extends RefCounted
## Construtor de malhas low-poly com sombreamento plano e cor por vértice (estilo PS1).
## Todos os modelos do jogo (personagens, zumbis, chefes, skates e cenários) são montados
## a partir destas primitivas e depois combinados em poucas malhas para manter o desempenho.
##
## Convenção: as faces são informadas em ordem anti-horária vista de fora; a classe converte
## para a ordem esperada pelo Godot automaticamente.


## Vértices prontos para virar superfície (listas nativas: bem mais rápido que um SurfaceTool).
class Balde:
	var vertices := PackedVector3Array()
	var normais := PackedVector3Array()
	var cores := PackedColorArray()
	var uvs := PackedVector2Array()

	func malha(material_da_malha: Material) -> ArrayMesh:
		var pronta := ArrayMesh.new()
		if vertices.is_empty():
			return pronta
		var listas := []
		listas.resize(Mesh.ARRAY_MAX)
		listas[Mesh.ARRAY_VERTEX] = vertices
		listas[Mesh.ARRAY_NORMAL] = normais
		listas[Mesh.ARRAY_COLOR] = cores
		listas[Mesh.ARRAY_TEX_UV] = uvs
		pronta.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, listas)
		if material_da_malha:
			pronta.surface_set_material(0, material_da_malha)
		return pronta


## Molde da caixa de 1 m (36 vértices, na ordem de emissão): a maioria das peças do jogo é caixa.
static var _molde_v := PackedVector3Array()
static var _molde_n := PackedVector3Array()
static var _molde_uv := PackedVector2Array()

var _balde := Balde.new()
## Transformação aplicada a todas as primitivas adicionadas em seguida.
var base := Transform3D.IDENTITY
## Ladrilho do atlas do cenário (0–15) gravado no alfa da cor dos vértices; -1 = sem textura.
## Só o material do cenário (ps1.gdshader com usar_atlas) usa essa informação.
var material := -1
## Se maior que zero, os triângulos são separados em blocos quadrados deste tamanho (pelo
## centro no plano XZ) para o cenário grande poder ser descartado por pedaços fora da câmera.
## Use construir_blocos() em vez de construir().
var tamanho_bloco := 0.0
## Só para a caça às paredes que piscam (testes/faces_sobrepostas.gd): quem criou cada triângulo.
static var rastreando := false
static var rastro: Dictionary = {}
var _blocos: Dictionary = {}


func esta_vazia() -> bool:
	return _balde.vertices.is_empty() and _blocos.is_empty()


func construir(material: Material = null) -> ArrayMesh:
	return _balde.malha(material)


## Atalho: a malha já dentro de um MeshInstance3D.
func instancia(material: Material = null) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = construir(material if material else Materiais.personagem())
	return no


## Uma malha por bloco (só com tamanho_bloco > 0), na ordem das chaves.
func construir_blocos(material_da_malha: Material = null) -> Array[ArrayMesh]:
	var resultado: Array[ArrayMesh] = []
	for chave in _blocos:
		resultado.append((_blocos[chave] as Balde).malha(material_da_malha))
	return resultado


static func chave_do_rastro(a: Vector3, b: Vector3, c: Vector3) -> Vector3i:
	return Vector3i(((a + b + c) * 100.0).round())


## As duas funções fora desta classe que pediram a peça.
static func _quem_chamou() -> String:
	var nomes: PackedStringArray = []
	for pilha in Engine.capture_script_backtraces(false):
		for i in pilha.get_frame_count():
			var arquivo := pilha.get_frame_file(i).get_file()
			if arquivo != "malha_low_poly.gd" and nomes.size() < 3:
				nomes.append("%s:%d" % [pilha.get_frame_function(i), pilha.get_frame_line(i)])
	return " < ".join(nomes)


func _bloco_de(ponto: Vector3) -> Vector2i:
	return Vector2i(floori(ponto.x / tamanho_bloco), floori(ponto.z / tamanho_bloco))


func _balde_do_bloco(chave: Vector2i) -> Balde:
	var balde: Balde = _blocos.get(chave)
	if balde == null:
		balde = Balde.new()
		_blocos[chave] = balde
	return balde


# --- Primitivas básicas -------------------------------------------------------------
func triangulo(a: Vector3, b: Vector3, c: Vector3, cor: Color,
		uv_a := Vector2.ZERO, uv_b := Vector2.ZERO, uv_c := Vector2.ZERO) -> void:
	a = base * a
	b = base * b
	c = base * c
	var normal := (b - a).cross(c - a)
	if normal.length_squared() < 1e-12:
		return
	normal = normal.normalized()
	if rastreando:
		rastro[chave_do_rastro(a, b, c)] = _quem_chamou()
	if material >= 0:
		cor.a = float(material) / 16.0
	var balde := _balde if tamanho_bloco <= 0.0 else _balde_do_bloco(_bloco_de((a + b + c) / 3.0))
	# O Godot considera frente a ordem horária: emitimos a, c, b.
	balde.vertices.append(a)
	balde.vertices.append(c)
	balde.vertices.append(b)
	balde.normais.append(normal)
	balde.normais.append(normal)
	balde.normais.append(normal)
	balde.cores.append(cor)
	balde.cores.append(cor)
	balde.cores.append(cor)
	balde.uvs.append(uv_a)
	balde.uvs.append(uv_c)
	balde.uvs.append(uv_b)


## Quadrilátero (a, b, c, d em ordem ao redor da face). Se `normal` for informada, a ordem
## é corrigida automaticamente para que a face aponte para ela.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color, normal := Vector3.ZERO,
		uvs: PackedVector2Array = PackedVector2Array()) -> void:
	if normal != Vector3.ZERO and (b - a).cross(c - a).dot(normal) < 0.0:
		var temporario := b
		b = d
		d = temporario
		if uvs.size() == 4:
			uvs = PackedVector2Array([uvs[0], uvs[3], uvs[2], uvs[1]])
	if uvs.size() != 4:
		uvs = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	triangulo(a, b, c, cor, uvs[0], uvs[1], uvs[2])
	triangulo(a, c, d, cor, uvs[0], uvs[2], uvs[3])


## Caixa centrada em `centro`, com rotação em graus. `cor_topo` opcional pinta a face de cima.
func caixa(centro: Vector3, tamanho: Vector3, cor: Color, rotacao := Vector3.ZERO, cor_topo := Color(0, 0, 0, 0)) -> void:
	var t := Transform3D(Basis.from_euler(rotacao * (PI / 180.0)), centro)
	if _caixa_do_molde(t, tamanho, cor, cor_topo if cor_topo.a > 0.0 else cor):
		return
	var h := tamanho * 0.5
	var v := [
		t * Vector3(-h.x, -h.y, -h.z), t * Vector3(h.x, -h.y, -h.z), t * Vector3(h.x, -h.y, h.z), t * Vector3(-h.x, -h.y, h.z),
		t * Vector3(-h.x, h.y, -h.z), t * Vector3(h.x, h.y, -h.z), t * Vector3(h.x, h.y, h.z), t * Vector3(-h.x, h.y, h.z),
	]
	var eixo_x := t.basis.x.normalized()
	var eixo_y := t.basis.y.normalized()
	var eixo_z := t.basis.z.normalized()
	var topo := cor_topo if cor_topo.a > 0.0 else cor
	quad(v[4], v[5], v[6], v[7], topo, eixo_y)
	quad(v[0], v[1], v[2], v[3], cor.darkened(0.25), -eixo_y)
	quad(v[1], v[2], v[6], v[5], cor, eixo_x)
	quad(v[0], v[3], v[7], v[4], cor, -eixo_x)
	quad(v[2], v[3], v[7], v[6], cor.darkened(0.05), eixo_z)
	quad(v[0], v[1], v[5], v[4], cor.darkened(0.05), -eixo_z)


## Caminho rápido da caixa: copia o molde com operações nativas. Falso = a caixa é espelhada, esticada, fina
## demais ou cruza dois blocos, e precisa ir face por face.
func _caixa_do_molde(t: Transform3D, tamanho: Vector3, cor: Color, topo: Color) -> bool:
	if tamanho.x < 0.002 or tamanho.y < 0.002 or tamanho.z < 0.002 or base.basis.determinant() < 0.05 or not base.basis.is_conformal():
		return false
	if _molde_v.is_empty():
		_criar_molde()
	var final := base * t
	var vertices := Transform3D(final.basis * Basis.from_scale(tamanho), final.origin) * _molde_v
	var balde := _balde
	if tamanho_bloco > 0.0:
		# Os cantos opostos do molde (e os outros) têm de cair no mesmo bloco.
		var chave := _bloco_de(vertices[0])
		for i in range(1, 36):
			if _bloco_de(vertices[i]) != chave:
				return false
		balde = _balde_do_bloco(chave)
	if material >= 0:
		cor.a = float(material) / 16.0
		topo.a = cor.a
	var cores := PackedColorArray()
	cores.resize(36)
	cores.fill(cor)
	var baixo := cor.darkened(0.25)
	var frente := cor.darkened(0.05)
	for i in 6:
		cores[i] = topo
		cores[6 + i] = baixo
		cores[24 + i] = frente
		cores[30 + i] = frente
	if rastreando:
		var quem := _quem_chamou()
		for i in range(0, 36, 3):
			rastro[chave_do_rastro(vertices[i], vertices[i + 1], vertices[i + 2])] = quem
	balde.vertices.append_array(vertices)
	balde.normais.append_array(Transform3D(final.basis.orthonormalized(), Vector3.ZERO) * _molde_n)
	balde.cores.append_array(cores)
	balde.uvs.append_array(_molde_uv)
	return true


static func _criar_molde() -> void:
	var modelo := MalhaLowPoly.new()
	# Um tico de inclinação na base obriga o caminho face por face; os valores são arredondados depois.
	modelo.base = Transform3D(Basis(Vector3(1.001, 0, 0), Vector3.UP, Vector3.BACK), Vector3.ZERO)
	modelo.caixa(Vector3.ZERO, Vector3.ONE, Color.WHITE)
	_molde_uv = modelo._balde.uvs
	_molde_n = modelo._balde.normais
	for v: Vector3 in modelo._balde.vertices:
		_molde_v.append(v.snappedf(0.5))


## Caixa que liga dois pontos (útil para membros, canos, vigas).
func viga(de: Vector3, ate: Vector3, espessura: Vector2, cor: Color) -> void:
	var direcao := ate - de
	var comprimento := direcao.length()
	if comprimento < 0.001:
		return
	var eixo_y := direcao / comprimento
	var auxiliar := Vector3.UP if abs(eixo_y.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var eixo_x := auxiliar.cross(eixo_y).normalized()
	var eixo_z := eixo_x.cross(eixo_y).normalized()
	var t := Transform3D(Basis(eixo_x, eixo_y, eixo_z), (de + ate) * 0.5)
	var h := Vector3(espessura.x, comprimento, espessura.y) * 0.5
	var antigo := base
	base = base * t
	caixa(Vector3.ZERO, h * 2.0, cor)
	base = antigo


## Cilindro (ou cone/tronco se raio_topo diferir) com poucos lados.
func cilindro(centro_base: Vector3, raio: float, altura: float, lados: int, cor: Color,
		rotacao := Vector3.ZERO, raio_topo: float = -1.0, tampas := true) -> void:
	if raio_topo < 0.0:
		raio_topo = raio
	var t := Transform3D(Basis.from_euler(rotacao * (PI / 180.0)), centro_base)
	var baixo: Array[Vector3] = []
	var cima: Array[Vector3] = []
	for i in lados:
		var angulo := TAU * float(i) / float(lados)
		var direcao := Vector3(cos(angulo), 0.0, sin(angulo))
		baixo.append(t * (direcao * raio))
		cima.append(t * (direcao * raio_topo + Vector3(0, altura, 0)))
	var centro_baixo := t * Vector3.ZERO
	var centro_cima := t * Vector3(0, altura, 0)
	for i in lados:
		var j := (i + 1) % lados
		var meio := (baixo[i] + baixo[j] + cima[i] + cima[j]) * 0.25
		quad(baixo[i], baixo[j], cima[j], cima[i], cor, meio - (centro_baixo + centro_cima) * 0.5)
		if tampas:
			_triangulo_orientado(centro_cima, cima[i], cima[j], cor, t.basis.y)
			_triangulo_orientado(centro_baixo, baixo[i], baixo[j], cor.darkened(0.2), -t.basis.y)


## Tubo (anel com espessura): parede externa, parede interna e as duas coroas.
## Eixo = Y local (use `rotacao` em graus para deitar). Bom para rodas, rolamentos e canos.
func tubo(centro_base: Vector3, raio_externo: float, raio_interno: float, altura: float, lados: int, cor: Color,
		rotacao := Vector3.ZERO, cor_coroa := Color(0, 0, 0, 0)) -> void:
	var t := Transform3D(Basis.from_euler(rotacao * (PI / 180.0)), centro_base)
	var coroa := cor_coroa if cor_coroa.a > 0.0 else cor
	var eixo := t.basis.y
	for i in lados:
		var a0 := TAU * float(i) / float(lados)
		var a1 := TAU * float(i + 1) / float(lados)
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var fb0 := t * (d0 * raio_externo)
		var fb1 := t * (d1 * raio_externo)
		var fc0 := t * (d0 * raio_externo + Vector3(0, altura, 0))
		var fc1 := t * (d1 * raio_externo + Vector3(0, altura, 0))
		var db0 := t * (d0 * raio_interno)
		var db1 := t * (d1 * raio_interno)
		var dc0 := t * (d0 * raio_interno + Vector3(0, altura, 0))
		var dc1 := t * (d1 * raio_interno + Vector3(0, altura, 0))
		var radial := t.basis * ((d0 + d1) * 0.5)
		quad(fb0, fb1, fc1, fc0, cor, radial)
		quad(db0, db1, dc1, dc0, cor.darkened(0.35), -radial)
		quad(fc0, fc1, dc1, dc0, coroa, eixo)
		quad(fb0, fb1, db1, db0, coroa.darkened(0.15), -eixo)


## Esfera low-poly (útil para cabeças, pústulas, olhos).
func esfera(centro: Vector3, raio: Vector3, cor: Color, segmentos_h: int = 6, segmentos_v: int = 4) -> void:
	for v in segmentos_v:
		var lat0 := PI * (float(v) / segmentos_v) - PI * 0.5
		var lat1 := PI * (float(v + 1) / segmentos_v) - PI * 0.5
		for h in segmentos_h:
			var lon0 := TAU * float(h) / segmentos_h
			var lon1 := TAU * float(h + 1) / segmentos_h
			var p00 := centro + _ponto_esfera(lat0, lon0) * raio
			var p01 := centro + _ponto_esfera(lat0, lon1) * raio
			var p10 := centro + _ponto_esfera(lat1, lon0) * raio
			var p11 := centro + _ponto_esfera(lat1, lon1) * raio
			var meio := (p00 + p01 + p10 + p11) * 0.25 - centro
			if v == 0:
				_triangulo_orientado(p00, p10, p11, cor, meio)
			elif v == segmentos_v - 1:
				_triangulo_orientado(p00, p01, p10, cor, meio)
			else:
				quad(p00, p01, p11, p10, cor, meio)


func _ponto_esfera(latitude: float, longitude: float) -> Vector3:
	return Vector3(cos(latitude) * cos(longitude), sin(latitude), cos(latitude) * sin(longitude))


func _triangulo_orientado(a: Vector3, b: Vector3, c: Vector3, cor: Color, normal: Vector3) -> void:
	if (b - a).cross(c - a).dot(normal) < 0.0:
		triangulo(a, c, b, cor)
	else:
		triangulo(a, b, c, cor)


## Extrusão de um perfil 2D (pontos (z, y) no plano lateral) ao longo do eixo X.
## O perfil deve ser "estrelado" a partir do primeiro ponto (rampas, funbox, degraus).
## Usado para rampas, quarter pipes e qualquer obstáculo de perfil constante.
func prisma(perfil: PackedVector2Array, largura: float, cor: Color, transformacao := Transform3D.IDENTITY,
		cor_superficie := Color(0, 0, 0, 0)) -> void:
	var n := perfil.size()
	if n < 3:
		return
	var esquerda: Array[Vector3] = []
	var direita: Array[Vector3] = []
	var centro := Vector2.ZERO
	for p in perfil:
		centro += p
	centro /= n
	for p in perfil:
		esquerda.append(transformacao * Vector3(-largura * 0.5, p.y, p.x))
		direita.append(transformacao * Vector3(largura * 0.5, p.y, p.x))
	var eixo_x := transformacao.basis.x.normalized()
	# Tampas laterais (leque a partir do primeiro ponto).
	for i in range(1, n - 1):
		_triangulo_orientado(esquerda[0], esquerda[i], esquerda[i + 1], cor.darkened(0.15), -eixo_x)
		_triangulo_orientado(direita[0], direita[i], direita[i + 1], cor.darkened(0.15), eixo_x)
	# Faces ao longo do perfil: a normal externa de cada aresta depende do sentido do polígono.
	var area := 0.0
	for i in n:
		var j := (i + 1) % n
		area += perfil[i].x * perfil[j].y - perfil[j].x * perfil[i].y
	var sentido := 1.0 if area > 0.0 else -1.0
	for i in n:
		var j := (i + 1) % n
		var aresta := perfil[j] - perfil[i]
		var normal_2d := Vector2(aresta.y, -aresta.x) * sentido
		var normal := transformacao.basis * Vector3(0.0, normal_2d.y, normal_2d.x)
		var face_para_cima := normal_2d.y > 0.3
		var cor_face := cor_superficie if (face_para_cima and cor_superficie.a > 0.0) else cor
		quad(esquerda[i], esquerda[j], direita[j], direita[i], cor_face, normal)
