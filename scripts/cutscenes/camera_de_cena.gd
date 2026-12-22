class_name CameraDeCena
extends Camera3D
## A câmera das cutscenes: fica parada (respirando), viaja de um plano a outro, corre num trilho ou
## acompanha um boneco. Posições no espaço do lugar.

enum Modo { PLANO, SEGUE, TRILHO }

const RESPIRO := 0.018

var modo := Modo.PLANO
var tremor := 0.0
## 0 = lente comum; 1 = olho de peixe (o vidro da CenaDeCutscene distorce a imagem).
var peixe := 0.0
var _pos := Vector3(0, 2, -6)
var _mira := Vector3.ZERO
var _de: Array = []
var _para: Array = []
var _t := 0.0
var _dur := 0.0
var _alvo: Node3D
var _desvio := Vector3.ZERO
var _desvio_da_mira := Vector3.ZERO
var _rumo := 0.0
var _suave := 6.0
var _trajeto: TrajetoDeCena
var _giro := 0.0
var _tempo := 0.0
var _fov := 48.0


## Vai até (ou corta, com duracao 0) uma posição olhando para a mira.
func plano(pos: Vector3, mira: Vector3, duracao: float, campo: float, giro: float) -> void:
	var estava := [_pos, _mira, _fov, _giro]
	modo = Modo.PLANO
	_alvo = null
	_para = [pos, mira, campo, giro]
	_dur = duracao
	_t = 0.0
	if duracao <= 0.0:
		_pos = pos
		_mira = mira
		_fov = campo
		_giro = giro
		_de = _para
	else:
		_de = estava


## Acompanha um boneco: `desvio` e `mira` no espaço dele (+Z para onde ele vai). Com `parada`, a câmera
## não sai do lugar (pos = desvio) e só vira para ele.
func seguir(alvo: Node3D, desvio: Vector3, mira: Vector3, campo: float, giro: float, parada := false, suave := 6.0) -> void:
	modo = Modo.SEGUE
	_alvo = alvo
	_desvio = desvio
	_desvio_da_mira = mira
	_suave = suave
	_fov = campo
	_giro = giro
	_dur = -1.0 if parada else 0.0
	_rumo = _rumo_do_alvo()
	_t = 0.0
	if not parada:
		_pos = _lugar_do_alvo() + Basis(Vector3.UP, _rumo) * _desvio
	else:
		_pos = desvio
	_mira = _lugar_do_alvo() + Basis(Vector3.UP, _rumo) * _desvio_da_mira


## Corre pelos pontos em `duracao`, olhando para um boneco ou para um ponto.
func trilho(pontos: Array, mira: Variant, duracao: float, campo: float) -> void:
	modo = Modo.TRILHO
	_trajeto = TrajetoDeCena.new(pontos)
	_dur = maxf(duracao, 0.1)
	_t = 0.0
	_fov = campo
	_giro = 0.0
	_alvo = mira as Node3D if mira is Node3D else null
	if mira is Vector3:
		_mira = mira
	else:
		_mira = _lugar_do_alvo() + Vector3(0, 1.1, 0)
	_pos = _trajeto.amostra(0.0)


func _lugar_do_alvo() -> Vector3:
	if not is_instance_valid(_alvo):
		return _mira
	var pai := get_parent() as Node3D
	var lugar := pai.global_transform.affine_inverse() * _alvo.global_position
	# Ollie: a câmera sobe junto com o skatista.
	if _alvo is AtorDeCena and (_alvo as AtorDeCena).boneco:
		lugar.y += (_alvo as AtorDeCena).boneco.position.y * 0.85
	return lugar


func _rumo_do_alvo() -> float:
	if not is_instance_valid(_alvo):
		return _rumo
	var f := _alvo.global_basis.z
	return atan2(f.x, f.z)


func atualizar(delta: float) -> void:
	_tempo += delta
	_t += delta
	match modo:
		Modo.PLANO:
			if _dur > 0.0 and not _de.is_empty():
				var p := clampf(_t / _dur, 0.0, 1.0)
				p = p * p * (3.0 - 2.0 * p)
				_pos = (_de[0] as Vector3).lerp(_para[0], p)
				_mira = (_de[1] as Vector3).lerp(_para[1], p)
				_fov = lerpf(_de[2], _para[2], p)
				_giro = lerpf(_de[3], _para[3], p)
		Modo.SEGUE:
			_rumo = lerp_angle(_rumo, _rumo_do_alvo(), 1.0 - exp(-3.5 * delta))
			var base := Basis(Vector3.UP, _rumo)
			var fator := 1.0 - exp(-_suave * delta)
			if _dur >= 0.0:
				_pos = _pos.lerp(_lugar_do_alvo() + base * _desvio, fator)
			_mira = _mira.lerp(_lugar_do_alvo() + base * _desvio_da_mira, 1.0 - exp(-12.0 * delta))
		Modo.TRILHO:
			var p := clampf(_t / _dur, 0.0, 1.0)
			_pos = _trajeto.amostra(p * p * (3.0 - 2.0 * p))
			if is_instance_valid(_alvo):
				_mira = _mira.lerp(_lugar_do_alvo() + Vector3(0, 1.1, 0), 1.0 - exp(-10.0 * delta))
	tremor = move_toward(tremor, 0.0, delta * 1.4)
	var forca := 0.35 if Configuracoes.reduzir_efeitos else 1.0
	var respiro := Vector3(sin(_tempo * 0.9), sin(_tempo * 1.3 + 1.0), sin(_tempo * 0.7 + 2.0)) * RESPIRO
	var tremida := Vector3(sin(_tempo * 61.0), sin(_tempo * 73.0 + 1.0), 0) * tremor * 0.09 * forca
	position = _pos + respiro
	fov = _fov
	var pai := get_parent() as Node3D
	var olhar := pai.global_transform * (_mira + respiro * 0.6 + tremida)
	var frente := olhar - global_position
	if frente.length() > 0.02:
		look_at(olhar, Vector3.UP if absf(frente.normalized().y) < 0.985 else Vector3.FORWARD)
		rotate_object_local(Vector3.BACK, deg_to_rad(_giro) + tremor * sin(_tempo * 47.0) * 0.012 * forca)
