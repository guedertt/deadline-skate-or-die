extends CasoDeTeste
## Teclas da v6.1: padrões, combinação do controle, troca de quem vinha da 6.0 e textos.

const ARQUIVO_DE_TESTE := "user://teste_de_teclas.cfg"


func _configuracoes_novas() -> Node:
	var c: Node = load("res://scripts/sistemas/gerenciador_de_configuracoes.gd").new()
	c._carregar_padroes()
	return c


func _botao(indice: int, apertado: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = indice as JoyButton
	e.pressed = apertado
	Configuracoes._input(e)
	for acao in InputMap.get_actions():
		if InputMap.event_is_action(e, acao):
			if apertado:
				Input.action_press(acao)
			else:
				Input.action_release(acao)


func teste_padroes_da_v6_1() -> void:
	var c := _configuracoes_novas()
	for par in [["derrapar", "Q", "RB"], ["alternar_skate", "R", "R3"], ["frear", "Ctrl", "LT"], ["interagir", "E", "LB"], ["manobra_maldita", "H", "LB + RB"]]:
		verificar_igual(c.texto_da_acao(par[0]), par[1], "Tecla de %s" % par[0])
		verificar_igual(c.texto_do_controle(par[0]), par[2], "Botão de %s" % par[0])
	verificar_igual(c.conflitos(), [], "Nenhuma tecla repetida em ações do mesmo momento")
	verificar(c.acoes_redefiniveis().has("derrapar"), "Derrapar é redefinível")
	for acao in c.acoes_redefiniveis():
		verificar(c.nome_da_acao(acao) != acao, "%s tem nome" % acao)
	c.free()


func teste_combinacao_do_controle() -> void:
	Configuracoes.usando_controle = false
	_botao(JOY_BUTTON_RIGHT_SHOULDER, true)
	verificar(Configuracoes.apertou_agora("derrapar"), "RB sozinho derrapa na hora")
	verificar(not Input.is_action_pressed("manobra_maldita"), "RB sozinho não é Maldita")
	_botao(JOY_BUTTON_LEFT_SHOULDER, true)
	verificar(not Input.is_action_pressed("manobra_maldita"), "RB e depois LB não vira Maldita")
	_botao(JOY_BUTTON_LEFT_SHOULDER, false)
	_botao(JOY_BUTTON_RIGHT_SHOULDER, false)
	_botao(JOY_BUTTON_LEFT_SHOULDER, true)
	_botao(JOY_BUTTON_RIGHT_SHOULDER, true)
	verificar(Configuracoes.apertou_agora("manobra_maldita"), "Segurar LB e apertar RB solta a Maldita")
	verificar(not Configuracoes.apertou_agora("derrapar"), "E não derrapa")
	_botao(JOY_BUTTON_RIGHT_SHOULDER, false)
	verificar(not Input.is_action_pressed("manobra_maldita"), "Soltou, acabou")
	_botao(JOY_BUTTON_LEFT_SHOULDER, false)
	verificar_igual(TeclaDeSucata.simbolo_da_acao("manobra_maldita", true)["texto"], "LB+RB", "O desenho mostra a combinação")
	verificar_igual(TeclaDeSucata.simbolo_da_acao("manobra_maldita", false)["texto"], "H", "No teclado continua H")
	Configuracoes.usando_controle = false


func _migrado(usuario: Dictionary) -> Node:
	var c := _configuracoes_novas()
	for acao in usuario:
		c._acoes_usuario[acao] = PackedStringArray(usuario[acao])
	c._migrar_teclas_da_v6()
	return c


func teste_troca_de_quem_vinha_da_v6() -> void:
	# O arquivo do dono: só o grind foi mexido (T).
	var c := _migrado({"manobra_grind": ["tecla:T", "joy_botao:3"]})
	verificar_igual(c.texto_da_acao("manobra_grind"), "T", "O grind escolhido fica")
	verificar_igual(c.texto_da_acao("derrapar"), "Q", "O resto recebe o novo")
	verificar_igual(c.texto_da_acao("alternar_skate"), "R", "Skate no R")
	verificar(c.recados_de_controles.is_empty() and c.conflitos().is_empty(), "Sem recado e sem conflito")
	c.free()
	# Gravado igual ao padrão antigo: passa para o novo.
	c = _migrado({"alternar_skate": ["tecla:Q", "joy_botao:8"], "manobra_maldita": ["tecla:H", "joy_botao:10"]})
	verificar_igual(c.texto_da_acao("alternar_skate"), "R", "Igual ao antigo passa para o novo")
	verificar_igual(c.texto_do_controle("manobra_maldita"), "LB + RB", "Maldita vira combinação")
	c.free()
	# Diferente: fica. E o RB não pode sobrar na Maldita.
	c = _migrado({"alternar_skate": ["tecla:C", "joy_botao:8"], "manobra_maldita": ["tecla:G", "joy_botao:10"]})
	verificar_igual(c.texto_da_acao("alternar_skate"), "C", "A escolha do jogador fica")
	verificar_igual(c.texto_da_acao("manobra_maldita"), "G", "Na Maldita também")
	verificar(c.conflitos().is_empty(), "RB só derrapa")
	c.free()
	# Colisão com Q e com R: a tecla do jogador fica, a ação nova vai para uma livre e ele é avisado.
	c = _migrado({"manobra_flip": ["tecla:Q", "joy_botao:2"], "interagir": ["tecla:R", "joy_botao:9"]})
	verificar_igual(c.texto_da_acao("manobra_flip"), "Q", "O flip dele continua no Q")
	verificar_igual(c.texto_da_acao("interagir"), "R", "Interagir continua no R")
	verificar(c.conflitos().is_empty(), "Ninguém fica com tecla repetida: %s" % str(c.conflitos()))
	verificar_igual(c.recados_de_controles.size(), 2, "Dois recados na tela de Controles")
	c.free()


func teste_conflito_escolhido_aparece() -> void:
	var c := _configuracoes_novas()
	c._acoes_usuario["mochila"] = PackedStringArray(["tecla:Q", "joy_botao:7"])
	verificar_igual(c.conflitos(), [["derrapar", "mochila", "Q"]], "Tecla repetida é apontada")
	c.free()


func teste_nenhum_texto_com_a_tecla_antiga() -> void:
	var frases: Array = Tutorial.PASSOS.map(func(p: Dictionary) -> String: return p["texto"]) + Array(MenuDePausa.DICAS)
	for m in BancoDeDados.melhorias():
		frases.append(m.descricao)
	for frase: String in frases:
		var baixa := frase.to_lower()
		verificar(not (baixa.contains("{frear}") and (baixa.contains("derrap") or baixa.contains("rola a pé"))), "Freio não derrapa mais: %s" % frase)
		verificar(not baixa.contains("ctrl"), "Ctrl escrito à mão: %s" % frase)
	for arquivo: String in ["res://documentacao/controles.md", "res://README.md"]:
		if FileAccess.file_exists(arquivo):
			for linha in FileAccess.get_file_as_string(arquivo).split("\n"):
				verificar(not (linha.contains("Ctrl") and (linha.to_lower().contains("derrapad") or linha.to_lower().contains("rolamento"))), "Texto antigo: %s" % linha)
				verificar(not (linha.contains("**Q**") and linha.to_lower().contains("skate") and linha.to_lower().contains("desc")), "Texto antigo: %s" % linha)
