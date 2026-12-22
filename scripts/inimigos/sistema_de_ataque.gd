class_name SistemaDeAtaque
## Execução dos ataques dos zumbis (o "quando" fica na IA; aqui fica o "como").


## Golpe simples à frente (garra/mordida). Erra se o jogador já saiu do alcance — dá para desviar.
static func golpe_corpo_a_corpo(inimigo: Inimigo, jogador: Jogador, alcance: float) -> bool:
	var para_jogador := FuncoesAuxiliares.achatar(jogador.global_position - inimigo.global_position)
	if para_jogador.length() > alcance + 0.4:
		return false
	var frente := FuncoesAuxiliares.direcao_do_rumo(inimigo.rumo)
	if para_jogador.length() > 0.6 and para_jogador.normalized().dot(frente) < 0.2:
		return false
	if absf(jogador.global_position.y - inimigo.global_position.y) > 1.8 or jogador.corrimao.no_trilho():
		return false
	Audio.tocar_em("zumbi_ataque", inimigo.global_position, -4.0, 0.15)
	return jogador.receber_dano(inimigo.dano, inimigo.global_position)


## Golpe pesado em área (tanque, aterrissagem do mutante).
static func golpe_em_area(inimigo: Inimigo, centro: Vector3, raio: float) -> bool:
	EfeitosVisuais.onda_de_impacto(centro, raio, Color(0.7, 0.55, 0.4), 0.35, 1.4)
	EfeitosVisuais.poeira(centro, 10)
	Audio.tocar_em("impacto_forte", centro, -4.0, 0.1)
	var arvore := inimigo.get_tree()
	var jogador := arvore.get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if jogador and FuncoesAuxiliares.distancia_horizontal(jogador.global_position, centro) < 14.0:
		Eventos.tremer_camera.emit(0.15)
	return SistemaDeDano.ferir_jogador_em_area(arvore, centro, raio + 0.3, inimigo.dano, 2.0)


## Bombado detona por conta própria (sem recompensa para o jogador).
static func detonar(inimigo: Inimigo) -> void:
	explodir(inimigo, true)
	if inimigo.gerenciador:
		inimigo.gerenciador.devolver(inimigo)


## Explosão do bombado: fere o jogador e TAMBÉM os zumbis próximos.
static func explodir(inimigo: Inimigo, ferir_zumbis: bool) -> void:
	var centro := inimigo.global_position + Vector3(0, 0.6, 0)
	var raio := inimigo.dados.raio_explosao * (1.25 if inimigo.elite else 1.0)
	EfeitosVisuais.explosao(centro, raio, Color(0.65, 1.0, 0.2))
	EfeitosVisuais.particulas(centro, Color(0.5, 0.8, 0.15), 24, 8.0, 0.3, 0.9, 6.0)
	Audio.tocar_em("explosao", centro, 0.0, 0.1)
	var arvore := inimigo.get_tree()
	SistemaDeDano.ferir_jogador_em_area(arvore, centro, raio, inimigo.dano, 3.0)
	Eventos.tremer_camera.emit(0.3)
	if ferir_zumbis:
		SistemaDeDano.aplicar_em_area(arvore, centro, raio, 45.0, {"tipo": "explosao_zumbi", "repulsao": 9.0,
			"cor": Color(0.6, 1.0, 0.2)}, 3.0, [inimigo])


## Cusparada ácida: projétil com leve previsão do movimento do jogador.
static func cuspir(inimigo: Inimigo, jogador: Jogador) -> void:
	var origem := inimigo.global_position + Vector3(0, 1.5 * inimigo.dados.escala, 0)
	var distancia := origem.distance_to(jogador.global_position)
	var tempo := distancia / maxf(inimigo.dados.velocidade_projetil, 1.0)
	var previsto := jogador.global_position + FuncoesAuxiliares.achatar(jogador.velocity) * tempo * 0.6 + Vector3(0, 0.9, 0)
	var direcao := (previsto - origem).normalized()
	inimigo.gerenciador.disparar_projetil(origem, direcao, inimigo.dados.velocidade_projetil, inimigo.dano,
		inimigo.dados.alcance_projetil + 4.0, Color(0.6, 1.0, 0.15))
	if inimigo.elite:
		for angulo in [-0.25, 0.25]:
			inimigo.gerenciador.disparar_projetil(origem, direcao.rotated(Vector3.UP, angulo), inimigo.dados.velocidade_projetil,
				inimigo.dano, inimigo.dados.alcance_projetil + 4.0, Color(0.6, 1.0, 0.15))
	Audio.tocar_em("cuspe", origem, -4.0, 0.15)
