class_name InteligenciaArtificial
extends Node
## Decisões de um zumbi: perseguir o jogador (com caminho pela malha de navegação quando
## longe), manter distância (cuspidor), preparar golpe (com aviso visual), atacar, recuperar,
## saltar (mutante) e detonar (bombado). Atualiza menos vezes quando o zumbi está longe (LOD).
## Zumbis "vagantes" ficam zanzando perto de onde surgiram (espalhados pelo bairro) até
## perceberem o jogador (perto, barulho do skate rápido, dano ou um vizinho que viu); quem
## persegue e fica muito para trás desiste e volta a vagar onde está.

enum Estado { PERSEGUINDO, PREPARANDO, ATACANDO, RECUPERANDO, SALTANDO, VAGANDO }

const DISTANCIA_LOD := 38.0
const DISTANCIA_CAMINHO := 7.0
const RAIO_PERCEPCAO := 19.0
## Skate rápido faz barulho: percebem de mais longe.
const BONUS_BARULHO := 8.0
const RAIO_VAGAR := 7.0
const FATOR_VAGAR := 0.28
const DISTANCIA_DESISTIR := 58.0
## Ao perceber o jogador, o zumbi chama os vagantes por perto.
const RAIO_ALERTA_GRUPO := 9.0

var inimigo: Inimigo
var estado := Estado.PERSEGUINDO
var velocidade_desejada := Vector3.ZERO
## Progresso (0–1) da preparação do golpe — usado pela animação.
var preparo := 0.0

var _tempo_estado := 0.0
var _recarga := 0.0
## Já emendou um segundo ataque (Deadline): o próximo espera a pausa inteira.
var _emendou := false
var _caminho := PackedVector3Array()
var _indice_caminho := 0
var _tempo_caminho := 0.0
var _alvo_salto := Vector3.ZERO
var _origem_salto := Vector3.ZERO
var _fase_zigue := 0.0
var _quadro := 0
var _acumulado := 0.0
var _direcao_bote := Vector3.ZERO
var _acertou_bote := false
var _tempo_gemido := 0.0
## Vagando: ponto de origem, destino atual e pausa ao chegar.
var ancora := Vector3.ZERO
var _alvo_vagar := Vector3.ZERO
var _espera_vagar := 0.0
## Pose em que o vagante foi pego (SituacoesDeZumbi); vazia = zanzando normal.
var situacao := ""
## Percebeu alguém: fica imóvel por este tempo, com a cabeça torta, e só então vem.
const ESPANTO := 0.5
var espanto := 0.0


func reiniciar(dono: Inimigo) -> void:
	inimigo = dono
	estado = Estado.PERSEGUINDO
	situacao = ""
	velocidade_desejada = Vector3.ZERO
	preparo = 0.0
	espanto = 0.0
	_emendou = false
	_recarga = randf_range(0.3, 1.2)
	_caminho = PackedVector3Array()
	_tempo_caminho = randf() * 0.5
	_fase_zigue = randf() * TAU
	_quadro = randi() % 4
	_tempo_gemido = randf_range(3.0, 12.0)


func _physics_process(delta: float) -> void:
	if inimigo == null or not inimigo.esta_vivo():
		return
	var gerenciador := inimigo.gerenciador
	var jogador: Jogador = gerenciador.jogador if gerenciador else null
	if jogador == null or not is_instance_valid(jogador):
		velocidade_desejada = Vector3.ZERO
		return
	var distancia := FuncoesAuxiliares.distancia_horizontal(inimigo.global_position, jogador.global_position)
	# LOD: zumbis distantes pensam com menos frequência (o movimento continua suave).
	_quadro += 1
	_acumulado += delta
	if distancia > DISTANCIA_LOD and (estado == Estado.PERSEGUINDO or estado == Estado.VAGANDO) and _quadro % 4 != 0:
		return
	var passo := _acumulado
	_acumulado = 0.0
	_recarga = max(_recarga - passo, 0.0)
	_tempo_estado += passo
	_tempo_gemido -= passo
	if _tempo_gemido <= 0.0:
		_tempo_gemido = randf_range(6.0, 16.0)
		if distancia < 18.0:
			inimigo.gerenciador.vozes.falar(inimigo, -12.0)
	if jogador.estado == Jogador.Estado.MORTO:
		_vagar(passo)
		return
	match estado:
		Estado.PERSEGUINDO:
			_perseguir(jogador, distancia, passo)
		Estado.PREPARANDO:
			_preparar(jogador, distancia, passo)
		Estado.ATACANDO:
			_atacando(jogador, passo)
		Estado.RECUPERANDO:
			velocidade_desejada = velocidade_desejada.move_toward(Vector3.ZERO, 12.0 * passo)
			if _tempo_estado >= 0.35:
				_mudar(Estado.PERSEGUINDO)
		Estado.SALTANDO:
			_saltando(passo)
		Estado.VAGANDO:
			_vagando(jogador, distancia, passo)


func _mudar(novo: Estado) -> void:
	estado = novo
	_tempo_estado = 0.0
	if novo != Estado.PREPARANDO:
		preparo = 0.0


# --- Vagando ------------------------------------------------------------------------------
## Passa a vagar em volta de `ponto` (zumbis espalhados pelo bairro).
func vagar_em(ponto: Vector3) -> void:
	_mudar(Estado.VAGANDO)
	situacao = ""
	ancora = ponto
	_alvo_vagar = ponto
	_espera_vagar = randf_range(0.0, 2.5)
	_caminho = PackedVector3Array()


## Vagante parado numa situação (sentado, preso na catraca...) até perceber alguém.
func ficar_em(ponto: Vector3, rumo: float, nome: String) -> void:
	vagar_em(ponto)
	situacao = nome
	inimigo.rumo = rumo


## Percebeu o jogador (perto, dano ou aviso de outro zumbi): começa a perseguir.
func alertar() -> void:
	if estado != Estado.VAGANDO:
		return
	_mudar(Estado.PERSEGUINDO)
	situacao = ""
	_tempo_caminho = 0.0
	_recarga = maxf(_recarga, 0.4)
	espanto = ESPANTO


func esta_vagando() -> bool:
	return estado == Estado.VAGANDO


func _vagando(jogador: Jogador, distancia: float, delta: float) -> void:
	var percepcao := RAIO_PERCEPCAO if situacao == "" else SituacoesDeZumbi.PERCEPCAO
	if jogador.no_skate and jogador.velocidade_horizontal() > 9.0:
		percepcao += BONUS_BARULHO
	if distancia < percepcao and absf(jogador.global_position.y - inimigo.global_position.y) < 6.0:
		alertar()
		inimigo.gerenciador.alertar_proximos(inimigo.global_position, RAIO_ALERTA_GRUPO)
		if distancia < 24.0:
			inimigo.gerenciador.vozes.falar(inimigo, -8.0)
		return
	if situacao != "":
		velocidade_desejada = Vector3.ZERO
		return
	var ate := FuncoesAuxiliares.achatar(_alvo_vagar - inimigo.global_position)
	if ate.length() < 0.7 or _tempo_estado > 10.0:
		# Chegou (ou empacou): fica parado um pouco e escolhe outro ponto perto da âncora.
		velocidade_desejada = velocidade_desejada.move_toward(Vector3.ZERO, 6.0 * delta)
		_espera_vagar -= delta
		if _espera_vagar <= 0.0:
			var angulo := randf() * TAU
			var raio := randf_range(2.0, RAIO_VAGAR)
			_alvo_vagar = inimigo.gerenciador.ponto_navegavel(ancora + Vector3(cos(angulo) * raio, 0, sin(angulo) * raio))
			_espera_vagar = randf_range(1.5, 4.5)
			_tempo_estado = 0.0
		return
	velocidade_desejada = ate.normalized() * inimigo.velocidade * FATOR_VAGAR
	velocidade_desejada += inimigo.gerenciador.separacao(inimigo) * 0.5
	_virar_para(velocidade_desejada, delta, 3.0)


# --- Perseguição ---------------------------------------------------------------------------
func _perseguir(jogador: Jogador, distancia: float, delta: float) -> void:
	# Ficou muito para trás: desiste e passa a vagar por ali (não vira um bolo atrás do jogador).
	if distancia > DISTANCIA_DESISTIR:
		vagar_em(inimigo.global_position)
		return
	if espanto > 0.0:
		espanto -= delta
		velocidade_desejada = Vector3.ZERO
		_virar_para(FuncoesAuxiliares.achatar(jogador.global_position - inimigo.global_position), delta, 5.0)
		return
	var d := inimigo.dados
	var alvo := jogador.global_position
	var direcao := _direcao_ate(alvo, distancia, delta)
	var fator_velocidade := 1.0
	match d.comportamento:
		DadosDoInimigo.Comportamento.ATIRADOR:
			var ideal_min := 8.0
			var ideal_max := d.alcance_projetil * 0.8
			if distancia < ideal_min:
				direcao = -FuncoesAuxiliares.achatar(alvo - inimigo.global_position).normalized()
				fator_velocidade = 0.9
			elif distancia < ideal_max:
				var lateral := FuncoesAuxiliares.achatar(alvo - inimigo.global_position).normalized().cross(Vector3.UP)
				direcao = lateral * sin(_fase_zigue + _tempo_estado * 0.6)
				fator_velocidade = 0.4
			if distancia <= d.alcance_projetil and _recarga <= 0.0:
				_iniciar_preparo(jogador)
				return
		DadosDoInimigo.Comportamento.MUTANTE:
			# Zigue-zague errático.
			var lateral := direcao.cross(Vector3.UP)
			direcao = (direcao + lateral * sin(_fase_zigue + _tempo_estado * 3.2) * 0.8).normalized()
			if distancia > 5.0 and distancia < 10.0 and _recarga <= 0.0 and randf() < 0.04:
				_iniciar_salto(jogador)
				return
		DadosDoInimigo.Comportamento.EXPLOSIVO:
			fator_velocidade = 1.0 + clampf((14.0 - distancia) / 14.0, 0.0, 0.5)
	if d.comportamento != DadosDoInimigo.Comportamento.ATIRADOR:
		var alcance := d.alcance_ataque + inimigo.raio_de_acerto() * 0.5
		if d.comportamento == DadosDoInimigo.Comportamento.CORREDOR:
			alcance += 2.2
		if distancia <= alcance and _recarga <= 0.0 and absf(jogador.global_position.y - inimigo.global_position.y) < 2.2:
			_iniciar_preparo(jogador)
			return
	velocidade_desejada = direcao * inimigo.gerenciador.no_ritmo(inimigo.velocidade * fator_velocidade)
	velocidade_desejada += inimigo.gerenciador.separacao(inimigo)
	_virar_para(velocidade_desejada, delta, 8.0)


func _direcao_ate(alvo: Vector3, distancia: float, delta: float) -> Vector3:
	var posicao := inimigo.global_position
	if distancia > DISTANCIA_CAMINHO:
		_tempo_caminho -= delta
		if _tempo_caminho <= 0.0 or _caminho.is_empty():
			_tempo_caminho = randf_range(0.7, 1.3) * (2.0 if distancia > DISTANCIA_LOD else 1.0)
			_caminho = inimigo.gerenciador.calcular_caminho(posicao, alvo)
			_indice_caminho = 0
		while _indice_caminho < _caminho.size() and FuncoesAuxiliares.distancia_horizontal(_caminho[_indice_caminho], posicao) < 0.8:
			_indice_caminho += 1
		if _indice_caminho < _caminho.size():
			var direcao := FuncoesAuxiliares.achatar(_caminho[_indice_caminho] - posicao)
			if direcao.length() > 0.01:
				return direcao.normalized()
	else:
		_caminho = PackedVector3Array()
	var direta := FuncoesAuxiliares.achatar(alvo - posicao)
	return direta.normalized() if direta.length() > 0.01 else Vector3.ZERO


func _virar_para(direcao: Vector3, delta: float, taxa: float) -> void:
	if FuncoesAuxiliares.achatar(direcao).length() < 0.1:
		return
	var alvo := FuncoesAuxiliares.rumo_da_direcao(direcao)
	inimigo.rumo = FuncoesAuxiliares.aproximar_angulo(inimigo.rumo, alvo, taxa * delta)


func _vagar(delta: float) -> void:
	velocidade_desejada = FuncoesAuxiliares.direcao_do_rumo(inimigo.rumo) * inimigo.velocidade * 0.3
	inimigo.rumo += sin(_fase_zigue + _tempo_estado) * delta


# --- Ataque -------------------------------------------------------------------------------
func _iniciar_preparo(jogador: Jogador) -> void:
	_mudar(Estado.PREPARANDO)
	var d := inimigo.dados
	var frente := FuncoesAuxiliares.achatar(jogador.global_position - inimigo.global_position).normalized()
	match d.comportamento:
		DadosDoInimigo.Comportamento.TANQUE:
			var centro := inimigo.global_position + frente * 1.6
			EfeitosVisuais.telegrafo_circulo(centro, 2.4 * (1.2 if inimigo.elite else 1.0), d.tempo_preparo)
			inimigo.gerenciador.vozes.falar(inimigo, -4.0, true)
		DadosDoInimigo.Comportamento.EXPLOSIVO:
			EfeitosVisuais.telegrafo_circulo(inimigo.global_position, d.raio_explosao, d.tempo_preparo, Color(1.0, 0.85, 0.1, 0.8))
			Audio.tocar_em("cuspe", inimigo.global_position, -6.0, 0.0)
		DadosDoInimigo.Comportamento.CORREDOR:
			_direcao_bote = frente
			EfeitosVisuais.telegrafo_retangulo(inimigo.global_position, frente, 4.5, 1.0, d.tempo_preparo)
		_:
			inimigo.gerenciador.vozes.falar(inimigo, -6.0, true)


func _preparar(jogador: Jogador, distancia: float, delta: float) -> void:
	var d := inimigo.dados
	preparo = clampf(_tempo_estado / max(d.tempo_preparo, 0.05), 0.0, 1.0)
	var para_jogador := FuncoesAuxiliares.achatar(jogador.global_position - inimigo.global_position)
	velocidade_desejada = velocidade_desejada.move_toward(Vector3.ZERO, 14.0 * delta)
	if d.comportamento == DadosDoInimigo.Comportamento.EXPLOSIVO:
		# O bombado continua se arrastando enquanto o pavio queima.
		velocidade_desejada = para_jogador.normalized() * inimigo.velocidade * 0.4
		inimigo.rig.definir_brilho(preparo * (0.5 + 0.5 * sin(_tempo_estado * 30.0)))
	if d.comportamento != DadosDoInimigo.Comportamento.CORREDOR:
		_virar_para(para_jogador, delta, 10.0)
	if _tempo_estado >= d.tempo_preparo:
		_executar_ataque(jogador, distancia)


func _executar_ataque(jogador: Jogador, distancia: float) -> void:
	var d := inimigo.dados
	var dificuldade := Corrida.dificuldade()
	_recarga = d.intervalo_ataque * randf_range(0.9, 1.2) * dificuldade.mult_intervalo
	_emendou = not _emendou and randf() < dificuldade.chance_emendar
	if _emendou:
		_recarga = 0.3  # Emenda outro golpe, com o aviso de sempre.
	match d.comportamento:
		DadosDoInimigo.Comportamento.EXPLOSIVO:
			inimigo.rig.definir_brilho(0.0)
			SistemaDeAtaque.detonar(inimigo)
			return
		DadosDoInimigo.Comportamento.ATIRADOR:
			SistemaDeAtaque.cuspir(inimigo, jogador)
			_mudar(Estado.RECUPERANDO)
		DadosDoInimigo.Comportamento.CORREDOR:
			_acertou_bote = false
			_mudar(Estado.ATACANDO)
			velocidade_desejada = _direcao_bote * inimigo.velocidade * 2.6
		DadosDoInimigo.Comportamento.TANQUE:
			var frente := FuncoesAuxiliares.direcao_do_rumo(inimigo.rumo)
			SistemaDeAtaque.golpe_em_area(inimigo, inimigo.global_position + frente * 1.6, 2.4 * (1.2 if inimigo.elite else 1.0))
			_mudar(Estado.RECUPERANDO)
		_:
			SistemaDeAtaque.golpe_corpo_a_corpo(inimigo, jogador, d.alcance_ataque + 0.6)
			_mudar(Estado.RECUPERANDO)
	inimigo.animador.ao_atacar()


func _atacando(jogador: Jogador, _delta: float) -> void:
	# Bote do corredor: avança em linha reta e machuca no contato.
	if not _acertou_bote and not jogador.corrimao.no_trilho():
		var distancia := FuncoesAuxiliares.distancia_horizontal(jogador.global_position, inimigo.global_position)
		if distancia < 1.1 + inimigo.raio_de_acerto():
			_acertou_bote = true
			SistemaDeDano.ferir_jogador(inimigo.get_tree(), inimigo.dano, inimigo.global_position)
	if _tempo_estado >= 0.35:
		_mudar(Estado.RECUPERANDO)


# --- Salto do mutante ----------------------------------------------------------------------
func _iniciar_salto(jogador: Jogador) -> void:
	_mudar(Estado.SALTANDO)
	_origem_salto = inimigo.global_position
	_alvo_salto = jogador.global_position + FuncoesAuxiliares.achatar(jogador.velocity) * 0.4
	_recarga = 3.5
	EfeitosVisuais.telegrafo_circulo(_alvo_salto, 2.2, 0.85)
	inimigo.gerenciador.vozes.falar(inimigo, -3.0, true)
	inimigo.animador.ao_atacar()


func _saltando(_delta: float) -> void:
	var duracao := 0.85
	var t := clampf(_tempo_estado / duracao, 0.0, 1.0)
	var horizontal := FuncoesAuxiliares.achatar(_alvo_salto - _origem_salto)
	velocidade_desejada = horizontal / duracao
	if t < 0.5 and inimigo.is_on_floor():
		inimigo.velocity.y = 8.5
	if t >= 1.0 or (t > 0.5 and inimigo.is_on_floor()):
		SistemaDeAtaque.golpe_em_area(inimigo, inimigo.global_position, 2.2)
		_mudar(Estado.RECUPERANDO)
