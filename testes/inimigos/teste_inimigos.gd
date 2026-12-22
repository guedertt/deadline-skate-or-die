extends CasoDeTeste
## Dados de inimigos e chefes, modelos procedurais e pool do gerenciador de inimigos.


func teste_dados_validos() -> void:
	verificar_vazio(Validacoes.validar_inimigos(), "Inimigos com problemas")
	verificar_vazio(Validacoes.validar_chefes(), "Chefes com problemas")


func teste_tipos_obrigatorios() -> void:
	var comportamentos := {}
	for i in BancoDeDados.inimigos():
		comportamentos[(i as DadosDoInimigo).comportamento] = true
	verificar(comportamentos.size() >= 6, "Devem existir ao menos 6 comportamentos distintos (mais a variante elite)")
	var minis := 0
	var finais := 0
	for c in BancoDeDados.chefes():
		if (c as DadosDoChefe).eh_mini:
			minis += 1
		else:
			finais += 1
	verificar(minis >= 3, "Devem existir minichefes")
	verificar(finais >= 5, "Cada fase precisa de um chefe final")


func teste_modelos_constroem() -> void:
	for i in BancoDeDados.inimigos():
		var dados := i as DadosDoInimigo
		for elite in [false, true]:
			var modelo := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(dados, elite, 0), true, true)
			verificar(modelo != null and modelo.esqueleto != null and modelo.esqueleto.find_bone("Head") >= 0,
				"Modelo do zumbi %s (elite=%s) sem esqueleto" % [dados.id, elite])
			verificar(modelo != null and modelo.tem_animacao(AparenciaDeZumbis.clipe_andar(dados)),
				"Zumbi %s sem clipe de caminhada" % dados.id)
			if modelo:
				modelo.free()
		# Variações: as aparências de um mesmo tipo não podem ser todas iguais.
		var vistas := {}
		for v in AparenciaDeZumbis.VARIANTES_POR_TIPO:
			vistas[str(AparenciaDeZumbis.gerar(dados, false, v))] = true
		verificar(vistas.size() >= 3, "Zumbi %s com poucas variações visuais (%d)" % [dados.id, vistas.size()])
	for c in BancoDeDados.chefes():
		var chefe := c as DadosDoChefe
		var rig = ConstrutorDeChefes.construir(chefe)
		if rig is ModeloHumanoide:
			verificar(rig.esqueleto != null and rig.tem_animacao(ConstrutorDeChefes.clipe_andar(chefe)),
				"Chefe %s sem esqueleto ou sem clipe de caminhada" % chefe.id)
			# Boneco (1 malha com corpo, cabelo e acessórios) + pelo menos um adereço próprio do chefe.
			verificar(rig.find_children("*", "MeshInstance3D", true, false).size() >= 2, "Chefe %s sem adereços" % chefe.id)
			var boneco := rig.malhas[0] as MeshInstance3D
			verificar(boneco != null and boneco.mesh.get_surface_count() == 2,
				"Chefe %s sem o boneco geométrico (corpo + rosto)" % chefe.id)
		else:
			verificar(rig != null and rig.juntas.size() >= 6, "Modelo do chefe %s incompleto" % chefe.id)
		if rig:
			rig.raiz.free()


func teste_pool_reaproveita() -> void:
	var gerenciador := (load("res://scripts/inimigos/gerenciador_de_inimigos.gd") as GDScript).new() as GerenciadorDeInimigos
	raiz.add_child(gerenciador)
	var dados := BancoDeDados.inimigo(&"comum")
	var a := gerenciador.gerar(dados, Vector3(500, 0, 500), false, 1.0, 1.0)
	verificar(a != null and a.esta_vivo(), "Gerar zumbi deve devolver um zumbi vivo")
	verificar_igual(gerenciador.quantidade_viva(), 1, "Contagem de vivos após gerar")
	gerenciador.devolver(a)
	verificar_igual(gerenciador.quantidade_viva(), 0, "Contagem de vivos após devolver")
	var b := gerenciador.gerar(dados, Vector3(500, 0, 500), false, 1.0, 1.0)
	verificar(a == b, "O pool deve reaproveitar a instância devolvida")
	gerenciador.free()
