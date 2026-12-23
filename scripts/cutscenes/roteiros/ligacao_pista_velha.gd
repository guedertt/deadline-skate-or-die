extends RoteiroDeCutscene
## Depois da Pista Velha: o Zelador cai, uma lata vazia rola do bolso dele e, na rua, as caixas têm endereço.


func escrever() -> void:
	lugar("pista", "pista_velha", 0.4, {"clima": "por_do_sol", "luz": 1.6})
	turma(["bode"])
	chefe("zelador", "zelador", "pista_velha", 0.62)
	lata()
	lata("vazia")
	objeto("caixa", PecasDeCena.caixa_com_endereco)
	objeto("caixa2", PecasDeCena.caixa_com_endereco)
	cena("pista", [musica("tensao", 0.6), poe("zelador", Vector3(1.0, 0, 11.0), Vector3(-1.4, 0, 14), {"pose": "engasga"}), sacode("zelador", 1.4), poe("bode", Vector3(-1.6, 0, 14.4), Vector3(1.0, 0, 11), {"skate": true, "estrago": 1, "cara": "CANSADO"}), segura("bode", "lata", "cintura"),
		cam_de(Vector3(3.4, 1.0, 16.4), Vector3(0.1, 1.3, 12), Vector3(2.8, 0.9, 15.6), Vector3(0.2, 0.9, 12), 2.6, 58)], "preto")
	acao(2.8, [em(0.7, pose("zelador", "ajoelhado", 6.0)), em(1.2, pose("zelador", "caido", 5.0)), em(1.5, juntos([som("chefe_pancada", 0.0), treme(1.0), efeito("poeira", Vector3(1.0, 0.1, 11.6), 2.4)])), em(1.7, desce_do_skate("bode"))])
	acao(2.8, [poe_obj("vazia", Vector3(0.7, 0.1, 11.8), Vector3(0, 0, 90)), leva("vazia", [Vector3(-0.4, 0.1, 13.0), Vector3(-1.2, 0.1, 13.9)], 2.0, {"giro": Vector3(500, 0, 0), "facil": true}), cam_de(Vector3(1.0, 0.3, 14.6), Vector3(0.3, 0.2, 12.2), Vector3(0.6, 0.35, 15.4), Vector3(-1.1, 0.25, 13.9), 2.2, 46), som("lata_abrindo", -14.0, 1.5)])
	fala("bode", "O seu Waldemar nem gostava de refri.", [cam(Vector3(0.2, 1.4, 12.6), Vector3(-1.6, 1.35, 14.4), 0.0, 42), vira("bode", Vector3(0, 0, 13))])
	cena("pista", [poe_obj("caixa", Vector3(3.6, 0, 19.4), Vector3(0, 172, 0)), poe_obj("caixa2", Vector3(4.9, 0, 19.7), Vector3(0, 196, 0)), poe("bode", Vector3(2.0, 0, 15.6), Vector3(4, 0, 18.8), {"estrago": 1}), segura("bode", "lata", "cintura"), cam_de(Vector3(3.0, 1.5, 14.8), Vector3(4.0, 0.4, 19.4), Vector3(3.5, 0.9, 17.2), Vector3(3.8, 0.36, 19.4), 2.8, 46)])
	acao(2.8, [vai("bode", [Vector3(2.4, 0, 17.8)], 1.8), em(1.9, pose("bode", "agachado"))])
	fala("bode", "Pizzaria 24h. Glub Cola, trezentas caixas.", [cam(Vector3(4.2, 0.9, 19.7), Vector3(2.4, 0.85, 17.8), 0.0, 46), cara("bode", "CONCENTRADO")])
	acao(2.0, [poe("bode", Vector3(2.4, 0, 21.4), Vector3(20, 0, 23), {"skate": true, "estrago": 1, "cara": "RAIVA"}), segura("bode", "lata", "cintura"), rola("bode", [Vector3(8, 0, 23.0), Vector3(18, 0, 23.3)], 2.2, {"acelera": true}), cam_olha(Vector3(5.6, 0.6, 25.9), "bode", Vector3(0, 0.9, 0), 60), em(0.7, manobra("bode", "ollie", 0.8, 0.65))])
