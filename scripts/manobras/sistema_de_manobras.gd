class_name SistemaDeManobras
extends Node
## Lê os comandos de manobra, reconhece a manobra (via RegistroDeManobras), inicia a execução
## e controla o tempo de execução no ar. Aterrissar antes da manobra terminar = queda.
##
## Transformar no ar: manobras que misturam botões (Lendárias e Malditas) começam pela manobra do
## primeiro botão. Se o resto da sequência chega antes de ela terminar, ela vira a manobra maior,
## continuando o giro de onde está. Quem está digitando ganha um respiro: a manobra atual espera no
## fim do giro e a gravidade alivia um pouco. Errou o resto? A primeira termina normalmente.
##
## Maldita (tecla H): só no ar, com combo de COMBO_DA_MALDITA ou mais e alguma já liberada. O H é o
## último botão; H com a sequência errada ou o chão antes do fim é queda feia.
## Emite `manobra_concluida` quando a manobra é completada com sucesso — o sistema de combate
## transforma isso em dano.

signal manobra_iniciada(manobra: DadosDaManobra)
signal manobra_concluida(manobra: DadosDaManobra)

const TAMANHO_HISTORICO := 12
const ACOES_DIRECAO := [["manobra_cima", "C"], ["manobra_baixo", "B"], ["manobra_esquerda", "E"], ["manobra_direita", "D"]]
const ACOES_BOTAO := [["manobra_flip", "F"], ["manobra_giro", "G"], ["manobra_grind", "R"]]

const COMBO_DA_MALDITA := 10
## Quanto da gravidade vale durante uma Lendária e uma Maldita (inclusive enquanto se digita).
const GRAVIDADE_LENDARIA := 0.85
const GRAVIDADE_MALDITA := 0.65
## Fim do giro em que a manobra espera quem ainda está digitando uma maior.
const PROGRESSO_EM_ESPERA := 0.97
## Tempo mínimo de execução depois de transformar.
const MINIMO_LENDARIA := 0.24
const MINIMO_MALDITA := 0.45
## Darkslide pedido longe do trilho: vale para o encaixe por este tempo.
const VALIDADE_DO_GRIND := 0.8
const FATOR_QUEDA_FEIA := 1.7

@onready var jogador: Jogador = get_parent()

var manobra_atual: DadosDaManobra = null
## Progresso (0–1) da manobra aérea em execução.
var progresso := 0.0
var _duracao := 0.0
## Tempo gasto desde que a manobra (ou o ollie neutro) começou, inclusive antes de transformar.
var _gasto := 0.0
var _transformada := false
## De onde o giro continua depois de transformar (graus).
var _prancha_inicio := Vector3.ZERO
var _corpo_inicio := 0.0
## Ollie sem manobra (o botão não deu em nada liberado): ainda pode virar uma manobra maior.
var _ollie_neutro := false
## Manobra maior que está sendo digitada agora (null = nenhuma).
var _digitando: DadosDaManobra = null
var _grind_pedido: DadosDaManobra = null
var _validade_do_grind := 0.0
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
	var no_ar := jogador.skate.estado == ControladorDoSkate.EstadoSkate.NO_AR
	_digitando = RegistroDeManobras.em_andamento(_historico, _relogio, _ao_alcance()) if no_ar and _pode_transformar() else null
	if _grind_pedido:
		_validade_do_grind -= delta
		if _validade_do_grind <= 0.0 or not no_ar:
			_grind_pedido = null
	_atualizar_execucao(delta)


## Caindo em cima de um corrimão (sem manobra no ar), o grind sai sozinho. As direções
## digitadas pouco antes escolhem qual grind (como se tivesse apertado o botão de grind).
## Chamado pelo skate a cada quadro no ar, antes de mover (para não "pousar" na mureta antes).
func tentar_encaixe_automatico() -> bool:
	if not jogador.pode_agir() or not jogador.no_skate:
		return false
	var skate := jogador.skate
	if _grind_pedido and skate.pode_grindar():
		return _encaixar(_grind_pedido)
	if manobra_atual != null:
		return false
	# O próximo trilho da linha encaixa sempre: foi para ele que o ollie mirou.
	var da_linha := skate.trilho_da_linha()
	if da_linha == null and (not Configuracoes.grind_automatico or skate.trilho_para_encaixe() == null):
		return false
	var contexto := {"no_chao": false, "trilho": true, "em_grind": false}
	var manobra := RegistroDeManobras.reconhecer(_historico, "R", _relogio, contexto, _disponiveis)
	if manobra == null or manobra.tipo != DadosDaManobra.Tipo.GRIND:
		manobra = BancoDeDados.manobra(&"fifty_fifty")
	return _encaixar(manobra, da_linha)


func _encaixar(manobra: DadosDaManobra, trilho: Trilho = null) -> bool:
	_historico.clear()
	if not jogador.skate.iniciar_grind(manobra, trilho):
		return false
	cancelar()
	_concluir_instantanea(manobra)
	return true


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
	if Input.is_action_just_pressed("manobra_maldita"):
		_pressionou_maldita()


func _adicionar_direcao(token: String) -> void:
	_registrar(token)


func _registrar(token: String) -> void:
	_historico.append({"token": token, "t": _relogio})
	while _historico.size() > TAMANHO_HISTORICO:
		_historico.pop_front()
	_emitir_sequencia()


func _emitir_sequencia() -> void:
	var tokens: PackedStringArray = []
	for entrada in _historico:
		if _relogio - float(entrada["t"]) < 1.2:
			tokens.append(entrada["token"])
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
		"transformavel": skate.estado == ControladorDoSkate.EstadoSkate.NO_AR and _pode_transformar(),
	}
	var manobra := RegistroDeManobras.reconhecer(_historico, botao, _relogio, contexto, _disponiveis)
	var pedido: DadosDaManobra = null
	if botao == "R" and contexto["transformavel"] and not contexto["trilho"]:
		var com_trilho := contexto.duplicate()
		com_trilho["trilho"] = true
		pedido = RegistroDeManobras.reconhecer(_historico, botao, _relogio, com_trilho, _disponiveis)
	_registrar(botao)
	if pedido and pedido.eh_mista():
		# Darkslide digitado antes de chegar: encaixa assim que o trilho estiver ao alcance.
		_grind_pedido = pedido
		_validade_do_grind = VALIDADE_DO_GRIND
		return
	if manobra and manobra.eh_mista():
		if manobra.tipo == DadosDaManobra.Tipo.GRIND:
			_encaixar(manobra)
		else:
			_transformar(manobra)
		return
	if contexto["transformavel"] and RegistroDeManobras.em_andamento(_historico, _relogio, _ao_alcance()):
		return  # Meio de uma manobra maior: a atual espera, e este botão não abre outra.
	if manobra == null:
		if botao == "R":
			if skate.estado == ControladorDoSkate.EstadoSkate.NO_AR:
				Eventos.manobra_falhou.emit("Nenhum corrimão ou borda por perto!")
		elif skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO and skate.ollie():
			_ollie_neutro = true
			_gasto = 0.0
		return
	if manobra.eh_continua():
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


func _pode_transformar() -> bool:
	return manobra_atual != null and not manobra_atual.eh_maldita() or _ollie_neutro


func tem_maldita_liberada() -> bool:
	return _disponiveis.any(func(m: DadosDaManobra) -> bool: return m.eh_maldita())


func pode_maldita() -> bool:
	return jogador.combos.contagem >= COMBO_DA_MALDITA and tem_maldita_liberada()


## Manobras que valem agora: sem combo, as Malditas ficam de fora (não seguram nem aliviam nada).
func _ao_alcance() -> Array:
	if jogador.combos.contagem >= COMBO_DA_MALDITA:
		return _disponiveis
	return _disponiveis.filter(func(m: DadosDaManobra) -> bool: return not m.eh_maldita())


func _pressionou_maldita() -> void:
	if not tem_maldita_liberada() or jogador.skate.estado != ControladorDoSkate.EstadoSkate.NO_AR:
		return
	if not pode_maldita() or (manobra_atual and manobra_atual.eh_maldita()):
		Audio.tocar("maldita_vazia", -4.0)
		return
	var contexto := {"no_chao": false, "trilho": false, "em_grind": false, "transformavel": _pode_transformar()}
	var manobra := RegistroDeManobras.reconhecer(_historico, Constantes.TOKEN_MALDITA, _relogio, contexto, _disponiveis)
	_registrar(Constantes.TOKEN_MALDITA)
	if manobra == null:
		_historico.clear()
		jogador.skate.cair("A maldição voltou pra você!", FATOR_QUEDA_FEIA)
	elif String(manobra.id) in jogador.combos.ids:
		Audio.tocar("maldita_vazia", -4.0)  # A mesma Maldita não vale duas vezes no combo.
	else:
		_transformar(manobra)


## A manobra no ar vira `nova`: o giro continua de onde está e o tempo já gasto é descontado.
func _transformar(nova: DadosDaManobra) -> void:
	var prancha := rotacao_da_prancha()
	var corpo := giro_do_corpo()
	_fila = null
	_ollie_neutro = false
	_grind_pedido = null
	manobra_atual = nova
	progresso = 0.0
	_transformada = true
	_prancha_inicio = prancha
	_corpo_inicio = corpo
	_duracao = maxf(nova.duracao / jogador.atributos.manuseio - _gasto, MINIMO_MALDITA if nova.eh_maldita() else MINIMO_LENDARIA)
	manobra_iniciada.emit(nova)
	Eventos.manobra_iniciada.emit(nova)
	Audio.tocar("maldita" if nova.eh_maldita() else "manobra", -1.0, 0.0, 1.0 if nova.eh_maldita() else 1.35)


## Giro atual do shape em graus, nos eixos de DadosDaManobra.rotacao_prancha.
func rotacao_da_prancha() -> Vector3:
	if manobra_atual == null:
		return Vector3.ZERO
	# Transformada, começa rápido: ela já vinha girando.
	var feito := progresso * (2.0 - progresso) if _transformada else manobra_atual.giro_da_prancha_em(progresso)
	return _prancha_inicio.lerp(manobra_atual.rotacao_prancha, feito)


func giro_do_corpo() -> float:
	if manobra_atual == null:
		return 0.0
	var feito := progresso * (2.0 - progresso) if _transformada else manobra_atual.giro_do_corpo_em(progresso)
	return lerpf(_corpo_inicio, manobra_atual.rotacao_corpo, feito)


## Fração da gravidade no ar: Lendárias e Malditas (feitas ou sendo digitadas) flutuam um pouco.
func mult_gravidade() -> float:
	var classe := maxi(manobra_atual.classe if manobra_atual else 0, _digitando.classe if _digitando else 0)
	return GRAVIDADE_MALDITA if classe >= 6 else (GRAVIDADE_LENDARIA if classe == 5 else 1.0)


func _iniciar_aerea(manobra: DadosDaManobra) -> void:
	if manobra_atual != null:
		_fila = manobra
		return
	_ollie_neutro = false
	_transformada = false
	_prancha_inicio = Vector3.ZERO
	_corpo_inicio = 0.0
	_gasto = 0.0
	manobra_atual = manobra
	progresso = 0.0
	_duracao = max(manobra.duracao / jogador.atributos.manuseio, 0.12)
	if jogador.passiva:
		_duracao = jogador.passiva.duracao_no_ritmo(_duracao)
	manobra_iniciada.emit(manobra)
	Eventos.manobra_iniciada.emit(manobra)
	Audio.tocar("manobra", -3.0, 0.05, (0.85 + manobra.classe * 0.08) * DadosDaManobra.TOM_DA_FAMILIA[manobra.familia()])


func _atualizar_execucao(delta: float) -> void:
	_gasto += delta
	if manobra_atual == null:
		return
	progresso += delta / _duracao
	if progresso >= PROGRESSO_EM_ESPERA and _digitando and not manobra_atual.eh_mista():
		progresso = PROGRESSO_EM_ESPERA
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
	_grind_pedido = null
	_digitando = null
	if manobra_atual == null:
		if _ollie_neutro:
			_ollie_neutro = false
			_concluir_instantanea(_ollie)
		return
	if tempo_restante() <= jogador.atributos.estabilidade:
		_completar_atual()
		EfeitosVisuais.texto_flutuante(jogador.global_position, "NO LIMITE!", Color(1.0, 0.9, 0.3), 30)
	else:
		var nome := manobra_atual.nome
		var fator := FATOR_QUEDA_FEIA if manobra_atual.eh_maldita() else 1.0
		manobra_atual = null
		jogador.skate.cair("Aterrissou no meio do %s!" % nome, fator)


func cancelar() -> void:
	manobra_atual = null
	_fila = null
	progresso = 0.0
	_ollie_neutro = false
	_digitando = null
	_grind_pedido = null


## Recarrega a lista de manobras liberadas (após compra na Oficina).
func atualizar_disponiveis() -> void:
	_disponiveis = RegistroDeManobras.manobras_disponiveis()
