extends RoteiroDeCutscene
## Depois da pizzaria: o Rei do Trânsito cai, o motorista zumbi arranca com o caminhão e a Rata se pendura atrás.


func escrever() -> void:
	lugar("pizzaria", "pizzaria", 0.46, {"luz": 1.8})
	turma(["bode", "rata", "corre"])
	chefe("rei", "rei_do_transito", "pizzaria", 0.8)
	lata()
	objeto("caminhao", PecasDeCena.caminhao)
	objeto("moto", PecasDeCena.moto)
	cena("pizzaria", [musica("tensao", 0.5), poe("rei", Vector3(0, 0, 36.0), Vector3(-2, 0, 30), {"pose": "engasga"}), sacode("rei", 1.4), poe("bode", Vector3(-2.4, 0, 31.4), Vector3(0, 0, 36), {"estrago": 1, "cara": "CANSADO"}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-3.8, 0, 32.6), Vector3(0, 0, 36), {}), poe("corre", Vector3(-1.0, 0, 30.4), Vector3(0, 0, 36), {"cara": "MEDO"}),
		poe_obj("caminhao", Vector3(15.0, 0, 33.4), Vector3(0, 90, 0)), poe_obj("moto", Vector3(-7.4, 0, 31.6), Vector3(0, 90, 0)), cam_de(Vector3(4.4, 1.1, 30.6), Vector3(-1.2, 1.4, 34.4), Vector3(4.0, 1.1, 30.2), Vector3(-1.2, 1.0, 34.2), 2.6, 62)], "preto")
	acao(2.8, [em(0.7, pose("rei", "ajoelhado", 6.0)), em(1.2, pose("rei", "caido", 5.0)), em(1.5, juntos([som("chefe_pancada", 0.0), treme(1.0), efeito("poeira", Vector3(0, 0.1, 36.6), 2.4)]))])
	fala("corre", "Venceu a habilitação dele.", [cam(Vector3(0.4, 1.5, 32.4), Vector3(-1.0, 1.35, 30.4), 0.0, 44), cara("corre", "CANSADO")])
	acao(2.4, [som("chefe_pancada", -3.0, 1.8), treme(0.4), cam_de(Vector3(23.6, 1.6, 30.4), Vector3(18.6, 1.9, 33.4), Vector3(22.8, 1.5, 30.8), Vector3(18.6, 2.1, 33.4), 1.4, 46), em(0.9, som("chefe_pancada", -1.0, 1.8)), em(1.2, leva("caminhao", Vector3(27, 0, 33.4), 2.6, {"acelera": true, "reto": true})), em(1.3, som("derrapada", -4.0))])
	fala("rata", "O CAMINHÃO!", [cam(Vector3(-2.2, 1.45, 33.7), Vector3(-3.8, 1.3, 32.6), 0.0, 46), vira("rata", Vector3(6, 0, 33.4)), cara("rata", "GRITO"), poe_obj("caminhao", Vector3(6.0, 0, 33.4), Vector3(0, 90, 0))])
	acao(2.8, [poe("rata", Vector3(-3.6, 0, 33.4), Vector3(10, 0, 33.4), {"skate": true, "cara": "CONCENTRADO"}), rola("rata", [Vector3(5.6, 0, 33.4)], 1.35), leva("caminhao", Vector3(28, 0, 33.4), 3.2, {"acelera": true, "reto": true}), cam_olha(Vector3(5.0, 1.2, 28.8), "rata", Vector3(0.6, 1.3, 0), 62), em(0.75, manobra("rata", "ollie", 1.0, 0.7)),
		em(1.35, juntos([poe("rata", Vector3(0.35, 0.62, -5.05), Vector3(0.35, 0.62, 5), {"em": "caminhao", "pose": "pendurado", "shape": "costas", "cara": "PROVOCANDO"}), som("impacto_grave", -2.0), treme(0.5)])), em(1.5, cam_olha(Vector3(1.6, 1.7, 29.4), "rata", Vector3(0.8, 1.0, 0), 58))])
	fala("bode", "Ela pegou carona no caminhão. Claro que pegou.", [cam(Vector3(-0.6, 1.5, 33.2), Vector3(-2.4, 1.35, 31.4), 0.0, 44), cara("bode", "MEDO"), vira("bode", Vector3(10, 0, 33.4)), vira("corre", Vector3(10, 0, 33.4))])
	acao(2.4, [poe("corre", Vector3(0, 0.34, -0.2), Vector3(0, 0.34, 5), {"em": "moto", "pose": "pilota", "shape": "costas", "cara": "GRITO"}), poe("bode", Vector3(-6.4, 0, 33.6), Vector3(20, 0, 33.6), {"skate": true, "estrago": 1, "cara": "RAIVA"}), segura("bode", "lata", "cintura"), leva("moto", Vector3(22, 0, 31.8), 2.4, {"reto": true, "acelera": true}), rola("bode", [Vector3(20, 0, 33.8)], 2.6, {"acelera": true}),
		cam_olha(Vector3(6.4, 0.7, 28.6), "bode", Vector3(0, 0.9, -0.6), 66), som("chefe_pancada", -6.0, 2.0)])
