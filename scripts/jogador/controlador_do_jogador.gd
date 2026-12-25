class_name Jogador
extends CharacterBody3D
## Controlador principal do jogador: vida, dano, modo (a pé / no skate), interação e
## coordenação dos subsistemas filhos (movimentação, skate, manobras, combos, combate,
## habilidades, animações e câmera). Cada subsistema tem seu próprio script.

signal ferido(dano: float)
signal morreu

enum Estado { NORMAL, MORTO }

const GRAVIDADE := 20.0
const ALCANCE_INTERACAO := 2.6

@onready var movimentacao: Movimentacao = $Movimentacao
@onready var skate: ControladorDoSkate = $ControladorDoSkate
@onready var manobras: SistemaDeManobras = $SistemaDeManobras
@onready var combos: SistemaDeCombos = $SistemaDeCombos
@onready var combate: SistemaDeCombate = $SistemaDeCombate
@onready var habilidades: HabilidadesEspeciais = $HabilidadesEspeciais
@onready var animacoes: AnimacoesDoJogador = $AnimacoesDoJogador
@onready var camera: CameraDoJogador = $CameraDoJogador
## Poderes da corrida (v4) e passiva do personagem, criados em _ready.
var poderes: SistemaDePoderes
var passiva: PassivaDoPersonagem
## Efeitos dos marcos (nível 3 e máximo) das melhorias.
var marcos: MarcosDeMelhoria
## O que o shape equipado faz na fase.
var shape: EfeitosDoShape
## Efeito próprio de cada manobra e golpe.
var proprios: EfeitosProprios
## Desafios das fitas e domínio.
var fitas: DesafiosDasFitas
## O dash do skate e o que acontece em cima do trilho (criados em _ready).
var derrapada: Derrapada
var efeitos_de_manobra: EfeitosDeManobra
var corrimao: Corrimao

var dados_personagem: DadosDoPersonagem
var atributos: AtributosDoJogador
var no_skate := true
var estado := Estado.NORMAL
var vida := 100.0
## Direção para onde o personagem/skate aponta (yaw, radianos).
var rumo := 0.0
var tempo := 0.0
var _invencivel_ate := 0.0
## Invencibilidade da esquiva (rolamento): não pisca como a de depois do dano.
var _esquiva_ate := 0.0
var _preso_ate := -10.0
var _interativo_proximo: Node = null
var _aviso_de_interacao := false
var _verificar_interacao := 0.0
var _troca_de_modo := 0.0
var _ponto_seguro := Vector3.ZERO


func _ready() -> void:
	add_to_group(Constantes.GRUPO_JOGADOR)
	collision_layer = Constantes.CAMADA_JOGADOR
	collision_mask = Constantes.CAMADA_MUNDO | Constantes.CAMADA_ARENA
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.45
	floor_stop_on_slope = false
	floor_constant_speed = false
	floor_block_on_wall = true
	safe_margin = 0.02
	dados_personagem = BancoDeDados.personagem(StringName(Corrida.personagem_id))
	passiva = PassivaDoPersonagem.new()
	passiva.name = "Passiva"
	passiva.configurar(self, dados_personagem)
	add_child(passiva)
	poderes = SistemaDePoderes.new()
	poderes.name = "SistemaDePoderes"
	add_child(poderes)
	recalcular_atributos()
	corrimao = Corrimao.new()
	corrimao.name = "Corrimao"
	add_child(corrimao)
	efeitos_de_manobra = EfeitosDeManobra.new()
	efeitos_de_manobra.name = "EfeitosDeManobra"
	add_child(efeitos_de_manobra)
	derrapada = Derrapada.new()
	derrapada.name = "Derrapada"
	add_child(derrapada)
	marcos = MarcosDeMelhoria.new()
	marcos.name = "MarcosDeMelhoria"
	add_child(marcos)
	proprios = EfeitosProprios.new()
	proprios.name = "EfeitosProprios"
	add_child(proprios)
	fitas = DesafiosDasFitas.new()
	fitas.name = "DesafiosDasFitas"
	add_child(fitas)
	shape = EfeitosDoShape.new()
	shape.name = "EfeitosDoShape"
	add_child(shape)
	vida = Corrida.vida if Corrida.vida > 0.0 else atributos.vida_maxima
	vida = min(vida, atributos.vida_maxima)
	animacoes.configurar(self)
	var indicador := IndicadorDeTrilho.new()
	indicador.name = "IndicadorDeTrilho"
	indicador.jogador = self
	add_child(indicador)
	var efeitos := EfeitosDoCorrimao.new()
	efeitos.name = "EfeitosDoCorrimao"
	efeitos.jogador = self
	add_child(efeitos)
	var visual_melhorias := VisualDasMelhorias.new()
	visual_melhorias.name = "VisualDasMelhorias"
	visual_melhorias.jogador = self
	add_child(visual_melhorias)
	_ponto_seguro = global_position
	Eventos.vida_alterada.emit.call_deferred(vida, atributos.vida_maxima)
	Eventos.modo_alterado.emit.call_deferred(no_skate)


## Recalcula atributos (após subir de nível, escolher melhoria, trocar peça...).
func recalcular_atributos() -> void:
	var vida_maxima_antiga := atributos.vida_maxima if atributos else -1.0
	atributos = AtributosDoJogador.calcular(dados_personagem, ConstrutorDeSkate.pecas_equipadas(), Corrida.melhorias,
		true, Corrida.bonus_da_corrida, Corrida.nivel)
	if vida_maxima_antiga > 0.0 and atributos.vida_maxima > vida_maxima_antiga:
		vida += atributos.vida_maxima - vida_maxima_antiga
	vida = min(vida, atributos.vida_maxima)
	Eventos.vida_alterada.emit(vida, atributos.vida_maxima)


func _physics_process(delta: float) -> void:
	tempo += delta
	if estado == Estado.MORTO:
		velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
		velocity.y -= GRAVIDADE * delta
		move_and_slide()
		return
	if atributos.regeneracao > 0.0 and vida < atributos.vida_maxima:
		curar(atributos.regeneracao * delta, false)
	_troca_de_modo = max(_troca_de_modo - delta, 0.0)
	if preso():
		velocity.x = 0.0
		velocity.z = 0.0
	if no_skate:
		skate.processar_fisica(delta)
	else:
		movimentacao.processar_fisica(delta)
	_verificar_limites()
	_processar_interacao(delta)
	if Input.is_action_just_pressed("alternar_skate"):
		alternar_modo()


func _verificar_limites() -> void:
	if is_on_floor() and global_position.y > -2.0:
		_ponto_seguro = global_position
	if global_position.y < -25.0:
		global_position = _ponto_seguro + Vector3(0, 2.0, 0)
		velocity = Vector3.ZERO
		receber_dano(10.0, Vector3.INF, true)


# --- Modo a pé / skate ------------------------------------------------------------------
func alternar_modo() -> void:
	if estado != Estado.NORMAL or _troca_de_modo > 0.0 or not is_on_floor():
		return
	if no_skate and skate.estado != ControladorDoSkate.EstadoSkate.ROLANDO:
		return
	no_skate = not no_skate
	_troca_de_modo = 0.35
	if no_skate:
		skate.ao_subir_no_skate()
	else:
		combos.finalizar(false)
		manobras.cancelar()
		skate.ao_descer_do_skate()
	animacoes.ao_trocar_modo(no_skate)
	Audio.tocar("aterrissagem", -6.0)
	Eventos.modo_alterado.emit(no_skate)


# --- Vida e dano ----------------------------------------------------------------------------
func pode_agir() -> bool:
	return estado == Estado.NORMAL


## Uns instantes sem poder levar dano (volta de cutscene).
func proteger(segundos: float) -> void:
	_invencivel_ate = maxf(_invencivel_ate, tempo + segundos)


func esta_invencivel() -> bool:
	return tempo < _invencivel_ate or tempo < _esquiva_ate


## Piscando (invencível depois de levar dano).
func piscando() -> bool:
	return tempo < _invencivel_ate


## No meio de uma esquiva (rolamento a pé ou derrapada).
## Preso no lugar por `segundos` (a boia do Salva-Vidas): não anda nem embala, mas pula, bate e derrapa.
func prender(segundos: float) -> void:
	_preso_ate = tempo + segundos
	velocity = Vector3(0, minf(velocity.y, 0.0), 0)


func preso() -> bool:
	return tempo < _preso_ate


func esquivando() -> bool:
	return tempo < _esquiva_ate


## Fica invencível por `segundos` sem piscar (esquiva).
func esquivar(segundos: float) -> void:
	_esquiva_ate = maxf(_esquiva_ate, tempo + segundos)


func receber_dano(quantidade: float, origem: Vector3 = Vector3.INF, ignorar_invencibilidade: bool = false) -> bool:
	if estado == Estado.MORTO or quantidade <= 0.0:
		return false
	if esta_invencivel() and not ignorar_invencibilidade:
		if not piscando():
			derrapada.ao_evitar_golpe(origem)
		return false
	if habilidades.tentar_bloquear(origem):
		_invencivel_ate = tempo + 0.35
		return false
	var dano := quantidade * (1.0 - atributos.reducao_dano)
	# Ninguém morre da vida cheia num golpe só (os últimos chefes passariam de 100 de dano).
	if not ignorar_invencibilidade:
		dano = minf(dano, atributos.vida_maxima * BancoDeDados.balanceamento().golpe_maximo)
	# Fôlego do manual: leva 40% menos dano enquanto equilibra.
	if no_skate and skate.estado == ControladorDoSkate.EstadoSkate.MANUAL:
		dano *= 0.6
	dano = passiva.filtrar_dano(dano, origem)
	vida -= dano
	_invencivel_ate = tempo + BancoDeDados.balanceamento().invencibilidade_apos_dano
	if not marcos.segurar_combo():
		combos.interromper("Atingido!")
	if origem != Vector3.INF:
		var empurrao := FuncoesAuxiliares.achatar(global_position - origem).normalized() * 5.0
		velocity += empurrao + Vector3(0, 2.5 if is_on_floor() else 0.0, 0)
	animacoes.ao_receber_dano()
	Audio.tocar("jogador_ferido", -2.0)
	Eventos.tremer_camera.emit(0.35)
	Eventos.jogador_ferido.emit(dano, origem)
	ferido.emit(dano)
	if vida <= 0.0:
		vida = 0.0
		_morrer()
	Eventos.vida_alterada.emit(vida, atributos.vida_maxima)
	return true


## Quanto a cura rende agora: menos a cada ato do Sufoco (SistemaDeDificuldade.mult_cura).
var mult_cura := 1.0


func curar(quantidade: float, mostrar: bool = true) -> void:
	if estado == Estado.MORTO:
		return
	var antes := vida
	vida = min(vida + quantidade * mult_cura, atributos.vida_maxima)
	if mostrar and vida > antes:
		EfeitosVisuais.texto_flutuante(global_position, "+%d" % int(vida - antes), Color(0.4, 1.0, 0.4), 36)
		Eventos.vida_alterada.emit(vida, atributos.vida_maxima)
	elif int(antes) != int(vida):
		Eventos.vida_alterada.emit(vida, atributos.vida_maxima)


func _morrer() -> void:
	var chances := int(atributos.segunda_chance) - Corrida.segunda_chance_usada
	if chances > 0:
		Corrida.segunda_chance_usada += 1
		vida = atributos.vida_maxima * 0.5
		_invencivel_ate = tempo + 2.5
		SistemaDeDano.aplicar_em_area(get_tree(), global_position, 9.0, 80.0 * atributos.mult_dano,
			{"tipo": "explosao", "repulsao": 12.0, "cor": Color(0.5, 1.0, 0.5)})
		EfeitosVisuais.explosao(global_position, 9.0, Color(0.5, 1.0, 0.5))
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "SEGUNDA CHANCE!", {"fixo": true})
		Eventos.jogador_reviveu.emit()
		Audio.tocar("nivel_acima")
		return
	estado = Estado.MORTO
	combos.interromper("")
	manobras.cancelar()
	skate.ao_morrer()
	animacoes.ao_morrer()
	Audio.tocar("queda", 2.0)
	Eventos.tremer_camera.emit(0.6)
	morreu.emit()
	Eventos.jogador_morreu.emit()


# --- Interação ---------------------------------------------------------------------------------
func _processar_interacao(delta: float) -> void:
	_verificar_interacao -= delta
	if _verificar_interacao <= 0.0:
		_verificar_interacao = 0.12
		var mais_proximo: Node = null
		var menor := ALCANCE_INTERACAO
		for no in get_tree().get_nodes_in_group(Constantes.GRUPO_INTERATIVOS):
			if not no.has_method("pode_interagir") or not no.pode_interagir():
				continue
			var d := global_position.distance_to(no.global_position)
			if d < menor:
				menor = d
				mais_proximo = no
		if mais_proximo != _interativo_proximo or (_interativo_proximo == null and _aviso_de_interacao):
			_aviso_de_interacao = mais_proximo != null
			_interativo_proximo = mais_proximo
			var texto := ""
			if mais_proximo:
				texto = "[%s] %s" % [Configuracoes.texto_da_acao("interagir"), mais_proximo.texto_interacao()]
			Eventos.interacao_disponivel.emit(texto)
	if _interativo_proximo and Input.is_action_just_pressed("interagir"):
		if is_instance_valid(_interativo_proximo) and _interativo_proximo.pode_interagir():
			_interativo_proximo.interagir(self)
			_interativo_proximo = null
			_verificar_interacao = 0.0
			# Apaga o aviso já: a próxima busca acha "nada" de novo e não emitiria a mudança.
			Eventos.interacao_disponivel.emit("")


# --- Consultas ---------------------------------------------------------------------------------
func velocidade_horizontal() -> float:
	return Vector2(velocity.x, velocity.z).length()


func direcao_frente() -> Vector3:
	return FuncoesAuxiliares.direcao_do_rumo(rumo)


func esta_no_ar() -> bool:
	if no_skate:
		return skate.estado == ControladorDoSkate.EstadoSkate.NO_AR
	return not is_on_floor()


## Direção de entrada (WASD/analógico) convertida para o mundo, relativa à câmera.
func entrada_no_mundo() -> Vector3:
	if preso():
		return Vector3.ZERO
	var entrada := Input.get_vector("mover_esquerda", "mover_direita", "mover_frente", "mover_tras")
	if entrada.length() < 0.05:
		return Vector3.ZERO
	var yaw := camera.yaw() if camera else 0.0
	var frente := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var direita := Vector3(cos(yaw), 0.0, -sin(yaw))
	var direcao := direita * entrada.x - frente * entrada.y
	return direcao.limit_length(1.0)
