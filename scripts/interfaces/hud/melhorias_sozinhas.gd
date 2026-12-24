class_name MelhoriasSozinhas
extends Control
## Melhorias que subiram sem tela de cartas: o ícone voa do painel de nível até o skatista e uma etiqueta pequena
## soma na borda direita ("+2 LIXA AFIADA"). Não pausa e não ocupa o meio da tela.

const DURACAO := 2.6
const VOO := 0.45
const MAXIMO := 4
const ALTURA := 34.0

## id → {"no", "rotulo", "nome", "soma", "tempo"}.
var etiquetas := {}
var _voando := 0


func _init() -> void:
	name = "MelhoriasSozinhas"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _ready() -> void:
	Eventos.melhoria_automatica.connect(mostrar)


func mostrar(m: DadosDaMelhoria, _nivel: int) -> void:
	var id := String(m.id)
	if not etiquetas.has(id):
		if etiquetas.size() >= MAXIMO:
			_tirar(etiquetas.keys()[0])
		_criar(m)
	var e: Dictionary = etiquetas[id]
	e["soma"] += 1
	e["tempo"] = DURACAO
	(e["rotulo"] as Label).text = "+%d %s" % [e["soma"], m.nome.to_upper()]
	_arrumar()
	if not Configuracoes.reduzir_efeitos and _voando < 5:
		_voar(m)


func _criar(m: DadosDaMelhoria) -> void:
	var peca := PanelContainer.new()
	peca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	peca.add_theme_stylebox_override("panel", Sucata3D.estilo(Sucata3D.Peca.PAPELAO, "normal", Sucata3D.semente_do_texto(m.nome) + 1, Vector4(10, 2, 12, 4)))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	peca.add_child(linha)
	linha.add_child(TemaDaInterface.icone_de_melhoria(m, 24))
	var rotulo := TemaDaInterface.rotulo("", 15, Constantes.COR_PRETO, true, 0)
	linha.add_child(rotulo)
	add_child(peca)
	etiquetas[String(m.id)] = {"no": peca, "rotulo": rotulo, "soma": 0, "tempo": DURACAO}


## Acima do rodapé, uma em cima da outra, encostadas na direita.
func _arrumar() -> void:
	var i := 0
	for id: String in etiquetas:
		var peca: Control = etiquetas[id]["no"]
		peca.reset_size()
		peca.position = Vector2(size.x - peca.get_combined_minimum_size().x - 18.0, size.y - 124.0 - ALTURA * i)
		i += 1


func _voar(m: DadosDaMelhoria) -> void:
	_voando += 1
	var icone := TemaDaInterface.icone_de_melhoria(m, 34)
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icone)
	icone.position = Vector2(size.x - 120.0, 40.0)
	var alvo := size * Vector2(0.5, 0.62)
	var camera := get_viewport().get_camera_3d()
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if camera and j and not camera.is_position_behind(j.global_position):
		alvo = camera.unproject_position(j.global_position + Vector3(0, 1.0, 0))
	var t := icone.create_tween().set_parallel(true)
	t.tween_property(icone, "position", alvo - Vector2(17, 17), VOO).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(icone, "scale", Vector2.ONE * 0.5, VOO)
	t.chain().tween_callback(func() -> void:
		_voando -= 1
		icone.queue_free())


func _process(delta: float) -> void:
	for id: String in etiquetas.keys():
		var e: Dictionary = etiquetas[id]
		e["tempo"] -= delta
		(e["no"] as Control).modulate.a = clampf(e["tempo"] / 0.3, 0.0, 1.0)
		if e["tempo"] <= 0.0:
			_tirar(id)
			_arrumar()


func _tirar(id: String) -> void:
	(etiquetas[id]["no"] as Control).queue_free()
	etiquetas.erase(id)
