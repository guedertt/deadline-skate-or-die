class_name HudCheio
extends RefCounted
## Enche o HUD com tudo ao mesmo tempo (chefe, minichefe, combo, Manobra da Vez, teclas, aviso de
## cada tipo, conquista, viatura, tutorial, 4 dígitos de latinhas) e mede o retângulo de cada peça.


static func encher(hud: HUD) -> void:
	var chefes := BancoDeDados.chefes()
	for eh_mini in [false, true]:
		for dados: DadosDoChefe in chefes:
			if dados.eh_mini == eh_mini and hud._barras_chefes.size() < (1 if not eh_mini else 2):
				var falso := Node.new()
				hud.add_child(falso)
				hud._ao_surgir_chefe(falso, dados)
				break
	Eventos.pontuacao_alterada.emit(1248500, 3.4)
	# Contadores com 4 dígitos e ganhos do tamanho que o jogo dá de uma vez.
	hud.latinhas.valor = 9851
	hud.abates.valor = 1229
	Eventos.latinhas_alterados.emit(9876)
	Eventos.abates_alterados.emit(1234)
	Eventos.xp_alterada.emit(80.0, 100.0, 24)
	Eventos.vida_alterada.emit(38.0, 140.0)
	var manobra: DadosDaManobra = null
	for m: DadosDaManobra in BancoDeDados.manobras():
		if manobra == null or m.sequencia.size() > manobra.sequencia.size():
			manobra = m
	Eventos.manobra_da_vez.emit(manobra, 30.0)
	Eventos.combo_atualizado.emit(14, 2.85, PackedStringArray(["Kickflip", "50-50 Grind", "Varial Heelflip"]), 148250)
	Eventos.manobra_executada.emit(BancoDeDados.manobra(&"kickflip"), 245.0, 1800, true)
	Eventos.sequencia_digitada.emit(PackedStringArray(["E", "D", "B", "F"]))
	Eventos.interacao_disponivel.emit("[E] abrir a caçamba")
	Eventos.tutorial_passo.emit(6, 8, "LIBERA TUDO", "Abater zumbis, grindar e mandar manobras libera NOVAS MANOBRAS e GOLPES (veja CONQUISTAS no menu). TAB mostra seus golpes.",
		PackedStringArray(["lista_de_golpes"]))
	hud.avisos.perigo_ocupado = false
	for tipo: int in [CentralDeAvisos.Tipo.PERIGO, CentralDeAvisos.Tipo.PREMIO]:
		hud.avisos.fila[tipo] = []
		hud.avisos.atual[tipo] = {}
	hud.avisos.receber(CentralDeAvisos.Tipo.PREMIO, "BÔNUS CONCLUÍDO! +250 LATINHAS")
	hud.avisos.receber(CentralDeAvisos.Tipo.PERIGO, "O FANTASMA DO METRÔ ESTÁ FURIOSO!")
	hud.avisos.receber(CentralDeAvisos.Tipo.MANOBRA, "NOVO GAP! ESCADARIA DA PRAÇA")
	hud.avisos.receber(CentralDeAvisos.Tipo.DICA, "Aterrissou no meio do Varial Heelflip Indy!")
	hud._mostrando_conquista = false
	hud._ao_obter_conquista(BancoDeDados.conquistas()[0])


## Retângulo na tela de cada peça visível do HUD.
static func retangulos(hud: HUD) -> Dictionary:
	var r := {}
	r["planeta"] = hud.planeta.get_global_rect()
	r["tempo"] = hud.tempo.get_global_rect()
	r["pontos"] = _conteudo(hud._topo.get_child(0))
	if hud._linha_meta.visible:
		r["meta"] = _conteudo(hud._linha_meta)
	r["chefes"] = _conteudo(hud._chefes_caixa)
	r["nivel"] = hud.nivel.get_global_rect()
	r["abates"] = _conteudo(hud.abates)
	r["latinhas"] = _conteudo(hud.latinhas)
	r["manobra da vez"] = hud.vez.get_global_rect()
	r["retrato"] = _conteudo(hud.retrato)
	r["rodape"] = _conteudo(hud.rodape)
	r["dica"] = hud._dica.get_global_rect()
	r["interacao"] = hud._interacao.get_global_rect()
	r["combo"] = _conteudo(hud.manobras._combo)
	r["nome da manobra"] = _conteudo(hud.manobras._manobra_caixa)
	r["teclas"] = hud.perto._teclas.get_global_rect()
	if hud.perto._adesivo:
		r["adesivo de manobra"] = hud.perto._adesivo.get_global_rect()
	for par: Array in [["perigo", hud.avisos.lugar_do_perigo], ["premio", hud.avisos.lugar_do_premio], ["conquista", hud._conquistas]]:
		if (par[1] as Control).get_child_count() > 0:
			r[par[0]] = ((par[1] as Control).get_child(0) as Control).get_global_rect()
	var tutorial := hud.find_children("*", "CartaoDoTutorial", true, false)[0] as CartaoDoTutorial
	r["tutorial"] = tutorial._cartao.get_global_rect()
	return r


## Área realmente ocupada: a união dos filhos com conteúdo (as caixas centralizadas são mais largas).
static func _conteudo(no: Control) -> Rect2:
	var total := Rect2()
	for f in no.find_children("*", "Control", true, false):
		var c := f as Control
		if not c.is_visible_in_tree() or c.modulate.a <= 0.0:
			continue
		var area := Rect2()
		if c is Label and (c as Label).text != "":
			var l := c as Label
			var fonte := l.get_theme_font("font")
			var largura := fonte.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
			area = l.get_global_rect()
			if largura < area.size.x:
				var sobra := area.size.x - largura
				area.position.x += sobra * (0.5 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else (1.0 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT else 0.0))
				area.size.x = largura
		elif c is PanelContainer or c is BarraSpray or c is TeclaDeSucata or c is TextureRect or c is SubViewportContainer:
			area = c.get_global_rect()
		if area.size.x > 0.0:
			total = area if total.size == Vector2.ZERO else total.merge(area)
	return total if total.size != Vector2.ZERO else no.get_global_rect()
