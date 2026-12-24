extends RoteiroDeCutscene
## 6 — O DIA SEGUINTE. Os cinco fogem de skate com a passarela caindo atrás. Clarão. Um plano comprido e quieto: a
## poeira baixa e a cidade acabou; a loja está sem teto. Na beira da cratera, o cartaz da Glub rasgado; lá
## embaixo, o mesmo rosto. O garoto-propaganda foi o primeiro a beber.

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
	_travessia()
	_cratera()


func _fuga() -> void:
	var onde := {"rata": Vector3(-1.2, 0, 3.4), "marrom": Vector3(1.1, 0, 2.2), "bode": Vector3(-0.3, 0, 0), "corre": Vector3(1.3, 0, -1.8), "tijolo": Vector3(-1.2, 0, -2.6)}
	var entram := []
	for quem: String in onde:
		entram.append(poe(quem, onde[quem], Vector3(onde[quem].x, 0, 30), {"skate": true, "chao": false, "cara": "MEDO", "estrago": 2}))
	cena("passarela", [musica("perseguicao", 0.05), velocidade(V)] + entram + [segura("bode", "lata", "cintura"), segura("marrom", "guitarra", "costas"), som("sirene", -8.0)], "preto")
	acao(2.6, [cam_segue("bode", Vector3(-0.4, 1.7, 6.6), Vector3(0, 0.8, -2.0), 66), em(0.3, efeito("explosao", Vector3(-7, -2, -12), 1.4)), em(0.3, treme(0.8)), em(1.2, efeito("explosao", Vector3(6, -1, -9), 1.4)), em(1.2, treme(0.9)), em(1.4, cara("tijolo", "GRITO")), em(2.0, efeito("explosao", Vector3(0, -1, -14), 1.8)), em(2.0, treme(1.2))])
	acao(3.8, [cam_segue("bode", Vector3(4.6, 2.7, 1.4), Vector3(0, 0.7, 0.2), 62), passa("cx0", -0.3, 0.0, 1.0), passa("cx1", 1.3, 0.0, 1.5), passa("cx2", -1.2, 0.0, 2.1), em(0.62, manobra("bode", "kickflip", 1.2, 0.8)), em(0.85, manobra("marrom", "hardflip", 1.2, 0.8)), em(1.25, manobra("corre", "ollie", 1.3, 0.8)), em(1.55, manobra("rata", "heelflip", 1.2, 0.8)),
		em(1.95, manobra("tijolo", "ollie", 1.1, 0.8)), em(1.9, passa("trilho", -0.3, 0.0, 1.5)), em(2.8, grinda("bode", "boardslide", "trilho", 0.75)), em(2.6, treme(0.7)), em(2.6, efeito("explosao", Vector3(7, -2, 5), 1.2))])
	fala("tijolo", "Será que descontam isso do salário?", [cam_segue("tijolo", Vector3(-1.2, 1.3, 2.6), Vector3(0.2, 1.35, 0), 50), cara("tijolo", "NORMAL"), em(0.5, manobra("tijolo", "ollie", 0.5, 0.6)), em(0.8, efeito("explosao", Vector3(-4, -1, -9), 1.2)), em(0.8, treme(0.6))])
	acao(2.8, [cam_segue("bode", Vector3(0.6, 2.4, -5.6), Vector3(0, 0.8, 5.0), 66), volume_da_musica(-8.0, 1.0), em(0.4, treme(1.0)), em(0.8, efeito("explosao", Vector3(-3, 0, -3), 2.0)), em(1.2, manobra("bode", "ollie", 1.0, 0.9)), em(1.3, manobra("rata", "ollie", 1.0, 0.9)), em(1.25, manobra("marrom", "ollie", 1.0, 0.9)), em(1.35, manobra("corre", "ollie", 1.0, 0.9)), em(1.3, manobra("tijolo", "ollie", 0.9, 0.9)),
		em(1.1, cam_segue("bode", Vector3(-2.6, 0.3, 4.6), Vector3(0.4, 1.0, -0.6), 72)), em(1.6, juntos([treme(1.6), som("explosao", -3.0, 0.5), clarao(Color(1.0, 1.0, 0.92), 3.2), musica("", 0.05)]))])


## Um plano só, comprido e quieto: a poeira baixa e a cidade não está mais lá.
func _silencio() -> void:
	var levantam := []
	var onde := {"bode": Vector3(24.6, 0, 77.6), "rata": Vector3(27.2, 0, 78.6), "tijolo": Vector3(29.4, 0, 77.8), "corre": Vector3(31, 0, 78.8), "marrom": Vector3(23, 0, 78.8)}
	var caem := []
	var k := 0
	for quem: String in onde:
		caem.append(poe(quem, onde[quem], Vector3(18, 0, 68), {"pose": "caido", "cara": "DOR", "estrago": 3}))
		levantam.append(em(1.0 + k * 0.35, pose(quem, "ajoelhado", 4.0)))
		levantam.append(em(2.4 + k * 0.4, pose(quem, "", 4.0)))
		levantam.append(em(2.6, cara(quem, "CANSADO")))
		k += 1
	cena("cidade", caem + [segura("bode", "lata", "cintura"), segura("marrom", "guitarra", "costas"), clarao(Color(1.0, 1.0, 0.92), 2.4), efeito("poeira", Vector3(27, 0.4, 78), 3.0), cam_de(Vector3(33.6, 1.2, 80.6), Vector3(24, 0.9, 77.8), Vector3(37.0, 6.8, 82.6), Vector3(4, 2.4, 77), 8.4, 58)], "seco")
	acao(7.0, levantam + [som("vento", -10.0), em(2.2, efeito("poeira", Vector3(26, 0.2, 77), 1.5))])
	quadro("O DIA SEGUINTE", "ninguém sabe quanto tempo passou.", 2.0)
	fala("bode", "A latinha tá inteira.", [cam_de(Vector3(25.8, 1.5, 75.6), Vector3(24.6, 1.35, 77.6), Vector3(25.6, 1.5, 75.9), Vector3(24.7, 1.4, 77.6), 2.0, 44), segura("bode", "lata"), pose("bode", "lata_na_mao"), poe("rata", Vector3(26.4, 0, 78.0), Vector3(25.8, 0, 75), {"estrago": 3, "cara": "CANSADO"})])
	fala("rata", "Que bom. A cidade não.", [cam_de(Vector3(28.6, 1.6, 78.8), Vector3(26.0, 1.35, 77.8), Vector3(29.0, 1.8, 79.0), Vector3(25.4, 1.5, 77.6), 2.4, 50), vira("rata", Vector3(29, 0, 78.6)), em(1.7, vira("rata", Vector3(14, 0, 77))), segura("bode", "lata", "cintura"), pose("bode", "")])


func _travessia() -> void:
	# Passam pela loja sem teto e seguem até a beira. Ninguém fala.
	var fila := ["bode", "rata", "marrom", "corre", "tijolo"]
	var entram := []
	var andam := []
	for i in 5:
		entram.append(poe(fila[i], Vector3(24.0 + i * 1.5, 0, 59.4 - (i % 2) * 0.9), Vector3(10, 0, 50), {"estrago": 3, "cara": "CANSADO"}))
		andam.append(vai(fila[i], [Vector3(19.0 + i * 1.5, 0, 56.2 - (i % 2) * 0.9)], 4.4))
	cena("cidade", entram + [musica("tensao", 1.5), segura("bode", "lata", "cintura"), segura("marrom", "guitarra", "costas"), cam_de(Vector3(21.0, 1.0, 51.6), Vector3(27, 2.4, 61), Vector3(20.0, 1.3, 51.2), Vector3(26, 2.5, 61), 3.4, 60)], "fusao")
	acao(3.2, andam + [som("vento", -14.0), em(0.7, olha(["bode", "marrom"], Vector3(28, 3, 64)))])


func _cratera() -> void:
	cena("cidade", [poe_obj("cartaz", Vector3(3.4, 0, 25.4), Vector3(0, -18, 0)), poe("bode", Vector3(1.9, 0, 28.6), Vector3(3.2, 0, 25), {"estrago": 3}), segura("bode", "lata", "cintura"), poe("rata", Vector3(0.0, 0, 31.6), Vector3(3, 0, 25), {"estrago": 3, "cara": "CONCENTRADO"}), poe("marrom", Vector3(4.6, 0, 29.8), Vector3(3, 0, 25), {"estrago": 3}), segura("marrom", "guitarra", "costas"),
		poe("tijolo", Vector3(-1.0, 0, 30.6), Vector3(2, 0, 25), {"estrago": 3}), poe("corre", Vector3(3.2, 0, 31.0), Vector3(3, 0, 25), {"estrago": 3}), poe("pro", Vector3(0, -6, -4), Vector3(0.5, -6, 20), {}), volume_da_musica(-14.0, 0.6)], "fusao")
	fala("rata", "Esse cara tá em todo cartaz da cidade.", [vai("rata", [Vector3(0.7, 0, 29.4)], 1.2), cam_de(Vector3(2.9, 1.7, 26.4), Vector3(0.6, 1.35, 30.0), Vector3(2.4, 1.6, 26.8), Vector3(0.7, 1.35, 29.4), 1.4, 48), em(1.1, pose("rata", "aponta"))])
	# O rosto do cartaz e, lá embaixo, o mesmo rosto.
	acao(3.2, [pose("rata", ""), musica("", 0.4), cam_de(Vector3(3.6, 1.7, 28.0), Vector3(3.4, 1.8, 25.4), Vector3(3.5, 1.75, 27.0), Vector3(3.42, 1.85, 25.4), 1.5, 44), em(1.6, cam_de(Vector3(1.2, -4.2, 3.4), Vector3(0, -3.4, -4), Vector3(0.8, -3.6, 1.0), Vector3(0, -2.5, -4), 1.6, 48)), em(1.6, som("chefe_pancada", -4.0, 0.6)), em(2.0, clipe("pro", "comemorar", 0.6)), em(2.4, som("chefe_rugido", -6.0, 0.8))])
	fala("bode", "Ele foi o primeiro a beber.", [cam_de(Vector3(2.8, 1.4, 26.2), Vector3(1.8, 1.4, 28.6), Vector3(2.6, 1.45, 26.6), Vector3(1.85, 1.45, 28.6), 2.0, 42), cara("bode", "RAIVA"), vira("bode", Vector3.ZERO), segura("bode", "lata"), pose("bode", "lata_na_mao")])
	acao(2.2, [musica("chefe", 0.4), segura("bode", "lata", "cintura"), pose("bode", ""), sobe_no_skate("bode"), rola("bode", [Vector3(1.2, 0, 25), Vector3(0.6, 0, 20), Vector3(0.2, 0, 13)], 1.9, {"acelera": true}), cam_olha(Vector3(-2.6, 0.9, 27.2), "bode", Vector3(0, 0.9, 0), 58), em(0.5, manobra("bode", "ollie", 0.6, 0.6)), cara(["rata", "marrom", "corre", "tijolo"], "GRITO"), em(0.3, pose("rata", "comemora")), em(0.4, pose("corre", "susto"))])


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
