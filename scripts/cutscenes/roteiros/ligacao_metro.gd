extends RoteiroDeCutscene
## Depois do metrô: a Mãe do Metrô desaba e, no meio da carga, aparece a nota de entrega da festa.


func escrever() -> void:
	lugar("metro", "metro", 0.46, {"luz": 2.4})
	turma(["bode", "rata", "corre"])
	chefe("mae", "mae_do_metro", "metro", 0.8)
	lata()
	objeto("nota", PecasDeCena.papel.bind("NOTA DE ENTREGA\n\nGLUB PARK\nHOJE\nFESTA DE LANÇAMENTO\nTUDO DE GRAÇA", Vector2(0.72, 0.9), 17))
	cena("metro", [musica("tensao", 0.5), chama(_sem_trem), poe("mae", Vector3(-60, -5.0, 11.6), Vector3(-50, -5, 12), {"chao": false}), poe("bode", Vector3(-51.4, -5, 12.4), Vector3(-60, -5, 12), {"estrago": 1, "cara": "CANSADO"}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-50.6, -5, 11.0), Vector3(-60, -5, 12), {"estrago": 1}),
		poe("corre", Vector3(-50.0, -5, 13.8), Vector3(-60, -5, 12), {"cara": "MEDO"}), cam_de(Vector3(-49.0, -3.4, 10.0), Vector3(-60, -3.6, 12), Vector3(-49.6, -3.6, 10.2), Vector3(-60, -4.2, 12), 2.8, 60)], "preto")
	acao(3.0, [som("chefe_rugido", -4.0, 0.7), sacode("mae", 1.6), em(1.0, vai("mae", [Vector3(-60, -7.0, 11.6)], 0.6, {"y": true})), em(1.5, juntos([som("chefe_pancada", 0.0), treme(1.4), efeito("poeira", Vector3(-59, -4.8, 12), 3.0), efeito("fumaca", Vector3(-60, -3.4, 12), 1.0), sacode("mae", 0.0)]))])
	acao(2.6, [poe_obj("nota", Vector3(-57.0, -2.2, 11.8), Vector3(-60, 60, 10)), leva("nota", [Vector3(-55.0, -3.2, 12.8), Vector3(-53.4, -4.0, 11.4), Vector3(-52.3, -4.9, 12.0)], 2.4, {"giro": Vector3(40, 260, 60)}), cam_olha(Vector3(-50.2, -4.4, 9.8), "nota", Vector3.ZERO, 46), som("folha", -4.0)])
	fala("rata", "Nota de entrega. A próxima parada do refri.", [cam(Vector3(-52.6, -3.5, 10.0), Vector3(-50.9, -3.7, 11.4), 0.0, 46), segura("rata", "nota"), pose("rata", "lata_na_mao"), tira("mae")])
	acao(3.0, [poe_obj("nota", Vector3(-55, -3.4, 12), Vector3(-6, 0, 3)), cam_de(Vector3(-55, -3.38, 13.35), Vector3(-55, -3.4, 12), Vector3(-54.98, -3.38, 13.15), Vector3(-55, -3.4, 12), 3.0, 50), som("folha", -10.0, 1.2)])
	fala("corre", "Festa de lançamento? Hoje? A Marrom vai tocar numa FESTA hoje.", [tira_obj("nota"), pose("rata", ""), cam(Vector3(-51.5, -3.5, 14.6), Vector3(-50.0, -3.65, 13.8), 0.0, 44), cara("corre", "MEDO"), vira("corre", "bode")])
	fala("bode", "Pagam em refri.", [cam(Vector3(-50.0, -3.5, 12.8), Vector3(-51.4, -3.6, 12.4), 0.0, 44), cara("bode", "MEDO"), vira("bode", "corre")])
	acao(1.8, [sobe_no_skate("bode"), sobe_no_skate("rata"), sobe_no_skate("corre"), em(0.2, rola("bode", [Vector3(-38, -5, 12.6)], 2.2, {"acelera": true})), em(0.3, rola("rata", [Vector3(-38, -5, 11)], 2.2, {"acelera": true})), em(0.4, rola("corre", [Vector3(-38, -5, 14)], 2.2, {"acelera": true})), cam_de(Vector3(-54.6, -4.4, 12.2), Vector3(-46, -4, 12.4), Vector3(-54.0, -4.4, 12.2), Vector3(-42, -4, 12.4), 1.8, 56)])


func _sem_trem() -> void:
	for no in c.lugar_atual.pista.find_children("*", "TremDaLinha", true, false):
		(no as TremDaLinha).agendar(900.0)
