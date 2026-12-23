class_name SistemaDePontuacao
extends Node
## Pontuação da corrida (separada de XP e de latinhas).
## - Cada abate vale pontos e aumenta o "Multiplicador de Rua" até ×1,5 (acima disso, só combo).
##   Com um combo aberto ele vale até ×1,5; fora de combo, vale metade.
## - Combos fechados com sucesso valem (pontos das manobras × multiplicador do combo) e
##   também aumentam o Multiplicador de Rua.
## - Sem matar/combar por alguns segundos, o multiplicador começa a cair. Levar dano o reduz.
## - A pontuação é multiplicada pelo Multiplicador de Rua e pelo ciclo (Novo Jogo+).

var pontos := 0
var multiplicador := 1.0
var abates := 0
## 1 na fase; menos no Sufoco (GerenciadorDeFases troca).
var fator := 1.0
var _tempo_sem_acao := 0.0


func _ready() -> void:
	add_to_group(Constantes.GRUPO_PONTUACAO)
	pontos = Corrida.pontuacao
	abates = Corrida.abates
	Eventos.inimigo_morto.connect(_ao_matar)
	Eventos.golpe_executado.connect(_ao_golpe)
	Eventos.combo_finalizado.connect(_ao_fechar_combo)
	Eventos.jogador_ferido.connect(_ao_ferir)
	_emitir.call_deferred()


func _process(delta: float) -> void:
	_tempo_sem_acao += delta
	var bal := BancoDeDados.balanceamento()
	if _tempo_sem_acao > bal.tempo_decaimento_multiplicador and multiplicador > 1.0:
		multiplicador = max(1.0, multiplicador - delta * 0.35)
		Eventos.pontuacao_alterada.emit(pontos, multiplicador)


func adicionar(quantidade: float, mostrar_em: Vector3 = Vector3.INF) -> int:
	var ganho := int(quantidade * multiplicador * fator * Corrida.multiplicador_do_ciclo())
	pontos += ganho
	Corrida.pontuacao = pontos
	if mostrar_em != Vector3.INF and ganho >= 500:
		EfeitosVisuais.texto_flutuante(mostrar_em, "+%s" % FuncoesAuxiliares.formatar_numero(ganho), Constantes.COR_OURO, 32)
	_emitir()
	return ganho


func _ao_matar(_posicao: Vector3, dados: DadosDoInimigo, elite: bool) -> void:
	var bal := BancoDeDados.balanceamento()
	abates += 1
	Corrida.abates = abates
	Salvamento.incrementar("abates")
	Salvamento.incrementar_do_personagem("abates")
	if elite:
		Salvamento.incrementar("elites")
	_tempo_sem_acao = 0.0
	if multiplicador < bal.teto_da_rua_por_abate:
		multiplicador = minf(multiplicador + bal.ganho_multiplicador_por_abate * (3.0 if elite else 1.0), bal.teto_da_rua_por_abate)
	adicionar(valor_do_abate(dados, elite) / multiplicador)
	Eventos.abates_alterados.emit(abates)


## Quanto um abate vale agora, já com a parte da rua que conta para ele.
func valor_do_abate(dados: DadosDoInimigo, elite: bool) -> float:
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	var no_embalo := j != null and j.combos.esta_ativo()
	var bal := BancoDeDados.balanceamento()
	return dados.pontos * bal.peso_do_abate * (4.0 if elite else 1.0) * (minf(multiplicador, bal.teto_da_rua_por_abate) if no_embalo else bal.abate_fora_de_combo)


## Golpes a pé pontuam por acerto, com bônus pela sequência de HITS.
func _ao_golpe(golpe: DadosDoGolpe, acertos: int, sequencia: int) -> void:
	_tempo_sem_acao = 0.0
	adicionar(golpe.pontos * acertos * (1.0 + sequencia * 0.1))


func _ao_fechar_combo(contagem: int, pontos_combo: int, interrompido: bool) -> void:
	if interrompido or pontos_combo <= 0:
		return
	var bal := BancoDeDados.balanceamento()
	_tempo_sem_acao = 0.0
	if contagem >= 2:
		multiplicador = min(multiplicador + bal.ganho_multiplicador_por_combo * (contagem - 1) * 0.5, bal.multiplicador_rua_maximo)
	var ganho := adicionar(pontos_combo)
	Eventos.combo_pontuado.emit(contagem, ganho)
	if contagem >= 3:
		Audio.tocar("combo", -4.0, 0.0, 1.0 + min(contagem, 10) * 0.04)


func _ao_ferir(_dano: float, _origem: Vector3) -> void:
	multiplicador = max(1.0, multiplicador * 0.7)
	_emitir()


func _emitir() -> void:
	Eventos.pontuacao_alterada.emit(pontos, multiplicador)
