class_name LutaAPe
extends Node
## Luta a pé no estilo jogo de luta. Lê direções (↑ ↓ ← →) e três botões — SOCO (J), CHUTE (K)
## e SHAPE (L, o skate vira arma) — num buffer com tempo; o golpe liberado de sequência mais
## longa que bate com o final do buffer sai. Apertar durante um golpe enfileira o próximo, que
## entra na janela de cancelamento (encadeamento: SOCO SOCO CHUTE...). Cada acerto conta na
## sequência de HITS. Começa só com o Soco; os outros golpes vêm em fita (CaminhoDasFitas).

const DIRECOES := [["manobra_cima", "C"], ["manobra_baixo", "B"], ["manobra_esquerda", "E"], ["manobra_direita", "D"]]
const BOTOES := [["manobra_flip", "S"], ["manobra_giro", "K"], ["manobra_grind", "X"]]
## A partir desta fração do golpe atual, o próximo golpe enfileirado já pode sair.
const CANCELAMENTO := 0.55
const TEMPO_DA_SEQUENCIA := 1.6
const TEMPO_MAXIMO_BUFFER := 1.6

@onready var jogador: Jogador = get_parent()

var golpe_atual: DadosDoGolpe = null
var sequencia := 0
var _buffer: Array = []
var _relogio := 0.0
var _tempo_golpe := 0.0
var _impactou := false
var _fila: DadosDoGolpe = null
var _ultimo_acerto := -10.0
var _disponiveis: Array = []


func _ready() -> void:
	atualizar_golpes()
	Eventos.fita_nova.connect(func(_f): atualizar_golpes())


func atualizar_golpes() -> void:
	_disponiveis.clear()
	for g in BancoDeDados.golpes():
		if Salvamento.golpe_desbloqueado(g):
			_disponiveis.append(g)


func _physics_process(delta: float) -> void:
	_relogio += delta
	if _relogio - _ultimo_acerto > TEMPO_DA_SEQUENCIA:
		sequencia = 0
	if golpe_atual:
		_tempo_golpe += delta
		if not _impactou and _tempo_golpe >= golpe_atual.duracao * golpe_atual.momento_impacto:
			_impactar(golpe_atual)
		if _tempo_golpe >= golpe_atual.duracao:
			_terminar_golpe()
	if jogador.no_skate or not jogador.pode_agir():
		_buffer.clear()
		_fila = null
		return
	for par in DIRECOES:
		if Input.is_action_just_pressed(par[0]):
			_registrar(par[1])
	for par in BOTOES:
		if Input.is_action_just_pressed(par[0]):
			_registrar(par[1])
			comandar(par[1])
	if _fila and (golpe_atual == null or _tempo_golpe >= golpe_atual.duracao * CANCELAMENTO) \
			and not jogador.movimentacao.rolando():
		var proximo := _fila
		_fila = null
		executar(proximo)


func _registrar(token: String) -> void:
	_buffer.append({"token": token, "t": _relogio})
	while _buffer.size() > 8 or (not _buffer.is_empty() and _relogio - float(_buffer[0]["t"]) > TEMPO_MAXIMO_BUFFER):
		_buffer.pop_front()


## Um botão de golpe foi apertado: reconhece o golpe e executa (ou enfileira).
func comandar(botao: String) -> void:
	var golpe := reconhecer(_buffer, botao, _relogio, _disponiveis)
	if golpe == null:
		return
	# Rolando: o golpe espera o fim do rolamento (sai logo depois, como um contra-ataque).
	if (golpe_atual == null or _tempo_golpe >= golpe_atual.duracao * CANCELAMENTO) and not jogador.movimentacao.rolando():
		executar(golpe)
	else:
		_fila = golpe


## Golpe de sequência mais longa (entre os disponíveis) que casa com o final do buffer.
static func reconhecer(buffer: Array, botao: String, agora: float, disponiveis: Array) -> DadosDoGolpe:
	var melhor: DadosDoGolpe = null
	for g in disponiveis:
		var golpe := g as DadosDoGolpe
		if golpe.botao_final() != botao:
			continue
		if melhor and golpe.sequencia.size() <= melhor.sequencia.size():
			continue
		if _confere(buffer, golpe, agora):
			melhor = golpe
	return melhor


static func _confere(buffer: Array, golpe: DadosDoGolpe, agora: float) -> bool:
	var n := golpe.sequencia.size()
	if buffer.size() < n:
		return false
	var inicio := buffer.size() - n
	for i in n:
		if String(buffer[inicio + i]["token"]) != golpe.sequencia[i]:
			return false
		if i > 0 and float(buffer[inicio + i]["t"]) - float(buffer[inicio + i - 1]["t"]) > golpe.janela:
			return false
	return agora - float(buffer[inicio]["t"]) <= TEMPO_MAXIMO_BUFFER


func executar(golpe: DadosDoGolpe) -> void:
	if golpe_atual:
		_terminar_golpe()
	golpe_atual = golpe
	_tempo_golpe = 0.0
	_impactou = false
	var frente := jogador.direcao_frente()
	# Mira assistida: vira para o zumbi mais perto à frente.
	var alvo := _alvo_proximo(golpe.alcance + 1.5)
	if alvo:
		var para_alvo := FuncoesAuxiliares.achatar(alvo.global_position - jogador.global_position)
		if para_alvo.length() > 0.2 and para_alvo.normalized().dot(frente) > -0.2:
			frente = para_alvo.normalized()
			jogador.rumo = FuncoesAuxiliares.rumo_da_direcao(frente)
	jogador.movimentacao.iniciar_golpe(golpe.duracao * 0.9, frente * golpe.impulso)
	var pose := Callable()
	if golpe.pose != "":
		pose = pose_do_golpe.bind(golpe.pose)
	jogador.animacoes.tocar_acao(golpe.clipe, golpe.duracao, golpe.velocidade_clipe, pose)
	if golpe.com_shape:
		jogador.animacoes.segurar_shape(true)
	Audio.tocar("manobra", -7.0, 0.12, 0.75 + golpe.classe * 0.05)


func _terminar_golpe() -> void:
	if golpe_atual and golpe_atual.com_shape:
		jogador.animacoes.segurar_shape(false)
	golpe_atual = null


func _alvo_proximo(raio: float) -> Node3D:
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	if gerenciador == null:
		return null
	return gerenciador.alvo_mais_proximo(jogador.global_position, raio)


func _impactar(golpe: DadosDoGolpe) -> void:
	_impactou = true
	var frente := jogador.direcao_frente()
	var posicao := jogador.global_position
	var centro := posicao if golpe.em_area else posicao + frente * golpe.alcance * 0.45
	var raio := golpe.alcance if golpe.em_area else golpe.alcance * 0.62
	var atributos := jogador.atributos
	var critico := SistemaDeCriticos.rolar(atributos.chance_critico + golpe.classe * 0.02)
	var dano := BancoDeDados.balanceamento().dano_pancada_a_pe * golpe.dano * atributos.mult_dano * atributos.dano_a_pe
	# Pogo da Marrom: a sequência de acertos esquenta a mão.
	if jogador.passiva:
		dano *= jogador.passiva.mult_dano_golpe(sequencia)
	if critico:
		dano *= atributos.mult_critico
	var cor: Color = Constantes.CORES_SPRAY[(golpe.classe - 1) % Constantes.CORES_SPRAY.size()]
	var info := {"tipo": "golpe", "critico": critico, "classe": golpe.classe, "repulsao": golpe.repulsao,
		"origem": posicao, "cor": cor, "atordoamento": golpe.atordoamento, "lancamento": golpe.lancamento}
	jogador.proprios.medir(golpe)
	var atingidos := SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, info, 2.2)
	jogador.proprios.parar_de_medir()
	var abates := 0
	for a in atingidos:
		if is_instance_valid(a) and a.has_method("esta_vivo") and not a.esta_vivo():
			abates += 1
	if golpe.em_area or golpe.classe >= 4:
		EfeitosVisuais.onda_de_impacto(posicao, raio, cor, 0.25, 0.6 + golpe.classe * 0.15)
	if atingidos.is_empty():
		return
	sequencia += 1
	_ultimo_acerto = _relogio
	EfeitosVisuais.particulas(centro + Vector3(0, 1.1, 0), cor, 6 + golpe.classe * 3, 5.0, 0.1, 0.3, 8.0, true)
	Eventos.tremer_camera.emit(0.06 + golpe.classe * 0.04 + (0.08 if critico else 0.0))
	Audio.tocar("impacto" if golpe.classe < 3 else "impacto_forte", -3.0 + golpe.classe, 0.1)
	if critico:
		Audio.tocar("critico", -4.0)
	# Pausa de impacto (hitstop) nos golpes fortes.
	if golpe.classe >= 3 and Engine.time_scale >= 1.0:
		Engine.time_scale = 0.15
		get_tree().create_timer(0.045, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
	Salvamento.incrementar("golpes_a_pe", atingidos.size())
	if abates > 0:
		Salvamento.incrementar("abates_a_pe", abates)
		Salvamento.incrementar_do_personagem("abates_a_pe", abates)
	Salvamento.registrar_maximo("melhor_sequencia_a_pe", sequencia)
	jogador.proprios.agir(golpe, posicao, raio, dano, atingidos)
	jogador.fitas.ao_golpear(golpe, atingidos.size(), sequencia)
	Eventos.golpe_executado.emit(golpe, atingidos.size(), sequencia)


# --- Poses procedurais dos chutes ---------------------------------------------------------
static func _sobe_desce(t: float, pico: float) -> float:
	if t < pico:
		return smoothstep(0.0, pico, t)
	return 1.0 - smoothstep(pico, 1.0, t)


static func pose_do_golpe(t: float, nome: String) -> Dictionary:
	var guarda := {"braco_e": Vector3(-55, 0, 22), "antebraco_e": Vector3(-115, 0, 0),
		"braco_d": Vector3(-45, 0, -22), "antebraco_d": Vector3(-115, 0, 0)}
	match nome:
		"chute":
			var k := _sobe_desce(t, 0.42)
			var pose := guarda.duplicate()
			pose["tronco"] = Vector3(-16.0 * k, 0, 0)
			pose["perna_d"] = Vector3(-105.0 * k, 0, -4)
			pose["canela_d"] = Vector3(85.0 * sin(t * PI) * (1.0 - k * 0.9), 0, 0)
			pose["perna_e"] = Vector3(6, 0, 4)
			pose["canela_e"] = Vector3(14, 0, 0)
			return pose
		"voadora":
			var k := _sobe_desce(t, 0.4)
			return {
				"quadril_pos": Vector3(0, 0.55 * sin(t * PI), 0),
				"tronco": Vector3(-32.0 * k, 0, 0),
				"perna_d": Vector3(-95.0 * k, 0, 0), "canela_d": Vector3(6, 0, 0),
				"perna_e": Vector3(-45.0 * k, 0, 0), "canela_e": Vector3(105.0 * k, 0, 0),
				"braco_e": Vector3(-25, 0, 75), "braco_d": Vector3(-25, 0, -75),
			}
		"giratorio":
			var k := _sobe_desce(t, 0.5)
			var giro := -360.0 * smoothstep(0.05, 0.85, t)
			return {
				"quadril": Vector3(0, giro, 0),
				"tronco": Vector3(-8, 0, 18.0 * k),
				"perna_d": Vector3(-55.0 * k, 0, -60.0 * k), "canela_d": Vector3(18.0 * (1.0 - k), 0, 0),
				"perna_e": Vector3(4, 0, 4), "canela_e": Vector3(16, 0, 0),
				"braco_e": Vector3(-30, 0, 70), "braco_d": Vector3(-20, 0, -55), "antebraco_e": Vector3(-40, 0, 0),
			}
		"pisao":
			var sobe := _sobe_desce(t, 0.35)
			var bate := smoothstep(0.35, 0.55, t)
			return {
				"quadril_pos": Vector3(0, 0.4 * sobe - 0.25 * bate * (1.0 - smoothstep(0.7, 1.0, t)), 0),
				"tronco": Vector3(-12.0 * sobe + 38.0 * bate, 0, 0),
				"perna_e": Vector3(-40.0 * bate, 0, 6), "canela_e": Vector3(70.0 * bate, 0, 0),
				"perna_d": Vector3(-20.0 * bate, 0, -6), "canela_d": Vector3(50.0 * bate, 0, 0),
			}
	return {}
