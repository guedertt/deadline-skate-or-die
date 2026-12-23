class_name CenarioRua
extends CenarioDeCutscene
## Rua que vem correndo: casas, postes, carros parados e o cartaz da Glub. `estilo`:
## "bairro" (fim de tarde, ruas do Bode) ou "avenida" (noite, prédios, luzes de poste).

var estilo := "bairro"


static func do_tipo(novo: String) -> CenarioRua:
	var r := CenarioRua.new()
	r.estilo = novo
	return r


func construir() -> void:
	repetir(11, 24.0, _trecho, 5.0)


func _trecho(m: MalhaLowPoly, i: int, no: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + i * 31 + hash(estilo) % 97
	var avenida := estilo == "avenida"
	var meia := 8.0 if avenida else 5.0
	m.material = ConstrutorDeCenario.MAT_ASFALTO
	for k in 4:
		m.quad(Vector3(-meia, 0, k * 6.0), Vector3(meia, 0, k * 6.0), Vector3(meia, 0, k * 6.0 + 6.0), Vector3(-meia, 0, k * 6.0 + 6.0),
			Color(0.3, 0.29, 0.31).darkened(0.05 * (k % 2)), Vector3.UP)
	m.material = -1
	for k in 4:
		for x: float in ([-2.7, 2.7] if avenida else [0.0]):
			m.quad(Vector3(x - 0.09, 0.012, k * 6.0 + 1.0), Vector3(x + 0.09, 0.012, k * 6.0 + 1.0), Vector3(x + 0.09, 0.012, k * 6.0 + 4.0), Vector3(x - 0.09, 0.012, k * 6.0 + 4.0),
				Color(0.86, 0.82, 0.66), Vector3.UP)
	for lado: float in [-1.0, 1.0]:
		m.material = ConstrutorDeCenario.MAT_CALCADA
		m.caixa(Vector3(lado * (meia + 1.6), 0.08, 12.0), Vector3(3.2, 0.16, 23.99), Color(0.62, 0.6, 0.57))
		m.material = -1
		m.caixa(Vector3(lado * (meia + 0.06), 0.09, 12.0), Vector3(0.14, 0.2, 24.0), Color(0.78, 0.76, 0.7))
		var z := 0.0
		while z < 23.9:
			var largura := [6.0, 8.0, 10.0][rng.randi() % 3] as float
			largura = minf(largura, 24.0 - z)
			if 24.0 - z - largura < 4.0:
				largura = 24.0 - z
			_casa(m, no, rng, lado, meia + 3.2, z, largura, avenida)
			z += largura
		_poste(m, no, lado * (meia + 0.6), 4.0 + 12.0 * float(lado > 0.0), lado, avenida)
		if rng.randf() < 0.75:
			_carro(m, Vector3(lado * (meia - 1.1), 0, rng.randf_range(5.0, 19.0)), rng, lado)
		var lixo := Vector3(lado * (meia + 1.0), 0.16, rng.randf_range(2.0, 22.0))
		m.cilindro(lixo, 0.26, 0.75, 7, Color(0.28, 0.42, 0.34), Vector3.ZERO, 0.3)
		m.caixa(lixo + Vector3(0.5, 0.16, 0.3), Vector3(0.5, 0.32, 0.45), Color(0.12, 0.12, 0.14), Vector3(0, 30, 8))


func _casa(m: MalhaLowPoly, no: Node3D, rng: RandomNumberGenerator, lado: float, x0: float, z: float, largura: float, avenida: bool) -> void:
	var cores := [Color(0.86, 0.6, 0.42), Color(0.55, 0.68, 0.62), Color(0.82, 0.74, 0.52), Color(0.72, 0.46, 0.44), Color(0.52, 0.56, 0.7), Color(0.8, 0.5, 0.56)]
	var cor: Color = cores[rng.randi() % cores.size()]
	var andares := rng.randi_range(4, 8) if avenida else rng.randi_range(1, 3)
	var altura := andares * 3.1 + 0.5
	var fundo := 7.0
	m.material = [ConstrutorDeCenario.MAT_REBOCO, ConstrutorDeCenario.MAT_TIJOLO][rng.randi() % 2]
	m.caixa(Vector3(lado * (x0 + fundo * 0.5), altura * 0.5, z + largura * 0.5), Vector3(fundo, altura, largura - 0.1), cor, Vector3.ZERO, Color(0.45, 0.42, 0.4))
	m.material = -1
	m.caixa(Vector3(lado * (x0 + 0.05), altura + 0.1, z + largura * 0.5), Vector3(0.4, 0.3, largura), cor.darkened(0.3))
	var x := lado * (x0 - 0.03)
	var janelas := maxi(int(largura / 2.6), 1)
	for a in andares:
		for j in janelas:
			var jz := z + (j + 0.5) * largura / janelas
			var y := a * 3.1 + 1.75
			if a == 0 and j == 0:
				m.caixa(Vector3(x, 1.15, jz), Vector3(0.1, 2.2, 1.1), cor.darkened(0.55))
				continue
			var acesa := rng.randf() < (0.35 if avenida else 0.12)
			m.caixa(Vector3(x, y, jz), Vector3(0.08, 1.3, 1.25), Color(0.92, 0.9, 0.84))
			m.caixa(Vector3(x - lado * 0.03, y, jz), Vector3(0.06, 1.1, 1.05), Color(1.0, 0.82, 0.42) if acesa else Color(0.16, 0.2, 0.26))
			m.caixa(Vector3(x - lado * 0.06, y - 0.72, jz), Vector3(0.24, 0.08, 1.4), cor.darkened(0.25))
	# Loja com toldo listrado ou o cartaz da Glub na parede.
	if rng.randf() < 0.45:
		for k in int(largura / 0.8):
			m.caixa(Vector3(x - lado * 0.6, 2.75, z + 0.4 + k * 0.8), Vector3(1.3, 0.08, 0.8), Color(0.9, 0.88, 0.8) if k % 2 == 0 else cor.darkened(0.25), Vector3(0, 0, lado * 16))
	elif largura >= 8.0:
		var letreiro := func(p: Vector3, giro: float, texto: String, tamanho: int, tinta: Color) -> void:
			rotulo(texto, tamanho, tinta, p, giro, no)
		CartazDaGlub.na_malha(m, letreiro, Vector3(x - lado * 0.12, 0.35, z + largura * 0.62), -90.0 * lado, 1.15, 0)


func _poste(m: MalhaLowPoly, no: Node3D, x: float, z: float, lado: float, avenida: bool) -> void:
	var ferro := Color(0.24, 0.25, 0.28)
	m.cilindro(Vector3(x, 0, z), 0.09, 6.4, 6, ferro)
	m.viga(Vector3(x, 6.3, z), Vector3(x - lado * 1.6, 6.5, z), Vector2(0.07, 0.07), ferro)
	m.viga(Vector3(x, 5.6, z - 12.0), Vector3(x, 5.6, z + 12.0), Vector2(0.025, 0.025), Color(0.08, 0.08, 0.09))
	var lampada := MalhaLowPoly.new()
	lampada.caixa(Vector3(x - lado * 1.6, 6.4, z), Vector3(0.6, 0.1, 0.26), Color.WHITE)
	brilho(lampada, Color(1.0, 0.8, 0.45), 2.4 if avenida else 0.8, no)
	if avenida:
		luz(Vector3(x - lado * 1.8, 5.6, z), Color(1.0, 0.76, 0.42), 11.0, 2.2, no)


func _carro(m: MalhaLowPoly, p: Vector3, rng: RandomNumberGenerator, lado: float) -> void:
	var cor: Color = [Color(0.75, 0.2, 0.18), Color(0.22, 0.4, 0.62), Color(0.85, 0.8, 0.7), Color(0.3, 0.45, 0.32), Color(0.9, 0.65, 0.2)][rng.randi() % 5]
	m.caixa(p + Vector3(0, 0.62, 0), Vector3(1.7, 0.55, 3.9), cor)
	m.caixa(p + Vector3(0, 1.12, -0.2 * lado), Vector3(1.45, 0.5, 2.0), Color(0.12, 0.16, 0.2))
	m.caixa(p + Vector3(0, 1.4, -0.2 * lado), Vector3(1.42, 0.08, 1.8), cor.darkened(0.08))
	for z: float in [-1.25, 1.25]:
		for x: float in [-0.75, 0.75]:
			m.cilindro(p + Vector3(x - 0.12, 0.33, z), 0.33, 0.24, 8, Color(0.07, 0.07, 0.07), Vector3(0, 0, -90))
