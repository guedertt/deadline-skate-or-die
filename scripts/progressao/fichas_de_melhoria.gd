class_name FichasDeMelhoria
## Efeito de uma melhoria em números, para ler de relance: até duas fichas [ícone, número, palavra].
## Os números das habilidades são os mesmos de `HabilidadesEspeciais.descrever` (o teste confere).

const MAXIMO := 2


static func de(melhoria: DadosDaMelhoria, nivel: int) -> Array[Array]:
	var lista: Array[Array] = []
	match String(melhoria.id):
		"_cura":
			lista.append(["suit_hearts", "+40%", "VIDA"])
		"_latinhas":
			lista.append(["latinha", "+40", "LATINHAS"])
	for chave: String in melhoria.efeitos:
		var dados: Array = TelaDeMelhorias.FICHA_DO_ATRIBUTO.get(chave, ["hexagon_question", chave.to_upper()])
		lista.append([dados[0], FuncoesAuxiliares.formatar_atributo(chave, float(melhoria.efeitos[chave])), dados[1]])
	lista.append_array(_da_habilidade(melhoria.habilidade, nivel))
	return lista.slice(0, MAXIMO)


static func _v(valor: float) -> String:
	return FuncoesAuxiliares.numero_com_virgula(valor)


static func _da_habilidade(habilidade: String, n: int) -> Array:
	match habilidade:
		"onda_de_choque":
			return [["exploding", "%d" % (12 + 10 * n), "DANO"], ["hexagon_out", "%s m" % _v(3.5 + 0.5 * n), "DE RAIO"]]
		"skate_flamejante":
			return [["fire", "%d/s" % (3 + 3 * n), "DE FOGO"], ["extra_roda", "%d/s" % (4 + 2 * n), "NO RASTRO"]]
		"impacto_eletrico":
			return [["extra_raio", "%d" % (1 + n), "ZUMBIS"], ["sword", "%d%%" % (35 + 5 * n), "DO DANO"]]
		"turbo":
			return [["extra_roda", "+25%", "VELOCIDADE"], ["hourglass_top", "%d s" % (2 + n), "DE TURBO"]]
		"giro_mortal":
			return [["sword", "%d" % (10 + 8 * n), "DANO"], ["hourglass_top", "%s s" % _v(2.0 + 0.2 * n), "GIRANDO"]]
		"escudo":
			return [["shield", "%d s" % maxi(14 - 2 * n, 5), "PRA VOLTAR"]]
		"rastro_de_borracha":
			return [["fire", "%d/s" % int(HabilidadesEspeciais.fogo_da_borracha(n)), "DE FOGO"], ["hourglass_top", "2,4 s", "NO CHÃO"]]
		"olho_grande":
			return [["suit_hearts", "+%d" % int(MarcosDeMelhoria.cura_da_latinha(n)), "VIDA POR LATA"]]
		"roda_reserva":
			return [["extra_roda", "+%d" % n, "DERRAPADA" if n == 1 else "DERRAPADAS"]]
		"freada_brusca":
			return [["exploding", "%d" % int(HabilidadesEspeciais.dano_da_freada(n)), "DANO"],
				["hexagon_out", "%s m" % _v(HabilidadesEspeciais.raio_da_freada(n)), "DE RAIO"]]
		"trilha_de_gasolina":
			return [["fire", "%d/s" % (6 + 3 * n), "DE FOGO"], ["hourglass_top", "%s s" % _v(2.5 + 0.3 * n), "QUEIMANDO"]]
		"boombox":
			return [["exploding", "%d" % (5 + 3 * n), "POR BATIDA"], ["hourglass_top", "%d s" % (5 + n), "TOCANDO"]]
		"corrente":
			return [["extra_corrente", "%d" % (9 + 6 * n), "DANO"], ["hourglass_top", "%s s" % _v(maxf(2.2 - 0.2 * n, 1.0)), "POR VOLTA"]]
		"latas_bomba":
			return [["exploding", "%d" % (14 + 8 * n), "DANO"], ["hourglass_top", "%s s" % _v(maxf(4.6 - 0.4 * n, 2.2)), "POR LATA"]]
		"spray_toxico":
			return [["extra_gota", "%d/s" % (4 + 3 * n), "DE VENENO"], ["hourglass_top", "3 s", "NO AR"]]
		"corrimao_eletrico":
			return [["extra_raio", "%d" % (7 + 5 * n), "DANO"], ["card_target", "%d" % (1 + n), "ZUMBIS"]]
		"cachorro_punk":
			return [["pawns", "%d" % (10 + 6 * n), "POR MORDIDA"], ["hexagon_out", "10 m", "DE FARO"]]
		"rojao":
			return [["exploding", "%d" % (12 + 7 * n), "DANO"]]
		"shape_bumerangue":
			return [["sword", "%d" % (12 + 7 * n), "IDA E VOLTA"], ["hourglass_top", "%s s" % _v(maxf(3.4 - 0.3 * n, 1.6)), "PRA JOGAR"]]
		"camera_lenta":
			return [["sword", "+%d%%" % (30 + 10 * n), "DANO"], ["hourglass_top", "%s s" % _v(1.6 + 0.3 * n), "LENTOS"]]
		"clone_fantasma":
			return [["pawns", "%d%%" % (35 + 7 * n), "DO DANO"]]
		"berro_do_bode":
			return [["exploding", "%d" % (8 + 5 * n), "DANO"], ["hourglass_top", "%d s" % int(maxf(11 - n, 6)), "POR BERRO"]]
		"marmitas_bomba":
			return [["exploding", "%d" % (16 + 8 * n), "DANO"], ["hourglass_top", "%s s" % _v(maxf(2.8 - 0.2 * n, 1.4)), "POR MARMITA"]]
		"microfonia":
			return [["exploding", "%d" % (6 + 4 * n), "POR ANEL"], ["hourglass_top", "%s s" % _v(maxf(7.5 - 0.6 * n, 4.0)), "POR CHIADO"]]
		"pioes":
			return [["arrow_clockwise", "%d" % (3 + n), "QUIQUES"], ["sword", "%d" % (7 + 4 * n), "POR BATIDA"]]
		"ratazanas":
			return [["pawns", "%d" % (1 + int(n / 2.0)), "RATAZANAS" if n > 1 else "RATAZANA"], ["sword", "%d" % (8 + 5 * n), "POR MORDIDA"]]
		"chuva_de_tijolos":
			return [["structure_wall", "%d" % (2 + n), "TIJOLOS"], ["exploding", "%d" % (14 + 8 * n), "DANO CADA"]]
		"inferno_de_rojao":
			return [["exploding", "2", "ROJÕES"], ["fire", "×2", "DE FOGO"]]
		"show_de_alta_tensao":
			return [["extra_raio", "3", "RAIOS"]]
		"matilha_fantasma":
			return [["pawns", "3", "CÃES"], ["sword", "+30%", "DANO"]]
		"shape_acorrentado":
			return [["extra_corrente", "34", "DANO"]]
		"nuvem_quimica":
			return [["extra_gota", "+50%", "DE NUVEM"]]
	return []
