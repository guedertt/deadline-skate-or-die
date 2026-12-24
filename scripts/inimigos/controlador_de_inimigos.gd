class_name Inimigo
extends CharacterBody3D
## Um zumbi. Reaproveitado pelo pool do GerenciadorDeInimigos (ativar/desativar em vez de
## criar/destruir). A decisão (perseguir, preparar golpe, atacar...) fica em
## InteligenciaArtificial; a execução dos golpes em SistemaDeAtaque; a animação em AnimadorDeZumbi.

signal morreu(inimigo: Inimigo)

const GRAVIDADE := 22.0

var dados: DadosDoInimigo
var elite := false
var ativo := false
var vida := 1.0
var vida_maxima := 1.0
var dano := 1.0
var velocidade := 1.0
var gerenciador: GerenciadorDeInimigos
var rig: ModeloHumanoide
var ia: InteligenciaArtificial
var animador: AnimadorDeZumbi
var rumo := 0.0
## Empurrão (knockback) aplicado por golpes; decai rapidamente.
var repulsao := Vector3.ZERO
var atordoado := 0.0
## Apito do Salva-Vidas: corre mais por alguns segundos.
var _pressa := 1.0
var _pressa_tempo := 0.0
var _queimadura_dps := 0.0
var _queimadura_tempo := 0.0
var _tique_queimadura := 0.0
var _flash := 0.0
var _forma: CollisionShape3D
var _particulas_fogo: CPUParticles3D
var _rotulo_elite: Label3D
var morrendo := false
var _tempo_morte := 0.0
## LOD de física: zumbis distantes movem-se em passos maiores, menos vezes por segundo.
var _quadro_fisica := 0
var _onde_parou := Vector3.INF
var _delta_acumulado := 0.0


func _init() -> void:
	collision_layer = Constantes.CAMADA_INIMIGOS
	collision_mask = Constantes.CAMADA_MUNDO
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.4
	safe_margin = 0.04
	_forma = CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.4
	capsula.height = 1.7
	_forma.shape = capsula
	_forma.position = Vector3(0, 0.85, 0)
	add_child(_forma)
	ia = InteligenciaArtificial.new()
	ia.name = "IA"
	add_child(ia)
	animador = AnimadorDeZumbi.new()
	animador.name = "Animador"
	add_child(animador)


## Prepara o zumbi para entrar em cena (chamado pelo pool).
func ativar(novos_dados: DadosDoInimigo, posicao: Vector3, eh_elite: bool, mult_vida: float, mult_dano: float) -> void:
	var trocou_modelo := dados != novos_dados or elite != eh_elite or rig == null
	dados = novos_dados
	elite = eh_elite
	if trocou_modelo:
		if rig:
			rig.queue_free()
		rig = ModeloHumanoide.criar(AparenciaDeZumbis.sortear(dados, elite), true, true)
		add_child(rig)
		var capsula := _forma.shape as CapsuleShape3D
		var escala := dados.escala * (1.25 if elite else 1.0)
		capsula.radius = dados.raio_colisao * (1.15 if elite else 1.0)
		capsula.height = max(1.7 * escala, capsula.radius * 2.0 + 0.1)
		_forma.position = Vector3(0, capsula.height * 0.5, 0)
		_configurar_elite()
	var fator_elite := 3.5 if elite else 1.0
	vida_maxima = dados.vida_com(mult_vida) * fator_elite
	vida = vida_maxima
	dano = dados.dano * mult_dano * (1.5 if elite else 1.0)
	velocidade = dados.velocidade * randf_range(0.88, 1.12) * (1.1 if elite else 1.0)
	repulsao = Vector3.ZERO
	atordoado = 0.0
	_pressa_tempo = 0.0
	_queimadura_tempo = 0.0
	_flash = 0.0
	morrendo = false
	velocity = Vector3.ZERO
	global_position = posicao
	rumo = randf() * TAU
	ativo = true
	visible = true
	_forma.disabled = false
	process_mode = Node.PROCESS_MODE_INHERIT
	rig.definir_flash(0.0)
	rig.definir_tinta(Color(0, 0, 0, 0))
	if _particulas_fogo:
		_particulas_fogo.emitting = false
	ia.reiniciar(self)
	animador.reiniciar(self)


func apressar(fator: float, segundos: float) -> void:
	_pressa = fator
	_pressa_tempo = segundos


func _configurar_elite() -> void:
	if _rotulo_elite:
		_rotulo_elite.queue_free()
		_rotulo_elite = null
	if elite:
		_rotulo_elite = Label3D.new()
		_rotulo_elite.text = "ELITE"
		_rotulo_elite.font_size = 28
		_rotulo_elite.outline_size = 8
		_rotulo_elite.modulate = Color(1.0, 0.25, 0.2)
		_rotulo_elite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_rotulo_elite.no_depth_test = false
		_rotulo_elite.fixed_size = false
		_rotulo_elite.pixel_size = 0.01
		_rotulo_elite.position = Vector3(0, 2.6 * dados.escala, 0)
		add_child(_rotulo_elite)


## Desliga o zumbi e devolve ao pool.
func desativar() -> void:
	ativo = false
	visible = false
	_forma.disabled = true
	process_mode = Node.PROCESS_MODE_DISABLED
	velocity = Vector3.ZERO
	if _particulas_fogo:
		_particulas_fogo.emitting = false


func _physics_process(delta: float) -> void:
	if not ativo:
		return
	if morrendo:
		_tempo_morte -= delta
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		velocity.y -= GRAVIDADE * delta
		move_and_slide()
		if _tempo_morte <= 0.0:
			if gerenciador:
				gerenciador.devolver(self)
			else:
				desativar()
		return
	_atualizar_status(delta)
	if not ativo or morrendo:
		return
	atordoado = maxf(atordoado - delta, 0.0)
	_pressa_tempo = maxf(_pressa_tempo - delta, 0.0)
	# LOD: longe do jogador, o move_and_slide (a parte cara) roda a cada 2 ou 3 quadros com o
	# tempo acumulado; a velocidade é escalada para percorrer a mesma distância.
	_delta_acumulado += delta
	_quadro_fisica += 1
	var intervalo := _intervalo_de_fisica()
	if _quadro_fisica % intervalo != 0:
		return
	var passo := _delta_acumulado
	_delta_acumulado = 0.0
	var desejada := Vector3.ZERO if atordoado > 0.0 else ia.velocidade_desejada * (_pressa if _pressa_tempo > 0.0 else 1.0)
	repulsao = repulsao.move_toward(Vector3.ZERO, 14.0 * passo)
	var horizontal := desejada + repulsao
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if is_on_floor():
		velocity.y = maxf(velocity.y, -1.0) if velocity.y <= 0.0 else velocity.y
	# Parado no chão, sem ninguém empurrando: não há o que mover (o chão da fase não sai do lugar).
	if horizontal.length_squared() < 0.0025 and is_on_floor() and velocity.y <= 0.0 and global_position.is_equal_approx(_onde_parou):
		return
	velocity.y -= GRAVIDADE * passo
	var escala_passo := passo / maxf(delta, 0.0001)
	if escala_passo > 1.01:
		velocity *= escala_passo
		move_and_slide()
		velocity /= escala_passo
	else:
		move_and_slide()
	_onde_parou = global_position
	if global_position.y < -20.0 and gerenciador:
		gerenciador.devolver(self)


func _intervalo_de_fisica() -> int:
	if gerenciador == null or gerenciador.jogador == null or repulsao.length_squared() > 1.0:
		return 1
	var distancia := FuncoesAuxiliares.distancia_horizontal_quadrada(global_position, gerenciador.jogador.global_position)
	if distancia > 30.0 * 30.0:
		return 3
	if distancia > 16.0 * 16.0:
		return 2
	return 1


func _atualizar_status(delta: float) -> void:
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * 6.0)
		rig.definir_flash(_flash)
	if _queimadura_tempo > 0.0:
		_queimadura_tempo -= delta
		_tique_queimadura -= delta
		if _tique_queimadura <= 0.0:
			_tique_queimadura = 0.5
			SistemaDeDano.aplicar(self, _queimadura_dps * 0.5, {"tipo": "fogo", "repulsao": 0.0, "cor": Color(1.0, 0.5, 0.1)})
		if _queimadura_tempo <= 0.0 and _particulas_fogo:
			_particulas_fogo.emitting = false


# --- Dano ------------------------------------------------------------------------------------
func raio_de_acerto() -> float:
	return (_forma.shape as CapsuleShape3D).radius


func receber_dano(quantidade: float, info: Dictionary) -> float:
	if not ativo or morrendo or quantidade <= 0.0:
		return 0.0
	var tipo: String = info.get("tipo", "")
	var classe: int = info.get("classe", 0)
	var efetivo := quantidade
	# Elites são "blindados": manobras fracas causam menos dano.
	if elite and tipo == "manobra" and classe > 0 and classe < 3:
		efetivo *= BancoDeDados.balanceamento().reducao_blindagem
	vida -= efetivo
	_flash = 1.0
	# Apanhou vagando: acorda e chama quem estiver por perto.
	if ia and ia.esta_vagando():
		ia.alertar()
		if gerenciador:
			gerenciador.alertar_proximos(global_position, InteligenciaArtificial.RAIO_ALERTA_GRUPO)
	var forca: float = info.get("repulsao", 0.0)
	if forca > 0.0:
		var origem: Vector3 = info.get("origem", global_position)
		var direcao := FuncoesAuxiliares.achatar(global_position - origem)
		if direcao.length() < 0.01:
			direcao = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
		var resistencia := 0.35 if dados.comportamento == DadosDoInimigo.Comportamento.TANQUE else 1.0
		if elite:
			resistencia *= 0.6
		aplicar_repulsao(direcao.normalized() * forca * resistencia)
		if forca * resistencia > 4.0:
			atordoado = max(atordoado, 0.25)
	# Golpes a pé: atordoam e arremessam para cima (gancho).
	atordoado = maxf(atordoado, float(info.get("atordoamento", 0.0)))
	var lancamento: float = info.get("lancamento", 0.0)
	if lancamento > 0.0 and dados.comportamento != DadosDoInimigo.Comportamento.TANQUE:
		velocity.y = lancamento * (0.6 if elite else 1.0)
	if tipo in ["manobra", "atropelo", "especial", "golpe"]:
		EfeitosVisuais.sangue(global_position + Vector3(0, 1.0 * dados.escala, 0), 0.5 + min(efetivo / 40.0, 1.5), _cor_sangue())
	animador.ao_receber_dano()
	if vida <= 0.0:
		_morrer(info)
	return efetivo


## Gosma cartunesca da mesma cor das manchas do modelo (verde, roxa ou laranja).
func _cor_sangue() -> Color:
	if rig and rig.aparencia.has("gosma"):
		return rig.aparencia["gosma"]
	return Color(0.45, 0.95, 0.2)


func aplicar_repulsao(impulso: Vector3) -> void:
	repulsao += impulso
	if repulsao.length() > 16.0:
		repulsao = repulsao.normalized() * 16.0
	if impulso.length() > 7.0 and is_on_floor():
		velocity.y = 3.0


func aplicar_queimadura(dps: float, duracao: float) -> void:
	_queimadura_dps = max(_queimadura_dps if _queimadura_tempo > 0.0 else 0.0, dps)
	_queimadura_tempo = max(_queimadura_tempo, duracao)
	if _particulas_fogo == null:
		_particulas_fogo = CPUParticles3D.new()
		_particulas_fogo.amount = 8
		_particulas_fogo.lifetime = 0.5
		_particulas_fogo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		_particulas_fogo.emission_sphere_radius = 0.35
		_particulas_fogo.direction = Vector3.UP
		_particulas_fogo.gravity = Vector3(0, 4, 0)
		_particulas_fogo.initial_velocity_min = 0.3
		_particulas_fogo.initial_velocity_max = 1.0
		_particulas_fogo.color = Color(1.0, 0.45, 0.08)
		_particulas_fogo.mesh = Materiais.malha_particula(0.25, true)
		_particulas_fogo.position = Vector3(0, 1.0, 0)
		_particulas_fogo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_particulas_fogo)
	_particulas_fogo.emitting = true


func _morrer(info: Dictionary) -> void:
	morrendo = true
	_tempo_morte = 1.6
	_forma.disabled = true
	if _particulas_fogo:
		_particulas_fogo.emitting = false
	animador.ao_morrer()
	# Difícil para cima: o corpo (já fora do jogo) voa mais longe.
	var classe: int = info.get("classe", 0)
	if classe >= 3 and String(info.get("tipo", "")) in ["manobra", "especial"]:
		var para_fora := FuncoesAuxiliares.achatar(global_position - (info.get("origem", global_position) as Vector3)).normalized()
		velocity = para_fora * (5.0 + classe * 1.5) + Vector3(0, 3.0 + classe * 0.8, 0)
	# Quanto mais forte a corrida, mais longe voa quem morre.
	var forca: float = info.get("forca", 0.0)
	if forca > 0.0:
		if velocity.length() < 4.0:
			var de: Vector3 = info.get("origem", global_position)
			velocity = FuncoesAuxiliares.achatar(global_position - de).normalized() * 5.0 + Vector3(0, 2.5, 0)
		velocity *= 1.0 + 0.9 * forca
	EfeitosVisuais.sangue(global_position + Vector3(0, 0.8, 0), 1.6, _cor_sangue())
	GosmaNoChao.pingar(global_position, _cor_sangue(), randf_range(0.5, 0.8) * dados.escala * (1.3 if elite else 1.0))
	Audio.tocar_em("cuspe", global_position, -12.0, 0.25)
	if gerenciador and gerenciador.vozes:
		gerenciador.vozes.falar(self, -10.0)
	if dados.comportamento == DadosDoInimigo.Comportamento.EXPLOSIVO:
		# Explode ao morrer: machuca o jogador E os outros zumbis por perto (reação em cadeia).
		_explodir_ao_morrer.call_deferred()
	if _queimadura_tempo > 0.0 and gerenciador and is_instance_valid(gerenciador.jogador):
		gerenciador.jogador.marcos.ao_morrer_queimando(global_position, _queimadura_dps)
	morreu.emit(self)
	Eventos.inimigo_morto.emit(global_position, dados, elite)


func _explodir_ao_morrer() -> void:
	if ativo:
		SistemaDeAtaque.explodir(self, true)


func esta_vivo() -> bool:
	return ativo and not morrendo
