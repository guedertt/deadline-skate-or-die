class_name SistemaDeCombos
extends Node
## Encadeamento de manobras em combos.
## - Cada manobra concluída entra no combo e reinicia a janela de tempo do combo.
## - O multiplicador cresce a cada manobra nova (repetir a mesma manobra rende cada vez menos).
## - Grinds, manuais e manobras em execução pausam o relógio do combo.
## - Se a janela acabar, o combo é "fechado" e os pontos vão para a pontuação.
## - Levar dano ou cair interrompe o combo e os pontos são perdidos.

@onready var jogador: Jogador = get_parent()

## Nomes do que entrou no combo, para a interface (manobras, desvios perfeitos, linhas...).
var nomes_no_combo: PackedStringArray = []
var ids: PackedStringArray = []
var contagem := 0
var multiplicador := 1.0
var pontos_acumulados := 0.0
var tempo_restante := 0.0
var janela_total := 0.0
var classe_anterior := 0
var _ultimo_tempo_emitido := -1.0
## Segundos no ar dentro do combo (desafio das rodas Planeta).
var tempo_no_ar := 0.0


func esta_ativo() -> bool:
	return contagem > 0


## Registra uma manobra concluída e devolve as informações usadas no cálculo de dano.
func registrar(manobra: DadosDaManobra) -> Dictionary:
	var bal := BancoDeDados.balanceamento()
	var a := jogador.atributos
	var repeticoes := 0
	for id in ids:
		if id == String(manobra.id):
			repeticoes += 1
	var fator_repeticao := pow(bal.penalidade_repeticao, repeticoes)
	if contagem == 0:
		multiplicador = jogador.marcos.multiplicador_inicial()
	else:
		var crescimento := bal.crescimento_combo + a.crescimento_combo
		multiplicador = min(multiplicador + crescimento * (1.0 if repeticoes == 0 else 0.25),
			bal.multiplicador_combo_maximo + a.crescimento_combo * 4.0)
	contagem += 1
	ids.append(String(manobra.id))
	nomes_no_combo.append(manobra.nome)
	var bonus_da_vez := ManobraDaVez.bonus_de_pontos(get_tree(), manobra)
	var variedade := _variedade()
	var bonus_passiva := jogador.passiva.mult_manobra(variedade) if jogador.passiva else 1.0
	var pontos := int(manobra.pontos * fator_repeticao * bonus_da_vez * bonus_passiva)
	pontos_acumulados += pontos
	janela_total = bal.janela_combo_base + a.janela_combo
	tempo_restante = janela_total
	var especial := RegistroDeManobras.verificar_combo_especial(ids, contagem)
	if especial:
		pontos_acumulados += especial.bonus_pontos
		Salvamento.incrementar("combos_especiais")
	var info := {
		"contagem": contagem,
		"multiplicador": multiplicador,
		"repeticoes": repeticoes,
		"fator_repeticao": fator_repeticao,
		"classe_anterior": classe_anterior,
		"pontos": pontos,
		"especial": especial,
		"manobra_da_vez": bonus_da_vez > 1.0,
		"variedade": variedade,
	}
	classe_anterior = manobra.classe
	if manobra.classe >= 4:
		Salvamento.incrementar_do_personagem("manobras_fortes")
	Salvamento.registrar_maximo_do_personagem("variedade", variedade)
	if contagem > Corrida.melhor_combo:
		Corrida.melhor_combo = contagem
	Salvamento.registrar_maximo_do_personagem("melhor_combo", contagem)
	Corrida.maior_multiplicador = maxf(Corrida.maior_multiplicador, multiplicador)
	Eventos.combo_atualizado.emit(contagem, multiplicador, _nomes_recentes(), int(pontos_acumulados))
	if especial:
		Eventos.combo_especial.emit(especial)
	return info


## Soma 1 ao combo por algo que não é manobra (desvio perfeito, linha de trilhos, zumbi pulado).
## Não entra em `ids`: não atrapalha as sequências dos combos especiais.
func acrescentar(nome: String, pontos := 0) -> void:
	var bal := BancoDeDados.balanceamento()
	if contagem > 0:
		multiplicador = minf(multiplicador + bal.crescimento_combo + jogador.atributos.crescimento_combo,
			bal.multiplicador_combo_maximo + jogador.atributos.crescimento_combo * 4.0)
	contagem += 1
	nomes_no_combo.append(nome)
	pontos_acumulados += pontos
	janela_total = bal.janela_combo_base + jogador.atributos.janela_combo
	tempo_restante = janela_total
	Corrida.melhor_combo = maxi(Corrida.melhor_combo, contagem)
	Corrida.maior_multiplicador = maxf(Corrida.maior_multiplicador, multiplicador)
	Salvamento.registrar_maximo_do_personagem("melhor_combo", contagem)
	Eventos.combo_atualizado.emit(contagem, multiplicador, _nomes_recentes(), int(pontos_acumulados))


## Quantas manobras diferentes já entraram no combo atual.
func _variedade() -> int:
	var unicas := {}
	for id in ids:
		unicas[id] = true
	return unicas.size()


func _nomes_recentes() -> PackedStringArray:
	return nomes_no_combo.slice(maxi(0, nomes_no_combo.size() - 6))


func _physics_process(delta: float) -> void:
	if contagem == 0:
		return
	var skate := jogador.skate
	var continua := skate.estado == ControladorDoSkate.EstadoSkate.GRIND or skate.estado == ControladorDoSkate.EstadoSkate.MANUAL
	if skate.estado == ControladorDoSkate.EstadoSkate.NO_AR:
		tempo_no_ar += delta
	var pausado := continua or jogador.manobras.manobra_atual != null
	if continua:
		var bal := BancoDeDados.balanceamento()
		var taxa := bal.pontos_por_segundo_grind if skate.estado == ControladorDoSkate.EstadoSkate.GRIND else bal.pontos_por_segundo_manual
		var classe := skate.manobra_continua.classe if skate.manobra_continua else 1
		pontos_acumulados += taxa * classe * delta
	if not pausado:
		tempo_restante -= delta
		if tempo_restante <= 0.0:
			finalizar(false)
			return
	if abs(tempo_restante - _ultimo_tempo_emitido) > 0.02 or pausado:
		_ultimo_tempo_emitido = tempo_restante
		Eventos.combo_tempo.emit(tempo_restante, janela_total, pausado)


## Fecha o combo. Se `interrompido`, os pontos são perdidos.
func finalizar(interrompido: bool) -> void:
	if contagem == 0:
		return
	var total := 0 if interrompido else int(pontos_acumulados * multiplicador)
	var contagem_final := contagem
	if not interrompido:
		jogador.marcos.ao_fechar_combo(multiplicador)
	Salvamento.registrar_maximo("ar_num_combo", int(tempo_no_ar))
	tempo_no_ar = 0.0
	contagem = 0
	ids = PackedStringArray()
	nomes_no_combo.clear()
	multiplicador = 1.0
	pontos_acumulados = 0.0
	tempo_restante = 0.0
	classe_anterior = 0
	if not interrompido:
		Salvamento.registrar_maximo("melhor_combo", contagem_final)
		if contagem_final >= 15:
			Salvamento.incrementar("combos_15")
			Salvamento.incrementar_do_personagem("combos_15")
	Eventos.combo_finalizado.emit(contagem_final, total, interrompido)
	Eventos.combo_tempo.emit(0.0, 1.0, false)


func interromper(motivo: String) -> void:
	if contagem == 0:
		return
	if motivo != "":
		Eventos.aviso.emit(CentralDeAvisos.Tipo.ERRO, "", {})
	finalizar(true)
