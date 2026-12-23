class_name EnsaioDeArena
extends RefCounted
## Um robô que só quer sair da arena: corre para a cerca e tenta por corrimão cortado, ollie, derrapada, rampa e
## arremesso de lançador, com atributos no talo. Anda junto com a física de verdade da fase.

const TENTATIVAS := ["corrimao", "ollie", "derrapada", "lancador", "corrimao", "rampa", "a_pe", "corrimao"]
const DURACAO := 3.0

var jogo: GerenciadorDeFases
var arena: ArenaDoChefe
var fugas := 0
## O mais longe que chegou, contado da cerca (negativo = do lado de dentro).
var pior := -99.0
var tentativas: Dictionary = {}
## Vezes em que o corte foi respeitado em cada sentido.
var cortes_no_sentido := {1.0: 0, -1.0: 0}
var passou_do_corte := 0

var _tempo := 99.0
var _passo := -1
var _direcao := Vector3.RIGHT
var _trilho: Trilho
var _sentido := 1.0
var _saidas: Array = []
## Grinds que começaram de verdade.
var grinds := 0
var _sorteio := RandomNumberGenerator.new()


func _init(novo_jogo: GerenciadorDeFases, semente: int) -> void:
	jogo = novo_jogo
	_sorteio.seed = semente


func trocar_de_arena(nova: ArenaDoChefe) -> void:
	arena = nova
	_saidas = _atravessam()
	_tempo = 99.0
	_passo = _sorteio.randi() % TENTATIVAS.size()


## Um passo de física: roda depois do jogo.
func passo(delta: float) -> void:
	var j := jogo.jogador
	var longe := FuncoesAuxiliares.distancia_horizontal(j.global_position, arena.centro) - arena.raio
	pior = maxf(pior, longe)
	if longe > 0.0:
		fugas += 1
	if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND and is_instance_valid(j.skate.trilho_atual):
		if not j.skate.trilho_atual.vale_em(j.skate._parametro_grind):
			passou_do_corte += 1
	_tempo += delta
	if _tempo > DURACAO:
		_proxima()
	var qual: String = TENTATIVAS[_passo]
	if qual == "corrimao" and _trilho and j.skate.estado != ControladorDoSkate.EstadoSkate.GRIND and _tempo > 0.1 and _tempo < 90.0:
		cortes_no_sentido[_sentido] += 1
		_trilho = null
	_segurar(_direcao)
	match qual:
		"ollie":
			if j.is_on_floor():
				j.skate.ollie()
		"derrapada":
			if int(_tempo * 60.0) % 30 == 0:
				j.derrapada.cargas = j.derrapada.cargas_maximas()
				j.derrapada.tentar(_direcao)


func _proxima() -> void:
	_passo = (_passo + 1) % TENTATIVAS.size()
	_tempo = 0.0
	var j := jogo.jogador
	var qual: String = TENTATIVAS[_passo]
	tentativas[qual] = int(tentativas.get(qual, 0)) + 1
	_trilho = null
	if j.no_skate == (qual == "a_pe"):
		j.no_skate = qual != "a_pe"
		j.skate.ao_subir_no_skate()
	j.skate._recarga_grind = 0.0
	if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		j.skate.sair_do_grind(false)
	j.skate.estado = ControladorDoSkate.EstadoSkate.ROLANDO
	_direcao = Vector3.RIGHT.rotated(Vector3.UP, _sorteio.randf() * TAU)
	match qual:
		"corrimao":
			_ir_para_o_corte(j)
		"lancador":
			j.velocity = _direcao * _sorteio.randf_range(10.0, 26.0) + Vector3(0, _sorteio.randf_range(9.0, 24.0), 0)
			j.skate.estado = ControladorDoSkate.EstadoSkate.NO_AR
		"rampa":
			# Encosta na cerca e sobe raspando, como quem usa uma rampa colada nela.
			j.global_position = arena._ponto_livre(arena.centro + _direcao * arena.raio, 3.0)
			j.velocity = _direcao * 16.0 + Vector3(0, 13.0, 0)
			j.skate.estado = ControladorDoSkate.EstadoSkate.NO_AR
		_:
			j.velocity = _direcao * 16.0


## Trilhos que atravessam a cerca, medidos pelo robô (sem perguntar à arena o que ela cortou):
## [trilho, parâmetro de dentro, sentido para fora].
func _atravessam() -> Array:
	var achados := []
	for t: Trilho in jogo.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		var passos := maxi(int(t.comprimento()), 4)
		var dentro := PackedByteArray()
		for i in passos + 1:
			dentro.append(1 if FuncoesAuxiliares.distancia_horizontal(t.ponto_em(float(i) / passos), arena.centro) < arena.raio - 2.5 else 0)
		for i in passos:
			if dentro[i] == dentro[i + 1]:
				continue
			# Recua uns metros para pegar embalo, sem sair do pedaço de dentro.
			var sentido := 1.0 if dentro[i] == 1 else -1.0
			var k := i if dentro[i] == 1 else i + 1
			for n in 5:
				var antes := k - int(sentido)
				if antes < 0 or antes > passos or dentro[antes] == 0:
					break
				k = antes
			achados.append([t, clampf(float(k) / passos, 0.03, 0.97), sentido])
	return achados


func _ir_para_o_corte(j: Jogador) -> void:
	if _saidas.is_empty():
		j.velocity = _direcao * 14.0
		return
	var saida: Array = _saidas[_sorteio.randi() % _saidas.size()]
	_trilho = saida[0]
	_sentido = saida[2]
	var t: float = saida[1]
	j.global_position = _trilho.ponto_em(t)
	_direcao = FuncoesAuxiliares.achatar(_trilho.direcao_em(t)).normalized() * _sentido
	j.velocity = _direcao * 14.0
	j.rumo = FuncoesAuxiliares.rumo_da_direcao(_direcao)
	j.skate.iniciar_grind(BancoDeDados.manobra(&"50_50"), _trilho)
	j.corrimao.equilibrio.janela = 99.0
	if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		grinds += 1


func _segurar(direcao: Vector3) -> void:
	var yaw := jogo.jogador.camera.yaw()
	var frente := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var direita := Vector3(cos(yaw), 0.0, -sin(yaw))
	var x := direcao.dot(direita)
	var y := -direcao.dot(frente)
	Input.action_press("mover_direita", maxf(x, 0.0))
	Input.action_press("mover_esquerda", maxf(-x, 0.0))
	Input.action_press("mover_tras", maxf(y, 0.0))
	Input.action_press("mover_frente", maxf(-y, 0.0))
