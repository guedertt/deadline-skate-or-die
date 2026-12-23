extends CasoDeTeste
## Recordes no fliperama (6.2): um sprite por número, contas certas e estrelas separadas por dificuldade.


func teste_todo_numero_tem_sprite() -> void:
	var usados := {}
	for p in TelaDeEstatisticas.NUMEROS:
		for n: Array in TelaDeEstatisticas.NUMEROS[p]:
			verificar(Salvamento._dados_padrao()["estatisticas"].has(n[1]), "%s existe no salvamento" % n[1])
			verificar(SpriteDePlacar.DESENHOS.has(n[1]), "%s sem sprite" % n[1])
			usados[n[1]] = true
	verificar_igual(usados.size(), SpriteDePlacar.DESENHOS.size(), "Nenhum sprite sobrando")
	var vistos := {}
	for id in SpriteDePlacar.DESENHOS:
		var linhas: Array = SpriteDePlacar.DESENHOS[id]
		verificar_igual(linhas.size(), SpriteDePlacar.LADO, "%s: altura da grade" % id)
		for linha: String in linhas:
			verificar_igual(linha.length(), SpriteDePlacar.LADO, "%s: largura da grade" % id)
		verificar(not vistos.has(str(linhas)), "%s repete outro desenho" % id)
		vistos[str(linhas)] = true


func teste_texto_dos_numeros() -> void:
	verificar_igual(TelaDeEstatisticas.texto_do_numero("abates", 1234567), "1.234.567", "Milhar com ponto")
	verificar_igual(TelaDeEstatisticas.texto_do_numero("melhor_combo", 12), "x12", "Combo com x")
	verificar_igual(TelaDeEstatisticas.texto_do_numero("tempo_jogado", 7500.0), "2h05", "Tempo em horas e minutos")


func teste_estrelas_por_dificuldade() -> void:
	var guardado: Dictionary = Salvamento.dados
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.registrar_estrelas("metro", 2, "role")
	Salvamento.registrar_estrelas("metro", 1, "deadline")
	Salvamento.registrar_estrelas("metro", 1, "role")
	verificar_igual(Salvamento.estrelas_da_fase("metro"), 2, "A fase guarda a melhor de todas")
	verificar_igual(Salvamento.estrelas_na_dificuldade("metro", "role"), 2, "Rolê não desce")
	verificar_igual(Salvamento.estrelas_na_dificuldade("metro", "quebrada"), 0, "Quebrada continua sem")
	verificar_igual(Salvamento.estrelas_na_dificuldade("metro", "deadline"), 1, "Deadline tem a sua")
	Salvamento.dados = guardado


func teste_salvamento_antigo_separa_as_estrelas() -> void:
	var antigo := {"versao": 8, "estrelas": {"metro": 3, "pizzaria": 2}, "recordes_por_fase": {"metro": {"pontos": 9, "dificuldade": "deadline"}}}
	Salvamento.migrar(antigo)
	verificar_igual(antigo["estrelas"], {"metro": 3, "pizzaria": 2}, "As estrelas de antes não mudam")
	verificar_igual(antigo["estrelas_por_dificuldade"], {"metro": {"deadline": 3}, "pizzaria": {Constantes.DIFICULDADE_PADRAO: 2}}, "Vão para a dificuldade do recorde")
	antigo["estrelas_por_dificuldade"]["metro"]["role"] = 1
	Salvamento.migrar(antigo)
	verificar_igual(antigo["estrelas_por_dificuldade"]["metro"], {"deadline": 3, "role": 1}, "Só separa uma vez")
