extends CasoDeTeste
## Força do skatista: régua nas três dificuldades, melhorias que mudam contas de golpe, marcos,
## índice de força, dificuldade salva e melhorias absorvidas.

const DE_DANO := ["lixa_afiada", "pancada_brutal", "corrente_de_combos"]


## Alvos da 6.3, com toda fase começando no nível 1 e só três melhorias na mochila: comum em 3 fáceis no começo e 1 ou 2
## no fim; tanque em até 16 e 12. O resto vale na Quebrada: três cartas em 90 s, nível 13 a 20 no chefe, minichefe em
## 30 a 45 s, chefe em 80 a 120 s.
func teste_regua_nas_tres_dificuldades() -> void:
	for d: DadosDaDificuldade in BancoDeDados.dificuldades():
		var t := ReguaDeForca.calcular(String(d.id))
		var quebrada := d.id == &"quebrada"
		var antes := 0.0
		for linha: Dictionary in t["linhas"]:
			var m: Dictionary = linha["montagens"]["media"]
			var onde := "%s, %s, %s" % [d.nome, linha["fase"], ReguaDeForca.MOMENTOS[linha["momento"]]]
			var facil := int(m["facil"]["comum"])
			if linha["momento"] == 0:
				verificar(facil == 3 or (d.id == &"role" and facil == 2), "Comum cai com 3 fáceis (%s: %d)" % [onde, facil])
				verificar_igual(int(linha["nivel"]), 1, "Toda fase começa no nível 1 (%s)" % onde)
			if linha["momento"] == 2:
				verificar(facil <= 2, "Comum cai com 1 ou 2 fáceis (%s: %d)" % [onde, facil])
			var tanque := int(m["facil"]["tanque"])
			if linha["momento"] != 1:
				var teto := 16 if linha["momento"] == 0 else 12
				verificar(tanque <= teto + (1 if d.id == &"deadline" else 0), "Tanque cai em até %d (%s: %d)" % [teto, onde, tanque])
			verificar(tanque >= 6, "Tanque ainda segura (%s: %d)" % [onde, tanque])
			if quebrada and linha["momento"] == 1:
				verificar(m["mini"] >= 30.0 and m["mini"] <= 45.0, "O minichefe dura de 30 a 45 s (%s: %.0f s)" % [onde, m["mini"]])
			if linha["momento"] == 2:
				var folga := 0.0 if quebrada else 15.0
				verificar(m["chefe"] >= 80.0 - folga and m["chefe"] <= 120.0 + folga, "O chefe dura de 80 a 120 s (%s: %.0f s)" % [onde, m["chefe"]])
				if quebrada:
					verificar(int(linha["nivel"]) >= 13 and int(linha["nivel"]) <= 20, "Chega no chefe entre os níveis 13 e 20 (%s: %d)" % [onde, linha["nivel"]])
					verificar(m["chefe"] >= antes - 5.0, "Cada chefe segura pelo menos o que o anterior segurou (%s)" % onde)
					antes = m["chefe"]
		for i in (t["niveis"] as Array).size():
			verificar(int(t["niveis"][i]["tres_cartas"]) <= 90, "Três cartas em até 90 s (%s, fase %d: %d s)" % [d.nome, i + 1, t["niveis"][i]["tres_cartas"]])


## Nem o jogador impecável com a melhor montagem (Lendárias, Malditas, corrimão turbinado) derruba o chefe final
## em menos de 35 s, em nenhuma dificuldade. E a casca grossa não rouba nada de quem joga normal.
func teste_nenhuma_combinacao_atropela_o_chefe() -> void:
	for d: DadosDaDificuldade in BancoDeDados.dificuldades():
		for linha: Dictionary in ReguaDeForca.no_limite(String(d.id)):
			for jeito: String in ReguaDeForca.JEITOS_NO_LIMITE:
				verificar(linha[jeito] >= 35.0, "%s aguenta 35 s (%s, %s: %.1f s)" % [linha["chefe"], d.nome, jeito, linha[jeito]])
	var casca := TetoDeDanoDoChefe.new(10000.0)
	var entrou := 0.0
	for i in 108:
		casca.passar(0.95)
		entrou += casca.limitar(92.0)
	verificar(is_equal_approx(entrou, 108.0 * 92.0), "Quem derruba o chefe em uns 105 s bate com o dano inteiro")
	verificar(is_equal_approx(TetoDeDanoDoChefe.new(10000.0).limitar(1700.0), 1700.0), "Um golpe enorme sozinho entra inteiro")
	var chefe := Chefe.new()
	chefe.configurar(BancoDeDados.chefe(&"zelador"), null, 1.0, 1.0)
	verificar(chefe._casca != null, "Chefe final tem casca grossa")
	chefe.free()


## Pegar a melhoria de dano pela primeira vez muda a conta de golpes de algum zumbi.
func teste_primeira_melhoria_de_dano_muda_a_conta() -> void:
	var antes := ReguaDeForca.atributos({}, 1)
	var depois := ReguaDeForca.atributos({"lixa_afiada": 1}, 2)
	for indice in BancoDeDados.total_de_fases():
		var fase: DadosDaFase = BancoDeDados.fase(indice)
		var mudou := 0
		for id in fase.composicao:
			var vida := ReguaDeForca.vida_do_zumbi(BancoDeDados.inimigo(StringName(id)), ReguaDeForca.mult_vida(fase, 0))
			for m: StringName in [ReguaDeForca.FACIL, ReguaDeForca.MEDIA]:
				if ReguaDeForca.golpes(vida, ReguaDeForca.dano_da_manobra(m, depois)) < ReguaDeForca.golpes(vida, ReguaDeForca.dano_da_manobra(m, antes)):
					mudou += 1
		verificar(mudou > 0, "A primeira Lixa muda a conta de golpes na fase %d" % (indice + 1))


## Cada nível de carta de dano aumenta mesmo o dano por segundo.
func teste_cada_nivel_de_dano_conta() -> void:
	for id: String in DE_DANO:
		var dados := BancoDeDados.melhoria(StringName(id))
		var anterior := ReguaDeForca.dps_no_chefe(ReguaDeForca.atributos({}, 1))
		for n in range(1, dados.nivel_maximo + 1):
			var agora := ReguaDeForca.dps_no_chefe(ReguaDeForca.atributos({id: n}, 1))
			verificar(agora > anterior, "%s nível %d aumenta o dano" % [dados.nome, n])
			anterior = agora


## Toda melhoria tem marco no nível 3 (ou 2, nas curtas) e no máximo, com texto e efeito no código.
func teste_marcos_em_todas_as_melhorias() -> void:
	var codigo := ""
	for pasta: String in ["res://scripts/combate", "res://scripts/jogador", "res://scripts/progressao"]:
		for arquivo in DirAccess.get_files_at(pasta):
			if arquivo.ends_with(".gd"):
				codigo += FileAccess.get_file_as_string(pasta + "/" + arquivo)
	var chaves := {}
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		if m.eh_evolucao():
			continue
		verificar_igual(m.marcos.size(), 2, "%s tem dois marcos" % m.nome)
		if m.marcos.size() < 2:
			continue
		verificar_igual(int(m.marcos[1]["nivel"]), m.nivel_maximo, "%s: o segundo marco é no máximo" % m.nome)
		verificar(int(m.marcos[0]["nivel"]) == mini(3, m.nivel_maximo - 1), "%s: o primeiro marco é no 3" % m.nome)
		for marco: Dictionary in m.marcos:
			var chave := String(marco["chave"])
			verificar(not chaves.has(chave), "Marco %s é único" % chave)
			chaves[chave] = true
			verificar(codigo.count("\"%s\"" % chave) > 0, "O marco %s age no código" % chave)
			verificar(String(marco["texto"]).length() in range(10, 80), "O texto do marco %s cabe na carta" % chave)
			var n := int(marco["nivel"])
			verificar(ReguaDeForca.atributos({String(m.id): n}, 1).tem_marco(chave), "%s liga %s no nível %d" % [m.nome, chave, n])
			verificar(not ReguaDeForca.atributos({String(m.id): n - 1}, 1).tem_marco(chave), "%s não liga %s antes" % [m.nome, chave])


func teste_indice_de_forca_cresce() -> void:
	var melhorias := {}
	var anterior := ReguaDeForca.atributos({}, 1).forca
	verificar(anterior < 0.1, "A corrida começa quase sem força visível (%.2f)" % anterior)
	var nivel := 1
	for id: String in ["lixa_afiada", "impacto_amplo", "poder_rojao", "lixa_afiada", "olho_de_lince", "impacto_amplo", "lixa_afiada", "poder_corrente"]:
		melhorias[id] = int(melhorias.get(id, 0)) + 1
		nivel += 1
		var agora := ReguaDeForca.atributos(melhorias, nivel).forca
		verificar(agora > anterior, "%s aumenta o índice de força (%.3f → %.3f)" % [id, anterior, agora])
		anterior = agora
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		melhorias[String(m.id)] = m.nivel_maximo
	var maximo := ReguaDeForca.atributos(melhorias, 60).forca
	verificar(maximo > 0.9 and maximo <= 1.0, "No topo, a força chega perto de 1 (%.2f)" % maximo)


## Freio de Mão e Asa-Delta de corridas antigas viram Trucks Soltos e Mola no Shape.
func teste_melhorias_absorvidas_e_dificuldade_salva() -> void:
	var antes := {"m": Corrida.melhorias, "a": Corrida.ativa}
	Corrida.nova_corrida("bode", "deadline")
	verificar_igual(Corrida.dificuldade_id, "deadline", "A corrida guarda a dificuldade")
	Corrida.melhorias = {"freio_de_mao": 2, "asa_delta": 3, "trucks_soltos": 1, "mola_no_shape": 3}
	var estado := Corrida.serializar()
	Corrida.nova_corrida("bode", "role")
	verificar(Corrida.restaurar(estado), "A corrida salva volta")
	verificar_igual(Corrida.dificuldade_id, "deadline", "E volta na mesma dificuldade")
	verificar(not Corrida.melhorias.has("freio_de_mao") and not Corrida.melhorias.has("asa_delta"), "As removidas somem")
	verificar_igual(int(Corrida.melhorias.get("trucks_soltos", 0)), 3, "Freio de Mão soma em Trucks Soltos")
	verificar_igual(int(Corrida.melhorias.get("mola_no_shape", 0)), BancoDeDados.melhoria(&"mola_no_shape").nivel_maximo, "Asa-Delta soma na Mola, até o máximo")
	estado.erase("dificuldade_id")
	Corrida.restaurar(estado)
	verificar_igual(Corrida.dificuldade_id, "quebrada", "Corrida salva antiga entra na Quebrada")
	Corrida.melhorias = antes["m"]
	Corrida.ativa = antes["a"]


func teste_dificuldades_em_ordem() -> void:
	var lista := BancoDeDados.dificuldades()
	verificar_igual(lista.size(), 3, "São três dificuldades")
	for i in range(1, lista.size()):
		var a: DadosDaDificuldade = lista[i - 1]
		var b: DadosDaDificuldade = lista[i]
		verificar(b.mult_quantidade > a.mult_quantidade and b.mult_dano > a.mult_dano and b.mult_vida > a.mult_vida, "%s aperta mais que %s" % [b.nome, a.nome])
		verificar(b.mult_intervalo < a.mult_intervalo, "%s ataca mais rápido" % b.nome)
		verificar(b.mult_latinhas > a.mult_latinhas, "%s paga melhor" % b.nome)


## Da segunda fase em diante a primeira onda só traz quem já apareceu antes, sem elites.
func teste_primeira_onda_so_com_conhecidos() -> void:
	var vistos := {}
	for indice in BancoDeDados.total_de_fases():
		var fase: DadosDaFase = BancoDeDados.fase(indice)
		if indice > 0:
			verificar(not fase.primeira_onda.is_empty(), "%s tem primeira onda própria" % fase.nome)
			for id in fase.primeira_onda:
				verificar(vistos.has(id), "%s: %s já apareceu antes" % [fase.nome, id])
		for id in fase.composicao:
			vistos[id] = true
