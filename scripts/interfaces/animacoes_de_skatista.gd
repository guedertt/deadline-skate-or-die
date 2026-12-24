class_name AnimacoesDeSkatista
extends RefCounted
## As atuações de cada skatista na seleção: "curta" (ao passar por ele, até 0,8 s), "completa" (ao
## confirmar, 1,5 a 2,2 s) e "exclusivo" (demonstra o movimento só dele, de tempos em tempos).
##
## Cada quadro é [tempo, pose, extras]. A pose usa as juntas da PoseProcedural (graus; o que falta fica
## solto): braço ou perna com X negativo vai para a frente, Z abre o braço esquerdo (positivo) e o
## direito (negativo); tronco e cabeça com X positivo se inclinam para a frente. Extras passam de um
## quadro para o outro até serem trocados:
##   s = shape [posição, rotação em graus]  ·  p = deslocamento do palco  ·  g = giro do palco (graus)
##   y = altura só do corpo
## `eventos` [tempo, nome]: som, cara e efeito (AtuacaoDoSkatista e FilaDeSkatistas).

## Shape em pé, encostado no skatista.
const EM_PE := [Vector3(0.55, 0.42, 0.1), Vector3(-90, 90, -10)]
const NO_CHAO := [Vector3(0, 0.0, 0.3), Vector3(0, 90, 0)]
const MONTADO := [Vector3(0, 0.0, 0.0), Vector3(0, 90, 0)]
## De lado em cima do shape, joelho dobrado, braços soltos.
const EM_CIMA := {"quadril": Vector3(0, 78, 0), "quadril_pos": Vector3(0, -0.1, 0), "tronco": Vector3(14, -30, 0), "cabeca": Vector3(-6, -44, 0),
	"braco_e": Vector3(-20, 0, 42), "braco_d": Vector3(10, 0, -42), "antebraco_e": Vector3(-24, 0, 0), "antebraco_d": Vector3(-24, 0, 0),
	"perna_e": Vector3(-34, 0, 14), "canela_e": Vector3(48, 0, 0), "perna_d": Vector3(-26, 0, -14), "canela_d": Vector3(46, 0, 0)}
const EM_PE_FIRME := {"braco_e": Vector3(0, 0, 8), "braco_d": Vector3(0, 0, -8), "antebraco_e": Vector3(-12, 0, 0), "antebraco_d": Vector3(-12, 0, 0),
	"perna_e": Vector3(0, 0, 5), "perna_d": Vector3(0, 0, -5)}

const TODAS := {
	"bode": {
		"curta": {"quadros": [
			[0.0, {}],
			[0.16, {"tronco": Vector3(10, 0, 0), "cabeca": Vector3(20, 0, 0)}],
			[0.34, {"tronco": Vector3(-10, 0, 0), "cabeca": Vector3(-30, 0, 0), "braco_e": Vector3(14, 0, 20), "braco_d": Vector3(14, 0, -20)}],
			[0.46, {"tronco": Vector3(-8, 0, 0), "cabeca": Vector3(-22, 0, 7), "braco_e": Vector3(14, 0, 22), "braco_d": Vector3(14, 0, -22)}],
			[0.58, {"tronco": Vector3(-8, 0, 0), "cabeca": Vector3(-28, 0, -4), "braco_e": Vector3(12, 0, 18), "braco_d": Vector3(12, 0, -18)}],
			[0.8, {}]],
			"eventos": [[0.05, "cara:PROVOCANDO"], [0.36, "bufada"]]},
		"completa": {"quadros": [
			[0.0, {}],
			[0.24, {"quadril_pos": Vector3(0, -0.12, -0.08), "tronco": Vector3(-20, 0, 0), "cabeca": Vector3(-24, 0, 0), "braco_e": Vector3(34, 0, 26), "braco_d": Vector3(34, 0, -26),
				"perna_e": Vector3(-24, 0, 6), "canela_e": Vector3(38, 0, 0), "perna_d": Vector3(6, 0, -6), "canela_d": Vector3(28, 0, 0)}],
			[0.4, {"quadril_pos": Vector3(0, 0, 0.1), "tronco": Vector3(56, 0, 0), "cabeca": Vector3(34, 0, 0), "braco_e": Vector3(74, 0, 24), "braco_d": Vector3(74, 0, -24),
				"perna_e": Vector3(-34, 0, 4), "canela_e": Vector3(20, 0, 0), "perna_d": Vector3(34, 0, -4), "canela_d": Vector3(20, 0, 0)}, {"y": 0.16, "p": Vector3(0, 0, 0.35)}],
			[0.58, {"quadril_pos": Vector3(0, -0.1, 0), "tronco": Vector3(34, 0, 0), "cabeca": Vector3(10, 0, 0), "braco_e": Vector3(30, 0, 30), "braco_d": Vector3(30, 0, -30),
				"perna_e": Vector3(-34, 0, 8), "canela_e": Vector3(40, 0, 0), "perna_d": Vector3(10, 0, -8), "canela_d": Vector3(30, 0, 0)}, {"y": 0.0}],
			[0.8, {"tronco": Vector3(-20, 0, 0), "cabeca": Vector3(-14, 0, 0), "braco_e": Vector3(20, 0, 30), "braco_d": Vector3(20, 0, -30), "antebraco_e": Vector3(-60, 0, 0), "antebraco_d": Vector3(-60, 0, 0)}],
			[0.94, {"quadril_pos": Vector3(0, -0.08, 0), "tronco": Vector3(24, 0, 0), "cabeca": Vector3(-34, 0, 0), "braco_e": Vector3(44, 0, 46), "braco_d": Vector3(44, 0, -46),
				"perna_e": Vector3(-20, 0, 12), "canela_e": Vector3(30, 0, 0), "perna_d": Vector3(-8, 0, -12), "canela_d": Vector3(24, 0, 0)}],
			[1.18, {"quadril_pos": Vector3(0, -0.08, 0), "tronco": Vector3(27, 4, 0), "cabeca": Vector3(-30, 0, 5), "braco_e": Vector3(50, 0, 50), "braco_d": Vector3(50, 0, -50),
				"perna_e": Vector3(-20, 0, 12), "canela_e": Vector3(30, 0, 0), "perna_d": Vector3(-8, 0, -12), "canela_d": Vector3(24, 0, 0)}, {"s": EM_PE}],
			[1.45, {"quadril_pos": Vector3(0, -0.14, 0), "tronco": Vector3(26, 0, 0), "cabeca": Vector3(-20, 0, 0), "braco_e": Vector3(-30, 0, 10), "braco_d": Vector3(20, 0, -10),
				"perna_e": Vector3(-34, 0, 6), "canela_e": Vector3(50, 0, 0), "perna_d": Vector3(-24, 0, -6), "canela_d": Vector3(50, 0, 0)}, {"s": MONTADO}],
			[1.62, {"quadril": Vector3(0, 40, 0), "tronco": Vector3(10, 0, 0), "braco_e": Vector3(-30, 0, 70), "braco_d": Vector3(-30, 0, -70),
				"perna_e": Vector3(-50, 0, 8), "canela_e": Vector3(70, 0, 0), "perna_d": Vector3(-44, 0, -8), "canela_d": Vector3(70, 0, 0)}, {"y": 0.42}],
			[1.8, EM_CIMA, {"y": 0.1}],
			[2.1, EM_CIMA, {"y": 0.1}]],
			"eventos": [[0.0, "cara:RAIVA"], [0.3, "vento"], [0.4, "tranco"], [0.92, "cara:GRITO"], [0.92, "berro"], [1.36, "cara:PROVOCANDO"], [1.42, "shape"], [1.78, "shape"]]},
		"exclusivo": {"quadros": [
			[0.0, {}],
			[0.28, {"quadril_pos": Vector3(0, -0.14, 0), "tronco": Vector3(30, 0, 0), "cabeca": Vector3(30, 0, 0), "braco_e": Vector3(40, 0, 16), "braco_d": Vector3(40, 0, -16),
				"perna_e": Vector3(-36, 0, 4), "canela_e": Vector3(50, 0, 0), "perna_d": Vector3(14, 0, -4), "canela_d": Vector3(40, 0, 0)}, {"p": Vector3(0, 0, -0.18)}],
			[0.5, {"tronco": Vector3(62, 0, 0), "cabeca": Vector3(20, 0, 0), "braco_e": Vector3(80, 0, 14), "braco_d": Vector3(80, 0, -14),
				"perna_e": Vector3(-50, 0, 0), "canela_e": Vector3(30, 0, 0), "perna_d": Vector3(40, 0, 0), "canela_d": Vector3(20, 0, 0)}, {"p": Vector3(0, 0, 0.55)}],
			[0.66, {"tronco": Vector3(-14, 0, 0), "cabeca": Vector3(-34, 0, 0), "braco_e": Vector3(30, 0, 40), "braco_d": Vector3(30, 0, -40), "perna_e": Vector3(-30, 0, 0), "canela_e": Vector3(20, 0, 0)}, {"p": Vector3(0, 0, 0.6)}],
			[0.9, {"tronco": Vector3(4, 0, 0)}, {"p": Vector3(0, 0, 0.5)}],
			[1.2, {}, {"p": Vector3.ZERO}]],
			"eventos": [[0.1, "cara:RAIVA"], [0.42, "vento"], [0.6, "tranco"], [0.95, "cara:NORMAL"]]},
	},
	"rata": {
		"curta": {"quadros": [
			[0.0, {}],
			[0.16, {"braco_d": Vector3(-160, 0, -14), "antebraco_d": Vector3(-14, 0, 0), "cabeca": Vector3(-12, -20, 0), "braco_e": Vector3(10, 0, 30), "antebraco_e": Vector3(-70, -40, 0)},
				{"s": [Vector3(-0.3, 1.98, 0.24), Vector3(0, 90, 0)]}],
			[0.6, {"braco_d": Vector3(-162, 0, -12), "antebraco_d": Vector3(-14, 0, 0), "cabeca": Vector3(-14, -24, 6), "braco_e": Vector3(10, 0, 30), "antebraco_e": Vector3(-70, -40, 0)},
				{"s": [Vector3(-0.3, 1.98, 0.24), Vector3(6, 1010, 6)]}],
			[0.8, {}, {"s": [Vector3(0.55, 0.42, 0.1), Vector3(-90, 1170, -10)]}]],
			"eventos": [[0.0, "cara:FELIZ"], [0.12, "giro"]]},
		"completa": {"quadros": [
			[0.0, {}],
			[0.24, {"tronco": Vector3(14, 0, 0), "cabeca": Vector3(-8, 0, 0), "braco_e": Vector3(-20, 0, 30), "braco_d": Vector3(10, 0, -34)}, {"s": NO_CHAO}],
			[0.42, {"quadril_pos": Vector3(0, -0.08, 0), "tronco": Vector3(8, 16, 0), "cabeca": Vector3(0, 40, 0), "braco_e": Vector3(-20, 0, 60), "braco_d": Vector3(20, 0, -60),
				"perna_e": Vector3(-14, 0, 4), "canela_e": Vector3(26, 0, 0), "perna_d": Vector3(38, 0, -4), "canela_d": Vector3(60, 0, 0)}],
			[0.54, {"tronco": Vector3(-14, -14, 0), "cabeca": Vector3(4, 58, 0), "braco_e": Vector3(20, 0, 66), "braco_d": Vector3(-20, 0, -50),
				"perna_d": Vector3(-64, 0, -4), "canela_d": Vector3(12, 0, 0)}, {"s": [Vector3(-0.1, 0.3, 0.45), Vector3(0, 90, 120)]}],
			[0.8, {"tronco": Vector3(-8, 0, 0), "cabeca": Vector3(2, 62, 0), "braco_e": Vector3(0, 0, 40), "braco_d": Vector3(-60, 0, -60), "antebraco_d": Vector3(-20, 0, 0),
				"perna_d": Vector3(-20, 0, -4), "canela_d": Vector3(20, 0, 0)}, {"s": [Vector3(-0.42, 1.75, 0.3), Vector3(0, 90, 720)]}],
			[1.02, {"cabeca": Vector3(2, 60, 0), "braco_e": Vector3(0, 0, 22), "antebraco_e": Vector3(-80, -40, 0), "braco_d": Vector3(-84, 0, -48), "antebraco_d": Vector3(-10, 0, 0)},
				{"s": [Vector3(-0.52, 1.22, 0.46), Vector3(-90, 90, 1080)]}],
			[1.14, {"quadril": Vector3(0, 0, 4), "cabeca": Vector3(0, 40, 0), "braco_e": Vector3(10, 0, 34), "antebraco_e": Vector3(-86, -40, 0), "braco_d": Vector3(-76, 0, -46), "antebraco_d": Vector3(-12, 0, 0)},
				{"s": [Vector3(-0.52, 1.14, 0.44), Vector3(-90, 90, 1080)]}],
			[1.34, {"quadril": Vector3(0, 0, 6), "tronco": Vector3(-4, 0, -4), "cabeca": Vector3(-4, 0, 12), "braco_e": Vector3(10, 0, 36), "antebraco_e": Vector3(-88, -40, 0), "braco_d": Vector3(-70, 0, -44), "antebraco_d": Vector3(-14, 0, 0)}],
			[1.9, {"quadril": Vector3(0, 0, 6), "tronco": Vector3(-4, 0, -4), "cabeca": Vector3(-2, 0, 14), "braco_e": Vector3(10, 0, 36), "antebraco_e": Vector3(-88, -40, 0), "braco_d": Vector3(-70, 0, -44), "antebraco_d": Vector3(-14, 0, 0)}]],
			"eventos": [[0.22, "shape"], [0.5, "giro"], [1.02, "pega"], [1.34, "cara:PROVOCANDO"]]},
		"exclusivo": {"quadros": [
			[0.0, {}],
			[0.22, EM_CIMA, {"s": MONTADO, "y": 0.1}],
			[0.36, {"quadril": Vector3(0, 78, 0), "quadril_pos": Vector3(0, -0.24, 0), "tronco": Vector3(30, -30, 0), "braco_e": Vector3(20, 0, 30), "braco_d": Vector3(20, 0, -30),
				"perna_e": Vector3(-60, 0, 14), "canela_e": Vector3(90, 0, 0), "perna_d": Vector3(-54, 0, -14), "canela_d": Vector3(90, 0, 0)}],
			[0.62, {"quadril": Vector3(0, 78, 0), "tronco": Vector3(10, -30, 0), "braco_e": Vector3(-20, 0, 86), "braco_d": Vector3(-20, 0, -86),
				"perna_e": Vector3(-70, 0, 22), "canela_e": Vector3(90, 0, 0), "perna_d": Vector3(-64, 0, -22), "canela_d": Vector3(90, 0, 0)}, {"y": 0.72, "s": [Vector3(0, 0.4, 0), Vector3(0, 180, 380)]}],
			[0.86, {"quadril": Vector3(0, 78, 0), "tronco": Vector3(14, -30, 0), "braco_e": Vector3(-10, 0, 70), "braco_d": Vector3(-10, 0, -70),
				"perna_e": Vector3(-44, 0, 14), "canela_e": Vector3(60, 0, 0), "perna_d": Vector3(-38, 0, -14), "canela_d": Vector3(60, 0, 0)}, {"y": 0.4, "s": [Vector3(0, 0.28, 0), Vector3(0, 270, 720)]}],
			[1.0, EM_CIMA, {"y": 0.1, "s": [Vector3(0, 0, 0), Vector3(0, 270, 720)]}],
			[1.2, EM_CIMA],
			[1.5, {}, {"y": 0.0, "s": [Vector3(0.55, 0.42, 0.1), Vector3(-90, 450, 710)]}]],
			"eventos": [[0.0, "cara:CONCENTRADO"], [0.38, "ollie"], [0.44, "giro"], [1.0, "shape"], [1.05, "cara:NORMAL"]]},
	},
	"tijolo": {
		"curta": {"quadros": [
			[0.0, {}],
			[0.2, {"tronco": Vector3(6, 0, 0), "cabeca": Vector3(10, 0, 0), "braco_e": Vector3(-46, 0, -16), "antebraco_e": Vector3(-74, 26, 0), "braco_d": Vector3(-46, 0, 16), "antebraco_d": Vector3(-74, -26, 0)}],
			[0.38, {"tronco": Vector3(2, 0, 0), "cabeca": Vector3(2, 0, 0), "braco_e": Vector3(-82, 0, -14), "antebraco_e": Vector3(-16, 10, 0), "braco_d": Vector3(-82, 0, 14), "antebraco_d": Vector3(-16, -10, 0)}],
			[0.55, {"tronco": Vector3(0, 0, 0), "cabeca": Vector3(-6, 0, 12), "braco_e": Vector3(-78, 0, -14), "antebraco_e": Vector3(-20, 10, 0), "braco_d": Vector3(-78, 0, 14), "antebraco_d": Vector3(-20, -10, 0)}],
			[0.8, {}]],
			"eventos": [[0.0, "cara:CONCENTRADO"], [0.37, "estalo"], [0.5, "estalo"]]},
		"completa": {"quadros": [
			[0.0, {}],
			[0.26, {"quadril_pos": Vector3(0, -0.12, 0), "tronco": Vector3(30, 0, 0), "cabeca": Vector3(-10, 0, 0), "braco_e": Vector3(-40, 0, 10), "braco_d": Vector3(-40, 0, -10), "antebraco_e": Vector3(-20, 0, 0), "antebraco_d": Vector3(-20, 0, 0),
				"perna_e": Vector3(-34, 0, 12), "canela_e": Vector3(50, 0, 0), "perna_d": Vector3(-34, 0, -12), "canela_d": Vector3(50, 0, 0)}, {"s": [Vector3(0, 0.62, 0.55), Vector3(0, 90, 0)]}],
			[0.58, {"tronco": Vector3(-18, 0, 0), "cabeca": Vector3(-16, 0, 0), "braco_e": Vector3(-166, 0, 8), "braco_d": Vector3(-166, 0, -8), "antebraco_e": Vector3(-8, 0, 0), "antebraco_d": Vector3(-8, 0, 0),
				"perna_e": Vector3(-6, 0, 12), "perna_d": Vector3(-6, 0, -12)}, {"s": [Vector3(0, 2.02, -0.02), Vector3(0, 90, 0)]}],
			[0.78, {"tronco": Vector3(-24, 0, 0), "cabeca": Vector3(-12, 0, 0), "braco_e": Vector3(-176, 0, 8), "braco_d": Vector3(-176, 0, -8), "antebraco_e": Vector3(-14, 0, 0), "antebraco_d": Vector3(-14, 0, 0),
				"perna_e": Vector3(-14, 0, 12), "canela_e": Vector3(16, 0, 0), "perna_d": Vector3(-14, 0, -12), "canela_d": Vector3(16, 0, 0)}, {"s": [Vector3(0, 2.0, -0.22), Vector3(0, 90, -14)]}],
			[0.9, {"quadril_pos": Vector3(0, -0.3, 0), "tronco": Vector3(58, 0, 0), "cabeca": Vector3(-20, 0, 0), "braco_e": Vector3(-34, 0, 10), "braco_d": Vector3(-34, 0, -10),
				"perna_e": Vector3(-66, 0, 16), "canela_e": Vector3(92, 0, 0), "perna_d": Vector3(-66, 0, -16), "canela_d": Vector3(92, 0, 0)}, {"s": [Vector3(0, 0.02, 0.72), Vector3(0, 90, 0)]}],
			[1.3, {"quadril_pos": Vector3(0, -0.3, 0), "tronco": Vector3(56, 0, 0), "cabeca": Vector3(-34, 0, 0), "braco_e": Vector3(-34, 0, 12), "braco_d": Vector3(-34, 0, -12),
				"perna_e": Vector3(-66, 0, 16), "canela_e": Vector3(92, 0, 0), "perna_d": Vector3(-66, 0, -16), "canela_d": Vector3(92, 0, 0)}],
			[1.62, {"tronco": Vector3(-6, 0, 0), "cabeca": Vector3(-10, 0, 0), "braco_e": Vector3(10, 0, 26), "braco_d": Vector3(10, 0, -26), "antebraco_e": Vector3(-60, 0, 0), "antebraco_d": Vector3(-60, 0, 0),
				"perna_e": Vector3(0, 0, 12), "perna_d": Vector3(0, 0, -12)}],
			[1.8, {"tronco": Vector3(-4, 0, 0), "cabeca": Vector3(-8, 0, 0), "braco_e": Vector3(-34, 0, -18), "braco_d": Vector3(-34, 0, 18), "antebraco_e": Vector3(-60, 60, 0), "antebraco_d": Vector3(-60, -60, 0),
				"perna_e": Vector3(0, 0, 12), "perna_d": Vector3(0, 0, -12)}],
			[2.2, {"tronco": Vector3(-5, 0, 0), "cabeca": Vector3(-10, 0, 0), "braco_e": Vector3(-34, 0, -18), "braco_d": Vector3(-34, 0, 18), "antebraco_e": Vector3(-60, 60, 0), "antebraco_d": Vector3(-60, -60, 0),
				"perna_e": Vector3(0, 0, 12), "perna_d": Vector3(0, 0, -12)}]],
			"eventos": [[0.0, "cara:CONCENTRADO"], [0.6, "cara:GRITO"], [0.82, "vento"], [0.9, "pancada"], [1.5, "cara:RAIVA"], [1.76, "tranco"]]},
		"exclusivo": {"quadros": [
			[0.0, {}],
			[0.36, {"tronco": Vector3(-14, 24, 0), "cabeca": Vector3(0, -16, 0), "braco_d": Vector3(-168, 0, -8), "antebraco_d": Vector3(-50, 0, 0), "braco_e": Vector3(-40, 0, 20), "perna_e": Vector3(-16, 0, 8), "perna_d": Vector3(12, 0, -8)}],
			[0.5, {"quadril_pos": Vector3(0, -0.36, 0), "tronco": Vector3(60, -16, 0), "cabeca": Vector3(-24, 0, 0), "braco_d": Vector3(-42, 0, -2), "braco_e": Vector3(40, 0, 40),
				"perna_e": Vector3(-84, 0, 12), "canela_e": Vector3(92, 0, 0), "perna_d": Vector3(4, 0, -10), "canela_d": Vector3(86, 0, 0)}],
			[0.82, {"quadril_pos": Vector3(0, -0.36, 0), "tronco": Vector3(58, -16, 0), "cabeca": Vector3(-30, 0, 0), "braco_d": Vector3(-42, 0, -2), "braco_e": Vector3(40, 0, 40),
				"perna_e": Vector3(-84, 0, 12), "canela_e": Vector3(92, 0, 0), "perna_d": Vector3(4, 0, -10), "canela_d": Vector3(86, 0, 0)}],
			[1.3, {}]],
			"eventos": [[0.2, "cara:RAIVA"], [0.42, "vento"], [0.5, "soco"], [1.1, "cara:NORMAL"]]},
	},
	"corre": {
		"curta": {"quadros": [
			[0.0, {}],
			[0.16, {"tronco": Vector3(8, 0, 0), "cabeca": Vector3(28, -8, 0), "braco_d": Vector3(-34, 0, 6), "antebraco_d": Vector3(-88, -20, 0), "braco_e": Vector3(-30, 0, -4), "antebraco_e": Vector3(-76, 30, 0)}],
			[0.36, {"tronco": Vector3(8, 0, 0), "cabeca": Vector3(30, -8, 0), "braco_d": Vector3(-34, 0, 6), "antebraco_d": Vector3(-90, -20, 0), "braco_e": Vector3(-32, 0, -6), "antebraco_e": Vector3(-86, 34, 0)}],
			[0.54, {"tronco": Vector3(-4, 0, 0), "cabeca": Vector3(-14, 0, 0), "braco_d": Vector3(-30, 0, 4), "antebraco_d": Vector3(-80, -20, 0), "braco_e": Vector3(-20, 0, 6), "antebraco_e": Vector3(-60, 20, 0)}],
			[0.8, {}]],
			"eventos": [[0.0, "celular"], [0.2, "toque"], [0.44, "cara:MEDO"], [0.74, "cara:NORMAL"]]},
		"completa": {"quadros": [
			[0.0, {}],
			[0.2, {"cabeca": Vector3(26, -8, 0), "braco_d": Vector3(-34, 0, 6), "antebraco_d": Vector3(-88, -20, 0)}],
			[0.4, {"tronco": Vector3(2, 0, -6), "cabeca": Vector3(4, -14, 0), "braco_d": Vector3(20, 0, -14), "antebraco_d": Vector3(-34, 0, 0), "braco_e": Vector3(0, 0, 10)}],
			[0.62, {"quadril_pos": Vector3(0, -0.07, 0), "tronco": Vector3(18, 0, 0), "braco_e": Vector3(-34, 0, 2), "antebraco_e": Vector3(-124, 0, 0), "braco_d": Vector3(-34, 0, -2), "antebraco_d": Vector3(-124, 0, 0),
				"perna_e": Vector3(-16, 0, 4), "canela_e": Vector3(28, 0, 0), "perna_d": Vector3(-16, 0, -4), "canela_d": Vector3(28, 0, 0)}],
			[0.76, {"tronco": Vector3(-8, 0, 0), "cabeca": Vector3(-6, 0, 0), "braco_e": Vector3(-44, 0, 6), "antebraco_e": Vector3(-124, 0, 0), "braco_d": Vector3(-44, 0, -6), "antebraco_d": Vector3(-124, 0, 0)}, {"y": 0.09, "g": 0.0, "p": Vector3.ZERO, "s": EM_PE}],
			[0.96, {"tronco": Vector3(24, 0, 0), "braco_e": Vector3(-30, 0, 16), "braco_d": Vector3(20, 0, -16), "perna_e": Vector3(-40, 0, 0), "canela_e": Vector3(50, 0, 0), "perna_d": Vector3(4, 0, 0)},
				{"y": 0.06, "g": -90.0, "p": Vector3(0, 0, 0.55), "s": [Vector3(0, 0, 0.08), Vector3(0, 0, 0)]}],
			[1.12, {"tronco": Vector3(30, 0, 0), "cabeca": Vector3(-18, 0, 0), "braco_e": Vector3(34, 0, 14), "antebraco_e": Vector3(-50, 0, 0), "braco_d": Vector3(-46, 0, -14), "antebraco_d": Vector3(-50, 0, 0),
				"perna_e": Vector3(-24, 0, 0), "canela_e": Vector3(30, 0, 0), "perna_d": Vector3(-44, 0, 0), "canela_d": Vector3(24, 0, 0)}, {"y": 0.05, "p": Vector3(-0.25, 0, 0.6)}],
			[1.32, {"tronco": Vector3(34, 0, 0), "cabeca": Vector3(-22, 0, 0), "braco_e": Vector3(-46, 0, 14), "antebraco_e": Vector3(-50, 0, 0), "braco_d": Vector3(34, 0, -14), "antebraco_d": Vector3(-50, 0, 0),
				"perna_e": Vector3(-30, 0, 0), "canela_e": Vector3(44, 0, 0), "perna_d": Vector3(38, 0, 0), "canela_d": Vector3(14, 0, 0)}, {"p": Vector3(-0.6, 0, 0.6)}],
			[1.5, {"tronco": Vector3(32, 0, 0), "cabeca": Vector3(-22, 0, 0), "braco_e": Vector3(30, 0, 14), "antebraco_e": Vector3(-50, 0, 0), "braco_d": Vector3(-46, 0, -14), "antebraco_d": Vector3(-50, 0, 0),
				"perna_e": Vector3(-26, 0, 0), "canela_e": Vector3(34, 0, 0), "perna_d": Vector3(-44, 0, 0), "canela_d": Vector3(30, 0, 0)}, {"p": Vector3(-1.25, 0, 0.6)}],
			[1.7, {"tronco": Vector3(36, 0, 0), "cabeca": Vector3(-24, 0, 0), "braco_e": Vector3(-46, 0, 14), "antebraco_e": Vector3(-50, 0, 0), "braco_d": Vector3(34, 0, -14), "antebraco_d": Vector3(-50, 0, 0),
				"perna_e": Vector3(-32, 0, 0), "canela_e": Vector3(46, 0, 0), "perna_d": Vector3(38, 0, 0), "canela_d": Vector3(14, 0, 0)}, {"p": Vector3(-2.2, 0, 0.6)}],
			[2.1, {"tronco": Vector3(26, 0, 0), "cabeca": Vector3(-16, 0, 0), "braco_e": Vector3(10, 0, 30), "braco_d": Vector3(10, 0, -30),
				"perna_e": Vector3(-30, 0, 0), "canela_e": Vector3(44, 0, 0), "perna_d": Vector3(-20, 0, 0), "canela_d": Vector3(44, 0, 0)}, {"p": Vector3(-5.0, 0, 0.6)}]],
			"eventos": [[0.0, "celular"], [0.05, "toque"], [0.4, "sem_celular"], [0.42, "cara:CONCENTRADO"], [0.72, "tranco"], [0.94, "shape"], [1.2, "remada"], [1.6, "remada"]]},
		"exclusivo": {"quadros": [
			[0.0, {}],
			[0.24, EM_CIMA, {"s": MONTADO, "y": 0.1, "g": 0.0}],
			[0.4, {"quadril": Vector3(0, 78, 0), "quadril_pos": Vector3(0, -0.26, 0), "tronco": Vector3(28, -60, 0), "braco_e": Vector3(-30, 0, 40), "braco_d": Vector3(30, 0, -40),
				"perna_e": Vector3(-60, 0, 14), "canela_e": Vector3(92, 0, 0), "perna_d": Vector3(-56, 0, -14), "canela_d": Vector3(92, 0, 0)}, {"g": 30.0}],
			[0.72, {"quadril": Vector3(0, 78, 0), "quadril_pos": Vector3(0, -0.1, 0), "tronco": Vector3(34, 20, 0), "braco_e": Vector3(-20, 0, 60), "braco_d": Vector3(-20, 0, -30), "antebraco_d": Vector3(-20, 0, 0),
				"perna_e": Vector3(-76, 0, 14), "canela_e": Vector3(100, 0, 0), "perna_d": Vector3(-72, 0, -14), "canela_d": Vector3(100, 0, 0)}, {"g": -300.0, "p": Vector3(0, 0.75, 0)}],
			[1.02, EM_CIMA, {"g": -540.0, "p": Vector3.ZERO}],
			[1.24, EM_CIMA],
			[1.6, {}, {"y": 0.0, "g": -720.0, "s": EM_PE}]],
			"eventos": [[0.0, "sem_celular"], [0.05, "cara:CONCENTRADO"], [0.42, "ollie"], [0.5, "vento"], [1.02, "shape"], [1.1, "cara:FELIZ"], [1.5, "cara:NORMAL"]]},
	},
	"marrom": {
		"curta": {"quadros": [
			[0.0, {}],
			[0.2, {"tronco": Vector3(-14, 0, 0), "cabeca": Vector3(-26, 0, 0), "braco_e": Vector3(-20, 0, 14), "antebraco_e": Vector3(-80, 0, 0), "braco_d": Vector3(-20, 0, -14), "antebraco_d": Vector3(-80, 0, 0)}],
			[0.36, {"quadril_pos": Vector3(0, -0.06, 0), "tronco": Vector3(34, 0, 0), "cabeca": Vector3(44, 0, 0), "braco_e": Vector3(-10, 0, 14), "antebraco_e": Vector3(-90, 0, 0), "braco_d": Vector3(-10, 0, -14), "antebraco_d": Vector3(-90, 0, 0),
				"perna_e": Vector3(-14, 0, 6), "canela_e": Vector3(22, 0, 0), "perna_d": Vector3(-14, 0, -6), "canela_d": Vector3(22, 0, 0)}],
			[0.56, {"tronco": Vector3(-6, 0, 0), "cabeca": Vector3(-16, 0, 0), "braco_e": Vector3(-10, 0, 10), "antebraco_e": Vector3(-50, 0, 0), "braco_d": Vector3(-10, 0, -10), "antebraco_d": Vector3(-50, 0, 0)}],
			[0.8, {}]],
			"eventos": [[0.0, "cara:GRITO"], [0.3, "acorde"], [0.7, "cara:NORMAL"]]},
		"completa": {"quadros": [
			[0.0, {}],
			[0.16, {"tronco": Vector3(30, 0, 0), "cabeca": Vector3(40, 0, 0), "braco_e": Vector3(-20, 0, 24), "antebraco_e": Vector3(-60, 0, 0), "braco_d": Vector3(-20, 0, -24), "antebraco_d": Vector3(-60, 0, 0), "perna_e": Vector3(-12, 0, 14), "perna_d": Vector3(-12, 0, -14)}],
			[0.28, {"tronco": Vector3(8, 0, -26), "cabeca": Vector3(6, 0, -44), "braco_e": Vector3(-20, 0, 24), "antebraco_e": Vector3(-60, 0, 0), "braco_d": Vector3(-20, 0, -24), "antebraco_d": Vector3(-60, 0, 0), "perna_e": Vector3(-12, 0, 14), "perna_d": Vector3(-12, 0, -14)}],
			[0.4, {"tronco": Vector3(-16, 0, 0), "cabeca": Vector3(-34, 0, 0), "braco_e": Vector3(-20, 0, 24), "antebraco_e": Vector3(-60, 0, 0), "braco_d": Vector3(-20, 0, -24), "antebraco_d": Vector3(-60, 0, 0), "perna_e": Vector3(-12, 0, 14), "perna_d": Vector3(-12, 0, -14)}],
			[0.52, {"tronco": Vector3(8, 0, 26), "cabeca": Vector3(6, 0, 44), "braco_e": Vector3(-20, 0, 24), "antebraco_e": Vector3(-60, 0, 0), "braco_d": Vector3(-20, 0, -24), "antebraco_d": Vector3(-60, 0, 0), "perna_e": Vector3(-12, 0, 14), "perna_d": Vector3(-12, 0, -14)}],
			[0.64, {"tronco": Vector3(34, 0, 0), "cabeca": Vector3(42, 0, 0), "braco_e": Vector3(-20, 0, 24), "antebraco_e": Vector3(-60, 0, 0), "braco_d": Vector3(-20, 0, -24), "antebraco_d": Vector3(-60, 0, 0), "perna_e": Vector3(-12, 0, 14), "perna_d": Vector3(-12, 0, -14)}],
			[0.84, {"quadril_pos": Vector3(0, -0.1, 0), "tronco": Vector3(14, -20, 0), "cabeca": Vector3(0, 10, 0), "braco_e": Vector3(-50, 0, 10), "antebraco_e": Vector3(-90, 0, 0), "braco_d": Vector3(-30, 0, -14), "antebraco_d": Vector3(-90, 0, 0),
				"perna_e": Vector3(-18, 0, 6), "canela_e": Vector3(34, 0, 0), "perna_d": Vector3(36, 0, -4), "canela_d": Vector3(80, 0, 0)}],
			[0.98, {"tronco": Vector3(-24, 14, 0), "cabeca": Vector3(14, 0, 0), "braco_e": Vector3(30, 0, 44), "antebraco_e": Vector3(-40, 0, 0), "braco_d": Vector3(20, 0, -44), "antebraco_d": Vector3(-40, 0, 0),
				"perna_e": Vector3(6, 0, 4), "perna_d": Vector3(-104, 0, 0), "canela_d": Vector3(8, 0, 0)}, {"p": Vector3(0, 0, 0.12)}],
			[1.12, {"tronco": Vector3(-20, 14, 0), "cabeca": Vector3(12, 0, 0), "braco_e": Vector3(30, 0, 44), "antebraco_e": Vector3(-40, 0, 0), "braco_d": Vector3(20, 0, -44), "antebraco_d": Vector3(-40, 0, 0),
				"perna_e": Vector3(6, 0, 4), "perna_d": Vector3(-96, 0, 0), "canela_d": Vector3(14, 0, 0)}],
			[1.34, {"quadril": Vector3(0, 0, -4), "tronco": Vector3(-8, 0, 0), "cabeca": Vector3(-14, 0, -10), "braco_d": Vector3(-150, 0, -26), "antebraco_d": Vector3(-28, 0, 0), "braco_e": Vector3(10, 0, 34), "antebraco_e": Vector3(-86, -40, 0), "perna_e": Vector3(0, 0, 8), "perna_d": Vector3(0, 0, -8)}],
			[1.68, {"quadril": Vector3(0, 0, -4), "tronco": Vector3(-10, 0, 0), "cabeca": Vector3(-20, 14, -10), "braco_d": Vector3(-154, 0, -26), "antebraco_d": Vector3(-22, 0, 0), "braco_e": Vector3(10, 0, 34), "antebraco_e": Vector3(-86, -40, 0), "perna_e": Vector3(0, 0, 8), "perna_d": Vector3(0, 0, -8)}],
			[1.8, {"tronco": Vector3(16, 0, 0), "cabeca": Vector3(22, 14, 0), "braco_d": Vector3(-130, 0, -30), "antebraco_d": Vector3(-40, 0, 0), "braco_e": Vector3(20, 0, 30), "antebraco_e": Vector3(-70, -30, 0), "perna_e": Vector3(0, 0, 8), "perna_d": Vector3(0, 0, -8)}],
			[2.2, {"tronco": Vector3(-4, 0, 0), "cabeca": Vector3(-10, 0, 8), "braco_d": Vector3(10, 0, -30), "antebraco_d": Vector3(-86, 40, 0), "braco_e": Vector3(10, 0, 30), "antebraco_e": Vector3(-86, -40, 0), "perna_e": Vector3(0, 0, 8), "perna_d": Vector3(0, 0, -8)}]],
			"eventos": [[0.0, "cara:GRITO"], [0.1, "acorde"], [0.9, "vento"], [0.98, "chute"], [1.24, "cara:PROVOCANDO"], [1.26, "chifrinho"], [1.79, "cuspe"], [1.95, "sem_chifrinho"], [1.98, "cara:RAIVA"]]},
		"exclusivo": {"quadros": [
			[0.0, {}],
			[0.26, {"quadril_pos": Vector3(0, -0.24, 0), "tronco": Vector3(26, 0, 0), "braco_e": Vector3(30, 0, 20), "antebraco_e": Vector3(-70, 0, 0), "braco_d": Vector3(30, 0, -20), "antebraco_d": Vector3(-70, 0, 0),
				"perna_e": Vector3(-50, 0, 8), "canela_e": Vector3(80, 0, 0), "perna_d": Vector3(-50, 0, -8), "canela_d": Vector3(80, 0, 0)}],
			[0.54, {"tronco": Vector3(-20, 0, 0), "cabeca": Vector3(-20, 0, 0), "braco_e": Vector3(-150, 0, 30), "antebraco_e": Vector3(-30, 0, 0), "braco_d": Vector3(-150, 0, -30), "antebraco_d": Vector3(-30, 0, 0),
				"perna_e": Vector3(-40, 0, 10), "canela_e": Vector3(100, 0, 0), "perna_d": Vector3(-20, 0, -10), "canela_d": Vector3(100, 0, 0)}, {"y": 0.7, "p": Vector3(0, 0, 0.25)}],
			[0.74, {"quadril_pos": Vector3(0, -0.36, 0), "tronco": Vector3(50, 0, 0), "cabeca": Vector3(10, 0, 0), "braco_e": Vector3(20, 0, 60), "braco_d": Vector3(20, 0, -60),
				"perna_e": Vector3(-76, 0, 18), "canela_e": Vector3(104, 0, 0), "perna_d": Vector3(-76, 0, -18), "canela_d": Vector3(104, 0, 0)}, {"y": 0.0, "p": Vector3(0, 0, 0.45)}],
			[1.0, {"quadril_pos": Vector3(0, -0.3, 0), "tronco": Vector3(44, 0, 0), "cabeca": Vector3(-20, 0, 0), "braco_e": Vector3(20, 0, 50), "braco_d": Vector3(20, 0, -50),
				"perna_e": Vector3(-70, 0, 18), "canela_e": Vector3(98, 0, 0), "perna_d": Vector3(-70, 0, -18), "canela_d": Vector3(98, 0, 0)}],
			[1.4, {}, {"p": Vector3.ZERO}]],
			"eventos": [[0.1, "cara:RAIVA"], [0.3, "vento"], [0.74, "soco"], [1.2, "cara:NORMAL"]]},
	},
	"fominha": {
		"curta": {"quadros": [
			[0.0, {}],
			[0.14, {"quadril_pos": Vector3(0, -0.07, 0), "tronco": Vector3(16, 0, 8), "cabeca": Vector3(18, 0, 10), "braco_e": Vector3(-30, 0, 20), "antebraco_e": Vector3(-90, 0, 0), "braco_d": Vector3(-30, 0, -20), "antebraco_d": Vector3(-90, 0, 0),
				"perna_e": Vector3(-16, 0, 8), "canela_e": Vector3(30, 0, 0), "perna_d": Vector3(-16, 0, -8), "canela_d": Vector3(30, 0, 0)}],
			[0.28, {"tronco": Vector3(-6, 0, -8), "cabeca": Vector3(-12, 0, -8), "braco_e": Vector3(-40, 0, 30), "antebraco_e": Vector3(-70, 0, 0), "braco_d": Vector3(-40, 0, -30), "antebraco_d": Vector3(-70, 0, 0)}, {"y": 0.08}],
			[0.42, {"quadril_pos": Vector3(0, -0.07, 0), "tronco": Vector3(16, 0, -8), "cabeca": Vector3(18, 0, -10), "braco_e": Vector3(-30, 0, 20), "antebraco_e": Vector3(-90, 0, 0), "braco_d": Vector3(-30, 0, -20), "antebraco_d": Vector3(-90, 0, 0),
				"perna_e": Vector3(-16, 0, 8), "canela_e": Vector3(30, 0, 0), "perna_d": Vector3(-16, 0, -8), "canela_d": Vector3(30, 0, 0)}, {"y": 0.0}],
			[0.58, {"tronco": Vector3(-4, 0, 6), "cabeca": Vector3(-10, 0, 8), "braco_e": Vector3(-40, 0, 30), "antebraco_e": Vector3(-70, 0, 0), "braco_d": Vector3(-40, 0, -30), "antebraco_d": Vector3(-70, 0, 0)}, {"y": 0.05}],
			[0.8, {}, {"y": 0.0}]],
			"eventos": [[0.0, "cara:PROVOCANDO"], [0.14, "estalo"], [0.42, "estalo"]]},
		"completa": {"quadros": [
			[0.0, {}],
			# "Já vou": diz que não com a cabeça e bate o pé, um de cada vez.
			[0.16, {"cabeca": Vector3(4, 40, 0), "braco_e": Vector3(20, 0, 12), "antebraco_e": Vector3(-20, 0, 0), "braco_d": Vector3(20, 0, -12), "antebraco_d": Vector3(-20, 0, 0), "perna_d": Vector3(-60, 0, -6), "canela_d": Vector3(80, 0, 0)}],
			[0.28, {"tronco": Vector3(10, 0, 0), "cabeca": Vector3(4, -40, 0), "braco_e": Vector3(24, 0, 12), "antebraco_e": Vector3(-20, 0, 0), "braco_d": Vector3(24, 0, -12), "antebraco_d": Vector3(-20, 0, 0)}],
			[0.42, {"cabeca": Vector3(4, 40, 0), "braco_e": Vector3(20, 0, 12), "antebraco_e": Vector3(-20, 0, 0), "braco_d": Vector3(20, 0, -12), "antebraco_d": Vector3(-20, 0, 0), "perna_e": Vector3(-60, 0, 6), "canela_e": Vector3(80, 0, 0)}],
			[0.54, {"tronco": Vector3(10, 0, 0), "cabeca": Vector3(6, 0, 0), "braco_e": Vector3(24, 0, 12), "antebraco_e": Vector3(-20, 0, 0), "braco_d": Vector3(24, 0, -12), "antebraco_d": Vector3(-20, 0, 0)}, {"s": EM_PE}],
			# Um dedo para cima: só mais uma.
			[0.76, {"tronco": Vector3(-6, 0, 0), "cabeca": Vector3(-10, 0, 10), "braco_d": Vector3(-150, 0, -10), "antebraco_d": Vector3(-20, 0, 0), "braco_e": Vector3(10, 0, 30), "antebraco_e": Vector3(-86, -40, 0)}],
			[1.1, {"tronco": Vector3(-6, 0, 0), "cabeca": Vector3(-10, 0, -10), "braco_d": Vector3(-156, 0, -10), "antebraco_d": Vector3(-10, 0, 0), "braco_e": Vector3(10, 0, 30), "antebraco_e": Vector3(-86, -40, 0)}, {"s": EM_PE, "y": 0.0, "g": 0.0}],
			[1.28, {"quadril_pos": Vector3(0, -0.14, 0), "tronco": Vector3(26, 0, 0), "braco_e": Vector3(30, 0, 14), "braco_d": Vector3(30, 0, -14), "perna_e": Vector3(-34, 0, 6), "canela_e": Vector3(60, 0, 0), "perna_d": Vector3(-34, 0, -6), "canela_d": Vector3(60, 0, 0)}, {"s": MONTADO}],
			[1.5, {"braco_e": Vector3(0, 0, 168), "braco_d": Vector3(0, 0, -168), "cabeca": Vector3(-12, 0, 0), "perna_e": Vector3(-50, 0, 8), "canela_e": Vector3(80, 0, 0)}, {"y": 0.4, "g": 220.0}],
			[1.7, EM_CIMA, {"y": 0.1, "g": 360.0}],
			[2.1, EM_CIMA, {"y": 0.1, "g": 360.0}]],
			"eventos": [[0.0, "cara:RAIVA"], [0.28, "shape"], [0.54, "shape"], [0.6, "cara:PROVOCANDO"], [1.2, "shape"], [1.32, "ollie"], [1.38, "giro"], [1.7, "shape"], [1.72, "cara:FELIZ"]]},
		"exclusivo": {"quadros": [
			[0.0, {}],
			[0.22, EM_CIMA, {"s": MONTADO, "y": 0.1, "g": 0.0}],
			[0.36, {"quadril": Vector3(0, 78, 0), "quadril_pos": Vector3(0, -0.24, 0), "tronco": Vector3(26, -60, 0), "braco_e": Vector3(20, 0, 60), "braco_d": Vector3(-20, 0, -60),
				"perna_e": Vector3(-60, 0, 14), "canela_e": Vector3(92, 0, 0), "perna_d": Vector3(-56, 0, -14), "canela_d": Vector3(92, 0, 0)}, {"g": 30.0}],
			[0.66, {"quadril": Vector3(0, 78, 0), "tronco": Vector3(-4, 0, 0), "cabeca": Vector3(-14, 0, 0), "braco_e": Vector3(0, 0, 170), "braco_d": Vector3(0, 0, -170), "antebraco_e": Vector3.ZERO, "antebraco_d": Vector3.ZERO,
				"perna_e": Vector3(-76, 0, 6), "canela_e": Vector3(110, 0, 0), "perna_d": Vector3(-8, 0, -4), "canela_d": Vector3(14, 0, 0)}, {"g": -330.0, "p": Vector3(0, 0.7, 0)}],
			[0.96, EM_CIMA, {"g": -540.0, "p": Vector3.ZERO}],
			[1.2, EM_CIMA],
			[1.55, {}, {"y": 0.0, "g": -720.0, "s": EM_PE}]],
			"eventos": [[0.0, "cara:CONCENTRADO"], [0.38, "ollie"], [0.44, "giro"], [0.96, "shape"], [1.0, "cara:FELIZ"], [1.5, "cara:NORMAL"]]},
	},
}

## Bloqueado: a silhueta só balança a cabeça.
const NEGAR := {"quadros": [
	[0.0, {}],
	[0.14, {"cabeca": Vector3(6, 34, 0)}],
	[0.32, {"cabeca": Vector3(6, -34, 0)}],
	[0.5, {"cabeca": Vector3(6, 30, 0)}],
	[0.66, {"cabeca": Vector3(6, -20, 0)}],
	[0.8, {}]], "eventos": []}


## Escala do corpo-padrão com que as poses de cada um foram escritas.
const ESCALA_DO_ENSAIO := {"rata": 0.95, "tijolo": 1.1, "marrom": 0.97, "fominha": 0.8}


## Até onde as mãos levantadas chegam, em relação ao corpo do ensaio (as posições do shape são multiplicadas por isto).
static func alcance(id: String, rig: ModeloHumanoide) -> float:
	if rig.proporcoes == null:
		return 1.0
	var agora := rig.posicao_real("upperarm_l").y + rig.posicao_real("upperarm_l").distance_to(rig.posicao_real("hand_l"))
	var antes := rig.posicao_repouso("upperarm_l").y + rig.posicao_repouso("upperarm_l").distance_to(rig.posicao_repouso("hand_l"))
	return agora * rig.scale.y / (antes * float(ESCALA_DO_ENSAIO.get(id, 1.0)))


static func de(id: String, qual: String) -> Dictionary:
	return NEGAR if qual == "negar" else (TODAS.get(id, {}) as Dictionary).get(qual, {})


static func duracao(id: String, qual: String) -> float:
	var a := de(id, qual)
	return float((a["quadros"] as Array)[-1][0]) if not a.is_empty() else 0.0
