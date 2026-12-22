class_name PatrulhaPolicial
extends Node3D
## Viatura que vigia a avenida do perímetro (a área isolada em volta do bairro).
##
## - Ronda: a viatura dá voltas pela avenida com o giroflex ligado, lembrando que ali é
##   proibido.
## - Aviso: quando o jogador cruza a linha vermelha, o HUD mostra "VOLTA PRA ÁREA!" com uma
##   contagem de 5 segundos (sinal Eventos.area_proibida).
## - Perseguição: se a contagem zerar com o jogador ainda fora, a viatura sai da ronda, acelera
##   para cima dele e atropela (dano pesado, arremesso de volta para o bairro, tremor e som).
##   Enquanto ele continuar fora, ela faz a volta e tenta de novo. Ao voltar para a área, a
##   viatura retoma a ronda.

const TEMPO_DE_AVISO := 5.0
const TOLERANCIA := 0.6
const VELOCIDADE_RONDA := 11.0
const VELOCIDADE_PERSEGUICAO := 26.0
const ACELERACAO := 18.0
const GIRO_MAXIMO := 2.6  # rad/s
const DISTANCIA_DE_BATIDA := 2.6
const DANO_DA_BATIDA := 0.35  # fração da vida máxima
const ESPERA_ENTRE_BATIDAS := 2.2
const ESCALA_VIATURA := 1.45

enum Estado { RONDA, PERSEGUINDO, PASSANDO }

var jogador: Jogador
var limites := Rect2()
var margem := 18.0
var estado := Estado.RONDA
var restante := TEMPO_DE_AVISO
var fora := false
var batidas := 0

var _viatura: Node3D
var _luz_vermelha: MeshInstance3D
var _luz_azul: MeshInstance3D
var _farol: OmniLight3D
var _rumo := 0.0
var _velocidade := VELOCIDADE_RONDA
var _distancia_na_ronda := 0.0
var _espera := 0.0
var _tempo := 0.0
var _sirene := 0.0


func configurar(novo_jogador: Jogador, novos_limites: Rect2, nova_margem: float) -> void:
	jogador = novo_jogador
	limites = novos_limites
	margem = nova_margem
	_montar_viatura()
	_posicionar_na_ronda(0.0)


# --- Visual ---------------------------------------------------------------------------------------
func _montar_viatura() -> void:
	_viatura = Node3D.new()
	_viatura.name = "Viatura"
	add_child(_viatura)
	for parte in PecasKenney.partes(PecasKenney.PASTA_CARROS + "police.glb"):
		var instancia := MeshInstance3D.new()
		instancia.mesh = parte[0]
		instancia.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * ESCALA_VIATURA), Vector3.ZERO) * (parte[1] as Transform3D)
		_viatura.add_child(instancia)
	# Giroflex: duas lâmpadas que piscam alternadas, mais uma luz que troca de cor.
	_luz_vermelha = _lampada(Color(1.0, 0.1, 0.1), Vector3(-0.35, 2.02, -0.1))
	_luz_azul = _lampada(Color(0.15, 0.35, 1.0), Vector3(0.35, 2.02, -0.1))
	_farol = OmniLight3D.new()
	_farol.position = Vector3(0, 2.6, 0)
	_farol.omni_range = 11.0
	_farol.light_energy = 2.2
	_farol.shadow_enabled = false
	_viatura.add_child(_farol)


func _lampada(cor: Color, posicao: Vector3) -> MeshInstance3D:
	var malha := MalhaLowPoly.new()
	malha.caixa(Vector3.ZERO, Vector3(0.55, 0.22, 0.32), Color.WHITE)
	var lampada := MeshInstance3D.new()
	lampada.mesh = malha.construir(Materiais.brilhante(cor, 4.0))
	lampada.position = posicao
	lampada.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_viatura.add_child(lampada)
	return lampada


func _piscar() -> void:
	var fase := fmod(_tempo * (6.0 if estado != Estado.RONDA else 3.0), 2.0)
	var vermelho := fase < 1.0
	_luz_vermelha.visible = vermelho
	_luz_azul.visible = not vermelho
	_farol.light_color = Color(1.0, 0.15, 0.1) if vermelho else Color(0.2, 0.35, 1.0)


# --- Lógica ---------------------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_tempo += delta
	if _viatura == null:
		return
	_piscar()
	_atualizar_aviso(delta)
	match estado:
		Estado.RONDA:
			_rondar(delta)
		Estado.PERSEGUINDO:
			_perseguir(delta)
		Estado.PASSANDO:
			_passar(delta)


## O jogador está fora da área do bairro?
func jogador_fora() -> bool:
	if jogador == null or not is_instance_valid(jogador) or jogador.vida <= 0.0:
		return false
	var p := jogador.global_position
	return not limites.grow(TOLERANCIA).has_point(Vector2(p.x, p.z))


func _atualizar_aviso(delta: float) -> void:
	var agora_fora := jogador_fora()
	if agora_fora and not fora:
		restante = TEMPO_DE_AVISO
		Audio.tocar("sirene", -6.0, 0.0)
		_sirene = 2.8
	elif not agora_fora and fora:
		Eventos.area_proibida.emit(false, 0.0)
		if estado != Estado.RONDA:
			estado = Estado.PASSANDO
			_espera = 1.5
	fora = agora_fora
	if not fora:
		return
	restante = maxf(restante - delta, 0.0)
	Eventos.area_proibida.emit(true, restante)
	_sirene -= delta
	if _sirene <= 0.0 and estado != Estado.RONDA:
		Audio.tocar("sirene", -4.0, 0.0)
		_sirene = 2.8
	if restante <= 0.0 and estado == Estado.RONDA:
		_iniciar_perseguicao()


func _iniciar_perseguicao() -> void:
	estado = Estado.PERSEGUINDO
	_espera = 0.0
	# Se a viatura estiver longe, ela "chega" pela avenida: reaparece a uns 45 m do jogador.
	var alvo := jogador.global_position
	if FuncoesAuxiliares.distancia_horizontal(_viatura.global_position, alvo) > 60.0:
		var melhor := INF
		for i in 24:
			var candidato := _ponto_da_ronda(_distancia_na_ronda + i * _perimetro_da_ronda() / 24.0)
			var d := absf(FuncoesAuxiliares.distancia_horizontal(candidato, alvo) - 45.0)
			if d < melhor:
				melhor = d
				_viatura.global_position = candidato
		_rumo = atan2(alvo.x - _viatura.global_position.x, alvo.z - _viatura.global_position.z)
	_velocidade = maxf(_velocidade, VELOCIDADE_RONDA)
	Audio.tocar("sirene", -2.0, 0.0)
	_sirene = 2.8


func _rondar(delta: float) -> void:
	_velocidade = move_toward(_velocidade, VELOCIDADE_RONDA, ACELERACAO * delta)
	_distancia_na_ronda += _velocidade * delta
	var antes := _viatura.global_position
	_posicionar_na_ronda(_distancia_na_ronda)
	var direcao := _viatura.global_position - antes
	if direcao.length_squared() > 1e-6:
		_rumo = lerp_angle(_rumo, atan2(direcao.x, direcao.z), 1.0 - exp(-8.0 * delta))
	_viatura.rotation.y = _rumo


func _perseguir(delta: float) -> void:
	if not fora:
		estado = Estado.PASSANDO
		return
	var alvo := jogador.global_position
	var para_alvo := alvo - _viatura.global_position
	var desejado := atan2(para_alvo.x, para_alvo.z)
	var diferenca := wrapf(desejado - _rumo, -PI, PI)
	_rumo += clampf(diferenca, -GIRO_MAXIMO * delta, GIRO_MAXIMO * delta)
	_velocidade = move_toward(_velocidade, VELOCIDADE_PERSEGUICAO, ACELERACAO * delta)
	_mover(delta)
	if FuncoesAuxiliares.distancia_horizontal(_viatura.global_position, alvo) < DISTANCIA_DE_BATIDA \
			and absf(alvo.y - _viatura.global_position.y) < 2.5:
		_atropelar()


## Depois de uma batida (ou do jogador voltar), a viatura passa direto e faz a volta.
func _passar(delta: float) -> void:
	_espera -= delta
	_mover(delta)
	if _espera > 0.0:
		return
	if fora and restante <= 0.0:
		estado = Estado.PERSEGUINDO
	else:
		# Volta para a ronda a partir do ponto mais próximo da avenida.
		_distancia_na_ronda = _distancia_mais_proxima_na_ronda(_viatura.global_position)
		estado = Estado.RONDA


func _mover(delta: float) -> void:
	var frente := Vector3(sin(_rumo), 0.0, cos(_rumo))
	var p := _viatura.global_position + frente * _velocidade * delta
	p = _manter_na_avenida(p)
	p.y = 0.0
	_viatura.global_position = p
	_viatura.rotation.y = _rumo


func _atropelar() -> void:
	batidas += 1
	var maxima := jogador.atributos.vida_maxima
	var origem := _viatura.global_position - Vector3(sin(_rumo), 0.0, cos(_rumo)) * 2.0
	jogador.receber_dano(maxima * DANO_DA_BATIDA, origem, true)
	# Arremesso de volta para dentro do bairro (para o centro) e para o alto.
	var para_dentro := FuncoesAuxiliares.achatar(Vector3(limites.get_center().x, 0, limites.get_center().y) - jogador.global_position).normalized()
	jogador.velocity = para_dentro * 17.0 + Vector3(0, 9.0, 0)
	Eventos.tremer_camera.emit(0.9)
	Audio.tocar("batida_viatura", 0.0, 0.05)
	EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 2.4, 0), "ATROPELADO!", Color(1.0, 0.3, 0.25), 64)
	EfeitosVisuais.faiscas(_viatura.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.85, 0.4), 16)
	EfeitosVisuais.poeira(jogador.global_position, 14)
	estado = Estado.PASSANDO
	_espera = ESPERA_ENTRE_BATIDAS
	restante = 0.0


# --- Geometria da avenida ------------------------------------------------------------------------------
## A ronda é um retângulo no meio da avenida (a meio caminho entre a linha vermelha e os prédios).
func _retangulo_da_ronda() -> Rect2:
	return limites.grow(margem * 0.5)


func _perimetro_da_ronda() -> float:
	var r := _retangulo_da_ronda()
	return 2.0 * (r.size.x + r.size.y)


func _ponto_da_ronda(distancia: float) -> Vector3:
	var r := _retangulo_da_ronda()
	var d := fposmod(distancia, _perimetro_da_ronda())
	if d < r.size.x:
		return Vector3(r.position.x + d, 0, r.position.y)
	d -= r.size.x
	if d < r.size.y:
		return Vector3(r.end.x, 0, r.position.y + d)
	d -= r.size.y
	if d < r.size.x:
		return Vector3(r.end.x - d, 0, r.end.y)
	d -= r.size.x
	return Vector3(r.position.x, 0, r.end.y - d)


func _posicionar_na_ronda(distancia: float) -> void:
	_viatura.global_position = _ponto_da_ronda(distancia)


func _distancia_mais_proxima_na_ronda(p: Vector3) -> float:
	var melhor := 0.0
	var menor := INF
	var total := _perimetro_da_ronda()
	for i in 64:
		var d := total * i / 64.0
		var dist := _ponto_da_ronda(d).distance_squared_to(p)
		if dist < menor:
			menor = dist
			melhor = d
	return melhor


## Mantém a viatura na faixa da avenida: fora do bairro e antes dos prédios do fundo.
func _manter_na_avenida(p: Vector3) -> Vector3:
	var externo := limites.grow(margem - 1.5)
	p.x = clampf(p.x, externo.position.x, externo.end.x)
	p.z = clampf(p.z, externo.position.y, externo.end.y)
	var interno := limites.grow(0.8)
	if interno.has_point(Vector2(p.x, p.z)):
		# Empurra para a borda mais próxima do bairro.
		var distancias := [p.x - interno.position.x, interno.end.x - p.x, p.z - interno.position.y, interno.end.y - p.z]
		var menor := 0
		for i in 4:
			if distancias[i] < distancias[menor]:
				menor = i
		match menor:
			0: p.x = interno.position.x
			1: p.x = interno.end.x
			2: p.z = interno.position.y
			3: p.z = interno.end.y
	return p
