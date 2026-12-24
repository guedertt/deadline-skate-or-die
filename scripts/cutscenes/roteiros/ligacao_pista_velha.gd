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
		cam_de(Vector3(3.4, 1.0, 16.4), Vector3(0.1, 1.3, 12), Vector3(2.8, 0.9, 15.6), Vector3(0.2, 0.9, 12), 1.8, 58)], "preto")
	acao(1.8, [em(0.3, pose("zelador", "ajoelhado", 6.0)), em(0.7, juntos([pose("zelador", "caido", 5.0), larga_arma("zelador")])), em(1.0, juntos([som("chefe_pancada", 0.0), treme(1.0), efeito("poeira", Vector3(1.0, 0.1, 11.6), 2.4)])), em(1.2, desce_do_skate("bode"))])
	# A lata vazia rola do bolso dele até o endereço.
	fala("bode", "O seu Waldemar nem gostava de refri.", [cam_de(Vector3(0.4, 0.9, 12.4), Vector3(-1.5, 1.1, 14.4), Vector3(0.2, 1.3, 12.6), Vector3(-1.6, 1.3, 14.4), 1.6, 46), poe_obj("vazia", Vector3(0.5, 0.1, 12.0), Vector3(0, 0, 90)), leva("vazia", [Vector3(-0.6, 0.1, 13.2), Vector3(-1.1, 0.1, 13.8)], 1.4, {"giro": Vector3(500, 0, 0), "facil": true}), som("lata_abrindo", -14.0, 1.5), olha("bode", "vazia"), em(1.3, pose("bode", "agachado"))])
	cena("pista", [poe_obj("caixa", Vector3(3.6, 0, 19.4), Vector3(0, 172, 0)), poe_obj("caixa2", Vector3(4.9, 0, 19.7), Vector3(0, 196, 0)), poe("bode", Vector3(0.6, 0, 16.4), Vector3(4, 0, 18.8), {"skate": true, "estrago": 1, "cara": "CONCENTRADO"}), segura("bode", "lata", "cintura"), cam_de(Vector3(3.2, 1.2, 15.8), Vector3(3.9, 0.4, 19.4), Vector3(3.5, 0.9, 17.4), Vector3(3.8, 0.36, 19.4), 1.6, 46)])
	acao(1.7, [rola("bode", [Vector3(2.5, 0, 18.0)], 1.6, {"facil": true})])
	fala("bode", "Pizzaria 24h. TREZENTAS caixas?!", [desce_do_skate("bode"), vira("bode", Vector3(3.6, 0, 19.4)), cam(Vector3(4.9, 1.4, 20.6), Vector3(2.7, 1.15, 18.1), 0.0, 46), em(0.4, cara("bode", "MEDO")), em(0.3, pose("bode", "agachado"))])
	acao(1.6, [poe("bode", Vector3(4.4, 0, 22.2), Vector3(20, 0, 23), {"skate": true, "estrago": 1, "cara": "RAIVA"}), segura("bode", "lata", "cintura"), rola("bode", [Vector3(9, 0, 23.0), Vector3(18, 0, 23.3)], 1.7, {"acelera": true}), cam_olha(Vector3(6.4, 0.6, 25.9), "bode", Vector3(0, 0.9, 0), 60), em(0.4, manobra("bode", "ollie", 0.8, 0.65))])
