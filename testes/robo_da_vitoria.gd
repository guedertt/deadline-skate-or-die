class_name RoboDaVitoria
extends RoboDePontos
## O robô de pontos jogando a fase do começo até o chefe cair, e desta vez ele morre: mede quantas vezes cada jeito
## de jogar vence, em quantos segundos saem as três primeiras cartas e quanto duram minichefe e chefe.
## Usado por ferramentas/qa/medir_vitorias.sh.

## Com menos vida do que isto (em fração), ele larga o grupo e vai buscar a cura mais perto.
const PROCURA_CURA := 0.55
const ATE_ONDE_BUSCA := 26.0

var _medidas := {"tres_cartas": 0, "nivel_no_chefe": 0, "mini": 0, "chefe": 0, "golpes_levados": 0}
var _surgiu := {}
var _morto := false


func preparar(qual: String, indice: int, semente: int) -> void:
	bate_e_sai = true
	super(qual, indice, semente)
	Eventos.chefe_surgiu.connect(_ao_surgir)
	Eventos.chefe_derrotado.connect(_ao_derrotar)
	Eventos.jogador_morreu.connect(_ao_morrer)
	Eventos.jogador_ferido.connect(_ao_apanhar)


func _ao_apanhar(_dano_levado: float, _origem: Vector3) -> void:
	_medidas["golpes_levados"] += 1


func _ao_surgir(_chefe: Node, dados: DadosDoChefe) -> void:
	_surgiu[String(dados.id)] = jogo.tempo
	if not dados.eh_mini:
		_medidas["nivel_no_chefe"] = jogo.xp.nivel


func _ao_derrotar(dados: DadosDoChefe) -> void:
	_medidas["mini" if dados.eh_mini else "chefe"] = snappedf(jogo.tempo - float(_surgiu.get(String(dados.id), jogo.tempo)), 0.1)


func _ao_morrer() -> void:
	_morto = true


func _physics_process(delta: float) -> void:
	if _fim or jogo == null or jogo.jogador == null:
		return
	if _morto or jogo.encerrada or jogo.chefes.chefe_final_morto:
		_encerrar()
		return
	if _medidas["tres_cartas"] == 0 and jogo.xp.nivel >= 4:
		_medidas["tres_cartas"] = snappedf(jogo.tempo, 1.0)
	var j := jogo.jogador
	var vida := j.vida
	super(delta)
	# O robô de pontos se cura sozinho a cada quadro; este não.
	if not get_tree().paused and vida < j.atributos.vida_maxima:
		j.vida = minf(vida, j.vida)


func _alvo(j: Jogador) -> Node3D:
	if j.vida < j.atributos.vida_maxima * PROCURA_CURA:
		var perto := ATE_ONDE_BUSCA
		var cura: Node3D
		for c in _curas():
			var d := FuncoesAuxiliares.distancia_horizontal(c.global_position, j.global_position)
			if d < perto:
				perto = d
				cura = c
		if cura:
			return cura
	return super(j)


func _curas() -> Array[Node3D]:
	var lista: Array[Node3D] = []
	for item in (get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas).ativos:
		if item["tipo"] == "cura" and is_instance_valid(item["no"]):
			lista.append(item["no"])
	return lista


func _marcos() -> void:
	pass


func _encerrar() -> void:
	_fim = true
	_medidas.merge({"venceu": jogo.chefes.chefe_final_morto, "tempo": snappedf(jogo.tempo, 1.0), "nivel": jogo.xp.nivel, "pontos": jogo.pontos_da_fase(), "abates": medidas["abates"],
		"latinhas": Corrida.latinhas_coletadas, "vida": int(jogo.jogador.atributos.vida_maxima)})
	terminou.emit(_medidas)
