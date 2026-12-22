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


func teste_chao_com_varios_buracos() -> void:
	var area := Rect2(-10, -10, 20, 20)
	var buracos: Array[Rect2] = [Rect2(-6, -6, 4, 4), Rect2(2, -4, 5, 9), Rect2(-10, 5, 3, 5)]
	var livres := ConstrutorDeLugar.faixas_livres(area, buracos)
	var soma := 0.0
	for i in livres.size():
		soma += livres[i].get_area()
		for b in buracos:
			verificar(not livres[i].grow(-0.01).intersects(b), "Faixa %s cobre o buraco %s" % [livres[i], b])
		for k in range(i + 1, livres.size()):
			verificar(not livres[i].grow(-0.01).intersects(livres[k]), "Faixas do chão se sobrepõem")
	verificar_proximo(soma, 400.0 - 16.0 - 45.0 - 15.0, 0.05, "O chão cobre tudo menos os buracos")


func teste_trilho_curvo() -> void:
	var pontos := PackedVector3Array()
	for i in 17:
		var a := PI * i / 16.0
		pontos.append(Vector3(cos(a) * 10.0, 5.0 - i * 0.25, sin(a) * 10.0))
	var t := TrilhoCurvo.criar(pontos, "Teste")
	raiz.add_child(t)
	verificar(t.comprimento() > 31.0 and t.comprimento() < 32.5, "Meia volta de raio 10 (%.1f m)" % t.comprimento())
	verificar(t.ponto_em(0.0).distance_to(pontos[0]) < 0.01 and t.ponto_em(1.0).distance_to(pontos[16]) < 0.01, "As pontas batem")
	for f: float in [0.1, 0.37, 0.5, 0.83]:
		verificar_proximo(t.parametro(t.ponto_em(f)), f, 0.005, "Ida e volta do parâmetro")
	verificar(t.direcao_em(0.0).dot(Vector3(0, 0, 1)) > 0.9 and t.direcao_em(1.0).dot(Vector3(0, 0, -1)) > 0.9, "A direção acompanha a curva")
	t.free()


func teste_descida_da_goela() -> void:
	var goela := GoelaDoGlubao.new()
	var borda := Trilho.new()
	var outro := Trilho.new()
	goela.trilhos = [borda]
	var feitos: Array[String] = []
	var ouvir := func(id: String) -> void: feitos.append(id)
	Eventos.feito_da_fase.connect(ouvir)
	raiz.add_child(goela)
	# Cada linha: passos [trilho, parâmetro, em voo, caído] e se vale.
	var casos := [
		["inteira", [[borda, 0.02, false, false], [borda, 0.5, false, false], [borda, 0.98, false, false], [null, 0.0, false, false]], true],
		["pulou um zumbi e voltou", [[borda, 0.05, false, false], [borda, 0.4, false, false], [null, 0.0, true, false], [borda, 0.46, false, false], [borda, 0.97, false, false], [null, 0.0, false, false]], true],
		["entrou no meio", [[borda, 0.3, false, false], [borda, 0.98, false, false], [null, 0.0, false, false]], false],
		["caiu", [[borda, 0.05, false, false], [borda, 0.6, false, false], [null, 0.0, false, true], [borda, 0.65, false, false], [borda, 0.98, false, false], [null, 0.0, false, false]], false],
		["largou no meio", [[borda, 0.05, false, false], [borda, 0.6, false, false], [null, 0.0, false, false], [borda, 0.7, false, false], [borda, 0.98, false, false], [null, 0.0, false, false]], false],
		["trocou de trilho", [[borda, 0.05, false, false], [outro, 0.5, false, false], [borda, 0.98, false, false], [null, 0.0, false, false]], false],
	]
	for caso: Array in casos:
		feitos.clear()
		goela._atual = null
		for p: Array in caso[1]:
			goela.acompanhar(p[0], p[1], p[2], p[3])
		verificar_igual(feitos.has("goela_completa"), caso[2], "Goela: %s" % caso[0])
	Eventos.feito_da_fase.disconnect(ouvir)
	for no: Node in [goela, borda, outro]:
		no.free()


func teste_climas_validos() -> void:
	for f in BancoDeDados.fases():
		var fase := f as DadosDaFase
		for clima in fase.climas:
			verificar(SistemaDeClima.NOMES_CLIMA.has(clima), "%s: clima desconhecido %s" % [fase.nome, clima])
	verificar(BancoDeDados.fase(BancoDeDados.indice_da_fase("marco_zero")).chance_elite > 0.0, "Marco Zero deve ter elites")
