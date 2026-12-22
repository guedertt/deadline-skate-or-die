class_name ModeloDeLatinha
## Latinha de refrigerante amassada (a moeda do jogo): malha low-poly gerada por código, com
## cores por vértice (corpo verde ácido, faixa preta, tampa e fundo de alumínio) e contorno preto
## opcional (casco invertido). Usada no item coletável, no contador do HUD e nas telas.

const LADOS := 10
const ALTURA := 0.5
const RAIO := 0.17
const COR_CORPO := Color(0.62, 0.95, 0.16)
const COR_FAIXA := Color(0.06, 0.06, 0.06)
const COR_METAL := Color(0.78, 0.8, 0.84)

static var _malha: ArrayMesh
static var _material: StandardMaterial3D


## Malha compartilhada (gerada uma vez).
static func malha() -> ArrayMesh:
	if _malha:
		return _malha
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Anéis de baixo para cima: (altura, fator do raio, amassado em zigue-zague, cor).
	var aneis := [
		[0.0, 0.92, 0.0, COR_METAL], [0.05, 1.0, 0.0, COR_CORPO], [0.17, 1.0, 0.05, COR_CORPO],
		[0.24, 0.84, 0.22, COR_FAIXA], [0.31, 0.92, 0.12, COR_FAIXA], [0.38, 1.0, 0.04, COR_CORPO],
		[0.45, 0.97, 0.0, COR_CORPO], [0.5, 0.86, 0.0, COR_METAL],
	]
	var pontos: Array = []
	for i in aneis.size():
		var anel: Array = aneis[i]
		var linha: Array = []
		# A parte de cima fica torta (latinha pisada de lado).
		var torto := Vector3(0.05 * float(anel[0]) / ALTURA, 0, 0)
		for k in LADOS:
			var ang := TAU * k / LADOS
			var amassado := 1.0 - float(anel[2]) * (0.5 + 0.5 * sin(ang * 3.0 + i * 1.7))
			var r := RAIO * float(anel[1]) * amassado
			linha.append(Vector3(cos(ang) * r, float(anel[0]) - ALTURA * 0.5, sin(ang) * r) + torto)
		pontos.append(linha)
	for i in aneis.size() - 1:
		for k in LADOS:
			var k2 := (k + 1) % LADOS
			var a: Vector3 = pontos[i][k]
			var b: Vector3 = pontos[i][k2]
			var c: Vector3 = pontos[i + 1][k2]
			var d: Vector3 = pontos[i + 1][k]
			var cor_baixo: Color = aneis[i][3]
			var cor_cima: Color = aneis[i + 1][3]
			_triangulo(st, a, b, c, [cor_baixo, cor_baixo, cor_cima])
			_triangulo(st, a, c, d, [cor_baixo, cor_cima, cor_cima])
	# Tampa (com o anel do lacre) e fundo.
	var topo: Array = pontos[aneis.size() - 1]
	var centro_topo := Vector3(0.05, ALTURA * 0.5 - 0.015, 0)
	var fundo: Array = pontos[0]
	var centro_fundo := Vector3(0, -ALTURA * 0.5, 0)
	for k in LADOS:
		var k2 := (k + 1) % LADOS
		_triangulo(st, centro_topo, topo[k], topo[k2], [COR_METAL, COR_METAL, COR_METAL])
		_triangulo(st, centro_fundo, fundo[k2], fundo[k], [COR_METAL, COR_METAL, COR_METAL])
	st.generate_normals()
	_malha = st.commit()
	return _malha


static func _triangulo(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, cores: Array) -> void:
	st.set_color(cores[0])
	st.add_vertex(a)
	st.set_color(cores[1])
	st.add_vertex(b)
	st.set_color(cores[2])
	st.add_vertex(c)


## Material com cor por vértice e contorno preto (casco invertido no próximo passe).
static func material(contorno := true) -> StandardMaterial3D:
	if _material and contorno:
		return _material
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.45
	m.metallic_specular = 0.7
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if contorno:
		m.next_pass = material_de_contorno(0.025)
		_material = m
	return m


static var _material_item: StandardMaterial3D


## Material do item no chão: como o normal, com um brilho verde leve (fica visível à noite).
static func material_de_item() -> StandardMaterial3D:
	if _material_item:
		return _material_item
	_material_item = material(false)
	_material_item.emission_enabled = true
	_material_item.emission = COR_CORPO
	_material_item.emission_energy_multiplier = 0.35
	_material_item.next_pass = material_de_contorno(0.025)
	return _material_item


## Contorno preto por casco invertido (usado também no mini planeta e nos ícones 3D do HUD).
static func material_de_contorno(espessura: float) -> StandardMaterial3D:
	var c := StandardMaterial3D.new()
	c.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.albedo_color = Constantes.COR_PRETO
	c.cull_mode = BaseMaterial3D.CULL_FRONT
	c.grow = true
	c.grow_amount = espessura
	return c


## Instância pronta (malha + material).
static func criar(escala := 1.0) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	instancia.mesh = malha()
	instancia.material_override = material()
	instancia.scale = Vector3.ONE * escala
	return instancia
