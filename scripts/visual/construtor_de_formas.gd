class_name ConstrutorDeFormas
## Os corpos da segunda e da terceira forma de cada chefe (a primeira é a de sempre, em ConstrutorDeChefes). Humanoide continua
## ModeloHumanoide, com clipe torto e adereço novo; carro, trem e máquina são RigDeForma; o Glubão é um RigDoGlubao com `forma`.
## Regra de leitura: de longe, a sombra de uma forma não pode parecer a da outra.

const METAL := Color(0.62, 0.62, 0.66)
const METAL_ESCURO := Color(0.28, 0.28, 0.31)
const MADEIRA := Color(0.45, 0.3, 0.15)
const OSSO := Color(0.93, 0.9, 0.8)
const PRETO := Color(0.04, 0.04, 0.05)
const CINZA_DO_MARCO := Color(0.52, 0.51, 0.5)
## Como cada corpo de gente anda na forma nova.
const ANDAR := {
	"zelador:1": &"bz_quatro", "zelador:2": &"bz_pesado", "rei_do_transito:1": &"andar_carregando", "a_prensa:1": &"bz_lado",
	"pro_morto:1": &"bz_ponta", "pro_morto:2": &"bz_arrasta", "acougueiro:1": &"bz_arrasta", "inchado:1": &"bz_quatro",
	"brutamontes:1": &"bz_pesado", "salva_vidas:1": &"bz_mole", "vulto:1": &"agachado_andar",
}


static func clipe_andar(dados: DadosDoChefe, forma: int) -> StringName:
	return ANDAR.get("%s:%d" % [dados.modelo, forma], &"andar")


static func construir(dados: DadosDoChefe, id_fase: String, forma: int) -> Object:
	var escala := dados.escala * float(dados.forma(forma)["escala"])
	var rig: RigProcedural = null
	match "%s:%d" % [dados.modelo, forma]:
		"rei_do_transito:2": rig = _carro(dados)
		"mae_do_metro:1": rig = _mae_leve(dados)
		"mae_do_metro:2": rig = _mae_vagao(dados)
		"a_prensa:2": rig = _maquina(dados)
		"glubao:1", "glubao:2": rig = RigDoGlubao.new(dados.cor_principal, dados.cor_secundaria, dados.cor_detalhe, forma)
	if rig:
		rig.raiz.scale = Vector3.ONE * escala
		return rig
	var a := ConstrutorDeChefes.aparencia(dados)
	a["escala"] = escala
	a["rasgos"] = 1.0
	a["semente"] = float(a["semente"]) + forma * 13.0
	_vestir(a, dados, forma, id_fase)
	var modelo := ModeloHumanoide.criar(a)
	modelo.name = "ModeloChefe"
	_aderecos(modelo, dados, forma)
	if forma == 1 and dados.modelo != "pro_morto":
		ConstrutorDeChefes.acessorios_do_lugar(modelo, dados, id_fase)
	return modelo


static func _vestir(a: Dictionary, dados: DadosDoChefe, forma: int, id_fase: String) -> void:
	match "%s:%d" % [dados.modelo, forma]:
		"zelador:1", "zelador:2":
			a["acessorios"] = []
			a["cabelo"] = "Hair_SimpleParted"
			a["brilho_olhos"] = 3.5
		"rei_do_transito:1":
			a["camisa"] = Color(0.3, 0.22, 0.18)
			a["tipo_manga"] = 0
			a["luvas"] = false
			a["estampa_camisa"] = 0
		"a_prensa:1":
			a["tipo_manga"] = 1
			a["acessorios"] = []
		"pro_morto:1":
			a["acessorios"] = ["bone_tras"]
			a["pele"] = Color(0.38, 0.48, 0.34)
		"pro_morto:2":
			a["acessorios"] = []
			a["pele"] = Color(0.16, 0.18, 0.2)
			a["camisa"] = Color(0.08, 0.08, 0.1)
			a["calca"] = Color(0.07, 0.07, 0.09)
			a["tenis"] = Color(0.05, 0.05, 0.06)
		"acougueiro:1":
			a["acessorios"] = []
			a["camisa"] = Color(0.6, 0.4, 0.36)
		"inchado:1":
			a["acessorios"] = ["pustulas"]
			a["pele"] = (a["pele"] as Color).darkened(0.12)
			a["camisa"] = a["pele"]
		"brutamontes:1":
			a["acessorios"] = ["corrente"]
			a["tipo_manga"] = 0
		"salva_vidas:1":
			a["acessorios"] = []
			a["pele"] = (a["pele"] as Color).lerp(Color(0.3, 0.6, 0.7), 0.45)
		"vulto:1":
			a["brilho_olhos"] = 6.0
	# Marco Zero: quem voltou de lá voltou coberto de cinza.
	if id_fase == "marco_zero" and dados.eh_mini:
		for parte in ["pele", "camisa", "calca", "tenis", "cor_cabelo"]:
			a[parte] = (a[parte] as Color).lerp(CINZA_DO_MARCO, 0.72)
		a["sujeira"] = 1.0


# --- Adereços dos humanoides -----------------------------------------------------------------------------
static func _por(modelo: ModeloHumanoide, osso: String, m: MalhaLowPoly) -> void:
	modelo.adicionar_malha_no_osso(osso, m.construir())


static func _mao(modelo: ModeloHumanoide, lado: float) -> Vector3:
	return modelo.posicao_repouso("hand_l" if lado > 0.0 else "hand_r")


static func _osso(nome: String, lado: float) -> String:
	return nome + ("_l" if lado > 0.0 else "_r")


static func _aderecos(modelo: ModeloHumanoide, dados: DadosDoChefe, forma: int) -> void:
	var c := modelo.cabeca.get_center()
	var topo := modelo.cabeca.end.y
	var r := modelo.cabeca.size * 0.5
	var pele: Color = modelo.aparencia["pele"]
	var brilho := MalhaLowPoly.new()
	match "%s:%d" % [dados.modelo, forma]:
		"zelador:1":
			# Braços que esticaram: antebraço de sobra, mão enorme e meia vassoura quebrada em cada uma.
			for lado: float in [1.0, -1.0]:
				var p := _mao(modelo, lado)
				var m := MalhaLowPoly.new()
				m.viga(p - Vector3(0.05 * lado, 0, 0), p + Vector3(0.34 * lado, 0, 0), Vector2(0.09, 0.09), pele)
				m.esfera(p + Vector3(0.17 * lado, 0, 0), Vector3(0.08, 0.075, 0.075), pele.darkened(0.12), 6, 4)
				m.caixa(p + Vector3(0.42 * lado, 0, 0), Vector3(0.17, 0.07, 0.2), pele.lightened(0.05))
				for d in 4:
					m.viga(p + Vector3(0.48 * lado, 0, -0.075 + d * 0.05), p + Vector3(0.66 * lado, -0.03, -0.11 + d * 0.075), Vector2(0.035, 0.035), pele.lightened(0.05))
				_por(modelo, _osso("hand", lado), m)
			var v := MalhaLowPoly.new()
			var mao := _mao(modelo, -1.0) + Vector3(-0.42, -0.05, 0)
			v.viga(mao + Vector3(0, 0, -0.35), mao + Vector3(0, 0, 0.6), Vector2(0.07, 0.07), MADEIRA)
			for k in 3:
				v.viga(mao + Vector3(0, 0, 0.55), mao + Vector3(-0.05 + k * 0.05, 0.04 * k, 0.8 + 0.06 * (k % 2)), Vector2(0.025, 0.025), Color(0.75, 0.6, 0.38))
			_por(modelo, "hand_r", v)
			_boca_aberta(modelo, 1.0)
		"zelador:2":
			# Seis esfregões brotam das costas em leque, mais altos que ele.
			var m := MalhaLowPoly.new()
			for i in 6:
				var a := lerpf(-1.25, 1.25, i / 5.0)
				var joelho := Vector3(sin(a) * 0.75, 1.5 + cos(a) * 0.55, -0.4)
				var ponta := joelho + Vector3(sin(a) * 0.55, 0.35 - absf(a) * 0.55, 0.5)
				m.viga(Vector3(sin(a) * 0.12, 1.28, -0.12), joelho, Vector2(0.055, 0.055), MADEIRA)
				m.viga(joelho, ponta, Vector2(0.055, 0.055), MADEIRA.lightened(0.08))
				m.esfera(joelho, Vector3.ONE * 0.05, METAL_ESCURO, 5, 3)
				for k in 6:
					var g := TAU * k / 6.0
					m.viga(ponta, ponta + Vector3(cos(g) * 0.15, -0.3, sin(g) * 0.15), Vector2(0.075, 0.05), Color(0.84, 0.85, 0.8) if k % 2 == 0 else Color(0.55, 0.62, 0.58))
			_por(modelo, "spine_03", m)
			for k in 5:
				brilho.esfera(Vector3(-0.16 + k * 0.08, 1.33 + 0.05 * (k % 2), -0.16), Vector3.ONE * 0.045, Color.WHITE, 5, 3)
			_brilhar(modelo, "spine_03", brilho, Color(0.55, 0.95, 1.0))
			_boca_aberta(modelo, 1.3)
		"rei_do_transito:1":
			# Sem portas: só ferragem torta, o cone amassado e um farol aceso no peito.
			var peito := MalhaLowPoly.new()
			peito.cilindro(Vector3(0, 1.24, 0.12), 0.21, 0.13, 10, METAL, Vector3(90, 0, 0))
			peito.cilindro(Vector3(0, 1.24, 0.2), 0.23, 0.05, 10, METAL_ESCURO, Vector3(90, 0, 0), 0.2)
			for k in 5:
				peito.viga(Vector3(-0.2 + k * 0.1, 1.42, -0.14), Vector3(-0.42 + k * 0.21, 1.72 + 0.1 * (k % 2), -0.3), Vector2(0.04, 0.04), Color(0.45, 0.25, 0.14))
			_por(modelo, "spine_03", peito)
			brilho.cilindro(Vector3(0, 1.24, 0.225), 0.18, 0.04, 10, Color.WHITE, Vector3(90, 0, 0))
			_brilhar(modelo, "spine_03", brilho, Color(1.0, 0.93, 0.65))
			var cone := MalhaLowPoly.new()
			cone.cilindro(Vector3(0, topo - 0.05, c.z), r.x * 1.2, 0.2, 8, Color(1.0, 0.45, 0.05), Vector3(0, 0, 16), r.x * 0.7)
			cone.cilindro(Vector3(-0.06, topo + 0.13, c.z), r.x * 0.7, 0.2, 8, Color(0.95, 0.95, 0.9), Vector3(0, 0, 62), 0.02)
			_por(modelo, "Head", cone)
			var luz := SpotLight3D.new()
			luz.light_color = Color(1.0, 0.92, 0.7)
			luz.light_energy = 5.0
			luz.spot_range = 16.0
			luz.spot_angle = 26.0
			luz.shadow_enabled = false
			luz.position = Vector3(0, 1.24 * modelo.scale.y, 0.5)
			luz.rotation_degrees = Vector3(-8, 180, 0)
			modelo.add_child(luz)
		"a_prensa:1":
			# O braço da prensa virou maior que ele e o arrasta de lado.
			var mao := _mao(modelo, -1.0)
			var cotovelo := modelo.posicao_repouso("lowerarm_r")
			var ombro := modelo.posicao_repouso("upperarm_r")
			var m1 := MalhaLowPoly.new()
			m1.esfera(ombro, Vector3(0.24, 0.24, 0.24), METAL_ESCURO, 8, 5)
			m1.viga(ombro, cotovelo, Vector2(0.24, 0.24), Color(0.8, 0.5, 0.08))
			_por(modelo, "upperarm_r", m1)
			var m2 := MalhaLowPoly.new()
			m2.cilindro(cotovelo + Vector3(0.1, 0, 0), 0.2, 0.34, 8, METAL_ESCURO, Vector3(0, 0, 90))
			for s: float in [-1.0, 1.0]:
				m2.viga(cotovelo + Vector3(0, 0.16 * s, 0), mao + Vector3(0, 0.16 * s, 0), Vector2(0.07, 0.07), METAL)
			_por(modelo, "lowerarm_r", m2)
			var m3 := MalhaLowPoly.new()
			m3.caixa(mao + Vector3(-0.3, 0, 0), Vector3(0.55, 0.85, 0.85), dados.cor_detalhe)
			m3.caixa(mao + Vector3(-0.62, 0, 0), Vector3(0.12, 0.98, 0.98), METAL_ESCURO)
			for i in 4:
				m3.caixa(mao + Vector3(-0.3, -0.3 + i * 0.2, 0.43), Vector3(0.52, 0.07, 0.02), PRETO)
			_por(modelo, "hand_r", m3)
			var cara := MalhaLowPoly.new()
			cara.caixa(Vector3(0.05, c.y + 0.05, modelo.olhos.z + 0.04), Vector3(r.x * 1.3, r.y * 1.4, 0.05), METAL_ESCURO, Vector3(-6, 0, 24))
			_por(modelo, "Head", cara)
			brilho.caixa(Vector3(0.05, modelo.olhos.y, modelo.olhos.z + 0.08), Vector3(r.x, 0.04, 0.01), Color.WHITE, Vector3(0, 0, 24))
			_brilhar(modelo, "Head", brilho, Color(1.0, 0.55, 0.1))
		"pro_morto:1":
			# O skate partiu ao meio: cada metade virou uma canela, com truck e rodas no lugar do pé.
			for lado: float in [1.0, -1.0]:
				var pe := modelo.posicao_repouso(_osso("foot", lado))
				var joelho := modelo.posicao_repouso(_osso("calf", lado))
				var m := MalhaLowPoly.new()
				var meio := (pe + joelho) * 0.5
				m.caixa(meio + Vector3(0, 0.02, 0.09), Vector3(0.27, (joelho.y - pe.y) * 1.35, 0.05), Color(0.3, 0.06, 0.12), Vector3(-5, 0, 0))
				m.caixa(Vector3(meio.x, joelho.y + 0.14, 0.17), Vector3(0.25, 0.2, 0.05), Color(0.3, 0.06, 0.12), Vector3(28, 0, 0))
				for k in 4:
					m.viga(Vector3(meio.x - 0.1 + k * 0.065, pe.y - 0.02, 0.08), Vector3(meio.x - 0.12 + k * 0.08, pe.y - 0.16 - 0.05 * (k % 2), 0.12), Vector2(0.03, 0.03), Color(0.75, 0.55, 0.35))
				_por(modelo, _osso("calf", lado), m)
				var rodas := MalhaLowPoly.new()
				rodas.caixa(pe + Vector3(0, -0.04, 0.02), Vector3(0.34, 0.05, 0.07), METAL)
				_por(modelo, _osso("foot", lado), rodas)
				var acesas := MalhaLowPoly.new()
				for x: float in [-0.2, 0.2]:
					acesas.cilindro(pe + Vector3(x - 0.04, -0.04, 0.02), 0.08, 0.08, 8, Color.WHITE, Vector3(0, 0, 90))
				_brilhar(modelo, _osso("foot", lado), acesas, Color(1.0, 0.45, 0.05))
			_boca_aberta(modelo, 1.2)
		"pro_morto:2":
			# O sorriso do cartaz descolou: um papelão enorme com a boca, e atrás dele o corpo que cresceu, escuro.
			var painel := MalhaLowPoly.new()
			var y := c.y + 0.12
			var z := modelo.olhos.z + 0.14
			painel.caixa(Vector3(0, y, z), Vector3(0.86, 0.5, 0.04), Color(0.95, 0.76, 0.25), Vector3(-4, 0, 3))
			painel.caixa(Vector3(0.47, y + 0.2, z - 0.02), Vector3(0.2, 0.18, 0.03), Color(0.9, 0.7, 0.2), Vector3(0, 40, 25))
			_sorriso(painel, Vector3(0, y - 0.02, z + 0.03), 0.38, 0.2, 9)
			_por(modelo, "Head", painel)
			for k in 5:
				var ang := deg_to_rad(-60.0 + k * 30.0)
				var m := MalhaLowPoly.new()
				m.viga(Vector3(sin(ang) * 0.1, 1.2, -0.1), Vector3(sin(ang) * 0.75, 1.35 + cos(ang) * 0.75, -0.45), Vector2(0.11, 0.11), Color(0.09, 0.09, 0.12))
				m.viga(Vector3(sin(ang) * 0.75, 1.35 + cos(ang) * 0.75, -0.45), Vector3(sin(ang) * 1.0, 1.0 + cos(ang) * 0.7, 0.0), Vector2(0.07, 0.07), Color(0.12, 0.12, 0.15))
				_por(modelo, "spine_03", m)
			for lado: float in [1.0, -1.0]:
				var p := _mao(modelo, lado)
				var m := MalhaLowPoly.new()
				m.viga(p, p + Vector3(0.38 * lado, 0, 0), Vector2(0.1, 0.1), Color(0.1, 0.1, 0.13))
				for d in 4:
					m.viga(p + Vector3(0.36 * lado, 0, 0), p + Vector3(0.7 * lado, -0.05, -0.15 + d * 0.1), Vector2(0.04, 0.04), OSSO.darkened(0.2))
				_por(modelo, _osso("hand", lado), m)
			for k in 6:
				brilho.caixa(Vector3(-0.15 + (k % 3) * 0.15, 0.95 + (k / 3) * 0.24, 0.175), Vector3(0.1, 0.025, 0.01), Color.WHITE, Vector3(0, 0, -30 + k * 14))
			_brilhar(modelo, "spine_03", brilho, Color(0.45, 1.0, 0.3))
		"acougueiro:1":
			# Largou o cutelo: um gancho por mão, corrente enrolada no braço e no tronco.
			for lado: float in [1.0, -1.0]:
				var p := _mao(modelo, lado)
				var m := MalhaLowPoly.new()
				for k in 5:
					m.tubo(p + Vector3(-0.32 * lado + k * 0.065 * lado, -0.03, 0), 0.095, 0.06, 0.035, 7, METAL_ESCURO, Vector3(0, 0, 90))
				m.viga(p + Vector3(0.08 * lado, 0, 0), p + Vector3(0.12 * lado, -0.34, 0.02), Vector2(0.05, 0.05), METAL)
				m.viga(p + Vector3(0.12 * lado, -0.34, 0.02), p + Vector3(0.12 * lado, -0.5, 0.17), Vector2(0.055, 0.055), METAL)
				m.viga(p + Vector3(0.12 * lado, -0.5, 0.17), p + Vector3(0.12 * lado, -0.36, 0.33), Vector2(0.045, 0.045), Color(0.9, 0.9, 0.94))
				_por(modelo, _osso("hand", lado), m)
			var tronco := MalhaLowPoly.new()
			for k in 7:
				tronco.caixa(Vector3(-0.2 + k * 0.066, 1.38 - k * 0.075, 0.17), Vector3(0.08, 0.04, 0.03) if k % 2 == 0 else Vector3(0.05, 0.07, 0.03), METAL, Vector3(0, 0, -48))
			tronco.caixa(Vector3(0, 1.0, 0.165), Vector3(0.38, 0.36, 0.02), Color(0.72, 0.68, 0.6), Vector3(-5, 0, 0))
			_por(modelo, "spine_03", tronco)
			_boca_aberta(modelo, 1.0)
		"inchado:1":
			# Estourou: a pele que sobrou virou capa atrás dele, e o buraco da barriga brilha.
			var pano := MalhaLowPoly.new()
			for i in 7:
				var a := lerpf(-1.9, 1.9, i / 6.0)
				pano.viga(Vector3(sin(a) * 0.17, 1.2, -cos(a) * 0.14), Vector3(sin(a) * 0.55, 0.62 + 0.13 * (i % 2), -cos(a) * 0.5 - 0.05), Vector2(0.2, 0.03), pele.darkened(0.1 * (i % 2)))
			pano.tubo(Vector3(0, 1.08, 0.13), 0.2, 0.13, 0.05, 9, pele.lightened(0.1), Vector3(90, 0, 0))
			_por(modelo, "spine_01", pano)
			brilho.cilindro(Vector3(0, 1.08, 0.135), 0.135, 0.03, 9, Color.WHITE, Vector3(90, 0, 0))
			_brilhar(modelo, "spine_01", brilho, dados.cor_detalhe)
		"brutamontes:1":
			# Arrancou um poste de luz: taco de três metros, com a luminária ainda acesa e o toco de concreto.
			var mao := _mao(modelo, -1.0) + Vector3(-0.08, -0.01, 0.02)
			var m := MalhaLowPoly.new()
			m.cilindro(mao + Vector3(0, 0, -0.45), 0.055, 2.3, 7, Color(0.45, 0.48, 0.46), Vector3(90, 0, 0), 0.04)
			m.caixa(mao + Vector3(0, 0.0, 1.85), Vector3(0.4, 0.38, 0.36), Color(0.55, 0.54, 0.52), Vector3(10, 24, 8))
			m.viga(mao + Vector3(0, 0, -0.42), mao + Vector3(0.0, 0.3, -0.62), Vector2(0.05, 0.05), Color(0.45, 0.48, 0.46))
			m.caixa(mao + Vector3(0, 0.32, -0.76), Vector3(0.14, 0.08, 0.28), METAL_ESCURO)
			_por(modelo, "hand_r", m)
			brilho.caixa(mao + Vector3(0, 0.27, -0.76), Vector3(0.1, 0.03, 0.22), Color.WHITE)
			_brilhar(modelo, "hand_r", brilho, Color(1.0, 0.85, 0.5))
			var punho := MalhaLowPoly.new()
			punho.esfera(_mao(modelo, 1.0) + Vector3(0.09, 0, 0.01), Vector3(0.17, 0.15, 0.16), pele.darkened(0.1), 7, 5)
			_por(modelo, "hand_l", punho)
		"salva_vidas:1":
			# Nadadeiras, óculos de natação e barbatana nas costas: a boia estourou e virou farrapo.
			for lado: float in [1.0, -1.0]:
				var pe := modelo.posicao_repouso(_osso("foot", lado))
				var m := MalhaLowPoly.new()
				m.caixa(pe + Vector3(0.03 * lado, -0.05, 0.28), Vector3(0.26, 0.03, 0.46), Color(0.1, 0.55, 0.6), Vector3(4, 8 * lado, 0))
				_por(modelo, _osso("foot", lado), m)
				var p := _mao(modelo, lado)
				var g := MalhaLowPoly.new()
				g.caixa(p + Vector3(0.14 * lado, 0, 0), Vector3(0.28, 0.02, 0.26), Color(0.1, 0.55, 0.6))
				_por(modelo, _osso("hand", lado), g)
			var costas := MalhaLowPoly.new()
			for k in 6:
				costas.caixa(Vector3(0, 1.0 + k * 0.085, -0.2 - sin(k / 5.0 * PI) * 0.12), Vector3(0.035, 0.1, 0.12 + sin(k / 5.0 * PI) * 0.3), Color(0.12, 0.45, 0.5), Vector3(-18, 0, 0))
			for k in 4:
				costas.viga(Vector3(-0.2 + k * 0.13, 1.35, -0.16), Vector3(-0.32 + k * 0.2, 0.85, -0.26), Vector2(0.08, 0.03), Color(0.9, 0.2, 0.14) if k % 2 == 0 else Color(0.95, 0.94, 0.9))
			_por(modelo, "spine_03", costas)
			var oculos := MalhaLowPoly.new()
			oculos.caixa(Vector3(0, modelo.olhos.y, modelo.olhos.z + 0.01), Vector3(r.x * 2.1, 0.035, 0.05), PRETO)
			_por(modelo, "Head", oculos)
			for lado: float in [1.0, -1.0]:
				brilho.cilindro(Vector3(lado * r.x * 0.42, modelo.olhos.y, modelo.olhos.z + 0.035), 0.055, 0.03, 8, Color.WHITE, Vector3(90, 0, 0))
			_brilhar(modelo, "Head", brilho, Color(0.4, 0.95, 1.0))
		"vulto:1":
			# Já se dividindo: outras duas cabeças saem dos ombros, só o contorno e os olhos.
			var m := MalhaLowPoly.new()
			for lado: float in [1.0, -1.0]:
				var p := Vector3(lado * 0.3, 1.62, -0.04)
				m.viga(Vector3(lado * 0.12, 1.36, 0), p, Vector2(0.09, 0.09), dados.cor_secundaria)
				m.esfera(p, Vector3(0.11, 0.14, 0.12), dados.cor_principal.darkened(0.2), 7, 5)
				for olho: float in [-0.04, 0.04]:
					brilho.caixa(p + Vector3(olho, 0.02, 0.115), Vector3(0.04, 0.022, 0.015), Color.WHITE, Vector3(0, 0, 14 * lado))
			_por(modelo, "spine_03", m)
			_brilhar(modelo, "spine_03", brilho, dados.cor_detalhe)
			for lado: float in [1.0, -1.0]:
				var garras := MalhaLowPoly.new()
				var p := _mao(modelo, lado)
				for i in 4:
					var de := p + Vector3(0.08 * lado, 0, -0.045 + i * 0.03)
					garras.viga(de, de + Vector3(0.55 * lado, -0.14, 0.08 + i * 0.06), Vector2(0.028, 0.028), OSSO)
				_por(modelo, _osso("hand", lado), garras)
			var saia := MalhaLowPoly.new()
			for i in 8:
				var ang := TAU * i / 8.0
				saia.caixa(Vector3(sin(ang) * 0.2, 0.72, cos(ang) * 0.17), Vector3(0.14, 0.5, 0.02), Color(0.1, 0.08, 0.12), Vector3(0, rad_to_deg(ang), 0))
			_por(modelo, "pelvis", saia)


static func _brilhar(modelo: ModeloHumanoide, osso: String, m: MalhaLowPoly, cor: Color) -> void:
	modelo.adicionar_malha_no_osso(osso, m.construir(), Materiais.brilhante(cor, 3.0))


## Queixo caído além da conta: a boca escura e uma fileira de dentes tortos.
static func _boca_aberta(modelo: ModeloHumanoide, quanto: float) -> void:
	var r := modelo.cabeca.size * 0.5
	var em := Vector3(0, modelo.olhos.y - r.y * 0.72 * quanto, modelo.olhos.z + 0.012)
	var m := MalhaLowPoly.new()
	m.caixa(em, Vector3(r.x * 1.05, r.y * 0.62 * quanto, 0.03), PRETO)
	for k in 5:
		m.caixa(em + Vector3((k - 2) * r.x * 0.2, r.y * 0.22 * quanto, 0.018), Vector3(r.x * 0.15, 0.03 + 0.012 * (k % 2), 0.012), OSSO, Vector3(0, 0, (k % 3 - 1) * 9.0))
	m.caixa(em + Vector3(0, -r.y * 0.36 * quanto, 0.02), Vector3(r.x * 1.1, 0.035, 0.05), modelo.aparencia["pele"])
	modelo.adicionar_malha_no_osso("Head", m.construir())


## Sorriso de anúncio: a meia-lua escura com dentes grandes demais. Desenhado no plano XY, olhando para +Z.
static func _sorriso(m: MalhaLowPoly, em: Vector3, largo: float, alto: float, dentes: int) -> void:
	for k in dentes:
		var t := k / float(dentes - 1) * 2.0 - 1.0
		var y := (t * t - 0.45) * alto
		var altura := alto * (1.25 - 0.8 * t * t)
		m.caixa(em + Vector3(t * largo, y, 0), Vector3(largo * 2.3 / dentes, altura * 1.25, 0.012), Color(0.55, 0.05, 0.08), Vector3(0, 0, t * 26.0))
		m.caixa(em + Vector3(t * largo, y, 0.012), Vector3(largo * 1.75 / dentes, altura, 0.02), OSSO, Vector3(0, 0, t * 26.0))


# --- Corpos que não são mais de gente -------------------------------------------------------------------------
## Rosto pregado numa superfície que olha para `giro` (graus em Y): pele, olhos fundos e boca aberta.
static func _rosto(m: MalhaLowPoly, brilho: MalhaLowPoly, em: Vector3, tamanho: float, pele: Color, giro := 0.0, grito := 0.5) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(giro))
	var rot := Vector3(0, giro, 0)
	m.caixa(em, Vector3(0.74, 0.95, 0.12) * tamanho, pele, rot)
	m.caixa(em + b * Vector3(0, 0.02, 0.08) * tamanho, Vector3(0.12, 0.24, 0.1) * tamanho, pele.darkened(0.1), rot)
	for lado: float in [-1.0, 1.0]:
		m.caixa(em + b * Vector3(0.18 * lado, 0.17, 0.06) * tamanho, Vector3(0.24, 0.18, 0.03) * tamanho, pele.darkened(0.6), rot)
		m.caixa(em + b * Vector3(0.18 * lado, 0.3, 0.08) * tamanho, Vector3(0.28, 0.06, 0.05) * tamanho, pele.darkened(0.3), rot + Vector3(0, 0, -16.0 * lado))
		brilho.caixa(em + b * Vector3(0.18 * lado, 0.16, 0.085) * tamanho, Vector3(0.09, 0.08, 0.02) * tamanho, Color.WHITE, rot)
	m.caixa(em + b * Vector3(0, -0.26, 0.065) * tamanho, Vector3(0.36, 0.12 + 0.3 * grito, 0.03) * tamanho, PRETO, rot)
	for k in 3:
		m.caixa(em + b * Vector3(-0.1 + k * 0.1, -0.2 + 0.12 * grito, 0.085) * tamanho, Vector3(0.075, 0.08, 0.02) * tamanho, OSSO, rot)


static func _fechar_rig(rig: RigDeForma, junta: String, m: MalhaLowPoly, brilho: MalhaLowPoly, cor: Color) -> void:
	rig.anexar_malha(junta, m.construir(), Materiais.personagem())
	if not brilho.esta_vazia():
		rig.anexar_malha(junta, brilho.construir(), Materiais.brilhante(cor, 3.0))


## Rei do Trânsito, forma 3: carro torto de quatro patas com o rosto dele no para-brisa.
static func _carro(dados: DadosDoChefe) -> RigDeForma:
	var rig := RigDeForma.new("ModeloChefe")
	var lata := Color(0.62, 0.12, 0.08)
	rig.adicionar_junta("quadril", "", Vector3(0, 0.78, 0))
	rig.adicionar_junta("tronco", "quadril", Vector3.ZERO)
	var m := MalhaLowPoly.new()
	var b := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0, 0.0), Vector3(0.96, 0.34, 1.9), lata, Vector3(0, 0, 3))
	m.caixa(Vector3(0.02, 0.2, 0.72), Vector3(0.9, 0.1, 0.55), Color(0.2, 0.3, 0.58), Vector3(-9, 4, 5))
	m.caixa(Vector3(-0.03, 0.36, -0.16), Vector3(0.8, 0.44, 0.95), lata.darkened(0.15), Vector3(0, 0, -5))
	m.caixa(Vector3(-0.05, 0.6, -0.18), Vector3(0.7, 0.05, 0.8), Color(0.78, 0.74, 0.62), Vector3(0, 0, -5))
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.42 - 0.03, 0.38, -0.12), Vector3(0.03, 0.26, 0.6), Color(0.12, 0.16, 0.2))
		b.cilindro(Vector3(lado * 0.33, 0.04, 0.94), 0.12, 0.05, 9, Color.WHITE, Vector3(90, 0, 0))
		m.tubo(Vector3(lado * 0.33, 0.04, 0.93), 0.16, 0.11, 0.06, 9, METAL, Vector3(90, 0, 0))
	# Grade do motor em forma de boca, com o para-choque caído fazendo de queixo.
	m.caixa(Vector3(0, -0.06, 0.96), Vector3(0.42, 0.2, 0.03), PRETO)
	for k in 5:
		m.caixa(Vector3(-0.16 + k * 0.08, -0.05, 0.985), Vector3(0.05, 0.17 - 0.03 * (k % 2), 0.02), OSSO, Vector3(0, 0, (k % 3 - 1) * 8.0))
	m.caixa(Vector3(0, -0.25, 0.98), Vector3(1.02, 0.09, 0.1), METAL, Vector3(0, 0, 7))
	_rosto(m, b, Vector3(-0.02, 0.4, 0.32), 0.52, Color(0.52, 0.56, 0.4), 0.0, 0.8)
	m.cilindro(Vector3(0.25, 0.6, -0.3), 0.13, 0.32, 8, Color(1.0, 0.45, 0.05), Vector3(0, 0, -12), 0.02)
	m.cilindro(Vector3(-0.34, 0.1, -0.95), 0.05, 0.35, 6, METAL_ESCURO, Vector3(-70, 0, 0))
	_fechar_rig(rig, "tronco", m, b, Color(1.0, 0.9, 0.6))
	for i in 4:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var frente := 1.0 if i < 2 else -1.0
		var p := MalhaLowPoly.new()
		var joelho := Vector3(lado * 0.34, 0.12, frente * 0.12)
		var pe := Vector3(lado * 0.42, -0.62, frente * 0.2)
		p.viga(Vector3.ZERO, joelho, Vector2(0.15, 0.15), METAL_ESCURO)
		p.viga(joelho, pe, Vector2(0.11, 0.11), METAL)
		p.esfera(joelho, Vector3.ONE * 0.11, lata.darkened(0.2), 6, 4)
		p.cilindro(pe + Vector3(-0.06, 0, 0), 0.2, 0.12, 10, Color(0.08, 0.08, 0.09), Vector3(0, 0, 90))
		p.cilindro(pe + Vector3(-0.065, 0, 0), 0.1, 0.13, 7, METAL, Vector3(0, 0, 90))
		rig.adicionar_junta("pata_%d" % i, "tronco", Vector3(lado * 0.42, -0.05, frente * 0.66), p.construir(), Materiais.personagem())
	rig.centro_de_giro = 0.0
	return rig


## Mãe do Metrô, forma 2: a barriga caiu. Tronco fino, cabeça solta e seis patas compridas demais.
static func _mae_leve(dados: DadosDoChefe) -> RigDeForma:
	var rig := RigDeForma.new("ModeloChefe")
	var c1 := dados.cor_principal
	rig.adicionar_junta("quadril", "", Vector3(0, 1.5, 0))
	var m := MalhaLowPoly.new()
	var b := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0, -0.05), Vector3(0.36, 0.3, 0.5), c1)
	for k in 6:  # restos da barriga, pendurados atrás
		var a := lerpf(-1.1, 1.1, k / 5.0)
		m.viga(Vector3(sin(a) * 0.14, 0.02, -0.28), Vector3(sin(a) * 0.34, -0.4 - 0.12 * (k % 2), -0.62), Vector2(0.11, 0.03), c1.darkened(0.15 * (k % 2)))
	_fechar_rig(rig, "quadril", m, b, dados.cor_detalhe)
	var t := MalhaLowPoly.new()
	t.viga(Vector3.ZERO, Vector3(0, 0.75, 0.2), Vector2(0.24, 0.2), c1.lightened(0.08))
	for k in 4:
		t.caixa(Vector3(0, 0.16 + k * 0.15, 0.13 + k * 0.045), Vector3(0.36 - k * 0.02, 0.05, 0.16), c1.lightened(0.18))
	t.viga(Vector3(0, 0.75, 0.2), Vector3(0, 1.05, 0.42), Vector2(0.1, 0.1), c1.lightened(0.1))
	_rosto(t, b, Vector3(0, 1.2, 0.5), 0.46, Color(0.68, 0.58, 0.56), 0.0, 1.0)
	for k in 7:
		t.viga(Vector3(-0.15 + k * 0.05, 1.4, 0.44), Vector3(-0.32 + k * 0.105, 0.85 + 0.12 * (k % 2), 0.24), Vector2(0.06, 0.03), Color(0.1, 0.08, 0.1))
	rig.adicionar_junta("tronco", "quadril", Vector3(0, 0.1, 0.1))
	_fechar_rig(rig, "tronco", t, b, dados.cor_detalhe)
	for lado: float in [1.0, -1.0]:
		var br := MalhaLowPoly.new()
		br.viga(Vector3.ZERO, Vector3(lado * 0.08, -0.6, 0.12), Vector2(0.09, 0.09), c1.lightened(0.08))
		br.viga(Vector3(lado * 0.08, -0.6, 0.12), Vector3(0, -1.2, 0.36), Vector2(0.07, 0.07), c1.lightened(0.08))
		for d in 3:
			br.viga(Vector3(0, -1.18, 0.36), Vector3((d - 1) * 0.1, -1.5, 0.5), Vector2(0.03, 0.03), OSSO)
		rig.adicionar_junta("braco_e" if lado > 0.0 else "braco_d", "tronco", Vector3(lado * 0.24, 0.66, 0.2), br.construir(), Materiais.personagem())
	for i in 6:
		var lado := 1.0 if i < 3 else -1.0
		var k := i % 3
		var p := MalhaLowPoly.new()
		var z := (1 - k) * 0.55
		p.viga(Vector3.ZERO, Vector3(lado * 0.85, 0.95, z * 0.7), Vector2(0.075, 0.075), dados.cor_secundaria.lightened(0.08))
		p.viga(Vector3(lado * 0.85, 0.95, z * 0.7), Vector3(lado * 1.75, -1.5, z * 1.6), Vector2(0.06, 0.06), dados.cor_secundaria)
		p.esfera(Vector3(lado * 0.85, 0.95, z * 0.7), Vector3.ONE * 0.08, dados.cor_detalhe.darkened(0.3), 5, 3)
		rig.adicionar_junta("pata_%d" % i, "quadril", Vector3(lado * 0.16, 0, 0.14 - k * 0.16), p.construir(), Materiais.personagem())
	return rig


## Um vagão vivo: lata do metrô, janela com rosto e pernas dobradas embaixo. Centro no chão, frente em +Z.
static func _lataria(m: MalhaLowPoly, b: MalhaLowPoly, comprido: float, semente: int) -> void:
	var lata := Color(0.55, 0.57, 0.6)
	m.caixa(Vector3(0, 0.95, 0), Vector3(1.0, 1.1, comprido), lata, Vector3.ZERO, Color(0.35, 0.36, 0.4))
	m.caixa(Vector3(0, 0.66, 0), Vector3(1.03, 0.16, comprido * 1.005), Color(0.75, 0.15, 0.13))
	m.caixa(Vector3(0, 0.36, 0), Vector3(0.8, 0.14, comprido * 0.92), METAL_ESCURO)
	var n := maxi(int(comprido / 0.62), 2)
	for lado: float in [-1.0, 1.0]:
		for i in n:
			var z := (i - (n - 1) * 0.5) * comprido / n
			m.caixa(Vector3(lado * 0.5, 1.12, z), Vector3(0.04, 0.46, comprido / n * 0.74), Color(0.07, 0.08, 0.1))
			if (i + semente) % 2 == 0 or n <= 2:
				_rosto(m, b, Vector3(lado * 0.5, 1.1, z), 0.4, Color(0.6, 0.55, 0.5).lerp(Color(0.42, 0.5, 0.42), fmod(semente * 0.37 + i * 0.4, 1.0)), 90.0 * lado, 0.3 + 0.35 * ((i + semente) % 3))


static func vagao(dados: DadosDoChefe, i: int) -> Mesh:
	var m := MalhaLowPoly.new()
	var b := MalhaLowPoly.new()
	_lataria(m, b, 1.65, i)
	for lado: float in [-1.0, 1.0]:
		for z: float in [-0.5, 0.5]:
			m.viga(Vector3(lado * 0.4, 0.4, z), Vector3(lado * 0.8, 0.5, z + 0.1), Vector2(0.09, 0.09), dados.cor_principal)
			m.viga(Vector3(lado * 0.8, 0.5, z + 0.1), Vector3(lado * 0.85, 0.0, z - 0.05), Vector2(0.07, 0.07), dados.cor_principal.darkened(0.2))
	var malha := m.construir(Materiais.personagem())
	var acesa := b.construir(Materiais.brilhante(dados.cor_detalhe, 3.0))
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, acesa.surface_get_arrays(0))
	malha.surface_set_material(malha.get_surface_count() - 1, Materiais.brilhante(dados.cor_detalhe, 3.0))
	return malha


## Mãe do Metrô, forma 3: esticou até virar trem. A cara dela é a frente, com os faróis no lugar dos olhos.
static func _mae_vagao(dados: DadosDoChefe) -> RigDeForma:
	var rig := RigDeForma.new("ModeloChefe")
	rig.adicionar_junta("quadril", "", Vector3(0, 0.35, 0))
	rig.adicionar_junta("tronco", "quadril", Vector3.ZERO)
	var m := MalhaLowPoly.new()
	var b := MalhaLowPoly.new()
	_lataria(m, b, 2.5, 0)
	var pele := Color(0.68, 0.58, 0.56)
	m.caixa(Vector3(0, 0.98, 1.27), Vector3(0.92, 1.04, 0.14), pele)
	m.caixa(Vector3(0, 1.0, 1.36), Vector3(0.14, 0.26, 0.1), pele.darkened(0.12))
	for lado: float in [-1.0, 1.0]:
		m.tubo(Vector3(lado * 0.25, 1.17, 1.33), 0.17, 0.12, 0.06, 10, pele.darkened(0.45), Vector3(90, 0, 0))
		b.cilindro(Vector3(lado * 0.25, 1.17, 1.335), 0.115, 0.05, 10, Color.WHITE, Vector3(90, 0, 0))
	m.caixa(Vector3(0, 0.68, 1.345), Vector3(0.66, 0.34, 0.03), PRETO)
	for k in 7:
		m.caixa(Vector3(-0.27 + k * 0.09, 0.8 - 0.012 * absf(k - 3), 1.37), Vector3(0.07, 0.12, 0.02), OSSO, Vector3(0, 0, (k % 3 - 1) * 7.0))
		m.caixa(Vector3(-0.27 + k * 0.09, 0.55, 1.37), Vector3(0.07, 0.09, 0.02), OSSO.darkened(0.1), Vector3(0, 0, (k % 2) * 9.0))
	for k in 9:
		m.viga(Vector3(-0.44 + k * 0.11, 1.5, 1.2), Vector3(-0.6 + k * 0.15, 1.15 + 0.15 * (k % 2), 0.55), Vector2(0.1, 0.04), Color(0.1, 0.08, 0.1))
	_fechar_rig(rig, "tronco", m, b, Color(1.0, 0.85, 0.5))
	for i in 6:
		var lado := 1.0 if i < 3 else -1.0
		var p := MalhaLowPoly.new()
		p.viga(Vector3.ZERO, Vector3(lado * 0.42, 0.28, 0), Vector2(0.12, 0.12), dados.cor_principal)
		p.viga(Vector3(lado * 0.42, 0.28, 0), Vector3(lado * 0.6, -0.68, 0.05), Vector2(0.09, 0.09), dados.cor_principal.darkened(0.2))
		rig.adicionar_junta("pata_%d" % i, "quadril", Vector3(lado * 0.42, 0.35, 0.85 - (i % 3) * 0.8), p.construir(), Materiais.personagem())
	return rig


## A Prensa, forma 3: a máquina engoliu o homem. Quatro colunas, o bloco que sobe e desce e o rosto dele no meio.
static func _maquina(dados: DadosDoChefe) -> RigDeForma:
	var rig := RigDeForma.new("ModeloChefe")
	var tinta := dados.cor_detalhe
	rig.adicionar_junta("quadril", "", Vector3(0, 0.45, 0))
	rig.adicionar_junta("tronco", "quadril", Vector3.ZERO)
	var m := MalhaLowPoly.new()
	var b := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.1, 0), Vector3(1.25, 0.3, 0.95), METAL_ESCURO, Vector3.ZERO, tinta)
	m.caixa(Vector3(0, 1.72, 0), Vector3(1.25, 0.24, 0.95), tinta, Vector3.ZERO, METAL_ESCURO)
	for i in 6:
		m.caixa(Vector3(-0.52 + i * 0.21, 1.72, 0.48), Vector3(0.09, 0.24, 0.015), PRETO, Vector3(0, 0, 24))
	for x: float in [-0.52, 0.52]:
		for z: float in [-0.36, 0.36]:
			m.cilindro(Vector3(x, 0.2, z), 0.055, 1.45, 7, METAL)
	# O homem: rosto e um pedaço do macacão, presos no meio das colunas.
	_rosto(m, b, Vector3(0, 0.82, 0.2), 0.62, Color(0.55, 0.6, 0.42), 0.0, 0.9)
	m.caixa(Vector3(0, 0.42, 0.08), Vector3(0.78, 0.4, 0.4), dados.cor_secundaria)
	for k in 4:
		m.viga(Vector3(-0.45 + k * 0.3, 0.3, 0.2), Vector3(-0.32 + k * 0.21, 0.98, 0.1), Vector2(0.05, 0.05), Color(0.14, 0.14, 0.16))
	for k in 3:
		m.cilindro(Vector3(-0.3 + k * 0.3, 1.82, -0.25), 0.08, 0.35 + 0.12 * (k % 2), 7, METAL_ESCURO)
	b.caixa(Vector3(0, 1.72, 0.5), Vector3(0.24, 0.1, 0.02), Color.WHITE)
	_fechar_rig(rig, "tronco", m, b, Color(1.0, 0.55, 0.1))
	var bloco := MalhaLowPoly.new()
	bloco.caixa(Vector3.ZERO, Vector3(0.94, 0.2, 0.8), METAL, Vector3.ZERO, METAL_ESCURO)
	bloco.cilindro(Vector3(0, 0.1, 0), 0.12, 0.35, 8, Color(0.8, 0.8, 0.84))
	rig.adicionar_junta("bloco", "tronco", Vector3(0, 1.4, 0), bloco.construir(), Materiais.personagem())
	for lado: float in [1.0, -1.0]:
		var br := MalhaLowPoly.new()
		br.esfera(Vector3.ZERO, Vector3.ONE * 0.2, METAL_ESCURO, 7, 4)
		br.viga(Vector3.ZERO, Vector3(lado * 0.3, -0.5, 0.1), Vector2(0.17, 0.17), tinta)
		br.viga(Vector3(lado * 0.3, -0.5, 0.1), Vector3(lado * 0.26, -0.95, 0.4), Vector2(0.12, 0.12), METAL)
		br.caixa(Vector3(lado * 0.26, -1.05, 0.46), Vector3(0.36, 0.24, 0.36), METAL_ESCURO, Vector3(20, 0, 0))
		rig.adicionar_junta("braco_e" if lado > 0.0 else "braco_d", "tronco", Vector3(lado * 0.72, 1.45, 0.05), br.construir(), Materiais.personagem())
	for i in 4:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var frente := 1.0 if i < 2 else -1.0
		var p := MalhaLowPoly.new()
		p.viga(Vector3.ZERO, Vector3(lado * 0.12, -0.36, frente * 0.06), Vector2(0.18, 0.18), METAL)
		p.caixa(Vector3(lado * 0.13, -0.39, frente * 0.08), Vector3(0.34, 0.12, 0.38), METAL_ESCURO)
		rig.adicionar_junta("pata_%d" % i, "quadril", Vector3(lado * 0.5, 0.0, frente * 0.32), p.construir(), Materiais.personagem())
	return rig


## A boca do cartaz, deitada no chão com raio 1: o golpe a escala até o tamanho do aviso.
static func boca_do_cartaz() -> Mesh:
	var m := MalhaLowPoly.new()
	for i in 16:
		var a0 := TAU * i / 16.0
		var a1 := TAU * (i + 1) / 16.0
		var p0 := Vector3(cos(a0), 0, sin(a0))
		var p1 := Vector3(cos(a1), 0, sin(a1))
		m.quad(p0, p1, p1 * 0.86 + Vector3(0, 0.12, 0), p0 * 0.86 + Vector3(0, 0.12, 0), Color(0.85, 0.1, 0.14), Vector3.UP)
		m.quad(p0 * 0.86 + Vector3(0, 0.02, 0), p1 * 0.86 + Vector3(0, 0.02, 0), p1 * 0.05, p0 * 0.05, Color(0.2, 0.01, 0.03), Vector3.UP)
		var meio := (p0 + p1).normalized()
		m.viga(meio * 0.84 + Vector3(0, 0.08, 0), meio * 0.56 + Vector3(0, 0.34, 0), Vector2(0.24, 0.07), OSSO if i % 2 == 0 else OSSO.darkened(0.08))
	return m.construir(Materiais.personagem())
