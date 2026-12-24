class_name ConstrutorDeChefes
## Modelos dos chefes e minichefes. Os humanoides são ModeloHumanoide gigantes (mesmo corpo
## dos zumbis, com roupa, adereços e arma próprios): Zelador (vassoura gigante), Rei do
## Trânsito (portas de carro, cone e placa de PARE), A Prensa (máscara de solda e braço
## hidráulico), Pro Morto (em cima de um skate gigante), Açougueiro (avental e cutelo),
## Inchado (barriga tóxica), Brutamontes (segurança de punhos enormes) e Vulto (garras).
## O Salva-Vidas (regata, apito e boia nas costas) mora no Glub Park. A Mãe do Metrô (aranha de seis
## patas) é um RigProcedural e o Glubão, um RigDoGlubao (infla e murcha).
## Os dois tipos expõem raiz, aplicar(), definir_flash() e definir_tinta().
## Além dos adereços próprios, cada chefe humanoide veste o LUGAR em que luta (id_fase):
## chapéu e avental de pizzaiolo, quepe e colete do metrô, máscara e tanque da usina ou
## brasas e entulho do Marco Zero.


## `forma` 0 é o corpo de sempre; da segunda em diante quem monta é o ConstrutorDeFormas.
static func construir(dados: DadosDoChefe, id_fase := "", forma := 0) -> Object:
	if forma > 0:
		return ConstrutorDeFormas.construir(dados, id_fase, forma)
	if dados.modelo == "mae_do_metro":
		var rig := RigProcedural.new("ModeloChefe")
		_aranha(rig, dados.cor_principal, dados.cor_secundaria, dados.cor_detalhe)
		rig.raiz.scale = Vector3.ONE * dados.escala
		return rig
	if dados.modelo == "glubao":
		var inflavel := RigDoGlubao.new(dados.cor_principal, dados.cor_secundaria, dados.cor_detalhe)
		inflavel.raiz.scale = Vector3.ONE * dados.escala
		return inflavel
	var modelo := ModeloHumanoide.criar(aparencia(dados))
	modelo.name = "ModeloChefe"
	_aderecos(modelo, dados)
	acessorios_do_lugar(modelo, dados, id_fase)
	return modelo


## Roupa do lugar por cima do chefe. Quem já tem algo na cabeça (cone, máscara de solda, boné)
## não ganha chapéu, só o resto.
static func acessorios_do_lugar(modelo: ModeloHumanoide, dados: DadosDoChefe, id_fase: String) -> void:
	var c := modelo.cabeca.get_center()
	var topo := modelo.cabeca.end.y
	var r := modelo.cabeca.size * 0.5
	var tem_chapeu := dados.modelo in ["rei_do_transito", "a_prensa", "pro_morto"]
	var cabeca := MalhaLowPoly.new()
	var tronco := MalhaLowPoly.new()
	var brilho := MalhaLowPoly.new()
	var brilho_cabeca := MalhaLowPoly.new()
	var cor_brilho := Color(1.0, 0.5, 0.1)
	match id_fase:
		"pizzaria":
			if not tem_chapeu:
				cabeca.cilindro(Vector3(0, topo - 0.03, c.z), r.x * 0.95, 0.2, 8, Color(0.96, 0.95, 0.9))
				cabeca.esfera(Vector3(0, topo + 0.24, c.z), Vector3(r.x * 1.25, r.y * 0.5, r.z * 1.25), Color(0.98, 0.97, 0.93), 8, 3)
			# Avental xadrez vermelho e branco, manchado de molho.
			for i in 4:
				for k in 3:
					var cor := Color(0.85, 0.12, 0.1) if (i + k) % 2 == 0 else Color(0.95, 0.93, 0.88)
					tronco.caixa(Vector3(-0.12 + k * 0.12, 1.22 - i * 0.12, 0.17), Vector3(0.12, 0.12, 0.02), cor)
			tronco.caixa(Vector3(0.06, 1.05, 0.185), Vector3(0.1, 0.08, 0.01), Color(0.6, 0.08, 0.05))
		"metro":
			if not tem_chapeu:
				cabeca.cilindro(Vector3(0, topo - 0.05, c.z), r.x * 1.12, 0.12, 8, Color(0.12, 0.18, 0.4))
				cabeca.caixa(Vector3(0, topo - 0.03, c.z + r.z * 1.1), Vector3(r.x * 1.6, 0.03, r.z * 0.9), Color(0.08, 0.08, 0.1), Vector3(-10, 0, 0))
				cabeca.caixa(Vector3(0, topo + 0.03, c.z + r.z * 0.95), Vector3(0.08, 0.06, 0.02), Color(0.95, 0.8, 0.2))
			# Colete refletivo laranja com faixas prateadas.
			tronco.caixa(Vector3(0, 1.2, 0.0), Vector3(0.44, 0.42, 0.34), Color(1.0, 0.45, 0.08))
			brilho.caixa(Vector3(0, 1.26, 0.172), Vector3(0.44, 0.04, 0.01), Color.WHITE)
			brilho.caixa(Vector3(0, 1.12, 0.172), Vector3(0.44, 0.04, 0.01), Color.WHITE)
			cor_brilho = Color(0.85, 0.9, 0.95)
		"glub_park":
			# Touca de natação, protetor branco no nariz e a boia de patinho na cintura.
			if not tem_chapeu:
				cabeca.esfera(Vector3(0, topo - r.y * 0.55, c.z), Vector3(r.x * 1.12, r.y * 0.72, r.z * 1.12), Color(0.94, 0.5, 0.4), 9, 4)
			cabeca.caixa(Vector3(0, modelo.olhos.y - 0.055, modelo.olhos.z + 0.045), Vector3(0.06, 0.03, 0.03), Color(0.97, 0.97, 0.95))
			if dados.modelo != "salva_vidas":
				tronco.tubo(Vector3(0, 0.92, 0), 0.36, 0.2, 0.13, 10, Color(0.97, 0.8, 0.25))
				tronco.esfera(Vector3(0, 1.12, 0.34), Vector3(0.1, 0.1, 0.1), Color(0.97, 0.8, 0.25), 6, 4)
				tronco.caixa(Vector3(0, 1.1, 0.45), Vector3(0.09, 0.03, 0.07), Color(0.95, 0.5, 0.15))
		"usina":
			# Máscara de gás com filtro e tanque nas costas; manchas verdes brilhando.
			cabeca.caixa(Vector3(0, modelo.olhos.y - 0.06, modelo.olhos.z + 0.04), Vector3(r.x * 1.5, r.y * 0.9, 0.08), Color(0.15, 0.15, 0.16))
			cabeca.cilindro(Vector3(0, modelo.olhos.y - 0.12, modelo.olhos.z + 0.12), 0.06, 0.1, 6, Color(0.3, 0.3, 0.3), Vector3(90, 0, 0))
			for lado: float in [-1.0, 1.0]:
				brilho_cabeca.caixa(Vector3(lado * r.x * 0.42, modelo.olhos.y, modelo.olhos.z + 0.07), Vector3(0.08, 0.06, 0.02), Color.WHITE)
			tronco.cilindro(Vector3(0, 1.0, -0.22), 0.12, 0.5, 8, Color(0.95, 0.8, 0.1))
			tronco.caixa(Vector3(0, 1.25, -0.22), Vector3(0.16, 0.06, 0.16), Color(0.2, 0.2, 0.2))
			for i in 4:
				brilho.caixa(Vector3(randf_range(-0.18, 0.18), randf_range(0.9, 1.35), 0.17), Vector3(0.07, 0.05, 0.01), Color.WHITE)
			cor_brilho = Color(0.5, 1.0, 0.2)
		"marco_zero":
			# Queimado: rachaduras em brasa e pedaços de entulho grudados.
			for i in 7:
				brilho.caixa(Vector3(randf_range(-0.2, 0.2), randf_range(0.85, 1.4), 0.17), Vector3(randf_range(0.04, 0.12), 0.02, 0.01),
					Color.WHITE, Vector3(0, 0, randf_range(-40, 40)))
			for i in 3:
				tronco.caixa(Vector3(randf_range(-0.22, 0.22), randf_range(1.35, 1.5), randf_range(-0.1, 0.1)),
					Vector3(0.1, 0.08, 0.09), Color(0.45, 0.42, 0.4), Vector3(randf_range(-30, 30), randf_range(0, 90), 0))
		_:
			return
	if not cabeca.esta_vazia():
		modelo.adicionar_malha_no_osso("Head", cabeca.construir())
	if not tronco.esta_vazia():
		modelo.adicionar_malha_no_osso("spine_03", tronco.construir())
	_brilho(modelo, "spine_03", brilho, cor_brilho)
	_brilho(modelo, "Head", brilho_cabeca, cor_brilho)


## Clipe de locomoção de cada chefe humanoide.
static func clipe_andar(dados: DadosDoChefe, forma := 0) -> StringName:
	if forma > 0:
		return ConstrutorDeFormas.clipe_andar(dados, forma)
	match dados.modelo:
		"vulto":
			return &"agachado_andar"
		"brutamontes", "rei_do_transito":
			return &"andar_carregando"
		"inchado", "acougueiro", "salva_vidas":
			return &"zumbi_andar"
		"pro_morto":
			return &"parado"
	return &"andar"


static func aparencia(dados: DadosDoChefe) -> Dictionary:
	var c1 := dados.cor_principal
	var c2 := dados.cor_secundaria
	var c3 := dados.cor_detalhe
	var a := ModeloHumanoide.aparencia_padrao()
	a["pele"] = c1.lerp(Color(0.5, 0.62, 0.42), 0.45)
	a["zumbi"] = 0.85
	a["rasgos"] = 0.55
	a["sujeira"] = 0.7
	a["semente"] = float(hash(dados.id) % 997)
	a["olhos"] = c3.lerp(Color(1, 1, 0.6), 0.3)
	a["brilho_olhos"] = 2.2
	a["gosma"] = Color(0.45, 0.95, 0.2)
	a["camisa"] = c2
	a["calca"] = c2.darkened(0.25)
	a["detalhe"] = c3
	a["detalhe2"] = Color(0.12, 0.12, 0.12)
	a["tenis"] = Color(0.15, 0.12, 0.1)
	a["sola"] = Color(0.1, 0.1, 0.1)
	a["cabelo"] = ""
	a["escala"] = dados.escala
	match dados.modelo:
		"salva_vidas":
			a["pele"] = c1
			a["zumbi"] = 0.6
			a["camisa"] = Color(0.95, 0.78, 0.25)
			a["tipo_manga"] = 1
			a["estampa_camisa"] = 1
			a["detalhe"] = c2
			a["calca"] = c2
			a["tipo_calca"] = 1
			a["tenis"] = Color(0.3, 0.3, 0.32)
			a["cabelo"] = "Hair_SimpleParted"
			a["cor_cabelo"] = Color(0.9, 0.78, 0.35)
			a["barba"] = false
			a["detalhe2"] = Color(0.05, 0.05, 0.06)
			a["acessorios"] = ["oculos", "corrente"]
		"zelador":
			a["camisa"] = c2
			a["calca"] = c2
			a["tipo_manga"] = 2
			a["estampa_camisa"] = 0
			a["estampa_calca"] = 2
			a["cabelo"] = "Hair_Buzzed"
			a["cor_cabelo"] = Color(0.6, 0.58, 0.55)
			a["barba"] = true
			a["altura_tenis"] = 0.25
			a["acessorios"] = ["bone"]
		"rei_do_transito":
			a["camisa"] = Color(0.95, 0.5, 0.08)
			a["manga"] = Color(0.2, 0.22, 0.28)
			a["calca"] = Color(0.18, 0.2, 0.26)
			a["tipo_manga"] = 3
			a["estampa_camisa"] = 4
			a["estampa_calca"] = 3
			a["detalhe"] = Color(0.95, 0.95, 0.9)
			a["luvas"] = true
			a["altura_tenis"] = 0.3
		"a_prensa":
			a["camisa"] = c2
			a["tipo_manga"] = 3
			a["estampa_camisa"] = 4
			a["estampa_calca"] = 2
			a["luvas"] = true
			a["detalhe2"] = Color(0.3, 0.22, 0.12)
			a["altura_tenis"] = 0.32
			a["acessorios"] = ["placas"]
		"pro_morto":
			a["camisa"] = c2
			a["tipo_manga"] = 3
			a["estampa_camisa"] = 3
			a["calca"] = Color(0.25, 0.3, 0.45)
			a["tipo_calca"] = 2
			a["estampa_calca"] = 1
			a["tenis"] = Color(0.9, 0.88, 0.85)
			a["cabelo"] = "Hair_Long"
			a["cor_cabelo"] = Color(0.12, 0.1, 0.08)
			a["acessorios"] = ["bone_tras", "joelheira_e", "joelheira_d"]
		"acougueiro":
			a["camisa"] = Color(0.88, 0.86, 0.82)
			a["tipo_manga"] = 2
			a["estampa_camisa"] = 0
			a["calca"] = Color(0.3, 0.3, 0.32)
			a["detalhe"] = Color(0.92, 0.92, 0.9)
			a["barba"] = true
			a["cor_cabelo"] = Color(0.2, 0.12, 0.08)
			a["altura_tenis"] = 0.3
			a["acessorios"] = ["gorro"]
		"inchado":
			a["camisa"] = a["pele"]
			a["tipo_manga"] = 0
			a["calca"] = c2
			a["tipo_calca"] = 1
			a["estampa_calca"] = 1
			a["rasgos"] = 0.9
			a["gosma"] = c3
			a["acessorios"] = ["pustulas"]
		"brutamontes":
			a["camisa"] = Color(0.08, 0.08, 0.1)
			a["calca"] = Color(0.1, 0.1, 0.12)
			a["tipo_manga"] = 2
			a["estampa_camisa"] = 2
			a["detalhe"] = Color(0.95, 0.85, 0.2)
			a["cabelo"] = "Hair_Buzzed"
			a["cor_cabelo"] = Color(0.08, 0.06, 0.05)
			a["acessorios"] = ["oculos", "corrente"]
			a["detalhe2"] = Color(0.05, 0.05, 0.05)
		"vulto":
			a["corpo"] = "feminino"
			a["pele"] = Color(0.42, 0.38, 0.5)
			a["camisa"] = c2
			a["calca"] = c2
			a["tipo_manga"] = 4
			a["rasgos"] = 1.0
			a["cabelo"] = "Hair_Long"
			a["cor_cabelo"] = Color(0.05, 0.04, 0.06)
			a["olhos"] = c3
			a["brilho_olhos"] = 4.0
			a["gosma"] = c3
			a["tenis"] = Color(0.05, 0.05, 0.05)
	return a


## Adereços grandes de cada chefe, desenhados em coordenadas do corpo em repouso (pose T:
## braços abertos, mão direita em x≈-0,71, y≈1,46; armas apontam para +Z).
static func _aderecos(modelo: ModeloHumanoide, dados: DadosDoChefe) -> void:
	var c3 := dados.cor_detalhe
	var mao := modelo.posicao_repouso("hand_r") + Vector3(-0.08, -0.01, 0.02)
	var c := modelo.cabeca.get_center()
	var topo := modelo.cabeca.end.y
	var r := modelo.cabeca.size * 0.5
	var madeira := Color(0.45, 0.3, 0.15)
	var metal := Color(0.7, 0.7, 0.74)
	var brilho := MalhaLowPoly.new()
	var cor_brilho := c3
	match dados.modelo:
		"salva_vidas":
			var boia := MalhaLowPoly.new()
			# Boia vermelha e branca atravessada nas costas.
			for i in 12:
				var a0 := TAU * i / 12.0
				var a1 := TAU * (i + 1) / 12.0
				boia.viga(Vector3(cos(a0) * 0.36, 1.18 + sin(a0) * 0.36, -0.26), Vector3(cos(a1) * 0.36, 1.18 + sin(a1) * 0.36, -0.26), Vector2(0.15, 0.15),
					Color(0.9, 0.2, 0.14) if i % 3 != 0 else Color(0.95, 0.94, 0.9))
			boia.esfera(Vector3(0, 1.0, 0.12), Vector3(0.25, 0.2, 0.17), Color(0.95, 0.78, 0.25), 8, 5)
			modelo.adicionar_malha_no_osso("spine_03", boia.construir())
			var apito := MalhaLowPoly.new()
			apito.caixa(Vector3(0, modelo.olhos.y - 0.13, modelo.olhos.z + 0.07), Vector3(0.05, 0.04, 0.1), Color(0.95, 0.8, 0.15))
			apito.cilindro(Vector3(0, modelo.olhos.y - 0.13, modelo.olhos.z + 0.12), 0.035, 0.05, 7, Color(0.95, 0.8, 0.15), Vector3(0, 0, 90))
			modelo.adicionar_malha_no_osso("Head", apito.construir())
		"zelador":
			var vassoura := MalhaLowPoly.new()
			vassoura.cilindro(mao + Vector3(0, 0, -0.25), 0.035, 1.9, 6, madeira, Vector3(90, 0, 0))
			vassoura.caixa(mao + Vector3(0, -0.02, 1.62), Vector3(0.95, 0.14, 0.16), Color(0.25, 0.2, 0.15))
			vassoura.caixa(mao + Vector3(0, -0.14, 1.62), Vector3(0.9, 0.14, 0.12), Color(0.85, 0.7, 0.3))
			modelo.adicionar_malha_no_osso("hand_r", vassoura.construir())
			var cracha := MalhaLowPoly.new()
			cracha.caixa(Vector3(0.1, 1.3, 0.16), Vector3(0.09, 0.06, 0.01), Color(0.92, 0.92, 0.88), Vector3(-12, 0, 0))
			modelo.adicionar_malha_no_osso("spine_03", cracha.construir())
		"rei_do_transito":
			var cone := MalhaLowPoly.new()
			cone.cilindro(Vector3(0, topo - 0.04, c.z), r.x * 1.25, 0.42, 8, Color(1.0, 0.45, 0.05), Vector3.ZERO, 0.02)
			cone.cilindro(Vector3(0, topo + 0.1, c.z), r.x * 0.82, 0.06, 8, Color(0.95, 0.95, 0.9), Vector3.ZERO, r.x * 0.68)
			cone.caixa(Vector3(0, topo - 0.05, c.z), Vector3(r.x * 3.2, 0.03, r.z * 3.0), Color(1.0, 0.45, 0.05))
			modelo.adicionar_malha_no_osso("Head", cone.construir())
			for lado in [1.0, -1.0]:
				var porta := MalhaLowPoly.new()
				var cor_porta := Color(0.65, 0.1, 0.08) if lado > 0 else Color(0.2, 0.3, 0.58)
				porta.caixa(Vector3(0.3 * lado, 1.56, -0.02), Vector3(0.42, 0.06, 0.55), cor_porta, Vector3(0, 0, 14.0 * lado))
				porta.caixa(Vector3(0.3 * lado, 1.6, 0.08), Vector3(0.3, 0.02, 0.22), Color(0.6, 0.75, 0.85), Vector3(0, 0, 14.0 * lado))
				modelo.adicionar_malha_no_osso("upperarm_l" if lado > 0 else "upperarm_r", porta.construir())
			var capo := MalhaLowPoly.new()
			capo.caixa(Vector3(0, 1.3, -0.2), Vector3(0.55, 0.55, 0.06), Color(0.3, 0.3, 0.32), Vector3(-8, 0, 0))
			capo.caixa(Vector3(0, 1.45, -0.235), Vector3(0.4, 0.06, 0.02), metal)
			modelo.adicionar_malha_no_osso("spine_03", capo.construir())
			var placa := MalhaLowPoly.new()
			placa.cilindro(mao + Vector3(0, 0, -0.2), 0.03, 1.7, 6, metal, Vector3(90, 0, 0))
			placa.cilindro(mao + Vector3(0, 0.0, 1.5), 0.48, 0.05, 8, Color(0.85, 0.08, 0.08), Vector3(0, 0, 90))
			placa.caixa(mao + Vector3(-0.03, 0.0, 1.5), Vector3(0.02, 0.12, 0.55), Color(0.95, 0.95, 0.95))
			modelo.adicionar_malha_no_osso("hand_r", placa.construir())
		"a_prensa":
			var mascara := MalhaLowPoly.new()
			mascara.caixa(Vector3(0, c.y + 0.02, modelo.olhos.z + 0.03), Vector3(r.x * 2.3, r.y * 1.9, 0.05), Color(0.2, 0.2, 0.22), Vector3(-6, 0, 0))
			mascara.caixa(Vector3(0, modelo.olhos.y, modelo.olhos.z + 0.06), Vector3(r.x * 1.3, 0.06, 0.02), Color(0.1, 0.45, 0.12))
			mascara.caixa(Vector3(0, topo + 0.01, c.z), Vector3(r.x * 2.0, 0.04, r.z * 1.6), Color(0.2, 0.2, 0.22))
			modelo.adicionar_malha_no_osso("Head", mascara.construir())
			var hidraulico := MalhaLowPoly.new()
			var cotovelo := modelo.posicao_repouso("lowerarm_r")
			hidraulico.cilindro(cotovelo, 0.13, 0.28, 8, Color(0.4, 0.4, 0.42), Vector3(0, 0, 90))
			hidraulico.cilindro(cotovelo + Vector3(-0.05, 0.1, 0), 0.04, 0.3, 6, metal, Vector3(0, 0, 90))
			modelo.adicionar_malha_no_osso("lowerarm_r", hidraulico.construir())
			var prensa := MalhaLowPoly.new()
			prensa.caixa(mao + Vector3(-0.1, 0, 0), Vector3(0.3, 0.55, 0.55), c3)
			prensa.caixa(mao + Vector3(-0.27, 0, 0), Vector3(0.06, 0.6, 0.6), Color(0.2, 0.2, 0.2))
			for i in 3:
				prensa.caixa(mao + Vector3(-0.1, -0.2 + i * 0.2, 0.28), Vector3(0.28, 0.05, 0.02), Color(0.15, 0.15, 0.15))
			modelo.adicionar_malha_no_osso("hand_r", prensa.construir())
			var canos := MalhaLowPoly.new()
			for i in 4:
				canos.cilindro(Vector3(-0.18 + i * 0.12, 1.3, -0.2), 0.035, 0.5, 5, Color(0.35, 0.35, 0.36), Vector3(-25, 0, 0))
			modelo.adicionar_malha_no_osso("spine_03", canos.construir())
			cor_brilho = Color(1.0, 0.55, 0.1)
			brilho.caixa(Vector3(0, modelo.olhos.y, modelo.olhos.z + 0.072), Vector3(r.x * 1.2, 0.03, 0.01), Color.WHITE)
			_brilho(modelo, "Head", brilho, cor_brilho)
			return
		"pro_morto":
			# Skate gigante preso à raiz do modelo (não acompanha ossos).
			var skate := MalhaLowPoly.new()
			var shape := Color(0.25, 0.05, 0.1)
			skate.caixa(Vector3(0, 0.13, 0), Vector3(0.62, 0.05, 2.1), shape, Vector3.ZERO, Color(0.1, 0.1, 0.1))
			skate.caixa(Vector3(0, 0.19, 1.15), Vector3(0.52, 0.05, 0.32), shape, Vector3(-18, 0, 0), Color(0.1, 0.1, 0.1))
			skate.caixa(Vector3(0, 0.19, -1.15), Vector3(0.52, 0.05, 0.32), shape, Vector3(18, 0, 0), Color(0.1, 0.1, 0.1))
			for z in [-0.68, 0.68]:
				skate.caixa(Vector3(0, 0.07, z), Vector3(0.6, 0.06, 0.1), metal)
				for x in [-0.33, 0.33]:
					brilho.cilindro(Vector3(x - sign(x) * 0.05, 0.065, z), 0.065, 0.1, 8, Color.WHITE, Vector3(0, 0, 90))
			var prancha := MeshInstance3D.new()
			prancha.name = "SkateGigante"
			prancha.mesh = skate.construir()
			prancha.material_override = Materiais.personagem()
			modelo.add_child(prancha)
			var rodas := MeshInstance3D.new()
			rodas.mesh = brilho.construir()
			rodas.material_override = Materiais.brilhante(Color(1.0, 0.45, 0.05), 3.0)
			modelo.add_child(rodas)
			# O corpo fica de lado em cima do shape, como o jogador.
			modelo.girar_corpo(90.0)
			modelo.elevar_corpo(0.17)
			return
		"acougueiro":
			var avental := MalhaLowPoly.new()
			avental.caixa(Vector3(0, 1.12, 0.17), Vector3(0.42, 0.55, 0.02), Color(0.82, 0.8, 0.74), Vector3(-6, 0, 0))
			avental.caixa(Vector3(0.08, 1.18, 0.185), Vector3(0.16, 0.18, 0.01), Color(0.55, 0.05, 0.05))
			avental.caixa(Vector3(-0.1, 1.0, 0.18), Vector3(0.1, 0.12, 0.01), Color(0.55, 0.05, 0.05))
			modelo.adicionar_malha_no_osso("spine_01", avental.construir())
			var saia := MalhaLowPoly.new()
			saia.caixa(Vector3(0, 0.72, 0.16), Vector3(0.44, 0.42, 0.02), Color(0.82, 0.8, 0.74), Vector3(4, 0, 0))
			saia.caixa(Vector3(-0.06, 0.65, 0.175), Vector3(0.14, 0.1, 0.01), Color(0.55, 0.05, 0.05))
			modelo.adicionar_malha_no_osso("pelvis", saia.construir())
			var cutelo := MalhaLowPoly.new()
			cutelo.caixa(mao + Vector3(0, 0, 0.12), Vector3(0.05, 0.07, 0.3), madeira)
			cutelo.caixa(mao + Vector3(0, 0.06, 0.5), Vector3(0.03, 0.34, 0.5), metal)
			cutelo.caixa(mao + Vector3(0, -0.1, 0.5), Vector3(0.035, 0.03, 0.5), Color(0.9, 0.9, 0.95))
			modelo.adicionar_malha_no_osso("hand_r", cutelo.construir())
		"inchado":
			var barriga := MalhaLowPoly.new()
			barriga.esfera(Vector3(0, 1.08, 0.12), Vector3(0.34, 0.32, 0.3), modelo.aparencia["pele"], 8, 5)
			modelo.adicionar_malha_no_osso("spine_01", barriga.construir())
			for pos in [Vector3(0.12, 1.18, 0.4), Vector3(-0.15, 1.0, 0.38), Vector3(0.05, 0.92, 0.4), Vector3(-0.2, 1.22, 0.3),
					Vector3(0.25, 1.05, 0.28)]:
				brilho.esfera(pos, Vector3.ONE * 0.055, Color.WHITE, 5, 3)
			_brilho(modelo, "spine_01", brilho, c3)
			return
		"brutamontes":
			for lado in [1.0, -1.0]:
				var punho := MalhaLowPoly.new()
				var p := modelo.posicao_repouso("hand_l" if lado > 0 else "hand_r") + Vector3(0.09 * lado, 0, 0.01)
				punho.esfera(p, Vector3(0.16, 0.14, 0.15), modelo.aparencia["pele"].darkened(0.1), 7, 5)
				punho.caixa(p + Vector3(0.04 * lado, 0, 0), Vector3(0.12, 0.2, 0.24), Color(0.9, 0.4, 0.1))
				modelo.adicionar_malha_no_osso("hand_l" if lado > 0 else "hand_r", punho.construir())
			var faixa := MalhaLowPoly.new()
			faixa.caixa(Vector3(0, 1.3, 0.17), Vector3(0.34, 0.07, 0.01), Color(0.95, 0.85, 0.2), Vector3(-12, 0, 0))
			modelo.adicionar_malha_no_osso("spine_03", faixa.construir())
		"vulto":
			for lado in [1.0, -1.0]:
				var garras := MalhaLowPoly.new()
				var p := modelo.posicao_repouso("hand_l" if lado > 0 else "hand_r")
				for i in 3:
					var inicio := p + Vector3(0.08 * lado, 0.0, -0.03 + i * 0.03)
					garras.viga(inicio, inicio + Vector3(0.45 * lado, -0.12, 0.1 + i * 0.05), Vector2(0.025, 0.025), Color(0.88, 0.85, 0.8))
				modelo.adicionar_malha_no_osso("hand_l" if lado > 0 else "hand_r", garras.construir())
			var farrapos := MalhaLowPoly.new()
			for i in 6:
				var ang := TAU * i / 6.0
				farrapos.caixa(Vector3(sin(ang) * 0.17, 0.82, cos(ang) * 0.13), Vector3(0.12, 0.3, 0.02), Color(0.1, 0.08, 0.12),
					Vector3(0, rad_to_deg(ang), 0))
			modelo.adicionar_malha_no_osso("pelvis", farrapos.construir())


static func _brilho(modelo: ModeloHumanoide, osso: String, malha: MalhaLowPoly, cor: Color) -> void:
	if malha.esta_vazia():
		return
	modelo.adicionar_malha_no_osso(osso, malha.construir(), Materiais.brilhante(cor, 3.0))


static func _aranha(rig: RigProcedural, c1: Color, c2: Color, c3: Color) -> void:
	var material := Materiais.personagem()
	var abdomen := MalhaLowPoly.new()
	abdomen.esfera(Vector3(0, 0.2, -0.7), Vector3(0.85, 0.7, 1.0), c1, 8, 5)
	abdomen.caixa(Vector3(0, 0.75, -0.7), Vector3(0.2, 0.2, 1.2), c2)
	var brilho := MalhaLowPoly.new()
	for pos in [Vector3(0.4, 0.5, -0.4), Vector3(-0.5, 0.3, -0.9), Vector3(0.2, 0.7, -1.2), Vector3(-0.3, 0.75, -0.5)]:
		brilho.esfera(pos, Vector3.ONE * 0.12, Color.WHITE, 5, 3)
	rig.adicionar_junta("quadril", "", Vector3(0, 1.3, 0), abdomen.construir(), material)
	var tronco := MalhaLowPoly.new()
	tronco.caixa(Vector3(0, 0.35, 0.2), Vector3(0.55, 0.7, 0.4), c1.lightened(0.05))
	tronco.caixa(Vector3(0, 0.85, 0.3), Vector3(0.34, 0.36, 0.34), c1.lightened(0.1))
	tronco.caixa(Vector3(0, 0.75, 0.475), Vector3(0.22, 0.1, 0.02), Color(0.1, 0.0, 0.0))
	for i in 6:
		brilho.caixa(Vector3(-0.1 + (i % 3) * 0.1, 0.95 + (i / 3) * 0.08, 0.475), Vector3(0.04, 0.04, 0.02), Color.WHITE)
	rig.adicionar_junta("tronco", "quadril", Vector3(0, 0.1, 0.4), tronco.construir(), material)
	for lado in [1.0, -1.0]:
		var braco := MalhaLowPoly.new()
		braco.caixa(Vector3(0, -0.3, 0.1), Vector3(0.12, 0.6, 0.12), c1)
		braco.viga(Vector3(0, -0.6, 0.1), Vector3(0, -0.95, 0.4), Vector2(0.06, 0.06), Color(0.9, 0.85, 0.7))
		rig.adicionar_junta("braco_e" if lado > 0 else "braco_d", "tronco", Vector3(0.32 * lado, 0.6, 0.25), braco.construir(), material)
	# Seis patas articuladas.
	for i in 6:
		var lado := 1.0 if i < 3 else -1.0
		var indice := i % 3
		var pata := MalhaLowPoly.new()
		pata.viga(Vector3.ZERO, Vector3(1.1 * lado, 0.5, 0.0), Vector2(0.12, 0.12), c2)
		pata.viga(Vector3(1.1 * lado, 0.5, 0.0), Vector3(1.7 * lado, -1.3, 0.0), Vector2(0.09, 0.09), c2.darkened(0.2))
		pata.cilindro(Vector3(1.7 * lado, -1.38, 0.0), 0.07, 0.1, 4, c3)
		rig.adicionar_junta("pata_%d" % i, "quadril", Vector3(0.45 * lado, 0.0, 0.3 - indice * 0.55), pata.construir(), material)
	rig.anexar_malha("quadril", brilho.construir(), Materiais.brilhante(c3, 3.0))
