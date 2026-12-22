class_name AnimadorDeZumbi
extends Node
## Animação dos zumbis sobre o ModeloHumanoide: clipes da biblioteca (caminhada de zumbi,
## corrida, rastejar, arranhão, golpes, reação a dano, morte) e, por cima, poses procedurais
## de preparação de golpe (braços erguidos do tanque, bote do corredor, inchaço do explosivo).
## O AnimationPlayer roda em modo manual: zumbis longe da câmera atualizam menos vezes por
## segundo (economia de CPU em hordas grandes).

var inimigo: Inimigo
var _tranco := 0.0
var _golpe := 0.0
var _morte := 0.0
var _morto := false
var _quadro := 0
var _acumulado := 0.0
var _clipe_andar: StringName = &"zumbi_andar"
var _variacao_ritmo := 1.0
## Pé de pato: anda gingando e batendo a nadadeira.
var _pato := false
var _ginga := 0.0


func reiniciar(dono: Inimigo) -> void:
	inimigo = dono
	_tranco = 0.0
	_golpe = 0.0
	_morte = 0.0
	_morto = false
	_quadro = randi() % 3
	_variacao_ritmo = randf_range(0.85, 1.15)
	_clipe_andar = AparenciaDeZumbis.clipe_andar(inimigo.dados)
	var modelo := inimigo.rig
	_pato = modelo != null and "pe_de_pato" in modelo.aparencia.get("acessorios", [])
	if _pato:
		_clipe_andar = &"andar"
	if modelo:
		modelo.position = Vector3.ZERO
		modelo.rotation = Vector3(0, inimigo.rumo, 0)
		modelo.scale = Vector3.ONE * inimigo.dados.escala * (1.25 if inimigo.elite else 1.0)
		modelo.definir_brilho(0.0)
		modelo.definir_influencia_pose(0.0)
		if modelo.tocador:
			modelo.tocador.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			modelo.tocar(_clipe_andar, 0.0, _variacao_ritmo, true)
			modelo.tocador.seek(randf() * modelo.duracao(_clipe_andar), true)


func ao_receber_dano() -> void:
	_tranco = 1.0
	if inimigo and inimigo.rig and _golpe <= 0.0 and not _morto:
		inimigo.rig.tocar(&"dano_cabeca" if randf() < 0.5 else &"dano_peito", 0.05, 1.3, true)


func ao_atacar() -> void:
	_golpe = 1.0
	if inimigo == null or inimigo.rig == null:
		return
	var clipe := &"zumbi_arranhar"
	var velocidade := 1.6
	match inimigo.dados.comportamento:
		DadosDoInimigo.Comportamento.TANQUE:
			clipe = &"golpe_amplo"
			velocidade = 1.4
		DadosDoInimigo.Comportamento.ATIRADOR:
			clipe = &"arremesso"
			velocidade = 1.5
		DadosDoInimigo.Comportamento.CORREDOR:
			clipe = &"investida"
			velocidade = 1.4
		DadosDoInimigo.Comportamento.MUTANTE:
			clipe = &"gancho"
			velocidade = 1.2
	inimigo.rig.tocar(clipe, 0.05, velocidade, true)


func ao_morrer() -> void:
	_morto = true
	_morte = 0.0
	if inimigo and inimigo.rig:
		inimigo.rig.definir_influencia_pose(0.0)
		inimigo.rig.tocar(&"morte" if randf() < 0.6 else &"dano_forte", 0.05, randf_range(1.6, 2.0), true)


func _process(delta: float) -> void:
	if inimigo == null or not inimigo.ativo or inimigo.rig == null:
		return
	_quadro += 1
	_acumulado += delta
	var camera := get_viewport().get_camera_3d()
	if camera and not _morto:
		var distancia := camera.global_position.distance_squared_to(inimigo.global_position)
		# Sombra só de perto (22 m; volta aos 19 m): de longe ela não se lê e custa um desenho por zumbi.
		if distancia > 484.0:
			inimigo.rig.definir_sombras(false)
		elif distancia < 361.0:
			inimigo.rig.definir_sombras(true)
		if distancia > 900.0 and _quadro % 4 != 0:
			return
		if distancia > 400.0 and _quadro % 3 != 0:
			return
		if distancia > 144.0 and _quadro % 2 != 0:
			return
	var passo := _acumulado
	_acumulado = 0.0
	var modelo := inimigo.rig
	if _morto:
		# Depois do clipe de morte, afunda no chão.
		_morte += passo
		if _morte > 1.0:
			modelo.position.y = -(_morte - 1.0) * 1.2
		if modelo.tocador:
			modelo.tocador.advance(passo)
		return
	modelo.rotation.y = lerp_angle(modelo.rotation.y, inimigo.rumo, 1.0 - exp(-12.0 * passo))
	var d := inimigo.dados
	var velocidade := FuncoesAuxiliares.achatar(inimigo.velocity).length()
	if _pato:
		_ginga += passo * (2.0 + velocidade * 3.0)
		modelo.rotation.z = sin(_ginga) * 0.17
		modelo.position.y = absf(cos(_ginga)) * 0.07
	_golpe = maxf(_golpe - passo * 1.4, 0.0)
	_tranco = maxf(_tranco - passo * 3.5, 0.0)
	# Locomoção (só quando não está golpeando ou reagindo).
	if _golpe <= 0.0 and _tranco <= 0.0:
		if velocidade > 0.35:
			var referencia := maxf(d.velocidade, 0.5)
			var ritmo := clampf(velocidade / referencia, 0.5, 1.6) * _variacao_ritmo
			if _clipe_andar == &"correr":
				ritmo *= 0.85
			modelo.tocar(_clipe_andar, 0.2, ritmo)
		else:
			modelo.tocar(&"zumbi_parado", 0.25, _variacao_ritmo)
	# Preparação de golpe: pose procedural por cima do clipe.
	var preparo := inimigo.ia.preparo
	if preparo > 0.0:
		var pose := {}
		match d.comportamento:
			DadosDoInimigo.Comportamento.TANQUE:
				pose = {"braco_e": Vector3(-170.0, 0, 10), "braco_d": Vector3(-170.0, 0, -10), "tronco": Vector3(-15.0, 0, 0)}
			DadosDoInimigo.Comportamento.EXPLOSIVO:
				var tremor := sin(Time.get_ticks_msec() * 0.06) * 6.0
				pose = {"tronco": Vector3(10 + tremor, tremor, 0), "braco_e": Vector3(-20, 0, 35), "braco_d": Vector3(-20, 0, -35)}
				modelo.scale = Vector3.ONE * d.escala * (1.25 if inimigo.elite else 1.0) * (1.0 + preparo * 0.25)
			DadosDoInimigo.Comportamento.ATIRADOR:
				pose = {"tronco": Vector3(-25.0, 0, 0), "cabeca": Vector3(-20, 0, 0), "braco_e": Vector3(-20, 0, 40), "braco_d": Vector3(-20, 0, -40)}
			DadosDoInimigo.Comportamento.CORREDOR:
				pose = {"tronco": Vector3(45.0, 0, 0), "quadril_pos": Vector3(0, -0.15, 0), "perna_e": Vector3(-50, 0, 0),
					"canela_e": Vector3(70, 0, 0), "perna_d": Vector3(-10, 0, 0), "canela_d": Vector3(40, 0, 0),
					"braco_e": Vector3(-60, 0, 20), "braco_d": Vector3(-60, 0, -20)}
			_:
				pose = {"braco_e": Vector3(-160.0, 0, 20), "braco_d": Vector3(-160.0, 0, -20), "tronco": Vector3(-10.0, 0, 0)}
		modelo.aplicar(pose, 14.0)
		modelo.definir_influencia_pose(preparo)
	elif inimigo.ia.situacao != "":
		modelo.aplicar(SituacoesDeZumbi.pose(inimigo.ia.situacao, Time.get_ticks_msec() * 0.001 + _variacao_ritmo * 40.0), 10.0)
		modelo.definir_influencia_pose(1.0)
	elif modelo.influencia_pose() > 0.0:
		modelo.definir_influencia_pose(maxf(modelo.influencia_pose() - passo * 6.0, 0.0))
	if modelo.tocador:
		modelo.tocador.advance(passo)
