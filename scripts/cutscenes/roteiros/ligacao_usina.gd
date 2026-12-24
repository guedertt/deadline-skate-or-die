extends RoteiroDeCutscene
## Depois da usina: a Prensa cai em cima do painel, a sirene toca, a contagem começa. Corram.


func escrever() -> void:
	lugar("fabrica", "usina", 0.56, {"cenario": CenarioFabrica, "luz": 1.3})
	turma(["bode", "rata", "corre", "marrom"])
	da_turma("tijolo", {"camisa": Color(0.92, 0.7, 0.14), "tipo_manga": 2, "estampa_camisa": 0, "calca": Color(0.3, 0.42, 0.36), "acessorios": ["munhequeira_e", "munhequeira_d"]})
	chefe("prensa", "a_prensa", "usina", 1.25)
	lata()
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("alavanca", PecasDeCena.alavanca)
	var a := CenarioFabrica.LUGAR_DA_ALAVANCA
	cena("fabrica", [musica("tensao", 0.4), chama(_parada), poe_obj("alavanca", a, Vector3(0, 180, 0)), poe("prensa", a + Vector3(-1.8, 0, 1.4), Vector3(0, 0, 8), {"chao": false, "pose": "engasga"}), sacode("prensa", 1.8), poe("bode", Vector3(-1.4, 0, 9.0), a, {"chao": false, "estrago": 2, "cara": "CANSADO"}), segura("bode", "lata", "cintura"), poe("tijolo", Vector3(0.6, 0, 9.4), a, {"chao": false, "estrago": 2}),
		poe("rata", Vector3(-2.4, 0, 8.0), a, {"chao": false, "estrago": 1}), poe("marrom", Vector3(1.8, 0, 8.2), a, {"chao": false, "estrago": 1}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(0.2, 0, 7.4), a, {"chao": false, "estrago": 1, "cara": "MEDO"}), cam_de(Vector3(-2.6, 1.2, 11.0), Vector3(0.6, 1.6, 17), Vector3(-2.2, 1.2, 11.6), Vector3(1.0, 1.0, 16.6), 2.6, 56)], "preto")
	acao(3.0, [em(0.7, vira("prensa", a)), em(1.1, pose("prensa", "caido", 5.0)), em(1.1, vai("prensa", [a + Vector3(-0.6, 0, 0.6)], 0.5)), em(1.5, juntos([som("chefe_pancada", 0.0), som("explosao", -6.0), treme(1.6), efeito("faiscas", a + Vector3(0, 1.0, 0), 3.0), efeito("fumaca", a + Vector3(0, 1.2, 0), 1.2), clarao(Color(1.0, 0.5, 0.2), 0.4), tira_obj("alavanca")])), em(2.1, som("sirene", -3.0))])
	fala("alto_falante", "ATENÇÃO, COLABORADOR. EXPLOSÃO EM DEZ. NOVE. BOM DESCANSO.", [cam_de(Vector3(0, 1.4, 14.6), Vector3(0, 5.2, 21.6), Vector3(0, 1.6, 15.0), Vector3(0, 5.4, 21.6), 4.0, 60), musica("perseguicao", 0.6), volume_da_musica(-10.0)])
	fala("tijolo", "Era só puxar a alavanca.", [cam(Vector3(-0.6, 1.6, 11.6), Vector3(0.6, 1.6, 9.4), 0.0, 40), cara("tijolo", "NORMAL"), vira("tijolo", Vector3(-1.0, 0, 12.6))])
	fala("corre", "OITO! ELE PULOU O OITO!", [cam(Vector3(-0.35, 1.65, 9.0), Vector3(0.2, 1.52, 7.4), 0.0, 50), cara("corre", "GRITO"), pose("corre", "susto")])
	var correm := []
	for quem: String in ["bode", "rata", "marrom", "corre", "tijolo"]:
		correm.append(sobe_no_skate(quem))
		correm.append(cara(quem, "GRITO"))
	var i := 0
	for quem: String in ["corre", "marrom", "rata", "bode", "tijolo"]:
		correm.append(em(0.25 + i * 0.12, rola(quem, [Vector3(-1.0 + (i % 3) * 1.0, 0, -4), Vector3(-1.0 + (i % 3) * 1.0, 0, -17)], 2.6)))
		i += 1
	acao(3.4, [volume_da_musica(0.0, 0.2)] + correm + [cam(Vector3(1.4, 0.7, -8.5), Vector3(-0.2, 1.2, 8), 0.0, 60), em(0.9, juntos([efeito("explosao", Vector3(-10, 2, 8), 1.6), treme(1.2)])), em(1.7, juntos([efeito("explosao", Vector3(9, 2, 4), 1.8), treme(1.3)])), em(2.3, juntos([efeito("explosao", Vector3(0, 2, 10), 2.2), treme(1.6), clarao(Color(1.0, 0.7, 0.3), 0.8)]))])


func _parada() -> void:
	(c.lugar_atual.cenario as CenarioFabrica).ligada = false
