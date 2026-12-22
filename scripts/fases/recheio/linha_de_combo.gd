class_name LinhaDeCombo
extends Node3D
## Linha de combo com nome: 5 a 8 coisas para manobrar, uma apontando para a outra. Passar por todas
## na ordem (de qualquer uma das pontas) sem deixar o combo morrer completa a linha. A primeira vez
## na fase rende o prêmio cheio; as outras, uma parte.

const RAIO := 2.6
## Tempo para chegar na próxima (a janela do combo é a outra trava).
const PRAZO := 6.0
const PONTOS := 1800

var nome := ""
## Cada passo: [tipo, ponto de entrada, ponto de saída].
var passos: Array = []
var feita := false
var vezes := 0
var _indice := 0
var _sentido := 1
var _sem_avancar := 0.0
var _rotulos: Array[Label3D] = []


func _ready() -> void:
	for ponta: int in [0, passos.size() - 1]:
		var primeiro: Array = passos[ponta]
		var frente: Vector3 = ((primeiro[2] as Vector3) - (primeiro[1] as Vector3)) * (1.0 if ponta == 0 else -1.0)
		frente.y = 0.0
		frente = frente.normalized()
		var r := PontoDoMundo.placa_pichada(nome + " ››", 58, Color(Constantes.COR_VERDE_ACIDO, 0.8), true)
		r.visibility_range_end = 45.0
		add_child(r)
		var de: Vector3 = primeiro[1] if ponta == 0 else primeiro[2]
		# Deitada no chão, para ler vindo de trás.
		r.global_transform = Transform3D(Basis(Vector3.UP, atan2(-frente.x, -frente.z)) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(de.x, 0.07, de.z) - frente * 2.6)
		_rotulos.append(r)


func progresso() -> int:
	return _indice


func _perto(p: Vector3, passo: Array) -> bool:
	var a: Vector3 = passo[1]
	var b: Vector3 = passo[2]
	var q := Geometry3D.get_closest_point_to_segment(p, a, b)
	return Vector2(p.x - q.x, p.z - q.z).length() < RAIO and p.y > minf(a.y, b.y) - 1.0 and p.y < maxf(a.y, b.y) + 5.0


## Um passo da verificação (os testes chamam direto).
func acompanhar(p: Vector3, em_combo: bool, delta: float) -> void:
	if not em_combo:
		_indice = 0
		return
	if _indice == 0:
		for sentido: int in [1, -1]:
			if _perto(p, passos[0 if sentido == 1 else -1]):
				_sentido = sentido
				_indice = 1
				_sem_avancar = 0.0
				return
		return
	_sem_avancar += delta
	if _perto(p, passos[_indice if _sentido == 1 else -1 - _indice]):
		_indice += 1
		_sem_avancar = 0.0
		if _indice >= passos.size():
			_indice = 0
			_completar()
	elif _sem_avancar > PRAZO:
		_indice = 0


func _physics_process(delta: float) -> void:
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if j == null or not j.pode_agir():
		return
	acompanhar(j.global_position, j.combos.esta_ativo(), delta)


func _completar() -> void:
	var primeira := not feita
	feita = true
	vezes += 1
	for r in _rotulos:
		r.modulate = Color(Constantes.COR_AMARELO, 0.8)
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if j:
		j.combos.acrescentar(nome, PONTOS if primeira else PONTOS / 4)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, ("LINHA NOVA! %s" if primeira else "%s") % nome, {"cor": Constantes.COR_VERDE_ACIDO})
	Audio.tocar("combo_especial" if primeira else "combo", -4.0, 0.0, 1.1)
	if primeira:
		Salvamento.incrementar("linhas_de_combo")
		var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
		if recompensas and j:
			for i in 4:
				recompensas.soltar("latinha", j.global_position + Vector3(randf_range(-2, 2), 0.3, randf_range(-2, 2)), 1.0 + Corrida.ciclo)
