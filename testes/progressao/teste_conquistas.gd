extends CasoDeTeste
## Conquistas permanentes (trilha que libera manobras, golpes e personagens) e luta a pé.


func _zerar() -> void:
	Salvamento.dados = Salvamento._dados_padrao()


func teste_comeca_so_com_ollie_e_soco() -> void:
	_zerar()
	var liberadas: Array = []
	for m in BancoDeDados.manobras():
		if Salvamento.manobra_desbloqueada(m) and m.personagem == &"":
			liberadas.append(String(m.id))
	liberadas.sort()
	verificar(liberadas == ["fifty_fifty", "ollie"], "Só ollie e 50-50 começam liberados (veio %s)" % str(liberadas))
	var golpes: Array = []
	for g in BancoDeDados.golpes():
		if Salvamento.golpe_desbloqueado(g) and g.personagem == &"":
			golpes.append(String(g.id))
	verificar(golpes == ["soco"], "A pé, só o soco começa liberado (veio %s)" % str(golpes))


func teste_toda_recompensa_existe_e_toda_manobra_tem_conquista() -> void:
	for c in BancoDeDados.conquistas():
		var conquista := c as DadosDaConquista
		verificar(conquista.recompensas.size() > 0, "Conquista %s sem recompensa" % conquista.id)
		verificar(conquista.meta > 0.0, "Conquista %s sem meta" % conquista.id)
		verificar(Salvamento.dados["estatisticas"].has(conquista.estatistica),
			"Conquista %s usa estatística desconhecida (%s)" % [conquista.id, conquista.estatistica])
		for r in conquista.recompensas:
			var tipo := r.get_slice(":", 0)
			var id := StringName(r.get_slice(":", 1))
			match tipo:
				"manobra": verificar(BancoDeDados.manobra(id) != null, "%s: manobra %s não existe" % [conquista.id, id])
				"golpe": verificar(BancoDeDados.golpe(id) != null, "%s: golpe %s não existe" % [conquista.id, id])
				"personagem": verificar(BancoDeDados.personagem(id).id == id, "%s: personagem %s não existe" % [conquista.id, id])
				"latinhas": verificar(int(String(id)) > 0, "%s: latinhas inválidas" % conquista.id)
				"peca": verificar(BancoDeDados.componente(id) != null, "%s: peça %s não existe" % [conquista.id, id])
				_: verificar(false, "%s: tipo de recompensa desconhecido %s" % [conquista.id, tipo])
	for m in BancoDeDados.manobras():
		var manobra := m as DadosDaManobra
		if not manobra.desbloqueada_inicialmente and manobra.personagem == &"":
			verificar(Salvamento.conquista_da_recompensa("manobra", manobra.id) != null, "Manobra %s não sai de nenhuma conquista" % manobra.id)
	for g in BancoDeDados.golpes():
		var golpe := g as DadosDoGolpe
		if not golpe.inicial and golpe.personagem == &"":
			verificar(Salvamento.conquista_da_recompensa("golpe", golpe.id) != null, "Golpe %s não sai de nenhuma conquista" % golpe.id)
	for p in BancoDeDados.personagens():
		var personagem := p as DadosDoPersonagem
		if not personagem.inicial:
			verificar(Salvamento.conquista_da_recompensa("personagem", personagem.id) != null,
				"Personagem %s não sai de nenhuma conquista" % personagem.id)
			verificar(personagem.preco > 0, "Personagem %s também precisa de preço em latinhas" % personagem.id)


func teste_abater_50_libera_o_kickflip() -> void:
	_zerar()
	var kickflip := BancoDeDados.manobra(&"kickflip")
	verificar(not Salvamento.manobra_desbloqueada(kickflip), "Kickflip começa bloqueado")
	var obtidas: Array = []
	var ao_obter := func(c): obtidas.append(c.id)
	Eventos.conquista_obtida.connect(ao_obter)
	Salvamento.incrementar("abates", 49)
	verificar(not Salvamento.manobra_desbloqueada(kickflip), "49 abates ainda não liberam o kickflip")
	Salvamento.incrementar("abates", 1)
	Eventos.conquista_obtida.disconnect(ao_obter)
	verificar(Salvamento.manobra_desbloqueada(kickflip), "50 abates liberam o kickflip")
	verificar(&"primeiro_sangue" in obtidas, "A conquista deve ser anunciada (sinal conquista_obtida)")
	verificar_proximo(Salvamento.progresso_da_conquista(BancoDeDados.conquista(&"abatedor")), 50.0 / 150.0, 0.001,
		"Progresso da próxima conquista de abates")


func teste_personagem_por_conquista_ou_compra() -> void:
	_zerar()
	var rata := BancoDeDados.personagem(&"rata")
	verificar(not Salvamento.personagem_liberado(&"rata"), "Rata começa bloqueada")
	verificar(not Salvamento.comprar_personagem(rata), "Sem latinhas não compra")
	Salvamento.adicionar_latinhas(rata.preco)
	verificar(Salvamento.comprar_personagem(rata), "Com latinhas compra")
	verificar(Salvamento.personagem_liberado(&"rata") and Salvamento.latinhas() == 0, "Compra libera e cobra")
	verificar(not Salvamento.personagem_liberado(&"marrom"), "Marrom começa bloqueada")
	Salvamento.incrementar("abates_a_pe", 100)
	verificar(Salvamento.personagem_liberado(&"marrom"), "100 abates a pé liberam a Marrom")
	verificar(Salvamento.golpe_desbloqueado(BancoDeDados.golpe(&"giratorio")), "...e o chute giratório")


func teste_reconhecimento_de_golpes() -> void:
	var todos := BancoDeDados.golpes()
	var buffer := [{"token": "S", "t": 0.0}]
	verificar(LutaAPe.reconhecer(buffer, "S", 0.0, todos).id == &"soco", "S = soco")
	buffer = [{"token": "S", "t": 0.0}, {"token": "S", "t": 0.3}]
	verificar(LutaAPe.reconhecer(buffer, "S", 0.3, todos).id == &"direto", "S S = direto")
	buffer = [{"token": "S", "t": 0.0}, {"token": "S", "t": 0.3}, {"token": "K", "t": 0.6}]
	verificar(LutaAPe.reconhecer(buffer, "K", 0.6, todos).id == &"sequencia_da_quebrada", "S S K = sequência da quebrada")
	buffer = [{"token": "C", "t": 0.0}, {"token": "C", "t": 0.2}, {"token": "K", "t": 0.4}]
	verificar(LutaAPe.reconhecer(buffer, "K", 0.4, todos).id == &"voadora", "↑ ↑ K = voadora")
	buffer = [{"token": "B", "t": 0.0}, {"token": "C", "t": 0.2}, {"token": "S", "t": 0.4}]
	verificar(LutaAPe.reconhecer(buffer, "S", 0.4, todos).id == &"gancho", "↓ ↑ S = gancho")
	# Comandos lentos demais quebram a sequência e sai o golpe simples.
	buffer = [{"token": "C", "t": 0.0}, {"token": "C", "t": 0.9}, {"token": "K", "t": 1.0}]
	verificar(LutaAPe.reconhecer(buffer, "K", 1.0, todos).id == &"chute", "↑ (pausa) ↑ K = só o chute")
	# Golpe bloqueado não sai: cai no mais curto disponível.
	var so_soco := [BancoDeDados.golpe(&"soco")]
	buffer = [{"token": "S", "t": 0.0}, {"token": "S", "t": 0.3}]
	verificar(LutaAPe.reconhecer(buffer, "S", 0.3, so_soco).id == &"soco", "Sem o direto liberado, S S = soco")
