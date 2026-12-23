class_name Movimentacao
extends Node
## Movimentação a pé: mais lenta e menos eficiente que o skate (de propósito), com corrida,
## pulo e aceleração suave. Útil para interagir com objetos e em espaços apertados.

const VELOCIDADE_BASE := 4.3
const MULTIPLICADOR_CORRIDA := 1.55
const ACELERACAO_CHAO := 28.0
const ACELERACAO_AR := 7.0
const PULO := 6.2
const VELOCIDADE_GIRO := 12.0
## Rolamento (ação "derrapar" a pé): esquiva rápida para a direção do movimento, invencível no começo.
const ROLAMENTO_DURACAO := 0.45
const ROLAMENTO_INVENCIVEL := 0.3
const ROLAMENTO_RECARGA := 0.8
const ROLAMENTO_VELOCIDADE := 9.5

@onready var jogador: Jogador = get_parent()

var correndo := false
var _estava_no_chao := true
var _tempo_no_ar := 0.0
## Golpe a pé em andamento: trava a direção e aplica o avanço do golpe.
var _golpe_tempo := 0.0
var _golpe_impulso := Vector3.ZERO
var _rolamento := 0.0
var _toque_de_rolar := 0.0
var _recarga_rolamento := 0.0
var _rolamento_direcao := Vector3.ZERO


## Trava a movimentação por `duracao` segundos, avançando com `impulso` (m/s, decai).
func iniciar_golpe(duracao: float, impulso: Vector3) -> void:
	_golpe_tempo = duracao
	_golpe_impulso = impulso


## Rolando agora (esquiva a pé).
func rolando() -> bool:
	return _rolamento > 0.0


## Começa o rolamento se der (no chão, sem golpe, fora da recarga). Devolve se começou.
func tentar_rolar(direcao: Vector3) -> bool:
	var j := jogador
	if _rolamento > 0.0 or _golpe_tempo > 0.0 or _recarga_rolamento > 0.0 or not j.is_on_floor() or not j.pode_agir():
		return false
	if direcao.length() < 0.1:
		direcao = Vector3(sin(j.rumo), 0.0, cos(j.rumo))
	_rolamento_direcao = FuncoesAuxiliares.achatar(direcao).normalized()
	_rolamento = ROLAMENTO_DURACAO
	_recarga_rolamento = ROLAMENTO_DURACAO + ROLAMENTO_RECARGA
	j.rumo = FuncoesAuxiliares.rumo_da_direcao(_rolamento_direcao)
	j.esquivar(ROLAMENTO_INVENCIVEL)
	j.animacoes.ao_rolar(ROLAMENTO_DURACAO)
	Audio.tocar("aterrissagem", -9.0, 0.1, 1.3)
	EfeitosVisuais.particulas(j.global_position + Vector3(0, 0.1, 0), Color(0.6, 0.58, 0.52), 8, 2.0, 0.12, 0.4, 3.0)
	return true


func processar_fisica(delta: float) -> void:
	var j := jogador
	var direcao := j.entrada_no_mundo()
	_recarga_rolamento = maxf(_recarga_rolamento - delta, 0.0)
	_toque_de_rolar -= delta
	if Configuracoes.apertou_agora("derrapar"):
		_toque_de_rolar = Derrapada.TOQUE_GUARDADO
	if _toque_de_rolar > 0.0 and tentar_rolar(direcao):
		_toque_de_rolar = 0.0
	correndo = Input.is_action_pressed("acelerar") and direcao.length() > 0.1
	var velocidade_alvo := VELOCIDADE_BASE * j.atributos.velocidade_caminhada * (MULTIPLICADOR_CORRIDA if correndo else 1.0)
	var horizontal := Vector3(j.velocity.x, 0.0, j.velocity.z)
	var aceleracao := ACELERACAO_CHAO if j.is_on_floor() else ACELERACAO_AR
	if _rolamento > 0.0:
		# Rolando: velocidade fixa na direção do rolamento, perdendo força no fim.
		_rolamento -= delta
		var fracao := 1.0 - _rolamento / ROLAMENTO_DURACAO
		horizontal = _rolamento_direcao * ROLAMENTO_VELOCIDADE * lerpf(1.0, 0.4, fracao * fracao)
		direcao = Vector3.ZERO
		correndo = false
	elif _golpe_tempo > 0.0:
		# Durante o golpe: anda só o que o golpe manda (voadora, ombrada) e quase não vira.
		_golpe_tempo -= delta
		_golpe_impulso = _golpe_impulso.move_toward(Vector3.ZERO, 26.0 * delta)
		horizontal = horizontal.move_toward(_golpe_impulso, 60.0 * delta)
		direcao = direcao * 0.15
		correndo = false
	else:
		horizontal = horizontal.move_toward(direcao * velocidade_alvo, aceleracao * delta)
	j.velocity.x = horizontal.x
	j.velocity.z = horizontal.z
	if j.is_on_floor():
		if j.velocity.y < 0.0:
			j.velocity.y = -0.5
		if Input.is_action_just_pressed("pular") and j.pode_agir() and _rolamento <= 0.0:
			j.velocity.y = PULO
			Audio.tocar("ollie", -8.0, 0.1, 0.8)
	else:
		j.velocity.y -= Jogador.GRAVIDADE * delta
	if direcao.length() > 0.1:
		var alvo := FuncoesAuxiliares.rumo_da_direcao(direcao)
		j.rumo = lerp_angle(j.rumo, alvo, 1.0 - exp(-VELOCIDADE_GIRO * delta))
	j.move_and_slide()
	var no_chao := j.is_on_floor()
	if no_chao and not _estava_no_chao and _tempo_no_ar > 0.25:
		j.animacoes.ao_aterrissar(_tempo_no_ar)
	_tempo_no_ar = 0.0 if no_chao else _tempo_no_ar + delta
	_estava_no_chao = no_chao
