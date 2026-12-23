class_name ConstrutorDeSkate
## Monta o modelo 3D do skate a partir das peças equipadas (shape, lixa, trucks, rodas, rolamentos).
## A aparência muda de verdade ao trocar de peça: silhueta e estampa do shape (FormasDeShape,
## EstampasDeSkate), lixa, desenho dos trucks e das rodas e cor dos rolamentos. Shape vivo ganha o nó
## "Vida" (ShapeVivo), que mexe a estampa e as partes soltas.
##
## Origem do modelo: centro do skate, no nível do chão (base das rodas). Eixo longo = Z.

const ALTURA_SHAPE := 0.15
const RAIO_RODA := 0.05
const EIXO_DOS_TRUCKS := 0.212

static var _malhas := {}
static var _materiais := {}


static func construir(pecas: Dictionary) -> Node3D:
	var deck: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("deck", "deck_basico")))
	var raiz := Node3D.new()
	raiz.name = "Skate"
	por_shape(raiz, deck, pecas.get("lixa", "lixa_preta"))
	_por_trucks_e_rodas(raiz, pecas, deck.formato if deck else "popsicle")
	return raiz


## Shape com a estampa, a lixa, os escritos e a vida dele (usado também pela peça solta da Garagem).
static func por_shape(raiz: Node3D, deck: DadosDoComponente, lixa: String) -> void:
	if deck == null:
		deck = BancoDeDados.componente(&"deck_basico")
	raiz.set_meta("deck", String(deck.id))
	var chave := "shape_%s" % deck.id
	if not _malhas.has(chave):
		_malhas[chave] = FormasDeShape.malhas(deck.formato, deck.cor_primaria.darkened(0.2))
	var m: Dictionary = _malhas[chave]
	_adicionar_instancia(raiz, m["corpo"], Materiais.personagem(), "Shape")
	_adicionar_instancia(raiz, m["estampa"], material_da_estampa(deck), "Estampa")
	if (m["lixa"] as Mesh).get_surface_count() > 0:
		_adicionar_instancia(raiz, m["lixa"], material_da_lixa(lixa), "Lixa")
	var f := FormasDeShape.forma(deck.formato)
	for t: Array in f["textos"]:
		raiz.add_child(_escrito(t, FormasDeShape.TOPO - float(f["grossura"]) - 0.006))
	if deck.vida != "":
		var vida := ShapeVivo.new()
		vida.name = "Vida"
		raiz.add_child(vida)
		vida.montar(deck, lixa)


## Material da estampa de um shape: textura parada ou o shader que se mexe. Um por shape, reaproveitado.
static func material_da_estampa(deck: DadosDoComponente) -> Material:
	var chave := "estampa_%s_%s" % [deck.id, Salvamento.personagem_selecionado() if deck.vida == "tv" else ""]
	if not _materiais.has(chave):
		var textura := EstampasDeSkate.gerar(deck.estampa, deck.cor_primaria, deck.cor_secundaria)
		_materiais[chave] = Materiais.com_textura(textura) if deck.vida == "" else ShapeVivo.material(deck, textura)
	return _materiais[chave]


static func material_da_lixa(id: String) -> Material:
	var chave := "lixa_%s" % id
	if not _materiais.has(chave):
		var lixa: DadosDoComponente = BancoDeDados.componente(StringName(id))
		if lixa == null:
			lixa = BancoDeDados.componente(&"lixa_preta")
		var material := Materiais.com_textura(EstampasDeSkate.gerar_lixa(lixa.estampa, lixa.cor_primaria, lixa.cor_secundaria))
		if lixa.brilho:
			material.set_shader_parameter("emissao", 0.7)
		_materiais[chave] = material
	return _materiais[chave]


## Texto pintado por baixo do shape: [texto, x, z, giro, altura da letra (m), cor].
static func _escrito(t: Array, y: float) -> Label3D:
	var r := Label3D.new()
	r.text = t[0]
	r.font = TemaDaInterface.fonte_titulo()
	r.font_size = 48
	r.outline_size = 0
	r.pixel_size = float(t[4]) / 48.0
	r.modulate = t[5]
	r.shaded = true
	r.double_sided = false
	r.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	r.position = Vector3(t[1], y - (float(t[6]) if t.size() > 6 else 0.0), t[2])
	r.rotation_degrees = Vector3(90, float(t[3]), 0)
	r.visibility_range_end = 12.0
	return r


# --- Trucks, rodas e rolamentos -----------------------------------------------------------------------
static func _por_trucks_e_rodas(raiz: Node3D, pecas: Dictionary, formato: String) -> void:
	var trucks: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("trucks", "trucks_basico")))
	var rodas: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("rodas", "rodas_basicas")))
	var rolamentos: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get("rolamentos", "rol_basico")))
	var f := FormasDeShape.forma(formato)
	var largura: float = f["eixo"]
	var chave := "eixos_%s_%s_%s_%.2f_%.3f" % [trucks.id if trucks else &"", rodas.id if rodas else &"", rolamentos.id if rolamentos else &"", largura, f["grossura"]]
	if not _malhas.has(chave):
		_malhas[chave] = _malhas_dos_eixos(trucks, rodas, rolamentos, largura, FormasDeShape.TOPO - float(f["grossura"]))
	var m: Dictionary = _malhas[chave]
	var instancia_trucks := _adicionar_instancia(raiz, m["trucks"], Materiais.personagem(), "Trucks")
	if trucks and trucks.brilho:
		instancia_trucks.set_instance_shader_parameter("brilho_extra", 0.6)
	var material_rodas: Material = Materiais.personagem()
	if rodas and rodas.brilho:
		material_rodas = Materiais.brilhante(rodas.cor_primaria, 2.0)
	_adicionar_instancia(raiz, m["rodas"], material_rodas, "Rodas")
	var instancia_rol := _adicionar_instancia(raiz, m["rolamentos"], Materiais.personagem(), "Rolamentos")
	if rolamentos and rolamentos.brilho:
		instancia_rol.set_instance_shader_parameter("brilho_extra", 1.0)


static func _malhas_dos_eixos(trucks: DadosDoComponente, rodas: DadosDoComponente, rolamentos: DadosDoComponente, largura: float, baixo: float) -> Dictionary:
	var cor_truck := trucks.cor_primaria if trucks else Color(0.6, 0.6, 0.62)
	var cor_base := trucks.cor_secundaria if trucks else Color(0.3, 0.3, 0.3)
	var cor_rolamento := rolamentos.cor_primaria if rolamentos else Color(0.6, 0.6, 0.6)
	var mt := MalhaLowPoly.new()
	var mr := MalhaLowPoly.new()
	var ml := MalhaLowPoly.new()
	for z: float in [-EIXO_DOS_TRUCKS, EIXO_DOS_TRUCKS]:
		mt.caixa(Vector3(0, baixo - 0.0125, z), Vector3(0.09, 0.025, 0.11), cor_base)
		mt.viga(Vector3(0, baixo - 0.02, z), Vector3(0, RAIO_RODA, z), Vector2(0.05, 0.05), cor_truck)
		mt.caixa(Vector3(0, RAIO_RODA + 0.005, z), Vector3(largura * 0.95, 0.035, 0.04), cor_truck)
		_desenho_do_truck(mt, trucks.formato if trucks else "", z, largura, cor_truck, cor_base)
		for lado: float in [-1.0, 1.0]:
			var x := lado * largura * 0.46
			# Cilindro girado 90° em Z cresce para -X a partir da base: roda centrada em x e
			# rolamento aparecendo na face de fora (dos dois lados).
			_desenho_da_roda(mr, rodas, Vector3(x, RAIO_RODA, z))
			ml.cilindro(Vector3(x + lado * 0.022 + 0.006, RAIO_RODA, z), RAIO_RODA * 0.45, 0.012, 6, cor_rolamento, Vector3(0, 0, 90))
	return {"trucks": mt.construir(), "rodas": mr.construir(), "rolamentos": ml.construir()}


static func _desenho_do_truck(m: MalhaLowPoly, formato: String, z: float, largura: float, cor: Color, cor_base: Color) -> void:
	var fora := signf(z)
	match formato:
		"corneta":
			for x: float in [-0.055, 0.055]:
				m.cilindro(Vector3(x, RAIO_RODA + 0.02, z + fora * 0.02), 0.012, 0.07, 8, cor, Vector3(90.0 * fora, 0, 0), 0.034)
		"latinha":
			for x: float in [-0.055, 0.055]:
				m.cilindro(Vector3(x + 0.035, RAIO_RODA + 0.006, z), 0.03, 0.07, 9, cor, Vector3(0, 0, 90))
				m.cilindro(Vector3(x + 0.037, RAIO_RODA + 0.006, z), 0.026, 0.074, 9, cor_base, Vector3(0, 0, 90))
		"brasa":
			for i in 4:
				var x := lerpf(-largura * 0.36, largura * 0.36, i / 3.0)
				m.caixa(Vector3(x, RAIO_RODA + 0.02, z), Vector3(0.026, 0.026, 0.05), cor.lightened(0.25) if i % 2 == 0 else cor_base, Vector3(0, 20 * i, 25))


## Roda da montagem; vinil e tampinha têm desenho próprio. Eixo = X.
static func _desenho_da_roda(m: MalhaLowPoly, comp: DadosDoComponente, p: Vector3) -> void:
	var cor := comp.cor_primaria if comp else Color(0.9, 0.9, 0.85)
	match comp.formato if comp else "":
		"vinil":
			for d: float in [-0.012, 0.022]:
				m.cilindro(p + Vector3(d, 0, 0), RAIO_RODA, 0.012, 14, cor, Vector3(0, 0, 90))
			m.cilindro(p + Vector3(0.024, 0, 0), RAIO_RODA * 0.55, 0.05, 10, comp.cor_secundaria, Vector3(0, 0, 90))
		"tampinha":
			for i in 10:
				var a := TAU * i / 10.0
				m.caixa(p + Vector3(0, cos(a), sin(a)) * RAIO_RODA * 0.88, Vector3(0.046, 0.016, 0.016), cor, Vector3(rad_to_deg(a), 0, 0))
			m.cilindro(p + Vector3(0.024, 0, 0), RAIO_RODA * 0.84, 0.048, 10, comp.cor_secundaria, Vector3(0, 0, 90))
		"fogo":
			m.cilindro(p + Vector3(0.025, 0, 0), RAIO_RODA, 0.05, 8, cor, Vector3(0, 0, 90))
			for i in 4:
				var a := TAU * i / 4.0
				m.caixa(p + Vector3(0, cos(a), sin(a)) * RAIO_RODA * 0.72, Vector3(0.054, 0.014, 0.02), Color(1.0, 0.9, 0.4), Vector3(rad_to_deg(a), 0, 0))
		_:
			m.cilindro(p + Vector3(0.025, 0, 0), RAIO_RODA, 0.05, 8, cor, Vector3(0, 0, 90))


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
