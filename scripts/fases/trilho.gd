class_name Trilho
extends Node3D
## Segmento "grindável" (corrimão, borda de banco, cano, trilho de metrô...).
## O skatista pode encaixar nele com o botão de Grind quando estiver perto.

@export var ponto_a := Vector3.ZERO
@export var ponto_b := Vector3(0, 0, 4)
## Nome exibido na interface ("Corrimão", "Borda", "Cano").
@export var nome_superficie := "Corrimão"

## Cada tipo complica o equilíbrio de um jeito (ver ControladorDoSkate._equilibrio_do_grind):
##  - NORMAL: a zona verde do medidor encolhe quanto mais tempo você fica no trilho.
##  - ENFERRUJADO: trava; é preciso martelar o botão de Grind (L) para não parar.
##  - TORTO: a zona verde passeia de um lado para o outro.
enum TipoDeTrilho { NORMAL, ENFERRUJADO, TORTO }

const NOME_DO_TIPO := {TipoDeTrilho.NORMAL: "", TipoDeTrilho.ENFERRUJADO: "ENFERRUJADO", TipoDeTrilho.TORTO: "TORTO"}
const COR_FERRUGEM := Color(0.62, 0.3, 0.12)
const COR_TORTO := Color(0.85, 0.75, 0.2)

@export var tipo_trilho: TipoDeTrilho = TipoDeTrilho.NORMAL

var _a := Vector3.ZERO
var _b := Vector3.ZERO


func _ready() -> void:
	add_to_group(Constantes.GRUPO_TRILHOS)
	atualizar()
	if tipo_trilho != TipoDeTrilho.NORMAL:
		_montar_marcas()


## Ferrugem (manchas laranja e lascas) ou tinta amarela torta, por cima da peça do cenário:
## dá para ver de longe que aquele trilho é diferente.
func _montar_marcas() -> void:
	var m := MalhaLowPoly.new()
	var comprimento := ponto_a.distance_to(ponto_b)
	var passos := maxi(2, int(comprimento / 0.45))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(ponto_a) ^ hash(ponto_b)
	for i in passos:
		var t0 := float(i) / passos
		var t1 := float(i + 1) / passos
		var de := ponto_a.lerp(ponto_b, t0) + Vector3(0, -0.04, 0)
		var ate := ponto_a.lerp(ponto_b, t1) + Vector3(0, -0.04, 0)
		if tipo_trilho == TipoDeTrilho.ENFERRUJADO:
			if rng.randf() < 0.7:
				var cor := COR_FERRUGEM.lerp(Color(0.35, 0.16, 0.08), rng.randf())
				var meio := de.lerp(ate, rng.randf_range(0.2, 0.6))
				m.viga(de, meio, Vector2(0.095, 0.095) * rng.randf_range(0.95, 1.15), cor)
		else:
			# Torto: segmentos alternados levemente deslocados, listrados de amarelo e preto.
			var lado := Vector3(0, 0, 0.035 * (1.0 if i % 2 == 0 else -1.0))
			var cor := COR_TORTO if i % 2 == 0 else Color(0.12, 0.12, 0.12)
			m.viga(de + lado * 0.5, ate - lado * 0.5, Vector2(0.09, 0.09), cor)
	var instancia := MeshInstance3D.new()
	instancia.name = "Marcas"
	instancia.mesh = m.construir(Materiais.cenario())
	instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instancia)


func nome_do_tipo() -> String:
	return NOME_DO_TIPO[tipo_trilho]


func atualizar() -> void:
	_a = to_global(ponto_a)
	_b = to_global(ponto_b)


func a_global() -> Vector3:
	return _a


func b_global() -> Vector3:
	return _b


func comprimento() -> float:
	return _a.distance_to(_b)


func direcao() -> Vector3:
	return (_b - _a).normalized()


func parametro(p: Vector3) -> float:
	var ab := _b - _a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return 0.0
	return clampf((p - _a).dot(ab) / l2, 0.0, 1.0)


func ponto_em(t: float) -> Vector3:
	return _a.lerp(_b, t)


func ponto_mais_proximo(p: Vector3) -> Vector3:
	return ponto_em(parametro(p))
