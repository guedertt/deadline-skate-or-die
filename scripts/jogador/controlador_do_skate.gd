class_name ControladorDoSkate
extends Node
## Física personalizada do skate. Não é um personagem "deslizando": há momento linear,
## aceleração por remada, curva limitada pelos trucks, aderência das rodas (o skate derrapa
## se você virar rápido demais), gravidade ao longo das rampas, decolagem nas bordas,
## controle aéreo, aterrissagem, grind em corrimãos, manual com equilíbrio e queda (bail).

signal decolou
signal aterrissou(tempo_no_ar: float, velocidade_vertical: float)
signal caiu(motivo: String)
signal grind_iniciado(manobra: DadosDaManobra)
signal grind_terminado

enum EstadoSkate { ROLANDO, NO_AR, GRIND, MANUAL, CAIDO }

const VELOCIDADE_MAXIMA := 13.0
const FATOR_CRUZEIRO := 0.72
const ACELERACAO := 9.0
const CURVA_PARADO := 3.4
const CURVA_RAPIDO := 1.9
const ADERENCIA := 7.0
const FRENAGEM := 16.0
const ATRITO := 0.7
const PULO := 7.2
const GRAVIDADE_AR := 20.0
const CONTROLE_AEREO := 1.7
## Alcance do botão de grind (pop até o trilho, inclusive saindo do chão).
const ALCANCE_TRILHO := 2.2
const ALTURA_MAXIMA_TRILHO := 2.0
## Encaixe automático: caindo sobre um corrimão, alinhado com ele, o 50-50 sai sozinho.
const ALCANCE_ENCAIXE := 1.0
const ALINHAMENTO_ENCAIXE := 0.5
const VELOCIDADE_MINIMA_GRIND := 6.0
## Começo do grind/manual sem oscilação (tempo para o jogador se acertar).
const CARENCIA_EQUILIBRIO := 0.7

@onready var jogador: Jogador = get_parent()

var estado := EstadoSkate.ROLANDO
var tempo_no_ar := 0.0
var empurrando := false
var derrapando := false
## Freando sem direção: o skatista arrasta o pé de trás no chão (só visual; a frenagem é a mesma).
var freando_com_pe := false
var curvatura := 0.0
## Equilíbrio de grind/manual: -1 a 1 (fora disso = queda).
var equilibrio := 0.0
var manobra_continua: DadosDaManobra = null
var trilho_atual: Trilho = null
## Grind: fora da zona verde o medidor de desequilíbrio (0 a 1) enche; cheio, você cai.
var desequilibrio := 0.0
var zona_centro := 0.0
var zona_largura := 0.5
## Corrimão enferrujado: o embalo (0 a 1) acaba sozinho; martelar o Grind (L) repõe.
var embalo := 1.0
var _fase_torto := 0.0
## Multiplicador temporário de velocidade (habilidade Nitro Punk).
var mult_turbo := 1.0
var tempo_turbo := 0.0

var _velocidade_grind := 0.0
var _parametro_grind := 0.0
var _sentido_grind := 1.0
var _deriva := 0.0
var _tempo_caido := 0.0
var _recarga_grind := 0.0
var _tempo_na_continua := 0.0
var _tempo_sem_chao := 0.0
var _som_rodas := false


func _ready() -> void:
	Audio.iniciar_loop("rodas", "rodas_loop", -80.0)
	Audio.iniciar_loop("grind", "grind_loop", -80.0)
	_som_rodas = true


func _exit_tree() -> void:
	if _som_rodas:
		Audio.parar_loop("rodas")
		Audio.parar_loop("grind")


func processar_fisica(delta: float) -> void:
	_recarga_grind = max(_recarga_grind - delta, 0.0)
	if tempo_turbo > 0.0:
		tempo_turbo -= delta
		if tempo_turbo <= 0.0:
			mult_turbo = 1.0
	match estado:
		EstadoSkate.ROLANDO:
			_rolando(delta, false)
		EstadoSkate.MANUAL:
			_rolando(delta, true)
		EstadoSkate.NO_AR:
			_no_ar(delta)
		EstadoSkate.GRIND:
			_grind(delta)
		EstadoSkate.CAIDO:
			_caido(delta)
	_atualizar_sons()


func velocidade_maxima() -> float:
	var entrega := jogador.passiva.mult_velocidade() if jogador.passiva else 1.0
	return VELOCIDADE_MAXIMA * jogador.atributos.velocidade_maxima * mult_turbo * entrega


# --- No chão ----------------------------------------------------------------------------
func _rolando(delta: float, em_manual: bool) -> void:
	var j := jogador
	var a := j.atributos
	var entrada := j.entrada_no_mundo() if j.pode_agir() else Vector3.ZERO
	var horizontal := Vector3(j.velocity.x, 0.0, j.velocity.z)
	var velocidade := horizontal.length()
	var frente := FuncoesAuxiliares.direcao_do_rumo(j.rumo)
	# Se o skate está andando para trás (voltando de uma rampa), vira "fakie".
	if velocidade > 0.8 and horizontal.normalized().dot(frente) < -0.3:
		j.rumo = wrapf(j.rumo + PI, -PI, PI)
		frente = -frente
		j.animacoes.inverter_fakie()
	var vel_max := velocidade_maxima()
	var acelerando := Input.is_action_pressed("acelerar")
	var freando := Input.is_action_pressed("frear")
	derrapando = freando and entrada.length() > 0.3 and velocidade > 6.0 and not em_manual
	freando_com_pe = freando and not derrapando and velocidade > 0.6 and not em_manual
	empurrando = false
	curvatura = 0.0
	if entrada.length() > 0.1:
		var rumo_alvo := FuncoesAuxiliares.rumo_da_direcao(entrada)
		var diferenca := FuncoesAuxiliares.diferenca_angular(j.rumo, rumo_alvo)
		if abs(diferenca) > deg_to_rad(140.0) and velocidade > 2.5:
			# Direção oposta: freia em vez de dar meia-volta instantânea.
			velocidade = move_toward(velocidade, 0.0, FRENAGEM * a.frenagem * 0.8 * delta)
		else:
			var taxa := lerpf(CURVA_PARADO, CURVA_RAPIDO, clampf(velocidade / vel_max, 0.0, 1.0)) * a.curva
			if derrapando:
				taxa *= 1.9
			var antes := j.rumo
			j.rumo = FuncoesAuxiliares.aproximar_angulo(j.rumo, rumo_alvo, taxa * delta)
			curvatura = FuncoesAuxiliares.diferenca_angular(antes, j.rumo) / max(delta, 0.0001) / max(taxa, 0.01)
			if abs(diferenca) < deg_to_rad(75.0) and not freando and not em_manual:
				var alvo := vel_max if acelerando else vel_max * FATOR_CRUZEIRO
				if velocidade < alvo:
					var ac := ACELERACAO * a.aceleracao * (1.5 if acelerando else 1.0)
					velocidade = min(velocidade + ac * delta, alvo)
					empurrando = true
	if derrapando:
		velocidade = move_toward(velocidade, 0.0, 3.5 * delta)
		if randf() < 0.3:
			EfeitosVisuais.poeira(j.global_position, 1)
	elif freando:
		velocidade = move_toward(velocidade, 0.0, FRENAGEM * a.frenagem * delta)
	velocidade = move_toward(velocidade, 0.0, ATRITO / a.eficiencia * delta)
	if velocidade > vel_max * 1.3:
		velocidade = move_toward(velocidade, vel_max * 1.3, 6.0 * delta)
	frente = FuncoesAuxiliares.direcao_do_rumo(j.rumo)
	# Aderência: a direção real do movimento segue o rumo com atraso (derrapagem).
	var direcao := horizontal.normalized() if horizontal.length() > 0.3 else frente
	var aderencia := ADERENCIA * a.aderencia * (0.28 if derrapando else 1.0)
	direcao = FuncoesAuxiliares.slerp_seguro(direcao, frente, 1.0 - exp(-aderencia * delta)).normalized()
	horizontal = direcao * velocidade
	# Movimento no plano do chão + gravidade ao longo da inclinação.
	var normal := j.get_floor_normal() if j.is_on_floor() else Vector3.UP
	var v := horizontal
	if normal.y > 0.2:
		v.y = -(normal.x * horizontal.x + normal.z * horizontal.z) / normal.y
	var gravidade := Vector3(0.0, -GRAVIDADE_AR, 0.0)
	v += (gravidade - normal * gravidade.dot(normal)) * delta
	if not j.is_on_floor():
		v.y -= GRAVIDADE_AR * delta
	j.velocity = v
	j.move_and_slide()
	if em_manual:
		_atualizar_manual(delta, velocidade)
	if j.is_on_floor():
		_tempo_sem_chao = 0.0
	else:
		_tempo_sem_chao += delta
		if _tempo_sem_chao > 0.06 or j.velocity.y > 1.5:
			_decolar()


func _atualizar_manual(delta: float, velocidade: float) -> void:
	var a := jogador.atributos
	var entrada := Input.get_axis("mover_frente", "mover_tras")
	_atualizar_equilibrio(delta, entrada, a)
	if abs(equilibrio) >= 1.0:
		cair("Perdeu o equilíbrio no manual!")
		return
	if velocidade < 1.2:
		_encerrar_continua()
		estado = EstadoSkate.ROLANDO


func _atualizar_equilibrio(delta: float, entrada: float, a: AtributosDoJogador) -> void:
	_tempo_na_continua += delta
	_deriva = clampf(_deriva + randf_range(-1.0, 1.0) * 4.0 * delta, -1.3, 1.3)
	# Carência no começo e oscilação um pouco menor no corrimão.
	var carencia := clampf((_tempo_na_continua - CARENCIA_EQUILIBRIO * 0.4) / CARENCIA_EQUILIBRIO, 0.0, 1.0)
	var instabilidade := (1.0 - a.equilibrio) * carencia * (0.8 if estado == EstadoSkate.GRIND else 1.0)
	equilibrio += (_deriva * 0.8 + equilibrio * 0.9) * instabilidade * delta
	equilibrio -= entrada * 2.4 * delta
	Eventos.equilibrio_alterado.emit(equilibrio, true, "grind" if estado == EstadoSkate.GRIND else "manual")


func _decolar() -> void:
	if estado == EstadoSkate.MANUAL:
		_encerrar_continua()
	estado = EstadoSkate.NO_AR
	tempo_no_ar = 0.0
	decolou.emit()


# --- No ar ---------------------------------------------------------------------------------
func _no_ar(delta: float) -> void:
	var j := jogador
	tempo_no_ar += delta
	if j.manobras and j.manobras.tentar_encaixe_automatico():
		return
	var entrada := j.entrada_no_mundo() if j.pode_agir() else Vector3.ZERO
	var v := j.velocity
	v.y -= GRAVIDADE_AR * delta
	if entrada.length() > 0.1:
		var taxa := CONTROLE_AEREO * j.atributos.controle_aereo
		var rumo_alvo := FuncoesAuxiliares.rumo_da_direcao(entrada)
		j.rumo = FuncoesAuxiliares.aproximar_angulo(j.rumo, rumo_alvo, taxa * delta)
		var horizontal := Vector3(v.x, 0.0, v.z)
		var vel := horizontal.length()
		if vel > 0.5:
			var nova := FuncoesAuxiliares.slerp_seguro(horizontal.normalized(), FuncoesAuxiliares.direcao_do_rumo(j.rumo), 1.0 - exp(-taxa * 0.7 * delta))
			v.x = nova.x * vel
			v.z = nova.z * vel
	j.velocity = v
	j.move_and_slide()
	if j.is_on_floor() and v.y <= 0.5:
		_aterrissar(v.y)


func _aterrissar(velocidade_vertical: float) -> void:
	var tempo := tempo_no_ar
	estado = EstadoSkate.ROLANDO
	tempo_no_ar = 0.0
	_tempo_sem_chao = 0.0
	jogador.animacoes.ao_aterrissar(tempo)
	if tempo > 0.2:
		Audio.tocar("aterrissagem", -4.0 + clampf(tempo * 3.0, 0.0, 5.0))
		EfeitosVisuais.poeira(jogador.global_position, 6 + int(tempo * 6.0))
		if tempo > 0.8:
			Eventos.tremer_camera.emit(0.12)
	aterrissou.emit(tempo, velocidade_vertical)


## Ollie: pulo do skate. Funciona no chão, no manual e por um instante depois de sair de uma borda.
func ollie() -> bool:
	if not jogador.pode_agir():
		return false
	var no_chao := estado == EstadoSkate.ROLANDO or estado == EstadoSkate.MANUAL
	var coyote := estado == EstadoSkate.NO_AR and tempo_no_ar < 0.12 and jogador.velocity.y < 2.0
	if not (no_chao or coyote):
		return false
	if estado == EstadoSkate.MANUAL:
		_encerrar_continua()
	var j := jogador
	j.velocity.y = max(j.velocity.y, 0.0) + PULO * j.atributos.impulso_pulo
	if estado != EstadoSkate.NO_AR:
		estado = EstadoSkate.NO_AR
		tempo_no_ar = 0.0
		decolou.emit()
	j.animacoes.ao_ollie()
	Audio.tocar("ollie", -2.0)
	return true


# --- Grind --------------------------------------------------------------------------------
func trilho_proximo(alcance := ALCANCE_TRILHO) -> Trilho:
	var j := jogador
	var melhor: Trilho = null
	var menor := alcance
	for no in j.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		var trilho := no as Trilho
		if trilho == null:
			continue
		var p := trilho.ponto_mais_proximo(j.global_position)
		var distancia := FuncoesAuxiliares.distancia_horizontal(p, j.global_position)
		var altura := p.y - j.global_position.y
		if distancia < menor and altura > -1.5 and altura < ALTURA_MAXIMA_TRILHO:
			menor = distancia
			melhor = trilho
	return melhor


## Trilho onde o skatista está "pousando": perto na horizontal, com os pés um pouco acima
## (ou na altura) do trilho, descendo e indo mais ou menos no sentido dele. Pontas não contam.
func trilho_para_encaixe() -> Trilho:
	var j := jogador
	if estado != EstadoSkate.NO_AR or _recarga_grind > 0.0 or tempo_no_ar < 0.08 or j.velocity.y > 1.5:
		return null
	var horizontal := Vector3(j.velocity.x, 0.0, j.velocity.z)
	var melhor: Trilho = null
	var menor := ALCANCE_ENCAIXE
	for no in j.get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		var trilho := no as Trilho
		if trilho == null or trilho.comprimento() < 0.8:
			continue
		var t := trilho.parametro(j.global_position)
		if t <= 0.03 or t >= 0.97:
			continue
		var p := trilho.ponto_em(t)
		var distancia := FuncoesAuxiliares.distancia_horizontal(p, j.global_position)
		var altura := p.y - j.global_position.y
		if distancia >= menor or altura < -0.6 or altura > 0.35:
			continue
		if horizontal.length() > 1.5:
			var dir := FuncoesAuxiliares.achatar(trilho.direcao()).normalized()
			if absf(horizontal.normalized().dot(dir)) < ALINHAMENTO_ENCAIXE:
				continue
		menor = distancia
		melhor = trilho
	return melhor


func pode_grindar() -> bool:
	return _recarga_grind <= 0.0 and estado != EstadoSkate.CAIDO and trilho_proximo() != null


func iniciar_grind(manobra: DadosDaManobra) -> bool:
	if not pode_grindar():
		return false
	var trilho := trilho_proximo()
	var j := jogador
	if estado == EstadoSkate.MANUAL:
		_encerrar_continua()
	trilho_atual = trilho
	var antes := j.global_position
	_parametro_grind = clampf(trilho.parametro(j.global_position), 0.02, 0.98)
	var horizontal := Vector3(j.velocity.x, 0.0, j.velocity.z)
	var referencia := horizontal if horizontal.length() > 0.5 else j.direcao_frente()
	_sentido_grind = 1.0 if referencia.dot(trilho.direcao()) >= 0.0 else -1.0
	_velocidade_grind = max(horizontal.length(), VELOCIDADE_MINIMA_GRIND)
	manobra_continua = manobra
	estado = EstadoSkate.GRIND
	Salvamento.incrementar("grinds")
	equilibrio = 0.0
	desequilibrio = 0.0
	embalo = 1.0
	zona_centro = 0.0
	zona_largura = 0.5
	_fase_torto = randf() * TAU
	_tempo_na_continua = 0.0
	_deriva = randf_range(-0.3, 0.3)
	if trilho.tipo_trilho != Trilho.TipoDeTrilho.NORMAL and not Salvamento.dica_vista("trilho_%d" % trilho.tipo_trilho):
		Salvamento.marcar_dica("trilho_%d" % trilho.tipo_trilho)
		Eventos.mensagem.emit("CORRIMÃO ENFERRUJADO: martele o Grind (L)!" if trilho.tipo_trilho == Trilho.TipoDeTrilho.ENFERRUJADO
			else "CORRIMÃO TORTO: siga a zona verde!", Constantes.COR_AMARELO, 2.4)
	j.rumo = FuncoesAuxiliares.rumo_da_direcao(trilho.direcao() * _sentido_grind)
	j.global_position = trilho.ponto_em(_parametro_grind)
	j.animacoes.suavizar_encaixe(antes - j.global_position)
	j.velocity = trilho.direcao() * _sentido_grind * _velocidade_grind
	Audio.tocar("aterrissagem", -6.0, 0.1, 1.4)
	EfeitosVisuais.faiscas(j.global_position, Color(1.0, 0.8, 0.3), 12)
	grind_iniciado.emit(manobra)
	return true


func _grind(delta: float) -> void:
	var j := jogador
	var trilho := trilho_atual
	if not is_instance_valid(trilho):
		sair_do_grind(false)
		return
	var direcao := trilho.direcao() * _sentido_grind
	# Corrimãos inclinados aceleram na descida.
	_velocidade_grind += -direcao.y * GRAVIDADE_AR * 0.6 * delta
	_velocidade_grind = clampf(_velocidade_grind - 0.4 * delta, 3.5, velocidade_maxima() * 1.4)
	var entrada := Input.get_axis("mover_esquerda", "mover_direita")
	if _equilibrio_do_grind(delta, -entrada, trilho):
		return
	var velocidade := _velocidade_grind
	if trilho.tipo_trilho == Trilho.TipoDeTrilho.ENFERRUJADO:
		velocidade *= lerpf(0.35, 1.0, embalo)
	_parametro_grind += _sentido_grind * velocidade * delta / max(trilho.comprimento(), 0.1)
	if _parametro_grind <= 0.0 or _parametro_grind >= 1.0:
		sair_do_grind(false)
		return
	j.global_position = trilho.ponto_em(_parametro_grind)
	j.velocity = direcao * velocidade
	if randf() < 0.5:
		EfeitosVisuais.faiscas(j.global_position + Vector3(0, 0.1, 0), Color(1.0, 0.75, 0.3), 2)


## Equilíbrio no corrimão. O ponteiro (equilibrio, -1 a 1) oscila e é corrigido com ← →;
## a zona verde depende do tipo do trilho. Fora dela o desequilíbrio enche e, cheio, derruba.
## Devolve true se o skatista caiu.
func _equilibrio_do_grind(delta: float, entrada: float, trilho: Trilho) -> bool:
	var a := jogador.atributos
	_tempo_na_continua += delta
	_deriva = clampf(_deriva + randf_range(-1.0, 1.0) * 4.0 * delta, -1.3, 1.3)
	var carencia := clampf((_tempo_na_continua - CARENCIA_EQUILIBRIO * 0.4) / CARENCIA_EQUILIBRIO, 0.0, 1.0)
	var instabilidade := (1.0 - a.equilibrio) * carencia * 0.9
	equilibrio += (_deriva * 0.8 + equilibrio * 0.9) * instabilidade * delta
	equilibrio = clampf(equilibrio - entrada * 2.4 * delta, -1.0, 1.0)
	# Melhorias de equilíbrio alargam a zona verde.
	var folga := 1.0 + a.equilibrio * 0.7
	match trilho.tipo_trilho:
		Trilho.TipoDeTrilho.NORMAL:
			zona_centro = 0.0
			zona_largura = lerpf(0.5, 0.17, clampf(_tempo_na_continua / 7.0, 0.0, 1.0)) * folga
		Trilho.TipoDeTrilho.TORTO:
			zona_largura = 0.3 * folga
			zona_centro = sin(_tempo_na_continua * 1.6 + _fase_torto) * 0.55 * carencia
		Trilho.TipoDeTrilho.ENFERRUJADO:
			zona_centro = 0.0
			zona_largura = 0.42 * folga
			embalo -= delta * 0.6 * carencia
			if Input.is_action_just_pressed("manobra_grind"):
				embalo = minf(embalo + 0.22, 1.0)
				EfeitosVisuais.faiscas(jogador.global_position + Vector3(0, 0.1, 0), Trilho.COR_FERRUGEM.lightened(0.3), 6)
				Audio.tocar("aterrissagem", -12.0, 0.2, 1.8)
	var distancia := absf(equilibrio - zona_centro)
	if distancia > zona_largura:
		desequilibrio += delta * (0.7 + (distancia - zona_largura) * 1.4) * carencia
	else:
		desequilibrio = maxf(desequilibrio - delta * 0.45, 0.0)
	Eventos.equilibrio_alterado.emit(equilibrio, true, "grind")
	Eventos.medidor_de_grind.emit(zona_centro, zona_largura, desequilibrio, embalo, trilho.tipo_trilho)
	if desequilibrio >= 1.0:
		cair("Perdeu o equilíbrio no grind!")
		return true
	if trilho.tipo_trilho == Trilho.TipoDeTrilho.ENFERRUJADO and embalo <= 0.0:
		cair("Travou no corrimão enferrujado! Martele o Grind.")
		return true
	return false


func sair_do_grind(pulando: bool) -> void:
	if estado != EstadoSkate.GRIND:
		return
	var j := jogador
	var direcao := trilho_atual.direcao() * _sentido_grind if is_instance_valid(trilho_atual) else j.direcao_frente()
	j.velocity = FuncoesAuxiliares.achatar(direcao).normalized() * _velocidade_grind
	j.velocity.y = (PULO * j.atributos.impulso_pulo) if pulando else 3.2
	j.global_position += Vector3(0, 0.08, 0)
	trilho_atual = null
	_recarga_grind = 0.3
	_encerrar_continua()
	estado = EstadoSkate.NO_AR
	tempo_no_ar = 0.0
	if pulando:
		j.animacoes.ao_ollie()
		Audio.tocar("ollie", -2.0)
	grind_terminado.emit()


# --- Manual -----------------------------------------------------------------------------------
func iniciar_manual(manobra: DadosDaManobra) -> bool:
	if estado != EstadoSkate.ROLANDO or jogador.velocidade_horizontal() < 2.0:
		return false
	estado = EstadoSkate.MANUAL
	manobra_continua = manobra
	equilibrio = 0.0
	_tempo_na_continua = 0.0
	_deriva = randf_range(-0.3, 0.3)
	return true


func _encerrar_continua() -> void:
	manobra_continua = null
	Eventos.equilibrio_alterado.emit(0.0, false, "")


# --- Queda (bail) ------------------------------------------------------------------------------
func cair(motivo: String) -> void:
	if estado == EstadoSkate.CAIDO:
		return
	# Teimosia do Bode: de tempos em tempos ele se segura e o combo continua.
	if jogador.passiva and jogador.passiva.segurar_queda():
		if estado == EstadoSkate.GRIND:
			sair_do_grind(false)
		elif estado == EstadoSkate.MANUAL:
			_encerrar_continua()
			estado = EstadoSkate.ROLANDO
		equilibrio = 0.0
		desequilibrio = 0.0
		return
	if estado == EstadoSkate.GRIND:
		trilho_atual = null
		jogador.velocity.y = 2.0
	_encerrar_continua()
	estado = EstadoSkate.CAIDO
	_tempo_caido = BancoDeDados.balanceamento().duracao_queda
	jogador.velocity.x *= 0.45
	jogador.velocity.z *= 0.45
	jogador.manobras.cancelar()
	jogador.combos.interromper(motivo)
	jogador.animacoes.ao_cair()
	Audio.tocar("queda")
	Eventos.manobra_falhou.emit(motivo)
	Eventos.tremer_camera.emit(0.25)
	caiu.emit(motivo)


func _caido(delta: float) -> void:
	var j := jogador
	_tempo_caido -= delta
	var horizontal := Vector3(j.velocity.x, 0.0, j.velocity.z).move_toward(Vector3.ZERO, 9.0 * delta)
	j.velocity.x = horizontal.x
	j.velocity.z = horizontal.z
	j.velocity.y = -1.0 if j.is_on_floor() else j.velocity.y - GRAVIDADE_AR * delta
	j.move_and_slide()
	if _tempo_caido <= 0.0 and j.is_on_floor():
		estado = EstadoSkate.ROLANDO
		j.animacoes.ao_levantar()


# --- Transições de modo -------------------------------------------------------------------------
func ao_subir_no_skate() -> void:
	estado = EstadoSkate.ROLANDO
	_tempo_sem_chao = 0.0


func ao_descer_do_skate() -> void:
	_encerrar_continua()
	estado = EstadoSkate.ROLANDO
	derrapando = false
	freando_com_pe = false
	empurrando = false


func ao_morrer() -> void:
	_encerrar_continua()
	trilho_atual = null
	estado = EstadoSkate.CAIDO
	_tempo_caido = 9999.0


func ativar_turbo(multiplicador: float, duracao: float) -> void:
	mult_turbo = max(mult_turbo, multiplicador)
	tempo_turbo = max(tempo_turbo, duracao)


# --- Som ------------------------------------------------------------------------------------------
func _atualizar_sons() -> void:
	var j := jogador
	var velocidade := j.velocidade_horizontal()
	var rolando := j.no_skate and (estado == EstadoSkate.ROLANDO or estado == EstadoSkate.MANUAL) and j.is_on_floor()
	if rolando and velocidade > 0.5:
		Audio.ajustar_loop("rodas", lerpf(-26.0, -6.0, clampf(velocidade / VELOCIDADE_MAXIMA, 0.0, 1.0)), 0.7 + velocidade / VELOCIDADE_MAXIMA * 0.6)
	else:
		Audio.ajustar_loop("rodas", -80.0)
	if estado == EstadoSkate.GRIND:
		Audio.ajustar_loop("grind", -4.0, 0.8 + _velocidade_grind / 20.0)
	else:
		Audio.ajustar_loop("grind", -80.0)
