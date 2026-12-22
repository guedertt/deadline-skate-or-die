extends CasoDeTeste
## Regras do corrimão que não precisam da partida: reação de equilíbrio, linhas de trilhos e curva.

const R := EquilibrioDoCorrimao.Resultado


func _pendendo(lado := 1, tipo := Trilho.TipoDeTrilho.NORMAL, atributo := 0.0) -> EquilibrioDoCorrimao:
	var e := EquilibrioDoCorrimao.new()
	e.sortear_lado = func() -> int: return lado
	e.iniciar(atributo, tipo)
	e.tempo = EquilibrioDoCorrimao.PRIMEIRA
	e.pender(lado)
	return e


func teste_primeira_pendida_demora() -> void:
	var e := EquilibrioDoCorrimao.new()
	e.iniciar(0.0, Trilho.TipoDeTrilho.NORMAL)
	var tempo := 0.0
	while e.avancar(1.0 / 60.0, 0) != R.PENDEU and tempo < 3.0:
		tempo += 1.0 / 60.0
	verificar_proximo(tempo, 0.8, 0.04, "A primeira pendida só vem depois de 0,8 s")


func teste_reacao_certa() -> void:
	var e := _pendendo(1)
	verificar_igual(e.avancar(0.1, -1), R.PERFEITO, "Toque no lado oposto na primeira metade é perfeito")
	e = _pendendo(-1)
	verificar_igual(e.avancar(e.janela * 0.7, 1), R.SEGUROU, "Na segunda metade, segurou")
	verificar_igual(e.pendendo, 0, "Depois do acerto o corpo firma")


func teste_reacao_errada_atrasada_e_segurada() -> void:
	var e := _pendendo(1)
	verificar_igual(e.avancar(0.1, 1), R.TROPECOU, "Lado errado é um tropeço")
	e = _pendendo(1)
	verificar_igual(e.avancar(e.janela + 0.01, 0), R.TROPECOU, "Perder a janela é um tropeço (tecla segurada não conta como toque)")
	e.pender(1)
	verificar_igual(e.avancar(0.1, 1), R.CAIU, "O segundo tropeço seguido derruba")


func teste_acerto_limpa_o_tropeco() -> void:
	var e := _pendendo(1)
	e.avancar(0.1, 1)
	e.pender(1)
	verificar_igual(e.avancar(0.1, -1), R.PERFEITO, "Acertou depois do tropeço")
	verificar_igual(e.tropecos, 0, "O acerto limpa o tropeço")
	e.pender(1)
	verificar_igual(e.avancar(0.1, 1), R.TROPECOU, "Volta a ser o primeiro")


func teste_janela_e_intervalo() -> void:
	var e := EquilibrioDoCorrimao.new()
	e.iniciar(0.0, Trilho.TipoDeTrilho.NORMAL)
	verificar_proximo(e.tamanho_da_janela(), 0.6, 0.001, "Janela inicial")
	verificar_proximo(e.intervalo(), 1.4, 0.001, "Intervalo inicial")
	var folgado := EquilibrioDoCorrimao.new()
	folgado.iniciar(0.3, Trilho.TipoDeTrilho.NORMAL)
	verificar(folgado.tamanho_da_janela() > e.tamanho_da_janela() and folgado.intervalo() > e.intervalo(), "Equilíbrio aumenta janela e intervalo")
	var velho := EquilibrioDoCorrimao.new()
	velho.iniciar(0.0, Trilho.TipoDeTrilho.ENFERRUJADO)
	verificar(velho.intervalo() < e.intervalo(), "Enferrujado pende mais vezes")
	e.tempo = 30.0
	verificar_proximo(e.tamanho_da_janela(), 0.35, 0.001, "Janela mínima")
	verificar_proximo(e.intervalo(), 0.7, 0.001, "Intervalo mínimo")


func teste_torto_pede_dois_toques() -> void:
	var dois := 0
	for i in 60:
		var e := _pendendo(1, Trilho.TipoDeTrilho.TORTO)
		if e.toques == 2:
			dois += 1
			verificar_igual(e.avancar(0.05, -1), R.MEIO, "O primeiro dos dois toques ainda não resolve")
			verificar(e.avancar(0.1, -1) in [R.PERFEITO, R.SEGUROU], "O segundo toque firma")
	verificar(dois > 10 and dois < 50, "Torto às vezes pede dois toques (%d de 60)" % dois)
	verificar_igual(_pendendo(1).toques, 1, "Corrimão normal pede um só")


func _trilho(a: Vector3, b: Vector3) -> Trilho:
	var t := Trilho.new()
	t.ponto_a = a
	t.ponto_b = b
	raiz.add_child(t)
	return t


func teste_linhas_de_trilhos() -> void:
	var a := _trilho(Vector3(0, 0.6, 0), Vector3(0, 0.6, 10))
	var b := _trilho(Vector3(0.5, 0.8, 24), Vector3(0.5, 0.8, 14))
	var longe := _trilho(Vector3(0.5, 0.8, 34), Vector3(0.5, 0.8, 44))
	var de_lado := _trilho(Vector3(-6, 0.6, 12), Vector3(6, 0.6, 12))
	var alto := _trilho(Vector3(0, 4.0, 13), Vector3(0, 4.0, 20))
	Trilho.ligar_linhas([a, b, longe, de_lado, alto])
	verificar(a.seguinte(1.0) == b, "O trilho alinhado a 4 m continua a linha (mesmo desenhado ao contrário)")
	verificar(b.seguinte(1.0) == a, "A linha funciona na volta")
	verificar(b.seguinte(-1.0) == null and a.seguinte(-1.0) == null, "A mais de 7 m não liga")
	verificar(de_lado.seguinte(1.0) == null, "Trilho atravessado não faz linha")
	for t in [a, b, longe, de_lado, alto]:
		t.free()


func teste_curva_devagar() -> void:
	verificar_proximo(ControladorDoSkate.bonus_de_curva(0.0), 1.35, 0.001, "Parado vira 35% mais")
	verificar_proximo(ControladorDoSkate.bonus_de_curva(5.0), 1.0, 0.001, "A partir de 5 m/s nada muda")
	var meio := ControladorDoSkate.bonus_de_curva(4.25)
	verificar(meio > 1.0 and meio < 1.35, "A transição é suave")
