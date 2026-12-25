extends Node
## Autoload "Cenas": troca de cenas com transição em fade e atalhos do fluxo do jogo
## (menu → corrida → próxima fase → fim de jogo).

var _camada: CanvasLayer
var _cortina: ColorRect
var _carregando: Label
var _trocando := false
var _cena_trocada := false
var _proxima := ""
## Só nos testes: recebe o caminho no lugar da troca de verdade.
var desvio := Callable()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_camada = CanvasLayer.new()
	_camada.layer = 100
	add_child(_camada)
	_cortina = ColorRect.new()
	_cortina.color = Color(0.02, 0.01, 0.03, 0.0)
	_cortina.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camada.add_child(_cortina)
	if Configuracoes.no_celular():
		# O celular leva mais tempo montando a cena: tela preta e calada parece travamento.
		_carregando = TemaDaInterface.rotulo("CARREGANDO...", 30, Constantes.COR_PAPEL, true, 0)
		_carregando.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_carregando.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_carregando.grow_vertical = Control.GROW_DIRECTION_BOTH
		_carregando.visible = false
		_camada.add_child(_carregando)
	# Fechar a janela passa pelo mesmo caminho do botão SAIR (salva e solta o áudio antes).
	get_tree().auto_accept_quit = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		sair_do_jogo()


## Encerra o jogo de forma limpa: grava progresso e configurações e libera o áudio.
func sair_do_jogo() -> void:
	var cena := get_tree().current_scene
	if cena is MapaMundi:
		(cena as MapaMundi).guardar()
	Salvamento.salvar()
	Configuracoes.salvar()
	Audio.liberar_tudo()
	await get_tree().create_timer(0.15, true, false, true).timeout
	get_tree().quit()


func trocar_para(caminho: String, duracao: float = 0.35) -> void:
	if desvio.is_valid():
		desvio.call(caminho)
		return
	if _trocando:
		# A cena nova já entrou e só falta a cortina abrir: o pedido espera a vez, não se perde.
		if _cena_trocada:
			_proxima = caminho
		return
	_trocando = true
	_cena_trocada = false
	_cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	var entrada := create_tween()
	entrada.tween_property(_cortina, "color:a", 1.0, duracao)
	await entrada.finished
	if _carregando:
		# Um quadro com o aviso na tela antes de a montagem travar o desenho.
		_carregando.visible = true
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().paused = false
	Engine.time_scale = 1.0
	Audio.parar_todos_os_loops()
	Audio.parar_ambiente()
	Audio.abafar(false, 0.0)
	var erro := get_tree().change_scene_to_file(caminho)
	if erro != OK:
		push_error("Falha ao carregar a cena %s (%s)." % [caminho, error_string(erro)])
	_cena_trocada = true
	await get_tree().process_frame
	await get_tree().process_frame
	if _carregando:
		_carregando.visible = false
	var saida := create_tween()
	saida.tween_property(_cortina, "color:a", 0.0, duracao)
	await saida.finished
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trocando = false
	if _proxima != "":
		var seguinte := _proxima
		_proxima = ""
		trocar_para(seguinte)


# --- Atalhos do fluxo ---------------------------------------------------------------
func ir_para_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	trocar_para(Constantes.CENA_MENU_PRINCIPAL)


func ir_para_garagem() -> void:
	trocar_para(Constantes.CENA_GARAGEM)


## Nova corrida: começa no mapa-múndi, em frente à Pista Velha. A que estiver salva é encerrada antes.
func iniciar_nova_corrida(personagem: String, dificuldade := "") -> void:
	Corrida.encerrar_salva()
	Corrida.nova_corrida(personagem, dificuldade)
	# A ligação de uma ponte que fechou não toca fora de hora: ela volta quando a fase for vencida de novo.
	if Salvamento.cutscene_pendente().begins_with("ligacao_"):
		Salvamento.guardar_cutscene_pendente("")
	Corrida.salvar_checkpoint()
	_abrir_mapa()


## "Continuar": a corrida salva volta para o mapa, no nó em que o skatista parou.
func continuar_corrida() -> bool:
	if not Corrida.restaurar(Salvamento.corrida_salva()):
		return false
	# O jogo fechou no Sufoco da última fase: o ciclo fecha agora, e o final toca.
	if Corrida.fechar_ciclo():
		Corrida.salvar_checkpoint()
	_abrir_mapa()
	return true


func ir_para_mapa() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Corrida.salvar_checkpoint()
	_abrir_mapa()


## O mapa, com a cutscene pendente antes (a ligação da fase vencida ou a final). Quem saiu pelo "Salvar e
## sair" vê a dele quando voltar.
func _abrir_mapa() -> void:
	var pendente := Salvamento.cutscene_pendente()
	if pendente != "":
		tocar_cutscene(pendente, trocar_para.bind(Constantes.CENA_MAPA))
		return
	trocar_para(Constantes.CENA_MAPA)


## Entra numa fase ou pista bônus do mapa.
func entrar_no_do_mapa(id: String) -> void:
	var cutscene := CatalogoDeCutscenes.da_fase(id)
	if cutscene != "" and not Salvamento.cutscene_vista(cutscene):
		tocar_cutscene(cutscene, _entrar_direto.bind(id))
		return
	_entrar_direto(id)


func _entrar_direto(id: String) -> void:
	Corrida.entrar_no(id)
	trocar_para(Constantes.CENA_JOGO)


## Cutscene da história (CenaDeCutscene lê `cutscene_atual`). `depois` roda quando ela acaba
## (ou é pulada); sem `depois`, volta ao menu (rever pelo menu do Esc).
var cutscene_atual := ""
## A última cutscene foi pulada (ESC segurado) em vez de assistida até o fim.
var cutscene_pulada := false
var _depois_da_cutscene := Callable()
## Na primeira intro, a cutscene pergunta se o jogador quer o tutorial antes da Fase 1.
var perguntar_tutorial := false
## O mapa abre já com a escolha da dificuldade na porta da primeira fase (primeira vez no jogo).
var perguntar_dificuldade := false


func tocar_cutscene(id: String, depois := Callable()) -> void:
	cutscene_atual = id
	_depois_da_cutscene = depois
	trocar_para(Constantes.CENA_CUTSCENE)


## "Ver em sequência" (rever cutscenes): uma atrás da outra; pular qualquer uma volta para a loja.
func tocar_em_sequencia(ids: Array[String]) -> void:
	if ids.is_empty():
		ir_para_menu()
		return
	tocar_cutscene(ids[0], _seguir_sequencia.bind(ids.slice(1)))


func _seguir_sequencia(resto: Array[String]) -> void:
	if cutscene_pulada:
		ir_para_menu()
	else:
		tocar_em_sequencia(resto)


## Chamado pela CenaDeCutscene no fim.
func cutscene_terminou() -> void:
	var id := cutscene_atual
	cutscene_atual = ""
	Salvamento.marcar_cutscene_vista(id)
	var depois := _depois_da_cutscene
	_depois_da_cutscene = Callable()
	if depois.is_valid():
		depois.call()
	else:
		ir_para_menu()


## Primeira vez: intro → pergunta do tutorial (dentro da cena da intro) → as três tábuas da dificuldade na
## porta da Pista Velha → a fase, com o Bode e sem seleção de skatista.
func iniciar_primeira_corrida() -> void:
	Corrida.nova_corrida("bode", Constantes.DIFICULDADE_PADRAO)
	Salvamento.selecionar_personagem("bode")
	perguntar_tutorial = true
	tocar_cutscene("intro", _perguntar_a_dificuldade)


func _perguntar_a_dificuldade() -> void:
	perguntar_dificuldade = true
	trocar_para(Constantes.CENA_MAPA)
