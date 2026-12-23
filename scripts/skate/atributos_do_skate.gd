class_name AtributosDoSkate
## Soma e compara os atributos das peças do skate. Usado pelos atributos do jogador e pela
## tela de personalização (comparação lado a lado antes de comprar/equipar).


## Soma dos atributos de todas as peças informadas ({tipo: id}), com o bônus do conjunto completo.
static func somar_pecas(pecas: Dictionary) -> Dictionary:
	var total := {}
	for tipo in pecas:
		var componente: DadosDoComponente = BancoDeDados.componente(StringName(pecas[tipo]))
		if componente == null:
			continue
		for chave in componente.atributos:
			total[chave] = float(total.get(chave, 0.0)) + float(componente.atributos[chave])
	var conjunto := ConjuntosDePecas.completo(pecas)
	if conjunto != "":
		var bonus: Dictionary = ConjuntosDePecas.CONJUNTOS[conjunto]["bonus"]
		for chave: String in bonus:
			total[chave] = float(total.get(chave, 0.0)) + float(bonus[chave])
	return total


## Diferença de atributos ao trocar a peça equipada de um tipo pela peça `id_nova`.
static func diferenca_ao_trocar(pecas_atuais: Dictionary, tipo: String, id_nova: String) -> Dictionary:
	var antes := somar_pecas(pecas_atuais)
	var novas := pecas_atuais.duplicate()
	novas[tipo] = id_nova
	var depois := somar_pecas(novas)
	var diferenca := {}
	for chave in antes.keys() + depois.keys():
		var valor := float(depois.get(chave, 0.0)) - float(antes.get(chave, 0.0))
		if abs(valor) > 0.0001:
			diferenca[chave] = valor
	return diferenca


## Valores físicos efetivos do skate para exibição (barras na garagem), em escala 0–1.
static func perfil_para_exibicao(pecas: Dictionary) -> Dictionary:
	var soma := somar_pecas(pecas)
	return {
		"Velocidade": clampf(0.5 + float(soma.get("velocidade_maxima", 0.0)) * 2.5, 0.0, 1.0),
		"Aceleração": clampf(0.5 + float(soma.get("aceleracao", 0.0)) * 1.5, 0.0, 1.0),
		"Curva": clampf(0.5 + float(soma.get("curva", 0.0)) * 1.8, 0.0, 1.0),
		"Aderência": clampf(0.5 + float(soma.get("aderencia", 0.0)) * 1.4, 0.0, 1.0),
		"Manobras": clampf(0.5 + float(soma.get("manuseio", 0.0)) * 2.0, 0.0, 1.0),
		"Estabilidade": clampf(0.5 + float(soma.get("estabilidade", 0.0)) * 4.0, 0.0, 1.0),
		"Durabilidade": clampf(0.5 + float(soma.get("vida_maxima", 0.0)) / 60.0, 0.0, 1.0),
	}
