extends CasoDeTeste
## Shapes da 6.1: raridade, forma, jeito de conseguir, conjuntos, queda de chefe e salvamento antigo.


func _zerar() -> void:
	Salvamento.dados = Salvamento._dados_padrao()


func _shapes() -> Array:
	return BancoDeDados.componentes_do_tipo("deck")


func teste_sao_25_shapes_novos_com_forma_propria() -> void:
	var contagem := {}
	var contornos := {}
	for c: DadosDoComponente in _shapes():
		if c.formato in ["popsicle", "old_school", "cruiser"]:
			continue
		contagem[c.raridade] = int(contagem.get(c.raridade, 0)) + 1
		var r := FormasDeShape.medida(c.formato)
		if c.formato != "neon":
			var chave := str(FormasDeShape.forma(c.formato)["contornos"]) if c.formato != "asfalto" else "asfalto"
			verificar(not contornos.has(chave), "%s tem a mesma silhueta de %s" % [c.nome, contornos.get(chave, "")])
			contornos[chave] = c.nome
		# Cabe embaixo dos dois pés, de ponta a ponta.
		verificar(r.position.y <= -0.29 and r.end.y >= 0.29 and r.size.x >= 0.25, "%s: tem shape embaixo dos pés (%s)" % [c.nome, r])
		verificar(r.size.x <= 0.72 and r.size.y <= 1.3, "%s: não esconde o skatista (%s)" % [c.nome, r])
	verificar_igual(str([contagem.get(0), contagem.get(1), contagem.get(2), contagem.get(3), contagem.get(4)]), str([8, 7, 5, 3, 2]), "Quantos shapes novos de cada raridade")


func teste_o_tampo_fica_no_lugar_dos_pes() -> void:
	for c: DadosDoComponente in _shapes():
		var f := FormasDeShape.forma(c.formato)
		for z: float in [BonecoNoSkate.PE_DA_FRENTE, BonecoNoSkate.PE_DE_TRAS]:
			verificar_proximo(FormasDeShape.altura(f, z), BonecoNoSkate.TOPO_DO_SHAPE, 0.0001, "%s: altura do tampo no pé" % c.nome)
		var skate := ConstrutorDeSkate.construir({"deck": String(c.id), "trucks": "trucks_basico", "rodas": "rodas_basicas", "rolamentos": "rol_basico", "lixa": "lixa_preta"})
		var lixa := skate.get_node_or_null("Lixa") as MeshInstance3D
		if c.formato != "asfalto":
			verificar(lixa != null, "%s: tem lixa" % c.nome)
		# Enfeite nenhum passa da sola do tênis.
		var shape := skate.get_node("Shape") as MeshInstance3D
		if shape.mesh.get_surface_count() > 0:
			for v: Vector3 in shape.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if absf(absf(v.z) - 0.22) < 0.09 and absf(v.x) < 0.12 and v.y > BonecoNoSkate.TOPO_DO_SHAPE + 0.03:
					verificar(false, "%s: enfeite no lugar do pé (%s)" % [c.nome, v])
					break
		skate.free()


func teste_toda_combinacao_de_pecas_monta() -> void:
	for tipo: String in Constantes.ORDEM_TIPOS_COMPONENTE:
		for c: DadosDoComponente in BancoDeDados.componentes_do_tipo(tipo):
			var pecas := {"deck": "deck_lava", "trucks": "trucks_basico", "rodas": "rodas_basicas", "rolamentos": "rol_basico", "lixa": "lixa_preta"}
			pecas[tipo] = String(c.id)
			var skate := ConstrutorDeSkate.construir(pecas)
			verificar(skate.get_node_or_null("Trucks") != null and skate.get_node_or_null("Rodas") != null and skate.get_node_or_null("Rolamentos") != null, "%s: skate montado inteiro" % c.nome)
			verificar((skate.get_node_or_null("Vida") != null) == (BancoDeDados.componente(StringName(pecas["deck"])).vida != ""), "%s: só shape vivo se mexe" % c.nome)
			skate.free()
			var solta := PecasDoSkate.construir(tipo, String(c.id), {})
			verificar(PecasDoSkate.caixa_envolvente(solta).size.length() > 0.02, "%s: peça solta para a vitrine" % c.nome)
			solta.free()


func teste_chefe_solta_a_peca_no_maximo_na_quarta_vitoria() -> void:
	for chefe: String in ["glubao", "pro_morto", "rei_do_transito"]:
		_zerar()
		for i in SistemaDeComponentes.VITORIA_GARANTIDA - 1:
			verificar_igual(SistemaDeComponentes.sortear_do_chefe(chefe, 0.99), "", "%s: azar na vitória %d" % [chefe, i + 1])
		var id := SistemaDeComponentes.sortear_do_chefe(chefe, 0.99)
		verificar(id != "" and Salvamento.possui_peca(id), "%s: garantida na quarta" % chefe)
		verificar_igual(Salvamento.proxima_peca_a_mostrar(true), id, "%s: aparece na hora" % chefe)
		verificar_igual(SistemaDeComponentes.sortear_do_chefe(chefe, 0.0), "", "%s: nunca repete" % chefe)
		_zerar()
		verificar(SistemaDeComponentes.sortear_do_chefe(chefe, 0.2) != "", "%s: com sorte cai na primeira" % chefe)
	verificar_igual(SistemaDeComponentes.sortear_do_chefe("zelador", 0.0), "", "Chefe sem peça não solta nada")
	# Na conta de muitas vitórias, uma em quatro (sem a garantia).
	seed(61)
	var sorte := 0
	for i in 2000:
		_zerar()
		sorte += 1 if SistemaDeComponentes.sortear_do_chefe("glubao") != "" else 0
	verificar(sorte > 420 and sorte < 580, "Chance por vitória perto de 25%% (%d em 2000)" % sorte)
	randomize()
	_zerar()


func teste_desafios_liberam_os_lendarios_e_malditos() -> void:
	var desafios := {"deck_asfalto": ["fases_numa_corrida", 6], "deck_glub_pura": ["fases_amanhecidas", 6], "deck_caixao": ["abates", 5000],
		"deck_boca": ["melhor_combo", 30], "deck_prazo": ["marco_zero_no_deadline", 1]}
	for id: String in desafios:
		_zerar()
		verificar_igual(SistemaDeComponentes.pode_comprar(id), SistemaDeComponentes.Resultado.SO_POR_CONQUISTA, "%s não se compra" % id)
		Salvamento.registrar_maximo(desafios[id][0], int(desafios[id][1]) - 1)
		verificar(not Salvamento.possui_peca(id), "%s: um a menos não libera" % id)
		Salvamento.registrar_maximo(desafios[id][0], desafios[id][1])
		verificar(Salvamento.possui_peca(id), "%s: desafio cumprido libera" % id)
		verificar_igual(Salvamento.proxima_peca_a_mostrar(true), "", "%s: peça de desafio não corta a fase" % id)
		# No caminho até a meta saem peças de conquistas menores: elas estão na frente da fila.
		while not Salvamento.proxima_peca_a_mostrar() in ["", id]:
			Salvamento.peca_mostrada(Salvamento.proxima_peca_a_mostrar())
		verificar_igual(Salvamento.proxima_peca_a_mostrar(), id, "%s: aparece no resultado, na loja ou no mapa" % id)
		Salvamento.peca_mostrada(id)
		verificar_igual(Salvamento.proxima_peca_a_mostrar(), "", "%s: aparece uma vez só" % id)
	_zerar()
	for f: DadosDaFase in BancoDeDados.fases():
		Salvamento.registrar_amanhecer(String(f.id))
		Salvamento.registrar_amanhecer(String(f.id))
	verificar_igual(Salvamento.estatistica("fases_amanhecidas"), 6, "Amanhecer conta cada fase uma vez")
	_zerar()


func teste_achado_nao_se_compra() -> void:
	_zerar()
	Salvamento.dados["latinhas"] = 999999
	for c: DadosDoComponente in BancoDeDados.componentes():
		if c.eh_achado():
			verificar_igual(SistemaDeComponentes.comprar(String(c.id)), SistemaDeComponentes.Resultado.SO_ACHANDO, "%s não está à venda" % c.nome)
			verificar(SistemaDeComponentes.como_conseguir(c) != "", "%s tem dica" % c.nome)
	_zerar()


func teste_conjuntos() -> void:
	for tema: String in ConjuntosDePecas.CONJUNTOS:
		var pecas := {"rolamentos": "rol_basico"}
		for tipo: String in ConjuntosDePecas.TIPOS:
			for c: DadosDoComponente in BancoDeDados.componentes_do_tipo(tipo):
				if c.conjunto == tema:
					pecas[tipo] = String(c.id)
		verificar_igual(pecas.size(), 5, "Conjunto %s tem peça de todo tipo" % tema)
		verificar_igual(ConjuntosDePecas.completo(pecas), tema, "Conjunto %s completo" % tema)
		verificar(ConjuntosDePecas.faltam(tema, pecas).is_empty(), "Conjunto %s: não falta nada" % tema)
		var com := AtributosDoSkate.somar_pecas(pecas)
		var sem := {}
		for tipo: String in pecas:
			var c := BancoDeDados.componente(StringName(pecas[tipo]))
			for chave: String in c.atributos:
				sem[chave] = float(sem.get(chave, 0.0)) + float(c.atributos[chave])
		var bonus: Dictionary = ConjuntosDePecas.CONJUNTOS[tema]["bonus"]
		for chave: String in bonus:
			verificar_proximo(float(com[chave]) - float(sem.get(chave, 0.0)), float(bonus[chave]), 0.0001, "Bônus do conjunto %s" % tema)
			verificar(float(bonus[chave]) <= (3.0 if chave == "vida_maxima" else 0.03), "Bônus do conjunto %s até 3%%" % tema)
		pecas["lixa"] = "lixa_preta"
		verificar_igual(ConjuntosDePecas.completo(pecas), "", "Sem a lixa o conjunto %s não fecha" % tema)
		verificar_igual(ConjuntosDePecas.faltam(tema, pecas).size(), 1, "Conjunto %s: diz que falta a lixa" % tema)


func teste_salvamento_antigo_recebe_a_lixa() -> void:
	_zerar()
	var antigo := Salvamento.dados.duplicate(true)
	antigo["pecas"].erase("lixa_preta")
	antigo["equipados"].erase("lixa")
	for chave in ["quedas_de_chefe", "pecas_a_mostrar", "fases_amanhecidas"]:
		antigo.erase(chave)
	antigo["pecas"].append("deck_caveira")
	antigo["equipados"]["deck"] = "deck_caveira"
	Salvamento.migrar(antigo)
	Salvamento._mesclar(Salvamento.dados, antigo)
	Salvamento._normalizar()
	verificar(Salvamento.possui_peca("lixa_preta"), "Save antigo ganha a lixa preta")
	verificar_igual(Salvamento.peca_equipada("lixa"), "lixa_preta", "Save antigo sai com lixa no shape")
	verificar_igual(Salvamento.peca_equipada("deck"), "deck_caveira", "Save antigo guarda o shape")
	verificar(Salvamento.dados["pecas_a_mostrar"] is Array, "Save antigo ganha a fila de peças")
	_zerar()


## Vencer as 6 fases numa corrida só, e o Marco Zero no Deadline: contados de verdade pela corrida.
func teste_corrida_conta_os_desafios() -> void:
	_zerar()
	var antes := Corrida.dificuldade_id
	Corrida.nova_corrida("bode")
	Corrida.dificuldade_id = "deadline"
	for i in BancoDeDados.total_de_fases():
		verificar(not Salvamento.possui_peca("deck_asfalto") and not Salvamento.possui_peca("deck_prazo"), "Antes da fase %d ainda não" % (i + 1))
		Corrida.indice_fase = i
		for vez in 2:  # a mesma fase de novo não conta outra vez
			if i < BancoDeDados.total_de_fases() - 1 or vez == 0:
				Corrida.registrar_fase_concluida({"id_fase": String(BancoDeDados.fase(i).id), "estrelas": 1, "pontos_da_fase": 10})
	verificar(Salvamento.possui_peca("deck_asfalto"), "As 6 numa corrida só liberam o Asfalto Vivo")
	verificar(Salvamento.possui_peca("deck_prazo"), "Marco Zero no Deadline libera O Prazo")
	_zerar()
	Corrida.nova_corrida("bode")
	Corrida.dificuldade_id = "quebrada"
	Corrida.registrar_fase_concluida({"id_fase": "marco_zero", "estrelas": 1, "pontos_da_fase": 10})
	verificar(not Salvamento.possui_peca("deck_prazo"), "Marco Zero na Quebrada não libera O Prazo")
	Corrida.dificuldade_id = antes
	_zerar()


# --- Trucks e rodas da 6.3 -----------------------------------------------------------------------------------------
const NOVOS_TRUCKS := ["trucks_cabide", "trucks_dobradica", "trucks_garfo_e_faca", "trucks_guidao", "trucks_torneira", "trucks_mola", "trucks_mandibula", "trucks_trilho", "trucks_maos", "trucks_algema"]
const NOVAS_RODAS := ["rodas_rolha", "rodas_carrinho", "rodas_pizza", "rodas_moeda", "rodas_queijo", "rodas_globo", "rodas_helice", "rodas_planeta", "rodas_efervescente", "rodas_olho"]


func teste_dez_trucks_e_dez_rodas_novos() -> void:
	for lista: Array in [NOVOS_TRUCKS, NOVAS_RODAS]:
		var por_raridade := [0, 0, 0, 0, 0]
		for id: String in lista:
			var c := BancoDeDados.componente(StringName(id))
			verificar(c != null, "%s existe" % id)
			if c:
				por_raridade[c.raridade] += 1
		verificar_igual(str(por_raridade), str([2, 3, 2, 2, 1]), "Raridades de %s" % lista[0])
	# Cada desenho é um só: nenhuma peça de fábrica disfarçada.
	for tipo: String in ["trucks", "rodas"]:
		var formatos := {}
		for c: DadosDoComponente in BancoDeDados.componentes_do_tipo(tipo):
			verificar(not formatos.has(c.formato), "%s tem o desenho de %s" % [c.nome, formatos.get(c.formato, "")])
			formatos[c.formato] = c.nome


## Vértices de um nó de malha, no espaço do skate.
func _pontos(skate: Node3D, no: MeshInstance3D) -> PackedVector3Array:
	var t := PecasDoSkate._transformacao_relativa(skate, no)
	var lista := PackedVector3Array()
	for v: Vector3 in no.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		lista.append(t * v)
	return lista


## Truck e roda ficam entre o chão e a barriga do shape, em todos os shapes, parados e no auge da manobra.
func teste_nada_atravessa_o_shape() -> void:
	var formatos := {}
	for c: DadosDoComponente in _shapes():
		formatos[c.formato] = String(c.id)
	for formato: String in formatos:
		var barriga := FormasDeShape.TOPO - float(FormasDeShape.forma(formato)["grossura"])
		for tipo: String in ["trucks", "rodas"]:
			for c: DadosDoComponente in BancoDeDados.componentes_do_tipo(tipo):
				var skate := ConstrutorDeSkate.construir({"deck": formatos[formato], tipo: String(c.id)})
				var baixo := INF
				var alto := -INF
				var nos: Array = [skate.get_node({"trucks": "Trucks", "rodas": "Rodas"}[tipo])]
				var vivas := skate.get_node_or_null("PecasVivas") as PecasVivas
				if vivas:
					nos.append_array(vivas.get_children())
				for passo in (6 if vivas else 1):
					if vivas:
						vivas._tempo = passo * 0.37
						vivas.atividade = 1.0 if passo > 1 else 0.0
						vivas.combo = passo * 3
						vivas.pulso = 1.0 if passo == 4 else 0.0
						vivas._mexer(0.05)
					for no: MeshInstance3D in nos if passo == 0 else nos.slice(1):
						if not no.visible:
							continue
						for v in _pontos(skate, no):
							baixo = minf(baixo, v.y)
							alto = maxf(alto, v.y)
				verificar(alto <= barriga + 0.002, "%s atravessa o shape %s (%.3f > %.3f)" % [c.nome, formato, alto, barriga])
				verificar(baixo >= -0.003, "%s entra no chão com o shape %s (%.3f)" % [c.nome, formato, baixo])
				skate.free()


func teste_a_corrente_arrebenta_no_dez() -> void:
	var skate := ConstrutorDeSkate.construir({"trucks": "trucks_algema"})
	var vivas := skate.get_node("PecasVivas") as PecasVivas
	for combo: int in [0, 9, 10, 30]:
		vivas.combo = combo
		vivas._mexer(0.1)
		var inteira := (vivas.get_child(0) as Node3D).visible
		verificar_igual(inteira, combo < 10, "Corrente inteira no combo %d" % combo)
		verificar_igual((vivas.get_child(1) as Node3D).visible, combo >= 10, "Pontas soltas no combo %d" % combo)
	skate.free()


func teste_o_olho_vira_para_o_zumbi() -> void:
	var skate := ConstrutorDeSkate.construir({"rodas": "rodas_olho"})
	Engine.get_main_loop().root.get_node("Configuracoes").add_child(skate)
	var vivas := skate.get_node("PecasVivas") as PecasVivas
	for alvo: Vector3 in [Vector3(4, 1, 0), Vector3(-3, 1, 5), Vector3(0, 1, -6)]:
		vivas.olhar_para = alvo
		for i in 30:
			vivas._mexer(0.1)
		for olho: Node3D in vivas.get_children():
			var mira := (alvo - olho.global_position).normalized()
			verificar(olho.global_basis.z.normalized().dot(mira) > 0.99, "Olho mira em %s" % alvo)
	skate.free()


func teste_a_mais_rara_manda_no_rastro() -> void:
	var lista := RastroDoShape.por_ordem({"deck": "deck_jornal", "trucks": "trucks_algema", "rodas": "rodas_planeta", "lixa": "lixa_brasa"})
	verificar_igual(lista.map(func(c: DadosDoComponente) -> String: return String(c.id)), ["trucks_algema", "rodas_planeta", "lixa_brasa", "deck_jornal"], "Da mais rara para a mais comum")
	verificar(RastroDoShape.por_ordem({"deck": "deck_basico", "trucks": "trucks_cabide", "rodas": "rodas_rolha", "lixa": "lixa_preta"}).is_empty(), "Comum não solta nada na partida")
	var pivo := Node3D.new()
	Engine.get_main_loop().root.get_node("Configuracoes").add_child(pivo)
	var forcas: Array[float] = []
	for id: String in ["rodas_moeda", "rodas_globo", "rodas_planeta", "rodas_olho"]:
		var r := RastroDoShape.criar(pivo, null, {"rodas": id})
		verificar_igual(r._emissor != null, id != "rodas_moeda", "%s: só de épica para cima tem partícula" % id)
		verificar_igual(r.marca != "", id in ["rodas_planeta", "rodas_olho"], "%s: marca no pouso só de lendária para cima" % id)
		forcas.append(r.forca_e_largura().x)
		r.combo = 12
		if id == "rodas_olho":
			verificar(r.forca_e_largura().x > forcas[-1] + 0.2 and r.forca_e_largura().y > 1.2, "Maldito cresce com o combo")
		else:
			verificar_proximo(r.forca_e_largura().x, forcas[-1], 0.001, "%s não muda com o combo" % id)
		r.free()
	verificar(forcas[0] < forcas[1] and forcas[1] < forcas[2], "Raro < épico < lendário")
	var muitas := RastroDoShape.criar(pivo, null, {"deck": "deck_lava", "trucks": "trucks_maos", "rodas": "rodas_planeta", "lixa": "lixa_tapete"})
	verificar_igual(muitas._toques.size(), 2, "As outras peças só dão um toque")
	for t in muitas._toques:
		verificar(t.amount <= 3, "Toque é pouco (%d)" % t.amount)
	pivo.free()


func teste_desafios_da_6_3() -> void:
	var desafios := {"trucks_trilho": ["grind_numa_corrida", 300], "trucks_maos": ["elites", 100], "trucks_algema": ["chefe_sem_cair_no_deadline", 1],
		"rodas_planeta": ["ar_num_combo", 8], "rodas_efervescente": ["bonus_diferentes", 5], "rodas_olho": ["desvios_numa_fase", 10]}
	for id: String in desafios:
		_zerar()
		verificar_igual(SistemaDeComponentes.pode_comprar(id), SistemaDeComponentes.Resultado.SO_POR_CONQUISTA, "%s não se compra" % id)
		verificar(SistemaDeComponentes.como_conseguir(BancoDeDados.componente(StringName(id))) != "", "%s tem dica" % id)
		Salvamento.registrar_maximo(desafios[id][0], int(desafios[id][1]) - 1)
		verificar(not Salvamento.possui_peca(id), "%s: um a menos não libera" % id)
		Salvamento.registrar_maximo(desafios[id][0], desafios[id][1])
		verificar(Salvamento.possui_peca(id), "%s: desafio cumprido libera" % id)
	# A mesma pista bônus não conta duas vezes.
	_zerar()
	for i in 5:
		Salvamento.registrar_bonus_vencido("show_de_manobras")
	verificar_igual(Salvamento.estatistica("bonus_diferentes"), 1, "Pista bônus repetida conta uma vez")
	# Quem venceu as pistas antes da 6.3 tem as fitas delas: vale.
	_zerar()
	for m in CaminhoDasFitas.todas():
		if m.forma.begins_with("bonus:"):
			Salvamento.dados["fitas"].append(CaminhoDasFitas.alvo(m))
	Salvamento._normalizar()
	Salvamento.verificar_conquistas("", true)
	verificar(Salvamento.possui_peca("rodas_efervescente"), "Pistas vencidas antes da 6.3 contam")
	_zerar()
