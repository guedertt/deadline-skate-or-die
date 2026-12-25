class_name GerenciadorDeFases
extends Node3D
## Orquestra uma fase: monta a pista e o ambiente, cria o jogador, liga todos os sistemas,
## controla o relógio da fase, a conclusão (estrelas e recompensas), o fim de jogo e o mouse.
##
## A fase é guiada pelo tempo (DadosDaFase.duracao):
##   ANOITECENDO — do fim de tarde à madrugada; o minichefe chega de noite (fracao_minichefe).
##   CHEFE       — o tempo acabou: madrugada, o chefe final chega.
##   A fase é VENCIDA na queda do chefe: tudo é registrado e salvo ali (_registrar_vitoria).
##   SUFOCO      — prêmio extra: 3 minutos de hordas muito fortes até o amanhecer. Cada segundo
##                 rende latinhas e cada 30 s um baú, cada um melhor. Um portão abre logo no começo:
##                 quem sai leva tudo. Morrer aqui NÃO encerra a corrida, mas custa metade das
##                 latinhas do Sufoco. A próxima fase começa com vida cheia.

enum Etapa { ANOITECENDO, CHEFE, SUFOCO, BONUS }

## Do chefe derrotado até o amanhecer (segundos).
const DURACAO_SUFOCO := 180.0
## Latinhas por segundo aguentado em cada ato do sufoco (antes do bônus de ciclo).
const LATINHAS_POR_SEGUNDO_SUFOCO := [1.0, 1.0, 3.0]
## Latinhas dentro dos baús 4 e 5 e do baú do amanhecer.
const LATINHAS_DO_BAU := {4: 60, 5: 100, 6: 200}
## Um baú a cada tantos segundos de sufoco, cada um melhor (SistemaDeMelhorias.BAUS_DO_SUFOCO).
## O sexto é o do amanhecer.
const INTERVALO_BAU_SUFOCO := 30.0
const BAU_DO_AMANHECER := 6
const LUZ_DA_MANHA := 1.6
## Quando o portão de saída sobe.
const SAIDA_DO_SUFOCO_EM := 10.0
## Quem cai no sufoco perde esta parte das latinhas ganhas nele.
const PERDA_NA_QUEDA := 0.5
## Bônus de latinhas por chegar ao amanhecer.
const BONUS_AMANHECER := 240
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
var mochila: TelaDaMochila
## Viatura do perímetro (só nas pistas com avenida isolada em volta).
var entrada: EntradaDaFase
var patrulha: PatrulhaPolicial
var tempo := 0.0
var etapa := Etapa.ANOITECENDO
var encerrada := false
var tempo_sufoco := 0.0
var latinhas_sufoco := 0
var baus_sufoco := 0
var saida_do_sufoco: PortaoDoSufoco
## Última contagem de latinhas da corrida vista no sufoco (tudo que entra conta como do sufoco).
var _latinhas_vistas := 0
## Centro (x, z) e raio da arena do chefe: a saída sobe na borda dela.
var _arena := Vector3.ZERO
## Pontuação da corrida no início desta fase (as estrelas contam só os pontos feitos aqui).
var pontos_no_inicio := 0
var _latinhas_fracao := 0.0
var _proximo_bau := INTERVALO_BAU_SUFOCO
var _minichefe_chamado := false
var _minichefe_voltou := false
## Amanhecer: a luz limpa entra de 0 a 1 em LUZ_DA_MANHA segundos.
var _luz_da_manha := 0.0
## Tempo restante da música de horda antes de voltar à trilha da fase.
var _musica_horda := 0.0
var _resultado: Dictionary = {}
## O chefe caiu: a fase já é do jogador, aconteça o que acontecer.
var vencida := false
## O que a vitória já pagou nesta fase (o fim do Sufoco paga só a diferença).
var _pago := {"estrelas": 0, "pontos": 0, "latinhas": 0, "tempo": 0.0, "secreta": false}
var _estrelas_antes := 0
## Chefes esperando a vez da apresentação: [chefe, dados].
var _fila_de_apresentacoes: Array = []
## Maior combo feito nesta fase (saída secreta do Metrô).
var melhor_combo_da_fase := 0
## Feitos que abrem saídas secretas (Eventos.feito_da_fase): entram no resultado da fase.
var feitos: Dictionary = {}
## Regras da pista bônus (null numa fase normal).
var bonus: ModoBonus
## Caiu do skate desde que o chefe da fase apareceu? (desafio da Algema)
var caiu_no_chefe := false
## Entre uma onda e outra (Eventos.respiro_iniciado).
var em_respiro := false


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
	Audio.trilha.preparar_fase(fase.musica)
	Audio.tocar_musica(fase.musica, 2.0)
	Eventos.fase_iniciada.emit(fase)
	FitasNovas.criar(self, pode_mostrar_fita)
	PecaNova.criar(self, func() -> bool: return tela_fase_concluida.visible,
		func() -> bool: return pode_abrir_mochila() and entrada == null and Engine.time_scale > 0.99)
	var nome := _por_nome_da_fase()
	if EntradaDaFase.ativa and pista:
		entrada = EntradaDaFase.new()
		entrada.name = "EntradaDaFase"
		add_child(entrada)
		entrada.terminou.connect(_comecar)
		entrada.iniciar(jogador, nome, pista.recheio.vista_forte if pista.recheio else [], $Interface/HUD)
	else:
		_comecar()


## O jogo solta: pista bônus, tutorial da primeira partida ou a fase normal.
func _comecar() -> void:
	entrada = null
	if Corrida.em_bonus():
		_iniciar_bonus()
		return
	if fase.indice == 0 and Corrida.ciclo == 0 and Configuracoes.mostrar_tutorial and not Salvamento.tutorial_concluido():
		tutorial.iniciar(jogador)


## O nome do lugar como objeto do cenário, no caminho do skatista.
func _por_nome_da_fase() -> NomeDaFase:
	if pista == null:
		return null
	var lugar := String(MapaDaCorrida.no(Corrida.bonus_atual).get("fase", "pista_velha")) if Corrida.em_bonus() else String(fase.id)
	var estilo: NomeDaFase.Estilo = NomeDaFase.ESTILOS.get(lugar, NomeDaFase.Estilo.MURO)
	# O muro taparia a pista bônus: lá a Pista Velha usa a placa de rua.
	if Corrida.em_bonus() and estilo == NomeDaFase.Estilo.MURO:
		estilo = NomeDaFase.Estilo.ESTACAO
	var nome := NomeDaFase.criar(estilo, "B" if Corrida.em_bonus() else str(fase.indice + 1), Corrida.nome_da_fase_atual().get_slice(" (Ciclo", 0).trim_prefix("A "))
	var onde: Array = pista.recheio.nome_em if pista.recheio else [pista.ponto_inicial * Vector3(1, 0, 1)
		+ Vector3(sin(pista.rumo_inicial), 0, cos(pista.rumo_inicial)) * 11.0, rad_to_deg(pista.rumo_inicial) + 180.0]
	nome.position = onde[0]
	nome.rotation.y = deg_to_rad(onde[1])
	add_child(nome)
	return nome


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
	if pista and pista.recheio:
		ondas.situacoes = pista.recheio.situacoes
	melhorias.configurar(jogador)
	xp.configurar(jogador, melhorias)
	recompensas.configurar(jogador, xp, melhorias)
	chefes.configurar(fase, jogador, recompensas, pontuacao, pista.ponto_arena if pista else Vector3.ZERO)
	chefes.chefe_final_derrotado.connect(_ao_derrotar_chefe_final)
	melhorias.escolha_solicitada.connect(tela_melhorias.abrir)
	mochila = TelaDaMochila.new()
	mochila.name = "TelaDaMochila"
	mochila.jogador = jogador
	$Interface.add_child(mochila)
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
	jogador.skate.caiu.connect(func(_motivo: String) -> void: caiu_no_chefe = true)
	Eventos.horda_iniciada.connect(_ao_iniciar_horda)
	Eventos.respiro_iniciado.connect(_ao_iniciar_respiro)
	Eventos.respiro_terminado.connect(_ao_terminar_respiro)
	Eventos.dano_causado.connect(_ao_causar_dano)
	Eventos.combo_atualizado.connect(_ao_atualizar_combo)
	Eventos.feito_da_fase.connect(func(id: String) -> void: feitos[id] = true)


func _ao_atualizar_combo(contagem: int, _mult: float, _nomes: PackedStringArray, _pontos: int) -> void:
	melhor_combo_da_fase = maxi(melhor_combo_da_fase, contagem)


func _ao_surgir_chefe(chefe: Node, dados: DadosDoChefe) -> void:
	if etapa == Etapa.SUFOCO:
		return  # o minichefe de volta: sem parar o jogo
	if not dados.eh_mini:
		caiu_no_chefe = false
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
	arena.montar(jogador.global_position, chefe.global_position, (chefe as Chefe).raio_de_acerto() if chefe is Chefe else 1.0)
	_arena = Vector3(arena.centro.x, arena.raio, arena.centro.z)


func _ao_iniciar_horda() -> void:
	if dificuldade.chefe_em_combate or encerrada:
		return
	_musica_horda = 32.0


## Entre uma onda e outra: a trilha fica só no baixo e chimbal, e as gemas de perto vêm sozinhas.
func _ao_iniciar_respiro(_duracao: float) -> void:
	if encerrada:
		return
	em_respiro = true
	_musica_horda = 0.0
	recompensas.puxar_gemas(20.0)


func _ao_terminar_respiro() -> void:
	em_respiro = false


## A fita nova passa na filmadora no resultado, na morte ou num respiro calmo entre ondas: nunca no meio de combo,
## corrimão, carta, chefe ou de outra tela.
func pode_mostrar_fita() -> bool:
	if mochila.visible:
		return false
	if tela_fase_concluida.visible or tela_game_over.visible:
		return true
	return em_respiro and entrada == null and pode_abrir_mochila() and melhorias.pendentes.is_empty() and Engine.time_scale > 0.99 \
		and not dificuldade.chefe_em_combate and jogador.combos.contagem == 0 and not jogador.corrimao.no_trilho() and jogador.is_on_floor() \
		and (get_node("PecaNova") as PecaNova).mostrando == null


## A trilha segue a partida: Sufoco (uma faixa por minuto), a luta com chefe, ou a etapa da fase pelo relógio.
func _atualizar_musica(delta: float) -> void:
	_musica_horda = maxf(_musica_horda - delta, 0.0)
	if etapa == Etapa.SUFOCO:
		Audio.pedir_musica("sufoco_%d" % clampi(1 + int(tempo_sufoco / 60.0), 1, 3))
		return
	var luta := chefes.musica_da_luta()
	if luta != "":
		Audio.pedir_musica(luta)
		return
	var situacao := "respiro" if em_respiro else ("horda" if _musica_horda > 0.0 else "cheia")
	Audio.pedir_musica(TrilhaSonora.nome_da_etapa(fase.musica, TrilhaSonora.etapa_do_progresso(progresso_do_tempo())), situacao)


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
	elif evento.is_action_pressed("mochila") and pode_abrir_mochila():
		mochila.abrir()
		get_viewport().set_input_as_handled()


func pode_pausar() -> bool:
	return not encerrada and not TrocaDeForma.em_curso and not tela_melhorias.visible and jogador != null and jogador.pode_agir()


## A mochila não abre durante cartas, cutscene, morte nem apresentação de chefe.
func pode_abrir_mochila() -> bool:
	return pode_pausar() and not get_tree().paused and not melhorias.aberta and _fila_de_apresentacoes.is_empty()


func _atualizar_mouse() -> void:
	if Configuracoes.no_celular():
		return  # não há mouse para prender
	var livre := (get_tree().paused and not PichacaoDoMuro.em_curso and not TrocaDeForma.em_curso) or encerrada or (jogador != null and not jogador.pode_agir())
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
		return 1.0 + _luz_da_manha
	return progresso_do_tempo()


## Quanto o Sufoco já avermelhou o mundo (0 a 1): cresce o tempo todo e some com a luz da manhã.
func vermelho_do_sufoco() -> float:
	if etapa != Etapa.SUFOCO:
		return 0.0
	return clampf(tempo_sufoco / DURACAO_SUFOCO, 0.0, 1.0) * (1.0 - _luz_da_manha)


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
	_latinhas_vistas = Corrida.latinhas_coletadas
	dificuldade.chefe_em_combate = false
	dificuldade.sufoco = true
	pontuacao.fator = BancoDeDados.balanceamento().pontos_no_sufoco
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "SUFOCO! AGUENTA ATÉ O AMANHECER.", {})
	_musica_horda = 0.0
	ondas.gerar_horda()


func _avancar_sufoco(delta: float) -> void:
	if jogador == null or jogador.estado == Jogador.Estado.MORTO:
		return
	tempo_sufoco += delta
	dificuldade.tempo_sufoco = tempo_sufoco
	inimigos.mult_velocidade = dificuldade.mult_velocidade()
	jogador.mult_cura = dificuldade.mult_cura()
	if dificuldade.ato() == 3 and not _minichefe_voltou:
		_minichefe_voltou = true
		chefes.trazer_minichefe_de_volta()
	# Latinhas a cada segundo aguentado.
	_latinhas_fracao += float(LATINHAS_POR_SEGUNDO_SUFOCO[dificuldade.ato() - 1]) * (1.0 + Corrida.ciclo * 0.5) * Corrida.dificuldade().mult_latinhas * delta
	if _latinhas_fracao >= 1.0:
		var ganho := int(_latinhas_fracao)
		_latinhas_fracao -= ganho
		Corrida.latinhas_coletadas += ganho
		Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
	_contar_latinhas()
	if saida_do_sufoco == null and tempo_sufoco >= SAIDA_DO_SUFOCO_EM:
		_abrir_saida()
	# Um baú a cada 30 s, perto do jogador. O último é o do amanhecer.
	if tempo_sufoco >= _proximo_bau and _proximo_bau < DURACAO_SUFOCO:
		_proximo_bau += INTERVALO_BAU_SUFOCO
		baus_sufoco += 1
		var lado := jogador.direcao_frente().rotated(Vector3.UP, randf_range(-0.8, 0.8))
		recompensas.soltar("bau", jogador.global_position + lado * 4.0, 10.0 + baus_sufoco)
		_latinhas_do_bau(baus_sufoco)
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "CAIU O BAÚ %d!" % baus_sufoco, {})
	if tempo_sufoco >= DURACAO_SUFOCO:
		_encerrar_sufoco("amanheceu")


func _latinhas_do_bau(numero: int) -> void:
	if LATINHAS_DO_BAU.has(numero):
		var quantas := int(int(LATINHAS_DO_BAU[numero]) * Corrida.dificuldade().mult_latinhas)
		Corrida.latinhas_coletadas += quantas
		Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)


## Tudo que entrou desde a última conta (por segundo ou apanhado no chão) é latinha do sufoco.
func _contar_latinhas() -> void:
	latinhas_sufoco += maxi(Corrida.latinhas_coletadas - _latinhas_vistas, 0)
	_latinhas_vistas = Corrida.latinhas_coletadas


## Cabe o portão com o caminho livre na frente (sem parede nem copa encostada) e dá para vê-lo do centro?
func _aberto_para_o_portao(ponto: Vector3, centro: Vector3) -> bool:
	var para := FuncoesAuxiliares.achatar(centro - ponto)
	if para.length() < 0.5:
		return true
	para = para.normalized()
	# Longe dos corrimãos: quem chega de skate engataria no grind e passaria direto.
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		var trilho := no as Trilho
		var perto := Geometry3D.get_closest_point_to_segment(ponto + para * 1.5, trilho.ponto_em(0.0), trilho.ponto_em(1.0))
		if perto.distance_to(ponto + para * 1.5) < 4.0:
			return false
	var espaco := get_world_3d().direct_space_state
	# Chão plano na frente: em cima de uma rampa o skate escorre para longe enquanto segura o botão.
	var lado := para.cross(Vector3.UP)
	var alturas := PackedFloat32Array()
	for q: Vector3 in [Vector3.ZERO, para * 1.5, para * 3.5, para * 5.5, para * 1.5 + lado * 2.0, para * 1.5 - lado * 2.0, para * 3.5 + lado * 2.0, para * 3.5 - lado * 2.0]:
		var raio := PhysicsRayQueryParameters3D.create(ponto + q + Vector3(0, 2.5, 0), ponto + q - Vector3(0, 3.0, 0), Constantes.CAMADA_MUNDO)
		var bateu := espaco.intersect_ray(raio)
		alturas.append((bateu["position"] as Vector3).y if not bateu.is_empty() else -99.0)
	var ordenadas := Array(alturas)
	if float(ordenadas.max()) - float(ordenadas.min()) > 0.15:
		return false
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(6.0, 3.0, 8.0)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = caixa
	consulta.collision_mask = Constantes.CAMADA_MUNDO
	consulta.transform = Transform3D(Basis(Vector3.UP, FuncoesAuxiliares.rumo_da_direcao(para)), ponto + para * 2.5 + Vector3(0, 2.0, 0))
	return espaco.intersect_shape(consulta, 1).is_empty()


## Distâncias do centro (em raios da arena) tentadas para o portão, na ordem.
const VOLTAS_DO_PORTAO := [1.0, 0.75, 0.5, 0.88, 0.62, 0.36, 1.2, 1.45, 1.75, 2.1]


## O portão sobe na borda da arena do chefe, no ponto livre mais perto do jogador.
func _abrir_saida() -> void:
	saida_do_sufoco = PortaoDoSufoco.new()
	saida_do_sufoco.name = "PortaoDoSufoco"
	saida_do_sufoco.process_mode = Node.PROCESS_MODE_PAUSABLE
	var centro := Vector3(_arena.x, jogador.global_position.y, _arena.z) if _arena.y > 0.0 else jogador.global_position
	var raio := _arena.y - 1.5 if _arena.y > 0.0 else 12.0
	var de := FuncoesAuxiliares.achatar(jogador.global_position - centro)
	var angulo := atan2(de.z, de.x) if de.length() > 0.5 else 0.0
	var ponto := jogador.global_position
	# Voltas de 16 pontos: da borda para o centro e, se nada servir (lugar apertado), para fora da arena.
	for i in VOLTAS_DO_PORTAO.size() * 16:
		var a := angulo + PI / 8.0 * ceilf((i % 16) / 2.0) * (1.0 if i % 2 == 0 else -1.0)
		var ideal := centro + Vector3(cos(a), 0, sin(a)) * raio * float(VOLTAS_DO_PORTAO[i / 16])
		var livre := inimigos.ponto_navegavel(ideal)
		if FuncoesAuxiliares.distancia_horizontal(livre, ideal) < 1.5 and FuncoesAuxiliares.distancia_horizontal(livre, jogador.global_position) > 5.0 and _aberto_para_o_portao(livre, centro):
			ponto = livre
			break
	saida_do_sufoco.quanto_leva = func() -> int: return latinhas_sufoco
	add_child(saida_do_sufoco)
	saida_do_sufoco.global_position = ponto
	var olhar := FuncoesAuxiliares.achatar(centro - ponto)
	saida_do_sufoco.rotation.y = FuncoesAuxiliares.rumo_da_direcao(olhar) if olhar.length() > 0.5 else 0.0
	saida_do_sufoco.saiu.connect(_encerrar_sufoco.bind("saiu"))
	Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "A SAÍDA ABRIU: SAIA COM TUDO OU ARRISQUE MAIS.", {})


## Fim do sufoco: "amanheceu" (aguentou tudo), "saiu" (pelo portão) ou "caiu".
func _encerrar_sufoco(como: String) -> void:
	if encerrada:
		return
	encerrada = true
	ondas.ativo = false
	dificuldade.sufoco = false
	inimigos.mult_velocidade = 1.0
	pontuacao.fator = 1.0
	_contar_latinhas()
	var amanheceu := como == "amanheceu"
	var perdidas := 0
	jogador.esquivar(30.0)
	if amanheceu:
		create_tween().tween_property(self, "_luz_da_manha", 1.0, LUZ_DA_MANHA)
		var bonus := int(BONUS_AMANHECER * (1.0 + Corrida.ciclo * 0.5) * Corrida.dificuldade().mult_latinhas)
		baus_sufoco += 1
		Corrida.latinhas_coletadas += bonus
		_latinhas_do_bau(BAU_DO_AMANHECER)
		_contar_latinhas()
		Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "AMANHECEU! +%d LATINHAS" % bonus, {"fixo": true})
		Audio.tocar_musica("vitoria", 1.0)
		Salvamento.registrar_amanhecer(String(fase.id))
		Eventos.amanheceu.emit()
		# As cartas pausam o jogo: esperam a luz da manhã entrar.
		melhorias.solicitar_escolha("sufoco_%d" % BAU_DO_AMANHECER, LUZ_DA_MANHA + 0.3)
	elif como == "saiu":
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "SAIU COM TUDO: +%d LATINHAS" % latinhas_sufoco, {"fixo": true})
		Audio.tocar_musica("vitoria", 1.0)
	else:
		perdidas = int(latinhas_sufoco * PERDA_NA_QUEDA)
		latinhas_sufoco -= perdidas
		Corrida.latinhas_coletadas -= perdidas
		Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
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
	_concluir(tempo_final, como, perdidas)


# --- Conclusão --------------------------------------------------------------------------------
## Chefe derrotado: a fase está vencida e salva. Ela não acaba ainda: começa o sufoco.
func _ao_derrotar_chefe_final(_dados: DadosDoChefe, _posicao: Vector3) -> void:
	if encerrada or etapa == Etapa.SUFOCO or bonus:
		return
	_registrar_vitoria()
	if Corrida.dificuldade_id == "deadline" and not caiu_no_chefe:
		Salvamento.registrar_maximo("chefe_sem_cair_no_deadline", 1)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "FASE VENCIDA! O RESTO É LUCRO.", {"fixo": true})
	await get_tree().create_timer(2.5).timeout
	if not encerrada:
		_iniciar_sufoco()


## Pontos feitos jogando nesta fase (sem o prêmio por vencer): são eles que valem estrelas.
func pontos_da_fase() -> int:
	return Corrida.pontuacao - pontos_no_inicio - int(_pago["pontos"])


## A queda do chefe: nó concluído, estrelas, latinhas e cutscene de ligação, tudo gravado na hora.
## Fechar o jogo daqui em diante não tira a vitória.
func _registrar_vitoria() -> void:
	if vencida:
		return
	vencida = true
	_estrelas_antes = Salvamento.estrelas_da_fase(fase.id)
	_latinhas_vistas = Corrida.latinhas_coletadas
	_pagar_vitoria(true, tempo)
	_montar_resultado(tempo, "venceu", 0)
	Corrida.registrar_fase_concluida(_resultado)
	_pago["secreta"] = Corrida.vencer_no(_resultado)
	# Vida cheia na próxima fase (o amanhecer e a queda no sufoco renovam o skatista).
	Corrida.vida = -1.0
	# Daqui em diante, fechar o jogo reabre na escolha do que vai na mochila.
	Corrida.escolha_pendente = true
	if fase.indice == 0 and not Salvamento.tutorial_concluido():
		Salvamento.marcar_tutorial_concluido()
	Salvamento.marcar_primeira_corrida_feita()
	Salvamento.guardar_cutscene_pendente(CatalogoDeCutscenes.depois_da_fase(String(fase.id)))
	Corrida.salvar_checkpoint()
	_latinhas_vistas = Corrida.latinhas_coletadas


## Paga o que a vitória vale com os pontos de agora: na primeira vez a base e as estrelas; depois, só as
## estrelas que entraram desde então.
func _pagar_vitoria(primeira: bool, tempo_agora: float) -> void:
	var bal := BancoDeDados.balanceamento()
	var estrelas := maxi(SistemaDeEstrelas.calcular(fase, pontos_da_fase()), int(_pago["estrelas"]))
	var novas := estrelas - int(_pago["estrelas"])
	var pontos := novas * bal.pontos_por_estrela + (bal.pontos_fase_concluida if primeira else 0)
	var valor := novas * bal.latinhas_por_estrela + (fase.recompensa_base + bal.latinhas_fase_concluida if primeira else 0)
	var latinhas := int(valor * (1.0 + Corrida.ciclo * 0.5) * Corrida.dificuldade().mult_latinhas)
	if pontos > 0:
		_pago["pontos"] += pontuacao.adicionar(pontos)
	Corrida.latinhas_coletadas += latinhas
	Corrida.tempo_total += tempo_agora - float(_pago["tempo"])  # O relógio da fase já inclui o sufoco.
	_pago["estrelas"] = estrelas
	_pago["latinhas"] += latinhas
	_pago["tempo"] = tempo_agora


func _montar_resultado(tempo_final: float, como: String, latinhas_perdidas: int) -> void:
	_resultado = {
		"id_fase": String(fase.id), "nome": fase.nome, "indice": fase.indice, "ciclo": Corrida.ciclo,
		"tempo": tempo_final, "estrelas": _pago["estrelas"], "estrelas_antes": _estrelas_antes,
		"pontos_da_fase": pontos_da_fase(), "amanheceu": como == "amanheceu", "saiu": como == "saiu", "latinhas_perdidas": latinhas_perdidas, "tempo_sufoco": tempo_sufoco,
		"latinhas_sufoco": latinhas_sufoco, "baus_sufoco": baus_sufoco,
		"pontos_bonus": _pago["pontos"], "latinhas_bonus": _pago["latinhas"], "pontuacao": Corrida.pontuacao,
		"abates": Corrida.abates, "nivel": xp.nivel, "melhor_combo": Corrida.melhor_combo,
		"metas": SistemaDeEstrelas.texto_das_metas(fase), "ultima_fase": fase.indice == BancoDeDados.total_de_fases() - 1,
		"melhor_combo_da_fase": melhor_combo_da_fase,
	}
	_resultado.merge(feitos)


## Fim do sufoco: acerta pontos, estrelas e latinhas com o que ele rendeu, fecha o ciclo na última fase e
## mostra o resultado.
func _concluir(tempo_final: float, como: String, latinhas_perdidas := 0) -> void:
	_registrar_vitoria()
	_pagar_vitoria(false, tempo_final)
	_montar_resultado(tempo_final, como, latinhas_perdidas)
	Corrida.atualizar_fase_concluida(_resultado)
	_resultado["no"] = Corrida.no_da_vez()
	var mapa := Corrida.concluir_no(_resultado)
	_resultado["secreta"] = mapa["secreta"] or _pago["secreta"]
	_resultado["novo_ciclo"] = mapa["novo_ciclo"]
	Corrida.salvar_checkpoint()
	Eventos.fase_concluida.emit(_resultado)
	tela_fase_concluida.abrir(_resultado)


## Botão "Voltar ao mapa" da tela de conclusão. Na primeira vitória, a ligação da história (ou a final, com os
## créditos) toca antes do mapa.
func seguir_para_proxima_fase() -> void:
	if Corrida.escolha_pendente:
		mochila.abrir_escolha()
		if Corrida.escolha_pendente:
			await mochila.escolha_feita
	# A fase velha para aqui: XP que ainda voasse enquanto a tela escurece devolveria o nível antigo à corrida.
	get_tree().paused = true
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
		CaminhoDasFitas.entregar("bonus:" + bonus.id)
		Salvamento.registrar_bonus_vencido(bonus.id)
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
	if vencida:
		# Cair depois do chefe não encerra a corrida: leva o prêmio do que aguentou.
		_encerrar_sufoco("caiu")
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
