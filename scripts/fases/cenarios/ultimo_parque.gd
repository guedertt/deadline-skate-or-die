extends ConstrutorDeBairro
## Fase 5 — O Último Parque: o maior skatepark da cidade, sob a lua roxa. No centro, a arena final
## (bowl gigante, palco do último show, quarter pipes, lápides e fogueiras); em volta: parques
## (o lago virou poça tóxica), terreno baldio, half-pipe, praça, telhados e obras.


func _construir() -> void:
	paleta.merge({
		"nome": "ÚLTIMO PARQUE",
		"concreto": Color(0.56, 0.53, 0.62), "asfalto": Color(0.2, 0.18, 0.24), "calcada": Color(0.62, 0.58, 0.64),
		"grama": Color(0.32, 0.44, 0.26), "terra": Color(0.42, 0.32, 0.3), "muro": Color(0.55, 0.5, 0.6),
		"piscina": Color(0.58, 0.38, 0.88), "fundo": Color(0.1, 0.06, 0.12), "luz": Color(0.88, 0.62, 1.0),
		"quadra": Color(0.45, 0.25, 0.5), "agua": Color(0.35, 0.7, 0.25),
		"predios": [Color(0.42, 0.32, 0.52), Color(0.52, 0.32, 0.42), Color(0.32, 0.36, 0.52), Color(0.46, 0.42, 0.5)],
		"destaques": [Color(1.0, 0.25, 0.6), Color(0.72, 0.42, 1.0), Color(0.3, 0.9, 0.9), Color(1.0, 0.85, 0.25)],
		"destruicao": 0.45, "janelas": 0.08, "perigo": "toxico", "arvores": "morta",
	}, true)
	zonas = ["parque", "terreno", "parque", "half", "arena_final", "praca", "telhados", "parque", "obras"]
	# O último parque junta tudo: é a fase mais cheia de brinquedo (e de perigo).
	mundo = {"fio": 1, "fio_eletrico": 1, "colchao": 2, "carro_capotado": 2, "barril": 4, "hidrante": 2, "poste": 2,
		"refri": 2, "cofre": 2, "esconderijo": 1, "sobrevivente": 2, "sucateiro": 1}
	montar_bairro()


## Arena final: bowl gigante, palco do último show ao norte, quarter pipes laterais, lápides e
## fogueiras. A entrada sul (de frente para o ponto inicial) fica livre.
func zona_arena_final() -> void:
	var c1 := _cor("concreto")
	var centro_bowl := _p(0, -5)
	var meia := _meia(14.0, 8.5)
	_chao_quarteirao(MAT_CONCRETO, c1, c1.darkened(0.06), area_do_bowl(centro_bowl, meia))
	bowl(centro_bowl, meia, 6.5, 2.2, _cor("piscina"), _cor("piscina").darkened(0.3), c1, 46.0)
	palco(_p(0, -22.6), _r(0))
	quarter_pipe(_p(-20, 12), _r(270), 10.0, 4.0, 52.0, 2.0, _destaque())
	quarter_pipe(_p(20, 12), _r(90), 10.0, 4.0, 52.0, 2.0, _destaque())
	ledge(_p(-12, 7), _p(-4, 7), 0.45, 0.8, c1)
	ledge(_p(4, 7), _p(12, 7), 0.45, 0.8, c1)
	corrimao(_p(-14, 20), _p(-4, 20), 0.5)
	corrimao(_p(4, 20), _p(14, 20), 0.5)
	# Cemitério improvisado nas laterais (longe do centro da arena e da entrada).
	for i in 10:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var x := lado * rng.randf_range(17.0, 26.0)
		var z := rng.randf_range(-26.0, -2.0)
		bloco(_p(x, z, 0.55), Vector3(0.8, 1.1, 0.25), Color(0.45, 0.44, 0.5), _r(rng.randf_range(-15, 15)),
			Color(0, 0, 0, 0), true, MAT_PEDRA)
	muro(_p(-26, -27.6), _p(26, -27.6), 3.0, _cor("muro"))
	grafite(_p(-17, -27.3, 1.6), _r(0), "SKATE OR DIE", 150, Color(0.95, 0.2, 0.5))
	for p: Vector2 in [Vector2(-24, 24), Vector2(24, 24), Vector2(-12, -18), Vector2(12, -18)]:
		barril(_p(p.x, p.y), Color(0.45, 0.2, 0.12), true)
	for p: Vector2 in [Vector2(-26, 4), Vector2(26, 4)]:
		_poste(p.x, p.y)
	_muro_livre(-20, 26, 180)
	_caixa(0, -22.6, 1.4)
	_caixa(-24, 18)
	_arena = Vector2(0, 12)
