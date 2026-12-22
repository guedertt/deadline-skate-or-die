extends CasoDeTeste
## Fórmula de dano das manobras, críticos e valores de referência do projeto.


func _atributos_neutros() -> AtributosDoJogador:
	var a := AtributosDoJogador.new()
	a.chance_critico = 0.0
	a.mult_critico = 2.0
	return a


func _info(multiplicador: float, classe_anterior: int, repeticao: float = 1.0) -> Dictionary:
	return {"multiplicador": multiplicador, "classe_anterior": classe_anterior, "fator_repeticao": repeticao}


func teste_facil_sozinha_da_10() -> void:
	var ollie := BancoDeDados.manobra(&"ollie")
	var r := CalculadoraDeDano.calcular_manobra(ollie, _info(1.0, 0), _atributos_neutros(), false)
	verificar_proximo(r["dano"], 10.0, 0.01, "Manobra Fácil sozinha deve causar 10 de dano")


func teste_referencias_de_combo() -> void:
	# Referências do documento de design: Fácil = 10, Fácil+Média ≈ 25–40, Média+Média ≈ 50 (total do combo).
	var bal := BancoDeDados.balanceamento()
	var a := _atributos_neutros()
	var ollie := BancoDeDados.manobra(&"ollie")
	var kickflip := BancoDeDados.manobra(&"kickflip")
	var heelflip := BancoDeDados.manobra(&"heelflip")
	var mult2 := 1.0 + bal.crescimento_combo
	var facil_media: float = CalculadoraDeDano.calcular_manobra(ollie, _info(1.0, 0), a, false)["dano"] \
		+ CalculadoraDeDano.calcular_manobra(kickflip, _info(mult2, 1), a, false)["dano"]
	var media_media: float = CalculadoraDeDano.calcular_manobra(kickflip, _info(1.0, 0), a, false)["dano"] \
		+ CalculadoraDeDano.calcular_manobra(heelflip, _info(mult2, 2), a, false)["dano"]
	verificar(facil_media >= 25.0 and facil_media <= 40.0, "Fácil+Média fora da faixa de referência (%.1f)" % facil_media)
	verificar(media_media >= 45.0 and media_media <= 60.0, "Média+Média fora da faixa de referência (%.1f)" % media_media)
	verificar(media_media > facil_media, "Média+Média deve causar mais que Fácil+Média")


func teste_classes_altas_causam_muito_mais() -> void:
	var a := _atributos_neutros()
	var por_classe := RegistroDeManobras.por_classe()
	var anterior := 0.0
	for classe in [1, 2, 3, 4, 5]:
		var m: DadosDaManobra = por_classe[classe][0]
		var dano: float = CalculadoraDeDano.calcular_manobra(m, _info(1.0, 0), a, false)["dano"] / m.multiplicador_dano
		verificar(dano > anterior, "Classe %d deveria causar mais que a classe %d" % [classe, classe - 1])
		anterior = dano
	verificar(anterior >= 8.0 * 10.0, "Lendária deve causar ao menos 8× o dano de uma Fácil")


func teste_transicao_e_repeticao() -> void:
	var a := _atributos_neutros()
	var kickflip := BancoDeDados.manobra(&"kickflip")
	var sem_transicao: float = CalculadoraDeDano.calcular_manobra(kickflip, _info(1.0, 0), a, false)["dano"]
	var com_transicao: float = CalculadoraDeDano.calcular_manobra(kickflip, _info(1.0, 3), a, false)["dano"]
	var repetida: float = CalculadoraDeDano.calcular_manobra(kickflip, _info(1.0, 0, 0.6), a, false)["dano"]
	verificar(com_transicao > sem_transicao, "Encadear após manobra difícil deve aumentar o dano")
	verificar_proximo(repetida, sem_transicao * 0.6, 0.01, "Repetir manobra deve reduzir o dano")


func teste_critico_e_melhorias() -> void:
	var kickflip := BancoDeDados.manobra(&"kickflip")
	var a := _atributos_neutros()
	a.chance_critico = 1.0
	var critico := CalculadoraDeDano.calcular_manobra(kickflip, _info(1.0, 0), a, true)
	verificar(critico["critico"], "Chance 100% deve sempre gerar crítico")
	verificar_proximo(critico["dano"], 18.0 * 2.0, 0.01, "Crítico deve multiplicar pelo dano crítico")
	var b := _atributos_neutros()
	b.mult_dano = 1.5
	var forte: float = CalculadoraDeDano.calcular_manobra(kickflip, _info(1.0, 0), b, false)["dano"]
	verificar_proximo(forte, 27.0, 0.01, "Melhoria de dano (+50%) deve valer de verdade")


func teste_sorteio_de_criticos() -> void:
	SistemaDeCriticos.definir_semente(42)
	var acertos := 0
	for i in 4000:
		if SistemaDeCriticos.rolar(0.25):
			acertos += 1
	verificar_proximo(acertos / 4000.0, 0.25, 0.03, "Taxa de crítico deve respeitar a chance")
	verificar(not SistemaDeCriticos.rolar(0.0), "Chance 0 nunca gera crítico")
	verificar_proximo(SistemaDeCriticos.chance_em_varios(0.5, 2), 0.75, 0.001, "Chance acumulada em 2 acertos")


func teste_dano_continuo_de_grind() -> void:
	var a := _atributos_neutros()
	var grind := BancoDeDados.manobra(&"fifty_fifty")
	var no_trilho := CalculadoraDeDano.dano_continuo(grind, 1.0, a, false)
	var manual := CalculadoraDeDano.dano_continuo(grind, 1.0, a, true)
	verificar(no_trilho > 0.0, "Grind deve causar dano contínuo")
	verificar_proximo(manual, no_trilho * 0.5, 0.01, "Manual causa metade do dano do grind")
