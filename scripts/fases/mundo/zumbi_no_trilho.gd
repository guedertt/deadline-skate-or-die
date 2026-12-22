class_name ZumbiNoTrilho
extends Node3D
## Zumbi que se agarra ao corrimão na frente do skatista (criado pelo Corrimao). Só um boneco com
## aviso: fica debruçado no trilho, geme e tem um "!" em cima. Pular por cima rende bônus; encostar
## é um tropeço. Nos dois casos ele voa para fora.

var trilho: Trilho
var parametro := 0.5
var agarrado := true
var _boneco: ModeloHumanoide
var _aviso: Label3D
var _tempo := 0.0
var _voo := Vector3.ZERO


func _ready() -> void:
	var ponto := trilho.ponto_em(parametro)
	var direcao := FuncoesAuxiliares.achatar(trilho.direcao_em(parametro)).normalized()
	var lado := direcao.cross(Vector3.UP)
	var consulta := PhysicsRayQueryParameters3D.create(ponto + lado * 0.75 + Vector3(0, 0.6, 0), ponto + lado * 0.75 - Vector3(0, 4.0, 0), Constantes.CAMADA_MUNDO)
	var chao := get_world_3d().direct_space_state.intersect_ray(consulta)
	var y: float = chao["position"].y if not chao.is_empty() else ponto.y - 0.9
	# Trilho alto: pendurado pelos braços; baixo: de pé ao lado, debruçado em cima.
	y = maxf(y, ponto.y - 1.35)
	global_position = Vector3(ponto.x, y, ponto.z) + lado * 0.62
	rotation.y = FuncoesAuxiliares.rumo_da_direcao(-lado)
	var dados := BancoDeDados.inimigo(&"comum")
	_boneco = ModeloHumanoide.criar(AparenciaDeZumbis.gerar(dados, false, randi() % AparenciaDeZumbis.VARIANTES_POR_TIPO) if dados else {}, true, true)
	add_child(_boneco)
	_boneco.definir_influencia_pose(1.0)
	_boneco.aplicar_imediato(_pose())
	_aviso = Label3D.new()
	_aviso.text = "!"
	_aviso.font = TemaDaInterface.fonte_titulo()
	_aviso.font_size = 160
	_aviso.outline_size = 36
	_aviso.outline_modulate = Constantes.COR_PRETO
	_aviso.modulate = Constantes.COR_VERMELHO
	_aviso.pixel_size = 0.008
	_aviso.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_aviso.no_depth_test = true
	add_child(_aviso)
	_aviso.global_position = ponto + Vector3(0, 1.7, 0)
	EfeitosVisuais.poeira(ponto, 8)
	EfeitosVisuais.onda_de_impacto(ponto, 1.4, Constantes.COR_VERMELHO, 0.35, 1.2)
	Audio.tocar_em("zumbi_ataque", ponto, 2.0, 0.1)


func _pose() -> Dictionary:
	var t := sin(_tempo * 7.0) * 6.0
	return {"tronco": Vector3(52 + t, 0, 0), "cabeca": Vector3(-38, t * 2.0, 0), "braco_e": Vector3(-78, 0, -8), "braco_d": Vector3(-78, 0, 8),
		"antebraco_e": Vector3(-20 + t, 0, 0), "antebraco_d": Vector3(-20 - t, 0, 0), "perna_e": Vector3(8, 0, 10), "perna_d": Vector3(-12, 0, -8)}


## Solta o trilho; `arremessado` = levou uma skatada (ou o vento de quem passou por cima).
func soltar(arremessado: bool) -> void:
	if not agarrado:
		return
	agarrado = false
	_aviso.visible = false
	if arremessado:
		_voo = global_basis.z * -7.0 + Vector3(0, 7.0, 0)
		EfeitosVisuais.sangue(global_position + Vector3(0, 1.0, 0), 1.0)
		Audio.tocar_em("zumbi_morte", global_position, -4.0, 0.2)
	else:
		_voo = global_basis.z * -1.5
	get_tree().create_timer(1.0, false).timeout.connect(queue_free)


func _process(delta: float) -> void:
	_tempo += delta
	if agarrado:
		_boneco.aplicar(_pose(), 12.0, delta)
		_aviso.scale = Vector3.ONE * (1.0 + 0.25 * absf(sin(_tempo * 9.0)))
		if _tempo > 12.0:
			soltar(false)
		return
	_voo.y -= 16.0 * delta
	global_position += _voo * delta
	rotation.x += delta * _voo.length() * 0.6
