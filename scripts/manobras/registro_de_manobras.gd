class_name RegistroDeManobras
## Reconhecimento de manobras a partir do histórico de comandos e detecção de combos especiais.
##
## Como funciona: o jogador toca direções (↑ ↓ ← →) e finaliza com um botão (FLIP, GIRO ou
## GRIND). Procuramos a manobra mais longa cuja sequência bate com o FINAL do histórico,
## respeitando a janela de tempo entre comandos e o tempo máximo da sequência.
## Ex.: ↓ ← FLIP = Varial Kickflip; se só ← FLIP casar, sai um Kickflip.

const TOKENS_DIRECAO := ["C", "B", "E", "D"]


## Manobras liberadas para o jogador (as lendárias exigem desbloqueio na Oficina).
static func manobras_disponiveis() -> Array:
	var lista: Array = []
	for m in BancoDeDados.manobras():
		if Salvamento.manobra_desbloqueada(m):
			lista.append(m)
	return lista


## Contexto: {"no_chao": bool, "trilho": bool, "em_grind": bool, "transformavel": bool}
## "transformavel" = há uma manobra (ou ollie neutro) no ar: só assim valem as que misturam botões.
## Histórico: Array de {"token": String, "t": float} (direções e botões), do mais antigo ao mais recente.
static func reconhecer(historico: Array, botao: String, agora: float, contexto: Dictionary,
		disponiveis: Array = []) -> DadosDaManobra:
	if disponiveis.is_empty():
		disponiveis = manobras_disponiveis()
	var melhor: DadosDaManobra = null
	var melhor_tamanho := -1
	for m in disponiveis:
		var manobra := m as DadosDaManobra
		if manobra.botao_final() != botao or not _contexto_valido(manobra, contexto):
			continue
		var tamanho := manobra.sequencia.size() - 1
		if tamanho < melhor_tamanho:
			continue
		if not _sequencia_confere(historico, manobra, agora):
			continue
		if tamanho > melhor_tamanho or (melhor and manobra.classe > melhor.classe):
			melhor = manobra
			melhor_tamanho = tamanho
	return melhor


## Manobra mista (a de maior classe) que o jogador está no meio de digitar: o fim do histórico é o começo
## da sequência dela, já tem algum toque depois do primeiro botão e o último ainda está na janela. null = nenhuma.
static func em_andamento(historico: Array, agora: float, disponiveis: Array) -> DadosDaManobra:
	var melhor: DadosDaManobra = null
	if historico.is_empty():
		return null
	for m in disponiveis:
		var manobra := m as DadosDaManobra
		if (melhor and manobra.classe <= melhor.classe) or not manobra.eh_mista():
			continue
		for n in range(mini(manobra.sequencia.size() - 1, historico.size()), manobra.primeiro_botao() + 1, -1):
			if _fim_confere(historico, manobra.sequencia.slice(0, n), agora, manobra):
				melhor = manobra
				break
	return melhor


static func _contexto_valido(m: DadosDaManobra, contexto: Dictionary) -> bool:
	if m.eh_mista() and not bool(contexto.get("transformavel", false)):
		return false
	match m.tipo:
		DadosDaManobra.Tipo.GRIND:
			return bool(contexto.get("trilho", false)) and not bool(contexto.get("em_grind", false))
		DadosDaManobra.Tipo.SOLO:
			return bool(contexto.get("no_chao", false)) and not bool(contexto.get("trilho", false))
		DadosDaManobra.Tipo.OLLIE:
			return false
	return true


## Confere se a sequência da manobra (sem o botão final) bate com o final do histórico, dentro do tempo.
static func _sequencia_confere(historico: Array, m: DadosDaManobra, agora: float) -> bool:
	return _fim_confere(historico, m.sequencia.slice(0, m.sequencia.size() - 1), agora, m)


static func _fim_confere(historico: Array, tokens: PackedStringArray, agora: float, m: DadosDaManobra) -> bool:
	var necessarias := tokens.size()
	if necessarias == 0:
		return true
	if historico.size() < necessarias:
		return false
	var tempo_seguinte := agora
	var primeiro_tempo := agora
	for i in necessarias:
		var entrada: Dictionary = historico[historico.size() - 1 - i]
		var esperado: String = tokens[necessarias - 1 - i]
		if entrada["token"] != esperado:
			return false
		var t: float = entrada["t"]
		if tempo_seguinte - t > m.janela_entrada:
			return false
		tempo_seguinte = t
		primeiro_tempo = t
	return agora - primeiro_tempo <= m.tempo_maximo


## Verifica se a manobra recém-adicionada completou algum combo especial.
static func verificar_combo_especial(ids_do_combo: PackedStringArray, contagem: int) -> DadosDoComboEspecial:
	for c in BancoDeDados.combos_especiais():
		var combo := c as DadosDoComboEspecial
		if combo.sequencia.size() > 0:
			var n := combo.sequencia.size()
			if ids_do_combo.size() < n:
				continue
			var confere := true
			for i in n:
				if ids_do_combo[ids_do_combo.size() - n + i] != combo.sequencia[i]:
					confere = false
					break
			if confere and (combo.contagem_minima == 0 or contagem >= combo.contagem_minima):
				return combo
		elif combo.contagem_minima > 0 and contagem == combo.contagem_minima:
			return combo
	return null


## Manobras agrupadas por classe (para o guia de manobras da interface).
static func por_classe() -> Dictionary:
	var grupos := {}
	for m in BancoDeDados.manobras():
		if not grupos.has(m.classe):
			grupos[m.classe] = []
		grupos[m.classe].append(m)
	for classe in grupos:
		grupos[classe].sort_custom(func(a, b): return a.sequencia.size() < b.sequencia.size())
	return grupos


## Texto de comando legível para a interface (inclui o contexto de grind/manual).
static func texto_de_comando(m: DadosDaManobra) -> String:
	var texto := m.texto_da_sequencia()
	match m.tipo:
		DadosDaManobra.Tipo.GRIND:
			texto += "  (perto de corrimão/borda)"
		DadosDaManobra.Tipo.SOLO:
			texto += "  (no chão, longe de corrimão)"
		DadosDaManobra.Tipo.OLLIE:
			texto = "PULO (no skate)"
	return texto
