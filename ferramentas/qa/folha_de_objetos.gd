extends SceneTree
## Folha com os objetos das conquistas ou da bancada, com o nome embaixo. Uso (na raiz):
##   DE=trofeus SAIDA=fotos_qa/trofeus.png "$GODOT" --path . -s ferramentas/qa/folha_de_objetos.gd --resolution 1920x1080
## DE: trofeus ou bancada. LADO=costas mostra de trás. SO=id1,id2 mostra só esses.

var _quadros := 0


func _process(_delta: float) -> bool:
	_quadros += 1
	if _quadros == 3:
		_montar()
	if _quadros == 30:
		root.get_texture().get_image().save_png(OS.get_environment("SAIDA") if OS.get_environment("SAIDA") != "" else "fotos_qa/objetos.png")
		quit()
	return false


func _montar() -> void:
	root.get_node("Salvamento").gravacao_ativa = false
	if current_scene:
		current_scene.queue_free()
	var fabrica = load("res://scripts/visual/%s.gd" % ("pecas_da_bancada" if OS.get_environment("DE") == "bancada" else "trofeus_das_conquistas"))
	var ids: Array = Array(OS.get_environment("SO").split(",")) if OS.get_environment("SO") != "" else fabrica.TABELA.keys()
	var colunas := ceili(sqrt(ids.size() * 1.9))
	var linhas := ceili(ids.size() / float(colunas))
	var mundo := Node3D.new()
	root.add_child(mundo)
	mundo.add_child(load("res://scripts/interfaces/foto_da_peca.gd").luzes())
	mundo.get_child(0).get_child(0).environment.background_color = Color("a9764a")
	for i in ids.size():
		var no: Node3D = fabrica.construir(ids[i])
		no.position = Vector3((i % colunas - (colunas - 1) * 0.5) * 1.2, -(i / colunas - (linhas - 1) * 0.5) * 1.3, 0)
		no.rotation_degrees = Vector3(12, 205 if OS.get_environment("LADO") == "costas" else 24, 0)
		mundo.add_child(no)
		var nome := Label3D.new()
		nome.text = ids[i].replace("_", " ")
		nome.pixel_size = 0.004
		nome.position = no.position + Vector3(0, -0.62, 0.6)
		mundo.add_child(nome)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(linhas * 1.3, colunas * 1.2 * 9.0 / 16.0) * 1.03
	camera.position = Vector3(0, 0, 6)
	mundo.add_child(camera)
	camera.make_current()
