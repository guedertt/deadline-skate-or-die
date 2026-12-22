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
		_foto(_modo)
	if _quadros == 41 and _modo in ["humanos", "zumbis"]:
		_cam.position = Vector3(0, 1.6, 2.2) if _modo == "humanos" else Vector3(-1.0, 1.5, 2.2)
		_cam.look_at(Vector3(_cam.position.x, 1.45, 0))
		_cam.fov = 34
	if _quadros == 60 and _modo in ["humanos", "zumbis"]:
		_foto(_modo + "_perto")
	if _quadros == 61 and _modo in ["humanos", "zumbis"]:
		for n in root.get_children():
			if n is Node3D and n.name.begins_with("M"):
				n.rotation.y += PI * 0.75
		_cam.position = Vector3(0, 1.3, 5.5)
		_cam.look_at(Vector3(0, 1.0, 0))
		_cam.fov = 45
	if _quadros == 80 and _modo in ["humanos", "zumbis"]:
		_foto(_modo + "_costas")
	if _quadros == 82:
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
			for id in ["bode", "corre", "marrom", "rata", "tijolo"]:
				lista.append(BancoDeDados.personagem(StringName(id)).aparencia_completa())
		"zumbis":
			for id in ["comum", "comum", "comum", "corredor", "tanque", "explosivo", "cuspidor", "mutante"]:
				var dados: DadosDoInimigo = load("res://dados/inimigos/%s.tres" % id)
				lista.append(AparenciaDeZumbis.gerar(dados, lista.size() == 2, lista.size()))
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
		if _modo == "chefes":
			m.scale = Vector3.ONE
	var largura := (n - 1) * espaco + 1.4
	_cam.fov = 40
	_cam.position = Vector3(0, 1.4, largura * 0.62 + 1.2)
	_cam.look_at(Vector3(0, 0.95, 0))
