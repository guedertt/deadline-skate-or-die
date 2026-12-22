class_name GerenciadorDeFases
extends Node3D
## Orquestra uma fase: monta a pista e o ambiente, cria o jogador, liga todos os sistemas,
## controla o relógio da fase, a conclusão (estrelas e recompensas), o fim de jogo e o mouse.
##
## A fase é guiada pelo tempo (DadosDaFase.duracao):
##   ANOITECENDO — do fim de tarde à madrugada; o minichefe chega de noite (fracao_minichefe).
##   CHEFE       — o tempo acabou: madrugada, o chefe final chega.
##   SUFOCO      — chefe derrotado: hordas muito fortes até o amanhecer. Cada segundo rende
##                 latinhas e cada minuto um baú de melhoria. Morrer aqui NÃO encerra a corrida:
##                 a fase termina com o prêmio do que aguentou e a próxima começa com vida cheia.

enum Etapa { ANOITECENDO, CHEFE, SUFOCO, BONUS }

## Do chefe derrotado até o amanhecer (segundos).
const DURACAO_SUFOCO := 300.0
## Latinhas por segundo aguentado no sufoco (antes do bônus de ciclo).
const LATINHAS_POR_SEGUNDO_SUFOCO := 0.6
## Um baú de melhoria a cada tantos segundos de sufoco.
const INTERVALO_BAU_SUFOCO := 60.0
## Bônus de latinhas por chegar ao amanhecer.
const BONUS_AMANHECER := 120
const CENA_PISTA_BONUS := "res://cenas/pistas/pista_bonus.tscn"

@onready var clima: SistemaDeClima = $Ambiente
@onready var inimigos: GerenciadorDeInimigos = $GerenciadorDeInimigos
@onready var chefes: GerenciadorDeChefes = $GerenciadorDeChefes
@onready var ondas: SistemaDeOndas = $SistemaDeOndas
@onready var dificuldade: SistemaDeDificuldade = $SistemaDeDificuldade
@onready var xp: SistemaDeXP = $SistemaDeXP
@onready var melhorias: SistemaDeMelhorias = $SistemaDeMelhorias
@onready var pontuacao: SistemaDePontuacao = $SistemaDePontuacao
@onready var recompensas: SistemaDeRecompensas = $SistemaDeRecompensas
@onready var tutorial: Tutorial = $Tutorial
@onready var tela_melhorias: TelaDeMelhorias = $Interface/TelaDeMelhorias
@onready var tela_fase_concluida: TelaDeFaseConcluida = $Interface/TelaDeFaseConcluida
@onready var tela_game_over: TelaDeGameOver = $Interface/TelaDeGameOver
@onready var menu_pausa: MenuDePausa = $Interface/MenuDePausa

var fase: DadosDaFase
var pista: ConstrutorDeCenario
var jogador: Jogador
## Viatura do perímetro (só nas pistas com avenida isolada em volta).
var patrulha: PatrulhaPolicial
var tempo := 0.0
var etapa := Etapa.ANOITECENDO
var encerrada := false
var tempo_sufoco := 0.0
var latinhas_sufoco := 0
var baus_sufoco := 0
## Pontuação da corrida no início desta fase (as estrelas contam só os pontos feitos aqui).
var pontos_no_inicio := 0
var _latinhas_fracao := 0.0
var _proximo_bau := INTERVALO_BAU_SUFOCO
var _minichefe_chamado := false
## Tempo restante da música de horda antes de voltar à trilha da fase.
var _musica_horda := 0.0
var _resultado: Dictionary = {}
## Chefes esperando a vez da apresentação: [chefe, dados].
var _fila_de_apresentacoes: Array = []
## Maior combo feito nesta fase (saída secreta do Metrô).
var melhor_combo_da_fase := 0
## Feitos que abrem saídas secretas (Eventos.feito_da_fase): entram no resultado da fase.
var feitos: Dictionary = {}
## Regras da pista bônus (null numa fase normal).
var bonus: ModoBonus


func _ready() -> void:
	add_to_group(Constantes.GRUPO_FASE)
	# A raiz roda sempre (mouse e tecla de pausa); a jogabilidade pausa normalmente.
	process_mode = Node.PROCESS_MODE_ALWAYS
	for filho in get_children():
		if filho.name != "Interface":
			filho.process_mode = Node.PROCESS_MODE_PAUSABLE
	get_tree().paused = false
	if not Corrida.ativa:
		Corrida.nova_corrida(Salvamento.personagem_selecionado())
	# Ponto de retomada no início de toda fase: "Continuar" no menu volta exatamente para cá.
	Corrida.salvar_checkpoint()
	fase = Corrida.dados_da_fase()
	# Zumbis vestidos de quem trabalhava ou passava no lugar (pizzaiolos, passageiros...).
	AparenciaDeZumbis.lugar = String(fase.id)
	pontos_no_inicio = Corrida.pontuacao
	clima.configurar(fase)
	_montar_pista()
	_criar_jogador()
	_configurar_sistemas()
	Audio.tocar_musica(fase.musica, 2.0)
	Eventos.fase_iniciada.emit(fase)
	if Corrida.em_bonus():
		_iniciar_bonus()
		return
	if fase.indice == 0 and Corrida.ciclo == 0 and Configuracoes.mostrar_tutorial and not Salvamento.tutorial_concluido():
		tutorial.iniciar(jogador)


func _montar_pista() -> void:
	var cena: PackedScene = load(CENA_PISTA_BONUS if Corrida.em_bonus() else fase.cena_pista)
	if cena == null:
		push_error("Pista não encontrada: %s" % fase.cena_pista)
		return
	pista = cena.instantiate() as ConstrutorDeCenario
	pista.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(pista)
	var inicio := Time.get_ticks_msec()
	pista.assar_navegacao()
	print("[Fase] %s montada; navegação assada em %d ms." % [fase.nome, Time.get_ticks_msec() - inicio])


func _criar_jogador() -> void:
	var cena: PackedScene = load(Constantes.CENA_JOGADOR)
	jogador = cena.instantiate() as Jogador
	jogador.rumo = pista.rumo_inicial if pista else 0.0
	jogador.process_mode = Node.PROCESS_MODE_PAUSABLE
	# A raiz da fase fica na origem: a posição local já é a posição global.
	jogador.position = pista.ponto_inicial if pista else Vector3(0, 1, 0)
	add_child(jogador)
	jogador.morreu.connect(_ao_morrer_jogador)
	if pista and pista.margem_externa > 0.0:
		patrulha = PatrulhaPolicial.new()
		patrulha.name = "Patrulha"
		patrulha.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(patrulha)
		patrulha.configurar(jogador, pista.limites, pista.margem_externa)


func _configurar_sistemas() -> void:
	inimigos.definir_jogador(jogador)
	dificuldade.configurar(fase)
	var limites := pista.limites if pista else Rect2(-50, -50, 100, 100)
	ondas.configurar(fase, jogador, inimigos, dificuldade, limites)
	melhorias.configurar(jogador)
	xp.configurar(jogador, melhorias)
	recompensas.configurar(jogador, xp, melhorias)
	chefes.configurar(fase, jogador, recompensas, pontuacao, pista.ponto_arena if pista else Vector3.ZERO)
	chefes.chefe_final_derrotado.connect(_ao_derrotar_chefe_final)
	melhorias.escolha_solicitada.connect(tela_melhorias.abrir)
	var da_vez := ManobraDaVez.new()
	da_vez.name = "ManobraDaVez"
	da_vez.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(da_vez)
	if not Corrida.em_bonus():
		var itens := ItensDosTrilhos.new()
		itens.name = "ItensDosTrilhos"
		itens.jogador = jogador
		itens.recompensas = recompensas
		itens.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(itens)
	Eventos.chefe_surgiu.connect(_ao_surgir_chefe)
	Eventos.horda_iniciada.connect(_ao_iniciar_horda)
	Eventos.dano_causado.connect(_ao_causar_dano)
	Eventos.combo_atualizado.connect(_ao_atualizar_combo)
	Eventos.feito_da_fase.connect(func(id: String) -> void: feitos[id] = true)


func _ao_atualizar_combo(contagem: int, _mult: float, _nomes: PackedStringArray, _pontos: int) -> void:
	melhor_combo_da_fase = maxi(melhor_combo_da_fase, contagem)


func _ao_surgir_chefe(chefe: Node, dados: DadosDoChefe) -> void:
	if not dados.eh_mini:
		dificuldade.chefe_em_combate = true
	if not ApresentacaoDeChefe.ativa or encerrada or not (chefe is Node3D):
		if not dados.eh_mini:
			_fechar_arena(chefe as Node3D)
		return
	_fila_de_apresentacoes.append([chefe, dados])
	if _fila_de_apresentacoes.size() == 1:
		_proxima_apresentacao()


## Um chefe por vez: se dois surgirem juntos, o segundo espera o primeiro terminar.
func _proxima_apresentacao() -> void:
	while not _fila_de_apresentacoes.is_empty():
		var chefe: Node3D = _fila_de_apresentacoes[0][0]
		var dados: DadosDoChefe = _fila_de_apresentacoes[0][1]
		if not is_instance_valid(chefe) or encerrada:
			_fila_de_apresentacoes.pop_front()
			continue
		var apresentacao := ApresentacaoDeChefe.new()
		apresentacao.name = "ApresentacaoDeChefe"
		add_child(apresentacao)
		apresentacao.terminou.connect(func():
			if not dados.eh_mini:
				_fechar_arena(chefe)
			_fila_de_apresentacoes.pop_front()
			_proxima_apresentacao.call_deferred())
		apresentacao.iniciar(chefe, dados)
		return


## Chefe da fase: a barricada sobe em volta do jogador e do chefe até ele cair.
func _fechar_arena(chefe: Node3D) -> void:
	if encerrada or jogador == null or not is_instance_valid(chefe):
		return
	var arena := ArenaDoChefe.new()
	arena.name = "ArenaDoChefe"
	arena.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(arena)
	arena.montar(jogador.global_position, chefe.global_position)


## A trilha muda com a situação: exploração/tensão → horda → chefe → vitória/derrota.
func _ao_iniciar_horda() -> void:
	if dificuldade.chefe_em_combate or encerrada:
		return
	_musica_horda = 32.0
	Audio.tocar_musica("horda", 1.2)


func _atualizar_musica(delta: float) -> void:
	if _musica_horda <= 0.0:
		return
	_musica_horda -= delta
	if _musica_horda <= 0.0 and not dificuldade.chefe_em_combate and not encerrada:
		Audio.tocar_musica(fase.musica, 3.0)


func _ao_causar_dano(posicao: Vector3, valor: float, critico: bool, cor: Color) -> void:
	EfeitosVisuais.numero_de_dano(posicao, valor, critico, cor)


func _process(delta: float) -> void:
	_atualizar_mouse()
	if get_tree().paused or encerrada:
		return
	tempo += delta
	_atualizar_musica(delta)
	Salvamento.incrementar("tempo_jogado", delta)
	dificuldade.nivel_jogador = xp.nivel
	match etapa:
		Etapa.ANOITECENDO:
			_avancar_relogio()
		Etapa.SUFOCO:
			_avancar_sufoco(delta)
		Etapa.BONUS:
			pass


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausar") and pode_pausar() and not get_tree().paused:
		menu_pausa.abrir()
		get_viewport().set_input_as_handled()


func pode_pausar() -> bool:
	return not encerrada and not tela_melhorias.visible and jogador != null and jogador.pode_agir()


func _atualizar_mouse() -> void:
	var livre := get_tree().paused or encerrada or (jogador != null and not jogador.pode_agir())
	var desejado := Input.MOUSE_MODE_VISIBLE if livre else Input.MOUSE_MODE_CAPTURED
	if Input.mouse_mode != desejado and (desejado == Input.MOUSE_MODE_VISIBLE or get_window().has_focus()):
		Input.mouse_mode = desejado


# --- Relógio da fase ----------------------------------------------------------------------------
## 0 no início da fase, 1 quando o chefe chega (a barra de tempo do HUD).
## Na pista bônus: quanto do tempo dela já passou.
func progresso_do_tempo() -> float:
	if bonus:
		return bonus.fracao_do_tempo()
	return clampf(tempo / maxf(fase.duracao, 1.0), 0.0, 1.0) if fase else 0.0


## Hora do céu: 0 = fim de tarde, ~0.55 = noite, 1 = madrugada, 2 = amanhecer (fim do sufoco).
func hora_do_ceu() -> float:
	if bonus:
		return 0.36
	if etapa == Etapa.SUFOCO:
		return 1.0 + clampf(tempo_sufoco / DURACAO_SUFOCO, 0.0, 1.0)
	return progresso_do_tempo()


func _avancar_relogio() -> void:
	var progresso := progresso_do_tempo()
	if not _minichefe_chamado and progresso >= fase.fracao_minichefe:
		_minichefe_chamado = true
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "ANOITECEU. TEM COISA GRANDE NA RUA...", {})
		chefes.gerar_minichefe_da_fase()
	if progresso >= 1.0:
		etapa = Etapa.CHEFE
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "MADRUGADA! O CHEFE CHEGOU.", {})
		Audio.tocar("chefe_rugido", -6.0, 0.0, 0.7)
		chefes.invocar_chefe_final()


## Começa o sufoco: hordas muito mais fortes até o amanhecer.
func _iniciar_sufoco() -> void:
	etapa = Etapa.SUFOCO
	tempo_sufoco = 0.0
	dificuldade.chefe_em_combate = false
	dificuldade.sufoco = true
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "SUFOCO! AGUENTA ATÉ O AMANHECER.", {})
	Audio.tocar_musica("horda", 1.0)
	_musica_horda = 0.0
	ondas.gerar_horda()
	Eventos.sufoco_iniciado.emit(DURACAO_SUFOCO)


func _avancar_sufoco(delta: float) -> void:
	if jogador == null or jogador.estado == Jogador.Estado.MORTO:
		return
	tempo_sufoco += delta
	# Latinhas a cada segundo aguentado.
	_latinhas_fracao += LATINHAS_POR_SEGUNDO_SUFOCO * (1.0 + Corrida.ciclo * 0.5) * delta
	if _latinhas_fracao >= 1.0:
		var ganho := int(_latinhas_fracao)
		_latinhas_fracao -= ganho
		latinhas_sufoco += ganho
		Corrida.latinhas_coletadas += ganho
		Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
	# Um baú de melhoria por minuto, perto do jogador.
	if tempo_sufoco >= _proximo_bau:
		_proximo_bau += INTERVALO_BAU_SUFOCO
		baus_sufoco += 1
		var lado := jogador.direcao_frente().rotated(Vector3.UP, randf_range(-0.8, 0.8))
		recompensas.soltar("bau", jogador.global_position + lado * 4.0, 1.0)
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "BAÚ DO SUFOCO! (%d)" % baus_sufoco, {})
	if tempo_sufoco >= DURACAO_SUFOCO:
		_encerrar_sufoco(true)


## Fim do sufoco: no amanhecer (sobreviveu) ou na queda do jogador.
func _encerrar_sufoco(amanheceu: bool) -> void:
	if encerrada:
		return
	encerrada = true
	ondas.ativo = false
	dificuldade.sufoco = false
	if amanheceu:
		var bonus := int(BONUS_AMANHECER * (1.0 + Corrida.ciclo * 0.5))
		latinhas_sufoco += bonus
		Corrida.latinhas_coletadas += bonus
		Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "AMANHECEU! +%d LATINHAS" % bonus, {"fixo": true})
		Audio.tocar_musica("vitoria", 1.0)
		Eventos.amanheceu.emit()
	else:
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "O SUFOCO TE PEGOU... MAS VOCÊ AGUENTOU %s" % FuncoesAuxiliares.formatar_tempo(tempo_sufoco), {"fixo": true})
	var tempo_final := tempo
	await get_tree().create_timer(1.2).timeout
	inimigos.limpar_todos(true)
	recompensas.atrair_tudo()
	await get_tree().create_timer(1.6).timeout
	# Baús e níveis ainda abertos: termina as escolhas de melhoria antes de abrir o resumo.
	while melhorias.aberta or not melhorias.pendentes.is_empty():
		await melhorias.escolha_concluida
		await get_tree().process_frame
	_concluir(tempo_final, amanheceu)


# --- Conclusão --------------------------------------------------------------------------------
## Chefe derrotado: a fase não acaba ainda — começa o sufoco.
func _ao_derrotar_chefe_final(_dados: DadosDoChefe, _posicao: Vector3) -> void:
	if encerrada or etapa == Etapa.SUFOCO or bonus:
		return
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "CHEFE DERROTADO!", {"fixo": true})
	await get_tree().create_timer(2.5).timeout
	if not encerrada:
		_iniciar_sufoco()


func _concluir(tempo_final: float, amanheceu: bool) -> void:
	var bal := BancoDeDados.balanceamento()
	var pontos_da_fase := Corrida.pontuacao - pontos_no_inicio
	var estrelas := SistemaDeEstrelas.calcular(fase, pontos_da_fase)
	var estrelas_antes := Salvamento.estrelas_da_fase(fase.id)
	var pontos_bonus := pontuacao.adicionar(bal.pontos_fase_concluida + estrelas * bal.pontos_por_estrela)
	var latinhas := int((fase.recompensa_base + bal.latinhas_fase_concluida + estrelas * bal.latinhas_por_estrela) * (1.0 + Corrida.ciclo * 0.5))
	Corrida.latinhas_coletadas += latinhas
	# Vida cheia na próxima fase (o amanhecer e a queda no sufoco renovam o skatista).
	Corrida.vida = -1.0
	Corrida.tempo_total += tempo_final + tempo_sufoco
	_resultado = {
		"id_fase": String(fase.id), "nome": fase.nome, "indice": fase.indice, "ciclo": Corrida.ciclo,
		"tempo": tempo_final, "estrelas": estrelas, "estrelas_antes": estrelas_antes,
		"pontos_da_fase": pontos_da_fase, "amanheceu": amanheceu, "tempo_sufoco": tempo_sufoco,
		"latinhas_sufoco": latinhas_sufoco, "baus_sufoco": baus_sufoco,
		"pontos_bonus": pontos_bonus, "latinhas_bonus": latinhas, "pontuacao": Corrida.pontuacao,
		"abates": Corrida.abates, "nivel": xp.nivel, "melhor_combo": Corrida.melhor_combo,
		"metas": SistemaDeEstrelas.texto_das_metas(fase), "ultima_fase": fase.indice == BancoDeDados.total_de_fases() - 1,
		"melhor_combo_da_fase": melhor_combo_da_fase,
	}
	_resultado.merge(feitos)
	Corrida.registrar_fase_concluida(_resultado)
	var no_concluido := Corrida.no_em_jogo if Corrida.no_em_jogo != "" else MapaDaCorrida.no_da_fase(fase.indice)
	var mapa := Corrida.concluir_no(_resultado)
	_resultado["no"] = no_concluido
	_resultado["secreta"] = mapa["secreta"]
	_resultado["novo_ciclo"] = mapa["novo_ciclo"]
	if fase.indice == 0 and not Salvamento.tutorial_concluido():
		Salvamento.marcar_tutorial_concluido()
	Salvamento.salvar()
	Eventos.fase_concluida.emit(_resultado)
	Salvamento.marcar_primeira_corrida_feita()
	tela_fase_concluida.abrir(_resultado)


## Botão "Voltar ao mapa" da tela de conclusão. Depois do chefe final (fim do ciclo), a primeira
## vez toca a cutscene final com os créditos.
func seguir_para_proxima_fase() -> void:
	if bool(_resultado.get("novo_ciclo", false)) and not Salvamento.cutscene_vista("final"):
		Cenas.tocar_cutscene("final", Cenas.ir_para_mapa)
		return
	Cenas.ir_para_mapa()


## Botão "Salvar e sair" da tela de conclusão: a corrida fica salva no mapa.
func sair_apos_concluir() -> void:
	Corrida.vida = -1.0
	Corrida.salvar_checkpoint()
	Salvamento.salvar()
	Cenas.ir_para_menu()


# --- Pista bônus ----------------------------------------------------------------------------------
func _iniciar_bonus() -> void:
	etapa = Etapa.BONUS
	bonus = ModoBonus.new()
	bonus.name = "ModoBonus"
	bonus.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(bonus)
	bonus.configurar(self, Corrida.bonus_atual)
	bonus.terminou.connect(_ao_terminar_bonus)


func _ao_terminar_bonus(sucesso: bool) -> void:
	if encerrada:
		return
	encerrada = true
	ondas.ativo = false
	var tempo_final := tempo
	await get_tree().create_timer(1.2).timeout
	inimigos.limpar_todos(true)
	recompensas.atrair_tudo()
	await get_tree().create_timer(1.0).timeout
	while melhorias.aberta or not melhorias.pendentes.is_empty():
		await melhorias.escolha_concluida
		await get_tree().process_frame
	_concluir_bonus(sucesso, tempo_final)


func _concluir_bonus(sucesso: bool, tempo_final: float) -> void:
	Corrida.vida = -1.0
	Corrida.tempo_total += tempo_final
	_resultado = {
		"bonus": true, "sucesso": sucesso, "no": bonus.id, "nome": MapaDaCorrida.nome(bonus.id), "regra": bonus.regra,
		"progresso": bonus.progresso, "meta": bonus.meta, "tempo": tempo_final, "latinhas_bonus": bonus.premio_latinhas,
		"pontuacao": Corrida.pontuacao, "abates": Corrida.abates, "nivel": xp.nivel, "melhor_combo": Corrida.melhor_combo,
		"indice": fase.indice, "ciclo": Corrida.ciclo, "estrelas": 0, "estrelas_antes": 0,
	}
	Corrida.transferir_latinhas()
	Corrida.concluir_no(_resultado, sucesso)
	if sucesso:
		Salvamento.incrementar("bonus_concluidos")
	Salvamento.salvar()
	Salvamento.marcar_primeira_corrida_feita()
	tela_fase_concluida.abrir(_resultado)


# --- Fim de jogo --------------------------------------------------------------------------------
func _ao_morrer_jogador() -> void:
	if encerrada:
		return
	if bonus:
		# Cair na pista bônus não encerra a corrida: só fecha o bônus.
		bonus.encerrar(false)
		return
	if etapa == Etapa.SUFOCO:
		# Cair no sufoco não encerra a corrida: leva o prêmio do que aguentou.
		_encerrar_sufoco(false)
		return
	encerrada = true
	ondas.ativo = false
	# Os números da corrida são fechados na hora (nada se perde se o jogo fechar na cena).
	Corrida.tempo_total += tempo
	var resumo := Corrida.encerrar("morte")
	Salvamento.salvar()
	Audio.parar_musica(1.2)
	var cena := CenaDeMorte.new()
	cena.name = "CenaDeMorte"
	add_child(cena)
	cena.iniciar(jogador, get_node_or_null("Interface/HUD") as Control)
	await cena.terminou
	Audio.tocar_musica("derrota", 1.5)
	Salvamento.marcar_primeira_corrida_feita()
	tela_game_over.abrir(resumo)
	cena.revelar()


## Abandonar a corrida pelo menu de pausa.
func abandonar_corrida() -> void:
	encerrada = true
	Corrida.encerrar("abandono")
	Salvamento.salvar()
	Cenas.ir_para_menu()


func tempo_da_fase() -> float:
	return tempo
