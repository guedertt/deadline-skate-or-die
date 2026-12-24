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
	# O caminhão vem por trás e quase leva o Bode.
	cena("avenida", [musica("perseguicao", 0.3), velocidade(V), poe("bode", Vector3(0, 0, 0), Vector3(0, 0, 10), {"skate": true, "chao": false, "cara": "CANSADO", "estrago": 1}), segura("bode", "lata", "cintura"),
		poe_obj("caminhao", Vector3(0.2, 0, -30))], "preto")
	acao(2.8, [cam_segue("bode", Vector3(-1.2, 1.2, 4.2), Vector3(0.4, 1.3, -3.0), 60), leva("caminhao", Vector3(0.0, 0, -6.0), 1.0, {"reto": true}), som("chefe_pancada", -4.0, 1.8), em(0.5, som("chefe_pancada", -2.0, 1.8)), em(0.55, olha("bode", "caminhao")), em(0.6, cara("bode", "GRITO")),
		em(0.75, rola("bode", [Vector3(2.8, 0, 0.4)], 0.5)), em(0.8, manobra("bode", "ollie", 0.9, 0.6)), em(1.0, leva("caminhao", Vector3(-0.2, 0, 14), 1.4, {"reto": true})), em(1.1, treme(1.0)), em(1.4, cam_segue("bode", Vector3(1.0, 1.3, -3.8), Vector3(-1.0, 1.1, 5), 62)), em(1.7, juntos([olha("bode", null), cara("bode", "RAIVA"), rola("bode", [Vector3(0.4, 0, 0)], 0.9)]))])
	# A Rata entra na conversa a toda velocidade.
	fala("rata", "Bode?! Correndo atrás de refri?", [poe("rata", Vector3(-6.4, 0, -6), Vector3(-2, 0, 10), {"skate": true, "chao": false, "cara": "PROVOCANDO"}), rola("rata", [Vector3(-3.0, 0, -1.6), Vector3(-1.5, 0, 0.2)], 1.3), em(0.3, manobra("rata", "heelflip", 0.9, 0.75)), cam_segue("bode", Vector3(1.5, 0.9, 3.4), Vector3(-1.0, 0.95, -0.4), 60), em(1.2, olha("rata", "bode")), em(1.2, olha("bode", "rata"))])
	fala("bode", "Do refri, não. Do CAMINHÃO!", [cam_segue("bode", Vector3(1.3, 1.1, 2.3), Vector3(-0.5, 1.15, 0), 50), pose("bode", "aponta")])
	# As portas do baú abrem e a carga começa a cair.
	acao(3.6, [pose("bode", ""), olha(["bode", "rata"], null), cam_segue("bode", Vector3(-0.9, 1.5, -4.2), Vector3(-0.6, 0.9, 6), 66), em(0.1, som("chefe_pancada", -6.0)), em(0.1, treme(0.5)),
		em(0.1, passa("cx0", 0.4, 0.0, 1.3)), em(0.7, passa("cx1", -1.5, 0.0, 1.3)), em(1.4, passa("cx2", 0.4, 0.0, 1.3)), em(1.07, manobra("bode", "kickflip", 1.25, 0.8)), em(1.65, manobra("rata", "pop_shove_it", 1.25, 0.8)),
		em(2.35, manobra("bode", "ollie", 1.3, 0.8)), em(1.2, cara("bode", "CONCENTRADO")), em(2.3, leva("caminhao", Vector3(-0.4, 0, 60), 2.0, {"acelera": true}))])
	quadro("ENTREGA ATRASADA", "ele virou na pizzaria do corre.", 2.0)


func _uma_estrela() -> void:
	# O cliente bebe reclamando e vira zumbi no meio da frase.
	cena("pizzaria", [musica("tensao", 0.6), poe("corre", Vector3(-9.2, 0, 4.3), Vector3(-7.4, 0, 4.3), {"cara": "MEDO"}), poe("cliente", Vector3(-7.4, 0, 4.3), Vector3(-9.2, 0, 4.3), {"cara": "RAIVA", "pose": "bebe"}), segura("cliente", "lata_c"),
		segura("corre", "pizza"), pose("corre", "bandeja"), cam_de(Vector3(-8.3, 1.8, 8.6), Vector3(-8.3, 1.2, 4), Vector3(-8.3, 1.6, 7.6), Vector3(-8.2, 1.3, 4), 3.0, 46)])
	acao(1.2, [som("lata_abrindo", -8.0), em(0.9, pose("cliente", "aponta"))])
	fala("cliente", "Doze minutos. Eram onze. UMA estre... estre...", [cam_de(Vector3(-9.2, 1.5, 5.7), Vector3(-7.4, 1.4, 4.3), Vector3(-8.7, 1.5, 5.3), Vector3(-7.4, 1.5, 4.3), 2.4, 40), em(1.1, pose("cliente", "engasga")), em(1.1, cara("cliente", "DOR")), em(1.2, sacode("cliente", 1.6)), em(1.3, som("zumbi_gemido", -8.0, 1.4)), em(0.9, volume_da_musica(-24.0, 0.5))])
	acao(1.5, [cam(Vector3(-9.4, 1.1, 5.8), Vector3(-7.4, 1.4, 4.3), 0.0, 40), pose("cliente", "torto"), sacode("cliente", 2.6), som("berro", -4.0, 0.7),
		em(0.6, juntos([clarao(Color(0.6, 1.0, 0.3), 0.4), tira("cliente"), poe("cliente_z", Vector3(-7.4, 0, 4.3), Vector3(-9.2, 0, 4.3)), segura("cliente_z", "lata_c"), efeito("glub", Vector3(-7.4, 1.5, 4.3)), treme(0.7), som("zumbi_ataque", -4.0)])),
		em(0.9, clipe("cliente_z", "zumbi_arranhar", 0.7))])
	fala("corre", "Uma estrela?! Nem vivo ele era justo!", [cam(Vector3(-7.3, 1.5, 5.8), Vector3(-9.2, 1.4, 4.3), 0.0, 40), cara("corre", "GRITO"), vai("corre", [Vector3(-9.9, 0, 4.4)], 1.2, {"costas": true})])


func _cozinha() -> void:
	# Bode e Rata entram de skate pela porta da frente.
	cena("pizzaria", [musica("perseguicao", 0.2), poe("bode", Vector3(0.8, 0, 27), Vector3(0, 0, 0), {"skate": true, "cara": "GRITO", "estrago": 1}), segura("bode", "lata", "cintura"),
		poe("rata", Vector3(-1.2, 0, 29), Vector3(0, 0, 0), {"skate": true, "cara": "RAIVA"}), poe("cliente_z", Vector3(-0.6, 0, 9), Vector3(0, 0, 20)), poe("corre", Vector3(-3.0, 0, 5.0), Vector3(0, 0, 9), {"cara": "GRITO"}), segura("corre", "bandeja"),
		cam(Vector3(2.8, 0.7, 11.5), Vector3(-0.2, 1.4, 22), 0.0, 60)])
	acao(2.4, [rola("bode", [Vector3(0.9, 0, 12), Vector3(0.8, 0, 1)], 2.6), rola("rata", [Vector3(-1.4, 0, 15), Vector3(-1.4, 0, 3)], 2.7), vai("cliente_z", [Vector3(-0.4, 0, 10.4)], 1.4), em(0.9, manobra("rata", "ollie", 0.9, 0.7)),
		em(1.0, cam_olha(Vector3(3.2, 0.9, 6.0), "bode", Vector3(0, 1.0, 0), 58)), em(1.25, juntos([clipe("cliente_z", "dano_forte"), som("impacto_forte", -2.0), treme(0.7), efeito("gosma", Vector3(-0.4, 1.3, 10.4), 0.7)]))])
	acao(2.8, [poe("bode", Vector3(-10, 0, -17.6), Vector3(10, 0, -17.6), {"skate": true, "cara": "CONCENTRADO", "estrago": 1}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-13.5, 0, -20), Vector3(10, 0, -20), {"skate": true, "cara": "PROVOCANDO"}),
		rola("rata", [Vector3(16, 0, -20)], 3.7, {"y": true, "reto": true}), em(0.95, grinda("rata", "fifty_fifty", Vector3(2, 0.9, -19.4), 1.7)), rola("bode", [Vector3(12, 0, -16.8)], 3.4), poe("z1", Vector3(2.5, 0, -16.8), Vector3(-10, 0, -17)), poe("z2", Vector3(7.5, 0, -18.4), Vector3(-10, 0, -17)),
		cam_olha(Vector3(-4.6, 1.2, -16.0), "rata", Vector3(0.6, 0.8, 0), 62), em(0.8, cam_segue("rata", Vector3(3.6, 1.1, 2.6), Vector3(0.6, 0.7, 0), 62)), em(1.55, juntos([clipe("z1", "dano_forte", 1.2), som("impacto", -2.0), efeito("gosma", Vector3(2.5, 1.2, -16.8), 0.6)])),
		em(1.95, juntos([clipe("z2", "dano_forte", 1.2), som("impacto", -2.0, 0.9)]))])
	acao(2.2, [poe("corre", Vector3(-26, 0, -7.2), Vector3(-26, 0, -13), {"cara": "GRITO"}), segura("corre", "bandeja"), poe("z3", Vector3(-26.4, 0, -13.2), Vector3(-26, 0, -7)), poe("z4", Vector3(-23.6, 0, -13.6), Vector3(-26, 0, -7)),
		cam_de(Vector3(-22.4, 1.5, -5.4), Vector3(-26, 1.2, -10.5), Vector3(-23.0, 1.4, -6.0), Vector3(-26, 1.2, -11), 2.6, 56), pose("corre", "arremessa", 16.0), em(0.35, leva("bandeja", Vector3(-26.3, 1.55, -13.0), 0.45, {"giro": Vector3(0, 1400, 0)})), em(0.35, som("manobra", -4.0)),
		em(0.8, juntos([clipe("z3", "dano_cabeca"), som("impacto_grave", -2.0), leva("bandeja", Vector3(-27.6, 0.05, -15), 0.6, {"arco": 0.7, "giro": Vector3(300, 700, 0)})])),
		em(1.3, juntos([efeito("farinha", Vector3(-24.4, 1.0, -10.6), 1.6), efeito("farinha", Vector3(-25.6, 1.0, -10.4), 1.4), som("impacto_grave", -3.0, 0.7), treme(0.4)])), em(1.5, pose("corre", "susto"))])
	acao(2.1, [poe("bode", Vector3(12, 0, -24.5), Vector3(16, 0, -28), {"shape": "mao", "cara": "RAIVA", "estrago": 1}), segura("bode", "lata", "cintura"), poe("z5", Vector3(14.6, 0, -26.4), Vector3(12, 0, -24.5)),
		cam_de(Vector3(9.0, 1.5, -27.6), Vector3(13.8, 1.2, -26), Vector3(9.6, 1.4, -27.8), Vector3(14.6, 1.2, -27.4), 2.4, 56), em(0.4, clipe("bode", "golpe_a", 1.2)), em(0.4, som("manobra", -3.0)),
		em(0.72, juntos([som("impacto_forte", 0.0), treme(0.9), efeito("gosma", Vector3(14.4, 1.4, -26.2), 0.8), vai("z5", [Vector3(16, 0.9, -29.2)], 0.5, {"costas": true, "y": true, "reto": true})])),
		em(1.2, juntos([tira("z5"), efeito("explosao", Vector3(16, 1.6, -29.6), 0.7), treme(1.0)]))])


func _estacionamento() -> void:
	var roda := []
	var chegam := []
	for i in 10:
		var a := lerpf(-1.25, 1.25, i / 9.0)
		roda.append(poe("z%d" % i, Vector3(sin(a) * (12 + i % 3 * 2), 0, 31 + cos(a) * (11 + i % 2 * 3)), Vector3(0, 0, 29)))
		chegam.append(vai("z%d" % i, [Vector3(sin(a) * (7 + i % 3), 0, 30 + cos(a) * (6 + i % 2 * 2))], 9.0))
	cena("pizzaria", [volume_da_musica(-12.0), poe("bode", Vector3(0, 0, 29.5), Vector3(0, 0, 45), {"estrago": 1, "cara": "CANSADO"}), segura("bode", "lata", "cintura"), poe("rata", Vector3(-1.9, 0, 29), Vector3(-1, 0, 45), {}), poe("corre", Vector3(1.9, 0, 28.8), Vector3(1, 0, 45), {"cara": "MEDO"}),
		cam_de(Vector3(3.4, 1.0, 24.6), Vector3(-0.4, 1.7, 39), Vector3(1.8, 2.6, 23.6), Vector3(0, 1.2, 41), 2.0, 56)] + roda, "xerox")
	acao(1.8, chegam + [segura("z4", "lata_c"), em(0.4, som("zumbi_gemido", -4.0)), em(1.2, som("zumbi_gemido", -5.0, 0.8))])
	fala("bode", "É o refri. A minha tá fechada: é a prova.", [cam_de(Vector3(1.4, 1.5, 31.8), Vector3(0, 1.1, 29.5), Vector3(0.8, 1.5, 31.3), Vector3(-0.05, 1.4, 29.5), 1.6, 42), segura("bode", "lata"), pose("bode", "lata_na_mao"), cara("bode", "MEDO"), em(1.2, cara("bode", "CONCENTRADO"))])
	acao(2.4, [segura("bode", "lata", "cintura"), pose("bode", ""), volume_da_musica(0.0, 0.2), poe("rei", Vector3(0, 0, 55), Vector3(0, 0, 24)), vai("rei", [Vector3(0, 0, 47)], 2.3), cam_de(Vector3(-5.0, 0.6, 40.2), Vector3(0, 3.0, 54), Vector3(-4.2, 0.5, 40.8), Vector3(0, 2.6, 48), 2.3, 58), som("chefe_pancada", -2.0), em(0.6, som("chefe_pancada", -1.0)), em(1.2, som("chefe_pancada", 0.0)),
		em(0.6, treme(0.6)), em(1.2, treme(0.8)), em(1.6, som("chefe_rugido", -2.0)), em(1.6, treme(1.1))])
	acao(1.5, [tira("z3"), tira("z4"), tira("z5"), tira("z6"), tira("rei"), sobe_no_skate("bode"), sobe_no_skate("rata"), sobe_no_skate("corre"), som("aterrissagem", -3.0), cara(["bode", "rata", "corre"], "PROVOCANDO"), em(0.2, rola("bode", [Vector3(0, 0, 35)], 1.4)), em(0.3, rola("rata", [Vector3(-2, 0, 34.5)], 1.4)), em(0.4, rola("corre", [Vector3(2, 0, 34)], 1.4)),
		cam_de(Vector3(-0.6, 0.4, 37.5), Vector3(0, 1.1, 31), Vector3(-0.8, 0.4, 38.5), Vector3(0, 1.1, 34), 1.5, 70), peixe(0.6)])
