class_name EstrelinhasDeTonto
extends Node3D
## Estrelinhas rodando em volta da cabeça de quem sentou tonto (o Fominha no lugar da cena de morte).

const QUANTAS := 5


static func prender(rig: ModeloHumanoide) -> EstrelinhasDeTonto:
	var e := EstrelinhasDeTonto.new()
	e.name = "Estrelinhas"
	rig.anexo("Head").add_child(e)
	e.position = Vector3(0, rig.cabeca.end.y + 0.06, rig.cabeca.get_center().z)
	for i in QUANTAS:
		var m := MalhaLowPoly.new()
		for g: float in [0.0, 60.0, 120.0]:
			m.caixa(Vector3.ZERO, Vector3(0.075, 0.018, 0.018), Color(1.0, 0.88, 0.25), Vector3(0, 0, g))
		e.add_child(m.instancia(Materiais.brilhante(Color(1.0, 0.85, 0.2), 1.1)))
	return e


## Sentado no chão, perna esticada, mãos atrás e a cabeça rodando devagar.
static func pose(t: float) -> Dictionary:
	return {"quadril_pos": Vector3(0, -0.8, 0), "tronco": Vector3(-8 + sin(t * 2.1) * 4.0, 0, cos(t * 2.1) * 5.0), "cabeca": Vector3(6 + cos(t * 2.1) * 9.0, 0, sin(t * 2.1) * 12.0),
		"perna_e": Vector3(-86, 0, 20), "canela_e": Vector3(8, 0, 0), "perna_d": Vector3(-86, 0, -20), "canela_d": Vector3(8, 0, 0),
		"braco_e": Vector3(28, 0, 26), "braco_d": Vector3(28, 0, -26), "antebraco_e": Vector3(-6, 0, 0), "antebraco_d": Vector3(-6, 0, 0)}


func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in get_child_count():
		var a := t * 3.2 + TAU * i / QUANTAS
		var estrela := get_child(i) as Node3D
		estrela.position = Vector3(cos(a) * 0.27, sin(a * 2.0) * 0.03, sin(a) * 0.27)
		estrela.rotation = Vector3(0, 0, t * 2.0 + i)
