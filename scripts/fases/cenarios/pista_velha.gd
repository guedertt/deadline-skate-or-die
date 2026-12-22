extends ConstrutorDeBairro
## Fase 1 — A Pista Velha: o bairro do Bode num fim de tarde colorido. No centro, a pista velha
## (bowl rebaixado, quarter pipe, funbox, corrimãos); em volta: praça com terraço, comércio,
## quadra, terreno baldio, half-pipe, estacionamento com terraço, telhados e obras.


func _construir() -> void:
	paleta["nome"] = "PISTA VELHA"
	recheio = RecheioDaPistaVelha.new(self)
	zonas = ["praca", "comercio", "quadra", "terreno", "skatepark", "half", "estacionamento", "telhados", "obras"]
	# Bairro de casa: colchões velhos, hidrantes e uma linha de fio para aprender a subir.
	mundo = {"fio": 1, "colchao": 3, "hidrante": 5, "vitrine": 2, "refri": 2, "cofre": 1, "esconderijo": 1,
		"sobrevivente": 1, "sucateiro": 1}
	montar_bairro()
