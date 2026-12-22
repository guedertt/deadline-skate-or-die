class_name AnimacoesDoJogador
extends Node
## Animações do skatista sobre o ModeloHumanoide (corpo CC0 com esqueleto real).
## - No skate: poses procedurais por estado (remando, curvando, no ar, manobra, grind, manual)
##   por cima de um clipe de base. O boneco, o shape, a IK das pernas e as poses das manobras (dados)
##   ficam no BonecoNoSkate, que a filmadora do menu também usa.
## - A pé: clipes da biblioteca (parado do personagem, trote, corrida, pulo, golpes, dano).
## - Queda do skate (bail): o corpo é arremessado para a frente e rola no chão (clipe "rolamento"),
##   o shape voa girando, quica e para virado; no fim ele volta deslizando para os pés e o skatista
##   sobe de novo. Sem giros bruscos do corpo.
## - Encaixe no corrimão: o corpo "sobe" suavemente até o trilho (o físico já está lá).

const ALTURA_PIVO_SKATE := BonecoNoSkate.ALTURA_PIVO
const TOPO_DO_SHAPE := BonecoNoSkate.TOPO_DO_SHAPE
## Fração do ciclo da remada em que o pé fica no chão.
const CONTATO_DA_REMADA := 0.52
## Parte da queda gasta rolando no chão (o resto é levantar e o shape voltar para os pés).
const FIM_DO_ROLAMENTO := 0.62

var jogador: Jogador
var visual: BonecoNoSkate
var inclinacao: Node3D
var giro_corpo: Node3D
var rig: ModeloHumanoide
var pivo_skate: Node3D
var skate_modelo: Node3D:
	get: return visual.skate_modelo
	set(v): visual.skate_modelo = v

var _fakie := false
var _ciclo := 0.0
var _squash := 0.0
var _flash := 0.0
var _tempo_pancada := 0.0
var _tempo := 0.0
var _morto := false
var _queda := 0.0
var _skate_nas_costas := false
## Golpe/ação a pé em andamento: clipe ou pose procedural com duração.
var _acao_clipe: StringName = &""
var _acao_pose: Callable
var _acao_tempo := 0.0
var _acao_duracao := 0.0
var _caido_tempo := 0.0
var _no_ar_a_pe := 0.0
## Queda: onde o shape começou o voo, onde ele para no chão e o sentido do arremesso (mundo).
var _poeira_freio := 0.0

var _skate_queda_inicio := Vector3.ZERO
var _skate_queda_alvo := Vector3.ZERO
var _giro_queda := 1.0


func configurar(dono: Jogador) -> void:
	jogador = dono
	visual = BonecoNoSkate.new()
	visual.name = "Visual"
	jogador.add_child(visual)
	var dados := jogador.dados_personagem
	visual.montar(dados.aparencia_completa() if dados else {}, dados.ajuste_postura if dados else {}, ConstrutorDeSkate.pecas_equipadas())
	inclinacao = visual.inclinacao
	giro_corpo = visual.giro_corpo
	rig = visual.rig
	pivo_skate = visual.pivo_skate
	visual.rotation.y = jogador.rumo


## Reconstrói o modelo do skate (após trocar peças).
func atualizar_skate() -> void:
	var pai := skate_modelo.get_parent()
	var transformacao := skate_modelo.transform
	skate_modelo.queue_free()
	skate_modelo = ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
	pai.add_child(skate_modelo)
	skate_modelo.transform = transformacao


func _process(delta: float) -> void:
	if jogador == null:
		return
	_tempo += delta
	var alvo_rumo := jogador.rumo + (PI if _fakie and jogador.no_skate else 0.0)
	visual.rotation.y = lerp_angle(visual.rotation.y, alvo_rumo, 1.0 - exp(-18.0 * delta))
	_squash = move_toward(_squash, 0.0, delta * 4.0)
	# Encaixe suave: o visual volta para a posição física (entrada no corrimão, pop no trilho).
	if visual.position != Vector3.ZERO:
		visual.position = visual.position.lerp(Vector3.ZERO, 1.0 - exp(-16.0 * delta))
		if visual.position.length() < 0.01:
			visual.position = Vector3.ZERO
	visual.scale = Vector3(1.0 + _squash * 0.15, 1.0 - _squash * 0.22, 1.0 + _squash * 0.15)
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * 5.0)
		rig.definir_flash(_flash)
	# Piscar durante a invencibilidade após dano.
	rig.raiz.visible = not (jogador.piscando() and fmod(_tempo, 0.14) < 0.05) or _morto
	_tempo_pancada = max(_tempo_pancada - delta, 0.0)
	if _morto:
		_animar_morte(delta)
		return
	if jogador.no_skate:
		var pose: Dictionary = _pose_skate(delta)
		if jogador.skate.estado == ControladorDoSkate.EstadoSkate.CAIDO:
			_animar_queda(delta)
		else:
			_caido_tempo = 0.0
			rig.tocar(&"parado", 0.2)
			_misturar_influencia(1.0, delta)
		rig.aplicar(pose, visual.suavidade, delta)
	else:
		_animar_a_pe(delta)
	rig.raiz.rotation.y = lerp_angle(rig.raiz.rotation.y, visual.rot_raiz, 1.0 - exp(-12.0 * delta))


func _misturar_influencia(alvo: float, delta: float, velocidade: float = 8.0) -> void:
	rig.definir_influencia_pose(move_toward(rig.influencia_pose(), alvo, velocidade * delta))


# --- Poses no skate ------------------------------------------------------------------------
func _pose_skate(delta: float) -> Dictionary:
	var skate := jogador.skate
	var manobras := jogador.manobras
	var velocidade := jogador.velocidade_horizontal()
	var pose := visual.pose_base()
	visual.rot_raiz = PI * 0.5
	var alvo_pivo_rot := Vector3.ZERO
	var alvo_pivo_pos := Vector3(0, ALTURA_PIVO_SKATE, 0)
	var alvo_inclinacao := Vector3.ZERO
	var alvo_giro := 0.0
	var alvo_queda := 0.0
	visual.fita.ligada = false
	visual.suavidade = BonecoNoSkate.SUAVIDADE
	match skate.estado:
		ControladorDoSkate.EstadoSkate.ROLANDO:
			if jogador.derrapada.ativa:
				alvo_giro = _pose_do_dash(pose)
				alvo_pivo_rot.x = _empinada_do_dash()
				_ciclo = 0.0
			elif skate.derrapando:
				alvo_giro = _pose_derrapagem(pose, skate)
			elif skate.empurrando:
				_pose_remada(pose, delta, velocidade)
			elif skate.freando_com_pe:
				_pose_freio(pose, delta)
			else:
				_ciclo = 0.0
			alvo_inclinacao.z = -skate.curvatura * clampf(velocidade / 10.0, 0.0, 1.0) * 0.32
			if jogador.is_on_floor():
				var normal := visual.global_basis.inverse() * jogador.get_floor_normal()
				alvo_inclinacao.x = atan2(normal.z, normal.y)
				alvo_inclinacao.z += -atan2(normal.x, normal.y)
			if jogador.derrapada.ativa and jogador.derrapada.tipo == Derrapada.Tipo.LADO:
				# Corpo jogado para trás, contra o deslize.
				alvo_inclinacao.z -= jogador.derrapada.sinal * 0.5
		ControladorDoSkate.EstadoSkate.NO_AR:
			alvo_pivo_pos.y += BonecoNoSkate.SUBIDA_NO_AR
			var m := manobras.manobra_atual
			visual.fita.ligada = true
			visual.fita.cor = (m.cor_da_familia() if m else DadosDaManobra.COR_DA_FAMILIA[DadosDaManobra.Familia.OLLIE])
			if m:
				visual.posar_aerea(pose, m, manobras.progresso, manobras.rotacao_da_prancha(), manobras.giro_do_corpo())
				return pose
			visual.pose_de_voo(pose)
		ControladorDoSkate.EstadoSkate.GRIND, ControladorDoSkate.EstadoSkate.MANUAL:
			var continua := skate.manobra_continua if skate.manobra_continua else BancoDeDados.manobra(&"fifty_fifty")
			var alvos := visual.posar_continua(pose, continua)
			alvo_pivo_rot = alvos["rot"]
			alvo_pivo_pos = alvos["pos"]
			visual.fita.ligada = true
			visual.fita.cor = continua.cor_da_familia()
			if skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
				alvo_inclinacao.z = _pender_no_trilho(pose, visual.rot_raiz == 0.0)
			else:
				alvo_inclinacao.x = skate.equilibrio * 0.25
		ControladorDoSkate.EstadoSkate.CAIDO:
			# O corpo rola para a frente (clipe); o shape segue a própria trajetória no mundo.
			visual.rot_raiz = 0.0
			_posicionar_skate_da_queda()
			inclinacao.rotation = inclinacao.rotation.lerp(Vector3.ZERO, 1.0 - exp(-10.0 * delta))
			giro_corpo.rotation = giro_corpo.rotation.lerp(Vector3.ZERO, 1.0 - exp(-10.0 * delta))
			return pose
	if skate.mult_turbo > 1.0:
		visual.fita.ligada = true
		visual.fita.cor = Color(1.0, 0.5, 0.1)
	var rapido := jogador.derrapada.ativa or skate.estado == ControladorDoSkate.EstadoSkate.GRIND
	var fator := 1.0 - exp(-(28.0 if jogador.derrapada.ativa else 16.0) * delta)
	pivo_skate.rotation = pivo_skate.rotation.lerp(alvo_pivo_rot, fator)
	pivo_skate.position = pivo_skate.position.lerp(alvo_pivo_pos, fator)
	inclinacao.rotation = inclinacao.rotation.lerp(alvo_inclinacao, 1.0 - exp(-(20.0 if rapido else 8.0) * delta))
	giro_corpo.rotation.y = lerp_angle(giro_corpo.rotation.y, alvo_giro, fator)
	_queda = move_toward(_queda, alvo_queda, delta * 4.0)
	giro_corpo.rotation.x = -_queda * deg_to_rad(70.0)
	return pose


# --- Remada, freio e derrapagem (IK das pernas) ----------------------------------------------
## Remada: o corpo vira para a frente, o pé da frente fica sobre o truck dianteiro e o de trás
## desce até o chão, empurra para trás e volta pelo ar. Os pés são posicionados por IK, então o
## pé encosta no chão em qualquer personagem (as medidas vêm do esqueleto de cada um).
func _pose_remada(pose: Dictionary, delta: float, velocidade: float) -> void:
	visual.suavidade = BonecoNoSkate.SUAVIDADE_IK
	_ciclo = fmod(_ciclo + delta * lerpf(1.15, 1.6, clampf(velocidade / 10.0, 0.0, 1.0)), 1.0)
	visual.rot_raiz = deg_to_rad(28.0)
	var tornozelo := visual.altura_tornozelo()
	var perna := visual.comprimento_perna()
	var alvo_tras: Vector3
	var afundar := 0.0
	var fase_bracos: float
	if _ciclo < CONTATO_DA_REMADA:
		# Pé no chão, empurrando de frente para trás.
		var s := _ciclo / CONTATO_DA_REMADA
		alvo_tras = Vector3(0.29, tornozelo, lerpf(0.2, -0.42, s))
		afundar = sin(s * PI)
		fase_bracos = s
	else:
		# Pé no ar, voltando para a frente.
		var s := (_ciclo - CONTATO_DA_REMADA) / (1.0 - CONTATO_DA_REMADA)
		var suave := s * s * (3.0 - 2.0 * s)
		alvo_tras = Vector3(lerpf(0.29, 0.2, sin(s * PI)), tornozelo + sin(s * PI) * 0.16, lerpf(-0.42, 0.2, suave))
		fase_bracos = 1.0 - suave
	# O quadril desce o bastante para a perna de trás alcançar o chão; afunda mais no meio do empurrão.
	pose["quadril_pos"] = visual.quadril_na_altura(tornozelo + perna * 0.9 - afundar * 0.035)
	visual.alcancar(pose, "r", Vector3(-0.03, TOPO_DO_SHAPE + tornozelo, 0.17))
	visual.alcancar(pose, "l", alvo_tras)
	pose["tronco"] = Vector3(20.0 + afundar * 8.0, lerpf(8.0, -8.0, fase_bracos), 0)
	pose["cabeca"] = Vector3(-6, -22, 0)
	var balanco := lerpf(-1.0, 1.0, fase_bracos)
	pose["braco_e"] = Vector3(balanco * 38.0, 0, 16)
	pose["antebraco_e"] = Vector3(-30, 0, 0)
	pose["braco_d"] = Vector3(-balanco * 38.0, 0, -16)
	pose["antebraco_d"] = Vector3(-30, 0, 0)


## Freio de pé: o pé de trás desce e arrasta no chão, o corpo fica de frente e um pouco para trás.
func _pose_freio(pose: Dictionary, delta: float) -> void:
	visual.suavidade = BonecoNoSkate.SUAVIDADE_IK
	visual.rot_raiz = deg_to_rad(32.0)
	var tornozelo := visual.altura_tornozelo()
	var tremida := sin(_tempo * 55.0) * 0.006
	pose["quadril_pos"] = visual.quadril_na_altura(tornozelo + visual.comprimento_perna() * 0.9)
	visual.alcancar(pose, "r", Vector3(-0.03, TOPO_DO_SHAPE + tornozelo, 0.15))
	visual.alcancar(pose, "l", Vector3(0.27, tornozelo + tremida, -0.2))
	pose["tronco"] = Vector3(-4, 6, 0)
	pose["cabeca"] = Vector3(-4, -24, 0)
	pose["braco_e"] = Vector3(-10, 0, 40)
	pose["antebraco_e"] = Vector3(-20, 0, 0)
	pose["braco_d"] = Vector3(-10, 0, -40)
	pose["antebraco_d"] = Vector3(-20, 0, 0)
	_poeira_freio -= delta
	if _poeira_freio <= 0.0:
		_poeira_freio = 0.09
		EfeitosVisuais.poeira(visual.global_transform * Vector3(0.27, 0.05, -0.2), 1)


## Derrapagem (powerslide): o shape e o corpo giram juntos de lado, então os pés continuam no
## shape. Devolve o giro do conjunto (corpo + shape) em radianos.
func _pose_derrapagem(pose: Dictionary, skate: ControladorDoSkate) -> float:
	var sinal := signf(skate.curvatura) if skate.curvatura != 0.0 else 1.0
	# Com o sinal negativo o skatista fica de frente para onde está indo (frontside).
	var de_frente := sinal < 0.0
	visual.pes_no_shape(pose, 0.74)
	# Tronco inclinado para longe do movimento, segurando o deslize.
	pose["tronco"] = Vector3(-16.0 if de_frente else 30.0, 0, 0)
	pose["cabeca"] = Vector3(0, -15.0 if de_frente else 15.0, 0)
	pose["braco_e"] = Vector3(-20, 0, 62)
	pose["braco_d"] = Vector3(-20, 0, -62)
	return deg_to_rad(72.0) * sinal


## Derrapada (Derrapada): cada direção tem a sua silhueta. Devolve o giro do conjunto (corpo + shape).
func _pose_do_dash(pose: Dictionary) -> float:
	var d := jogador.derrapada
	var p := d.progresso()
	match d.tipo:
		Derrapada.Tipo.LADO:
			# Shape atravessado em relação ao caminho; braços abertos segurando o deslize.
			visual.pes_no_shape(pose, 0.6)
			var frontal := d.sinal < 0.0
			pose["tronco"] = Vector3(-24.0 if frontal else 38.0, 0, 0)
			pose["cabeca"] = Vector3(0, -30.0, 0)
			pose["braco_e"] = Vector3(-35, 0, 95)
			pose["braco_d"] = Vector3(-10, 0, -80)
			pose["antebraco_e"] = Vector3(-15, 0, 0)
			var ao_lado := rad_to_deg(atan2(d.distancia() / 0.28, maxf(jogador.velocidade_horizontal() * 0.6, 0.1)))
			return deg_to_rad(maxf(100.0 - ao_lado, 28.0)) * d.sinal * sin(minf(p * 1.6, 1.0) * PI * 0.5)
		Derrapada.Tipo.TRAS:
			# Agachado na rabeta, nariz no ar, braços puxando o giro.
			visual.pes_no_shape(pose, 0.55)
			pose["tronco"] = Vector3(18, 45.0 * (1.0 - p), 0)
			pose["cabeca"] = Vector3(0, -60, 0)
			pose["braco_e"] = Vector3(-60, 0, 70)
			pose["braco_d"] = Vector3(30, 0, -85)
			return PI * (1.0 - smoothstep(0.0, 0.75, p))
	# Frente: passada longa e baixa, corpo quase deitado.
	visual.suavidade = BonecoNoSkate.SUAVIDADE_IK
	visual.rot_raiz = deg_to_rad(18.0)
	var tornozelo := visual.altura_tornozelo()
	var s := smoothstep(0.0, 0.7, p)
	pose["quadril_pos"] = visual.quadril_na_altura(tornozelo + visual.comprimento_perna() * 0.72)
	visual.alcancar(pose, "r", Vector3(-0.03, TOPO_DO_SHAPE + tornozelo, 0.19))
	visual.alcancar(pose, "l", Vector3(0.24, tornozelo + maxf(p - 0.7, 0.0) * 0.5, lerpf(0.15, -0.62, s)))
	pose["tronco"] = Vector3(48.0, lerpf(14.0, -14.0, s), 0)
	pose["cabeca"] = Vector3(-34, -14, 0)
	pose["braco_e"] = Vector3(lerpf(-70.0, 60.0, s), 0, 14)
	pose["braco_d"] = Vector3(lerpf(60.0, -70.0, s), 0, -14)
	pose["antebraco_e"] = Vector3(-55, 0, 0)
	pose["antebraco_d"] = Vector3(-55, 0, 0)
	return 0.0


## Nariz levantado no giro de 180° (roda na rabeta) e na arrancada para a frente.
func _empinada_do_dash() -> float:
	var arco := sin(jogador.derrapada.progresso() * PI)
	match jogador.derrapada.tipo:
		Derrapada.Tipo.TRAS: return deg_to_rad(-24.0) * arco
		Derrapada.Tipo.FRENTE: return deg_to_rad(-8.0) * arco
	return 0.0


## No corrimão o boneco mostra o equilíbrio: o tronco cai para o lado e os braços giram feito hélice.
## Devolve quanto o conjunto inteiro (shape junto) pende.
func _pender_no_trilho(pose: Dictionary, de_frente: bool) -> float:
	var pende := jogador.corrimao.inclinacao
	var forca := absf(pende)
	if de_frente:
		pose["tronco"] = pose["tronco"] + Vector3(0, 0, pende * 26.0)
	else:
		# De lado no shape: a direita de quem anda é a nuca do boneco.
		pose["tronco"] = pose["tronco"] + Vector3(-pende * 34.0, 0, 0)
	if forca > 0.15:
		var volta := _tempo * 17.0
		pose["braco_e"] = Vector3(sin(volta) * 75.0 * forca, 0, 85.0 + cos(volta) * 45.0 * forca)
		pose["braco_d"] = Vector3(sin(volta + 2.2) * 75.0 * forca, 0, -85.0 - cos(volta + 2.2) * 45.0 * forca)
		pose["cabeca"] = pose["cabeca"] + Vector3(0, 0, pende * -14.0)
	return pende * 0.42


# --- A pé (clipes) ----------------------------------------------------------------------------
func _animar_a_pe(delta: float) -> void:
	visual.rot_raiz = 0.0
	var fator := 1.0 - exp(-14.0 * delta)
	inclinacao.rotation = inclinacao.rotation.lerp(Vector3.ZERO, fator)
	giro_corpo.rotation = giro_corpo.rotation.lerp(Vector3.ZERO, fator)
	# Golpe ou ação em andamento tem prioridade sobre a locomoção.
	if _acao_duracao > 0.0:
		_acao_tempo += delta
		var t := clampf(_acao_tempo / _acao_duracao, 0.0, 1.0)
		if _acao_pose.is_valid():
			var resultado: Dictionary = _acao_pose.call(t)
			rig.aplicar(resultado, 22.0, delta)
			_misturar_influencia(sin(t * PI) * 0.9 + 0.1 if t < 1.0 else 0.0, delta, 14.0)
		else:
			_misturar_influencia(0.0, delta, 10.0)
		if _acao_tempo >= _acao_duracao:
			_acao_duracao = 0.0
			_acao_pose = Callable()
		return
	_misturar_influencia(0.0, delta, 10.0)
	var velocidade := jogador.velocidade_horizontal()
	var dados := jogador.dados_personagem
	if not jogador.is_on_floor():
		_no_ar_a_pe += delta
		if _no_ar_a_pe > 0.12:
			rig.tocar(&"salto_ar" if jogador.velocity.y < 0.0 else &"pulo_ar", 0.15)
	elif velocidade > 0.4:
		_no_ar_a_pe = 0.0
		if jogador.movimentacao.correndo:
			rig.tocar(dados.animacao_correr if dados else &"correr", 0.18, clampf(velocidade / 6.6, 0.6, 1.5))
		elif velocidade > 2.6:
			rig.tocar(&"trotar", 0.18, clampf(velocidade / 4.3, 0.6, 1.4))
		else:
			rig.tocar(dados.animacao_andar if dados else &"andar", 0.18, clampf(velocidade / 1.6, 0.6, 1.6))
	else:
		_no_ar_a_pe = 0.0
		rig.tocar(dados.animacao_parado if dados else &"parado", 0.25)


## Executa um golpe/ação a pé. `pose` (opcional) recebe t (0–1) e devolve uma pose procedural
## (chutes e golpes sem clipe); senão toca o clipe com a velocidade indicada.
func tocar_acao(clipe: StringName, duracao: float, velocidade: float = 1.0, pose: Callable = Callable()) -> void:
	_acao_clipe = clipe
	_acao_tempo = 0.0
	_acao_duracao = duracao
	_acao_pose = pose
	if clipe != &"":
		rig.tocar(clipe, 0.06, velocidade, true)


func em_acao() -> bool:
	return _acao_duracao > 0.0


## Bail: rolamento para a frente (até 62% da queda) e, no fim, volta à base em cima do shape.
func _animar_queda(delta: float) -> void:
	_caido_tempo += delta
	var duracao := jogador.skate.duracao_da_queda
	var fim_do_rolamento := duracao * FIM_DO_ROLAMENTO
	if _caido_tempo < fim_do_rolamento:
		_misturar_influencia(0.0, delta, 14.0)
		rig.tocar(&"rolamento", 0.06, rig.duracao(&"rolamento") / maxf(fim_do_rolamento, 0.1))
	else:
		# Levanta já indo para a base de skate (a pose procedural volta a mandar).
		rig.tocar(&"parado", 0.25)
		_misturar_influencia(1.0, delta, 3.0)


## Shape durante a queda: voa girando até o ponto de parada, quica, fica virado e, no fim,
## desliza de volta para os pés (desvira no caminho). Posição calculada no mundo.
func _posicionar_skate_da_queda() -> void:
	var duracao := jogador.skate.duracao_da_queda
	var t := _caido_tempo
	var mundo: Vector3
	var rotacao: Vector3
	var voo := 0.42
	var volta := duracao * FIM_DO_ROLAMENTO
	if t < voo:
		var s := t / voo
		var e := 1.0 - (1.0 - s) * (1.0 - s)
		mundo = _skate_queda_inicio.lerp(_skate_queda_alvo, e) + Vector3(0, sin(s * PI) * 0.85, 0)
		rotacao = Vector3(e * TAU * 1.5 * _giro_queda, e * PI * 0.6, PI * e)
	elif t < volta:
		var q := t - voo
		mundo = _skate_queda_alvo + Vector3(0, absf(sin(q * 13.0)) * 0.16 * exp(-q * 7.0), 0)
		rotacao = Vector3(0, PI * 0.6, PI)
	else:
		var r := clampf((t - volta) / maxf(duracao - volta, 0.05), 0.0, 1.0)
		var e := r * r * (3.0 - 2.0 * r)
		var pes := jogador.global_position + Vector3(0, ALTURA_PIVO_SKATE, 0)
		mundo = _skate_queda_alvo.lerp(pes, e) + Vector3(0, sin(r * PI) * 0.35, 0)
		rotacao = Vector3(0, PI * 0.6, PI).lerp(Vector3.ZERO, e)
	pivo_skate.position = giro_corpo.to_local(mundo)
	# A rotação é relativa ao corpo (que segue o rumo): suficiente para o shape girar e virar.
	pivo_skate.rotation = rotacao


## Encaixe em corrimão: o físico já foi para o trilho; o visual parte de onde estava.
func suavizar_encaixe(deslocamento: Vector3) -> void:
	visual.position += deslocamento


# --- Eventos de animação ----------------------------------------------------------------------
func ao_trocar_modo(no_skate: bool) -> void:
	_skate_nas_costas = not no_skate
	if no_skate:
		skate_modelo.reparent(pivo_skate, false)
		skate_modelo.transform = Transform3D(Basis.IDENTITY, Vector3(0, -ALTURA_PIVO_SKATE, 0))
		skate_modelo.scale = Vector3.ONE
		_fakie = false
		rig.definir_influencia_pose(1.0)
	else:
		visual.shape_nas_costas()
		pivo_skate.rotation = Vector3.ZERO
		pivo_skate.position = Vector3(0, ALTURA_PIVO_SKATE, 0)
	_squash = 0.5


## Golpes "com shape": o skate sai das costas para a mão direita (como um taco) e volta depois.
func segurar_shape(ativo: bool) -> void:
	if jogador.no_skate:
		return
	if ativo:
		visual.shape_na_mao()
	else:
		visual.shape_nas_costas()


func ao_ollie() -> void:
	_squash = -0.4


func ao_derrapar(tipo: Derrapada.Tipo) -> void:
	_squash = -0.25 if tipo == Derrapada.Tipo.AR else 0.7


func ao_aterrissar(tempo_no_ar: float) -> void:
	_squash = clampf(tempo_no_ar * 0.6, 0.15, 0.9)


func ao_concluir_manobra(manobra: DadosDaManobra) -> void:
	var giro := int(round(abs(manobra.rotacao_corpo))) % 360
	if giro == 180:
		_fakie = not _fakie
		visual.rotation.y += PI
	giro_corpo.rotation = Vector3.ZERO
	pivo_skate.rotation = Vector3.ZERO


func inverter_fakie() -> void:
	_fakie = not _fakie


func ao_cair() -> void:
	_flash = 0.3
	_caido_tempo = 0.0
	# O corpo vira de frente para o arremesso na hora (sem giro visível).
	visual.rot_raiz = 0.0
	rig.raiz.rotation.y = 0.0
	_fakie = false
	visual.rotation.y = jogador.rumo
	var frente := jogador.direcao_frente()
	var velocidade := jogador.velocidade_horizontal() / 0.45
	var lado := frente.cross(Vector3.UP).normalized()
	_giro_queda = -1.0 if randf() < 0.5 else 1.0
	_skate_queda_inicio = pivo_skate.global_position
	_skate_queda_alvo = jogador.global_position + frente * (1.2 + minf(velocidade, 14.0) * 0.15) \
		+ lado * randf_range(-0.5, 0.5) + Vector3(0, ALTURA_PIVO_SKATE, 0)
	EfeitosVisuais.poeira(jogador.global_position, 10)


func ao_levantar() -> void:
	_fakie = false
	_squash = 0.3


## Rolamento a pé (esquiva): o clipe de rolamento acelerado para caber na duração.
func ao_rolar(duracao: float) -> void:
	tocar_acao(&"rolamento", duracao, rig.duracao(&"rolamento") / maxf(duracao, 0.1))


func ao_receber_dano() -> void:
	_flash = 1.0
	if not jogador.no_skate and not em_acao():
		tocar_acao(&"dano_peito", 0.3, 1.0)


func ao_pancada() -> void:
	_tempo_pancada = 0.35
	tocar_acao(&"soco_jab", 0.4, 2.0)


func ao_morrer() -> void:
	_morto = true
	_flash = 1.0
	rig.definir_influencia_pose(0.0)
	rig.tocar(&"morte", 0.1, 1.2)


func _animar_morte(delta: float) -> void:
	var fator := 1.0 - exp(-6.0 * delta)
	inclinacao.rotation = inclinacao.rotation.lerp(Vector3.ZERO, fator)
	giro_corpo.rotation = giro_corpo.rotation.lerp(Vector3.ZERO, fator)
	if jogador.no_skate:
		pivo_skate.position = pivo_skate.position.lerp(Vector3(0.8, 0.0, 1.8), fator)
		pivo_skate.rotation = pivo_skate.rotation.lerp(Vector3(0, 1.2, PI), fator)
