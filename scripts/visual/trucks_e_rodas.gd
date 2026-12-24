class_name TrucksERodas
## O desenho de cada truck e de cada roda: a mesma forma serve ao skate montado (ConstrutorDeSkate) e à peça
## sozinha na vitrine (PecasDoSkate). As de fábrica são simples; as outras têm uma silhueta que se reconhece com
## o skate girando. O que se mexe (corrente, mola, íris, pás) mora em PecasVivas.
##
## Limites que valem para todas (o teste cobra): o truck cabe entre o chão e a barriga do shape; a roda cabe
## num cilindro de RAIO deitado no eixo X. Assim nada atravessa shape nenhum e as rodas continuam no chão.

const RAIO := ConstrutorDeSkate.RAIO_RODA
const DEITADO := Vector3(0, 0, 90)
const FERRO := Color(0.62, 0.63, 0.66)
const ESCURO := Color(0.16, 0.16, 0.18)
const BORRACHA := Color(1.0, 0.78, 0.16)
## Rodas redondas: o rolamento fica só do lado de dentro.
const ESFERICAS := ["globo", "planeta", "olho"]


# --- Trucks --------------------------------------------------------------------------------------------
## `base` = onde o truck encosta no shape; `eixo` = altura do centro das rodas; `largura` = de roda a roda;
## `fora` = +1 se o lado de fora do skate é +Z.
static func truck(m: MalhaLowPoly, formato: String, base: Vector3, eixo: float, largura: float, fora: float, cor: Color, cor2: Color) -> void:
	var c := Vector3(base.x, eixo, base.z)
	var alto := base.y - eixo
	var meia := largura * 0.46 - 0.03  # até onde o miolo vai sem encostar na roda
	# Toda peça tem a chapa com parafusos e a barra que segura as rodas.
	m.caixa(base + Vector3(0, -0.006, 0), Vector3(0.088, 0.012, 0.112), cor2)
	for x: float in [-0.03, 0.03]:
		for z: float in [-0.042, 0.042]:
			m.caixa(base + Vector3(x, -0.014, z), Vector3(0.012, 0.005, 0.012), ESCURO)
	m.cilindro(c + Vector3(largura * 0.46 + 0.03, 0, 0), 0.006, largura * 0.92 + 0.06, 6, FERRO, DEITADO)
	match formato:
		"ocos":
			_pescoco(m, base, c, cor, 0.7)
			# Dois canos paralelos com vão no meio: dá para ver através.
			for y: float in [-0.013, 0.013]:
				m.tubo(c + Vector3(meia, y, 0), 0.009, 0.005, meia * 2.0, 8, cor, DEITADO)
			for x: float in [-1.0, 1.0]:
				m.tubo(c + Vector3(x * meia + 0.008, 0, 0), 0.024, 0.014, 0.016, 10, cor.lightened(0.15), DEITADO)
		"blindados":
			_pescoco(m, base, c, cor2, 1.3)
			m.caixa(c + Vector3(0, 0.002, 0), Vector3(meia * 1.9, 0.045, 0.06), cor)
			for lado: float in [-1.0, 1.0]:
				# Chapa inclinada, como para-choque de caminhão, com rebites.
				m.caixa(c + Vector3(0, 0.004, lado * 0.036), Vector3(meia * 1.96, 0.056, 0.01), cor.lightened(0.1), Vector3(lado * 14, 0, 0))
				for i in 5:
					m.caixa(c + Vector3(lerpf(-meia * 0.84, meia * 0.84, i / 4.0), 0.014, lado * 0.044), Vector3(0.01, 0.01, 0.006), cor2.lightened(0.3))
		"titanio":
			_pescoco(m, base, c, cor2, 0.8)
			# Asas em V, finas e facetadas.
			for lado: float in [-1.0, 1.0]:
				m.viga(c + Vector3(0, alto * 0.34, 0), c + Vector3(lado * meia, 0.004, 0), Vector2(0.034, 0.016), cor)
				m.viga(c + Vector3(0, -0.016, 0), c + Vector3(lado * meia, 0.0, 0), Vector2(0.018, 0.012), cor.lightened(0.2))
				m.caixa(c + Vector3(lado * meia * 0.55, 0.008, 0), Vector3(0.012, 0.022, 0.03), Color(0.35, 0.6, 0.95))
		"corneta":
			_pescoco(m, base, c, cor2, 0.7)
			for lado: float in [-1.0, 1.0]:
				var x := lado * meia * 0.55
				m.cilindro(c + Vector3(x, 0.004, -fora * 0.03), 0.011, 0.055, 8, cor, Vector3(90.0 * fora, 0, 0), 0.014)
				m.cilindro(c + Vector3(x, 0.004, fora * 0.024), 0.014, 0.05, 10, cor.lightened(0.1), Vector3(90.0 * fora, 0, 0), 0.04)
				m.cilindro(c + Vector3(x, 0.004, fora * 0.0725), 0.034, 0.002, 10, cor2, Vector3(90.0 * fora, 0, 0))
				for i in 3:  # os pistos
					m.cilindro(c + Vector3(x, 0.012, -fora * (0.022 - i * 0.017)), 0.0045, 0.022, 6, FERRO.lightened(0.2))
		"latinha":
			_pescoco(m, base, c, cor2, 0.6)
			for lado: float in [-1.0, 1.0]:
				var x := lado * meia * 0.52
				var comp := meia * 0.9
				m.cilindro(c + Vector3(x + comp * 0.5, 0, 0), 0.034, comp, 12, cor, DEITADO)
				m.cilindro(c + Vector3(x + comp * 0.16, 0, 0), 0.0352, comp * 0.32, 12, Color(0.96, 0.96, 0.9), DEITADO)
				for ponta: float in [-0.5, 0.5]:
					m.tubo(c + Vector3(x + ponta * comp + 0.004, 0, 0), 0.031, 0.026, 0.008, 12, cor2, DEITADO)
		"brasa":
			_pescoco(m, base, c, cor2, 0.9)
			# Carvão aceso numa grelha.
			for i in 5:
				var x := lerpf(-meia * 0.78, meia * 0.78, i / 4.0)
				m.caixa(c + Vector3(x, 0.004 + 0.008 * (i % 2), 0), Vector3(0.036, 0.034, 0.05), cor2 if i % 2 else cor, Vector3(18 * i, 24 * i, 25))
				m.caixa(c + Vector3(x, 0.024, 0.008 - 0.016 * (i % 2)), Vector3(0.018, 0.012, 0.022), Color(1.0, 0.82, 0.3), Vector3(0, 30 * i, 20))
			for i in 7:
				m.caixa(c + Vector3(lerpf(-meia, meia, i / 6.0), -0.022, 0), Vector3(0.005, 0.005, 0.075), ESCURO)
		"cabide":
			# Gancho em volta do parafuso, ombros caídos e a barra da calça: um cabide de madeira.
			var topo := c + Vector3(0, alto - 0.03, 0)
			var gancho: Array[Vector3] = []
			for i in 7:
				var a := deg_to_rad(-90.0 + 45.0 * i)
				gancho.append(topo + Vector3(cos(a) * 0.017, 0.002 + sin(a) * 0.014, 0))
			for i in 6:
				m.viga(gancho[i], gancho[i + 1], Vector2(0.007, 0.007), FERRO.lightened(0.15))
			for lado: float in [-1.0, 1.0]:
				m.viga(topo + Vector3(0, -0.012, 0), c + Vector3(lado * meia, 0.006, 0), Vector2(0.026, 0.017), cor)
				m.viga(topo + Vector3(0, -0.004, 0), c + Vector3(lado * meia * 0.94, 0.014, 0), Vector2(0.012, 0.01), cor.lightened(0.16))
				m.caixa(c + Vector3(lado * meia * 0.72, 0.026, 0), Vector3(0.006, 0.016, 0.02), cor2)
			m.cilindro(c + Vector3(meia, -0.006, 0), 0.008, meia * 2.0, 6, cor.lightened(0.1), DEITADO)
		"dobradica":
			# Duas folhas abertas em V e o pino em gomos, com ferrugem.
			for lado: float in [-1.0, 1.0]:
				var folha := c + Vector3(0, alto * 0.42, lado * 0.024)
				m.caixa(folha, Vector3(meia * 1.5, alto * 0.92, 0.007), cor, Vector3(lado * 28, 0, 0))
				for x: float in [-0.62, 0.0, 0.62]:
					m.cilindro(folha + Vector3(x * meia, 0.006, lado * 0.003), 0.008, 0.005, 6, cor2.darkened(0.3), Vector3(90.0 * lado + 28.0 * lado, 0, 0))
			for i in 5:
				var x := lerpf(-meia * 0.76, meia * 0.76, i / 4.0)
				m.cilindro(c + Vector3(x + 0.015, 0, 0), 0.017, 0.03, 8, cor.lightened(0.12) if i % 2 else cor.darkened(0.2), DEITADO)
		"garfo_e_faca":
			_pescoco(m, base, c, cor2, 0.55)
			# Lado a lado, cada um apontando para uma roda.
			var g := c + Vector3(0, 0.005, fora * 0.026)
			m.viga(g + Vector3(-meia, 0, 0), g + Vector3(0.018, 0, 0), Vector2(0.013, 0.009), cor)
			m.caixa(g + Vector3(0.028, 0, 0), Vector3(0.022, 0.009, 0.044), cor)
			for i in 4:
				m.viga(g + Vector3(0.036, 0, -0.018 + i * 0.012), g + Vector3(meia, 0.004, -0.018 + i * 0.012), Vector2(0.006, 0.006), cor.lightened(0.1))
			var f := c + Vector3(0, 0.005, -fora * 0.03)
			m.viga(f + Vector3(meia, 0, 0), f + Vector3(0.012, 0, 0), Vector2(0.02, 0.014), cor2)
			m.prisma(PackedVector2Array([Vector2(-0.013, 0.012), Vector2(0.013, 0.012), Vector2(0.013, -meia + 0.014), Vector2(0.004, -meia), Vector2(-0.013, -meia + 0.03)]), 0.005, cor.lightened(0.18),
				Transform3D(Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)), f))
		"guidao":
			# Guidão de bicicleta: mesa, curva para cima, manoplas e uma buzina.
			m.cilindro(c + Vector3(0, 0.0, 0), 0.013, alto - 0.012, 8, cor2)
			for lado: float in [-1.0, 1.0]:
				var p := [c + Vector3(0, 0.004, 0), c + Vector3(lado * meia * 0.34, 0.006, fora * 0.004), c + Vector3(lado * meia * 0.55, alto * 0.42, fora * 0.02), c + Vector3(lado * meia * 0.98, alto * 0.46, -fora * 0.014)]
				for i in 3:
					m.viga(p[i], p[i + 1], Vector2(0.014, 0.014), cor)
				m.viga((p[2] as Vector3).lerp(p[3], 0.25), p[3] + Vector3(0, 0, -fora * 0.018), Vector2(0.022, 0.022), cor2)
				m.caixa(p[3] + Vector3(0, -0.012, -fora * 0.02), Vector3(0.006, 0.03, 0.004), Color(0.95, 0.35, 0.6))
			m.esfera(c + Vector3(0.028, 0.02, fora * 0.02), Vector3(0.016, 0.014, 0.016), Color(0.95, 0.8, 0.25), 8, 5)
		"torneira":
			# Cano que desce, bico curvo para fora, volante em cruz e o pingo.
			m.cilindro(c + Vector3(0, -0.004, 0), 0.017, alto - 0.008, 8, cor)
			m.cilindro(c + Vector3(0, alto - 0.032, 0), 0.026, 0.012, 8, cor.lightened(0.12))
			m.cilindro(c + Vector3(meia, 0, 0), 0.014, meia * 2.0, 8, cor, DEITADO)
			for lado: float in [-1.0, 1.0]:
				m.cilindro(c + Vector3(lado * meia * 0.9 + 0.007, 0, 0), 0.021, 0.014, 6, cor.darkened(0.12), DEITADO)
			var b := c + Vector3(0, alto * 0.34, 0)
			var bico := [b, b + Vector3(0, 0.008, fora * 0.034), b + Vector3(0, 0.0, fora * 0.056), b + Vector3(0, -0.03, fora * 0.064)]
			for i in 3:
				m.viga(bico[i], bico[i + 1], Vector2(0.02, 0.02), cor.lightened(0.06))
			m.cilindro(bico[3] + Vector3(0, -0.004, 0), 0.014, 0.01, 8, cor.darkened(0.1))
			m.esfera(bico[3] + Vector3(0, -0.013, 0), Vector3(0.007, 0.01, 0.007), Color(0.45, 0.8, 1.0), 6, 4)
			var v := b + Vector3(0, 0.002, -fora * 0.05)
			m.viga(b, v, Vector2(0.01, 0.01), cor)
			for a: float in [0.0, 60.0, 120.0]:
				var d := Vector3(cos(deg_to_rad(a)), sin(deg_to_rad(a)), 0) * 0.026
				m.viga(v - d, v + d, Vector2(0.01, 0.01), cor2)
			for i in 6:
				var a := TAU * i / 6.0
				m.esfera(v + Vector3(cos(a), sin(a), 0) * 0.026, Vector3.ONE * 0.0075, cor2.lightened(0.1), 5, 3)
		"mola":
			# As espirais ficam em PecasVivas; aqui, os pratos de cima e de baixo.
			for lado: float in [-1.0, 1.0]:
				m.cilindro(c + Vector3(lado * meia * 0.55, alto - 0.018, 0), 0.032, 0.007, 10, cor2)
				m.tubo(c + Vector3(lado * meia * 0.55, -0.012, 0), 0.034, 0.018, 0.01, 10, cor2)
			m.caixa(c + Vector3(0, -0.006, 0), Vector3(meia * 1.6, 0.014, 0.024), cor.darkened(0.2))
			m.viga(base + Vector3(0, -0.01, 0), c, Vector2(0.018, 0.018), cor2)
		"mandibula":
			# Gengiva de cima presa no shape; a de baixo abre (PecasVivas).
			m.caixa(base + Vector3(0, -0.021, 0), Vector3(meia * 1.7, 0.022, 0.066), cor2)
			for lado: float in [-1.0, 1.0]:
				m.caixa(base + Vector3(lado * meia * 0.8, -alto * 0.56, -fora * 0.016), Vector3(0.016, alto * 0.9, 0.026), cor)
			_dentes(m, base + Vector3(0, -0.03, 0), meia * 0.74, fora, -1.0, cor)
		"trilho":
			# Perfil de trilho (patim largo, alma fina, boleto) sobre dormentes.
			m.viga(base + Vector3(0, -0.01, 0), c, Vector2(0.03, 0.04), cor2.darkened(0.2))
			for lado: float in [-1.0, 1.0]:
				m.caixa(c + Vector3(lado * meia * 0.62, alto * 0.5, 0), Vector3(0.03, 0.016, 0.13), cor2)
				m.caixa(c + Vector3(lado * meia * 0.62, alto * 0.5 + 0.004, 0), Vector3(0.022, 0.016, 0.11), cor2.lightened(0.1))
			for z: float in [-0.03, 0.03]:
				m.caixa(c + Vector3(0, 0.022, z), Vector3(meia * 1.96, 0.007, 0.032), cor.darkened(0.25))
				m.caixa(c + Vector3(0, 0.008, z), Vector3(meia * 1.96, 0.024, 0.008), cor.darkened(0.1))
				m.caixa(c + Vector3(0, -0.009, z), Vector3(meia * 1.96, 0.013, 0.018), cor.lightened(0.25))
		"maos":
			# Punhos de manga rasgada; as mãos agarram o eixo em PecasVivas.
			for lado: float in [-1.0, 1.0]:
				var ombro := base + Vector3(lado * 0.026, -0.028, 0)
				var pulso := c + Vector3(lado * meia * 0.6, 0.026, 0)
				m.viga(ombro, pulso, Vector2(0.026, 0.026), cor)
				m.viga(ombro, ombro.lerp(pulso, 0.5), Vector2(0.036, 0.036), cor2)
				m.caixa(ombro.lerp(pulso, 0.5) + Vector3(lado * 0.008, -0.008, 0.012), Vector3(0.012, 0.018, 0.014), cor2.darkened(0.2), Vector3(0, 0, 30 * lado))
		"algema":
			_pescoco(m, base, c, cor2, 0.6)
			for lado: float in [-1.0, 1.0]:
				var a := c + Vector3(lado * meia * 0.72, 0, 0)
				# Meio inclinada: o aro aparece de lado e também por baixo, no meio do flip.
				m.tubo(a + Vector3(lado * 0.005, -0.006, 0), 0.037, 0.026, 0.014, 14, cor, Vector3(0, 0, -42.0 * lado))
				m.caixa(a + Vector3(0, 0.03, 0), Vector3(0.024, 0.02, 0.026), cor.darkened(0.15))  # a fechadura
				m.caixa(a + Vector3(0, 0.03, fora * 0.014), Vector3(0.006, 0.01, 0.002), ESCURO)
		_:
			# De fábrica: chapa, borracha amarela, miolo e dois braços.
			_pescoco(m, base, c, cor, 1.0)
			m.cilindro(c + Vector3(0, alto * 0.42, -fora * 0.012), 0.016, 0.018, 8, BORRACHA)
			m.caixa(c + Vector3(0, 0.004, 0), Vector3(meia * 1.9, 0.03, 0.036), cor)


static func _pescoco(m: MalhaLowPoly, base: Vector3, c: Vector3, cor: Color, grossura: float) -> void:
	m.viga(base + Vector3(0, -0.01, 0), c, Vector2(0.04, 0.04) * grossura, cor)


## Fileira de dentes em arco. `sentido` = −1 aponta para baixo.
static func _dentes(m: MalhaLowPoly, onde: Vector3, meia: float, fora: float, sentido: float, cor: Color) -> void:
	for i in 7:
		var k := lerpf(-1.0, 1.0, i / 6.0)
		var p := onde + Vector3(k * meia, 0, fora * (0.032 - 0.02 * k * k))
		var alto := 0.026 if i in [1, 5] else 0.017
		m.cilindro(p, 0.0085, alto, 4, cor.lightened(0.1) if i != 2 else Color(0.95, 0.75, 0.2), Vector3(0 if sentido > 0.0 else 180, 0, 0), 0.0015 if i in [1, 5] else 0.006)


# --- Rodas -------------------------------------------------------------------------------------------------
## Uma roda centrada em `p`, eixo em X, face de fora para `lado`. `lados` = quantas faces no círculo.
static func roda(m: MalhaLowPoly, formato: String, p: Vector3, lado: float, cor: Color, cor2: Color, lados: int) -> void:
	match formato:
		"macias":
			# Gorda e arredondada.
			_disco(m, p, 0.0, 0.034, RAIO, lados, cor)
			for s: float in [-1.0, 1.0]:
				_cone(m, p, s, 0.017, 0.031, RAIO, RAIO * 0.72, lados, cor.lightened(0.08))
				_disco(m, p, s * 0.0315, 0.002, RAIO * 0.42, lados, cor2)
		"duras":
			# Fina, com degrau e miolo aberto.
			_disco(m, p, 0.0, 0.022, RAIO, lados, cor)
			_disco(m, p, 0.0, 0.034, RAIO * 0.74, lados, cor2)
			for s: float in [-1.0, 1.0]:
				_raios(m, p, s * 0.018, 0.004, RAIO * 0.3, RAIO * 0.68, 0.011, 5, cor.darkened(0.25))
		"neon":
			_disco(m, p, 0.0, 0.046, RAIO * 0.94, lados, cor2.darkened(0.72))
			for s: float in [-1.0, 1.0]:
				m.tubo(p + Vector3(s * 0.0225 + 0.004, 0, 0), RAIO, RAIO * 0.82, 0.008, lados, cor, DEITADO)
				_raios(m, p, s * 0.0245, 0.003, RAIO * 0.3, RAIO * 0.8, 0.006, 3, cor.lightened(0.3))
		"vinil":
			for x: float in [-0.017, 0.0, 0.017]:
				_disco(m, p, x, 0.009, RAIO, lados + 2, cor.lightened(0.05))
			_disco(m, p, 0.0, 0.04, RAIO * 0.8, lados, cor.lightened(0.14))
			for s: float in [-1.0, 1.0]:
				_disco(m, p, s * 0.0225, 0.004, RAIO * 0.5, lados, cor2)
				_disco(m, p, s * 0.025, 0.002, RAIO * 0.32, lados, Color(0.97, 0.92, 0.78))
				m.caixa(p + Vector3(s * 0.0218, RAIO * 0.62, RAIO * 0.34), Vector3(0.002, 0.004, 0.026), Color(0.6, 0.6, 0.66), Vector3(-30, 0, 0))
		"tampinha":
			for i in 14:
				var a := TAU * i / 14.0
				m.caixa(p + Vector3(0, cos(a), sin(a)) * RAIO * 0.86, Vector3(0.044, 0.012, 0.013), cor.lightened(0.1 * (i % 2)), Vector3(rad_to_deg(a), 0, 0))
			_disco(m, p, 0.0, 0.046, RAIO * 0.84, lados, cor)
			for s: float in [-1.0, 1.0]:
				_disco(m, p, s * 0.0235, 0.003, RAIO * 0.66, lados, cor2)
				_estrela(m, p + Vector3(s * 0.0255, 0, 0), s, RAIO * 0.5, Color(0.97, 0.97, 0.9))
		"fogo":
			_disco(m, p, 0.0, 0.044, RAIO * 0.72, lados, cor2)
			for i in 9:
				# Línguas de fogo tortas para trás: a roda parece girar parada.
				var a := TAU * i / 9.0
				var ponta := Vector3(0, cos(a + 0.42), sin(a + 0.42)) * RAIO
				var pe := Vector3(0, cos(a), sin(a)) * RAIO * 0.6
				m.viga(p + pe, p + ponta * 0.86, Vector2(0.026, 0.017) if i % 2 else Vector2(0.017, 0.026), cor)
				m.viga(p + ponta * 0.8, p + ponta * 0.97, Vector2(0.009, 0.009), Color(1.0, 0.86, 0.35))
			for s: float in [-1.0, 1.0]:
				_disco(m, p, s * 0.023, 0.003, RAIO * 0.5, 7, Color(1.0, 0.82, 0.3))
		"rolha":
			_disco(m, p, 0.0, 0.05, RAIO * 0.98, lados, cor)
			for i in 11:
				var a := TAU * fmod(i * 0.382, 1.0)
				m.caixa(p + Vector3(-0.02 + 0.04 * fmod(i * 0.27, 1.0), cos(a) * RAIO * 0.955, sin(a) * RAIO * 0.955), Vector3(0.008, 0.004, 0.007), cor.darkened(0.42), Vector3(rad_to_deg(a), 0, 0))
			for s: float in [-1.0, 1.0]:  # as pontas que ficaram no vinho
				_disco(m, p, s * 0.0265, 0.004, RAIO * 0.94, lados, cor2)
				for i in 5:
					var a := TAU * i / 5.0 + 0.4
					m.caixa(p + Vector3(s * 0.029, cos(a) * RAIO * 0.68, sin(a) * RAIO * 0.68), Vector3(0.002, 0.009, 0.012), cor, Vector3(40 * i, 0, 0))
		"carrinho":
			_disco(m, p, 0.0, 0.02, RAIO, lados, cor2)
			_disco(m, p, 0.0, 0.024, RAIO * 0.74, lados, cor)
			for s: float in [-1.0, 1.0]:
				# O garfo de chapa que trava sempre para o mesmo lado.
				m.caixa(p + Vector3(s * 0.02, RAIO * 0.34, 0.006), Vector3(0.005, RAIO * 1.24, 0.034), FERRO, Vector3(8, 0, 0))
				_disco(m, p, s * 0.024, 0.006, 0.011, 6, FERRO.darkened(0.3))
			m.caixa(p + Vector3(0, RAIO * 0.93, 0.012), Vector3(0.045, 0.006, 0.034), FERRO.lightened(0.1))
		"pizza":
			_disco(m, p, 0.0, 0.034, RAIO, lados, cor)
			for s: float in [-1.0, 1.0]:
				_disco(m, p, s * 0.0185, 0.004, RAIO * 0.84, lados, Color(1.0, 0.8, 0.3))
				_raios(m, p, s * 0.0208, 0.002, 0.0, RAIO * 0.84, 0.003, 6, cor.darkened(0.3))
				for i in 6:
					var a := TAU * (i + 0.5) / 6.0
					_disco(m, p + Vector3(0, cos(a), sin(a)) * RAIO * 0.57, s * 0.0215, 0.003, RAIO * 0.17, 7, cor2)
		"moeda":
			for x: float in [-0.011, 0.011]:
				_disco(m, p, x, 0.017, RAIO * 0.95, lados, cor)
			for i in 20:
				var a := TAU * i / 20.0
				m.caixa(p + Vector3(0, cos(a), sin(a)) * RAIO * 0.955, Vector3(0.036, 0.005, 0.006), cor2, Vector3(rad_to_deg(a), 0, 0))
			for s: float in [-1.0, 1.0]:
				m.tubo(p + Vector3(s * 0.021 + 0.0015, 0, 0), RAIO * 0.94, RAIO * 0.8, 0.003, lados, cor.lightened(0.25), DEITADO)
				# O 1 em relevo.
				m.caixa(p + Vector3(s * 0.021, 0, 0), Vector3(0.004, RAIO * 1.0, RAIO * 0.22), cor2)
				m.caixa(p + Vector3(s * 0.021, -RAIO * 0.5, 0), Vector3(0.004, RAIO * 0.16, RAIO * 0.62), cor2)
				m.caixa(p + Vector3(s * 0.021, RAIO * 0.4, s * RAIO * 0.17), Vector3(0.004, RAIO * 0.16, RAIO * 0.28), cor2, Vector3(s * 35, 0, 0))
		"queijo":
			# Falta uma fatia; os furos aparecem dos dois lados.
			var perfil := PackedVector2Array([Vector2.ZERO])
			for i in 13:
				var a := deg_to_rad(68.0 + 304.0 * i / 12.0)
				perfil.append(Vector2(cos(a), sin(a)) * RAIO)
			for i in range(1, 13):
				m.prisma(PackedVector2Array([Vector2.ZERO, perfil[i], perfil[i + 1]]), 0.046, cor, Transform3D(Basis.IDENTITY, p))
			for s: float in [-1.0, 1.0]:
				for q: Array in [[150.0, 0.6, 0.24], [215.0, 0.66, 0.17], [275.0, 0.56, 0.26], [335.0, 0.68, 0.16], [100.0, 0.74, 0.14]]:
					var a := deg_to_rad(q[0])
					_disco(m, p + Vector3(0, sin(a), cos(a)) * RAIO * q[1], s * 0.0235, 0.002, RAIO * q[2], 7, cor2)
		"globo":
			_disco(m, p, 0.0, 0.05, RAIO * 0.3, 8, cor2)
		"helice":
			for s: float in [-1.0, 1.0]:
				m.tubo(p + Vector3(s * 0.019 + 0.003, 0, 0), RAIO, RAIO * 0.86, 0.006, lados, cor2, DEITADO)
				_raios(m, p, s * 0.021, 0.0025, RAIO * 0.2, RAIO * 0.9, 0.003, 8, cor2.lightened(0.2))
				_disco(m, p, s * 0.021, 0.006, RAIO * 0.24, 8, cor)
			m.tubo(p + Vector3(0.018, 0, 0), RAIO * 0.99, RAIO * 0.92, 0.036, lados, cor2.darkened(0.2), DEITADO)
		"planeta", "olho":
			_disco(m, p, -lado * 0.012, 0.028, RAIO * 0.28, 8, ESCURO)
		"efervescente":
			# Pastilha partida ao meio pelo sulco, dentro de um anel de Glub.
			_disco(m, p, 0.0, 0.03, RAIO * 0.86, lados, Color(0.94, 0.98, 0.86))
			m.tubo(p + Vector3(0.017, 0, 0), RAIO, RAIO * 0.8, 0.034, lados, cor, DEITADO)
			for s: float in [-1.0, 1.0]:
				m.caixa(p + Vector3(s * 0.0155, 0, 0), Vector3(0.002, RAIO * 1.5, 0.006), cor.darkened(0.3))
				for i in 5:
					var a := TAU * i / 5.0 + 0.5
					m.esfera(p + Vector3(s * 0.016, cos(a) * RAIO * 0.55, sin(a) * RAIO * 0.55), Vector3(0.004, 0.006, 0.006) * (0.8 + 0.4 * (i % 2)), cor2, 5, 4)
		_:
			_disco(m, p, 0.0, 0.038, RAIO, lados, cor)
			for s: float in [-1.0, 1.0]:
				_cone(m, p, s, 0.019, 0.025, RAIO, RAIO * 0.86, lados, cor.darkened(0.06))
				_disco(m, p, s * 0.0253, 0.0012, RAIO * 0.46, lados, cor.darkened(0.3))


## Disco deitado no eixo X, centrado em x = `x`.
static func _disco(m: MalhaLowPoly, p: Vector3, x: float, grossura: float, raio: float, lados: int, cor: Color) -> void:
	m.cilindro(p + Vector3(x + grossura * 0.5, 0, 0), raio, grossura, lados, cor, DEITADO)


## Tronco de cone de `x0` a `x1` para o lado `s`.
static func _cone(m: MalhaLowPoly, p: Vector3, s: float, x0: float, x1: float, raio0: float, raio1: float, lados: int, cor: Color) -> void:
	m.cilindro(p + Vector3(s * x0, 0, 0), raio0, x1 - x0, lados, cor, Vector3(0, 0, -90.0 * s), raio1)


static func _raios(m: MalhaLowPoly, p: Vector3, x: float, grossura: float, de: float, ate: float, largura: float, quantos: int, cor: Color) -> void:
	for i in quantos:
		var a := TAU * i / quantos
		m.caixa(p + Vector3(x, cos(a) * (de + ate) * 0.5, sin(a) * (de + ate) * 0.5), Vector3(grossura, ate - de, largura), cor, Vector3(rad_to_deg(a), 0, 0))


static func _estrela(m: MalhaLowPoly, p: Vector3, s: float, raio: float, cor: Color) -> void:
	var n := Vector3(s, 0, 0)
	for i in 5:
		var a := TAU * i / 5.0
		var ponta := p + Vector3(0, cos(a), sin(a)) * raio
		var e := p + Vector3(0, cos(a - 0.628), sin(a - 0.628)) * raio * 0.42
		var d := p + Vector3(0, cos(a + 0.628), sin(a + 0.628)) * raio * 0.42
		m._triangulo_orientado(p, e, ponta, cor, n)
		m._triangulo_orientado(p, ponta, d, cor, n)
