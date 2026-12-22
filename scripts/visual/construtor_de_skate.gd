class_name ConstrutorDeSkate
## Monta o modelo 3D do skate a partir das peças equipadas (shape, trucks, rodas, rolamentos).
## A aparência muda de verdade ao trocar de peça: formato e estampa do shape, cor dos trucks,
## cor/brilho das rodas e cor dos rolamentos.
##
## Origem do modelo: centro do skate, no nível do chão (base das rodas). Eixo longo = Z.

const ALTURA_SHAPE := 0.15
const RAIO_RODA := 0.05


static func construir(pecas: Dictionary) -> Node3D:
	var deck: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("deck", "deck_basico")))
	var trucks: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("trucks", "trucks_basico")))
	var rodas: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("rodas", "rodas_basicas")))
	var rolamentos: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("rolamentos", "rol_basico")))

	var raiz := Node3D.new()
	raiz.name = "Skate"

	var formato := deck.formato if deck else "popsicle"
	var comprimento := 0.95
	var largura := 0.27
	var kick_nose := 14.0
	var kick_tail := 16.0
	match formato:
		"old_school":
			largura = 0.32
			kick_nose = 6.0
			kick_tail = 20.0
		"cruiser":
			comprimento = 0.88
			largura = 0.29
			kick_nose = 4.0
			kick_tail = 12.0

	var cor1 := deck.cor_primaria if deck else Color(0.5, 0.4, 0.3)
	var cor2 := deck.cor_secundaria if deck else Color(0.9, 0.5, 0.1)
	var estampa := deck.estampa if deck else "listras"

	# Corpo do shape (lixa em cima, bordas na cor do shape) e estampa embaixo (textura).
	var corpo := MalhaLowPoly.new()
	var grafismo := MalhaLowPoly.new()
	var espessura := 0.025
	var meio := comprimento * 0.62
	var ponta := (comprimento - meio) * 0.5
	var cor_lixa := Color(0.10, 0.10, 0.11)
	var segmentos := [
		# [centro z, comprimento, ângulo de kick, v inicial, v final]
		[-(meio * 0.5 + ponta * 0.5), ponta, kick_tail, 0.0, 0.19],
		[0.0, meio, 0.0, 0.19, 0.81],
		[meio * 0.5 + ponta * 0.5, ponta, -kick_nose, 0.81, 1.0],
	]
	for s in segmentos:
		var centro_z: float = s[0]
		var comp_seg: float = s[1]
		var angulo: float = s[2]
		var t := Transform3D.IDENTITY
		if angulo != 0.0:
			var borda_z := signf(centro_z) * meio * 0.5
			var pivo := Vector3(0, ALTURA_SHAPE, borda_z)
			t = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(angulo)), Vector3.ZERO)
			t.origin = pivo + t.basis * Vector3(0, 0, centro_z - borda_z)
		else:
			t.origin = Vector3(0, ALTURA_SHAPE, centro_z)
		var largura_seg := largura * (0.86 if angulo != 0.0 else 1.0)
		corpo.base = t
		corpo.caixa(Vector3(0, 0, 0), Vector3(largura_seg, espessura, comp_seg), cor1.darkened(0.2), Vector3.ZERO, cor_lixa)
		grafismo.base = t
		var h := Vector3(largura_seg * 0.5, -espessura * 0.5 - 0.002, comp_seg * 0.5)
		var v0: float = s[3]
		var v1: float = s[4]
		grafismo.quad(Vector3(-h.x, h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z),
			Color.WHITE, Vector3.DOWN,
			PackedVector2Array([Vector2(0, v0), Vector2(1, v0), Vector2(1, v1), Vector2(0, v1)]))
	_adicionar_instancia(raiz, corpo.construir(), Materiais.personagem(), "Shape")
	var textura := EstampasDeSkate.gerar(estampa, cor1, cor2)
	_adicionar_instancia(raiz, grafismo.construir(), Materiais.com_textura(textura), "Estampa")

	# Trucks.
	var cor_truck := trucks.cor_primaria if trucks else Color(0.6, 0.6, 0.62)
	var cor_base_truck := trucks.cor_secundaria if trucks else Color(0.3, 0.3, 0.3)
	var malha_trucks := MalhaLowPoly.new()
	for z in [-meio * 0.36, meio * 0.36]:
		malha_trucks.caixa(Vector3(0, ALTURA_SHAPE - 0.03, z), Vector3(0.09, 0.025, 0.11), cor_base_truck)
		malha_trucks.caixa(Vector3(0, ALTURA_SHAPE - 0.065, z), Vector3(0.05, 0.05, 0.05), cor_truck)
		malha_trucks.caixa(Vector3(0, RAIO_RODA + 0.005, z), Vector3(largura * 0.95, 0.035, 0.04), cor_truck)
	var instancia_trucks := _adicionar_instancia(raiz, malha_trucks.construir(), Materiais.personagem(), "Trucks")
	if trucks and trucks.brilho:
		instancia_trucks.set_instance_shader_parameter("brilho_extra", 0.6)

	# Rodas e rolamentos.
	var cor_roda := rodas.cor_primaria if rodas else Color(0.9, 0.9, 0.85)
	var cor_rolamento := rolamentos.cor_primaria if rolamentos else Color(0.6, 0.6, 0.6)
	var malha_rodas := MalhaLowPoly.new()
	var malha_rolamentos := MalhaLowPoly.new()
	for z in [-meio * 0.36, meio * 0.36]:
		for lado in [-1.0, 1.0]:
			var x: float = lado * largura * 0.46
			# Cilindro girado 90° em Z cresce para -X a partir da base: roda centrada em x e
			# rolamento aparecendo na face de fora (dos dois lados).
			malha_rodas.cilindro(Vector3(x + 0.025, RAIO_RODA, z), RAIO_RODA, 0.05, 8, cor_roda, Vector3(0, 0, 90))
			malha_rolamentos.cilindro(Vector3(x + lado * 0.022 + 0.006, RAIO_RODA, z), RAIO_RODA * 0.45, 0.012, 6, cor_rolamento, Vector3(0, 0, 90))
	var material_rodas: Material = Materiais.personagem()
	if rodas and rodas.brilho:
		material_rodas = Materiais.brilhante(cor_roda, 2.0)
	_adicionar_instancia(raiz, malha_rodas.construir(), material_rodas, "Rodas")
	var instancia_rol := _adicionar_instancia(raiz, malha_rolamentos.construir(), Materiais.personagem(), "Rolamentos")
	if rolamentos and rolamentos.brilho:
		instancia_rol.set_instance_shader_parameter("brilho_extra", 1.0)
	return raiz


static func _adicionar_instancia(pai: Node3D, malha: Mesh, material: Material, nome: String) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	instancia.name = nome
	instancia.mesh = malha
	instancia.material_override = material
	pai.add_child(instancia)
	return instancia


## Peças atualmente equipadas no salvamento.
static func pecas_equipadas() -> Dictionary:
	var pecas := {}
	for tipo in Constantes.ORDEM_TIPOS_COMPONENTE:
		pecas[tipo] = Salvamento.peca_equipada(tipo)
	return pecas
