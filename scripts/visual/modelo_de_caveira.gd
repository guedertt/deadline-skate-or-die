class_name ModeloDeCaveira
## Caveira low-poly do contador de abates (par da latinha 3D): crânio facetado de papel com
## contorno preto, órbitas fundas, nariz em triângulo, rachadura e uma mandíbula solta que bate
## os dentes. Montada por peças (malhas simples) para ficar com cara de carimbo de zine em 3D.

const COR_OSSO := Color(0.93, 0.9, 0.8)
const COR_BURACO := Color(0.03, 0.03, 0.03)


## Caveira pronta; a mandíbula fica no filho "Mandibula" (para animar).
static func criar(escala := 1.0) -> Node3D:
	var raiz := Node3D.new()
	raiz.name = "Caveira"
	raiz.scale = Vector3.ONE * escala
	var osso := _material_osso()
	var buraco := _material_buraco()
	# Crânio: esfera de poucas faces, um pouco achatada nas laterais.
	var cranio := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.3
	esfera.height = 0.56
	esfera.radial_segments = 9
	esfera.rings = 5
	cranio.mesh = esfera
	cranio.scale = Vector3(0.94, 1.0, 1.0)
	cranio.material_override = osso
	raiz.add_child(cranio)
	# Maçãs do rosto (bloco por baixo do crânio).
	var face := MeshInstance3D.new()
	var bloco := BoxMesh.new()
	bloco.size = Vector3(0.36, 0.15, 0.3)
	face.mesh = bloco
	face.position = Vector3(0, -0.2, 0.05)
	face.material_override = osso
	raiz.add_child(face)
	# Órbitas (fundas e um pouco tortas, uma maior que a outra).
	for lado in [[-1.0, 0.082, 0.06], [1.0, 0.072, -0.08]]:
		var olho := MeshInstance3D.new()
		var bola := SphereMesh.new()
		bola.radius = float(lado[1])
		bola.height = float(lado[1]) * 2.0
		bola.radial_segments = 6
		bola.rings = 3
		olho.mesh = bola
		olho.position = Vector3(0.11 * float(lado[0]), -0.04, 0.245)
		olho.rotation.z = float(lado[2])
		olho.scale = Vector3(1.0, 0.92, 0.55)
		olho.material_override = buraco
		raiz.add_child(olho)
	# Nariz: triângulo de ponta para cima.
	var nariz := MeshInstance3D.new()
	var prisma := PrismMesh.new()
	prisma.size = Vector3(0.07, 0.07, 0.03)
	nariz.mesh = prisma
	nariz.position = Vector3(0, -0.14, 0.2)
	nariz.material_override = buraco
	raiz.add_child(nariz)
	# Rachadura na testa (dois traços em zigue-zague).
	for traco in [[Vector3(0.06, 0.17, 0.235), 0.5], [Vector3(0.085, 0.11, 0.25), -0.4]]:
		var r := MeshInstance3D.new()
		var fio := BoxMesh.new()
		fio.size = Vector3(0.018, 0.075, 0.02)
		r.mesh = fio
		r.position = traco[0]
		r.rotation.z = float(traco[1])
		r.material_override = buraco
		raiz.add_child(r)
	# Mandíbula solta (pivô atrás, perto da orelha) com os dentes.
	var mandibula := Node3D.new()
	mandibula.name = "Mandibula"
	mandibula.position = Vector3(0, -0.26, -0.02)
	raiz.add_child(mandibula)
	var queixo := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.3, 0.09, 0.26)
	queixo.mesh = caixa
	queixo.position = Vector3(0, -0.05, 0.08)
	queixo.material_override = osso
	mandibula.add_child(queixo)
	for x in [-0.08, -0.027, 0.027, 0.08]:
		var vao := MeshInstance3D.new()
		var linha := BoxMesh.new()
		linha.size = Vector3(0.014, 0.13, 0.02)
		vao.mesh = linha
		vao.position = Vector3(x, 0.01, 0.205)
		vao.material_override = buraco
		mandibula.add_child(vao)
	return raiz


static var _osso: StandardMaterial3D
static var _buraco: StandardMaterial3D


static func _material_osso() -> StandardMaterial3D:
	if _osso:
		return _osso
	_osso = StandardMaterial3D.new()
	_osso.albedo_color = COR_OSSO
	_osso.roughness = 0.85
	_osso.next_pass = ModeloDeLatinha.material_de_contorno(0.022)
	return _osso


static func _material_buraco() -> StandardMaterial3D:
	if _buraco:
		return _buraco
	_buraco = StandardMaterial3D.new()
	_buraco.albedo_color = COR_BURACO
	_buraco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _buraco
