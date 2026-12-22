extends CasoDeTeste
## Mapa-múndi (MapaDaCorrida + estado na Corrida): caminhos que abrem, saídas secretas, pistas
## bônus, fim de ciclo, salvamento e compatibilidade com corridas salvas antes do mapa.


func _zerar() -> void:
	Salvamento.dados = Salvamento._dados_padrao()
	Corrida.nova_corrida("bode")


func _restaurar() -> void:
	Corrida.ativa = false
	Corrida.indice_fase = 0
	Corrida.ciclo = 0
	Corrida._reiniciar_mapa()
	Salvamento.dados = Salvamento._dados_padrao()


func _concluir(id: String, resultado := {}) -> Dictionary:
	Corrida.entrar_no(id)
	return Corrida.concluir_no(resultado)


func teste_dados_do_mapa_consistentes() -> void:
	var fases := {}
	for id in MapaDaCorrida.NOS:
		var dados: Dictionary = MapaDaCorrida.NOS[id]
		verificar(dados.has("pos") and dados.has("fase"), "%s sem posição ou fase" % id)
		verificar(MapaDaCorrida.nome(id) != "?" and MapaDaCorrida.descricao(id) != "", "%s sem nome ou descrição" % id)
		if dados["tipo"] == "fase":
			fases[MapaDaCorrida.indice_da_fase(id)] = id
		else:
			verificar(String(dados["regra"]) in ["grind", "manobras", "revanche"], "%s com regra desconhecida" % id)
			verificar(not "%" in MapaDaCorrida.descricao(id), "%s: descrição com meta sem preencher" % id)
	verificar_igual(fases.size(), BancoDeDados.total_de_fases(), "Cada fase tem exatamente um nó no mapa")
	for c in MapaDaCorrida.CAMINHOS:
		verificar(MapaDaCorrida.NOS.has(c[0]) and MapaDaCorrida.NOS.has(c[1]), "Caminho com nó inexistente: %s" % [c])
		verificar(String(c[2]) in ["normal", "secreta", "bonus"], "Caminho com tipo desconhecido: %s" % [c])
	for id in MapaDaCorrida.SEGREDOS:
		var tem_secreta := false
		for c in MapaDaCorrida.CAMINHOS:
			if c[0] == id and c[2] == "secreta":
				tem_secreta = true
		verificar(tem_secreta, "%s tem segredo mas nenhum caminho secreto" % id)
	# Toda pista bônus tem como voltar para a estrada principal.
	for id in MapaDaCorrida.NOS:
		if MapaDaCorrida.eh_bonus(id):
			var volta := false
			for c in MapaDaCorrida.CAMINHOS:
				if c[0] == id and c[2] == "bonus":
					volta = true
			verificar(volta, "%s sem caminho de volta" % id)


func teste_caminhos_abrem_ao_concluir() -> void:
	_zerar()
	verificar_igual(MapaDaCorrida.alcancaveis(), [MapaDaCorrida.INICIO], "Corrida nova: só a Pista Velha")
	verificar(MapaDaCorrida.pode_entrar("pista_velha"), "Dá para entrar na Pista Velha")
	verificar(not MapaDaCorrida.pode_entrar("pizzaria"), "Pizzaria trancada no começo")
	verificar_igual(MapaDaCorrida.vizinho_na_direcao("pista_velha", Vector2.RIGHT), "", "Sem caminho aberto, não anda")
	var saida := _concluir("pista_velha", {"amanheceu": false})
	verificar(not saida["secreta"], "Sem amanhecer, a saída secreta não abre")
	verificar(MapaDaCorrida.alcancaveis().has("pizzaria"), "Concluir a Pista Velha abre a Pizzaria")
	verificar(not MapaDaCorrida.alcancaveis().has("corrimao_sem_fim"), "O bônus secreto continua escondido")
	verificar_igual(MapaDaCorrida.vizinho_na_direcao("pista_velha", Vector2.RIGHT), "pizzaria", "Andar para a direita leva à Pizzaria")
	verificar(MapaDaCorrida.pode_entrar("pista_velha"), "Fase concluída pode ser rejogada")
	# Rejogando com amanhecer: acha a saída secreta.
	saida = _concluir("pista_velha", {"amanheceu": true})
	verificar(saida["secreta"], "Amanhecer na Pista Velha acha a saída secreta")
	verificar(MapaDaCorrida.alcancaveis().has("corrimao_sem_fim"), "A saída secreta abre o Corrimão Sem Fim")
	var volta := MapaDaCorrida.caminho_entre("corrimao_sem_fim", "pizzaria")
	verificar(MapaDaCorrida.caminho_aberto(volta), "O bônus tem a volta aberta para a estrada")
	# Bônus: falhar deixa tentar de novo; conseguir fecha.
	Corrida.entrar_no("corrimao_sem_fim")
	verificar(Corrida.em_bonus() and Corrida.indice_fase == 0, "Entrar no bônus usa a fase de base dele")
	Corrida.concluir_no({}, false)
	verificar(not Corrida.em_bonus() and MapaDaCorrida.pode_entrar("corrimao_sem_fim"), "Bônus que falhou continua aberto")
	_concluir("corrimao_sem_fim")
	verificar(not MapaDaCorrida.pode_entrar("corrimao_sem_fim"), "Bônus concluído não se repete no ciclo")
	verificar_igual(Corrida.no_do_mapa, "corrimao_sem_fim", "O skatista volta para o nó que jogou")
	# Pizzaria: 3 estrelas abrem o show; Metrô: combo 20 acende o trilho.
	verificar(_concluir("pizzaria", {"estrelas": 3})["secreta"], "3 estrelas na Pizzaria acham a saída secreta")
	verificar(MapaDaCorrida.alcancaveis().has("show_de_manobras"), "O Show de Manobras aparece")
	verificar(not _concluir("metro", {"melhor_combo_da_fase": 12})["secreta"], "Combo 12 não acha o trilho")
	verificar(_concluir("metro", {"melhor_combo_da_fase": 22})["secreta"], "Combo 20+ no Metrô acha o Trilho Energizado")
	verificar(MapaDaCorrida.alcancaveis().has("glub_park") and not MapaDaCorrida.alcancaveis().has("usina"), "O Metrô leva ao Glub Park, e só depois à Usina")
	verificar(not _concluir("glub_park", {"goela_completa": false})["secreta"], "Sem descer a Goela, nada de Tobogã")
	verificar(_concluir("glub_park", {"goela_completa": true})["secreta"], "A Goela inteira acha o Tobogã Sem Fim")
	verificar(MapaDaCorrida.alcancaveis().has("toboga_sem_fim"), "O Tobogã Sem Fim aparece")
	_concluir("usina")
	verificar(MapaDaCorrida.alcancaveis().has("revanche_do_rei") and MapaDaCorrida.alcancaveis().has("marco_zero"),
		"A Usina abre a bifurcação: revanche ou Marco Zero")
	_restaurar()


func teste_fim_do_ciclo_reinicia_o_mapa() -> void:
	_zerar()
	for id in ["pista_velha", "pizzaria", "metro", "glub_park", "usina"]:
		_concluir(id)
	var vitorias := int(Salvamento.dados["estatisticas"]["vitorias"])
	var saida := _concluir("marco_zero")
	verificar(saida["novo_ciclo"] and Corrida.ciclo == 1, "Concluir o Marco Zero fecha o ciclo")
	verificar_igual(int(Salvamento.dados["estatisticas"]["vitorias"]), vitorias + 1, "Fechar o ciclo conta uma vitória")
	verificar(Corrida.nos_concluidos.is_empty() and Corrida.no_do_mapa == MapaDaCorrida.INICIO, "O mapa recomeça no ciclo novo")
	verificar(MapaDaCorrida.meta_do_bonus("corrimao_sem_fim") > int(MapaDaCorrida.NOS["corrimao_sem_fim"]["meta"]), "As metas bônus sobem com o ciclo")
	_restaurar()


func teste_mapa_salva_e_restaura() -> void:
	_zerar()
	_concluir("pista_velha", {"amanheceu": true})
	Corrida.caminhos_vistos = ["pista_velha>pizzaria"]
	var estado := Corrida.serializar()
	Corrida.nova_corrida("bode")
	verificar(Corrida.restaurar(estado), "Restaurar a corrida")
	verificar_igual(Corrida.no_do_mapa, "pista_velha", "Restaura o nó do mapa")
	verificar(Corrida.nos_concluidos.has("pista_velha") and Corrida.saidas_secretas.has("pista_velha"), "Restaura concluídos e saídas secretas")
	verificar_igual(Corrida.caminhos_vistos, ["pista_velha>pizzaria"], "Restaura os caminhos já desenhados")
	# Corrida salva antes do mapa existir: parou na fase 3.
	var antigo := estado.duplicate()
	for chave in ["no_do_mapa", "nos_concluidos", "saidas_secretas", "caminhos_vistos"]:
		antigo.erase(chave)
	antigo["indice_fase"] = 2
	verificar(Corrida.restaurar(antigo), "Restaurar corrida antiga")
	verificar_igual(Corrida.no_do_mapa, "metro", "Corrida antiga: o skatista aparece na fase em que parou")
	verificar(Corrida.nos_concluidos.has("pista_velha") and Corrida.nos_concluidos.has("pizzaria"), "Corrida antiga: as fases anteriores contam como concluídas")
	verificar(MapaDaCorrida.pode_entrar("metro"), "Corrida antiga: dá para entrar na fase seguinte")
	_restaurar()


func teste_mapa_liberado_para_testes() -> void:
	Corrida.nova_corrida("bode")
	verificar(not MapaDaCorrida.pode_entrar("marco_zero"), "Num jogo normal o Marco Zero começa fechado")
	Salvamento.dados["mapa_liberado"] = true
	var alcance := MapaDaCorrida.alcancaveis()
	for id in MapaDaCorrida.NOS:
		verificar(alcance.has(id) and MapaDaCorrida.pode_entrar(id), "Mapa liberado: %s deve estar aberto" % id)
	for c in MapaDaCorrida.CAMINHOS:
		verificar(MapaDaCorrida.caminho_aberto(c), "Mapa liberado: todo caminho aberto (%s)" % MapaDaCorrida.chave_do_caminho(c))
	Corrida.nos_concluidos.append("corrimao_sem_fim")
	verificar(MapaDaCorrida.pode_entrar("corrimao_sem_fim"), "Mapa liberado: pista bônus pode ser jogada de novo")
	Salvamento.dados.erase("mapa_liberado")
	Corrida.nova_corrida("bode")
