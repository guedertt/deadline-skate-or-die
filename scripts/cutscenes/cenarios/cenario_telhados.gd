class_name CenarioTelhados
extends CenarioDeCutscene
## Telhados que vêm correndo, com um vão a cada prédio: o piso é y = 0 e a rua fica lá embaixo.

const PREDIO := 18.0
const VAO := 3.2


func construir() -> void:
	repetir(7, PREDIO + VAO, _trecho, 3.0)


## Segundos até o skatista chegar na beira do n-ésimo vão (contando do começo da cena, em velocidade constante).
static func beirada(n: int, v: float) -> float:
	return ((n + 1) * (PREDIO + VAO) - VAO) / v


func _trecho(m: MalhaLowPoly, i: int, no: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90 + i * 17
	var cor: Color = [Color(0.66, 0.44, 0.36), Color(0.55, 0.52, 0.5), Color(0.7, 0.6, 0.46), Color(0.46, 0.5, 0.56)][i % 4]
	m.material = ConstrutorDeCenario.MAT_TIJOLO
	m.caixa(Vector3(0, -6.0, PREDIO * 0.5), Vector3(13.0, 12.0, PREDIO), cor, Vector3.ZERO, Color(0.52, 0.49, 0.47))
	m.material = ConstrutorDeCenario.MAT_CONCRETO
	m.quad(Vector3(-6.5, 0.012, 0), Vector3(6.5, 0.012, 0), Vector3(6.5, 0.012, PREDIO), Vector3(-6.5, 0.012, PREDIO), Color(0.56, 0.53, 0.5).darkened(0.05 * (i % 3)), Vector3.UP)
	m.material = -1
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 6.35, 0.25, PREDIO * 0.5), Vector3(0.3, 0.5, PREDIO), cor.darkened(0.2))
	for z: float in [0.126, PREDIO - 0.126]:
		m.caixa(Vector3(0, 0.03, z), Vector3(12.98, 0.06, 0.24), Color(0.85, 0.8, 0.3) if i % 2 == 0 else cor.darkened(0.25))
	# Caixa-d'água, antena, varal e chaminé: sempre fora do caminho.
	var lado_a := -1.0 if i % 2 == 0 else 1.0
	for dx: float in [-0.7, 0.7]:
		for dz: float in [-0.7, 0.7]:
			m.caixa(Vector3(lado_a * 4.3 + dx, 0.6, 6.0 + dz), Vector3(0.14, 1.2, 0.14), Color(0.3, 0.24, 0.2))
	m.cilindro(Vector3(lado_a * 4.3, 1.2, 6.0), 1.1, 1.7, 9, Color(0.36, 0.5, 0.62))
	m.cilindro(Vector3(lado_a * 4.3, 2.9, 6.0), 1.2, 0.5, 9, Color(0.3, 0.42, 0.52), Vector3.ZERO, 0.1)
	m.cilindro(Vector3(-lado_a * 5.0, 0, 11.0), 0.05, 3.6, 5, Color(0.3, 0.3, 0.32))
	for k in 4:
		m.viga(Vector3(-lado_a * 5.0 - 0.7 + k * 0.1, 2.4 + k * 0.32, 11.0), Vector3(-lado_a * 5.0 + 0.7 - k * 0.1, 2.4 + k * 0.32, 11.0), Vector2(0.03, 0.03), Color(0.4, 0.4, 0.42))
	m.caixa(Vector3(-lado_a * 4.6, 0.8, 4.0), Vector3(1.0, 1.6, 1.0), cor.darkened(0.15))
	for z: float in [13.0, 16.0]:
		m.cilindro(Vector3(lado_a * 4.4, 0, z), 0.05, 2.0, 5, Color(0.35, 0.35, 0.36))
	m.viga(Vector3(lado_a * 4.4, 1.95, 13.0), Vector3(lado_a * 4.4, 1.95, 16.0), Vector2(0.02, 0.02), Color(0.9, 0.9, 0.85))
	for k in 4:
		m.caixa(Vector3(lado_a * 4.4, 1.55, 13.4 + k * 0.7), Vector3(0.03, 0.8, 0.5), [Color(0.85, 0.3, 0.25), Color(0.95, 0.9, 0.8), Color(0.3, 0.5, 0.75), Color(0.9, 0.7, 0.25)][k])
	# Prédios vizinhos, mais altos e mais longe.
	for lado: float in [-1.0, 1.0]:
		var h := rng.randf_range(-3.0, 6.0)
		m.material = ConstrutorDeCenario.MAT_REBOCO
		m.caixa(Vector3(lado * rng.randf_range(16.0, 22.0), h - 10.0, 10.0), Vector3(12.0, 20.0, 16.0), cor.lightened(0.1).lerp(Color(0.7, 0.5, 0.5), 0.4))
		m.material = -1
	m.quad(Vector3(-40, -12.0, 0), Vector3(40, -12.0, 0), Vector3(40, -12.0, PREDIO + VAO), Vector3(-40, -12.0, PREDIO + VAO), Color(0.24, 0.22, 0.25), Vector3.UP)
	if i % 3 == 1:
		var placa := MalhaLowPoly.new()
		placa.caixa(Vector3(-lado_a * 9.0, 3.2, 9.0), Vector3(0.3, 4.4, 6.6), Color(0.3, 0.62, 0.26))
		no.add_child(placa.instancia(Materiais.cenario()))
		m.cilindro(Vector3(-lado_a * 9.1, -8.0, 7.0), 0.15, 9.5, 6, Color(0.25, 0.25, 0.27))
		m.cilindro(Vector3(-lado_a * 9.1, -8.0, 11.0), 0.15, 9.5, 6, Color(0.25, 0.25, 0.27))
		rotulo("BEBA\nGLUB", 170, Color(0.97, 0.96, 0.85), Vector3(-lado_a * 8.83, 3.2, 9.0), 90.0 * lado_a, no)
