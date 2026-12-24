extends SceneTree
## Folha com as poses das cutscenes (AtorDeCena.POSES) nos cinco corpos, de perto, para achar braço dentro do corpo.
## Uso: SAIDA=folha.png [POSES="cruza,bebe"] [LADO=frente|tras|perfil] [GUARDA=0] "$GODOT" --path . -s ferramentas/qa/folha_de_poses.gd --resolution 1280x720
## SEGURA=objeto@lugar põe um objeto de PecasDeCena no corpo (guitarra@correia, caixa_de_pizza@mao_d).
## A pose vazia ("") é o boneco parado no clipe. GUARDA=0 desliga a GuardaDosBracos, para comparar.

const QUADRO := Vector2i(640, 360)


func _initialize() -> void:
	root.get_node("Salvamento").gravacao_ativa = false
	_fotografar()


func _fotografar() -> void:
	await process_frame
	var Ator: GDScript = load("res://scripts/cutscenes/ator_de_cena.gd")
	var palco := Node3D.new()
	root.add_child(palco)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color(0.55, 0.6, 0.66)
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
	palco.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-38, 28, 0)
	palco.add_child(luz)
	var camera := Camera3D.new()
	camera.fov = 24.0
	palco.add_child(camera)
	camera.current = true
	camera.look_at_from_position(Vector3(0, 1.25, 9.0), Vector3(0, 1.05, 0))
	var giro: float = {"tras": 180.0, "perfil": 90.0}.get(OS.get_environment("LADO"), 0.0)
	var elenco := []
	for id in ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]:
		var a: Node3D = Ator.skatista(id)
		palco.add_child(a)
		a.a_pe("nenhum")
		a.position.x = (elenco.size() - 2) * 1.35
		a.rotation_degrees.y = giro
		if OS.get_environment("GUARDA") == "0":
			a.rig.guarda.active = false
		elenco.append(a)
	# SEGURA=guitarra@correia ou caixa_de_pizza@mao_d: o objeto na mão de cada um (funções de PecasDeCena).
	var Cena: GDScript = load("res://scripts/cutscenes/cena_de_cutscene.gd")
	var segura := OS.get_environment("SEGURA").split("@", false)
	var objetos := []
	for a in elenco:
		if segura.size() == 2:
			var o: Node3D = load("res://scripts/cutscenes/cenarios/pecas_de_cena.gd").call(segura[0])
			palco.add_child(o)
			Cena.prender(a, o, segura[1])
			objetos.append(o)
	var poses: Array = [""] + Ator.POSES.keys()
	if OS.get_environment("POSES") != "":
		poses = Array(OS.get_environment("POSES").split(","))
	var folha := Image.create(QUADRO.x * 3, QUADRO.y * ceili(poses.size() / 3.0), false, Image.FORMAT_RGB8)
	for n in poses.size():
		for a in elenco:
			a.fazer_pose(poses[n], 40.0)
		for i in 10:
			for a in elenco:
				var rumo: float = a.rotation.y
				a.atualizar(0.05)
				a.rotation.y = rumo
			for k in objetos.size():
				if objetos[k].has_meta("nivelado"):
					Cena.nivelar(elenco[k], objetos[k])
			await process_frame
		await RenderingServer.frame_post_draw
		var foto := root.get_texture().get_image()
		foto.resize(QUADRO.x, QUADRO.y, Image.INTERPOLATE_BILINEAR)
		foto.convert(Image.FORMAT_RGB8)
		folha.blit_rect(foto, Rect2i(Vector2i.ZERO, QUADRO), Vector2i(n % 3, n / 3) * QUADRO)
	folha.save_png(OS.get_environment("SAIDA"))
	print("poses: ", poses)
	quit()
