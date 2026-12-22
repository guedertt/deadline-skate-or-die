class_name SituacoesDeZumbi
extends RefCounted
## Zumbis pegos no meio de alguma coisa: parados na pose até perceberem o skatista (ou levarem dano,
## ou um vizinho chamar). A pose entra por cima do clipe parado (AnimadorDeZumbi).

const PERCEPCAO := 10.0

const POSES := {
	# Sentado no balcão, no banco, na arquibancada.
	"sentado": {"quadril_pos": Vector3(0, -0.42, 0), "perna_e": Vector3(-88, 0, 6), "perna_d": Vector3(-84, 0, -6), "canela_e": Vector3(84, 0, 0), "canela_d": Vector3(80, 0, 0),
		"tronco": Vector3(18, 0, 6), "cabeca": Vector3(24, 0, 12), "braco_e": Vector3(-28, 0, 6), "braco_d": Vector3(-34, 0, -6), "antebraco_e": Vector3(-30, 0, 0), "antebraco_d": Vector3(-24, 0, 0)},
	# Debruçado na catraca, na janela, na grade.
	"preso": {"tronco": Vector3(58, 0, 0), "cabeca": Vector3(-30, 0, 14), "braco_e": Vector3(-96, 0, 12), "braco_d": Vector3(-88, 0, -14), "perna_e": Vector3(6, 0, 6), "perna_d": Vector3(-14, 0, -6)},
	# Largado na boia ou na espreguiçadeira.
	"boiando": {"quadril_pos": Vector3(0, -0.62, 0), "quadril": Vector3(-58, 0, 0), "perna_e": Vector3(-28, 0, 14), "perna_d": Vector3(-22, 0, -14), "canela_e": Vector3(26, 0, 0), "canela_d": Vector3(18, 0, 0),
		"braco_e": Vector3(-10, 0, 78), "braco_d": Vector3(-10, 0, -78), "cabeca": Vector3(14, 0, 10)},
	# Batendo a cabeça na parede.
	"parede": {"tronco": Vector3(16, 0, 0), "cabeca": Vector3(34, 0, 0), "braco_e": Vector3(8, 0, 4), "braco_d": Vector3(8, 0, -4), "perna_e": Vector3(-6, 0, 4), "perna_d": Vector3(8, 0, -4)},
	# Fuçando no lixo ou no chão.
	"fucando": {"quadril_pos": Vector3(0, -0.3, 0), "tronco": Vector3(64, 0, 0), "cabeca": Vector3(10, 0, 0), "braco_e": Vector3(-74, 0, 8), "braco_d": Vector3(-60, 0, -8), "perna_e": Vector3(-52, 0, 8), "perna_d": Vector3(-46, 0, -8),
		"canela_e": Vector3(78, 0, 0), "canela_d": Vector3(70, 0, 0)},
	# Olhando para cima, hipnotizado pelo letreiro.
	"bobo": {"tronco": Vector3(-10, 0, 0), "cabeca": Vector3(-38, 0, 8), "braco_e": Vector3(4, 0, 6), "braco_d": Vector3(4, 0, -6)},
}


## Pose com um balanço próprio (`t` em segundos).
static func pose(nome: String, t: float) -> Dictionary:
	var p: Dictionary = (POSES.get(nome, POSES["bobo"]) as Dictionary).duplicate()
	match nome:
		"parede":
			p["cabeca"] = Vector3(20.0 + 26.0 * maxf(sin(t * 3.0), 0.0), 0, 0)
		"preso":
			p["braco_e"] = Vector3(-96.0 + sin(t * 4.0) * 14.0, 0, 12)
			p["braco_d"] = Vector3(-88.0 + sin(t * 4.0 + 2.0) * 14.0, 0, -14)
		"fucando":
			p["braco_e"] = Vector3(-74.0 + sin(t * 5.0) * 22.0, 0, 8)
			p["braco_d"] = Vector3(-60.0 - sin(t * 5.0) * 22.0, 0, -8)
		_:
			p["cabeca"] = (p["cabeca"] as Vector3) + Vector3(sin(t * 0.9) * 6.0, 0, sin(t * 0.6) * 8.0)
	return p
