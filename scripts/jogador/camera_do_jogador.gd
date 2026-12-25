class_name CameraDoJogador
extends Node3D
## Câmera em terceira pessoa: órbita com o mouse (ou analógico direito), acompanhamento
## suave, colisão com o cenário (SpringArm3D), seguimento automático opcional em alta
## velocidade, FOV dinâmico pela velocidade e tremor baseado em "trauma".

const DISTANCIA := 6.2
const DISTANCIA_CHEFE := 8.5
const ALTURA := 1.7
## Campo de visão (graus) em que o jogo foi feito; a opção soma ou tira dele.
const CAMPO_PADRAO := 72.0
const INCLINACAO_MIN := -65.0
const INCLINACAO_MAX := 28.0

var jogador: Jogador
var camera: Camera3D
var _pivo_inclinacao: Node3D
var _braco: SpringArm3D
var _yaw := 0.0
var _inclinacao := deg_to_rad(-16.0)
var _trauma := 0.0
var _ruido := FastNoiseLite.new()
var _tempo := 0.0
var _tempo_sem_mouse := 10.0
var _distancia_alvo := DISTANCIA
var _distancia_atual := DISTANCIA
var _fov_atual := 72.0


func _ready() -> void:
	jogador = get_parent() as Jogador
	top_level = true
	_pivo_inclinacao = Node3D.new()
	_pivo_inclinacao.name = "PivoInclinacao"
	add_child(_pivo_inclinacao)
	_braco = SpringArm3D.new()
	_braco.name = "Braco"
	_braco.spring_length = DISTANCIA
	_braco.collision_mask = Constantes.CAMADA_MUNDO
	_braco.margin = 0.25
	var esfera := SphereShape3D.new()
	esfera.radius = 0.3
	_braco.shape = esfera
	_pivo_inclinacao.add_child(_braco)
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = 72.0
	camera.near = 0.08
	_seguir_opcoes()
	Configuracoes.alterado.connect(_seguir_opcoes)
	_braco.add_child(camera)
	camera.current = true
	_ruido.seed = randi()
	_ruido.frequency = 2.0
	if jogador:
		_braco.add_excluded_object(jogador.get_rid())
		_yaw = jogador.rumo + PI
		global_position = jogador.global_position + Vector3(0, ALTURA, 0)
	Eventos.tremer_camera.connect(adicionar_trauma)
	Eventos.chefe_surgiu.connect(func(_c, _d): _distancia_alvo = DISTANCIA_CHEFE)
	Eventos.chefe_derrotado.connect(func(_d): _distancia_alvo = DISTANCIA)


## Tomada de vídeo de skate: câmera baixa e perto, lente aberta. `peso` 0–1 (0 = câmera normal).
var tomada := 0.0


func _seguir_opcoes() -> void:
	camera.far = float(Configuracoes.nivel("distancia_de_visao", Configuracoes.distancia))


func yaw() -> float:
	return _yaw


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sensibilidade := Configuracoes.sensibilidade_mouse * 0.0024
		_yaw -= evento.relative.x * sensibilidade
		var sinal := -1.0 if Configuracoes.inverter_y else 1.0
		_inclinacao -= evento.relative.y * sensibilidade * sinal
		_inclinacao = clampf(_inclinacao, deg_to_rad(INCLINACAO_MIN), deg_to_rad(INCLINACAO_MAX))
		_tempo_sem_mouse = 0.0


## Arrasto do dedo na tela do celular, em radianos.
func girar(quanto: Vector2) -> void:
	_yaw -= quanto.x
	_inclinacao = clampf(_inclinacao - quanto.y * (-1.0 if Configuracoes.inverter_y else 1.0), deg_to_rad(INCLINACAO_MIN), deg_to_rad(INCLINACAO_MAX))
	_tempo_sem_mouse = 0.0


func _process(delta: float) -> void:
	if jogador == null:
		return
	_tempo += delta
	_tempo_sem_mouse += delta
	var analogico := Input.get_vector("camera_esquerda", "camera_direita", "camera_cima", "camera_baixo")
	if analogico.length() > 0.1:
		_yaw -= analogico.x * 2.8 * Configuracoes.sensibilidade_mouse * delta
		_inclinacao = clampf(_inclinacao - analogico.y * 1.8 * delta, deg_to_rad(INCLINACAO_MIN), deg_to_rad(INCLINACAO_MAX))
		_tempo_sem_mouse = 0.0
	var velocidade := jogador.velocidade_horizontal()
	if Configuracoes.camera_automatica and jogador.no_skate and _tempo_sem_mouse > 1.3 and velocidade > 5.0:
		var direcao := FuncoesAuxiliares.rumo_da_direcao(Vector3(jogador.velocity.x, 0, jogador.velocity.z))
		_yaw = lerp_angle(_yaw, direcao + PI, 1.0 - exp(-1.4 * delta))
	var alvo := jogador.global_position + Vector3(0, lerpf(ALTURA, 0.75, tomada), 0)
	var posicao := global_position
	posicao.x = lerpf(posicao.x, alvo.x, 1.0 - exp(-16.0 * delta))
	posicao.z = lerpf(posicao.z, alvo.z, 1.0 - exp(-16.0 * delta))
	posicao.y = lerpf(posicao.y, alvo.y, 1.0 - exp(-lerpf(9.0, 40.0, tomada) * delta))
	global_position = _do_lado_de_ca(posicao)
	rotation = Vector3(0, _yaw, 0)
	_pivo_inclinacao.rotation = Vector3(lerp_angle(_inclinacao, deg_to_rad(7.0), tomada), 0, 0)
	_distancia_atual = lerpf(_distancia_atual, _distancia_alvo, 1.0 - exp(-2.0 * delta))
	_braco.spring_length = lerpf(_distancia_atual, 3.1, tomada)
	var fov_alvo := 70.0 + clampf(velocidade / 13.0, 0.0, 1.4) * 11.0
	_fov_atual = lerpf(_fov_atual, fov_alvo, 1.0 - exp(-4.0 * delta))
	camera.fov = lerpf(_fov_atual, 98.0, tomada) + Configuracoes.campo_de_visao - CAMPO_PADRAO
	_trauma = max(_trauma - delta * 1.7, 0.0)
	var forca := _trauma * _trauma * Configuracoes.forca_do_tremor()
	camera.h_offset = forca * 0.55 * _ruido.get_noise_2d(_tempo * 40.0, 0.0)
	camera.v_offset = forca * 0.45 * _ruido.get_noise_2d(0.0, _tempo * 40.0)
	camera.rotation.z = forca * 0.07 * _ruido.get_noise_2d(_tempo * 30.0, 50.0)


## O pivô anda atrasado em relação ao skatista: numa subida brusca (rampa, piscina, telhado) ele podia ficar do outro
## lado do chão, e o braço, que só colide dali para trás, mostrava a cidade por baixo. Se há parede ou chão entre os
## dois, o pivô para antes dela.
func _do_lado_de_ca(posicao: Vector3) -> Vector3:
	var peito := jogador.global_position + Vector3(0, 0.75, 0)
	if posicao.distance_squared_to(peito) < 0.01:
		return posicao
	var raio := PhysicsRayQueryParameters3D.create(peito, posicao, Constantes.CAMADA_MUNDO, [jogador.get_rid()])
	var batida := get_world_3d().direct_space_state.intersect_ray(raio)
	if batida.is_empty():
		return posicao
	return (batida["position"] as Vector3).move_toward(peito, 0.35)


func adicionar_trauma(valor: float) -> void:
	_trauma = min(_trauma + valor, 1.0)
