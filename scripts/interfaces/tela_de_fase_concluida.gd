class_name TelaDeFaseConcluida
extends Control
## Tela de fase concluída, no estilo muro pichado: carimbo "FASE CONCLUÍDA!", nome da fase em
## pixo, estrelas que estouram uma a uma, metas, bônus (pontos e latinhas), blocos com os
## números da corrida, a próxima fase e os botões "Próxima fase" / "Salvar e sair".

var _conteudo: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	visible = false
	add_child(TemaDaInterface.fundo_pixo(0.93, 211))
	_conteudo = VBoxContainer.new()
	_conteudo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_conteudo.alignment = BoxContainer.ALIGNMENT_CENTER
	_conteudo.add_theme_constant_override("separation", 8)
	add_child(_conteudo)


func abrir(resultado: Dictionary) -> void:
	for filho in _conteudo.get_children():
		_conteudo.remove_child(filho)
		filho.queue_free()
	visible = true
	get_tree().paused = true
	if resultado.get("bonus", false):
		_abrir_bonus(resultado)
		return
	var carimbo := TemaDaInterface.selo("FASE CONCLUÍDA!", Constantes.COR_VERDE_SPRAY, 30)
	carimbo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	carimbo.rotation = deg_to_rad(-4.0)
	_conteudo.add_child(carimbo)
	var nome := TemaDaInterface.titulo_pixo(String(resultado["nome"]), 84, Constantes.COR_AMARELO)
	nome.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_conteudo.add_child(nome)
	_carimbar(nome, 0.05)

	# Estrelas.
	var estrelas := HBoxContainer.new()
	estrelas.alignment = BoxContainer.ALIGNMENT_CENTER
	estrelas.add_theme_constant_override("separation", 18)
	_conteudo.add_child(estrelas)
	var quantidade: int = resultado["estrelas"]
	for i in 3:
		var suporte := Control.new()
		suporte.custom_minimum_size = Vector2(120, 120)
		estrelas.add_child(suporte)
		var sombra := TemaDaInterface.icone("extra_estrela", 120, Constantes.COR_TINTA)
		sombra.position = Vector2(6, 8)
		suporte.add_child(sombra)
		var estrela := TemaDaInterface.icone("extra_estrela", 120, Constantes.COR_AMARELO if i < quantidade else Color(0.22, 0.22, 0.21))
		estrela.pivot_offset = Vector2(60, 60)
		estrela.rotation = deg_to_rad(-8.0 + i * 8.0)
		suporte.add_child(estrela)
		suporte.modulate.a = 0.0
		var tween := suporte.create_tween()
		tween.tween_interval(0.35 + i * 0.4)
		tween.tween_callback(_revelar_estrela.bind(suporte, estrela, i < quantidade))
	var metas := TemaDaInterface.rotulo_marcador(String(resultado["metas"]).to_lower(), 17, Constantes.COR_TEXTO, 4)
	metas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_conteudo.add_child(metas)
	if quantidade > int(resultado["estrelas_antes"]):
		var novo := TemaDaInterface.selo("NOVO RECORDE DE ESTRELAS!", Constantes.COR_AMARELO, 20)
		novo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		novo.rotation = deg_to_rad(3.0)
		_conteudo.add_child(novo)

	# Blocos de números.
	var grade := HBoxContainer.new()
	grade.alignment = BoxContainer.ALIGNMENT_CENTER
	grade.add_theme_constant_override("separation", 10)
	_conteudo.add_child(TemaDaInterface.espacador(6))
	_conteudo.add_child(grade)
	var blocos := [
		["hourglass", FuncoesAuxiliares.formatar_tempo(resultado["tempo"]), "TEMPO", Constantes.COR_CIANO],
		["skull", FuncoesAuxiliares.formatar_numero(resultado["abates"]), "ABATES", Constantes.COR_VERDE_SPRAY],
		["extra_corrente", "x%d" % resultado["melhor_combo"], "MAIOR COMBO", Constantes.COR_AMARELO],
		["award", str(resultado["nivel"]), "NÍVEL", Constantes.COR_ROXO_SPRAY.lightened(0.2)],
		["fire", FuncoesAuxiliares.formatar_numero(resultado["pontuacao"]), "PONTOS", Constantes.COR_ROSA],
	]
	for b in blocos:
		grade.add_child(TelaDeFaseConcluida.bloco_de_numero(b[0], b[1], b[2], b[3]))
	var bonus := HBoxContainer.new()
	bonus.alignment = BoxContainer.ALIGNMENT_CENTER
	bonus.add_theme_constant_override("separation", 12)
	_conteudo.add_child(bonus)
	bonus.add_child(TemaDaInterface.selo("BÔNUS +%s PONTOS" % FuncoesAuxiliares.formatar_numero(resultado["pontos_bonus"]), Constantes.COR_ROSA, 20))
	bonus.add_child(TemaDaInterface.selo("+%s LATINHAS" % FuncoesAuxiliares.formatar_numero(resultado["latinhas_bonus"]), Color(0.8, 0.84, 0.9), 20))
	# Resultado do sufoco (depois do chefe, até o amanhecer).
	if resultado.has("tempo_sufoco"):
		var amanheceu: bool = resultado.get("amanheceu", false)
		var saiu: bool = resultado.get("saiu", false)
		var aguentou := FuncoesAuxiliares.formatar_tempo(float(resultado["tempo_sufoco"]))
		var texto := "AMANHECEU! AGUENTOU O SUFOCO INTEIRO" if amanheceu else \
			("SAIU PELO PORTÃO COM TUDO, EM %s" if saiu else "O SUFOCO TE PEGOU EM %s") % aguentou
		var sufoco := HBoxContainer.new()
		sufoco.alignment = BoxContainer.ALIGNMENT_CENTER
		sufoco.add_theme_constant_override("separation", 12)
		_conteudo.add_child(sufoco)
		sufoco.add_child(TemaDaInterface.selo(texto, Constantes.COR_VERDE_ACIDO if amanheceu or saiu else Constantes.COR_VERMELHO, 19))
		sufoco.add_child(TemaDaInterface.selo("+%s LATINHAS · %d BAÚ(S)" % [
			FuncoesAuxiliares.formatar_numero(int(resultado.get("latinhas_sufoco", 0))), int(resultado.get("baus_sufoco", 0))],
			Constantes.COR_VERDE_SPRAY, 19))
		if int(resultado.get("latinhas_perdidas", 0)) > 0:
			sufoco.add_child(TemaDaInterface.selo("PERDEU %d NA QUEDA" % int(resultado["latinhas_perdidas"]), Constantes.COR_LARANJA, 19))

	if resultado.get("secreta", false):
		var secreta := TemaDaInterface.selo("SAÍDA SECRETA! UM CAMINHO NOVO APARECEU NO MAPA", Constantes.COR_VERDE_ACIDO, 21)
		secreta.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		secreta.rotation = deg_to_rad(-2.0)
		_conteudo.add_child(secreta)
		_carimbar(secreta, 1.6)
	_conteudo.add_child(TemaDaInterface.espacador(6))
	_botoes_do_fim(resultado)


## Pista bônus: carimbo de conseguiu/não deu, meta, prêmio e os mesmos botões.
func _abrir_bonus(resultado: Dictionary) -> void:
	var sucesso: bool = resultado.get("sucesso", false)
	var carimbo := TemaDaInterface.selo("BÔNUS CONCLUÍDO!" if sucesso else "NÃO FOI DESSA VEZ", Constantes.COR_CIANO if sucesso else Constantes.COR_LARANJA, 30)
	carimbo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	carimbo.rotation = deg_to_rad(-4.0)
	_conteudo.add_child(carimbo)
	var nome := TemaDaInterface.titulo_pixo(String(resultado["nome"]), 76, Constantes.COR_CIANO if sucesso else Constantes.COR_AMARELO)
	nome.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_conteudo.add_child(nome)
	_carimbar(nome, 0.05)
	var meta := ""
	match String(resultado.get("regra", "")):
		"grind":
			meta = "latinhas grindando: %d de %d" % [int(resultado["progresso"]), int(resultado["meta"])]
		"manobras":
			meta = "pontos no show: %s de %s" % [FuncoesAuxiliares.formatar_numero(int(resultado["progresso"])), FuncoesAuxiliares.formatar_numero(int(resultado["meta"]))]
		"revanche":
			meta = "chefe derrubado!" if sucesso else "o chefe continua de pé"
	var texto_meta := TemaDaInterface.rotulo_marcador(meta, 22, Constantes.COR_TEXTO, 5)
	texto_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_conteudo.add_child(texto_meta)
	var grade := HBoxContainer.new()
	grade.alignment = BoxContainer.ALIGNMENT_CENTER
	grade.add_theme_constant_override("separation", 10)
	_conteudo.add_child(TemaDaInterface.espacador(6))
	_conteudo.add_child(grade)
	grade.add_child(TelaDeFaseConcluida.bloco_de_numero("hourglass", FuncoesAuxiliares.formatar_tempo(resultado["tempo"]), "TEMPO", Constantes.COR_CIANO))
	grade.add_child(TelaDeFaseConcluida.bloco_de_numero("fire", FuncoesAuxiliares.formatar_numero(resultado["pontuacao"]), "PONTOS", Constantes.COR_ROSA))
	grade.add_child(TelaDeFaseConcluida.bloco_de_numero("award", str(resultado["nivel"]), "NÍVEL", Constantes.COR_ROXO_SPRAY.lightened(0.2)))
	if sucesso:
		var premio := TemaDaInterface.selo("+%s LATINHAS · +1 MELHORIA" % FuncoesAuxiliares.formatar_numero(int(resultado["latinhas_bonus"])), Constantes.COR_OURO, 22)
		premio.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_conteudo.add_child(premio)
		_carimbar(premio, 0.6)
	else:
		var dica := TemaDaInterface.rotulo_marcador("a pista bônus continua no mapa: dá para tentar de novo.", 18, Constantes.COR_TEXTO_SECUNDARIO, 4)
		dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_conteudo.add_child(dica)
	_conteudo.add_child(TemaDaInterface.espacador(10))
	_botoes_do_fim(resultado)


func _botoes_do_fim(resultado: Dictionary) -> void:
	var proxima_linha := HBoxContainer.new()
	proxima_linha.alignment = BoxContainer.ALIGNMENT_CENTER
	proxima_linha.add_theme_constant_override("separation", 10)
	_conteudo.add_child(proxima_linha)
	proxima_linha.add_child(TemaDaInterface.icone("arrow_right", 30, Constantes.COR_VERDE_ACIDO))
	proxima_linha.add_child(TemaDaInterface.rotulo_pixo(_nome_da_proxima(resultado), 26, Constantes.COR_VERDE_ACIDO, 6))
	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 20)
	_conteudo.add_child(botoes)
	var proxima := TemaDaInterface.botao_principal("VOLTAR AO MAPA", _proxima, 26)
	proxima.custom_minimum_size.x = 320
	proxima.rotation = deg_to_rad(-1.5)
	botoes.add_child(proxima)
	var menu := TemaDaInterface.botao("SALVAR E SAIR", _sair, 22)
	menu.custom_minimum_size.x = 280
	menu.rotation = deg_to_rad(1.2)
	botoes.add_child(menu)
	proxima.grab_focus.call_deferred()


## Bloco com ícone, número grande em pixo e legenda em marcador (usado também no game over).
static func bloco_de_numero(icone: String, valor: String, legenda: String, cor: Color) -> Control:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(190, 0)
	painel.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(Color(0.11, 0.11, 0.11, 0.95), Constantes.COR_TINTA, 3, 5, 0.05, 10))
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 0)
	painel.add_child(c)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	c.add_child(linha)
	linha.add_child(TemaDaInterface.icone(icone, 30, cor))
	linha.add_child(TemaDaInterface.rotulo_pixo(valor, 30, cor, 6))
	c.add_child(TemaDaInterface.rotulo_marcador(legenda, 13, Constantes.COR_TEXTO, 4))
	return painel


func _carimbar(no: Control, atraso: float) -> void:
	no.pivot_offset = no.get_combined_minimum_size() * 0.5
	no.scale = Vector2.ONE * 1.6
	no.modulate.a = 0.0
	var t := no.create_tween()
	t.tween_interval(atraso)
	t.tween_property(no, "modulate:a", 1.0, 0.08)
	t.parallel().tween_property(no, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _nome_da_proxima(resultado: Dictionary) -> String:
	if resultado.get("novo_ciclo", false):
		return "NOVO CICLO %d — TUDO MAIS DIFÍCIL (E MAIS LUCRATIVO)!" % (int(resultado["ciclo"]) + 2)
	if resultado.get("bonus", false):
		return "DE VOLTA PARA A ESTRADA"
	var proxima := BancoDeDados.fase(int(resultado["indice"]) + 1)
	return "PRÓXIMA PARADA: " + (proxima.nome.to_upper() if proxima else "?")


func _revelar_estrela(suporte: Control, estrela: Control, ganha: bool) -> void:
	suporte.modulate.a = 1.0
	estrela.scale = Vector2.ONE * 1.8
	estrela.create_tween().tween_property(estrela, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	if ganha:
		Audio.tocar("estrela", -2.0)


func _proxima() -> void:
	get_tree().paused = false
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	if fase:
		fase.seguir_para_proxima_fase()


func _sair() -> void:
	get_tree().paused = false
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	if fase:
		fase.sair_apos_concluir()
