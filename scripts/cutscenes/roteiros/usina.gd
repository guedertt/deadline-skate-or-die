extends RoteiroDeCutscene
## 5 — INGREDIENTE SECRETO. Pelo cano do parque até a linha de engarrafamento. A receita se explica sozinha: lixo, tonel,
## latinha. Disfarçados no meio dos operários, eles quase conseguem: o celular do Corre toca. O Bode manda o shape rolando
## sozinho para chamar a atenção, e o shape para na bota do Tijolo: era esse o bico. Ele puxa a alavanca e a Prensa acorda.

const V := 12.0
const ONDE_TRABALHAM: Array[Vector3] = [Vector3(-2.7, 0, -8), Vector3(-2.7, 0, -4.6), Vector3(-2.7, 0, 1.5), Vector3(-2.7, 0, 5), Vector3(2.7, 0, -9), Vector3(2.7, 0, 1), Vector3(2.7, 0, 5.4), Vector3(6.6, 0, -6), Vector3(-7.4, 0, 8)]
const UNIFORME := {"camisa": Color(0.92, 0.7, 0.14), "tipo_manga": 2, "estampa_camisa": 0, "calca": Color(0.3, 0.42, 0.36), "acessorios": ["capacete_obra", "munhequeira_e", "munhequeira_d"]}


func escrever() -> void:
	lugar("cano", "usina", 0.5, {"cenario": CenarioCano, "luz": 1.7, "cor_da_luz": Color(0.85, 1.0, 0.75)})
	lugar("fabrica", "usina", 0.5, {"cenario": CenarioFabrica, "luz": 1.2})
	turma(["bode", "rata", "corre", "marrom"])
	da_turma("tijolo", UNIFORME)
	zumbis("z", 9, "usina", ["comum"])
	chefe("prensa", "a_prensa", "usina", 1.25)
	lata()
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("alavanca", PecasDeCena.alavanca)
	objeto("trilho", PecasDeCena.corrimao.bind(13.0, 0.5))
	objeto("shape", func() -> Node3D: return ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas()))
	_cano()
	_queda()
	_a_receita()
	_disfarce()
	_tijolo()
	_alavanca()


func _cano() -> void:
	cena("cano", [musica("perseguicao", 0.3), velocidade(V), poe("marrom", Vector3(0.3, 0, 2.2), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "PROVOCANDO", "estrago": 1}), segura("marrom", "guitarra", "costas"),
		poe("bode", Vector3(-0.5, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "CONCENTRADO", "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(0.7, 0, -1.8), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "FELIZ", "estrago": 1}),
		poe("corre", Vector3(-0.3, 0, -3.8), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "MEDO", "estrago": 1})], "preto")
	acao(2.6, [cam_segue("marrom", Vector3(-0.4, 0.7, 3.4), Vector3(0, 0.9, -1.4), 78), peixe(0.8), rola("marrom", [Vector3(1.6, 0.5, 2.2), Vector3(-0.6, 0, 2.4), Vector3(0.2, 0, 2.2)], 2.6, {"y": true}), em(0.3, manobra("bode", "kickflip", 0.9, 0.75)), em(1.2, manobra("marrom", "impossible", 0.8, 0.8)), em(1.7, manobra("rata", "heelflip", 0.9, 0.75))])
	acao(3.8, [peixe(0.0), cam_segue("bode", Vector3(1.9, 0.9, 2.0), Vector3(0, 1.0, 0), 64), passa("trilho", -0.5, 0.0, 1.5), em(0.7, grinda("bode", "smith_grind", "trilho", 0.9)), em(0.9, cara("corre", "GRITO")), em(2.0, cam_segue("rata", Vector3(0.2, 1.8, -3.2), Vector3(0, 0.9, 4), 72)), em(2.2, manobra("corre", "ollie", 0.8, 0.7)), em(2.5, manobra("rata", "kickflip", 1.1, 0.8))])


func _queda() -> void:
	var b := CenarioFabrica.BOCA
	var caem := []
	var ordem := ["marrom", "bode", "rata", "corre"]
	var destinos := [Vector3(-9.6, 0, -13.4), Vector3(-8.0, 0, -13.8), Vector3(-6.6, 0, -13.2), Vector3(-7.4, 0, -15.0)]
	for i in 4:
		caem.append(poe(ordem[i], b + Vector3(0, -1.3, -0.4), Vector3(-8, 0, 0), {"skate": true, "chao": false, "cara": "GRITO", "estrago": 2 if i == 1 else 1}))
		caem.append(tira(ordem[i]))
		caem.append(em(0.1 + i * 0.3, juntos([poe(ordem[i], b + Vector3(0, -1.3, 0.4), Vector3(-8, 0, 0), {"skate": true, "chao": false, "cara": "GRITO", "estrago": 2 if i == 1 else 1}), manobra(ordem[i], "ollie", 0.4, 0.7),
			rola(ordem[i], [Vector3(-8, 2.2, -19), Vector3(-8, 0.7, -17), destinos[i]], 1.1, {"y": true})])))
	cena("fabrica", [velocidade(0.0), musica("tensao", 0.5), segura("bode", "lata", "cintura"), segura("marrom", "guitarra", "costas"), cam_de(Vector3(-3.2, 1.2, -11.0), Vector3(-8, 2.0, -19), Vector3(-4.0, 1.3, -10.2), Vector3(-8, 1.2, -15), 2.3, 60)], "seco")
	acao(2.3, caem + [em(0.7, som("impacto_grave", -6.0)), em(1.0, som("impacto_grave", -6.0, 1.1)), em(1.3, som("impacto_grave", -6.0, 0.9)), em(1.6, som("queda", -4.0)), em(0.7, efeito("poeira", Vector3(-8, 0.6, -17), 2.0))])
	quadro("INGREDIENTE SECRETO", "o cano do parque dava aqui.", 2.0)


## Sem uma palavra: o barril de lixo cai no tonel, a gosma desce para a máquina e a lata sai pronta na esteira.
func _a_receita() -> void:
	cena("fabrica", _operarios() + [cam_de(Vector3(-6.2, 2.6, -6.6), Vector3(-13, 6.4, -3), Vector3(-6.8, 2.4, -5.8), Vector3(-11, 3.0, -3), 1.6, 58)])
	acao(1.7, [em(0.4, som("cuspe", -8.0, 0.6)), em(0.9, efeito("glub", Vector3(-11, 3.6, -3), 1.2)), em(1.3, efeito("glub", Vector3(-11, 3.6, -3), 0.8))])
	acao(2.9, [em(0.1, som("lata_abrindo", -12.0, 1.3)), em(0.2, efeito("glub", Vector3(-4.2, 1.5, -0.6), 0.3)),
		cam_de(Vector3(-5.8, 1.6, 0.4), Vector3(-4.2, 1.1, -1.2), Vector3(-5.5, 1.3, 3.0), Vector3(-4.2, 1.08, 1.5), 2.9, 42), em(1.0, som("lata_abrindo", -12.0, 1.4)), em(1.9, som("lata_abrindo", -12.0, 1.35))])


func _operarios() -> Array:
	var lista := []
	for i in 9:
		lista.append(poe("z%d" % i, ONDE_TRABALHAM[i], ONDE_TRABALHAM[i] + Vector3(-2 if ONDE_TRABALHAM[i].x < 0 else 2, 0, 0), {"chao": false}))
	return lista


## O disfarce, o celular que toca na hora errada e o skate que salva todo mundo.
func _disfarce() -> void:
	cena("fabrica", _operarios() + [poe("bode", Vector3(-0.4, 0, -10.6), Vector3(0, 0, 0), {"chao": false, "estrago": 2, "pose": "disfarce"}), segura("bode", "lata", "cintura"), poe("rata", Vector3(0.6, 0, -12.0), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce"}),
		poe("marrom", Vector3(-0.5, 0, -13.4), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce", "cara": "PROVOCANDO"}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(0.5, 0, -14.8), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce", "cara": "MEDO"})])
	fala("rata", "Anda torto e não pisca.", [vai("bode", [Vector3(-0.3, 0, -5.6)], 6.0), vai("rata", [Vector3(0.6, 0, -7.0)], 6.0), vai("marrom", [Vector3(-0.4, 0, -8.4)], 6.0), vai("corre", [Vector3(0.5, 0, -9.8)], 6.0), cam_segue("rata", Vector3(0.9, 1.5, 2.3), Vector3(-0.1, 1.2, -0.8), 52), cara("rata", "CONCENTRADO")])
	fala("marrom", "Eu ando assim toda segunda.", [cam_segue("marrom", Vector3(-1.2, 1.4, 1.7), Vector3(0.1, 1.3, 0), 46), sacode("marrom", 0.3)])
	# Um operário para e cheira o Corre. Silêncio. O celular toca.
	acao(2.8, [volume_da_musica(-30.0, 0.3), para("bode"), para("rata"), poe("marrom", Vector3(-1.5, 0, -5.6), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce"}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(0.5, 0, -9.8), Vector3(0, 0, 0), {"chao": false, "estrago": 1, "pose": "disfarce", "cara": "MEDO"}), poe("z4", Vector3(2.5, 0, -9.3), Vector3(0.5, 0, -9.8), {"chao": false}), vai("z4", [Vector3(1.35, 0, -9.6)], 1.2), cam_de(Vector3(-0.9, 1.5, -7.9), Vector3(0.8, 1.35, -9.8), Vector3(-0.5, 1.45, -8.2), Vector3(0.8, 1.4, -9.8), 1.6, 42),
		em(0.9, som("zumbi_gemido", -12.0, 1.3)), em(1.7, juntos([som("toque_celular", -3.0), cara("corre", "GRITO"), sacode("corre", 0.8)])), em(1.9, cam(Vector3(0.6, 4.4, -13.6), Vector3(0, 0.8, -4), 0.0, 60)), em(2.0, juntos(_todos_viram(Vector3(0.5, 0, -9.8))))])
	# O Bode manda o shape sozinho pelo corredor: o barulho leva os operários atrás.
	acao(3.0, [poe("bode", Vector3(-0.3, 0, -5.6), Vector3(0.7, 0, 6), {"chao": false, "estrago": 2, "shape": "sem", "cara": "CONCENTRADO"}), segura("bode", "lata", "cintura"), poe_obj("shape", Vector3(0.0, 0.02, -5.0), Vector3(0, 0, 0)), clipe("bode", "chute", 1.4), em(0.3, juntos([som("ollie", -4.0), leva("shape", Vector3(0.7, 0.02, 11.2), 2.3, {"reto": true})])),
		cam_de(Vector3(1.5, 0.5, -6.6), Vector3(0.1, 0.6, -2), Vector3(1.4, 0.5, 5.6), Vector3(0.6, 0.6, 11), 2.4, 60), em(0.6, juntos(_todos_viram(Vector3(0.7, 0, 12)))), em(0.8, som("derrapada", -10.0, 1.4)),
		poe("tijolo", Vector3(0.7, 0, 11.75), Vector3(0.6, 0, -6), {"chao": false, "shape": "costas", "cara": "NORMAL"}), em(2.5, juntos([som("impacto", -4.0), treme(0.3)]))])


func _todos_viram(para_onde: Vector3) -> Array:
	var lista := []
	for i in 9:
		lista.append(vira("z%d" % i, para_onde))
	return lista


## O shape bate numa bota de serviço: é o Tijolo, de uniforme.
func _tijolo() -> void:
	fala("tijolo", "Falei que o serviço era estranho.", [cam_de(Vector3(-0.3, 0.7, 9.4), Vector3(0.7, 0.9, 11.75), Vector3(-0.1, 1.5, 9.3), Vector3(0.65, 1.5, 11.75), 1.0, 42), em(0.9, pose("tijolo", "cruza"))])
	fala("bode", "TIJOLO! Tu trabalha AQUI?", [poe("bode", Vector3(-0.5, 0, 5.4), Vector3(0.6, 0, 11), {"chao": false, "estrago": 2, "shape": "sem", "cara": "FELIZ"}), segura("bode", "lata", "cintura"), vai("bode", [Vector3(0.0, 0, 8.6)], 1.3), cam(Vector3(1.5, 1.6, 10.9), Vector3(0.0, 1.35, 8.4), 0.0, 46)])


func _alavanca() -> void:
	var a := CenarioFabrica.LUGAR_DA_ALAVANCA
	cena("fabrica", _operarios() + [tira_obj("shape"), poe_obj("alavanca", a, Vector3(0, 180, 0)), poe("tijolo", a + Vector3(0, 0, -2.4), a, {"chao": false, "cara": "CONCENTRADO"}), poe("bode", Vector3(-0.6, 0, 11.4), a, {"chao": false, "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-3.0, 0, 11.6), a, {"chao": false, "estrago": 1}),
		poe("marrom", Vector3(3.6, 0, 11.6), a, {"chao": false, "estrago": 1}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(4.6, 0, 12.8), a, {"chao": false, "estrago": 1, "cara": "MEDO"}), poe("prensa", Vector3(-1.8, 0, 20.4), Vector3(-1, 0, 10), {"chao": false}), pose("prensa", "ajoelhado"),
		cam_de(Vector3(4.4, 1.9, 17.4), Vector3(1.5, 1.2, 14.6), Vector3(3.6, 1.3, 14.6), Vector3(1.6, 1.1, 16), 1.6, 48)])
	acao(3.0, [vai("tijolo", [a + Vector3(0, 0, -0.85)], 0.9), em(1.0, pose("tijolo", "puxa")), em(1.4, chama(_baixar)), em(1.4, sacode("tijolo", 1.2)), em(1.95, juntos([som("chefe_pancada", 0.0), treme(0.9), sacode("tijolo", 0.0), pose("tijolo", ""), chama(_parar_a_fabrica), musica("", 0.2), efeito("faiscas", a + Vector3(0, 1.0, 0), 1.4)])),
		em(2.2, cam(Vector3(5.6, 5.2, 14), Vector3(-2, 0.8, -4), 0.0, 60)), em(2.2, som("bufada", -4.0, 0.5))])
	acao(2.8, [cam_de(Vector3(0.6, 0.9, 11.6), Vector3(-1.8, 1.6, 20.4), Vector3(0.9, 0.6, 9.4), Vector3(-1.4, 3.4, 19.0), 2.2, 62), em(0.3, juntos([som("chefe_pancada", -3.0), treme(0.6), pose("prensa", "", 3.0)])), em(1.1, juntos([som("chefe_pancada", 0.0), treme(1.0), clarao(Color(1.0, 0.45, 0.15), 0.4), som("sirene", -8.0), vai("prensa", [Vector3(-1.4, 0, 18.4)], 1.6)])),
		em(2.0, juntos([som("chefe_rugido", -2.0), treme(1.2), musica("chefe", 0.1)]))])
	fala("tijolo", "É o meu chefe.", [cam(Vector3(0.0, 1.5, 17.2), Vector3(1.7, 1.55, 15.0), 0.0, 40), vira("tijolo", "prensa"), cara("tijolo", "NORMAL"), pose("tijolo", "aponta_baixo"), cara(["corre", "bode", "rata", "marrom"], "MEDO")])
	fala("bode", "Então pede as contas.", [cam(Vector3(0.6, 1.4, 13.6), Vector3(-0.7, 1.4, 11.4), 0.0, 44), cara("bode", "PROVOCANDO"), vira("bode", "prensa"), em(0.3, sobe_no_skate("bode"))])


func _baixar() -> void:
	var cabo := c.objeto("alavanca").find_child("Cabo", true, false) as Node3D
	var tween := c.create_tween()
	tween.tween_property(cabo, "rotation:x", cabo.rotation.x + 1.5, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)


func _parar_a_fabrica() -> void:
	(c.lugar_atual.cenario as CenarioFabrica).ligada = false
