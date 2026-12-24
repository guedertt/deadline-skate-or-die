extends SceneTree
## Vitrine dos bonecos: skatistas, zumbis e chefes lado a lado. Uso:
## VITRINE=humanos|zumbis|chefes|perto godot --path . -s vitrine.gd
var _quadros := 0
var _cam: Camera3D
var _modo := ""
var _fotos: Array = []

func _init() -> void:
	_modo = OS.get_environment("VITRINE")
	if _modo == "":
		_modo = "humanos"

func _process(_d: float) -> bool:
	_quadros += 1
	if _quadros == 2:
		_montar()
	if _quadros == 40:
		_foto(_modo + OS.get_environment("CLIPE"))
	if _quadros == 41 and _modo in ["humanos", "zumbis", "comuns", "tipos", "lugares"]:
		_cam.position = Vector3(0, 1.6, 2.2) if _modo == "humanos" else Vector3(-1.0, 1.5, 2.2)
		_cam.look_at(Vector3(_cam.position.x, 1.45, 0))
		_cam.fov = 34
	if _quadros == 60 and _modo in ["humanos", "zumbis", "comuns", "tipos", "lugares"]:
		_foto(_modo + "_perto")
	if _quadros == 61 and _modo in ["humanos", "zumbis", "comuns", "tipos", "lugares"]:
		for n in root.get_children():
			if n is Node3D and n.name.begins_with("M"):
				n.rotation.y += PI * 0.75
		_cam.position = Vector3(0, 1.3, 5.5)
		_cam.look_at(Vector3(0, 1.0, 0))
		_cam.fov = 45
	if _quadros == 80 and _modo in ["humanos", "zumbis", "comuns", "tipos", "lugares"]:
		_foto(_modo + "_costas")
	if _quadros == 82 or (_modo == "passos" and _quadros == 41):
		quit()
	return false

func _foto(nome: String) -> void:
	var img := root.get_texture().get_image()
	var pasta := OS.get_environment("PASTA_FOTOS")
	img.save_png(pasta.path_join("v_" + nome + ".png"))
	print("foto: ", nome)

func _montar() -> void:
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color(0.35, 0.3, 0.38)
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.7, 0.62, 0.65)
	ambiente.environment.ambient_light_energy = 0.7
	root.add_child(ambiente)
	RenderingServer.global_shader_parameter_set("noite", 0.0)
	var sol := DirectionalLight3D.new()
	sol.rotation = Vector3(deg_to_rad(-40), deg_to_rad(30), 0)
	sol.light_color = Color(1.0, 0.85, 0.7)
	sol.light_energy = 1.2
	sol.shadow_enabled = true
	root.add_child(sol)
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(30, 30)
	chao.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.44, 0.42)
	chao.material_override = mat
	root.add_child(chao)
	_cam = Camera3D.new()
	root.add_child(_cam)
	var lista: Array = []
	match _modo:
		"humanos":
			var so := OS.get_environment("SO")  # RETRATO: SO=marrom,rata
			for id: String in so.split(",") if so != "" else ["bode", "corre", "fominha", "marrom", "rata", "tijolo"]:
				lista.append(BancoDeDados.personagem(StringName(id)).aparencia_completa())
		"zumbis":
			for id in ["comum", "comum", "comum", "corredor", "tanque", "explosivo", "cuspidor", "mutante"]:
				var dados: DadosDoInimigo = load("res://dados/inimigos/%s.tres" % id)
				lista.append(AparenciaDeZumbis.gerar(dados, lista.size() == 2, lista.size()))
		"comuns":  # os dez erros e o do lugar (LUGAR=pizzaria...)
			AparenciaDeZumbis.lugar = OS.get_environment("LUGAR")
			var comum: DadosDoInimigo = load("res://dados/inimigos/comum.tres")
			for v in AparenciaDeZumbis.variantes(comum):
				lista.append(AparenciaDeZumbis.gerar(comum, OS.get_environment("ELITE") != "", v))
		"lugares":  # o erro de cada lugar e, atrás, a elite dele
			for l: String in CorpoBizarro.ERRO_DO_LUGAR:
				AparenciaDeZumbis.lugar = l
				var c: DadosDoInimigo = load("res://dados/inimigos/comum.tres")
				lista.append(AparenciaDeZumbis.gerar(c, false, AparenciaDeZumbis.VARIANTES_DO_COMUM + 1))
				lista.append(AparenciaDeZumbis.gerar(c, true, AparenciaDeZumbis.VARIANTES_DO_COMUM + 2))
		"tipos":
			for id in ["corredor", "cuspidor", "explosivo", "mutante", "tanque", "tanque", "tanque"]:
				lista.append(AparenciaDeZumbis.gerar(load("res://dados/inimigos/%s.tres" % id), OS.get_environment("ELITE") != "", maxi(lista.size() - 4, 0)))
		"passos":  # CLIPE=bz_quatro TIPO=corredor: o clipe em oito tempos
			var qual := OS.get_environment("TIPO")
			for i in 8:
				lista.append(AparenciaDeZumbis.gerar(load("res://dados/inimigos/%s.tres" % qual), false, 0))
		"parque":
			AparenciaDeZumbis.lugar = "glub_park"
			for f: Dictionary in AparenciaDeZumbis.FIGURINOS_DO_LUGAR["glub_park"]:
				var a := AparenciaDeZumbis.gerar(load("res://dados/inimigos/comum.tres"), false, 0).duplicate(true)
				a.merge(f, true)
				lista.append(a)
		"chefes":
			for id in ["zelador", "rei_do_transito", "a_prensa", "pro_morto", "acougueiro", "inchado", "brutamontes", "vulto", "salva_vidas"]:
				var dados: DadosDoChefe = load("res://dados/chefes/%s.tres" % id)
				lista.append(ConstrutorDeChefes.aparencia(dados))
	var n := lista.size()
	var espaco := 1.0 if _modo != "chefes" else 1.9
	for i in n:
		var m := ModeloHumanoide.criar(lista[i])
		m.name = "M%d" % i
		root.add_child(m)
		m.position = Vector3((i - (n - 1) * 0.5) * espaco, 0, 0)
		m.tocar(&"parado" if _modo == "humanos" else &"zumbi_andar", 0.0)
		if _modo == "passos":
			var clipe := StringName(OS.get_environment("CLIPE"))
			m.rotation.y = 0.9
			m.tocar(clipe, 0.0, 1.0, true)
			m.tocador.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			m.tocador.advance(m.duracao(clipe) * i / 8.0 + 0.001)
		if _modo == "chefes":
			m.scale = Vector3.ONE
	var largura := (n - 1) * espaco + 1.4
	_cam.fov = 40
	_cam.position = Vector3(0, 1.4, largura * (0.62 if _modo != "passos" else 0.36) + 1.2)
	_cam.look_at(Vector3(0, 0.95, 0))
