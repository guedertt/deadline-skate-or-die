class_name CenarioPassarela
extends CenarioDeCutscene
## A fuga da usina: passarela de ferro que vem correndo e despenca atrás de quem passa. Em volta, a usina
## pegando fogo e o mar de gosma lá embaixo.

const VAO_DE_TRAS := -5.0


func construir() -> void:
	repetir(16, 6.0, _trecho)
	var m := MalhaLowPoly.new()
	# Reator rachado e chaminés no fundo: não andam (estão longe).
	# Um de cada lado, para a usina aparecer olhando para a frente e para trás.
	for fundo: float in [90.0, -78.0]:
		var lado := signf(fundo)
		m.cilindro(Vector3(-46 * lado, -24, fundo), 20, 26, 14, Color(0.5, 0.52, 0.48))
		m.esfera(Vector3(-46 * lado, 2, fundo), Vector3(20, 16, 20), Color(0.56, 0.58, 0.52), 14, 7)
		for x: float in [40.0, 58.0]:
			for k in 6:
				m.cilindro(Vector3(x * lado, -24 + k * 9.0, fundo + 6 * lado), 4.0 - k * 0.25, 9.0, 10, Color(0.82, 0.24, 0.18) if k % 2 == 0 else Color(0.88, 0.86, 0.8), Vector3.ZERO, 3.75 - k * 0.25)
		# Galpões baixos em volta.
		for i in 7:
			m.caixa(Vector3(-84 + i * 28.0, -10.0 + (i % 3) * 3.0, fundo + (18.0 + i % 2 * 8.0) * lado), Vector3(20, 16 + (i % 3) * 7.0, 12), Color(0.34, 0.36, 0.4).darkened(0.08 * (i % 3)))
	add_child(m.instancia(Materiais.cenario()))
	var gosma := MalhaLowPoly.new()
	gosma.quad(Vector3(-140, -14, -80), Vector3(140, -14, -80), Vector3(140, -14, 160), Vector3(-140, -14, 160), Color.WHITE, Vector3.UP)
	brilho(gosma, Color(0.22, 0.6, 0.12), 0.8)
	var fogo := MalhaLowPoly.new()
	for p: Vector3 in [Vector3(-38, 12, 74), Vector3(-50, 16, 74), Vector3(-30, 2, 72), Vector3(38, 13, -62), Vector3(50, 17, -62), Vector3(28, 3, -58), Vector3(-30, 1, -76), Vector3(2, -2, -90)]:
		fogo.esfera(p, Vector3(4, 6, 3), Color.WHITE, 7, 5)
	brilho(fogo, Color(1.0, 0.5, 0.12), 2.2)


func atualizar(delta: float) -> void:
	super(delta)
	# O trecho que ficou para trás solta os parafusos e cai.
	for i in _trechos.size():
		var no := _trechos[i]
		var passou := maxf(VAO_DE_TRAS - no.position.z, 0.0)
		if passou > 0.0:
			var t := passou / 7.0
			no.position.y = -9.0 * t * t
			no.rotation = Vector3(-0.35 * t, 0, (0.5 if i % 2 == 0 else -0.5) * t)
		else:
			no.position.y = 0.0
			no.rotation = Vector3.ZERO


func _trecho(m: MalhaLowPoly, i: int, no: Node3D) -> void:
	var ferro := Color(0.42, 0.44, 0.46)
	m.material = ConstrutorDeCenario.MAT_CHAPA
	m.caixa(Vector3(0, -0.1, 3.0), Vector3(5.4, 0.2, 5.92), ferro.darkened(0.06 * (i % 3)))
	m.material = -1
	for lado: float in [-1.0, 1.0]:
		m.viga(Vector3(lado * 2.7, 1.0, 0), Vector3(lado * 2.7, 1.0, 6.0), Vector2(0.08, 0.08), Color(0.95, 0.75, 0.12))
		for z: float in [0.5, 3.0, 5.5]:
			m.caixa(Vector3(lado * 2.7, 0.5, z), Vector3(0.07, 1.0, 0.07), Color(0.95, 0.75, 0.12).darkened(0.2))
		m.viga(Vector3(lado * 2.4, -0.2, 0.2), Vector3(lado * 2.4, -2.2, 3.0), Vector2(0.14, 0.14), ferro.darkened(0.3))
		m.viga(Vector3(lado * 2.4, -0.2, 5.8), Vector3(lado * 2.4, -2.2, 3.0), Vector2(0.14, 0.14), ferro.darkened(0.3))
	if i % 4 == 0:
		for lado: float in [-1.0, 1.0]:
			m.cilindro(Vector3(lado * 3.4, -14, 3.0), 0.5, 18.95, 7, ferro.darkened(0.2))
		m.viga(Vector3(-3.4, 4.8, 3.0), Vector3(3.4, 4.8, 3.0), Vector2(0.3, 0.4), ferro.darkened(0.15))
		var sinal := MalhaLowPoly.new()
		sinal.caixa(Vector3(0, 4.5, 2.8), Vector3(0.5, 0.24, 0.24), Color.WHITE)
		brilho(sinal, Color(1.0, 0.2, 0.1), 2.6, no)
		luz(Vector3(0, 3.8, 3.0), Color(1.0, 0.35, 0.2), 8.0, 1.6, no)
