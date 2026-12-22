class_name SistemaDeManobras
extends Node
## Lê os comandos de manobra, reconhece a manobra (via RegistroDeManobras), inicia a execução
## e controla o tempo de execução no ar. Aterrissar antes da manobra terminar = queda.
## Emite `manobra_concluida` quando a manobra é completada com sucesso — o sistema de combate
## transforma isso em dano.

signal manobra_iniciada(manobra: DadosDaManobra)
signal manobra_concluida(manobra: DadosDaManobra)

const TAMANHO_HISTORICO := 10
const ACOES_DIRECAO := [["manobra_cima", "C"], ["manobra_baixo", "B"], ["manobra_esquerda", "E"], ["manobra_direita", "D"]]
const ACOES_BOTAO := [["manobra_flip", "F"], ["manobra_giro", "G"], ["manobra_grind", "R"]]

@onready var jogador: Jogador = get_parent()

var manobra_atual: DadosDaManobra = null
## Progresso (0–1) da manobra aérea em execução.
var progresso := 0.0
var _duracao := 0.0
var _fila: DadosDaManobra = null
var _historico: Array = []
var _relogio := 0.0
var _disponiveis: Array = []
var _ollie: DadosDaManobra


func _ready() -> void:
	_disponiveis = RegistroDeManobras.manobras_disponiveis()
	_ollie = BancoDeDados.manobra(&"ollie")
	# Os nós irmãos ficam prontos antes do Jogador (os @onready dele ainda são nulos aqui).
	(get_node("../ControladorDoSkate") as ControladorDoSkate).aterrissou.connect(_ao_aterrissar)


func _physics_process(delta: float) -> void:
	_relogio += delta
	if jogador.pode_agir():
		_ler_entradas()
	_atualizar_execucao(delta)


## Caindo em cima de um corrimão (sem manobra no ar), o grind sai sozinho. As direções
## digitadas pouco antes escolhem qual grind (como se tivesse apertado o botão de grind).
## Chamado pelo skate a cada quadro no ar, antes de mover (para não "pousar" na mureta antes).
func tentar_encaixe_automatico() -> bool:
	if not jogador.pode_agir() or not jogador.no_skate or manobra_atual != null:
		return false
	var skate := jogador.skate
	# O próximo trilho da linha encaixa sempre: foi para ele que o ollie mirou.
	var da_linha := skate.trilho_da_linha()
	if da_linha == null and (not Configuracoes.grind_automatico or skate.trilho_para_encaixe() == null):
		return false
	var contexto := {"no_chao": false, "trilho": true, "em_grind": false}
	var manobra := RegistroDeManobras.reconhecer(_historico, "R", _relogio, contexto, _disponiveis)
	if manobra == null or manobra.tipo != DadosDaManobra.Tipo.GRIND:
		manobra = BancoDeDados.manobra(&"fifty_fifty")
	_historico.clear()
	if skate.iniciar_grind(manobra, da_linha):
		_concluir_instantanea(manobra)
		return true
	return false


func _ler_entradas() -> void:
	for par in ACOES_DIRECAO:
		if Input.is_action_just_pressed(par[0]):
			_adicionar_direcao(par[1])
	if not jogador.no_skate:
		return  # A pé, os botões viram golpes (LutaAPe).
	if Input.is_action_just_pressed("pular"):
		_pressionou_pulo()
	for par in ACOES_BOTAO:
		if Input.is_action_just_pressed(par[0]):
			_pressionou_botao(par[1])


func _adicionar_direcao(token: String) -> void:
	_historico.append({"token": token, "t": _relogio})
	while _historico.size() > TAMANHO_HISTORICO:
		_historico.pop_front()
	_emitir_sequencia()


func _emitir_sequencia(botao: String = "") -> void:
	var tokens: PackedStringArray = []
	for entrada in _historico:
		if _relogio - float(entrada["t"]) < 1.2:
			tokens.append(entrada["token"])
	if botao != "":
		tokens.append(botao)
	Eventos.sequencia_digitada.emit(tokens)


func _pressionou_pulo() -> void:
	var skate := jogador.skate
	match skate.estado:
		ControladorDoSkate.EstadoSkate.GRIND:
			skate.sair_do_grind(true)
			_concluir_instantanea(_ollie)
		ControladorDoSkate.EstadoSkate.ROLANDO, ControladorDoSkate.EstadoSkate.MANUAL, ControladorDoSkate.EstadoSkate.NO_AR:
			if skate.ollie():
				_concluir_instantanea(_ollie)


func _pressionou_botao(botao: String) -> void:
	var skate := jogador.skate
	if skate.estado == ControladorDoSkate.EstadoSkate.CAIDO:
		return
	# Uma manobra só do começo ao fim do trilho.
	if botao == "R" and skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		return
	var contexto := {
		"no_chao": skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO,
		"trilho": botao == "R" and skate.pode_grindar(),
		"em_grind": skate.estado == ControladorDoSkate.EstadoSkate.GRIND,
	}
	var manobra := RegistroDeManobras.reconhecer(_historico, botao, _relogio, contexto, _disponiveis)
	_emitir_sequencia(botao)
	if manobra == null:
		if botao == "R" and skate.estado == ControladorDoSkate.EstadoSkate.NO_AR:
			Eventos.manobra_falhou.emit("Nenhum corrimão ou borda por perto!")
		return
	_historico.clear()
	match manobra.tipo:
		DadosDaManobra.Tipo.GRIND:
			if skate.iniciar_grind(manobra):
				_concluir_instantanea(manobra)
		DadosDaManobra.Tipo.SOLO:
			if skate.iniciar_manual(manobra):
				_concluir_instantanea(manobra)
			else:
				Eventos.manobra_falhou.emit("Velocidade insuficiente para o manual.")
		DadosDaManobra.Tipo.AEREA:
			match skate.estado:
				ControladorDoSkate.EstadoSkate.NO_AR:
					_iniciar_aerea(manobra)
				ControladorDoSkate.EstadoSkate.ROLANDO, ControladorDoSkate.EstadoSkate.MANUAL:
					# Pop automático: a manobra digitada no chão já sai com ollie.
					if skate.ollie():
						_iniciar_aerea(manobra)
				ControladorDoSkate.EstadoSkate.GRIND:
					skate.sair_do_grind(true)
					_iniciar_aerea(manobra)


func _iniciar_aerea(manobra: DadosDaManobra) -> void:
	if manobra_atual != null:
		_fila = manobra
		return
	manobra_atual = manobra
	progresso = 0.0
	_duracao = max(manobra.duracao / jogador.atributos.manuseio, 0.12)
	manobra_iniciada.emit(manobra)
	Eventos.manobra_iniciada.emit(manobra)
	Audio.tocar("manobra", -3.0, 0.05, 0.85 + manobra.classe * 0.08)


func _atualizar_execucao(delta: float) -> void:
	if manobra_atual == null:
		return
	progresso += delta / _duracao
	if progresso >= 1.0:
		_completar_atual()


func _completar_atual() -> void:
	var concluida := manobra_atual
	manobra_atual = null
	progresso = 0.0
	jogador.animacoes.ao_concluir_manobra(concluida)
	manobra_concluida.emit(concluida)
	if _fila and jogador.skate.estado == ControladorDoSkate.EstadoSkate.NO_AR:
		var proxima := _fila
		_fila = null
		_iniciar_aerea(proxima)
	else:
		_fila = null


func _concluir_instantanea(manobra: DadosDaManobra) -> void:
	if manobra == null:
		return
	manobra_iniciada.emit(manobra)
	manobra_concluida.emit(manobra)


## Segundos que faltam para terminar a manobra aérea atual.
func tempo_restante() -> float:
	if manobra_atual == null:
		return 0.0
	return (1.0 - progresso) * _duracao


func _ao_aterrissar(_tempo_no_ar: float, _velocidade_vertical: float) -> void:
	_fila = null
	if manobra_atual == null:
		return
	if tempo_restante() <= jogador.atributos.estabilidade:
		_completar_atual()
		EfeitosVisuais.texto_flutuante(jogador.global_position, "NO LIMITE!", Color(1.0, 0.9, 0.3), 30)
	else:
		var nome := manobra_atual.nome
		manobra_atual = null
		jogador.skate.cair("Aterrissou no meio do %s!" % nome)


func cancelar() -> void:
	manobra_atual = null
	_fila = null
	progresso = 0.0


## Recarrega a lista de manobras liberadas (após compra na Oficina).
func atualizar_disponiveis() -> void:
	_disponiveis = RegistroDeManobras.manobras_disponiveis()
