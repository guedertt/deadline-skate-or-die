extends RoteiroDeCutscene
## 2 — ENTREGA ATRASADA. O Bode persegue o caminhão da Glub e encontra a Rata no caminho. Na pizzaria, um
## cliente briga com o Corre por causa de um minuto, bebe uma Glub e vira zumbi na frente dele. Confusão na
## cozinha, o estacionamento enche e o Rei do Trânsito fecha a saída. "É o refri."

const CLIENTE := {"corpo": "masculino", "cabelo": "Hair_SimpleParted", "barba": false, "pele": Color(0.86, 0.66, 0.52), "camisa": Color(0.88, 0.86, 0.9), "calca": Color(0.3, 0.3, 0.36),
	"tenis": Color(0.15, 0.12, 0.1), "detalhe": Color(0.75, 0.15, 0.2), "tipo_manga": 2, "tipo_calca": 2, "cor_cabelo": Color(0.25, 0.18, 0.12), "acessorios": ["oculos"]}
const V := 9.0


func escrever() -> void:
	lugar("avenida", "pizzaria", 0.42, {"cenario": CenarioRua.do_tipo("avenida"), "luz": 1.6})
	lugar("pizzaria", "pizzaria", 0.36, {"luz": 1.8})
	turma(["bode", "rata", "corre"])
	figurante("cliente", CLIENTE)
	figurante_zumbi("cliente_z", CLIENTE)
	chefe("rei", "rei_do_transito", "pizzaria", 0.8)
	zumbis("z", 10, "pizzaria", ["comum", "comum", "comum", "corredor"])
	lata()
	lata("lata_c")
	objeto("caminhao", PecasDeCena.caminhao)
	for i in 3:
		objeto("cx%d" % i, PecasDeCena.caixote)
	objeto("bandeja", PecasDeCena.bandeja)
	objeto("pizza", PecasDeCena.caixa_de_pizza)
	_perseguicao()
	_uma_estrela()
	_cozinha()
	_estacionamento()


func _perseguicao() -> void:
	cena("avenida", [musica("perseguicao", 0.3), velocidade(V), poe("bode", Vector3(0, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "RAIVA", "estrago": 1}), segura("bode", "lata", "cintura"),
		poe_obj("caminhao", Vector3(0.4, 0, 13))], "preto")
	acao(3.0, [cam_segue("bode", Vector3(1.7, 1.0, -3.4), Vector3(0, 1.1, 5), 62), leva("caminhao", Vector3(0.0, 0, 11.5), 3.0, {"facil": true})])
	fala("bode", "EI! TU QUASE ME PASSOU POR CIMA!", [cam_segue("bode", Vector3(-1.4, 0.8, 2.6), Vector3(0, 1.15, 0), 52), pose("bode", "aponta")])
	acao(3.2, [pose("bode", ""), poe("rata", Vector3(-7.4, 0, -7), Vector3(-2, 0, 10), {"skate": true, "chao": false, "cara": "PROVOCANDO"}), rola("rata", [Vector3(-3.4, 0, -2.6), Vector3(-1.7, 0, 0.2)], 1.9),
		em(0.5, manobra("rata", "heelflip", 0.9, 0.75)), cam_segue("bode", Vector3(2.6, 0.7, 2.6), Vector3(-1.0, 0.95, -0.8), 62), em(1.9, olha("bode", "rata"))])
	fala("rata", "Bode?! Tu tá correndo atrás de refri?", [cam_segue("rata", Vector3(-1.2, 1.1, 2.3), Vector3(0.5, 1.15, 0), 52), olha("rata", "bode")])
	fala("bode", "Atrás do refri, não. Atrás do CAMINHÃO.", [cam_segue("bode", Vector3(1.3, 1.1, 2.3), Vector3(-0.5, 1.15, 0), 50)])
	# As portas do baú abrem e a carga começa a cair.
	acao(4.6, [olha(["bode", "rata"], null), cam_segue("bode", Vector3(-0.9, 1.5, -4.2), Vector3(-0.6, 0.9, 6), 66), em(0.2, som("chefe_pancada", -6.0)), em(0.2, treme(0.5)),
		em(0.3, passa("cx0", -0.1, 0.0, 1.45)), em(1.1, passa("cx1", -1.7, 0.0, 1.45)), em(2.1, passa("cx2", 0.0, 0.0, 1.45)), em(1.42, manobra("bode", "kickflip", 1.25, 0.8)), em(2.2, manobra("rata", "pop_shove_it", 1.25, 0.8)),
		em(3.2, manobra("bode", "ollie", 1.3, 0.8)), em(1.5, cara("bode", "CONCENTRADO"))])
	acao(2.4, [cam_segue("rata", Vector3(-2.4, 0.4, 2.2), Vector3(0.7, 0.95, 0), 78), peixe(0.7), em(0.4, manobra("rata", "kickflip", 1.0, 0.75)), em(0.8, manobra("bode", "kickflip", 1.0, 0.75)), leva("caminhao", Vector3(-0.4, 0, 60), 2.4, {"acelera": true})])
	fala("rata", "Ele virou na pizzaria. A pizzaria do CORRE.", [peixe(0.0), cam_segue("rata", Vector3(1.2, 1.1, 2.4), Vector3(-0.3, 1.15, 0), 50), pose("rata", "aponta"), cara("rata", "CONCENTRADO")])
	quadro("ENTREGA ATRASADA", "pizzaria 24h. do outro lado da avenida.")


func _uma_estrela() -> void:
	cena("pizzaria", [musica("tensao", 0.6), poe("corre", Vector3(-9.2, 0, 4.3), Vector3(-7.4, 0, 4.3), {"cara": "MEDO"}), poe("cliente", Vector3(-7.4, 0, 4.3), Vector3(-9.2, 0, 4.3), {"cara": "RAIVA", "pose": "cruza"}),
		segura("corre", "pizza"), pose("corre", "bandeja"), poe("z0", Vector3(-26, 0, -4), Vector3(-20, 0, -4), {"vaga": 2.0}), cam_de(Vector3(-8.3, 1.9, 9.6), Vector3(-8.3, 1.2, 4), Vector3(-8.3, 1.6, 8.0), Vector3(-8.3, 1.25, 4), 5.0, 46)])
	fala("cliente", "Doze minutos. O combinado era onze. UMA estrela.", [em(0.4, pose("cliente", "aponta"))])
	fala("corre", "Moço, eu subi a ladeira de skate com a pizza na cabeça! Quatro, pelo menos!", [cam(Vector3(-7.0, 1.6, 5.6), Vector3(-9.2, 1.4, 4.3), 0.0, 40), cara("corre", "GRITO")])
	fala("cliente", "Uma. E essa Glub vem de brinde.", [cam(Vector3(-9.6, 1.6, 5.7), Vector3(-7.4, 1.4, 4.3), 0.0, 40), cara("corre", "NORMAL"), segura("cliente", "lata_c"), pose("cliente", "lata_na_mao"), som("lata_abrindo", -5.0)])
	acao(3.0, [cam_de(Vector3(-9.2, 1.5, 5.6), Vector3(-7.4, 1.45, 4.3), Vector3(-8.6, 1.5, 5.2), Vector3(-7.4, 1.55, 4.3), 1.6, 36), pose("cliente", "bebe"), volume_da_musica(-24.0, 0.8), em(1.5, pose("cliente", "engasga")), em(1.5, cara("cliente", "DOR")),
		em(1.6, sacode("cliente", 1.4)), em(1.7, som("zumbi_gemido", -8.0, 1.4)), em(1.8, cam(Vector3(-7.0, 1.6, 5.5), Vector3(-9.2, 1.45, 4.3), 0.0, 36)), em(1.9, cara("corre", "MEDO"))])
	acao(2.2, [cam(Vector3(-9.4, 1.1, 5.8), Vector3(-7.4, 1.4, 4.3), 0.0, 40), pose("cliente", "torto"), sacode("cliente", 2.6), som("berro", -3.0, 0.7),
		em(0.9, juntos([clarao(Color(0.6, 1.0, 0.3), 0.45), tira("cliente"), poe("cliente_z", Vector3(-7.4, 0, 4.3), Vector3(-9.2, 0, 4.3)), segura("cliente_z", "lata_c"), efeito("glub", Vector3(-7.4, 1.5, 4.3)), treme(0.7), som("zumbi_ataque", -2.0)])),
		em(1.2, clipe("cliente_z", "zumbi_arranhar", 0.7))])
	fala("corre", "...isso ainda conta como entregue?", [cam(Vector3(-7.3, 1.5, 5.8), Vector3(-9.2, 1.4, 4.3), 0.0, 38), vai("corre", [Vector3(-9.9, 0, 4.4)], 1.2, {"costas": true})])


func _cozinha() -> void:
	# Bode e Rata entram de skate pela porta da frente.
	cena("pizzaria", [musica("perseguicao", 0.2), poe("bode", Vector3(0.8, 0, 27), Vector3(0, 0, 0), {"skate": true, "cara": "GRITO", "estrago": 1}), segura("bode", "lata", "cintura"),
		poe("rata", Vector3(-1.2, 0, 29), Vector3(0, 0, 0), {"skate": true, "cara": "RAIVA"}), poe("cliente_z", Vector3(-0.6, 0, 9), Vector3(0, 0, 20)), poe("corre", Vector3(-3.0, 0, 5.0), Vector3(0, 0, 9), {"cara": "GRITO"}), segura("corre", "bandeja"),
		cam(Vector3(2.8, 0.7, 11.5), Vector3(-0.2, 1.4, 22), 0.0, 60)])
	acao(2.6, [rola("bode", [Vector3(0.9, 0, 12), Vector3(0.8, 0, 1)], 2.6), rola("rata", [Vector3(-1.4, 0, 15), Vector3(-1.4, 0, 3)], 2.7), vai("cliente_z", [Vector3(-0.4, 0, 10.4)], 1.4), em(0.9, manobra("rata", "ollie", 0.9, 0.7)),
		em(1.0, cam_olha(Vector3(3.2, 0.9, 6.0), "bode", Vector3(0, 1.0, 0), 58)), em(1.25, juntos([clipe("cliente_z", "dano_forte"), som("impacto_forte", -2.0), treme(0.7), efeito("gosma", Vector3(-0.4, 1.3, 10.4), 0.7)]))])
	acao(3.0, [poe("bode", Vector3(-10, 0, -17.6), Vector3(10, 0, -17.6), {"skate": true, "cara": "CONCENTRADO", "estrago": 1}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-13.5, 0, -20), Vector3(10, 0, -20), {"skate": true, "cara": "PROVOCANDO"}),
		rola("rata", [Vector3(16, 0, -20)], 3.7, {"y": true, "reto": true}), em(0.95, grinda("rata", "fifty_fifty", Vector3(2, 0.9, -19.4), 1.7)), rola("bode", [Vector3(12, 0, -16.8)], 3.4), poe("z1", Vector3(2.5, 0, -16.8), Vector3(-10, 0, -17)), poe("z2", Vector3(7.5, 0, -18.4), Vector3(-10, 0, -17)),
		cam_olha(Vector3(-4.6, 1.2, -16.0), "rata", Vector3(0.6, 0.8, 0), 62), em(0.8, cam_segue("rata", Vector3(3.6, 1.1, 2.6), Vector3(0.6, 0.7, 0), 62)), em(1.55, juntos([clipe("z1", "dano_forte", 1.2), som("impacto", -2.0), efeito("gosma", Vector3(2.5, 1.2, -16.8), 0.6)])),
		em(1.95, juntos([clipe("z2", "dano_forte", 1.2), som("impacto", -2.0, 0.9)]))])
	acao(2.8, [poe("corre", Vector3(-26, 0, -7.2), Vector3(-26, 0, -13), {"cara": "GRITO"}), segura("corre", "bandeja"), poe("z3", Vector3(-26.4, 0, -13.2), Vector3(-26, 0, -7)), poe("z4", Vector3(-23.6, 0, -13.6), Vector3(-26, 0, -7)),
		cam_de(Vector3(-22.4, 1.5, -5.4), Vector3(-26, 1.2, -10.5), Vector3(-23.0, 1.4, -6.0), Vector3(-26, 1.2, -11), 2.6, 56), pose("corre", "arremessa", 16.0), em(0.35, leva("bandeja", Vector3(-26.3, 1.55, -13.0), 0.45, {"giro": Vector3(0, 1400, 0)})), em(0.35, som("manobra", -4.0)),
		em(0.8, juntos([clipe("z3", "dano_cabeca"), som("impacto_grave", -2.0), leva("bandeja", Vector3(-27.6, 0.05, -15), 0.6, {"arco": 0.7, "giro": Vector3(300, 700, 0)})])),
		em(1.3, juntos([efeito("farinha", Vector3(-24.4, 1.0, -10.6), 1.6), efeito("farinha", Vector3(-25.6, 1.0, -10.4), 1.4), som("impacto_grave", -3.0, 0.7), treme(0.4)])), em(1.5, pose("corre", "susto"))])
	acao(2.6, [poe("bode", Vector3(12, 0, -24.5), Vector3(16, 0, -28), {"shape": "mao", "cara": "RAIVA", "estrago": 1}), segura("bode", "lata", "cintura"), poe("z5", Vector3(14.6, 0, -26.4), Vector3(12, 0, -24.5)),
		cam_de(Vector3(9.0, 1.5, -27.6), Vector3(13.8, 1.2, -26), Vector3(9.6, 1.4, -27.8), Vector3(14.6, 1.2, -27.4), 2.4, 56), em(0.4, clipe("bode", "golpe_a", 1.2)), em(0.4, som("manobra", -3.0)),
		em(0.72, juntos([som("impacto_forte", 0.0), treme(0.9), efeito("gosma", Vector3(14.4, 1.4, -26.2), 0.8), vai("z5", [Vector3(16, 0.9, -29.2)], 0.5, {"costas": true, "y": true, "reto": true})])),
		em(1.2, juntos([tira("z5"), efeito("explosao", Vector3(16, 1.6, -29.6), 0.7), treme(1.0)]))])


func _estacionamento() -> void:
	var roda := []
	for i in 10:
		var a := lerpf(-1.25, 1.25, i / 9.0)
		roda.append(poe("z%d" % i, Vector3(sin(a) * (15 + i % 3 * 2), 0, 31 + cos(a) * (13 + i % 2 * 3)), Vector3(0, 0, 29)))
	cena("pizzaria", [volume_da_musica(-10.0), poe("bode", Vector3(0, 0, 29.5), Vector3(0, 0, 45), {"estrago": 1, "cara": "CANSADO"}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-1.9, 0, 29), Vector3(-1, 0, 45), {}), poe("corre", Vector3(1.9, 0, 28.8), Vector3(1, 0, 45), {"cara": "MEDO"}),
		cam_de(Vector3(3.4, 1.0, 24.6), Vector3(-0.4, 1.7, 39), Vector3(1.8, 2.6, 23.6), Vector3(0, 1.2, 41), 3.4, 56)] + roda, "xerox")
	var chegam := []
	for i in 10:
		var a := lerpf(-1.25, 1.25, i / 9.0)
		chegam.append(vai("z%d" % i, [Vector3(sin(a) * (8 + i % 3), 0, 30 + cos(a) * (7 + i % 2 * 2))], 11.0))
	acao(2.8, chegam + [em(0.6, som("zumbi_gemido", -4.0)), em(1.6, som("zumbi_gemido", -5.0, 0.8))])
	fala("rata", "Todos com a mesma latinha verde na mão.", [cam(Vector3(-0.4, 1.6, 32.2), Vector3(-1.9, 1.4, 29), 0.0, 40), cara("rata", "CONCENTRADO"), segura("z4", "lata_c")])
	acao(2.0, [cam_de(Vector3(1.4, 1.5, 31.8), Vector3(0, 1.1, 29.5), Vector3(0.9, 1.5, 31.3), Vector3(-0.1, 1.38, 29.5), 1.8, 42), segura("bode", "lata"), pose("bode", "lata_na_mao"), volume_da_musica(-26.0, 0.5)])
	fala("bode", "É o refri.", [cara("bode", "MEDO"), cam(Vector3(0.7, 1.5, 31.2), Vector3(-0.05, 1.45, 29.5), 0.0, 40)])
	fala("corre", "Então larga isso, cara!", [cam(Vector3(0.6, 1.6, 31.4), Vector3(1.9, 1.4, 28.8), 0.0, 40)])
	fala("bode", "Não. Tá fechada. É a prova.", [cam(Vector3(0.7, 1.5, 31.2), Vector3(-0.05, 1.45, 29.5), 0.0, 40), cara("bode", "CONCENTRADO"), em(0.9, segura("bode", "lata", "cintura")), em(0.9, pose("bode", ""))])
	acao(3.0, [volume_da_musica(0.0, 0.2), poe("rei", Vector3(0, 0, 55), Vector3(0, 0, 24)), vai("rei", [Vector3(0, 0, 47)], 2.6), cam_de(Vector3(-4.5, 0.6, 38), Vector3(0, 3.0, 54), Vector3(-3.6, 0.5, 38.5), Vector3(0, 2.8, 48), 2.8, 54), som("chefe_pancada", -2.0), em(0.7, som("chefe_pancada", -1.0)), em(1.4, som("chefe_pancada", 0.0)),
		em(0.7, treme(0.6)), em(1.4, treme(0.8)), em(2.0, som("chefe_rugido", -2.0)), em(2.0, treme(1.1))])
	fala("rata", "E ele fechou a única saída. Que ótimo.", [cam(Vector3(0.2, 1.3, 32.6), Vector3(-0.6, 1.35, 29.2), 0.0, 50), cara("rata", "RAIVA"), vira("rata", "bode")])
	acao(1.6, [sobe_no_skate("bode"), sobe_no_skate("rata"), sobe_no_skate("corre"), som("aterrissagem", -3.0), cara(["bode", "rata", "corre"], "PROVOCANDO"), em(0.3, rola("bode", [Vector3(0, 0, 35)], 1.4)), em(0.4, rola("rata", [Vector3(-2, 0, 34.5)], 1.4)), em(0.5, rola("corre", [Vector3(2, 0, 34)], 1.4)),
		cam_de(Vector3(-0.6, 0.4, 37.5), Vector3(0, 1.1, 31), Vector3(-0.8, 0.4, 38.5), Vector3(0, 1.1, 34), 1.6, 70), peixe(0.6)])
