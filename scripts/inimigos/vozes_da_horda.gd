class_name VozesDaHorda
extends Node
## A voz de cada tipo de zumbi: respiração molhada, fala ao contrário, risada abafada, rangido. São quatro caixas de som,
## então nunca tocam mais de quatro vozes ao mesmo tempo. O aviso de golpe sempre passa (tira a voz mais antiga); o resto
## só fala se houver caixa livre. De vez em quando a horda inteira cala por um segundo.

const MAXIMO := 4
const PAUSA_ENTRE_SILENCIOS := Vector2(24.0, 48.0)
const SILENCIO := 1.0

var _caixas: Array[AudioStreamPlayer] = []
var _ate_o_silencio := randf_range(PAUSA_ENTRE_SILENCIOS.x, PAUSA_ENTRE_SILENCIOS.y)
var _calado := 0.0
var _abafando: Tween


func _ready() -> void:
	name = "VozesDaHorda"
	for i in MAXIMO:
		var caixa := AudioStreamPlayer.new()
		caixa.bus = "Efeitos"
		add_child(caixa)
		_caixas.append(caixa)


func _process(delta: float) -> void:
	_calado = maxf(_calado - delta, 0.0)
	_ate_o_silencio -= delta
	if _ate_o_silencio <= 0.0:
		_ate_o_silencio = randf_range(PAUSA_ENTRE_SILENCIOS.x, PAUSA_ENTRE_SILENCIOS.y)
		_calado = SILENCIO
		_abafar()


func _abafar() -> void:
	if tocando() == 0:
		return
	_abafando = create_tween().set_parallel()
	for caixa in _caixas:
		if caixa.playing:
			_abafando.tween_property(caixa, "volume_db", -60.0, 0.15)
	_abafando.chain().tween_callback(_parar_caixas)


func _parar_caixas() -> void:
	for caixa in _caixas:
		caixa.stop()


func em_silencio() -> bool:
	return _calado > 0.0


func tocando() -> int:
	var total := 0
	for caixa in _caixas:
		if caixa.playing:
			total += 1
	return total


## `golpe`: aviso de ataque, sempre se ouve. Devolve se falou.
func falar(inimigo: Inimigo, volume_db: float, golpe := false) -> bool:
	if _calado > 0.0 and not golpe:
		return false
	var som := Audio.som("voz_%s_%s" % [inimigo.dados.id, "golpe" if golpe else str(1 + randi() % 2)])
	if som == null:
		return false
	var camera := get_viewport().get_camera_3d()
	var distancia := camera.global_position.distance_to(inimigo.global_position) if camera else 10.0
	if distancia > 70.0:
		return false
	var livre: AudioStreamPlayer = null
	for caixa in _caixas:
		if not caixa.playing:
			livre = caixa
			break
	if livre == null:
		if not golpe:
			return false
		livre = _caixas[0]
		for caixa in _caixas:
			if caixa.get_playback_position() > livre.get_playback_position():
				livre = caixa
	# Um aviso no meio do abafamento: cala o resto de uma vez, para o aviso sair inteiro.
	if _abafando and _abafando.is_running():
		_abafando.kill()
		_parar_caixas()
	livre.stream = som
	livre.volume_db = minf(volume_db - clampf(distancia / 45.0, 0.0, 1.0) * 22.0, 0.0)
	livre.pitch_scale = randf_range(0.9, 1.1) * (0.82 if inimigo.elite else 1.0)
	livre.play()
	return true
