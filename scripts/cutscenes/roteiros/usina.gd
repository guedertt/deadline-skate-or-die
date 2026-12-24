extends RoteiroDeCutscene
## 5 — INGREDIENTE SECRETO. Descem de skate por dentro do cano do parque e caem na linha de engarrafamento.
## Disfarçados no meio dos operários zumbis, veem o lixo da usina virar refri. O Tijolo já está lá, de
## uniforme: era esse o bico. Ele puxa a alavanca geral... e a Prensa acorda.

const V := 12.0
const UNIFORME := {"camisa": Color(0.92, 0.7, 0.14), "tipo_manga": 2, "estampa_camisa": 0, "calca": Color(0.3, 0.42, 0.36), "acessorios": ["capacete_obra", "munhequeira_e", "munhequeira_d"]}


func escrever() -> void:
	lugar("cano", "usina", 0.5, {"cenario": CenarioCano, "luz": 1.7, "cor_da_luz": Color(0.85, 1.0, 0.75)})
	lugar("fabrica", "usina", 0.5, {"cenario": CenarioFabrica, "luz": 1.2})
	turma(["bode", "rata", "corre", "marrom"])
	da_turma("tijolo", UNIFORME)
	zumbis("z", 9, "usina", ["comum"])
	chefe("prensa", "a_prensa", "usina", 1.25)
	lata()
	lata("lata_da_linha")
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("alavanca", PecasDeCena.alavanca)
	objeto("trilho", PecasDeCena.corrimao.bind(13.0, 0.5))
	for i in 2:
		objeto("cx%d" % i, PecasDeCena.caixote)
	_cano()
	_queda()
	_disfarce()
	_tijolo()
	_alavanca()


func _cano() -> void:
	cena("cano", [musica("perseguicao", 0.3), velocidade(V), poe("marrom", Vector3(0.3, 0, 2.2), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "PROVOCANDO", "estrago": 1}), segura("marrom", "guitarra", "costas"),
		poe("bode", Vector3(-0.5, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "CONCENTRADO", "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(0.7, 0, -1.8), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "FELIZ", "estrago": 1}),
		poe("corre", Vector3(-0.3, 0, -3.8), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "MEDO", "estrago": 1})], "preto")
	acao(3.4, [cam_segue("marrom", Vector3(-0.4, 0.7, 3.4), Vector3(0, 0.9, -1.4), 78), peixe(0.8), rola("marrom", [Vector3(1.6, 0.5, 2.2), Vector3(-0.6, 0, 2.4), Vector3(0.2, 0, 2.2)], 3.0, {"y": true}), em(0.4, manobra("bode", "kickflip", 0.9, 0.75)), em(1.6, manobra("marrom", "impossible", 0.8, 0.8)), em(2.3, manobra("rata", "heelflip", 0.9, 0.75))])
	fala("corre", "Por que todo cano dessa cidade é VERDE por dentro?", [peixe(0.0), cam_segue("corre", Vector3(0.9, 1.2, 2.2), Vector3(0, 1.2, 0), 52), cara("corre", "MEDO")])
	fala("marrom", "Prende a respiração e rema!", [cam_segue("marrom", Vector3(0.9, 1.2, 2.3), Vector3(-0.2, 1.2, 0), 50)])
	acao(4.2, [cam_segue("bode", Vector3(1.9, 0.9, 2.0), Vector3(0, 1.0, 0), 64), passa("trilho", -0.5, 0.0, 1.7), em(0.9, grinda("bode", "smith_grind", "trilho", 0.9)), em(2.4, cam_segue("rata", Vector3(0.2, 1.8, -3.2), Vector3(0, 0.9, 4), 72)), em(2.2, passa("cx0", 0.7, 0.0, 1.0)), em(2.8, manobra("rata", "kickflip", 1.2, 0.8)),
		em(2.6, passa("cx1", -0.3, 0.0, 1.1)), em(3.3, manobra("corre", "ollie", 1.2, 0.8))])


func _queda() -> void:
	var b := CenarioFabrica.BOCA
	var caem := []
	var ordem := ["marrom", "bode", "rata", "corre"]
	var destinos := [Vector3(-9.6, 0, -13.4), Vector3(-8.0, 0, -13.8), Vector3(-6.6, 0, -13.2), Vector3(-7.4, 0, -15.0)]
	for i in 4:
		caem.append(poe(ordem[i], b + Vector3(0, -1.3, -0.4), Vector3(-8, 0, 0), {"skate": true, "chao": false, "cara": "GRITO", "estrago": 2 if i == 1 else 1}))
		caem.append(tira(ordem[i]))
		caem.append(em(0.25 + i * 0.4, juntos([poe(ordem[i], b + Vector3(0, -1.3, 0.4), Vector3(-8, 0, 0), {"skate": true, "chao": false, "cara": "GRITO", "estrago": 2 if i == 1 else 1}), manobra(ordem[i], "ollie", 0.4, 0.7),
			rola(ordem[i], [Vector3(-8, 2.2, -19), Vector3(-8, 0.7, -17), destinos[i]], 1.2, {"y": true})])))
	cena("fabrica", [velocidade(0.0), musica("tensao", 0.5), segura("bode", "lata", "cintura"), segura("marrom", "guitarra", "costas"), cam_de(Vector3(-3.2, 1.2, -11.0), Vector3(-8, 2.0, -19), Vector3(-4.0, 1.3, -10.2), Vector3(-8, 1.2, -15), 3.0, 60)], "seco")
	acao(3.0, caem + [em(0.9, som("impacto_grave", -6.0)), em(1.3, som("impacto_grave", -6.0, 1.1)), em(1.7, som("impacto_grave", -6.0, 0.9)), em(2.1, som("queda", -4.0)), em(0.9, efeito("poeira", Vector3(-8, 0.6, -17), 2.0))])
	quadro("INGREDIENTE SECRETO", "o cano do parque dava aqui.", 2.2)


func _operarios() -> Array:
	var lista := []
	var onde := [Vector3(-2.7, 0, -8), Vector3(-2.7, 0, -4.6), Vector3(-2.7, 0, 1.5), Vector3(-2.7, 0, 5), Vector3(2.7, 0, -9), Vector3(2.7, 0, 1), Vector3(2.7, 0, 5.4), Vector3(6.6, 0, -6), Vector3(-7.4, 0, 8)]
	for i in 9:
		lista.append(poe("z%d" % i, onde[i], onde[i] + Vector3(-2 if onde[i].x < 0 else 2, 0, 0), {"chao": false}))
	return lista


func _disfarce() -> void:
	cena("fabrica", _operarios() + [poe("bode", Vector3(-0.4, 0, -13), Vector3(0, 0, 0), {"chao": false, "estrago": 2, "pose": "disfarce"}), segura("bode", "lata", "cintura"), poe("rata", Vector3(0.6, 0, -14.4), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce"}),
		poe("marrom", Vector3(-0.5, 0, -15.8), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce", "cara": "PROVOCANDO"}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(0.5, 0, -17.2), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce", "cara": "MEDO"})])
	acao(3.6, [vai("bode", [Vector3(-0.3, 0, -7.2)], 7.0), vai("rata", [Vector3(0.6, 0, -8.6)], 7.0), vai("marrom", [Vector3(-0.4, 0, -10.0)], 7.0), vai("corre", [Vector3(0.5, 0, -11.4)], 7.0), cam_de(Vector3(1.9, 4.6, -1.0), Vector3(-0.4, 0.9, -11), Vector3(1.3, 2.2, -4.0), Vector3(-0.2, 1.1, -11), 3.6, 56), som("zumbi_gemido", -14.0), em(1.8, som("chefe_pancada", -14.0, 1.7))])
	fala("rata", "Anda torto e não pisca.", [cam_segue("rata", Vector3(0.8, 1.35, 1.7), Vector3(-0.1, 1.25, 0), 48), cara("rata", "CONCENTRADO")])
	fala("marrom", "Eu ando assim toda segunda.", [cam_segue("marrom", Vector3(-1.3, 1.4, 1.6), Vector3(0.1, 1.3, 0), 46)])
	acao(3.4, [olha(["bode", "rata", "marrom", "corre"], Vector3(-11, 3.4, -3)), cam_de(Vector3(-6.2, 2.0, -6.4), Vector3(-12, 4.8, -3), Vector3(-6.6, 2.0, -6.0), Vector3(-11, 3.0, -3), 3.2, 58), em(0.9, som("cuspe", -4.0, 0.6)), em(1.6, efeito("glub", Vector3(-11, 3.6, -3), 1.2)), em(2.4, efeito("glub", Vector3(-11, 3.6, -3), 0.8))])
	acao(2.2, [cam_de(Vector3(-6.0, 1.7, 2.6), Vector3(-4.2, 1.1, 0.2), Vector3(-6.0, 1.6, 4.0), Vector3(-4.2, 1.1, 1.6), 2.2, 46), som("lata_abrindo", -10.0, 1.3), em(0.7, som("lata_abrindo", -10.0, 1.4)), em(1.4, som("lata_abrindo", -10.0, 1.35))])
	fala("corre", "O lixo da usina entra ali. E sai... na latinha?", [cam(Vector3(1.6, 1.6, -9.0), Vector3(0.5, 1.4, -11.4), 0.0, 44), cara("corre", "MEDO"), olha(["bode", "rata", "marrom", "corre"], null)])
	fala("bode", "Ingrediente secreto é não ter ingrediente.", [cam(Vector3(0.9, 1.55, -5.2), Vector3(-0.3, 1.4, -7.2), 0.0, 42), cara("bode", "RAIVA"), segura("bode", "lata"), pose("bode", "lata_na_mao")])


func _tijolo() -> void:
	acao(2.4, [volume_da_musica(-22.0, 0.3), poe("tijolo", Vector3(2.5, 0, -3.2), Vector3(-0.3, 0, -7.2), {"chao": false, "shape": "costas"}), vai("tijolo", [Vector3(0.7, 0, -5.8)], 1.7), cam_de(Vector3(2.0, 1.2, -9.8), Vector3(0.5, 1.4, -5), Vector3(1.8, 1.2, -9.4), Vector3(0.4, 1.5, -5.6), 2.0, 48), som("chefe_pancada", -10.0), em(0.7, som("chefe_pancada", -8.0)),
		em(1.4, som("chefe_pancada", -6.0)), em(1.3, cara("bode", "MEDO")), em(1.3, pose("bode", "susto"))])
	fala("tijolo", "Falei que o serviço era estranho.", [cam(Vector3(1.0, 1.55, -8.3), Vector3(0.6, 1.55, -5.8), 0.0, 40), pose("tijolo", "cruza"), pose("bode", "")])
	fala("bode", "TIJOLO! Tu trabalha AQUI?", [cam(Vector3(-1.0, 1.6, -4.9), Vector3(-0.2, 1.4, -7.2), 0.0, 42), pose("bode", ""), segura("bode", "lata", "cintura"), cara("bode", "FELIZ")])
	fala("tijolo", "Era o primeiro dia. Tem vale-refri. Não peguei.", [cam(Vector3(1.1, 1.6, -7.9), Vector3(0.65, 1.55, -5.8), 0.0, 40)])
	fala("marrom", "E como desliga essa porcaria?", [cam(Vector3(-1.8, 1.55, -8.3), Vector3(-0.4, 1.4, -10.0), 0.0, 46), cara("marrom", "RAIVA")])


func _alavanca() -> void:
	var a := CenarioFabrica.LUGAR_DA_ALAVANCA
	cena("fabrica", _operarios() + [poe_obj("alavanca", a, Vector3(0, 180, 0)), poe("tijolo", a + Vector3(0, 0, -3.4), a, {"chao": false, "cara": "CONCENTRADO"}), poe("bode", Vector3(-0.6, 0, 11.4), a, {"chao": false, "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-1.4, 0, 12.6), a, {"chao": false, "estrago": 1}),
		poe("marrom", Vector3(3.6, 0, 11.6), a, {"chao": false, "estrago": 1}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(4.6, 0, 12.8), a, {"chao": false, "estrago": 1, "cara": "MEDO"}), poe("prensa", Vector3(-1.8, 0, 20.4), Vector3(-1, 0, 10), {"chao": false}), pose("prensa", "ajoelhado"),
		cam_de(Vector3(4.6, 2.4, 20.0), Vector3(1.4, 1.2, 14), Vector3(3.8, 2.0, 19.2), Vector3(1.4, 1.3, 14.6), 2.2, 56)])
	acao(2.0, [vai("tijolo", [a + Vector3(0, 0, -0.85)], 1.5)])
	fala("tijolo", "Assim.", [cam(Vector3(0.2, 1.7, 17.6), Vector3(1.6, 1.5, 15.4), 0.0, 40), pose("tijolo", "puxa")])
	acao(2.8, [cam_de(Vector3(3.6, 1.3, 14.6), Vector3(1.6, 1.2, 16), Vector3(3.4, 1.2, 14.9), Vector3(1.6, 1.0, 16), 1.0, 46), em(0.3, chama(_baixar)), em(0.3, sacode("tijolo", 1.2)), em(0.85, juntos([som("chefe_pancada", 0.0), treme(0.9), sacode("tijolo", 0.0), pose("tijolo", ""), chama(_parar_a_fabrica), musica("", 0.2), efeito("faiscas", a + Vector3(0, 1.0, 0), 1.4)])),
		em(1.2, cam(Vector3(5.6, 5.2, 14), Vector3(-2, 0.8, -4), 0.0, 60)), em(1.3, som("bufada", -4.0, 0.5))])
	fala("corre", "Parou! Cinco estrelas! Podemos ir?", [cam(Vector3(3.2, 1.5, 15.2), Vector3(4.5, 1.35, 12.8), 0.0, 44), cara("corre", "FELIZ"), pose("corre", "comemora")])
	acao(3.6, [cam_de(Vector3(-0.2, 0.8, 13.4), Vector3(-1.8, 1.2, 20.4), Vector3(-0.4, 0.6, 12.6), Vector3(-1.6, 3.0, 19.4), 2.6, 62), em(0.5, juntos([som("chefe_pancada", -3.0), treme(0.6), pose("prensa", "", 3.0)])), em(1.5, juntos([som("chefe_pancada", 0.0), treme(1.0), clarao(Color(1.0, 0.45, 0.15), 0.4), som("sirene", -6.0), vai("prensa", [Vector3(-1.4, 0, 18.4)], 1.8)])),
		em(2.6, juntos([som("chefe_rugido", 0.0), treme(1.4), musica("chefe", 0.1)]))])
	fala("tijolo", "É o meu chefe.", [cam(Vector3(0.0, 1.5, 17.2), Vector3(1.7, 1.55, 15.0), 0.0, 40), vira("tijolo", "prensa"), cara("tijolo", "NORMAL"), pose("corre", ""), cara(["corre", "bode", "rata", "marrom"], "MEDO")])
	fala("bode", "Então pede as contas.", [cam(Vector3(0.6, 1.4, 13.6), Vector3(-0.7, 1.4, 11.4), 0.0, 44), cara("bode", "PROVOCANDO"), vira("bode", "prensa")])


func _baixar() -> void:
	var cabo := c.objeto("alavanca").find_child("Cabo", true, false) as Node3D
	var tween := c.create_tween()
	tween.tween_property(cabo, "rotation:x", cabo.rotation.x + 1.5, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)


func _parar_a_fabrica() -> void:
	(c.lugar_atual.cenario as CenarioFabrica).ligada = false
