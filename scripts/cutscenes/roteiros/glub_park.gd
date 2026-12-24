extends RoteiroDeCutscene
## 4 — GLUB DE GRAÇA. A Marrom no palco: o amplificador falha, ela chuta e ele volta. Todo mundo brinda junto, a
## música desafina e a plateia muda fileira por fileira. Ela sai de skate por cima da multidão, os outros três
## chegam pelos tobogãs. No fundo do palco, o mascote inflável abre os olhos.

const PALCO := 1.4
const AMP := Vector3(1.35, PALCO, -12.0)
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
	chefe("glubao", "glubao", "glub_park", 1.35)
	lata()
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("guitarra2", PecasDeCena.guitarra)
	for i in 2:
		objeto("caixa%d" % i, PecasDeCena.caixa_de_som)
	objeto("bateria", _bateria)
	objeto("amp", _amplificador)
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
	cena("festa", [musica("show_da_marrom", 0.1), poe("marrom", Vector3(0, PALCO, -11.4), Vector3(0, PALCO, 0), {"shape": "costas", "cara": "GRITO", "pose": "guitarra"}), segura("marrom", "guitarra", "correia"), poe_obj("amp", AMP),
		poe("baixo", Vector3(-4.2, PALCO, -12.4), Vector3(-2, PALCO, 0), {"pose": "guitarra"}), segura("baixo", "guitarra2", "correia"), poe("batera", Vector3(3.6, PALCO, -14.7), Vector3(2, PALCO, 0), {"pose": "arremessa"}), poe_obj("bateria", Vector3(3.7, PALCO, -13.7)),
		sacode("batera", 1.6), sacode("marrom", 0.7), sacode("baixo", 0.6), poe_obj("caixa0", Vector3(-6.6, PALCO, -11.2)), poe_obj("caixa1", Vector3(6.6, PALCO, -11.2)),
		poe("glubao", Vector3(-1.6, PALCO, -15.4), Vector3(-1, PALCO, 0), {"chao": false}), pose_da_forma("glubao", {"inflar": Vector3(0.1, 0, 0)})] + gente, "preto")
	acao(2.4, [cam_trilho([Vector3(-9, 4.6, 4), Vector3(-4, 3.2, 0), Vector3(-1.5, 2.6, -5)], Vector3(0, 2.7, -12), 2.4, 60), em(1.5, pose("marrom", "guitarrada_arma")), em(1.9, pose("marrom", "guitarra", 20.0))])
	# O amplificador marrom morre no meio do solo. Um chute resolve.
	acao(2.6, [juntos([volume_da_musica(-40.0, 0.05), som("raio", -10.0, 0.7), efeito("faiscas", AMP + Vector3(0, 0.5, 0.2), 0.7)]), cam(Vector3(2.9, 2.3, -9.0), Vector3(0.7, 2.1, -11.8), 0.0, 48), sacode("marrom", 0.0), sacode("baixo", 0.0), sacode("batera", 0.0), cara("marrom", "RAIVA"), em(0.3, vira("marrom", AMP)), em(0.3, olha("marrom", "amp")),
		em(1.0, juntos([segura("marrom", "guitarra", "costas"), pose("marrom", ""), clipe("marrom", "chute", 1.2)])), em(1.4, juntos([som("impacto_forte", -3.0), treme(0.6), leva("amp", AMP + Vector3(0.12, 0, -0.1), 0.25, {"arco": 0.06, "giro": Vector3(0, 30, 0)}), efeito("faiscas", AMP + Vector3(0, 0.5, 0.2), 1.0)])),
		em(1.7, juntos([som("acorde", -3.0), volume_da_musica(-8.0, 0.1), sacode("baixo", 0.6), sacode("batera", 1.6), cara("marrom", "FELIZ")]))])
	fala("marrom", "Meu primeiro amplificador. Marrom. O apelido pegou.", [cam(Vector3(1.5, 2.6, -9.3), Vector3(0.2, 2.6, -11.5), 0.0, 44), vira("marrom", Vector3(0.6, 0, -4)), olha("marrom", null), pose("marrom", "aponta_baixo"), em(1.4, pose("marrom", "joinha"))])
	quadro("GLUB DE GRAÇA", "festa de lançamento. todo mundo ganhou um copo.", 2.0)


## O brinde é o centro: todo mundo bebe junto, a música desafina e cada fileira muda.
func _brinde() -> void:
	var sobem := []
	var bebem := []
	for i in N:
		var p := "p%d" % i
		sobem.append(em(0.5 + 0.08 * (i / 5), pose(p, "brinde")))
		sobem.append(sacode(p, 0.0))
		bebem.append(em(0.1 + i * 0.05, pose(p, "bebe")))
	fala("marrom", "QUEM AÍ TÁ COM SEDE?", [cam_de(Vector3(-0.9, 3.7, -13.6), Vector3(0, 1.2, -5), Vector3(-0.5, 3.5, -13.2), Vector3(0, 1.3, -5), 2.4, 60), cara("marrom", "GRITO"), pose("marrom", "comemora"), poe("marrom", Vector3(0.5, PALCO, -11.0), Vector3(0.4, PALCO, 0), {"cara": "GRITO", "pose": "comemora"}), segura("marrom", "guitarra", "costas")] + sobem)
	acao(1.9, bebem + [cam_de(Vector3(-3.4, 2.2, -9.0), Vector3(0.2, 1.2, -5.4), Vector3(-2.4, 2.1, -8.9), Vector3(0.4, 1.25, -5.4), 1.9, 50), em(0.9, som("cuspe", -12.0, 0.8))])
	var viram := []
	for i in N:
		var fileira := i / 5
		var t := 0.5 + fileira * 1.0 + (i % 5) * 0.09
		var p := _lugar_na_plateia(i)
		viram.append(em(t - 0.45, juntos([pose("p%d" % i, "engasga"), cara("p%d" % i, "DOR"), sacode("p%d" % i, 1.4)])))
		viram.append(em(t + 0.35, juntos([tira("p%d" % i), tira_obj("copo%d" % i), poe("z%d" % i, p, Vector3(0, 0, -13)), efeito("glub", p + Vector3(0, 1.4, 0), 0.5)])))
	acao(3.2, viram + [cam_de(Vector3(-3.0, 4.6, -10.4), Vector3(0.4, 0.7, -4), Vector3(-1.6, 4.0, -10.0), Vector3(0, 0.9, -4.6), 3.0, 56), som("derrapada", -6.0, 0.5), volume_da_musica(-22.0, 0.3), em(0.7, som("zumbi_gemido", -8.0, 1.4)), em(1.0, som("derrapada", -8.0, 0.4)), em(1.0, volume_da_musica(-32.0, 0.3)), em(1.8, som("zumbi_gemido", -5.0)), em(2.4, juntos([musica("", 0.1), som("raio", -10.0, 1.6)]))])
	fala("marrom", "Ih. Desafinou a plateia.", [cam(Vector3(-0.1, 2.95, -9.1), Vector3(0.4, 2.8, -11.0), 0.0, 38), cara("marrom", "PROVOCANDO"), pose("marrom", "guitarra"), segura("marrom", "guitarra", "correia"), olha("marrom", "z7")])


func _briga() -> void:
	cena("festa", [musica("perseguicao", 0.05), tira("batera"), tira("baixo"), tira_obj("guitarra2"), poe("z0", Vector3(-1.7, PALCO, -9.9), Vector3(0, PALCO, -12)), poe("z1", Vector3(0.2, PALCO, -10.1), Vector3(0, PALCO, -12)), poe("marrom", Vector3(0, PALCO, -12.2), Vector3(0, PALCO, 0), {"shape": "costas", "cara": "RAIVA", "pose": "guitarrada_arma"}), segura("marrom", "guitarra"), cam(Vector3(3.6, 2.4, -13.8), Vector3(-0.3, 2.3, -10.4), 0.0, 58)])
	acao(2.2, [em(0.2, pose("marrom", "guitarrada", 22.0)), em(0.35, juntos([som("acorde", 0.0), som("impacto_forte", 0.0), treme(1.0), efeito("gosma", Vector3(0.2, 2.9, -10.2), 0.8), vai("z1", [Vector3(0.8, PALCO + 0.4, -8.6), Vector3(1.2, 0.0, -6.4)], 0.6, {"y": true, "costas": true})])),
		em(0.8, pose("marrom", "guitarrada_arma")), em(0.8, vira("marrom", Vector3(-1.7, 0, -9.9))), em(1.2, pose("marrom", "guitarrada", 22.0)), em(1.35, juntos([som("acorde", 0.0, 0.8), som("impacto_forte", 0.0), treme(1.0), efeito("gosma", Vector3(-1.6, 2.9, -10.2), 0.8), vai("z0", [Vector3(-2.6, PALCO + 0.4, -8.4), Vector3(-3.4, 0.0, -6.4)], 0.6, {"y": true, "costas": true})]))])
	# Cercada no palco, ela sai de skate por cima da plateia inteira.
	var braco := []
	for i in range(2, 9):
		braco.append(poe("z%d" % i, _lugar_na_plateia(i), Vector3(0, 0, -13), {"pose": "comemora"}))
	acao(2.6, braco + [poe("marrom", Vector3(0.4, PALCO, -15.4), Vector3(0.4, PALCO, 0), {"skate": true, "cara": "PROVOCANDO"}), segura("marrom", "guitarra", "costas"), rola("marrom", [Vector3(0.4, PALCO, -10.2)], 0.8, {"reto": true, "y": true}), cam_olha(Vector3(5.2, 0.8, -4.4), "marrom", Vector3(0, 0.9, 0), 64),
		em(0.78, manobra("marrom", "impossible", 1.3, 1.35)), em(0.8, rola("marrom", [Vector3(0.4, 0.7, -5.6), Vector3(0.4, 0, -1.2)], 1.3, {"y": true, "reto": true})), em(2.1, juntos([som("aterrissagem", -2.0), treme(0.5), rola("marrom", [Vector3(0.8, 0, 4.0)], 0.9, {"facil": true})]))])


func _tobogas() -> void:
	cena("festa", [poe("bode", Vector3(42, 9, -46), Vector3(41.5, 0, -34), {"skate": true, "cara": "GRITO", "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(43.4, 10, -49), Vector3(41.5, 0, -34), {"skate": true, "cara": "FELIZ", "estrago": 1}),
		poe("corre", Vector3(45, 11, -51), Vector3(41.5, 0, -34), {"skate": true, "cara": "GRITO", "estrago": 1})])
	var descida := [Vector3(41.6, 0, -40), Vector3(41.5, 0, -34), Vector3(42.4, 0, -26), Vector3(43, 0, -18), Vector3(43, 0, -11), Vector3(40, 0, -5)]
	acao(3.0, [rola("bode", descida, 3.2), rola("rata", [Vector3(42.2, 0, -46)] + descida.slice(0, 5), 3.4), rola("corre", [Vector3(43.6, 0, -49), Vector3(42.2, 0, -45)] + descida.slice(0, 4), 3.5), cam_segue("bode", Vector3(-1.6, 1.3, 3.2), Vector3(0, 1.0, -1.2), 74), peixe(0.6), som("berro", -10.0, 1.5),
		em(1.7, juntos([cam_olha(Vector3(47.5, 1.0, -8), "bode", Vector3(0, 0.9, 0), 58), peixe(0.0)])), em(2.4, manobra("bode", "ollie", 0.7, 0.6))])
	# Atravessam a praça até o palco.
	cena("festa", [poe("bode", Vector3(26, 0, 1.6), Vector3(10, 0, 4), {"skate": true, "cara": "RAIVA", "estrago": 2}), segura("bode", "lata", "cintura"), poe("rata", Vector3(28, 0, 3.6), Vector3(10, 0, 4), {"skate": true, "cara": "FELIZ", "estrago": 1}), poe("corre", Vector3(30, 0, 5.6), Vector3(10, 0, 4), {"skate": true, "cara": "GRITO", "estrago": 1})])
	acao(2.4, [rola("bode", [Vector3(7, 0, 3.4)], 3.4, {"reto": true}), rola("rata", [Vector3(9, 0, 5.4)], 3.4, {"reto": true}), rola("corre", [Vector3(11, 0, 7.4)], 3.4, {"reto": true}), cam_segue("bode", Vector3(3.6, 1.3, 1.0), Vector3(-1.0, 1.0, 0.6), 64), em(0.3, manobra("rata", "heelflip", 1.0, 0.8)), em(1.0, manobra("bode", "kickflip", 1.2, 0.85))])
	cena("festa", [poe("marrom", Vector3(0.8, 0, 6), Vector3(5, 0, 6), {"cara": "CANSADO", "estrago": 1}), segura("marrom", "guitarra", "costas"), poe("bode", Vector3(13, 0, 4), Vector3(0, 0, 6), {"skate": true, "estrago": 2}), segura("bode", "lata", "cintura"),
		poe("rata", Vector3(15, 0, 6), Vector3(0, 0, 6), {"skate": true, "estrago": 1}), poe("corre", Vector3(16, 0, 8), Vector3(0, 0, 6), {"skate": true, "estrago": 1}), volume_da_musica(-14.0, 0.5), tira("glubao")])
	acao(1.4, [rola("bode", [Vector3(3.4, 0, 5.4)], 1.3, {"facil": true}), rola("rata", [Vector3(3.8, 0, 7.0)], 1.35, {"facil": true}), rola("corre", [Vector3(3.0, 0, 8.4)], 1.4, {"facil": true}), cam_de(Vector3(-0.8, 1.2, 10), Vector3(4, 1.0, 5.6), Vector3(-0.2, 1.4, 9.6), Vector3(2.6, 1.1, 6), 1.4, 56), em(1.0, som("derrapada", -8.0)), em(0.4, vira("marrom", "bode"))])
	fala("bode", "Tu bebeu?!", [desce_do_skate("bode"), desce_do_skate("rata"), desce_do_skate("corre"), cam(Vector3(0.9, 1.55, 4.0), Vector3(3.3, 1.4, 5.6), 0.0, 44), cara("bode", "MEDO"), vira("bode", "marrom"), pose("bode", "aponta")])
	fala("marrom", "Refri quente? Eu tenho dignidade.", [pose("bode", ""), cam(Vector3(3.0, 1.6, 4.0), Vector3(0.7, 1.35, 6.1), 0.0, 40), cara("marrom", "PROVOCANDO"), pose("marrom", "cruza")])


func _mascote() -> void:
	acao(3.2, [volume_da_musica(-40.0, 0.3), cara(["corre", "bode", "rata", "marrom"], "MEDO"), pose("marrom", ""), poe("glubao", Vector3(-1.6, PALCO, -15.0), Vector3(1, PALCO, 6), {"chao": false}), cam_de(Vector3(2.4, 1.6, -3.0), Vector3(-1.4, 4.2, -15), Vector3(1.6, 2.6, -5.0), Vector3(-1.5, 6.5, -15), 3.0, 60), pose_da_forma("glubao", {"murcho": Vector3(0.12, 0, 0)}), som("bufada", -4.0, 0.5),
		em(1.0, chama(_abrir_os_olhos)), em(1.0, som("lata_abrindo", -4.0, 0.5)), em(1.6, pose_da_forma("glubao", {"inflar": Vector3(0.3, 0, 0), "tonto": Vector3(8, 0, 0)})), em(1.6, juntos([treme(1.0), som("chefe_rugido", -4.0), clarao(Color(0.6, 1.0, 0.3), 0.3), musica("chefe", 0.3)]))])


## O amplificador que deu o apelido dela: marrom, com a tela remendada.
func _amplificador() -> Node3D:
	var m := MalhaLowPoly.new()
	var marrom := Color(0.42, 0.25, 0.14)
	m.caixa(Vector3(0, 0.4, 0), Vector3(0.95, 0.8, 0.42), marrom)
	m.caixa(Vector3(0, 0.33, 0.215), Vector3(0.8, 0.5, 0.02), Color(0.78, 0.68, 0.5))
	m.caixa(Vector3(0.18, 0.3, 0.23), Vector3(0.24, 0.05, 0.012), Color(0.88, 0.86, 0.8), Vector3(0, 0, 38))
	m.caixa(Vector3(0.18, 0.3, 0.232), Vector3(0.24, 0.05, 0.012), Color(0.88, 0.86, 0.8), Vector3(0, 0, -38))
	for i in 4:
		m.cilindro(Vector3(-0.3 + i * 0.16, 0.69, 0.21), 0.035, 0.04, 6, Color(0.92, 0.88, 0.76), Vector3(90, 0, 0))
	m.viga(Vector3(-0.16, 0.86, 0), Vector3(0.16, 0.86, 0), Vector2(0.05, 0.05), Color(0.12, 0.1, 0.09))
	return m.instancia(Materiais.personagem())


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
func _abrir_os_olhos() -> void:
	var m := MalhaLowPoly.new()
	for lado: float in [-1.0, 1.0]:
		m.cilindro(Vector3(lado * 0.24, 0.335, 0.62), 0.12, 0.06, 9, Color.WHITE, Vector3(80, 0, 0))
	c.ator("glubao").forma.anexar_malha("tronco", m.construir(), Materiais.brilhante(Color(1.0, 0.92, 0.3), 3.0))
