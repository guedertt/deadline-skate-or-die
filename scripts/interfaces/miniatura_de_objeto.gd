class_name MiniaturaDeObjeto
extends TextureRect
## Retrato de um objeto 3D para pôr no meio de texto: usa a foto guardada ou tira uma na hora (FotoDaPeca).
## No teste sem tela fica vazio, com o mesmo tamanho.

## Cabeça e ombros de um skatista (m).
const BUSTO := AABB(Vector3(-0.42, 1.02, -0.3), Vector3(0.84, 0.86, 0.6))

var _id := ""


static func criar(id: String, montar: Callable, lado: float, giro := Vector2(12, 24), recorte := AABB()) -> MiniaturaDeObjeto:
	var t := MiniaturaDeObjeto.new()
	t._id = id
	t.custom_minimum_size = Vector2(lado, lado)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture = FotoDaPeca.guardada(id)
	if t.texture == null:
		var fotografo := FotoDaPeca.new()
		fotografo.size = Vector2i(160, 160)
		fotografo.pedir_objeto(id, montar, giro, recorte)
		fotografo.pronta.connect(t._chegou.bind(fotografo))
		t.add_child(fotografo)
	return t


static func da_conquista(id: String, lado: float) -> MiniaturaDeObjeto:
	return criar("trofeu:" + id, TrofeusDasConquistas.construir.bind(id), lado)


## O objeto do que a conquista dá: a peça, o skatista, a fita ou as latinhas.
static func da_recompensa(recompensa: String, lado: float) -> MiniaturaDeObjeto:
	var tipo := recompensa.get_slice(":", 0)
	var id := StringName(recompensa.get_slice(":", 1))
	match tipo:
		"peca":
			var peca := BancoDeDados.componente(id)
			return criar("premio:" + id, PecasDoSkate.construir.bind(peca.tipo, String(id), {}), lado, FotoDaPeca.LADO[peca.tipo])
		"personagem":
			return criar("premio:" + id, _boneco.bind(id), lado, Vector2(4, 18), BUSTO)
		"manobra", "golpe":
			var m: DadosDeMovimento = BancoDeDados.manobra(id) if tipo == "manobra" else BancoDeDados.golpe(id)
			return criar("premio:" + recompensa, TrofeusDasConquistas.recompensa.bind("fita", FuncoesAuxiliares.cor_viva_da_classe(m.classe)), lado)
	return criar("premio:latinhas", TrofeusDasConquistas.recompensa.bind("latinhas"), lado)


static func _boneco(id: StringName) -> Node3D:
	return BonecoDaLoja.criar(BancoDeDados.personagem(id).aparencia_completa())


func _chegou(id: String, foto: Texture2D, fotografo: FotoDaPeca) -> void:
	if id == _id:
		texture = foto
		fotografo.queue_free()
