extends RoteiroDeCutscene
## 7 — AMANHECEU. O Pro Morto cai e, por um instante, volta a ser ele: olha o shape, sorri e solta. O sol nasce.
## Os cinco sentados na beira da cratera, com a lata. O Bode não abre: põe no chão e esmaga com um ollie.
## Primeira sessão na cratera, e os créditos com a gente da cidade.

const PRO := {"corpo": "masculino", "cabelo": "Hair_Long", "cor_cabelo": Color(0.22, 0.15, 0.1), "barba": false, "pele": Color(0.82, 0.6, 0.42), "camisa": Color(0.16, 0.16, 0.2), "calca": Color(0.25, 0.3, 0.45),
	"tenis": Color(0.9, 0.88, 0.85), "detalhe": Color(0.86, 0.2, 0.2), "tipo_manga": 2, "tipo_calca": 2, "estampa_calca": 1, "acessorios": ["bone_tras", "joelheira_e", "joelheira_d"], "sujeira": 0.4}
const TIJOLO := {"camisa": Color(0.92, 0.7, 0.14), "tipo_manga": 2, "estampa_camisa": 0, "calca": Color(0.3, 0.42, 0.36), "acessorios": ["munhequeira_e", "munhequeira_d"]}
const TURMA := ["rata", "marrom", "bode", "corre", "tijolo"]
## Beira da cratera (centro em z = -6, raio 26), virada para o sol que nasce.
const BEIRA := 20.7


func escrever() -> void:
	lugar("cratera", "marco_zero", 1.86, {"clima": "limpo", "luz": 1.2})
	lugar("pista", "pista_velha", 1.97, {"clima": "limpo", "luz": 0.6})
	lugar("parque", "glub_park", 1.97, {"clima": "limpo", "luz": 0.6})
	turma(["bode", "rata", "corre", "marrom", "fominha"])
	da_turma("tijolo", TIJOLO)
	chefe("pro_z", "pro_morto", "marco_zero", 1.0)
	figurante("pro", PRO)
	for id: String in MoradorDoMapa.GENTE:
		if MoradorDoMapa.GENTE[id].has("aparencia"):  # o Fominha é da turma
			figurante(id, MoradorDoMapa.GENTE[id]["aparencia"])
	lata()
	objeto("esmagada", PecasDeCena.lata_esmagada)
	objeto("shape", func() -> Node3D: return ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas().merged({"deck": "deck_glub"}, true)))
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("vassoura", _vassoura)
	objeto("pizza", PecasDeCena.caixa_de_pizza)
	_o_pro()
	_a_beira()
	_a_lata()
	_a_sessao()
	_creditos()


func _o_pro() -> void:
	cena("cratera", [musica("", 0.3), poe("pro_z", Vector3(0, -6, -6), Vector3(0, -6, 6), {"pose": "engasga"}), sacode("pro_z", 1.6), poe("bode", Vector3(1.4, -6, 2.4), Vector3(0, -6, -6), {"estrago": 3, "cara": "CANSADO"}), segura("bode", "lata", "cintura"),
		cam_de(Vector3(3.6, -4.4, 3.8), Vector3(0, -4.4, -6), Vector3(2.8, -4.5, 1.6), Vector3(0, -4.4, -6), 3.0, 54)], "preto")
	acao(3.0, [som("chefe_rugido", -8.0, 0.6), em(1.4, pose("pro_z", "ajoelhado", 4.0)), em(1.7, som("chefe_pancada", -3.0)), em(1.7, treme(0.8)), em(1.7, efeito("poeira", Vector3(0, -5.9, -5.4), 2.0)), em(2.1, sacode("pro_z", 0.4))])
	acao(3.4, [efeito("glub", Vector3(0, -4.6, -6), 1.6), clarao(Color(0.8, 1.0, 0.6), 1.6), som("bufada", -4.0, 0.6), tira("pro_z"), poe("pro", Vector3(0, -6, -6), Vector3(1.4, -6, 2.4), {"pose": "ajoelhado_shape", "cara": "DOR"}), segura("pro", "shape"), musica("amanhecer", 2.0), volume_da_musica(-10.0),
		cam_de(Vector3(1.8, -4.9, -3.0), Vector3(0, -5.0, -6), Vector3(1.2, -4.8, -3.8), Vector3(0, -4.9, -6), 3.2, 46), em(1.4, cara("pro", "NORMAL"))])
	fala("pro", "...que gosto horrível.", [cam(Vector3(0.9, -4.8, -4.2), Vector3(0, -4.95, -6), 0.0, 40), olha("pro", "bode")])
	fala("bode", "Tu era o cara do cartaz.", [cam(Vector3(0.0, -4.5, 0.2), Vector3(1.4, -4.6, 2.4), 0.0, 44), pose("bode", "")])
	fala("pro", "Eu era o cara do skate.", [cam(Vector3(0.9, -4.8, -4.2), Vector3(0, -4.95, -6), 0.0, 36), olha("pro", null), cara("pro", "FELIZ")])
	acao(3.0, [em(0.5, poe_obj("shape", Vector3(0.6, -5.85, -5.0), Vector3(0, 40, 0))), em(0.55, leva("shape", Vector3(2.0, -5.85, -3.4), 2.2, {"facil": true})), em(0.5, pose("pro", "ajoelhado", 4.0)), em(1.5, pose("pro", "caido", 2.6)), cam_de(Vector3(2.0, -5.5, -2.4), Vector3(0.2, -5.4, -5.6), Vector3(1.8, -5.6, -2.8), Vector3(0.4, -5.7, -5.0), 2.8, 44), em(1.6, som("aterrissagem", -8.0, 0.6))])


func _a_beira() -> void:
	cena("cratera", _sentados() + [poe("bode", Vector3(0, 0, BEIRA), Vector3.ZERO, {"pose": "sentado", "cara": "CANSADO", "estrago": 3})] + [segura("bode", "lata"), pose("bode", "sentado_lata"), segura("marrom", "guitarra", "costas"), cam_de(Vector3(0.6, 3.4, 27), Vector3(0, 1.2, 14), Vector3(0.2, 2.2, 25), Vector3(0, 1.4, 14), 4.0, 56), volume_da_musica(-4.0, 1.5)], "fusao", 1.93)
	quadro("AMANHECEU", "", 2.2)
	acao(3.4, [cam_de(Vector3(-4.6, 1.0, 16.4), Vector3(0, 0.6, 20.7), Vector3(-2.0, 1.1, 15.6), Vector3(0, 0.6, 20.7), 3.4, 50)])
	fala("corre", "Entrega feita. Com um dia de atraso.", [cam(Vector3(1.0, 0.9, 18.2), Vector3(1.5, 0.75, 20.7), 0.0, 48)])
	fala("tijolo", "Cinco estrelas.", [cam(Vector3(3.0, 1.0, 18.4), Vector3(2.4, 0.8, 20.7), 0.0, 44), vira("tijolo", Vector3(1.6, 0, 18.4))])
	fala("marrom", "E essa lata aí? Tu carregou isso a noite inteira.", [cam(Vector3(-0.8, 0.95, 18.2), Vector3(-0.9, 0.75, 20.7), 0.0, 46), olha("marrom", "bode"), olha("bode", "marrom")])
	fala("rata", "Abre. Ninguém vai julgar.", [cam(Vector3(-2.0, 0.95, 18.3), Vector3(-2.4, 0.75, 20.7), 0.0, 44), olha("rata", "bode"), cara("rata", "PROVOCANDO")])


## Os quatro amigos na beira; o lugar do meio é do Bode.
func _sentados() -> Array:
	var sentam := []
	for i in 5:
		if TURMA[i] != "bode":
			sentam.append(poe(TURMA[i], Vector3(-2.6 + i * 1.3, 0, BEIRA), Vector3(-2.6 + i * 1.3, 0, 0), {"pose": "sentado", "cara": "CANSADO", "estrago": 3}))
	return sentam


func _a_lata() -> void:
	acao(3.4, [cam_de(Vector3(0.7, 0.9, 18.9), Vector3(0, 0.75, 20.7), Vector3(0.45, 0.85, 19.4), Vector3(0.0, 0.72, 20.7), 3.2, 38), olha("bode", null), cara("bode", "CONCENTRADO"), volume_da_musica(-16.0, 1.0)])
	cena("cratera", _sentados() + [segura("marrom", "guitarra", "costas"), poe("bode", Vector3(0, 0, 23.4), Vector3(0, 0, 30), {"estrago": 3, "cara": "CONCENTRADO", "pose": "agachado"}), segura("bode", "lata"), cam_de(Vector3(0.9, 0.3, 26.6), Vector3(0.0, 0.5, 23.6), Vector3(0.7, 0.25, 26.2), Vector3(0.0, 0.35, 23.8), 2.0, 40)])
	acao(2.0, [em(0.5, poe_obj("lata", Vector3(0.0, 0.1, 24.3)))])
	acao(3.6, [poe("bode", Vector3(0, 0, 32.5), Vector3(0, 0, 20), {"skate": true, "estrago": 3, "cara": "CONCENTRADO"}), em(0.3, rola("bode", [Vector3(0, 0, 28), Vector3(0, 0, 24.3)], 1.9)), em(0.3, som("ollie", -8.0)), cam_de(Vector3(1.5, 0.18, 22.6), Vector3(0, 0.5, 27), Vector3(1.4, 0.2, 22.8), Vector3(0, 0.7, 25), 2.2, 56), em(1.45, manobra("bode", "ollie", 1.3, 0.75)), em(1.6, cara("bode", "GRITO")),
		em(2.2, juntos([tira_obj("lata"), poe_obj("esmagada", Vector3(0.0, 0.01, 24.3)), som("lata_abrindo", 0.0, 0.7), som("impacto_forte", -2.0), treme(0.8), efeito("glub", Vector3(0, 0.2, 24.3), 1.8), rola("bode", [Vector3(0, 0, 22.6)], 0.8, {"facil": true})]))])
	acao(1.6, [cam_de(Vector3(0.5, 0.35, 25.4), Vector3(0, 0.02, 24.3), Vector3(0.4, 0.3, 25.1), Vector3(0, 0.02, 24.3), 1.6, 36)])
	fala("bode", "Nem com sede.", [cam(Vector3(1.0, 1.4, 25.0), Vector3(0, 1.35, 22.6), 0.0, 42), desce_do_skate("bode"), vira("bode", Vector3(0.6, 0, 26)), cara("bode", "PROVOCANDO")])
	acao(2.8, [cam_de(Vector3(-3.4, 1.5, 17.6), Vector3(0, 1.0, 21), Vector3(-2.6, 1.6, 17.2), Vector3(0, 1.1, 21), 2.6, 52), cara(TURMA, "FELIZ"), pose("corre", "comemora"), em(0.3, pose("marrom", "comemora")), pose("rata", "aponta"), sacode("tijolo", 0.5), sacode("rata", 0.5), volume_da_musica(0.0, 1.0), som("vitoria", -14.0)])
	fala("rata", "Amanhã cedo, Bode?", [cam(Vector3(-2.0, 0.95, 18.3), Vector3(-2.4, 0.75, 20.7), 0.0, 44), pose("rata", "sentado")])
	fala("bode", "Já é amanhã.", [cam(Vector3(1.0, 1.4, 25.0), Vector3(0, 1.35, 22.6), 0.0, 38)])


func _a_sessao() -> void:
	var descem := []
	var cruzam := []
	for i in 5:
		var x := -4.8 + i * 2.4
		descem.append(poe(TURMA[i], Vector3(x, 0, 21.6 + (i % 2) * 0.8), Vector3(x, 0, 0), {"skate": true, "cara": "FELIZ", "estrago": 3}))
		cruzam.append(em(0.3 + 0.25 * (i % 3), rola(TURMA[i], [Vector3(x, 0, 14), Vector3(x * 0.7, 0, 4), Vector3(-x * 0.5, 0, -8), Vector3(-x, 0, -20), Vector3(-x * 1.2, 0, -28)], 5.6)))
		cruzam.append(em(2.4 + 0.3 * i, manobra(TURMA[i], ["heelflip", "impossible", "tre_flip", "kickflip", "ollie_360"][i], 1.2, 0.95)))
	# O Fominha fura a fila: passa por todo mundo e desce primeiro.
	cena("cratera", descem + [segura("marrom", "guitarra", "costas"), poe_obj("esmagada", Vector3(0, 0.01, 24.3)), poe("fominha", Vector3(7.5, 0, 24.6), Vector3(0, 0, 20), {"skate": true, "cara": "PROVOCANDO"}),
		cam_de(Vector3(-2.6, 1.3, 15.6), Vector3(0.6, 0.9, 21.6), Vector3(-1.8, 1.2, 16.2), Vector3(0.2, 0.8, 20.6), 3.0, 52)], "seco", 1.97)
	acao(1.3, [rola("fominha", [Vector3(3.6, 0, 20.0), Vector3(1.0, 0, 19.2)], 1.2), em(0.7, olha(TURMA, "fominha"))])
	fala("fominha", "Minha vez.", [cam(Vector3(0.2, 0.9, 16.6), Vector3(1.0, 0.8, 19.2), 0.0, 40), vira("fominha", Vector3(0, 0, 14)), cara("bode", "FELIZ")])
	acao(1.5, [cam_segue("fominha", Vector3(1.6, 0.8, 2.6), Vector3(0, 0.7, 0), 60), rola("fominha", [Vector3(0, 0, 13), Vector3(-1, 0, 4)], 1.5), em(0.25, manobra("fominha", "piao_540", 1.3, 0.9)), olha(TURMA, null)])
	cena("cratera", descem + [segura("marrom", "guitarra", "costas"), poe_obj("esmagada", Vector3(0, 0.01, 24.3)), cam_segue("bode", Vector3(-3.0, 1.4, -2.6), Vector3(0, 0.8, 0.4), 66)], "seco", 1.97)
	acao(6.4, cruzam + [peixe(0.4), em(2.2, cam_segue("rata", Vector3(1.8, 0.6, -2.6), Vector3(0.6, 0.9, 1.0), 70)), em(3.9, peixe(0.0)), em(3.9, cam_de(Vector3(4, 3, 10), Vector3(0, -4, -8), Vector3(8, 22, 34), Vector3(0, -2, -8), 6.0, 56))])


## Os créditos: cada um com um pedaço da cidade acordando.
func _creditos() -> void:
	credito("DEADLINE", "SKATE OR DIE", 2.6, [])
	cena("pista", [poe("dono_da_loja", Vector3(3.0, 0, 13.0), Vector3(5, 0, 15), {"cara": "FELIZ", "pose": "varre"}), segura("dono_da_loja", "vassoura"), sacode("dono_da_loja", 0.8), poe("motoboy", Vector3(-10, 0, 13.0), Vector3(3, 0, 13), {"cara": "FELIZ"}), segura("motoboy", "pizza"), pose("motoboy", "bandeja"),
		cam_de(Vector3(5.4, 1.5, 17.2), Vector3(2.6, 1.1, 13), Vector3(4.6, 1.6, 17.6), Vector3(1.8, 1.1, 13), 6.0, 46)], "fusao")
	credito("SEU ZÉ", "reabriu a loja. o telhado fica para depois.", 3.6, [vai("motoboy", [Vector3(1.6, 0, 13.0)], 6.0)])
	credito("O MOTOBOY", "entregou. a nota continua 4,8.", 3.4, [em(1.4, vira("dono_da_loja", "motoboy")), em(1.6, pose("dono_da_loja", "joinha"))])
	cena("parque", [poe("senhora", Vector3(-1.2, 0, 2.0), Vector3(0, 0, 8), {"cara": "FELIZ", "pose": "chama"}), poe("sucateiro", Vector3(1.4, 0, 1.6), Vector3(0, 0, 8), {"pose": "cruza"}), poe("fa", Vector3(0.2, 1.4, -11.4), Vector3(0, 1.4, 0), {"cara": "GRITO", "pose": "guitarra"}), segura("fa", "guitarra", "correia"), sacode("fa", 1.0),
		cam_de(Vector3(-2.6, 1.4, 6.8), Vector3(0, 1.3, 0), Vector3(-1.4, 1.5, 6.4), Vector3(0.1, 1.4, 0), 7.0, 46)], "fusao")
	credito("DONA NEIDE", "o Valdir voltou a comer pão.", 3.4, [em(1.0, pose("senhora", "joinha"))])
	credito("O SUCATEIRO E O FÃ", "um vendeu a guitarra. o outro pagou em autógrafo.", 3.8, [em(0.4, cam_de(Vector3(2.4, 2.4, -7.2), Vector3(0.2, 2.6, -11.4), Vector3(1.6, 2.5, -7.8), Vector3(0.2, 2.7, -11.4), 3.4, 46))])
	var em_fila := []
	for i in 5:
		em_fila.append(poe(TURMA[i], Vector3(-3.0 + i * 1.5, 0, 30 + (i % 2) * 0.6), Vector3(-3.0 + i * 1.5, 0, 60), {"skate": true, "cara": "FELIZ", "estrago": 3}))
		em_fila.append(em(0.2, rola(TURMA[i], [Vector3(-3.0 + i * 1.5, 0, 58)], 9.0)))
		em_fila.append(em(1.2 + i * 0.5, manobra(TURMA[i], ["pop_shove_it", "hardflip", "kickflip", "ollie", "ollie_180"][i], 0.9, 0.8)))
	cena("cratera", [segura("marrom", "guitarra", "costas"), cam_segue("bode", Vector3(-3.4, 0.7, 4.4), Vector3(0, 0.9, 0), 64)], "fusao")
	credito("BODE, RATA, TIJOLO, CORRE, MARROM E FOMINHA", "nenhum deles bebeu.", 4.2, em_fila)
	credito("MÚSICA, SOM, DESENHO E CÓDIGO", "feitos em casa, no Godot.", 3.6, [cam_segue("bode", Vector3(0.6, 2.2, -5.4), Vector3(0, 0.9, 3.0), 60)])
	quadro("FIM", "beba água.", 3.2)


func _vassoura() -> Node3D:
	var m := MalhaLowPoly.new()
	m.viga(Vector3(0, 0.55, 0), Vector3(0, -0.95, 0), Vector2(0.035, 0.035), Color(0.72, 0.54, 0.34))
	m.caixa(Vector3(0, -1.05, 0), Vector3(0.34, 0.2, 0.09), Color(0.85, 0.7, 0.3))
	return m.instancia(Materiais.personagem())
