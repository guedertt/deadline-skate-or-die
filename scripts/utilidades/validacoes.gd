class_name Validacoes
## Verificações de integridade dos dados do jogo (usadas pelos testes automatizados e, em
## modo de depuração, na inicialização). Cada função devolve uma lista de problemas em
## português; lista vazia = tudo certo.

const TOKENS_VALIDOS := ["C", "B", "E", "D", "F", "G", "R", "P", "M"]


static func validar_tudo() -> PackedStringArray:
	var problemas: PackedStringArray = []
	problemas.append_array(validar_manobras())
	problemas.append_array(validar_inimigos())
	problemas.append_array(validar_chefes())
	problemas.append_array(validar_fases())
	problemas.append_array(validar_componentes())
	problemas.append_array(validar_melhorias())
	problemas.append_array(validar_conquistas())
	return problemas


## Toda fita (manobra ou golpe) tem uma forma de conseguir, e só uma: a forma dita nela bate com o que existe no jogo.
static func validar_conquistas() -> PackedStringArray:
	var problemas: PackedStringArray = []
	if BancoDeDados.conquistas().is_empty():
		problemas.append("Nenhuma conquista carregada.")
		return problemas
	var de_lugar := {}
	for m in CaminhoDasFitas.todas():
		var alvo := CaminhoDasFitas.alvo(m)
		var que := m.forma.get_slice(":", 0)
		var onde := m.forma.get_slice(":", 1)
		var c := _conquista_que_libera(alvo.get_slice(":", 0), alvo.get_slice(":", 1))
		if (c != null) != (que == "conquista") or (c != null and String(c.id) != onde):
			problemas.append("%s: a forma é '%s' e a conquista é '%s'." % [alvo, m.forma, c.id if c else &""])
		var inicial: bool = m.get("desbloqueada_inicialmente") if m is DadosDaManobra else m.get("inicial")
		if inicial != (que == "inicial"):
			problemas.append("%s: inicial e forma não batem." % alvo)
		match que:
			"inicial", "conquista":
				pass
			"skatista":
				if m.get("personagem") == &"":
					problemas.append("%s: exclusiva sem dono." % alvo)
			"desafio":
				for id: String in m.desafio.get("com", []):
					var outro: Resource = BancoDeDados.manobra(StringName(id)) if m is DadosDaManobra else BancoDeDados.golpe(StringName(id))
					if outro == null or outro == m:
						problemas.append("%s: o desafio pede '%s'." % [alvo, id])
				if int(m.desafio.get("meta", 0)) <= 0 or not String(m.desafio.get("tipo", "")) in ["acertar", "mesmo_combo", "seguidas", "zumbis"]:
					problemas.append("%s: desafio sem meta ou de tipo desconhecido." % alvo)
			"fita", "bonus", "chefe":
				var existe: bool = {"fita": FitaEscondida.LUGARES.has(onde), "bonus": MapaDaCorrida.eh_bonus(onde), "chefe": BancoDeDados.chefe(StringName(onde)) != null}[que]
				if not existe or de_lugar.has(m.forma):
					problemas.append("%s: '%s' não existe ou já dá outra fita." % [alvo, m.forma])
				de_lugar[m.forma] = true
			_:
				problemas.append("%s: forma '%s' desconhecida." % [alvo, m.forma])
		if que != "inicial" and que != "skatista" and CaminhoDasFitas.como(m) == "":
			problemas.append("%s: não diz como se consegue." % alvo)
		if m.efeitos.is_empty() or m.efeito_texto == "" or DesenhosDeImpacto.linhas(m.desenho).is_empty() or not FitaDeRastro.JEITOS.has(m.rastro):
			problemas.append("%s: sem efeito próprio, desenho ou rastro." % alvo)
	return problemas


static func _conquista_que_libera(tipo: String, id) -> DadosDaConquista:
	var alvo := "%s:%s" % [tipo, id]
	for c in BancoDeDados.conquistas():
		if alvo in (c as DadosDaConquista).recompensas:
			return c
	return null


static func validar_manobras() -> PackedStringArray:
	var problemas: PackedStringArray = []
	var lista := BancoDeDados.manobras()
	if lista.size() < 20:
		problemas.append("Poucas manobras cadastradas (%d)." % lista.size())
	var sequencias := {}
	var classes := {}
	for m in lista:
		var manobra := m as DadosDaManobra
		if manobra.nome == "":
			problemas.append("Manobra %s sem nome." % manobra.id)
		if manobra.classe < 1 or manobra.classe > 6:
			problemas.append("Manobra %s com classe inválida (%d)." % [manobra.id, manobra.classe])
		classes[manobra.classe] = true
		if manobra.sequencia.is_empty():
			problemas.append("Manobra %s sem sequência de comandos." % manobra.id)
		for token in manobra.sequencia:
			if not token in TOKENS_VALIDOS:
				problemas.append("Manobra %s com comando desconhecido '%s'." % [manobra.id, token])
		var chave := "%d:%s" % [manobra.tipo, "".join(manobra.sequencia)]
		if sequencias.has(chave):
			problemas.append("Manobras %s e %s têm a mesma sequência." % [sequencias[chave], manobra.id])
		sequencias[chave] = manobra.id
		problemas.append_array(_validar_mista(manobra))
		if manobra.tempo_maximo <= 0.0 or manobra.janela_entrada <= 0.0:
			problemas.append("Manobra %s com tempos inválidos." % manobra.id)
	for classe in [1, 2, 3, 4, 5, 6]:
		if not classes.has(classe):
			problemas.append("Nenhuma manobra da classe %d." % classe)
	for c in BancoDeDados.combos_especiais():
		var combo := c as DadosDoComboEspecial
		for id in combo.sequencia:
			if BancoDeDados.manobra(StringName(id)) == null:
				problemas.append("Combo %s referencia manobra inexistente %s." % [combo.id, id])
	return problemas


## Manobras que misturam botões: Lendárias e Malditas, com o H sempre no fim e só nas Malditas.
static func _validar_mista(m: DadosDaManobra) -> PackedStringArray:
	var problemas: PackedStringArray = []
	var h := m.sequencia.find(Constantes.TOKEN_MALDITA)
	if m.eh_maldita() != (h >= 0) or (h >= 0 and h != m.sequencia.size() - 1):
		problemas.append("Manobra %s: o botão Maldita só vale no fim de uma classe 6." % m.id)
	if m.classe >= 5 and not m.eh_mista():
		problemas.append("Manobra %s de classe %d deveria misturar botões." % [m.id, m.classe])
	if m.eh_mista():
		for b in BancoDeDados.manobras():
			# Uma manobra simples que casasse no botão final antes da mista a tornaria impossível.
			if b != m and b.sequencia.size() >= m.sequencia.size() and b.botao_final() == m.botao_final() \
					and b.sequencia.slice(b.sequencia.size() - m.sequencia.size()) == m.sequencia:
				problemas.append("Manobra %s é engolida por %s." % [m.id, b.id])
	return problemas


static func validar_inimigos() -> PackedStringArray:
	var problemas: PackedStringArray = []
	var esperados := ["comum", "corredor", "tanque", "explosivo", "cuspidor", "mutante"]
	for id in esperados:
		var dados := BancoDeDados.inimigo(StringName(id))
		if dados == null:
			problemas.append("Inimigo obrigatório ausente: %s." % id)
			continue
		if dados.vida <= 0.0 or dados.velocidade <= 0.0:
			problemas.append("Inimigo %s com vida/velocidade inválida." % id)
	return problemas


static func validar_chefes() -> PackedStringArray:
	var problemas: PackedStringArray = []
	for c in BancoDeDados.chefes():
		var chefe := c as DadosDoChefe
		if chefe.formas.size() != (2 if chefe.eh_mini else 3):
			problemas.append("Chefe %s com %d formas." % [chefe.id, chefe.formas.size()])
		for ataque in chefe.golpes() + PackedStringArray([chefe.ataque_extra]):
			if not AtaquesDeChefes.NOMES.has(ataque):
				problemas.append("Chefe %s com ataque desconhecido '%s'." % [chefe.id, ataque])
		if BancoDeDados.inimigo(chefe.invocacao) == null:
			problemas.append("Chefe %s invoca inimigo inexistente %s." % [chefe.id, chefe.invocacao])
	return problemas


static func validar_fases() -> PackedStringArray:
	var problemas: PackedStringArray = []
	var fases := BancoDeDados.fases()
	if fases.size() != 6:
		problemas.append("Esperadas 6 fases, encontradas %d." % fases.size())
	for i in fases.size():
		var fase := fases[i] as DadosDaFase
		if fase.indice != i:
			problemas.append("Fase %s com índice %d fora de ordem (esperado %d)." % [fase.id, fase.indice, i])
		if not ResourceLoader.exists(fase.cena_pista):
			problemas.append("Fase %s: cena da pista não existe (%s)." % [fase.id, fase.cena_pista])
		var chefe := BancoDeDados.chefe(fase.chefe)
		if chefe == null or chefe.eh_mini:
			problemas.append("Fase %s: chefe final inválido (%s)." % [fase.id, fase.chefe])
		if fase.minichefes.is_empty():
			problemas.append("Fase %s sem minichefe." % fase.id)
		for mini in fase.minichefes:
			var dados_mini := BancoDeDados.chefe(StringName(mini))
			if dados_mini == null or not dados_mini.eh_mini:
				problemas.append("Fase %s: minichefe inválido %s." % [fase.id, mini])
		if fase.duracao < 60.0:
			problemas.append("Fase %s: duração curta demais (%.0f s)." % [fase.id, fase.duracao])
		if fase.fracao_minichefe <= 0.05 or fase.fracao_minichefe >= 0.95:
			problemas.append("Fase %s: minichefe fora da janela da noite (%.2f)." % [fase.id, fase.fracao_minichefe])
		var metas := fase.metas_de_pontos
		if metas.size() != 3 or metas[0] <= 0 or not (metas[0] < metas[1] and metas[1] < metas[2]):
			problemas.append("Fase %s: metas de pontos das estrelas inválidas." % fase.id)
		for tipo in fase.composicao:
			if BancoDeDados.inimigo(StringName(tipo)) == null:
				problemas.append("Fase %s: composição com inimigo inexistente %s." % [fase.id, tipo])
	return problemas


static func validar_componentes() -> PackedStringArray:
	var problemas: PackedStringArray = []
	for tipo in Constantes.ORDEM_TIPOS_COMPONENTE:
		var lista := BancoDeDados.componentes_do_tipo(tipo)
		if lista.size() < 2:
			problemas.append("Poucas peças do tipo %s." % tipo)
		var tem_inicial := false
		for c in lista:
			if (c as DadosDoComponente).inicial:
				tem_inicial = true
		if not tem_inicial:
			problemas.append("Nenhuma peça inicial do tipo %s." % tipo)
	for c in BancoDeDados.componentes():
		var comp := c as DadosDoComponente
		for chave in comp.atributos:
			if not Constantes.NOMES_ATRIBUTOS.has(chave):
				problemas.append("Peça %s com atributo desconhecido %s." % [comp.id, chave])
		problemas.append_array(_validar_raridade(comp))
	return problemas


## O que cada raridade precisa ter e se a peça tem jeito de ser conseguida.
static func _validar_raridade(comp: DadosDoComponente) -> PackedStringArray:
	var problemas: PackedStringArray = []
	var raridade := DadosDoComponente.Raridade
	if comp.tipo == "deck":
		if comp.raridade >= raridade.RARO and not RastroDoShape.RASTROS.has(comp.rastro):
			problemas.append("Shape %s é %s e não tem rastro." % [comp.id, comp.nome_da_raridade()])
		if comp.raridade >= raridade.EPICO and (not ShapeVivo.MODOS.has(comp.vida) or comp.efeito == ""):
			problemas.append("Shape %s é %s e precisa de estampa viva e efeito." % [comp.id, comp.nome_da_raridade()])
		if comp.raridade >= raridade.LENDARIO and not RastroDoShape.CORES_DAS_MARCAS.has(comp.marca):
			problemas.append("Shape %s é %s e não deixa marca no chão." % [comp.id, comp.nome_da_raridade()])
		if comp.formato not in ["popsicle", "neon"] and FormasDeShape.forma(comp.formato)["contornos"] == FormasDeShape.forma("popsicle")["contornos"]:
			problemas.append("Shape %s com forma desconhecida (%s)." % [comp.id, comp.formato])
	elif comp.tipo in ["trucks", "rodas", "lixa"] and comp.raridade >= raridade.RARO:
		if not RastroDoShape.RASTROS.has(comp.rastro):
			problemas.append("Peça %s é %s e não tem rastro." % [comp.id, comp.nome_da_raridade()])
		if comp.raridade >= raridade.LENDARIO and (comp.efeito == "" or not RastroDoShape.CORES_DAS_MARCAS.has(comp.marca)):
			problemas.append("Peça %s é %s e precisa de efeito e marca." % [comp.id, comp.nome_da_raridade()])
	if comp.efeito != "" and comp.raridade < raridade.EPICO:
		problemas.append("Peça %s tem efeito e não é épica." % comp.id)
	if comp.efeito != "" and not EfeitosDoShape.EFEITOS.has(comp.efeito):
		problemas.append("Peça %s com efeito desconhecido (%s)." % [comp.id, comp.efeito])
	if comp.conjunto != "" and not ConjuntosDePecas.CONJUNTOS.has(comp.conjunto):
		problemas.append("Peça %s num conjunto que não existe (%s)." % [comp.id, comp.conjunto])
	# Como se consegue: inicial, loja (com preço), conquista, chefe de fase que existe ou segredo de fase que existe.
	var por_conquista := SistemaDeComponentes.conquista_da_peca(String(comp.id)) != null
	if comp.eh_achado():
		var de := comp.obtencao.get_slice(":", 0)
		var qual := comp.obtencao.get_slice(":", 1)
		var existe := false
		for f: DadosDaFase in BancoDeDados.fases():
			existe = existe or (de == "chefe" and String(f.chefe) == qual) or (de == "segredo" and String(f.id) == qual)
		if not existe:
			problemas.append("Peça %s impossível de conseguir (%s)." % [comp.id, comp.obtencao])
		if comp.dica == "":
			problemas.append("Peça %s sem dica de como achar." % comp.id)
	elif not comp.inicial and not por_conquista and comp.preco <= 0:
		problemas.append("Peça %s impossível de conseguir (sem preço, conquista nem lugar)." % comp.id)
	return problemas


static func validar_melhorias() -> PackedStringArray:
	var problemas: PackedStringArray = []
	var categorias := {}
	for m in BancoDeDados.melhorias():
		var melhoria := m as DadosDaMelhoria
		categorias[melhoria.categoria] = true
		if melhoria.efeitos.is_empty() and melhoria.habilidade == "":
			problemas.append("Melhoria %s não faz nada (sem efeitos nem habilidade)." % melhoria.id)
		for chave in melhoria.efeitos:
			if not Constantes.NOMES_ATRIBUTOS.has(chave):
				problemas.append("Melhoria %s com atributo desconhecido %s." % [melhoria.id, chave])
	for categoria in 5:
		if not categorias.has(categoria):
			problemas.append("Nenhuma melhoria da categoria %s." % Constantes.NOMES_CATEGORIA_MELHORIA[categoria])
	for p in BancoDeDados.melhorias_permanentes():
		var perm := p as DadosDaMelhoriaPermanente
		if perm.tipo == DadosDaMelhoriaPermanente.Tipo.MANOBRA and BancoDeDados.manobra(perm.alvo_id) == null:
			problemas.append("Desbloqueio %s aponta para manobra inexistente." % perm.id)
		if perm.tipo == DadosDaMelhoriaPermanente.Tipo.PERSONAGEM and BancoDeDados.personagem(perm.alvo_id) == null:
			problemas.append("Desbloqueio %s aponta para personagem inexistente." % perm.id)
	return problemas
