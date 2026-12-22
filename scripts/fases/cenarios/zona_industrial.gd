extends ConstrutorDeBairro
## Fase 3 — Zona Industrial: galpões, contêineres empilhados, canos e poças tóxicas, sob neblina
## esverdeada. No centro, o pátio de contêineres; em volta: obras, posto, telhados, half-pipe,
## terreno baldio e estacionamento.


func _construir() -> void:
	paleta.merge({
		"nome": "ZONA INDUSTRIAL",
		"concreto": Color(0.56, 0.56, 0.5), "asfalto": Color(0.24, 0.25, 0.23), "calcada": Color(0.6, 0.6, 0.55),
		"grama": Color(0.42, 0.5, 0.25), "terra": Color(0.48, 0.4, 0.28), "muro": Color(0.55, 0.55, 0.5),
		"piscina": Color(0.4, 0.6, 0.5), "fundo": Color(0.16, 0.18, 0.13), "luz": Color(1.0, 0.85, 0.55),
		"quadra": Color(0.5, 0.45, 0.3), "agua": Color(0.3, 0.5, 0.25),
		"predios": [Color(0.58, 0.52, 0.46), Color(0.46, 0.5, 0.56), Color(0.62, 0.46, 0.36), Color(0.52, 0.56, 0.46)],
		"destaques": [Color(1.0, 0.6, 0.1), Color(0.92, 0.86, 0.2), Color(0.3, 0.8, 0.5), Color(0.9, 0.3, 0.2)],
		"destruicao": 0.3, "janelas": 0.08, "perigo": "toxico", "arvores": "morta",
	}, true)
	zonas = ["obras", "conteineres", "posto", "telhados", "conteineres", "half", "terreno", "estacionamento", "obras"]
	# Indústria: barris explosivos por todo lado, carros capotados de rampa e cofres de galpão.
	mundo = {"fio": 1, "carro_capotado": 3, "bueiro": 1, "barril": 9, "poste": 1, "refri": 1, "cofre": 2,
		"esconderijo": 2, "sobrevivente": 1, "sucateiro": 1}
	montar_bairro()
	for p: Vector3 in [Vector3(34, 0.02, 62), Vector3(-62, 0.02, -34), Vector3(-34, 0.02, -70)]:
		perigo(p, 2.8, 14.0, "toxico")
