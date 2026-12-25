extends CasoDeTeste
## Teste de integração: roda a cena do jogo de verdade (fase 1) e simula uma partida:
## nascimento do jogador, movimento no skate com entrada simulada, manobra que causa dano,
## subida de nível com escolha de melhoria, relógio → minichefe → chefe → sufoco → amanhecer,
## queda no sufoco (sem fim de jogo) e morte → fim de jogo.
## Também mede o custo de processamento com uma horda grande. Executado de forma assíncrona.

var _manobras_executadas := 0
var tempos_medidos: Dictionary = {}


## Cenários independentes (cada um monta e desmonta o próprio jogo). Podem ser divididos entre
## processos com --parte=i/n; o de desempenho fica de fora da divisão e roda com --desempenho.
const CENARIOS := ["_tutorial", "_camera_do_chefe", "_chao_sem_furo", "_fases_sem_sobra", "_partida_completa", "_patrulha_policial", "_pontos_do_mundo", "_poderes_em_acao",
	"_grind_e_queda", "_distribuicao_de_zumbis", "_visual_das_melhorias", "_queda_no_sufoco", "_morte_e_fim_de_jogo",
	"_rolamento_e_interacao", "_todas_as_fases_carregam", "_mapa_da_corrida", "_mapa_entradas", "_mapa_bordas", "_mapa_achados", "_mapa_tapumes_e_moradores", "_bonus_grind", "_bonus_manobras", "_bonus_revanche", "_menus_da_partida",
	"_menus_fora_da_partida", "_guia_de_comandos", "_telas_so_com_direcoes", "_hud_cheio", "_derrapada", "_golpe_maximo", "_corrimao", "_chefes_desviaveis",
	"_chefes_desviaveis_enfurecidos", "_chefes_sem_derrapar", "_formas_e_limites", "_troca_de_forma", "_perigos_da_arena", "_transformar_no_ar", "_manobra_na_hora", "_malditas", "_malditas_erradas", "_efeitos_de_manobra", "_filmadora_golpes_e_combos", "_filmadora_manobras", "_historia_na_hora_certa", "_cutscenes_1", "_cutscenes_2", "_cutscenes_3", "_cutscenes_4", "_cutscenes_5", "_cutscenes_6", "_cutscenes_7", "_cutscenes_8", "_bracos_fora_do_corpo", "_pular_cutscenes_1", "_pular_cutscenes_2",
	"_parque_onda_e_navegacao", "_parque_goela", "_parque_partida", "_parque_glubao", "_bonus_toboga", "_marcos_no_tres", "_marcos_no_maximo",
	"_explosao_de_nivel", "_ritmo_das_ondas", "_sufoco_saida", "_sufoco_queda", "_sufoco_amanhecer", "_sufoco_em_atos", "_zumbis_bizarros", "_dificuldade_na_entrada", "_dificuldade_por_fase", "_portas_enquadradas", "_cartas_de_verdade", "_chuva_de_cartas", "_mochila", "_o_que_vai_na_mochila", "_mochila_no_mapa", "_manobra_nova_no_respiro", "_trilha_acelera", "_relogio_de_batida", "_video_nao_muda_a_luta", "_trocar_de_estilo", "_aba_de_video",
	"_loja_sete_pontos", "_loja_que_muda_1", "_loja_que_muda_2", "_loja_no_estado_certo", "_selecao_na_calcada", "_ficha_do_skatista", "_efeitos_dos_shapes", "_pecas_ganhas_na_fase", "_fitas_na_fase", "_fitas_na_filmadora", "_fitas_escondidas", "_cortica_e_bancada", "_fliperama", "_garagem_cheia", "_camera_do_lado_de_ca", "_atuacoes_dos_skatistas",
	"_fase_cheia_pista_velha", "_fase_cheia_pizzaria", "_fase_cheia_metro", "_fase_cheia_glub_park", "_fase_cheia_usina", "_fase_cheia_marco_zero",
	"_sem_defeito_1", "_sem_defeito_2", "_sem_defeito_3", "_sem_defeito_4", "_sem_defeito_5", "_sem_defeito_6", "_sem_defeito_nas_bonus", "_sem_defeito_nas_cutscenes", "_pixo_no_muro",
	"_acontecimentos_da_fase", "_entrada_da_fase", "_metas_na_pausa", "_partida_robo_1", "_partida_robo_2", "_partida_robo_3", "_partida_robo_4", "_partida_robo_5", "_partida_robo_6", "_portao_em_qualquer_arena_1", "_portao_em_qualquer_arena_2",
	"_vitoria_na_queda_1", "_vitoria_na_queda_2", "_vitoria_na_queda_3", "_vitoria_na_queda_4", "_vitoria_na_queda_5", "_vitoria_na_queda_6", "_jogar_com_corrida_salva",
	"_fuga_da_arena_1a", "_fuga_da_arena_1b", "_fuga_da_arena_1c", "_fuga_da_arena_2a", "_fuga_da_arena_2b", "_fuga_da_arena_2c", "_fuga_da_arena_3a", "_fuga_da_arena_3b", "_fuga_da_arena_3c", "_fuga_da_arena_4a", "_fuga_da_arena_4b", "_fuga_da_arena_4c",
	"_fuga_da_arena_5a", "_fuga_da_arena_5b", "_fuga_da_arena_5c", "_fuga_da_arena_6a", "_fuga_da_arena_6b", "_fuga_da_arena_6c", "_fuga_da_revanche_a", "_fuga_da_revanche_b", "_fuga_da_revanche_c", "_arena_de_verdade_1", "_arena_de_verdade_2", "_arena_de_verdade_3"]


func executar(no_executor: Node, cenarios: Array = CENARIOS + ["_desempenho_com_horda"]) -> void:
	raiz = no_executor
	Eventos.manobra_executada.connect(func(_m, _d, _p, _c): _manobras_executadas += 1)
	for cenario: String in cenarios:
		# Só o cenário do tutorial passa por ele (o tutorial segura as hordas).
		Salvamento.dados["tutorial_concluido"] = cenario != "_tutorial"
		var inicio := Time.get_ticks_msec()
		await call(cenario)
		print("  %-32s %.1f s" % [cenario, (Time.get_ticks_msec() - inicio) / 1000.0])


func _esperar(segundos: float) -> void:
	await raiz.get_tree().create_timer(segundos, true, true).timeout


func _novo_jogo(indice_fase: int = 0) -> GerenciadorDeFases:
	Corrida.nova_corrida("bode")
	Corrida.indice_fase = indice_fase
	var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	return jogo


func _apertar(acao: String, duracao: float = 0.05) -> void:
	Input.action_press(acao)
	await _esperar(duracao)
	Input.action_release(acao)
	await raiz.get_tree().physics_frame


func _partida_completa() -> void:
	_teste_atual = "integracao_partida"
	# O teste usa o kickflip (gravação desligada durante os testes).
	if not Salvamento.tem_fita("manobra:kickflip"):
		Salvamento.dados["fitas"].append("manobra:kickflip")
	var jogo := _novo_jogo(0)
	await _esperar(1.5)
	var jogador := jogo.jogador
	verificar(jogador != null, "Jogador deve nascer na fase")
	if jogador == null:
		jogo.free()
		return
	verificar(jogador.is_on_floor(), "Jogador deve estar apoiado no chão após nascer (y=%.2f)" % jogador.global_position.y)
	verificar(jogo.inimigos.navegacao_pronta(), "Malha de navegação deve estar pronta")
	verificar(jogo.get_node("Interface/HUD") != null, "HUD deve existir")
	verificar(Salvamento.tem_corrida_salva(), "Toda fase deve gravar um ponto de retomada (Continuar)")

	# Movimento no skate: segurar "frente" por 1,5 s.
	var inicio := jogador.global_position
	Input.action_press("mover_frente")
	await _esperar(1.5)
	Input.action_release("mover_frente")
	var deslocamento := FuncoesAuxiliares.distancia_horizontal(inicio, jogador.global_position)
	verificar(deslocamento > 3.0, "Remar para frente deve mover o skate (moveu %.2f m)" % deslocamento)
	verificar(jogador.velocidade_horizontal() > 2.0, "Skate deve manter embalo após soltar (%.2f m/s)" % jogador.velocidade_horizontal())

	# Zumbis aparecem sozinhos.
	var espera := 0.0
	while jogo.inimigos.quantidade_viva() == 0 and espera < 10.0:
		await _esperar(0.5)
		espera += 0.5
	verificar(jogo.inimigos.quantidade_viva() > 0, "Zumbis devem surgir nos primeiros segundos")

	# Manobra (← + FLIP) com um zumbi colado: deve executar e causar dano.
	await _esperar(1.0)
	var alvo := jogo.inimigos.gerar(BancoDeDados.inimigo(&"tanque"), jogador.global_position + jogador.direcao_frente() * 1.5, false, 1.0, 0.0)
	var vida_antes := alvo.vida
	var executadas_antes := _manobras_executadas
	await _apertar("manobra_esquerda")
	await _apertar("manobra_flip")
	await _esperar(1.6)
	verificar(_manobras_executadas > executadas_antes, "Kickflip deve ser executado com ← + FLIP")
	verificar(not alvo.esta_vivo() or alvo.vida < vida_antes, "A onda de impacto da manobra deve ferir o zumbi próximo")

	# Subir de nível abre a escolha de melhoria e pausa; escolher aplica a melhoria.
	# (Andando e batendo no caminho ele pode ter subido sozinho: fecha essas cartas antes.)
	if jogador.esquivando() or jogo.tela_melhorias.visible:
		await _esperar(SistemaDeXP.ATRASO_DAS_CARTAS + 0.4)
		await _fechar_escolhas(jogo)
		await _esperar(0.6)
	jogo.xp._melhorias._fim_da_tela_de_nivel = -INF  # duas telas seguidas é o teto: conta como se já fizesse tempo
	jogo.xp.xp = 0.0
	jogo.xp.adicionar(jogo.xp.necessaria() + 0.5)
	verificar(not jogo.tela_melhorias.visible and jogador.esquivando(), "A explosão vem antes das cartas, com o skatista protegido")
	await _esperar(SistemaDeXP.ATRASO_DAS_CARTAS + 0.2)
	var tela := jogo.tela_melhorias
	verificar(tela.visible and raiz.get_tree().paused, "Subir de nível deve abrir a tela de melhorias e pausar")
	await _esperar(0.5)
	var melhorias_antes := Corrida.melhorias.size()
	tela._escolher(0)
	await _esperar(0.1)
	verificar(not raiz.get_tree().paused, "Escolher melhoria deve despausar")
	verificar(Corrida.melhorias.size() > melhorias_antes or Corrida.latinhas_coletadas > 0 or jogador.vida > 0.0, "A escolha deve ter efeito")
	# Fecha escolhas extras (vários níveis de uma vez).
	while tela.visible:
		await _esperar(0.4)
		tela._escolher(0)

	# Relógio: de noite chega o minichefe; de madrugada, o chefe final.
	var fase := jogo.fase
	verificar(jogo.etapa == GerenciadorDeFases.Etapa.ANOITECENDO, "A fase começa anoitecendo")
	verificar(jogo.hora_do_ceu() < 0.2, "A fase começa no fim de tarde")
	jogo.tempo = fase.duracao * fase.fracao_minichefe + 0.1
	await _esperar(0.3)
	verificar_igual(jogo.chefes.minichefes_gerados, 1, "De noite chega o minichefe")
	jogo.tempo = fase.duracao + 0.1
	await _esperar(0.3)
	verificar(jogo.etapa == GerenciadorDeFases.Etapa.CHEFE, "Com o tempo esgotado, a fase vai para o chefe")
	verificar(jogo.chefes.chefe_final_invocado, "De madrugada o chefe final é chamado")
	verificar(is_equal_approx(jogo.progresso_do_tempo(), 1.0), "A barra de tempo fica cheia na madrugada")
	var chefe_final := await _chefe_vulneravel()
	verificar(chefe_final != null, "Chefe final deve surgir")
	if chefe_final:
		verificar(chefe_final.esta_vivo(), "Chefe final começa vivo")
		var taxa_antes := jogo.dificuldade.taxa_de_surgimento()
		chefe_final.vida = 1.0  # só o golpe final: o chefe tem casca grossa
		chefe_final.vestir_forma(9)  # a última: um golpe não pula forma
		chefe_final.receber_dano(chefe_final.vida_maxima * 3.0, {"tipo": "manobra", "classe": 5})
		await _esperar_sufoco(jogo)
		verificar(not jogo.tela_fase_concluida.visible, "Derrotar o chefe NÃO conclui a fase: começa o sufoco")
		verificar(jogo.etapa == GerenciadorDeFases.Etapa.SUFOCO, "Chefe derrotado abre o sufoco")
		verificar(jogo.dificuldade.sufoco, "O sufoco endurece a dificuldade")
		verificar(jogo.dificuldade.taxa_de_surgimento() > taxa_antes * 2.0, "No sufoco surgem muito mais zumbis")
		# Um minuto de sufoco: latinhas por segundo e um baú.
		var latinhas_antes := Corrida.latinhas_coletadas
		jogo.tempo_sufoco = GerenciadorDeFases.INTERVALO_BAU_SUFOCO - 0.3
		jogo.dificuldade.tempo_sufoco = jogo.tempo_sufoco
		await _esperar(1.5)
		while jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
			await _esperar(0.4)
		verificar_igual(jogo.baus_sufoco, 1, "Um minuto de sufoco rende um baú")
		verificar(jogo.latinhas_sufoco > 0 and Corrida.latinhas_coletadas > latinhas_antes, "O sufoco rende latinhas")
		verificar(is_equal_approx(jogo.hora_do_ceu(), 1.0) and jogo.vermelho_do_sufoco() > 0.15, "No sufoco a madrugada para e o céu avermelha")
		# Amanhecer: fase concluída com o prêmio máximo.
		jogo.tempo_sufoco = GerenciadorDeFases.DURACAO_SUFOCO - 0.2
		var limite := 0.0
		while not jogo.tela_fase_concluida.visible and limite < 14.0:
			# XP e baús podem abrir escolhas de melhoria antes do resumo da fase.
			if jogo.tela_melhorias.visible:
				jogo.tela_melhorias._escolher(0)
			await _esperar(0.5)
			limite += 0.5
		verificar(not jogo.tela_melhorias.visible, "Resumo da fase não pode abrir junto com a tela de melhorias")
		verificar(jogo.tela_fase_concluida.visible, "Aguentar até o amanhecer conclui a fase")
		verificar(jogo._resultado.get("amanheceu", false), "O resultado registra o amanhecer")
		verificar(Corrida.fases_concluidas == 1, "Corrida deve registrar a fase concluída")
		verificar_igual(Corrida.vida, -1.0, "A próxima fase começa com vida cheia")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


## Espera o chefe final terminar a entrada (fica invulnerável enquanto surge).
func _chefe_vulneravel(limite: float = 8.0) -> Chefe:
	var espera := 0.0
	while espera < limite:
		var chefe := _chefe_final_vivo()
		if chefe and not chefe.invulneravel:
			return chefe
		# XP do minichefe e de zumbis pode abrir a escolha de melhoria (que pausa o jogo).
		var tela := raiz.get_tree().root.find_child("TelaDeMelhorias", true, false) as TelaDeMelhorias
		if tela and tela.visible:
			tela._escolher(0)
		await _esperar(0.25)
		espera += 0.25
	return _chefe_final_vivo()


## Espera o sufoco começar, fechando as escolhas de melhoria que o XP do chefe abre
## (com a tela aberta o jogo fica pausado e o relógio da fase não anda).
func _esperar_sufoco(jogo: GerenciadorDeFases) -> void:
	var limite := 0.0
	while jogo.etapa != GerenciadorDeFases.Etapa.SUFOCO and limite < 12.0:
		if jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
		await _esperar(0.4)
		limite += 0.4


func _chefe_final_vivo() -> Chefe:
	for c in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES):
		if c is Chefe and not (c as Chefe).dados.eh_mini and (c as Chefe).esta_vivo():
			return c
	return null


## Cair no sufoco não encerra a corrida: a fase termina com o prêmio do que aguentou.
func _queda_no_sufoco() -> void:
	_teste_atual = "integracao_sufoco"
	var jogo := _novo_jogo(0)
	await _esperar(1.0)
	jogo.tempo = jogo.fase.duracao + 0.1
	var chefe := await _chefe_vulneravel()
	verificar(chefe != null, "O chefe chega quando o tempo acaba")
	if chefe == null:
		jogo.queue_free()
		return
	chefe.vida = 1.0  # só o golpe final: o chefe tem casca grossa
	chefe.vestir_forma(9)  # a última: um golpe não pula forma
	chefe.receber_dano(chefe.vida_maxima * 3.0, {"tipo": "manobra", "classe": 5})
	await _esperar_sufoco(jogo)
	verificar(jogo.etapa == GerenciadorDeFases.Etapa.SUFOCO, "Depois do chefe vem o sufoco")
	jogo.tempo_sufoco = 42.0
	jogo.jogador.receber_dano(99999.0, Vector3.INF, true)
	var limite := 0.0
	while not jogo.tela_fase_concluida.visible and not jogo.tela_game_over.visible and limite < 14.0:
		if jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
		await _esperar(0.5)
		limite += 0.5
	verificar(not jogo.tela_game_over.visible, "Cair no sufoco não é fim de jogo")
	verificar(jogo.tela_fase_concluida.visible, "Cair no sufoco conclui a fase")
	verificar(Corrida.ativa, "A corrida continua depois do sufoco")
	verificar(not jogo._resultado.get("amanheceu", true), "O resultado registra que não amanheceu")
	verificar(float(jogo._resultado.get("tempo_sufoco", 0.0)) >= 42.0, "O resultado guarda o tempo aguentado")
	verificar_igual(Corrida.vida, -1.0, "Depois da queda no sufoco a próxima fase começa com vida cheia")
	raiz.get_tree().paused = false
	Engine.time_scale = 1.0
	jogo.queue_free()
	await _esperar(0.3)


func _morte_e_fim_de_jogo() -> void:
	_teste_atual = "integracao_morte"
	var jogo := _novo_jogo(0)
	await _esperar(1.0)
	if jogo.jogador == null:
		verificar(false, "Jogador não nasceu")
		jogo.queue_free()
		return
	jogo.jogador.receber_dano(99999.0, Vector3.INF, true)
	verificar(not Corrida.ativa, "A corrida é encerrada (números guardados) já no começo da cena de morte")
	await _esperar(0.3)
	verificar(jogo.get_node_or_null("CenaDeMorte") != null, "Morrer começa a cena de morte")
	verificar(not jogo.tela_game_over.visible, "A tela de fim de jogo só abre depois da cena")
	var rosto := jogo.jogador.animacoes.rig.find_child("RostoExpressivo", true, false) as RostoExpressivo
	verificar(rosto != null and rosto.expressao == RostoExpressivo.Expressao.MORTO, "O rosto do skatista fica com olhos em X")
	var limite := 0.0
	while not jogo.tela_game_over.visible and limite < 8.0:
		await _esperar(0.5)
		limite += 0.5
	verificar(jogo.tela_game_over.visible, "Morrer deve abrir a tela de fim de jogo")
	var tela := jogo.tela_game_over
	verificar(tela.frases.has(tela.frase_atual()), "A frase sorteada vem da lista configurável")
	var cartoes := 0
	for i in 6:
		if tela.find_child("Cartao%d" % i, true, false):
			cartoes += 1
	verificar_igual(cartoes, 6, "Seis estatísticas da partida")
	verificar(not tela.botoes_liberados(), "Botões travados enquanto a tela entra (sem clique sem querer)")
	await _esperar(TelaDeGameOver.ATRASO_DOS_BOTOES + 0.3)
	verificar(tela.botoes_liberados(), "Botões liberados depois da entrada")
	verificar(tela.find_child("JogarNovamente", true, false) != null, "Botão JOGAR NOVAMENTE")
	verificar(tela.find_child("VoltarAoMenu", true, false) != null, "Botão VOLTAR AO MENU")
	raiz.get_tree().paused = false
	Engine.time_scale = 1.0
	jogo.queue_free()
	await _esperar(0.3)


## Tutorial da primeira partida: segura as hordas, mostra o cartão e pode ser pulado.
func _tutorial() -> void:
	_teste_atual = "integracao_tutorial"
	Salvamento.dados["tutorial_concluido"] = false
	var mostrar := Configuracoes.mostrar_tutorial
	Configuracoes.mostrar_tutorial = true
	var jogo := _novo_jogo(0)
	await _esperar(Tutorial.ATRASO_INICIAL + 0.6)
	verificar(jogo.tutorial.ativo, "Na primeira partida o tutorial deve começar")
	verificar(not jogo.ondas.ativo, "Durante o tutorial as hordas ficam paradas")
	var cartao := jogo.get_node("Interface/HUD").find_children("*", "CartaoDoTutorial", true, false)
	verificar(cartao.size() == 1 and (cartao[0] as Control).visible, "O cartão do tutorial deve aparecer no HUD")
	# Passo 1: remar rápido conclui o passo.
	Input.action_press("mover_frente")
	Input.action_press("acelerar")
	var espera := 0.0
	while jogo.tutorial.passo == 0 and espera < 6.0:
		await _esperar(0.25)
		espera += 0.25
	Input.action_release("mover_frente")
	Input.action_release("acelerar")
	verificar(jogo.tutorial.passo >= 1, "Remar rápido deve concluir o primeiro passo")
	# XP ganha agora (muro, máquina, linha) fica guardada: nenhuma carta por cima da explicação.
	jogo.xp.adicionar(30.0)
	await _esperar(0.3)
	verificar(jogo.xp.nivel == 1 and not jogo.melhorias.aberta, "No tutorial ninguém sobe de nível")
	# Pular.
	Input.action_press("pular_tutorial")
	await _esperar(0.1)
	Input.action_release("pular_tutorial")
	await _esperar(0.2)
	verificar(not jogo.tutorial.ativo and jogo.tutorial.pulado, "Backspace deve pular o tutorial")
	verificar(jogo.ondas.ativo, "Depois de pular, as hordas voltam")
	verificar(jogo.xp.nivel > 1, "A XP guardada chega quando o tutorial acaba")
	verificar(Salvamento.tutorial_concluido(), "Pular marca o tutorial como visto")
	Configuracoes.mostrar_tutorial = mostrar
	jogo.queue_free()
	await _esperar(0.3)


## Corrimão: o indicador acende perto dele, cair por cima encaixa o grind sozinho e a queda
## (bail) termina com o skatista de volta em cima do shape.
func _grind_e_queda() -> void:
	_teste_atual = "integracao_grind"
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	var jogador := jogo.jogador
	jogo.ondas.ativo = false
	var trilho: Trilho = null
	for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		var t := no as Trilho
		if t and t.comprimento() >= 3.0 and absf(t.direcao().y) < 0.05 and t.a_global().y < 1.2:
			if trilho == null or t.comprimento() > trilho.comprimento():
				trilho = t
	verificar(trilho != null, "A pista deve ter algum corrimão/borda reto e baixo")
	if trilho == null:
		jogo.queue_free()
		await _esperar(0.3)
		return
	var meio := trilho.ponto_em(0.5)
	var lado := trilho.direcao().cross(Vector3.UP).normalized()
	# Perto, no chão: o trecho acende e a tecla de grind aparece.
	jogador.global_position = Vector3(meio.x, trilho.a_global().y - 0.3, meio.z) + lado * 1.2
	jogador.velocity = Vector3.ZERO
	await _esperar(0.15)
	var indicador := jogador.get_node("IndicadorDeTrilho") as IndicadorDeTrilho
	verificar(indicador.visible and indicador._tecla.visible, "Perto do corrimão, o indicador acende e mostra a tecla de grind")
	# Caindo por cima, alinhado: encaixa sozinho.
	jogador.global_position = meio + Vector3(0, 0.25, 0) - trilho.direcao() * 0.3
	jogador.velocity = trilho.direcao() * 8.0 + Vector3(0, -1.0, 0)
	jogador.skate._decolar()
	jogador.skate.tempo_no_ar = 0.4
	await _esperar(0.12)
	verificar(jogador.skate.estado == ControladorDoSkate.EstadoSkate.GRIND, "Caindo em cima do corrimão, o grind encaixa sozinho")
	verificar(not indicador.visible, "No grind, o indicador some")
	# Cruzando de lado (perpendicular), não encaixa.
	jogador.skate.sair_do_grind(false)
	await _esperar(0.5)
	jogador.global_position = meio + Vector3(0, 0.25, 0) - lado * 0.5
	jogador.velocity = lado * 8.0 + Vector3(0, -1.0, 0)
	jogador.skate._decolar()
	jogador.skate.tempo_no_ar = 0.4
	jogador.skate._recarga_grind = 0.0
	await _esperar(0.08)
	verificar(jogador.skate.estado != ControladorDoSkate.EstadoSkate.GRIND, "Cruzando o corrimão de lado não encaixa")
	# Queda: no fim, de pé no skate com o shape de volta nos pés.
	jogador.global_position = jogo.pista.ponto_inicial
	jogador.velocity = Vector3.ZERO
	await _esperar(0.6)
	jogador.velocity = jogador.direcao_frente() * 10.0
	# Teimosia do Bode: a primeira queda vira "se segurou"; a segunda, logo depois, derruba.
	verificar(jogador.passiva.pronta(), "A Teimosia do Bode começa pronta")
	jogador.skate.cair("teste")
	verificar(jogador.skate.estado != ControladorDoSkate.EstadoSkate.CAIDO, "Teimosia: o Bode se segura na primeira queda")
	verificar(not jogador.passiva.pronta(), "A Teimosia entra em recarga")
	jogador.skate.cair("teste")
	verificar(jogador.skate.estado == ControladorDoSkate.EstadoSkate.CAIDO, "Cair deixa o skate no estado CAÍDO")
	await _esperar(BancoDeDados.balanceamento().duracao_queda + 0.5)
	verificar(jogador.skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO, "Depois da queda, volta a rolar")
	var pivo := jogador.animacoes.pivo_skate.position
	verificar(pivo.distance_to(Vector3(0, AnimacoesDoJogador.ALTURA_PIVO_SKATE, 0)) < 0.25,
		"Depois da queda, o shape volta para os pés (ficou em %s)" % str(pivo))
	jogo.queue_free()
	await _esperar(0.3)


# --- Derrapada e corrimão (pista de ensaio, sem a fase) -------------------------------------------
func _montar_ensaio() -> PistaDeEnsaio:
	Corrimao.sortear_zumbis = false
	var pista := PistaDeEnsaio.new()
	raiz.add_child(pista)
	pista.montar()
	await pista.passos(10)
	return pista


func _desmontar_ensaio(pista: PistaDeEnsaio) -> void:
	PistaDeEnsaio.soltar_teclas()
	Corrimao.sortear_zumbis = true
	if pista._passos_antes > 0:
		pista.velocidade_normal()
		Configuracoes.reduzir_efeitos = false
	Engine.time_scale = 1.0
	pista.queue_free()
	await raiz.get_tree().process_frame


## Derrapa com as teclas de verdade e devolve [deslocamento, rapidez no fim, frente antes].
func _derrapar_ensaio(pista: PistaDeEnsaio, tecla: String, rapidez: float) -> Array:
	pista.colocar(Vector3.ZERO, 0.0, rapidez)
	await pista.passos(3)
	var j := pista.jogador
	var antes := j.global_position
	Input.action_press(tecla)
	Input.action_press("derrapar")
	await pista.passos(2)
	verificar(j.derrapada.ativa, "Derrapar com %s responde no mesmo quadro" % tecla)
	verificar(j.esta_invencivel(), "A derrapada começa invencível")
	PistaDeEnsaio.soltar_teclas()
	var passos := 2
	while j.derrapada.ativa and passos < 60:
		await pista.passos(1)
		passos += 1
	verificar(absi(passos - 17) <= 2, "A derrapada dura 0,28 s (%d quadros)" % passos)
	verificar(not j.esta_invencivel(), "A invencibilidade acaba antes do fim")
	return [j.global_position - antes, j.velocidade_horizontal()]


func _derrapada() -> void:
	_teste_atual = "integracao_derrapada"
	var pista: PistaDeEnsaio = await _montar_ensaio()
	var j := pista.jogador
	var d := j.derrapada
	# Direções (o skate anda para +Z; a direita é −X).
	var r: Array = await _derrapar_ensaio(pista, "mover_direita", 10.0)
	verificar_proximo(-r[0].x, 4.0, 0.4, "Derrapada de lado: uns 4 m para a direita")
	verificar_proximo(r[1], 9.0, 0.5, "De lado mantém 90%% da velocidade")
	verificar_proximo(j.rumo, 0.0, 0.1, "De lado o skate volta ao mesmo rumo")
	r = await _derrapar_ensaio(pista, "mover_esquerda", 10.0)
	verificar_proximo(r[0].x, 4.0, 0.4, "Para a esquerda também")
	r = await _derrapar_ensaio(pista, "mover_tras", 10.0)
	verificar(r[0].z < -1.5, "Para trás sai para o outro lado")
	verificar_proximo(r[1], 8.0, 0.5, "Para trás mantém 80%% da velocidade")
	verificar_proximo(absf(j.rumo), PI, 0.1, "O skate deu meia-volta")
	r = await _derrapar_ensaio(pista, "mover_frente", 9.0)
	verificar_proximo(r[0].z, 5.2, 0.6, "Para a frente: uns 5 m")
	verificar_proximo(r[1], 10.35, 0.5, "Para a frente termina com 115%%")
	r = await _derrapar_ensaio(pista, "mover_frente", 13.0)
	verificar(r[1] < j.skate.velocidade_maxima() + 0.3, "O ganho para na velocidade máxima (%.1f)" % r[1])
	for tecla in ["mover_direita", "mover_tras", "mover_frente"]:
		r = await _derrapar_ensaio(pista, tecla, 0.0)
		verificar(r[0].length() >= 2.9, "Parado, %s ainda anda 3 m (%.1f)" % [tecla, r[0].length()])
	# Cargas.
	pista.colocar(Vector3.ZERO, 0.0, 6.0)
	verificar(d.tentar(Vector3.RIGHT), "Primeira carga")
	verificar(not d.tentar(Vector3.LEFT), "Não derrapa no meio da derrapada")
	await pista.passos(20)
	verificar(d.tentar(Vector3.LEFT), "Segunda carga")
	await pista.passos(20)
	verificar_igual(d.cargas, 0, "Gastou as duas")
	verificar(not d.tentar(Vector3.RIGHT), "Sem carga não derrapa")
	j.manobras.manobra_concluida.emit(BancoDeDados.manobra(&"kickflip"))
	verificar_igual(d.cargas, 1, "Concluir uma manobra devolve uma carga")
	await pista.passos(60)
	verificar_igual(d.cargas, 1, "A outra ainda não voltou em 1 s")
	await pista.passos(65)
	verificar_igual(d.cargas, 2, "Em 2 s volta mais uma")
	Input.action_press("frear")
	await pista.passos(2)
	verificar(not d.ativa and d.cargas == 2, "O freio é só o freio")
	Input.action_release("frear")
	# Sem direção sai para a frente, no passo seguinte ao botão.
	pista.colocar(Vector3.ZERO, 0.0, 6.0)
	await pista.passos(3)
	Input.action_press("derrapar")
	await pista.passos(1)
	Input.action_release("derrapar")
	await pista.passos(1)
	verificar(d.ativa and d.tipo == Derrapada.Tipo.FRENTE, "Sem direção, a derrapada sai para a frente")
	await pista.passos(12)
	# Toque um instante antes de acabar: fica guardado e sai assim que der.
	Input.action_press("derrapar")
	await pista.passos(1)
	Input.action_release("derrapar")
	verificar_igual(d.cargas, 1, "O toque guardado ainda não gastou carga")
	await pista.passos(7)
	verificar(d.ativa and d.cargas == 0, "O toque guardado vira a segunda derrapada")
	await pista.passos(30)
	# Freio e skate não derrapam; derrapar não desce do skate.
	verificar(j.no_skate, "Derrapar não desce do skate")
	Input.action_press("alternar_skate")
	await pista.passos(2)
	Input.action_release("alternar_skate")
	verificar(not j.no_skate and not d.ativa, "O R desce do skate")
	await pista.passos(5)
	Input.action_press("frear")
	await pista.passos(2)
	Input.action_release("frear")
	verificar(not j.movimentacao.rolando(), "O Ctrl não rola mais")
	var olhando := j.direcao_frente()
	Input.action_press("derrapar")
	await pista.passos(2)
	Input.action_release("derrapar")
	verificar(j.movimentacao.rolando() and j.movimentacao._rolamento_direcao.dot(olhando) > 0.98, "A pé o Q rola para onde olha")
	await pista.passos(60)
	Input.action_press("alternar_skate")
	await pista.passos(2)
	Input.action_release("alternar_skate")
	verificar(j.no_skate, "O R sobe no skate")
	await pista.passos(30)
	# Parede.
	var parede := pista.caixa(Vector3(-2.0, 1.5, 0), Vector3(1.0, 3.0, 60.0))
	r = await _derrapar_ensaio(pista, "mover_direita", 6.0)
	verificar(j.global_position.x > -1.5 and r[0].x < -0.3, "A derrapada para na parede (x = %.2f)" % j.global_position.x)
	parede.queue_free()
	# No ar: uma por pulo, curta, sem cancelar a manobra.
	pista.colocar(Vector3.ZERO, 0.0, 6.0)
	await pista.passos(3)
	j.skate.ollie()
	j.manobras._iniciar_aerea(BancoDeDados.manobra(&"kickflip"))
	var x := j.global_position.x
	verificar(d.tentar(Vector3.LEFT), "Derrapa no ar")
	verificar_igual(d.tipo, Derrapada.Tipo.AR, "No ar é o tipo curto")
	await pista.passos(18)
	verificar_proximo(x - j.global_position.x, 2.5, 0.35, "No ar anda 2,5 m")
	verificar(j.manobras.manobra_atual != null, "A manobra continua no ar")
	verificar(not d.tentar(Vector3.RIGHT), "Só uma por pulo")
	verificar(absf(j.velocity.x) < 0.5, "O empurrão não vira velocidade de voo")
	await pista.passos(40)
	verificar(d.tentar(Vector3.RIGHT), "Depois de pousar, pode de novo")
	# Desvio perfeito.
	var reduzir := Configuracoes.reduzir_efeitos
	Configuracoes.reduzir_efeitos = false
	pista.colocar(Vector3.ZERO, 0.0, 8.0)
	j.combos.registrar(BancoDeDados.manobra(&"ollie"))
	d.tentar(Vector3.LEFT)
	await pista.passos(3)
	verificar(not j.receber_dano(20.0, Vector3(0, 0, 3)), "O golpe não acerta quem derrapou")
	verificar_igual(j.combos.contagem, 2, "Desvio perfeito soma 1 no combo")
	verificar(Engine.time_scale < 0.5, "O tempo desacelera")
	j.receber_dano(20.0, Vector3(0, 0, 3))
	verificar_igual(j.combos.contagem, 2, "No máximo um a cada 1,5 s")
	verificar_proximo(d.usar_bonus(BancoDeDados.manobra(&"ollie")), 1.0, 0.001, "O ollie não gasta o bônus")
	verificar_proximo(d.usar_bonus(BancoDeDados.manobra(&"kickflip")), 1.5, 0.001, "A próxima manobra causa +50%%")
	verificar_proximo(d.usar_bonus(BancoDeDados.manobra(&"kickflip")), 1.0, 0.001, "Só a próxima")
	await _esperar_real(0.6)
	verificar_proximo(Engine.time_scale, 1.0, 0.001, "O tempo volta ao normal")
	pista.colocar(Vector3.ZERO, 0.0, 8.0)
	d.tentar(Vector3.LEFT)
	await pista.passos(12)
	verificar(not j.receber_dano(20.0, Vector3(0, 0, 3)) and not d.bonus_pronto, "Tarde demais: desvia, mas não é perfeito")
	Configuracoes.reduzir_efeitos = true
	pista.colocar(Vector3.ZERO, 0.0, 8.0)
	d.tentar(Vector3.LEFT)
	j.receber_dano(20.0, Vector3(0, 0, 3))
	verificar(d.bonus_pronto and Engine.time_scale > 0.99, "Com Reduzir efeitos vale o bônus, sem câmera lenta")
	Configuracoes.reduzir_efeitos = reduzir
	# Melhorias.
	Corrida.melhorias = {"roda_reserva": 2, "rastro_de_borracha": 1, "freada_brusca": 1}
	j.recalcular_atributos()
	verificar_igual(d.cargas_maximas(), 4, "Roda Reserva: +1 carga por nível")
	pista.colocar(Vector3.ZERO, 0.0, 5.0)
	var zumbi := pista.gerenciador.gerar(BancoDeDados.inimigo(&"tanque"), Vector3(-5.5, 0, 1.5))
	await pista.passos(3)
	var vida := zumbi.vida
	d.tentar(Vector3.LEFT)
	await pista.passos(24)
	verificar(j.habilidades._zonas.size() >= 2, "Rastro de Borracha deixa fogo no caminho")
	verificar(zumbi.vida < vida, "Freada Brusca acerta quem está perto do fim")
	await _desmontar_ensaio(pista)


func _esperar_real(segundos: float) -> void:
	await raiz.get_tree().create_timer(segundos, true, false, true).timeout


## Põe o skatista deslizando em `trilho` a partir de `parametro`, indo no sentido A → B.
func _deslizar(pista: PistaDeEnsaio, trilho: Trilho, parametro: float, rapidez: float) -> void:
	pista.colocar(trilho.ponto_em(parametro), FuncoesAuxiliares.rumo_da_direcao(trilho.direcao()), rapidez)
	verificar(pista.jogador.skate.iniciar_grind(BancoDeDados.manobra(&"fifty_fifty"), trilho), "Encaixa no trilho do ensaio")


## Anda no trilho respondendo certo a cada pendida, por até `quadros`.
func _equilibrar(pista: PistaDeEnsaio, quadros: int) -> void:
	var e := pista.jogador.corrimao.equilibrio
	for i in quadros:
		if not pista.jogador.corrimao.no_trilho():
			break
		# Solta só depois de firmar: o Godot entrega o toque no quadro seguinte ao aperto.
		if e.pendendo != 0:
			Input.action_press("mover_esquerda" if e.pendendo > 0 else "mover_direita")
		else:
			PistaDeEnsaio.soltar_teclas()
		await pista.passos(1)
	PistaDeEnsaio.soltar_teclas()


## Digita tokens no sistema de manobras, um a cada `intervalo` quadros de física.
func _digitar(pista: PistaDeEnsaio, tokens: Array, intervalo := 7) -> void:
	var m := pista.jogador.manobras
	for token: String in tokens:
		if token in RegistroDeManobras.TOKENS_DIRECAO:
			m._adicionar_direcao(token)
		elif token == Constantes.TOKEN_MALDITA:
			m._pressionou_maldita()
		else:
			m._pressionou_botao(token)
		await pista.passos(intervalo)


func _ate_pousar(pista: PistaDeEnsaio) -> void:
	for i in 200:
		if pista.jogador.skate.estado != ControladorDoSkate.EstadoSkate.NO_AR:
			break
		await pista.passos(1)
	await pista.passos(2)


## Dá todas as fitas (sem gravar) e devolve as de antes.
func _liberar_manobras() -> Array:
	var antes: Array = Salvamento.dados["fitas"].duplicate()
	for m in CaminhoDasFitas.todas():
		if not Salvamento.tem_fita(CaminhoDasFitas.alvo(m)):
			Salvamento.dados["fitas"].append(CaminhoDasFitas.alvo(m))
	return antes


## Física 5× mais rápida com o mesmo passo. "Reduzir efeitos" impede a câmera lenta de mexer no relógio.
func _acelerar_ensaio(pista: PistaDeEnsaio) -> void:
	Configuracoes.reduzir_efeitos = true
	pista.acelerar(5)


func _novo_salto(pista: PistaDeEnsaio) -> void:
	pista.colocar(Vector3.ZERO, 0.0, 6.0)
	pista.jogador.manobras._historico.clear()
	await pista.passos(40)


func _transformar_no_ar() -> void:
	_teste_atual = "integracao_transformar"
	var antes := _liberar_manobras()
	var pista: PistaDeEnsaio = await _montar_ensaio()
	_acelerar_ensaio(pista)
	var j := pista.jogador
	j.manobras.atualizar_disponiveis()
	j.passiva.segurar_queda()
	var combo := j.combos
	# Certa: cada Lendária sai do chão plano, digitada em ritmo humano, e conta uma vez só.
	for id: StringName in [&"kickflip_triplo", &"ghetto_bird", &"bode_flip", &"apocalipse_900"]:
		await _novo_salto(pista)
		var m := BancoDeDados.manobra(id)
		await _digitar(pista, Array(m.sequencia))
		verificar(j.manobras.manobra_atual == m, "%s se transforma no ar" % m.nome)
		await _ate_pousar(pista)
		verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO, "%s cabe no pulo" % m.nome)
		verificar_igual(Array(combo.ids), [String(id)], "%s conta uma vez só" % m.nome)
	# Sem estalo: o giro continua de onde estava.
	await _novo_salto(pista)
	await _digitar(pista, ["E", "F", "E", "E"])
	var giro := j.manobras.rotacao_da_prancha()
	verificar(giro.length() > 100.0, "O kickflip já girou")
	j.manobras._pressionou_botao("F")
	verificar_proximo(j.manobras.rotacao_da_prancha().distance_to(giro), 0.0, 0.5, "A transformação não dá estalo")
	await _ate_pousar(pista)
	# Errada: a primeira termina normalmente.
	await _novo_salto(pista)
	await _digitar(pista, ["E", "F", "E", "D"])
	await _ate_pousar(pista)
	verificar_igual(Array(combo.ids), ["kickflip"], "Errou o resto: sai o Kickflip, sem punição")
	verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO, "Errar a transformação não derruba")
	# Tarde demais: depois de pousar não transforma.
	await _novo_salto(pista)
	await _digitar(pista, ["E", "F"])
	await _ate_pousar(pista)
	await _digitar(pista, ["E", "E"], 2)
	verificar(j.manobras._digitando == null, "No chão nada está sendo transformado")
	verificar_igual(Array(combo.ids), ["kickflip"], "Tarde demais: ficou o Kickflip")
	# Ollie neutro: sem nada liberado para o botão, sai um ollie que ainda se transforma.
	await _novo_salto(pista)
	var todas := j.manobras._disponiveis
	j.manobras._disponiveis = [BancoDeDados.manobra(&"kickflip_triplo")]
	await _digitar(pista, ["E", "F"])
	verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.NO_AR and j.manobras.manobra_atual == null, "Sai um ollie neutro")
	await _digitar(pista, ["E", "E", "F"])
	verificar(j.manobras.manobra_atual != null and j.manobras.manobra_atual.id == &"kickflip_triplo", "O ollie neutro se transforma")
	await _ate_pousar(pista)
	await _novo_salto(pista)
	await _digitar(pista, ["E", "F"])
	await _ate_pousar(pista)
	verificar_igual(Array(combo.ids), ["ollie"], "Ollie neutro sem transformar conta como Ollie")
	j.manobras._disponiveis = todas
	# No trilho: o Darkslide encaixa no fim, conta uma vez e ninguém digita manobra mista grindando.
	var trilho := pista.trilho(Vector3(0, 0.5, 9), Vector3(0, 0.5, 60))
	pista.colocar(Vector3(0, 0, 0), 0.0, 13.0)
	await pista.passos(3)
	await _digitar(pista, ["C", "B", "F", "C", "R"], 5)
	for i in 90:
		if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
			break
		await pista.passos(1)
	verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND, "O Darkslide encaixa no trilho")
	verificar_igual(Array(combo.ids), ["darkslide"], "Darkslide conta uma vez só")
	var ids := combo.ids.size()
	await _digitar(pista, ["E", "F"], 2)
	verificar(j.manobras._digitando == null and not "kickflip_triplo" in combo.ids.slice(ids), "Grindando não há o que transformar")
	trilho.queue_free()
	Salvamento.dados["fitas"] = antes
	await _desmontar_ensaio(pista)


## Enche o combo até `quantas` manobras sem repetir a física do jogo.
func _encher_combo(j: Jogador, quantas: int) -> void:
	var base := [&"kickflip", &"heelflip", &"shove_it", &"hardflip"]
	for i in quantas:
		j.combos.registrar(BancoDeDados.manobra(base[i % base.size()]))


## Aperta e solta a tecla de verdade da ação (evento de teclado, como o jogador), esperando em passos de física.
func _teclar(acao: String, passos_apertada := 3, passos_depois := 3) -> void:
	for apertada: bool in [true, false]:
		for e: InputEvent in InputMap.action_get_events(acao):
			if e is InputEventKey:
				var tecla := e.duplicate() as InputEventKey
				tecla.pressed = apertada
				Input.parse_input_event(tecla)
				break
		for i in (passos_apertada if apertada else passos_depois):
			await raiz.get_tree().physics_frame


const TECLA_DO_TOKEN := {"C": "manobra_cima", "B": "manobra_baixo", "E": "manobra_esquerda", "D": "manobra_direita", "F": "manobra_flip", "G": "manobra_giro",
	"R": "manobra_grind", "M": "manobra_maldita", "S": "manobra_flip", "K": "manobra_giro", "X": "manobra_grind"}


func _teclar_sequencia(tokens: Array) -> void:
	for t: String in tokens:
		await _teclar(TECLA_DO_TOKEN[t])


## A fita ganha no meio da fase vale na hora, no teclado, sem cortar o que está no ar nem o que está sendo digitado.
func _manobra_na_hora() -> void:
	_teste_atual = "integracao_manobra_na_hora"
	Salvamento.dados = Salvamento._dados_padrao()
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	jogo.ondas.ativo = false
	var j := jogo.jogador
	j.passiva.segurar_queda()
	var kickflip := BancoDeDados.manobra(&"kickflip")
	var maldita := BancoDeDados.manobra(&"skate_or_die")
	await _teclar_sequencia(["E", "F"])
	verificar(j.manobras.manobra_atual == null, "Sem a fita, ← F não faz Kickflip")
	await _ate_o_chao(j)
	Salvamento.ganhar_fita("manobra:kickflip")
	verificar(kickflip in j.manobras._disponiveis, "O Kickflip entra na lista no instante em que é ganho")
	await _esperar(1.0)
	await _teclar_sequencia(["E", "F"])
	verificar(j.manobras.manobra_atual == kickflip, "E sai na tecla, na mesma fase")
	# A Maldita chega por conquista com o Kickflip no ar: ele continua, e a sequência já digitada também.
	var antes := j.manobras.progresso
	var digitado := j.manobras._historico.size()
	var c := Salvamento.conquista_da_recompensa("manobra", &"skate_or_die")
	Salvamento.dados["estatisticas"][c.estatistica] = c.meta
	Salvamento.verificar_conquistas(c.estatistica)
	verificar(j.manobras.manobra_atual == kickflip and j.manobras.progresso >= antes, "Ganhar outra fita não corta a manobra no ar")
	verificar_igual(j.manobras._historico.size(), digitado, "Nem apaga o que estava sendo digitado")
	verificar(j.manobras.tem_maldita_liberada(), "A Maldita da conquista já está liberada")
	await _ate_o_chao(j)
	await _esperar(1.0)
	_encher_combo(j, 10)
	await _teclar_sequencia(Array(maldita.sequencia))
	verificar(j.manobras.manobra_atual == maldita, "A Maldita sai no teclado na mesma fase em que foi ganha")
	await _ate_o_chao(j)
	# Quem lista as manobras também enxerga na hora.
	var da_vez := raiz.get_tree().get_first_node_in_group(Constantes.GRUPO_MANOBRA_DA_VEZ) as ManobraDaVez
	var sorteadas := {}
	for i in 60:
		sorteadas[da_vez.sortear().id] = true
	da_vez.encerrar()
	verificar(sorteadas.has(&"kickflip") and sorteadas.has(&"skate_or_die"), "A Manobra da Vez já sorteia as duas novas")
	# Golpe a pé.
	await _teclar("alternar_skate", 3, 20)
	verificar(not j.no_skate, "Desceu do skate")
	Salvamento.ganhar_fita("golpe:chute")
	var chute := BancoDeDados.golpe(&"chute")
	await _teclar_sequencia(Array(chute.sequencia))
	verificar(j.combate.luta.golpe_atual == chute, "O golpe a pé sai na tecla logo depois de ganho")
	jogo.free()
	Salvamento.dados = Salvamento._dados_padrao()


func _ate_o_chao(j: Jogador) -> void:
	for i in 240:
		if j.skate.estado != ControladorDoSkate.EstadoSkate.NO_AR and j.skate.estado != ControladorDoSkate.EstadoSkate.CAIDO:
			break
		await raiz.get_tree().physics_frame
	await raiz.get_tree().physics_frame


func _malditas() -> void:
	_teste_atual = "integracao_malditas"
	var antes := _liberar_manobras()
	for quem in ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]:
		Corrimao.sortear_zumbis = false
		var pista := PistaDeEnsaio.new()
		raiz.add_child(pista)
		pista.montar(quem)
		await pista.passos(10)
		_acelerar_ensaio(pista)
		var j := pista.jogador
		j.manobras.atualizar_disponiveis()
		j.passiva.segurar_queda()
		var minhas := j.manobras._disponiveis.filter(func(m: DadosDaManobra) -> bool: return m.eh_maldita())
		verificar_igual(minhas.size(), 2, "%s tem a Maldita de todos e a dele" % quem)
		for m: DadosDaManobra in minhas:
			await _novo_salto(pista)
			_encher_combo(j, 10)
			var zumbi := pista.gerenciador.gerar(BancoDeDados.inimigo(&"tanque"), j.global_position + Vector3(4, 0, 6))
			await _digitar(pista, Array(m.sequencia))
			verificar(j.manobras.manobra_atual == m, "%s sai com combo 10" % m.nome)
			await _ate_pousar(pista)
			verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO, "%s cabe num pulo sem rampa" % m.nome)
			verificar_igual(j.combos.contagem, 11, "%s conta uma vez" % m.nome)
			verificar(zumbi.vida < zumbi.vida_maxima, "%s acerta a horda em volta" % m.nome)
			# De novo no mesmo combo: não vale e não derruba.
			await pista.passos(5)
			await _digitar(pista, Array(m.sequencia))
			verificar(j.manobras.manobra_atual != m, "%s não repete no mesmo combo" % m.nome)
			await _ate_pousar(pista)
			verificar(j.combos.contagem >= 11, "Repetir não derruba nem zera o combo")
		if quem != "bode":
			# Dono errado: a sequência da Chifrada com outro skatista é sequência errada.
			await _novo_salto(pista)
			_encher_combo(j, 10)
			await _digitar(pista, Array(BancoDeDados.manobra(&"chifrada_do_capeta").sequencia))
			verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.CAIDO, "Maldita de outro dono derruba (%s)" % quem)
		await _desmontar_ensaio(pista)
	Salvamento.dados["fitas"] = antes


func _malditas_erradas() -> void:
	_teste_atual = "integracao_malditas_erradas"
	var antes := _liberar_manobras()
	var pista: PistaDeEnsaio = await _montar_ensaio()
	_acelerar_ensaio(pista)
	var j := pista.jogador
	var m := BancoDeDados.manobra(&"skate_or_die")
	j.manobras.atualizar_disponiveis()
	j.passiva.segurar_queda()
	# Combo 9: o H só faz um som; a manobra em curso termina.
	await _novo_salto(pista)
	_encher_combo(j, 9)
	verificar(not j.manobras.pode_maldita(), "Combo 9 ainda não libera")
	await _digitar(pista, ["E", "F", "M"])
	verificar(j.manobras.manobra_atual == null or not j.manobras.manobra_atual.eh_maldita(), "Com combo 9 não sai")
	await _ate_pousar(pista)
	verificar(j.combos.contagem >= 9, "Com combo 9 o H não derruba")
	# Sequência errada com combo 10: queda feia, mais longa, e adeus combo.
	await _novo_salto(pista)
	_encher_combo(j, 10)
	verificar(j.manobras.pode_maldita(), "Combo 10 libera")
	await _digitar(pista, ["E", "F", "M"])
	verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.CAIDO, "H errado derruba")
	verificar(j.skate.duracao_da_queda > BancoDeDados.balanceamento().duracao_queda * 1.4, "A queda é mais longa")
	verificar_igual(j.combos.contagem, 0, "Perde o combo")
	# Chão no meio da Maldita: queda feia também.
	await _novo_salto(pista)
	_encher_combo(j, 10)
	await _digitar(pista, ["C", "B", "F"])
	await pista.passos(12)
	await _digitar(pista, ["G", "M"], 2)
	verificar(j.manobras.manobra_atual == m, "A Maldita começou")
	j.manobras.progresso = 0.1
	j.manobras._ao_aterrissar(0.5, 5.0)
	verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.CAIDO, "Tocar o chão no meio derruba")
	verificar(j.skate.duracao_da_queda > 1.2, "E é queda feia")
	# Teclas de verdade: ↑ ↓ J K H.
	await _novo_salto(pista)
	_encher_combo(j, 10)
	for acao in ["manobra_cima", "manobra_baixo", "manobra_flip", "manobra_giro", "manobra_maldita"]:
		Input.action_press(acao)
		await pista.passos(4)
		Input.action_release(acao)
		await pista.passos(3)
	verificar(j.manobras.manobra_atual == m, "Skate or Die sai pelas teclas de verdade")
	await _ate_pousar(pista)
	# Sem nenhuma Maldita liberada o H não faz nada.
	var todas := j.manobras._disponiveis
	j.manobras._disponiveis = todas.filter(func(x: DadosDaManobra) -> bool: return not x.eh_maldita())
	await _novo_salto(pista)
	_encher_combo(j, 10)
	await _digitar(pista, ["E", "F", "M"])
	await _ate_pousar(pista)
	verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO, "Sem Maldita liberada o H não derruba")
	Salvamento.dados["fitas"] = antes
	await _desmontar_ensaio(pista)


func _efeitos_de_manobra() -> void:
	_teste_atual = "integracao_efeitos_de_manobra"
	var pista: PistaDeEnsaio = await _montar_ensaio()
	var j := pista.jogador
	var e := j.efeitos_de_manobra
	var lendaria := BancoDeDados.manobra(&"kickflip_triplo")
	var reduzir := Configuracoes.reduzir_efeitos
	Configuracoes.reduzir_efeitos = false
	for classe in [1, 2, 3]:
		e.efeito_da_classe(RegistroDeManobras.por_classe()[classe][0], j.global_position, 4.0)
		verificar_proximo(Engine.time_scale, 1.0, 0.001, "Classe %d não mexe no tempo" % classe)
	# Classe 4 congela um instante e devolve.
	e.efeito_da_classe(BancoDeDados.manobra(&"tre_flip"), j.global_position, 6.0)
	verificar(Engine.time_scale < 0.1, "Especialista congela a imagem")
	await _esperar(0.25)
	verificar_proximo(Engine.time_scale, 1.0, 0.001, "O congelamento acaba")
	# Classe 5: câmera lenta uma vez a cada 10 s.
	e.recarga_da_lenta = 0.0
	e.efeito_da_classe(lendaria, j.global_position, 8.0)
	verificar(Engine.time_scale < 0.5, "Lendária em câmera lenta")
	await _esperar(0.2)
	verificar(j.camera.tomada > 0.5, "A câmera desce para a tomada")
	await _esperar(0.9)
	verificar_proximo(Engine.time_scale, 1.0, 0.001, "A câmera lenta acaba")
	verificar_proximo(j.camera.tomada, 0.0, 0.01, "A câmera volta ao normal")
	for i in 5:
		e.efeito_da_classe(lendaria, j.global_position, 8.0)
		verificar_proximo(Engine.time_scale, 1.0, 0.001, "Antes dos 10 s não repete")
	verificar_igual(e.lentas, 1, "Uma câmera lenta só")
	verificar(e.recarga_da_lenta > 8.0, "Faltam quase 10 s (%.1f)" % e.recarga_da_lenta)
	# Reduzir efeitos: sem mexer no tempo.
	e.recarga_da_lenta = 0.0
	Configuracoes.reduzir_efeitos = true
	e.efeito_da_classe(lendaria, j.global_position, 8.0)
	e.efeito_da_classe(BancoDeDados.manobra(&"tre_flip"), j.global_position, 6.0)
	verificar_proximo(Engine.time_scale, 1.0, 0.001, "Reduzir efeitos troca por brilho")
	Configuracoes.reduzir_efeitos = false
	# Pausa no meio.
	e.efeito_da_classe(lendaria, j.global_position, 8.0)
	verificar(Engine.time_scale < 0.5, "Câmera lenta de novo")
	raiz.get_tree().paused = true
	await _esperar(0.1)
	verificar_proximo(Engine.time_scale, 1.0, 0.001, "Pausar devolve o tempo")
	raiz.get_tree().paused = false
	# Morte no meio.
	e.recarga_da_lenta = 0.0
	e.efeito_da_classe(lendaria, j.global_position, 8.0)
	e.devolver_o_tempo()
	verificar_proximo(Engine.time_scale, 1.0, 0.001, "Morrer devolve o tempo")
	verificar(Eventos.jogador_morreu.is_connected(e.devolver_o_tempo), "A morte está ligada a isso")
	# Outro sistema assume o tempo: os efeitos largam.
	e.recarga_da_lenta = 0.0
	e.efeito_da_classe(lendaria, j.global_position, 8.0)
	Engine.time_scale = 0.55
	await _esperar(0.9)
	verificar_proximo(Engine.time_scale, 0.55, 0.001, "Não rouba a câmera lenta de outro sistema")
	Engine.time_scale = 1.0
	# Horda de 60 com combo rápido: nada de peças se acumulando.
	for i in 60:
		pista.gerenciador.gerar(BancoDeDados.inimigo(&"tanque"), Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)), false, 50.0, 0.0)
	var pior := 0.0
	for i in 40:
		var m: DadosDaManobra = [lendaria, BancoDeDados.manobra(&"tre_flip"), BancoDeDados.manobra(&"kickflip"), BancoDeDados.manobra(&"skate_or_die")][i % 4]
		var comeco := Time.get_ticks_usec()
		e.ao_concluir(m, {"raio": 8.0, "critico": i % 3 == 0}, j.global_position, Color.WHITE)
		if i > 3:
			pior = maxf(pior, (Time.get_ticks_usec() - comeco) / 1000.0)
		await pista.passos(3)
	verificar(e._emissores.size() <= EfeitosDeManobra.MAXIMO_EMISSORES, "Emissores reaproveitados")
	verificar(e._rachaduras.size() <= EfeitosDeManobra.MAXIMO_RACHADURAS, "Rachaduras reaproveitadas")
	verificar(EfeitosVisuais._pool_aneis.size() <= EfeitosVisuais.MAXIMO_ANEIS, "Anéis reaproveitados")
	verificar(pior < 8.0, "O efeito não trava o quadro (%.1f ms no pior)" % pior)
	await _esperar(1.5)
	var sobras := EfeitosVisuais.container(raiz.get_tree()).get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Maldita"))
	verificar_igual(sobras.size(), 0, "Os objetos das Malditas somem")
	# Troca de cena no meio da câmera lenta.
	e.devolver_o_tempo()
	e.recarga_da_lenta = 0.0
	e.efeito_da_classe(lendaria, j.global_position, 8.0)
	verificar(Engine.time_scale < 0.5, "Lenta antes de sair")
	pista.queue_free()
	await raiz.get_tree().process_frame
	await raiz.get_tree().process_frame
	verificar_proximo(Engine.time_scale, 1.0, 0.001, "Sair da cena devolve o tempo")
	Configuracoes.reduzir_efeitos = reduzir
	Corrimao.sortear_zumbis = true


## Da vida cheia ninguém morre num golpe só, por mais forte que seja o chefe.
func _golpe_maximo() -> void:
	_teste_atual = "integracao_golpe_maximo"
	var pista: PistaDeEnsaio = await _montar_ensaio()
	var j := pista.jogador
	j.vida = j.atributos.vida_maxima
	j.receber_dano(5000.0, j.global_position + Vector3(2, 0, 0))
	verificar(j.vida > 0.0, "Sobrevive a um golpe da vida cheia (%.0f)" % j.vida)
	verificar(j.vida <= j.atributos.vida_maxima * 0.5, "Mas dói muito")
	await _esperar(0.8)
	j.receber_dano(5000.0, j.global_position + Vector3(2, 0, 0))
	verificar(j.vida <= 0.0, "O segundo derruba")
	await _desmontar_ensaio(pista)


func _corrimao() -> void:
	_teste_atual = "integracao_corrimao"
	var pista: PistaDeEnsaio = await _montar_ensaio()
	var j := pista.jogador
	var c := j.corrimao
	j.passiva.segurar_queda()  # Gasta a Teimosia do Bode: aqui cair é cair.
	var explosoes := []
	c.explodiu.connect(func(carga: float): explosoes.append(carga))
	var longo := pista.trilho(Vector3(0, 0.6, 0), Vector3(0, 0.6, 90))
	# Turbina: sai mais rápido do que entrou, com carga.
	_deslizar(pista, longo, 0.02, 8.0)
	verificar(c.mult_do_pulso() < 1.05, "O pulso começa em 1×")
	await _equilibrar(pista, 120)
	verificar(c.no_trilho(), "Respondendo certo, continua no trilho")
	verificar(j.velocidade_horizontal() > 10.0, "O corrimão acelera (%.1f m/s)" % j.velocidade_horizontal())
	verificar(c.carga > 0.5, "Carrega com o tempo e com a reação perfeita (%.2f)" % c.carga)
	verificar(c.mult_do_pulso() > 1.9, "O pulso cresce com a carga")
	# Quem está em cima do trilho voa; quem está do lado não alcança.
	var parado := pista.gerenciador.gerar(BancoDeDados.inimigo(&"comum"), j.global_position + Vector3(0, -0.6, 6.0))
	parado.ia.set_physics_process(false)
	await _equilibrar(pista, 50)
	verificar(parado.vida < parado.vida_maxima, "Zumbi em cima do trilho leva dano e voa")
	var vida := j.vida
	var vizinho := pista.gerenciador.gerar(BancoDeDados.inimigo(&"comum"), j.global_position + Vector3(0.8, -0.6, 0.0))
	vizinho.rumo = -PI * 0.5
	SistemaDeAtaque.golpe_corpo_a_corpo(vizinho, j, 3.0)
	verificar_proximo(j.vida, vida, 0.01, "Zumbi comum não alcança quem está no trilho")
	# Explosão ao sair.
	var alvo := pista.gerenciador.gerar(BancoDeDados.inimigo(&"tanque"), j.global_position + Vector3(4.5, -0.6, 3.0))
	await pista.passos(2)
	var antes := alvo.vida
	j.manobras._pressionou_pulo()
	verificar(explosoes.size() == 1 and explosoes[0] > 0.5, "Pular do trilho solta a explosão da carga")
	verificar(alvo.vida < antes, "A explosão acerta quem está a 5 m")
	verificar(c.carga == 0.0, "A carga foi gasta")
	await pista.passos(70)
	# Tropeços: dois seguidos derrubam e a carga se perde.
	explosoes.clear()
	_deslizar(pista, longo, 0.02, 8.0)
	c.carga = 0.8
	c.equilibrio.pender(1)
	Input.action_press("mover_direita")
	await pista.passos(2)
	verificar(c.no_trilho() and c.equilibrio.tropecos == 1, "Lado errado: um tropeço")
	c.equilibrio.pender(-1)
	await pista.passos(45)
	verificar(j.skate.estado == ControladorDoSkate.EstadoSkate.CAIDO, "Tecla segurada não conta: segundo tropeço derruba")
	verificar(explosoes.is_empty() and c.carga == 0.0, "Cair perde a carga, sem explosão")
	PistaDeEnsaio.soltar_teclas()
	await pista.passos(70)
	# Perfeito: impulso e carga.
	_deslizar(pista, longo, 0.02, 8.0)
	await pista.passos(2)
	c.equilibrio.pender(1)
	var rapidez := j.velocidade_horizontal()
	var carga := c.carga
	Input.action_press("mover_esquerda")
	await pista.passos(2)
	PistaDeEnsaio.soltar_teclas()
	verificar(j.velocidade_horizontal() > rapidez + 0.8 and c.carga > carga + 0.09, "Reação perfeita dá impulso e carga")
	# Linha: o ollie encaixa no próximo trilho e a carga continua.
	var a := pista.trilho(Vector3(40, 0.6, 0), Vector3(40, 0.6, 14))
	var b := pista.trilho(Vector3(40.8, 0.9, 19), Vector3(40.8, 0.9, 40))
	Trilho.ligar_linhas([longo, a, b])
	explosoes.clear()
	_deslizar(pista, a, 0.6, 9.0)
	c.carga = 0.5
	await pista.passos(12)
	j.manobras._pressionou_pulo()
	verificar(c.alvo == b, "O ollie mira o próximo trilho da linha")
	await _ate(pista, func(): return c.no_trilho(), 70)
	verificar(c.no_trilho() and j.skate.trilho_atual == b, "Cai no segundo trilho")
	verificar(c.carga >= 0.5 and explosoes.is_empty(), "A carga atravessa o pulo")
	verificar_igual(c.trilhos_na_linha, 2, "Conta dois trilhos na linha")
	# Zumbi agarrado: por cima rende bônus e não encerra.
	_deslizar(pista, longo, 0.05, 9.0)
	c.carga = 0.3
	verificar(c.agarrar_zumbi(longo, j.skate._parametro_grind, 1.0, 9.0), "Um zumbi se agarra ao trilho à frente")
	var zumbi := c.obstaculo
	await _ate(pista, func(): return zumbi.parametro * 90.0 - j.global_position.z < 3.2, 90)
	j.manobras._pressionou_pulo()
	await _ate(pista, func(): return c.no_trilho(), 70)
	verificar(c.no_trilho() and j.skate.trilho_atual == longo, "Volta ao mesmo trilho por cima do zumbi")
	verificar("Por Cima" in j.combos.nomes_no_combo and not zumbi.agarrado, "Pular o zumbi rende bônus")
	verificar(c.carga > 0.3 and c.equilibrio.tropecos == 0, "A linha segue com a carga")
	c.agarrar_zumbi(longo, j.skate._parametro_grind, 1.0, 9.0)
	zumbi = c.obstaculo
	c.equilibrio._proxima = 9.0
	await _ate(pista, func(): return not zumbi.agarrado, 120)
	verificar_igual(c.equilibrio.tropecos, 1, "Encostar no zumbi é um tropeço")
	# Itens em cima dos trilhos: só deslizando.
	var recompensas := SistemaDeRecompensas.new()
	pista.add_child(recompensas)
	recompensas.configurar(j, null, null)
	var itens := ItensDosTrilhos.new()
	itens.jogador = j
	itens.recompensas = recompensas
	pista.add_child(itens)
	itens.set_physics_process(false)
	pista.colocar(Vector3(40, 0, 7), 0.0, 0.0)
	itens.atualizar(1.0)
	var no_a: Array = itens._fileiras[a]["itens"]
	verificar(no_a.size() >= 5, "Trilho comprido ganha uma fileira de itens")
	await pista.passos(40)
	verificar(no_a.filter(func(i): return i.get("coletado", false)).is_empty(), "Do chão não dá para pegar")
	_deslizar(pista, a, 0.05, 9.0)
	await _equilibrar(pista, 70)
	verificar(not no_a.filter(func(i): return i.get("coletado", false)).is_empty(), "Deslizando, pega")
	await _desmontar_ensaio(pista)


func _ate(pista: PistaDeEnsaio, condicao: Callable, quadros: int) -> void:
	for i in quadros:
		if condicao.call():
			return
		await pista.passos(1)


## Todo ataque de chefe tem uma derrapada que tira ileso quem estava parado no pior ponto.
func _chefes_desviaveis() -> void:
	_teste_atual = "integracao_chefes_desviaveis"
	await _ensaiar_ataques(false, 1)


## Enfurecido (rajadas maiores, ondas em dobro), com as duas cargas.
func _chefes_desviaveis_enfurecidos() -> void:
	_teste_atual = "integracao_chefes_enfurecidos"
	await _ensaiar_ataques(true, 2)


func _ensaiar_ataques(fase2: bool, cargas: int) -> void:
	seed(4)
	var reduzir := Configuracoes.reduzir_efeitos
	var automatica := Configuracoes.camera_automatica
	Configuracoes.reduzir_efeitos = true
	Configuracoes.camera_automatica = false
	var pista: PistaDeEnsaio = await _montar_ensaio()
	pista.acelerar(EnsaioDeChefe.VEZES)
	var ensaio := EnsaioDeChefe.new(pista)
	for ataque: String in AtaquesDeChefes.NOMES:
		var r: Dictionary = await ensaio.procurar(ataque, fase2, cargas)
		if ataque in ["invocar", "apito"]:
			verificar(not r["acerta"], "%s não fere direto" % ataque)
			continue
		verificar(r["acerta"], "%s deveria acertar quem fica parado no pior ponto" % ataque)
		verificar(not (r["saida"] as Array).is_empty(), "%s: nenhuma derrapada tira o skatista ileso (%d tentativas)" % [ataque, r["tentativas"]])
		print("    %-20s golpe em %.2f s, saída %s (%d ensaios)" % [ataque, r["momento"], str(r["saida"]), r["tentativas"]])
	pista.velocidade_normal()
	Configuracoes.reduzir_efeitos = reduzir
	Configuracoes.camera_automatica = automatica
	await _desmontar_ensaio(pista)


## Sem derrapar também tem saída: andar para longe, pular, ou os dois.
func _chefes_sem_derrapar() -> void:
	_teste_atual = "integracao_chefes_sem_derrapar"
	seed(4)
	Configuracoes.reduzir_efeitos = true
	var automatica := Configuracoes.camera_automatica
	Configuracoes.camera_automatica = false
	var pista: PistaDeEnsaio = await _montar_ensaio()
	pista.acelerar(EnsaioDeChefe.VEZES)
	var ensaio := EnsaioDeChefe.new(pista)
	for ataque: String in AtaquesDeChefes.NOMES:
		if ataque in ["invocar", "apito"]:
			continue
		var dados := EnsaioDeChefe.maior_chefe_com(ataque)
		var momento: float = await ensaio.rodar(ataque, dados, false, [])
		var saida: String = await ensaio.sem_derrapar(ataque, dados, false, momento)
		verificar(saida != "", "%s: dá para sair sem derrapar" % ataque)
		if ataque in AtaquesDeChefes.PELO_AR:
			var pelo_ar := false
			for antes: float in [0.12, 0.2, 0.3, 0.4]:
				var apanhou: float = await ensaio.rodar(ataque, dados, false, [], maxf(momento - antes, 0.1))
				pelo_ar = pelo_ar or apanhou < 0.0 or apanhou > momento + 0.8
				# O encher puxa: pula e vira para o lado, senão rola até encostar nele.
				if not pelo_ar and ataque == "encher":
					pelo_ar = await ensaio.rodar(ataque, dados, false, [], maxf(momento - antes, 0.1), "mover_direita") < 0.0
			verificar(pelo_ar, "%s: um ollie na hora certa resolve" % ataque)
		print("    %-20s sem derrapar: %s" % [ataque, saida])
	pista.velocidade_normal()
	Configuracoes.camera_automatica = automatica
	await _desmontar_ensaio(pista)


func _chefe_na_pista(pista: PistaDeEnsaio, dados: DadosDoChefe, forma := 0, onde := Vector3(0, 0.05, 9)) -> Chefe:
	var chefe := Chefe.new()
	chefe.configurar(dados, pista.jogador, 1.0, 0.1)
	chefe.position = onde
	pista.add_child(chefe)
	if forma > 0:
		chefe.vestir_forma(forma)
		chefe.vida = chefe.vida_maxima * float(dados.forma(forma)["limite"])
	chefe.rig.raiz.position.y = 0.0
	chefe.invulneravel = false
	chefe.estado = Chefe.Estado.PERSEGUINDO
	chefe._recarga_ataque = 99.0
	return chefe


## Cada chefe passa por todas as formas, na ordem, por mais forte que seja o golpe; tudo o que ele tinha no jogo some.
func _formas_e_limites() -> void:
	_teste_atual = "integracao_formas_e_limites"
	var pista: PistaDeEnsaio = await _montar_ensaio()
	for dados: DadosDoChefe in BancoDeDados.chefes():
		pista.colocar(Vector3.ZERO)
		var chefe := _chefe_na_pista(pista, dados)
		await pista.passos(2)
		var vistas := [0]
		var corpos := [chefe.rig]
		chefe.forma_alterada.connect(func(n: int) -> void: vistas.append(n))
		for n in range(1, dados.formas.size()):
			chefe._iniciar_ataque(9.0)
			await pista.passos(3)
			pista.gerenciador.disparar_projetil(chefe.global_position + Vector3(0, 2, 0), Vector3(1, 0, 0), 1.0, 5.0, 20.0, Color.WHITE)
			var limite := chefe.vida_maxima * float(dados.formas[n]["limite"])
			chefe.invulneravel = false
			chefe._casca = null
			chefe.receber_dano(chefe.vida_maxima * 5.0, {"tipo": "manobra", "classe": 6})
			verificar_proximo(chefe.vida, limite, 1.0, "%s: a vida para no começo da forma %d" % [dados.id, n + 1])
			verificar_igual(chefe.receber_dano(500.0, {"tipo": "manobra"}), 0.0, "%s: invencível na troca" % dados.id)
			verificar(pista.gerenciador._projeteis_ativos.is_empty(), "%s: os projéteis somem" % dados.id)
			await pista.passos(3)
			verificar(chefe.estado == Chefe.Estado.PERSEGUINDO and not chefe.invulneravel and chefe.ataque_atual == null, "%s: volta a lutar" % dados.id)
			verificar(not chefe.rig in corpos, "%s: o corpo da forma %d é outro" % [dados.id, n + 1])
			corpos.append(chefe.rig)
			verificar_proximo((chefe._forma.shape as CapsuleShape3D).radius, dados.raio_colisao, 0.001, "%s: a colisão não muda com o corpo" % dados.id)
			verificar(chefe.perigo != null if String(dados.formas[n]["perigo"]) != "" else chefe.perigo == null, "%s: perigo da arena só na forma que tem" % dados.id)
			await pista.passos(8)
		verificar_igual(vistas, range(dados.formas.size()), "%s: passa por todas, na ordem" % dados.id)
		var perigo := chefe.perigo
		chefe.invulneravel = false
		chefe.receber_dano(chefe.vida_maxima, {"tipo": "manobra", "classe": 6})
		verificar(not chefe.esta_vivo(), "%s: a última forma cai" % dados.id)
		Engine.time_scale = 1.0
		if perigo:
			await pista.passos(60)
			verificar(not is_instance_valid(perigo), "%s: o perigo da arena some em até 1 s" % dados.id)
		chefe.queue_free()
		await pista.passos(2)
	await _esperar_real(0.7)
	await _desmontar_ensaio(pista)


## A cena da troca com o skatista em cada situação: nada se perde, ninguém se machuca e o jogo sempre volta.
func _troca_de_forma() -> void:
	_teste_atual = "integracao_troca_de_forma"
	TrocaDeForma.ativa = true
	Salvamento.dados["formas_vistas"] = []
	var pista: PistaDeEnsaio = await _montar_ensaio()
	pista.process_mode = Node.PROCESS_MODE_PAUSABLE  # como na partida: o executor dos testes roda até pausado
	var j := pista.jogador
	var trilho := pista.trilho(Vector3(-20, 0.6, -6), Vector3(20, 0.6, -6))
	var zelador := BancoDeDados.chefe(&"zelador")
	var duracoes := []
	for caso: String in ["no chão", "no ar", "no trilho", "caído", "a pé", "preso", "morrendo", "pausando", "pulando a cena"]:
		pista.colocar(Vector3.ZERO, 0.0, 6.0)
		var chefe := _chefe_na_pista(pista, zelador)
		await pista.passos(3)
		j.combos.contagem = 7
		j.combos.multiplicador = 3.0
		j.combos.tempo_restante = 2.0
		match caso:
			"no ar": j.velocity.y = 7.0
			"no trilho":
				pista.colocar(trilho.ponto_em(0.3), FuncoesAuxiliares.rumo_da_direcao(trilho.direcao()), 8.0)
				j.skate.iniciar_grind(BancoDeDados.manobra(&"fifty_fifty"), trilho)
				j.combos.contagem = 7
				j.combos.tempo_restante = 2.0
			"caído": j.skate.cair("teste")
			"a pé": j.alternar_modo()
			"preso": j.prender(3.0)
			"morrendo": j.estado = Jogador.Estado.MORTO
		await pista.passos(2)
		var antes := {"pos": j.global_position, "vel": j.velocity, "estado": j.skate.estado, "vida": j.vida, "combo": j.combos.contagem, "carga": j.corrimao.carga, "a_pe": j.no_skate}
		if caso == "pausando":
			raiz.get_tree().paused = true
		var comeco := Time.get_ticks_msec()
		chefe._sair_da_forma()
		if caso == "pausando":
			await _esperar_real(0.3)
			verificar(not TrocaDeForma.em_curso and chefe.forma == 0, "Com o jogo pausado, a troca espera")
			raiz.get_tree().paused = false
		await raiz.get_tree().physics_frame
		await raiz.get_tree().process_frame
		if caso == "morrendo":
			await pista.passos(3)
			verificar(not TrocaDeForma.em_curso and chefe.forma == 1 and not raiz.get_tree().paused, "Sem skatista de pé, troca sem cena")
			j.estado = Jogador.Estado.NORMAL
		else:
			verificar(TrocaDeForma.em_curso and raiz.get_tree().paused, "%s: a cena para o jogo" % caso)
			var parado := {"pos": j.global_position, "vel": j.velocity}
			await _esperar_real(0.35)
			verificar(j.global_position.distance_to(antes["pos"]) < 0.8 and j.vida == antes["vida"], "%s: o skatista não sai do lugar nem se machuca" % caso)
			if caso == "pulando a cena":
				var tecla := InputEventAction.new()
				tecla.action = "pular"
				tecla.pressed = true
				Input.parse_input_event(tecla)
				await raiz.get_tree().process_frame
				Input.action_release("pular")
			await _ate_que(func() -> bool: return not TrocaDeForma.em_curso, 4.0)
			duracoes.append((Time.get_ticks_msec() - comeco) / 1000.0)
			verificar(j.global_position.distance_to(parado["pos"]) < 0.6 and j.velocity.distance_to(parado["vel"]) < 1.2, "%s: volta com o mesmo embalo (%s e %s)" % [caso, parado["vel"], j.velocity])
			verificar(j.skate.estado == antes["estado"] or caso == "no chão", "%s: volta na mesma situação" % caso)
			verificar_igual(j.combos.contagem, antes["combo"], "%s: o combo volta inteiro" % caso)
			verificar_proximo(j.corrimao.carga, antes["carga"], 0.02, "%s: a carga do corrimão volta inteira" % caso)
			verificar(not raiz.get_tree().paused and raiz.get_viewport().get_camera_3d() == j.camera.get_viewport().get_camera_3d(), "%s: jogo e câmera de volta" % caso)
			verificar(j.receber_dano(10.0, Vector3.INF) == false, "%s: um instante protegido na volta" % caso)
		verificar(chefe.forma == 1 and not chefe.invulneravel, "%s: o chefe volta na forma nova" % caso)
		verificar_igual(raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES).filter(func(c: Node) -> bool: return not c.is_queued_for_deletion()).size(), 1, "%s: um chefe só" % caso)
		chefe.queue_free()
		await pista.passos(3)
	verificar(duracoes[0] > 1.8 and duracoes[0] < 2.8, "Dois segundos na primeira vez (%.2f)" % duracoes[0])
	verificar(duracoes[1] < 1.6, "Um segundo daí em diante (%.2f)" % duracoes[1])
	verificar(duracoes[-1] < 1.0, "Pulando, acaba logo (%.2f)" % duracoes[-1])
	verificar("zelador:1" in Salvamento.dados["formas_vistas"], "A forma vista fica guardada")
	TrocaDeForma.ativa = false
	Salvamento.dados["formas_vistas"] = []
	await _desmontar_ensaio(pista)


## O perigo da última forma: avisa 1,5 s, deixa metade do chão livre, não pega quem está no ar nem no trilho e fere quem fica.
func _perigos_da_arena() -> void:
	_teste_atual = "integracao_perigos_da_arena"
	seed(9)
	var pista: PistaDeEnsaio = await _montar_ensaio()
	pista.gerenciador.pode = false
	var j := pista.jogador
	for dados: DadosDoChefe in BancoDeDados.chefes():
		if dados.eh_mini:
			continue
		pista.colocar(Vector3.ZERO)
		var chefe := _chefe_na_pista(pista, dados, 0, Vector3(0, 0.05, 60))
		chefe.set_physics_process(false)
		var p := PerigoDaArena.criar(chefe, String(dados.formas[2]["perigo"]))
		p.centro = Vector3.ZERO
		await pista.passos(1)
		var pior := 0.0
		for vez in 30:
			p.sortear()
			var dentro := 0
			var pegos := 0
			for x in range(-20, 21):
				for z in range(-20, 21):
					var q := Vector3(x, 0, z) * p.raio / 20.0
					if q.length() <= p.raio:
						dentro += 1
						pegos += int(p.pega(q))
			pior = maxf(pior, pegos / float(dentro))
		verificar(pior <= 0.5 and pior > 0.05, "%s: metade do chão livre (pega %d%%)" % [p.tipo, roundi(pior * 100.0)])
		# Um ciclo: o skatista parado bem na marca.
		p.marcas.clear()
		p._relogio = 0.0
		await pista.passos(2)
		verificar(not p.marcas.is_empty() and not p.valendo, "%s: primeiro avisa" % p.tipo)
		var onde := Vector3.ZERO
		for i in 400:
			var q := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf() * p.raio * 0.9
			if p.pega(q):
				onde = q
				break
		pista.colocar(onde)
		var vida := j.vida
		await pista.passos(80)
		verificar(not p.valendo and j.vida == vida, "%s: 1,3 s depois ainda é só aviso" % p.tipo)
		# No ar, passa.
		await pista.passos(8)
		j.global_position = onde + Vector3(0, 2.6, 0)
		j.velocity = Vector3(0, 3.0, 0)
		await pista.passos(14)
		verificar(p.valendo and j.vida == vida, "%s: no ar não pega" % p.tipo)
		if p.tipo == "sabao":
			pista.colocar(onde, 0.0, 9.0)
			var de := j.global_position
			await pista.passos(10)
			verificar(j.vida == vida and de.distance_to(j.global_position) > 0.8, "sabao: escorrega e não fere")
		else:
			pista.colocar(onde)
			await pista.passos(12)
			verificar(j.vida < vida, "%s: quem fica apanha" % p.tipo)
		p.sumir()
		await pista.passos(50)
		verificar(not is_instance_valid(p), "%s: some em menos de 1 s" % dados.id)
		chefe.queue_free()
		await pista.passos(2)
	await _desmontar_ensaio(pista)


## Melhorias mudam o visual: cada uma ganha uma peça no corpo ou no skate (que acompanha o
## osso), o corpo pisca na cor da categoria e, com muitas melhorias, surge a aura.
func _visual_das_melhorias() -> void:
	_teste_atual = "integracao_visual_melhorias"
	var jogo := _novo_jogo(0)
	await _esperar(0.6)
	var jogador := jogo.jogador
	var visual := jogador.get_node_or_null("VisualDasMelhorias") as VisualDasMelhorias
	verificar(visual != null, "O jogador tem o visual das melhorias")
	if visual == null:
		jogo.queue_free()
		return
	verificar(visual.quantidade_de_pecas("capacete_rachado") == 0, "Sem a melhoria, sem capacete")
	var malhas_antes := jogador.animacoes.rig.malhas.size()
	jogo.melhorias.escolher(BancoDeDados.melhoria(&"capacete_rachado"))
	await _esperar(0.1)
	verificar(visual.quantidade_de_pecas("capacete_rachado") >= 1, "Escolher o capacete põe o capacete na cabeça")
	var capacete := visual._pecas["capacete_rachado"][0] as Node3D
	verificar(capacete.get_parent().get_parent() is BoneAttachment3D and (capacete.get_parent().get_parent() as BoneAttachment3D).bone_name == "Head",
		"O capacete acompanha o osso da cabeça")
	verificar(jogador.animacoes.rig.malhas.size() > malhas_antes, "A peça nova pisca junto com o corpo (entra nas malhas do modelo)")
	# Subir de nível troca a peça (sem acumular cópias).
	jogo.melhorias.escolher(BancoDeDados.melhoria(&"capacete_rachado"))
	await _esperar(0.1)
	var capacetes := 0
	for no in jogador.animacoes.rig.find_children("*", "MeshInstance3D", true, false):
		if is_instance_valid(no) and not no.is_queued_for_deletion() and visual._pecas["capacete_rachado"].has(no):
			capacetes += 1
	verificar(capacetes == visual.quantidade_de_pecas("capacete_rachado"), "Subir de nível substitui a peça antiga")
	# Peças do skate e aura.
	verificar(not visual.tem_aura(), "Sem aura com poucas melhorias")
	for id in [&"skate_flamejante", &"giro_mortal", &"rodas_eletricas", &"mola_no_shape"]:
		jogo.melhorias.escolher(BancoDeDados.melhoria(id))
	await _esperar(0.3)
	verificar(visual.quantidade_de_pecas("giro_mortal") >= 1 and visual._serra != null, "Giro Mortal põe uma serra no nariz do skate")
	verificar(visual.tem_aura(), "Com 6 níveis de melhoria aparece a aura sob o skate")
	# Todas as melhorias montam sem erro.
	for m in BancoDeDados.melhorias():
		Corrida.melhorias[String(m.id)] = (m as DadosDaMelhoria).nivel_maximo
		Eventos.melhoria_escolhida.emit(m, (m as DadosDaMelhoria).nivel_maximo)
	await _esperar(0.3)
	var com_peca := 0
	for m in BancoDeDados.melhorias():
		if visual.quantidade_de_pecas(String(m.id)) > 0:
			com_peca += 1
	verificar(com_peca == BancoDeDados.melhorias().size(), "Toda melhoria tem uma peça visual (%d de %d)" % [com_peca, BancoDeDados.melhorias().size()])
	jogo.queue_free()
	await _esperar(0.3)


## Zumbis: lotação limitada, vagantes espalhados pelo bairro (longe do jogador e uns dos
## outros), percepção (acordam quando o jogador chega perto) e desistência (perseguidor que
## fica muito para trás volta a vagar).
func _distribuicao_de_zumbis() -> void:
	_teste_atual = "integracao_distribuicao"
	var jogo := _novo_jogo(0)
	await _esperar(0.5)
	var ondas := jogo.ondas
	var gerenciador := jogo.inimigos
	var jogador := jogo.jogador
	# Adianta o relógio: lotação cheia.
	ondas.tempo = 260.0
	jogo.dificuldade.tempo = 260.0
	await _esperar(7.0)
	var lotacao := ondas._limite_atual()
	var vivos := gerenciador.quantidade_viva()
	var contagem := gerenciador.contar_por_estado()
	verificar(vivos <= lotacao + 6, "Zumbis vivos (%d) não passam da lotação da fase (%d)" % [vivos, lotacao])
	verificar(lotacao <= gerenciador.limite * 0.45, "A primeira fase tem lotação moderada (%d de %d)" % [lotacao, gerenciador.limite])
	verificar(contagem.y >= 4, "Há vagantes espalhados pelo bairro (%d)" % contagem.y)
	verificar(contagem.x >= 4, "Há perseguidores perto do jogador (%d)" % contagem.x)
	var vagantes: Array = []
	for inimigo: Inimigo in gerenciador.ativos:
		if inimigo.esta_vivo() and inimigo.ia.esta_vagando():
			vagantes.append(inimigo)
	var longe := 0
	var juntos := 0
	for i in vagantes.size():
		var a: Inimigo = vagantes[i]
		if FuncoesAuxiliares.distancia_horizontal(a.global_position, jogador.global_position) > 30.0:
			longe += 1
		for k in range(i + 1, vagantes.size()):
			if FuncoesAuxiliares.distancia_horizontal(a.global_position, (vagantes[k] as Inimigo).global_position) < 3.0:
				juntos += 1
	verificar(longe >= vagantes.size() * 0.7, "Os vagantes ficam longe do jogador (%d de %d)" % [longe, vagantes.size()])
	verificar(juntos <= vagantes.size() / 3, "Os vagantes ficam espalhados, não amontoados (%d pares colados)" % juntos)
	# Percepção: um vagante a 10 m acorda e persegue.
	ondas.ativo = false
	gerenciador.limpar_todos(false)
	await _esperar(0.2)
	var dados := BancoDeDados.inimigo(&"comum")
	var perto := gerenciador.gerar(dados, gerenciador.ponto_navegavel(jogador.global_position + Vector3(10, 0, 0)))
	perto.ia.vagar_em(perto.global_position)
	var distante := gerenciador.gerar(dados, gerenciador.ponto_navegavel(jogador.global_position + Vector3(0, 0, -45)))
	distante.ia.vagar_em(distante.global_position)
	await _esperar(0.8)
	verificar(not perto.ia.esta_vagando(), "Vagante a 10 m percebe o jogador e passa a perseguir")
	verificar(distante.ia.esta_vagando(), "Vagante a 45 m continua vagando")
	# Desistência: perseguidor muito longe volta a vagar.
	var fujao := gerenciador.gerar(dados, gerenciador.ponto_navegavel(jogador.global_position + Vector3(-70, 0, 0)))
	await _esperar(0.8)
	verificar(fujao.ia.esta_vagando(), "Perseguidor a 70 m desiste e volta a vagar")
	jogo.queue_free()
	await _esperar(0.3)


## Poderes da v4 ligados no máximo, com zumbis em volta: todos machucam e nada quebra.
func _poderes_em_acao() -> void:
	_teste_atual = "integracao_poderes"
	var jogo := _novo_jogo(0)
	await _esperar(1.5)
	var jogador := jogo.jogador
	if jogador == null or jogador.poderes == null or jogador.passiva == null:
		verificar(false, "O jogador deve nascer com o sistema de poderes e a passiva")
		jogo.queue_free()
		await _esperar(0.3)
		return
	jogo.ondas.ativo = false
	jogador.atributos.reducao_dano = 1.0
	var tipos := {}
	var ao_dano := func(_posicao: Vector3, valor: float, _critico: bool, _cor: Color): tipos["total"] = float(tipos.get("total", 0.0)) + valor
	Eventos.dano_causado.connect(ao_dano)
	# A pé: berro, corrente, latas, cachorro, microfonia, ratazanas, tijolos e bumerangue.
	if jogador.no_skate:
		jogador.alternar_modo()
	for hab in ["berro_do_bode", "corrente", "latas_bomba", "cachorro_punk", "microfonia", "ratazanas", "chuva_de_tijolos",
			"shape_bumerangue", "boombox", "clone_fantasma", "rojao", "trilha_de_gasolina", "camera_lenta"]:
		jogador.atributos.habilidades[hab] = 5
	for i in 12:
		var angulo := TAU * i / 12.0
		jogo.ondas.gerar_um(jogador.global_position + Vector3(cos(angulo), 0, sin(angulo)) * (4.0 + (i % 3) * 2.0))
	await _esperar(5.0)
	verificar(float(tipos.get("total", 0.0)) > 200.0, "Os poderes devem machucar a horda (%.0f)" % float(tipos.get("total", 0.0)))
	verificar(jogador.poderes._caes.size() == 1, "Cachorro Punk deve seguir o jogador")
	# Fusões: matilha (3 cães) e shape acorrentado (órbita).
	jogador.atributos.habilidades["matilha_fantasma"] = 1
	jogador.atributos.habilidades["shape_acorrentado"] = 1
	await _esperar(0.6)
	verificar_igual(jogador.poderes._caes.size(), 3, "Matilha Fantasma: três cães")
	verificar(jogador.poderes._orbita != null and jogador.poderes._orbita.visible, "Shape Acorrentado gira em volta")
	verificar(is_equal_approx(Engine.time_scale, 1.0) or jogador.poderes.camera_lenta_ativa(), "Câmera lenta não pode prender o tempo")
	Eventos.dano_causado.disconnect(ao_dano)
	jogo.queue_free()
	await _esperar(0.3)
	verificar(is_equal_approx(Engine.time_scale, 1.0), "Sair da fase devolve o tempo normal")


## Pontos do mapa (Pizzaria): cada tipo aparece, quebra, paga, cura, lança e abre escolhas.
func _pontos_do_mundo() -> void:
	_teste_atual = "integracao_mundo"
	var jogo := _novo_jogo(1)
	await _esperar(1.5)
	var jogador := jogo.jogador
	if jogador == null:
		verificar(false, "Jogador deve nascer na Pizzaria")
		jogo.queue_free()
		await _esperar(0.3)
		return
	jogo.ondas.ativo = false
	var por_tipo := {}
	for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
		if no is PontoDoMundo and jogo.is_ancestor_of(no):
			var nome: String = (no.get_script() as Script).get_global_name()
			if not por_tipo.has(nome):
				por_tipo[nome] = []
			por_tipo[nome].append(no)
	for tipo in ["LinhaDeFio", "Lancador", "Destrutivel", "Gap", "MaquinaDeRefri", "Cofre", "Esconderijo", "Sobrevivente", "Sucateiro"]:
		verificar(por_tipo.has(tipo), "Pizzaria deve ter %s" % tipo)
	verificar(por_tipo.get("Gap", []).size() >= 3, "Pizzaria deve ter vários gaps com nome")
	verificar(por_tipo.get("Destrutivel", []).size() >= 8, "Pizzaria deve ter vários destrutíveis")
	for linha in por_tipo.get("LinhaDeFio", []):
		var fio := (linha as LinhaDeFio).trilho
		verificar(fio != null and fio.is_in_group(Constantes.GRUPO_TRILHOS), "O fio do poste deve ser um trilho de grind")
	# Destrutível: quebrar conta na estatística e não quebra duas vezes.
	var destruidos_antes: int = Salvamento.estatistica("destruidos")
	var alvo := por_tipo["Destrutivel"][0] as Destrutivel
	alvo.quebrar()
	alvo.quebrar()
	verificar(alvo.quebrado, "Destrutível deve quebrar")
	verificar_igual(Salvamento.estatistica("destruidos") - destruidos_antes, 1, "Quebrar conta uma vez só")
	# Gap: a primeira vez vale mais e conta como novo.
	var gap := por_tipo["Gap"][0] as Gap
	var pontos_antes := Corrida.pontuacao
	var novos := []
	var ao_gap := func(nome: String, primeira: bool): novos.append(primeira)
	Eventos.gap_concluido.connect(ao_gap)
	gap.completar()
	var ganho_primeiro := Corrida.pontuacao - pontos_antes
	gap._recarga = 0.0
	pontos_antes = Corrida.pontuacao
	gap.completar()
	var ganho_segundo := Corrida.pontuacao - pontos_antes
	Eventos.gap_concluido.disconnect(ao_gap)
	verificar(gap.feito and novos == [true, false], "Gap: primeiro é novo, o segundo não (%s)" % [novos])
	verificar(ganho_primeiro > ganho_segundo and ganho_segundo > 0, "Gap repetido vale menos (%d, %d)" % [ganho_primeiro, ganho_segundo])
	# Máquina de refri: 3 latinhas curam.
	var refri := por_tipo["MaquinaDeRefri"][0] as MaquinaDeRefri
	jogador.vida = jogador.atributos.vida_maxima * 0.3
	Corrida.latinhas_coletadas = 10
	verificar(refri.pode_interagir(), "Refri começa disponível")
	refri.interagir(jogador)
	verificar_igual(Corrida.latinhas_coletadas, 10 - MaquinaDeRefri.PRECO, "O refri custa latinhas")
	verificar(jogador.vida > jogador.atributos.vida_maxima * 0.6, "O refri cura")
	verificar(not refri.pode_interagir(), "O refri entra em recarga")
	# Lançador: arremessa o skatista para o alto.
	var lancador := por_tipo["Lancador"][0] as Lancador
	lancador.lancar(jogador)
	verificar(jogador.velocity.y > 9.0, "O lançador joga para o alto (%.1f)" % jogador.velocity.y)
	await _esperar(1.8)
	# Cofre: combo do tamanho pedido abre e pede uma escolha de melhoria.
	var cofre := por_tipo["Cofre"][0] as Cofre
	verificar(cofre.pode_interagir(), "Cofre começa trancado e disponível")
	cofre.interagir(jogador)
	Eventos.combo_atualizado.emit(cofre.manobras_necessarias - 1, 1.0, PackedStringArray(), 0)
	verificar(not cofre.aberto, "Combo curto não abre o cofre")
	Eventos.combo_atualizado.emit(cofre.manobras_necessarias, 1.0, PackedStringArray(), 0)
	verificar(cofre.aberto, "Combo do tamanho pedido abre o cofre")
	await _esperar(0.3)
	verificar(jogo.tela_melhorias.visible, "O cofre abre uma escolha de melhoria")
	# O XP do cofre pode subir de nível antes: a escolha do cofre fica na fila.
	verificar(jogo.melhorias.origem_atual == "cofre" or "cofre" in jogo.melhorias.pendentes, "Uma das escolhas vem do cofre")
	while jogo.tela_melhorias.visible:
		jogo.tela_melhorias._escolher(0)
		await _esperar(0.4)
	# Fita: o drop especial abre a escolha de 3 melhorias ao ser pego.
	jogador.vida = jogador.atributos.vida_maxima
	var pouso := 0.0
	while not jogador.is_on_floor() and pouso < 4.0:
		await _esperar(0.1)
		pouso += 0.1
	jogo.recompensas.soltar("fita", jogador.global_position + Vector3(0.6, 0.2, 0), 1.0)
	var espera := 0.0
	while not (jogo.tela_melhorias.visible and (jogo.melhorias.origem_atual == "fita" or "fita" in jogo.melhorias.pendentes)) and espera < 6.0:
		# Um nível atrasado (as cartas vêm 0,4 s depois da explosão) pode abrir na frente da fita.
		if jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
		await _esperar(0.25)
		espera += 0.25
	verificar(jogo.tela_melhorias.visible, "Pegar a fita abre a escolha de melhoria")
	verificar(jogo.melhorias.origem_atual == "fita" or "fita" in jogo.melhorias.pendentes, "Uma das escolhas vem da fita")
	while jogo.tela_melhorias.visible:
		jogo.tela_melhorias._escolher(0)
		await _esperar(0.4)
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


## Sair do bairro: aviso com contagem → viatura persegue e atropela → voltar desliga o aviso.
func _patrulha_policial() -> void:
	_teste_atual = "integracao_patrulha"
	var jogo := _novo_jogo(0)
	await _esperar(1.5)
	var jogador := jogo.jogador
	var patrulha := jogo.patrulha
	verificar(patrulha != null, "A pista do bairro deve ter a viatura do perímetro")
	if jogador == null or patrulha == null:
		jogo.queue_free()
		await _esperar(0.3)
		return
	jogo.ondas.ativo = false
	var avisos: Array = []
	var ao_avisar := func(ativo: bool, restante: float) -> void: avisos.append([ativo, restante])
	Eventos.area_proibida.connect(ao_avisar)
	jogador.global_position = Vector3(0, 0.6, jogo.pista.limites.end.y + 8.0)
	jogador.velocity = Vector3.ZERO
	await _esperar(1.0)
	verificar(patrulha.fora, "Jogador na avenida deve contar como fora da área")
	verificar(avisos.size() > 0 and avisos[-1][0] and avisos[-1][1] < 5.0 and avisos[-1][1] > 3.0,
		"Fora da área, o HUD recebe a contagem regressiva (veio %s)" % str(avisos.back() if avisos.size() > 0 else "nada"))
	var aviso := jogo.get_node("Interface/HUD").find_children("*", "AvisoDeAreaProibida", true, false)
	verificar(aviso.size() == 1 and (aviso[0] as Control).visible, "O aviso VOLTA PRA ÁREA deve aparecer no HUD")
	# Fim da contagem: a viatura vem e atropela.
	var vida_antes := jogador.vida
	patrulha.restante = 0.01
	var espera := 0.0
	while patrulha.batidas == 0 and espera < 8.0:
		jogador.global_position = Vector3(0, 0.6, jogo.pista.limites.end.y + 8.0)
		jogador.velocity = Vector3.ZERO
		await _esperar(0.1)
		espera += 0.1
	verificar(patrulha.batidas >= 1, "Com a contagem zerada a viatura deve alcançar e atropelar o jogador")
	verificar(jogador.vida < vida_antes - jogador.atributos.vida_maxima * 0.25,
		"O atropelamento tira muita vida (%.0f → %.0f)" % [vida_antes, jogador.vida])
	# De volta para dentro: o aviso some e a viatura volta para a ronda.
	jogador.global_position = jogo.pista.ponto_inicial
	jogador.velocity = Vector3.ZERO
	await _esperar(3.0)
	verificar(not patrulha.fora, "De volta ao bairro, o jogador não está mais fora")
	verificar(avisos.size() > 0 and not avisos[-1][0], "Ao voltar, o aviso é desligado")
	verificar(patrulha.estado == PatrulhaPolicial.Estado.RONDA, "A viatura volta para a ronda")
	Eventos.area_proibida.disconnect(ao_avisar)
	jogo.queue_free()
	await _esperar(0.3)


func _desempenho_com_horda() -> void:
	_teste_atual = "integracao_desempenho"
	await _medir_horda("glub_park")
	await _medir_horda("marco_zero")
	await _medir_arena(["pista_velha", "glub_park", "marco_zero"])


## Escolher o lugar da arena acontece num quadro só: precisa caber em 5 ms.
func _medir_arena(lugares: Array) -> void:
	for lugar: String in lugares:
		var jogo := _novo_jogo(BancoDeDados.indice_da_fase(lugar))
		await _esperar(1.0)
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = 9
		var area := jogo.pista.limites.grow(-22.0)
		var tempos := PackedFloat32Array()
		for i in 40:
			var a := jogo.inimigos.ponto_navegavel(Vector3(sorteio.randf_range(area.position.x, area.end.x), 0.5, sorteio.randf_range(area.position.y, area.end.y)))
			var b := jogo.inimigos.ponto_navegavel(a + Vector3.RIGHT.rotated(Vector3.UP, sorteio.randf() * TAU) * 15.0)
			tempos.append(LugarDaArena.procurar(jogo.get_world_3d(), raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS), a, b, 1.2, jogo.pista.limites).tempo_ms)
			await raiz.get_tree().physics_frame
		tempos.sort()
		print("    arena em %s: mediana %.2f ms, 9 em 10 até %.2f ms, pior %.2f ms" % [lugar, tempos[20], tempos[36], tempos[-1]])
		verificar(tempos[36] < 5.0, "Escolher o lugar da arena cabe em 5 ms em %s (%.2f ms)" % [lugar, tempos[36]])
		jogo.queue_free()
		await _esperar(0.2)


func _medir_horda(lugar: String) -> void:
	var jogo := _novo_jogo(BancoDeDados.indice_da_fase(lugar))
	await _esperar(1.5)
	if jogo.jogador == null:
		jogo.queue_free()
		return
	jogo.ondas.ativo = false
	# No parque o skatista nasce junto do muro: parte da horda surgiria do lado de fora e cairia no vazio.
	if lugar == "glub_park":
		jogo.jogador.global_position = jogo.pista.ponto_arena + Vector3(0, 0.2, 0)
	# Sem explosivos aqui: as explosões em cadeia matariam a horda no meio da medição.
	var tipos := ["comum", "corredor", "tanque", "cuspidor", "mutante"]
	var quantidade := mini(jogo.inimigos.limite, 120)
	for i in quantidade:
		var angulo := TAU * i / quantidade
		var raio := 14.0 + (i % 6) * 5.0
		# Sempre em chão de verdade: fora do limite do mapa o zumbi cairia no vazio.
		var posicao := jogo.inimigos.ponto_navegavel(jogo.jogador.global_position + Vector3(cos(angulo) * raio, 0.0, sin(angulo) * raio)) + Vector3(0, 0.5, 0)
		jogo.inimigos.gerar(BancoDeDados.inimigo(StringName(tipos[i % tipos.size()])), posicao, i % 15 == 0, 1.0, 0.0)
	jogo.jogador.atributos.reducao_dano = 1.0
	# Os monitores do Godot reportam o pior quadro do último segundo: espera o pico de criar
	# 120 zumbis de uma vez sair da janela antes de medir o custo contínuo da horda.
	await _esperar(2.2)
	var quadros := 0
	var soma_fisica := 0.0
	var soma_processo := 0.0
	var fim := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < fim:
		await raiz.get_tree().process_frame
		soma_fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		soma_processo += Performance.get_monitor(Performance.TIME_PROCESS)
		quadros += 1
	var media_fisica := soma_fisica / maxf(quadros, 1) * 1000.0
	var media_processo := soma_processo / maxf(quadros, 1) * 1000.0
	tempos_medidos = {"zumbis": jogo.inimigos.quantidade_viva(), "fisica_ms": media_fisica, "processo_ms": media_processo}
	print("    %s: %d zumbis, física %.2f ms, processo %.2f ms" % [lugar, jogo.inimigos.quantidade_viva(), media_fisica, media_processo])
	verificar(jogo.inimigos.quantidade_viva() >= quantidade * 0.8, "A horda deve continuar viva durante a medição")
	verificar(media_fisica < 12.0, "Física + IA da horda acima de 12 ms por quadro (%.2f ms)" % media_fisica)
	jogo.queue_free()
	await _esperar(0.3)


## v4: rolamento (Q a pé) e o aviso de interação que some depois de usar.
func _rolamento_e_interacao() -> void:
	_teste_atual = "integracao_rolamento"
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	var jogador := jogo.jogador
	jogo.ondas.ativo = false
	if jogador.no_skate:
		jogador.alternar_modo()
	await _esperar(0.6)
	verificar(not jogador.no_skate, "O jogador deve descer do skate")
	var inicio := jogador.global_position
	var direcao := Vector3(sin(jogador.rumo), 0, cos(jogador.rumo))
	verificar(jogador.movimentacao.tentar_rolar(direcao), "A pé deve rolar")
	verificar(jogador.esta_invencivel(), "O rolamento deve deixar invencível por um instante")
	verificar(not jogador.movimentacao.tentar_rolar(direcao), "Não dá para rolar de novo antes da recarga")
	await _esperar(0.5)
	var andou := FuncoesAuxiliares.achatar(jogador.global_position - inicio).length()
	verificar(andou > 1.5, "O rolamento deve deslocar o jogador (%.1f m)" % andou)
	verificar(not jogador.esta_invencivel(), "A invencibilidade do rolamento acaba logo")
	# Aviso de interação: aparece perto de algo interativo e some assim que o jogador usa.
	var interativo := Node3D.new()
	var codigo := GDScript.new()
	codigo.source_code = "extends Node3D\nvar usado := false\nfunc pode_interagir() -> bool:\n\treturn not usado\nfunc texto_interacao() -> String:\n\treturn \"testar\"\nfunc interagir(_j) -> void:\n\tusado = true\n"
	codigo.reload()
	interativo.set_script(codigo)
	interativo.add_to_group(Constantes.GRUPO_INTERATIVOS)
	jogo.add_child(interativo)
	interativo.global_position = jogador.global_position + Vector3(0.8, 0, 0)
	await _esperar(0.6)
	var hud := jogo.get_node("Interface/HUD")
	verificar(hud._interacao.visible and "testar" in hud._interacao_texto.text, "O aviso de interação deve aparecer perto do objeto")
	await _apertar("interagir", 0.1)
	await _esperar(0.3)
	verificar(interativo.get("usado"), "Apertar o botão deve interagir")
	verificar(not hud._interacao.visible, "O aviso de interação deve sumir depois de usar")
	jogo.queue_free()
	await _esperar(0.3)


func _todas_as_fases_carregam() -> void:
	_teste_atual = "integracao_fases"
	for indice in BancoDeDados.total_de_fases():
		var jogo := _novo_jogo(indice)
		await _esperar(2.0)
		verificar(jogo.jogador != null and jogo.jogador.is_on_floor(), "Fase %d: jogador deve nascer no chão" % (indice + 1))
		verificar(jogo.inimigos.navegacao_pronta(), "Fase %d: navegação pronta" % (indice + 1))
		jogo.queue_free()
		await _esperar(0.3)


## Aciona os botões do menu de pausa, das configurações e o guia de manobras (TAB) numa partida real.
func _hud_cheio() -> void:
	var jogo := _novo_jogo(0)
	await _esperar(3.6)
	jogo.ondas.ativo = false
	var hud := jogo.get_node("Interface/HUD") as HUD
	for tamanho in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		raiz.get_window().size = tamanho
		HudCheio.encher(hud)
		await _esperar(0.5)
		var pecas := HudCheio.retangulos(hud)
		verificar(pecas.size() >= 14, "HUD cheio com poucos componentes medidos (%d)" % pecas.size())
		var nomes := pecas.keys()
		for i in nomes.size():
			for k in range(i + 1, nomes.size()):
				var a: Rect2 = pecas[nomes[i]]
				var b: Rect2 = pecas[nomes[k]]
				verificar(not a.grow(-2.0).intersects(b.grow(-2.0)), "%s: %s %s por cima de %s %s" % [tamanho, nomes[i], a, nomes[k], b])
			var tela := hud.get_viewport_rect()
			verificar(tela.grow(4.0).encloses(pecas[nomes[i]]), "%s: %s sai da tela %s" % [tamanho, nomes[i], pecas[nomes[i]]])
			# Terço central: só o que fica colado no skatista.
			if nomes[i] not in ["teclas", "adesivo de manobra"]:
				var meio := Rect2(tela.size / 3.0, tela.size / 3.0)
				verificar(not meio.grow(-1.0).intersects(pecas[nomes[i]]), "%s: %s invade o meio da tela %s" % [tamanho, nomes[i], pecas[nomes[i]]])
	jogo.queue_free()
	await _esperar(0.2)


## Toda tela abre com o foco num botão, e as setas (ou o direcional do controle) chegam a todos os outros.
func _telas_so_com_direcoes() -> void:
	_teste_atual = "integracao_so_com_direcoes"
	Salvamento.dados["cutscenes_vistas"] = ["intro", "pizzaria"]
	var cena := (load(Constantes.CENA_MENU_PRINCIPAL) as PackedScene).instantiate()
	raiz.add_child(cena)
	await _esperar(0.4)
	var menu := cena.get_node("Interface/Menu") as MenuPrincipal
	menu._abrir_menu_da_loja()
	await _alcanca_tudo(menu._sobreposicao, "menu da loja")
	menu._sobreposicao.queue_free()
	for tela: String in ["tela_de_conquistas", "tela_de_desbloqueios", "tela_de_estatisticas", "tela_de_cutscenes"]:
		await _esperar(0.1)
		menu._abrir("res://scripts/interfaces/%s.gd" % tela)
		await _alcanca_tudo(menu._sobreposicao, tela)
		menu._sobreposicao.queue_free()
	await _esperar(0.1)
	menu._abrir_configuracoes()
	await _alcanca_tudo(menu._sobreposicao, "configurações")
	cena.queue_free()
	await _esperar(0.2)
	var garagem := (load(Constantes.CENA_GARAGEM) as PackedScene).instantiate()
	raiz.add_child(garagem)
	await _esperar(0.4)
	await _alcanca_tudo(garagem, "garagem")
	(raiz.get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	await _alcanca_tudo(garagem, "garagem depois de escolher uma peça")
	garagem.queue_free()
	await _esperar(0.2)
	var do_mapa := MenuDoMapa.new()
	raiz.add_child(do_mapa)
	await _alcanca_tudo(do_mapa, "menu do mapa")
	do_mapa.queue_free()
	var jogo := _novo_jogo(0)
	await _esperar(0.6)
	jogo.menu_pausa.abrir()
	await _alcanca_tudo(jogo.menu_pausa._principal, "pausa")
	jogo.menu_pausa._confirmar("Certeza mesmo?", func() -> void: pass)
	await _alcanca_tudo(jogo.menu_pausa._confirmacao, "certeza?")
	jogo.menu_pausa._cancelar_confirmacao()
	jogo.menu_pausa.fechar()
	await _esperar(0.3)
	jogo.tela_fase_concluida.abrir({"bonus": true, "sucesso": true, "nome": "Teste", "regra": "revanche", "tempo": 9.0, "pontuacao": 10, "nivel": 2, "latinhas_bonus": 5, "indice": 0, "ciclo": 0})
	await _alcanca_tudo(jogo.tela_fase_concluida, "fase concluída")
	jogo.tela_fase_concluida.visible = false
	jogo.tela_game_over.abrir({})
	await _esperar(TelaDeGameOver.ATRASO_DOS_BOTOES + 0.3)
	await _alcanca_tudo(jogo.tela_game_over, "fim de jogo")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.2)


func _alcanca_tudo(tela: Node, nome: String) -> void:
	await _esperar(0.35)
	var foco := raiz.get_viewport().gui_get_focus_owner()
	verificar(foco != null and tela.is_ancestor_of(foco), "%s abre com o foco num botão" % nome)
	if foco == null:
		return
	var vistos := {foco: true}
	var fila: Array[Control] = [foco]
	while not fila.is_empty():
		var c: Control = fila.pop_back()
		c.grab_focus()  # anda de verdade: a lista rola junto com o foco
		await raiz.get_tree().process_frame
		for lado: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			var vizinho := c.find_valid_focus_neighbor(lado)
			if vizinho and not vistos.has(vizinho):
				vistos[vizinho] = true
				fila.append(vizinho)
	var perdidos: PackedStringArray = []
	var total := 0
	for c: Control in tela.find_children("*", "BaseButton", true, false) + tela.find_children("*", "Slider", true, false):
		if c.is_visible_in_tree() and c.focus_mode == Control.FOCUS_ALL and not (c is BaseButton and (c as BaseButton).disabled):
			total += 1
			if not vistos.has(c):
				perdidos.append("%s \"%s\"" % [c.name, c.get("text")])
			verificar(c.mouse_filter != Control.MOUSE_FILTER_IGNORE, "%s: %s aceita o mouse" % [nome, c.name])
	verificar(total > 0, "%s tem botões" % nome)
	verificar_vazio(perdidos, "%s: as setas não chegam em" % nome)


func _guia_de_comandos() -> void:
	var guia := GuiaDeComandos.criar([["ui_accept", "ENTRAR"]])
	raiz.add_child(guia)
	await _esperar(0.4)
	verificar(not guia.escondida(), "O guia aparece antes do uso")
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_D
	tecla.pressed = true
	Input.parse_input_event(tecla)
	await _esperar(0.8)
	verificar(guia.escondida(), "O guia some depois que a pessoa usa os comandos")
	await _esperar(GuiaDeComandos.ESPERA_PARA_VOLTAR + 0.3)
	verificar(not guia.escondida(), "O guia volta depois de 5 s sem entrada")
	guia.queue_free()


func _menus_da_partida() -> void:
	_teste_atual = "integracao_menus_da_partida"
	var jogo := _novo_jogo(0)
	await _esperar(1.0)
	var arvore := raiz.get_tree()
	var pausa := jogo.menu_pausa
	Corrida.melhorias["joelheiras"] = 2
	Corrida.melhorias["poder_boombox"] = 1
	pausa.abrir()
	verificar(arvore.paused and pausa.visible, "Abrir a pausa deve pausar o jogo e mostrar o menu")
	# Página de zine: relatório da corrida e uma dica (as melhorias ficam na mochila).
	verificar(pausa._relatorio.get_child_count() >= 6, "A pausa deve mostrar o relatório da corrida")
	verificar(pausa._relatorio.get_child_count() >= 8, "O relatório da corrida ocupa a folha: as melhorias foram para a mochila")
	verificar(pausa._dica.text in Array(MenuDePausa.DICAS).map(TeclaDeSucata.com_teclas), "A pausa deve mostrar uma dica do zine")
	verificar(pausa._mesa is MesaDePausa and pausa._mesa.is_inside_tree(), "A pausa fica em cima da mesa 3D")
	pausa._abrir_controles()
	verificar(pausa._controles.visible and pausa._lista != null, "LISTA DE GOLPES deve abrir a lista")
	await arvore.process_frame
	var lista := pausa._lista
	var nomes := lista.fichas.map(func(f: FichaDeMovimento) -> String: return f.nome)
	verificar("Chifrada" in nomes and not "Mosh" in nomes and not "Tijolada" in nomes,
		"A lista mostra só o golpe exclusivo do próprio skatista (Bode: Chifrada) — %s" % [nomes])
	for c: Array in ListaDeMovimentos.CATEGORIAS:
		lista.mostrar_categoria(c[0])
		verificar(lista.categoria_atual() == c[0] and raiz.get_viewport().gui_get_focus_owner() == lista.fitas[lista._escolhida],
			"A prateleira %s existe e põe o foco na primeira fita" % c[1])
	lista.mostrar_categoria("aereas")
	verificar(lista.fitas[lista._escolhida].is_visible_in_tree() and lista._ver.text == "VER MANOBRA", "Manobra escolhida: VER MANOBRA")
	lista.mostrar_categoria("pe")
	verificar(lista._ver.text == "VER GOLPE", "Golpe escolhido: VER GOLPE")
	pausa._fechar_controles()
	verificar(not pausa._controles.visible and pausa._principal.visible, "VOLTAR deve fechar a lista de golpes")
	pausa._abrir_configuracoes()
	await arvore.process_frame
	var config := pausa._configuracoes as MenuDeConfiguracoes
	verificar(config != null and config.is_inside_tree(), "CONFIGURAÇÕES deve abrir a tela de configurações")
	if config:
		var abas: Array = config.find_children("*", "TabContainer", true, false)
		verificar(abas.size() == 1, "Configurações devem ter abas")
		if abas.size() == 1:
			var tabs := abas[0] as TabContainer
			verificar(tabs.get_tab_count() == 5, "Configurações: 5 abas (Áudio, Vídeo, Jogo, Controles, Manobras)")
			for i in tabs.get_tab_count():
				tabs.current_tab = i
				await arvore.process_frame
				verificar(tabs.get_current_tab_control().get_child_count() > 0, "Aba %d das configurações não pode estar vazia" % i)
		config.fechar()
		await arvore.process_frame
		await arvore.process_frame
	verificar(pausa._principal.visible, "Fechar as configurações deve voltar ao menu de pausa")
	pausa._confirmar("Teste?", func(): pass)
	verificar(pausa._confirmacao.visible and pausa._mesa._post_it.visible, "Ações destrutivas pedem confirmação num post-it 3D")
	pausa._cancelar_confirmacao()
	verificar(not pausa._confirmacao.visible and not pausa._mesa._post_it.visible, "NÃO deve fechar a confirmação (e tirar o post-it)")
	pausa.fechar()
	verificar(not arvore.paused and not pausa.visible, "CONTINUAR deve despausar")
	var hud := jogo.get_node("Interface/HUD") as HUD
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	hud._unhandled_input(tab)
	verificar(hud._guia.visible and arvore.paused and hud._lista != null, "TAB deve abrir a lista de golpes e pausar")
	# Filmadora: abre com o jogo pausado; Esc volta para a mesma fita e só depois fecha.
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	hud._lista.mostrar_categoria("chao")
	var fita_escolhida := hud._lista._escolhida
	hud._lista.fitas[fita_escolhida].pressed.emit()
	await _esperar(1.2)
	var filmadora := hud._lista.filmadora
	verificar(filmadora != null and filmadora.estudio != null and filmadora.estudio.relogio > 0.1, "A filmadora passa a cena com o jogo pausado")
	raiz.get_viewport().push_input(esc)
	await arvore.process_frame
	await arvore.process_frame
	verificar(hud._guia.visible and hud._lista.filmadora == null and not is_instance_valid(filmadora), "Esc na filmadora volta para a estante e solta a cena")
	verificar(hud._lista._escolhida == fita_escolhida and raiz.get_viewport().gui_get_focus_owner() == hud._lista.fitas[fita_escolhida], "Volta na mesma fita")
	verificar(EfeitosVisuais.destino == null, "Os efeitos voltam a sair na fase")
	hud._input(tab)
	verificar(not hud._guia.visible and not arvore.paused, "TAB de novo deve fechar a lista e despausar")
	jogo.queue_free()
	await _esperar(0.3)


## Toda fita (golpe, manobra e combo, bloqueada ou não) passa na filmadora e é solta inteira.
func _filmadora_golpes_e_combos() -> void:
	_teste_atual = "filmadora_golpes"
	var fichas: Array[FichaDeMovimento] = []
	for g: DadosDoGolpe in BancoDeDados.golpes():
		fichas.append(FichaDeMovimento.do_golpe(g))
	for c: DadosDoComboEspecial in BancoDeDados.combos_especiais():
		fichas.append(FichaDeMovimento.do_combo(c))
	await _filmar_todas(fichas)


func _filmadora_manobras() -> void:
	_teste_atual = "filmadora_manobras"
	var fichas: Array[FichaDeMovimento] = []
	for m: DadosDaManobra in BancoDeDados.manobras():
		fichas.append(FichaDeMovimento.da_manobra(m))
	await _filmar_todas(fichas)


func _filmar_todas(fichas: Array[FichaDeMovimento]) -> void:
	var arvore := raiz.get_tree()
	for i in fichas.size():
		var f := fichas[i]
		if i % 2 == 1:
			f.bloqueado = false
		var filme := Filmadora.new()
		raiz.add_child(filme)
		filme.ligar(f)
		var e := filme.estudio
		verificar(not e.passos.is_empty() and e.duracao > 0.5, "%s: roteiro vazio" % f.nome)
		var acesas := {}
		var no_ar := false
		var limite := 0
		# Um ciclo normal e um em câmera lenta, em passos grandes.
		while e.ciclos < 2 and limite < 1500:
			limite += 1
			e.avancar(0.05)
			filme._process(0.05)
			no_ar = no_ar or e._boneco.position.y > 0.4
			for k in (e.passos[e.passo_atual()]["teclas"] as Array).size():
				if e.estado_da_tecla(k) == 1:
					acesas["%d_%d" % [e.passo_atual(), k]] = true
		verificar(e.ciclos >= 2, "%s: o ciclo não termina" % f.nome)
		var total := 0
		for passo in e.passos:
			total += (passo["teclas"] as Array).size()
			for par: Array in passo["teclas"]:
				verificar(float(par[1]) >= 0.0, "%s: tecla antes do começo da fita" % f.nome)
		verificar(acesas.size() == total, "%s: %d de %d teclas acenderam" % [f.nome, acesas.size(), total])
		if f.tipo == "manobra" and not (f.recurso as DadosDaManobra).tipo == DadosDaManobra.Tipo.SOLO:
			verificar(no_ar, "%s: o skatista não sai do chão" % f.nome)
		if f.tipo == "golpe" or f.tipo == "combo":
			verificar(e._zumbis.size() > 0, "%s: sem zumbi de treino" % f.nome)
		filme.queue_free()
		await arvore.process_frame
		await arvore.process_frame
		verificar(not is_instance_valid(filme) and not is_instance_valid(e) and EfeitosVisuais.destino == null, "%s: a cena não foi solta" % f.nome)


## Menu principal (seleção de skatista, Oficina, Estatísticas, Configurações) e Garagem.
## Abre o mapa da cidade num estado da corrida. `parado` = quem anda é o teste, chamando `mover`.
func _abrir_mapa(concluidas: Array, secretas: Array, parado := true) -> MapaMundi:
	Corrida.nova_corrida("bode")
	Corrida.nos_concluidos = concluidas.duplicate()
	Corrida.saidas_secretas = secretas.duplicate()
	if not concluidas.is_empty():
		Corrida.no_do_mapa = concluidas[-1]
	for c: Array in MapaDaCorrida.CAMINHOS:
		if MapaDaCorrida.caminho_aberto(c):
			Corrida.caminhos_vistos.append(MapaDaCorrida.chave_do_caminho(c))
	var mapa := (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
	raiz.add_child(mapa)
	mapa.skatista.parado = parado
	return mapa


const FASES_DO_MAPA := ["pista_velha", "pizzaria", "metro", "glub_park", "usina"]
const SECRETAS_DO_MAPA := ["pista_velha", "pizzaria", "metro", "glub_park"]


## Vai rolando por um caminho de pontos, com o comando de direção, como o jogador faria.
func _seguir_no_mapa(mapa: MapaMundi, alvo: Vector3, limite := 60.0) -> bool:
	var s := mapa.skatista
	var alcance := mapa.relevo.alcance_rolando(s.position)
	var pontos := RelevoDoMapa.caminho_ate(alcance, alvo)
	var i := 0
	var passos := int(limite * 60.0)
	while passos > 0 and s.position.distance_to(alvo) > 1.6:
		passos -= 1
		while i < pontos.size() - 1 and s.plano().distance_to(pontos[i]) < 1.6:
			i += 1
		s.pedido = (pontos[i] - s.plano()).normalized() * 0.75
		s.mover(1.0 / 60.0)
	s.pedido = Vector2.ZERO
	return s.position.distance_to(alvo) <= 1.6


## O mapa da cidade: a ponte que se monta, andar, chegar numa porta, guardar o lugar e voltar.
func _mapa_da_corrida() -> void:
	_teste_atual = "integracao_mapa"
	Corrida.nova_corrida("bode")
	Corrida.entrar_no("pista_velha")
	Corrida.concluir_no({"amanheceu": true})
	Salvamento.registrar_recorde_da_fase("pista_velha", 12345)
	Salvamento.registrar_recorde_da_fase("pista_velha", 200)
	verificar_igual(Salvamento.recorde_da_fase("pista_velha"), 12345, "Só o maior ponto da fase fica como recorde")
	var mapa := (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
	raiz.add_child(mapa)
	verificar_igual(mapa.ilhas.size(), MapaDaCorrida.NOS.size(), "Todo nó tem ilha no mapa")
	verificar(not Corrida.caminhos_vistos.has("pista_velha>pizzaria"), "Caminho novo só conta como visto quando a cena acaba")
	verificar(not mapa.relevo.fechado("pista_velha>pizzaria"), "Mas a ponte já tem chão desde o começo")
	verificar(mapa.em_cena() and mapa.skatista.parado, "A ponte nova se monta numa cena")
	verificar(not mapa.pode_apresentar(), "Fita e peça novas esperam a ponte abrir")
	verificar(not (mapa.ilhas["pizzaria"] as IlhaDoMapa).esta_acesa(), "A Pizzaria só acende quando a ponte chega")
	var segundos := 0.0
	while mapa.em_cena() and segundos < 6.0:
		await _esperar(0.1)
		segundos += 0.1
	verificar(segundos <= 4.05, "A cena da ponte cabe em 4 segundos (%.1f)" % segundos)
	verificar(Corrida.caminhos_vistos.has("pista_velha>pizzaria"), "Vista a cena, a ponte entra na lista")
	verificar(not mapa.skatista.parado and (mapa.ilhas["pizzaria"] as IlhaDoMapa).esta_acesa(), "Depois da cena, anda e a Pizzaria está acesa")
	verificar(not (mapa.ilhas["metro"] as IlhaDoMapa).esta_acesa(), "O Metrô continua apagado")
	mapa.skatista.parado = true
	var pizzaria: IlhaDoMapa = mapa.ilhas["pizzaria"]
	verificar(_seguir_no_mapa(mapa, pizzaria.no_mapa(pizzaria.chegada)), "Dá para ir rolando até a Pizzaria")
	await _esperar(0.3)
	verificar_igual(mapa.no_atual, "pizzaria", "O mapa sabe em que ilha está")
	verificar_igual(Corrida.no_do_mapa, "pizzaria", "A Corrida guarda a ilha")
	verificar_igual(mapa.entrada_perto, "pizzaria", "A porta da Pizzaria está ao alcance")
	verificar(mapa.interface.oferecendo_entrada() and mapa.interface.botao_entrar.text == "ENTRAR", "Aparece ENTRAR na porta da fase nova")
	verificar((mapa.tapumes["pizzaria"] as TapumeDaFase).mostrado() and not (mapa.tapumes["pista_velha"] as TapumeDaFase).mostrado(), "Só o tapume de perto se levanta")
	# Menu do Esc e lugar guardado.
	mapa.abrir_menu()
	await _esperar(0.3)
	verificar(mapa._menu != null and mapa._menu.find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.text == "SALVAR E SAIR"), "O Esc do mapa tem SALVAR E SAIR")
	mapa._menu.fechar()
	await _esperar(0.5)
	verificar(mapa._menu == null, "O menu do mapa fecha")
	verificar(_seguir_no_mapa(mapa, pizzaria.no_mapa(Vector3(0, 0, 8.0))), "Anda para longe da porta")
	var onde := mapa.skatista.position
	mapa.guardar_lugar()
	var guardado: Dictionary = JSON.parse_string(JSON.stringify(Corrida.serializar()))
	mapa.queue_free()
	await _esperar(0.2)
	Corrida.nova_corrida("bode")
	Corrida.restaurar(guardado)
	mapa = (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
	raiz.add_child(mapa)
	verificar(not mapa.em_cena(), "Sem ligação nova, sem cena")
	verificar(mapa.skatista.position.distance_to(onde) < 0.3, "Continuar volta ao lugar exato")
	mapa.queue_free()
	await _esperar(0.2)
	# Corrida salva antes do mapa novo (sem o lugar) e lugar que não existe mais: porta do nó.
	for lugar: Variant in [null, [0.0, 3.0, 200.0, 0.0]]:
		var antigo := guardado.duplicate(true)
		antigo.erase("latinhas_do_mapa")
		if lugar == null:
			antigo.erase("lugar_no_mapa")
		else:
			antigo["lugar_no_mapa"] = lugar
		Corrida.nova_corrida("bode")
		Corrida.restaurar(antigo)
		mapa = (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
		raiz.add_child(mapa)
		pizzaria = mapa.ilhas["pizzaria"]
		verificar(mapa.skatista.position.distance_to(pizzaria.no_mapa(pizzaria.chegada)) < 0.3, "Sem lugar guardado, aparece na porta da fase")
		mapa.queue_free()
		await _esperar(0.2)


## Em cada momento da corrida: porta aberta se alcança rolando, porta fechada não, e a entrada confere.
func _mapa_entradas() -> void:
	_teste_atual = "integracao_mapa_entradas"
	var momentos := [[[], []], [["pista_velha"], []], [["pista_velha", "pizzaria"], ["pista_velha"]], [["pista_velha", "pizzaria", "metro", "glub_park"], ["glub_park"]], [FASES_DO_MAPA, SECRETAS_DO_MAPA]]
	for m: Array in momentos:
		var mapa := _abrir_mapa(m[0], m[1])
		await _esperar(0.1)
		var abertos := MapaDaCorrida.alcancaveis()
		var alcance := mapa.relevo.alcance_rolando(mapa.skatista.position)
		for id: String in mapa.ilhas:
			var ilha: IlhaDoMapa = mapa.ilhas[id]
			var porta := ilha.no_mapa(ilha.chegada)
			var pontos := RelevoDoMapa.caminho_ate(alcance, porta)
			var chega := pontos[-1].distance_to(Vector2(porta.x, porta.z)) < 1.0
			verificar(chega == abertos.has(id), "%s com %s feitas: porta %s" % [id, m[0].size(), "não alcança" if abertos.has(id) else "alcança sem poder"])
			verificar(ilha.esta_acesa() == abertos.has(id), "%s: luz errada com %d feitas" % [id, m[0].size()])
			if chega:
				verificar(porta.distance_to(ilha.no_mapa(ilha.entrada)) < MapaMundi.ALCANCE_DA_ENTRADA, "%s: da porta não dá para entrar" % id)
		if m[0].is_empty():
			# Uma ilha bônus que abre com o mapa na tela ganha o nome dela.
			mapa._nomes_do_alto()
			var antes: int = mapa.interface._nomes.size()
			Corrida.nos_concluidos.assign(FASES_DO_MAPA)
			Corrida.saidas_secretas.assign(SECRETAS_DO_MAPA)
			mapa._nomes_do_alto()
			verificar(mapa.interface._nomes.size() > antes, "Ilha bônus aberta agora entra nos nomes da vista de cima")
		if m[0].size() == 5:
			# E andando de verdade, uma porta atrás da outra.
			for id: String in ["pista_velha", "corrimao_sem_fim", "pizzaria", "show_de_manobras", "metro", "trilho_energizado", "glub_park", "toboga_sem_fim", "usina", "revanche_do_rei", "marco_zero"]:
				var ilha: IlhaDoMapa = mapa.ilhas[id]
				verificar(_seguir_no_mapa(mapa, ilha.no_mapa(ilha.chegada)), "%s: o skatista não chega andando" % id)
			verificar_igual(mapa.skatista.resgates, 0, "Caiu no mar no passeio")
		mapa.queue_free()
		await _esperar(0.1)


## Forçar a borda em todas as direções, devagar, rápido e pulando: nunca cai no mar.
func _mapa_bordas() -> void:
	_teste_atual = "integracao_mapa_bordas"
	for momento: Array in [[[], []], [FASES_DO_MAPA, SECRETAS_DO_MAPA]]:
		var mapa := _abrir_mapa(momento[0], momento[1])
		var s := mapa.skatista
		for id: String in mapa.ilhas:
			if not mapa.ilha_aberta(id):
				continue
			var ilha: IlhaDoMapa = mapa.ilhas[id]
			for i in 24:
				s.colocar(ilha.no_mapa(ilha.chegada), 0.0)
				var antes := s.resgates
				var dir := Vector2.RIGHT.rotated(TAU * i / 24)
				s.forte = i % 2 == 0
				for passo in 240:
					s.pedido = dir
					if i % 3 == 0 and passo % 25 == 0:
						s.pular()
					s.mover(1.0 / 60.0)
				verificar(s.resgates == antes, "%s: caiu no mar na direção %d°" % [id, i * 15])
				verificar(s.position.y > 1.0, "%s: abaixo do mar na direção %d°" % [id, i * 15])
		if momento[0].is_empty():
			verificar(mapa.ilha_em(s.position) == "pista_velha", "Com tudo fechado ninguém sai da Pista Velha")
		mapa.queue_free()
		await _esperar(0.1)


## Um embalo de teste: sai de `p` na direção `dir`, pula e segue. Verdadeiro se passou pelo alvo; onde
## parou de voar vai para `pousos`.
func _embalo_ate(s: SkatistaDoMapa, p: Vector3, dir: Vector2, rapidez: float, alvo: Vector3, pousos: Array) -> bool:
	s.colocar(p, 0.0)
	s.forte = rapidez > SkatistaDoMapa.VELOCIDADE
	s.velocidade = dir.normalized() * rapidez
	s.pular()
	var deslizou := false
	for passo in 150:
		s.pedido = s.velocidade.normalized()
		s.mover(1.0 / 60.0)
		if s.position.distance_to(alvo) < MapaMundi.ALCANCE_DA_LATINHA:
			return true
		deslizou = deslizou or s.estado == SkatistaDoMapa.Estado.NO_TRILHO
		if s.estado == SkatistaDoMapa.Estado.ROLANDO:
			break
		if not deslizou and passo > 90:
			break
	if s.estado == SkatistaDoMapa.Estado.ROLANDO:
		pousos.append(s.position)
	return false


## Tenta chegar no ponto rolando, pulando, de corrimão ou subindo por etapas.
func _alcanca_item(mapa: MapaMundi, alcance: Dictionary, alvo: Vector3) -> bool:
	var s := mapa.skatista
	for x in range(-2, 3):
		for z in range(-2, 3):
			var c := Vector2i(roundi(alvo.x * 2.0) + x, roundi(alvo.z * 2.0) + z)
			if alcance.has(c) and Vector3(c.x * 0.5, alcance[c][0], c.y * 0.5).distance_to(alvo) < MapaMundi.ALCANCE_DA_LATINHA:
				return true
	var alto: Array = []  # lugares de onde tentar de novo
	# Corrimãos por perto, nas duas pontas.
	for trilho: RelevoDoMapa.TrilhoDoMapa in mapa.relevo.trilhos:
		if (trilho.mais_perto(alvo)[0] as float) > 6.0:
			continue
		for ponta: float in [0.0, 1.0]:
			var lugar := trilho.em(trilho.comprimento() * ponta)
			var d3: Vector3 = lugar[1] * (1.0 if ponta == 0.0 else -1.0)
			var d := Vector2(d3.x, d3.z).normalized()
			for recuo: float in [1.5, 2.5, 3.5]:
				var q := Vector2(lugar[0].x, lugar[0].z) - d * recuo
				var c := Vector2i((q * 2.0).round())
				if alcance.has(c) and _embalo_ate(s, Vector3(q.x, alcance[c][0], q.y), d, SkatistaDoMapa.VELOCIDADE, alvo, alto):
					return true
	var partidas: Array = []
	for c: Vector2i in alcance:
		if c.x % 3 == 0 and c.y % 3 == 0:
			var p := Vector3(c.x * 0.5, alcance[c][0], c.y * 0.5)
			if Vector2(alvo.x - p.x, alvo.z - p.z).length() < 9.0:
				partidas.append(p)
	partidas.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(alvo) < b.distance_squared_to(alvo))
	for volta in 6:
		for p: Vector3 in alto:
			if p.distance_to(alvo) < 9.0 and p.y > alvo.y - 4.0:
				var daqui := mapa.relevo.alcance_rolando(p, 0.5) if absf(p.y - alvo.y) < 0.6 else {}
				var fim := Vector2i(roundi(alvo.x * 2.0), roundi(alvo.z * 2.0))
				if daqui.has(fim) and absf(float(daqui[fim][0]) - alvo.y) < 0.8:
					return true
		var tentar := partidas if volta == 0 else alto
		alto = []
		var vistos := {}
		for p: Vector3 in tentar:
			var chave := Vector3i((p * 2.0).round())
			if vistos.has(chave):
				continue
			vistos[chave] = true
			var d := Vector2(alvo.x - p.x, alvo.z - p.z)
			for desvio: float in ([0.0, 0.35, -0.35, 1.2, -1.2] if volta == 0 else [0.0, 0.785, -0.785, 1.57, -1.57, 2.36, -2.36, PI]):
				for rapidez: float in [SkatistaDoMapa.VELOCIDADE * 0.5, SkatistaDoMapa.VELOCIDADE_FORTE]:
					if _embalo_ate(s, p, d.rotated(desvio), rapidez, alvo, alto):
						return true
		# Só interessa quem ficou mais alto do que o chão de onde saiu.
		alto = alto.filter(func(p: Vector3) -> bool:
			var c := Vector2i(roundi(p.x * 2.0), roundi(p.z * 2.0))
			return not alcance.has(c) or p.y > float(alcance[c][0]) + 0.4)
		# Sobe pelos degraus mais altos primeiro.
		alto.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.y > b.y)
		alto = alto.slice(0, 30)
	return false


## Latinhas e douradas: todas dão para pegar, valem uma vez, e as douradas liberam o shape.
func _mapa_achados() -> void:
	_teste_atual = "integracao_mapa_achados"
	var mapa := _abrir_mapa(FASES_DO_MAPA, SECRETAS_DO_MAPA)
	await _esperar(0.1)
	var base := mapa.relevo.alcance_rolando(mapa.skatista.position)
	var por_ilha := {}
	var douradas := 0
	for item: Array in mapa._itens:
		var id := String(item[0]).get_slice(":", 0)
		if item[3]:
			douradas += 1
		else:
			por_ilha[id] = int(por_ilha.get(id, 0)) + 1
		verificar(_alcanca_item(mapa, base.duplicate(), item[2]), "%s %s: não dá para pegar (%s)" % ["Dourada" if item[3] else "Latinha", item[0], (item[2] as Vector3) - (mapa.ilhas[id] as IlhaDoMapa).position])
	verificar_igual(douradas, Salvamento.TOTAL_DE_DOURADAS, "Douradas espalhadas")
	for id: String in FASES_DO_MAPA:
		verificar_igual(por_ilha[id], 8, "Latinhas em %s" % id)
	# Pega duas comuns e as doze douradas.
	mapa.skatista.parado = true
	var antes := Corrida.latinhas_coletadas
	for item: Array in mapa._itens.filter(func(i: Array) -> bool: return i[3] or i[0] in ["pista_velha:0", "usina:0"]):
		mapa.skatista.position = item[2]
		await raiz.get_tree().process_frame
		await raiz.get_tree().process_frame
	verificar_igual(Corrida.latinhas_coletadas, antes + 2 * MapaMundi.VALOR_DA_LATINHA, "Latinha do mapa vale pouco e soma")
	verificar_igual(Salvamento.latinhas_douradas(), 12, "As doze douradas ficam no salvamento")
	verificar(Salvamento.possui_peca("deck_glub"), "As doze douradas liberam o shape exclusivo")
	var salvo: Dictionary = JSON.parse_string(JSON.stringify(Corrida.serializar()))
	mapa.queue_free()
	await _esperar(0.1)
	Corrida.restaurar(salvo)
	mapa = (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
	raiz.add_child(mapa)
	verificar(not mapa._itens.any(func(i: Array) -> bool: return i[3] or i[0] in ["pista_velha:0", "usina:0"]), "O que foi pego não volta")
	mapa.queue_free()
	await _esperar(0.1)
	Corrida._reiniciar_mapa()
	verificar(Corrida.latinhas_do_mapa.is_empty() and Salvamento.latinhas_douradas() == 12, "Ciclo novo devolve as comuns; as douradas são para sempre")


## O tapume certo em cada parada, texto que cabe, e moradores com o que dizer em cada fase da história.
func _mapa_tapumes_e_moradores() -> void:
	_teste_atual = "integracao_mapa_tapumes"
	Salvamento.dados["fases_vencidas"] = []
	Salvamento.dados["estrelas"] = {"pizzaria": 2}
	Salvamento.dados["recordes_por_fase"] = {"pizzaria": {"pontos": 123456, "dificuldade": "role"}}
	var mapa := _abrir_mapa(["pista_velha", "pizzaria"], ["pista_velha"])
	await _esperar(0.1)
	for id: String in mapa.tapumes:
		var t: TapumeDaFase = mapa.tapumes[id]
		verificar_igual(t.nome_escrito(), MapaDaCorrida.nome(id).to_upper().replace("REVANCHE: ", ""), "Nome no tapume de %s" % id)
		for r: Label3D in t.find_children("*", "Label3D", true, false):
			verificar(float(r.get_meta("largura")) <= (r.get_meta("lugar") as Rect2).size.x + 0.01, "%s: texto não cabe no tapume (%s)" % [id, r.text])
		var tem_rabisco := t._corpo.has_node("Rabisco")
		verificar(tem_rabisco == (MapaDaCorrida.SEGREDOS.has(id) and not MapaDaCorrida.secreta_achada(id)), "%s: rabisco da saída secreta" % id)
	var pizza: TapumeDaFase = mapa.tapumes["pizzaria"]
	verificar(pizza._corpo.get_node("Tampinha1").get_meta("feita") and not pizza._corpo.get_node("Tampinha2").get_meta("feita"), "Duas tampinhas brilham, uma continua amassada")
	verificar_igual((pizza._corpo.get_node("Recorde") as Label3D).text, "123.456", "Recorde riscado na madeira")
	verificar(not pizza._corpo.get_node("Chefe").get_meta("vencido"), "Chefe não vencido é silhueta")
	Salvamento.registrar_fase_vencida("pizzaria")
	pizza.refazer()
	verificar(pizza._corpo.get_node("Chefe").get_meta("vencido"), "Chefe vencido ganha o rosto pintado")
	verificar_igual(mapa.moradores.size(), 6, "Seis moradores no mapa")
	for m in mapa.moradores:
		verificar(m.position.distance_to((mapa.ilhas[MoradorDoMapa.GENTE[m.id]["ilha"]] as IlhaDoMapa).position) < 20.0, "%s fora da ilha" % m.id)
		for grupo: Array in MoradorDoMapa.GENTE[m.id]["falas"]:
			verificar(String(grupo[0]) == "" or MapaDaCorrida.NOS.has(grupo[0]), "%s: grupo de fala sem fase" % m.id)
			verificar(grupo[1].size() >= 3, "%s: poucas falas" % m.id)
			for fala: Array in grupo[1]:
				verificar(fala.size() >= 1 and fala.size() <= 3, "%s: fala comprida" % m.id)
				for frase: String in fala:
					verificar(frase.length() <= 75, "%s: frase não cabe no balão (%s)" % [m.id, frase])
	var gente: MoradorDoMapa = mapa.moradores[0]
	verificar_igual(gente.grupo_atual(), 0, "Sem vencer fase, a primeira conversa")
	mapa.skatista.position = gente.position + Vector3(0, 0, 1.4)
	mapa.falar()
	verificar(mapa.interface.falando() and mapa.interface.texto_do_balao() != "", "Falar abre o balão")
	var frases: int = MoradorDoMapa.GENTE[gente.id]["falas"][0][1][0].size()
	for i in frases:
		mapa.falar()
	verificar(not mapa.interface.falando(), "Depois da última frase o balão fecha")
	Salvamento.registrar_fase_vencida("pista_velha")
	verificar_igual(gente.grupo_atual(), 1, "Vencer a fase muda a conversa")
	mapa.queue_free()
	await _esperar(0.1)


## Só grind: latinhas em cima dos trilhos, só pegam grindando; cumprir a meta conclui.
func _bonus_grind() -> void:
	Corrida.nova_corrida("bode")
	_teste_atual = "integracao_bonus_grind"
	Corrida.entrar_no("corrimao_sem_fim")
	var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	await _esperar(1.0)
	verificar(jogo.bonus != null and jogo.etapa == GerenciadorDeFases.Etapa.BONUS, "Pista bônus entra no modo bônus")
	verificar(not jogo.ondas.ativo, "Pista bônus de grind não tem hordas")
	verificar(jogo.bonus.total_de_latinhas > jogo.bonus.meta and jogo.bonus.meta > 10, "Latinhas espalhadas nos trilhos (%d para a meta %d)" % [jogo.bonus.total_de_latinhas, jogo.bonus.meta])
	verificar(not jogo.recompensas.filtro_de_coleta.call("latinha"), "Sem grindar, a latinha não vem")
	var tempo_antes := jogo.bonus.restante
	jogo.jogador.skate.caiu.emit("teste")
	verificar(jogo.bonus.restante < tempo_antes - 2.5, "Cair custa tempo no bônus de grind")
	jogo.bonus.progresso = jogo.bonus.meta
	await _esperar(0.3)
	verificar(jogo.bonus.encerrado and jogo.bonus.sucesso, "Bater a meta conclui o bônus")
	await _esperar(2.5)
	while jogo.tela_melhorias.visible:
		jogo.tela_melhorias._escolher(0)
		await _esperar(0.4)
	await _esperar(0.6)
	verificar(jogo.tela_fase_concluida.visible, "Bônus concluído abre o resumo")
	verificar(Corrida.nos_concluidos.has("corrimao_sem_fim") and not Corrida.em_bonus(), "Bônus marcado como concluído no mapa")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


## Show de manobras: plateia chegando; pontos contam para a meta. Morrer só fecha o bônus.
func _bonus_manobras() -> void:
	Corrida.nova_corrida("bode")
	_teste_atual = "integracao_bonus_manobras"
	Corrida.entrar_no("show_de_manobras")
	var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	await _esperar(5.0)
	verificar(jogo.inimigos.quantidade_viva() > 0, "A plateia morta-viva chega no show")
	Corrida.pontuacao += 1000
	await _esperar(0.2)
	verificar(jogo.bonus.progresso >= 1000, "Pontos feitos no show contam para a meta")
	jogo._ao_morrer_jogador()
	await _esperar(0.2)
	verificar(jogo.bonus.encerrado and not jogo.bonus.sucesso, "Cair no show fecha o bônus sem prêmio")
	await _esperar(2.8)
	verificar(jogo.tela_fase_concluida.visible and not Corrida.nos_concluidos.has("show_de_manobras"), "Bônus que falhou continua aberto")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


## Revanche: o chefe antigo surge; derrubar conclui (e não começa sufoco).
func _bonus_revanche() -> void:
	Corrida.nova_corrida("bode")
	_teste_atual = "integracao_bonus_revanche"
	Corrida.entrar_no("revanche_do_rei")
	var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	var chefe := await _chefe_vulneravel()
	verificar(chefe != null and chefe.dados.id == &"rei_do_transito", "A revanche chama o Rei do Trânsito")
	if chefe:
		chefe.vida = 1.0  # só o golpe final: o chefe tem casca grossa
		chefe.vestir_forma(9)  # a última: um golpe não pula forma
		chefe.receber_dano(chefe.vida_maxima * 3.0, {"tipo": "manobra", "classe": 5})
	await _esperar(3.5)
	while jogo.tela_melhorias.visible:
		jogo.tela_melhorias._escolher(0)
		await _esperar(0.4)
	verificar(jogo.bonus.sucesso and jogo.etapa != GerenciadorDeFases.Etapa.SUFOCO, "Derrubar o chefe vence a revanche (sem sufoco)")
	for t: TituloPixo in jogo.tela_fase_concluida.find_children("*", "TituloPixo", true, false):
		verificar(t.size.x <= 1200.0, "Título do resultado cabe na tela: %s" % t.texto)
	raiz.get_tree().paused = false
	jogo.queue_free()
	Corrida.ativa = false
	await _esperar(0.3)


func _eh_botao_de_vista(b: Button) -> bool:
	return b.text in ["CIMA", "BAIXO", "LADO", "FRENTE", "GIRAR", "MONTADO"]


func _menus_fora_da_partida() -> void:
	_teste_atual = "integracao_menus"
	var arvore := raiz.get_tree()
	var cena_menu := (load(Constantes.CENA_MENU_PRINCIPAL) as PackedScene).instantiate()
	raiz.add_child(cena_menu)
	await _esperar(0.5)
	var menu := cena_menu.get_node("Interface/Menu") as MenuPrincipal
	verificar(menu != null, "Menu principal deve existir")
	if menu == null:
		cena_menu.queue_free()
		return
	# Loja de skate: cada botão tem um objeto; focar leva a câmera e clicar no objeto = o botão.
	var cenario := cena_menu.get_node("Cenario") as CenarioDoMenu
	verificar(cenario != null and cenario._pontos.size() == 7, "A loja deve ter os objetos do menu (porta, shapes, cortiça, balcão, TV...)")
	verificar(menu._principal.find_children("*", "Button", true, false).is_empty(),
		"A loja não tem botões na tela: só o 3D (e a fita com as instruções)")
	var instrucoes := menu._principal.find_children("*", "Label", true, false)
	var textos := ""
	for r: Label in instrucoes:
		textos += r.text + " "
	verificar("ESCOLHER" in textos and "MENU" in textos, "A fita embaixo ensina A/D, Enter e Esc")
	verificar(not ("sair" in menu._pontos_disponiveis()), "SAIR não está mais na volta de A/D (fica no menu do Esc)")
	var visao := cenario.alvo_da_camera("garagem")
	verificar((visao[0] as Vector3).distance_to(CenarioDoMenu.VISAO_GERAL[0]) < 1.0, "A câmera fica na visão geral e só se inclina para o objeto")
	verificar(cenario.ponto_em_foco() == "jogar", "O menu começa com a porta (JOGAR) em foco")
	var lista: Array = menu._pontos_disponiveis()
	var tecla := InputEventAction.new()
	tecla.pressed = true
	tecla.action = "mover_direita"
	menu._unhandled_input(tecla)
	verificar(cenario.ponto_em_foco() == "conquistas", "D passa para o objeto à direita (cortiça de CONQUISTAS)")
	tecla.action = "mover_esquerda"
	menu._unhandled_input(tecla)
	menu._unhandled_input(tecla)
	verificar(cenario.ponto_em_foco() == lista[lista.find("jogar") - 1], "A volta para o objeto à esquerda da porta")
	verificar(("continuar" in lista) == Salvamento.tem_corrida_salva(), "CONTINUAR (o seu skatista) só entra na volta com corrida salva")
	menu._focar_ponto(lista[lista.size() - 1])
	tecla.action = "mover_direita"
	menu._unhandled_input(tecla)
	verificar(cenario.ponto_em_foco() == lista[0], "D no último objeto dá a volta na loja")
	tecla.action = "ui_cancel"
	menu._unhandled_input(tecla)
	await arvore.process_frame
	verificar(menu._sobreposicao is MenuDaLoja, "Esc abre o menu da loja (configurações, controles, cutscenes, sair)")
	if menu._sobreposicao is MenuDaLoja:
		var opcoes := (menu._sobreposicao as MenuDaLoja)._opcoes.get_children()
		var nomes := ""
		for b: Button in opcoes:
			nomes += b.text
		verificar("CUTSCENES" in nomes and "SAIR DO JOGO" in nomes and "CONTROLES" in nomes, "O menu do Esc tem cutscenes, controles e sair do jogo")
		menu._sobreposicao._unhandled_input(tecla)
	await arvore.process_frame
	await arvore.process_frame
	verificar(menu._sobreposicao == null and menu._principal.visible, "Esc de novo fecha o menu da loja")
	menu._focar_ponto("estatisticas")
	tecla.action = "ui_accept"
	menu._unhandled_input(tecla)
	await arvore.process_frame
	verificar(menu._sobreposicao != null, "Enter no fliperama abre os recordes")
	if menu._sobreposicao:
		menu._sobreposicao.queue_free()
	await arvore.process_frame
	verificar(cenario.ponto_em_foco() == "estatisticas", "Fechar a tela volta ao objeto em que estava")
	menu._focar_ponto("garagem")
	verificar(cenario.ponto_em_foco() == "garagem", "Focar GARAGEM leva a câmera à parede de shapes")
	verificar(raiz.get_viewport().physics_object_picking, "Os objetos da loja devem ser clicáveis")
	cenario.ponto_clicado.emit("conquistas")
	await arvore.process_frame
	verificar(menu._sobreposicao != null and not menu._principal.visible, "Clicar na cortiça deve abrir as conquistas")
	if menu._sobreposicao:
		menu._sobreposicao.queue_free()
	await arvore.process_frame
	verificar(menu._principal.visible, "Fechar a tela aberta pelo objeto volta à loja")
	Salvamento.dados["personagens"] = ["bode"]
	menu._abrir_selecao()
	verificar(menu._selecao.visible and not menu._principal.visible, "JOGAR deve abrir a seleção de skatista")
	verificar(cenario.em_selecao() and cenario.fila.skatistas.size() == BancoDeDados.personagens().size(),
		"A seleção mostra todos os skatistas lado a lado na calçada")
	var rig_bloqueado := cenario.fila.skatistas["tijolo"]["rig"] as Node3D
	var malha_bloqueada := rig_bloqueado.find_children("*", "GeometryInstance3D", true, false)
	verificar(not malha_bloqueada.is_empty() and (malha_bloqueada[0] as GeometryInstance3D).material_override is ShaderMaterial,
		"Skatista bloqueado aparece como silhueta de xerox")
	var rig_livre := cenario.fila.skatistas["bode"]["rig"] as Node3D
	var malha_livre := rig_livre.find_children("*", "GeometryInstance3D", true, false)
	verificar(not malha_livre.is_empty() and (malha_livre[0] as GeometryInstance3D).material_override == null,
		"Skatista liberado aparece normal")
	menu._focar_personagem(BancoDeDados.personagem(&"bode"))
	verificar(menu._personagem_escolhido == "bode" and cenario.fila.foco == "bode", "Escolher um skatista põe ele no foco da calçada")
	# Bloqueado: aparece no 3D, mostra como liberar e não deixa dropar.
	menu._focar_personagem(BancoDeDados.personagem(&"tijolo"))
	verificar(menu._personagem_em_foco == "tijolo" and menu._botao_dropar.disabled and menu._ficha.botao_comprar != null,
		"Skatista bloqueado mostra como liberar e não deixa dropar")
	verificar_igual(menu._personagem_escolhido, "bode", "Olhar um bloqueado não troca o skatista escolhido")
	Salvamento.dados["latinhas"] = 5000
	menu._comprar(BancoDeDados.personagem(&"tijolo"))
	verificar(Salvamento.personagem_liberado(&"tijolo") and Salvamento.latinhas() == 5000 - BancoDeDados.personagem(&"tijolo").preco,
		"Comprar com latinhas deve liberar o skatista")
	menu._fechar_selecao()
	verificar(menu._principal.visible, "VOLTAR deve retornar à loja")
	for caminho in ["res://scripts/interfaces/tela_de_desbloqueios.gd", "res://scripts/interfaces/tela_de_estatisticas.gd",
			"res://scripts/interfaces/tela_de_conquistas.gd"]:
		menu._abrir(caminho)
		await arvore.process_frame
		verificar(menu._sobreposicao != null and menu._sobreposicao.get_child_count() > 0, "%s deve abrir com conteúdo" % caminho.get_file())
		if menu._sobreposicao:
			menu._sobreposicao.queue_free()
		await arvore.process_frame
		verificar(menu._principal.visible, "Fechar %s deve voltar ao menu" % caminho.get_file())
	menu._abrir_configuracoes()
	await arvore.process_frame
	verificar(menu._sobreposicao is MenuDeConfiguracoes, "CONFIGURAÇÕES deve abrir no menu principal")
	if menu._sobreposicao:
		(menu._sobreposicao as MenuDeConfiguracoes).fechar()
	await arvore.process_frame
	cena_menu.queue_free()
	await _esperar(0.2)

	var garagem := (load(Constantes.CENA_GARAGEM) as PackedScene).instantiate()
	raiz.add_child(garagem)
	await _esperar(0.3)
	var personalizacao := garagem.get_node("Interface/Personalizacao") as PersonalizacaoDoSkate
	verificar(personalizacao != null, "Garagem deve ter a tela de personalização")
	if personalizacao:
		for tipo: String in Constantes.ORDEM_TIPOS_COMPONENTE:
			personalizacao._selecionar_tipo(tipo)
			var pecas := BancoDeDados.componentes_do_tipo(tipo)
			verificar(personalizacao._lista.get_child_count() == pecas.size(), "Garagem: lista de %s deve mostrar todas as peças" % tipo)
			for comp: DadosDoComponente in pecas:
				personalizacao._selecionar_peca(String(comp.id))
				verificar(personalizacao._nome.text.to_upper() == comp.nome.to_upper(), "Garagem: selecionar %s deve mostrar os detalhes" % comp.nome)
				verificar(personalizacao._perfil.get_child_count() > 0, "Garagem: perfil do skate deve ser exibido")
			# A vitrine mostra só a peça do tipo escolhido (nada das outras).
			await _esperar(0.05)
			var vitrine := personalizacao._vitrine
			var malhas := vitrine.peca_atual().find_children("*", "MeshInstance3D", true, false)
			var nomes := {}
			for m: Node in malhas:
				nomes[String(m.name)] = true
			var esperado: Dictionary = {"deck": ["Shape", "Estampa", "Lixa"], "trucks": ["Trucks"], "rodas": ["Rodas", "Rolamentos"], "rolamentos": ["Rolamentos"], "lixa": ["Shape", "Estampa", "Lixa"]}
			var permitidos: Array = esperado[tipo]
			var so_a_peca := not nomes.is_empty()
			for nome: String in nomes:
				so_a_peca = so_a_peca and (nome in permitidos or (nome.begins_with("Viva") and tipo in ["trucks", "rodas"]))
			verificar(vitrine.tipo_mostrado == tipo and so_a_peca, "Garagem: a vitrine mostra só a peça (%s), não o skate inteiro (%s)" % [tipo, nomes.keys()])
		# Girar livre: a vista de baixo vira a peça de cabeça pra baixo.
		personalizacao._vista("baixo")
		await _esperar(0.8)
		# A parte de cima da peça aponta para longe da câmera (que fica em +Z): a de baixo fica de frente.
		verificar(personalizacao._vitrine.get_node("Suporte").global_basis.y.z < -0.8, "Garagem: a vista de baixo deve mostrar a parte de baixo da peça")
		# O shape entra mostrando a parte de baixo (a estampa).
		personalizacao._selecionar_tipo("deck")
		await _esperar(0.8)
		verificar(personalizacao._vitrine.get_node("Suporte").global_basis.y.z < -0.8, "Garagem: o shape aparece primeiro de baixo")
		verificar(personalizacao.find_children("*", "Button", true, false).filter(_eh_botao_de_vista).is_empty(),
			"Garagem: sem botões de vista (CIMA/BAIXO/LADO/FRENTE/GIRAR/MONTADO)")
		var botao := personalizacao._botao_acao
		verificar(botao.get_global_rect().end.y <= personalizacao.get_viewport_rect().size.y and botao.size.x >= 300.0,
			"Garagem: o botão de ação fica inteiro na tela")
	garagem.queue_free()
	await _esperar(0.2)


## Primeira vez, catálogo e a cutscene certa na hora certa (com a troca de cena desviada).
func _historia_na_hora_certa() -> void:
	_teste_atual = "integracao_historia"
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["tutorial_concluido"] = true
	verificar(Salvamento.primeira_vez(), "Salvamento novo começa na primeira vez")
	Salvamento.marcar_primeira_corrida_feita()
	verificar(not Salvamento.primeira_vez(), "Depois da primeira morte/vitória o JOGAR abre a seleção")
	verificar(CatalogoDeCutscenes.LISTA.size() == 12, "Doze cutscenes no catálogo")
	verificar(CatalogoDeCutscenes.LISTA.filter(func(c: Dictionary) -> bool: return c["tipo"] == "ligacao").size() == 5, "Cinco são ligações")
	verificar(CatalogoDeCutscenes.da_fase("pista_velha") == "", "A Pista Velha não tem cutscene de entrada (a dela é a intro)")
	verificar(CatalogoDeCutscenes.depois_da_fase("marco_zero") == "final", "Depois do Marco Zero vem a final")
	verificar(CatalogoDeCutscenes.depois_da_fase("revanche_do_rei") == "", "Pista bônus não tem ligação")
	var idas: Array = []
	Cenas.desvio = func(caminho: String) -> void: idas.append([caminho, Cenas.cutscene_atual])
	Corrida.nova_corrida("rata")
	for i in BancoDeDados.fases().size():
		var fase := BancoDeDados.fase(i)
		var entrada := CatalogoDeCutscenes.da_fase(String(fase.id))
		verificar((entrada != "") == (i > 0), "%s tem cutscene de entrada" % fase.nome)
		if i > 0:
			idas.clear()
			Cenas.entrar_no_do_mapa(String(fase.id))
			verificar(idas == [[Constantes.CENA_CUTSCENE, entrada]], "Entrar em %s toca %s" % [fase.nome, entrada])
			Cenas.cutscene_terminou()
			verificar(idas.size() == 2 and idas[1][0] == Constantes.CENA_JOGO, "Depois de %s começa a fase" % entrada)
			idas.clear()
			Cenas.entrar_no_do_mapa(String(fase.id))
			verificar(idas.size() == 1 and idas[0][0] == Constantes.CENA_JOGO, "%s não toca de novo" % entrada)
		# Fase vencida: a ligação (ou a final) toca antes do mapa, uma vez só.
		var ligacao := CatalogoDeCutscenes.depois_da_fase(String(fase.id))
		verificar(ligacao != "", "%s tem cutscene depois da vitória" % fase.nome)
		for vez in 2:
			idas.clear()
			Salvamento.guardar_cutscene_pendente(ligacao)
			Cenas.ir_para_mapa()
			if vez == 0:
				verificar(idas == [[Constantes.CENA_CUTSCENE, ligacao]], "Primeira vitória em %s toca %s" % [fase.nome, ligacao])
				Cenas.cutscene_terminou()
				verificar(idas.size() == 2 and idas[1][0] == Constantes.CENA_MAPA, "Depois de %s abre o mapa" % ligacao)
				verificar(Salvamento.cutscene_pendente() == "", "%s sai da espera" % ligacao)
			else:
				verificar(idas.size() == 1 and idas[0][0] == Constantes.CENA_MAPA, "Segunda vitória em %s vai direto ao mapa" % fase.nome)
	# Rever em sequência: uma atrás da outra; pular volta para a loja.
	var vistas := CatalogoDeCutscenes.vistas()
	verificar(vistas.size() == 11, "Viu todas menos a intro (%d)" % vistas.size())
	idas.clear()
	Cenas.tocar_em_sequencia(vistas)
	for i in vistas.size():
		verificar(idas.size() == i + 1 and idas[i][1] == vistas[i], "Sequência na ordem: %s" % vistas[i])
		Cenas.cutscene_pulada = false
		Cenas.cutscene_terminou()
	verificar(idas[-1][0] == Constantes.CENA_MENU_PRINCIPAL, "No fim da sequência volta para a loja")
	idas.clear()
	Cenas.tocar_em_sequencia(vistas)
	Cenas.cutscene_pulada = true
	Cenas.cutscene_terminou()
	verificar(idas.size() == 2 and idas[1][0] == Constantes.CENA_MENU_PRINCIPAL, "Pular na sequência volta para a loja")
	Cenas.cutscene_pulada = false
	# "Salvar e sair" na tela de resultado: a ligação espera o Continuar.
	Salvamento.dados["cutscenes_vistas"] = []
	Salvamento.guardar_cutscene_pendente("ligacao_metro")
	Corrida.salvar_checkpoint()
	idas.clear()
	verificar(Cenas.continuar_corrida() and idas == [[Constantes.CENA_CUTSCENE, "ligacao_metro"]], "Continuar mostra a ligação que ficou para trás")
	Cenas.cutscene_atual = ""
	Cenas._depois_da_cutscene = Callable()
	Cenas.desvio = Callable()
	# A lista de rever só mostra as vistas.
	for quantas: int in [0, 1, 12]:
		Salvamento.dados["cutscenes_vistas"] = CatalogoDeCutscenes.LISTA.slice(0, quantas).map(func(c: Dictionary) -> String: return c["id"])
		var tela := TelaDeCutscenes.new()
		raiz.add_child(tela)
		await raiz.get_tree().process_frame
		await raiz.get_tree().process_frame
		var botoes := tela.find_children("*", "Button", true, false)
		verificar(botoes.size() == quantas + (2 if quantas > 1 else 1), "Rever cutscenes: %d vistas, %d botões" % [quantas, botoes.size()])
		var area := tela.get_viewport_rect().grow(1.0)
		for b: Button in botoes:
			verificar(area.encloses(b.get_global_rect()), "Botão %s dentro da tela" % b.text)
		verificar((tela.get_viewport().gui_get_focus_owner() in botoes), "Rever cutscenes: o foco começa num botão")
		tela.queue_free()
		await raiz.get_tree().process_frame
	# Quem viu antes da 6.3 vê o selo VERSÃO NOVA até assistir de novo; quem vê a primeira vez já vê a nova.
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados.erase("cutscenes_refeitas_vistas")
	Salvamento.dados["cutscenes_vistas"] = ["intro", "pizzaria"]
	verificar(CatalogoDeCutscenes.versao_nova("intro") and CatalogoDeCutscenes.versao_nova("pizzaria"), "Vista antes da 6.3 tem versão nova")
	verificar(not CatalogoDeCutscenes.versao_nova("metro"), "A que ele nunca viu não leva selo")
	Salvamento.marcar_cutscene_vista("intro")
	Salvamento.marcar_cutscene_vista("metro")
	verificar(not CatalogoDeCutscenes.versao_nova("intro"), "Rever tira o selo")
	verificar(not CatalogoDeCutscenes.versao_nova("metro"), "Vista pela primeira vez já é a nova")
	var com_selo := TelaDeCutscenes.new()
	raiz.add_child(com_selo)
	verificar(com_selo.find_children("Nova_*", "", true, false).size() == 1 and com_selo.find_child("Nova_pizzaria", true, false) != null, "Só a pizzaria leva o selo")
	com_selo.queue_free()
	await raiz.get_tree().process_frame
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["tutorial_concluido"] = true


func _montar_cutscene(id: String, acabou: Array) -> CenaDeCutscene:
	Cenas.cutscene_atual = id
	Cenas._depois_da_cutscene = func() -> void: acabou[0] = true
	Cenas.perguntar_tutorial = id == "intro"
	var cena := (load(Constantes.CENA_CUTSCENE) as PackedScene).instantiate() as CenaDeCutscene
	raiz.add_child(cena)
	cena.set_process(false)
	return cena


func _cutscenes_1() -> void:
	await _assistir_cutscenes(["intro"])


func _cutscenes_2() -> void:
	await _assistir_cutscenes(["pizzaria"])


func _cutscenes_3() -> void:
	await _assistir_cutscenes(["metro"])


func _cutscenes_4() -> void:
	await _assistir_cutscenes(["glub_park"])


func _cutscenes_5() -> void:
	await _assistir_cutscenes(["usina"])


func _cutscenes_6() -> void:
	await _assistir_cutscenes(["marco_zero"])


func _cutscenes_7() -> void:
	await _assistir_cutscenes(["final"])


func _cutscenes_8() -> void:
	await _assistir_cutscenes(["ligacao_pista_velha", "ligacao_pizzaria", "ligacao_metro", "ligacao_glub_park", "ligacao_usina"])


## Nenhuma pose, clipe ou meio de caminho entre os dois enterra o cotovelo ou a mão no tronco, em corpo nenhum.
func _bracos_fora_do_corpo() -> void:
	_teste_atual = "integracao_bracos_fora_do_corpo"
	var palco := Node3D.new()
	raiz.add_child(palco)
	var elenco: Array[AtorDeCena] = []
	for id in ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]:
		var a := AtorDeCena.skatista(id)
		palco.add_child(a)
		a.a_pe()
		a.position.x = elenco.size() * 3.0
		elenco.append(a)
	await raiz.get_tree().process_frame
	var antes := {}
	for nome: String in [""] + AtorDeCena.POSES.keys():
		var pior := {}
		for a in elenco:
			a.fazer_pose(nome, 9.0)
		for i in 24:
			for a in elenco:
				a.atualizar(0.04)
				var guarda: GuardaDosBracos = a.rig.guarda
				antes[nome] = maxf(float(antes.get(nome, 0.0)), snappedf(guarda.antes, 0.01))
				if guarda.depois > float(pior.get("quanto", 0.0)):
					pior = {"quanto": guarda.depois, "quem": a.chave, "quadro": i}
			await raiz.get_tree().process_frame
		verificar(float(pior.get("quanto", 0.0)) < 0.12, "Pose \"%s\": braço dentro do corpo %s" % [nome, pior])
	print("    braço dentro do corpo antes da guarda: %s" % antes)
	# Uma pose ruim de propósito prova que a medida enxerga e que a guarda corrige.
	for a in elenco:
		a.rig.aplicar_imediato({"braco_e": Vector3(0, 0, -34), "antebraco_e": Vector3(-20, -60, 0)})
	await raiz.get_tree().process_frame
	await raiz.get_tree().process_frame
	for a in elenco:
		verificar(a.rig.guarda.antes > 0.2 and a.rig.guarda.depois < 0.12, "%s: a guarda tira o braço do corpo (de %.2f para %.2f)" % [a.chave, a.rig.guarda.antes, a.rig.guarda.depois])
	palco.free()


## Assiste cada uma do começo ao fim, com passo fixo: a fala espera o jogador, a ação anda sozinha.
func _assistir_cutscenes(ids: Array) -> void:
	_teste_atual = "integracao_cutscenes"
	const PASSO := 0.1
	var ingles := RegEx.create_from_string("(?i)\\b(the|and|you|skip|press|start|continue|end|credits|loading|play)\\b")
	for id: String in ids:
		var principal: bool = CatalogoDeCutscenes.dados(id)["tipo"] == "principal"
		var acabou := [false]
		var cena := _montar_cutscene(id, acabou)
		await raiz.get_tree().process_frame
		var passos := cena.roteiro.passos
		var cenas := 0
		var quadros := 0
		var falas := 0
		var seguidas := 0
		for p: Dictionary in passos:
			cenas += int(p["tipo"] == "cena")
			quadros += int(p["tipo"] == "quadro")
			falas += int(p["tipo"] == "fala" or p["tipo"] == "narracao")
			for campo: String in ["texto", "titulo"]:
				if p.has(campo) and not (id == "final" and p["tipo"] == "credito"):
					verificar(ingles.search(String(p[campo])) == null, "%s sem inglês: %s" % [id, p[campo]])
			if p["tipo"] == "fala" or p["tipo"] == "narracao":
				verificar(String(p["texto"]).length() <= 60, "%s: fala com até 60 letras: %s" % [id, p["texto"]])
				seguidas += 1
				verificar(seguidas <= 2, "%s: no máximo duas falas seguidas sem ação: %s" % [id, p["texto"]])
			elif p["tipo"] in ["acao", "quadro", "credito"]:
				seguidas = 0
		verificar(quadros <= 2, "%s: até 2 quadros de zine (%d)" % [id, quadros])
		var ritmo := CatalogoDeCutscenes.ritmo(id)
		verificar(falas <= ritmo[1], "%s: %d falas (máximo %d)" % [id, falas, ritmo[1]])
		_falas_com_acao(id)
		verificar(cenas >= (4 if principal else 1), "%s: %d cenas" % [id, cenas])
		var tempo := 0.0
		var leitura := 0.0
		var lata := false
		var de_skate := 0.0
		var testou_espera := false
		var testou_acao := false
		var parado := 0
		var raspadas := 0
		var pior_folga := 0.0
		while not cena.terminando and not cena.pergunta_aberta and parado < 4000:
			parado += 1
			cena.simular(PASSO)
			if cena.indice >= passos.size() or not (id == "final" and _ja_tem_credito(passos, cena.indice)):
				tempo += PASSO
			for chave: String in cena._objetos:
				if chave.begins_with("lata") and (cena._objetos[chave] as Node3D).is_visible_in_tree():
					lata = true
			for chave: String in cena._atores:
				var a: AtorDeCena = cena._atores[chave]
				if a.visible and a.de_skate:
					de_skate += PASSO
					break
			for chave: String in cena._atores:
				var folga := (cena._atores[chave] as AtorDeCena).folga_do_grind()
				if folga >= 0.0:
					raspadas += 1
					pior_folga = maxf(pior_folga, folga)
			if cena.esperando():
				if cena.legenda.terminou_de_escrever():
					if passos[cena.indice]["tipo"] == "fala":
						# O esqueleto só assume a pose (sentado, agachado) no quadro seguinte.
						await raiz.get_tree().process_frame
						_conferir_quem_fala(cena, id)
					verificar(cena.legenda.linhas_da_fala() <= 2, "%s: fala em até 2 linhas: %s" % [id, passos[cena.indice]["texto"]])
					if not testou_espera:
						testou_espera = true
						var onde := cena.indice
						for k in 80:
							cena.simular(PASSO)
						verificar(cena.indice == onde, "%s: a fala espera o jogador" % id)
					leitura += String(passos[cena.indice]["texto"]).length() * 0.045 + 0.6
					cena.avancar()
			elif not testou_acao and cena.indice >= 0 and cena.indice < passos.size() and passos[cena.indice]["tipo"] == "acao":
				testou_acao = true
				var onde := cena.indice
				cena.avancar()
				cena.avancar()
				verificar(cena.indice == onde, "%s: Enter não pula ação" % id)
				for k in ceili(float(passos[onde]["dur"]) / PASSO) + 1:
					cena.simular(PASSO)
				verificar(cena.indice > onde, "%s: a ação anda sozinha" % id)
		verificar(testou_acao and testou_espera, "%s tem ação e fala" % id)
		verificar(lata, "%s: a latinha aparece" % id)
		verificar(pior_folga < 0.15, "%s: o shape desliza no trilho que existe (folga de %.2f m em %d quadros)" % [id, pior_folga, raspadas])
		verificar(raspadas >= 5 or not ("grinda(" in FileAccess.get_file_as_string(CenaDeCutscene.PASTA % id)), "%s: o grind foi medido (%d quadros)" % [id, raspadas])
		var total := tempo + leitura
		print("    %-22s %5.1f s | %2d falas | %4.1f s de skate" % [id, total, falas, de_skate])
		verificar(total >= ritmo[0] * (0.8 if principal else 0.55) and total <= ritmo[0] * 1.08, "%s dura %.1f s (alvo %d)" % [id, total, ritmo[0]])
		verificar(de_skate >= (8.0 if principal else 0.0), "%s: alguém anda de skate por %.0f s" % [id, de_skate])
		if id == "intro":
			verificar(cena.pergunta_aberta, "A intro termina perguntando se o jogador quer o tutorial")
			cena.escolher_tutorial(false)
			verificar(Salvamento.tutorial_concluido(), "NÃO na pergunta marca o tutorial como visto")
		verificar(acabou[0] and Salvamento.cutscene_vista(id), "Cutscene %s termina, avisa o fluxo e fica marcada como vista" % id)
		verificar(is_equal_approx(Engine.time_scale, 1.0) and not raiz.get_tree().paused, "%s devolve o tempo e a pausa" % id)
		cena.queue_free()
		await _esperar(0.1)
	_limpar_cutscenes()


## Fala só com alguém fazendo algo: além de câmera, rosto e som, algum gesto mexe com o mundo.
func _falas_com_acao(id: String) -> void:
	var mexe := RegEx.create_from_string("\\b(vai|rola|pose|manobra|grinda|clipe|segura|vira|leva|passa|passa_ator|acena|sacode|poe|efeito|sobe_no_skate|desce_do_skate|tira_obj)\\(")
	for linha in FileAccess.get_file_as_string(CenaDeCutscene.PASTA % id).split("\n"):
		if linha.strip_edges().begins_with("fala("):
			verificar(mexe.search(linha) != null, "%s: fala com ação: %s" % [id, linha.strip_edges().left(70)])


func _ja_tem_credito(passos: Array[Dictionary], indice: int) -> bool:
	for i in maxi(indice, 0) + 1:
		if passos[i]["tipo"] == "credito":
			return true
	return false


## Quem fala aparece: a cabeça fica dentro do quadro (16:9, sem as faixas pretas).
func _conferir_quem_fala(cena: CenaDeCutscene, id: String) -> void:
	var quem := cena._quem_fala()
	if quem == null or not quem.visible:
		return
	var camera := cena.camera
	var p := camera.global_transform.affine_inverse() * quem.ponto_da_cabeca()
	var meia := tan(deg_to_rad(camera.fov) * 0.5)
	var na_tela := Vector2(p.x / (-p.z * meia * 16.0 / 9.0), p.y / (-p.z * meia))
	verificar(p.z < -0.2 and absf(na_tela.x) < 0.97 and absf(na_tela.y) < 0.8, "%s: %s aparece quando diz \"%s\" (%s)" % [id, quem.chave, cena.roteiro.passos[cena.indice]["texto"], na_tela])


## O portão do Sufoco acha lugar plano e livre onde quer que o chefe tenha fechado a arena.
func _portao_em_qualquer_arena_1() -> void:
	await _portao_em_qualquer_arena([0, 1, 2])


func _portao_em_qualquer_arena_2() -> void:
	await _portao_em_qualquer_arena([3, 4, 5])


func _portao_em_qualquer_arena(fases: Array) -> void:
	_teste_atual = "portao_do_sufoco"
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 77
	for indice: int in fases:
		var jogo := _novo_jogo(indice)
		await _esperar(1.2)
		var area := jogo.pista.limites.grow(-22.0)
		for i in 14:
			var centro := jogo.inimigos.ponto_navegavel(Vector3(sorteio.randf_range(area.position.x, area.end.x), 0.5, sorteio.randf_range(area.position.y, area.end.y)))
			jogo._arena = Vector3(centro.x, 16.0, centro.z)
			jogo.jogador.global_position = jogo.inimigos.ponto_navegavel(centro + Vector3(sorteio.randf_range(-9, 9), 0, sorteio.randf_range(-9, 9))) + Vector3(0, 0.1, 0)
			jogo._abrir_saida()
			var onde := jogo.saida_do_sufoco.global_position
			verificar(jogo._aberto_para_o_portao(onde, Vector3(centro.x, 0, centro.z)), "Fase %d, arena em %s: o portão abre num lugar livre (%s)" % [indice + 1, centro, onde])
			jogo.saida_do_sufoco.free()
			jogo.saida_do_sufoco = null
		jogo.free()
		await _esperar(0.1)


func _limpar_cutscenes() -> void:
	Cenas.perguntar_tutorial = false
	Cenas.cutscene_pulada = false
	Cenas.cutscene_atual = ""
	Cenas._depois_da_cutscene = Callable()
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["tutorial_concluido"] = true


func _pular_cutscenes_1() -> void:
	await _pular_cutscenes(0)


func _pular_cutscenes_2() -> void:
	await _pular_cutscenes(1)


## Pular em pontos diferentes: toque em Esc só avisa; segurar 1 s sai. A memória volta ao que era.
func _pular_cutscenes(parte: int) -> void:
	_teste_atual = "integracao_pular_cutscenes"
	var arvore := raiz.get_tree()
	var i := -1
	for c: Dictionary in CatalogoDeCutscenes.LISTA:
		i += 1
		if i % 2 != parte:
			continue
		var id: String = c["id"]
		for fracao: float in [0.0, 0.35, 0.8]:
			var antes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			var acabou := [false]
			var cena := _montar_cutscene(id, acabou)
			Cenas.perguntar_tutorial = false
			await arvore.process_frame
			var alvo := int(cena.roteiro.passos.size() * fracao)
			var voltas := 0
			while cena.indice < alvo and voltas < 3000:
				voltas += 1
				cena.simular(0.1)
				if cena.esperando():
					cena.avancar()
			var esc := InputEventAction.new()
			esc.action = &"pausar"
			esc.pressed = true
			cena._unhandled_input(esc)
			cena._ler_pular(0.2)
			var solta := InputEventAction.new()
			solta.action = &"pausar"
			solta.pressed = false
			cena._unhandled_input(solta)
			for k in 20:
				cena._ler_pular(0.1)
			verificar(not cena.terminando and not acabou[0], "%s em %d%%: um toque em Esc não pula" % [id, fracao * 100])
			cena._unhandled_input(esc)
			for k in 11:
				cena._ler_pular(0.1)
			verificar(cena.terminando and acabou[0] and Cenas.cutscene_pulada, "%s em %d%%: segurar Esc pula" % [id, fracao * 100])
			verificar(is_equal_approx(Engine.time_scale, 1.0) and not arvore.paused, "%s pulada devolve o tempo e a pausa" % id)
			cena.queue_free()
			await arvore.process_frame
			await arvore.process_frame
			var depois := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			verificar(depois <= antes + 4, "%s libera a memória (%d → %d nós)" % [id, antes, depois])
	_limpar_cutscenes()


## Fecha as telas de "subiu de nível" abertas (elas pausam o jogo).
func _fechar_escolhas(jogo: GerenciadorDeFases) -> void:
	while jogo.tela_melhorias.visible:
		jogo.tela_melhorias._escolher(0)
		await _esperar(0.4)


# --- Força, ondas e Sufoco --------------------------------------------------------------------------
func _marcos_no_tres() -> void:
	_teste_atual = "integracao_marcos_no_tres"
	await _provocar_marcos(0)


func _marcos_no_maximo() -> void:
	_teste_atual = "integracao_marcos_no_maximo"
	await _provocar_marcos(1)


## Liga o marco `qual` (0 = nível 3, 1 = máximo) de todas as melhorias e provoca cada um no jogo de
## verdade: todos precisam ter agido (MarcosDeMelhoria.usos) e a horda precisa ter apanhado.
func _provocar_marcos(qual: int) -> void:
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	var j := jogo.jogador
	jogo.ondas.ativo = false
	jogo.recompensas.process_mode = Node.PROCESS_MODE_DISABLED
	Corrida.melhorias = {}
	var esperados := PackedStringArray()
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		if not m.eh_evolucao():
			Corrida.melhorias[String(m.id)] = int(m.marcos[qual]["nivel"])
			esperados.append(String(m.marcos[qual]["chave"]))
	j.recalcular_atributos()
	j.atributos.chance_critico = 1.0
	var soma := {"dano": 0.0}
	var ao_dano := func(_p: Vector3, valor: float, _c: bool, _cor: Color): soma["dano"] += valor
	Eventos.dano_causado.connect(ao_dano)
	var tanque := BancoDeDados.inimigo(&"tanque")
	var roda := func(quantos: int) -> void:
		for i in quantos:
			var ang := TAU * i / quantos
			jogo.inimigos.gerar(tanque, j.global_position + Vector3(cos(ang), 0.2, sin(ang)) * (2.0 + (i % 4) * 1.4), false, 40.0, 0.0)
	roda.call(16)
	await _esperar(0.3)
	# Rolando: remar, curva, atropelo, gasolina, spray solto, brasa.
	j.velocity = Vector3(0, 0, 4)
	j.rumo = 0.0
	Input.action_press("mover_frente")
	await _esperar(0.7)
	for i in 60:
		j.velocity.x = sin(j.rumo) * 9.0
		j.velocity.z = cos(j.rumo) * 9.0
		if i > 10:
			j.rumo += 0.12
		await raiz.get_tree().physics_frame
	j.velocity = FuncoesAuxiliares.achatar(j.direcao_frente()) * 12.5
	j.marcos.ao_atropelar(jogo.inimigos.ativos[0], 10.0)
	await raiz.get_tree().physics_frame
	Input.action_release("mover_frente")
	Input.action_press("frear")
	for i in 40:
		await raiz.get_tree().physics_frame
	Input.action_release("frear")
	# Derrapada parada em velocidade (rastro, arrancada, freada).
	j.velocity = j.direcao_frente() * 10.0
	await raiz.get_tree().physics_frame
	j.derrapada.tentar(j.direcao_frente())
	await _esperar(0.9)
	# Combos com manobras de verdade (giro completo e Difícil incluídos).
	roda.call(12)
	for volta in 2:
		for id: StringName in [&"tre_flip", &"kickflip", &"shove_it", &"shove_it_360", &"varial_kickflip", &"heelflip"]:
			var manobra := BancoDeDados.manobra(id)
			if manobra == null:
				continue
			for alvo in jogo.inimigos.ativos:
				if alvo.esta_vivo() and randf() < 0.3:
					alvo.vida = alvo.vida_maxima * 0.3
			j.manobras.manobra_concluida.emit(manobra)
			await _esperar(0.12)
	j.marcos.mult_do_pulso()
	await _esperar(0.45)
	j.habilidades._escudo_pronto = false
	j.receber_dano(3.0, j.global_position + Vector3(1, 0, 0), true)
	j.combos.finalizar(false)
	j.manobras.manobra_concluida.emit(BancoDeDados.manobra(&"kickflip"))
	j.combos.finalizar(false)
	# No ar, pouso, queda e trilho.
	roda.call(10)
	await _esperar(0.2)
	j.skate.ollie()
	await _esperar(0.7)
	j.skate.aterrissou.emit(0.9, -5.0)
	j.marcos.segurar_queda()
	j.skate.caiu.emit("teste")
	j.skate.grind_terminado.emit()
	roda.call(10)
	await _esperar(0.2)
	var antes := j.skate.estado
	j.skate.estado = ControladorDoSkate.EstadoSkate.GRIND
	j.poderes._corrimao_eletrico()
	j.poderes._spray_toxico()
	j.skate.estado = antes
	# Pancadas: escudo, troco e último gás.
	j.habilidades._escudo_pronto = true
	j.habilidades.tentar_bloquear(j.global_position + Vector3(1, 0, 0))
	j.habilidades._recarga_escudo = 0.01
	j.vida = 12.0
	j.ferido.emit(3.0)
	await _esperar(0.2)
	# Abates (turbo ligado), gemas, latinhas e nível.
	j.skate.ativar_turbo(1.2, 3.0)
	for i in 200:
		Eventos.inimigo_morto.emit(j.global_position + Vector3(2, 0, 0), BancoDeDados.inimigo(&"comum"), false)
	for i in 22:
		Eventos.item_coletado.emit("xp", 1.0)
	Eventos.item_coletado.emit("latinha", 1.0)
	j.marcos.ao_morrer_queimando(j.global_position, 5.0)
	jogo.recompensas.process_mode = Node.PROCESS_MODE_INHERIT
	jogo.recompensas.soltar("latinha", j.global_position + Vector3(9, 0.5, 0), 1.0)
	jogo.xp.explodir()
	Eventos.subiu_de_nivel.emit(5)
	jogo.melhorias.quantidade_de_cartas("nivel")
	# A pé: os poderes que só saem no chão, e o clone, as minas e a câmera lenta terminam.
	if j.no_skate:
		j.alternar_modo()
	roda.call(12)
	var limite := 0.0
	var faltam := esperados
	while limite < 14.0:
		await _esperar(0.5)
		limite += 0.5
		if jogo.tela_melhorias.visible:
			await _fechar_escolhas(jogo)
		faltam = PackedStringArray()
		for chave in esperados:
			if not j.marcos.usos.has(chave):
				faltam.append(chave)
		if faltam.is_empty():
			break
		j.vida = j.atributos.vida_maxima
	verificar(faltam.is_empty(), "Todo marco age no jogo (faltaram: %s)" % ", ".join(faltam))
	verificar(soma["dano"] > 2000.0, "Os marcos e poderes machucam a horda (%.0f)" % soma["dano"])
	Eventos.dano_causado.disconnect(ao_dano)
	Engine.time_scale = 1.0
	raiz.get_tree().paused = false
	jogo.queue_free()
	Corrida.ativa = false
	await _esperar(0.3)


## Explosão de nível: mata comuns, não mata elite nem chefe, cura 10% e só depois abre as cartas.
func _explosao_de_nivel() -> void:
	_teste_atual = "integracao_explosao_de_nivel"
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	var j := jogo.jogador
	jogo.ondas.ativo = false
	jogo.recompensas.process_mode = Node.PROCESS_MODE_DISABLED
	jogo.chefes.invocar_chefe_final()
	var chefe := await _chefe_vulneravel()
	chefe.global_position = j.global_position + Vector3(3, 0.2, 0)
	chefe.vida = 5.0
	var comum := BancoDeDados.inimigo(&"comum")
	var perto := jogo.inimigos.gerar(comum, j.global_position + Vector3(0, 0.2, 4), false, 6.0, 0.0)
	var elite := jogo.inimigos.gerar(BancoDeDados.inimigo(&"tanque"), j.global_position + Vector3(-4, 0.2, 0), true, 6.0, 0.0)
	var longe := jogo.inimigos.gerar(comum, j.global_position + Vector3(0, 0.2, 14), false, 6.0, 0.0)
	await raiz.get_tree().physics_frame
	await raiz.get_tree().physics_frame
	j.vida = 40.0
	jogo.xp.adicionar(jogo.xp.necessaria())
	verificar(not perto.esta_vivo(), "A explosão mata o comum que está perto")
	verificar(elite.esta_vivo() and longe.esta_vivo(), "Elite aguenta, e quem está longe também")
	verificar(chefe.esta_vivo() and chefe.vida >= 1.0, "A explosão nunca mata o chefe")
	verificar_proximo(j.vida, 40.0 + j.atributos.vida_maxima * 0.1, 0.6, "Subir de nível cura 10%")
	verificar(not jogo.tela_melhorias.visible, "A explosão aparece antes das cartas")
	await _esperar(0.9)
	verificar(jogo.tela_melhorias.visible, "As cartas vêm logo depois")
	await _fechar_escolhas(jogo)
	raiz.get_tree().paused = false
	jogo.queue_free()
	Corrida.ativa = false
	await _esperar(0.3)


## Aperta → pico → respiro: no respiro só surgem vagantes, e cada volta traz mais gente.
func _ritmo_das_ondas() -> void:
	_teste_atual = "integracao_ritmo"
	var jogo := _novo_jogo(1)
	await _esperar(1.0)
	var o := jogo.ondas
	jogo.set_physics_process(false)
	jogo.jogador.atributos.reducao_dano = 1.0
	var respiros := {"n": 0}
	var ao_respirar := func(_d): respiros["n"] += 1
	Eventos.respiro_iniciado.connect(ao_respirar)
	var tipos_novos := 0
	var elites := 0
	var no_respiro := 0
	# Passos de 1/10 s, com a pista esvaziada para a lotação não segurar a conta.
	for passo in 2400:
		var antes := o.surgidos_por_ciclo[o.ciclo_de_onda]
		var ciclo := o.ciclo_de_onda
		jogo.dificuldade.tempo = o.tempo
		o._physics_process(0.1)
		if ciclo == o.ciclo_de_onda and o.ritmo == SistemaDeOndas.Ritmo.RESPIRO and o.tempo_no_ritmo > 0.15:
			no_respiro += o.surgidos_por_ciclo[ciclo] - antes
		if passo % 5 == 0:
			for inimigo in jogo.inimigos.ativos.duplicate():
				if o.em_primeira_onda():
					elites += 1 if inimigo.elite else 0
					tipos_novos += 0 if jogo.fase.primeira_onda.has(String(inimigo.dados.id)) else 1
				jogo.inimigos.devolver(inimigo)
		if passo % 60 == 0:
			await raiz.get_tree().process_frame
		if o.ciclo_de_onda >= 3:
			break
	verificar(respiros["n"] >= 3, "Cada volta tem um respiro (%d)" % respiros["n"])
	verificar_igual(no_respiro, 0, "No respiro não chega perseguidor")
	verificar(tipos_novos == 0 and elites == 0, "A primeira onda não traz tipos novos nem elites")
	verificar(o.surgidos_por_ciclo[1] > o.surgidos_por_ciclo[0] and o.surgidos_por_ciclo[2] > o.surgidos_por_ciclo[1],
		"A pressão cresce de volta em volta (%s)" % str(o.surgidos_por_ciclo))
	Eventos.respiro_iniciado.disconnect(ao_respirar)
	jogo.queue_free()
	Corrida.ativa = false
	await _esperar(0.3)


## O relógio some com o chefe em campo e volta no Sufoco; o portão abre aos 10 s, os baús caem a cada
## 30 s, segurar "interagir" sai com tudo; cair custa metade; amanhecer paga o bônus.
func _sufoco_saida() -> void:
	await _relogio_e_portao(["saiu"])


func _sufoco_queda() -> void:
	await _relogio_e_portao(["caiu"])


func _sufoco_amanhecer() -> void:
	await _relogio_e_portao(["amanheceu"])


## Zumbis da 6.3: silhuetas, erros, espanto, cabeça que acompanha, vozes com teto e nada mudando na luta.
func _zumbis_bizarros() -> void:
	_teste_atual = "integracao_zumbis_bizarros"
	var erros := {}
	AparenciaDeZumbis.lugar = "usina"
	var comum := BancoDeDados.inimigo(&"comum")
	for v in AparenciaDeZumbis.variantes(comum):
		erros[AparenciaDeZumbis.gerar(comum, false, v)["bizarro"]["erro"]] = true
	verificar(erros.size() >= 11 and erros.has("mascara"), "Dez erros e o do lugar (%d)" % erros.size())
	for dados: DadosDoInimigo in BancoDeDados.inimigos():
		verificar(dados.escala >= 0.9, "%s não é criança" % dados.id)
		for som: String in ["1", "2", "golpe"]:
			verificar(Audio.som("voz_%s_%s" % [dados.id, som]) != null, "Voz %s de %s" % [som, dados.id])
	verificar(CorpoGeometrico.COR_FERIDA.g > CorpoGeometrico.COR_FERIDA.r, "Ferida é gosma, não carne")
	var jogo := _novo_jogo(0)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	jogo.inimigos.limpar_todos(true)
	var j := jogo.jogador
	j.atributos.reducao_dano = 1.0
	# Parado e longe: só a cabeça vira.
	var z := jogo.inimigos.gerar(comum, j.global_position + Vector3(22, 0.3, 0), false, 1.0, 1.0)
	z.ia.vagar_em(z.global_position)
	z.ia._espera_vagar = 99.0
	z.rumo = FuncoesAuxiliares.rumo_da_direcao(Vector3.BACK)
	await _esperar(1.6)
	verificar(z.ia.esta_vagando() and absf(z.animador._olhar) > 60.0, "Parado, acompanha com a cabeça (%.0f graus)" % z.animador._olhar)
	verificar(absf(angle_difference(z.rumo, FuncoesAuxiliares.rumo_da_direcao(Vector3.BACK))) < 0.05, "O corpo não vira")
	# Percebeu: meio segundo imóvel, e vem.
	var onde := z.global_position
	z.ia.alertar()
	await _esperar(0.35)
	verificar(z.ia.espanto > 0.0 and z.global_position.distance_to(onde) < 0.3, "Percebeu e travou")
	await _esperar(1.0)
	verificar(z.ia.espanto <= 0.0 and z.global_position.distance_to(onde) > 0.5, "E então vem")
	# Vozes: nunca mais de quatro; o silêncio cala todo mundo, menos o aviso de golpe.
	var vozes := jogo.inimigos.vozes
	for i in 12:
		vozes.falar(z, -10.0, i % 3 == 0)
	verificar(vozes.tocando() <= 4 and vozes.get_child_count() == 4, "No máximo quatro vozes (%d)" % vozes.tocando())
	vozes._ate_o_silencio = 0.0
	await _esperar(0.1)
	verificar(vozes.em_silencio() and not vozes.falar(z, -10.0), "A horda cala por um segundo")
	verificar(vozes.falar(z, -10.0, true), "O aviso de golpe passa pelo silêncio")
	# Cada tipo tem passo e queda próprios, e a gosma fica no chão.
	for dados: DadosDoInimigo in BancoDeDados.inimigos():
		var novo := jogo.inimigos.gerar(dados, j.global_position + Vector3(9, 0.3, 4), false, 1.0, 0.0)
		await _esperar(0.25)
		verificar(novo.rig.animacao_atual in [AparenciaDeZumbis.clipe_andar(dados), &"zumbi_parado", &"bz_quatro_parado"] or novo.ia.preparo > 0.0, "%s anda do jeito dele (%s)" % [dados.id, novo.rig.animacao_atual])
		novo.receber_dano(9999.0, {"tipo": "golpe"})
		if dados.id != &"explosivo":
			verificar(novo.rig.animacao_atual == StringName("bz_morte_%s" % dados.id), "%s cai do jeito dele" % dados.id)
	await _esperar(0.3)
	verificar(is_instance_valid(GosmaNoChao._atual) and GosmaNoChao._atual.multimesh.visible_instance_count >= 5, "A gosma fica no chão")
	jogo.free()


## Três atos: velocidade, elites, hordas de dois lados, minichefe de volta, vermelho contínuo, prêmios e a manhã em menos de 2 s.
func _sufoco_em_atos() -> void:
	_teste_atual = "integracao_sufoco_em_atos"
	var jogo := _novo_jogo(1)
	await _esperar(0.8)
	jogo.jogador.atributos.reducao_dano = 1.0
	jogo.jogador.esquivar(9999.0)
	jogo.vencida = true
	jogo._minichefe_chamado = true
	for relogio: Node in [jogo, jogo.dificuldade, jogo.ondas]:
		relogio.set("tempo", jogo.fase.duracao)
	jogo._iniciar_sufoco()
	jogo.ondas.ativo = false
	var d := jogo.dificuldade
	var esperado := [[30.0, 1, 1.0, 20.0, 1], [90.0, 2, 1.15, 15.0, 2], [150.0, 3, 1.3, 10.0, 2]]
	var antes := {"elite": 0.0, "taxa": 0.0, "vida": 0.0, "vermelho": 0.0}
	var cura_antes := 1.0
	verificar_igual(jogo.jogador.mult_cura, 1.0, "Antes do Sufoco a cura rende tudo")
	for caso: Array in esperado:
		jogo._proximo_bau = INF
		jogo.tempo_sufoco = caso[0]
		await _esperar(0.3)
		verificar_igual(d.ato(), caso[1], "Ato aos %d s" % int(caso[0]))
		verificar(is_equal_approx(jogo.inimigos.mult_velocidade, caso[2]), "Zumbis ×%.2f (%.2f)" % [caso[2], jogo.inimigos.mult_velocidade])
		verificar(jogo.jogador.mult_cura == d.mult_cura() and d.mult_cura() < cura_antes, "A cura rende menos no ato %d (%.2f)" % [caso[1], d.mult_cura()])
		cura_antes = d.mult_cura()
		verificar(d.do_ato("horda") == caso[3] and d.do_ato("direcoes") == caso[4], "Hordas do ato %d" % caso[1])
		var agora := {"elite": d.chance_elite(), "taxa": d.taxa_de_surgimento(), "vida": d.mult_vida(), "vermelho": jogo.vermelho_do_sufoco()}
		for chave: String in agora:
			verificar(agora[chave] > antes[chave], "%s cresce no ato %d" % [chave, caso[1]])
		antes = agora
		verificar_igual((jogo.find_child("HUD", true, false) as HUD).tempo.rachaduras, caso[1], "O relógio racha a cada ato")
		if caso[1] >= 2:
			jogo.inimigos.limpar_todos(true)
			jogo.ondas.gerar_horda()
			var lados: Array[int] = [0, 0]
			var primeiro := Vector3.ZERO
			for z: Inimigo in jogo.inimigos.ativos:
				var rumo := FuncoesAuxiliares.achatar(z.global_position - jogo.jogador.global_position).normalized()
				if primeiro == Vector3.ZERO:
					primeiro = rumo
				lados[0 if rumo.dot(primeiro) > 0.4 else 1] += 1
			verificar(lados[0] > 0 and lados[1] > 0, "A horda vem de dois lados (%s)" % [lados])
	# Nenhum zumbi passa do skate em cruzeiro.
	var cruzeiro := ControladorDoSkate.VELOCIDADE_MAXIMA * ControladorDoSkate.FATOR_CRUZEIRO
	for dados: DadosDoInimigo in BancoDeDados.inimigos():
		verificar(jogo.inimigos.no_ritmo(dados.velocidade * 1.12 * 1.1) < cruzeiro, "%s é mais lento que o skate" % dados.id)
	var volta := jogo.chefes.chefes_vivos
	verificar(volta.size() == 1 and volta[0].dados.eh_mini and volta[0].fase2, "O minichefe voltou na segunda forma")
	verificar(is_equal_approx(volta[0].vida_maxima, volta[0].dados.vida * jogo.fase.mult_vida * Corrida.dificuldade().mult_vida * 0.6), "Com 60% da vida")
	verificar(jogo._fila_de_apresentacoes.is_empty(), "Sem cutscene")
	var baus := jogo.recompensas._contar("bau")
	# Ele surge do chão invulnerável; só depois dá para bater.
	await _ate_que(func() -> bool: return not volta[0].invulneravel, 10.0)
	volta[0].receber_dano(1.0e9, {"tipo": "manobra", "classe": 5})
	await _ate_que(func() -> bool: return jogo.recompensas._contar("bau") > baus or jogo.melhorias.aberta, 6.0)
	verificar(jogo.recompensas._contar("bau") > baus or jogo.melhorias.aberta, "Derrubar o minichefe dá um baú")
	await _fechar_escolhas(jogo)
	# Neblina: a 25 m ainda passa a maior parte da cor.
	jogo.tempo_sufoco = 178.0
	await _esperar(0.2)
	verificar(exp(-jogo.clima.ambiente.environment.fog_density * 25.0) > 0.6 or jogo.clima.ambiente.environment.fog_density <= jogo.clima._quadros[4]["d_neb"] * 1.001, "A neblina não esconde zumbi a 25 m")
	verificar(BordaDoSufoco.pulso_da_batida() <= 1.0 and 204.0 / 60.0 / 2.0 < 3.0, "O pulso não passa de 3 por segundo")
	# Prêmios.
	var tinha := Corrida.latinhas_coletadas
	jogo._latinhas_do_bau(4)
	verificar_igual(Corrida.latinhas_coletadas - tinha, int(60 * Corrida.dificuldade().mult_latinhas), "O baú 4 traz latinhas")
	jogo.saida_do_sufoco._physics_process(0.01)
	verificar(str(jogo.latinhas_sufoco) in jogo.saida_do_sufoco.texto_interacao(), "O portão diz quanto se leva (%s)" % jogo.saida_do_sufoco.texto_interacao())
	await _fechar_escolhas(jogo)
	jogo.tempo_sufoco = 179.95
	await _ate_que(func() -> bool: return jogo.encerrada, 3.0)
	await _esperar(1.8)
	verificar(jogo.hora_do_ceu() >= 1.99 and jogo.vermelho_do_sufoco() < 0.01, "A luz limpa entra em menos de 2 s")
	verificar(String(jogo.fase.id) in Salvamento.dados["fases_amanhecidas"], "Amanheceu fica gravado")
	var tapume := TapumeDaFase.criar("pizzaria")
	raiz.add_child(tapume)
	verificar(tapume.find_child("Carimbo", true, false) != null, "O tapume ganha o carimbo SOBREVIVEU")
	tapume.free()
	await _fechar_escolhas(jogo)
	jogo.free()
	raiz.get_tree().paused = false


func _relogio_e_portao(finais: Array) -> void:
	_teste_atual = "integracao_sufoco_" + String(finais[0])
	for como: String in finais:
		var jogo := _novo_jogo(0)
		await _esperar(1.0)
		var barra := (jogo.find_child("HUD", true, false) as HUD).tempo
		jogo.ondas.ativo = false
		jogo.jogador.atributos.reducao_dano = 1.0
		jogo.tempo = jogo.fase.duracao + 0.1
		var chefe := await _chefe_vulneravel()
		if como == "saiu":
			verificar(barra != null and barra.escondida, "Com o chefe em campo o relógio some")
		chefe.vida = 1.0  # só o golpe final: o chefe tem casca grossa
		chefe.vestir_forma(9)  # a última: um golpe não pula forma
		chefe.receber_dano(chefe.vida_maxima * 3.0, {"tipo": "manobra", "classe": 5})
		await _esperar_sufoco(jogo)
		if como == "saiu":
			await _esperar(0.6)
			verificar(barra != null and not barra.escondida, "No Sufoco o relógio volta")
			verificar(jogo.saida_do_sufoco == null, "A saída não abre na hora")
		jogo.tempo_sufoco = 59.9
		jogo._proximo_bau = 60.0
		jogo.baus_sufoco = 1
		await _esperar(0.4)
		verificar_igual(jogo.baus_sufoco, 2, "Aos 60 s cai o segundo baú")
		verificar(jogo.saida_do_sufoco != null, "A saída abriu")
		await _fechar_escolhas(jogo)
		jogo._contar_latinhas()
		Corrida.latinhas_coletadas += 40
		jogo._contar_latinhas()
		var ganhas := jogo.latinhas_sufoco
		match como:
			"saiu":
				await _esperar(1.0)
				await _fechar_escolhas(jogo)
				await _esperar(1.0)
				await _fechar_escolhas(jogo)
				var porta := jogo.saida_do_sufoco
				jogo.jogador.global_position = porta.global_position + porta.global_basis.z * 1.5 + Vector3(0, 0.2, 0)
				jogo.jogador.velocity = Vector3.ZERO
				await _apertar("interagir", 0.4)
				await _esperar(0.4)
				verificar(jogo.etapa == GerenciadorDeFases.Etapa.SUFOCO, "Um toque curto não sai")
				await _apertar("interagir", 1.3)
			"caiu":
				jogo.jogador.atributos.reducao_dano = 0.0
				jogo.jogador.receber_dano(99999.0, Vector3.INF, true)
			"amanheceu":
				jogo.tempo_sufoco = GerenciadorDeFases.DURACAO_SUFOCO - 0.05
				await _esperar(0.3)
		var limite := 0.0
		while not jogo.tela_fase_concluida.visible and limite < 14.0:
			await _fechar_escolhas(jogo)
			await _esperar(0.4)
			limite += 0.4
		var r: Dictionary = jogo._resultado
		verificar_igual(r.get("saiu"), como == "saiu", "Resultado de quem %s" % como)
		verificar_igual(r.get("amanheceu"), como == "amanheceu", "Amanheceu? (%s)" % como)
		if como == "caiu":
			verificar(int(r["latinhas_perdidas"]) >= int(ganhas * 0.5) - 1, "Cair custa metade das latinhas do Sufoco (%d de %d)" % [r["latinhas_perdidas"], ganhas])
			verificar_proximo(float(r["latinhas_perdidas"]), float(r["latinhas_sufoco"]), 1.0, "Perde a mesma quantia que leva")
		else:
			verificar_igual(int(r["latinhas_perdidas"]), 0, "Quem %s leva tudo" % como)
			verificar(int(r["latinhas_sufoco"]) >= ganhas, "Com as latinhas inteiras (%s)" % como)
		raiz.get_tree().paused = false
		Engine.time_scale = 1.0
		jogo.queue_free()
		Corrida.ativa = false
		await _esperar(0.3)


## Espera o skatista parar diante de uma porta e a câmera chegar.
func _na_porta(mapa: MapaMundi, id: String) -> void:
	var ilha: IlhaDoMapa = mapa.ilhas[id]
	mapa.skatista.colocar(ilha.no_mapa(ilha.chegada), PI)
	await _ate_que(func() -> bool: return mapa.entrada_perto == id and mapa.camera.na_porta(), 4.0)


func _acao(nome: String) -> void:
	var e := InputEventAction.new()
	e.action = nome
	e.pressed = true
	raiz.get_viewport().push_input(e)


## As três tábuas na porta: teclado, mouse e controle; Esc devolve tudo; a escolhida vale para a fase.
func _dificuldade_na_entrada() -> void:
	_teste_atual = "integracao_dificuldade"
	Salvamento.dados = Salvamento._dados_padrao()
	var foi := []
	Cenas.desvio = func(c: String) -> void: foi.append(c)
	# Na seleção de skatista não existe mais dificuldade.
	var loja := _abrir_loja()
	await _esperar(0.3)
	var menu := loja.find_children("*", "MenuPrincipal", true, false)[0] as MenuPrincipal
	menu._abrir_selecao()
	await _esperar(0.2)
	verificar(menu.find_child("Dificuldades", true, false) == null, "A seleção não escolhe dificuldade")
	_acao("ui_down")
	verificar_igual(Salvamento.dificuldade_selecionada(), "quebrada", "Para baixo não muda nada na seleção")
	loja.queue_free()
	await _esperar(0.2)
	var mapa := _abrir_mapa(FASES_DO_MAPA, SECRETAS_DO_MAPA, false)
	await _na_porta(mapa, "pizzaria")
	verificar_igual(mapa.interface.botao_entrar.text, "REJOGAR", "Fase vencida oferece REJOGAR")
	var antes_da_camera := mapa.camera.global_transform
	var antes_do_skatista := mapa.skatista.position
	_acao("entrar_na_fase")
	await _esperar(0.6)
	var e := mapa.escolha_de_dificuldade
	verificar(e != null and foi.is_empty(), "REJOGAR abre as tábuas em vez de entrar")
	verificar(not mapa.interface.visible and mapa.skatista.parado, "O HUD do mapa sai e o skatista espera")
	verificar(mapa.camera.emprestada() and mapa.camera._emprestimo > 0.99, "Em 0,6 s a câmera já chegou")
	verificar_igual(e.id_marcada(), "quebrada", "Vem marcada a última usada")
	for i in 3:
		var d: DadosDaDificuldade = BancoDeDados.dificuldades()[i]
		verificar_igual(EscolhaDeDificuldade.premio(d), "LATINHAS ×%s" % ["0,8", "1", "1,5"][i], "Quanto a %s paga" % d.nome)
		verificar(raiz.get_viewport().get_visible_rect().encloses(Rect2(e._botoes[i].global_position, e._botoes[i].size)), "%s inteira na tela" % d.nome)
	# Teclado, sem dar a volta.
	_acao("mover_direita")
	verificar_igual(e.id_marcada(), "deadline", "D passa para a direita")
	_acao("mover_direita")
	verificar_igual(e.id_marcada(), "deadline", "Não dá a volta")
	_acao("ui_left")
	# Controle: uma inclinada, uma tábua.
	for valor: float in [-0.7, -0.9, -1.0, -0.5, 0.0]:
		var manche := InputEventJoypadMotion.new()
		manche.axis = JOY_AXIS_LEFT_X
		manche.axis_value = valor
		raiz.get_viewport().push_input(manche)
	verificar_igual(e.id_marcada(), "role", "Uma inclinada do analógico passa uma tábua só")
	await _esperar(0.5)
	verificar(e._estado[0]["luz"] > 0.95 and e._estado[2]["luz"] < 0.7, "A marcada acende e as outras escurecem")
	verificar(e._estado[0]["z"] > 30.0, "A marcada vem para a frente")
	# Mouse parado não rouba a marca; andando, escolhe.
	var rato := InputEventMouseMotion.new()
	e._botoes[2].gui_input.emit(rato)
	verificar_igual(e.id_marcada(), "role", "Mouse parado não escolhe")
	rato.relative = Vector2(3, 0)
	e._botoes[2].gui_input.emit(rato)
	verificar_igual(e.id_marcada(), "deadline", "Mouse que anda escolhe")
	# Esc: câmera, HUD e skatista como estavam, e nada foi guardado.
	_acao("ui_cancel")
	await _esperar(1.3)
	verificar(mapa.escolha_de_dificuldade == null and not is_instance_valid(e), "Esc fecha a escolha")
	verificar(mapa._menu == null, "O mesmo Esc não abre o menu do mapa")
	verificar(mapa.interface.visible and not mapa.skatista.parado and foi.is_empty(), "O mapa volta")
	verificar(mapa.skatista.position.distance_to(antes_do_skatista) < 0.1, "O skatista ficou onde estava")
	verificar(mapa.camera.global_position.distance_to(antes_da_camera.origin) < 0.4, "A câmera voltou para onde estava")
	verificar_igual(Salvamento.dificuldade_selecionada(), "quebrada", "Desistir não guarda a escolha")
	# Entrar com o clique, numa pista bônus.
	await _na_porta(mapa, "show_de_manobras")
	_acao("entrar_na_fase")
	await _esperar(0.1)
	mapa.escolha_de_dificuldade._botoes[2].pressed.emit()
	verificar_igual(foi.size(), 1, "Clicar entra uma vez, mesmo com as tábuas ainda descendo")
	verificar_igual(Corrida.dificuldade_id, "deadline", "A corrida guarda a escolhida")
	verificar_igual(Salvamento.dificuldade_selecionada(), "deadline", "E ela vira a última usada")
	mapa.free()
	# Rejogar em outra dificuldade: dois Enter seguidos entram na última.
	Corrida.escolher_dificuldade("role")
	foi.clear()
	mapa = _abrir_mapa(FASES_DO_MAPA, SECRETAS_DO_MAPA, false)
	await _na_porta(mapa, "metro")
	_acao("entrar_na_fase")
	_acao("ui_accept")
	verificar(foi.size() == 1 and Corrida.dificuldade_id == "role", "Dois Enter seguidos entram na última usada")
	mapa.free()
	# A primeira vez no jogo.
	foi.clear()
	Salvamento.dados = Salvamento._dados_padrao()
	Cenas.iniciar_primeira_corrida()
	Cenas.perguntar_tutorial = false
	Cenas.cutscene_terminou()
	verificar(foi[-1] == Constantes.CENA_MAPA and Cenas.perguntar_dificuldade, "Depois da intro, o mapa pergunta a dificuldade")
	mapa = (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
	raiz.add_child(mapa)
	e = mapa.escolha_de_dificuldade
	verificar(e != null and e.id_marcada() == "quebrada" and not Cenas.perguntar_dificuldade, "Primeira vez: as tábuas já abertas na Quebrada, uma vez só")
	_acao("ui_cancel")
	await _esperar(0.4)
	verificar(mapa.escolha_de_dificuldade == e, "Na primeira vez não há para onde voltar")
	_acao("mover_esquerda")
	_acao("ui_accept")
	verificar_igual(Corrida.dificuldade_id, "role", "A primeira escolha vale")
	verificar(foi[-1] in [Constantes.CENA_JOGO, Constantes.CENA_CUTSCENE], "E entra na Pista Velha")
	mapa.free()
	Cenas.desvio = Callable()
	await _esperar(0.2)


## A escolhida manda nos números da fase, no recorde e no ranking.
func _dificuldade_por_fase() -> void:
	_teste_atual = "integracao_dificuldade_por_fase"
	Salvamento.dados = Salvamento._dados_padrao()
	var taxas := {}
	for id: String in ["role", "deadline"]:
		var jogo := _novo_jogo(0)
		Corrida.escolher_dificuldade(id)
		jogo.dificuldade.tempo = 120.0
		taxas[id] = [jogo.dificuldade.taxa_de_surgimento(), jogo.dificuldade.mult_vida(), jogo.dificuldade.mult_dano()]
		jogo.free()
		await _esperar(0.1)
	for i in 3:
		verificar(taxas["deadline"][i] > taxas["role"][i], "Deadline aperta mais que Rolê (conta %d)" % i)
	Corrida.nova_corrida("bode", "deadline")
	Corrida.entrar_no("pista_velha")
	Corrida._guardar_melhores({"id_fase": "pista_velha", "pontos_da_fase": 5000})
	verificar_igual(Salvamento.dificuldade_do_recorde("pista_velha"), "deadline", "O recorde guarda a dificuldade")
	Corrida.escolher_dificuldade("role")
	Corrida.entrar_no("pista_velha")
	Corrida._guardar_melhores({"id_fase": "pista_velha", "pontos_da_fase": 4000})
	verificar_igual(Salvamento.dificuldade_do_recorde("pista_velha"), "deadline", "Pontuação menor não troca o recorde")
	Corrida.escolher_dificuldade("quebrada")
	Corrida.entrar_no("pizzaria")
	Corrida.restaurar(JSON.parse_string(JSON.stringify(Corrida.serializar())))
	Corrida.pontuacao = 9000
	Corrida.encerrar("morte")
	verificar_igual(String(Salvamento.recordes()[0]["dificuldade"]), "role", "O ranking mostra a mais baixa usada na corrida")
	# O tapume mostra o objeto da dificuldade do recorde e as metas em número.
	var tapume := TapumeDaFase.criar("pista_velha")
	raiz.add_child(tapume)
	verificar_igual(String(tapume._corpo.get_node("DificuldadeDoRecorde").get_meta("dificuldade")), "deadline", "O tapume mostra a dificuldade do recorde")
	for i in 3:
		verificar_igual((tapume._corpo.get_node("Meta%d" % i) as Label3D).text, TapumeDaFase.meta_curta(BancoDeDados.fase(0).metas_de_pontos[i]), "Meta %d no tapume" % (i + 1))
	tapume.free()
	# Recordes antigos: Quebrada, uma vez só.
	var antigo := {"versao": 7, "recordes_por_fase": {"metro": 777.0}, "recordes": [{"pontos": 10}, {"pontos": 5, "dificuldade": "deadline"}]}
	Salvamento.migrar(antigo)
	verificar_igual(antigo["recordes_por_fase"]["metro"], {"pontos": 777, "dificuldade": "quebrada"}, "Recorde antigo vira Quebrada")
	verificar(antigo["recordes"][0]["dificuldade"] == "quebrada" and antigo["recordes"][1]["dificuldade"] == "deadline", "O ranking que já tinha dificuldade não muda")
	antigo["recordes_por_fase"]["metro"]["dificuldade"] = "deadline"
	Salvamento.migrar(antigo)
	verificar_igual(antigo["recordes_por_fase"]["metro"]["dificuldade"], "deadline", "A migração não roda de novo")
	verificar_igual(int(antigo["versao"]), Salvamento.VERSAO, "A versão do save sobe")


## Parado diante de cada porta: skatista, nome do lugar e tapume inteiros na tela e nada na frente deles.
func _portas_enquadradas() -> void:
	_teste_atual = "integracao_portas_enquadradas"
	var mapa := _abrir_mapa(FASES_DO_MAPA, SECRETAS_DO_MAPA, false)
	await _esperar(0.1)
	for id: String in mapa.ilhas:
		var ilha: IlhaDoMapa = mapa.ilhas[id]
		var tapume: TapumeDaFase = mapa.tapumes[id]
		await _na_porta(mapa, id)
		await _esperar(0.5)
		var alvos := {"tapume": [], "nome": []}
		for x: float in [-2.3, -1.2, 0.0, 1.2, 2.3]:
			for y: float in [0.35, 1.2, 2.2, 3.1]:
				alvos["tapume"].append(tapume.to_global(Vector3(x, y, 0.3)))
		if ilha.letreiro:
			var c := ilha.cantos_do_letreiro()
			for i in 13:
				for j in 3:
					var no_alto := c[0].lerp(c[1], i / 12.0)
					var embaixo := c[3].lerp(c[2], i / 12.0)
					alvos["nome"].append(ilha.no_mapa(no_alto.lerp(embaixo, 0.12 + j * 0.38) + Vector3(0, 0, 0.03)))
		var faces := PackedVector3Array()
		for no: MeshInstance3D in ilha.find_children("*", "MeshInstance3D", true, false):
			if no.mesh is ArrayMesh:
				for v in no.mesh.get_faces():
					faces.append(no.global_transform * v)
		verificar(faces.size() > 300, "%s: a ilha tem malha para conferir (%d)" % [id, faces.size()])
		var solido := TriangleMesh.new()
		solido.create_from_faces(faces)
		for medida: Vector2 in [Vector2(1280, 720), Vector2(1920, 1080), Vector2(1280, 960)]:
			var vista := CameraDoMapa.enquadramento(mapa.pontos_da_porta(id), medida.x / medida.y)
			var camera := Camera3D.new()
			var janela := SubViewport.new()
			janela.size = medida
			raiz.add_child(janela)
			janela.add_child(camera)
			camera.fov = CameraDoMapa.CAMPO
			camera.global_transform = vista
			var livre := Rect2(Vector2.ZERO, medida)
			for qual: String in alvos:
				var fora := 0
				var tampados := 0
				for p: Vector3 in alvos[qual]:
					if not livre.has_point(camera.unproject_position(p)):
						fora += 1
					var caminho := vista.origin - p
					if not solido.intersect_segment(p + caminho.normalized() * 0.12, vista.origin).is_empty():
						tampados += 1
				verificar_igual(fora, 0, "%s: %s fora da tela em %s" % [id, qual, medida])
				verificar_igual(tampados, 0, "%s: %s tampado em %s" % [id, qual, medida])
			var pes := camera.unproject_position(mapa.skatista.position)
			verificar(livre.has_point(pes) and pes.y < medida.y * 0.86, "%s: o skatista aparece acima do botão" % id)
			janela.free()
	# Quem gira a câmera na mão fica com ela.
	mapa.camera.girar(Vector2(0.6, 0))
	await _esperar(0.8)
	verificar(not mapa.camera.na_porta(), "Girar a câmera solta o enquadramento da porta")
	mapa.free()
	await _esperar(0.1)


# --- Glub Park --------------------------------------------------------------------------------------
func _jogo_no_parque() -> GerenciadorDeFases:
	return _novo_jogo(BancoDeDados.indice_da_fase("glub_park"))


## Onda verde (aviso, tranco, dano nos zumbis, surfe, banco a salvo) e caminho dos zumbis até o
## fundo das piscinas, o rio e o alto da torre.
func _parque_onda_e_navegacao() -> void:
	_teste_atual = "parque_onda"
	var jogo := _jogo_no_parque()
	await _esperar(1.5)
	jogo.ondas.ativo = false
	var j := jogo.jogador
	j.atributos.regeneracao = 0.0
	# Os abates da onda dariam nível, e a tela de escolha pausa o jogo no meio da medição.
	jogo.recompensas.process_mode = Node.PROCESS_MODE_DISABLED
	for destino: Array in [["piscina redonda", Vector3(-68, -2.8, -18)], ["piscina do rim", Vector3(-58, -2.2, 14)], ["piscina de raia", Vector3(-60, -1.8, -48)],
			["piscina em gota", Vector3(-64, -2.0, 44)], ["rio", Vector3(0, -1.1, 36.5)], ["piscina de ondas", Vector3(0, -1.6, -55)], ["torre", Vector3(61, 10.4, -47)], ["telhado", Vector3(61, 10.4, -38)]]:
		var alvo: Vector3 = destino[1]
		var caminho := jogo.inimigos.calcular_caminho(Vector3(0, 0, 10), alvo)
		var chegou := caminho[caminho.size() - 1] if caminho.size() > 0 else Vector3.INF
		verificar(chegou.distance_to(alvo) < 2.2, "Zumbi chega: %s (parou em %s)" % [destino[0], chegou])
	var onda := jogo.find_child("OndaVerde", true, false) as OndaVerde
	verificar(onda != null, "O parque tem a onda verde")
	if onda == null:
		jogo.queue_free()
		return
	verificar(OndaVerde.INTERVALO == Vector2(40, 55) and is_equal_approx(OndaVerde.AVISO, 3.5), "Onda a cada 40 a 55 s, com 3,5 s de aviso")
	# No chão: leva dano e é empurrado para o sul; o zumbi também.
	j.global_position = Vector3(6, 0.1, -30)
	j.velocity = Vector3.ZERO
	var vida := j.vida
	var z := jogo.inimigos.gerar(BancoDeDados.inimigo(&"tanque"), Vector3(-14, 0.1, -32), false, 1.0, 0.0)
	var vida_z := z.vida
	onda.agendar(3.4)
	await _esperar(0.3)
	verificar(onda.em_aviso() and not onda.passando, "Primeiro o aviso, depois a onda")
	verificar_igual(j.vida, vida, "O aviso não machuca")
	var espera := 0.0
	while j.vida >= vida and espera < 9.0:
		await _esperar(0.1)
		espera += 0.1
	verificar(j.vida < vida and vida - j.vida < 15.0, "A onda causa dano leve (%.1f)" % (vida - j.vida))
	await _esperar(0.4)
	verificar(j.global_position.z > -29.0, "A onda empurra o skatista (z = %.1f)" % j.global_position.z)
	await _esperar(0.6)
	verificar(not z.esta_vivo() or z.vida < vida_z, "A onda fere o zumbi")
	while onda.passando:
		await _esperar(0.2)
	verificar(onda._espera >= 39.0, "Depois dela, uma folga de 40 a 55 s")
	# Num lugar alto: não acontece nada.
	await _esperar(1.0)
	jogo.inimigos.limpar_todos(false)
	j.global_position = Vector3(0, 1.5, -13)
	j.velocity = Vector3.ZERO
	vida = j.vida
	onda.agendar(0.1)
	await _esperar(1.0)
	while onda.passando:
		await _esperar(0.2)
	verificar_igual(j.vida, vida, "Em cima do palco a onda não pega")
	# No ar na hora certa: surfa.
	await _fechar_escolhas(jogo)
	j.global_position = Vector3(4, 0.1, -28)
	j.velocity = Vector3.ZERO
	vida = j.vida
	var pontos := Corrida.pontuacao
	onda.agendar(0.05)
	espera = 0.0
	while espera < 6.0 and not (onda.passando and onda.position.z + onda.z > j.global_position.z - 3.6):
		await raiz.get_tree().physics_frame
		espera += 1.0 / 60.0
	await _apertar("pular", 0.08)
	espera = 0.0
	while not onda.surfando and espera < 1.2:
		await raiz.get_tree().physics_frame
		espera += 1.0 / 60.0
	verificar(onda.surfando, "Ollie na hora certa surfa a onda")
	await _esperar(0.6)
	verificar(j.vida >= vida, "Quem surfa não se machuca")
	verificar(FuncoesAuxiliares.achatar(j.velocity).length() > 11.0, "Surfar dá velocidade")
	while onda.passando:
		await _esperar(0.2)
	await _esperar(1.5)
	verificar(Corrida.pontuacao > pontos, "Surfar rende pontos")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


## Desce a Goela de verdade no grind (o equilíbrio fica travado no meio) e confere que o feito entra no
## resultado; depois confere que ele abre a saída secreta.
func _parque_goela() -> void:
	_teste_atual = "parque_goela"
	var jogo := _jogo_no_parque()
	await _esperar(1.5)
	jogo.ondas.ativo = false
	jogo.inimigos.limpar_todos(false)
	for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_PERIGOS):
		no.queue_free()
	var goela := jogo.find_child("GoelaDoGlubao", true, false) as GoelaDoGlubao
	var borda := goela.trilhos[0]
	verificar(borda.comprimento() > 100.0, "É a linha de grind mais longa (%.0f m)" % borda.comprimento())
	for t in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		verificar(t == borda or (t as Trilho).comprimento() < borda.comprimento(), "Nenhum trilho passa da Goela")
	var j := jogo.jogador
	j.global_position = borda.ponto_em(0.01) + Vector3(0, 0.1, 0)
	j.velocity = borda.direcao_em(0.01) * 9.0
	j.rumo = FuncoesAuxiliares.rumo_da_direcao(borda.direcao_em(0.01))
	j.skate._decolar()
	await raiz.get_tree().physics_frame
	verificar(j.skate.iniciar_grind(BancoDeDados.manobra(&"fifty_fifty"), borda), "Encaixa na borda da Goela")
	var espera := 0.0
	var pior := 0.0
	while not goela.completa and espera < 30.0:
		j.corrimao.equilibrio._proxima = 99.0
		j.corrimao._proximo_zumbi = 99.0
		jogo.inimigos.limpar_todos(false)
		if jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
		await raiz.get_tree().physics_frame
		espera += 1.0 / 60.0
		if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
			pior = maxf(pior, borda.ponto_em(j.skate._parametro_grind).distance_to(j.global_position))
	verificar(goela.completa, "Descer inteira no grind completa a Goela (parou em %.2f)" % j.skate._parametro_grind)
	verificar(pior < 1.2, "O skatista acompanha a curva (afastou %.2f m)" % pior)
	verificar(jogo.feitos.has("goela_completa"), "O feito fica guardado na fase")
	jogo._concluir(300.0, "amanheceu")
	verificar(jogo._resultado.get("goela_completa", false), "O feito entra no resultado da fase")
	verificar(bool(jogo._resultado["secreta"]), "Goela inteira abre a saída secreta")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


## Minichefe, chefe e fim da fase no parque.
func _parque_partida() -> void:
	_teste_atual = "parque_partida"
	var jogo := _jogo_no_parque()
	await _esperar(1.5)
	verificar_igual(String(jogo.fase.id), "glub_park", "Fase certa")
	var espera := 0.0
	while jogo.inimigos.quantidade_viva() == 0 and espera < 10.0:
		await _esperar(0.5)
		espera += 0.5
	verificar(jogo.inimigos.quantidade_viva() > 0, "Banhistas aparecem sozinhos")
	jogo.jogador.atributos.reducao_dano = 1.0
	jogo.tempo = jogo.fase.duracao * jogo.fase.fracao_minichefe + 0.1
	await _esperar(0.3)
	verificar_igual(jogo.chefes.minichefes_gerados, 1, "O Salva-Vidas chega de noite")
	jogo.tempo = jogo.fase.duracao + 0.1
	await _esperar(0.3)
	var chefe := await _chefe_vulneravel()
	verificar(chefe != null and chefe.dados.id == &"glubao", "O chefe é o Glubão")
	if chefe:
		chefe.vida = 1.0  # só o golpe final: o chefe tem casca grossa
		chefe.vestir_forma(9)  # a última: um golpe não pula forma
		chefe.receber_dano(chefe.vida_maxima * 3.0, {"tipo": "manobra", "classe": 5})
		await _esperar_sufoco(jogo)
		verificar_igual(jogo.etapa, GerenciadorDeFases.Etapa.SUFOCO, "Glubão estourado abre o sufoco")
		# Ele estufa por 1,3 s antes de estourar, e o Sufoco pode abrir um pouco antes disso.
		var ate_a_casca := 0.0
		while jogo.find_children("*", "CascaDoGlubao", true, false).is_empty() and ate_a_casca < 4.0:
			if jogo.tela_melhorias.visible:
				jogo.tela_melhorias._escolher(0)
			await _esperar(0.2)
			ate_a_casca += 0.2
		print("  casca apareceu %.1f s depois do Sufoco" % ate_a_casca)
		verificar(jogo.find_children("*", "CascaDoGlubao", true, false).size() == 1, "Fica a casca com o cano da Usina")
		jogo.tempo_sufoco = GerenciadorDeFases.DURACAO_SUFOCO - 0.2
		espera = 0.0
		while not jogo.tela_fase_concluida.visible and espera < 14.0:
			if jogo.tela_melhorias.visible:
				jogo.tela_melhorias._escolher(0)
			await _esperar(0.5)
			espera += 0.5
		verificar(jogo.tela_fase_concluida.visible, "A fase conclui no amanhecer")
		verificar(Salvamento.fase_vencida("glub_park"), "O parque entra nas fases vencidas")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


## O Glubão nas duas fases: infla, fura aos 50%, voa, murcha e leva dano em dobro por 4 s.
func _parque_glubao() -> void:
	_teste_atual = "parque_glubao"
	var jogo := _jogo_no_parque()
	await _esperar(1.5)
	jogo.ondas.ativo = false
	jogo.jogador.atributos.reducao_dano = 1.0
	jogo.tempo = jogo.fase.duracao + 0.1
	await _esperar(0.3)
	var chefe := await _chefe_vulneravel()
	verificar(chefe != null and chefe.rig is RigDoGlubao, "O Glubão tem rig próprio")
	if chefe == null:
		jogo.queue_free()
		return
	verificar_igual(chefe.forma, 0, "Começa na primeira forma")
	var vida := chefe.vida
	chefe.receber_dano(100.0, {"tipo": "manobra", "classe": 1})
	var normal := vida - chefe.vida
	chefe.vida = chefe.vida_maxima * 0.66 + 1.0
	chefe.receber_dano(chefe.vida_maxima * 0.01, {"tipo": "manobra", "classe": 1})
	await _esperar(0.2)
	verificar_igual(chefe.forma, 1, "Aos 66% entra na segunda forma")
	var espera := 0.0
	while chefe.mult_dano_recebido < 2.0 and espera < 25.0:
		if jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
		await _esperar(0.1)
		espera += 0.1
	verificar_igual(chefe._ultimo_ataque, "furo", "A segunda forma abre com o furo")
	verificar_igual(chefe.mult_dano_recebido, 2.0, "Murcho leva dano em dobro")
	verificar(not chefe.invulneravel, "Murcho está vulnerável")
	vida = chefe.vida
	chefe.receber_dano(100.0, {"tipo": "manobra", "classe": 1})
	verificar_proximo((vida - chefe.vida) / maxf(normal, 0.01), 2.0, 0.05, "O mesmo golpe tira o dobro")
	await _esperar(1.0)
	var corpo := (chefe.rig as RigDoGlubao).junta("tronco")
	verificar(corpo.scale.y < 0.5, "O corpo murcha (altura %.2f)" % corpo.scale.y)
	await _esperar(4.5)
	verificar_igual(chefe.mult_dano_recebido, 1.0, "Depois de encher de novo o dano volta ao normal")
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


func _bonus_toboga() -> void:
	_teste_atual = "integracao_bonus_toboga"
	Corrida.nova_corrida("bode")
	Corrida.entrar_no("toboga_sem_fim")
	var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	await _esperar(1.0)
	verificar(jogo.bonus != null and jogo.jogador.is_on_floor(), "O Tobogã Sem Fim abre no modo bônus")
	verificar_igual(jogo.bonus.meta, 50, "Meta de 50 latinhas")
	verificar(jogo.bonus.restante > 70.0 and jogo.bonus.restante <= 75.0, "75 segundos")
	verificar(jogo.bonus.total_de_latinhas > 80, "Latinhas de sobra nas calhas (%d)" % jogo.bonus.total_de_latinhas)
	var curvos := raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS).filter(func(t: Node) -> bool: return t is TrilhoCurvo)
	verificar(curvos.size() >= 3, "Duas espirais e a volta inteira")
	jogo.queue_free()
	await _esperar(0.3)


# --- Cartas e mochila --------------------------------------------------------------------------------
func _evento_de(quem: String, valor: int) -> InputEvent:
	if quem == "tecla":
		var tecla := InputEventKey.new()
		tecla.physical_keycode = valor as Key
		tecla.keycode = valor as Key
		tecla.pressed = true
		return tecla
	var botao := InputEventJoypadButton.new()
	botao.button_index = valor as JoyButton
	botao.pressed = true
	return botao


## Com a animação de verdade: entrada curta, trava contra escolha acidental, HUD e proteção.
func _cartas_de_verdade() -> void:
	_teste_atual = "integracao_cartas"
	TelaDeMelhorias.instantanea = false
	var jogo := _novo_jogo(0)
	await _esperar(0.6)
	jogo.ondas.ativo = false
	var hud := jogo.find_child("HUD", true, false) as Control
	var tela := jogo.tela_melhorias
	var ids := ["lixa_afiada", "fusao_inferno_de_rojao", "giro_mortal", "poder_boombox"]
	var opcoes := []
	for id in ids:
		opcoes.append(BancoDeDados.melhoria(StringName(id)))
	for vez in 2:
		Corrida.melhorias.clear()
		jogo.melhorias.aberta = true
		tela.abrir(opcoes, "nivel")
		verificar(not hud.visible, "O HUD some com as cartas na mesa")
		var inicio := Time.get_ticks_msec()
		if vez == 0:
			while tela._entrando:
				tela._escolher(0)
				await raiz.get_tree().process_frame
			var levou := (Time.get_ticks_msec() - inicio) / 1000.0
			verificar(levou < 1.1, "As quatro cartas entram em menos de 1 s (%.2f)" % levou)
		else:
			await _esperar(0.1)
			raiz.get_viewport().push_input(_evento_de("tecla", KEY_1))
			await raiz.get_tree().process_frame
			verificar(not tela._entrando and tela.cartas().all(TelaDeMelhorias._ja_pousou), "Qualquer tecla completa a entrada")
			verificar(tela.visible and Corrida.melhorias.is_empty(), "A tecla que completa a entrada não escolhe")
		tela._escolher(0)
		verificar(tela.visible and Corrida.melhorias.is_empty(), "Escolha acidental bloqueada logo depois da entrada")
		await _esperar(TelaDeMelhorias.ESPERA_PARA_ESCOLHER + 0.08)
		verificar(tela._pode_escolher, "Depois de 0,2 s vale escolher")
		inicio = Time.get_ticks_msec()
		raiz.get_viewport().push_input(_evento_de("tecla", KEY_2))
		verificar(raiz.get_tree().paused, "O jogo espera a carta ser amassada")
		while tela.visible and Time.get_ticks_msec() - inicio < 2000:
			await raiz.get_tree().process_frame
		var saida := (Time.get_ticks_msec() - inicio) / 1000.0
		verificar(saida <= 0.7, "A escolha volta ao jogo em até 0,6 s (%.2f)" % saida)
		verificar_igual(Corrida.nivel_da_melhoria(ids[1]), 1, "A tecla 2 pega a segunda carta")
		verificar(hud.visible and not raiz.get_tree().paused, "O HUD e o jogo voltam")
		verificar(jogo.jogador.esquivando(), "Meio segundo de proteção na volta")
	TelaDeMelhorias.instantanea = true
	jogo.queue_free()
	await _esperar(0.2)


## 260 gemas no chão, 5.000 de XP a mais e o ímã: no máximo duas telas seguidas, nível final certo e nenhum XP perdido.
func _chuva_de_cartas() -> void:
	_teste_atual = "integracao_chuva_de_cartas"
	var jogo := _novo_jogo(0)
	await _esperar(0.6)
	jogo.ondas.ativo = false
	jogo.inimigos.limpar_todos(true)
	jogo.recompensas.limpar()
	var j := jogo.jogador
	j.atributos.mult_xp = 1.0
	Corrida.melhorias = {"lixa_afiada": 1, "joelheiras": 1}
	var telas := [0]
	var sozinhas := [0]
	jogo.melhorias.escolha_solicitada.connect(func(_o: Array, _q: String) -> void: telas[0] += 1)
	Eventos.melhoria_automatica.connect(func(m: DadosDaMelhoria, _n: int) -> void:
		sozinhas[0] += 1
		verificar(not m.eh_evolucao(), "Nunca vira fusão sozinha"))
	for i in SistemaDeRecompensas.MAXIMO_GEMAS:
		var a := TAU * i / 40.0
		jogo.recompensas.soltar("xp", j.global_position + Vector3(cos(a), 0, sin(a)) * (6.0 + i * 0.14), 1.0)
	var longe := j.global_position + Vector3(30, 0, 0)
	jogo.recompensas.soltar("xp", longe, 5000.0)
	var total := 0.0
	var maior := 0.0
	for item in jogo.recompensas.ativos:
		total += item["valor"]
		maior = maxf(maior, item["valor"])
	verificar_igual(jogo.recompensas.ativos.size(), SistemaDeRecompensas.MAXIMO_GEMAS, "Não passa do limite de gemas")
	verificar(absf(total - 5260.0) < 0.5, "Nenhum XP some no chão (%.1f)" % total)
	verificar(maior <= SistemaDeRecompensas.XP_POR_GEMA + 0.01, "Nenhuma gema gigante (%.1f)" % maior)
	jogo.recompensas.ligar_ima()
	var meio := 0
	for k in 60:
		await _esperar(0.2)
		if k == 6:
			meio = jogo.recompensas.ativos.size()
		if jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
		if jogo.recompensas.ativos.is_empty() and not jogo.melhorias.aberta and jogo.melhorias.pendentes.is_empty():
			break
	verificar(meio > 60, "O ímã puxa em ondas, não tudo de uma vez (%d no meio)" % meio)
	verificar(jogo.recompensas.ativos.is_empty(), "O ímã trouxe tudo o que estava a menos de 45 m")
	verificar(telas[0] >= 1 and telas[0] <= 2, "No máximo duas telas seguidas (%d)" % telas[0])
	# Uma carta de XP pega no caminho aumenta o que vem depois: a conta fica entre os dois limites.
	var entrou := jogo.xp.xp
	for n in range(1, jogo.xp.nivel):
		entrou += SistemaDeNiveis.xp_necessaria(n)
	verificar(entrou > 5259.0 and entrou < 5261.0 * j.atributos.mult_xp, "Nível final certo (%d, %.0f de XP)" % [jogo.xp.nivel, entrou])
	verificar(sozinhas[0] > 0, "O resto subiu sozinho (%d)" % sozinhas[0])
	# Baú abre sempre; nível com tudo no máximo não abre.
	telas[0] = 0
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		Corrida.melhorias[String(m.id)] = m.nivel_maximo
	var latinhas := Corrida.latinhas_coletadas
	j.vida = j.atributos.vida_maxima
	jogo.melhorias._fim_da_tela_de_nivel = -INF
	jogo.melhorias.solicitar_niveis(2)
	await _esperar(0.2)
	verificar_igual(telas[0], 0, "Tudo no máximo: nível não abre tela")
	verificar_igual(Corrida.latinhas_coletadas, latinhas + 80, "As latinhas entram direto")
	jogo.melhorias.solicitar_escolha("bau")
	await _esperar(0.2)
	verificar_igual(telas[0], 1, "O baú sempre abre")
	await _fechar_escolhas(jogo)
	# Explosão de nível: uma a cada 3 s, e os níveis contam do mesmo jeito.
	var antes := jogo.xp.nivel
	jogo.xp._recarga_da_explosao = 0.0
	jogo.xp.adicionar(jogo.xp.necessaria())
	verificar(jogo.xp._recarga_da_explosao > 2.9, "Explodiu")
	jogo.xp._recarga_da_explosao = 2.0
	jogo.xp.adicionar(jogo.xp.necessaria())
	verificar(jogo.xp._recarga_da_explosao <= 2.0 and jogo.xp.nivel >= antes + 2, "A segunda não explode, mas conta")
	jogo.free()
	raiz.get_tree().paused = false


## Nas onze pistas, todo ponto dentro do limite tem chão embaixo: no Show de Manobras faltava um anel inteiro (6.2).
func _chao_sem_furo() -> void:
	_teste_atual = "integracao_chao_sem_furo"
	for id: String in ["corrimao_sem_fim", "show_de_manobras", "trilho_energizado", "toboga_sem_fim", "revanche_do_rei", "pista_velha", "pizzaria", "metro", "glub_park", "usina", "marco_zero"]:
		Corrida.nova_corrida("bode")
		Corrida.entrar_no(id)
		Corrida.ciclo = 1
		var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
		raiz.add_child(jogo)
		await _esperar(0.4)
		verificar(not (jogo.find_child("NomeDaFase", true, false) as NomeDaFase).nome.to_upper().contains("CICLO"), "%s: no ciclo 2 a parede mostra só o nome do lugar" % id)
		var espaco := jogo.jogador.get_world_3d().direct_space_state
		var limite := jogo.pista.limites.grow(-0.7)
		var furos := 0
		var z := limite.position.y
		while z < limite.end.y:
			var x := limite.position.x
			while x < limite.end.x:
				# O raio pode passar bem na emenda de dois triângulos: só é furo se o vizinho também for vazio.
				var vazio := true
				for d: Vector2 in [Vector2.ZERO, Vector2(0.13, 0.07)]:
					var de := Vector3(x + d.x, 12.0, z + d.y)
					if vazio and not espaco.intersect_ray(PhysicsRayQueryParameters3D.create(de, de - Vector3(0, 42, 0), Constantes.CAMADA_MUNDO)).is_empty():
						vazio = false
				furos += int(vazio)
				x += 1.53
			z += 1.47
		verificar_igual(furos, 0, "%s: pontos sem chão" % id)
		jogo.free()
		raiz.get_tree().paused = false


## Na apresentação e na troca de forma a lente procura um lado de onde o chefe aparece: nem parede nem copa na frente.
func _camera_do_chefe() -> void:
	_teste_atual = "integracao_camera_do_chefe"
	for indice in 6:
		var jogo := _novo_jogo(indice)
		await _esperar(0.4)
		jogo.ondas.ativo = false
		jogo.chefes.invocar_chefe_final()
		await _esperar(0.2)
		var chefe: Chefe = jogo.chefes.chefes_vivos[0]
		var e := maxf(chefe.dados.escala, 1.0)
		var centro := chefe.global_position + Vector3(0, 1.35 * e, 0)
		for k in 8:
			var dir := Vector3.BACK.rotated(Vector3.UP, TAU * k / 8.0)
			var olho := CameraDeChefe.olho(chefe, centro, dir, 2.8 * e + 1.5, 0.7 * e)
			verificar(CameraDeChefe.ate_onde(chefe, centro, olho) >= 1.0, "%s: chefe tampado olhando do lado %d" % [jogo.fase.nome, k])
		# Uma árvore bem no lado preferido: a lente vai para outro.
		var na_frente := chefe.global_position + Vector3.BACK * (1.4 * e + 1.0)
		jogo.pista.copas.append(Vector3(na_frente.x, na_frente.z, 1.0))
		var desviou := CameraDeChefe.olho(chefe, centro, Vector3.BACK, 2.8 * e + 1.5, 0.7 * e)
		verificar(FuncoesAuxiliares.achatar(desviou - chefe.global_position).normalized().dot(Vector3.BACK) < 0.95, "%s: a copa tampa e a lente não desvia" % jogo.fase.nome)
		jogo.free()
		raiz.get_tree().paused = false


func _vencer_e_ir(jogo: GerenciadorDeFases) -> void:
	jogo._registrar_vitoria()
	jogo.encerrada = true
	jogo.seguir_para_proxima_fase()
	await _esperar(0.1)


## Depois do resultado, três coisas vão, até o nível 3; fusão conta como uma e vai inteira; nível volta a 1.
func _o_que_vai_na_mochila() -> void:
	_teste_atual = "integracao_o_que_vai_na_mochila"
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["tutorial_concluido"] = true
	var foi := [""]
	Cenas.desvio = func(caminho: String) -> void: foi[0] = caminho
	var jogo := _novo_jogo(0)
	await _esperar(0.6)
	jogo.ondas.ativo = false
	Corrida.melhorias = {"lixa_afiada": 5, "poder_boombox": 5, "joelheiras": 2, "poder_corrimao_eletrico": 5, "fusao_show_de_alta_tensao": 1, "roda_reserva": 1}
	Corrida.nivel = 17
	Corrida.xp = 9.0
	Corrida.automaticas = {"lixa_afiada": 2, "joelheiras": 1}
	Corrida.somar_bonus("vida_maxima", 15.0)
	await _vencer_e_ir(jogo)
	var m := jogo.mochila
	verificar(m.visible and m.escolhendo and Corrida.escolha_pendente, "A escolha abre depois do resultado")
	verificar_igual(m.itens, ["lixa_afiada", "joelheiras", "fusao_show_de_alta_tensao", "roda_reserva"] as Array[String], "As metades da fusão não ocupam lugar")
	verificar(m._bora.disabled and foi[0] == "", "Sem três, não sai")
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_ESCAPE))
	verificar(m.visible, "Esc não foge da escolha")
	# Guardado: fechar o jogo agora reabre na escolha.
	var salva: Dictionary = JSON.parse_string(JSON.stringify(Salvamento.corrida_salva()))
	verificar(bool(salva.get("escolha_pendente", false)), "A escolha pendente está no salvamento")
	for i in m.itens.size():
		m.escolher(i)
		_conferir_textos_da_ficha(m, m.itens[i])
	m.escolher(0)
	verificar(m.textos.any(func(par: Array) -> bool: return (par[0] as Label).text == "NÍVEL 5 → 3"), "Mostra o nível que chega")
	# Teclado: Enter marca, a seta anda.
	m.botoes[0].grab_focus()
	for apertada: bool in [true, false]:
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.physical_keycode = KEY_ENTER
		enter.pressed = apertada
		raiz.get_viewport().push_input(enter)
	verificar_igual(m.levando, ["lixa_afiada"] as Array[String], "Enter marca")
	m.alternar(2)
	m.alternar(3)
	m.alternar(1)
	verificar_igual(m.levando.size(), 3, "A quarta não entra")
	m.alternar(3)
	verificar(m._bora.disabled, "Desmarcar abre a vaga")
	m.alternar(1)
	verificar(not m._bora.disabled, "Com três, BORA")
	# XP que ainda voa na hora do BORA não pode devolver o nível velho enquanto a tela escurece.
	jogo.recompensas.soltar("xp", jogo.jogador.global_position + Vector3(1.0, 0.5, 0), 400.0)
	jogo.recompensas.atrair_tudo()
	m.confirmar()
	await _ate_que(func() -> bool: return foi[0] != "", 3.0)
	await _esperar(1.2)
	verificar(not m.visible and foi[0] == Constantes.CENA_MAPA or foi[0] != "", "Seguiu para o mapa")
	verificar_igual(Corrida.melhorias, {"poder_boombox": 5, "poder_corrimao_eletrico": 5, "lixa_afiada": 3, "fusao_show_de_alta_tensao": 1, "joelheiras": 2}, "Níveis limitados e fusão inteira")
	verificar(Corrida.nivel == 1 and Corrida.xp == 0.0 and Corrida.vida < 0.0 and Corrida.bonus_da_corrida.is_empty(), "Nível 1, XP zero, vida cheia e bônus do Sucateiro para trás")
	verificar(not Corrida.escolha_pendente and not bool(Salvamento.corrida_salva()["escolha_pendente"]), "Escolha feita e gravada")
	jogo.free()
	raiz.get_tree().paused = false
	# Três ou menos: só mostra.
	foi[0] = ""
	jogo = _novo_jogo(1)
	await _esperar(0.6)
	jogo.ondas.ativo = false
	Corrida.melhorias = {"lixa_afiada": 4, "joelheiras": 1}
	await _vencer_e_ir(jogo)
	verificar(jogo.mochila.visible and not jogo.mochila._bora.disabled and jogo.mochila._bora.has_focus(), "Coube tudo: é só seguir")
	jogo.mochila.confirmar()
	await _ate_que(func() -> bool: return foi[0] != "", 3.0)
	verificar_igual(Corrida.melhorias, {"lixa_afiada": 3, "joelheiras": 1}, "Foi tudo, até o nível 3")
	jogo.free()
	raiz.get_tree().paused = false
	# Sem nada: nem abre.
	foi[0] = ""
	jogo = _novo_jogo(1)
	await _esperar(0.6)
	Corrida.nivel = 4
	await _vencer_e_ir(jogo)
	verificar(not jogo.mochila.visible and foi[0] != "" and Corrida.nivel == 1, "Sem melhoria, segue direto")
	jogo.free()
	raiz.get_tree().paused = false
	# Pista bônus: nível e melhorias não mudam; o prêmio soma.
	Corrida.nova_corrida("bode")
	Corrida.melhorias = {"lixa_afiada": 3}
	Corrida.entrar_no("corrimao_sem_fim")
	jogo = (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	await _esperar(0.6)
	jogo.xp.adicionar(9999.0)
	verificar_igual(Corrida.nivel, 1, "Na pista bônus ninguém sobe de nível")
	verificar(jogo.recompensas.soltar("xp", Vector3.ZERO, 5.0).is_empty(), "Nem cai gema")
	jogo.bonus.encerrar(true)
	await _ate_que(func() -> bool: return jogo.tela_melhorias.visible, 4.0)
	verificar(jogo.tela_melhorias.visible and not Corrida.escolha_pendente, "O prêmio é uma melhoria a mais, sem escolha na saída")
	jogo.free()
	raiz.get_tree().paused = false
	Cenas.desvio = Callable()
	Salvamento.dados = Salvamento._dados_padrao()


## A escolha que ficou pendente (ou a corrida de antes da 6.3) abre no mapa, uma vez.
func _mochila_no_mapa() -> void:
	_teste_atual = "integracao_mochila_no_mapa"
	Salvamento.dados = Salvamento._dados_padrao()
	Corrida.nova_corrida("bode")
	Corrida.melhorias = {"lixa_afiada": 5, "joelheiras": 2, "roda_reserva": 1, "poder_boombox": 4}
	Corrida.nivel = 21
	Corrida.nos_concluidos = [MapaDaCorrida.no_da_fase(0)]
	var antiga := Corrida.serializar()
	for chave: String in ["escolha_pendente", "escolha_de_corrida_antiga", "automaticas"]:
		antiga.erase(chave)
	verificar(Corrida.restaurar(JSON.parse_string(JSON.stringify(antiga))) and Corrida.escolha_pendente and Corrida.escolha_de_corrida_antiga, "Corrida antiga pede a escolha")
	var nova := Corrida.serializar()
	Corrida.restaurar(JSON.parse_string(JSON.stringify(nova)))
	verificar(Corrida.escolha_pendente and Corrida.escolha_de_corrida_antiga, "Continua pedindo até escolher")
	var mapa := (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
	raiz.add_child(mapa)
	await _ate_que(func() -> bool: return mapa.mochila.visible, 8.0)
	verificar(mapa.mochila.visible and raiz.get_tree().paused, "Abre no mapa")
	verificar("Regra nova" in (mapa.mochila.find_child("Regra", true, false) as Label).text, "Uma linha explica")
	mapa.entrar()
	verificar(mapa.escolha_de_dificuldade == null, "Não entra em fase sem escolher")
	for id: String in ["lixa_afiada", "joelheiras", "roda_reserva"]:
		mapa.mochila.alternar(mapa.mochila.itens.find(id))
	mapa.mochila.confirmar()
	await _ate_que(func() -> bool: return not mapa.mochila.visible, 3.0)
	await _esperar(0.3)
	verificar(not mapa.mochila.visible and not raiz.get_tree().paused and Corrida.nivel == 1, "Escolheu, o mapa solta")
	verificar_igual(Corrida.melhorias, {"lixa_afiada": 3, "joelheiras": 2, "roda_reserva": 1}, "As três, até o nível 3")
	Corrida.restaurar(JSON.parse_string(JSON.stringify(Corrida.serializar())))
	verificar(not Corrida.escolha_pendente, "Não pergunta de novo")
	mapa.free()
	raiz.get_tree().paused = false
	Salvamento.dados = Salvamento._dados_padrao()


## Manobra nova: aviso grande na hora, sem pausar; no respiro o jogo para e a filmadora mostra; Esc pula todas.
func _manobra_nova_no_respiro() -> void:
	_teste_atual = "integracao_manobra_nova_no_respiro"
	Salvamento.dados = Salvamento._dados_padrao()
	var jogo := _novo_jogo(0)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	jogo.inimigos.limpar_todos(true)
	var hud := jogo.find_child("HUD", true, false) as HUD
	var tela := jogo.get_node("FitasNovas") as FitasNovas
	for alvo: String in ["manobra:kickflip", "golpe:pisao", "manobra:heelflip"]:
		Salvamento.ganhar_fita(alvo)
	await _ate_que(func() -> bool: return hud.find_child("ManobraNova", true, false) != null, 2.0)
	var aviso := hud.find_child("ManobraNova", true, false) as Control
	verificar(aviso != null and not raiz.get_tree().paused, "MANOBRA NOVA aparece sem pausar")
	if aviso:
		await _esperar(0.4)
		var r := aviso.get_global_rect()
		verificar(r.end.y < raiz.get_viewport().get_visible_rect().size.y * 0.36, "O aviso fica no alto, longe do skatista (%s)" % r)
		verificar(aviso.find_children("*", "TeclaDeSucata", true, false).size() > 0, "Com as teclas")
	await _esperar(1.2)
	verificar_igual(tela.mostrando, "", "Fora do respiro nada cobre a tela")
	jogo._ao_iniciar_respiro(5.0)
	for k in 20:
		jogo.jogador.combos.contagem = 3
		await _esperar(0.05)
	verificar_igual(tela.mostrando, "", "Nem no meio de um combo")
	jogo.jogador.combos.contagem = 0
	await _ate_que(func() -> bool: return tela.filmadora != null and tela._botao != null, 6.0)
	verificar(tela.mostrando == "manobra:kickflip" and raiz.get_tree().paused, "No respiro, o jogo para e a filmadora mostra")
	verificar(tela.find_child("PularTodas", true, false) != null, "Com mais de uma, dá para pular todas")
	tela._rodando = 0.2
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_K))
	verificar(tela._botao != null, "Meio segundo de proteção")
	await _esperar(0.6)
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_K))
	verificar(tela._botao == null, "Qualquer botão passa")
	await _ate_que(func() -> bool: return tela.mostrando == "golpe:pisao" and tela._botao != null, 6.0)
	verificar_igual(tela.mostrando, "golpe:pisao", "Golpe a pé também passa")
	await _esperar(0.7)
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_ESCAPE))
	verificar(tela.mostrando == "" and Salvamento.proxima_fita_a_mostrar() == "" and not raiz.get_tree().paused, "Esc pula todas e o jogo volta")
	# Sem respiro pela frente: a tela de morte mostra.
	jogo._ao_terminar_respiro()
	Salvamento.ganhar_fita("manobra:pop_shove_it")
	jogo.jogador.atributos.segunda_chance = 0
	jogo.jogador.atributos.habilidades.clear()
	jogo.jogador.receber_dano(99999.0, Vector3.INF, true)
	await _ate_que(func() -> bool: return tela.mostrando != "", 14.0)
	verificar(jogo.tela_game_over.visible and tela.mostrando == "manobra:pop_shove_it", "Na morte, a fita passa depois do fim")
	jogo.free()
	raiz.get_tree().paused = false
	Engine.time_scale = 1.0
	Salvamento.dados = Salvamento._dados_padrao()


## Mesma fase, mesmo tempo, mesma dificuldade: a lotação e o surgimento não dependem de nenhuma opção de vídeo.
func _video_nao_muda_a_luta() -> void:
	_teste_atual = "integracao_video_nao_muda_a_luta"
	var antes := Configuracoes.predefinicao
	var diarios: Array = []
	for p in 4:
		Configuracoes.usar_predefinicao(p)
		Configuracoes.estilo = p % 3
		Configuracoes.aplicar_video()
		seed(63)
		var jogo := _novo_jogo(2)
		await _esperar(0.5)
		jogo.process_mode = Node.PROCESS_MODE_DISABLED
		jogo.inimigos.limpar_todos(true)
		seed(63)
		var ondas := jogo.ondas
		ondas._rng.seed = 63
		ondas.tempo = 0.0
		var diario: Array = [jogo.inimigos.limite]
		for passo in 300:
			jogo.dificuldade.tempo = passo * 1.0
			ondas._physics_process(1.0)
			if passo % 30 == 0:
				diario.append([ondas._limite_atual(), snappedf(jogo.dificuldade.taxa_de_surgimento() * ondas.fator_do_ritmo(), 0.001), jogo.inimigos.ativos.size()])
		diario.append(ondas.surgidos_por_ciclo.duplicate())
		diarios.append(diario)
		jogo.free()
		await _esperar(0.05)
	for p in range(1, 4):
		verificar_igual(diarios[p], diarios[0], "Lotação e surgimento iguais na predefinição %d" % p)
	verificar(int(diarios[0][0]) == BancoDeDados.balanceamento().max_inimigos and int(diarios[0][-2][2]) > 5, "A horda encheu (%s)" % str(diarios[0]))
	Configuracoes.usar_predefinicao(antes)
	Configuracoes.estilo = EstiloVisual.PS1
	Configuracoes.aplicar_video()
	randomize()


## Entrar e sair das seis fases não deixa nada para trás: o recheio e o tema dele se seguravam um ao outro.
func _fases_sem_sobra() -> void:
	_teste_atual = "integracao_fases_sem_sobra"
	var contas: Array[int] = []
	for volta in 3:
		for f in 6:
			var jogo := _novo_jogo(f)
			await _esperar(0.3)
			jogo.free()
			raiz.get_tree().paused = false
		await _esperar(1.5)
		contas.append(int(Performance.get_monitor(Performance.OBJECT_COUNT)))
	# A primeira volta enche o que fica guardado de propósito; as outras não podem somar.
	verificar(contas[2] - contas[1] <= 30, "Seis fases a mais não somam objetos (%s)" % str(contas))


## Vinte trocas de estilo numa fase cheia: sem sobra de objeto, e o PS1 volta exatamente ao código dele.
func _trocar_de_estilo() -> void:
	_teste_atual = "integracao_trocar_de_estilo"
	Configuracoes.estilo = EstiloVisual.PS1
	Configuracoes.aplicar_video()
	var original := FileAccess.get_file_as_string("res://recursos/shaders/ps1.gdshader")
	var jogo := _novo_jogo(3)
	await _esperar(0.6)
	jogo.ondas.ativo = false
	for i in 60:
		jogo.inimigos.gerar(BancoDeDados.inimigo(&"comum"), jogo.jogador.global_position + Vector3(6 + i % 8, 0, i / 8 - 4), false, 1.0, 0.0)
	var shader := load("res://recursos/shaders/ps1.gdshader") as Shader
	verificar_igual(shader.code, original, "Começa no PS1")
	# Uma volta completa antes de contar: o que fica guardado de propósito já nasceu.
	for e in [2, 0, 1]:
		Configuracoes.definir("estilo", e)
		await raiz.get_tree().process_frame
	jogo.process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(0.3)
	var antes := [Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)]
	for k in 20:
		Configuracoes.definir("estilo", [2, 1, 0][k % 3])
		await raiz.get_tree().process_frame
		verificar(("bonito_cor" in shader.code) == EstiloVisual.bonito(), "Troca %d vale na hora" % k)
		verificar_igual(jogo.clima.ambiente.environment.adjustment_contrast > 1.12, EstiloVisual.bonito(), "O ambiente acompanha (%d)" % k)
	Configuracoes.definir("estilo", EstiloVisual.PS1)
	await _esperar(0.2)
	var depois := [Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)]
	verificar(depois[0] - antes[0] <= 12 and depois[1] <= antes[1] and depois[2] - antes[2] <= 4, "Sem vazamento em 20 trocas (%s → %s)" % [antes, depois])
	verificar_igual(shader.code, original, "O PS1 volta idêntico")
	verificar(Materiais.cenario().get_shader_parameter("bonito_cor") == null, "As texturas do Bonito saem da memória")
	jogo.free()


## A aba Vídeo: estilo, predefinição que vira Personalizada, "FICOU BOM?" e detectar.
func _aba_de_video() -> void:
	_teste_atual = "integracao_aba_de_video"
	var guardado := {}
	for opcao: String in Configuracoes.OPCOES:
		guardado[opcao] = Configuracoes.get(opcao)
	Configuracoes.modo_de_tela = 0
	Configuracoes.definir("predefinicao", 1)
	var menu := MenuDeConfiguracoes.new()
	raiz.add_child(menu)
	menu._abas.current_tab = 1
	await _esperar(0.2)
	var aba := menu._video
	for opcao: String in aba.controles:
		verificar(AbaDeVideo.EXPLICACOES.has(opcao), "%s tem explicação" % opcao)
		aba.explicar(opcao)
		var fonte := aba._explicacao.get_theme_font("font")
		var largo := fonte.get_string_size(aba._explicacao.text, HORIZONTAL_ALIGNMENT_LEFT, -1, aba._explicacao.get_theme_font_size("font_size")).x
		verificar(largo <= aba._explicacao.size.x, "%s: a explicação cabe numa linha (%d de %d)" % [opcao, largo, aba._explicacao.size.x])
	verificar(not aba.controles.keys().any(func(o: String) -> bool: return "zumbi" in o or "inimigo" in o), "Nenhuma opção de quantidade de zumbis")
	for e in [2, 0, 1]:
		aba._cartoes[e].pressed.emit()
		verificar(Configuracoes.estilo == e and aba._cartoes[e].button_pressed, "Escolher %s vale na hora" % EstiloVisual.NOMES[e])
	aba._mudar("predefinicao", 3)
	verificar(Configuracoes.sombras == 3 and (aba.controles["sombras"] as OptionButton).selected == 3, "Ultra muda as opções de baixo")
	aba._mudar("sombras", 0)
	verificar(Configuracoes.predefinicao == 4 and (aba.controles["predefinicao"] as OptionButton).get_item_text((aba.controles["predefinicao"] as OptionButton).selected) == "Personalizada", "Mexeu numa, vira Personalizada")
	# FICOU BOM?
	aba._mudar("resolucao", "1366x768")
	verificar(aba.perguntando() and raiz.get_viewport().gui_get_focus_owner().name == "Ficou", "Trocar a resolução pergunta")
	aba.responder(true)
	verificar_igual(Configuracoes.resolucao, "1366x768", "FICOU mantém")
	aba._mudar("modo_de_tela", 2)
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_ESCAPE))
	verificar(not aba.perguntando() and Configuracoes.modo_de_tela == 0 and menu.is_inside_tree(), "Esc volta como era, sem fechar o menu")
	aba._mudar("resolucao", "1600x900")
	aba._resta = 0.15
	await _esperar_real(0.4)
	verificar(not aba.perguntando() and Configuracoes.resolucao == "1366x768", "Sem resposta, volta sozinho")
	aba._mudar("mostrar_fps", 2)
	verificar(Configuracoes.has_node("ContadorDeFps"), "O contador aparece")
	aba._mudar("mostrar_fps", 0)
	verificar(not Configuracoes.has_node("ContadorDeFps"), "E some")
	aba.detectar()
	await _ate_que(func() -> bool: return not aba._detectar.disabled, 25.0)
	verificar(not aba._detectar.disabled and Configuracoes.predefinicao in [0, 1, 2, 3], "Detectar escolhe uma predefinição (%d)" % Configuracoes.predefinicao)
	menu.free()
	for opcao: String in guardado:
		Configuracoes.set(opcao, guardado[opcao])
	Configuracoes.aplicar_video()


## A trilha segue o relógio, a horda, o respiro, a luta e o Sufoco, sempre trocando no começo do compasso.
func _trilha_acelera() -> void:
	_teste_atual = "integracao_trilha_acelera"
	var total := 0
	for arquivo in DirAccess.get_files_at("res://audio/musicas"):
		if arquivo.ends_with(".wav"):
			total += FileAccess.get_file_as_bytes("res://audio/musicas/" + arquivo).size()
	verificar(total < 40 * 1024 * 1024, "Músicas abaixo de 40 MB (%.1f)" % (total / 1048576.0))
	var faixas: PackedStringArray = ["minichefe", "sufoco_1", "sufoco_2", "sufoco_3"]
	for f: String in TrilhaSonora.FAMILIA:
		for e in [1, 2, 3, 4]:
			faixas.append(TrilhaSonora.nome_da_etapa(f, e))
	for c: String in TrilhaSonora.CHEFES:
		for forma in [1, 2, 3]:
			faixas.append(TrilhaSonora.nome_do_chefe(c, forma))
	for nome in faixas:
		var receita := TrilhaSonora.receita(nome)
		for arquivo: String in receita.get("camadas", []) + ([receita["virada"]] if receita.has("virada") and not nome.ends_with("_4") else []):
			var som := load("res://audio/musicas/%s.wav" % arquivo) as AudioStreamWAV
			verificar(som != null, "%s existe" % arquivo)
			if som and not arquivo.ends_with("virada"):
				var compassos := som.get_length() / (TrilhaSonora.passo_de(nome) * 4.0)
				verificar(absf(compassos - roundf(compassos)) < 0.001 and compassos >= 3.9, "%s fecha em compassos inteiros (%.3f)" % [arquivo, compassos])
	for i in BancoDeDados.fases().size():
		verificar(TrilhaSonora.FAMILIA.has(BancoDeDados.fase(i).musica), "Fase %d tem trilha" % i)
		verificar(TrilhaSonora.CHEFES.has(String(BancoDeDados.fase(i).chefe)), "O chefe da fase %d tem faixa" % i)
	var jogo := _novo_jogo(0)
	await _esperar(0.3)
	jogo.ondas.ativo = false
	var trilha := Audio.trilha
	verificar_igual(trilha.nome, "pista_velha_1", "Começa na primeira etapa")
	var trocas: Array = []
	var ao_bater := func(n: int) -> void: trocas.append([n, trilha.nome])
	Eventos.batida.connect(ao_bater)
	# Grava o que sai de verdade nas trocas: nem buraco de silêncio, nem estalo.
	var canal := AudioServer.get_bus_index("Musica")
	var gravador := AudioEffectRecord.new()
	AudioServer.add_bus_effect(canal, gravador)
	await _esperar_real(2.2)
	gravador.set_recording_active(true)
	for caso: Array in [[0.3, "pista_velha_2"], [0.6, "pista_velha_3"], [0.85, "pista_velha_4"]]:
		jogo.tempo = jogo.fase.duracao * float(caso[0])
		if caso[0] == 0.6:
			await _ate_que(func() -> bool: return trilha.nome == "minichefe", 6.0)
			verificar_igual(trilha.nome, "minichefe", "O minichefe tem música")
			for c: Node in jogo.chefes.chefes_vivos:
				c.queue_free()
			jogo.chefes.chefes_vivos.clear()
		await _ate_que(func() -> bool: return trilha.nome == caso[1], 6.0)
		verificar_igual(trilha.nome, caso[1], "Aos %d%% do relógio" % int(caso[0] * 100))
		verificar(trilha.faixa_atual().tocador.playing and is_equal_approx(trilha.faixa_atual().tocador.pitch_scale, 1.0), "Sem mexer no tom")
	gravador.set_recording_active(false)
	var gravado := gravador.get_recording()
	AudioServer.remove_bus_effect(canal, AudioServer.get_bus_effect_count(canal) - 1)
	verificar(gravado != null, "Gravou as passagens")
	if gravado:
		if OS.has_environment("GRAVAR_TRILHA"):
			gravado.save_to_wav(OS.get_environment("GRAVAR_TRILHA"))
		var dados := gravado.data
		var janela := int(gravado.mix_rate * 0.06) * 4
		var mais_baixa := 1.0
		for k in range(0, dados.size() - janela, janela):
			var pico := 0
			for i in range(k, k + janela, 8):
				pico = maxi(pico, absi(dados.decode_s16(i)))
			mais_baixa = minf(mais_baixa, pico / 32768.0)
		verificar(mais_baixa > 0.015, "Sem silêncio nas trocas (janela mais baixa: %.3f)" % mais_baixa)
	Eventos.batida.disconnect(ao_bater)
	var anterior := "pista_velha_1"
	for t: Array in trocas:
		if t[1] != anterior:
			verificar(int(t[0]) % 4 in [0, 1, 3], "Entra na virada do compasso (batida %d, %s)" % [t[0], t[1]])
			anterior = t[1]
	Eventos.horda_iniciada.emit()
	await _ate_que(func() -> bool: return trilha.situacao == "horda", 5.0)
	await _esperar_real(0.4)
	var f := trilha.faixa_atual()
	verificar(f.volumes[f.camadas.find("horda")] > 1.0 and f.volumes[f.camadas.find("bateria")] < 0.01 and trilha.nome == "pista_velha_4", "A horda é uma camada no mesmo andamento")
	jogo._ao_iniciar_respiro(5.0)
	await _ate_que(func() -> bool: return trilha.situacao == "respiro", 5.0)
	await _esperar_real(0.4)
	verificar(f.volumes[f.camadas.find("base")] > 0.9 and f.volumes[f.camadas.find("riff")] < 0.01 and f.volumes[f.camadas.find("horda")] < 0.01, "O respiro deixa só baixo e chimbal")
	jogo._ao_terminar_respiro()
	jogo.chefes.invocar_chefe(&"glubao")
	await _ate_que(func() -> bool: return trilha.nome == "chefe_glubao_1", 6.0)
	verificar_igual(trilha.nome, "chefe_glubao_1", "O chefe tem a faixa dele")
	for n in [1, 2]:
		jogo.chefes.chefes_vivos[0].vestir_forma(n)
		await _ate_que(func() -> bool: return trilha.nome == "chefe_glubao_%d" % (n + 1), 6.0)
		verificar_igual(trilha.nome, "chefe_glubao_%d" % (n + 1), "Na forma %d, a faixa acelera" % (n + 1))
	jogo.etapa = GerenciadorDeFases.Etapa.SUFOCO
	jogo.tempo_sufoco = 61.0
	await _ate_que(func() -> bool: return trilha.nome == "sufoco_2", 6.0)
	verificar_igual(trilha.nome, "sufoco_2", "Uma faixa por minuto no Sufoco")
	jogo.free()
	Audio.parar_musica(0.05)


## O relógio de batida: erro médio menor que 15 ms, no zero de volume, na câmera lenta, na pausa e sem música.
func _relogio_de_batida() -> void:
	_teste_atual = "integracao_relogio_de_batida"
	var volume := Configuracoes.volume_musica
	Configuracoes.volume_musica = 0.0
	Configuracoes.aplicar_audio()
	var trilha := Audio.trilha
	for nome: String in ["metro_1", "sufoco_3"]:
		Audio.tocar_musica(nome, 0.1)
		await _esperar_real(0.8)
		Engine.time_scale = 0.3 if nome == "sufoco_3" else 1.0
		var inicio := Time.get_ticks_usec()
		var pontos: Array = []
		while Time.get_ticks_usec() - inicio < 9000000:
			await raiz.get_tree().process_frame
			pontos.append([(Time.get_ticks_usec() - inicio) / 1000000.0, Audio.batida_atual + Audio.fracao_da_batida])
		Engine.time_scale = 1.0
		var passo := TrilhaSonora.passo_de(nome)
		# Distância de cada leitura até a reta que melhor passa por elas: sobra só o tremor do relógio. A inclinação fica
		# livre porque sem placa de som (nos testes) o Godot mistura um pouco mais devagar que o tempo de verdade.
		var mx := 0.0
		var my := 0.0
		for p: Array in pontos:
			mx += float(p[0]) / pontos.size()
			my += float(p[1]) * passo / pontos.size()
		var xy := 0.0
		var xx := 0.0
		for p: Array in pontos:
			xy += (float(p[0]) - mx) * (float(p[1]) * passo - my)
			xx += pow(float(p[0]) - mx, 2.0)
		var ritmo := xy / xx
		var erro := 0.0
		for p: Array in pontos:
			erro += absf(float(p[1]) * passo - my - ritmo * (float(p[0]) - mx)) * 1000.0 / pontos.size()
		verificar(ritmo > 0.95 and ritmo < 1.02, "%s anda no andamento (%.3f)" % [nome, ritmo])
		verificar(erro < 15.0, "%s: erro médio de %.1f ms em %d leituras" % [nome, erro, pontos.size()])
		print("  relógio em %s: erro médio %.2f ms, ritmo %.4f" % [nome, erro, ritmo])
	var contadas := [0]
	var contar := func(_n: int) -> void: contadas[0] += 1
	Eventos.batida.connect(contar)
	await _esperar_real(1.5)
	verificar(int(contadas[0]) in range(4, 7), "O sinal sai uma vez por batida (%d em 1,5 s a 204)" % contadas[0])
	raiz.get_tree().paused = true
	await _esperar_real(0.1)
	contadas[0] = 0
	var parada := Audio.batida_atual + Audio.fracao_da_batida
	await _esperar_real(0.8)
	verificar(contadas[0] == 0 and is_equal_approx(Audio.batida_atual + Audio.fracao_da_batida, parada), "Para na pausa")
	raiz.get_tree().paused = false
	Audio.parar_musica(0.05)
	await _esperar_real(1.0)
	verificar(int(contadas[0]) >= 2 and Audio.distancia_da_batida <= trilha.duracao_da_batida() * 0.5 + 0.001, "Sem música, continua contando (%d)" % contadas[0])
	Eventos.batida.disconnect(contar)
	Configuracoes.volume_musica = volume
	Configuracoes.aplicar_audio()


func _encher_mochila(quantos: int) -> void:
	Corrida.melhorias.clear()
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		if Corrida.melhorias.size() < quantos and (m.personagem == &"" or String(m.personagem) == Corrida.personagem_id):
			Corrida.melhorias[String(m.id)] = 1 + Corrida.melhorias.size() % m.nivel_maximo


func _conferir_textos_da_ficha(mochila: TelaDaMochila, onde: String) -> void:
	var quadro := Rect2(Vector2.ZERO, TelaDaMochila.FICHA.size)
	for par: Array in mochila.textos:
		var r: Label = par[0]
		verificar(r.get_meta("coube") and r.size.is_equal_approx((par[1] as Rect2).size) and quadro.encloses(par[1]), "%s: \"%s\" não coube na ficha" % [onde, r.text])
		verificar_igual(r.get_visible_line_count(), r.get_line_count(), "%s: \"%s\" cortado" % [onde, r.text])


func _mochila() -> void:
	_teste_atual = "integracao_mochila"
	var jogo := _novo_jogo(0)
	await _esperar(0.6)
	jogo.ondas.ativo = false
	var mochila := jogo.mochila
	var hud := jogo.find_child("HUD", true, false) as HUD
	# Cabem todas as melhorias que um skatista pode ter, sem um lugar em cima do outro.
	var lugares := TelaDaMochila.lugares()
	_encher_mochila(999)
	verificar(lugares.size() >= Corrida.melhorias.size(), "Há lugar para tudo (%d de %d)" % [lugares.size(), Corrida.melhorias.size()])
	for i in lugares.size():
		for j in range(i + 1, lugares.size()):
			var d := (lugares[i] - lugares[j]).abs()
			verificar(d.x >= TelaDaMochila.CELULA.x - 0.1 or d.y >= TelaDaMochila.CELULA.y - 0.1, "Lugares %d e %d sobrepostos" % [i, j])
	for quantos in [0, 1, 12, 25]:
		_encher_mochila(quantos)
		mochila.abrir()
		verificar(raiz.get_tree().paused and not hud.visible, "A mochila pausa e esconde o HUD (%d)" % quantos)
		verificar_igual(mochila.botoes.size(), quantos, "Um objeto por melhoria (%d)" % quantos)
		verificar_igual(mochila.find_child("Vazia", true, false) != null, quantos == 0, "Só a vazia diz que é só ar (%d)" % quantos)
		verificar_igual(mochila.itens, Array(Corrida.melhorias.keys().map(func(k): return String(k)), TYPE_STRING, "", null), "Na ordem em que foram pegos")
		for i in mochila.itens.size():
			var caixa := PecasDasMelhorias.caixa_de(mochila._objetos[i])
			verificar(caixa.size.length() > 0.5 and caixa.size[caixa.size.max_axis_index()] < 1.35, "%s: objeto de tamanho certo (%s)" % [mochila.itens[i], caixa.size])
			mochila.escolher(i)
			_conferir_textos_da_ficha(mochila, mochila.itens[i])
		await _esperar(0.05)
		mochila.fechar()
		verificar(not raiz.get_tree().paused and hud.visible, "Fechar volta ao jogo (%d)" % quantos)
		await _esperar(0.05)
	# Todas, em todos os níveis (os outros skatistas têm poder próprio).
	for nivel in range(1, 9):
		Corrida.melhorias.clear()
		for m: DadosDaMelhoria in BancoDeDados.melhorias():
			Corrida.melhorias[String(m.id)] = mini(nivel, m.nivel_maximo)
		mochila.abrir()
		for i in mochila.itens.size():
			mochila.escolher(i)
			_conferir_textos_da_ficha(mochila, "%s nível %d" % [mochila.itens[i], nivel])
		mochila.fechar()
	await _esperar(0.05)
	# Dica de fusão: nada sem ter uma parte; o que falta com uma; pronta com as duas; some com a fusão.
	Corrida.melhorias.clear()
	Corrida.melhorias["lixa_afiada"] = 2
	for id in ["poder_boombox", "lixa_afiada", "poder_corrimao_eletrico"]:
		verificar_igual(TelaDaMochila.dica_de_fusao(id), "", "Sem revelar fusão de quem não tem parte nenhuma (%s)" % id)
	Corrida.melhorias["poder_boombox"] = 5
	verificar_igual(TelaDaMochila.dica_de_fusao("poder_boombox"), "Falta Corrimão Elétrico no máximo para liberar Show de Alta Tensão.", "Falta uma metade")
	verificar_igual(TelaDaMochila.dica_de_fusao("poder_corrimao_eletrico"), "", "Só fala pela parte que você tem")
	Corrida.melhorias["poder_corrimao_eletrico"] = 5
	verificar("já pode sair" in TelaDaMochila.dica_de_fusao("poder_boombox"), "Com as duas no máximo, a fusão está pronta")
	Corrida.melhorias["fusao_show_de_alta_tensao"] = 1
	verificar_igual(TelaDaMochila.dica_de_fusao("poder_boombox"), "", "Depois de pega, a dica some")
	# Abrir e fechar: teclado, controle e mouse.
	var vista := raiz.get_viewport()
	for par: Array in [["tecla", KEY_I, KEY_I], ["tecla", KEY_I, KEY_ESCAPE], ["joy", JOY_BUTTON_LEFT_STICK, JOY_BUTTON_LEFT_STICK]]:
		vista.push_input(_evento_de(par[0], par[1]))
		verificar(mochila.visible, "%s %d abre a mochila" % [par[0], par[1]])
		await _esperar(0.05)
		vista.push_input(_evento_de(par[0], par[2]))
		verificar(not mochila.visible and not jogo.menu_pausa.visible, "%s %d fecha a mochila (e não abre a pausa)" % [par[0], par[2]])
		await _esperar(0.05)
	await hud.rodape.acionar("mochila")
	await _ate_que(func() -> bool: return mochila.visible, 1.0)
	verificar(mochila.visible, "Clicar em MEUS ITENS no rodapé abre a mochila")
	(mochila.find_child("Fechar", true, false) as Button).pressed.emit()
	verificar(not mochila.visible, "O botão FECHAR fecha")
	# Quando não abre.
	jogo.melhorias.solicitar_escolha("bau")
	await _esperar(0.1)
	vista.push_input(_evento_de("tecla", KEY_I))
	verificar(jogo.tela_melhorias.visible and not mochila.visible, "Não abre durante as cartas")
	await _fechar_escolhas(jogo)
	jogo._fila_de_apresentacoes.append([null, null])
	verificar(not jogo.pode_abrir_mochila(), "Não abre na apresentação do chefe")
	jogo._fila_de_apresentacoes.clear()
	verificar(jogo.pode_abrir_mochila(), "Volta a abrir depois")
	# A carta sorteada acima pode ser Segunda Chance ou bloqueio: aqui ele precisa morrer.
	jogo.jogador.atributos.reducao_dano = 0.0
	jogo.jogador.atributos.segunda_chance = 0
	jogo.jogador.atributos.habilidades.clear()
	jogo.jogador.receber_dano(99999.0, Vector3.INF, true)
	verificar(not jogo.pode_abrir_mochila(), "Não abre depois de morrer")
	jogo.queue_free()
	await _esperar(0.3)
	raiz.get_tree().paused = false


# --- Loja e seleção -----------------------------------------------------------------------------------
func _abrir_loja() -> Node:
	var cena := (load(Constantes.CENA_MENU_PRINCIPAL) as PackedScene).instantiate()
	raiz.add_child(cena)
	return cena


## Todos os textos (2D e 3D) debaixo de um nó.
func _textos_de(no: Node) -> PackedStringArray:
	var lista := PackedStringArray()
	for r in no.find_children("*", "Label", true, false) + no.find_children("*", "Label3D", true, false):
		lista.append(String(r.get("text")).to_upper())
	return lista


func _loja_sete_pontos() -> void:
	_teste_atual = "integracao_loja"
	var guardada: Dictionary = Salvamento.dados["corrida_salva"]
	Salvamento.dados["corrida_salva"] = {"no_do_mapa": "pizzaria", "indice_fase": 1, "ciclo": 0}
	# Numa tela de verdade (16:9): a janela sem gráficos tem outra proporção.
	var vista := SubViewport.new()
	vista.size = Vector2i(1280, 720)
	raiz.add_child(vista)
	var cena := (load(Constantes.CENA_MENU_PRINCIPAL) as PackedScene).instantiate()
	vista.add_child(cena)
	await _esperar(0.4)
	var menu := cena.get_node("Interface/Menu") as MenuPrincipal
	var cenario := cena.get_node("Cenario") as CenarioDoMenu
	var pontos: Array = menu._pontos_disponiveis()
	verificar_igual(pontos.size(), 7, "Com corrida salva são sete pontos")
	# Áreas separadas e na ordem da tela, na visão geral e com cada objeto escolhido.
	for foco: String in [""] + pontos:
		var visao := cenario.alvo_da_camera(foco)
		var areas: Array[Rect2] = []
		for p: String in pontos:
			areas.append(cenario.area_na_tela(p, visao))
		for i in areas.size():
			if i > 0:
				verificar(areas[i].get_center().x > areas[i - 1].get_center().x, "[%s] %s fica à direita de %s" % [foco, pontos[i], pontos[i - 1]])
			for j in range(i + 1, areas.size()):
				verificar(not areas[i].intersects(areas[j]), "[%s] %s e %s não se sobrepõem (%s × %s)" % [foco, pontos[i], pontos[j], areas[i], areas[j]])
			if foco == "" or foco == pontos[i]:
				verificar(cenario.get_viewport().get_visible_rect().has_point(areas[i].get_center()), "[%s] %s aparece na tela" % [foco, pontos[i]])
	# Só o escolhido tem nome.
	menu._focar_ponto("conquistas")
	await _esperar(0.5)
	var textos := _textos_de(cena)
	for proibido in ["VOLTE SEMPRE", "AJUSTES", "GARAGEM", "OFICINA"]:
		verificar(not proibido in textos, "\"%s\" não aparece com CONQUISTAS escolhida" % proibido)
	verificar_igual(textos.count("CONQUISTAS"), 1, "O nome aparece só na plaquinha")
	verificar(cenario._pos_camera.is_equal_approx(cenario.alvo_da_camera("conquistas")[0]), "A câmera chega em até 0,35 s")
	verificar(float(cenario._pontos["conquistas"]["forca"]) == 1.0 and (cenario._pontos["conquistas"]["luz"] as SpotLight3D).light_energy > 1.0, "O escolhido ganha um foco de luz")
	verificar(float(cenario._pontos["jogar"]["forca"]) == 0.0, "O anterior sossega")
	# Mouse parado não rouba; andando mais de 6 px, sim; A/D segue daí.
	menu._navegar(1)
	verificar_igual(cenario.ponto_em_foco(), "configuracoes", "D passa para a TV")
	cenario.apontar("garagem")
	verificar_igual(cenario.ponto_em_foco(), "configuracoes", "Objeto que passa sob o mouse parado não conta")
	for passo: Array in [[4.0, "configuracoes"], [9.0, "garagem"]]:
		var mexeu := InputEventMouseMotion.new()
		mexeu.position = cenario._mouse_origem + Vector2(passo[0], 0)
		cenario._input(mexeu)
		cenario.apontar("garagem")
		verificar_igual(cenario.ponto_em_foco(), passo[1], "Mouse que andou %d px" % int(passo[0]))
	menu._navegar(1)
	verificar_igual(cenario.ponto_em_foco(), "continuar", "A/D segue de onde o mouse deixou")
	verificar(menu._nome_na_plaquinha.text.begins_with("CONTINUAR\n"), "CONTINUAR diz a parada da corrida")
	Salvamento.dados["latinhas"] = 4321
	Salvamento.dados["recordes"] = [{"pontos": 9999, "personagem": "bode"}]
	cenario.atualizar_numeros()
	verificar_igual(cenario._visor_da_caixa.text, "4.321", "A caixa registradora mostra as latinhas")
	verificar("9.999" in cenario._placar.text and "BODE" in cenario._placar.text, "O fliperama mostra o ranking")
	Salvamento.dados["recordes"] = []
	Salvamento.dados["corrida_salva"] = guardada
	vista.queue_free()
	await _esperar(0.2)


func _loja_que_muda_1() -> void:
	await _loja_em_todos_os_estados(["bode"], "bode")


func _loja_que_muda_2() -> void:
	# Com um escolhido diferente em cada estado, todo mundo passa pelo seu canto.
	await _loja_em_todos_os_estados(["bode", "rata", "tijolo", "corre", "marrom", "fominha"], "")


## A loja monta nos sete estados; os sete pontos continuam no lugar, separados e à vista.
func _loja_em_todos_os_estados(liberados: Array, escolhido: String) -> void:
	_teste_atual = "integracao_loja_que_muda"
	var guardados := Salvamento.dados.duplicate(true)
	Salvamento.dados["personagens"] = liberados
	Salvamento.dados["corrida_salva"] = {"no_do_mapa": "pizzaria", "indice_fase": 1, "ciclo": 0}
	var todas := BancoDeDados.fases().map(func(f: Resource) -> String: return String(f.id))
	var lugares := {}
	for n in 7:
		Salvamento.dados["fases_vencidas"] = todas.slice(0, n)
		Salvamento.dados["personagem_selecionado"] = escolhido if escolhido != "" else String(liberados[n % liberados.size()])
		var vista := SubViewport.new()
		vista.size = Vector2i(1280, 720)
		raiz.add_child(vista)
		var cena := (load(Constantes.CENA_MENU_PRINCIPAL) as PackedScene).instantiate()
		vista.add_child(cena)
		var cenario := cena.get_node("Cenario") as CenarioDoMenu
		cenario.turma.montar_tudo()
		cenario.mudancas.montar_tudo()
		await _esperar(0.3)
		verificar_igual(cenario.estado.indice, n, "Com %d fases vencidas a loja está no estado %d" % [n, n])
		verificar_igual(cenario.turma.bonecos.size(), liberados.size() - 1, "[%d] A turma é quem está liberado menos o escolhido" % n)
		verificar(not cenario.turma.bonecos.has(Salvamento.dados["personagem_selecionado"]), "[%d] O escolhido não aparece duas vezes" % n)
		var pontos: Array = (cena.get_node("Interface/Menu") as MenuPrincipal)._pontos_disponiveis()
		verificar_igual(pontos.size(), 7, "[%d] São sete pontos" % n)
		var volumes: Array = cenario.mudancas.ocupados + cenario.turma.ocupados()
		verificar(volumes.size() >= n + liberados.size() - 1, "[%d] As mudanças e a turma dizem o lugar que ocupam (%d)" % [n, volumes.size()])
		for p: String in pontos:
			var info: Dictionary = cenario._pontos[p]
			if n == 0:
				lugares[p] = info["centro"]
			verificar((lugares[p] as Vector3).is_equal_approx(info["centro"]), "[%d] %s fica no mesmo lugar" % [n, p])
			for foco: String in ["", p]:
				_conferir_a_vista("[%d] %s (foco: %s)" % [n, p, foco], info, cenario.alvo_da_camera(foco), volumes)
			var visao := cenario.alvo_da_camera(p)
			for q: String in pontos:
				if q != p:
					verificar(not cenario.area_na_tela(p, visao).intersects(cenario.area_na_tela(q, visao)), "[%d] %s e %s separados" % [n, p, q])
		vista.queue_free()
		await _esperar(0.1)
	Salvamento.dados = guardados


## Uma grade de 5 × 5 pontos na frente do objeto: o meio livre e quase tudo à vista da câmera.
func _conferir_a_vista(nome: String, info: Dictionary, visao: Array, volumes: Array) -> void:
	var centro: Vector3 = info["centro"]
	var meio: Vector3 = info["tamanho"] * 0.5
	var de: Vector3 = visao[0]
	var tapados := 0
	var culpados := {}
	for i in 5:
		for j in 5:
			var lado := (i - 2) * 0.4
			var alvo := centro + Vector3(meio.x * lado, meio.y * (j - 2) * 0.4, meio.z * lado * (0.0 if meio.x > meio.z else 1.0))
			for v: Array in volumes:
				var caixa: AABB = v[1]
				if caixa.intersects_segment(de, alvo) and not caixa.has_point(alvo):
					tapados += 1
					culpados[v[0]] = true
					verificar(i != 2 or j != 2, "%s: %s tampa o meio" % [nome, v[0]])
					break
	verificar(tapados <= 5, "%s: %d de 25 pontos tapados por %s" % [nome, tapados, culpados.keys()])


func _loja_no_estado_certo() -> void:
	_teste_atual = "integracao_estado_da_loja"
	var guardados := Salvamento.dados.duplicate(true)
	verificar_igual(DadosDaLoja.das_fases([]).indice, 0, "Sem vitória, a loja arrumada")
	verificar_igual(DadosDaLoja.das_fases(["usina", "pista_velha"]).indice, 5, "Vencer fora de ordem: vale a mais avançada")
	verificar_igual(DadosDaLoja.das_fases(["marco_zero"]).indice, 6, "Só a última: a loja do fim")
	verificar_igual(DadosDaLoja.das_fases(["lugar_que_nao_existe"]).indice, 0, "Fase desconhecida não quebra")
	# Morrer na corrida seguinte não faz a loja voltar atrás.
	Salvamento.dados["fases_vencidas"] = ["pista_velha", "pizzaria"]
	var jogo := _novo_jogo(0)
	await _ate_que(func() -> bool: return jogo.jogador != null, 5.0)
	jogo.jogador.receber_dano(99999.0, Vector3.INF, true)
	await _esperar(0.3)
	verificar(not Corrida.ativa, "A corrida acabou")
	verificar_igual(DadosDaLoja.das_fases(Salvamento.dados["fases_vencidas"]).indice, 2, "Morrer não regride a loja")
	jogo.queue_free()
	raiz.get_tree().paused = false
	Engine.time_scale = 1.0
	await _esperar(0.2)
	# O espanto com a novidade acontece uma vez só.
	Salvamento.dados["loja_vista"] = 0
	verificar(not Salvamento.loja_mudou(0), "No começo não há novidade")
	verificar(Salvamento.loja_mudou(3), "Estado novo é novidade")
	verificar(not Salvamento.loja_mudou(3), "Na segunda vez, não")
	verificar(not Salvamento.loja_mudou(2), "Nem um estado anterior")
	Salvamento.dados = guardados


func _conferir_ficha(menu: MenuPrincipal, quem: String) -> void:
	for r in menu._ficha.textos:
		verificar(r.get_meta("coube") and r.get_visible_line_count() == r.get_line_count(), "Ficha de %s: \"%s\" cabe" % [quem, r.text])
		verificar(Rect2(Vector2.ZERO, FichaDoSkatista.TAMANHO).encloses(r.get_meta("lugar")), "Ficha de %s: \"%s\" dentro da folha" % [quem, r.text])


func _ficha_do_skatista() -> void:
	_teste_atual = "integracao_ficha"
	var guardados := Salvamento.dados.duplicate(true)
	var todos := ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]
	# (forte, fraco) de cada um; o Bode é igual em tudo.
	var esperado := {"bode": Vector2i(-1, -1), "rata": Vector2i(2, 1), "tijolo": Vector2i(1, 0), "corre": Vector2i(0, 1), "marrom": Vector2i(3, -1), "fominha": Vector2i(2, 1)}
	var folha := Rect2(20, 20, 336, 530)
	for lado: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var tela := SubViewport.new()
		tela.size = lado
		tela.size_2d_override = Vector2i(1280, 720)
		tela.size_2d_override_stretch = true
		raiz.add_child(tela)
		var ficha := FichaDoSkatista.new()
		tela.add_child(ficha)
		ficha.position = Vector2(1280 - 376 - 16, 20)
		for livre: bool in [true, false]:
			Salvamento.dados["personagens"] = todos if livre else []
			var desenhos := {}
			for id: String in todos:
				var d := BancoDeDados.personagem(StringName(id))
				ficha.mostrar(d)
				ficha.abrir_detalhes(false)
				await _esperar(0.02)
				var qual := "%s %s %s" % [lado, id, "liberado" if livre else "bloqueado"]
				for r in ficha.textos:
					var lugar: Rect2 = r.get_meta("lugar")
					verificar(r.get_meta("coube") and folha.encloses(lugar), "%s: \"%s\" cabe na folha" % [qual, r.text])
				for tecla: Node in ficha._simples.find_children("*", "TeclaDeSucata", true, false):
					var caixa := Rect2((tecla as Control).position, (tecla as Control).size)
					verificar(folha.grow(-12.0).encloses(caixa), "%s: a tecla tem margem dos quatro lados (%s)" % [qual, caixa])
				# O objeto inteiro dentro da tela, pendurado e balançando.
				var malha := ficha._objeto as MeshInstance3D
				for giro: float in [-0.35, 0.0, 0.35]:
					malha.rotation = Vector3(0, giro, signf(giro) * 0.07)
					var tudo := true
					for v: Vector3 in malha.mesh.get_faces():
						var p := ficha._camera.unproject_position(malha.global_transform * v) / Vector2(ficha._vista.size) * FichaDoSkatista.QUADRO.size + FichaDoSkatista.QUADRO.position + ficha.position
						tudo = tudo and Rect2(0, 0, 1280, 720).grow(-1.0).has_point(p)
					verificar(tudo, "%s: o objeto pendurado aparece inteiro" % qual)
				if not livre:
					continue
				verificar_igual(FichaDoSkatista.destaques(d), esperado[id], "%s: forte e fraco" % qual)
				var cheios := FichaDoSkatista.parafusos(d)
				desenhos[str(cheios)] = true
				var valores := FichaDoSkatista.eixos(d)
				for i in 5:
					verificar(absf(cheios[i] - clampf(3.0 + (valores[i] - 0.5) * 4.0, 0.5, 5.0)) <= 0.25, "%s: parafusos de %s batem com o atributo" % [qual, FichaDoSkatista.EIXOS[i]])
				var etiqueta := "GOLPE" if d.movimento_exclusivo() is DadosDoGolpe else "MANOBRA"
				var escritos := ficha.textos.map(func(r: Label) -> String: return r.text)
				for nome in ["SEMPRE", etiqueta, "PODER"]:
					verificar(nome in escritos, "%s: etiqueta %s" % [qual, nome])
				ficha.abrir_detalhes(true)
				verificar(not ficha._parafusos.visible and ficha._detalhes.visible and not ficha._simples.visible, "%s: os detalhes trocam a folha inteira" % qual)
			if livre:
				verificar_igual(desenhos.size(), todos.size(), "Todos têm conjuntos de parafusos diferentes")
		verificar_igual(ficha._mundo.get_children().filter(func(n: Node) -> bool: return n == ficha._papel).size(), 1, "Só uma folha no prego")
		tela.queue_free()
	Salvamento.dados = guardados


func _selecao_na_calcada() -> void:
	_teste_atual = "integracao_selecao"
	var guardados: Array = Salvamento.dados["personagens"]
	Salvamento.dados["personagens"] = ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]
	var cena := _abrir_loja()
	await _esperar(0.3)
	var menu := cena.get_node("Interface/Menu") as MenuPrincipal
	var fila := (cena.get_node("Cenario") as CenarioDoMenu).fila
	for dados: DadosDoPersonagem in BancoDeDados.personagens():
		verificar(dados.frase.length() > 0 and dados.frase.length() <= FichaDoSkatista.LIMITE_DA_FRASE, "%s: frase de até 70 letras" % dados.nome)
		for resumo in [dados.resumo_passiva, dados.resumo_exclusivo, dados.resumo_poder]:
			verificar(resumo != "" and resumo.split(" ").size() <= FichaDoSkatista.PALAVRAS_DO_RESUMO, "%s: \"%s\" tem até 5 palavras" % [dados.nome, resumo])
		for qual in ["passiva", "movimento", "poder"]:
			verificar(TemaDaInterface.existe_icone_pixel("skatista_%s_%s" % [dados.id, qual]), "%s tem ícone de %s" % [dados.nome, qual])
	menu._abrir_selecao()
	await _esperar(0.2)
	verificar_igual(menu._selecao.find_children("*", "Button", true, false).size(), 2, "Embaixo só DROPAR e VOLTAR (sem carta de skatista nem dificuldade)")
	# Os cinco, os nomes e os apelidos na tela, fora da ficha, com cada um escolhido.
	var camera := Camera3D.new()
	camera.fov = 58.0
	for lado: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var vista := SubViewport.new()
		vista.size = lado
		raiz.add_child(vista)
		vista.add_child(camera)
		var escala := lado.x / 1280.0
		var livre := Rect2(0, 0, (1280.0 - FichaDoSkatista.TAMANHO.x - 16.0) * escala, 640.0 * escala)
		for id: String in fila.skatistas:
			menu._focar_personagem(BancoDeDados.personagem(StringName(id)))
			await _esperar(0.35)
			var visao := fila.visao(5.0)
			camera.look_at_from_position(visao[0], visao[1], Vector3.UP)
			for outro: String in fila.skatistas:
				var info: Dictionary = fila.skatistas[outro]
				for r: Label3D in [info["nome"], info["apelido"]]:
					if not r.visible:
						continue
					var caixa := r.get_aabb()
					for k in 4:
						var canto := caixa.position + Vector3(caixa.size.x * (k % 2), caixa.size.y * (k / 2), 0)
						var na_tela := camera.unproject_position(r.global_transform * canto)
						verificar(livre.has_point(na_tela), "%s com %s escolhido: \"%s\" na tela e fora da ficha (%s)" % [lado, id, r.text, na_tela])
				for alto: float in [0.0, 1.95]:
					verificar(livre.has_point(camera.unproject_position((info["raiz"] as Node3D).global_position + Vector3(0, alto, 0))), "%s: %s aparece inteiro" % [lado, outro])
			_conferir_ficha(menu, id)
		vista.remove_child(camera)
		vista.queue_free()
	camera.free()
	# Teclado: A/D, detalhes no Shift, clique no boneco e no nome.
	menu._focar_personagem(BancoDeDados.personagem(&"bode"))
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_D))
	verificar_igual(fila.foco, "corre", "D passa para o próximo skatista")
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_A))
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_A))
	verificar_igual(fila.foco, "tijolo", "A no primeiro dá a volta")
	fila.skatista_clicado.emit("rata")
	verificar_igual(fila.foco, "rata", "Clicar no boneco ou no nome escolhe")
	Input.action_press("detalhes")
	await _esperar(0.1)
	verificar(menu._ficha.detalhes_abertos(), "Segurar Shift abre os detalhes")
	Input.action_release("detalhes")
	await _esperar(0.1)
	verificar(not menu._ficha.detalhes_abertos(), "Soltar fecha")
	# Bloqueado: "???", ficha de como liberar e compra em dois toques.
	Salvamento.dados["personagens"] = ["bode"]
	Salvamento.dados["latinhas"] = 5000
	menu._abrir_selecao()
	for id in ["corre", "fominha", "marrom", "rata", "tijolo"]:
		verificar_igual((fila.skatistas[id]["nome"] as Label3D).text, "???", "%s bloqueado não diz o nome no chão" % id)
		menu._focar_personagem(BancoDeDados.personagem(StringName(id)))
		_conferir_ficha(menu, id + " bloqueado")
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_ENTER))
	verificar(not Salvamento.personagem_liberado(&"tijolo"), "O primeiro Enter só pergunta")
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_ENTER))
	verificar(Salvamento.personagem_liberado(&"tijolo") and fila.foco == "tijolo", "O segundo compra")
	verificar_igual((fila.skatistas["tijolo"]["nome"] as Label3D).text, "TIJOLO", "Comprado, o nome aparece no chão")
	raiz.get_viewport().push_input(_evento_de("tecla", KEY_ESCAPE))
	verificar(menu._principal.visible, "Esc volta para a loja")
	Salvamento.dados["personagens"] = guardados
	cena.queue_free()
	await _esperar(0.2)


func _atuacoes_dos_skatistas() -> void:
	_teste_atual = "integracao_atuacoes"
	var guardados: Array = Salvamento.dados["personagens"]
	for liberados: bool in [true, false]:
		Salvamento.dados["personagens"] = ["bode", "rata", "tijolo", "corre", "marrom", "fominha"] if liberados else []
		var fila := FilaDeSkatistas.new()
		raiz.add_child(fila)
		fila.montar()
		await raiz.get_tree().process_frame
		var completas := [0]
		fila.completa_terminou.connect(func() -> void: completas[0] += 1)
		var esperadas := 0
		for id: String in fila.skatistas:
			var info: Dictionary = fila.skatistas[id]
			var atuacao: AtuacaoDoSkatista = info["atuacao"]
			var livre: bool = info["liberado"]
			var curta := AnimacoesDeSkatista.duracao(id, "curta")
			var completa := AnimacoesDeSkatista.duracao(id, "completa")
			verificar(curta > 0.0 and curta <= 0.8, "%s: curta de até 0,8 s (%.2f)" % [id, curta])
			verificar(completa >= 1.5 and completa <= 2.2, "%s: completa de 1,5 a 2,2 s (%.2f)" % [id, completa])
			verificar(AnimacoesDeSkatista.duracao(id, "exclusivo") > 0.5, "%s demonstra o movimento exclusivo" % id)
			fila.focar(id)
			verificar_igual(atuacao.tocando, "curta" if livre else "negar", "%s: o que toca ao passar" % id)
			for qual in ["curta", "completa", "exclusivo"]:
				atuacao.tocar(qual)
				for k in 24:
					atuacao._process(AnimacoesDeSkatista.duracao(id, qual) / 23.0)
				verificar(atuacao.tocando == "" and is_finite(atuacao.shape.position.length()), "%s: %s termina" % [id, qual])
				if qual != "completa":
					verificar(atuacao.palco.position == Vector3.ZERO and atuacao.rig.influencia_pose() == 0.0, "%s: volta ao descanso depois da %s" % [id, qual])
			esperadas += 1
			await raiz.get_tree().process_frame
		verificar_igual(completas[0], esperadas, "Toda completa avisa que terminou")
		# Passar depressa não acumula: só o último toca.
		for id: String in fila.skatistas:
			fila.focar(id)
		var tocando := 0
		for id: String in fila.skatistas:
			tocando += int((fila.skatistas[id]["atuacao"] as AtuacaoDoSkatista).tocando != "")
		verificar_igual(tocando, 1, "Só o último escolhido fica se mexendo")
		# Parado 6 s: demonstra o exclusivo (só quem está liberado).
		var foco: String = fila.foco
		(fila.skatistas[foco]["atuacao"] as AtuacaoDoSkatista).parar()
		fila._process(FilaDeSkatistas.ESPERA_DO_EXCLUSIVO + 0.1)
		verificar_igual((fila.skatistas[foco]["atuacao"] as AtuacaoDoSkatista).tocando, "exclusivo" if fila.skatistas[foco]["liberado"] else "", "Movimento exclusivo a cada 6 s")
		fila.queue_free()
		await raiz.get_tree().process_frame
	Salvamento.dados["personagens"] = guardados


# --- Etapa 12: fases cheias e a entrada -------------------------------------------------------------------
func _fase_cheia_pista_velha() -> void:
	await _fase_cheia(0)


func _fase_cheia_pizzaria() -> void:
	await _fase_cheia(1)


func _fase_cheia_metro() -> void:
	await _fase_cheia(2)


func _fase_cheia_glub_park() -> void:
	await _fase_cheia(3)


func _fase_cheia_usina() -> void:
	await _fase_cheia(4)


func _fase_cheia_marco_zero() -> void:
	await _fase_cheia(5)


## Vazios, linhas, atalhos, lugares para entrar, coisas que quebram, acontecimentos, cartazes e
## varredura de pontos que prendem o skate, tudo na cena real da fase.
func _fase_cheia(indice: int) -> void:
	_teste_atual = "fase_cheia_%d" % (indice + 1)
	var jogo := _novo_jogo(indice)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	jogo.recompensas.process_mode = Node.PROCESS_MODE_DISABLED
	var pista := jogo.pista
	var r := pista.recheio
	verificar(r != null, "A fase tem recheio")
	if r == null:
		jogo.queue_free()
		return
	var mapa := MapaDeVazios.medir(pista)
	verificar(mapa.fracao_vazia() < 0.03, "Menos de 3%% do chão a mais de 3 s de uma manobra (deu %.1f%%)" % (mapa.fracao_vazia() * 100.0))
	_conferir_linhas(r)
	# Atalhos: altos demais para o ollie e com um trilho que chega lá.
	verificar(r.atalhos.size() >= 2, "Dois atalhos ou mais (tem %d)" % r.atalhos.size())
	var trilhos := pista.find_children("*", "Trilho", true, false)
	for topo in r.atalhos:
		verificar(topo.y > 3.0, "O atalho é alto demais para um ollie (%.1f m)" % topo.y)
		verificar(trilhos.any(func(t: Trilho) -> bool: return t.ponto_em(1.0).distance_to(topo) < 4.5 or t.ponto_em(0.0).distance_to(topo) < 4.5), "Um corrimão chega ao atalho")
	# Lugares para entrar.
	verificar(pista.lugares.size() >= 3, "Três lugares ou mais para entrar (tem %d)" % pista.lugares.size())
	for l: Dictionary in pista.lugares:
		verificar((l["portas"] as Array).size() >= 1, "%s tem saída" % l["nome"])
		var caminho := jogo.inimigos.calcular_caminho(pista.ponto_inicial, l["centro"])
		var fim := caminho[caminho.size() - 1] if caminho.size() > 0 else Vector3.INF
		verificar(fim.distance_to(l["centro"]) < 2.5, "Zumbi entra em %s (parou em %s, centro %s)" % [l["nome"], fim, l["centro"]])
		var volta := jogo.inimigos.calcular_caminho(l["centro"], pista.ponto_inicial)
		verificar(volta.size() > 0 and volta[volta.size() - 1].distance_to(pista.ponto_inicial) < 2.5, "Zumbi sai de %s" % l["nome"])
	verificar(r.quebraveis.quantidade() >= 60, "Bastante coisa que quebra (%d)" % r.quebraveis.quantidade())
	var tipos := {}
	for a in r.acontecimentos.lista:
		tipos[a["nome"]] = true
		if float(a["dano"]) > 0.0:
			verificar(Acontecimentos.AVISO >= 1.0, "%s avisa antes" % a["nome"])
	verificar(tipos.size() >= 3, "Três acontecimentos ou mais (tem %d)" % tipos.size())
	verificar(r.aderecos.size() >= 12, "Doze adereços do lugar (tem %d)" % r.aderecos.size())
	verificar(r.cartazes >= 1, "Cartaz da Glub na fase")
	verificar(r.situacoes.size() >= 3, "Zumbis em situação (%d)" % r.situacoes.size())
	await _varrer_presos(jogo, mapa)
	jogo.queue_free()
	await _esperar(0.3)


## Cada linha: 5 a 8 peças, vãos que cabem no prazo, degraus que um ollie vence, e completa nos dois
## sentidos percorrendo o traçado a 8 m/s.
func _conferir_linhas(r: RecheioDaFase) -> void:
	verificar(r.linhas.size() >= 4, "Quatro linhas de combo (tem %d)" % r.linhas.size())
	var nomes := {}
	for linha in r.linhas:
		nomes[linha.nome] = true
		verificar(linha.passos.size() >= 5 and linha.passos.size() <= 8, "%s tem de 5 a 8 peças" % linha.nome)
		var trajeto := PackedVector3Array()
		for i in linha.passos.size():
			var a: Vector3 = linha.passos[i][1]
			var b: Vector3 = linha.passos[i][2]
			if i > 0:
				var de: Vector3 = linha.passos[i - 1][2]
				var vao := Vector2(a.x - de.x, a.z - de.z).length()
				verificar(vao <= 9.0, "%s: vão de %.1f m entre a peça %d e a %d" % [linha.nome, vao, i, i + 1])
				verificar(absf(a.y - de.y) <= 1.6, "%s: degrau de %.1f m" % [linha.nome, a.y - de.y])
			trajeto.append_array([a, b])
		for ida: bool in [true, false]:
			var antes := linha.vezes
			var pontos := trajeto.duplicate()
			if not ida:
				pontos.reverse()
			for i in pontos.size() - 1:
				var passos := maxi(1, ceili(pontos[i].distance_to(pontos[i + 1]) / 0.4))
				for k in passos:
					linha.acompanhar(pontos[i].lerp(pontos[i + 1], float(k) / passos), true, 0.05)
			linha.acompanhar(pontos[-1], true, 0.05)
			verificar_igual(linha.vezes, antes + 1, "%s completa %s" % [linha.nome, "na ida" if ida else "na volta"])
		linha.acompanhar(trajeto[0], true, 0.05)
		linha.acompanhar(trajeto[2], false, 0.05)
		verificar_igual(linha.progresso(), 0, "%s zera quando o combo cai" % linha.nome)
	verificar_igual(nomes.size(), r.linhas.size(), "Linhas com nomes diferentes")


## O skatista é solto nos cantos mais apertados do chão alcançável (a conta de espaço livre varre a
## fase inteira de 2 em 2 m) e tem de conseguir sair remando ou pulando.
func _varrer_presos(jogo: GerenciadorDeFases, mapa: MapaDeVazios) -> void:
	var j := jogo.jogador
	var espaco := j.get_world_3d().direct_space_state
	var forma := CapsuleShape3D.new()
	forma.radius = 0.4
	forma.height = 1.5
	var pedido := PhysicsShapeQueryParameters3D.new()
	pedido.shape = forma
	pedido.collision_mask = Constantes.CAMADA_MUNDO
	var apertados: Array = []
	var varridos := 0
	for z in range(0, mapa.fundura, 2):
		for x in range(0, mapa.largura, 2):
			if mapa.chao[z * mapa.largura + x] == 0:
				continue
			varridos += 1
			var p := jogo.inimigos.ponto_navegavel(Vector3(mapa.origem.x + x + 0.5, 0.0, mapa.origem.y + z + 0.5))
			pedido.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 1.35, 0))
			var livres := 0.0
			for k in 8:
				pedido.motion = Vector3(sin(TAU * k / 8.0), 0, cos(TAU * k / 8.0)) * 2.0
				livres += espaco.cast_motion(pedido)[0]
			if livres < 5.0:
				apertados.append([livres, p])
	apertados.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	verificar(varridos > 400, "Varredura cobriu a fase (%d pontos)" % varridos)
	var passos_antes := Engine.physics_ticks_per_second
	var maximo_antes := Engine.max_physics_steps_per_frame
	Engine.physics_ticks_per_second = 480
	Engine.max_physics_steps_per_frame = 64
	Engine.time_scale = 8.0
	for i in mini(40, apertados.size()):
		var p: Vector3 = apertados[i][1]
		var melhor := 0.0
		for k in 8:
			j.vida = j.atributos.vida_maxima
			j.global_position = p + Vector3(0, 0.15, 0)
			j.rumo = TAU * (k * 3 % 8) / 8.0
			j.velocity = FuncoesAuxiliares.direcao_do_rumo(j.rumo) * 6.0 + Vector3(0, 0.0 if k < 4 else 6.5, 0)
			for passo in 36:
				await raiz.get_tree().physics_frame
				melhor = maxf(melhor, FuncoesAuxiliares.distancia_horizontal(j.global_position, p))
			if melhor > 1.8:
				break
		verificar(melhor > 1.8, "O skate sai de %s (andou %.1f m)" % [p.snappedf(0.1), melhor])
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = passos_antes
	Engine.max_physics_steps_per_frame = maximo_antes


## Um acontecimento de cada tipo: avisa, acontece e volta; o que machuca só machuca depois do aviso.
func _acontecimentos_da_fase() -> void:
	_teste_atual = "acontecimentos"
	var jogo := _novo_jogo(1)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	var j := jogo.jogador
	j.atributos.regeneracao = 0.0
	var a := jogo.pista.recheio.acontecimentos
	verificar(Acontecimentos.INTERVALO == Vector2(20, 40), "Um acontecimento a cada 20 a 40 s")
	for item in a.lista:
		if float(item["dano"]) <= 0.0:
			a.disparar(item)
			continue
		j.global_position = (item["no"] as Node3D).global_position + Vector3(0, 0.2, 0.6)
		j.velocity = Vector3.ZERO
		j._invencivel_ate = 0.0
		j.vida = j.atributos.vida_maxima
		a.disparar(item)
		await _esperar(Acontecimentos.AVISO * 0.6)
		verificar(j.vida >= j.atributos.vida_maxima - 0.01, "%s: o aviso não machuca" % item["nome"])
		await _esperar(Acontecimentos.AVISO)
	verificar(a.total >= a.lista.size(), "Todos dispararam")
	# Coisas que quebram: passar por cima quebra e conta.
	var q := jogo.pista.recheio.quebraveis
	var antes := q.quebrados
	var ponto: Vector3 = q.pontos()[0]
	j.global_position = ponto + Vector3(0, 0.1, 0)
	j.velocity = Vector3(5, 0, 0)
	await _esperar(0.4)
	verificar(q.quebrados > antes, "O skate quebra o que está no caminho")
	jogo.queue_free()
	await _esperar(0.3)


func _entrada_da_fase() -> void:
	_teste_atual = "entrada_da_fase"
	EntradaDaFase.ativa = true
	for caso: Array in [[0, "inteira"], [3, "pulada"], [2, "reduzida"]]:
		Configuracoes.reduzir_efeitos = caso[1] == "reduzida"
		var jogo := _novo_jogo(caso[0])
		var hud := jogo.get_node("Interface/HUD") as HUD
		var entrada := jogo.entrada
		verificar(entrada != null and raiz.get_tree().paused, "A entrada segura o jogo")
		if entrada == null:
			continue
		verificar(not hud.visible, "Sem HUD durante a entrada")
		var nome := jogo.find_child("NomeDaFase", true, false) as NomeDaFase
		if nome.estilo == NomeDaFase.Estilo.MURO:
			verificar(nome.find_children("*", "Label3D", true, false).is_empty() and nome.find_children("Pixo_bomb*", "Decal", true, false).size() == 1, "O nome é tinta no muro")
		else:
			verificar(nome != null and nome.find_children("*", "Label3D", true, false).size() == 2, "O nome é um objeto 3D só com número e nome")
		verificar(is_equal_approx(entrada.duracao(), {"inteira": 3.05, "pulada": 3.05, "reduzida": 1.9}[caso[1]]), "Duração da entrada (%.2f s)" % entrada.duracao())
		await _esperar(0.5)
		verificar_igual(jogo.tempo, 0.0, "Relógio parado")
		verificar_igual(jogo.inimigos.quantidade_viva(), 0, "Nenhum zumbi antes da hora")
		var lugar := jogo.jogador.global_position
		if caso[1] == "pulada":
			var tecla := InputEventKey.new()
			tecla.keycode = KEY_ESCAPE
			tecla.physical_keycode = KEY_ESCAPE
			tecla.pressed = true
			raiz.get_viewport().push_input(tecla)
			verificar(entrada.pulada, "Qualquer tecla pula")
		var ultima := Transform3D.IDENTITY
		var maior_salto := 0.0
		var inicio := Time.get_ticks_msec()
		var fov := 0.0
		while is_instance_valid(entrada) and not entrada._acabou and Time.get_ticks_msec() - inicio < 8000:
			ultima = entrada.camera.global_transform
			fov = entrada.camera.fov
			await raiz.get_tree().process_frame
		var c := jogo.jogador.camera.camera
		maior_salto = ultima.origin.distance_to(c.global_position)
		verificar(maior_salto < 0.6, "%s: a câmera pousa na do jogador (%.2f m)" % [caso[1], maior_salto])
		verificar(ultima.basis.z.angle_to(c.global_basis.z) < 0.06, "%s: olhando para o mesmo lado" % caso[1])
		verificar(absf(fov - c.fov) < 2.0, "%s: mesma abertura (%.1f e %.1f)" % [caso[1], fov, c.fov])
		if caso[1] == "pulada":
			verificar(Time.get_ticks_msec() - inicio < 900, "O pulo é rápido")
			verificar(not jogo.menu_pausa.visible, "A tecla do pulo não abre a pausa")
		await raiz.get_tree().process_frame
		await raiz.get_tree().process_frame
		verificar(c.current and hud.visible and not raiz.get_tree().paused, "Depois dela: câmera do jogador, HUD e jogo andando")
		verificar(jogo.jogador.global_position.distance_to(lugar) < 0.5, "O skatista não saiu do lugar")
		verificar(hud.find_child("Cartao", true, false) == null and not "_cartao" in hud, "O painel antigo da entrada não existe mais")
		await _esperar(0.4)
		verificar(jogo.tempo > 0.0, "O relógio anda depois da entrada")
		jogo.queue_free()
		await _esperar(0.3)
	Configuracoes.reduzir_efeitos = false
	# Pista bônus: um plano só, 1,5 s.
	Corrida.nova_corrida("bode")
	Corrida.entrar_no("corrimao_sem_fim")
	var bonus := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(bonus)
	verificar(bonus.entrada != null and bonus.entrada.duracao() < 1.6, "Entrada curta na pista bônus")
	verificar(bonus.bonus == null, "O bônus espera a entrada")
	await _esperar(2.2)
	verificar(bonus.entrada == null and bonus.bonus != null, "Depois dela o bônus começa")
	bonus.queue_free()
	EntradaDaFase.ativa = false
	await _esperar(0.3)


## A pausa mostra as metas de pontos (que saíram da entrada da fase).
func _metas_na_pausa() -> void:
	_teste_atual = "metas_na_pausa"
	var jogo := _novo_jogo(1)
	await _esperar(0.6)
	jogo.menu_pausa.abrir()
	await _esperar(0.5)
	var achou := false
	var meta := MenuDePausa._metas_curtas(jogo.fase.metas_de_pontos)
	for rotulo: Label in jogo.menu_pausa.find_children("*", "Label", true, false):
		achou = achou or rotulo.text.contains(meta)
	verificar(achou, "A pausa mostra as metas (%s)" % meta)
	for i in BancoDeDados.total_de_fases():
		var rotulo_da_meta := jogo.menu_pausa.find_children("*", "Label", true, false).filter(func(r: Label) -> bool: return r.text.contains(meta))[0] as Label
		var texto := MenuDePausa._metas_curtas(BancoDeDados.fase(i).metas_de_pontos)
		var largura := rotulo_da_meta.get_theme_font("font").get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, rotulo_da_meta.get_theme_font_size("font_size")).x
		verificar(largura <= 300.0, "Metas da fase %d cabem na linha da pausa (%.0f)" % [i + 1, largura])
	verificar_igual(MenuDePausa._metas_curtas([15000, 40000, 80000]), "15 / 40 / 80 MIL", "Metas abaixo do milhão")
	verificar_igual(MenuDePausa._metas_curtas([490000, 1210000, 3000000]), "490 MIL / 1,21 / 3 MI", "Metas que passam do milhão")
	var relatorio := jogo.menu_pausa._relatorio
	verificar(relatorio.position.y + relatorio.get_parent().position.y + relatorio.size.y < MenuDePausa.TAMANHO_FOLHA.y, "O relatório cabe na folha")
	verificar(relatorio.size.x <= 440.0, "O relatório não passa da margem (%.0f)" % relatorio.size.x)
	jogo.menu_pausa.fechar()
	await _esperar(0.3)
	# Fase concluída no pior caso: todos os prêmios e avisos, e os botões continuam na tela.
	jogo.tela_fase_concluida.abrir({"nome": "Metrô Linha Final", "estrelas": 3, "estrelas_antes": 0, "tempo": 612.0, "metas": "★ 490.000   ★★ 1.210.000   ★★★ 3.000.000 pontos",
		"tempo_sufoco": 171.0, "saiu": false, "amanheceu": false, "latinhas_sufoco": 11599, "baus_sufoco": 6, "latinhas_perdidas": 3320, "secreta": true,
		"pontos_bonus": 1142500, "latinhas_bonus": 11120, "pontuacao": 11048210, "abates": 11233, "nivel": 144, "melhor_combo": 112, "ultima_fase": false, "indice": 2, "ciclo": 0})
	await _esperar(0.5)
	var tela := Rect2(Vector2.ZERO, jogo.tela_fase_concluida.size)
	for peca: Control in jogo.tela_fase_concluida.find_children("*", "Button", true, false) + jogo.tela_fase_concluida.find_children("*", "CartaoDeNumero", true, false):
		verificar(tela.encloses(peca.get_global_rect()), "%s dentro da tela na fase concluída (%s)" % [peca.get_class(), peca.get_global_rect()])
	raiz.get_tree().paused = false
	jogo.queue_free()
	await _esperar(0.3)


func _partida_robo_1() -> void:
	await _partida_inteira(0)


func _partida_robo_2() -> void:
	await _partida_inteira(1)


func _partida_robo_3() -> void:
	await _partida_inteira(2)


func _partida_robo_4() -> void:
	await _partida_inteira(3)


func _partida_robo_5() -> void:
	await _partida_inteira(4)


func _partida_robo_6() -> void:
	await _partida_inteira(5)


## Fase inteira com o robô: hordas, minichefe, chefe, Sufoco e amanhecer, acelerada. O relógio
## salta os trechos iguais; o chefe entra com pouca vida (o combate longo é medido na régua).
func _partida_inteira(indice: int) -> void:
	_teste_atual = "partida_na_fase_%d" % (indice + 1)
	var robo := PartidaSimulada.new()
	raiz.add_child(robo)
	robo.limite = 1.0e9
	Engine.physics_ticks_per_second = 30
	Engine.max_physics_steps_per_frame = 64
	Engine.time_scale = 10.0
	# ferramentas/qa/partidas.sh troca o skatista, a dificuldade e o ciclo.
	if OS.has_environment("DIFICULDADE"):
		Salvamento.dados["dificuldade"] = OS.get_environment("DIFICULDADE")
	var quem := OS.get_environment("PERSONAGEM") if OS.has_environment("PERSONAGEM") else "bode"
	robo.iniciar(indice, {}, 12 + indice * 4, quem, int(OS.get_environment("CICLO")))
	if OS.has_environment("PERSONAGEM"):
		verificar_igual("%s %s %d" % [Corrida.personagem_id, Corrida.dificuldade_id, Corrida.ciclo], "%s %s %s" % [quem, OS.get_environment("DIFICULDADE"), OS.get_environment("CICLO")], "Partida certa")
	var jogo := robo.jogo
	await _ate_que(func() -> bool: return jogo.tempo > 28.0, 25.0)
	verificar(int(robo.medidas["abates"]) > 5, "O robô derruba zumbis (%d)" % robo.medidas["abates"])
	jogo.tempo = maxf(jogo.tempo, jogo.fase.duracao * jogo.fase.fracao_minichefe - 1.0)
	await _ate_que(func() -> bool: return not jogo.chefes.chefes_vivos.is_empty(), 10.0)
	verificar(not jogo.chefes.chefes_vivos.is_empty(), "O minichefe aparece")
	var perto := INF
	for i in 100:
		await _esperar(0.05)
		for c in jogo.chefes.chefes_vivos:
			if is_instance_valid(c):
				perto = minf(perto, FuncoesAuxiliares.distancia_horizontal(c.global_position, jogo.jogador.global_position))
	verificar(perto < 9.0, "O minichefe chega perto do skatista (%.1f m)" % perto)
	jogo.tempo = jogo.fase.duracao - 0.5
	await _ate_que(func() -> bool: return jogo.etapa == GerenciadorDeFases.Etapa.CHEFE, 10.0)
	verificar(jogo.etapa == GerenciadorDeFases.Etapa.CHEFE, "O chefe é chamado")
	var fim_do_chefe := Time.get_ticks_msec() + 80000
	while not jogo.chefes.chefe_final_morto and Time.get_ticks_msec() < fim_do_chefe:
		for c in jogo.chefes.chefes_vivos:
			if is_instance_valid(c) and not c.invulneravel:
				c.vida = minf(c.vida, c.vida_maxima * 0.02)
		await raiz.get_tree().process_frame
	verificar(jogo.chefes.chefe_final_morto, "O robô derruba o chefe")
	await _ate_que(func() -> bool: return jogo.etapa == GerenciadorDeFases.Etapa.SUFOCO, 12.0)
	verificar(jogo.etapa == GerenciadorDeFases.Etapa.SUFOCO, "Vem o Sufoco")
	jogo.tempo_sufoco = GerenciadorDeFases.DURACAO_SUFOCO - 6.0
	await _ate_que(func() -> bool: return jogo.saida_do_sufoco != null or jogo.tela_fase_concluida.visible, 10.0)
	if jogo.saida_do_sufoco:
		var centro := Vector3(jogo._arena.x, 0.0, jogo._arena.z)
		verificar(jogo._aberto_para_o_portao(jogo.saida_do_sufoco.global_position, centro), "O portão do Sufoco abre num lugar plano e livre (%s)" % jogo.saida_do_sufoco.global_position)
	await _ate_que(func() -> bool: return jogo.tela_fase_concluida.visible, 30.0)
	verificar(jogo.tela_fase_concluida.visible, "Amanhece e a fase termina")
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	Engine.max_physics_steps_per_frame = 8
	raiz.get_tree().paused = false
	robo.queue_free()
	await _esperar(0.3)


## Espera a condição por até `limite` segundos reais.
func _ate_que(condicao: Callable, limite: float) -> void:
	var fim := Time.get_ticks_msec() + int(limite * 1000.0)
	while not condicao.call() and Time.get_ticks_msec() < fim:
		await raiz.get_tree().process_frame


# --- v6.1: a vitória vale na queda do chefe -----------------------------------------------------------------
func _vitoria_na_queda_1() -> void:
	await _vitoria_na_queda(0)


func _vitoria_na_queda_2() -> void:
	await _vitoria_na_queda(1)


func _vitoria_na_queda_3() -> void:
	await _vitoria_na_queda(2)


func _vitoria_na_queda_4() -> void:
	await _vitoria_na_queda(3)


func _vitoria_na_queda_5() -> void:
	await _vitoria_na_queda(4)


func _vitoria_na_queda_6() -> void:
	await _vitoria_na_queda(5)


func _vitoria_na_queda(indice: int) -> void:
	_teste_atual = "vitoria_na_queda"
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["tutorial_concluido"] = true
	Corrida.nova_corrida("bode")
	for i in indice:
		Corrida.entrar_no(MapaDaCorrida.no_da_fase(i))
		Corrida.concluir_no({})
	var id := MapaDaCorrida.no_da_fase(indice)
	var ultima := indice == BancoDeDados.total_de_fases() - 1
	Corrida.entrar_no(id)
	var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	await _esperar(1.0)
	var corridas_antes := int(Salvamento.estatistica("fases_concluidas"))
	var chefes_antes := int(Salvamento.estatistica("chefes"))
	jogo.pontuacao.pontos += jogo.fase.metas_de_pontos[0] + 1000
	Corrida.pontuacao = jogo.pontuacao.pontos
	jogo._minichefe_chamado = true
	jogo.tempo = jogo.fase.duracao + 0.1
	var chefe := await _chefe_vulneravel()
	verificar(chefe != null, "O chefe da fase %d chega" % (indice + 1))
	if chefe == null:
		jogo.free()
		return
	verificar(not Corrida.nos_concluidos.has(id), "Antes do chefe cair a fase não está vencida")
	chefe.vida = 1.0
	chefe.vestir_forma(9)  # a última: um golpe não pula forma
	chefe.receber_dano(chefe.vida_maxima * 3.0, {"tipo": "manobra", "classe": 5})
	await _ate_que(func() -> bool: return jogo.vencida, 3.0)
	verificar(jogo.vencida and Corrida.nos_concluidos.has(id), "A fase é vencida na queda do chefe")
	verificar(Salvamento.fase_vencida(id), "fases_vencidas guarda %s na hora" % id)
	verificar_igual(Salvamento.cutscene_pendente(), CatalogoDeCutscenes.depois_da_fase(id), "A cutscene de ligação fica pendente")
	verificar(Salvamento.estrelas_da_fase(id) >= 1, "As estrelas valem na hora")
	verificar_igual(Corrida.latinhas_transferidas, Corrida.latinhas_coletadas, "As latinhas da vitória já foram para o saldo")
	verificar_igual(Corrida.ciclo, 0, "O ciclo não muda no meio do Sufoco")
	_conferir_volta(id, ultima, "logo depois da queda")
	var estrelas_no_chefe := Corrida.estrelas_total
	var latinhas_no_chefe := Corrida.latinhas_coletadas
	var vencedor: int = jogo._pago["latinhas"]
	await _esperar_sufoco(jogo)
	verificar(jogo.etapa == GerenciadorDeFases.Etapa.SUFOCO, "O Sufoco vem depois")
	jogo.ondas.ativo = false
	jogo.inimigos.limpar_todos(false)
	jogo.jogador.esquivar(60.0)
	await _esperar(0.5)
	_conferir_volta(id, ultima, "no meio do Sufoco")
	# O Sufoco rende mais estrelas: paga só a diferença.
	jogo.pontuacao.pontos += 5000000
	Corrida.pontuacao = jogo.pontuacao.pontos
	jogo.tempo_sufoco = GerenciadorDeFases.DURACAO_SUFOCO - 0.2
	await _ate_que(func() -> bool: return jogo.encerrada, 4.0)
	_conferir_volta(id, ultima, "com o Sufoco acabando")
	await _ate_que(func() -> bool:
		if jogo.tela_melhorias.visible:
			jogo.tela_melhorias._escolher(0)
		return jogo.tela_fase_concluida.visible, 14.0)
	verificar(jogo.tela_fase_concluida.visible, "O resultado aparece")
	var bal := BancoDeDados.balanceamento()
	verificar_igual(int(jogo._resultado["estrelas"]), 3, "O Sufoco levou às três estrelas")
	verificar_igual(Corrida.estrelas_total, 3, "As estrelas da corrida contam a fase uma vez (eram %d)" % estrelas_no_chefe)
	var esperado := int((jogo.fase.recompensa_base + bal.latinhas_fase_concluida + 3 * bal.latinhas_por_estrela) * Corrida.dificuldade().mult_latinhas)
	verificar(absi(int(jogo._resultado["latinhas_bonus"]) - esperado) <= 2, "A vitória paga %d latinhas, uma vez só (pagou %d, %d na queda)" % [esperado, int(jogo._resultado["latinhas_bonus"]), vencedor])
	verificar(Corrida.latinhas_coletadas > latinhas_no_chefe, "O Sufoco soma por cima")
	verificar_igual(Corrida.latinhas_transferidas, Corrida.latinhas_coletadas, "Tudo foi para o saldo")
	verificar_igual(int(Salvamento.estatistica("fases_concluidas")), corridas_antes + 1, "fases_concluidas sobe uma vez")
	verificar_igual(int(Salvamento.estatistica("chefes")), chefes_antes + 1, "chefes sobe uma vez")
	verificar_igual(Corrida.fases_concluidas, 1, "A corrida conta a fase uma vez")
	verificar_igual(Corrida.historico_fases.size(), 1, "O histórico guarda a fase uma vez")
	verificar_igual(int(Salvamento.estatistica("vitorias")), 1 if ultima else 0, "A vitória da corrida só conta na última fase")
	verificar_igual(Corrida.ciclo, 1 if ultima else 0, "O ciclo fecha depois do Sufoco da última fase")
	if indice == 0:
		verificar(Corrida.saidas_secretas.has("pista_velha"), "O amanhecer abre a saída secreta da Pista Velha")
	raiz.get_tree().paused = false
	jogo.free()
	await _esperar(0.2)
	# E o mapa mostra a ponte de verdade, com chão, mesmo que a cena dela nunca rode.
	if not ultima:
		verificar(Corrida.restaurar(Salvamento.corrida_salva()), "Continuar depois do resultado")
		var mapa := (load(Constantes.CENA_MAPA) as PackedScene).instantiate() as MapaMundi
		raiz.add_child(mapa)
		mapa.set_process(false)
		var seguinte := MapaDaCorrida.no_da_fase(indice + 1)
		var chave := "%s>%s" % [id, seguinte]
		verificar(not mapa.relevo.fechado(chave), "A ponte %s tem chão antes mesmo da cena" % chave)
		mapa.skatista.colocar(mapa.ilhas[id].no_mapa(mapa.ilhas[id].chegada), PI)
		verificar(_seguir_no_mapa(mapa, mapa.ilhas[seguinte].no_mapa(mapa.ilhas[seguinte].chegada)), "Atravessa rolando até %s" % seguinte)
		mapa.set_process(true)
		await _ate_que(func() -> bool: return not mapa.em_cena(), 6.0)
		verificar(not mapa.em_cena(), "A cena da ponte sempre acaba")
		var ligacao: LigacaoDoMapa = mapa.ligacoes[chave]
		verificar(ligacao.aberta and not ligacao._barreiras.visible and ligacao._tramos.all(func(n: Node3D) -> bool: return n.visible), "A ponte fica inteira e sem barreira")
		mapa.free()
	Salvamento.dados = Salvamento._dados_padrao()
	await _esperar(0.1)


## Se o jogo fechasse agora: o que está gravado devolve a fase vencida, e o ciclo fecha uma vez só.
func _conferir_volta(id: String, ultima: bool, quando: String) -> void:
	var aqui := Corrida.serializar()
	var no_em_jogo := Corrida.no_em_jogo
	var estatisticas: Dictionary = Salvamento.dados["estatisticas"].duplicate()
	var salva: Dictionary = JSON.parse_string(JSON.stringify(Salvamento.corrida_salva()))
	verificar(Corrida.restaurar(salva), "Há corrida para continuar %s" % quando)
	verificar(Corrida.nos_concluidos.has(id), "Fechar %s não perde a fase" % quando)
	verificar_igual(Corrida.fechar_ciclo(), ultima, "Continuar %s: o ciclo só fecha no Marco Zero" % quando)
	verificar(not Corrida.fechar_ciclo(), "O ciclo não fecha duas vezes")
	if not ultima:
		verificar(MapaDaCorrida.alcancaveis().has(MapaDaCorrida.no_da_fase(MapaDaCorrida.indice_da_fase(id) + 1)), "Continuar %s abre a fase seguinte" % quando)
	Corrida.restaurar(aqui)
	Corrida.no_em_jogo = no_em_jogo
	Salvamento.dados["estatisticas"] = estatisticas


## JOGAR com uma corrida andando: a loja abre em CONTINUAR e a outra só começa depois de perguntar.
func _jogar_com_corrida_salva() -> void:
	_teste_atual = "jogar_com_corrida_salva"
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["primeira_corrida_feita"] = true
	Corrida.nova_corrida("bode")
	Corrida.concluir_no({})
	Corrida.pontuacao = 777
	Corrida.salvar_checkpoint()
	Salvamento.guardar_cutscene_pendente("ligacao_pista_velha")
	var foi := []
	Cenas.desvio = func(c: String) -> void: foi.append(c)
	var loja := _abrir_loja()
	await _esperar(0.6)
	var menu := loja.find_children("*", "MenuPrincipal", true, false)[0] as MenuPrincipal
	verificar_igual(menu._ponto_atual, "continuar", "Com corrida salva, a loja abre em CONTINUAR")
	menu._ativar("jogar")
	await _esperar(0.3)
	verificar(menu._sobreposicao is AvisoDeCorridaAberta and not menu._selecao.visible, "JOGAR pergunta antes de fechar a corrida")
	verificar(Salvamento.tem_corrida_salva(), "Perguntar não apaga nada")
	var foco := raiz.get_viewport().gui_get_focus_owner() as Button
	verificar(foco != null and foco.text == "CONTINUAR A CORRIDA", "O foco nasce em continuar")
	(menu._sobreposicao as AvisoDeCorridaAberta).queue_free()
	await _esperar(0.2)
	verificar(menu._sobreposicao == null and menu._principal.visible, "Esc volta para a loja")
	menu._ativar("jogar")
	await _esperar(0.2)
	menu._sobreposicao._escolher(menu._sobreposicao.nova_pedida)
	await _esperar(0.3)
	verificar(menu._selecao.visible and Salvamento.tem_corrida_salva(), "Começar do zero abre a seleção, e a corrida ainda existe")
	menu._iniciar_corrida()
	menu._trocar_de_cena()
	verificar(Corrida.nos_concluidos.is_empty() and Corrida.pontuacao == 0, "Aí sim a corrida é nova")
	verificar_igual(int(Salvamento.recordes()[0]["pontos"]), 777, "A corrida trocada entra no ranking")
	verificar_igual(Salvamento.cutscene_pendente(), "", "A ligação da ponte que fechou não toca fora de hora")
	verificar_igual(foi[-1], Constantes.CENA_MAPA, "E vai para o mapa")
	loja.queue_free()
	Cenas.desvio = Callable()
	await _esperar(0.3)
	# A vitória perdida na 6.0 volta sozinha.
	var perdido := {"versao": 6, "cutscene_pendente": "ligacao_metro", "fases_vencidas": ["pista_velha", "pizzaria", "metro"],
		"corrida_salva": {"nos_concluidos": [], "no_do_mapa": "pista_velha"}}
	Salvamento.migrar(perdido)
	verificar_igual(perdido["corrida_salva"]["nos_concluidos"], ["pista_velha", "pizzaria", "metro"], "A corrida apagada recebe as fases de volta")
	perdido["corrida_salva"]["nos_concluidos"] = []
	Salvamento.migrar(perdido)
	verificar_igual(perdido["corrida_salva"]["nos_concluidos"], [], "A recuperação roda uma vez só")
	var normal := {"versao": 6, "cutscene_pendente": "", "fases_vencidas": ["pista_velha"], "corrida_salva": {"nos_concluidos": []}}
	Salvamento.migrar(normal)
	verificar_igual(normal["corrida_salva"]["nos_concluidos"], [], "Corrida nova de verdade não ganha fase")
	Salvamento.dados = Salvamento._dados_padrao()


# --- v6.1: ninguém foge da arena --------------------------------------------------------------------------------
func _fuga_da_arena_1a() -> void:
	await _fuga_da_arena(0, "", 101)


func _fuga_da_arena_1b() -> void:
	await _fuga_da_arena(0, "", 202)


func _fuga_da_arena_1c() -> void:
	await _fuga_da_arena(0, "", 303)


func _fuga_da_arena_2a() -> void:
	await _fuga_da_arena(1, "", 101)


func _fuga_da_arena_2b() -> void:
	await _fuga_da_arena(1, "", 202)


func _fuga_da_arena_2c() -> void:
	await _fuga_da_arena(1, "", 303)


func _fuga_da_arena_3a() -> void:
	await _fuga_da_arena(2, "", 101)


func _fuga_da_arena_3b() -> void:
	await _fuga_da_arena(2, "", 202)


func _fuga_da_arena_3c() -> void:
	await _fuga_da_arena(2, "", 303)


func _fuga_da_arena_4a() -> void:
	await _fuga_da_arena(3, "", 101)


func _fuga_da_arena_4b() -> void:
	await _fuga_da_arena(3, "", 202)


func _fuga_da_arena_4c() -> void:
	await _fuga_da_arena(3, "", 303)


func _fuga_da_arena_5a() -> void:
	await _fuga_da_arena(4, "", 101)


func _fuga_da_arena_5b() -> void:
	await _fuga_da_arena(4, "", 202)


func _fuga_da_arena_5c() -> void:
	await _fuga_da_arena(4, "", 303)


func _fuga_da_arena_6a() -> void:
	await _fuga_da_arena(5, "", 101)


func _fuga_da_arena_6b() -> void:
	await _fuga_da_arena(5, "", 202)


func _fuga_da_arena_6c() -> void:
	await _fuga_da_arena(5, "", 303)


func _fuga_da_revanche_a() -> void:
	await _fuga_da_arena(4, "revanche_do_rei", 101)


func _fuga_da_revanche_b() -> void:
	await _fuga_da_arena(4, "revanche_do_rei", 202)


func _fuga_da_revanche_c() -> void:
	await _fuga_da_arena(4, "revanche_do_rei", 303)


## 20 arenas sorteadas (60 somando os três cenários de cada fase), um minuto de jogo em cada, com o robô tentando sair.
func _fuga_da_arena(indice: int, bonus: String, semente: int) -> void:
	_teste_atual = "fuga_da_arena"
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = semente
	Corrida.nova_corrida("bode")
	Corrida.indice_fase = indice
	Corrida.bonus_atual = bonus
	var jogo := (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	raiz.add_child(jogo)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	jogo.ondas.process_mode = Node.PROCESS_MODE_DISABLED
	jogo.set_process(false)
	jogo.inimigos.limpar_todos(false)
	if jogo.patrulha:
		jogo.patrulha.process_mode = Node.PROCESS_MODE_DISABLED
	for c in jogo.chefes.chefes_vivos.duplicate():
		c.free()
	jogo.chefes.chefes_vivos.clear()
	for a in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_ARENA):
		a.free()
	if jogo.bonus:
		jogo.bonus.process_mode = Node.PROCESS_MODE_DISABLED
	Corrimao.sortear_zumbis = false
	var j := jogo.jogador
	var robo := EnsaioDeArena.new(jogo, semente)
	var antes := [Engine.physics_ticks_per_second, Engine.max_physics_steps_per_frame, Engine.time_scale]
	Engine.time_scale = 60.0
	Engine.physics_ticks_per_second = 3600
	Engine.max_physics_steps_per_frame = 400
	var area := jogo.pista.limites.grow(-22.0)
	var tempos := PackedFloat32Array()
	var sem_dois := 0
	var fora_do_mapa := 0.0
	var devolvidos := 0
	for i in 20:
		var meio := jogo.inimigos.ponto_navegavel(Vector3(sorteio.randf_range(area.position.x, area.end.x), 0.5, sorteio.randf_range(area.position.y, area.end.y)))
		var chefe := jogo.inimigos.ponto_navegavel(meio + Vector3.RIGHT.rotated(Vector3.UP, sorteio.randf() * TAU) * sorteio.randf_range(13.0, 18.0))
		j.skate.estado = ControladorDoSkate.EstadoSkate.ROLANDO
		j.global_position = meio + Vector3(0, 0.1, 0)
		j.velocity = Vector3.ZERO
		var arena := ArenaDoChefe.new()
		arena.process_mode = Node.PROCESS_MODE_PAUSABLE
		jogo.add_child(arena)
		if i % 2 == 1:
			# Metade num lugar qualquer, sem escolher: é onde sobra corrimão atravessando a cerca.
			arena.lugar = LugarDaArena.new()
			arena.lugar.centro = Vector3((meio.x + chefe.x) * 0.5, meio.y, (meio.z + chefe.z) * 0.5)
			arena.lugar.raio = 18.0 + (i % 3) * 4.0
		arena.montar(meio, chefe)
		if i % 2 == 0:
			tempos.append(arena.lugar.tempo_ms)
			if arena.lugar.inteiros < 2:
				sem_dois += 1
			fora_do_mapa = maxf(fora_do_mapa, arena.lugar.para_fora)
		verificar(arena.dentro(meio) and arena.dentro(chefe), "Fase %d: jogador e chefe dentro da arena %d" % [indice + 1, i])
		for t: Trilho in arena._limitados:
			for pedaco in t.trechos:
				for p: float in [pedaco.x, pedaco.y]:
					verificar(FuncoesAuxiliares.distancia_horizontal(t.ponto_em(p), arena.centro) <= arena.raio - 0.8, "Trilho cortado acaba antes da cerca")
		robo.trocar_de_arena(arena)
		for quadro in 3600:
			await raiz.get_tree().physics_frame
			# Nada de carta parando o jogo no meio da fuga.
			while raiz.get_tree().paused:
				if jogo.tela_melhorias.visible:
					jogo.tela_melhorias._escolher(0)
				else:
					raiz.get_tree().paused = false
				await raiz.get_tree().process_frame
			# A câmera lenta do jogo devolve o tempo para 1.
			Engine.time_scale = 60.0
			# No talo, sempre (carta escolhida recalcula tudo).
			j.vida = 1.0e6
			j.atributos.velocidade_maxima = 1.7
			j.atributos.impulso_pulo = 1.6
			robo.passo(1.0 / 60.0)
		devolvidos += arena.devolvidos
		arena.abrir()
		verificar(raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS).all(func(t: Trilho) -> bool: return t.trechos.is_empty() and not t.interditado), "A arena abriu: todo trilho vale inteiro de novo")
		arena.free()
	Engine.physics_ticks_per_second = antes[0]
	Engine.max_physics_steps_per_frame = antes[1]
	Engine.time_scale = antes[2]
	PistaDeEnsaio.soltar_teclas()
	Corrimao.sortear_zumbis = true
	verificar(j.tempo > 20 * 58.0, "Fase %d: o robô jogou os 20 minutos (%.0f s)" % [indice + 1, j.tempo])
	verificar_igual(robo.fugas, 0, "Fase %d %s: ninguém foge da arena (%s)" % [indice + 1, bonus, robo.tentativas])
	verificar(robo.pior > -1.2, "Fase %d: o robô chegou mesmo a encostar na cerca (%.1f m)" % [indice + 1, robo.pior])
	verificar_igual(robo.passou_do_corte, 0, "Fase %d: ninguém desliza além do corte" % (indice + 1))
	verificar(devolvidos < 40, "Fase %d: o vigia é exceção, não rotina (%d devoluções em 20 minutos)" % [indice + 1, devolvidos])
	verificar(fora_do_mapa < 9.0, "Fase %d: a arena não sobe para fora do mapa (%.1f m)" % [indice + 1, fora_do_mapa])
	tempos.sort()
	print("  arena fase %d %s: %d escolhidas, mediana %.1f ms, pior %.1f ms, %d sem dois trilhos inteiros, %d devoluções, cortes %s, %d grinds, %.0f s de jogo, mais longe %.2f m, tentativas %s" % [indice + 1, bonus, tempos.size(),
		tempos[tempos.size() / 2], tempos[-1], sem_dois, devolvidos, robo.cortes_no_sentido, robo.grinds, j.tempo, robo.pior, robo.tentativas])
	jogo.free()
	await _esperar(0.1)


func _arena_de_verdade_1() -> void:
	await _arena_de_verdade([0, 1])


func _arena_de_verdade_2() -> void:
	await _arena_de_verdade([2, 3])


func _arena_de_verdade_3() -> void:
	await _arena_de_verdade([4, 5])


## Com o chefe de verdade atacando nas duas metades da vida: ele também não sai, e os zumbis entram.
func _arena_de_verdade(fases: Array) -> void:
	_teste_atual = "arena_de_verdade"
	for indice: int in fases:
		var jogo := _novo_jogo(indice)
		await _esperar(0.8)
		jogo.ondas.ativo = false
		jogo.inimigos.limpar_todos(false)
		jogo.jogador.atributos.reducao_dano = 1.0
		jogo.jogador.vida = 1.0e6
		jogo._minichefe_chamado = true
		jogo.tempo = jogo.fase.duracao + 0.1
		var chefe := await _chefe_vulneravel()
		await _ate_que(func() -> bool: return raiz.get_tree().get_first_node_in_group(Constantes.GRUPO_ARENA) != null, 3.0)
		var arena := raiz.get_tree().get_first_node_in_group(Constantes.GRUPO_ARENA) as ArenaDoChefe
		verificar(chefe != null and arena != null, "Fase %d: chefe e arena" % (indice + 1))
		if chefe == null or arena == null:
			jogo.free()
			continue
		var fora := jogo.inimigos.gerar(BancoDeDados.inimigo(&"comum"), jogo.inimigos.ponto_navegavel(arena.centro + Vector3(arena.raio + 3.0, 0, 0)))
		if fora:
			fora.ia.alertar()
		var entrou := [false]
		var saiu := 0
		Engine.time_scale = 6.0
		Engine.physics_ticks_per_second = 360
		Engine.max_physics_steps_per_frame = 64
		for quadro in 60 * 50:
			if quadro == 60 * 22:
				chefe.vida = chefe.vida_maxima * 0.4
			chefe.vida = maxf(chefe.vida, chefe.vida_maxima * 0.3)
			await raiz.get_tree().physics_frame
			if not chefe.esta_vivo():
				break
			if not arena.dentro(chefe.global_position) or not arena.dentro(jogo.jogador.global_position):
				saiu += 1
			if fora and fora.esta_vivo() and arena.dentro(fora.global_position):
				entrou[0] = true
			if jogo.tela_melhorias.visible:
				jogo.tela_melhorias._escolher(0)
		Engine.time_scale = 1.0
		Engine.physics_ticks_per_second = 60
		Engine.max_physics_steps_per_frame = 8
		verificar_igual(saiu, 0, "Fase %d: %s e o skatista ficam dentro o tempo todo" % [indice + 1, chefe.dados.nome])
		verificar(entrou[0], "Fase %d: zumbi de fora pula a cerca" % (indice + 1))
		print("  arena de verdade %d: %s, %d devoluções" % [indice + 1, chefe.dados.nome, arena.devolvidos])
		raiz.get_tree().paused = false
		jogo.free()
		await _esperar(0.1)


# --- Shapes da 6.1 -------------------------------------------------------------------------------------------
## Cada efeito de shape provocado na fase de verdade: age, não passa do orçamento e some ao trocar de shape.
func _efeitos_dos_shapes() -> void:
	_teste_atual = "integracao_efeitos_dos_shapes"
	Salvamento.dados = Salvamento._dados_padrao()
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	var j := jogo.jogador
	jogo.ondas.ativo = false
	jogo.recompensas.process_mode = Node.PROCESS_MODE_DISABLED
	jogo.inimigos.limpar_todos(true)
	var e := j.shape
	var tanque := BancoDeDados.inimigo(&"tanque")
	var forte := BancoDeDados.manobras().filter(func(m: DadosDaManobra) -> bool: return m.classe == 5 and m.tipo == DadosDaManobra.Tipo.AEREA)[0] as DadosDaManobra
	var vistos := {}
	for c: DadosDoComponente in BancoDeDados.componentes():
		if c.efeito == "" or vistos.has(c.efeito):
			continue
		vistos[c.efeito] = true
		e.equipar(c)
		e.usos = 0
		e.dano_do_shape = 0.0
		e.dano_do_skatista = 100000.0
		j.vida = j.atributos.vida_maxima
		var alvo := jogo.inimigos.gerar(tanque, j.global_position + j.direcao_frente() * 1.6, false, 50.0, 0.0)
		await _esperar(0.1)
		var vida := alvo.vida
		seed(3)
		for vez in 30:
			e._recarga = 0.0
			e._combo_antes = 0
			Eventos.combo_atualizado.emit(int(c.efeito_valores.get("combo", 6.0)), 1.0, PackedStringArray(), 0)
			e._recarga = 0.0
			Eventos.manobra_executada.emit(forte, 40.0, 0, false)
			e._recarga = 0.0
			e._ao_aterrissar(1.2, 3.0)
			e._abates = 24
			Eventos.inimigo_morto.emit(j.global_position, tanque, false)
			e._recarga = 0.0
			e._chamar("corrimao")
			e._chamar("derrapada")
			if e.usos > 0 and vez > 3:
				break
		verificar(e.usos > 0, "%s (%s) agiu" % [c.nome, c.efeito])
		if c.efeito in ["peixe", "fenda", "fantasma", "mordida", "badalada", "dentada", "descarga", "agarrao", "corrente", "orbita", "efervescer", "encarada"]:
			await _ate_que(func() -> bool: return alvo.vida < vida, 2.0)
			verificar(alvo.vida < vida, "%s feriu o zumbi do lado" % c.nome)
		if c.efeito in ["gelo", "gosma"]:
			verificar(e._pocas.any(func(p: Dictionary) -> bool: return p["resta"] > 0.0), "%s deixou poça" % c.nome)
			await _esperar(0.6)
			verificar(alvo._pressa_tempo > 0.0 or alvo.atordoado > 0.0 or alvo.repulsao.length() > 0.1 or FuncoesAuxiliares.distancia_horizontal(alvo.global_position, j.global_position) > c.efeito_valores["raio"], "%s: a poça pega o zumbi" % c.nome)
		if c.efeito == "brasa":
			verificar(alvo._queimadura_tempo > 0.0, "Lava queima quem está perto do corrimão")
		# Sem orçamento: nada de dano além do limite.
		e.dano_do_skatista = 1000.0
		e.dano_do_shape = 80.0
		for vez in 6:
			e._ferir(alvo, 500.0)
		verificar(e.dano_do_shape <= 84.0, "%s não passa de 8%% do dano do skatista (%.0f)" % [c.nome, e.dano_do_shape])
		jogo.inimigos.limpar_todos(true)
		# Trocou de shape: para de agir e as poças somem.
		e.equipar(BancoDeDados.componente(&"deck_basico"))
		var antes := e.usos
		Eventos.manobra_executada.emit(forte, 40.0, 0, false)
		e._ao_aterrissar(0.5, 3.0)
		verificar(e.usos == antes and not e._pocas.any(func(p: Dictionary) -> bool: return p["resta"] > 0.0), "%s some ao trocar" % c.nome)
	verificar(vistos.size() == EfeitosDoShape.EFEITOS.size(), "Todos os efeitos têm peça (%d)" % vistos.size())
	# Três peças com efeito: cada uma com a sua recarga, todas no mesmo orçamento de 8%.
	e.equipar_tudo(["deck_boca", "trucks_algema", "rodas_olho"].map(func(id: String) -> DadosDoComponente: return BancoDeDados.componente(StringName(id))))
	e.usos = 0
	e.dano_do_shape = 0.0
	e.dano_do_skatista = 1000.0
	var saco := jogo.inimigos.gerar(tanque, j.global_position + j.direcao_frente() * 1.6, false, 500.0, 0.0)
	await _esperar(0.1)
	for vez in 40:
		e._recarga = 0.0
		for p in e._pecas:
			p["recarga"] = 0.0
		e._combo_antes = 9
		Eventos.combo_atualizado.emit(10, 1.0, PackedStringArray(), 0)
		Eventos.manobra_executada.emit(forte, 400.0, 0, false)
	verificar(e.usos >= 100, "As três peças agem no mesmo combo (%d vezes)" % e.usos)
	verificar(is_instance_valid(saco) and e.dano_do_shape > 40.0, "O skate inteiro chega a usar o orçamento (%.0f)" % e.dano_do_shape)
	verificar(e.dano_do_shape <= 1000.0 * EfeitosDoShape.LIMITE + 0.5 * e.usos, "Um orçamento só para o skate inteiro (%.0f)" % e.dano_do_shape)
	randomize()
	jogo.free()
	await _esperar(0.1)


## Desafio fecha no meio da manobra: a fita vale na hora, o jogo não para, e duas nunca saem juntas.
func _fitas_na_fase() -> void:
	_teste_atual = "integracao_fitas_na_fase"
	Salvamento.dados = Salvamento._dados_padrao()
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	jogo.ondas.ativo = false
	var j := jogo.jogador
	var avisos: Array = []
	var ouvir := func(tipo: int, texto: String, d: Dictionary) -> void:
		if d.has("manobra"):
			avisos.append([tipo, texto])
	Eventos.aviso.connect(ouvir)
	var ollie := BancoDeDados.manobra(&"ollie")
	# Kickflip e Shove-it a um Ollie de sair ao mesmo tempo.
	Salvamento.dados["desafios"] = {"manobra:shove_it": 9, "manobra:kickflip": 14}
	j.combos.contagem = 3
	j.combos.ids = PackedStringArray(["ollie", "ollie", "ollie"])
	j.fitas.ao_manobrar(ollie, 1)
	verificar_igual((Salvamento.dados["fitas"] as Array).size(), 1, "Uma fita por vez")
	verificar(not raiz.get_tree().paused, "Ganhar fita não para o jogo")
	verificar(avisos.size() == 1 and avisos[0][0] == CentralDeAvisos.Tipo.PERIGO, "Um aviso MANOBRA NOVA, no alto: %s" % str(avisos))
	j.fitas.ao_manobrar(ollie, 1)
	verificar_igual((Salvamento.dados["fitas"] as Array).size(), 1, "A segunda espera a folga")
	await _esperar(DesafiosDasFitas.FOLGA + 0.3)
	j.fitas.ao_manobrar(ollie, 1)
	verificar_igual((Salvamento.dados["fitas"] as Array).size(), 2, "Depois da folga sai a segunda")
	for m: StringName in [&"kickflip", &"shove_it"]:
		verificar(BancoDeDados.manobra(m) in j.manobras._disponiveis, "%s já dá para usar" % m)
	# Golpe a pé.
	Salvamento.dados["desafios"]["golpe:direto"] = 14
	await _esperar(DesafiosDasFitas.FOLGA + 0.3)
	j.fitas.ao_golpear(BancoDeDados.golpe(&"soco"), 1, 1)
	verificar(Salvamento.tem_fita("golpe:direto") and j.combate.luta._disponiveis.any(func(g: DadosDoGolpe) -> bool: return g.id == &"direto"), "O Direto já sai a pé")
	# O efeito próprio age, desenha e não passa do teto.
	var alvo_z := await _zumbis_em_volta(jogo, 6)
	var antes: int = j.proprios._desenhos.mostrados
	for m in CaminhoDasFitas.todas():
		var alvo := CaminhoDasFitas.alvo(m)
		j.proprios.dano_da_fita[alvo] = 1000.0
		j.proprios.agir(m, j.global_position, 6.0, 1000.0, alvo_z.slice(0, 1))
	await _esperar(2.0)
	verificar_igual(j.proprios._desenhos.mostrados - antes, CaminhoDasFitas.todas().size(), "Toda fita desenha a dela no chão")
	for alvo: String in j.proprios.dano_do_efeito:
		verificar(float(j.proprios.dano_do_efeito[alvo]) <= 1000.0 * EfeitosProprios.LIMITE + 0.5, "%s feriu %.1f, além do teto" % [alvo, j.proprios.dano_do_efeito[alvo]])
	# No chefe, o efeito que fere vale (com o mesmo teto) e o que empurra não mexe com ele.
	var chefe: Chefe = jogo.chefes._criar(BancoDeDados.chefe(&"zelador"), j.global_position + Vector3(2.0, 0.2, 0))
	await _esperar(0.3)
	chefe.invulneravel = false
	var triplo := BancoDeDados.manobra(&"kickflip_triplo")
	j.proprios.dano_da_fita["manobra:kickflip_triplo"] = 1000.0
	j.proprios.dano_do_efeito.erase("manobra:kickflip_triplo")
	j.proprios.agir(triplo, j.global_position, 6.0, 100.0, [chefe])
	await _esperar(1.0)
	var no_chefe := float(j.proprios.dano_do_efeito.get("manobra:kickflip_triplo", 0.0))
	verificar(no_chefe > 1.0 and no_chefe <= 80.5, "O Kickflip Triplo bate de novo no chefe, dentro do teto (%.1f)" % no_chefe)
	Eventos.aviso.disconnect(ouvir)
	jogo.free()
	Salvamento.dados = Salvamento._dados_padrao()


func _zumbis_em_volta(jogo: GerenciadorDeFases, n: int) -> Array:
	var lista: Array = []
	for i in n:
		var z: Inimigo = jogo.inimigos.gerar(BancoDeDados.inimigo(&"tanque"), jogo.jogador.global_position + Vector3(2.0 + i * 0.3, 0.2, 0).rotated(Vector3.UP, TAU * i / n), false, 50.0, 0.0)
		lista.append(z)
	await _esperar(0.1)
	return lista


## Cortiça: martelada, conta, grupos e papel. Bancada: compra com e sem latinhas, no máximo e travada.
func _cortica_e_bancada() -> void:
	var arvore := raiz.get_tree()
	_teste_atual = "integracao_cortica_e_bancada"
	Salvamento.dados = Salvamento._dados_padrao()
	Salvamento.dados["conquistas"] = ["trilheiro", "abatedor"]
	Salvamento.dados["conquistas_a_pregar"] = ["trilheiro"]
	Salvamento.dados["estatisticas"]["abates"] = 160
	Salvamento.dados["estatisticas"]["golpes_a_pe"] = 45
	var tela := TelaDeConquistas.new()
	raiz.add_child(tela)
	await _esperar(0.2)
	verificar_igual(tela.grupo_atual(), 1, "A cortiça abre no grupo da conquista nova")
	verificar(raiz.get_viewport().disable_3d, "Com a cortiça aberta, a loja de trás não é desenhada")
	verificar_vazio(Salvamento.dados["conquistas_a_pregar"], "A nova sai da fila quando a tela abre")
	await _esperar(1.6)
	var nova: Dictionary = tela.quadro.casas[tela.quadro.escolhida]
	verificar(nova.id == "trilheiro" and not nova.pregando and nova.no.visible, "A martelada termina com o objeto na cortiça")
	verificar_igual(tela.botoes.size(), BancoDeDados.conquistas().size(), "Uma casa por conquista")
	for c: Dictionary in tela.quadro.casas:
		verificar(c.feita == Salvamento.conquista_obtida(StringName(c.id)), "%s: objeto se feita, giz se falta" % c.id)
	verificar_igual(TelaDeConquistas.conta(BancoDeDados.conquista(&"chute_de_rua")), "45 / 60", "A conta riscada é a do salvamento")
	# Roda do mouse, ombro do controle e clique.
	var ombro := InputEventJoypadButton.new()
	ombro.button_index = JOY_BUTTON_RIGHT_SHOULDER
	ombro.pressed = true
	Input.parse_input_event(ombro)
	await _esperar(0.2)
	verificar_igual(tela.grupo_atual(), 2, "O ombro do controle passa de grupo")
	var roda := InputEventMouseButton.new()
	roda.button_index = MOUSE_BUTTON_WHEEL_UP
	roda.pressed = true
	Input.parse_input_event(roda)
	await _esperar(0.2)
	verificar_igual(tela.grupo_atual(), 1, "A roda do mouse volta de grupo")
	for i in tela.botoes.size():
		tela.botoes[i].grab_focus()
		await arvore.process_frame
		verificar(tela.quadro.escolhida == i and tela._texto.get_node_or_null("Premios") != null, "%s mostra o prêmio" % tela.conquistas[i].id)
		verificar(tela._papel.get_combined_minimum_size().y <= TelaDeConquistas.PAPEL.size.y + 1.0, "%s cabe no papel (%.0f)" % [tela.conquistas[i].id, tela._papel.get_combined_minimum_size().y])
	tela.queue_free()
	await arvore.process_frame
	# Oficina: sem latinhas nada muda; com latinhas entra um parafuso e sai o preço.
	Salvamento.dados["latinhas"] = 0
	var oficina := TelaDeDesbloqueios.new()
	raiz.add_child(oficina)
	await _esperar(0.2)
	var d := oficina.melhorias[0]
	oficina._comprar(d)
	verificar(Salvamento.nivel_permanente(d.id) == 0 and oficina.bancada.parafusos_de(0) == 0 and oficina.bancada.lugares[0].treme > 0.5,
		"Sem latinhas: nenhum parafuso e o preço treme")
	Salvamento.dados["latinhas"] = 100000
	for n in d.nivel_maximo:
		var antes := Salvamento.latinhas()
		oficina.botoes[0].pressed.emit()
		verificar_igual(antes - Salvamento.latinhas(), d.custo_do_nivel(n), "Nível %d cobra o preço certo" % (n + 1))
		verificar_igual(oficina.bancada.parafusos_de(0), n + 1, "Nível %d = %d parafusos" % [n + 1, n + 1])
	var cheia := Salvamento.latinhas()
	oficina._comprar(d)
	verificar(Salvamento.latinhas() == cheia and Salvamento.nivel_permanente(d.id) == d.nivel_maximo, "No máximo não cobra de novo")
	for i in oficina.melhorias.size():
		if TelaDeDesbloqueios.travada(oficina.melhorias[i]):
			oficina._comprar(oficina.melhorias[i])
			verificar(Salvamento.latinhas() == cheia and oficina.bancada.parafusos_de(i) == 0, "%s espera as estrelas" % oficina.melhorias[i].id)
	await _esperar(1.0)
	verificar(not oficina.bancada._chave.visible, "A chave sai da bancada depois")
	oficina.queue_free()
	await _esperar(0.1)


## Fliperama: números do salvamento, páginas sozinhas e pelo jogador, parada, ranking e save vazio.
	await _esperar(0.1)
	verificar(not raiz.get_viewport().disable_3d, "Ao fechar as telas 3D, a loja volta a ser desenhada")


func _fliperama() -> void:
	var arvore := raiz.get_tree()
	_teste_atual = "integracao_fliperama"
	Salvamento.dados = Salvamento._dados_padrao()
	var i := 0
	for p in TelaDeEstatisticas.NUMEROS:
		for n: Array in TelaDeEstatisticas.NUMEROS[p]:
			i += 1
			Salvamento.dados["estatisticas"][n[1]] = i * 1237
	Salvamento.registrar_recorde(500, "Metrô", 1, "rata", "role")
	Salvamento.registrar_recorde(91500, "Usina", 1, "tijolo", "deadline")
	Salvamento.registrar_recorde(7000, "Pizzaria", 1, "bode", "quebrada")
	Salvamento.registrar_estrelas("metro", 2, "deadline")
	var tela := TelaDeEstatisticas.new()
	raiz.add_child(tela)
	await arvore.process_frame
	verificar(tela._conta < 1.0, "Os números começam contando")
	await _esperar(1.2)
	for p in 3:
		tela.ir_para(p)
		await _esperar(1.1)
		for n: Array in TelaDeEstatisticas.NUMEROS[TelaDeEstatisticas.PAGINAS[p]]:
			var numero := tela._miolo.get_node("Numero_" + n[1]) as Label
			verificar_igual(numero.text, TelaDeEstatisticas.texto_do_numero(n[1], float(Salvamento.estatistica(n[1]))), "%s bate com o salvamento" % n[1])
	tela.ir_para(3)
	for f: DadosDaFase in BancoDeDados.fases():
		for d: String in TelaDeEstatisticas.DIFICULDADES:
			var t := tela._miolo.get_node("Tampinhas_%s_%s" % [f.id, d]) as TampinhasDePlacar
			verificar_igual(t.cheias, 2 if String(f.id) == "metro" and d == "deadline" else 0, "%s em %s" % [f.id, d])
	tela.ir_para(4)
	await _esperar(1.1)
	var pontos: Array[String] = []
	for k in 3:
		pontos.append((tela._miolo.get_node("Recorde%d/Pontos" % (k + 1)) as Label).text)
	verificar_igual(pontos, ["91.500", "7.000", "500"] as Array[String], "Ranking do maior para o menor")
	verificar(tela._miolo.get_node_or_null("Recorde4") == null, "Só os recordes que existem")
	# Sozinha, parada e pelo jogador.
	tela._faltam = 0.05
	await _esperar(0.3)
	verificar_igual(tela.pagina, 0, "Depois da última volta para a primeira, sozinha")
	tela.alternar_parada()
	tela._faltam = 0.05
	await _esperar(0.3)
	verificar_igual(tela.pagina, 0, "Parada não troca sozinha")
	var direita := InputEventAction.new()
	direita.action = "ui_right"
	direita.pressed = true
	tela.botoes[0].grab_focus()
	Input.parse_input_event(direita)
	await _esperar(0.15)
	verificar_igual(tela.pagina, 1, "A seta passa a página, mesmo parada")
	var ombro := InputEventJoypadButton.new()
	ombro.button_index = JOY_BUTTON_RIGHT_SHOULDER
	ombro.pressed = true
	Input.parse_input_event(ombro)
	await _esperar(0.05)
	verificar_igual(tela.pagina, 2, "O ombro do controle passa a página")
	verificar(absf(tela.gabinete.inclinacao_da_alavanca()) > 0.05, "A alavanca vai junto")
	verificar(tela.botoes[2].has_focus(), "O foco acompanha a página")
	var roda := InputEventMouseButton.new()
	roda.button_index = MOUSE_BUTTON_WHEEL_UP
	roda.pressed = true
	Input.parse_input_event(roda)
	await _esperar(0.15)
	verificar_igual(tela.pagina, 1, "A roda do mouse volta")
	tela.botoes[2].pressed.emit()
	verificar(not tela.parada, "Apertar de novo solta")
	tela.queue_free()
	await arvore.process_frame
	# Save novo: zeros e SEM RECORDE.
	Salvamento.dados = Salvamento._dados_padrao()
	tela = TelaDeEstatisticas.new()
	raiz.add_child(tela)
	await _esperar(1.1)
	verificar_igual((tela._miolo.get_node("Numero_abates") as Label).text, "0", "Save novo mostra zero")
	tela.ir_para(4)
	verificar(tela._miolo.get_node_or_null("Vazio") != null, "Save novo mostra SEM RECORDE")
	tela.queue_free()
	await _esperar(0.1)


## No resultado, as fitas novas passam na filmadora uma por vez e só saem quando a pessoa confirma.
func _fitas_na_filmadora() -> void:
	_teste_atual = "integracao_fitas_na_filmadora"
	Salvamento.dados = Salvamento._dados_padrao()
	var jogo := _novo_jogo(0)
	await _esperar(1.2)
	jogo.ondas.ativo = false
	Salvamento.ganhar_fita("manobra:kickflip")
	Salvamento.ganhar_fita("golpe:pisao")
	Salvamento.ganhar_peca("deck_boca", false)
	var tela := jogo.get_node("FitasNovas") as FitasNovas
	await _esperar(FitasNovas.ESPERA + 0.5)
	verificar(tela.mostrando == "", "Durante a fase nada tampa a tela")
	jogo.concluir_sem_sufoco() if jogo.has_method("concluir_sem_sufoco") else jogo.tela_fase_concluida.abrir({"nome": "Teste", "estrelas": 1, "estrelas_antes": 0, "metas": "", "tempo": 60.0,
		"abates": 1, "melhor_combo": 2, "nivel": 1, "pontuacao": 10, "pontos_bonus": 0, "latinhas_bonus": 0, "indice": 0, "ciclo": 0})
	# Enter com a fita ainda caindo não aperta o botão que ficou atrás.
	await _ate_que(func() -> bool: return tela.mostrando != "", 6.0)
	verificar(tela.mostrando != "" and tela._botao == null, "A fita começa caindo")
	var de_tras := raiz.get_viewport().gui_get_focus_owner() as Button
	var vazou := [false]
	if de_tras:
		de_tras.pressed.connect(func() -> void: vazou[0] = true)
	for apertada: bool in [true, false]:
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.physical_keycode = KEY_ENTER
		enter.pressed = apertada
		raiz.get_viewport().push_input(enter)
	await _esperar(0.1)
	verificar(de_tras != null and not vazou[0], "O Enter não vaza para o resultado")
	for alvo: String in ["manobra:kickflip", "golpe:pisao"]:
		await _ate_que(func() -> bool: return tela.mostrando == alvo and tela.filmadora != null and tela.filmadora.visible and tela._botao != null, 8.0)
		verificar_igual(tela.mostrando, alvo, "A fita da vez")
		verificar((jogo.get_node("PecaNova") as PecaNova).mostrando == null, "A peça nova espera as fitas")
		var antes: String = tela.mostrando
		await _esperar(1.0)
		verificar_igual(tela.mostrando, antes, "Não passa sozinha")
		tela._botao.pressed.emit()
	await _ate_que(func() -> bool: return tela.mostrando == "", 4.0)
	verificar(tela.mostrando == "" and Salvamento.proxima_fita_a_mostrar() == "", "Acabou a fila")
	await _ate_que(func() -> bool: return (jogo.get_node("PecaNova") as PecaNova).mostrando != null, 3.0)
	verificar((jogo.get_node("PecaNova") as PecaNova).mostrando != null, "Depois das fitas, a peça")
	jogo.free()
	raiz.get_tree().paused = false
	Salvamento.dados = Salvamento._dados_padrao()


## Uma fita escondida por fase: dá para chegar, vale ao encostar (mesmo morrendo depois) e não volta.
func _fitas_escondidas() -> void:
	_teste_atual = "integracao_fitas_escondidas"
	Salvamento.dados = Salvamento._dados_padrao()
	for i in 6:
		var jogo := _novo_jogo(i)
		await _esperar(1.0)
		var j := jogo.jogador
		jogo.ondas.ativo = false
		var id := String(BancoDeDados.fase(i).id)
		var fita := jogo.find_child("FitaEscondida", true, false) as FitaEscondida
		verificar(fita != null, "%s tem fita escondida" % id)
		if fita == null:
			jogo.free()
			continue
		var alvo := CaminhoDasFitas.alvo(fita.movimento)
		verificar(_da_para_chegar(jogo, fita.global_position), "%s: dá para chegar na fita" % id)
		verificar(fita.global_position.distance_to(jogo.pista.ponto_inicial) > 25.0 and fita.global_position.y > 4.0, "%s: fica no alto e longe da saída" % id)
		verificar(not _dentro_de_parede(jogo, fita.global_position), "%s: a fita não está dentro de nada" % id)
		j.global_position = fita.global_position - Vector3(0, 0.6, 0)
		await _ate_que(func() -> bool: return Salvamento.tem_fita(alvo), 2.0)
		verificar(Salvamento.tem_fita(alvo) and not raiz.get_tree().paused, "%s: encostou, ganhou e o jogo segue" % id)
		jogo.free()
		await _esperar(0.1)
		var outro := _novo_jogo(i)
		await _esperar(0.3)
		verificar(Salvamento.tem_fita(alvo) and outro.find_child("FitaEscondida", true, false) == null, "%s: achada uma vez, não volta" % id)
		outro.free()
		await _esperar(0.1)
	Salvamento.dados = Salvamento._dados_padrao()


## Andando (malha de navegação) até embaixo dela, ou no fim de um corrimão que sai do chão.
func _da_para_chegar(jogo: GerenciadorDeFases, p: Vector3) -> bool:
	var chao: Vector3 = jogo.inimigos.ponto_navegavel(p)
	var caminho: PackedVector3Array = jogo.inimigos.calcular_caminho(jogo.pista.ponto_inicial, chao)
	if not caminho.is_empty() and caminho[-1].distance_to(chao) < 1.0 and FuncoesAuxiliares.achatar(chao - p).length() < 1.5 and p.y - chao.y < 2.2:
		return true
	for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		var t := no as Trilho
		var pontas: Array[Vector3] = [t.global_transform * t.ponto_a, t.global_transform * t.ponto_b]
		for k in 2:
			if pontas[k].distance_to(p) < 1.8 and pontas[1 - k].y < 1.2:
				return true
	return false


func _dentro_de_parede(jogo: GerenciadorDeFases, p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var bola := SphereShape3D.new()
	bola.radius = 0.35
	q.shape = bola
	q.transform.origin = p
	q.collision_mask = Constantes.CAMADA_MUNDO
	return not jogo.jogador.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Peça de chefe aparece na hora e para o jogo; a de desafio espera; o segredo só se pega em cima do skate.
func _pecas_ganhas_na_fase() -> void:
	_teste_atual = "integracao_pecas_ganhas"
	Salvamento.dados = Salvamento._dados_padrao()
	for caso: Array in [[1, "deck_freezer"], [3, "deck_amplificador"]]:
		var jogo := _novo_jogo(caso[0])
		await _esperar(1.2)
		var j := jogo.jogador
		jogo.ondas.ativo = false
		var segredo := jogo.find_child("SegredoDeShape", true, false) as SegredoDeShape
		verificar(segredo != null and String(segredo.peca.id) == caso[1], "Fase %d esconde o %s" % [caso[0], caso[1]])
		if segredo == null:
			jogo.free()
			continue
		# No chão de baixo, parado, não alcança.
		var espaco := j.get_world_3d().direct_space_state
		var raio := PhysicsRayQueryParameters3D.create(segredo.global_position, segredo.global_position + Vector3.DOWN * 20.0, Constantes.CAMADA_MUNDO)
		var chao := espaco.intersect_ray(raio)
		verificar(not chao.is_empty() and segredo.global_position.y - float(chao["position"].y) - 0.6 > SegredoDeShape.ALCANCE, "%s: do chão não se alcança" % caso[1])
		Salvamento.ganhar_peca("deck_boca", false)
		await _esperar(0.3)
		var tela := jogo.get_node("PecaNova") as PecaNova
		verificar(tela.mostrando == null, "Peça de desafio não corta a fase")
		Salvamento.peca_mostrada("deck_boca")
		j.global_position = segredo.global_position - Vector3(0, 0.6, 0)
		await _ate_que(func() -> bool: return tela.mostrando != null, 3.0)
		verificar(Salvamento.possui_peca(caso[1]) and tela.mostrando != null, "%s: encostou, ganhou e apareceu" % caso[1])
		verificar(raiz.get_tree().paused, "O jogo para enquanto a peça aparece")
		var inicio := Time.get_ticks_msec()
		await _ate_que(func() -> bool: return tela.mostrando == null, 4.0)
		verificar(Time.get_ticks_msec() - inicio < 2600 and not raiz.get_tree().paused, "A peça some em até 2 s e o jogo volta")
		jogo.free()
		await _esperar(0.1)
		var outro := _novo_jogo(caso[0])
		await _esperar(0.3)
		verificar(outro.find_child("SegredoDeShape", true, false) == null, "%s: achado uma vez, não volta" % caso[1])
		outro.free()
		await _esperar(0.1)
	Salvamento.dados = Salvamento._dados_padrao()


## Garagem com mais de quarenta shapes: filtros, dica do que falta, VER EM AÇÃO e o conjunto.
func _garagem_cheia() -> void:
	_teste_atual = "integracao_garagem_cheia"
	Salvamento.dados = Salvamento._dados_padrao()
	var garagem := (load(Constantes.CENA_GARAGEM) as PackedScene).instantiate()
	raiz.add_child(garagem)
	await _esperar(0.3)
	var g := garagem.get_node("Interface/Personalizacao") as PersonalizacaoDoSkate
	verificar(g._lista.get_child_count() >= 38, "Garagem cheia de shapes (%d)" % g._lista.get_child_count())
	var soma := 0
	for r in 5:
		g._filtrar_raridade(r)
		soma += g._lista.get_child_count()
		for item in g._lista.get_children():
			verificar(BancoDeDados.componente(StringName(item.name)).raridade == r, "Filtro de raridade %d" % r)
		g._filtrar_raridade(r)
	verificar_igual(soma, BancoDeDados.componentes_do_tipo("deck").size(), "Todo shape está numa raridade")
	g._trocar_posse()
	verificar_igual(g._lista.get_child_count(), 1, "TENHO: só o shape inicial")
	g._trocar_posse()
	verificar_igual(g._lista.get_child_count(), BancoDeDados.componentes_do_tipo("deck").size() - 1, "FALTA: todos os outros")
	g._trocar_posse()
	g._selecionar_peca("deck_aquario")
	verificar(g._descricao.text.contains("Glubão"), "Bloqueado mostra a dica")
	verificar(g._botao_acao.text == "TEM QUE ACHAR", "Bloqueado não tem preço")
	g._acao()
	verificar(not Salvamento.possui_peca("deck_aquario"), "Não dá para comprar o Aquário")
	verificar(g._conjunto.visible and g._conjunto.get_child_count() == 4, "Conjunto diz as três peças que faltam (%d)" % g._conjunto.get_child_count())
	g._ver_em_acao()
	await _esperar(0.3)
	verificar(g._filmadora != null and g._filmadora.estudio._boneco.vida != null and g._filmadora.estudio._boneco.rastro.tipo == "agua", "VER EM AÇÃO filma o shape que está sendo olhado")
	g._fechar_filmadora()
	await _esperar(0.1)
	# Teclado: anda pela lista inteira sem se perder.
	var primeiro := g._lista.get_child(0) as Button
	primeiro.grab_focus()
	for i in 30:
		var foco := raiz.get_viewport().gui_get_focus_owner()
		var abaixo := foco.find_valid_focus_neighbor(SIDE_BOTTOM) if foco else null
		if abaixo == null or not g._lista.is_ancestor_of(abaixo):
			break
		abaixo.grab_focus()
	var ultimo := raiz.get_viewport().gui_get_focus_owner()
	verificar(ultimo != null and ultimo.get_index() >= g._lista.get_child_count() - 3, "Seta para baixo chega ao fim da lista")
	garagem.queue_free()
	await _esperar(0.2)
	# Cutscene: quem o jogador escolheu anda com o shape equipado; os outros, com o deles.
	Salvamento.dados["pecas"].append("deck_lava")
	Salvamento.dados["equipados"]["deck"] = "deck_lava"
	Salvamento.dados["personagem"] = "bode"
	verificar_igual(AtorDeCena._pecas_de(BancoDeDados.personagem(&"bode"))["deck"], "deck_lava", "Cutscene mostra o shape equipado")
	verificar_igual(AtorDeCena._pecas_de(BancoDeDados.personagem(&"rata"))["deck"], "deck_rataria", "Cutscene: a Rata com o dela")
	Salvamento.dados = Salvamento._dados_padrao()


## A câmera nunca vai para o outro lado do chão ou da parede, nem quando o skatista muda de altura de repente.
func _camera_do_lado_de_ca() -> void:
	_teste_atual = "integracao_camera_do_lado_de_ca"
	var jogo := _novo_jogo(0)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	var j := jogo.jogador
	var camera := raiz.get_viewport().get_camera_3d()
	var espaco := j.get_world_3d().direct_space_state
	var atras := 0
	var quadros := 0
	seed(16)
	for salto in 40:
		# Do fundo para o alto e de volta, em qualquer lugar da pista.
		var p := jogo.inimigos.ponto_navegavel(Vector3(randf_range(-70, 70), 0, randf_range(-70, 70)))
		j.global_position = p + Vector3(0, 0.2, 0)
		j.velocity = Vector3(randf_range(-9, 9), 14.0 if salto % 2 == 0 else 0.0, randf_range(-9, 9))
		for i in 8:
			await raiz.get_tree().physics_frame
			await raiz.get_tree().process_frame
			if i == 0:
				continue  # o quadro do salto: a câmera ainda não andou
			var raio := PhysicsRayQueryParameters3D.create(j.global_position + Vector3(0, 0.75, 0), camera.get_parent().get_parent().global_position, Constantes.CAMADA_MUNDO, [j.get_rid()])
			quadros += 1
			atras += 0 if espaco.intersect_ray(raio).is_empty() else 1
	randomize()
	# A conta é feita antes de a câmera andar no quadro: sobra um ou outro (sem a correção eram 69).
	verificar(quadros == 280 and atras <= 4, "Pivô da câmera do mesmo lado que o skatista (%d de %d quadros do outro lado)" % [atras, quadros])
	jogo.free()
	await _esperar(0.1)


func _sem_defeito_1() -> void:
	await _sem_defeito(0)


func _sem_defeito_2() -> void:
	await _sem_defeito(1)


func _sem_defeito_3() -> void:
	await _sem_defeito(2)


func _sem_defeito_4() -> void:
	await _sem_defeito(3)


func _sem_defeito_5() -> void:
	await _sem_defeito(4)


func _sem_defeito_6() -> void:
	await _sem_defeito(5)


## Parede piscando, sala sem teto sem motivo, canto vazio e câmera tapada dentro dos lugares, na cena real da fase.
func _sem_defeito(indice: int) -> void:
	_teste_atual = "sem_defeito_%d" % (indice + 1)
	var jogo := _novo_jogo(indice)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	var pista := jogo.pista
	_conferir_faces(pista)
	var vazio := VazioDeCenario.medir(pista)
	verificar(vazio.fracao() <= VazioDeCenario.MAXIMO, "Cenário vazio em no máximo 5%% das casas (deu %.1f%%)" % (vazio.fracao() * 100.0))
	verificar(pista.lugares.size() >= 3, "A fase tem lugares para entrar")
	_conferir_pixos(jogo)
	var camera := jogo.jogador.find_children("*", "CameraDoJogador", true, false)[0] as CameraDoJogador
	for l: Dictionary in pista.lugares:
		var regras := RegrasDosInteriores.new(pista, l["centro"])
		if not String(l["nome"]).begins_with("TELHADO"):
			verificar_igual(regras.falta_teto(pista, l), "", "%s tem teto, ou o teto desabou" % l["nome"])
		jogo.jogador.velocity = Vector3.ZERO
		jogo.jogador.global_position = (l["centro"] as Vector3) + Vector3(0, 0.2, 0)
		await _esperar(0.5)
		for k in 8:
			camera._yaw = TAU * k / 8.0
			camera._tempo_sem_mouse = 0.0
			await _esperar(0.12)
			var olho := camera.camera.global_position
			var pe := jogo.jogador.global_position
			var vistos := 0
			for ponto: Vector2 in [Vector2(0, 1.0), Vector2(0, 1.6), Vector2(-0.3, 1.2), Vector2(0.3, 1.2)]:
				if not regras.tapado(olho, pe + camera.global_basis.x * ponto.x + Vector3(0, ponto.y, 0)):
					vistos += 1
			verificar(vistos >= 2,
				"%s: a câmera vê o skatista olhando de %d graus (olho %s, pé %s, na frente %s)" % [l["nome"], k * 45, olho, pe, regras.ultimo])
	jogo.queue_free()
	await _esperar(0.3)


## Pixo é Decal na parede: tem de todo tipo em cada fase, só pega no cenário e fica inteiro numa parede livre.
func _conferir_pixos(jogo: GerenciadorDeFases) -> void:
	var contagem := {}
	var espaco := jogo.get_world_3d().direct_space_state
	var presos: Array[String] = []
	var todos := jogo.find_children("*", "Decal", true, false)
	for d: Decal in todos:
		var estilo := String(d.get_meta("estilo", ""))
		contagem[estilo] = int(contagem.get(estilo, 0)) + 1
		verificar_igual(d.cull_mask, Pixo.CAMADA, "%s só pinta o cenário" % d.name)
		verificar(d.texture_albedo != null, "%s tem pintura" % d.name)
		verificar(d.size.y <= 3.0, "%s não atravessa o que está longe da parede" % d.name)
		if d.has_meta("principal") or d.has_meta("longe") or d.has_meta("porta_de_aco") or not estilo in ["pixo", "tag", "turma"] or not jogo.pista._objetos.is_ancestor_of(d) or d.get_parent() is Interativo:
			continue
		for pe: Vector3 in jogo.pista.recheio.tema.pendurados:
			var ali: Vector3 = d.global_transform.affine_inverse() * (pe + Vector3.UP * 1.6)
			if absf(ali.x) < d.size.x * 0.5 and absf(ali.y) < 1.0 and absf(ali.z) < 1.4:
				presos.append("%s atrás de objeto de parede" % d.name)
		for x: float in [-0.48, -0.24, 0.0, 0.24, 0.48]:
			var p := PhysicsPointQueryParameters3D.new()
			p.collision_mask = Constantes.CAMADA_MUNDO
			p.position = d.global_transform * Vector3(d.size.x * x, 0.28, 0)
			for batida: Dictionary in espaco.intersect_point(p, 4):
				if batida["collider"] == jogo.pista.corpo:
					presos.append("%s em %s" % [d.name, p.position])
	verificar(presos.is_empty(), "Nenhum pixo atrás ou no meio de outra coisa: %s" % ", ".join(presos))
	for estilo: String in ["pixo", "bomb", "tag", "turma", "chao"]:
		verificar(int(contagem.get(estilo, 0)) > 0, "A fase tem %s" % estilo)
	verificar(todos.size() <= 110, "Decals com conta (%d)" % todos.size())
	for malha: VisualInstance3D in jogo.jogador.find_children("*", "VisualInstance3D", true, false):
		verificar(malha.layers & Pixo.CAMADA == 0, "O skatista nunca sai pichado")
	for r: Label3D in jogo.pista._objetos.find_children("*", "Label3D", true, false):
		verificar(r.font != TemaDaInterface.fonte_grafite(), "Nenhum texto solto fingindo ser pixo: %s" % r.text)


## Muro de taguear: a mini cutscene para tudo, a tag é a do skatista, a recompensa é a de sempre e o chefe tranca.
func _pixo_no_muro() -> void:
	_teste_atual = "integracao_pixo_no_muro"
	# Toda manobra que pode ser a da vez, todo texto do cenário e toda tag têm pintura.
	for m: DadosDaManobra in BancoDeDados.manobras():
		verificar(Pixo.existe("vez", Pixo.apelido(m.nome)), "Pintura da vez: %s" % m.nome)
	for t: String in ConstrutorDeCenario.FRASES_GRAFITE:
		verificar(Pixo.existe("pixo", Pixo.apelido(t)), "Pintura da frase: %s" % t)
	for id: String in ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]:
		verificar(Pixo.existe("tag", id) and TracosDasTags.TRACOS.has(id), "Tag de %s" % id)
	for id: String in MapaDaCorrida.NOS:
		verificar(Pixo.existe("nome", Pixo.apelido(MapaDaCorrida.nome(id).to_upper().replace("REVANCHE: ", ""))), "Nome no tapume: %s" % id)
	var jogo := _novo_jogo(0)
	await _esperar(1.0)
	jogo.ondas.ativo = false
	var muros: Array[Interativo] = []
	for no in raiz.get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
		if no is Interativo and no.tipo == Interativo.Tipo.GRAFITE:
			muros.append(no)
	verificar(muros.size() >= 3, "A fase tem muros")
	var j := jogo.jogador
	var muro := muros[0]
	verificar(muro.find_children("*", "Label3D", true, false).is_empty(), "O muro não tem texto solto")
	var da_vez: DadosDaManobra = BancoDeDados.manobras().filter(func(m: DadosDaManobra) -> bool: return m.sequencia.size() >= 3)[0]
	muro.pichar_manobra_da_vez(da_vez)
	verificar(muro.find_children("Pixo_vez*", "Decal", true, false).size() == 1, "A manobra da vez é pintada no muro")
	verificar_igual(muro.find_children("*", "TeclaNaParede", true, false).size(), da_vez.sequencia.size(), "Uma tecla na parede para cada comando")
	# Cutscene de verdade, com zumbi colado e tiro no ar.
	PichacaoDoMuro.ativa = true
	j.global_position = muro.global_transform * Vector3(0.4, 0.2, 2.0)
	j.velocity = Vector3(3, 0, 0)
	for i in 3:
		jogo.inimigos.gerar(BancoDeDados.inimigo(&"tanque"), j.global_position + Vector3(1.2 + i, 0, 1.0))
	await _esperar(0.3)
	var antes := {}
	for z: Node3D in jogo.inimigos.ativos:
		antes[z] = z.global_position
	verificar(antes.size() >= 3, "Há zumbis em volta")
	var relogio := jogo.tempo
	var vida: float = j.vida
	var pontos := Corrida.pontuacao
	var multiplicador := jogo.pontuacao.multiplicador
	muro.interagir(j)
	verificar(PichacaoDoMuro.em_curso and raiz.get_tree().paused, "O jogo para durante a pichação")
	verificar(muro.usado and not muro.pode_interagir(), "O muro é de uso único")
	verificar((antes.keys()[0] as Inimigo).animador.process_mode == Node.PROCESS_MODE_ALWAYS, "Os zumbis continuam se mexendo no lugar")
	var inicio := Time.get_ticks_msec()
	var maximo := 0.0
	while PichacaoDoMuro.em_curso and Time.get_ticks_msec() - inicio < 9000:
		for tecla: String in ["pular", "ui_accept", "pausar"]:
			var evento := InputEventAction.new()
			evento.action = tecla
			evento.pressed = true
			raiz.get_viewport().push_input(evento)
		for z: Variant in antes:
			if is_instance_valid(z):
				maximo = maxf(maximo, (z as Node3D).global_position.distance_to(antes[z]))
		await raiz.get_tree().process_frame
	var durou := (Time.get_ticks_msec() - inicio) / 1000.0
	PichacaoDoMuro.ativa = false
	verificar(durou > 1.6 and not PichacaoDoMuro.em_curso, "Dura uns 2 s e não dá para pular (%.2f s)" % durou)
	verificar(maximo < 0.001, "Nenhum zumbi anda (%.3f m)" % maximo)
	verificar(absf(jogo.tempo - relogio) < 0.1, "O relógio da fase para (%.3f s)" % (jogo.tempo - relogio))
	verificar_igual(j.vida, vida, "Nenhum dano entra")
	verificar(j.esta_invencivel(), "Uns instantes de proteção na volta")
	verificar(j.animacoes.visual.visible and j.camera.camera.current, "O skatista e a câmera voltam")
	verificar(muro.find_children("Tag", "Decal", true, false).size() == 1 and String(muro.get_node("Tag").get_meta("id")) == String(j.dados_personagem.id), "Fica a tag do skatista em uso")
	verificar(Corrida.pontuacao >= pontos + 750, "750 pontos, como antes")
	verificar(is_equal_approx(jogo.pontuacao.multiplicador, minf(multiplicador + 0.5, BancoDeDados.balanceamento().multiplicador_rua_maximo)) or jogo.pontuacao.multiplicador > multiplicador + 0.3, "O Multiplicador de Rua sobe 0,5")
	await _fechar_escolhas(jogo)
	# Chefe da fase vivo: o muro mostra que está fechado e não paga nada.
	jogo.tempo = jogo.fase.duracao + 0.1
	var chefe := await _chefe_vulneravel()
	var outro := muros[1]
	verificar(outro.bloqueado_pelo_chefe() and "chefe" in outro.texto_interacao(), "Com o chefe vivo o muro avisa que está fechado")
	pontos = Corrida.pontuacao
	outro.interagir(j)
	verificar(not outro.usado and outro._faixa_do_chefe != null and outro._faixa_do_chefe.visible, "Fechado com tábuas, sem gastar o muro")
	chefe.vida = 1.0
	chefe.vestir_forma(9)  # a última: um golpe não pula forma
	chefe.receber_dano(chefe.vida_maxima * 3.0, {"tipo": "manobra", "classe": 5})
	await _esperar_sufoco(jogo)
	verificar(not outro.bloqueado_pelo_chefe(), "No Sufoco o muro volta a funcionar")
	outro.interagir(j)
	verificar(outro.usado and outro.find_children("Tag", "Decal", true, false).size() == 1, "No Sufoco dá para taguear")
	jogo.queue_free()
	await _esperar(0.3)


func _sem_defeito_nas_bonus() -> void:
	for lugar: Array in FacesSobrepostas.pistas():
		if lugar[1] >= 0:
			continue
		_teste_atual = "sem_defeito_%s" % lugar[0]
		var pista := FacesSobrepostas.montar(lugar, raiz)
		await raiz.get_tree().physics_frame
		await raiz.get_tree().physics_frame
		_conferir_faces(pista)
		for l: Dictionary in pista.lugares:
			verificar_igual(RegrasDosInteriores.new(pista, l["centro"]).falta_teto(pista, l), "", "%s tem teto, ou o teto desabou" % l["nome"])
		pista.queue_free()
		await raiz.get_tree().process_frame


func _conferir_faces(no: Node3D) -> void:
	var faces := FacesSobrepostas.procurar(no)
	verificar(faces.is_empty(), "Nenhuma parede piscando (achou %d%s)" % [faces.size(), "" if faces.is_empty() else ", a primeira em %s: %s x %s" % [faces[0]["ponto"], faces[0]["origem_a"], faces[0]["origem_b"]]])


func _sem_defeito_nas_cutscenes() -> void:
	for par: Array in FacesSobrepostas.lugares_de_cutscene():
		_teste_atual = "sem_defeito_%s" % par[0]
		var no: Node3D = (par[1] as Callable).call()
		raiz.add_child(no)
		await raiz.get_tree().process_frame
		_conferir_faces(no)
		if no is CenarioFabrica:
			for p: Vector3 in [Vector3(0, 0, 0), Vector3(-12, 0, -18), Vector3(12, 0, 18), Vector3(-3, 0, 9), Vector3(7, 0, -10)]:
				verificar(RegrasDosInteriores.new(no, p).tapado(p + Vector3(0, 6.6, 0), p + Vector3(0, 13, 0)), "A fábrica tem telhado em %s" % p)
		no.free()
