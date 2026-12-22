extends ConstrutorDeBairro
## Fase 4 — O Subterrâneo: a linha de metrô a céu aberto cortando o bairro de norte a sul, de
## madrugada, com neblina e terceiro trilho energizado. A valeta do metrô atravessa os três
## quarteirões do meio (com rampas até as ruas); em volta: comércio, telhados, praça,
## estacionamento, obras e quadra.


func _construir() -> void:
	paleta.merge({
		"nome": "SUBTERRÂNEO",
		"concreto": Color(0.52, 0.5, 0.54), "asfalto": Color(0.24, 0.23, 0.26), "calcada": Color(0.56, 0.55, 0.58),
		"grama": Color(0.3, 0.4, 0.25), "terra": Color(0.4, 0.33, 0.27), "muro": Color(0.5, 0.48, 0.5),
		"piscina": Color(0.32, 0.48, 0.55), "fundo": Color(0.07, 0.06, 0.08), "luz": Color(1.0, 0.55, 0.32),
		"quadra": Color(0.55, 0.25, 0.2),
		"predios": [Color(0.36, 0.36, 0.44), Color(0.46, 0.32, 0.32), Color(0.32, 0.42, 0.44), Color(0.42, 0.4, 0.36)],
		"destaques": [Color(1.0, 0.22, 0.2), Color(0.22, 0.9, 1.0), Color(1.0, 0.8, 0.1)],
		"destruicao": 0.35, "janelas": 0.06, "perigo": "eletrico", "arvores": "morta",
	}, true)
	zonas = ["comercio", "metro@90", "telhados", "praca", "metro@90", "estacionamento", "obras", "metro@90", "quadra"]
	# Madrugada elétrica: fios de alta tensão (grind que dá choque), bueiros e postes faiscando.
	mundo = {"fio_eletrico": 3, "bueiro": 4, "poste": 5, "vitrine": 3, "refri": 3, "cofre": 1, "sobrevivente": 2,
		"sucateiro": 1}
	montar_bairro()
