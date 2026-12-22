class_name Trilho
extends Node3D
## Segmento "grindável" (corrimão, borda de banco, cano, trilho de metrô...).
## O skatista pode encaixar nele com o botão de Grind quando estiver perto.

@export var ponto_a := Vector3.ZERO
@export var ponto_b := Vector3(0, 0, 4)
## Nome exibido na interface ("Corrimão", "Borda", "Cano").
@export var nome_superficie := "Corrimão"

## Cada tipo complica o equilíbrio de um jeito (ver EquilibrioDoCorrimao):
##  - NORMAL: o corpo pende de tempos em tempos, cada vez mais depressa.
##  - ENFERRUJADO: pende mais vezes e solta lascas.
##  - TORTO: às vezes pede dois toques seguidos.
enum TipoDeTrilho { NORMAL, ENFERRUJADO, TORTO }

## Cosseno mínimo entre dois trilhos da mesma linha (uns 32°).
const ALINHAMENTO_DA_LINHA := 0.85

const NOME_DO_TIPO := {TipoDeTrilho.NORMAL: "", TipoDeTrilho.ENFERRUJADO: "ENFERRUJADO", TipoDeTrilho.TORTO: "TORTO"}
const COR_FERRUGEM := Color(0.62, 0.3, 0.12)
const COR_TORTO := Color(0.85, 0.75, 0.2)

@export var tipo_trilho: TipoDeTrilho = TipoDeTrilho.NORMAL

## Linha: o trilho alinhado que o ollie alcança saindo pela ponta A ou pela ponta B (gravado pelo
## cenário em ligar_linhas quando a pista fica pronta).
var proximo_pela_a: Trilho
var proximo_pela_b: Trilho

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


## Próximo trilho da linha no sentido do movimento (1 = de A para B). Null se não houver.
func seguinte(sentido: float) -> Trilho:
	var proximo := proximo_pela_b if sentido > 0.0 else proximo_pela_a
	return proximo if is_instance_valid(proximo) else null


## Grava em cada trilho qual é o próximo da linha nos dois sentidos.
static func ligar_linhas(trilhos: Array) -> void:
	for trilho: Trilho in trilhos:
		trilho.proximo_pela_a = trilho._procurar_seguinte(trilhos, trilho._a, -trilho.direcao_em(0.0))
		trilho.proximo_pela_b = trilho._procurar_seguinte(trilhos, trilho._b, trilho.direcao_em(1.0))


func _procurar_seguinte(trilhos: Array, ponta: Vector3, sentido: Vector3) -> Trilho:
	var frente := FuncoesAuxiliares.achatar(sentido).normalized()
	var melhor: Trilho = null
	var menor := INF
	for outro: Trilho in trilhos:
		if outro == self or outro.comprimento() < 1.5:
			continue
		var pela_a := ponta.distance_squared_to(outro._a) < ponta.distance_squared_to(outro._b)
		var perto := outro._a if pela_a else outro._b
		if absf(FuncoesAuxiliares.achatar(outro.direcao_em(0.0 if pela_a else 1.0)).normalized().dot(frente)) < ALINHAMENTO_DA_LINHA:
			continue
		var ate := FuncoesAuxiliares.achatar(perto - ponta)
		var ao_longo := ate.dot(frente)
		var de_lado := (ate - frente * ao_longo).length()
		var desnivel := perto.y - ponta.y
		if ao_longo < 0.2 or ate.length() > Corrimao.DISTANCIA_DA_LINHA or de_lado > 1.2 + ao_longo * 0.5 or desnivel > 0.9 or desnivel < -3.0:
			continue
		var nota := ao_longo + de_lado * 2.0
		if nota < menor:
			menor = nota
			melhor = outro
	return melhor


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


## Direção no parâmetro `t` (num trilho reto é sempre a mesma; ver TrilhoCurvo).
func direcao_em(_t: float) -> Vector3:
	return direcao()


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
