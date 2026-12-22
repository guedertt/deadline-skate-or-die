class_name TremDaLinha
extends Node3D
## O trem que não para (Metrô Linha Final): de tempos em tempos uma composição atravessa a linha
## inteira, de túnel a túnel, sem frear. Antes, as luzes da plataforma piscam em vermelho e a
## buzina toca; quem estiver no trilho leva uma pancada e é jogado para o lado. Zumbis no
## caminho são atropelados (bom para limpar a horda, se o skatista souber a hora certa).
##
## A linha corre ao longo do eixo X, de `de_x` a `ate_x`, no `z` e na altura do leito (`y`).

const COMPRIMENTO_VAGAO := 16.0
const VAGOES := 3
const LARGURA := 3.1
const AVISO := 3.2
const DANO := 28.0

@export var de_x := -120.0
@export var ate_x := 120.0
@export var intervalo := 30.0
@export var velocidade := 36.0

var _tempo := 0.0
var _passando := false
var _x := 0.0
var _sentido := 1.0
var _sentido_marcado := 0.0
var _composicao: Node3D
var _avisos: Array[MeshInstance3D] = []
var _tique := 0.0
var _atingiu_jogador := false


func _ready() -> void:
	_tempo = intervalo * 0.55
	_composicao = Node3D.new()
	_composicao.visible = false
	add_child(_composicao)
	var m := MalhaLowPoly.new()
	var corpo := Color(0.78, 0.8, 0.84)
	var faixa := Color(0.85, 0.18, 0.12)
	for i in VAGOES:
		var cx := -(i + 0.5) * (COMPRIMENTO_VAGAO + 0.8)
		m.caixa(Vector3(cx, 2.05, 0), Vector3(COMPRIMENTO_VAGAO, 3.3, LARGURA), corpo)
		m.caixa(Vector3(cx, 1.35, 0), Vector3(COMPRIMENTO_VAGAO + 0.02, 0.3, LARGURA + 0.02), faixa)
		m.caixa(Vector3(cx, 0.5, 0), Vector3(COMPRIMENTO_VAGAO - 2.0, 0.6, LARGURA - 0.4), Color(0.12, 0.12, 0.13))
		for lado: float in [-1.0, 1.0]:
			for k in 6:
				m.caixa(Vector3(cx - COMPRIMENTO_VAGAO * 0.5 + 1.6 + k * 2.6, 2.5, lado * (LARGURA * 0.5 + 0.01)),
					Vector3(1.7, 1.0, 0.02), Color(0.1, 0.12, 0.15))
	# Cabine na frente (+X) com o vidro e os faróis.
	m.caixa(Vector3(0.6, 2.4, 0), Vector3(1.2, 2.2, LARGURA - 0.2), corpo.darkened(0.15))
	m.caixa(Vector3(1.21, 2.7, 0), Vector3(0.02, 1.0, LARGURA - 0.6), Color(0.1, 0.12, 0.15))
	var instancia := MeshInstance3D.new()
	instancia.mesh = m.construir(Materiais.personagem())
	_composicao.add_child(instancia)
	var farois := MalhaLowPoly.new()
	for lado: float in [-0.9, 0.9]:
		farois.caixa(Vector3(1.22, 1.3, lado), Vector3(0.04, 0.35, 0.5), Color.WHITE)
	var luzes := MeshInstance3D.new()
	luzes.mesh = farois.construir(Materiais.brilhante(Color(1.0, 0.95, 0.8), 4.0))
	_composicao.add_child(luzes)
	var farol := SpotLight3D.new()
	farol.light_color = Color(1.0, 0.92, 0.75)
	farol.spot_range = 40.0
	farol.spot_angle = 28.0
	farol.light_energy = 3.0
	farol.position = Vector3(1.4, 1.6, 0)
	farol.rotation.y = deg_to_rad(-90.0)
	_composicao.add_child(farol)


## Luz de aviso na borda da plataforma (pisca antes do trem passar).
func adicionar_aviso(posicao_global: Vector3) -> void:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(0.5, 0.12, 0.25), Color.WHITE)
	var aviso := MeshInstance3D.new()
	aviso.mesh = m.construir(Materiais.brilhante(Color(1.0, 0.12, 0.08), 4.0))
	aviso.visible = false
	add_child(aviso)
	aviso.global_position = posicao_global
	_avisos.append(aviso)


## Faz a próxima composição partir daqui a `segundos` (o aviso começa 3,2 s antes). Usado nas cutscenes, que
## também escolhem o `sentido` (1 = para +X, -1 = para -X, 0 = sorteia).
func agendar(segundos: float, sentido := 0.0) -> void:
	_sentido_marcado = sentido
	if not _passando:
		_tempo = intervalo - segundos


func em_aviso() -> bool:
	return not _passando and _tempo > intervalo - AVISO


func _physics_process(delta: float) -> void:
	if not _passando:
		_tempo += delta
		var avisando := em_aviso()
		var piscando := avisando and fmod(_tempo, 0.4) < 0.2
		for a in _avisos:
			a.visible = piscando
		if avisando and _tempo - delta <= intervalo - AVISO:
			_buzinar()
		if _tempo >= intervalo:
			_partir()
		return
	_x += _sentido * velocidade * delta
	_composicao.position = Vector3(_x, 0, 0)
	_tique -= delta
	if _tique <= 0.0:
		_tique = 0.12
		_atropelar()
	var fim := ate_x + COMPRIMENTO_VAGAO * VAGOES + 4.0 if _sentido > 0.0 else de_x - COMPRIMENTO_VAGAO * VAGOES - 4.0
	if (_sentido > 0.0 and _x > fim) or (_sentido < 0.0 and _x < fim):
		_passando = false
		_composicao.visible = false
		_tempo = 0.0


func _buzinar() -> void:
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Node3D
	if j and absf(j.global_position.z - global_position.z) < 60.0:
		Audio.tocar("trem", -4.0, 0.05)
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "SAI DO TRILHO!", {"duracao": 1.6})


func _partir() -> void:
	_passando = true
	_atingiu_jogador = false
	_sentido = _sentido_marcado if _sentido_marcado != 0.0 else (1.0 if randf() < 0.5 else -1.0)
	_sentido_marcado = 0.0
	_x = de_x if _sentido > 0.0 else ate_x
	_composicao.rotation.y = 0.0 if _sentido > 0.0 else PI
	_composicao.position = Vector3(_x, 0, 0)
	_composicao.visible = true
	for a in _avisos:
		a.visible = false
	Audio.tocar("trem", 0.0, 0.05)


## Trecho ocupado pelo trem agora (x mínimo e máximo, no espaço do nó).
func _ocupado() -> Vector2:
	var comprimento := COMPRIMENTO_VAGAO * VAGOES + 2.0
	if _sentido > 0.0:
		return Vector2(_x - comprimento, _x + 1.3)
	return Vector2(_x - 1.3, _x + comprimento)


func _atropelar() -> void:
	var faixa := _ocupado()
	# Zumbis: três pontos ao longo da composição.
	for k in 3:
		var x := lerpf(faixa.x, faixa.y, (k + 0.5) / 3.0)
		SistemaDeDano.aplicar_em_area(get_tree(), to_global(Vector3(x, 1.0, 0)), LARGURA * 3.2, 400.0,
			{"tipo": "atropelo", "repulsao": 16.0, "cor": Color(1.0, 0.85, 0.3)}, 3.0)
	if _atingiu_jogador:
		return
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if j == null or not j.pode_agir():
		return
	var local := to_local(j.global_position)
	if local.x < faixa.x or local.x > faixa.y or absf(local.z) > LARGURA * 0.5 + 0.6 or local.y > 3.8:
		return
	if j.esquivando():
		# A derrapada (ou o rolamento) passa pelo trem; se ainda estiver na linha depois, leva.
		j.receber_dano(DANO, to_global(Vector3(_x, 1.0, 0)))
		return
	_atingiu_jogador = true
	j.receber_dano(DANO, to_global(Vector3(_x, 1.0, 0)), true)
	var lado := 1.0 if local.z >= 0.0 else -1.0
	j.velocity = global_basis.z * lado * 9.0 + Vector3.UP * 6.0 + global_basis.x * _sentido * 6.0
	Eventos.tremer_camera.emit(0.8)
