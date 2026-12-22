extends RoteiroDeCutscene
## Depois do Glub Park: o Glubão murcha, o buraco em que ele estava plantado aparece e a Marrom dropa primeiro.

const BURACO := Vector3(0, 0, 8)


func escrever() -> void:
	lugar("festa", "glub_park", 0.62, {"luz": 1.8})
	turma(["bode", "rata", "corre", "marrom"])
	chefe("glubao", "glubao", "glub_park", 1.3)
	lata()
	objeto("guitarra", PecasDeCena.guitarra)
	objeto("cano", _cano)
	cena("festa", [musica("tensao", 0.5), poe_obj("cano", BURACO), poe("glubao", BURACO, Vector3(-3, 0, 14), {"chao": false}), pose_da_forma("glubao", {"tonto": Vector3(12, 0, 0), "inflar": Vector3(0.3, 0, 0)}), sacode("glubao", 1.2), poe("bode", Vector3(-3.0, 0, 12.6), BURACO, {"estrago": 2, "cara": "CANSADO"}), segura("bode", "lata", "cintura"),
		poe("rata", Vector3(-1.2, 0, 13.4), BURACO, {"estrago": 1}), poe("marrom", Vector3(2.6, 0, 12.6), BURACO, {"estrago": 1, "cara": "RAIVA"}), segura("marrom", "guitarra", "costas"), poe("corre", Vector3(0.8, 0, 13.8), BURACO, {"estrago": 1, "cara": "MEDO"}), cam_de(Vector3(-5.4, 1.2, 16.6), Vector3(0, 1.8, 8), Vector3(-4.8, 1.2, 16.0), Vector3(0, 1.2, 8), 3.4, 56)], "preto")
	acao(3.4, [som("bufada", 0.0, 0.5), em(0.5, pose_da_forma("glubao", {"murcho": Vector3(1, 0, 0)})), em(0.9, efeito("poeira", BURACO + Vector3(0, 0.4, 0), 3.0)), em(1.7, vai("glubao", [Vector3(7.5, 2.4, 4), Vector3(16, 7, -4)], 1.4, {"y": true})), em(1.7, som("bufada", -2.0, 1.4)), em(1.9, cam_de(Vector3(-2.6, 2.6, 13.0), Vector3(0, 0.2, 8), Vector3(-1.6, 2.4, 12.2), Vector3(0, 0.1, 8), 1.6, 50))])
	fala("corre", "Ele estava tampando um... ralo?", [cam(Vector3(-0.6, 1.5, 11.4), Vector3(0.8, 1.3, 13.8), 0.0, 46), olha(["corre", "rata", "bode", "marrom"], BURACO)])
	fala("rata", "Cano da fábrica. O refri sobe por aqui.", [cam(Vector3(-0.2, 1.5, 11.0), Vector3(-1.2, 1.3, 13.4), 0.0, 46), cara("rata", "CONCENTRADO"), pose("rata", "aponta_baixo")])
	fala("marrom", "Quem chegar por último bebe.", [cam(Vector3(1.6, 1.5, 10.6), Vector3(2.6, 1.35, 12.6), 0.0, 44), cara("marrom", "PROVOCANDO"), pose("rata", "")])
	acao(3.0, [poe("marrom", Vector3(3.8, 0, 13.4), BURACO, {"skate": true, "estrago": 1, "cara": "PROVOCANDO"}), segura("marrom", "guitarra", "costas"), rola("marrom", [Vector3(1.4, 0, 9.8)], 0.8, {"reto": true}), em(0.7, manobra("marrom", "ollie", 1.0, 0.8)), em(0.8, rola("marrom", [Vector3(0.5, 0, 8.7), Vector3(0, -0.4, 8), Vector3(0, -3.4, 7.8)], 1.0, {"y": true, "reto": true})),
		cam_de(Vector3(-2.8, 1.1, 5.6), Vector3(0.6, 0.8, 9), Vector3(-2.4, 1.3, 5.4), Vector3(0.2, 0.4, 8.6), 2.2, 58), em(1.9, juntos([tira("marrom"), som("berro", -8.0, 1.5)]))])
	fala("bode", "Ela nem olhou se tinha fundo.", [cam(Vector3(-1.6, 1.5, 10.6), Vector3(-3.0, 1.35, 12.6), 0.0, 44), cara("bode", "MEDO")])


## Boca do cano no chão da praça: anel de ferro, escuro por dentro e um brilho verde.
func _cano() -> Node3D:
	var m := MalhaLowPoly.new()
	for l in 12:
		var a0 := TAU * l / 12.0
		var a1 := TAU * (l + 1) / 12.0
		m.viga(Vector3(sin(a0) * 1.5, 0.08, cos(a0) * 1.5), Vector3(sin(a1) * 1.5, 0.08, cos(a1) * 1.5), Vector2(0.34, 0.24), Color(0.4, 0.5, 0.4))
	m.cilindro(Vector3(0, 0.015, 0), 1.4, 0.01, 12, Color(0.02, 0.05, 0.02))
	var no := m.instancia(Materiais.personagem())
	var b := MalhaLowPoly.new()
	for l in 12:
		var a0 := TAU * l / 12.0
		var a1 := TAU * (l + 1) / 12.0
		b.viga(Vector3(sin(a0) * 1.28, 0.05, cos(a0) * 1.28), Vector3(sin(a1) * 1.28, 0.05, cos(a1) * 1.28), Vector2(0.05, 0.05), Color.WHITE)
	no.add_child(b.instancia(Materiais.brilhante(Color(0.5, 1.0, 0.3), 2.0)))
	return no
