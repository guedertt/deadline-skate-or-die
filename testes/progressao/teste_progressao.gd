extends CasoDeTeste
## XP e níveis, melhorias, atributos, peças do skate e estrelas.


func teste_xp_cresce_por_nivel() -> void:
	var anterior := 0.0
	for nivel in range(1, 40):
		var necessaria := SistemaDeNiveis.xp_necessaria(nivel)
		verificar(necessaria > anterior, "XP do nível %d deve ser maior que a do anterior" % nivel)
		anterior = necessaria
	verificar_proximo(SistemaDeNiveis.xp_total_ate(3), SistemaDeNiveis.xp_necessaria(1) + SistemaDeNiveis.xp_necessaria(2), 0.01,
		"XP total até o nível 3 = soma dos níveis 1 e 2")


func teste_melhorias_validas() -> void:
	verificar_vazio(Validacoes.validar_melhorias(), "Melhorias com problemas")
	verificar_vazio(Validacoes.validar_conquistas(), "Conquistas com problemas")
	verificar(BancoDeDados.melhorias().size() >= 20, "Deve haver ao menos 20 melhorias de corrida")


func teste_cada_melhoria_altera_atributos() -> void:
	var base := AtributosDoJogador.calcular(null, {}, {}, false)
	for m in BancoDeDados.melhorias():
		var melhoria := m as DadosDaMelhoria
		var com := AtributosDoJogador.calcular(null, {}, {String(melhoria.id): 1}, false)
		var mudou := false
		for chave in AtributosDoJogador.CHAVES:
			if not is_equal_approx(float(base.get(chave)), float(com.get(chave))):
				mudou = true
		if melhoria.habilidade != "" and com.nivel_habilidade(melhoria.habilidade) == 1:
			mudou = true
		verificar(mudou, "A melhoria %s não altera nada" % melhoria.nome)


func teste_pecas_alteram_atributos() -> void:
	verificar_vazio(Validacoes.validar_componentes(), "Peças do skate com problemas")
	var pecas := {"deck": "deck_basico", "trucks": "trucks_basico", "rodas": "rodas_basicas", "rolamentos": "rol_basico"}
	var alguma_diferente := 0
	for c in BancoDeDados.componentes():
		var comp := c as DadosDoComponente
		if comp.inicial:
			continue
		var diferenca := AtributosDoSkate.diferenca_ao_trocar(pecas, comp.tipo, String(comp.id))
		if comp.tipo == "lixa":
			verificar(diferenca.is_empty(), "A lixa %s é só visual" % comp.nome)
			continue
		verificar(not diferenca.is_empty(), "A peça %s não muda nenhum atributo" % comp.nome)
		if not diferenca.is_empty():
			alguma_diferente += 1
	verificar(alguma_diferente >= 10, "Poucas peças com atributos próprios")


func teste_estrelas_por_pontos() -> void:
	var fase := BancoDeDados.fase(0)
	var metas := fase.metas_de_pontos
	verificar_igual(SistemaDeEstrelas.calcular(fase, metas[2]), 3, "Na meta de 3 estrelas")
	verificar_igual(SistemaDeEstrelas.calcular(fase, metas[2] - 1), 2, "Logo abaixo da meta de 3")
	verificar_igual(SistemaDeEstrelas.calcular(fase, metas[0]), 1, "Na meta de 1 estrela")
	verificar_igual(SistemaDeEstrelas.calcular(fase, metas[0] - 1), 0, "Abaixo de todas as metas")
	var proxima := SistemaDeEstrelas.proxima_meta(fase, metas[0] + 10)
	verificar_igual(int(proxima["estrelas"]), 2, "Depois da 1ª meta, a próxima é a de 2 estrelas")
	verificar_igual(int(proxima["faltam"]), metas[1] - metas[0] - 10, "Pontos que faltam para a próxima meta")
	# Fases mais difíceis duram mais e pedem mais pontos.
	for i in range(1, BancoDeDados.total_de_fases()):
		var anterior := BancoDeDados.fase(i - 1)
		var atual := BancoDeDados.fase(i)
		verificar(atual.duracao > anterior.duracao, "%s deve durar mais que %s" % [atual.nome, anterior.nome])
		verificar(atual.metas_de_pontos[0] > anterior.metas_de_pontos[0], "%s deve pedir mais pontos" % atual.nome)


func teste_compra_de_peca() -> void:
	var latinhas_antes := Salvamento.latinhas()
	var alvo: DadosDoComponente = null
	for c in BancoDeDados.componentes():
		if not c.inicial and not c.eh_achado() and c.estrelas_necessarias == 0 and not Salvamento.possui_peca(c.id) \
				and SistemaDeComponentes.conquista_da_peca(String(c.id)) == null:
			alvo = c
			break
	verificar(alvo != null, "Deve existir peça comprável sem estrelas")
	if alvo == null:
		return
	Salvamento.dados["latinhas"] = 0
	verificar_igual(SistemaDeComponentes.comprar(String(alvo.id)), SistemaDeComponentes.Resultado.SEM_LATINHAS, "Sem latinhas não compra")
	Salvamento.adicionar_latinhas(alvo.preco)
	verificar_igual(SistemaDeComponentes.comprar(String(alvo.id)), SistemaDeComponentes.Resultado.OK, "Com latinhas compra")
	verificar(Salvamento.possui_peca(alvo.id), "Peça comprada vai para a garagem")
	verificar(SistemaDeComponentes.equipar(String(alvo.id)), "Peça comprada pode ser equipada")
	verificar_igual(Salvamento.peca_equipada(alvo.tipo), String(alvo.id), "Peça equipada fica registrada")
	Salvamento.dados["latinhas"] = latinhas_antes


func teste_recordes_ordenados() -> void:
	Salvamento.registrar_recorde(100, "Teste", 1, "bode")
	var posicao := Salvamento.registrar_recorde(999999, "Teste", 50, "bode")
	verificar_igual(posicao, 1, "Maior pontuação fica em primeiro")
	verificar_igual(Salvamento.melhor_pontuacao(), 999999, "Melhor pontuação atualizada")
	verificar_igual(Salvamento.registrar_recorde(0, "Teste", 0, "bode"), 0, "Pontuação zero não entra no ranking")


func teste_checkpoint_ida_e_volta() -> void:
	# Simula "Continuar": a corrida é gravada em JSON (como no disco) e restaurada.
	Corrida.nova_corrida("bode")
	Corrida.indice_fase = 2
	Corrida.ciclo = 1
	Corrida.nivel = 7
	Corrida.xp = 3.5
	Corrida.vida = 64.0
	Corrida.pontuacao = 12345
	Corrida.latinhas_coletadas = 40
	Corrida.adicionar_melhoria(&"lixa_afiada")
	Corrida.adicionar_melhoria(&"lixa_afiada")
	Corrida.salvar_checkpoint()
	verificar(Salvamento.tem_corrida_salva(), "Checkpoint deve ficar gravado")
	var lido: Variant = JSON.parse_string(JSON.stringify(Salvamento.corrida_salva()))
	Corrida.nova_corrida("rata")
	verificar(Corrida.restaurar(lido), "Checkpoint deve ser restaurado")
	verificar_igual(Corrida.personagem_id, "bode", "Personagem restaurado")
	verificar_igual(Corrida.indice_fase, 2, "Fase restaurada")
	verificar_igual(Corrida.ciclo, 1, "Ciclo restaurado")
	verificar_igual(Corrida.nivel, 7, "Nível restaurado")
	verificar_proximo(Corrida.vida, 64.0, 0.001, "Vida restaurada")
	verificar_igual(Corrida.pontuacao, 12345, "Pontuação restaurada")
	verificar_igual(Corrida.nivel_da_melhoria("lixa_afiada"), 2, "Melhorias restauradas com o nível")
	Corrida.ativa = false
	Salvamento.apagar_corrida_salva()


func teste_migracao_parafusos_para_latinhas() -> void:
	# Salvamento da v2 (moeda "parafusos"): o valor passa inteiro para "latinhas".
	var antigo := {
		"parafusos": 750,
		"estatisticas": {"parafusos_totais": 3200, "abates": 10},
		"corrida_salva": {"parafusos_coletados": 41, "parafusos_transferidos": 12, "indice_fase": 1},
	}
	Salvamento.migrar(antigo)
	verificar_igual(int(antigo.get("latinhas", -1)), 750, "Saldo de parafusos vira saldo de latinhas")
	verificar(not antigo.has("parafusos"), "A chave antiga sai do salvamento")
	verificar_igual(int(antigo["estatisticas"].get("latinhas_totais", -1)), 3200, "Estatística acumulada migrada")
	verificar(not antigo["estatisticas"].has("parafusos_totais"), "Estatística antiga removida")
	verificar_igual(int(antigo["corrida_salva"].get("latinhas_coletadas", -1)), 41, "Corrida salva: coletadas migradas")
	verificar_igual(int(antigo["corrida_salva"].get("latinhas_transferidas", -1)), 12, "Corrida salva: transferidas migradas")
	# Salvamento já novo não muda.
	var novo := {"latinhas": 5}
	Salvamento.migrar(novo)
	verificar_igual(int(novo["latinhas"]), 5, "Salvamento novo continua igual")


func teste_migracao_das_cutscenes() -> void:
	var antigo := {"versao": 5, "cutscenes_vistas": ["intro", "metro", "final"]}
	Salvamento.migrar(antigo)
	verificar(antigo["cutscenes_vistas"] == ["intro_v5", "metro_v5", "final_v5"], "A história nova toca para quem viu a antiga")
	Salvamento.migrar(antigo)
	verificar(antigo["cutscenes_vistas"] == ["intro_v5", "metro_v5", "final_v5"], "Migrar duas vezes não estraga")
	var novo := {"versao": 6, "cutscenes_vistas": ["intro"]}
	Salvamento.migrar(novo)
	verificar(novo["cutscenes_vistas"] == ["intro"], "As vistas da v6 continuam vistas")


func teste_migracao_das_fases_v5() -> void:
	# Salvamento da v4: as fases 2–5 tinham outros ids.
	var antigo := {
		"estrelas": {"pista_velha": 3, "cidade_morta": 2, "ultimo_parque": 1},
		"corrida_salva": {"no_do_mapa": "zona_industrial", "nos_concluidos": ["pista_velha", "cidade_morta"],
			"saidas_secretas": ["subterraneo"], "caminhos_vistos": ["pista_velha>cidade_morta", "cidade_morta>show_de_manobras"]},
	}
	Salvamento.migrar(antigo)
	verificar_igual(antigo["estrelas"], {"pista_velha": 3, "pizzaria": 2, "marco_zero": 1}, "Estrelas seguem a fase renomeada")
	var corrida: Dictionary = antigo["corrida_salva"]
	verificar_igual(corrida["no_do_mapa"], "metro", "Nó salvo renomeado")
	verificar_igual(corrida["nos_concluidos"], ["pista_velha", "pizzaria"], "Concluídos renomeados")
	verificar_igual(corrida["saidas_secretas"], ["usina"], "Saídas secretas renomeadas")
	verificar_igual(corrida["caminhos_vistos"], ["pista_velha>pizzaria", "pizzaria>show_de_manobras"], "Caminhos renomeados")


## v6: Glub Park no índice 3. Cada save é um jogador parado num lugar diferente.
func teste_migracao_do_glub_park() -> void:
	# Antes do Metrô: nada muda.
	var antes := {"versao": 5, "estrelas": {"pista_velha": 2}, "estatisticas": {"maior_fase": 2},
		"corrida_salva": {"indice_fase": 1, "no_do_mapa": "pizzaria", "nos_concluidos": ["pista_velha"], "historico_fases": [{"indice": 0, "id_fase": "pista_velha"}]}}
	Salvamento.migrar(antes)
	verificar_igual(antes["corrida_salva"]["indice_fase"], 1, "Pizzaria continua no índice 1")
	verificar(not antes["corrida_salva"]["nos_concluidos"].has("glub_park"), "Quem não passou do Metrô ainda joga o parque")
	verificar_igual(antes["estatisticas"]["maior_fase"], 2, "Maior fase igual antes do parque")
	verificar_igual(antes["fases_vencidas"], ["pista_velha"], "Fases vencidas saem das estrelas")
	verificar_igual(DadosDaLoja.das_fases(antes["fases_vencidas"]).indice, 1, "A loja de um salvamento antigo já começa no estado certo")
	# Na Usina.
	var usina := {"versao": 5, "estatisticas": {"maior_fase": 4}, "estrelas": {},
		"corrida_salva": {"indice_fase": 3, "no_do_mapa": "usina", "nos_concluidos": ["pista_velha", "pizzaria", "metro"],
			"historico_fases": [{"indice": 2, "id_fase": "metro"}, {"indice": 3, "id_fase": "usina"}]}}
	Salvamento.migrar(usina)
	verificar_igual(usina["corrida_salva"]["indice_fase"], 4, "Usina vai para o índice 4")
	verificar(usina["corrida_salva"]["nos_concluidos"].has("glub_park"), "Quem está na Usina não fica preso")
	verificar_igual(usina["corrida_salva"]["historico_fases"][0]["indice"], 2, "Metrô no histórico igual")
	verificar_igual(usina["corrida_salva"]["historico_fases"][1]["indice"], 4, "Usina no histórico anda um")
	verificar_igual(usina["estatisticas"]["maior_fase"], 5, "Maior fase acompanha")
	verificar(not usina["fases_vencidas"].has("glub_park"), "O parque não conta como vencido")
	# No Marco Zero.
	var marco := {"versao": 5, "estatisticas": {"maior_fase": 5}, "corrida_salva": {"indice_fase": 4, "no_do_mapa": "marco_zero", "nos_concluidos": ["metro", "usina"]}}
	Salvamento.migrar(marco)
	verificar_igual(marco["corrida_salva"]["indice_fase"], 5, "Marco Zero vai para o índice 5")
	verificar_igual(marco["estatisticas"]["maior_fase"], 6, "Maior fase no Marco Zero")
	# Ciclo 2: 5 × 1 + Metrô (índice 2) + 1 = 8, que vira 6 × 1 + 3 = 9.
	var ciclo := {"versao": 5, "estatisticas": {"maior_fase": 8}, "corrida_salva": {"indice_fase": 2, "ciclo": 1, "no_do_mapa": "metro", "nos_concluidos": []}}
	Salvamento.migrar(ciclo)
	verificar_igual(ciclo["estatisticas"]["maior_fase"], 9, "Maior fase em ciclo 2 usa seis fases")
	verificar_igual(ciclo["corrida_salva"]["indice_fase"], 2, "Metrô em ciclo 2 fica no índice 2")
	# Já migrado: rodar de novo não anda mais um.
	var copia := usina.duplicate(true)
	Salvamento.migrar(usina)
	verificar_igual(usina, copia, "Migrar duas vezes não muda nada")
	verificar_igual(int(usina["versao"]), Salvamento.VERSAO, "A versão nova fica gravada")


func teste_estatisticas_da_tela_de_morte() -> void:
	var resumo := {"tempo_total": 754.4, "abates": 1377, "latinhas": 245, "nivel": 19, "pontuacao": 63500,
		"maior_multiplicador": 2.35}
	var valores := TelaDeGameOver.valores_das_estatisticas(resumo)
	verificar_igual(valores.size(), 6, "Seis estatísticas")
	verificar_igual(valores[0], "12:34", "Tempo sobrevivido em MM:SS")
	verificar_igual(valores[1], "1.377", "Zumbis eliminados com separador de milhar")
	verificar_igual(valores[2], "245", "Latinhas coletadas")
	verificar_igual(valores[3], "19", "Nível alcançado")
	verificar_igual(valores[4], "63.500", "Pontuação total")
	verificar_igual(valores[5], "×2,35", "Maior multiplicador com vírgula")
	verificar_igual(TelaDeGameOver.numero_simples("63.500"), 63500, "Contagem sobe até o número real")
	verificar_igual(TelaDeGameOver.numero_simples("12:34"), 0, "Tempo não é contado como número")
	# O maior multiplicador vem do combo real e entra no resumo.
	Corrida.nova_corrida("bode")
	verificar_proximo(Corrida.maior_multiplicador, 1.0, 0.001, "Corrida nova começa com ×1")
	Corrida.maior_multiplicador = 3.5
	var lido: Variant = JSON.parse_string(JSON.stringify(Corrida.serializar()))
	Corrida.nova_corrida("bode")
	Corrida.restaurar(lido)
	verificar_proximo(Corrida.maior_multiplicador, 3.5, 0.001, "Maior multiplicador vai no checkpoint")
	Corrida.ativa = false
	Salvamento.apagar_corrida_salva()


## Ferramenta de QA e teste nunca gravam no salvamento de quem joga, nem na abertura.
func teste_ferramenta_nasce_sem_gravar() -> void:
	verificar(FuncoesAuxiliares.aberto_por_ferramenta(), "Os testes contam como ferramenta")
	verificar(not Salvamento.gravacao_ativa, "Gravação desligada desde a abertura")
	OS.set_environment("GRAVAR_NA_PASTA_TEMPORARIA", "1")
	verificar(not FuncoesAuxiliares.aberto_por_ferramenta(), "Só a jornada, em pasta temporária, liga a gravação")
	OS.unset_environment("GRAVAR_NA_PASTA_TEMPORARIA")


## As metas crescem e ficam perto das taxas pedidas: 85% das vitórias do iniciante ganham uma estrela, 55% das do
## médio ganham duas e 35% das do bom ganham três (margem de 15 pontos). Os pontos vêm de partidas inteiras dos
## robôs (ferramentas/qa/medir_pontos.sh), já com o desconto de quem não erra como gente.
func teste_metas_de_estrelas_medidas() -> void:
	var medidas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://testes/medidas_de_pontos.json"))
	var antes := 0
	for i in BancoDeDados.total_de_fases():
		var fase: DadosDaFase = BancoDeDados.fase(i)
		var metas := fase.metas_de_pontos
		verificar(metas[0] < metas[1] and metas[1] < metas[2], "%s: metas crescem" % fase.nome)
		verificar(metas[2] > antes, "%s: três estrelas pedem mais que na fase anterior" % fase.nome)
		antes = metas[2]
		var da_fase: Dictionary = medidas["quebrada"][str(i)]
		for alvo: Array in [["iniciante", 0, 0.85], ["medio", 1, 0.55], ["bom", 2, 0.35]]:
			var pontos: Array = da_fase[alvo[0]]
			verificar(pontos.size() >= 20, "%s: 20 partidas do %s (%d)" % [fase.nome, alvo[0], pontos.size()])
			verificar_proximo(_taxa(pontos, metas[alvo[1]]), alvo[2], 0.15, "%s: taxa do %s" % [fase.nome, alvo[0]])
		verificar(_taxa(da_fase["iniciante"], metas[2]) <= 0.05, "%s: três estrelas não são de iniciante" % fase.nome)
		verificar(_taxa(medidas["role"][str(i)]["bom"], metas[2]) > 0.0, "%s: três estrelas são possíveis no Rolê" % fase.nome)


func _taxa(pontos: Array, meta: int) -> float:
	return float(pontos.filter(func(p: float) -> bool: return p >= meta).size()) / maxf(pontos.size(), 1.0)
