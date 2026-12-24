extends SceneTree
## Folha com os shapes lado a lado, em pé, na mesma cena. Uso (na raiz):
##   LADO=baixo SO=deck_lava,deck_tv SAIDA=fotos_qa/shapes.png "$GODOT" --path . -s ferramentas/qa/folha_de_shapes.gd --resolution 1920x1080
## LADO: baixo, cima, montado, manobra (as partes no auge) ou combo (como se o combo estivesse em 12).
## Sem SO, mostra os shapes com forma própria. COLUNAS muda a grade. TIPO=trucks|rodas mostra essas peças sozinhas; com
## MONTADO=1, cada uma num skate (LADO=baixo/montado, SHAPE=id do shape).

var _quadros := 0
var _vidas: Array = []


func _process(_delta: float) -> bool:
	_quadros += 1
	if _quadros == 3:
		_montar()
	if _quadros > 3:
		for v in _vidas:
			v.atividade = 1.0 if OS.get_environment("LADO") == "manobra" else 0.0
			v.combo = 12 if OS.get_environment("LADO") == "combo" else 0
	if _quadros == 50:
		root.get_texture().get_image().save_png(OS.get_environment("SAIDA") if OS.get_environment("SAIDA") != "" else "fotos_qa/shapes.png")
		quit()
	return false


func _montar() -> void:
	root.get_node("Salvamento").gravacao_ativa = false
	if current_scene:
		current_scene.queue_free()
	var banco = load("res://scripts/utilidades/banco_de_dados.gd")
	var tipo := OS.get_environment("TIPO") if OS.get_environment("TIPO") != "" else "deck"
	var ids: Array = []
	if OS.get_environment("SO") != "":
		ids = Array(OS.get_environment("SO").split(","))
	else:
		for c in banco.componentes_do_tipo(tipo):
			if tipo != "deck" or c.formato != "popsicle" and c.formato != "old_school" and c.formato != "cruiser":
				ids.append(String(c.id))
	var lado := OS.get_environment("LADO") if OS.get_environment("LADO") != "" else "baixo"
	var colunas := int(OS.get_environment("COLUNAS")) if OS.get_environment("COLUNAS") != "" else 9
	var mundo := Node3D.new()
	root.add_child(mundo)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color(0.36, 0.34, 0.38)
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.8, 0.8, 0.86)
	ambiente.environment.ambient_light_energy = 0.8
	mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-35, 30, 0)
	mundo.add_child(luz)
	var linhas := ceili(ids.size() / float(colunas))
	var passo := Vector2(0.78, 1.42) if lado != "montado" else Vector2(1.15, 1.0)
	var solta: bool = tipo in ["trucks", "rodas"] and not OS.has_environment("MONTADO")
	if solta:
		passo = Vector2(0.36, 0.3) if tipo == "trucks" else Vector2(0.16, 0.16)
	for i in ids.size():
		var no := Node3D.new()
		mundo.add_child(no)
		var peca: Node3D = load("res://scripts/visual/pecas_do_skate.gd").construir(tipo, ids[i], {}) if solta else load("res://scripts/visual/construtor_de_skate.gd").construir({"deck": OS.get_environment("SHAPE") if OS.has_environment("SHAPE") else "deck_basico"}.merged({tipo: ids[i]}, true))
		no.add_child(peca)
		no.position = Vector3((i % colunas - (colunas - 1) * 0.5) * passo.x, -(i / colunas - (linhas - 1) * 0.5) * passo.y, 0)
		if solta:
			no.rotation_degrees = Vector3(25, 40, 0)
		else:
			peca.position.y = -0.15
			no.rotation_degrees = {"baixo": Vector3(-90, 0, 0), "montado": Vector3(28, 62, 0), "cima": Vector3(90, 180, 0)}.get(lado, Vector3(58, 180, 0))
		var vida = peca.get_node_or_null("Vida")
		if vida:
			_vidas.append(vida)
		var vivas = peca.get_node_or_null("PecasVivas")
		if vivas:
			_vidas.append(vivas)
		var nome := Label3D.new()
		nome.text = String(ids[i]).trim_prefix("deck_").replace("_", " ")
		nome.font = load("res://scripts/interfaces/tema_da_interface.gd").fonte_titulo()
		nome.pixel_size = passo.x * 0.0035
		nome.position = no.position + Vector3(0, -passo.y * 0.47, 0.2)
		mundo.add_child(nome)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(linhas * passo.y, colunas * passo.x * 9.0 / 16.0) * 1.03
	camera.position = Vector3(0, 0, 6)
	mundo.add_child(camera)
	camera.make_current()
