extends CasoDeTeste
## Personagens (passiva, movimento exclusivo, poder exclusivo, shapes por conquista) e o
## sorteio dos poderes (fases, fusões).


func _zerar() -> void:
	Salvamento.dados = Salvamento._dados_padrao()
	Corrida.nova_corrida("bode")


func _restaurar() -> void:
	Corrida.ativa = false
	Corrida.melhorias.clear()
	Corrida.indice_fase = 0
	Salvamento.dados = Salvamento._dados_padrao()


func teste_cada_personagem_tem_identidade() -> void:
	var passivas := {}
	for p in BancoDeDados.personagens():
		var personagem := p as DadosDoPersonagem
		verificar(personagem.passiva != &"", "%s sem passiva" % personagem.nome)
		verificar(personagem.nome_passiva != "" and personagem.descricao_passiva != "", "%s: passiva sem nome/descrição" % personagem.nome)
		verificar(not passivas.has(personagem.passiva), "%s repete a passiva de outro personagem" % personagem.nome)
		passivas[personagem.passiva] = true
		var movimento := personagem.movimento_exclusivo()
		verificar(movimento != null, "%s: movimento exclusivo %s não existe" % [personagem.nome, personagem.exclusivo])
		if movimento:
			verificar(movimento.get("personagem") == personagem.id, "%s: o exclusivo não está marcado para ele" % personagem.nome)
		var poder := BancoDeDados.melhoria(personagem.poder)
		verificar(poder != null, "%s: poder exclusivo %s não existe" % [personagem.nome, personagem.poder])
		if poder:
			verificar(poder.personagem == personagem.id, "%s: o poder exclusivo não está marcado para ele" % personagem.nome)
			verificar(SistemaDePoderes.descrever(poder.habilidade, 1) != "", "%s: poder sem descrição" % personagem.nome)


func teste_exclusivos_so_para_o_dono() -> void:
	_zerar()
	var rata_flip := BancoDeDados.manobra(&"rata_flip")
	var chifrada := BancoDeDados.golpe(&"chifrada")
	verificar(not Salvamento.manobra_desbloqueada(rata_flip), "Bode não faz o Rata Flip")
	verificar(Salvamento.golpe_desbloqueado(chifrada), "Bode já começa com a Chifrada")
	verificar(BancoDeDados.melhoria(&"poder_berro_do_bode").disponivel_na_corrida(), "Berro do Bode aparece para o Bode")
	verificar(not BancoDeDados.melhoria(&"poder_ratazanas").disponivel_na_corrida(), "Ratazanas não aparecem para o Bode")
	Corrida.nova_corrida("rata")
	verificar(Salvamento.manobra_desbloqueada(rata_flip), "A Rata já começa com o Rata Flip")
	verificar(not Salvamento.golpe_desbloqueado(chifrada), "A Rata não dá Chifrada")
	verificar(BancoDeDados.melhoria(&"poder_ratazanas").disponivel_na_corrida(), "Ratazanas aparecem para a Rata")
	var sistema := SistemaDeMelhorias.new()
	for i in 40:
		for m in sistema.gerar_opcoes(3):
			verificar((m as DadosDaMelhoria).personagem in [&"", &"rata"], "Sorteio ofereceu exclusivo de outro: %s" % m.id)
	sistema.free()
	_restaurar()


func teste_poderes_por_fase_e_fusoes() -> void:
	_zerar()
	var camera := BancoDeDados.melhoria(&"poder_camera_lenta")
	Corrida.indice_fase = 0
	verificar(not camera.disponivel_na_corrida(), "Câmera Lenta não aparece na Pista Velha")
	Corrida.indice_fase = BancoDeDados.indice_da_fase("marco_zero")
	verificar(camera.disponivel_na_corrida(), "Câmera Lenta aparece no Marco Zero")
	Corrida.indice_fase = 0
	Corrida.melhorias["poder_camera_lenta"] = 1
	verificar(camera.disponivel_na_corrida(), "Depois de pega, evolui em qualquer fase")
	# Cada fase tem uma mistura própria de poderes possíveis.
	var assinaturas := {}
	Corrida.melhorias.clear()
	for f in BancoDeDados.total_de_fases():
		Corrida.indice_fase = f
		var nomes: Array = []
		for m in BancoDeDados.melhorias():
			var melhoria := m as DadosDaMelhoria
			if melhoria.habilidade != "" and melhoria.personagem == &"" and not melhoria.eh_evolucao() and melhoria.disponivel_na_corrida():
				nomes.append(String(melhoria.id) + ("*" if f in melhoria.fases_destaque else ""))
		nomes.sort()
		verificar(nomes.size() >= 6, "Fase %d com poucos poderes possíveis (%d)" % [f, nomes.size()])
		verificar(not assinaturas.has(str(nomes)), "Fase %d com os mesmos poderes de outra" % f)
		assinaturas[str(nomes)] = true
	# Fusão: só com as duas partes no nível máximo.
	var fusao := BancoDeDados.melhoria(&"fusao_inferno_de_rojao")
	verificar(fusao != null and fusao.eh_evolucao(), "Inferno de Rojão é uma fusão")
	Corrida.indice_fase = 2
	Corrida.melhorias["poder_trilha_de_gasolina"] = 5
	Corrida.melhorias["poder_rojao"] = 4
	verificar(not fusao.disponivel_na_corrida(), "Fusão não aparece com uma parte abaixo do máximo")
	Corrida.melhorias["poder_rojao"] = 5
	verificar(fusao.disponivel_na_corrida(), "Fusão aparece com as duas partes no máximo")
	var sistema := SistemaDeMelhorias.new()
	var viu_fusao := false
	for i in 20:
		for m in sistema.gerar_opcoes(3):
			viu_fusao = viu_fusao or m == fusao
	verificar(viu_fusao, "Uma fusão pronta deve aparecer no sorteio")
	sistema.free()
	for m in BancoDeDados.melhorias():
		var melhoria := m as DadosDaMelhoria
		if melhoria.habilidade != "":
			verificar(HabilidadesEspeciais.descrever(melhoria.habilidade, 1) != "", "Poder %s sem descrição" % melhoria.id)
		for parte in melhoria.evolucao_de:
			verificar(BancoDeDados.melhoria(StringName(parte)) != null, "Fusão %s com parte inexistente %s" % [melhoria.id, parte])
	_restaurar()


func teste_passivas() -> void:
	var passiva := PassivaDoPersonagem.new()
	passiva.id = &"variedade"
	verificar_proximo(passiva.mult_variedade(1), 1.0, 0.001, "Uma manobra só não dá bônus de variedade")
	verificar_proximo(passiva.mult_variedade(4), 1.18, 0.001, "Quatro manobras diferentes: +18%")
	verificar_proximo(passiva.mult_variedade(40), 1.6, 0.001, "Variedade tem teto de +60%")
	verificar_proximo(passiva.mult_dano_golpe(3), 1.0, 0.001, "Pogo é só da Marrom")
	passiva.id = &"pogo"
	verificar_proximo(passiva.mult_dano_golpe(3), 1.3, 0.001, "Pogo: +10% por acerto em sequência")
	verificar_proximo(passiva.mult_dano_golpe(20), 1.6, 0.001, "Pogo tem teto de +60%")
	passiva.id = &"entrega_expressa"
	for i in 10:
		passiva._ao_coletar("latinha", 1.0)
	verificar_igual(passiva.entregas_ativas(), PassivaDoPersonagem.MAX_ENTREGAS, "Entrega Expressa acumula até o teto")
	verificar_proximo(passiva.mult_velocidade(), 1.24, 0.001, "Seis entregas: +24% de velocidade")
	passiva._physics_process(PassivaDoPersonagem.DURACAO_ENTREGA + 0.1)
	verificar_igual(passiva.entregas_ativas(), 0, "O embalo da entrega acaba")
	passiva.free()


func teste_shapes_de_personagem_por_conquista() -> void:
	_zerar()
	verificar_igual(SistemaDeComponentes.pode_comprar("deck_chifrudo"), SistemaDeComponentes.Resultado.SO_POR_CONQUISTA,
		"Shape de personagem não se compra")
	Salvamento.dados["latinhas"] = 999999
	verificar_igual(SistemaDeComponentes.comprar("deck_chifrudo"), SistemaDeComponentes.Resultado.SO_POR_CONQUISTA,
		"Nem com latinhas sobrando")
	Salvamento.incrementar_do_personagem("fases_concluidas", 5)
	verificar(Salvamento.conquista_obtida(&"cabra_da_peste"), "5 fases com o Bode cumprem Cabra da Peste")
	verificar(Salvamento.possui_peca("deck_chifrudo"), "Cabra da Peste libera o Shape Chifrudo")
	verificar(not Salvamento.possui_peca("deck_chifrudo_ouro"), "O dourado ainda não")
	Corrida.nova_corrida("rata")
	Salvamento.registrar_maximo_do_personagem("melhor_combo", 12)
	verificar(Salvamento.possui_peca("deck_rataria"), "Combo de 12 com a Rata libera o Shape da Rataria")
	verificar(not Salvamento.conquista_obtida(&"roda_punk"), "Conquista da Marrom não sai com a Rata")
	for estampa in ["chifres", "entrega", "anarquia", "rato", "tijolos"]:
		var textura := EstampasDeSkate.gerar(estampa, Color.BLACK, Color.WHITE)
		var imagem := textura.get_image()
		var claros := 0
		for y in range(0, imagem.get_height(), 2):
			for x in imagem.get_width():
				if imagem.get_pixel(x, y).r > 0.5:
					claros += 1
		verificar(claros > 40, "Estampa %s está vazia" % estampa)
	_restaurar()
