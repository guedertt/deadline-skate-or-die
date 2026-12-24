extends RoteiroDeCutscene
## 1 — A LATINHA. As novidades saem no meio da sessão: o bico do Tijolo, a festa da Marrom, a entrega do Corre, com o seu Waldemar bebendo
## atrás dele. O Bode acha uma lata fechada e nem vê o que acontece às costas dele. Rua, caminhão, telhados e de volta à pista, cercado.
## A imagem: ele sorri para a latinha enquanto o seu Waldemar vira o Zelador lá atrás.

const ZE := {"corpo": "masculino", "cabelo": "Hair_Buzzed", "barba": true, "pele": Color(0.72, 0.52, 0.4), "camisa": Color(0.24, 0.36, 0.52), "calca": Color(0.24, 0.36, 0.52),
	"tenis": Color(0.2, 0.16, 0.12), "detalhe": Color(0.9, 0.75, 0.3), "tipo_manga": 2, "tipo_calca": 2, "cor_cabelo": Color(0.5, 0.48, 0.45), "acessorios": ["bone"]}
const V := 8.0


func escrever() -> void:
	lugar("pista", "pista_velha", 0.06, {"clima": "por_do_sol", "luz": 0.4})
	lugar("rua", "pista_velha", 0.16, {"clima": "por_do_sol", "cenario": CenarioRua.do_tipo("bairro"), "luz": 0.9})
	lugar("telhados", "pista_velha", 0.32, {"clima": "por_do_sol", "cenario": CenarioTelhados, "luz": 1.0})
	turma(["bode", "rata", "tijolo", "corre", "marrom", "fominha"])
	figurante("ze", ZE)
	chefe("zelador", "zelador", "pista_velha", 0.62)
	zumbis("z", 9, "pista_velha", ["comum", "comum", "corredor"])
	lata()
	lata("lata_do_ze")
	objeto("alambrado", PecasDeCena.alambrado)
	objeto("maquina", PecasDeCena.maquina_de_glub)
	objeto("caixote", PecasDeCena.caixote)
	objeto("caminhao", PecasDeCena.caminhao)
	_sessao()
	_a_lata()
	_fuga()
	_cercado()


func _sessao() -> void:
	cena("pista", [musica("exploracao"), poe("rata", Vector3(-22, 0, 15), Vector3(0, 0, 14), {"skate": true, "cara": "FELIZ"}),
		poe("tijolo", Vector3(-1.5, 0, 10.2), Vector3(20, 0, 10), {"skate": true, "cara": "CONCENTRADO"})], "preto")
	acao(2.2, [rola("rata", [Vector3(-10, 0, 12.4), Vector3(1, 0, 13.8)], 2.9), cam_segue("rata", Vector3(1.9, 0.45, 1.9), Vector3(0, 0.85, 0), 82), peixe(0.8), em(0.8, manobra("rata", "kickflip", 0.95, 0.8))])
	# As novidades saem no meio da sessão, uma fala cada.
	acao(1.8, [peixe(0.0), tira("rata"), rola("tijolo", [Vector3(20, 0, 9.9)], 3.3), cam_segue("tijolo", Vector3(-1.9, 0.9, 2.4), Vector3(0, 1.05, 0.2), 58), em(0.35, grinda("tijolo", "fifty_fifty", Vector3(8, 0.5, 9.9), 1.35))])
	fala("tijolo", "Segunda eu começo num bico. Numa fábrica.", [rola("tijolo", [Vector3(13.2, 0, 10.6)], 1.8, {"facil": true})])
	fala("marrom", "Vou tocar numa festa! PALCO! Pagam em refri.", [tira("tijolo"), poe("marrom", Vector3(-13, 0, -8.6), Vector3(0, 0, -8), {"skate": true, "cara": "GRITO"}), rola("marrom", [Vector3(-7, 0, -7.5), Vector3(4, 0, -10)], 2.8), cam_segue("marrom", Vector3(1.7, 0.9, 2.5), Vector3(0, 1.2, 0), 62),
		manobra("marrom", "impossible", 0.7, 0.8)])
	# O Bode manda um tre flip; atrás da grade, um moleque de capa amarela copia e cai sentado.
	acao(2.8, [tira("marrom"), poe_obj("alambrado", Vector3(-3.0, 0, 15.2)), poe("bode", Vector3(-10.5, 0, 13.6), Vector3(6, 0, 13.6), {"skate": true, "cara": "FELIZ"}), rola("bode", [Vector3(5, 0, 13.6)], 2.3), em(0.75, manobra("bode", "tre_flip", 0.85, 0.9)),
		poe("fominha", Vector3(-5.6, 0, 16.8), Vector3(0, 0, 16.8), {"skate": true, "cara": "CONCENTRADO"}), cam_de(Vector3(-3.0, 1.15, 8.6), Vector3(-3.0, 1.35, 16.8), Vector3(-3.0, 0.9, 10.6), Vector3(-2.9, 0.9, 16.8), 2.7, 46), em(0.5, rola("fominha", [Vector3(-2.8, 0, 16.8)], 1.5)), em(1.1, manobra("fominha", "tre_flip", 0.55, 0.75)),
		em(1.9, juntos([poe("fominha", Vector3(-2.8, 0, 16.8), Vector3(-3.2, 0, 13), {"pose": "sentado", "cara": "RAIVA", "shape": "sem"}), som("aterrissagem", -6.0), efeito("poeira", Vector3(-2.8, 0.1, 16.7), 1.2)]))])
	quadro("A LATINHA", "sexta-feira, seis da tarde. último rolê do dia.", 2.0)
	# O Corre recebe a entrega; atrás dele, o seu Waldemar abre uma Glub e bebe.
	fala("corre", "Apitou! Onze minutos até a pizzaria 24h!", [volume_da_musica(-9.0), tira("bode"), tira("fominha"), som("toque_celular", -10.0), poe_obj("maquina", Vector3(8.5, 0, 19.2), Vector3(0, 180, 0)), poe("corre", Vector3(4.0, 0, 14.2), Vector3(3.2, 0, 11.2), {"cara": "MEDO"}), pose("corre", "celular"),
		poe("ze", Vector3(8.4, 0, 17.8), Vector3(8.5, 0, 19.2), {}), cam(Vector3(3.0, 1.5, 11.0), Vector3(5.9, 1.25, 16.2), 0.0, 46), em(0.2, som("lata_abrindo", -8.0)), em(0.3, segura("ze", "lata_do_ze")), em(0.3, vira("ze", Vector3(5, 0, 14))), em(0.9, pose("ze", "bebe"))])
	acao(1.2, [pose("corre", ""), rola("corre", [Vector3(9, 0, 12.0), Vector3(22, 0, 9)], 2.0, {"acelera": true})])
	fala("rata", "Amanhã cedo, Bode.", [tira("corre"), poe("bode", Vector3(0, 0, 13.0), Vector3(-1.7, 0, 12.4)), poe("rata", Vector3(-4.4, 0, 12.8), Vector3(0, 0, 11.6), {"skate": true, "cara": "PROVOCANDO"}), rola("rata", [Vector3(-1.5, 0, 12.0)], 1.0, {"facil": true}), cam(Vector3(0.7, 1.6, 9.4), Vector3(-1.2, 1.3, 12.6), 0.0, 44), em(0.8, pose("rata", "aponta"))])
	fala("bode", "Eu nunca perdi a hora. Ela que passa rápido.", [pose("rata", ""), rola("rata", [Vector3(-9, 0, 10.6), Vector3(-24, 0, 14)], 3.6), acena("bode", 1.6), cam(Vector3(1.5, 1.6, 10.2), Vector3(-0.3, 1.4, 13.0), 0.0, 42), cara("bode", "FELIZ")])


func _a_lata() -> void:
	acao(2.2, [volume_da_musica(-14.0, 0.8), tira("rata"), poe("bode", Vector3(2.0, 0, 12.4), Vector3(4, 0, 12.8), {"cara": "FELIZ"}), poe_obj("lata", Vector3(3.2, 0.09, 12.6), Vector3(0, 30, 82)), cam_de(Vector3(4.3, 0.24, 11.6), Vector3(3.1, 0.14, 12.7), Vector3(4.0, 0.3, 11.8), Vector3(3.0, 0.3, 12.7), 1.9, 36),
		em(0.9, pose("bode", "agachado")), em(1.5, segura("bode", "lata")), em(1.5, som("lata_abrindo", -22.0, 1.6))])
	# Ele olha a lata, feliz. Atrás dele, o seu Waldemar vira o Zelador.
	acao(3.4, [poe("bode", Vector3(2.0, 0, 12.4), Vector3(0.9, 0, 10.4), {"pose": "lata_na_mao", "cara": "FELIZ"}), segura("bode", "lata"), poe("ze", Vector3(7.6, 0, 16.8), Vector3(3, 0, 13), {"pose": "engasga", "cara": "DOR"}), segura("ze", "lata_do_ze"), sacode("ze", 1.0), cam_de(Vector3(0.8, 1.5, 10.0), Vector3(4.6, 1.35, 14.6), Vector3(1.1, 1.5, 10.3), Vector3(4.8, 1.45, 14.6), 3.2, 44),
		em(0.4, som("zumbi_gemido", -9.0)), em(0.6, volume_da_musica(-30.0, 0.4)), em(1.0, pose("ze", "torto")), em(1.0, sacode("ze", 2.4)), em(1.1, som("berro", -8.0, 0.6)),
		em(1.8, juntos([clarao(Color(0.6, 1.0, 0.3), 0.4), tira("ze"), tira_obj("lata_do_ze"), poe("zelador", Vector3(7.6, 0, 16.8), Vector3(3, 0, 13)), efeito("glub", Vector3(7.6, 1.4, 16.8)), treme(0.6), som("chefe_rugido", -8.0), musica("perseguicao", 0.4)])),
		em(2.3, juntos([clipe("zelador", "zumbi_arranhar", 0.8), cara("bode", "NORMAL"), pose("bode", ""), vira("bode", Vector3(7.6, 0, 16.8))]))])
	fala("bode", "Seu Waldemar...?", [cam(Vector3(4.6, 1.5, 14.6), Vector3(2.0, 1.4, 12.4), 0.0, 36), cara("bode", "MEDO"), em(0.3, pose("bode", "susto")), segura("bode", "lata", "cintura")])


func _fuga() -> void:
	# Três momentos: a rua, o caminhão e os telhados.
	cena("rua", [velocidade(V), poe("bode", Vector3(0, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "MEDO"}), segura("bode", "lata", "cintura")], "xerox")
	acao(2.7, [cam_segue("bode", Vector3(-1.5, 0.5, 3.0), Vector3(0, 0.95, -0.4), 76), peixe(0.7), passa_ator("z0", -2.6, 0.7), passa_ator("z1", 2.4, 1.2), passa_ator("z2", -1.8, 2.2), em(0.6, som("zumbi_gemido", -6.0)), em(1.9, som("zumbi_ataque", -8.0)), passa("caixote", 0.0, 0.0, 1.9), em(1.5, manobra("bode", "kickflip", 1.25, 0.82))])
	acao(3.3, [peixe(0.0), cam_segue("bode", Vector3(-1.1, 1.3, 4.4), Vector3(0.4, 1.3, -3.0), 58), cara("bode", "CONCENTRADO"), poe_obj("caminhao", Vector3(0.6, 0, -34)), leva("caminhao", Vector3(0.4, 0, -6.5), 1.5, {"reto": true}),
		em(0.3, som("chefe_pancada", -4.0, 1.8)), em(0.8, som("chefe_pancada", -3.0, 1.8)), em(0.8, olha("bode", "caminhao")), em(0.95, cara("bode", "GRITO")), em(1.15, rola("bode", [Vector3(2.7, 0, 0.6)], 0.55)), em(1.2, manobra("bode", "ollie", 0.8, 0.6)),
		em(1.5, leva("caminhao", Vector3(-0.4, 0, 46), 2.2, {"reto": true})), em(1.6, treme(1.0)), em(1.9, cam_olha(Vector3(4.6, 0.5, -2.6), "caminhao", Vector3(0, 1.8, -3), 60)), em(2.3, olha("bode", null))])
	var v := 10.0
	cena("telhados", [velocidade(v), poe("bode", Vector3(0, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "CONCENTRADO"}), segura("bode", "lata", "cintura")], "seco")
	var vao1 := CenarioTelhados.beirada(0, v)
	var vao2 := CenarioTelhados.beirada(1, v)
	acao(vao1 + 0.8, [cam_segue("bode", Vector3(-4.2, 1.6, 2.4), Vector3(0, 0.7, 0.6), 58), em(vao1 - 0.28, manobra("bode", "heelflip", 1.2, 0.95)), passa_ator("z6", 2.6, 1.2), em(0.5, som("vento", -8.0))])
	acao(vao2 - vao1 - 0.45, [cam_segue("bode", Vector3(2.0, 0.35, 2.4), Vector3(0, 1.1, 0), 80), peixe(0.6), passa_ator("z7", -2.2, 0.8), em(0.4, som("zumbi_ataque", -7.0)),
		em(vao2 - vao1 - 1.15, juntos([cara("bode", "GRITO"), manobra("bode", "ollie", 0.7, 0.8), som("jogador_ferido", -4.0)])), em(vao2 - vao1 - 0.85, rola("bode", [Vector3(0.3, -3.4, 1.0)], 0.5, {"y": true, "reto": true}))])


func _cercado() -> void:
	cena("pista", [volume_da_musica(-6.0), poe("bode", Vector3(-2, 5.5, 9.0), Vector3(-2, 0, 14), {"skate": true, "chao": false, "cara": "GRITO"}), segura("bode", "lata", "cintura")]
		+ _roda_de_zumbis(), "seco", 0.36)
	acao(1.6, [rola("bode", [Vector3(-2, 0, 11.4)], 0.6, {"y": true, "reto": true, "facil": false}), cam_olha(Vector3(-4.2, 0.4, 14.4), "bode", Vector3(0, 0.9, 0), 58), em(0.6, juntos([treme(1.2), som("queda", -2.0), efeito_em("poeira", "bode", 0.1, 2.0),
		poe("bode", Vector3(-2, 0, 11.4), Vector3(-2, 0, 15), {"pose": "ajoelhado", "cara": "DOR", "estrago": 1}), segura("bode", "lata", "cintura")]))])
	acao(1.9, [cam_de(Vector3(-2, 7.5, 5.0), Vector3(-2, 0, 11.6), Vector3(-2, 9.0, 5.6), Vector3(-2, 0, 12), 1.9, 58)] + _aproxima(3.2, 9.0) + [em(0.3, som("zumbi_gemido", -4.0)), em(1.1, som("zumbi_gemido", -5.0, 0.8))])
	fala("bode", "Tá fechada ainda. Ufa.", [cam(Vector3(-0.6, 0.9, 13.6), Vector3(-2, 1.0, 11.4), 0.0, 38), segura("bode", "lata", "mao_d"), pose("bode", "ajoelhado_shape"), cara("bode", "CANSADO")])
	acao(1.6, [segura("bode", "lata", "cintura"), pose("bode", ""), cara("bode", "PROVOCANDO"), sobe_no_skate("bode"), som("aterrissagem", -4.0), em(0.3, rola("bode", [Vector3(-2, 0, 15.5)], 1.3)), cam_segue("bode", Vector3(-1.5, 0.45, 2.3), Vector3(0, 0.95, 0), 66), volume_da_musica(0.0)])
	pergunta_do_tutorial()


func _roda_de_zumbis() -> Array:
	var lista := []
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		var p := Vector3(-2, 0, 11.6) + Vector3(sin(a), 0, cos(a)) * (9.0 + (i % 3))
		lista.append(poe("z%d" % i, p, Vector3(-2, 0, 11.6)))
	return lista


func _aproxima(raio: float, duracao: float) -> Array:
	var lista := []
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		lista.append(vai("z%d" % i, [Vector3(-2, 0, 11.6) + Vector3(sin(a), 0, cos(a)) * (raio + (i % 3) * 0.9)], duracao))
	return lista
