class_name EntradaDaFase
extends Node
## Entrada da fase: passeio de câmera de 3 s com o jogo parado. Primeiro a imagem forte do lugar,
## depois o nome da fase (NomeDaFase, um objeto do cenário) e, sem corte, a câmera pousa exatamente na
## do skatista. Qualquer tecla pula. Nas pistas bônus e com "reduzir efeitos" é um plano só.

signal terminou

## Desligada nos testes e nas capturas que medem o jogo em si.
static var ativa := true

const TEMPO_DA_IMAGEM := 1.15
const TEMPO_DO_NOME := 1.15
const TEMPO_DA_CHEGADA := 0.75
const TEMPO_DO_BONUS := 0.8
const TEMPO_DO_PULO := 0.15

var pulada := false
var camera: Camera3D
var _jogador: Jogador
var _forte: Array = []
var _nome: NomeDaFase
var _hud: Control
var _tempo := 0.0
var _inicio_da_chegada := 0.0
var _duracao_da_chegada := TEMPO_DA_CHEGADA
var _de := Transform3D.IDENTITY
var _acabou := false


## `forte`: [posição da câmera, ponto olhado] ou vazio.
func iniciar(jogador: Jogador, nome: NomeDaFase, forte: Array, hud: Control) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100  # depois da câmera do jogador
	_jogador = jogador
	_nome = nome
	_hud = hud
	_forte = [] if Configuracoes.reduzir_efeitos or Corrida.em_bonus() else forte
	_inicio_da_chegada = (TEMPO_DA_IMAGEM if not _forte.is_empty() else 0.0) + (TEMPO_DO_BONUS if Corrida.em_bonus() else TEMPO_DO_NOME)
	# A câmera do skatista continua se assentando atrás dele durante a pausa, sem ouvir o mouse.
	_jogador.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	_jogador.camera.set_process_unhandled_input(false)
	if _hud:
		_hud.visible = false
	camera = Camera3D.new()
	camera.name = "CameraDaEntrada"
	camera.far = 400.0
	camera.fov = 62.0
	add_child(camera)
	camera.current = true
	get_tree().paused = true
	Audio.tocar("spray", -6.0)
	_posicionar()


func duracao() -> float:
	return _inicio_da_chegada + _duracao_da_chegada


func _process(delta: float) -> void:
	if _acabou:
		return
	_tempo += minf(delta, 0.05)
	_posicionar()
	if _tempo >= duracao():
		_terminar()


func _posicionar() -> void:
	if _tempo < _inicio_da_chegada or (_de == Transform3D.IDENTITY and _tempo < 0.001):
		_de = _plano(_tempo)
		camera.global_transform = _de
		return
	var alvo := _jogador.camera.camera
	var t := clampf((_tempo - _inicio_da_chegada) / _duracao_da_chegada, 0.0, 1.0)
	t = t * t * (3.0 - 2.0 * t)
	camera.global_transform = _de.interpolate_with(alvo.global_transform, t)
	camera.fov = lerpf(62.0, alvo.fov, t)


## Imagem forte (a câmera avança devagar) e depois o nome (de lado, chegando perto).
func _plano(tempo: float) -> Transform3D:
	if not _forte.is_empty() and tempo < TEMPO_DA_IMAGEM:
		var olho: Vector3 = _forte[0]
		var alvo: Vector3 = _forte[1]
		return _olhar(olho.lerp(alvo, 0.12 * tempo / TEMPO_DA_IMAGEM), alvo)
	var t := tempo - (TEMPO_DA_IMAGEM if not _forte.is_empty() else 0.0)
	var alvo := _nome.alvo()
	var base := _nome.global_basis.orthonormalized()
	return _olhar(alvo + base.z * (9.6 - t * 1.4) + base.x * (2.2 - t * 1.8) + Vector3(0, -0.6, 0), alvo)


func _olhar(olho: Vector3, alvo: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(alvo - olho, Vector3.UP), olho)


func pular() -> void:
	if pulada or _tempo >= _inicio_da_chegada:
		return
	pulada = true
	_inicio_da_chegada = _tempo
	_duracao_da_chegada = TEMPO_DO_PULO


func _input(evento: InputEvent) -> void:
	if _acabou:
		return
	var apertou: bool = (evento is InputEventKey and evento.pressed and not evento.echo) or (evento is InputEventMouseButton and evento.pressed) \
		or (evento is InputEventJoypadButton and evento.pressed)
	if apertou:
		get_viewport().set_input_as_handled()
		pular()


func _terminar() -> void:
	_acabou = true
	_jogador.camera.process_mode = Node.PROCESS_MODE_INHERIT
	_jogador.camera.set_process_unhandled_input(true)
	_jogador.camera.camera.current = true
	if _hud:
		_hud.visible = true
	get_tree().paused = false
	terminou.emit()
	queue_free()
