extends RoteiroDeCutscene
## 3 — ÚLTIMA COMPOSIÇÃO. A Rata luta em cima do caminhão; o Bode, de skate, e o Corre, de moto, correm atrás. O
## caminhão fura a barreira e despenca na vala do metrô; o trem que não para passa por cima da carga. A Glub
## escorre para os trilhos e algo enorme se mexe no túnel.

const V := 13.0
const TETO := 3.56


func escrever() -> void:
	lugar("avenida", "metro", 0.5, {"cenario": CenarioRua.do_tipo("avenida"), "luz": 1.9})
	lugar("metro", "metro", 0.42, {"luz": 2.4})
	turma(["bode", "rata", "corre"])
	zumbis("z", 6, "metro", ["comum", "corredor", "comum"])
	chefe("mae", "mae_do_metro", "metro", 1.0)
	lata()
	objeto("caminhao", PecasDeCena.caminhao)
	objeto("moto", PecasDeCena.moto)
	for i in 2:
		objeto("barreira%d" % i, PecasDeCena.barreira)
	objeto("carro", PecasDeCena.carro.bind(Color(0.9, 0.75, 0.15)))
	_em_cima_do_caminhao()
	_a_vala()
	_o_trem()
	_o_tunel()


func _montar_perseguicao() -> Array:
	return [velocidade(V), poe_obj("caminhao", Vector3(0, 0, 4)), poe_obj("moto", Vector3(2.7, 0, -5.4)), poe("corre", Vector3(0, 0.34, -0.2), Vector3(0, 0.34, 5), {"em": "moto", "pose": "pilota", "cara": "MEDO", "shape": "costas"}),
		poe("bode", Vector3(-2.7, 0, -4.8), Vector3(-2.7, 0, 5), {"skate": true, "chao": false, "cara": "CONCENTRADO", "estrago": 1}), segura("bode", "lata", "cintura"),
		poe("rata", Vector3(0, TETO, -3.6), Vector3(0, TETO, 3), {"em": "caminhao", "shape": "mao", "cara": "RAIVA", "pose": "equilibra"})]


func _em_cima_do_caminhao() -> void:
	cena("avenida", [musica("perseguicao", 0.2)] + _montar_perseguicao() + [poe("z0", Vector3(0.3, TETO, 1.6), Vector3(0, TETO, -3), {"em": "caminhao"}), poe("z1", Vector3(-0.5, TETO, 2.3), Vector3(0, TETO, -3), {"em": "caminhao"})], "preto")
	acao(2.8, [cam_trilho([Vector3(-5.6, 0.7, -9), Vector3(-5.4, 1.4, -3), Vector3(-5.0, 4.6, 0.6)], Vector3(0, 2.6, 0.5), 2.8, 62)])
	acao(2.6, [cam(Vector3(-2.6, 5.4, -5.6), Vector3(0, 4.7, 3.4), 0.0, 60), vai("z0", [Vector3(0.1, TETO, -1.7)], 1.0), em(0.7, juntos([pose("rata", ""), clipe("rata", "golpe_a", 1.3)])), em(0.7, som("manobra", -3.0)),
		em(1.0, juntos([som("impacto_forte", 0.0), treme(0.8), vai("z0", [Vector3(2.2, TETO + 0.6, -2.2), Vector3(4.6, -3.0, -8)], 1.0, {"y": true, "costas": true}), efeito("gosma", Vector3(0.1, 5.0, 2.4), 0.7)])), em(1.8, vai("z1", [Vector3(-0.2, TETO, -1.5)], 0.8))])
	acao(2.6, [cam_segue("bode", Vector3(-1.6, 0.8, 2.2), Vector3(0.6, 1.3, 0.4), 64), peixe(0.5), passa("carro", -5.0, 0.0, 1.6), passa_ator("z2", -3.4, 1.1), em(0.7, manobra("bode", "kickflip", 1.1, 0.75)), em(0.9, som("zumbi_ataque", -8.0))])
	fala("corre", "Esse cara tá com a seta ligada há SEIS quadras! Isso é zero estrela!", [peixe(0.0), cam_segue("moto", Vector3(1.6, 1.3, 2.6), Vector3(-0.2, 1.35, -0.2), 50), cara("corre", "RAIVA")])
	acao(3.4, [cam(Vector3(2.4, 5.0, -4.6), Vector3(-0.2, 4.8, 2.6), 0.0, 56), em(0.1, clipe("z1", "zumbi_arranhar", 1.2)), em(0.4, juntos([clipe("rata", "rolamento", 1.4), vai("rata", [Vector3(0.6, TETO, 0.6)], 0.7, {"clipe": "rolamento"})])), em(1.2, vira("rata", Vector3(-0.2, TETO, -1.5))),
		em(1.5, clipe("rata", "chute", 1.1)), em(1.5, clipe("rata", "gancho", 1.2)), em(1.8, juntos([som("impacto_forte", 0.0), treme(0.9), vai("z1", [Vector3(-1.6, TETO + 0.8, -4), Vector3(-2.4, -3.4, -10)], 1.0, {"y": true})])), em(2.6, pose("rata", "comemora"))])
	fala("rata", "MOTORISTA! PARA ESSA LATA VELHA!", [cam(Vector3(-1.8, 5.2, 7.2), Vector3(0.6, 5.0, 4.4), 0.0, 48), pose("rata", "aponta_baixo"), vira("rata", Vector3(0, TETO, 6)), cara("rata", "GRITO")])
	fala("bode", "RATA! ACABOU A RUA!", [cam_segue("bode", Vector3(-1.2, 1.0, 2.3), Vector3(0.2, 1.2, 0), 48), cara("bode", "GRITO"), pose("bode", "aponta"), volume_da_musica(-8.0, 0.2)])
	# A barreira. A Rata pula do teto e cai rolando do lado do Bode.
	acao(3.0, [pose("bode", ""), volume_da_musica(0.0, 0.1), cam(Vector3(-4.6, 1.2, -1.5), Vector3(-0.6, 2.6, 2.4), 0.0, 66), passa("barreira0", -1.0, 0.0, 1.9), passa("barreira1", 1.5, 0.0, 1.9), em(0.4, pose("rata", "")), em(0.4, vai("rata", [Vector3(-0.8, TETO, -3.0)], 0.5)),
		em(0.95, juntos([poe("rata", Vector3(-1.0, TETO, 0.4), Vector3(-1.0, TETO, 9), {"skate": true, "chao": false, "cara": "GRITO"}), rola("rata", [Vector3(-1.2, 3.9, -1.2), Vector3(-1.4, 1.8, -2.6), Vector3(-1.4, 0, -3.2)], 0.75, {"y": true}), manobra("rata", "ollie", 0.25, 0.75)])),
		em(1.25, juntos([som("chefe_pancada", 0.0), treme(1.2), leva("barreira0", Vector3(-7, 1.0, 2), 0.8, {"arco": 2.4, "giro": Vector3(200, 500, 300)}), leva("barreira1", Vector3(7, 1.0, 2), 0.8, {"arco": 2.8, "giro": Vector3(300, -500, 200)})])),
		em(1.5, leva("caminhao", Vector3(0, 0, 60), 1.4, {"acelera": true})), em(1.7, cam_segue("rata", Vector3(-2.0, 0.6, 2.4), Vector3(0.2, 0.9, 0), 62))])
	quadro("ÚLTIMA COMPOSIÇÃO", "a rua acabava na estação.", 2.2)


func _a_vala() -> void:
	cena("metro", [chama(_chamar_o_trem.bind(900.0)), poe_obj("caminhao", Vector3(-70, 0, 50), Vector3(0, 180, 0)), cam_olha(Vector3(-66.4, 0.6, 33.5), "caminhao", Vector3(0, 1.8, 0), 62), som("chefe_pancada", -4.0, 1.8)])
	acao(1.3, [leva("caminhao", Vector3(-70, 0, 27), 1.15, {"reto": true}), em(0.7, treme(1.0)), em(1.0, som("impacto_grave", 0.0))])
	acao(2.4, [tira_obj("caminhao"), cam_de(Vector3(-62.5, -3.7, 5.6), Vector3(-70, -1.4, 16), Vector3(-64.0, -3.9, 6.4), Vector3(-70, -2.2, 14), 2.3, 62), juntos([som("explosao", 0.0), treme(1.6), clarao(Color(1.0, 0.95, 0.8), 0.35), efeito("fumaca", Vector3(-70, -2.0, 15), 2.0), efeito("poeira", Vector3(-70, -4.6, 11), 4.0),
		efeito("glub", Vector3(-70, -3.4, 11), 2.0)]), em(0.7, som("impacto_grave", -4.0, 0.7)), em(1.1, efeito("glub", Vector3(-66, -4.6, 9), 1.4))])
	acao(2.4, [poe("bode", Vector3(-64.5, 0, 36), Vector3(-65.4, 0, 20), {"skate": true, "cara": "MEDO", "estrago": 1}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-67, 0, 37), Vector3(-67, 0, 20), {"skate": true, "cara": "MEDO"}),
		poe("corre", Vector3(-62, 0, 37.5), Vector3(-63, 0, 20), {"cara": "MEDO", "shape": "costas"}), poe_obj("moto", Vector3(-59.6, 0, 33), Vector3(0, 160, 0)), rola("bode", [Vector3(-65.0, 0, 22.4)], 1.7, {"facil": true}), rola("rata", [Vector3(-66.4, 0, 22.8)], 1.9, {"facil": true}), vai("corre", [Vector3(-63.4, 0, 22.6)], 2.2),
		cam_de(Vector3(-62.6, 0.9, 15.4), Vector3(-65, 1.0, 25), Vector3(-62.8, 1.0, 16.6), Vector3(-65, 1.0, 22.6), 2.2, 58), em(0.9, som("derrapada", -4.0))])


func _o_trem() -> void:
	fala("corre", "Lá se foi o estoque inteiro. Alguém vai assinar o recebimento disso?", [cam(Vector3(-62.6, 1.75, 18.6), Vector3(-64.4, 1.2, 22.7), 0.0, 48), desce_do_skate("bode"), desce_do_skate("rata"), pose("corre", "mao_na_cara")])
	fala("rata", "Shh. Tão ouvindo?", [pose("corre", ""), cam(Vector3(-67.0, 1.4, 19.6), Vector3(-66.4, 1.35, 22.8), 0.0, 44), cara("rata", "CONCENTRADO"), olha(["bode", "rata", "corre"], Vector3(-84, -3, 4)), volume_da_musica(-20.0, 0.6)])
	acao(4.2, [chama(_chamar_o_trem.bind(0.45)), cam_de(Vector3(-55, -3.2, 10.6), Vector3(-72, -4.6, 3.0), Vector3(-54, -3.0, 11.2), Vector3(-66, -4.6, 3.4), 4.0, 58), em(0.3, som("trem", -2.0)), em(0.8, treme(0.5)), em(1.4, treme(1.6)), em(1.5, efeito("glub", Vector3(-62, -5.0, 4), 3.0)), em(1.55, som("explosao", -3.0)),
		em(1.8, efeito("glub", Vector3(-60, -4.6, 5), 3.0)), em(2.2, treme(1.4)), em(2.8, treme(1.0))])
	fala("bode", "Ele nem buzinou.", [cam(Vector3(-63.4, 1.4, 19.4), Vector3(-65.0, 1.35, 22.4), 0.0, 40), cara("bode", "NORMAL"), olha(["bode", "rata", "corre"], null)])


func _o_tunel() -> void:
	cena("metro", [cam_de(Vector3(-58, -5.6, 1.2), Vector3(-64, -6.1, 3.6), Vector3(-66, -5.5, 0.6), Vector3(-76, -5.8, 1.4), 3.2, 50), volume_da_musica(-30.0, 0.4), efeito("glub", Vector3(-64, -5.9, 3), 0.8)], "seco")
	acao(3.2, [em(0.8, efeito("gosma", Vector3(-68, -6.0, 2), 0.8)), em(1.7, efeito("gosma", Vector3(-73, -6.0, 1.2), 0.8)), em(2.2, som("zumbi_gemido", -6.0, 0.4))])
	acao(3.4, [poe("mae", Vector3(-82.5, -6.2, 0), Vector3(-60, -6.2, 0), {"chao": false}), vai("mae", [Vector3(-79.0, -6.2, 0.2)], 3.0, {"facil": true}), cam_de(Vector3(-66, -5.6, 1.8), Vector3(-80, -3.6, 0), Vector3(-68.5, -5.5, 1.4), Vector3(-79, -3.4, 0), 3.2, 46), em(0.3, som("chefe_pancada", -5.0)), em(0.3, treme(0.5)),
		em(1.1, som("chefe_pancada", -3.0)), em(1.1, treme(0.7)), em(1.9, som("chefe_pancada", -1.0)), em(1.9, treme(0.9)), em(2.5, som("chefe_rugido", -1.0)), em(2.5, treme(1.4))])
	cena("metro", [poe("bode", Vector3(-65.0, 0, 22.4), Vector3(-66, 0, 10), {"cara": "MEDO", "estrago": 1}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-66.4, 0, 22.8), Vector3(-67, 0, 10), {"cara": "MEDO"}), poe("corre", Vector3(-63.4, 0, 22.6), Vector3(-66, 0, 10), {"cara": "GRITO", "pose": "susto"}),
		cam(Vector3(-64.6, 1.9, 18.0), Vector3(-65, 1.15, 22.6), 0.0, 46)])
	fala("rata", "Me diz que isso foi o trem.", [vira("rata", Vector3(-65, 0, 21))])
	fala("bode", "O trem já passou.", [cam_de(Vector3(-64.2, 1.3, 19.8), Vector3(-65.0, 1.35, 22.4), Vector3(-64.4, 1.3, 20.2), Vector3(-65.0, 1.38, 22.4), 3.0, 40), musica("tensao", 0.3)])
	fala("rata", "O refri tá lá embaixo. A gente também vai tá.", [cam(Vector3(-67.0, 1.4, 19.8), Vector3(-66.4, 1.35, 22.8), 0.0, 44), cara("rata", "RAIVA"), pose("corre", "")])
	# Descem de skate, da rua direto para a plataforma.
	acao(3.6, [sobe_no_skate("bode"), sobe_no_skate("rata"), sobe_no_skate("corre"), cara("corre", "GRITO"), cam_de(Vector3(-59.6, -3.4, 10.4), Vector3(-65, -1.0, 19), Vector3(-60.4, -3.8, 9.6), Vector3(-65, -3.6, 14), 2.6, 62), volume_da_musica(-4.0, 0.6),
		em(0.2, rola("rata", [Vector3(-66.2, 0, 20.3), Vector3(-66.0, -1.0, 18.6), Vector3(-65.8, -5, 15.6), Vector3(-62, -5, 11.4)], 2.4, {"y": true, "reto": true})), em(0.7, rola("bode", [Vector3(-64.8, 0, 20.3), Vector3(-64.6, -1.0, 18.6), Vector3(-64.4, -5, 15.4), Vector3(-59, -5, 12.6)], 2.4, {"y": true, "reto": true})),
		em(1.2, rola("corre", [Vector3(-63.4, 0, 20.3), Vector3(-63.2, -1.0, 18.6), Vector3(-63.0, -5, 15.6), Vector3(-57, -5, 14)], 2.4, {"y": true, "reto": true})), em(0.9, manobra("rata", "impossible", 0.2, 0.7)), em(1.4, manobra("bode", "kickflip", 0.2, 0.7)), em(1.7, som("aterrissagem", -3.0)), em(2.2, juntos([som("aterrissagem", -1.0), treme(0.5)])), em(2.7, som("aterrissagem", -4.0)), em(2.8, musica("chefe", 0.6))])


func _chamar_o_trem(segundos: float) -> void:
	for no in c.lugar_atual.pista.find_children("*", "TremDaLinha", true, false):
		(no as TremDaLinha).agendar(segundos, 1.0)
