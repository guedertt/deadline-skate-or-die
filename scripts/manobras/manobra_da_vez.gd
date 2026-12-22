class_name ManobraDaVez
extends Node
## "Manobra da vez": de tempos em tempos uma manobra aérea liberada é pichada nos muros da
## cidade (e anunciada no HUD). Enquanto ela vale, acertá-la rende ×3 pontos e ×1,5 de dano —
## um motivo para sair da manobra favorita e variar.

const DURACAO := 35.0
const INTERVALO := 20.0
const PRIMEIRA := 25.0
const BONUS_PONTOS := 3.0
const BONUS_DANO := 1.5

var atual: DadosDaManobra = null
var restante := 0.0
var _espera := PRIMEIRA
var _ultima: StringName = &""
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(Constantes.GRUPO_MANOBRA_DA_VEZ)
	_rng.randomize()


func _process(delta: float) -> void:
	if atual:
		restante -= delta
		if restante <= 0.0:
			encerrar()
		return
	_espera -= delta
	if _espera <= 0.0:
		sortear()


## Escolhe uma manobra aérea liberada (nunca a mesma duas vezes seguidas) e anuncia.
func sortear() -> DadosDaManobra:
	var candidatas: Array[DadosDaManobra] = []
	for m: DadosDaManobra in RegistroDeManobras.manobras_disponiveis():
		if m.tipo == DadosDaManobra.Tipo.AEREA and m.id != _ultima:
			candidatas.append(m)
	if candidatas.is_empty():
		_espera = INTERVALO
		return null
	atual = candidatas[_rng.randi() % candidatas.size()]
	_ultima = atual.id
	restante = DURACAO
	Eventos.manobra_da_vez.emit(atual, DURACAO)
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
		if no.has_method("pichar_manobra_da_vez"):
			no.pichar_manobra_da_vez(atual.nome)
	return atual


func encerrar() -> void:
	atual = null
	restante = 0.0
	_espera = INTERVALO
	Eventos.manobra_da_vez.emit(null, 0.0)
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
		if no.has_method("pichar_manobra_da_vez"):
			no.pichar_manobra_da_vez("")


## Vale o bônus para esta manobra agora?
func vale(manobra: DadosDaManobra) -> bool:
	return atual != null and manobra != null and manobra.id == atual.id


## Atalho estático: procura o sistema na árvore (1.0 = sem bônus).
static func bonus_de_pontos(arvore: SceneTree, manobra: DadosDaManobra) -> float:
	var sistema := arvore.get_first_node_in_group(Constantes.GRUPO_MANOBRA_DA_VEZ) as ManobraDaVez if arvore else null
	return BONUS_PONTOS if sistema and sistema.vale(manobra) else 1.0


static func bonus_de_dano(arvore: SceneTree, manobra: DadosDaManobra) -> float:
	var sistema := arvore.get_first_node_in_group(Constantes.GRUPO_MANOBRA_DA_VEZ) as ManobraDaVez if arvore else null
	return BONUS_DANO if sistema and sistema.vale(manobra) else 1.0
