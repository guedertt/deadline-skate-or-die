class_name AnimadorDeZumbi
extends Node
## Animação dos zumbis sobre o ModeloHumanoide: os clipes próprios de cada tipo (PassosBizarros), os da biblioteca
## (golpes, reação a dano) e, por cima, as poses de preparação de golpe.
##
## O corpo anda liso, mas a pose só troca umas 11 vezes por segundo, como boneco filmado quadro a quadro. O preparo do golpe
## e o golpe continuam suaves, porque é por eles que se desvia. Entre um passo e outro nada é calculado, o que também
## deixa a horda mais leve. Por cima do clipe: tique sorteado, cabeça que acompanha o skatista, tronco do tanque que gira
## depois das pernas e o segundo corpo do mutante puxando para o outro lado.

const POSES_POR_SEGUNDO := 11.0
## Parado, só a cabeça acompanha quem passa até esta distância.
const OLHA_ATE := 30.0
## O mutante anda de lado: o corpo fica virado tanto assim em relação ao caminho.
const DE_LADO := 1.05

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
var _tempo := 0.0
var _escala := 1.0
## Tique: [osso, eixo e ângulo], enquanto durar.
var _tique := 0.0
var _ate_o_tique := 2.0
var _giro_do_tique := Vector3.ZERO
var _osso_do_tique := 0
## Rumo do tronco do tanque (as pernas viram antes).
var _rumo_do_tronco := 0.0
var _virado := 0.0
var _olhar := 0.0
var _sem_girar := 0.0
## Índices dos ossos mexidos por cima do clipe e a base do pai de cada um em repouso.
var _ossos: Dictionary = {}


func reiniciar(dono: Inimigo) -> void:
	inimigo = dono
	_tranco = 0.0
	_golpe = 0.0
	_morte = 0.0
	_morto = false
	_quadro = randi() % 3
	_acumulado = randf() / POSES_POR_SEGUNDO
	_tique = 0.0
	_ate_o_tique = randf_range(1.0, 6.0)
	_olhar = 0.0
	_variacao_ritmo = randf_range(0.85, 1.15)
	_clipe_andar = AparenciaDeZumbis.clipe_andar(inimigo.dados)
	_rumo_do_tronco = inimigo.rumo
	_escala = inimigo.dados.escala * (1.25 if inimigo.elite else 1.0)
	var modelo := inimigo.rig
	_pato = modelo != null and "pe_de_pato" in modelo.aparencia.get("acessorios", [])
	if _pato:
		_clipe_andar = &"andar"
	if modelo:
		modelo.position = Vector3.ZERO
		modelo.rotation = Vector3(0, inimigo.rumo, 0)
		modelo.scale = Vector3.ONE * _escala
		modelo.definir_brilho(0.0)
		modelo.definir_influencia_pose(0.0)
		_ossos.clear()
		for nome: String in ["spine_01", "neck_01", "Head", "clavicle_r", "foot_l", "foot_r"]:
			var i := modelo.esqueleto.find_bone(nome)
			_ossos[nome] = [i, modelo.esqueleto.get_bone_global_rest(modelo.esqueleto.get_bone_parent(i)).basis.get_rotation_quaternion()]
		if modelo.tocador:
			modelo.tocador.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			modelo.tocar(_clipe_andar, 0.0, _variacao_ritmo, true)
			modelo.tocador.seek(randf() * modelo.duracao(_clipe_andar), true)


func ao_receber_dano() -> void:
	_tranco = 1.0
	if inimigo and inimigo.rig and _golpe <= 0.0 and not _morto and inimigo.dados.comportamento != DadosDoInimigo.Comportamento.CORREDOR:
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
			# O bote é a própria corrida de quatro, disparada.
			clipe = &"bz_quatro"
			velocidade = 2.2
		DadosDoInimigo.Comportamento.MUTANTE:
			clipe = &"gancho"
			velocidade = 1.2
	inimigo.rig.tocar(clipe, 0.05, velocidade, true)


func ao_morrer() -> void:
	_morto = true
	_morte = 0.0
	if inimigo and inimigo.rig:
		var modelo := inimigo.rig
		modelo.definir_influencia_pose(0.0)
		modelo.definir_brilho(0.0)
		var clipe := StringName("bz_morte_" + String(inimigo.dados.id))
		if not modelo.tem_animacao(clipe):
			clipe = &"dano_forte"
		modelo.tocar(clipe, 0.05, randf_range(0.95, 1.2), true)


func _process(delta: float) -> void:
	if inimigo == null or not inimigo.ativo or inimigo.rig == null:
		return
	_quadro += 1
	_acumulado += delta
	var modelo := inimigo.rig
	if _morto:
		_morrendo(modelo, delta)
		return
	var d := inimigo.dados
	var preparo := inimigo.ia.preparo
	var mutante := d.comportamento == DadosDoInimigo.Comportamento.MUTANTE
	var camera := get_viewport().get_camera_3d()
	if camera:
		var distancia := camera.global_position.distance_squared_to(inimigo.global_position)
		# Sombra só de perto (22 m; volta aos 19 m): de longe ela não se lê e custa um desenho por zumbi.
		if distancia > 484.0:
			modelo.definir_sombras(false)
		elif distancia < 361.0:
			modelo.definir_sombras(true)
		if distancia > 144.0 and _quadro % (4 if distancia > 900.0 else (3 if distancia > 400.0 else 2)) != 0:
			_sem_girar += delta
			return
	# O giro do corpo é liso; de frente para o golpe, de lado no caminho.
	_sem_girar += delta
	if mutante:
		_virado = move_toward(_virado, 0.0 if preparo > 0.0 or _golpe > 0.0 else DE_LADO, delta * 5.0)
	var falta_girar := angle_difference(modelo.rotation.y, inimigo.rumo + (_virado if mutante else 0.0))
	if absf(falta_girar) > 0.01:
		modelo.rotation.y += falta_girar * (1.0 - exp(-12.0 * _sem_girar))
	_sem_girar = 0.0
	var suave := preparo > 0.0 or _golpe > 0.0 or modelo.influencia_pose() > 0.0 and inimigo.ia.situacao == ""
	if not suave and _acumulado < 1.0 / POSES_POR_SEGUNDO:
		return
	var passo := _acumulado
	_acumulado = 0.0
	_tempo += passo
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
			modelo.tocar(_clipe_andar, 0.12, ritmo)
		elif d.comportamento == DadosDoInimigo.Comportamento.CORREDOR:
			modelo.tocar(&"bz_quatro_parado", 0.2, _variacao_ritmo)
		else:
			modelo.tocar(&"zumbi_parado", 0.25, _variacao_ritmo)
	# Preparação de golpe: pose procedural por cima do clipe.
	if preparo > 0.0:
		modelo.aplicar(_pose_do_preparo(d, preparo, modelo), 14.0)
		modelo.definir_influencia_pose(preparo)
	elif inimigo.ia.situacao != "":
		modelo.aplicar(SituacoesDeZumbi.pose(inimigo.ia.situacao, Time.get_ticks_msec() * 0.001 + _variacao_ritmo * 40.0), 10.0)
		modelo.definir_influencia_pose(1.0)
	elif modelo.influencia_pose() > 0.0:
		modelo.definir_influencia_pose(maxf(modelo.influencia_pose() - passo * 6.0, 0.0))
		modelo.scale = Vector3.ONE * _escala
	if modelo.tocador:
		# A biblioteca antiga não mexe neste osso: volta ao repouso para a torção não se acumular.
		var base: int = _ossos["spine_01"][0]
		modelo.esqueleto.set_bone_pose_rotation(base, modelo.esqueleto.get_bone_rest(base).basis.get_rotation_quaternion())
		modelo.tocador.advance(passo)
		_por_cima(modelo, d, passo, velocidade)


func _pose_do_preparo(d: DadosDoInimigo, preparo: float, modelo: ModeloHumanoide) -> Dictionary:
	match d.comportamento:
		DadosDoInimigo.Comportamento.TANQUE:
			return {"braco_e": Vector3(-170.0, 0, 10), "braco_d": Vector3(-170.0, 0, -10), "tronco": Vector3(-15.0, 0, 0)}
		DadosDoInimigo.Comportamento.EXPLOSIVO:
			# Estica para cima e para os lados, como balão no limite.
			var tremor := sin(Time.get_ticks_msec() * 0.06) * 4.0 * (0.4 if Configuracoes.reduzir_efeitos else 1.0)
			modelo.scale = Vector3(1.0 + preparo * 0.26, 1.0 + preparo * 0.34, 1.0 + preparo * 0.26) * _escala
			return {"quadril_pos": Vector3(0, 0.1, 0), "tronco": Vector3(-14.0 + tremor, tremor, 0), "cabeca": Vector3(-30, 0, 0), "braco_e": Vector3(-20, 0, 95), "braco_d": Vector3(-20, 0, -95), "perna_e": Vector3(0, 0, 14), "perna_d": Vector3(0, 0, -14)}
		DadosDoInimigo.Comportamento.ATIRADOR:
			modelo.definir_brilho(preparo * 0.5)
			return {"tronco": Vector3(-25.0, 0, 0), "cabeca": Vector3(-34, 0, 0), "braco_e": Vector3(-20, 0, 40), "braco_d": Vector3(-20, 0, -40)}
		DadosDoInimigo.Comportamento.CORREDOR:
			# Encolhe nas quatro patas antes do bote.
			var p := PassosBizarros.pose("bz_quatro_parado", 0.0)
			p["quadril_pos"] = Vector3(0, -0.56, -0.12)
			p["perna_e"] = Vector3(-34, 0, 26)
			p["perna_d"] = Vector3(-34, 0, -26)
			p["canela_e"] = Vector3(122, 0, 0)
			p["canela_d"] = Vector3(122, 0, 0)
			p["cabeca"] = Vector3(-70, 180, 24)
			return p
	return {"braco_e": Vector3(-160.0, 0, 20), "braco_d": Vector3(-160.0, 0, -20), "tronco": Vector3(-10.0, 0, 0)}


# --- Por cima do clipe ------------------------------------------------------------------------
## Gira um osso no espaço do personagem (graus), por cima da pose que o clipe deixou.
func _girar(modelo: ModeloHumanoide, nome: String, graus: Vector3) -> void:
	var osso: Array = _ossos[nome]
	var pai: Quaternion = osso[1]
	var giro := Quaternion.from_euler(graus * (PI / 180.0))
	modelo.esqueleto.set_bone_pose_rotation(osso[0], pai.inverse() * giro * pai * modelo.esqueleto.get_bone_pose_rotation(osso[0]))


func _por_cima(modelo: ModeloHumanoide, d: DadosDoInimigo, passo: float, velocidade: float) -> void:
	match d.comportamento:
		DadosDoInimigo.Comportamento.TANQUE:
			# As pernas viram; o tronco vem depois, rangendo.
			_rumo_do_tronco = lerp_angle(_rumo_do_tronco, modelo.rotation.y, 1.0 - exp(-2.4 * passo))
			var falta := clampf(rad_to_deg(angle_difference(modelo.rotation.y, _rumo_do_tronco)), -70.0, 70.0)
			if absf(falta) > 1.0:
				_girar(modelo, "spine_01", Vector3(0, falta, 0))
		DadosDoInimigo.Comportamento.MUTANTE:
			_girar(modelo, "clavicle_r", Vector3(sin(_tempo * 2.3) * 9.0, sin(_tempo * 1.1) * 16.0, sin(_tempo * 1.7) * 12.0))
		DadosDoInimigo.Comportamento.ATIRADOR:
			_girar(modelo, "neck_01", Vector3(sin(_tempo * 2.1) * 7.0, 0, sin(_tempo * 1.4) * 13.0))
		DadosDoInimigo.Comportamento.EXPLOSIVO:
			_girar(modelo, "foot_l", Vector3(48, 0, 0))
			_girar(modelo, "foot_r", Vector3(48, 0, 0))
	# Espanto: percebeu, travou e entortou a cabeça.
	if inimigo.ia.espanto > 0.0:
		_girar(modelo, "Head", Vector3(0, 0, 38.0 if _variacao_ritmo > 1.0 else -38.0))
		return
	# Parado, só a cabeça acompanha quem passa.
	var alvo := 0.0
	if velocidade < 0.35 and inimigo.gerenciador and inimigo.gerenciador.jogador and inimigo.ia.preparo <= 0.0:
		var ate := FuncoesAuxiliares.achatar(inimigo.gerenciador.jogador.global_position - inimigo.global_position)
		if ate.length_squared() < OLHA_ATE * OLHA_ATE and ate.length_squared() > 0.25:
			alvo = clampf(rad_to_deg(angle_difference(modelo.rotation.y, FuncoesAuxiliares.rumo_da_direcao(ate))), -115.0, 115.0)
	_olhar = move_toward(_olhar, alvo, passo * 160.0)
	if absf(_olhar) > 1.0:
		_girar(modelo, "Head", Vector3(0, _olhar, 0))
	# Tique: um estalo de cabeça ou de ombro, fora de hora.
	_ate_o_tique -= passo
	if _ate_o_tique <= 0.0:
		_ate_o_tique = randf_range(2.0, 7.0)
		_tique = randf_range(0.1, 0.35)
		_osso_do_tique = randi() % 3
		_giro_do_tique = Vector3(randf_range(-20, 20), randf_range(-45, 45), randf_range(-35, 35))
	if _tique > 0.0:
		_tique -= passo
		_girar(modelo, ["Head", "Head", "clavicle_r"][_osso_do_tique], _giro_do_tique if _osso_do_tique < 2 else _giro_do_tique * 0.5)


## Cada tipo cai do seu jeito (PassosBizarros) e depois afunda no chão.
func _morrendo(modelo: ModeloHumanoide, delta: float) -> void:
	_acumulado = 0.0
	_morte += delta
	match inimigo.dados.comportamento:
		DadosDoInimigo.Comportamento.EXPLOSIVO:
			# Estoura: sobra a pele vazia girando.
			var t := minf(_morte / 0.35, 1.0)
			modelo.scale = Vector3(1.0 - 0.75 * t, 1.0 - 0.6 * t, 1.0 - 0.75 * t) * _escala
			modelo.rotation.y += delta * 22.0 * (1.0 - t * 0.7)
			modelo.position.y = sin(minf(_morte / 0.6, 1.0) * PI) * 0.7
		DadosDoInimigo.Comportamento.ATIRADOR:
			var t := smoothstep(0.1, 0.9, _morte)
			modelo.scale = Vector3(1.0 + 0.15 * t, 1.0 - 0.45 * t, 1.0 + 0.15 * t) * _escala
	if _morte > 1.0:
		modelo.position.y = -(_morte - 1.0) * 1.2
	if modelo.tocador:
		modelo.tocador.advance(delta)
