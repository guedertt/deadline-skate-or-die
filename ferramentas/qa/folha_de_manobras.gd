extends SceneTree
## Folha de QA das animações: cada linha é uma manobra em 6 momentos (contínuas: 6 ângulos), SEM nome na
## imagem; a ordem sai no terminal. Uso (com gráficos):
##   PERSONAGEM=rata MANOBRAS=kickflip,heelflip godot --path . -s ferramentas/qa/folha_de_manobras.gd
## SHAPE=id troca o shape (para ver se o pé fica no lugar nas formas estranhas). MANOBRAS vazio = todas. Páginas de 5 linhas × 2 manobras em $PASTA_FOTOS/manobras_<personagem>_<n>.png

const COLUNAS := 6
const LINHAS := 5
const POR_PAGINA := LINHAS * 2
const PASSO := Vector2(1.9, 2.35)
const TEMPOS := [0.06, 0.24, 0.42, 0.58, 0.76, 0.95]

var _quadro := 0
var _ids: Array = []
var _pagina := 0
var _palco: Node3D
var _bonecos: Array = []


func _process(_d: float) -> bool:
	_quadro += 1
	if _quadro == 2:
		_preparar()
	if _quadro < 3:
		return false
	var fase := (_quadro - 3) % 14
	if fase == 0:
		if _pagina * POR_PAGINA >= _ids.size():
			return true
		_montar_pagina(_ids.slice(_pagina * POR_PAGINA, (_pagina + 1) * POR_PAGINA))
	elif fase == 13:
		var nome := "manobras_%s%s_%d.png" % [_personagem(), OS.get_environment("SHAPE").trim_prefix("deck"), _pagina]
		root.get_texture().get_image().save_png(OS.get_environment("PASTA_FOTOS").path_join(nome))
		print("foto: ", nome, " = ", ", ".join(_ids.slice(_pagina * POR_PAGINA, (_pagina + 1) * POR_PAGINA)))
		_pagina += 1
	else:
		for b in _bonecos:
			_posar(b)
	return false


func _personagem() -> String:
	var p := OS.get_environment("PERSONAGEM")
	return p if p != "" else "bode"


func _preparar() -> void:
	var banco = load("res://scripts/utilidades/banco_de_dados.gd")
	var pedidas := OS.get_environment("MANOBRAS")
	if pedidas != "":
		_ids = Array(pedidas.split(","))
	else:
		for m in banco.manobras():
			_ids.append(String(m.id))
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.46, 0.46, 0.5)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.8, 0.85)
	env.ambient_light_energy = 0.8
	ambiente.environment = env
	root.add_child(ambiente)
	RenderingServer.global_shader_parameter_set("noite", 0.0)
	var sol := DirectionalLight3D.new()
	sol.rotation = Vector3(deg_to_rad(-50), deg_to_rad(40), 0)
	root.add_child(sol)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = PASSO.y * LINHAS
	camera.position = Vector3(0, 0, 40)
	camera.far = 100.0
	root.add_child(camera)


func _montar_pagina(ids: Array) -> void:
	if _palco:
		_palco.free()
	_palco = Node3D.new()
	root.add_child(_palco)
	_bonecos.clear()
	var banco = load("res://scripts/utilidades/banco_de_dados.gd")
	var dados = banco.personagem(StringName(_personagem()))
	var pecas: Dictionary = load("res://scripts/visual/construtor_de_skate.gd").pecas_equipadas().duplicate()
	if OS.get_environment("SHAPE") != "":
		pecas["deck"] = OS.get_environment("SHAPE")
	for l in ids.size():
		var m = banco.manobra(StringName(ids[l]))
		for c in COLUNAS:
			var suporte := Node3D.new()
			_palco.add_child(suporte)
			suporte.position = Vector3((c + l % 2 * COLUNAS - COLUNAS + 0.5) * PASSO.x + (l % 2 - 0.5) * 0.5, ((LINHAS - 1) * 0.5 - floorf(l / 2.0)) * PASSO.y - 1.05, 0)
			# Peito virado para a câmera, um pouco de cima e de lado (como a câmera do jogo vê de frente).
			suporte.rotation = Vector3(deg_to_rad(16.0), 0, 0)
			var boneco = load("res://scripts/visual/boneco_no_skate.gd").new()
			suporte.add_child(boneco)
			boneco.rotation.y = deg_to_rad(-62.0 if not m.eh_continua() else -62.0 + c * 40.0)
			boneco.montar(dados.aparencia_completa(), dados.ajuste_postura, pecas)
			_bonecos.append([boneco, m, TEMPOS[c]])


func _posar(item: Array) -> void:
	var boneco = item[0]
	var m = item[1]
	var p: float = item[2]
	var pose: Dictionary = boneco.pose_base()
	if m.eh_continua():
		var alvos: Dictionary = boneco.posar_continua(pose, m)
		boneco.pivo_skate.position = alvos["pos"]
		boneco.pivo_skate.rotation = alvos["rot"]
	else:
		boneco.posar_aerea(pose, m, p, m.rotacao_prancha * m.giro_da_prancha_em(p), m.rotacao_corpo * m.giro_do_corpo_em(p))
	boneco.rig.raiz.rotation.y = boneco.rot_raiz
	boneco.rig.aplicar_imediato(pose)
