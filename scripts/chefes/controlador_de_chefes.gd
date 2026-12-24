class_name Chefe
extends CharacterBody3D
## Chefe ou minichefe. Máquina de estados: SURGINDO → PERSEGUINDO ⇄ ATACANDO → MORRENDO.
## Luta em formas (DadosDoChefe.formas): ao chegar no limite de vida de uma, a vida para ali, ele fica invencível e troca de
## corpo (TROCANDO, com a cena de TrocaDeForma). Nenhum golpe pula forma. Os ataques ficam em AtaquesDeChefes e AtaquesDeFormas.

signal derrotado(chefe: Chefe)
signal vida_alterada(atual: float, maxima: float)
signal forma_alterada(numero: int)

enum Estado { SURGINDO, PERSEGUINDO, ATACANDO, MORRENDO, TROCANDO }

const GRAVIDADE := 24.0
const DANO_DA_FORMA := [1.0, 1.15, 1.22]

var dados: DadosDoChefe
## ModeloHumanoide (chefes humanoides) ou RigProcedural (Mãe do Metrô).
var rig
var estado := Estado.SURGINDO
var vida := 1000.0
var vida_maxima := 1000.0
var mult_dano := 1.0
var velocidade := 3.0
## Forma de agora (0, 1, 2).
var forma := 0
## Da segunda forma em diante os golpes comuns vêm maiores.
var fase2: bool:
	get:
		return forma > 0
	set(valor):
		forma = maxi(forma, 1) if valor else 0
var perigo: PerigoDaArena = null
## Classe e nome da última manobra que o skatista acertou (o Pro Morto copia).
var manobra_vista: DadosDaManobra = null
var rumo := 0.0
var invulneravel := true
var jogador: Jogador
var ataque_atual: AtaquesDeChefes.Ataque = null
## Pose sobrescrita pelo ataque atual (dicionário de pose do rig).
var pose_ataque: Dictionary = {}
## Rente ao chão (barrigada, nado): quem está no ar passa por cima sem encostar.
var deitado := false
var velocidade_ataque := Vector3.ZERO
## Dobra enquanto o Glubão está murcho (ver AtaquesDeChefes.Furo).
var mult_dano_recebido := 1.0
## Só no chefe final: nenhuma combinação o derruba em menos de 25 s.
var _casca: TetoDeDanoDoChefe = null

var _tempo_estado := 0.0
var _recarga_ataque := 2.0
var _recarga_contato := 0.0
var _ultimo_ataque := ""
## Ataque que sai antes de qualquer sorteio (o furo do Glubão ao entrar na segunda forma).
var _ataque_marcado := ""
var _flash := 0.0
var _ciclo := 0.0
var _cambaleio := 0.0
var _forma: CollisionShape3D
var _queimadura := 0.0
var _queimadura_dps := 0.0
var _tique := 0.0
var _caminho := PackedVector3Array()
var _tempo_caminho := 0.0
var _id_do_lugar := ""
var _troca: TrocaDeForma = null


func configurar(novos_dados: DadosDoChefe, alvo: Jogador, multiplicador_vida: float, multiplicador_dano: float) -> void:
	dados = novos_dados
	jogador = alvo
	vida_maxima = dados.vida * multiplicador_vida
	vida = vida_maxima
	_casca = null if dados.eh_mini else TetoDeDanoDoChefe.new(vida_maxima)
	mult_dano = multiplicador_dano
	velocidade = dados.velocidade * float(dados.forma(forma)["velocidade"])


func _ready() -> void:
	add_to_group(Constantes.GRUPO_CHEFES)
	collision_layer = Constantes.CAMADA_CHEFES
	collision_mask = Constantes.CAMADA_MUNDO | Constantes.CAMADA_ARENA
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.5
	_forma = CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = dados.raio_colisao
	capsula.height = max(dados.escala * 1.9, dados.raio_colisao * 2.0 + 0.2)
	_forma.shape = capsula
	_forma.position = Vector3(0, capsula.height * 0.5, 0)
	add_child(_forma)
	var fase_atual := Corrida.dados_da_fase()
	_id_do_lugar = String(fase_atual.id) if fase_atual else ""
	if _id_do_lugar != "" and _id_do_lugar == dados.segunda_forma_em:
		forma = 1
		velocidade = dados.velocidade * float(dados.forma(1)["velocidade"])
	rig = ConstrutorDeChefes.construir(dados, _id_do_lugar, forma)
	add_child(rig.raiz)
	Eventos.manobra_executada.connect(func(m: DadosDaManobra, _d: float, _p: int, _c: bool) -> void: manobra_vista = m)
	if jogador:
		rumo = FuncoesAuxiliares.rumo_da_direcao(jogador.global_position - global_position)
	rig.raiz.rotation.y = rumo
	_surgir()


func _surgir() -> void:
	estado = Estado.SURGINDO
	_tempo_estado = 0.0
	invulneravel = true
	rig.raiz.position.y = -dados.escala * 2.2
	EfeitosVisuais.poeira(global_position, 20)
	EfeitosVisuais.onda_de_impacto(global_position, 6.0 if not dados.eh_mini else 4.0, Color(0.8, 0.2, 0.1), 0.6, 2.0)
	Audio.tocar("chefe_rugido", 0.0 if not dados.eh_mini else -4.0, 0.05, 1.0 if not dados.eh_mini else 1.2)
	Eventos.tremer_camera.emit(0.5 if not dados.eh_mini else 0.3)


func esta_vivo() -> bool:
	return estado != Estado.MORRENDO


func raio_de_acerto() -> float:
	return dados.raio_colisao


func dano_de_ataque(fator: float = 1.0) -> float:
	return dados.dano_ataques * mult_dano * fator * float(DANO_DA_FORMA[mini(forma, 2)])


# --- Ciclo principal -----------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_tempo_estado += delta
	if _casca:
		_casca.passar(delta)
	_atualizar_status(delta)
	match estado:
		Estado.SURGINDO:
			var t := clampf(_tempo_estado / 1.6, 0.0, 1.0)
			rig.raiz.position.y = lerpf(-dados.escala * 2.2, 0.0, 1.0 - pow(1.0 - t, 3.0))
			if randf() < 0.3:
				EfeitosVisuais.poeira(global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * dados.raio_colisao, 2)
			if t >= 1.0:
				estado = Estado.PERSEGUINDO
				invulneravel = false
				_recarga_ataque = 1.2
		Estado.PERSEGUINDO:
			_perseguir(delta)
		Estado.ATACANDO:
			if ataque_atual == null or ataque_atual.atualizar(delta):
				_terminar_ataque()
		Estado.TROCANDO:
			_trocando()
		Estado.MORRENDO:
			_morrendo(delta)
			return
	_mover(delta)
	_dano_de_contato(delta)
	_animar(delta)


func _perseguir(delta: float) -> void:
	if jogador == null or not jogador.pode_agir():
		velocidade_ataque = Vector3.ZERO
		return
	var distancia := FuncoesAuxiliares.distancia_horizontal(jogador.global_position, global_position)
	var direcao := _direcao_ate(jogador.global_position, distancia, delta)
	if distancia > dados.raio_colisao + 1.2:
		velocidade_ataque = direcao * velocidade
	else:
		velocidade_ataque = Vector3.ZERO
	girar_para(jogador.global_position, delta, 4.0)
	_recarga_ataque -= delta
	if _recarga_ataque <= 0.0:
		_iniciar_ataque(distancia)


func _direcao_ate(alvo: Vector3, distancia: float, delta: float) -> Vector3:
	if distancia > 9.0:
		_tempo_caminho -= delta
		if _tempo_caminho <= 0.0:
			_tempo_caminho = 0.8
			var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
			_caminho = gerenciador.calcular_caminho(global_position, alvo) if gerenciador else PackedVector3Array()
		for ponto in _caminho:
			if FuncoesAuxiliares.distancia_horizontal(ponto, global_position) > 1.2:
				return FuncoesAuxiliares.achatar(ponto - global_position).normalized()
	return FuncoesAuxiliares.achatar(alvo - global_position).normalized()


func girar_para(alvo: Vector3, delta: float, taxa: float) -> void:
	var direcao := FuncoesAuxiliares.achatar(alvo - global_position)
	if direcao.length() < 0.1:
		return
	rumo = FuncoesAuxiliares.aproximar_angulo(rumo, FuncoesAuxiliares.rumo_da_direcao(direcao), taxa * delta)


func frente() -> Vector3:
	return FuncoesAuxiliares.direcao_do_rumo(rumo)


func _mover(delta: float) -> void:
	velocity.x = velocidade_ataque.x
	velocity.z = velocidade_ataque.z
	if is_on_floor() and velocity.y < 0.0:
		velocity.y = -1.0
	velocity.y -= GRAVIDADE * delta
	move_and_slide()
	if global_position.y < -20.0:
		global_position = jogador.global_position + Vector3(0, 6, 0) if jogador else Vector3(0, 5, 0)
		velocity = Vector3.ZERO


func _dano_de_contato(delta: float) -> void:
	_recarga_contato = max(_recarga_contato - delta, 0.0)
	if jogador == null or invulneravel or _recarga_contato > 0.0 or (deitado and jogador.esta_no_ar()):
		return
	var distancia := FuncoesAuxiliares.distancia_horizontal(jogador.global_position, global_position)
	if distancia < dados.raio_colisao + 0.5 and absf(jogador.global_position.y - global_position.y) < dados.escala * 1.6:
		_recarga_contato = 1.0
		jogador.receber_dano(dados.dano_contato * mult_dano, global_position)


# --- Ataques -------------------------------------------------------------------------------
func _iniciar_ataque(distancia: float) -> void:
	var lista: Array = Array(dados.forma(forma)["ataques"])
	# Todo chefe usa também o ataque do lugar onde luta (pizzas na pizzaria, trem no metrô...).
	var do_lugar := AtaquesDeChefes.ataque_do_lugar(String(Corrida.dados_da_fase().id) if Corrida.dados_da_fase() else "")
	if do_lugar != "":
		lista.append(do_lugar)
	if dados.ataque_extra != "" and Corrida.dificuldade().golpe_extra:
		lista.append(dados.ataque_extra)
	if lista.is_empty():
		_recarga_ataque = 2.0
		return
	var pesos := {}
	for id in lista:
		var peso := AtaquesDeChefes.peso_por_distancia(id, distancia)
		if id == _ultimo_ataque and lista.size() > 1:
			peso *= 0.25
		pesos[id] = pesos.get(id, 0.0) + peso
	var escolhido: String = FuncoesAuxiliares.escolher_ponderado(pesos)
	if _ataque_marcado != "":
		escolhido = _ataque_marcado
		_ataque_marcado = ""
	_ultimo_ataque = escolhido
	ataque_atual = AtaquesDeChefes.criar(escolhido, self)
	estado = Estado.ATACANDO
	_tempo_estado = 0.0
	velocidade_ataque = Vector3.ZERO
	ataque_atual.iniciar()


func _terminar_ataque() -> void:
	deitado = false
	if ataque_atual:
		ataque_atual.encerrar()
	ataque_atual = null
	pose_ataque = {}
	velocidade_ataque = Vector3.ZERO
	invulneravel = false
	rig.raiz.visible = true
	estado = Estado.PERSEGUINDO
	_tempo_estado = 0.0
	_recarga_ataque = float(dados.forma(forma)["intervalo"]) * randf_range(0.85, 1.15) * Corrida.dificuldade().mult_intervalo


# --- Dano ----------------------------------------------------------------------------------
func receber_dano(quantidade: float, info: Dictionary) -> float:
	if estado == Estado.MORRENDO or invulneravel or quantidade <= 0.0:
		return 0.0
	if _casca:
		quantidade = _casca.limitar(quantidade)
	quantidade *= mult_dano_recebido  # depois da casca: o Glubão murcho leva mesmo o dobro
	# O que passar do limite da forma se perde: ninguém pula forma.
	var limite := vida_da_proxima_forma()
	quantidade = minf(quantidade, vida - limite) if limite > 0.0 else quantidade
	vida -= quantidade
	_flash = 1.0
	if quantidade > vida_maxima * 0.025:
		_cambaleio = 1.0
	var tipo: String = info.get("tipo", "")
	if tipo == "manobra" or tipo == "especial":
		EfeitosVisuais.sangue(global_position + Vector3(0, dados.escala * 1.2, 0), 1.0)
	vida_alterada.emit(vida, vida_maxima)
	if limite > 0.0 and vida <= limite + 0.01:
		_sair_da_forma()
	elif vida <= 0.0:
		_morrer()
	return quantidade


func aplicar_queimadura(dps: float, duracao: float) -> void:
	_queimadura_dps = max(_queimadura_dps, dps)
	_queimadura = max(_queimadura, duracao)


func aplicar_repulsao(_impulso: Vector3) -> void:
	pass  # Chefes não são empurrados.


func _atualizar_status(delta: float) -> void:
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * 5.0)
		rig.definir_flash(_flash)
	if _queimadura > 0.0 and estado != Estado.MORRENDO:
		_queimadura -= delta
		_tique -= delta
		if _tique <= 0.0:
			_tique = 0.5
			SistemaDeDano.aplicar(self, _queimadura_dps * 0.5, {"tipo": "fogo", "cor": Color(1.0, 0.5, 0.1)})


## De volta no Sufoco: parte da vida e a segunda forma desde o começo.
func voltar_no_sufoco(parte_da_vida: float) -> void:
	vida_maxima *= parte_da_vida
	vida = vida_maxima
	vestir_forma(1)
	vida_alterada.emit(vida, vida_maxima)


# --- Formas --------------------------------------------------------------------------------------
## Vida em que a próxima forma começa (0 = esta é a última).
func vida_da_proxima_forma() -> float:
	return vida_maxima * float(dados.formas[forma + 1]["limite"]) if forma + 1 < dados.formas.size() else 0.0


## Chegou no limite: para tudo o que estava no ar e troca de corpo assim que o jogo deixar (carta aberta espera).
func _sair_da_forma() -> void:
	estado = Estado.TROCANDO
	_tempo_estado = 0.0
	invulneravel = true
	deitado = false
	mult_dano_recebido = 1.0
	if ataque_atual:
		ataque_atual.encerrar()
		ataque_atual = null
	invulneravel = true  # alguns golpes devolvem a vulnerabilidade ao encerrar
	pose_ataque = {}
	velocidade_ataque = Vector3.ZERO
	rig.raiz.visible = true
	rig.raiz.position.y = 0.0
	_queimadura = 0.0
	limpar_a_arena()


## Some o que ele tinha posto no jogo: golpes agendados, projéteis, poças e avisos no chão.
func limpar_a_arena() -> void:
	for filho in get_children():
		if filho is Timer:
			filho.queue_free()
	if perigo:
		perigo.sumir()
		perigo = null
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
	if gerenciador:
		gerenciador.limpar_projeteis()
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_PERIGOS):
		if no is ZonaDePerigo and (no as ZonaDePerigo).duracao > 0.0:
			(no as ZonaDePerigo).sumir()
	for aviso in get_tree().get_nodes_in_group(EfeitosVisuais.GRUPO_TELEGRAFOS):
		aviso.queue_free()


func _trocando() -> void:
	velocidade_ataque = Vector3.ZERO
	if _troca != null:
		return
	var em_cena := TrocaDeForma.ativa and jogador != null and jogador.pode_agir() and is_inside_tree()
	if not em_cena:
		vestir_forma(forma + 1)
		terminar_troca()
		return
	_troca = TrocaDeForma.new()
	_troca.name = "TrocaDeForma"
	get_parent().add_child(_troca)
	_troca.iniciar(self)


## Põe o corpo, a velocidade e a cara da forma `numero`. O corpo antigo sai na hora, a não ser que a cena o segure.
func vestir_forma(numero: int, segurar_o_antigo := false) -> Object:
	var antigo = rig
	forma = clampi(numero, 0, dados.formas.size() - 1)
	velocidade = dados.velocidade * float(dados.forma(forma)["velocidade"])
	rig = ConstrutorDeChefes.construir(dados, _id_do_lugar, forma)
	add_child(rig.raiz)
	rig.raiz.rotation.y = rumo
	if not segurar_o_antigo and antigo:
		antigo.raiz.queue_free()
	forma_alterada.emit(forma)
	return antigo


## Fim da troca: o corpo novo já luta, e o perigo da arena começa se a forma tiver um.
func terminar_troca() -> void:
	_troca = null
	if estado != Estado.TROCANDO:
		return
	estado = Estado.PERSEGUINDO
	_tempo_estado = 0.0
	invulneravel = false
	_recarga_ataque = 0.8
	if dados.modelo == "glubao" and forma == 1:
		_ataque_marcado = "furo"
		_recarga_ataque = 0.4
	if jogador:
		jogador.proteger(TrocaDeForma.PROTECAO_NA_VOLTA)
	var tipo := String(dados.forma(forma)["perigo"])
	if tipo != "":
		perigo = PerigoDaArena.criar(self, tipo)


func _morrer() -> void:
	estado = Estado.MORRENDO
	_tempo_estado = 0.0
	invulneravel = true
	if ataque_atual:
		ataque_atual.encerrar()
		ataque_atual = null
	_forma.disabled = true
	velocidade_ataque = Vector3.ZERO
	limpar_a_arena()
	Audio.tocar("chefe_rugido", 0.0, 0.0, 0.6)
	Eventos.tremer_camera.emit(0.8)
	Engine.time_scale = 0.35
	get_tree().create_timer(0.6, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
	derrotado.emit(self)


func _morrendo(delta: float) -> void:
	if rig is RigDoGlubao:
		# Estufa, estoura e fica só o pano em cima do cano da Usina.
		rig.aplicar({"inflar": Vector3(0.9, 0, 0), "tonto": Vector3(sin(_tempo_estado * 45.0) * 12.0, 0, 0)}, 4.0, delta)
		rig.definir_flash(0.5 + 0.5 * sin(_tempo_estado * 30.0))
		if _tempo_estado >= 1.3:
			Audio.tocar("explosao", 2.0)
			Eventos.tremer_camera.emit(0.8)
			CascaDoGlubao.criar(get_parent(), global_position)
			queue_free()
		return
	var t := clampf(_tempo_estado / 2.2, 0.0, 1.0)
	if rig is ModeloHumanoide:
		if _tempo_estado <= delta * 1.5:
			rig.definir_influencia_pose(0.0)
			rig.tocar(&"morte", 0.1, 0.9, true)
	else:
		rig.raiz.rotation.x = lerpf(0.0, -1.4, ease(t, 0.4))
	rig.raiz.position.y = -max(0.0, t - 0.6) * dados.escala * 1.5
	rig.definir_flash(0.5 + 0.5 * sin(_tempo_estado * 25.0))
	if randf() < 0.25:
		var pos := global_position + Vector3(randf_range(-1, 1), randf_range(0.5, 2.0) * dados.escala, randf_range(-1, 1))
		EfeitosVisuais.sangue(pos, 1.2)
		EfeitosVisuais.particulas(pos, Color(1.0, 0.5, 0.1), 8, 6.0, 0.2, 0.5, 4.0, true)
	if _tempo_estado >= 2.2:
		EfeitosVisuais.explosao(global_position + Vector3(0, 1.0, 0), dados.escala * 2.5, Color(1.0, 0.55, 0.15))
		Audio.tocar("explosao", 0.0)
		queue_free()


# --- Animação ---------------------------------------------------------------------------------
## Pose de quem está em cima do skate (Pro Morto), igual à do jogador.
const POSE_SKATE := {
	"quadril_pos": Vector3(0, 0.1, 0),
	"tronco": Vector3(8, 0, 0),
	"cabeca": Vector3(0, -70, 0),
	"perna_e": Vector3(-25, 0, 14), "canela_e": Vector3(45, 0, -6),
	"perna_d": Vector3(-25, 0, -14), "canela_d": Vector3(45, 0, 6),
	"braco_e": Vector3(0, 0, 28), "antebraco_e": Vector3(-25, 0, 0),
	"braco_d": Vector3(0, 0, -28), "antebraco_d": Vector3(-25, 0, 0),
}


func _animar(delta: float) -> void:
	rig.raiz.rotation.y = lerp_angle(rig.raiz.rotation.y, rumo, 1.0 - exp(-10.0 * delta))
	if rig is ModeloHumanoide:
		_animar_humanoide(rig, delta)
		return
	var vel := FuncoesAuxiliares.achatar(velocity).length()
	_ciclo += delta * (1.0 + vel * 1.4)
	var s := sin(_ciclo)
	var andando := clampf(vel / max(velocidade, 0.5), 0.0, 1.0)
	var pose: Dictionary
	if rig is RigDoGlubao:
		pose = {"quadril_pos": Vector3(0, absf(s) * 0.09 * andando, 0), "tronco": Vector3(4.0, 0, s * 7.0 * andando),
			"braco_e": Vector3(0, 0, 20.0 + s * 18.0), "braco_d": Vector3(0, 0, -20.0 + s * 18.0),
			"pe_e": Vector3(s * 34.0 * andando, 0, 0), "pe_d": Vector3(-s * 34.0 * andando, 0, 0)}
	elif rig is RigDeForma:
		pose = (rig as RigDeForma).passo(_ciclo, andando)
	elif dados.modelo == "mae_do_metro":
		pose = {"quadril_pos": Vector3(0, absf(s) * 0.05, 0), "tronco": Vector3(-10 + s * 4.0, 0, 0),
			"braco_e": Vector3(-60 + s * 20.0, 0, 20), "braco_d": Vector3(-60 - s * 20.0, 0, -20)}
		for i in 6:
			var fase_pata := _ciclo * 1.5 + i * PI * 0.5
			pose["pata_%d" % i] = Vector3(sin(fase_pata) * 25.0 * andando, cos(fase_pata) * 15.0 * andando, 0)
	else:
		pose = {
			"quadril_pos": Vector3(0, absf(cos(_ciclo)) * 0.06 * andando, 0),
			"tronco": Vector3(10.0 + sin(_ciclo * 0.5) * 3.0, s * 6.0 * andando, 0),
			"perna_e": Vector3(s * 30.0 * andando, 0, 0),
			"perna_d": Vector3(-s * 30.0 * andando, 0, 0),
			"braco_e": Vector3(-s * 25.0 * andando - 10.0, 0, 12),
			"braco_d": Vector3(s * 25.0 * andando - 10.0, 0, -12),
			"arma": Vector3(0, 0, 0),
		}
	for chave in pose_ataque:
		pose[chave] = pose_ataque[chave]
	if _cambaleio > 0.0:
		_cambaleio = max(_cambaleio - delta * 4.0, 0.0)
		pose["tronco"] = (pose.get("tronco", Vector3.ZERO) as Vector3) + Vector3(-20.0 * _cambaleio, 0, 8.0 * _cambaleio)
	rig.aplicar(pose, 10.0, delta)


## Chefes humanoides: clipe de locomoção por baixo e a pose do ataque (procedural) por cima.
func _animar_humanoide(modelo: ModeloHumanoide, delta: float) -> void:
	var vel := FuncoesAuxiliares.achatar(velocity).length()
	var no_skate := dados.modelo == "pro_morto" and forma == 0
	_cambaleio = maxf(_cambaleio - delta * 4.0, 0.0)
	var pose: Dictionary = {}
	if no_skate:
		pose = POSE_SKATE.duplicate()
		_ciclo += delta * (1.0 + vel * 0.5)
		pose["tronco"] = Vector3(8.0 + minf(vel, 8.0) * 1.5, 0, sin(_ciclo) * 4.0)
		modelo.tocar(&"parado", 0.3)
	elif vel > 0.4 and pose_ataque.is_empty():
		var ritmo := clampf(vel / (1.4 * dados.escala), 0.45, 2.2)
		modelo.tocar(ConstrutorDeChefes.clipe_andar(dados, forma), 0.25, ritmo)
	else:
		modelo.tocar(&"bz_quatro_parado" if modelo.animacao_atual in [&"bz_quatro", &"bz_quatro_parado"] and pose_ataque.is_empty() else &"zumbi_parado", 0.3)
	for chave in pose_ataque:
		pose[chave] = pose_ataque[chave]
	if _cambaleio > 0.0:
		pose["tronco"] = (pose.get("tronco", Vector3.ZERO) as Vector3) + Vector3(-20.0 * _cambaleio, 0, 8.0 * _cambaleio)
		pose["cabeca"] = (pose.get("cabeca", Vector3.ZERO) as Vector3) + Vector3(-15.0 * _cambaleio, 0, 0)
	var alvo := 1.0 if no_skate else (0.9 if not pose_ataque.is_empty() else 0.6 * _cambaleio)
	var atual := modelo.influencia_pose()
	modelo.definir_influencia_pose(move_toward(atual, alvo, delta * 5.0))
	if alvo > 0.0 or atual > 0.0:
		modelo.aplicar(pose, 10.0)
