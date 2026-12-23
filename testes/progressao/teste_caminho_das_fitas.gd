extends CasoDeTeste
## Fitas (6.2): como cada manobra e golpe se consegue, contagem dos desafios, próxima fita, domínio, efeito próprio e save.


func _zerar() -> void:
	Salvamento.dados = Salvamento._dados_padrao()


func teste_uma_forma_para_cada_fita() -> void:
	verificar_vazio(Validacoes.validar_conquistas(), "Formas de conseguir")
	var de_conquista := 0
	var comuns := 0
	for m in CaminhoDasFitas.todas():
		var que := m.forma.get_slice(":", 0)
		var classe := int(m.get("classe"))
		if not m is DadosDaManobra:
			continue
		verificar((classe == 5) == (que == "chefe"), "%s: Lendária sai de chefe e só ela (%s)" % [m.get("id"), m.forma])
		if classe == 6:
			verificar_igual(que, "conquista", "%s: Maldita sai da conquista dela" % m.get("id"))
		if classe <= 2:
			verificar(que in ["inicial", "desafio", "conquista"], "%s: Fácil ou Média sai de desafio ou conquista (%s)" % [m.get("id"), m.forma])
		if classe < 6 and not que in ["inicial", "skatista"]:
			comuns += 1
			de_conquista += 1 if que == "conquista" else 0
	verificar(de_conquista * 100 / comuns >= 18 and de_conquista * 100 / comuns <= 32, "Cerca de 1 em 4 sai de conquista (%d de %d)" % [de_conquista, comuns])
	for c: DadosDaConquista in BancoDeDados.conquistas():
		verificar(c.recompensas_do_tipo("manobra").size() + c.recompensas_do_tipo("golpe").size() <= 1, "%s solta mais de uma fita" % c.id)
		verificar(c.recompensas_do_tipo("peca").size() <= 1, "%s solta mais de uma peça" % c.id)


## Começando do zero, os desafios se abrem em cadeia: ninguém pede uma fita que não dá para ter.
func teste_a_arvore_fecha() -> void:
	var tem := {}
	for m in CaminhoDasFitas.todas():
		if m.forma != "desafio":
			tem[CaminhoDasFitas.alvo(m)] = true
	for volta in 20:
		for m in CaminhoDasFitas.todas():
			if m.forma == "desafio":
				var tipo := CaminhoDasFitas.alvo(m).get_slice(":", 0)
				if Array(m.desafio["com"]).all(func(id: String) -> bool: return tem.has("%s:%s" % [tipo, id])):
					tem[CaminhoDasFitas.alvo(m)] = true
	verificar_igual(tem.size(), CaminhoDasFitas.todas().size(), "Todas as fitas alcançáveis")


func teste_desafio_conta_so_o_que_pede() -> void:
	var kick: Dictionary = BancoDeDados.manobra(&"kickflip").desafio
	verificar(DesafiosDasFitas.cumpre(kick, "ollie", ["ollie"], 3, 1), "Ollie com combo 3 conta")
	verificar(not DesafiosDasFitas.cumpre(kick, "ollie", ["ollie"], 2, 1), "Combo 2 não conta")
	verificar(not DesafiosDasFitas.cumpre(kick, "shove_it", ["shove_it"], 5, 1), "Outra manobra não conta")
	var hard: Dictionary = BancoDeDados.manobra(&"hardflip").desafio
	verificar(DesafiosDasFitas.cumpre(hard, "kickflip", ["pop_shove_it", "ollie", "kickflip"], 3, 1), "As duas no combo, em qualquer ordem")
	verificar(not DesafiosDasFitas.cumpre(hard, "kickflip", ["ollie", "kickflip"], 2, 1), "Só uma não conta")
	verificar(not DesafiosDasFitas.cumpre(hard, "ollie", ["kickflip", "pop_shove_it", "ollie"], 3, 1), "Terceira manobra não conta de novo")
	var varial: Dictionary = BancoDeDados.manobra(&"varial_kickflip").desafio
	verificar(DesafiosDasFitas.cumpre(varial, "kickflip", ["shove_it", "kickflip"], 2, 1), "Uma logo depois da outra")
	verificar(DesafiosDasFitas.cumpre(varial, "kickflip", ["shove_it", "ollie", "kickflip"], 3, 1), "O Ollie do pulo não quebra a linha")
	verificar(not DesafiosDasFitas.cumpre(varial, "kickflip", ["shove_it", "heelflip", "kickflip"], 3, 1), "Com outra no meio não vale")
	var pop: Dictionary = BancoDeDados.manobra(&"pop_shove_it").desafio
	verificar(DesafiosDasFitas.cumpre(pop, "shove_it", ["shove_it"], 1, 2) and not DesafiosDasFitas.cumpre(pop, "shove_it", ["shove_it"], 1, 1), "Dois zumbis de uma vez")


func teste_proxima_fita_bate_com_o_progresso() -> void:
	_zerar()
	var lista := CaminhoDasFitas.proximas(3)
	verificar(lista.size() == 3, "Sempre há o que buscar no começo")
	Salvamento.somar_no_desafio("manobra:kickflip", 14)
	var primeira := CaminhoDasFitas.proximas(1)[0]
	verificar_igual(String(primeira.get("id")), "kickflip", "A que está quase saindo vem primeiro")
	verificar_igual(CaminhoDasFitas.contagem(primeira), "14 / 15", "A contagem bate")
	for m in CaminhoDasFitas.proximas(99):
		verificar(not CaminhoDasFitas.liberada(m) and CaminhoDasFitas.como(m) != "", "%s diz como se consegue" % m.get("id"))
		if m.forma == "desafio":
			for id: String in m.desafio["com"]:
				verificar(CaminhoDasFitas.liberada(BancoDeDados.manobra(StringName(id)) if m is DadosDaManobra else BancoDeDados.golpe(StringName(id))), "%s só aparece com %s na mão" % [m.get("id"), id])
	verificar(Salvamento.ganhar_fita("manobra:kickflip") and not Salvamento.ganhar_fita("manobra:kickflip"), "Fita se ganha uma vez só")
	verificar_igual(Salvamento.progresso_do_desafio("manobra:kickflip"), 0, "O desafio feito sai da conta")
	_zerar()


func teste_dominio_so_enfeita() -> void:
	_zerar()
	var bal := BancoDeDados.balanceamento()
	for classe in range(1, 7):
		verificar(bal.dominio_bronze[classe - 1] < bal.dominio_prata[classe - 1] and bal.dominio_prata[classe - 1] < bal.dominio_ouro[classe - 1], "Classe %d em ordem" % classe)
		verificar_igual(CaminhoDasFitas.dominio_com(classe, bal.dominio_prata[classe - 1]), 2, "Classe %d: prata no número certo" % classe)
	verificar_igual(CaminhoDasFitas.dominio_com(1, 0), 0, "Sem uso, sem domínio")
	# Só quem desenha pode ler o domínio.
	for caminho: String in ["res://scripts/combate/sistema_de_combate.gd", "res://scripts/combate/luta_a_pe.gd", "res://scripts/sistemas/sistema_de_pontuacao.gd", "res://scripts/combate/sistema_de_dano.gd"]:
		if FileAccess.file_exists(caminho):
			verificar(not FileAccess.get_file_as_string(caminho).contains("dominio"), "%s não pode usar o domínio" % caminho)


func teste_efeito_proprio_e_unico() -> void:
	var efeitos := {}
	var visuais := {}
	var acoes := EfeitosProprios.new()
	for m in CaminhoDasFitas.todas():
		var chave := str(m.efeitos)
		verificar(not efeitos.has(chave), "%s repete o efeito de %s" % [m.get("id"), efeitos.get(chave)])
		efeitos[chave] = m.get("id")
		var visual := "%s %s %s" % [m.desenho, m.cor_propria.to_html(), m.rastro]
		verificar(not visuais.has(visual), "%s tem o mesmo visual de %s" % [m.get("id"), visuais.get(visual)])
		visuais[visual] = m.get("id")
		var soma := 0.0
		for e in m.efeitos:
			verificar(acoes.has_method("_" + String(e["acao"])), "%s: ação %s não existe" % [m.get("id"), e["acao"]])
			soma += float(e.get("dano", 0.0)) * float(e.get("vezes", 1))
		verificar(soma <= EfeitosProprios.LIMITE + 0.002, "%s passa do teto por acerto (%.3f)" % [m.get("id"), soma])
	acoes.free()


## Quem vem da 6.1 não perde nada e ganha o que a conquista passou a dar.
func teste_save_da_61_mantem_as_fitas() -> void:
	var antigo := Salvamento._dados_padrao()
	for chave: String in ["fitas", "fitas_a_mostrar", "desafios", "usos"]:
		antigo.erase(chave)
	antigo["versao"] = 8
	antigo["conquistas"] = ["primeiro_sangue", "girador", "exterminador", "brigona"]
	Salvamento.migrar(antigo)
	var novo := antigo
	for alvo: String in ["manobra:kickflip", "manobra:shove_it", "manobra:hardflip", "manobra:ollie_360", "manobra:kickflip_triplo", "golpe:giratorio"]:
		verificar(alvo in novo["fitas"], "%s continua do jogador" % alvo)
	verificar(not "manobra:tre_flip" in novo["fitas"], "O que ele não tinha não aparece de graça")
	verificar("deck_raio_x" in novo["pecas"], "E a peça nova da conquista já feita é dele")
	verificar((novo.get("fitas_a_mostrar", []) as Array).is_empty(), "Fita antiga não vai para a filmadora")
	# Toda fita da tabela antiga existe.
	for id: String in Salvamento.FITAS_ATE_A_V8:
		for alvo: String in Salvamento.FITAS_ATE_A_V8[id]:
			verificar(CaminhoDasFitas.movimento(alvo) != null, "%s existe" % alvo)
