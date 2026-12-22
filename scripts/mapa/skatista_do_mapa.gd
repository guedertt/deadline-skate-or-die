class_name SkatistaDoMapa
extends Node3D
## O skatista andando livre no mapa da cidade: rema, curva, freia, dá ollie e desliza sozinho em qualquer
## trilho em que cair. Não cai do skate e nunca cai no mar: rolando, a borda segura; no ar, só
## atravessa um vão se a conta do voo termina do outro lado (senão desliza rente à borda).
## O chão vem do RelevoDoMapa; o corpo é o mesmo BonecoNoSkate do jogo.

signal pulou
signal pousou(forca: float)
signal entrou_no_trilho(nome: String)

const VELOCIDADE := 8.6
const VELOCIDADE_FORTE := 12.0
const ACELERACAO := 11.0
const ATRITO := 3.2
const FREIO := 22.0
const CURVA := 5.2
const GRAVIDADE := 18.0
const IMPULSO := 6.2
const VELOCIDADE_NO_TRILHO := 9.5
## Tempo em que ainda dá para pular depois de sair do chão, e em que o pulo pedido cedo fica guardado.
const TOLERANCIA := 0.12
const TEMPO_DE_VOO := 2.2
const PASSO := 1.0 / 60.0

enum Estado { ROLANDO, NO_AR, NO_TRILHO }

var relevo: RelevoDoMapa
var estado := Estado.ROLANDO
var velocidade := Vector2.ZERO
var vy := 0.0
## Direção pedida no plano do mundo (o mapa traduz W A S D pela câmera). Os testes escrevem aqui.
var pedido := Vector2.ZERO
var forte := false
var freando := false
var visual: BonecoNoSkate
## Quantas vezes a rede de segurança agiu (os testes exigem zero).
var resgates := 0
var parado := false

var _atravessando := false
var _pulo_guardado := 0.0
var _fora_do_chao := 0.0
var _seguro := Vector3.ZERO
var _subida := 0.0
var _trilho: RelevoDoMapa.TrilhoDoMapa
var _s := 0.0
var _sentido := 1.0
var _sem_trilho := 0.0
var _ciclo := 0.0
var _rumo := 0.0
var _giro := 0.0
var _tempo_no_ar := 0.0


func montar(personagem: DadosDoPersonagem) -> void:
	visual = BonecoNoSkate.new()
	add_child(visual)
	visual.montar(personagem.aparencia_completa(), personagem.ajuste_postura, ConstrutorDeSkate.pecas_equipadas())
	RostoExpressivo.prender(visual.rig)


func colocar(posicao: Vector3, rumo := 0.0) -> void:
	var y := relevo.chao(Vector2(posicao.x, posicao.z), posicao.y + 0.5)
	position = Vector3(posicao.x, y if y != RelevoDoMapa.NADA else posicao.y, posicao.z)
	_seguro = position
	velocidade = Vector2.ZERO
	vy = 0.0
	estado = Estado.ROLANDO
	_rumo = rumo
	rotation.y = rumo


func rumo() -> float:
	return _rumo


func pular() -> void:
	_pulo_guardado = TOLERANCIA


func plano() -> Vector2:
	return Vector2(position.x, position.z)


func _physics_process(delta: float) -> void:
	if relevo == null or parado:
		return
	mover(delta)


func _process(delta: float) -> void:
	if visual:
		_animar(delta)


## Um passo do movimento.
func mover(delta: float) -> void:
	_pulo_guardado -= delta
	_sem_trilho -= delta
	match estado:
		Estado.NO_TRILHO:
			_deslizar(delta)
		Estado.ROLANDO:
			_acelerar(delta, 1.0)
			_rolar(delta)
		Estado.NO_AR:
			if not _atravessando:
				_acelerar(delta, 0.25)
			_voar(delta)
	if velocidade.length() > 0.4:
		_rumo = lerp_angle(_rumo, atan2(velocidade.x, velocidade.y), 1.0 - exp(-14.0 * delta))
	rotation.y = _rumo


func _acelerar(delta: float, controle: float) -> void:
	var v := velocidade.length()
	if freando:
		velocidade = velocidade.move_toward(Vector2.ZERO, FREIO * controle * delta)
		return
	if pedido.length() < 0.15:
		velocidade = velocidade.move_toward(Vector2.ZERO, ATRITO * controle * delta)
		return
	var alvo := pedido.limit_length(1.0)
	var maxima := (VELOCIDADE_FORTE if forte else VELOCIDADE) * alvo.length()
	if v < 1.2:
		velocidade = velocidade.move_toward(alvo.normalized() * maxima, ACELERACAO * 1.6 * controle * delta)
		return
	var desvio := velocidade.angle_to(alvo)
	if absf(desvio) > 2.4:
		# Para trás: freia e vira, sem derrubar.
		velocidade = velocidade.move_toward(Vector2.ZERO, FREIO * controle * delta)
		return
	var virada := clampf(desvio, -CURVA * delta, CURVA * delta) * (1.0 if controle == 1.0 else 0.5)
	velocidade = velocidade.normalized().rotated(virada) * move_toward(v, maxima, (ACELERACAO if v < maxima else ATRITO * 2.0) * controle * delta)


func _rolar(delta: float) -> void:
	if _pulo_guardado > 0.0:
		_saltar(IMPULSO + maxf(_subida, 0.0) * 0.5)
		return
	if velocidade.length() < 0.01:
		return
	var antes := position.y
	var passo := velocidade * delta
	var destino := plano() + passo
	# Fim do chão em velocidade: sai voando se o voo termina do outro lado.
	var beirada := destino + velocidade.normalized() * RelevoDoMapa.RAIO
	if velocidade.length() > 3.0 and relevo.chao(beirada, position.y) == RelevoDoMapa.NADA and _voo_chega(velocidade, maxf(_subida, 0.0), true):
		_decolar(maxf(_subida, 0.0))
		_atravessando = true
		return
	if not _andar(passo, position.y):
		velocidade = velocidade.move_toward(Vector2.ZERO, FREIO * delta)
	var chao := relevo.chao(plano(), antes)
	if chao == RelevoDoMapa.NADA:
		_resgatar()
		return
	if chao < antes - 0.3:
		_decolar(maxf(_subida, 0.0))
		return
	position.y = chao
	_subida = lerpf(_subida, (chao - antes) / delta, 0.5)
	_fora_do_chao = 0.0
	_seguro = position


## Anda até onde der: em frente ou, se algo barra, escorregando de lado. Falso = travado.
func _andar(passo: Vector2, y: float) -> bool:
	var origem := plano()
	var limite := mini(relevo.aperto(origem, y), RelevoDoMapa.PONTOS_DO_ANEL)
	for giro: float in [0.0, 0.35, -0.35, 0.7, -0.7, 1.05, -1.05, 1.4, -1.4]:
		var tentativa := passo.rotated(giro) * cos(giro)
		if relevo.aperto(origem + tentativa, y) <= limite:
			position.x += tentativa.x
			position.z += tentativa.y
			if giro != 0.0:
				velocidade = velocidade.rotated(giro) * lerpf(1.0, cos(giro), 0.35)
			return true
	return false


func _saltar(impulso: float) -> void:
	_pulo_guardado = 0.0
	_decolar(impulso)
	pulou.emit()


func _decolar(impulso: float) -> void:
	estado = Estado.NO_AR
	vy = impulso
	_atravessando = false
	_subida = 0.0
	_tempo_no_ar = 0.0


func _voar(delta: float) -> void:
	_tempo_no_ar += delta
	vy -= GRAVIDADE * delta
	var antes := position.y
	if _atravessando:
		position.x += velocidade.x * delta
		position.z += velocidade.y * delta
	elif velocidade.length() > 0.01:
		var destino := plano() + velocidade * delta
		var barrado := relevo.aperto(destino, position.y) > mini(relevo.aperto(plano(), position.y), RelevoDoMapa.PONTOS_DO_ANEL)
		if barrado and _voo_chega(velocidade, vy + GRAVIDADE * delta):
			_atravessando = true
			position.x = destino.x
			position.z = destino.y
		elif not _andar(velocidade * delta, position.y):
			velocidade *= exp(-6.0 * delta)
	position.y += vy * delta
	if _pegar_trilho():
		return
	var chao := relevo.chao(plano(), maxf(antes, position.y))
	if chao == RelevoDoMapa.NADA:
		if position.y < _seguro.y - 12.0:
			_resgatar()
		return
	if position.y <= chao and vy <= 0.0:
		var forca := -vy
		position.y = chao
		vy = 0.0
		estado = Estado.ROLANDO
		_atravessando = false
		_seguro = position
		pousou.emit(forca)


## Faz a conta do voo a partir de agora: chega em chão (ou trilho) antes de cair? Saindo do chão, só vale
## o chão do outro lado do vazio.
func _voo_chega(v: Vector2, vertical: float, do_chao := false) -> bool:
	var no_vazio := not do_chao
	var p := plano()
	var y := position.y
	var piso := _seguro.y - 9.0
	for i in int(TEMPO_DE_VOO / PASSO):
		vertical -= GRAVIDADE * PASSO
		p += v * PASSO
		var antes := y
		y += vertical * PASSO
		var s := relevo.sondar(p, maxf(antes, y))
		if s[1]:
			return false
		if s[0] == RelevoDoMapa.NADA:
			no_vazio = true
		if not no_vazio:
			y = position.y
			vertical += GRAVIDADE * PASSO
			continue
		if vertical <= 0.0:
			if s[0] != RelevoDoMapa.NADA and y <= s[0]:
				return relevo.aperto(p, s[0]) < RelevoDoMapa.PONTOS_DO_ANEL / 2
			var perto := relevo.trilho_perto(Vector3(p.x, y, p.y), 0.55)
			if not perto.is_empty() and v.length() >= 2.0 and _alinhado(perto, v):
				return true
		if y < piso:
			return false
	return false


func _alinhado(perto: Array, v: Vector2) -> bool:
	var d: Vector3 = (perto[0] as RelevoDoMapa.TrilhoDoMapa).em(perto[1])[1]
	return absf(Vector2(d.x, d.z).normalized().dot(v.normalized())) > 0.45


# --- Trilho ----------------------------------------------------------------------------------------
func _pegar_trilho() -> bool:
	if vy > 0.5 or _sem_trilho > 0.0 or velocidade.length() < 2.0:
		return false
	var perto := relevo.trilho_perto(position)
	if perto.is_empty() or not _alinhado(perto, velocidade):
		return false
	_trilho = perto[0]
	_s = perto[1]
	var d: Vector3 = _trilho.em(_s)[1]
	_sentido = 1.0 if Vector2(d.x, d.z).dot(velocidade) >= 0.0 else -1.0
	estado = Estado.NO_TRILHO
	_atravessando = false
	vy = 0.0
	entrou_no_trilho.emit(_trilho.nome)
	return true


func _deslizar(delta: float) -> void:
	var rapidez := maxf(velocidade.length(), VELOCIDADE_NO_TRILHO)
	_s += rapidez * _sentido * delta
	var lugar := _trilho.em(_s)
	position = lugar[0]
	var d: Vector3 = lugar[1] * _sentido
	velocidade = Vector2(d.x, d.z).normalized() * rapidez
	var fim := _s >= _trilho.comprimento() or _s <= 0.0
	if not fim and _pulo_guardado <= 0.0:
		return
	var impulso := 2.6 if fim else IMPULSO
	if fim and not _voo_chega(velocidade, impulso):
		# A ponta dá no nada: volta de ré em vez de cair.
		_sentido = -_sentido
		_s = clampf(_s, 0.0, _trilho.comprimento())
		return
	if not fim and relevo.chao(plano(), position.y) == RelevoDoMapa.NADA and not _voo_chega(velocidade, impulso):
		_pulo_guardado = 0.0  # em cima do mar só pula do trilho se tiver onde cair
		return
	if fim:
		_sem_trilho = 0.1
	_saltar(impulso)
	_atravessando = relevo.sondar(plano(), position.y)[0] == RelevoDoMapa.NADA


## Rede de segurança: volta ao último chão firme. Não deve acontecer nunca.
func _resgatar() -> void:
	resgates += 1
	colocar(_seguro, _rumo)


# --- Corpo -----------------------------------------------------------------------------------------
func _animar(delta: float) -> void:
	var pose := visual.pose_base()
	visual.rot_raiz = PI * 0.5
	visual.suavidade = BonecoNoSkate.SUAVIDADE
	visual.fita.ligada = false
	var pivo := Vector3(0, BonecoNoSkate.ALTURA_PIVO, 0)
	var giro_do_shape := Vector3.ZERO
	var inclina := Vector3.ZERO
	var rapidez := velocidade.length()
	match estado:
		Estado.ROLANDO:
			if freando and rapidez > 0.5:
				visual.pes_no_shape(pose, 0.74)
			elif pedido.length() > 0.15 and rapidez > 0.2:
				_ciclo = fmod(_ciclo + delta * lerpf(1.15, 1.6, clampf(rapidez / 10.0, 0.0, 1.0)), 1.0)
				visual.posar_remada(pose, _ciclo)
			else:
				_ciclo = 0.0
				visual.pes_no_shape(pose, 0.86)
			if pedido != Vector2.ZERO and rapidez > 1.0:
				inclina.z = clampf(velocidade.angle_to(pedido), -1.0, 1.0) * 0.28
			inclina.x = -atan2(_subida, maxf(rapidez, 2.0)) if rapidez > 0.5 else 0.0
		Estado.NO_AR:
			pivo.y += BonecoNoSkate.SUBIDA_NO_AR
			visual.fita.ligada = true
			visual.pose_de_voo(pose)
			giro_do_shape.x = -0.35 * clampf(vy / IMPULSO, -0.4, 1.0)
		Estado.NO_TRILHO:
			var alvos := visual.posar_continua(pose, BancoDeDados.manobra(&"fifty_fifty"))
			pivo = alvos["pos"]
			giro_do_shape = alvos["rot"]
			visual.fita.ligada = true
			inclina.z = sin(Time.get_ticks_msec() * 0.009) * 0.06
	var k := 1.0 - exp(-14.0 * delta)
	visual.pivo_skate.position = visual.pivo_skate.position.lerp(pivo, k)
	visual.pivo_skate.rotation = visual.pivo_skate.rotation.lerp(giro_do_shape, k)
	visual.inclinacao.rotation = visual.inclinacao.rotation.lerp(inclina, 1.0 - exp(-8.0 * delta))
	visual.rig.aplicar(pose, visual.suavidade, delta)
	visual.rig.raiz.rotation.y = lerp_angle(visual.rig.raiz.rotation.y, visual.rot_raiz, 1.0 - exp(-12.0 * delta))
