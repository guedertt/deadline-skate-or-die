extends CasoDeTeste
## Cortiça e bancada (6.2): todo troféu e toda peça existem, os grupos cobrem tudo e nenhum ícone de pixel volta.


func teste_toda_conquista_tem_objeto() -> void:
	var tamanhos := {}
	for c: DadosDaConquista in BancoDeDados.conquistas():
		var id := String(c.id)
		verificar(TrofeusDasConquistas.tem(id), "%s sem objeto" % id)
		var malha := TrofeusDasConquistas.construir(id)
		var caixa := malha.mesh.get_aabb()
		verificar(caixa.size.length() > 0.6 and caixa.size.x < 1.15 and caixa.size.y < 1.15, "%s fora de tamanho: %s" % [id, caixa.size])
		var assinatura := str(caixa) + str(malha.mesh.surface_get_array_len(0))
		verificar(not tamanhos.has(assinatura), "%s é igual a %s" % [id, tamanhos.get(assinatura, "")])
		tamanhos[assinatura] = id
		malha.free()
		verificar(not c.recompensas.is_empty(), "%s dá alguma coisa" % id)
		for r in c.recompensas:
			verificar(TelaDeConquistas.nome_da_recompensa(r) != "", "%s: recompensa sem nome" % id)
		verificar(not TelaDeConquistas.regra_de(c).contains("Libera"), "%s repete o prêmio na regra" % id)
	verificar_igual(TrofeusDasConquistas.TABELA.size(), BancoDeDados.conquistas().size(), "Tabela sem sobra")


func teste_grupos_cabem_na_cortica() -> void:
	var total := 0
	for g in TrofeusDasConquistas.GRUPOS.size():
		var n := TrofeusDasConquistas.do_grupo(g).size()
		total += n
		verificar(n > 0 and n <= QuadroDeCortica.COLUNAS * QuadroDeCortica.LINHAS, "%s tem %d" % [TrofeusDasConquistas.GRUPOS[g], n])
	verificar_igual(total, BancoDeDados.conquistas().size(), "Todo mundo em um grupo")


func teste_toda_melhoria_tem_peca() -> void:
	for d: DadosDaMelhoriaPermanente in BancoDeDados.melhorias_permanentes():
		verificar(PecasDaBancada.tem(String(d.id)), "%s sem peça" % d.id)
		verificar_igual(PecasDaBancada.furos(d.nivel_maximo).size(), d.nivel_maximo, "%s: um furo por nível" % d.id)
		verificar(TelaDeDesbloqueios.texto_do_efeito(d, 0) != "", "%s explica o efeito" % d.id)


func teste_sem_icone_de_pixel() -> void:
	for nome: String in ["tela_de_conquistas", "quadro_de_cortica", "tela_de_desbloqueios", "bancada_da_oficina"]:
		verificar(not FileAccess.get_file_as_string("res://scripts/interfaces/%s.gd" % nome).contains("icone_pixel"), "%s usa ícone de pixel" % nome)


func teste_conquista_nova_espera_a_martelada() -> void:
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.incrementar("abates", 50)
	verificar("primeiro_sangue" in Salvamento.dados["conquistas_a_pregar"], "Conquista na hora entra na fila")
	verificar("primeiro_sangue" in Salvamento.pregar_conquistas(), "A cortiça recebe a nova")
	verificar_vazio(Salvamento.pregar_conquistas(), "Só uma vez")
