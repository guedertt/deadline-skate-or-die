extends CasoDeTeste
## Avisos por tipo (fila, prioridade, descarte), dica da queda, Manobra da Vez e estrago do retrato.


func _central() -> CentralDeAvisos:
	Configuracoes.avisos_na_tela = 0
	return CentralDeAvisos.new()


func teste_perigo_passa_na_frente_do_premio() -> void:
	var c := _central()
	c.receber(CentralDeAvisos.Tipo.PERIGO, "A")
	c.receber(CentralDeAvisos.Tipo.PREMIO, "P")
	c.receber(CentralDeAvisos.Tipo.PERIGO, "B")
	verificar_igual(c.atual[CentralDeAvisos.Tipo.PERIGO].get("texto"), "A", "Um perigo por vez")
	verificar((c.atual[CentralDeAvisos.Tipo.PREMIO] as Dictionary).is_empty(), "O prêmio espera o perigo")
	c.avancar(2.3)
	verificar_igual(c.atual[CentralDeAvisos.Tipo.PERIGO].get("texto"), "B", "O segundo perigo vem antes do prêmio")
	c.free()


func teste_aviso_velho_e_descartado_menos_os_fixos() -> void:
	var c := _central()
	c.receber(CentralDeAvisos.Tipo.PERIGO, "A")
	c.receber(CentralDeAvisos.Tipo.PERIGO, "B")
	c.receber(CentralDeAvisos.Tipo.PREMIO, "comum")
	c.receber(CentralDeAvisos.Tipo.PREMIO, "AMANHECEU", {"fixo": true})
	c.avancar(2.3)
	c.avancar(2.3)
	verificar_igual(c.atual[CentralDeAvisos.Tipo.PREMIO].get("texto"), "AMANHECEU", "Só o fixo sobrevive a mais de 3 s de fila")
	c.free()


func teste_so_importantes() -> void:
	var c := _central()
	Configuracoes.avisos_na_tela = 1
	for tipo: int in CentralDeAvisos.Tipo.values():
		var esperado := tipo in [CentralDeAvisos.Tipo.PERIGO, CentralDeAvisos.Tipo.PREMIO, CentralDeAvisos.Tipo.ERRO]
		verificar_igual(CentralDeAvisos.aparece(tipo), esperado, "Tipo %d em 'só importantes'" % tipo)
	Configuracoes.avisos_na_tela = 0
	c.free()


func teste_nao_sobrou_mensagem_antiga() -> void:
	verificar(not Eventos.has_signal("mensagem"), "O sinal antigo ainda existe")
	verificar_vazio(_procurar("res://scripts", "Eventos." + "mensagem"), "Chamadas antigas")


func _procurar(pasta: String, trecho: String) -> Array:
	var achados := []
	for sub in DirAccess.get_directories_at(pasta):
		achados.append_array(_procurar(pasta.path_join(sub), trecho))
	for arquivo in DirAccess.get_files_at(pasta):
		if arquivo.get_extension() == "gd" and trecho in FileAccess.get_file_as_string(pasta.path_join(arquivo)):
			achados.append(arquivo)
	return achados


func teste_motivo_da_queda_so_tres_vezes() -> void:
	Salvamento.dados = Salvamento._dados_padrao()
	var painel := PainelDeManobras.new()
	var dicas: Array = []
	var ouvir := func(tipo: int, texto: String, _d: Dictionary) -> void:
		if tipo == CentralDeAvisos.Tipo.DICA:
			dicas.append(texto)
	Eventos.aviso.connect(ouvir)
	for i in 5:
		painel._ao_falhar("Aterrissou no meio do Kickflip!" if i % 2 == 0 else "Aterrissou no meio do Heelflip!")
	painel._ao_falhar("Perdeu o equilíbrio!")
	Eventos.aviso.disconnect(ouvir)
	verificar_igual(dicas.size(), 4, "3 dicas da mesma queda + 1 de outro motivo")
	painel.free()


func teste_progresso_da_manobra_da_vez() -> void:
	var seq := PackedStringArray(["E", "D", "F"])
	verificar_igual(AdesivoDaManobraDaVez.progresso(seq, PackedStringArray(["E"])), 1, "Primeira tecla")
	verificar_igual(AdesivoDaManobraDaVez.progresso(seq, PackedStringArray(["C", "E", "D"])), 2, "Duas teclas depois de outra")
	verificar_igual(AdesivoDaManobraDaVez.progresso(seq, PackedStringArray(["E", "C"])), 0, "Errou: apaga")
	verificar_igual(AdesivoDaManobraDaVez.progresso(seq, PackedStringArray(["E", "D", "F"])), 3, "Completa")


func teste_estagio_do_retrato() -> void:
	var esperado := {1.0: 0, 0.6: 1, 0.4: 2, 0.1: 3}
	for fracao: float in esperado:
		verificar_igual(RostoExpressivo.estagio_do_estrago(fracao), esperado[fracao], "Vida em %d%%" % int(fracao * 100))
	var dados := BancoDeDados.personagem(&"bode")
	var modelo := ModeloHumanoide.criar(dados.aparencia_completa())
	var rosto := RostoExpressivo.prender(modelo)
	var pecas: Array = []
	for fracao: float in [1.0, 0.6, 0.4, 0.1, 0.4, 0.6, 1.0]:
		rosto.definir_estrago(RostoExpressivo.estagio_do_estrago(fracao))
		pecas.append(rosto._estragos.size())
	verificar(pecas[0] == 0 and pecas[1] < pecas[2] and pecas[2] < pecas[3], "O estrago cresce (%s)" % str(pecas))
	verificar(pecas[4] == pecas[2] and pecas[5] == pecas[1] and pecas[6] == 0, "A cura desfaz na mesma ordem (%s)" % str(pecas))
	modelo.free()


func teste_cada_expressao_tem_desenho_proprio() -> void:
	var vistos := {}
	for e: int in RostoExpressivo.Expressao.values():
		verificar(RostoExpressivo.BOCAS.has(e) and RostoExpressivo.SOBRANCELHAS.has(e), "Expressão %d incompleta" % e)
		for linha: String in RostoExpressivo.BOCAS[e]:
			verificar_igual(linha.length(), 22, "Boca %d com linha torta" % e)
		var chave := str(RostoExpressivo.BOCAS[e])
		verificar(not vistos.has(chave), "Duas expressões com a mesma boca (%d)" % e)
		vistos[chave] = true
	for e: int in RostoExpressivo.OLHOS:
		for linha: String in RostoExpressivo.OLHOS[e]:
			verificar_igual(linha.length(), 16, "Olho %d com linha torta" % e)
