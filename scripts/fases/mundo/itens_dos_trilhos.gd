class_name ItensDosTrilhos
extends Node
## Gemas e latinhas em cima dos corrimãos: só quem está deslizando pega. Cada trilho comprido perto
## do jogador recebe uma fileira, reposta um tempo depois de ser recolhida.

const COMPRIMENTO_MINIMO := 5.0
const ESPACO := 2.2
const MAXIMO_POR_TRILHO := 8
const MAXIMO_DE_TRILHOS := 10
const ALCANCE := 55.0
## Além disso a fileira é recolhida (volta quando o jogador voltar).
const LONGE := 75.0
const REPOSICAO := 40.0

var jogador: Jogador
var recompensas: SistemaDeRecompensas
## Trilho → {itens, volta}: `volta` = segundos até repor.
var _fileiras: Dictionary = {}
var _tique := 0.0


func _physics_process(delta: float) -> void:
	_tique -= delta
	if _tique > 0.0:
		return
	_tique = 1.0
	atualizar(1.0)


func atualizar(passou: float) -> void:
	for trilho in _fileiras.keys():
		var f: Dictionary = _fileiras[trilho]
		if not is_instance_valid(trilho):
			_fileiras.erase(trilho)
			continue
		f["itens"] = (f["itens"] as Array).filter(func(i: Dictionary) -> bool: return not i.get("coletado", false))
		if (f["itens"] as Array).is_empty():
			f["volta"] -= passou
			if f["volta"] <= 0.0:
				_fileiras.erase(trilho)
		elif _distancia(trilho) > LONGE:
			for item: Dictionary in f["itens"]:
				recompensas.recolher(item)
			_fileiras.erase(trilho)
	var cheios := 0
	for f: Dictionary in _fileiras.values():
		cheios += 0 if (f["itens"] as Array).is_empty() else 1
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		if cheios >= MAXIMO_DE_TRILHOS:
			return
		var trilho := no as Trilho
		if trilho == null or _fileiras.has(trilho) or trilho.comprimento() < COMPRIMENTO_MINIMO or trilho == jogador.skate.trilho_atual:
			continue
		if _distancia(trilho) > ALCANCE:
			continue
		_encher(trilho)
		cheios += 1


func _distancia(trilho: Trilho) -> float:
	return trilho.ponto_mais_proximo(jogador.global_position).distance_to(jogador.global_position)


func _encher(trilho: Trilho) -> void:
	var quantos := mini(int(trilho.comprimento() / ESPACO), MAXIMO_POR_TRILHO)
	var itens := []
	for i in quantos:
		var ponto := trilho.ponto_em((i + 0.5) / quantos) + Vector3(0, 0.55, 0)
		# Uma latinha a cada quatro; o resto é XP.
		itens.append(recompensas.soltar("latinha" if i % 4 == 2 else "xp", ponto, 1.0, true, true))
	_fileiras[trilho] = {"itens": itens.filter(func(i: Dictionary) -> bool: return not i.is_empty()), "volta": REPOSICAO}
