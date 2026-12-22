class_name IconesDoHUD
## Ícones dos contadores do HUD: a latinha amassada em 3D girando devagar e a caveira 3D
## balançando (modelos num SubViewport), mais a caveira vetorial para ícones pequenos.


static func caveira(tamanho := 40.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(tamanho, tamanho)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): _desenhar_caveira(c))
	return c


static func _desenhar_caveira(c: Control) -> void:
	var s := minf(c.size.x, c.size.y) / 40.0
	var o := (c.size - Vector2(40, 40) * s) * 0.5
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	var cranio := PackedVector2Array()
	for i in 21:
		var a := PI + PI * i / 20.0
		cranio.append(p.call(20 + cos(a) * 16.0, 19 + sin(a) * 15.0))
	cranio.append_array(PackedVector2Array([p.call(36, 22), p.call(31, 27), p.call(30, 34), p.call(10, 34), p.call(9, 27), p.call(4, 22)]))
	var sombra := PackedVector2Array()
	for v in cranio:
		sombra.append(v + Vector2(3, 3) * s)
	c.draw_colored_polygon(sombra, Constantes.COR_PRETO)
	c.draw_colored_polygon(cranio, Constantes.COR_PAPEL)
	var contorno := cranio.duplicate()
	contorno.append(cranio[0])
	c.draw_polyline(contorno, Constantes.COR_PRETO, 2.6 * s, true)
	# Olhos, nariz e dentes.
	for x in [13.0, 27.0]:
		c.draw_circle(p.call(x, 20), 5.0 * s, Constantes.COR_PRETO)
	c.draw_colored_polygon(PackedVector2Array([p.call(20, 24), p.call(22.5, 29), p.call(17.5, 29)]), Constantes.COR_PRETO)
	for x in [15.0, 20.0, 25.0]:
		c.draw_line(p.call(x, 30), p.call(x, 34), Constantes.COR_PRETO, 2.0 * s)
	# Rachadura.
	c.draw_polyline(PackedVector2Array([p.call(24, 4.5), p.call(22, 9), p.call(25, 11), p.call(23, 14)]), Constantes.COR_PRETO, 1.6 * s)


## Latinha 3D girando (verde ácido, contorno preto).
static func latinha(tamanho := 44.0) -> Control:
	var lata := ModeloDeLatinha.criar(1.0)
	lata.rotation = Vector3(0, 0, deg_to_rad(-14.0))
	return _icone_3d(lata, tamanho, Vector3(0, 0.25, 1.35), -10.0, "girar")


## Caveira 3D do contador de abates: balança de um lado para o outro batendo os dentes (par da
## latinha que gira). Com `animada` false fica parada (ícones pequenos de cartões).
static func caveira_3d(tamanho := 44.0, animada := true) -> Control:
	var caveira := ModeloDeCaveira.criar(1.0)
	return _icone_3d(caveira, tamanho, Vector3(0, -0.05, 1.75), 0.0, "balancar" if animada else "")


static func _icone_3d(modelo: Node3D, tamanho: float, posicao_camera: Vector3, inclinacao_camera: float,
		animacao: String) -> Control:
	var caixa := TextureRect.new()
	caixa.custom_minimum_size = Vector2(tamanho, tamanho)
	caixa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	caixa.stretch_mode = TextureRect.STRETCH_SCALE
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vista := SubViewport.new()
	vista.size = Vector2i(96, 96)
	vista.transparent_bg = true
	vista.own_world_3d = true
	vista.msaa_3d = Viewport.MSAA_4X
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	caixa.add_child(vista)
	var camera := Camera3D.new()
	camera.fov = 30.0
	camera.position = posicao_camera
	camera.rotation.x = deg_to_rad(inclinacao_camera)
	vista.add_child(camera)
	var luz := DirectionalLight3D.new()
	luz.rotation = Vector3(deg_to_rad(-40.0), deg_to_rad(35.0), 0)
	luz.light_energy = 1.3
	vista.add_child(luz)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.75, 0.75, 0.72)
	ambiente.environment.ambient_light_energy = 0.9
	vista.add_child(ambiente)
	vista.add_child(modelo)
	caixa.texture = vista.get_texture()
	if animacao != "":
		var giro := Node.new()
		giro.name = "Giro"
		giro.set_script(_GiroDaLatinha)
		giro.set("alvo", modelo)
		giro.set("modo", animacao)
		caixa.add_child(giro)
	return caixa


## Anima o modelo do ícone (a latinha gira; a caveira balança e bate os dentes).
const _GiroDaLatinha := preload("res://scripts/interfaces/hud/giro_da_latinha.gd")
