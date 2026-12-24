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

## Largura do truck sozinho (de roda a roda) e distância da chapa ao eixo.
const LARGURA_DO_TRUCK := 0.28
const ALTURA_DO_TRUCK := 0.088


## Um truck visto como peça solta: base em cima (y = 0), eixo ao longo de X, com porcas nas pontas.
static func _truck(comp: DadosDoComponente) -> Node3D:
	var raiz := Node3D.new()
	var m := MalhaLowPoly.new()
	var eixo := -ALTURA_DO_TRUCK
	TrucksERodas.truck(m, comp.formato if comp else "", Vector3.ZERO, eixo, LARGURA_DO_TRUCK, 1.0,
		comp.cor_primaria if comp else METAL_CLARO, comp.cor_secundaria if comp else Color(0.3, 0.3, 0.32))
	for lado: float in [-1.0, 1.0]:
		m.cilindro(Vector3(lado * (LARGURA_DO_TRUCK * 0.46 + 0.012) + 0.005, eixo, 0), 0.0105, 0.01, 6, METAL_ESCURO, Vector3(0, 0, 90))
	var instancia := _instancia(raiz, m.construir(), Materiais.personagem(), "Trucks")
	if comp and comp.brilho:
		instancia.set_instance_shader_parameter("brilho_extra", 0.5)
	if PecasVivas.precisa(comp, null):
		PecasVivas.criar(raiz, comp, null, [[Vector3.ZERO, eixo, LARGURA_DO_TRUCK, 1.0]], [])
	return raiz


# --- Roda -----------------------------------------------------------------------------

## Uma roda com o rolamento encaixado. Eixo = X, face de fora em −X (a que a vitrine mostra primeiro).
static func _roda(comp: DadosDoComponente, rolamento: DadosDoComponente) -> Node3D:
	var raiz := Node3D.new()
	var formato := comp.formato if comp else ""
	var m := MalhaLowPoly.new()
	TrucksERodas.roda(m, formato, Vector3.ZERO, -1.0, comp.cor_primaria if comp else Color(0.92, 0.9, 0.84), comp.cor_secundaria if comp else Color(0.5, 0.5, 0.5), 18)
	var instancia := _instancia(raiz, m.construir(), Materiais.personagem(), "Rodas")
	if comp and comp.brilho:
		instancia.set_instance_shader_parameter("brilho_extra", 0.7)
	# O rolamento equipado aparece no miolo (dos dois lados; na roda redonda, só atrás).
	for lado: float in [-1.0, 1.0]:
		if lado < 0.0 and formato in TrucksERodas.ESFERICAS:
			continue
		var rol := _rolamento(rolamento, false)
		rol.scale = Vector3.ONE * 1.1
		rol.rotation_degrees = Vector3(0, 90.0 * lado, 0)
		rol.position = Vector3(lado * 0.0255, 0, 0)
		raiz.add_child(rol)
	if PecasVivas.precisa(null, comp):
		PecasVivas.criar(raiz, null, comp, [], [[Vector3.ZERO, -1.0]])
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
