extends CasoDeTeste
## Menu de fitas: contraste da lombada, tamanho do texto, ficha curta e números com vírgula.


static func _luminancia(c: Color) -> float:
	var l := c.srgb_to_linear()
	return 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b


static func _contraste(a: Color, b: Color) -> float:
	var x := _luminancia(a) + 0.05
	var y := _luminancia(b) + 0.05
	return maxf(x, y) / minf(x, y)


func teste_contraste_da_fita_em_todos_os_estados() -> void:
	var lista := ListaDeMovimentos.new()
	raiz.add_child(lista)
	for i in lista.fitas.size():
		var b := lista.fitas[i]
		for escolhida: bool in [false, true]:
			lista._pintar(i, escolhida)
			var tinta := (b.find_child("Nome", true, false) as Label).get_theme_color("font_color")
			var fundo := PrateleiraDeFitas.PLASTICO if lista.fichas[i].bloqueado else (PrateleiraDeFitas.ETIQUETA_ACESA if escolhida else PrateleiraDeFitas.ETIQUETA)
			verificar(_contraste(tinta, fundo) >= 4.5, "%s: contraste %.1f" % [lista.fichas[i].nome, _contraste(tinta, fundo)])
		# Nenhum estado do botão pode pintar por cima da fita (era o preto no preto do hover antigo).
		for estado: String in ["normal", "hover", "focus", "pressed", "hover_pressed"]:
			verificar(b.get_theme_stylebox(estado) is StyleBoxEmpty, "%s: estado %s pinta o fundo" % [lista.fichas[i].nome, estado])
	raiz.remove_child(lista)
	lista.free()


func teste_texto_da_fita_e_da_capa_cabe() -> void:
	var lista := ListaDeMovimentos.new()
	raiz.add_child(lista)
	for i in lista.fitas.size():
		var f := lista.fichas[i]
		var nome := lista.fitas[i].find_child("Nome", true, false) as Label
		var corpo := nome.get_theme_font_size("font_size")
		verificar(corpo >= 18, "%s: letra de %d px" % [f.nome, corpo])
		var teclas := f.tokens.size() * (30.0 if f.tokens.size() < 7 else 27.0) if f.acao == "" else 70.0
		# O nome de verdade também cabe, mesmo com a fita ainda bloqueada no save.
		var letra := ListaDeMovimentos.letra_da_lombada(f.nome.to_upper(), f.tokens.size())
		var largura := (letra[0] as Font).get_string_size(f.nome.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, letra[1]).x
		verificar(largura <= 334.0 - teclas, "%s não cabe na lombada (%d px)" % [f.nome, largura])
		lista._escrever_a_capa(f)
		verificar(f.linhas.size() <= 3 and lista._capa.get_child_count() <= 3, "%s: ficha com mais de três linhas" % f.nome)
		for l: Label in lista._capa.get_children():
			var tamanho := l.get_theme_font_size("font_size")
			verificar(tamanho >= 18, "%s: ficha com letra de %d" % [f.nome, tamanho])
			var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
			verificar(w <= ListaDeMovimentos.CAPA.size.x, "%s: a linha '%s' vaza da capa (%d px)" % [f.nome, l.text, w])
	raiz.remove_child(lista)
	lista.free()


func teste_setas_chegam_em_todas_as_fitas() -> void:
	var lista := ListaDeMovimentos.new()
	raiz.add_child(lista)
	var visitadas := {0: true}
	var fila := [0]
	while not fila.is_empty():
		var i: int = fila.pop_back()
		var b := lista.fitas[i]
		for caminho: NodePath in [b.focus_neighbor_top, b.focus_neighbor_bottom, b.focus_neighbor_left, b.focus_neighbor_right]:
			if caminho.is_empty():
				continue
			var j := lista.fitas.find(b.get_node(caminho) as Button)
			verificar(j >= 0, "Vizinho da fita %d não é uma fita" % i)
			if j >= 0 and not visitadas.has(j):
				visitadas[j] = true
				fila.append(j)
	verificar_igual(visitadas.size(), lista.fitas.size(), "As setas passam por todas as fitas")
	raiz.remove_child(lista)
	lista.free()


func teste_nenhum_numero_com_ponto_decimal() -> void:
	var ponto := RegEx.create_from_string("\\d\\.\\d{1,2}(?!\\d)")
	var textos: PackedStringArray = []
	for c: Array in ListaDeMovimentos.CATEGORIAS:
		for f in ListaDeMovimentos.fichas_da_categoria(c[0]):
			textos.append(f.nome)
			textos.append_array(f.linhas)
	for g: DadosDoGolpe in BancoDeDados.golpes():
		textos.append_array(FichaDeMovimento.do_golpe(g).linhas)
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		textos.append(m.descricao)
		textos.append(m.texto_dos_efeitos())
		if m.habilidade != "":
			for nivel in range(1, 9):
				textos.append(HabilidadesEspeciais.descrever(m.habilidade, nivel))
				textos.append(SistemaDePoderes.descrever(m.habilidade, nivel))
	for c: DadosDaConquista in BancoDeDados.conquistas():
		textos.append(c.descricao)
		textos.append(FichaDeMovimento.contagem(c))
	for m: DadosDaManobra in BancoDeDados.manobras():
		textos.append(m.descricao)
	for texto in textos:
		verificar(ponto.search(texto) == null, "Número com ponto: '%s'" % texto)
	verificar_igual(FuncoesAuxiliares.numero_com_virgula(2.5), "2,5", "Uma casa")
	verificar_igual(FuncoesAuxiliares.numero_com_virgula(3.0), "3,0", "Casa zero aparece")
	verificar_igual(FuncoesAuxiliares.numero_com_virgula(1.25, 2), "1,25", "Duas casas")


func teste_toda_contagem_diz_do_que() -> void:
	for c: DadosDaConquista in BancoDeDados.conquistas():
		if not c.recompensas_do_tipo("manobra").is_empty() or not c.recompensas_do_tipo("golpe").is_empty():
			verificar(not FichaDeMovimento.contagem(c).right(1).is_valid_int(), "%s: contagem sem unidade" % c.id)
