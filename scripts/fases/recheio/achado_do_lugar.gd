class_name AchadoDoLugar
extends PontoDoMundo
## O que tem para achar dentro de cada lugar: abre uma vez, solta latinhas ou cura e deixa um bilhete
## (a piada do lugar) pichado em cima.

enum Tipo { ARMARIO, GELADEIRA, CAIXA_REGISTRADORA, MOCHILA }

const TEXTO := {Tipo.ARMARIO: "Abrir o armário", Tipo.GELADEIRA: "Abrir a geladeira", Tipo.CAIXA_REGISTRADORA: "Arrombar o caixa", Tipo.MOCHILA: "Mexer na mochila"}

var tipo := Tipo.ARMARIO
var bilhete := ""
var aberto := false
var _tampa: Node3D
var _rotulo: Label3D


func _ready() -> void:
	super()
	var m := MalhaLowPoly.new()
	var t := MalhaLowPoly.new()
	_tampa = Node3D.new()
	match tipo:
		Tipo.ARMARIO:
			m.caixa(Vector3(0, 0.95, -0.05), Vector3(1.0, 1.9, 0.5), Color(0.34, 0.42, 0.42))
			m.caixa(Vector3(0, 0.95, 0.2), Vector3(0.9, 1.75, 0.02), Color(0.08, 0.09, 0.1))
			t.caixa(Vector3(0.45, 0, 0), Vector3(0.9, 1.75, 0.05), Color(0.42, 0.52, 0.5))
			for i in 3:
				t.caixa(Vector3(0.45, 0.6 - i * 0.12, 0.03), Vector3(0.5, 0.04, 0.02), Color(0.2, 0.25, 0.25))
			_tampa.position = Vector3(-0.45, 0.95, 0.24)
			colisao(Vector3(0, 0.95, 0), Vector3(1.0, 1.9, 0.55))
		Tipo.GELADEIRA:
			m.caixa(Vector3(0, 0.9, -0.05), Vector3(0.95, 1.8, 0.7), Color(0.86, 0.86, 0.8))
			m.caixa(Vector3(0, 0.9, 0.31), Vector3(0.8, 1.6, 0.02), Color(0.35, 0.5, 0.42))
			for i in 3:
				m.cilindro(Vector3(-0.25 + i * 0.25, 0.75, 0.3), 0.08, 0.25, 6, Color(0.35, 0.9, 0.25))
			t.caixa(Vector3(0.46, 0, 0), Vector3(0.92, 1.7, 0.07), Color(0.92, 0.92, 0.86))
			t.caixa(Vector3(0.82, 0.1, 0.06), Vector3(0.05, 0.6, 0.06), Color(0.5, 0.5, 0.5))
			_tampa.position = Vector3(-0.46, 0.92, 0.34)
			colisao(Vector3(0, 0.9, 0), Vector3(0.95, 1.8, 0.8))
		Tipo.CAIXA_REGISTRADORA:
			m.caixa(Vector3(0, 0.45, 0), Vector3(1.5, 0.9, 0.7), Color(0.45, 0.32, 0.2))
			m.caixa(Vector3(0, 1.1, -0.05), Vector3(0.55, 0.38, 0.45), Color(0.3, 0.32, 0.34))
			m.caixa(Vector3(0, 1.38, -0.15), Vector3(0.45, 0.2, 0.1), Color(0.45, 0.95, 0.35))
			t.caixa(Vector3(0, 0, 0), Vector3(0.5, 0.13, 0.4), Color(0.24, 0.25, 0.27))
			_tampa.position = Vector3(0, 0.96, 0.02)
			colisao(Vector3(0, 0.65, 0), Vector3(1.5, 1.3, 0.7))
		Tipo.MOCHILA:
			m.caixa(Vector3(0, 0.3, 0), Vector3(0.6, 0.6, 0.38), Color(0.72, 0.28, 0.2), Vector3(-10, 0, 4))
			m.caixa(Vector3(0, 0.2, 0.22), Vector3(0.4, 0.28, 0.1), Color(0.55, 0.2, 0.16), Vector3(-10, 0, 4))
			t.caixa(Vector3(0, 0, 0.1), Vector3(0.62, 0.1, 0.4), Color(0.8, 0.34, 0.24))
			_tampa.position = Vector3(0, 0.62, -0.12)
	add_child(instancia_de(m))
	_tampa.add_child(instancia_de(t))
	add_child(_tampa)
	_rotulo = placa_pichada(bilhete, 30, Constantes.COR_PAPEL, true)
	_rotulo.position = Vector3(0, 2.3, 0)
	_rotulo.visible = false
	_rotulo.visibility_range_end = 14.0
	add_child(_rotulo)


func pode_interagir() -> bool:
	return not aberto


func texto_interacao() -> String:
	return TEXTO[tipo]


func aparece_no_mapa() -> bool:
	return not aberto


func cor_no_mapa() -> Color:
	return COR_AJUDA


func interagir(_j: Jogador) -> void:
	if aberto:
		return
	aberto = true
	var t := create_tween()
	match tipo:
		Tipo.ARMARIO, Tipo.GELADEIRA:
			t.tween_property(_tampa, "rotation:y", deg_to_rad(-115.0), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Tipo.CAIXA_REGISTRADORA:
			t.tween_property(_tampa, "position:z", 0.4, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Tipo.MOCHILA:
			t.tween_property(_tampa, "rotation:x", deg_to_rad(-95.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_rotulo.visible = bilhete != ""
	Audio.tocar("impacto", -8.0, 0.1, 0.8)
	recompensar(300, 8.0)
	if tipo == Tipo.GELADEIRA or tipo == Tipo.MOCHILA:
		soltar("cura", 25.0)
	soltar("latinha", 1.0 + floorf(Corrida.ciclo * 0.5), 2 if tipo == Tipo.GELADEIRA else 4, 1.2)
	Salvamento.incrementar("achados")
