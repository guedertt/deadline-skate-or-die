class_name Corrimao
extends Node
## O que acontece em cima do trilho (o ControladorDoSkate cuida do movimento e chama este nó):
##  - TURBINA: a carga (0 a 1) cresce enquanto desliza e aumenta o dano do pulso; ao sair, vira uma
##    explosão proporcional. Sair caindo perde a carga.
##  - EQUILÍBRIO por reação (EquilibrioDoCorrimao): o corpo pende, um toque no lado oposto segura.
##  - LINHAS: o ollie encaixa no próximo trilho alinhado e a carga continua (Trilho.seguinte).
##  - ZUMBI AGARRADO no trilho à frente (ZumbiNoTrilho): pular por cima rende bônus; encostar é tropeço.
## Números em balanceamento.tres (grupo Corrimão).

signal explodiu(carga: float)

const DISTANCIA_DA_LINHA := 7.0

## Desligado nos testes que não querem sorteio.
static var sortear_zumbis := true

var jogador: Jogador
var carga := 0.0
var equilibrio := EquilibrioDoCorrimao.new()
## Para onde o corpo pende visto por quem anda no trilho (1 = direita), já suavizado: vai para a pose.
var inclinacao := 0.0
var tropeco_visual := 0.0
var trilhos_na_linha := 0
## Pulo que vai cair em outro trilho (ou no mesmo, por cima de um zumbi).
var alvo: Trilho
var obstaculo: ZumbiNoTrilho

var _manobra: DadosDaManobra
var _em_voo := false
var _velocidade_da_linha := 0.0
var _obstaculo_pulado: ZumbiNoTrilho
var _proximo_zumbi := 0.0
var _lancados: Dictionary = {}
var _tique := 0.0


func _ready() -> void:
	jogador = get_parent() as Jogador


func no_trilho() -> bool:
	return jogador.no_skate and jogador.skate.estado == ControladorDoSkate.EstadoSkate.GRIND


# --- Entrar -----------------------------------------------------------------------------------------
## Entrou num trilho. Devolve a velocidade mínima com que ele deve começar.
func entrar(trilho: Trilho, manobra: DadosDaManobra) -> float:
	var velocidade := 0.0
	_manobra = manobra
	var atributo := jogador.atributos.equilibrio
	if _em_voo:
		velocidade = _velocidade_da_linha
		equilibrio.trocar_de_trilho(atributo, trilho.tipo_trilho)
		if is_instance_valid(_obstaculo_pulado):
			_passar_por_cima()
		else:
			trilhos_na_linha += 1
			jogador.combos.acrescentar("Linha ×%d" % trilhos_na_linha)
			Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "LINHA ×%d" % trilhos_na_linha, {})
			Audio.tocar("combo", -4.0, 0.0, 1.0 + trilhos_na_linha * 0.08)
	else:
		carga = 0.0
		trilhos_na_linha = 1
		equilibrio.iniciar(atributo, trilho.tipo_trilho)
		_proximo_zumbi = 1.0
	_limpar_voo()
	tropeco_visual = 0.0
	_dar_dicas(trilho)
	return velocidade


func _dar_dicas(trilho: Trilho) -> void:
	var a := Configuracoes.texto_da_acao("mover_esquerda")
	var d := Configuracoes.texto_da_acao("mover_direita")
	if Salvamento.contar_dica("corrimao_pende") <= 2:
		Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "Pendeu? Um toque pro lado contrário (%s / %s)." % [a, d], {})
	elif trilho.tipo_trilho == Trilho.TipoDeTrilho.ENFERRUJADO and Salvamento.contar_dica("corrimao_enferrujado") <= 1:
		Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "Corrimão enferrujado: ele balança mais vezes.", {})
	elif trilho.tipo_trilho == Trilho.TipoDeTrilho.TORTO and Salvamento.contar_dica("corrimao_torto") <= 1:
		Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "Corrimão torto: às vezes pede dois toques.", {})


# --- Deslizar ---------------------------------------------------------------------------------------
## Um passo no trilho. Devolve o impulso de velocidade deste quadro, ou −1 se o skatista caiu.
func avancar(delta: float, trilho: Trilho, parametro: float, sentido: float, velocidade: float) -> float:
	var bal := BancoDeDados.balanceamento()
	carga = minf(carga + delta / bal.corrimao_tempo_de_carga, 1.0)
	var toque := 0
	if Input.is_action_just_pressed("mover_esquerda"):
		toque = -1
	elif Input.is_action_just_pressed("mover_direita"):
		toque = 1
	var resultado := equilibrio.avancar(delta, toque)
	var impulso := _reagir(resultado)
	if resultado == EquilibrioDoCorrimao.Resultado.CAIU:
		return -1.0
	_lancar_quem_esta_em_cima(delta, velocidade)
	if _cuidar_do_zumbi(delta, trilho, parametro, sentido, velocidade):
		return -1.0
	_atualizar_inclinacao(delta)
	return impulso


func _reagir(resultado: EquilibrioDoCorrimao.Resultado) -> float:
	var bal := BancoDeDados.balanceamento()
	var pes := jogador.global_position + Vector3(0, 0.1, 0)
	var impulso := 0.0
	match resultado:
		EquilibrioDoCorrimao.Resultado.PENDEU:
			Audio.tocar("placa_balanca", -9.0, 0.05, 1.3)
		EquilibrioDoCorrimao.Resultado.PERFEITO:
			carga = minf(carga + bal.corrimao_carga_perfeita, 1.0)
			impulso = bal.corrimao_impulso_perfeito
			EfeitosVisuais.faiscas(pes, Constantes.COR_VERDE_ACIDO, 14)
			Audio.tocar("nivel_acima", -10.0, 0.0, 1.5 + carga * 0.4)
		EquilibrioDoCorrimao.Resultado.SEGUROU, EquilibrioDoCorrimao.Resultado.MEIO:
			Audio.tocar("madeira_foco", -4.0, 0.05, 1.3)
		EquilibrioDoCorrimao.Resultado.TROPECOU:
			_tropecar()
		EquilibrioDoCorrimao.Resultado.CAIU:
			tropeco_visual = 0.0
	return impulso


func _tropecar() -> void:
	tropeco_visual = 0.35
	Audio.tocar("madeira_aperta", -2.0, 0.05, 0.8)
	Eventos.tremer_camera.emit(0.16)
	EfeitosVisuais.faiscas(jogador.global_position + Vector3(0, 0.1, 0), Constantes.COR_VERMELHO, 10)


## O lado é o da TELA (é lá que estão as teclas); aqui vira o lado de quem anda no trilho.
func lado_do_corpo(lado_da_tela: float) -> float:
	var camera := jogador.get_viewport().get_camera_3d()
	if camera == null or lado_da_tela == 0.0:
		return lado_da_tela
	var direita := FuncoesAuxiliares.achatar(jogador.velocity).cross(Vector3.UP)
	return lado_da_tela * (-1.0 if camera.global_basis.x.dot(direita) < 0.0 else 1.0)


func _atualizar_inclinacao(delta: float) -> void:
	tropeco_visual = maxf(tropeco_visual - delta, 0.0)
	var quer := 0.0
	if equilibrio.pendendo != 0:
		quer = lado_do_corpo(equilibrio.pendendo) * lerpf(0.55, 1.15, 1.0 - equilibrio.restante / maxf(equilibrio.janela, 0.01))
	elif tropeco_visual > 0.0:
		quer = sin(tropeco_visual * 40.0) * 1.1
	inclinacao = lerpf(inclinacao, quer, 1.0 - exp(-14.0 * delta))


## Zumbi em cima do trilho voa longe.
func _lancar_quem_esta_em_cima(delta: float, velocidade: float) -> void:
	_tique -= delta
	if _tique > 0.0:
		return
	_tique = 0.06
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
	if g == null:
		return
	var frente := FuncoesAuxiliares.achatar(jogador.velocity).normalized()
	for vitima in g.alvos_no_raio(jogador.global_position + frente * 0.7, 0.75, 1.9):
		if vitima is Chefe or jogador.tempo - float(_lancados.get(vitima.get_instance_id(), -10.0)) < 0.6:
			continue
		_lancados[vitima.get_instance_id()] = jogador.tempo
		var dano := (BancoDeDados.balanceamento().corrimao_dano_do_lancamento + velocidade) * jogador.atributos.mult_dano * (1.0 + carga)
		SistemaDeDano.aplicar(vitima, dano, {"tipo": "atropelo", "repulsao": 15.0, "lancamento": 7.5,
			"origem": jogador.global_position - frente, "cor": Color(1.0, 0.8, 0.3)})
		Audio.tocar("impacto_forte", -5.0, 0.15, 1.1)
	if _lancados.size() > 200:
		_lancados.clear()


# --- Zumbi agarrado -----------------------------------------------------------------------------------
## Devolve true se encostar nele derrubou o skatista.
func _cuidar_do_zumbi(delta: float, trilho: Trilho, parametro: float, sentido: float, velocidade: float) -> bool:
	if is_instance_valid(obstaculo) and obstaculo.agarrado:
		if obstaculo.trilho != trilho:
			obstaculo.soltar(false)
			obstaculo = null
		elif (obstaculo.parametro - parametro) * sentido * trilho.comprimento() < 0.7:
			obstaculo.soltar(true)
			obstaculo = null
			var resultado := equilibrio.tropecar()
			if resultado == EquilibrioDoCorrimao.Resultado.CAIU:
				return true
			_tropecar()
		return false
	_proximo_zumbi -= delta
	if _proximo_zumbi > 0.0 or not sortear_zumbis:
		return false
	_proximo_zumbi = 1.2
	if randf() < BancoDeDados.balanceamento().corrimao_chance_de_zumbi and Salvamento.tutorial_concluido():
		agarrar_zumbi(trilho, parametro, sentido, velocidade)
	return false


## Um zumbi se agarra ao trilho à frente, se houver espaço para ver, pular e cair de volta.
func agarrar_zumbi(trilho: Trilho, parametro: float, sentido: float, velocidade: float) -> bool:
	var vale := trilho.trecho_em(parametro)
	var folga := (vale.y - parametro if sentido > 0.0 else parametro - vale.x) * trilho.comprimento()
	var distancia := maxf(9.0, velocidade * 1.15)
	if folga < distancia + 4.0:
		return false
	obstaculo = ZumbiNoTrilho.new()
	var pai := EfeitosVisuais.container(get_tree())
	if pai == null:
		obstaculo = null
		return false
	obstaculo.trilho = trilho
	obstaculo.parametro = parametro + sentido * distancia / trilho.comprimento()
	pai.add_child(obstaculo)
	return true


func _passar_por_cima() -> void:
	_obstaculo_pulado.soltar(true)
	_obstaculo_pulado = null
	carga = minf(carga + 0.15, 1.0)
	jogador.combos.acrescentar("Por Cima", BancoDeDados.balanceamento().corrimao_pontos_por_cima)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "POR CIMA!", {})
	Audio.tocar("combo", -3.0, 0.0, 1.3)


# --- Sair ---------------------------------------------------------------------------------------------
## Vai sair do trilho. Devolve a velocidade horizontal do pulo que encaixa no próximo trilho da
## linha, ou Vector3.INF se é uma saída comum (e aí a carga explode).
func sair(pulando: bool, trilho: Trilho, parametro: float, sentido: float, velocidade: float) -> Vector3:
	inclinacao = 0.0
	if pulando and is_instance_valid(trilho):
		var impulso := _mirar(trilho, parametro, sentido, velocidade)
		if impulso != Vector3.INF:
			_em_voo = true
			_velocidade_da_linha = velocidade
			return impulso
	_explodir()
	return Vector3.INF


func _mirar(trilho: Trilho, parametro: float, sentido: float, velocidade: float) -> Vector3:
	var de := jogador.global_position
	var direcao := FuncoesAuxiliares.achatar(trilho.direcao_em(parametro) * sentido).normalized()
	# Segurando para o lado, o jogador quer sair da linha.
	var entrada := jogador.entrada_no_mundo()
	if entrada.length() > 0.5 and entrada.normalized().dot(direcao) < 0.4:
		return Vector3.INF
	var alcance := velocidade * _tempo_de_voo(0.0)
	if is_instance_valid(obstaculo) and obstaculo.agarrado and obstaculo.trilho == trilho:
		var ate_ele := (obstaculo.parametro - parametro) * sentido * trilho.comprimento()
		var pouso := parametro + sentido * alcance / trilho.comprimento()
		if ate_ele > 0.0 and ate_ele < alcance - 0.4 and pouso > 0.04 and pouso < 0.96 \
				and trilho.vale_em(parametro) and trilho.trecho_em(pouso) == trilho.trecho_em(parametro):
			alvo = trilho
			_obstaculo_pulado = obstaculo
			obstaculo = null
			return _impulso_ate(de, trilho.ponto_em(pouso))
	var proximo := trilho.seguinte(sentido)
	if proximo == null or proximo.interditado:
		return Vector3.INF
	var pela_a := FuncoesAuxiliares.distancia_horizontal(de, proximo.a_global()) < FuncoesAuxiliares.distancia_horizontal(de, proximo.b_global())
	var ponta := proximo.a_global() if pela_a else proximo.b_global()
	var comprimento := proximo.comprimento()
	var ate_a_ponta := FuncoesAuxiliares.distancia_horizontal(de, ponta)
	var margem := maxf(0.5, comprimento * 0.05)
	var dentro := clampf(alcance - ate_a_ponta, margem, maxf(comprimento * 0.85, margem))
	var fracao := dentro / comprimento
	if not proximo.vale_em(fracao if pela_a else 1.0 - fracao):
		return Vector3.INF
	var destino := proximo.ponto_em(fracao if pela_a else 1.0 - fracao)
	var impulso_da_linha := _impulso_ate(de, destino)
	if impulso_da_linha == Vector3.INF or impulso_da_linha.length() > velocidade * 1.5 + 1.0:
		return Vector3.INF
	alvo = proximo
	return impulso_da_linha


func _tempo_de_voo(desnivel: float) -> float:
	var vy := ControladorDoSkate.PULO * jogador.atributos.impulso_pulo
	var g := ControladorDoSkate.GRAVIDADE_AR
	var raiz := vy * vy - 2.0 * g * desnivel
	return (vy + sqrt(raiz)) / g if raiz > 0.0 else -1.0


func _impulso_ate(de: Vector3, ate: Vector3) -> Vector3:
	var t := _tempo_de_voo(ate.y - de.y - 0.08)
	return FuncoesAuxiliares.achatar(ate - de) / t if t > 0.05 else Vector3.INF


## No ar rumo ao próximo trilho da linha?
func em_voo_de_linha() -> bool:
	return _em_voo


## Pousou no chão com a carga guardada: ela explode ali.
func ao_pousar() -> void:
	if _em_voo:
		_explodir()


func ao_cair() -> void:
	carga = 0.0
	inclinacao = 0.0
	_limpar_voo()


## Derrapou no ar no meio da linha: saiu dela, mas a carga ainda explode ao pousar.
func desistir_do_alvo() -> void:
	alvo = null


func _limpar_voo() -> void:
	_em_voo = false
	alvo = null
	if is_instance_valid(_obstaculo_pulado):
		_obstaculo_pulado.soltar(false)
	_obstaculo_pulado = null


func mult_do_pulso() -> float:
	return lerpf(1.0, BancoDeDados.balanceamento().corrimao_mult_pulso, carga)


func _explodir() -> void:
	var forca := carga
	carga = 0.0
	_limpar_voo()
	if is_instance_valid(obstaculo):
		obstaculo.soltar(false)
	obstaculo = null
	var bal := BancoDeDados.balanceamento()
	if forca < bal.corrimao_carga_minima or not jogador.pode_agir():
		return
	var classe := clampi(_manobra.classe if _manobra else 1, 1, 5)
	var raio := lerpf(bal.corrimao_raio_minimo, bal.corrimao_raio_maximo, forca) * jogador.atributos.raio_impacto_mult
	var dano := bal.dano_por_classe[classe - 1] * (_manobra.multiplicador_dano if _manobra else 1.0) * jogador.combos.multiplicador \
		* jogador.atributos.mult_dano * lerpf(1.0, bal.corrimao_mult_explosao, forca)
	var centro := jogador.global_position
	var cor := Color(1.0, 0.7, 0.25).lerp(Color(0.75, 0.95, 1.0), forca)
	SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, {"tipo": "manobra", "classe": maxi(classe, 3),
		"repulsao": 6.0 + 9.0 * forca, "lancamento": 5.0 * forca, "cor": cor}, 5.0)
	EfeitosVisuais.explosao(centro, raio, cor)
	EfeitosVisuais.onda_de_impacto(centro, raio * 1.15, cor, 0.4, 1.5 + forca * 2.0)
	Audio.tocar("explosao", -8.0 + forca * 7.0, 0.05, 1.35 - forca * 0.35)
	Eventos.tremer_camera.emit(0.15 + 0.35 * forca)
	explodiu.emit(forca)
