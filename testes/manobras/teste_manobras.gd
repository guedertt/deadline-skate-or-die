extends CasoDeTeste
## Reconhecimento de sequências de manobras, combos especiais e dados de manobras.


func _hist(tokens: Array, inicio: float = 0.0, passo: float = 0.12) -> Array:
	var historico: Array = []
	for i in tokens.size():
		historico.append({"token": tokens[i], "t": inicio + i * passo})
	return historico


func _todas() -> Array:
	return BancoDeDados.manobras()


func teste_dados_validos() -> void:
	verificar_vazio(Validacoes.validar_manobras(), "Dados de manobras com problemas")


func teste_kickflip_e_heelflip() -> void:
	var ar := {"no_chao": false, "trilho": false, "em_grind": false}
	var m := RegistroDeManobras.reconhecer(_hist(["E"]), "F", 0.2, ar, _todas())
	verificar(m != null and m.id == &"kickflip", "← + FLIP deveria ser Kickflip (obtido %s)" % (m.id if m else "nada"))
	m = RegistroDeManobras.reconhecer(_hist(["D"]), "F", 0.2, ar, _todas())
	verificar(m != null and m.id == &"heelflip", "→ + FLIP deveria ser Heelflip (obtido %s)" % (m.id if m else "nada"))


func teste_sequencia_mais_longa_vence() -> void:
	var ar := {"no_chao": false}
	var m := RegistroDeManobras.reconhecer(_hist(["B", "B", "E"]), "F", 0.4, ar, _todas())
	verificar(m != null and m.id == &"tre_flip", "↓ ↓ ← FLIP deveria ser 360 Flip (obtido %s)" % (m.id if m else "nada"))
	verificar(m != null and m.classe == 4, "360 Flip é classe 4 (Especialista)")


func teste_janela_de_tempo_expirada() -> void:
	var ar := {"no_chao": false}
	# Direção tocada há 2 segundos: não deve compor a manobra; sobra uma manobra só de botão ou nenhuma.
	var m := RegistroDeManobras.reconhecer(_hist(["E"], 0.0), "F", 2.0, ar, _todas())
	verificar(m == null or m.sequencia.size() == 1, "Comando antigo não pode compor Kickflip")


func teste_grind_exige_trilho() -> void:
	var sem_trilho := {"no_chao": true, "trilho": false}
	var com_trilho := {"no_chao": true, "trilho": true}
	var m := RegistroDeManobras.reconhecer([], "R", 0.0, com_trilho, _todas())
	verificar(m != null and m.tipo == DadosDaManobra.Tipo.GRIND, "GRIND perto do trilho deveria sair um grind")
	m = RegistroDeManobras.reconhecer([], "R", 0.0, sem_trilho, _todas())
	verificar(m != null and m.tipo == DadosDaManobra.Tipo.SOLO, "GRIND no chão sem trilho deveria sair um manual")
	m = RegistroDeManobras.reconhecer([], "R", 0.0, {"no_chao": false, "trilho": false}, _todas())
	verificar(m == null, "GRIND no ar e sem trilho não deveria sair nada")


func teste_todas_as_classes_tem_manobras() -> void:
	var grupos := RegistroDeManobras.por_classe()
	for classe in [1, 2, 3, 4, 5, 6]:
		verificar(grupos.has(classe) and grupos[classe].size() > 0, "Classe %d sem manobras" % classe)


func teste_manobras_pedidas_existem() -> void:
	for id in ["ollie", "kickflip", "heelflip", "pop_shove_it", "tre_flip", "fifty_fifty", "boardslide", "manual"]:
		verificar(BancoDeDados.manobra(StringName(id)) != null, "Manobra obrigatória ausente: %s" % id)


func teste_todas_reconheciveis() -> void:
	# Cada manobra (exceto o ollie) precisa ser reconhecida pela própria sequência no contexto certo.
	for m in _todas():
		var manobra := m as DadosDaManobra
		if manobra.tipo == DadosDaManobra.Tipo.OLLIE:
			continue
		var contexto := {"no_chao": manobra.tipo != DadosDaManobra.Tipo.AEREA, "trilho": manobra.tipo == DadosDaManobra.Tipo.GRIND,
			"transformavel": manobra.eh_mista()}
		var direcoes: Array = []
		for i in manobra.sequencia.size() - 1:
			direcoes.append(manobra.sequencia[i])
		var agora := direcoes.size() * 0.1 + 0.05
		var obtida := RegistroDeManobras.reconhecer(_hist(direcoes, 0.0, 0.1), manobra.botao_final(), agora, contexto, _todas())
		verificar(obtida == manobra, "%s não é reconhecível pela própria sequência (saiu %s)" % [manobra.nome, obtida.nome if obtida else "nada"])


func teste_mista_so_com_manobra_no_ar() -> void:
	var historico := _hist(["E", "F", "E", "E"])
	var sem := RegistroDeManobras.reconhecer(historico, "F", 0.5, {"no_chao": false}, _todas())
	verificar(sem != null and not sem.eh_mista(), "Sem manobra em curso, nada se transforma")
	var com := RegistroDeManobras.reconhecer(historico, "F", 0.5, {"no_chao": false, "transformavel": true}, _todas())
	verificar(com != null and com.id == &"kickflip_triplo", "Com manobra em curso vira Kickflip Triplo")
	com = RegistroDeManobras.reconhecer(historico, "F", 1.1, {"no_chao": false, "transformavel": true}, _todas())
	verificar(com == null or not com.eh_mista(), "Tarde demais não transforma")


func teste_manobra_em_andamento() -> void:
	var casos := [[["E", "F"], &""], [["E", "F", "E"], &"kickflip_triplo"], [["C", "B", "F", "G"], &"skate_or_die"],
		[["C", "B", "F", "D"], &""], [["C", "B", "F"], &""], [["E", "F", "E", "E"], &"kickflip_triplo"]]
	for caso: Array in casos:
		var m := RegistroDeManobras.em_andamento(_hist(caso[0]), 0.12 * caso[0].size(), _todas())
		if caso[1] == &"":
			verificar(m == null, "%s não segura nada (veio %s)" % [caso[0], m.id if m else &""])
		else:
			verificar(m != null and m.id == caso[1], "%s está digitando %s (veio %s)" % [caso[0], caso[1], m.id if m else &"nada"])
	verificar(RegistroDeManobras.em_andamento(_hist(["E", "F", "E"]), 2.0, _todas()) == null, "Depois da janela não segura mais nada")


func teste_malditas_pedem_dono_e_conquista() -> void:
	var antes: Array = Salvamento.dados["conquistas"].duplicate()
	var corrida := [Corrida.ativa, Corrida.personagem_id]
	Corrida.ativa = true
	var donos := {}
	for m: DadosDaManobra in _todas():
		if m.eh_maldita():
			donos[m.id] = String(m.personagem)
	verificar_igual(donos.size(), 6, "São seis Malditas")
	for id: StringName in donos:
		var m := BancoDeDados.manobra(id)
		var c := Salvamento.conquista_da_recompensa("manobra", id)
		verificar(c != null, "%s tem conquista" % id)
		for quem in ["bode", "rata", "tijolo", "corre", "marrom"]:
			Corrida.personagem_id = quem
			Salvamento.dados["conquistas"] = []
			verificar(not Salvamento.manobra_desbloqueada(m), "%s bloqueada sem a conquista (%s)" % [id, quem])
			Salvamento.dados["conquistas"] = [String(c.id)]
			verificar_igual(Salvamento.manobra_desbloqueada(m), donos[id] in ["", quem], "%s com a conquista, jogando de %s" % [id, quem])
	# As exclusivas antigas continuam vindo com o personagem.
	Salvamento.dados["conquistas"] = []
	Corrida.personagem_id = "rata"
	verificar(Salvamento.manobra_desbloqueada(BancoDeDados.manobra(&"rata_flip")), "Rata Flip continua dela sem conquista")
	Salvamento.dados["conquistas"] = antes
	Corrida.ativa = corrida[0]
	Corrida.personagem_id = corrida[1]


func teste_poses_das_malditas() -> void:
	for m: DadosDaManobra in _todas():
		if not m.eh_maldita():
			continue
		var fortes := 0
		var t := -1.0
		for q in m.quadros:
			verificar(float(q["t"]) > t, "%s: quadros em ordem" % m.id)
			t = q["t"]
			fortes += 1 if q.size() >= 6 else 0
		verificar(fortes >= 3, "%s tem pelo menos três poses marcantes (%d)" % [m.id, fortes])


func teste_combo_especial() -> void:
	for c in BancoDeDados.combos_especiais():
		var combo := c as DadosDoComboEspecial
		if combo.sequencia.is_empty():
			continue
		var ids := PackedStringArray(["ollie"])
		ids.append_array(combo.sequencia)
		var achado := RegistroDeManobras.verificar_combo_especial(ids, maxi(ids.size(), combo.contagem_minima))
		verificar(achado != null, "Combo especial %s não detectado com a sequência exata" % combo.nome)


# --- v4: famílias, manobra da vez e corrimãos ----------------------------------------------------
func teste_familias_das_manobras() -> void:
	var esperado := {
		&"ollie": DadosDaManobra.Familia.OLLIE, &"kickflip": DadosDaManobra.Familia.FLIP,
		&"hardflip": DadosDaManobra.Familia.FLIP, &"shove_it": DadosDaManobra.Familia.GIRO,
		&"ollie_360": DadosDaManobra.Familia.GIRO, &"boneless": DadosDaManobra.Familia.PEGADA,
		&"fifty_fifty": DadosDaManobra.Familia.GRIND, &"manual": DadosDaManobra.Familia.MANUAL,
	}
	for id in esperado:
		var m := BancoDeDados.manobra(id)
		verificar(m != null and m.familia() == esperado[id], "%s deveria ser da família %s" % [id, esperado[id]])
	# Toda família tem nome e papel.
	for m: DadosDaManobra in _todas():
		verificar(m.nome_da_familia() != "" and m.papel() != "", "%s sem família/papel" % m.id)


func teste_manobra_da_vez() -> void:
	var sistema := ManobraDaVez.new()
	raiz.add_child(sistema)
	verificar(sistema.sortear() == null, "Sem aéreas liberadas, não há manobra da vez")
	# A primeira conquista libera Kickflip e Shove-it.
	var conquistas: Array = Salvamento.dados["conquistas"]
	var antes := conquistas.duplicate()
	conquistas.append("primeiro_sangue")
	var sorteada := sistema.sortear()
	verificar(sorteada != null, "Deveria sortear uma manobra da vez")
	if sorteada:
		verificar(sorteada.tipo == DadosDaManobra.Tipo.AEREA, "A manobra da vez é sempre aérea")
		verificar(sistema.vale(sorteada), "A manobra sorteada vale o bônus")
		verificar_proximo(ManobraDaVez.bonus_de_pontos(raiz.get_tree(), sorteada), 3.0, 0.001, "Bônus de pontos ×3")
		var outra := BancoDeDados.manobra(&"ollie")
		verificar_proximo(ManobraDaVez.bonus_de_pontos(raiz.get_tree(), outra), 1.0, 0.001, "Outra manobra não ganha bônus")
		var segunda := sistema.sortear()
		verificar(segunda == null or segunda.id != sorteada.id, "Não repete a mesma manobra seguida")
	sistema.encerrar()
	verificar(sistema.atual == null, "Encerrar apaga a manobra da vez")
	sistema.free()
	Salvamento.dados["conquistas"] = antes


func teste_tipos_de_trilho() -> void:
	var trilho := Trilho.new()
	trilho.tipo_trilho = Trilho.TipoDeTrilho.ENFERRUJADO
	trilho.ponto_b = Vector3(0, 0, 6)
	raiz.add_child(trilho)
	verificar(trilho.get_node_or_null("Marcas") != null, "Corrimão enferrujado deveria ter marcas de ferrugem")
	verificar_igual(trilho.nome_do_tipo(), "ENFERRUJADO", "Nome do tipo")
	trilho.free()
	var normal := Trilho.new()
	raiz.add_child(normal)
	verificar(normal.get_node_or_null("Marcas") == null, "Corrimão normal não tem marcas")
	verificar(normal.nome_do_tipo() != "ENFERRUJADO", "Corrimão normal não se diz enferrujado")
	normal.free()
