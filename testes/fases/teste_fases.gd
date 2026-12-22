extends CasoDeTeste
## Dados das fases e construção de cada pista (geometria, limites, caixas, trilhos).


func teste_dados_validos() -> void:
	verificar_vazio(Validacoes.validar_fases(), "Fases com problemas")


func teste_pistas_constroem() -> void:
	var assinaturas: Array[String] = []
	for f in BancoDeDados.fases():
		var fase := f as DadosDaFase
		var cena := load(fase.cena_pista) as PackedScene
		verificar(cena != null, "Cena da pista %s não carrega" % fase.nome)
		if cena == null:
			continue
		var pista := cena.instantiate() as ConstrutorDeCenario
		raiz.add_child(pista)
		verificar(pista.limites.has_point(Vector2(pista.ponto_inicial.x, pista.ponto_inicial.z)), "%s: ponto inicial fora dos limites" % fase.nome)
		verificar(pista.limites.has_point(Vector2(pista.ponto_arena.x, pista.ponto_arena.z)), "%s: arena do chefe fora dos limites" % fase.nome)
		verificar(pista.corpo.get_child_count() > 20, "%s: poucas formas de colisão (cenário vazio?)" % fase.nome)
		var caixas := 0
		for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
			if no is Interativo and pista.is_ancestor_of(no) and (no as Interativo).tipo == Interativo.Tipo.CAIXA:
				caixas += 1
		verificar(caixas >= 1, "%s: deve ter caixas de suprimentos" % fase.nome)
		var trilhos := 0
		for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
			if pista.is_ancestor_of(no):
				trilhos += 1
		verificar(trilhos >= 4, "%s: precisa de corrimãos/bordas para grind (tem %d)" % [fase.nome, trilhos])
		# Pontos do mundo (gaps, lançadores, destrutíveis, lojas...): cada fase tem a sua mistura.
		var contagem := {}
		for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
			if no is PontoDoMundo and pista.is_ancestor_of(no):
				var nome: String = (no.get_script() as Script).get_global_name()
				if no is Lancador:
					nome += str((no as Lancador).tipo)
				elif no is Destrutivel:
					nome += str((no as Destrutivel).tipo)
				elif no is LinhaDeFio and (no as LinhaDeFio).eletrico:
					nome += "_eletrico"
				contagem[nome] = contagem.get(nome, 0) + 1
		var total := 0
		for n in contagem.values():
			total += n
		if pista is ConstrutorDeBairro:
			verificar(total >= 15, "%s: poucos pontos no mapa (%d)" % [fase.nome, total])
			verificar(contagem.has("Gap"), "%s: deve ter gaps com nome" % fase.nome)
			verificar_igual(contagem.get("Sucateiro", 0), 1, "%s: um sucateiro por fase" % fase.nome)
			var chaves := contagem.keys()
			chaves.sort()
			var assinatura := str(chaves.map(func(k): return "%s=%d" % [k, contagem[k]]))
			verificar(not assinaturas.has(assinatura), "%s: mesma mistura de pontos de outra fase" % fase.nome)
			assinaturas.append(assinatura)
		pista.free()


func teste_climas_validos() -> void:
	for f in BancoDeDados.fases():
		var fase := f as DadosDaFase
		for clima in fase.climas:
			verificar(SistemaDeClima.NOMES_CLIMA.has(clima), "%s: clima desconhecido %s" % [fase.nome, clima])
	verificar(BancoDeDados.fase(4).chance_elite > 0.0, "Último Parque deve ter elites")
