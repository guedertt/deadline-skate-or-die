class_name TetoDeDanoDoChefe
extends RefCounted
## Casca grossa: segura o dano que passaria do ritmo de uma luta de verdade, para nenhuma combinação derrubar
## um chefe em menos de 35 s. Funciona como um balde: cabe um golpe enorme (FOLGA da vida), que volta a encher
## aos poucos. Dentro dele o dano entra inteiro; o que transborda entra só um pouco. A montagem média
## (uns 110 s de luta ou mais) nunca chega no fundo do balde.

const FOLGA := 0.18
const SEGUNDOS := 110.0
const O_QUE_TRANSBORDA := 0.05
## Mas nunca mais do que isto da vida por golpe.
const MAXIMO_DO_TRANSBORDO := 0.002

var _vida := 1.0
var _balde := 0.0


func _init(vida_maxima: float) -> void:
	_vida = vida_maxima
	_balde = _vida * FOLGA


func passar(segundos: float) -> void:
	_balde = minf(_balde + _vida / SEGUNDOS * segundos, _vida * FOLGA)


## Quanto do golpe entra de verdade.
func limitar(dano: float) -> float:
	var inteiro := minf(dano, _balde)
	_balde -= inteiro
	return inteiro + minf((dano - inteiro) * O_QUE_TRANSBORDA, _vida * MAXIMO_DO_TRANSBORDO)
