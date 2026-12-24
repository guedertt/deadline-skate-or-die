class_name MedidorDeVideo
extends Node
## "Detectar para mim": desenha uma rua cheia de zumbis fora da tela em cada predefinição, da Ultra para a Baixa, e para
## na primeira que cabe com folga em 60 quadros por segundo. Mede o tempo da placa e do processador nesse desenho, então
## VSync e limite de FPS não atrapalham.

signal terminou(predefinicao: int)

const ZUMBIS := 42
## Quadros para a imagem assentar e quadros medidos em cada predefinição.
const AQUECER := 14
const MEDIR := 24
## Uma fase cheia pesa mais que esta rua (prédios, efeitos, HUD): medido no computador do dono.
const PESO_DA_FASE := 1.6
const LIMITE_EM_MS := 1000.0 / 60.0

## [predefinição, ms] do que já foi medido.
var medidas: Array = []
var _vista: SubViewport


func medir() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	var vista := _vista.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vista, true)
	var guardado := {}
	for opcao: String in Configuracoes.DA_PREDEFINICAO + ["predefinicao"]:
		guardado[opcao] = Configuracoes.get(opcao)
	var escolhida := 0
	for p in [3, 2, 1, 0]:
		Configuracoes.usar_predefinicao(p)
		EstiloVisual.aplicar()
		_vista.scaling_3d_scale = Configuracoes.escala_de_resolucao / 100.0
		_vista.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][Configuracoes.antisserrilhado]
		(_vista.get_node("Mundo/Sol") as DirectionalLight3D).shadow_enabled = Configuracoes.sombras > 0
		var tempos: Array[float] = []
		for i in AQUECER + MEDIR:
			await get_tree().process_frame
			if i >= AQUECER:
				tempos.append(maxf(RenderingServer.viewport_get_measured_render_time_gpu(vista), RenderingServer.viewport_get_measured_render_time_cpu(vista)))
		tempos.sort()
		var ms := tempos[tempos.size() * 3 / 4] * PESO_DA_FASE
		medidas.append([p, ms])
		if ms < LIMITE_EM_MS:
			escolhida = p
			break
	for opcao: String in guardado:
		Configuracoes.set(opcao, guardado[opcao])
	Configuracoes.definir("predefinicao", escolhida)
	# Nem a Baixa coube: diminui a resolução do 3D, que é o que mais alivia.
	if escolhida == 0 and float(medidas[-1][1]) >= LIMITE_EM_MS:
		Configuracoes.definir("escala_de_resolucao", 75)
	terminou.emit(escolhida)
	queue_free()


func _montar() -> void:
	_vista = SubViewport.new()
	_vista.own_world_3d = true
	_vista.size = get_window().size if get_window() else Vector2i(1280, 720)
	_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vista)
	var mundo := Node3D.new()
	mundo.name = "Mundo"
	_vista.add_child(mundo)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.2, 0.16, 0.3)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.55, 0.7)
	env.fog_enabled = true
	env.fog_density = 0.01
	env.glow_enabled = true
	var no := WorldEnvironment.new()
	no.environment = env
	mundo.add_child(no)
	EstiloVisual.vestir_ambiente(env)
	var sol := DirectionalLight3D.new()
	sol.name = "Sol"
	sol.rotation_degrees = Vector3(-40, 30, 0)
	mundo.add_child(sol)
	var m := MalhaLowPoly.new()
	for i in 14:
		for k in 14:
			m.material = [ConstrutorDeCenario.MAT_ASFALTO, ConstrutorDeCenario.MAT_CONCRETO, ConstrutorDeCenario.MAT_CALCADA][(i + k) % 3]
			m.caixa(Vector3(i * 4 - 28, -0.1, -k * 4 + 4), Vector3(4, 0.2, 4), Color(0.6, 0.58, 0.55))
		m.material = ConstrutorDeCenario.MAT_TIJOLO
		m.caixa(Vector3(i * 4 - 28, 4 + i % 3, -40 - i % 2 * 5), Vector3(3.8, 9 + i % 3 * 2, 4), Color(0.6, 0.35, 0.3))
	mundo.add_child(m.instancia(Materiais.cenario()))
	for i in 6:
		var luz := OmniLight3D.new()
		luz.omni_range = 10.0
		luz.position = Vector3(i * 5 - 13, 3.5, -6 - i % 3 * 5)
		mundo.add_child(luz)
	for i in ZUMBIS:
		var z := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(BancoDeDados.inimigo(&"comum"), false, i % 4), true, true)
		mundo.add_child(z)
		z.position = Vector3((i % 9) * 1.3 - 5.2, 0, -2.5 - int(i / 9.0) * 1.6)
		z.tocar(&"zumbi_andar")
	var camera := Camera3D.new()
	camera.fov = 72.0
	mundo.add_child(camera)
	camera.look_at_from_position(Vector3(0, 2.6, 4.5), Vector3(0, 1.0, -6))
	camera.current = true
