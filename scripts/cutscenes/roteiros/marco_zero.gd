extends RoteiroDeCutscene
## 6 — O DIA SEGUINTE. Os cinco fogem de skate com a passarela caindo atrás. Clarão, silêncio, poeira. A cidade
## acabou; a loja de skate está sem teto. Atravessam a pé até a cratera: na beira, o cartaz da Glub rasgado;
## lá embaixo, o mesmo rosto. O garoto-propaganda foi o primeiro a beber.

const V := 11.0


func escrever() -> void:
	lugar("passarela", "usina", 0.6, {"cenario": CenarioPassarela, "luz": 2.0, "cor_da_luz": Color(1.0, 0.78, 0.6)})
	lugar("cidade", "marco_zero", 0.12, {"clima": "nublado", "luz": 0.9})
	turma(["bode", "rata", "corre", "marrom"])
	da_turma("tijolo", {"camisa": Color(0.92, 0.7, 0.14), "tipo_manga": 2, "estampa_camisa": 0, "calca": Color(0.3, 0.42, 0.36), "acessorios": ["munhequeira_e", "munhequeira_d"]})
	chefe("pro", "pro_morto", "marco_zero", 1.0)
	lata()
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("cartaz", _cartaz)
	for i in 3:
		objeto("cx%d" % i, PecasDeCena.caixote)
	objeto("trilho", PecasDeCena.corrimao.bind(12.0, 0.5))
	_fuga()
	_silencio()
	_loja()
	_travessia()
	_cratera()


func _fuga() -> void:
	var onde := {"rata": Vector3(-1.2, 0, 3.4), "marrom": Vector3(1.1, 0, 2.2), "bode": Vector3(-0.3, 0, 0), "corre": Vector3(1.3, 0, -1.8), "tijolo": Vector3(-1.2, 0, -2.6)}
	var entram := []
	for quem: String in onde:
		entram.append(poe(quem, onde[quem], Vector3(onde[quem].x, 0, 30), {"skate": true, "chao": false, "cara": "MEDO", "estrago": 2}))
	cena("passarela", [musica("perseguicao", 0.05), velocidade(V)] + entram + [segura("bode", "lata", "cintura"), segura("marrom", "guitarra", "costas"), som("sirene", -8.0)], "preto")
	acao(3.4, [cam_segue("bode", Vector3(-0.4, 1.7, 6.6), Vector3(0, 0.8, -2.0), 66), em(0.4, efeito("explosao", Vector3(-7, -2, -12), 1.4)), em(0.4, treme(0.8)), em(1.7, efeito("explosao", Vector3(6, -1, -9), 1.4)), em(1.7, treme(0.9)), em(1.9, cara("tijolo", "GRITO")), em(2.6, efeito("explosao", Vector3(0, -1, -14), 1.8)), em(2.6, treme(1.2))])
	acao(4.0, [cam_segue("bode", Vector3(4.6, 2.7, 1.4), Vector3(0, 0.7, 0.2), 62), passa("cx0", -0.3, 0.0, 1.0), passa("cx1", 1.3, 0.0, 1.5), passa("cx2", -1.2, 0.0, 2.1), em(0.62, manobra("bode", "kickflip", 1.2, 0.8)), em(0.85, manobra("marrom", "hardflip", 1.2, 0.8)), em(1.25, manobra("corre", "ollie", 1.3, 0.8)), em(1.55, manobra("rata", "heelflip", 1.2, 0.8)),
		em(1.95, manobra("tijolo", "ollie", 1.1, 0.8)), em(2.1, passa("trilho", -0.3, 0.0, 1.5)), em(3.0, grinda("bode", "boardslide", "trilho", 0.75)), em(2.7, treme(0.7)), em(2.7, efeito("explosao", Vector3(7, -2, 5), 1.2))])
	fala("tijolo", "Será que descontam isso do salário?", [cam_segue("tijolo", Vector3(-1.2, 1.3, 2.6), Vector3(0.2, 1.35, 0), 50), cara("tijolo", "NORMAL")])
	fala("rata", "NÃO OLHA PRA TRÁS!", [cam_segue("rata", Vector3(-1.3, 1.1, 2.4), Vector3(0.3, 1.1, -0.4), 54), cara("rata", "GRITO")])
	acao(3.2, [cam_segue("bode", Vector3(0.6, 2.4, -5.6), Vector3(0, 0.8, 5.0), 66), volume_da_musica(-8.0, 1.0), em(0.6, treme(1.0)), em(1.2, efeito("explosao", Vector3(-3, 0, -3), 2.0)), em(1.6, manobra("bode", "ollie", 1.0, 0.9)), em(1.7, manobra("rata", "ollie", 1.0, 0.9)), em(1.65, manobra("marrom", "ollie", 1.0, 0.9)), em(1.75, manobra("corre", "ollie", 1.0, 0.9)), em(1.7, manobra("tijolo", "ollie", 0.9, 0.9)),
		em(1.5, cam_segue("bode", Vector3(-2.6, 0.3, 4.6), Vector3(0.4, 1.0, -0.6), 72)), em(2.0, juntos([treme(2.0), som("explosao", 0.0, 0.5), clarao(Color(1.0, 1.0, 0.92), 3.2), musica("", 0.05)]))])


func _silencio() -> void:
	cena("cidade", [cam_de(Vector3(26, 1.0, 88), Vector3(27, 1.4, 70), Vector3(27, 1.6, 84), Vector3(28, 1.8, 66), 5.0, 56), clarao(Color(1.0, 1.0, 0.92), 3.0), efeito("poeira", Vector3(27, 0.4, 78), 3.0), poe("bode", Vector3(24.6, 0, 77.6), Vector3(27, 0, 70), {"pose": "caido", "cara": "DOR", "estrago": 3}), segura("bode", "lata", "cintura"),
		poe("rata", Vector3(27.2, 0, 78.6), Vector3(27, 0, 70), {"pose": "ajoelhado", "cara": "DOR", "estrago": 3}), poe("tijolo", Vector3(29.4, 0, 77.8), Vector3(28, 0, 70), {"cara": "CANSADO", "estrago": 3}), poe("corre", Vector3(31, 0, 78.8), Vector3(28, 0, 70), {"pose": "caido", "cara": "DOR", "estrago": 3}),
		poe("marrom", Vector3(23, 0, 78.8), Vector3(27, 0, 70), {"pose": "ajoelhado", "cara": "DOR", "estrago": 3}), segura("marrom", "guitarra", "costas")], "seco")
	quadro("O DIA SEGUINTE", "ninguém sabe quanto tempo passou.", 2.6)
	acao(3.4, [cam_de(Vector3(27, 0.9, 74.7), Vector3(26.4, 0.7, 78), Vector3(26.6, 1.3, 74.5), Vector3(26.4, 1.0, 78), 3.2, 58), som("vento", -10.0), em(0.8, pose("bode", "ajoelhado", 4.0)), em(1.2, pose("rata", "", 4.0)), em(1.6, pose("marrom", "", 4.0)), em(1.9, pose("corre", "ajoelhado", 4.0)), em(2.1, pose("bode", "", 4.0)), em(2.7, pose("corre", "", 4.0)), em(2.4, efeito("poeira", Vector3(26, 0.2, 77), 1.5))])
	fala("corre", "Alguém... anotou a placa?", [cam(Vector3(29.2, 1.5, 76.0), Vector3(31, 1.35, 78.8), 0.0, 44), pose("corre", "mao_na_cara")])
	fala("bode", "A latinha tá inteira.", [cam(Vector3(25.8, 1.5, 75.6), Vector3(24.6, 1.35, 77.6), 0.0, 42), segura("bode", "lata"), pose("bode", "lata_na_mao"), cara("bode", "CANSADO")])
	fala("rata", "Que bom. A cidade não.", [cam_de(Vector3(33.4, 1.7, 80.4), Vector3(4, 1.6, 70), Vector3(34.4, 3.6, 81.2), Vector3(4, 3.4, 68), 5.0, 58), vira("rata", Vector3(0, 0, 66)), vira("bode", Vector3(0, 0, 66)), vira("tijolo", Vector3(0, 0, 66)), vira("corre", Vector3(0, 0, 66)), vira("marrom", Vector3(0, 0, 66)), pose("bode", ""), pose("corre", ""), segura("bode", "lata", "cintura")])


func _loja() -> void:
	cena("cidade", [musica("tensao", 1.5), poe("bode", Vector3(24.6, 0, 60.0), Vector3(28, 0, 64), {"estrago": 3, "cara": "CANSADO"}), segura("bode", "lata", "cintura"), poe("rata", Vector3(26.0, 0, 58.8), Vector3(28, 0, 64), {"estrago": 3, "cara": "CANSADO"}), poe("tijolo", Vector3(29.0, 0, 58.6), Vector3(28, 0, 64), {"estrago": 3}),
		poe("marrom", Vector3(27.4, 0, 57.8), Vector3(28, 0, 64), {"estrago": 3, "cara": "CANSADO"}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(30.6, 0, 58.0), Vector3(28, 0, 64), {"estrago": 3, "cara": "MEDO"}),
		cam_de(Vector3(23.2, 1.0, 54.6), Vector3(28, 2.6, 62), Vector3(24.4, 1.3, 54.2), Vector3(28, 2.7, 62), 5.0, 58)], "fusao")
	acao(2.6, [vai("bode", [Vector3(25.8, 0, 61.0)], 1.8), som("folha", -12.0)])
	fala("bode", "A loja. Eu comprei meu primeiro shape aqui.", [cam(Vector3(27.6, 1.4, 58.0), Vector3(25.8, 1.4, 60.8), 0.0, 46), vira("bode", Vector3(28, 0, 58))])
	fala("marrom", "Pelo menos agora tem pé-direito alto.", [cam(Vector3(26.0, 1.5, 60.4), Vector3(27.4, 1.35, 57.8), 0.0, 44), cara("marrom", "PROVOCANDO"), vira("marrom", "bode")])


func _travessia() -> void:
	var fila := ["bode", "rata", "marrom", "corre", "tijolo"]
	var entram := []
	var andam := []
	for i in 5:
		var x := [0.0, -1.7, 1.6, -0.8, 1.0][i] as float
		entram.append(poe(fila[i], Vector3(x, 0, 52 + i * 1.7), Vector3(x, 0, 0), {"estrago": 3, "cara": "CANSADO"}))
		andam.append(vai(fila[i], [Vector3(x, 0, 41 + i * 1.7)], 6.4))
	cena("cidade", entram + [segura("bode", "lata", "cintura"), segura("marrom", "guitarra", "costas"), cam_de(Vector3(-7.5, 3.6, 62), Vector3(0, 1.4, 44), Vector3(-6.0, 2.4, 57), Vector3(0, 1.4, 40), 3.4, 54)], "fusao")
	acao(3.4, andam + [som("vento", -14.0)])
	acao(2.8, [cam_de(Vector3(1.7, 0.4, 41.6), Vector3(0, 1.1, 47), Vector3(1.9, 0.5, 41.0), Vector3(0, 1.1, 44), 2.8, 56)])


func _cratera() -> void:
	cena("cidade", [poe_obj("cartaz", Vector3(3.4, 0, 25.4), Vector3(0, -18, 0)), poe("bode", Vector3(1.9, 0, 28.6), Vector3(3.2, 0, 25), {"estrago": 3}), segura("bode", "lata", "cintura"), poe("rata", Vector3(0.4, 0, 29.4), Vector3(3, 0, 25), {"estrago": 3}), poe("marrom", Vector3(4.6, 0, 29.8), Vector3(3, 0, 25), {"estrago": 3}), segura("marrom", "guitarra", "costas"),
		poe("tijolo", Vector3(-1.0, 0, 30.6), Vector3(2, 0, 25), {"estrago": 3}), poe("corre", Vector3(3.2, 0, 31.0), Vector3(3, 0, 25), {"estrago": 3}), poe("pro", Vector3(0, -6, -4), Vector3(0.5, -6, 20), {}), cam_de(Vector3(1.2, 1.7, 33.0), Vector3(3.2, 1.5, 25), Vector3(2.0, 1.7, 30.2), Vector3(3.3, 1.7, 25.4), 3.0, 50)])
	acao(3.0, [volume_da_musica(-14.0, 0.6)])
	fala("rata", "Esse cara. Ele tá em todo cartaz da cidade.", [cam(Vector3(2.4, 1.6, 26.8), Vector3(0.7, 1.35, 29.4), 0.0, 48), cara("rata", "CONCENTRADO"), pose("rata", "aponta")])
	acao(3.2, [pose("rata", ""), musica("", 0.4), cam_de(Vector3(3.6, 1.7, 28.0), Vector3(3.4, 1.8, 25.4), Vector3(3.5, 1.75, 27.0), Vector3(3.42, 1.85, 25.4), 1.7, 44), em(1.7, cam_de(Vector3(1.2, -4.2, 3.4), Vector3(0, -3.4, -4), Vector3(0.8, -3.6, 1.0), Vector3(0, -2.5, -4), 1.5, 48)), em(1.7, som("chefe_pancada", -2.0, 0.6))])
	fala("bode", "Ele foi o primeiro a beber.", [cam(Vector3(2.6, 1.5, 26.4), Vector3(1.8, 1.45, 28.6), 0.0, 42), cara("bode", "MEDO"), vira("bode", Vector3.ZERO)])
	acao(2.8, [cam_de(Vector3(3.4, 2.3, 31.6), Vector3(0, -3, 0), Vector3(2.8, 2.6, 30.8), Vector3(0, -4, -2), 2.6, 52), em(0.6, clipe("pro", "comemorar", 0.6)), em(1.0, som("chefe_rugido", -3.0, 0.8)), em(1.0, treme(0.8)), em(1.3, musica("chefe", 0.4))])
	fala("bode", "Fica todo mundo aqui em cima. Eu vou descer.", [cam_de(Vector3(2.8, 1.4, 26.6), Vector3(1.9, 1.3, 28.6), Vector3(2.7, 1.45, 26.9), Vector3(1.9, 1.35, 28.6), 3.0, 44), cara("bode", "RAIVA"), segura("bode", "lata"), pose("bode", "lata_na_mao"), sacode("bode", 0.4)])
	acao(2.4, [segura("bode", "lata", "cintura"), pose("bode", ""), sobe_no_skate("bode"), rola("bode", [Vector3(1.2, 0, 25), Vector3(0.6, 0, 20), Vector3(0.2, 0, 13)], 2.0, {"acelera": true}), cam_olha(Vector3(-2.6, 0.9, 27.2), "bode", Vector3(0, 0.9, 0), 58), em(0.5, som("rodas_loop", -30.0)), em(0.6, manobra("bode", "ollie", 0.6, 0.6)), cara(["rata", "marrom", "corre", "tijolo"], "GRITO"), em(0.3, pose("rata", "comemora")), em(0.4, pose("corre", "susto"))])


## O cartaz da Glub num cavalete torto, rasgado.
func _cartaz() -> Node3D:
	var m := MalhaLowPoly.new()
	for x: float in [-1.0, 1.0]:
		m.viga(Vector3(x, 0, -0.1), Vector3(x * 0.96, 3.0, -0.1), Vector2(0.12, 0.12), Color(0.35, 0.25, 0.18))
	var no := Node3D.new()
	CartazDaGlub.na_malha(m, _letreiro.bind(no), Vector3(0, 0.1, 0), 0.0, 0.95, 3)
	no.add_child(m.instancia(Materiais.personagem()))
	return no


func _letreiro(pos: Vector3, giro: float, texto: String, tamanho: int, cor: Color, no: Node3D) -> void:
	var r := Label3D.new()
	r.text = texto
	r.font = TemaDaInterface.fonte_titulo()
	r.font_size = tamanho
	r.outline_size = 0
	r.modulate = cor
	r.pixel_size = 0.01
	r.double_sided = false
	r.position = pos
	r.rotation_degrees.y = giro
	no.add_child(r)
