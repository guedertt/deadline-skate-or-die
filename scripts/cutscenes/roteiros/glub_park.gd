extends RoteiroDeCutscene
## 4 — GLUB DE GRAÇA. A festa de lançamento: a Marrom no palco com a banda, a multidão de copo na mão. Todo
## mundo brinda junto, o som falha e a plateia muda. A Marrom briga na guitarra; os outros três chegam pelos
## tobogãs. No fundo do palco, o mascote inflável abre os olhos.

const PALCO := 1.4
const N := 9
const ROUPAS := [
	{"corpo": "masculino", "cabelo": "Hair_SimpleParted", "pele": Color(0.8, 0.6, 0.46), "camisa": Color(0.95, 0.5, 0.35), "calca": Color(0.25, 0.55, 0.7), "tipo_manga": 1, "tipo_calca": 1, "acessorios": ["bone"]},
	{"corpo": "feminino", "cabelo": "Hair_Long", "pele": Color(0.55, 0.38, 0.28), "camisa": Color(0.95, 0.85, 0.3), "calca": Color(0.85, 0.35, 0.45), "tipo_manga": 1, "tipo_calca": 3, "acessorios": ["oculos"]},
	{"corpo": "masculino", "cabelo": "Hair_Buzzed", "pele": Color(0.42, 0.28, 0.2), "camisa": Color(0.3, 0.75, 0.85), "calca": Color(0.9, 0.88, 0.8), "tipo_manga": 2, "tipo_calca": 1, "acessorios": []},
	{"corpo": "feminino", "cabelo": "Hair_Buns", "pele": Color(0.88, 0.7, 0.58), "camisa": Color(0.55, 0.9, 0.35), "calca": Color(0.2, 0.22, 0.3), "tipo_manga": 2, "tipo_calca": 2, "acessorios": ["mochila"]},
]

const ROXO := Color(0.35, 0.22, 0.42)


func escrever() -> void:
	lugar("festa", "glub_park", 0.62, {"luz": 1.7})
	turma(["bode", "rata", "corre", "marrom"])
	for i in N:
		var roupa: Dictionary = ROUPAS[i % ROUPAS.size()].duplicate()
		roupa["camisa"] = (roupa["camisa"] as Color).lerp([Color.WHITE, ROXO, Color(0.95, 0.4, 0.3)][i / 4], 0.35)
		figurante("p%d" % i, roupa)
		figurante_zumbi("z%d" % i, roupa)
		objeto("copo%d" % i, PecasDeCena.copo)
	figurante("baixo", {"corpo": "feminino", "cabelo": "Hair_BuzzedFemale", "pele": Color(0.75, 0.55, 0.42), "camisa": Color(0.12, 0.12, 0.13), "calca": Color(0.5, 0.12, 0.2), "tipo_manga": 1, "acessorios": ["corrente"]})
	figurante("batera", {"corpo": "masculino", "cabelo": "Hair_Long", "barba": true, "pele": Color(0.86, 0.68, 0.55), "camisa": Color(0.2, 0.2, 0.22), "calca": Color(0.2, 0.25, 0.35), "tipo_manga": 1, "acessorios": ["bandana"]})
	chefe("glubao", "glubao", "glub_park", 2.3)
	lata()
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("guitarra2", PecasDeCena.guitarra)
	for i in 2:
		objeto("caixa%d" % i, PecasDeCena.caixa_de_som)
	objeto("bateria", _bateria)
	objeto("olhos", _olhos)
	_show()
	_brinde()
	_briga()
	_tobogas()
	_mascote()


func _lugar_na_plateia(i: int) -> Vector3:
	return Vector3(-4.8 + (i % 5) * 2.4 + (0.9 if i / 5 % 2 == 1 else 0.0), 0, -6.6 + (i / 5) * 2.2)


func _show() -> void:
	var gente := []
	for i in N:
		gente.append(poe("p%d" % i, _lugar_na_plateia(i), Vector3(0, 0, -13), {"cara": "FELIZ", "pose": ["comemora", "brinde", "brinde"][i % 3]}))
		gente.append(segura("p%d" % i, "copo%d" % i))
		gente.append(sacode("p%d" % i, 0.5))
	cena("festa", [musica("show_da_marrom", 0.1), poe("marrom", Vector3(0, PALCO, -11.4), Vector3(0, PALCO, 0), {"shape": "costas", "cara": "GRITO", "pose": "guitarra"}), segura("marrom", "guitarra", "correia"),
		poe("baixo", Vector3(-4.2, PALCO, -12.4), Vector3(-2, PALCO, 0), {"pose": "guitarra"}), segura("baixo", "guitarra2", "correia"), poe("batera", Vector3(2.6, PALCO, -14.7), Vector3(1, PALCO, 0), {"pose": "arremessa"}), poe_obj("bateria", Vector3(2.7, PALCO, -13.7)),
		sacode("batera", 1.6), sacode("marrom", 0.7), sacode("baixo", 0.6), poe_obj("caixa0", Vector3(-6.6, PALCO, -11.2)), poe_obj("caixa1", Vector3(6.6, PALCO, -11.2)),
		poe("glubao", Vector3(-1.6, PALCO, -15.4), Vector3(-1, PALCO, 0), {"chao": false}), pose_da_forma("glubao", {"inflar": Vector3(0.1, 0, 0)})] + gente, "preto")
	acao(3.0, [cam_trilho([Vector3(-9, 4.6, 4), Vector3(-4, 3.2, 0), Vector3(-1.5, 2.6, -5)], Vector3(0, 2.7, -12), 3.0, 60)])
	acao(2.6, [cam_de(Vector3(1.8, 1.7, -8.6), Vector3(0, 2.9, -11.4), Vector3(-1.4, 1.8, -8.8), Vector3(0, 2.9, -11.4), 2.6, 56), peixe(0.7), em(0.9, pose("marrom", "guitarrada_arma")), em(1.35, pose("marrom", "guitarra", 20.0)), em(1.35, treme(0.5))])
	quadro("GLUB DE GRAÇA", "festa de lançamento. todo mundo ganhou um copo.", 2.3)
	fala("marrom", "BOA NOITE, GLUB PARK! QUEM AÍ TÁ COM SEDE?", [peixe(0.0), cam(Vector3(1.3, 2.7, -9.2), Vector3(-0.1, 2.75, -11.4), 0.0, 42), pose("marrom", "comemora"), volume_da_musica(-12.0, 0.3), tira_obj("guitarra")])


func _brinde() -> void:
	var sobem := []
	var bebem := []
	var param := []
	for i in N:
		var p := "p%d" % i
		sobem.append(pose(p, "brinde"))
		sobem.append(sacode(p, 0.0))
		bebem.append(em(0.3 + i * 0.05, pose(p, "bebe")))
		param.append(em(0.1 * (i % 4), pose(p, "")))
		param.append(cara(p, "NORMAL"))
	acao(1.7, sobem + [cam_de(Vector3(-0.5, 3.6, -13.2), Vector3(0, 0.9, -4), Vector3(0.5, 3.4, -12.8), Vector3(0, 1.0, -4), 1.7, 58), em(0.4, som("vitoria", -18.0, 1.4))])
	acao(2.3, bebem + [cam_de(Vector3(-6.6, 1.2, -8.6), Vector3(-1, 1.45, -6.0), Vector3(-5.6, 1.3, -8.8), Vector3(-0.6, 1.45, -6.0), 2.2, 46), em(1.2, som("cuspe", -10.0, 0.8))])
	acao(2.6, param + [juntos([musica("", 0.05), som("derrapada", -2.0, 0.5), som("raio", -8.0, 1.6)]), cam_de(Vector3(-0.8, 3.0, -9.2), Vector3(-0.1, 2.75, -11.4), Vector3(-0.3, 2.95, -9.6), Vector3(-0.1, 2.8, -11.4), 2.4, 40), segura("marrom", "guitarra", "correia"), pose("marrom", "guitarra"), cara("marrom", "NORMAL"), em(1.2, olha("marrom", "p2"))])
	fala("marrom", "Ih. Desafinou a plateia.", [cam(Vector3(-0.6, 2.95, -9.5), Vector3(-0.1, 2.8, -11.4), 0.0, 38), cara("marrom", "PROVOCANDO")])
	# Um por um, de trás para a frente.
	var viram := []
	for i in N:
		var t := 0.9 + (N - 1 - i) * 0.16
		var p := _lugar_na_plateia(i)
		viram.append(pose("p%d" % i, "engasga"))
		viram.append(sacode("p%d" % i, 1.2))
		viram.append(em(t, juntos([tira("p%d" % i), tira_obj("copo%d" % i), poe("z%d" % i, p, Vector3(0, 0, -13)), efeito("glub", p + Vector3(0, 1.4, 0), 0.5)])))
	acao(3.6, viram + [cam_de(Vector3(-2.2, 4.4, -14), Vector3(0.4, 0.7, -4), Vector3(-1.2, 3.9, -13), Vector3(0, 0.9, -5), 3.4, 56), som("zumbi_gemido", -8.0, 1.4), em(0.9, clarao(Color(0.6, 1.0, 0.3), 0.4)), em(1.2, som("zumbi_gemido", -3.0)), em(2.0, som("berro", -4.0, 0.6)), em(2.4, som("zumbi_gemido", -3.0, 0.8))])


func _briga() -> void:
	var sobem := []
	for i in [0, 1, 3]:
		sobem.append(poe("z%d" % i, Vector3([-1.7, 0.2, 9, 1.9][i], PALCO, -9.9 - 0.2 * i), Vector3(0, PALCO, -12)))
	cena("festa", [musica("perseguicao", 0.05), tira("batera"), tira("baixo"), tira_obj("guitarra2"), poe("marrom", Vector3(0, PALCO, -12.2), Vector3(0, PALCO, 0), {"shape": "costas", "cara": "RAIVA", "pose": "guitarrada_arma"}), segura("marrom", "guitarra"), cam(Vector3(3.6, 2.4, -13.8), Vector3(-0.3, 2.3, -10.4), 0.0, 58)] + sobem)
	acao(2.8, [em(0.35, pose("marrom", "guitarrada", 22.0)), em(0.5, juntos([som("acorde", 0.0), som("impacto_forte", 0.0), treme(1.0), efeito("gosma", Vector3(0.2, 2.9, -10.2), 0.8), vai("z1", [Vector3(0.8, PALCO + 0.4, -8.6), Vector3(1.2, 0.0, -6.4)], 0.6, {"y": true, "costas": true})])),
		em(1.0, pose("marrom", "guitarrada_arma")), em(1.0, vira("marrom", Vector3(-1.7, 0, -9.9))), em(1.5, pose("marrom", "guitarrada", 22.0)), em(1.65, juntos([som("acorde", 0.0, 0.8), som("impacto_forte", 0.0), treme(1.0), efeito("gosma", Vector3(-1.6, 2.9, -10.2), 0.8), vai("z0", [Vector3(-2.6, PALCO + 0.4, -8.4), Vector3(-3.4, 0.0, -6.4)], 0.6, {"y": true, "costas": true})]))])
	acao(2.2, [cam_de(Vector3(3.2, 1.0, -7.4), Vector3(5.4, 2.4, -11.0), Vector3(3.0, 1.0, -6.6), Vector3(6.0, 1.4, -8.4), 1.8, 60), poe("marrom", Vector3(6.4, PALCO, -12.3), Vector3(6.6, PALCO, 0), {"cara": "GRITO"}), segura("marrom", "guitarra", "costas"), em(0.2, clipe("marrom", "empurrar", 1.4)),
		poe("z4", Vector3(6.4, 0, -7.8), Vector3(6, 0, -12)), em(0.55, leva("caixa1", Vector3(6.4, 0.1, -8.3), 0.6, {"arco": 0.5, "giro": Vector3(95, 0, 0)})), em(1.15, juntos([som("explosao", -3.0), som("raio", -4.0), treme(1.3), tira("z4"), efeito("faiscas", Vector3(6.4, 0.8, -8), 2.0), efeito("poeira", Vector3(6.4, 0.2, -8), 2.0)]))])
	# Mosh de skate: por cima da plateia inteira.
	var braco := []
	for i in [2, 5, 6, 7, 8]:
		braco.append(poe("z%d" % i, _lugar_na_plateia(i), Vector3(0, 0, -13), {"pose": "comemora"}))
	acao(2.8, braco + [poe("marrom", Vector3(0.4, PALCO, -15.4), Vector3(0.4, PALCO, 0), {"skate": true, "cara": "PROVOCANDO"}), segura("marrom", "guitarra", "costas"), rola("marrom", [Vector3(0.4, PALCO, -10.2)], 0.9, {"reto": true, "y": true}), cam_olha(Vector3(5.2, 0.8, -4.4), "marrom", Vector3(0, 0.9, 0), 64),
		em(0.88, manobra("marrom", "impossible", 1.3, 1.35)), em(0.9, rola("marrom", [Vector3(0.4, 0.7, -5.6), Vector3(0.4, 0, -1.2)], 1.3, {"y": true, "reto": true})), em(2.2, juntos([som("aterrissagem", -2.0), treme(0.5), rola("marrom", [Vector3(0.8, 0, 4.0)], 0.9, {"facil": true})]))])


func _tobogas() -> void:
	cena("festa", [poe("bode", Vector3(42, 9, -46), Vector3(41.5, 0, -34), {"skate": true, "cara": "GRITO", "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(43.4, 10, -49), Vector3(41.5, 0, -34), {"skate": true, "cara": "FELIZ", "estrago": 1}),
		poe("corre", Vector3(45, 11, -51), Vector3(41.5, 0, -34), {"skate": true, "cara": "GRITO", "estrago": 1})])
	var descida := [Vector3(41.6, 0, -40), Vector3(41.5, 0, -34), Vector3(42.4, 0, -26), Vector3(43, 0, -18), Vector3(43, 0, -11), Vector3(40, 0, -5)]
	acao(3.8, [rola("bode", descida, 3.6), rola("rata", [Vector3(42.2, 0, -46)] + descida.slice(0, 5), 3.8), rola("corre", [Vector3(43.6, 0, -49), Vector3(42.2, 0, -45)] + descida.slice(0, 4), 3.9), cam_segue("bode", Vector3(-1.6, 1.3, 3.2), Vector3(0, 1.0, -1.2), 74), peixe(0.6), som("berro", -10.0, 1.5),
		em(1.9, cam_olha(Vector3(47.5, 1.0, -8), "bode", Vector3(0, 0.9, 0), 58)), em(3.0, manobra("bode", "ollie", 0.7, 0.6)), em(3.0, peixe(0.0))])
	# Atravessam a praça até o palco.
	cena("festa", [poe("bode", Vector3(26, 0, 1.6), Vector3(10, 0, 4), {"skate": true, "cara": "RAIVA", "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(28, 0, 3.6), Vector3(10, 0, 4), {"skate": true, "cara": "FELIZ", "estrago": 1}), poe("corre", Vector3(30, 0, 5.6), Vector3(10, 0, 4), {"skate": true, "cara": "GRITO", "estrago": 1})])
	acao(4.0, [rola("bode", [Vector3(7, 0, 3.4)], 3.9, {"reto": true}), rola("rata", [Vector3(9, 0, 5.4)], 3.9, {"reto": true}), rola("corre", [Vector3(11, 0, 7.4)], 3.9, {"reto": true}), cam_segue("bode", Vector3(-3.8, 1.2, -1.0), Vector3(1.6, 0.9, 1.6), 66), em(0.7, manobra("rata", "heelflip", 1.0, 0.8)), em(1.7, manobra("bode", "kickflip", 1.2, 0.85)), em(2.0, cam_segue("bode", Vector3(3.6, 1.3, 1.0), Vector3(-1.0, 1.0, 0.6), 64)), em(2.8, manobra("corre", "ollie_180", 0.9, 0.75))])
	cena("festa", [poe("marrom", Vector3(0.8, 0, 6), Vector3(5, 0, 6), {"cara": "CANSADO", "estrago": 1}), segura("marrom", "guitarra", "costas"), poe("bode", Vector3(13, 0, 4), Vector3(0, 0, 6), {"skate": true, "estrago": 2}), segura("bode", "lata", "cintura"),
		poe("rata", Vector3(15, 0, 6), Vector3(0, 0, 6), {"skate": true, "estrago": 1}), poe("corre", Vector3(16, 0, 8), Vector3(0, 0, 6), {"skate": true, "estrago": 1}), volume_da_musica(-14.0, 0.5),
		tira("glubao")])
	acao(1.7, [rola("bode", [Vector3(3.4, 0, 5.4)], 1.5, {"facil": true}), rola("rata", [Vector3(3.8, 0, 7.0)], 1.6, {"facil": true}), rola("corre", [Vector3(3.0, 0, 8.4)], 1.65, {"facil": true}), cam_de(Vector3(-0.8, 1.2, 10), Vector3(4, 1.0, 5.6), Vector3(-0.2, 1.4, 9.6), Vector3(2.6, 1.1, 6), 1.6, 56), em(1.2, som("derrapada", -8.0))])
	fala("marrom", "Demoraram! Perderam o melhor solo da minha vida!", [desce_do_skate("bode"), desce_do_skate("rata"), desce_do_skate("corre"), cam(Vector3(3.0, 1.6, 4.0), Vector3(0.7, 1.35, 6.1), 0.0, 42), cara("marrom", "RAIVA"), vira("marrom", "bode")])
	fala("bode", "Tu bebeu?", [cam(Vector3(0.9, 1.55, 4.0), Vector3(3.3, 1.4, 5.6), 0.0, 44), cara("bode", "MEDO"), vira("bode", "marrom")])
	fala("marrom", "Refri quente, em copo de plástico? Eu tenho dignidade.", [cam(Vector3(3.0, 1.6, 4.0), Vector3(0.7, 1.35, 6.1), 0.0, 38), cara("marrom", "PROVOCANDO"), pose("marrom", "cruza")])


func _mascote() -> void:
	acao(3.8, [volume_da_musica(-40.0, 0.3), poe("glubao", Vector3(-1.6, PALCO, -15.0), Vector3(1, PALCO, 6), {"chao": false}), cam_de(Vector3(1.8, 1.3, -3.6), Vector3(-1.4, 3.6, -15), Vector3(0.8, 1.4, -6.4), Vector3(-1.5, 3.8, -15), 3.4, 46), pose_da_forma("glubao", {"murcho": Vector3(0.12, 0, 0)}), som("bufada", -4.0, 0.5),
		em(1.3, poe_obj("olhos", Vector3(-1.34, PALCO + 2.86, -13.24), Vector3(-8, 7, 0))), em(1.3, som("lata_abrindo", 0.0, 0.5)), em(1.9, pose_da_forma("glubao", {"inflar": Vector3(0.3, 0, 0), "tonto": Vector3(8, 0, 0)})), em(1.9, juntos([tira_obj("olhos"), treme(1.2), som("chefe_rugido", 0.0), clarao(Color(0.6, 1.0, 0.3), 0.3)]))])
	fala("corre", "Me diz que é um cara dentro da fantasia.", [cam(Vector3(1.6, 1.5, 4.6), Vector3(3.0, 1.35, 8.0), 0.0, 46), cara(["corre", "bode", "rata", "marrom"], "MEDO"), pose("marrom", ""), olha(["bode", "rata", "corre", "marrom"], Vector3(-1.6, 4, -15))])
	fala("rata", "É só ar, Corre. Muito ar. E muita raiva.", [cam_de(Vector3(0.2, 1.2, 2.2), Vector3(2.6, 1.25, 6.6), Vector3(0.6, 1.2, 2.8), Vector3(2.7, 1.3, 6.6), 3.0, 54), cara("rata", "CONCENTRADO"), musica("chefe", 0.3)])


func _bateria() -> Node3D:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, 0.42, 0.25), 0.42, 0.45, 10, Color(0.85, 0.2, 0.25), Vector3(90, 0, 0))
	for p: Vector3 in [Vector3(-0.55, 0.7, 0), Vector3(0.0, 0.92, 0.1), Vector3(0.55, 0.62, 0)]:
		m.cilindro(p, 0.22, 0.24, 9, Color(0.85, 0.2, 0.25), Vector3.ZERO, 0.22)
		m.cilindro(p + Vector3(0, 0.24, 0), 0.2, 0.02, 9, Color(0.94, 0.93, 0.88))
	for p: Vector3 in [Vector3(-0.85, 1.25, 0.1), Vector3(0.85, 1.3, 0.1)]:
		m.cilindro(p, 0.3, 0.02, 10, Color(0.9, 0.75, 0.3), Vector3(8, 0, 0))
		m.viga(p, Vector3(p.x, 0, p.z), Vector2(0.03, 0.03), PecasDeCena.METAL)
	return m.instancia(Materiais.personagem())


## Os olhos acesos atrás dos óculos do mascote.
func _olhos() -> Node3D:
	var m := MalhaLowPoly.new()
	for lado: float in [-0.55, 0.55]:
		m.cilindro(Vector3(lado, 0, 0), 0.3, 0.06, 9, Color.WHITE, Vector3(90, 0, 0))
	return m.instancia(Materiais.brilhante(Color(1.0, 0.92, 0.3), 3.0))
