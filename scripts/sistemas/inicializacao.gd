extends Control
## Cena inicial: aplica as configurações salvas, valida os dados do jogo (no modo de
## depuração) e mostra a vinheta de abertura: só o símbolo do jogo, uma cabeça de bode 3D
## low-poly girando no escuro (em baixa resolução, como um jogo de PS1), com um berro. Depois
## segue para a loja (menu principal). Qualquer tecla ou clique pula a abertura.

const DURACAO := 2.8

var _bode: Node3D
var _tempo := 0.0
var _vela: ColorRect
var _pulou := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Configuracoes.aplicar_video()
	Configuracoes.aplicar_audio()
	if OS.is_debug_build():
		var problemas := Validacoes.validar_tudo()
		for problema in problemas:
			push_warning("[Validação] " + problema)
		print("[Inicialização] Validação dos dados: %d problema(s)." % problemas.size())
	_montar()
	await get_tree().create_timer(DURACAO).timeout
	_seguir()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.02, 0.025)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	# Mundo 3D próprio em baixa resolução (o container amplia sem filtro: pixels grandes).
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.stretch_shrink = 3
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(container)
	var vista := SubViewport.new()
	vista.own_world_3d = true
	vista.transparent_bg = true
	vista.msaa_3d = Viewport.MSAA_DISABLED
	container.add_child(vista)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.25, 0.22, 0.3)
	ambiente.environment.ambient_light_energy = 0.6
	vista.add_child(ambiente)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.05, 2.6)
	camera.fov = 40.0
	vista.add_child(camera)
	var chave := DirectionalLight3D.new()
	chave.light_color = Color(1.0, 0.9, 0.78)
	chave.light_energy = 1.3
	chave.rotation_degrees = Vector3(-30, 35, 0)
	vista.add_child(chave)
	var contra := OmniLight3D.new()
	contra.position = Vector3(-1.2, 0.8, -1.2)
	contra.light_color = Color(1.0, 0.2, 0.25)
	contra.light_energy = 4.0
	contra.omni_range = 4.0
	vista.add_child(contra)
	var verde := OmniLight3D.new()
	verde.position = Vector3(1.4, -0.6, 0.4)
	verde.light_color = Constantes.COR_VERDE_ACIDO
	verde.light_energy = 1.2
	verde.omni_range = 3.0
	vista.add_child(verde)
	_bode = ModeloDoBode.criar()
	_bode.rotation_degrees = Vector3(8, -70, 0)
	vista.add_child(_bode)
	# Véu preto que abre e fecha a vinheta.
	_vela = ColorRect.new()
	_vela.color = Color(0.02, 0.02, 0.025)
	_vela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vela)
	var tween := create_tween()
	tween.tween_property(_vela, "modulate:a", 0.0, 0.6)
	tween.tween_interval(DURACAO - 1.2)
	tween.tween_property(_vela, "modulate:a", 1.0, 0.5)
	Audio.tocar("berro", -4.0, 0.0, 1.0)


func _process(delta: float) -> void:
	_tempo += delta
	if _bode:
		# Vira de perfil para três quartos e assenta, com um balanço leve.
		var t := clampf(_tempo / 1.6, 0.0, 1.0)
		var suave := 1.0 - pow(1.0 - t, 3.0)
		_bode.rotation_degrees = Vector3(8 + sin(_tempo * 1.3) * 2.0, lerpf(-70.0, -18.0, suave) + sin(_tempo * 0.9) * 3.0, sin(_tempo * 1.1) * 1.5)
		_bode.position.y = sin(_tempo * 1.7) * 0.02


func _input(evento: InputEvent) -> void:
	if (evento is InputEventKey or evento is InputEventMouseButton or evento is InputEventJoypadButton) and evento.is_pressed():
		_seguir()


func _seguir() -> void:
	if _pulou:
		return
	_pulou = true
	Cenas.ir_para_menu()
