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
	acao(1.9, [som("chefe_rugido", -4.0, 0.7), sacode("mae", 1.6), em(0.5, vai("mae", [Vector3(-60, -7.0, 11.6)], 0.6, {"y": true})), em(1.0, juntos([som("chefe_pancada", 0.0), treme(1.4), efeito("poeira", Vector3(-59, -4.8, 12), 3.0), efeito("fumaca", Vector3(-60, -3.4, 12), 1.0), sacode("mae", 0.0)]))])
	acao(1.6, [tira("mae"), poe_obj("nota", Vector3(-57.0, -2.2, 11.8), Vector3(-60, 60, 10)), leva("nota", [Vector3(-55.0, -3.2, 12.8), Vector3(-53.4, -4.0, 11.4), Vector3(-51.5, -3.7, 11.4)], 1.5, {"giro": Vector3(40, 260, 60)}), cam_olha(Vector3(-50.2, -4.2, 9.4), "nota", Vector3.ZERO, 48), som("folha", -4.0)])
	acao(2.2, [poe_obj("nota", Vector3(-55, -3.4, 12), Vector3(-6, 0, 3)), cam_de(Vector3(-55, -3.38, 13.3), Vector3(-55, -3.4, 12), Vector3(-54.98, -3.38, 13.1), Vector3(-55, -3.4, 12), 2.2, 50), som("folha", -10.0, 1.2)])
	fala("corre", "A Marrom vai tocar NESSA festa!", [tira_obj("nota"), cam(Vector3(-51.7, -3.5, 14.7), Vector3(-50.0, -3.5, 13.8), 0.0, 50), cara("corre", "GRITO"), em(0.2, vira("corre", "bode")), pose("corre", "susto")])
	fala("bode", "E pagam em refri.", [cam(Vector3(-50.0, -3.5, 12.8), Vector3(-51.4, -3.6, 12.4), 0.0, 44), cara("bode", "MEDO"), em(0.2, vira("bode", "corre"))])
	acao(1.3, [sobe_no_skate("bode"), sobe_no_skate("rata"), sobe_no_skate("corre"), em(0.05, rola("bode", [Vector3(-38, -5, 12.6)], 1.7, {"acelera": true})), em(0.1, rola("rata", [Vector3(-38, -5, 11)], 1.7, {"acelera": true})), em(0.15, rola("corre", [Vector3(-38, -5, 14)], 1.7, {"acelera": true})), cam_de(Vector3(-54.6, -4.4, 12.2), Vector3(-46, -4, 12.4), Vector3(-54.0, -4.4, 12.2), Vector3(-42, -4, 12.4), 1.3, 56)])


func _sem_trem() -> void:
	for no in c.lugar_atual.pista.find_children("*", "TremDaLinha", true, false):
		(no as TremDaLinha).agendar(900.0)
