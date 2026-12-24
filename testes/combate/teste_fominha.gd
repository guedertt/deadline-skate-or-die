extends CasoDeTeste
## O Fominha (6.3): dá para acertar a batida de propósito em qualquer música, a passiva sobe e desce no ritmo, o corpo
## é o menor de todos com a maior cabeça, e criança não aparece machucada.


func _dele() -> Array:
	return BancoDeDados.manobras().filter(func(m: DadosDaManobra) -> bool:
		return not m.eh_continua() and not m.eh_maldita() and m.personagem in [&"", &"fominha"])


func teste_da_para_acertar_de_100_a_204() -> void:
	var manuseio := 1.0 + float(BancoDeDados.personagem(&"fominha").atributos["manuseio"])
	for bpm in range(100, 205, 4):
		var passo := 60.0 / bpm
		for m: DadosDaManobra in _dele():
			var duracao: float = m.duracao / manuseio
			var certas := 0
			for k in 60:  # o botão apertado em 60 momentos da batida
				var f := k / 60.0
				var fim := fposmod(f + PassivaDoPersonagem.ajustar(duracao, f, passo) / passo, 1.0)
				certas += 1 if minf(fim, 1.0 - fim) * passo <= PassivaDoPersonagem.JANELA else 0
			verificar(certas * passo / 60.0 >= 0.2 - passo / 60.0, "%s a %d bpm: sobra tempo para apertar (%.2f s)" % [m.id, bpm, certas * passo / 60.0])


func teste_ajuste_fica_em_oito_por_cento() -> void:
	for k in 40:
		for duracao: float in [0.2, 0.45, 0.9, 1.4]:
			var nova := PassivaDoPersonagem.ajustar(duracao, k / 40.0, 0.36)
			verificar(absf(nova / duracao - 1.0) <= PassivaDoPersonagem.AJUSTE_DA_DURACAO + 0.001, "Ajuste passou do limite (%.3f)" % (nova / duracao))


func teste_degraus() -> void:
	var p := PassivaDoPersonagem.new()
	p.id = &"no_ritmo"
	verificar_igual(p.mult_manobra(0), 1.0, "Sem degrau não muda nada")
	p.degraus = 5
	verificar(is_equal_approx(p.mult_manobra(0), 1.6), "Cinco degraus valem +60%%")
	p.id = &"teimosia"
	verificar_igual(p.duracao_no_ritmo(0.5), 0.5, "Só a duração dele muda")
	p.free()


func teste_e_crianca() -> void:
	var a := BancoDeDados.personagem(&"fominha").aparencia_completa()
	verificar(a["crianca"], "Marcado como criança")
	var rig := ModeloHumanoide.criar(a)
	raiz.add_child(rig)
	var rosto := RostoExpressivo.prender(rig)
	rosto.definir(RostoExpressivo.Expressao.MORTO)
	for n in 4:
		rosto.definir_estrago(n)
	verificar(RostoExpressivo._texturas.keys().any(func(c: String) -> bool: return c.begins_with("olho|tonto")), "Tonto no lugar dos olhos em X")
	verificar(rig.has_node("Esqueleto") or rig.esqueleto != null, "Tem esqueleto")
	EstrelinhasDeTonto.prender(rig)
	verificar_igual(rig.find_children("Estrelinhas", "", true, false).size(), 1, "Estrelinhas presas na cabeça")
	rig.free()


func teste_libera_por_conquista_ou_compra() -> void:
	var d := BancoDeDados.personagem(&"fominha")
	verificar_igual(d.preco, 1600, "Custa 1.600 latinhas")
	Salvamento.dados = Salvamento._dados_padrao()
	verificar(not Salvamento.personagem_liberado(&"fominha"), "Começa bloqueado")
	Salvamento.registrar_maximo("melhor_combo", 15)
	verificar(Salvamento.personagem_liberado(&"fominha"), "Combo de 15 libera")
	# Quem já tinha feito antes da 6.3 ganha ao abrir o jogo.
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["estatisticas"]["melhor_combo"] = 22
	Salvamento.verificar_conquistas("", true)
	verificar(Salvamento.personagem_liberado(&"fominha"), "Vale para quem já fez")
