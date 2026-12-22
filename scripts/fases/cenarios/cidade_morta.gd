extends ConstrutorDeBairro
## Fase 2 — Cidade Morta: o centro da cidade ao anoitecer, letreiros acesos e carros destruídos.
## No centro, a praça com terraço, estátua e fonte; em volta: comércio, telhados, posto,
## estacionamento, obras e quadra. Ônibus largados nos cruzamentos e focos de incêndio.


func _construir() -> void:
	paleta.merge({
		"nome": "CIDADE MORTA",
		"concreto": Color(0.64, 0.63, 0.68), "asfalto": Color(0.22, 0.22, 0.27), "calcada": Color(0.78, 0.76, 0.8),
		"muro": Color(0.7, 0.68, 0.74), "piscina": Color(0.42, 0.6, 0.95), "fundo": Color(0.2, 0.17, 0.26),
		"luz": Color(1.0, 0.72, 0.5), "quadra": Color(0.25, 0.55, 0.75),
		"predios": [Color(0.55, 0.62, 0.88), Color(0.88, 0.46, 0.56), Color(0.96, 0.72, 0.42), Color(0.5, 0.8, 0.74),
			Color(0.72, 0.56, 0.88), Color(0.86, 0.86, 0.82)],
		"destaques": [Color(1.0, 0.25, 0.65), Color(0.25, 0.95, 1.0), Color(1.0, 0.9, 0.25), Color(0.6, 1.0, 0.35),
			Color(0.78, 0.42, 1.0)],
		"destruicao": 0.4, "janelas": 0.32,
	}, true)
	zonas = ["comercio", "telhados", "posto", "estacionamento", "praca", "comercio", "obras", "quadra", "telhados"]
	# Centro: vitrines para estourar, postes que tombam, bueiros soltando vapor e fios de bonde.
	mundo = {"fio": 2, "bueiro": 3, "vitrine": 7, "poste": 4, "hidrante": 2, "refri": 2, "cofre": 1,
		"esconderijo": 1, "sobrevivente": 2, "sucateiro": 1}
	montar_bairro()
	onibus(Vector3(34, 0, -34), 35.0)
	onibus(Vector3(-34, 0, 34), -20.0, Color(0.2, 0.5, 0.8))
	for p: Vector3 in [Vector3(-34, 0.17, -34), Vector3(34, 0.17, 34)]:
		perigo(p, 2.2, 10.0, "fogo")
		fogueira(p + Vector3(0, 0.2, 0), 0.9)
