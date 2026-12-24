class_name ConstrutorDeSkate
## Monta o modelo 3D do skate a partir das peças equipadas (shape, lixa, trucks, rodas, rolamentos).
## A aparência muda de verdade ao trocar de peça: silhueta e estampa do shape (FormasDeShape,
## EstampasDeSkate), lixa, desenho dos trucks e das rodas e cor dos rolamentos. Shape vivo ganha o nó
## "Vida" (ShapeVivo), que mexe a estampa e as partes soltas; truck e roda vivos ganham "PecasVivas". O desenho
## dos trucks e das rodas está em TrucksERodas.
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
		instancia_trucks.set_instance_shader_parameter("brilho_extra", 0.5)
	var instancia_rodas := _adicionar_instancia(raiz, m["rodas"], Materiais.personagem(), "Rodas")
	if rodas and rodas.brilho:
		instancia_rodas.set_instance_shader_parameter("brilho_extra", 0.7)
	var instancia_rol := _adicionar_instancia(raiz, m["rolamentos"], Materiais.personagem(), "Rolamentos")
	if rolamentos and rolamentos.brilho:
		instancia_rol.set_instance_shader_parameter("brilho_extra", 1.0)
	if PecasVivas.precisa(trucks, rodas):
		PecasVivas.criar(raiz, trucks, rodas, _eixos(largura, FormasDeShape.TOPO - float(f["grossura"])), _lugares_das_rodas(largura))


## Onde vai cada truck: [ponto da base, altura do eixo, largura, lado de fora].
static func _eixos(largura: float, baixo: float) -> Array:
	return [[Vector3(0, baixo, -EIXO_DOS_TRUCKS), RAIO_RODA, largura, -1.0], [Vector3(0, baixo, EIXO_DOS_TRUCKS), RAIO_RODA, largura, 1.0]]


## Onde vai cada roda: [centro, lado de fora].
static func _lugares_das_rodas(largura: float) -> Array:
	var lista: Array = []
	for z: float in [-EIXO_DOS_TRUCKS, EIXO_DOS_TRUCKS]:
		for lado: float in [-1.0, 1.0]:
			lista.append([Vector3(lado * largura * 0.46, RAIO_RODA, z), lado])
	return lista


static func _malhas_dos_eixos(trucks: DadosDoComponente, rodas: DadosDoComponente, rolamentos: DadosDoComponente, largura: float, baixo: float) -> Dictionary:
	var cor_truck := trucks.cor_primaria if trucks else Color(0.6, 0.6, 0.62)
	var cor_base := trucks.cor_secundaria if trucks else Color(0.3, 0.3, 0.3)
	var cor_rolamento := rolamentos.cor_primaria if rolamentos else Color(0.6, 0.6, 0.6)
	var mt := MalhaLowPoly.new()
	var mr := MalhaLowPoly.new()
	var ml := MalhaLowPoly.new()
	for e: Array in _eixos(largura, baixo):
		TrucksERodas.truck(mt, trucks.formato if trucks else "", e[0], e[1], largura, e[3], cor_truck, cor_base)
	for r: Array in _lugares_das_rodas(largura):
		var formato := rodas.formato if rodas else ""
		var lado: float = r[1]
		TrucksERodas.roda(mr, formato, r[0], lado, rodas.cor_primaria if rodas else Color(0.9, 0.9, 0.85), rodas.cor_secundaria if rodas else Color(0.5, 0.5, 0.5), 10)
		# O rolamento aparece na face de fora; nas rodas redondas, na de dentro.
		var x := lado * (-0.028 if formato in TrucksERodas.ESFERICAS else 0.026)
		ml.cilindro((r[0] as Vector3) + Vector3(x + 0.004, 0, 0), RAIO_RODA * 0.26, 0.008, 6, cor_rolamento, Vector3(0, 0, 90))
	return {"trucks": mt.construir(), "rodas": mr.construir(), "rolamentos": ml.construir()}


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
