class_name TelaDeFaseConcluida
extends Control
## Tela de fase concluída, no estilo muro pichado: carimbo "FASE CONCLUÍDA!", nome da fase em
## pixo, estrelas que estouram uma a uma, metas, papéis com os números da corrida, fitas com o
## que a fase rendeu, a próxima fase e os botões "Próxima fase" / "Salvar e sair".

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
	var nome := TemaDaInterface.titulo_pixo(String(resultado["nome"]), 70, Constantes.COR_AMARELO).caber_em(1120.0)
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
		suporte.custom_minimum_size = Vector2(100, 100)
		estrelas.add_child(suporte)
		var sombra := TemaDaInterface.icone("extra_estrela", 100, Constantes.COR_TINTA)
		sombra.position = Vector2(6, 8)
		suporte.add_child(sombra)
		var estrela := TemaDaInterface.icone("extra_estrela", 100, Constantes.COR_AMARELO if i < quantidade else Color(0.22, 0.22, 0.21))
		estrela.pivot_offset = Vector2(50, 50)
		estrela.rotation = deg_to_rad(-8.0 + i * 8.0)
		suporte.add_child(estrela)
		suporte.modulate.a = 0.0
		var tween := suporte.create_tween()
		tween.tween_interval(0.35 + i * 0.4)
		tween.tween_callback(_revelar_estrela.bind(suporte, estrela, i < quantidade))
	var metas := TemaDaInterface.rotulo_marcador(String(resultado["metas"]).to_lower(), 17, Constantes.COR_TEXTO, 4)
	_com_dificuldade(metas)
	if quantidade > int(resultado["estrelas_antes"]):
		# Ao lado das estrelas, para não ocupar mais uma linha.
		var novo := TemaDaInterface.fita("NOVO RECORDE!", 22, Constantes.COR_VERDE_ACIDO, Constantes.COR_PRETO, -0.14)
		novo.position = Vector2(112, 58)
		novo.rotation = deg_to_rad(7.0)
		estrelas.get_child(2).add_child(novo)

	_colar_numeros([
		["estat_tempo", "TEMPO", FuncoesAuxiliares.formatar_tempo(resultado["tempo"]), false],
		["estat_zumbis", "ABATES", FuncoesAuxiliares.formatar_numero(resultado["abates"]), false],
		["estat_multiplicador", "MAIOR COMBO", "×%d" % resultado["melhor_combo"], false],
		["estat_nivel", "NÍVEL", str(resultado["nivel"]), false],
		["estat_pontos", "PONTOS", FuncoesAuxiliares.formatar_numero(resultado["pontuacao"]), true],
	])
	var fitas := [["BÔNUS: +%s PONTOS E +%s LATINHAS" % [FuncoesAuxiliares.formatar_numero(resultado["pontos_bonus"]), FuncoesAuxiliares.formatar_numero(resultado["latinhas_bonus"])], Constantes.COR_PAPEL]]
	# Resultado do sufoco (depois do chefe, até o amanhecer).
	if resultado.has("tempo_sufoco"):
		var amanheceu: bool = resultado.get("amanheceu", false)
		var saiu: bool = resultado.get("saiu", false)
		var aguentou := FuncoesAuxiliares.formatar_tempo(float(resultado["tempo_sufoco"]))
		fitas.append(["AMANHECEU! AGUENTOU O SUFOCO INTEIRO" if amanheceu else ("SAIU PELO PORTÃO COM TUDO, EM %s" if saiu else "O SUFOCO TE PEGOU EM %s") % aguentou,
			Constantes.COR_VERDE_ACIDO if amanheceu or saiu else Constantes.COR_VERMELHO])
		var baus := int(resultado.get("baus_sufoco", 0))
		fitas.append(["SUFOCO: +%s LATINHAS%s" % [FuncoesAuxiliares.formatar_numero(int(resultado.get("latinhas_sufoco", 0))),
			"" if baus == 0 else (" E 1 BAÚ" if baus == 1 else " E %d BAÚS" % baus)], Constantes.COR_PAPEL])
		if int(resultado.get("latinhas_perdidas", 0)) > 0:
			fitas.append(["PERDEU %d NA QUEDA" % int(resultado["latinhas_perdidas"]), Constantes.COR_VERMELHO])
	if resultado.get("secreta", false):
		fitas.append(["SAÍDA SECRETA! UM CAMINHO NOVO APARECEU NO MAPA", Constantes.COR_VERDE_ACIDO])
	_colar_fitas(fitas)
	_conteudo.add_child(TemaDaInterface.espacador(6))
	_botoes_do_fim(resultado)


## Pista bônus: carimbo de conseguiu/não deu, meta, prêmio e os mesmos botões.
func _abrir_bonus(resultado: Dictionary) -> void:
	var sucesso: bool = resultado.get("sucesso", false)
	var carimbo := TemaDaInterface.selo("BÔNUS CONCLUÍDO!" if sucesso else "NÃO FOI DESSA VEZ", Constantes.COR_CIANO if sucesso else Constantes.COR_LARANJA, 30)
	carimbo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	carimbo.rotation = deg_to_rad(-4.0)
	_conteudo.add_child(carimbo)
	var nome := TemaDaInterface.titulo_pixo(String(resultado["nome"]), 76, Constantes.COR_CIANO if sucesso else Constantes.COR_AMARELO).caber_em(1120.0)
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
	_com_dificuldade(texto_meta)
	_colar_numeros([
		["estat_tempo", "TEMPO", FuncoesAuxiliares.formatar_tempo(resultado["tempo"]), false],
		["estat_pontos", "PONTOS", FuncoesAuxiliares.formatar_numero(resultado["pontuacao"]), true],
		["estat_nivel", "NÍVEL", str(resultado["nivel"]), false],
	])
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


## Linha com o objeto e o nome da dificuldade jogada, e o texto das metas ao lado.
func _com_dificuldade(texto: Label) -> void:
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 8)
	var d := Corrida.dificuldade()
	linha.add_child(TemaDaInterface.icone_de_dificuldade(String(d.id), 34))
	linha.add_child(TemaDaInterface.rotulo_pixo(d.nome.to_upper(), 22, d.cor, 6))
	linha.add_child(TemaDaInterface.espacador(1))
	linha.add_child(texto)
	_conteudo.add_child(linha)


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


## Fitas com o que a fase rendeu, em linhas centradas.
func _colar_fitas(lista: Array) -> void:
	var fitas := HFlowContainer.new()
	fitas.alignment = FlowContainer.ALIGNMENT_CENTER
	fitas.custom_minimum_size = Vector2(1080, 0)
	fitas.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fitas.add_theme_constant_override("h_separation", 16)
	fitas.add_theme_constant_override("v_separation", 9)
	_conteudo.add_child(fitas)
	for i in lista.size():
		var cor: Color = lista[i][1]
		fitas.add_child(TemaDaInterface.fita(lista[i][0], 19, cor, Constantes.COR_PAPEL if cor == Constantes.COR_VERMELHO else Constantes.COR_PRETO, -0.1))


## Linha de papéis com os números: [ícone, nome, valor, destaque].
func _colar_numeros(blocos: Array) -> void:
	var grade := HBoxContainer.new()
	grade.alignment = BoxContainer.ALIGNMENT_CENTER
	grade.add_theme_constant_override("separation", 16)
	_conteudo.add_child(TemaDaInterface.espacador(4))
	_conteudo.add_child(grade)
	for i in blocos.size():
		var b: Array = blocos[i]
		var cartao := CartaoDeNumero.criar(b[0], b[1], b[2], b[3], Vector2(214, 82), 34)
		cartao.set_deferred("rotation", deg_to_rad([-1.6, 1.2, -0.8, 1.8, -1.2][i]))
		grade.add_child(cartao)
	_conteudo.add_child(TemaDaInterface.espacador(4))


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
