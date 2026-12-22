class_name GoelaDoGlubao
extends Node
## Vigia a descida da Goela do Glubão: entrar perto da boca e sair pelo fim sem cair nem abandonar o
## trilho. Pular um zumbi agarrado e voltar para a mesma borda vale. Descida inteira = feito
## "goela_completa" (abre a saída secreta para o Tobogã Sem Fim).

signal completou

const ENTRADA := 0.1
const SAIDA := 0.965
const PONTOS := 5000

var trilhos: Array[Trilho] = []
var completa := false
var _atual: Trilho
var _ultimo := 0.0


func _physics_process(_delta: float) -> void:
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if j == null or not j.no_skate:
		_atual = null
		return
	var grindando := j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND
	acompanhar(j.skate.trilho_atual if grindando else null, j.skate._parametro_grind, j.corrimao.em_voo_de_linha(),
		j.skate.estado == ControladorDoSkate.EstadoSkate.CAIDO)


## `trilho` = onde ele desliza agora (null fora do grind).
func acompanhar(trilho: Trilho, parametro: float, em_voo: bool, caido: bool) -> void:
	if caido:
		_atual = null
		return
	if _atual == null:
		if trilho in trilhos and parametro <= ENTRADA:
			_atual = trilho
			_ultimo = parametro
		return
	if trilho == _atual:
		if parametro < _ultimo - 0.03:
			_atual = null  # subiu a goela: não vale
			return
		_ultimo = maxf(_ultimo, parametro)
		return
	if trilho == null and _ultimo >= SAIDA:
		_atual = null
		_festejar()
	elif trilho != null or not em_voo:
		_atual = null


func _festejar() -> void:
	Eventos.feito_da_fase.emit("goela_completa")
	completou.emit()
	var pontuacao := get_tree().get_first_node_in_group(Constantes.GRUPO_PONTUACAO) as SistemaDePontuacao
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if pontuacao and j:
		pontuacao.adicionar(PONTOS if not completa else PONTOS / 5, j.global_position + Vector3(0, 2.0, 0))
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "GOELA INTEIRA!", {"fixo": not completa})
	Audio.tocar("combo_especial", 0.0)
	completa = true
