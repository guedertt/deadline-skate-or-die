extends SceneTree
## As formas dos chefes lado a lado, andando. SO=zelador,glubao SAIDA=folha.png LUGAR=marco_zero godot --path . -s folha_de_formas.gd --resolution 1600x700
## Cada chefe pedido é uma foto (SAIDA_id.png), com as formas da esquerda para a direita e uma pessoa de 1,8 m de régua.


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var fabrica: Object = load("res://scripts/visual/construtor_de_chefes.gd")
	var mundo := Node3D.new()
	root.add_child(mundo)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color(0.42, 0.45, 0.5)
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
	ambiente.environment.ambient_light_energy = 0.7
	mundo.add_child(ambiente)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48, 32, 0)
	sol.shadow_enabled = true
	mundo.add_child(sol)
	var chao := MeshInstance3D.new()
	chao.mesh = PlaneMesh.new()
	(chao.mesh as PlaneMesh).size = Vector2(120, 120)
	mundo.add_child(chao)
	var camera := Camera3D.new()
	camera.fov = 34.0
	mundo.add_child(camera)
	for id in OS.get_environment("SO").split(",", false):
		var dados: Resource = load("res://dados/chefes/%s.tres" % id)
		var corpos: Array = []
		var n: int = dados.formas.size()
		var passo: float = dados.escala * 2.3
		for k in n:
			var rig = fabrica.construir(dados, OS.get_environment("LUGAR"), k)
			mundo.add_child(rig.raiz)
			rig.raiz.position = Vector3((k - (n - 1) * 0.5) * passo, 0, 0)
			rig.raiz.rotation.y = float(OS.get_environment("GIRO")) if OS.has_environment("GIRO") else -0.45
			corpos.append(rig)
			if rig.has_method("tocar"):
				rig.tocar(fabrica.clipe_andar(dados, k), 0.0, 1.0)
		var pessoa := MeshInstance3D.new()
		pessoa.mesh = CapsuleMesh.new()
		(pessoa.mesh as CapsuleMesh).height = 1.8
		(pessoa.mesh as CapsuleMesh).radius = 0.28
		pessoa.position = Vector3(-(n * 0.5) * passo - 0.3, 0.9, 1.0)
		mundo.add_child(pessoa)
		var alto: float = dados.escala * 2.3
		camera.position = Vector3(0, alto * 0.62, maxf(passo * (n + 0.5) * 0.75, alto * 2.3))
		camera.look_at(Vector3(0, alto * 0.42, 0))
		for q in 45:
			for rig in corpos:
				if not rig.has_method("tocar"):
					rig.aplicar(rig.passo(q * 0.12, 1.0) if rig.has_method("passo") else {}, 10.0, 1.0 / 60.0)
			await process_frame
		root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SAIDA"), id])
		for rig in corpos:
			rig.raiz.queue_free()
		pessoa.queue_free()
		await process_frame
	quit()
