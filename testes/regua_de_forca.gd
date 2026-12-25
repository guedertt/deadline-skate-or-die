class_name ReguaDeForca
extends RefCounted
## Régua do balanceamento: com o código real (atributos, dano, dificuldade e sorteio de cartas),
## calcula quantos golpes cada zumbi aguenta e quanto dura cada chefe, por fase e montagem.
## ferramentas/qa/tabela_de_forca.gd grava o resultado em documentacao/tabela_de_forca.md.

const MOMENTOS := ["começo", "meio", "fim"]
const MONTAGENS := ["fraca", "media", "boa"]
const SEMENTES := 9
## Fração dos zumbis que surgem e o jogador mediano derruba e coleta (medida com o RoboDaVitoria).
const APROVEITAMENTO := 0.5
## Teto de abates por segundo do jogador mediano no começo e com a montagem pronta.
const TETO_ABATES := Vector2(1.1, 2.6)
## O chefe se mexe e ataca: só esta parte dos golpes do combo acerta.
const ACERTO_NO_CHEFE := 0.66

## Surgimento médio de uma volta de ondas (aperta, pico com horda e respiro) em relação à taxa.
const RITMO_MEDIO := 1.05

const FACIL := &"shove_it"
const MEDIA := &"kickflip"

## O que cada escolha vale para quem monta pensando em dano (0 a 1).
const VALOR_DE_DANO := {
	"lixa_afiada": 1.0, "estilo_lendario": 0.7, "corrente_de_combos": 0.75, "pancada_brutal": 0.5, "olho_de_lince": 0.55,
	"impacto_amplo": 0.5, "pes_ligeiros": 0.55, "rodas_eletricas": 0.8, "giro_mortal": 0.6, "skate_flamejante": 0.7,
	"poder_clone_fantasma": 0.8, "poder_rojao": 0.75, "poder_latas_bomba": 0.75, "poder_cachorro_punk": 0.7,
	"poder_corrente": 0.75, "poder_boombox": 0.65, "poder_berro_do_bode": 0.55,
}


# --- Escolha das cartas -----------------------------------------------------------------------
static func valor(m: DadosDaMelhoria) -> float:
	if m.eh_evolucao():
		return 1.2
	return float(VALOR_DE_DANO.get(String(m.id), 0.45 if m.habilidade != "" else 0.15))


## fraca = qualquer uma; média = metade das vezes a melhor, metade qualquer uma; boa = a melhor.
static func escolher(opcoes: Array, politica: String, rng: RandomNumberGenerator) -> DadosDaMelhoria:
	var qualquer: DadosDaMelhoria = opcoes[rng.randi() % opcoes.size()]
	if politica == "fraca" or (politica == "media" and rng.randf() < 0.5):
		return qualquer
	var melhor: DadosDaMelhoria = opcoes[0]
	for m: DadosDaMelhoria in opcoes:
		if valor(m) > valor(melhor):
			melhor = m
	return melhor


## O que a pessoa leva na mochila: até três, do jeito que ela monta.
static func levar(politica: String, rng: RandomNumberGenerator) -> Dictionary:
	var itens := Corrida.itens_da_mochila()
	for i in range(itens.size() - 1, 0, -1):
		var k := rng.randi() % (i + 1)
		var troca := itens[i]
		itens[i] = itens[k]
		itens[k] = troca
	if politica != "fraca":
		itens.sort_custom(func(x: String, y: String) -> bool:
			return valor(BancoDeDados.melhoria(StringName(x))) * Corrida.nivel_na_mochila(x) > valor(BancoDeDados.melhoria(StringName(y))) * Corrida.nivel_na_mochila(y))
	return Corrida.melhorias_levando(itens.slice(0, Corrida.CABEM_NA_MOCHILA))


## Monta uma corrida com escolhas reais (SistemaDeMelhorias.gerar_opcoes): `cartas_por_fase` diz quantas em cada fase,
## e entre uma e outra só passa o que cabe na mochila.
static func montar(politica: String, cartas_por_fase: Array, semente: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var sistema := SistemaDeMelhorias.new()
	sistema._rng.seed = semente * 31 + 5
	Corrida.melhorias = {}
	for fase in cartas_por_fase.size():
		Corrida.indice_fase = fase
		if fase > 0:
			Corrida.melhorias = levar(politica, rng)
		for i in int(cartas_por_fase[fase]):
			var opcoes := sistema.gerar_opcoes(3)
			var carta := escolher(opcoes, politica, rng)
			if not String(carta.id).begins_with("_"):
				Corrida.adicionar_melhoria(carta.id)
	sistema.free()
	return Corrida.melhorias.duplicate()


# --- Nível do jogador ---------------------------------------------------------------------------
## Curva de nível de cada fase: [{"comeco", "meio", "fim", "depois", "tres_cartas"}], somando segundo a segundo o surgimento e
## a XP reais. Toda fase começa no nível 1. Inclui minichefe, chefe e 60% do Sufoco; tres_cartas = segundo da terceira.
static func niveis() -> Array:
	var saida: Array = []
	for indice in BancoDeDados.total_de_fases():
		var nivel := 1
		var xp := 0.0
		var fase: DadosDaFase = BancoDeDados.fase(indice)
		var d := SistemaDeDificuldade.new()
		d.configurar(fase)
		Corrida.indice_fase = indice
		var linha := {"comeco": nivel}
		var sufoco := int(GerenciadorDeFases.DURACAO_SUFOCO * 0.6)
		var total := int(fase.duracao) + 80 + sufoco
		for s in total:
			d.tempo = s
			d.nivel_jogador = nivel
			d.chefe_em_combate = s >= fase.duracao and s < fase.duracao + 80
			if s == int(fase.duracao) + 80:
				d.sufoco = true
			if d.sufoco:
				d.tempo_sufoco = s - fase.duracao - 80
			var teto := lerpf(TETO_ABATES.x, TETO_ABATES.y, clampf(nivel / 30.0, 0.0, 1.0))
			xp += minf(d.taxa_de_surgimento() * (1.0 if d.sufoco or d.chefe_em_combate else RITMO_MEDIO) * APROVEITAMENTO, teto) * _xp_media(fase, s, d.chance_elite()) * fase.mult_xp
			if s == int(fase.duracao * fase.fracao_minichefe) + 40:
				xp += BancoDeDados.chefe(StringName(fase.minichefes[0])).xp * fase.mult_xp
			if s == int(fase.duracao) + 79:
				xp += BancoDeDados.chefe(fase.chefe).xp * fase.mult_xp
			while xp >= SistemaDeNiveis.xp_necessaria(nivel):
				xp -= SistemaDeNiveis.xp_necessaria(nivel)
				nivel += 1
			if nivel >= 4 and not linha.has("tres_cartas"):
				linha["tres_cartas"] = s
			if s == int(fase.duracao * 0.5):
				linha["meio"] = nivel
			if s == int(fase.duracao):
				linha["fim"] = nivel
		linha["depois"] = nivel
		saida.append(linha)
		d.free()
	return saida


static func _xp_media(fase: DadosDaFase, tempo: float, elites: float) -> float:
	var peso := 0.0
	var soma := 0.0
	for id in fase.composicao:
		if tempo >= float(fase.tempo_liberacao.get(id, 0.0)):
			peso += float(fase.composicao[id])
			soma += float(fase.composicao[id]) * BancoDeDados.inimigo(StringName(id)).xp
	return soma / maxf(peso, 0.01) * (1.0 + 3.0 * elites)


## Cartas de cada fase até o `momento` da fase `ate`: níveis ganhos + baú do minichefe + baús do Sufoco.
static func cartas(curva: Array, ate: int, momento: int) -> Array:
	var saida: Array = []
	for i in ate + 1:
		var linha: Dictionary = curva[i]
		if i < ate:
			saida.append(int(linha["depois"]) - int(linha["comeco"]) + 1 + int(GerenciadorDeFases.DURACAO_SUFOCO * 0.6 / GerenciadorDeFases.INTERVALO_BAU_SUFOCO))
		else:
			var nivel := nivel_em(curva, i, momento)
			saida.append(nivel - int(linha["comeco"]) + (1 if momento == 2 else 0))
	return saida


static func nivel_em(curva: Array, fase: int, momento: int) -> int:
	return int(curva[fase][["comeco", "meio", "fim"][momento]])


# --- Contas de golpe ---------------------------------------------------------------------------
static func atributos(melhorias: Dictionary, nivel: int) -> AtributosDoJogador:
	var bode: DadosDoPersonagem = BancoDeDados.personagem(&"bode")
	return AtributosDoJogador.calcular(bode, {}, melhorias, false, {}, nivel)


## Dano de UMA manobra solta, sem crítico, no centro da onda.
static func dano_da_manobra(id: StringName, a: AtributosDoJogador) -> float:
	return CalculadoraDeDano.calcular_manobra(BancoDeDados.manobra(id), {}, a, false)["dano"]


static func vida_do_zumbi(dados: DadosDoInimigo, mult: float) -> float:
	return dados.vida_com(mult)


static func mult_vida(fase: DadosDaFase, momento: int) -> float:
	var d := SistemaDeDificuldade.new()
	d.configurar(fase)
	d.tempo = fase.duracao * [0.0, 0.5, 1.0][momento]
	var m := d.mult_vida()
	d.free()
	return m


static func golpes(vida: float, dano: float) -> int:
	return int(ceil(vida / maxf(dano, 0.01) - 0.0001))


# --- Chefe ------------------------------------------------------------------------------------
## Dano por segundo num alvo só: o combo do jogador mediano (Fácil → Média → Média → Difícil,
## com transições, crescimento do combo e crítico médio) mais o que os poderes somam sozinhos.
static func dps_no_chefe(a: AtributosDoJogador) -> float:
	var bal := BancoDeDados.balanceamento()
	var total := 0.0
	var mult := 1.0
	var anterior := 0
	for i in PartidaSimulada.COMBO.size():
		var m: DadosDaManobra = BancoDeDados.manobra(StringName(PartidaSimulada.COMBO[i]))
		if i > 0:
			mult = minf(mult + bal.crescimento_combo + a.crescimento_combo, bal.multiplicador_combo_maximo)
		var c := CalculadoraDeDano.calcular_manobra(m, {"multiplicador": mult, "classe_anterior": anterior}, a, false)
		var familia := 1.0
		match m.familia():
			DadosDaManobra.Familia.FLIP: familia = 2.4
			DadosDaManobra.Familia.GIRO: familia = 0.85
			DadosDaManobra.Familia.PEGADA: familia = 0.9
		total += float(c["dano"]) * familia * (1.0 + a.chance_critico * (a.mult_critico - 1.0))
		anterior = m.classe
	var ciclo := PartidaSimulada.INTERVALO * (PartidaSimulada.COMBO.size() - 1) + PartidaSimulada.RESPIRO
	var manobras_por_segundo := PartidaSimulada.COMBO.size() / ciclo
	return total / ciclo * ACERTO_NO_CHEFE * (1.0 + _repeticao_dos_poderes(a)) + _dps_dos_poderes(a, manobras_por_segundo)


## Poderes que repetem parte do dano da manobra.
static func _repeticao_dos_poderes(a: AtributosDoJogador) -> float:
	var soma := 0.0
	var n := a.nivel_habilidade("clone_fantasma")
	if n > 0:
		soma += 0.35 + 0.07 * n
	n = a.nivel_habilidade("impacto_eletrico")
	if n > 0:
		soma += (0.35 + 0.05 * n) * 0.3
	return soma


## Poderes com dano próprio, pelas mesmas fórmulas de HabilidadesEspeciais e SistemaDePoderes.
static func _dps_dos_poderes(a: AtributosDoJogador, manobras_por_segundo: float) -> float:
	var h := func(id: String) -> int: return a.nivel_habilidade(id)
	var dps := 0.0
	var n: int = h.call("skate_flamejante")
	if n > 0: dps += 3.0 + 3.0 * n
	n = h.call("rojao")
	if n > 0: dps += (12.0 + 7.0 * n) * 0.35
	n = h.call("latas_bomba")
	if n > 0: dps += (14.0 + 8.0 * n) / maxf(4.6 - 0.4 * n, 2.2)
	n = h.call("corrente")
	if n > 0: dps += (9.0 + 6.0 * n) / maxf(2.2 - 0.2 * n, 1.0) * 0.6
	n = h.call("cachorro_punk")
	if n > 0: dps += (10.0 + 6.0 * n) / (maxf(1.6 - 0.15 * n, 0.7) + 0.6)
	n = h.call("boombox")
	if n > 0: dps += (5.0 + 3.0 * n) / 0.9 * 0.3
	n = h.call("berro_do_bode")
	if n > 0: dps += (8.0 + 5.0 * n) / maxf(11.0 - n, 6.0)
	n = h.call("trilha_de_gasolina")
	if n > 0: dps += (6.0 + 3.0 * n) * 0.35
	n = h.call("giro_mortal")
	if n > 0: dps += (10.0 + 8.0 * n) * 0.4
	n = h.call("onda_de_choque")
	if n > 0: dps += (12.0 + 10.0 * n) * manobras_por_segundo * 0.4
	return dps * a.mult_dano


## O pior caso para o chefe: um jogador impecável, com a montagem boa, que só solta o que tem de mais forte.
## Segundos até derrubar, golpe a golpe, por jeito de jogar (o teto do chefe entra na conta).
const JEITOS_NO_LIMITE := {
	"Lendárias": ["bode_flip", "kickflip_triplo", "ghetto_bird", "apocalipse_900"],
	"Malditas": ["bode_flip", "kickflip_triplo", "ghetto_bird", "apocalipse_900", "laser_flip", "tre_flip", "hardflip", "varial_kickflip", "heelflip_duplo", "impossible", "skate_or_die", "chifrada_do_capeta"],
	"Corrimão": ["bode_flip", "corrimao", "kickflip_triplo", "corrimao"],
}


static func segundos_no_limite(vida: float, a: AtributosDoJogador, jeito: String, murcha := false) -> float:
	var bal := BancoDeDados.balanceamento()
	var teto := TetoDeDanoDoChefe.new(vida)
	var restante := vida
	var tempo := 0.0
	var mult := 1.0
	var anterior := 0
	var critico := 1.0 + a.chance_critico * (a.mult_critico - 1.0)
	var i := 0
	var fila: Array = JEITOS_NO_LIMITE[jeito]
	var poderes := _dps_dos_poderes(a, 0.7)
	while restante > 0.0 and tempo < 300.0:
		var qual: String = fila[i % fila.size()]
		var dano := 0.0
		var passo := 1.3  # sobe, faz a Lendária e pousa
		if qual == "corrimao":
			passo = bal.corrimao_tempo_de_carga * 0.8
			dano = bal.dano_por_classe[2] * mult * a.mult_dano * bal.corrimao_mult_explosao
		else:
			var m: DadosDaManobra = BancoDeDados.manobra(StringName(qual))
			mult = minf(mult + bal.crescimento_combo + a.crescimento_combo, bal.multiplicador_combo_maximo)
			dano = CalculadoraDeDano.calcular_manobra(m, {"multiplicador": mult, "classe_anterior": anterior}, a, false)["dano"]
			anterior = m.classe
			if not m.eh_maldita():
				match m.familia():
					DadosDaManobra.Familia.FLIP: dano *= 2.4
					DadosDaManobra.Familia.GIRO: dano *= 0.85
				# Um desvio perfeito a cada duas manobras.
				if i % 2 == 0:
					dano *= 1.0 + bal.derrapada_bonus_perfeito
			else:
				passo = 1.6
		tempo += passo
		teto.passar(passo)
		var entrou := teto.limitar(poderes * passo) + teto.limitar(dano * critico * (1.0 + _repeticao_dos_poderes(a)))
		# O Glubão murcho (só na segunda metade da vida) leva em dobro por uns 5 s a cada 25.
		restante -= entrou * (1.2 if murcha and restante < vida * 0.5 else 1.0)
		i += 1
		# A Maldita não repete no combo: depois dela o combo fecha e recomeça.
		if jeito == "Malditas" and i % fila.size() == 0:
			mult = 1.0
			anterior = 0
			tempo += 1.0
			teto.passar(1.0)
	return tempo


## {fase: {jeito: segundos}}: o menor tempo entre as sementes, com a montagem boa.
static func no_limite(dificuldade := "quebrada") -> Array:
	var antes := {"d": Corrida.dificuldade_id, "m": Corrida.melhorias, "f": Corrida.indice_fase, "p": Corrida.personagem_id, "c": Corrida.ciclo}
	Corrida.personagem_id = "bode"
	Corrida.ciclo = 0
	Corrida.dificuldade_id = dificuldade
	var curva := niveis()
	var saida: Array = []
	for indice in BancoDeDados.total_de_fases():
		var fase: DadosDaFase = BancoDeDados.fase(indice)
		var linha := {"chefe": BancoDeDados.chefe(fase.chefe).nome}
		for jeito: String in JEITOS_NO_LIMITE:
			var menor := INF
			for semente in SEMENTES:
				var a := atributos(montar("boa", cartas(curva, indice, 2), 100 + semente), nivel_em(curva, indice, 2))
				menor = minf(menor, segundos_no_limite(vida_do_chefe(fase), a, jeito, fase.chefe == &"glubao"))
			linha[jeito] = menor
		saida.append(linha)
	Corrida.melhorias = antes["m"]
	Corrida.indice_fase = antes["f"]
	Corrida.personagem_id = antes["p"]
	Corrida.ciclo = antes["c"]
	Corrida.dificuldade_id = antes["d"]
	return saida


# --- Tabela -------------------------------------------------------------------------------------
## Mediana entre as sementes de cada conta. {fase: {momento: {montagem: {...}}}}
static func calcular(dificuldade := "quebrada", sementes := SEMENTES) -> Dictionary:
	var antes := {"d": Corrida.dificuldade_id, "m": Corrida.melhorias, "f": Corrida.indice_fase, "p": Corrida.personagem_id, "c": Corrida.ciclo}
	Corrida.personagem_id = "bode"
	Corrida.ciclo = 0
	Corrida.dificuldade_id = dificuldade
	var curva := niveis()
	var saida := {"niveis": curva, "linhas": []}
	for indice in BancoDeDados.total_de_fases():
		var fase: DadosDaFase = BancoDeDados.fase(indice)
		for momento in 3:
			var mult := mult_vida(fase, momento)
			var linha := {"fase": fase.nome, "id": String(fase.id), "indice": indice, "momento": momento,
				"nivel": nivel_em(curva, indice, momento), "montagens": {}}
			for politica: String in MONTAGENS:
				var amostras := {"facil": {}, "media": {}, "chefe": [], "mini": [], "mult": []}
				for semente in sementes:
					var melhorias := montar(politica, cartas(curva, indice, momento), 100 + semente)
					var a := atributos(melhorias, linha["nivel"])
					(amostras["mult"] as Array).append(a.mult_dano)
					for id in fase.composicao:
						var vida := vida_do_zumbi(BancoDeDados.inimigo(StringName(id)), mult)
						for conta: String in ["facil", "media"]:
							var lista: Array = (amostras[conta] as Dictionary).get_or_add(id, [])
							lista.append(golpes(vida, dano_da_manobra(FACIL if conta == "facil" else MEDIA, a)))
					if momento == 1:
						(amostras["mini"] as Array).append(vida_do_minichefe(fase) / dps_no_chefe(a))
					if momento == 2:
						(amostras["chefe"] as Array).append(vida_do_chefe(fase) / dps_no_chefe(a))
				var resumo := {"facil": {}, "media": {}, "mult": mediana(amostras["mult"])}
				for conta: String in ["facil", "media"]:
					for id in amostras[conta]:
						resumo[conta][id] = mediana(amostras[conta][id])
				if momento == 1:
					resumo["vida_do_mini"] = vida_do_minichefe(fase)
					resumo["mini"] = mediana(amostras["mini"])
				if momento == 2:
					resumo["vida_do_chefe"] = vida_do_chefe(fase)
					resumo["chefe"] = mediana(amostras["chefe"])
				linha["montagens"][politica] = resumo
			(saida["linhas"] as Array).append(linha)
	Corrida.melhorias = antes["m"]
	Corrida.indice_fase = antes["f"]
	Corrida.personagem_id = antes["p"]
	Corrida.ciclo = antes["c"]
	Corrida.dificuldade_id = antes["d"]
	return saida


static func vida_do_chefe(fase: DadosDaFase) -> float:
	return BancoDeDados.chefe(fase.chefe).vida * fase.mult_vida * Corrida.dificuldade().mult_vida


static func vida_do_minichefe(fase: DadosDaFase) -> float:
	return BancoDeDados.chefe(StringName(fase.minichefes[0])).vida * fase.mult_vida * Corrida.dificuldade().mult_vida


static func mediana(lista: Array) -> float:
	if lista.is_empty():
		return 0.0
	var copia := lista.duplicate()
	copia.sort()
	return float(copia[copia.size() / 2])


static func em_markdown(t: Dictionary, titulo: String, limites: Array = []) -> String:
	var s := "## %s\n\n" % titulo
	s += "Nível do jogador mediano (começo / meio / chefe / depois do Sufoco):\n\n| Fase | Começo | Meio | Chefe | Depois | Três cartas em |\n|---|---|---|---|---|---|\n"
	for i in (t["niveis"] as Array).size():
		var n: Dictionary = t["niveis"][i]
		s += "| %d. %s | %d | %d | %d | %d | %d s |\n" % [i + 1, BancoDeDados.fase(i).nome, n["comeco"], n["meio"], n["fim"], n["depois"], n["tres_cartas"]]
	for conta: Array in [["facil", "Manobras fáceis (%s) para derrubar cada zumbi" % BancoDeDados.manobra(FACIL).nome], ["media", "Manobras médias (%s, no meio da onda)" % BancoDeDados.manobra(MEDIA).nome]]:
		s += "\n%s, por montagem **fraca · média · boa**:\n\n| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |\n|---|---|---|---|---|---|---|---|---|\n" % conta[1]
		for linha: Dictionary in t["linhas"]:
			var m: Dictionary = linha["montagens"]
			s += "| %d. %s | %s | %s |" % [linha["indice"] + 1, linha["fase"], MOMENTOS[linha["momento"]],
				FuncoesAuxiliares.numero_com_virgula(snappedf(m["media"]["mult"], 0.01))]
			for id: String in ["comum", "corredor", "explosivo", "cuspidor", "mutante", "tanque"]:
				if not (m["media"][conta[0]] as Dictionary).has(id):
					s += " — |"
				else:
					s += " %d · **%d** · %d |" % [m["fraca"][conta[0]][id], m["media"][conta[0]][id], m["boa"][conta[0]][id]]
			s += "\n"
	for quem: Array in [["mini", 1, "o minichefe"], ["chefe", 2, "o chefe da fase"]]:
		s += "\nSegundos para derrubar %s:\n\n| Quem | Vida | Fraca | Média | Boa |\n|---|---|---|---|---|\n" % quem[2]
		for linha: Dictionary in t["linhas"]:
			if linha["momento"] == quem[1]:
				var fase: DadosDaFase = BancoDeDados.fase(linha["indice"])
				var m: Dictionary = linha["montagens"]
				s += "| %s (%s) | %d | %d s | **%d s** | %d s |\n" % [BancoDeDados.chefe(StringName(fase.minichefes[0]) if quem[0] == "mini" else fase.chefe).nome, fase.nome,
					m["media"]["vida_do_" + quem[0]], m["fraca"][quem[0]], m["media"][quem[0]], m["boa"][quem[0]]]
	if not limites.is_empty():
		s += "\nO pior caso para o chefe: jogador impecável, montagem boa, só o que tem de mais forte (segundos, com a casca grossa de `TetoDeDanoDoChefe`):\n\n| Chefe | Só Lendárias | Lendárias e Malditas | Lendárias e corrimão turbinado |\n|---|---|---|---|\n"
		for linha: Dictionary in limites:
			s += "| %s | %d s | %d s | %d s |\n" % [linha["chefe"], linha["Lendárias"], linha["Malditas"], linha["Corrimão"]]
	return s
