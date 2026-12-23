class_name PecasDoSkate
## Modelos 3D de UMA peça do skate, sozinha, para a vitrine da garagem: o shape inteiro
## (lixa em cima, estampa embaixo), um truck completo (base, parafusos, kingpin, borrachas,
## hanger, eixo e porcas), uma roda (com chanfro e o rolamento encaixado) e um rolamento
## (capa colorida de um lado e esferas à mostra do outro).
##
## Tudo em escala real (metros) e centrado na origem: a vitrine ajusta o tamanho na tela.

const METAL_ESCURO := Color(0.16, 0.16, 0.18)
const METAL_CLARO := Color(0.78, 0.79, 0.82)
const COR_BORRACHA := Color(1.0, 0.78, 0.16)


## Monta a peça `id` do `tipo`. `pecas` traz as outras peças equipadas: a roda mostra o rolamento no miolo, o
## shape vem com a lixa e a lixa aparece colada no shape.
static func construir(tipo: String, id: String, pecas: Dictionary = {}) -> Node3D:
	var comp: DadosDoComponente = BancoDeDados.componente(StringName(id))
	var raiz: Node3D
	match tipo:
		"deck":
			raiz = _shape(id, pecas.get("lixa", "lixa_preta"))
		"lixa":
			raiz = _shape(pecas.get("deck", "deck_basico"), id)
		"trucks":
			raiz = _truck(comp)
		"rodas":
			raiz = _roda(comp, BancoDeDados.componente(StringName(pecas.get("rolamentos", "rol_basico"))))
		"rolamentos":
			raiz = _rolamento(comp)
		_:
			raiz = ConstrutorDeSkate.construir(pecas)
	raiz.name = "Peca_" + tipo
	return raiz


## Caixa que envolve todas as malhas do nó (no espaço do próprio nó).
static func caixa_envolvente(raiz: Node3D) -> AABB:
	var caixa := AABB()
	var primeira := true
	for filho in raiz.find_children("*", "MeshInstance3D", true, false):
		var instancia := filho as MeshInstance3D
		if instancia.mesh == null:
			continue
		var t := raiz.global_transform.affine_inverse() * instancia.global_transform if raiz.is_inside_tree() \
			else _transformacao_relativa(raiz, instancia)
		var parte := t * instancia.mesh.get_aabb()
		caixa = parte if primeira else caixa.merge(parte)
		primeira = false
	return caixa


static func _transformacao_relativa(raiz: Node3D, no: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var atual: Node = no
	while atual != null and atual != raiz:
		if atual is Node3D:
			t = (atual as Node3D).transform * t
		atual = atual.get_parent()
	return t


# --- Shape ----------------------------------------------------------------------------

static func _shape(id: String, lixa: String) -> Node3D:
	var raiz := Node3D.new()
	ConstrutorDeSkate.por_shape(raiz, BancoDeDados.componente(StringName(id)), lixa)
	return raiz


# --- Truck ----------------------------------------------------------------------------

## Um truck visto como peça solta: base em cima (y = 0), eixo ao longo de X.
static func _truck(comp: DadosDoComponente) -> Node3D:
	var raiz := Node3D.new()
	var cor := comp.cor_primaria if comp else METAL_CLARO
	var cor_base := comp.cor_secundaria if comp else Color(0.3, 0.3, 0.32)
	var m := MalhaLowPoly.new()
	# Base (baseplate) com os quatro parafusos.
	m.caixa(Vector3(0, -0.006, 0), Vector3(0.088, 0.012, 0.112), cor_base)
	m.caixa(Vector3(0, -0.016, -0.012), Vector3(0.05, 0.012, 0.06), cor_base.darkened(0.1))
	for x: float in [-0.03, 0.03]:
		for z: float in [-0.042, 0.042]:
			m.cilindro(Vector3(x, 0.0, z), 0.0065, 0.004, 6, METAL_ESCURO)
	# Copo do pivô (numa ponta) e braço do pivô do hanger.
	m.cilindro(Vector3(0, -0.034, 0.034), 0.011, 0.022, 8, cor_base.darkened(0.2))
	m.viga(Vector3(0, -0.052, -0.006), Vector3(0, -0.032, 0.034), Vector2(0.016, 0.014), cor)
	# Kingpin inclinado (na outra ponta), com borrachas, arruela e porca ao longo dele.
	var giro := Vector3(-160, 0, 0)
	m.cilindro(_no_kingpin(0.0), 0.0055, 0.09, 6, METAL_CLARO, giro)
	m.cilindro(_no_kingpin(0.002), 0.015, 0.02, 10, COR_BORRACHA, giro)
	m.cilindro(_no_kingpin(0.064), 0.013, 0.012, 10, COR_BORRACHA.darkened(0.15), giro)
	m.cilindro(_no_kingpin(0.076), 0.012, 0.003, 10, METAL_CLARO, giro)
	m.cilindro(_no_kingpin(0.079), 0.008, 0.007, 6, METAL_ESCURO, giro)
	# Hanger: miolo largo e braços afinando até o eixo.
	m.caixa(Vector3(0, -0.06, -0.02), Vector3(0.07, 0.034, 0.044), cor)
	m.caixa(Vector3(0, -0.042, -0.02), Vector3(0.05, 0.01, 0.034), cor.lightened(0.12))
	match comp.formato if comp else "":
		"corneta":
			for x: float in [-0.055, 0.055]:
				m.cilindro(Vector3(x, -0.058, -0.03), 0.012, 0.075, 10, cor.lightened(0.1), Vector3(-90, 0, 0), 0.036)
				m.cilindro(Vector3(x, -0.058, -0.104), 0.03, 0.002, 10, cor_base, Vector3(-90, 0, 0))
		"latinha":
			for x: float in [-0.055, 0.055]:
				m.cilindro(Vector3(x + 0.036, -0.066, -0.02), 0.031, 0.072, 12, cor, Vector3(0, 0, 90))
				m.cilindro(Vector3(x + 0.038, -0.066, -0.02), 0.027, 0.076, 12, cor_base, Vector3(0, 0, 90))
				m.caixa(Vector3(x, -0.034, -0.02), Vector3(0.03, 0.003, 0.03), Color(0.95, 0.95, 0.9))
		"brasa":
			for i in 5:
				m.caixa(Vector3(-0.09 + i * 0.045, -0.05 - 0.012 * absf(i - 2.0) * 0.6, -0.02), Vector3(0.024, 0.03, 0.05), Color(1.0, 0.8, 0.3) if i % 2 == 0 else cor_base, Vector3(0, 18 * i, 28))
	for lado: float in [-1.0, 1.0]:
		m.viga(Vector3(lado * 0.03, -0.062, -0.02), Vector3(lado * 0.108, -0.076, -0.02), Vector2(0.028, 0.026), cor)
		m.viga(Vector3(lado * 0.03, -0.049, -0.02), Vector3(lado * 0.1, -0.067, -0.02), Vector2(0.016, 0.01), cor.lightened(0.18))
	# Eixo e porcas.
	m.cilindro(Vector3(0.14, -0.078, -0.02), 0.0045, 0.28, 6, METAL_CLARO, Vector3(0, 0, 90))
	for lado: float in [-1.0, 1.0]:
		m.cilindro(Vector3(lado * 0.128, -0.078, -0.02), 0.0085, 0.01, 6, METAL_ESCURO, Vector3(0, 0, -90.0 * lado))
		m.tubo(Vector3(lado * 0.112, -0.078, -0.02), 0.007, 0.0045, 0.003, 8, METAL_CLARO, Vector3(0, 0, -90.0 * lado))
	var instancia := _instancia(raiz, m.construir(), Materiais.personagem(), "Trucks")
	if comp and comp.brilho:
		instancia.set_instance_shader_parameter("brilho_extra", 0.6)
	return raiz


## Ponto ao longo do kingpin (sai da base e desce inclinado para longe do pivô).
static func _no_kingpin(distancia: float) -> Vector3:
	return Vector3(0, -0.012, -0.02) + Vector3(0, -0.94, -0.342) * distancia


# --- Roda -----------------------------------------------------------------------------

## Uma roda com chanfro nas bordas, miolo rebaixado e o rolamento encaixado. Eixo = X.
static func _roda(comp: DadosDoComponente, rolamento: DadosDoComponente) -> Node3D:
	var raiz := Node3D.new()
	var cor := comp.cor_primaria if comp else Color(0.92, 0.9, 0.84)
	var raio := 0.05
	var largura := 0.052
	var chanfro := 0.007
	var lados := 18
	var m := MalhaLowPoly.new()
	# Banda de rodagem (meio) e chanfros (cones curtos) dos dois lados.
	m.cilindro(Vector3(largura * 0.5 - chanfro, 0, 0), raio, largura - chanfro * 2.0, lados, cor, Vector3(0, 0, 90), -1.0, false)
	m.cilindro(Vector3(largura * 0.5, 0, 0), raio - chanfro, chanfro, lados, cor.darkened(0.06), Vector3(0, 0, 90), raio, false)
	m.cilindro(Vector3(-largura * 0.5, 0, 0), raio - chanfro, chanfro, lados, cor.darkened(0.06), Vector3(0, 0, -90), raio, false)
	# Faces laterais (coroas) com um friso e o miolo (core) rebaixado.
	for lado: float in [-1.0, 1.0]:
		var x := lado * largura * 0.5
		m.tubo(Vector3(x, 0, 0), raio - chanfro, 0.024, 0.0015, lados, cor.darkened(0.12), Vector3(0, 0, -90.0 * lado))
		m.tubo(Vector3(x + lado * 0.0015, 0, 0), 0.031, 0.028, 0.0012, lados, cor.lightened(0.25), Vector3(0, 0, -90.0 * lado))
		m.tubo(Vector3(x - lado * 0.004, 0, 0), 0.024, 0.0115, 0.004, lados, cor.darkened(0.3), Vector3(0, 0, -90.0 * lado))
	match comp.formato if comp else "":
		"vinil":
			for i in 3:
				m.tubo(Vector3(-0.018 + i * 0.012, 0, 0), raio + 0.002, raio - 0.004, 0.005, lados, cor.lightened(0.18), Vector3(0, 0, 90))
			for lado: float in [-1.0, 1.0]:
				m.tubo(Vector3(lado * (largura * 0.5 + 0.0016), 0, 0), 0.026, 0.0115, 0.0012, lados, comp.cor_secundaria, Vector3(0, 0, -90.0 * lado))
		"tampinha":
			for i in 16:
				var a := TAU * i / 16.0
				m.caixa(Vector3(0, cos(a), sin(a)) * raio, Vector3(largura * 0.94, 0.01, 0.01), cor.lightened(0.12), Vector3(rad_to_deg(a), 0, 0))
			for lado: float in [-1.0, 1.0]:
				m.tubo(Vector3(lado * (largura * 0.5 + 0.0012), 0, 0), 0.034, 0.0115, 0.0012, lados, comp.cor_secundaria, Vector3(0, 0, -90.0 * lado))
		"fogo":
			for lado: float in [-1.0, 1.0]:
				for i in 6:
					var a := TAU * i / 6.0
					m.caixa(Vector3(lado * (largura * 0.5 + 0.001), cos(a) * 0.034, sin(a) * 0.034), Vector3(0.004, 0.02, 0.008), Color(1.0, 0.92, 0.5), Vector3(rad_to_deg(a) + 25.0, 0, 0))
	var material: Material = Materiais.personagem()
	if comp and comp.brilho:
		material = Materiais.brilhante(cor, 2.0)
	_instancia(raiz, m.construir(), material, "Rodas")
	# O rolamento equipado aparece no miolo (dos dois lados).
	for lado: float in [-1.0, 1.0]:
		var rol := _rolamento(rolamento, false)
		rol.scale = Vector3.ONE * 0.98
		rol.rotation_degrees = Vector3(0, 90.0 * lado, 0)
		rol.position = Vector3(lado * (largura * 0.5 - 0.0075), 0, 0)
		raiz.add_child(rol)
	return raiz


# --- Rolamento ------------------------------------------------------------------------

## Um rolamento 608 (22 mm): anel externo, anel interno, capa colorida na frente (+Z) e, se
## `mostrar_esferas`, a parte de trás aberta com as esferas e a gaiola. Eixo = Z.
static func _rolamento(comp: DadosDoComponente, mostrar_esferas := true) -> Node3D:
	var raiz := Node3D.new()
	var cor := comp.cor_primaria if comp else Color(0.6, 0.6, 0.62)
	var largura := 0.007
	var lados := 16
	var giro := Vector3(90, 0, 0)
	var m := MalhaLowPoly.new()
	m.tubo(Vector3(0, 0, -largura * 0.5), 0.011, 0.0094, largura, lados, METAL_CLARO, giro)
	m.tubo(Vector3(0, 0, -largura * 0.5), 0.0058, 0.004, largura, lados, METAL_CLARO.darkened(0.08), giro)
	# Capa (shield) colorida, com um friso.
	m.tubo(Vector3(0, 0, largura * 0.5 - 0.0012), 0.0094, 0.0058, 0.0008, lados, cor, giro)
	m.tubo(Vector3(0, 0, largura * 0.5 - 0.0006), 0.0082, 0.0076, 0.0004, lados, cor.lightened(0.35), giro)
	if mostrar_esferas:
		# Trás aberta: sete esferas e a gaiola.
		for i in 7:
			var angulo := TAU * float(i) / 7.0
			var centro := Vector3(cos(angulo), sin(angulo), 0) * 0.0076 + Vector3(0, 0, -0.0008)
			m.esfera(centro, Vector3.ONE * 0.0019, METAL_CLARO.lightened(0.1), 6, 4)
		m.tubo(Vector3(0, 0, -0.0012), 0.0088, 0.0064, 0.0008, lados, METAL_ESCURO.lightened(0.2), giro)
	else:
		m.tubo(Vector3(0, 0, -largura * 0.5 + 0.0004), 0.0094, 0.0058, 0.0008, lados, cor.darkened(0.2), giro)
	var instancia := _instancia(raiz, m.construir(), Materiais.personagem(), "Rolamentos")
	if comp and comp.brilho:
		instancia.set_instance_shader_parameter("brilho_extra", 1.0)
	return raiz


static func _instancia(pai: Node3D, malha: Mesh, material: Material, nome: String) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	instancia.name = nome
	instancia.mesh = malha
	instancia.material_override = material
	pai.add_child(instancia)
	return instancia
