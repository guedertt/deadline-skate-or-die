extends RoteiroDeCutscene
## 1 — A LATINHA. Fim de tarde, a turma em sessão. O Tijolo arrumou um bico numa fábrica, a Marrom vai tocar
## numa festa, o Corre sai para entregar. Ao fundo, o seu Waldemar, zelador da pista, compra uma Glub e bebe. O Bode fica por último,
## acha uma lata fechada... e a rua enche. Fuga de skate até cair de volta na Pista Velha, cercado.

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
	objeto("caixote2", PecasDeCena.caixote)
	objeto("trilho", PecasDeCena.corrimao.bind(11.0, 0.5))
	objeto("caminhao", PecasDeCena.caminhao)
	_sessao()
	_conversa()
	_a_lata()
	_fuga()
	_cercado()


func _sessao() -> void:
	cena("pista", [musica("exploracao"), poe("rata", Vector3(-22, 0, 15), Vector3(0, 0, 14), {"skate": true, "cara": "FELIZ"}),
		poe("tijolo", Vector3(-6, 0, 10.6), Vector3(20, 0, 10), {"skate": true, "cara": "CONCENTRADO"})], "preto")
	acao(2.7, [rola("rata", [Vector3(-10, 0, 12.4), Vector3(1, 0, 13.8)], 2.9), cam_segue("rata", Vector3(1.9, 0.45, 1.9), Vector3(0, 0.85, 0), 82), peixe(0.8),
		em(0.9, manobra("rata", "kickflip", 0.95, 0.8))])
	acao(3.1, [rola("tijolo", [Vector3(20, 0, 9.9)], 3.7), peixe(0.0), cam_segue("tijolo", Vector3(-2.6, 0.8, 2.2), Vector3(0, 0.95, 0.4), 60),
		em(0.98, grinda("tijolo", "fifty_fifty", Vector3(8, 0.5, 9.9), 1.35))])
	acao(2.6, [poe("marrom", Vector3(-21, 0, -9), Vector3(0, 0, -9), {"skate": true, "cara": "PROVOCANDO"}), rola("marrom", [Vector3(-9, 0, -7.5), Vector3(4, 0, -10)], 2.7),
		cam_olha(Vector3(-5.5, 1.1, -0.2), "marrom", Vector3(0, 0.9, 0), 46)])
	acao(2.4, [tira("rata"), tira("tijolo"), tira("marrom"), poe("corre", Vector3(-14, 0, 11), Vector3(6, 0, 11), {"skate": true}), poe("bode", Vector3(-17.5, 0, 12.6), Vector3(6, 0, 12), {"skate": true}),
		rola("corre", [Vector3(3, 0, 10.4)], 2.6), rola("bode", [Vector3(0, 0, 12.4)], 2.6), cam_segue("corre", Vector3(-3.2, 0.7, 1.4), Vector3(0.4, 0.9, 0), 66),
		em(0.5, manobra("corre", "pop_shove_it", 0.8, 0.72)), em(0.95, manobra("bode", "tre_flip", 1.25, 0.95))])
	# Atrás da grade, um moleque de capa amarela copia o Bode e cai sentado.
	acao(1.9, [tira("bode"), tira("corre"), poe_obj("alambrado", Vector3(-3.0, 0, 15.2)), poe("fominha", Vector3(-4.8, 0, 16.8), Vector3(0, 0, 16.8), {"skate": true, "cara": "CONCENTRADO"}), cam(Vector3(-3.4, 1.0, 13.2), Vector3(-3.0, 0.8, 16.8), 0.0, 48),
		rola("fominha", [Vector3(-2.8, 0, 16.8)], 1.2), em(0.25, manobra("fominha", "tre_flip", 0.55, 0.75)), em(1.05, juntos([poe("fominha", Vector3(-2.8, 0, 16.8), Vector3(-3.2, 0, 13), {"pose": "sentado", "cara": "RAIVA", "shape": "sem"}), som("aterrissagem", -6.0), efeito("poeira", Vector3(-2.8, 0.1, 16.7), 1.2)]))])
	quadro("A LATINHA", "sexta-feira, seis da tarde. último rolê do dia.", 2.4)


func _conversa() -> void:
	cena("pista", [volume_da_musica(-9.0), poe_obj("maquina", Vector3(8.5, 0, 19.2), Vector3(0, 180, 0)), poe("ze", Vector3(8.4, 0, 17.8), Vector3(8.5, 0, 19.2), {}),
		poe("bode", Vector3(0, 0, 13.0), Vector3(0, 0, 9)), poe("rata", Vector3(-1.8, 0, 12.2), Vector3(0.6, 0, 11)), poe("tijolo", Vector3(1.9, 0, 12.3), Vector3(-0.6, 0, 11), {"pose": "cruza"}),
		poe("marrom", Vector3(-1.1, 0, 14.3), Vector3(0.4, 0, 11)), poe("corre", Vector3(1.4, 0, 14.4), Vector3(0, 0, 11)),
		cam_de(Vector3(-3.4, 1.9, 6.6), Vector3(0.6, 1.1, 13), Vector3(-2.4, 1.7, 7.4), Vector3(0.7, 1.2, 13), 6.0, 46)])
	fala("tijolo", "Arrumei um bico. Segunda eu começo na fábrica.")
	fala("bode", "Fábrica de quê?", [cam(Vector3(1.5, 1.7, 9.9), Vector3(-0.1, 1.45, 13.2), 0.0, 40), vira("bode", "tijolo")])
	fala("tijolo", "Não perguntei.", [cam(Vector3(0.6, 1.65, 10.0), Vector3(2.0, 1.5, 12.6), 0.0, 36)])
	fala("marrom", "E eu vou tocar numa festa! Palco, luz, fumaça. Pagam em refri. Mas é PALCO.", [cam(Vector3(0.1, 1.5, 10.6), Vector3(-1.2, 1.35, 14.4), 0.0, 40),
		cara("marrom", "FELIZ"), vira("marrom", Vector3(0.2, 0, 11)), em(0.4, pose("marrom", "comemora")), em(1.5, pose("marrom", ""))])
	acao(2.6, [cam(Vector3(5.6, 1.5, 14.4), Vector3(8.6, 1.1, 18.6), 0.0, 44), em(0.2, som("lata_abrindo", -6.0)), em(0.3, segura("ze", "lata_do_ze")), em(0.3, vira("ze", Vector3(5, 0, 15.2))),
		em(0.8, pose("ze", "bebe")), cam_de(Vector3(5.4, 1.6, 14.1), Vector3(8.6, 1.2, 18.6), Vector3(6.4, 1.5, 15.2), Vector3(8.5, 1.3, 18.2), 2.6, 44)])
	fala("corre", "Apitou. Pizzaria 24h, onze minutos. Se atrasar, eles baixam a minha nota!", [som("toque_celular", -10.0), cam(Vector3(-0.2, 1.6, 11.0), Vector3(1.5, 1.4, 14.5), 0.0, 40),
		pose("corre", "celular"), cara("corre", "MEDO")])
	acao(2.2, [pose("corre", ""), rola("corre", [Vector3(5.5, 0, 12.5), Vector3(22, 0, 9)], 2.6), cam_olha(Vector3(-2.0, 1.4, 9.4), "corre", Vector3(0, 1.0, 0), 50), acena("bode", 1.6),
		em(0.9, manobra("corre", "ollie", 0.6, 0.6))])
	fala("rata", "Amanhã cedo, Bode. E vê se não perde a hora.", [cam(Vector3(0.4, 1.6, 9.7), Vector3(-1.7, 1.4, 12.6), 0.0, 38), cara("rata", "PROVOCANDO"), vira("bode", "rata"), pose("rata", "aponta_baixo")])
	fala("bode", "Eu nunca perdi a hora. Ela que passa rápido.", [pose("rata", ""), cam(Vector3(-1.5, 1.6, 10.2), Vector3(0.0, 1.45, 13.2), 0.0, 38), cara("bode", "FELIZ")])


func _a_lata() -> void:
	cena("pista", [volume_da_musica(-14.0, 1.0), poe("bode", Vector3(-4, 0, 11.5), Vector3(4, 0, 12), {}), poe("rata", Vector3(-9, 0, 14.5), Vector3(-26, 0, 16), {"skate": true}),
		poe("tijolo", Vector3(-10.6, 0, 13.2), Vector3(-26, 0, 14), {}), poe("marrom", Vector3(-8.6, 0, 12.4), Vector3(-26, 0, 13), {"skate": true}), poe_obj("lata", Vector3(3.2, 0.09, 12.6), Vector3(0, 30, 82)),
		poe_obj("maquina", Vector3(8.5, 0, 19.2), Vector3(0, 180, 0))], "fusao", 0.16)
	acao(3.0, [rola("rata", [Vector3(-24, 0, 16)], 3.4), rola("marrom", [Vector3(-23, 0, 13)], 3.6), vai("tijolo", [Vector3(-20, 0, 14)], 6.0), vai("bode", [Vector3(2.0, 0, 12.4)], 4.6),
		cam_de(Vector3(5.6, 0.35, 13.6), Vector3(-3, 0.9, 12.2), Vector3(5.0, 0.3, 13.4), Vector3(-1, 0.75, 12.3), 3.0, 50)])
	acao(2.6, [cam_de(Vector3(4.3, 0.24, 11.6), Vector3(3.1, 0.14, 12.7), Vector3(4.0, 0.3, 11.8), Vector3(3.1, 0.2, 12.7), 2.2, 34), em(1.6, pose("bode", "agachado")), em(2.1, segura("bode", "lata")), em(1.7, som("lata_abrindo", -22.0, 1.6))])
	fala("bode", "Glub Cola. Fechada. Geladinha. Hoje é meu dia.", [cam(Vector3(4.4, 1.0, 13.9), Vector3(2.1, 1.25, 12.4), 0.0, 40), pose("bode", "lata_na_mao"), cara("bode", "FELIZ"), vira("bode", Vector3(5, 0, 13))])
	acao(2.4, [poe("ze", Vector3(7.6, 0, 16.8), Vector3(3, 0, 13), {"pose": "engasga", "cara": "DOR"}), sacode("ze", 1.0), som("zumbi_gemido", -5.0), volume_da_musica(-30.0, 0.3),
		cam_de(Vector3(2.9, 1.7, 9.4), Vector3(5.6, 1.1, 14.2), Vector3(3.2, 1.65, 9.9), Vector3(6.4, 1.1, 16.2), 2.4, 40), em(0.8, vira("bode", Vector3(7.6, 0, 16.8))), em(0.9, pose("bode", "")), em(0.9, cara("bode", "NORMAL"))])
	fala("bode", "Seu Waldemar? O senhor tá bem?", [cam(Vector3(5.2, 1.5, 15.4), Vector3(2.0, 1.4, 12.4), 0.0, 38)])
	acao(2.8, [cam_de(Vector3(5.6, 1.2, 13.8), Vector3(7.6, 1.15, 16.8), Vector3(6.4, 0.9, 15.0), Vector3(7.6, 1.5, 16.8), 1.4, 42), pose("ze", "torto"), sacode("ze", 2.4), som("berro", -4.0, 0.6),
		em(1.2, juntos([clarao(Color(0.6, 1.0, 0.3), 0.5), tira("ze"), tira_obj("lata_do_ze"), poe("zelador", Vector3(7.6, 0, 16.8), Vector3(3, 0, 13)), efeito("glub", Vector3(7.6, 1.4, 16.8)), treme(0.8), som("chefe_rugido", -5.0), musica("perseguicao", 0.2)])),
		em(1.4, clipe("zelador", "zumbi_arranhar", 0.8)), cam(Vector3(5.7, 0.8, 13.6), Vector3(7.5, 1.7, 16.8), 0.0, 46)])
	fala("bode", "...Não tá.", [cam(Vector3(4.0, 1.5, 14.6), Vector3(2.0, 1.45, 12.4), 0.0, 32), cara("bode", "MEDO"), pose("bode", "susto")])


func _fuga() -> void:
	# A rua: 20 s de fuga sem parar.
	cena("rua", [velocidade(V), poe("bode", Vector3(0, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "MEDO"}), segura("bode", "lata", "cintura")], "xerox")
	acao(3.4, [cam_segue("bode", Vector3(-1.5, 0.5, 3.0), Vector3(0, 0.95, -0.4), 76), peixe(0.7), passa_ator("z0", -2.6, 1.0), passa_ator("z1", 2.4, 1.7), passa_ator("z2", -1.8, 2.7),
		em(0.9, som("zumbi_gemido", -6.0)), em(2.2, som("zumbi_ataque", -8.0)), em(0.6, rola("bode", [Vector3(0.9, 0, 0)], 0.6)), em(1.7, rola("bode", [Vector3(0.6, 0, 0.3)], 0.8))])
	acao(2.6, [cam_segue("bode", Vector3(3.0, 0.8, 0.6), Vector3(0, 0.9, 0.3), 60), peixe(0.0), passa("caixote", 0.6, 0.0, 1.25), em(0.86, manobra("bode", "kickflip", 1.25, 0.82)), passa_ator("z3", 3.6, 2.1)])
	acao(4.0, [cam_segue("bode", Vector3(-2.4, 0.9, 2.6), Vector3(0, 0.95, 0.2), 58), passa("trilho", 0.6, 0.0, 1.9), em(0.95, grinda("bode", "boardslide", "trilho", 1.05)), passa_ator("z4", -3.0, 1.4), passa_ator("z5", -1.4, 2.4),
		em(2.5, cara("bode", "PROVOCANDO"))])
	acao(3.6, [cam_segue("bode", Vector3(-1.1, 1.3, 4.4), Vector3(0.4, 1.3, -3.0), 58), cara("bode", "CONCENTRADO"), poe_obj("caminhao", Vector3(0.6, 0, -34)), leva("caminhao", Vector3(0.4, 0, -6.5), 1.7, {"reto": true}),
		em(0.4, som("chefe_pancada", -4.0, 1.8)), em(0.9, som("chefe_pancada", -3.0, 1.8)), em(0.9, olha("bode", "caminhao")), em(1.1, cara("bode", "GRITO")), em(1.35, rola("bode", [Vector3(2.7, 0, 0.6)], 0.55)), em(1.4, manobra("bode", "ollie", 0.8, 0.6)),
		em(1.7, leva("caminhao", Vector3(-0.4, 0, 46), 2.3, {"reto": true})), em(1.8, treme(1.0)), em(2.1, cam_olha(Vector3(4.6, 0.5, -2.6), "caminhao", Vector3(0, 1.8, -3), 60)), em(2.5, olha("bode", null))])
	fala("bode", "OLHA PRA FRENTE, Ô DA GLUB!", [rola("bode", [Vector3(0.6, 0, 0)], 0.9), cam_segue("bode", Vector3(-1.4, 1.2, 2.4), Vector3(0, 1.3, 0), 44), cara("bode", "RAIVA"), tira_obj("caminhao")])
	# Os telhados: um vão a cada prédio.
	var v := 9.2
	cena("telhados", [velocidade(v), poe("bode", Vector3(0, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "CONCENTRADO"}), segura("bode", "lata", "cintura")], "seco")
	var vao1 := CenarioTelhados.beirada(0, v)
	var vao2 := CenarioTelhados.beirada(1, v)
	var vao3 := CenarioTelhados.beirada(2, v)
	acao(vao1 + 1.0, [cam_segue("bode", Vector3(-4.2, 1.6, 2.4), Vector3(0, 0.7, 0.6), 58), em(vao1 - 0.28, manobra("bode", "ollie", 1.1, 0.95)), passa_ator("z6", 2.6, 1.4), em(0.7, som("vento", -8.0))])
	acao(vao2 - vao1 - 0.6, [cam_segue("bode", Vector3(0.5, 3.6, -4.4), Vector3(0, 0.4, 3.0), 66), em(vao2 - vao1 - 1.28, manobra("bode", "heelflip", 1.3, 0.98))])
	acao(vao3 - vao2 + 0.3, [cam_segue("bode", Vector3(2.0, 0.35, 2.4), Vector3(0, 1.1, 0), 80), peixe(0.6), passa_ator("z7", -2.2, 1.7), passa_ator("z8", 2.0, 2.0), em(1.0, som("zumbi_ataque", -7.0)),
		em(vao3 - vao2 - 0.35, juntos([cara("bode", "GRITO"), manobra("bode", "ollie", 0.7, 0.8), som("jogador_ferido", -4.0)])), em(vao3 - vao2 - 0.05, rola("bode", [Vector3(0.3, -3.4, 1.0)], 0.5, {"y": true, "reto": true}))])


func _cercado() -> void:
	cena("pista", [volume_da_musica(-6.0), poe("bode", Vector3(-2, 5.5, 9.0), Vector3(-2, 0, 14), {"skate": true, "chao": false, "cara": "GRITO"}), segura("bode", "lata", "cintura")]
		+ _roda_de_zumbis(), "seco", 0.36)
	acao(1.9, [rola("bode", [Vector3(-2, 0, 11.4)], 0.6, {"y": true, "reto": true, "facil": false}), cam_olha(Vector3(-4.2, 0.4, 14.4), "bode", Vector3(0, 0.9, 0), 58), em(0.6, juntos([treme(1.2), som("queda", -2.0), efeito_em("poeira", "bode", 0.1, 2.0),
		poe("bode", Vector3(-2, 0, 11.4), Vector3(-2, 0, 15), {"pose": "ajoelhado", "cara": "DOR", "estrago": 1}), segura("bode", "lata", "cintura")]))])
	acao(2.6, [cam_de(Vector3(-2, 7.5, 5.0), Vector3(-2, 0, 11.6), Vector3(-2, 9.5, 5.6), Vector3(-2, 0, 12), 2.6, 58)] + _aproxima(3.2, 9.0) + [em(0.4, som("zumbi_gemido", -4.0)), em(1.4, som("zumbi_gemido", -5.0, 0.8))])
	fala("bode", "Tá fechada ainda. Ufa.", [cam(Vector3(-0.6, 0.9, 13.6), Vector3(-2, 1.0, 11.4), 0.0, 38), segura("bode", "lata", "mao_d"), pose("bode", "ajoelhado_shape"), cara("bode", "CANSADO")])
	fala("bode", "Tá bom, cambada. Quem quer aprender a cair?", [segura("bode", "lata", "cintura"), pose("bode", ""), cara("bode", "PROVOCANDO"), cam_de(Vector3(-2.6, 0.45, 14.2), Vector3(-1.9, 1.35, 11.4), Vector3(-2.4, 0.5, 13.6), Vector3(-1.9, 1.4, 11.4), 4.0, 46)])
	acao(1.6, [sobe_no_skate("bode"), som("aterrissagem", -4.0), em(0.3, rola("bode", [Vector3(-2, 0, 15.5)], 1.3)), cam_segue("bode", Vector3(-1.5, 0.45, 2.3), Vector3(0, 0.95, 0), 66), volume_da_musica(0.0)])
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
