class_name RoboDoSufoco
extends RoboDePontos
## O robô de pontos jogando só o Sufoco, e desta vez ele morre: mede quantas vezes cada jeito de jogar chega ao
## amanhecer. Entra com o nível e as cartas do fim da fase, como quem acabou de derrubar o chefe.
## Usado por ferramentas/qa/medir_sufoco.sh.

## Distância (m) em que um zumbi já ameaça.
const PERTO := 3.0

var _comecou := false
## Dano recebido e golpes levados em cada ato.
var _dano := [0.0, 0.0, 0.0]
var _golpes := [0, 0, 0]


func preparar(qual: String, indice: int, semente: int) -> void:
	bate_e_sai = true
	perfil = qual
	_p = PERFIS[qual]
	politica = _p["cartas"]
	limite = 1.0e9
	var curva := ReguaDeForca.niveis()
	Corrida.personagem_id = "bode"
	var nivel := ReguaDeForca.nivel_em(curva, indice, 2)
	var melhorias := ReguaDeForca.montar(politica, ReguaDeForca.cartas(curva, indice, 2), semente)
	seed(semente)
	iniciar(indice, melhorias, nivel)
	_rng.seed = semente * 101 + indice
	for m: DadosDaManobra in BancoDeDados.manobras():
		if m.personagem == &"" and m.classe <= 5 and m.tipo == DadosDaManobra.Tipo.AEREA and m.id != &"ollie":
			if not _por_classe.has(m.classe):
				_por_classe[m.classe] = []
			_por_classe[m.classe].append(m)
	_novo_combo()
	Eventos.combo_finalizado.connect(_ao_fechar)
	Eventos.jogador_ferido.connect(_ao_apanhar)
	jogo.jogador.skate.grind_terminado.connect(func() -> void: _espera = 0.35)


func _physics_process(delta: float) -> void:
	if _fim or jogo == null or jogo.jogador == null:
		return
	if not _comecou:
		_comecou = true
		jogo.tempo = jogo.fase.duracao
		jogo.dificuldade.tempo = jogo.fase.duracao
		jogo.ondas.tempo = jogo.fase.duracao
		jogo._minichefe_chamado = true
		jogo.vencida = true
		jogo._iniciar_sufoco()
	if jogo.encerrada:
		_encerrar()
		return
	var j := jogo.jogador
	var vida := j.vida
	super(delta)
	# O robô de pontos se cura sozinho a cada quadro; este não.
	if not get_tree().paused and vida < j.atributos.vida_maxima:
		j.vida = minf(vida, j.vida)


func _ao_apanhar(dano: float, _origem: Vector3) -> void:
	var ato := maxi(jogo.dificuldade.ato() - 1, 0)
	_dano[ato] += dano
	_golpes[ato] += 1


## Cercado é mais difícil: ele precisa escapar de cada zumbi que está ao alcance, e não de um golpe só.
func _chance_de_sair(j: Jogador) -> float:
	return pow(_p["sai_da_frente"], maxi(jogo.inimigos.alvos_no_raio(j.global_position, PERTO).size(), 1))


func _marcos() -> void:
	pass


func _encerrar() -> void:
	_fim = true
	terminou.emit({"amanheceu": jogo.tempo_sufoco >= GerenciadorDeFases.DURACAO_SUFOCO - 0.1, "aguentou": snappedf(jogo.tempo_sufoco, 0.1),
		"latinhas": jogo.latinhas_sufoco, "baus": jogo.baus_sufoco, "abates": medidas["abates"], "dano": _dano.map(func(d: float) -> int: return int(d)), "golpes": _golpes,
		"vida": int(jogo.jogador.atributos.vida_maxima)})
