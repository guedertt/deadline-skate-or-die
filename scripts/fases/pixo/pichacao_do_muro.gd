class_name PichacaoDoMuro
extends Node3D
## Mini cutscene do muro de taguear (~2 s, sem pular): corta para o skatista na frente do muro, ele chacoalha a lata
## e pinta a própria tag, com o braço seguindo o traço. O jogo inteiro fica pausado (relógio da fase, Sufoco, tiros,
## poças, zumbis), então nada anda nem machuca; só os zumbis de perto continuam balançando e rosnando no lugar.

signal terminou

## Desliga a cutscene (robôs e testes de partida): a tag aparece pronta.
static var ativa := true
static var em_curso := false

const CHACOALHAR := 0.45
const PINTAR := 1.25
const OLHAR := 0.45
const DURACAO := CHACOALHAR + PINTAR + OLHAR
const LONGE_DO_MURO := 0.72
const ALCANCE_DOS_ZUMBIS := 32.0
## Depois do corte de volta, um instante de proteção para o jogador se achar.
const PROTECAO_NA_VOLTA := 0.7

var muro: Interativo
var jogador: Jogador
var _t := 0.0
var _boneco: ModeloHumanoide
var _lata: Node3D
var _nevoa: CPUParticles3D
var _camera: Camera3D
var _camera_do_jogo: Camera3D
var _hud: CanvasItem
var _tinta: ShaderMaterial
var _quadro: MeshInstance3D
var _tracos: Array = []
var _comprimento := 0.0
var _area := Vector2.ONE
var _centro := Vector3.ZERO
var _de := Vector3.ZERO
var _para := Vector3.ZERO
var _olho := Vector3.ZERO
var _parados: Array = []
var _escondidos: Array = []
var _chiou := false
var _rosnou := false
var _fechou := false


func iniciar(novo_muro: Interativo, novo_jogador: Jogador) -> void:
	muro = novo_muro
	jogador = novo_jogador
	process_mode = Node.PROCESS_MODE_ALWAYS
	em_curso = true
	get_tree().paused = true
	global_transform = muro.global_transform
	_montar_tag()
	_montar_skatista()
	_montar_camera()
	_segurar_zumbis()
	jogador.animacoes.visual.visible = false
	Audio.tocar("lata_chacoalha", -4.0)
	_atualizar(0.0)


func _montar_tag() -> void:
	var id := Interativo.tag_do(jogador)
	_tracos = TracosDasTags.TRACOS[id]
	_area = Interativo.area_da_tag(id)
	for traco: Array in _tracos:
		for i in range(1, traco.size()):
			_comprimento += ((traco[i] as Vector2 - traco[i - 1]) * _area).length()
	_centro = Interativo.LUGAR_DA_TAG
	_tinta = ShaderMaterial.new()
	_tinta.shader = load("res://recursos/shaders/pixo_saindo.gdshader")
	_tinta.set_shader_parameter("tinta", Pixo.textura("tag", id))
	_tinta.set_shader_parameter("quando", load(Pixo.PASTA + "tempo_%s.png" % id))
	_tinta.set_shader_parameter("cor", Pixo.PRETO)
	var folha := QuadMesh.new()
	folha.size = _area
	_quadro = MeshInstance3D.new()
	_quadro.mesh = folha
	_quadro.material_override = _tinta
	_quadro.position = _centro + Vector3(0, 0, 0.008)
	add_child(_quadro)


func _montar_skatista() -> void:
	var dados := jogador.dados_personagem
	_boneco = ModeloHumanoide.criar(dados.aparencia_completa() if dados else {})
	add_child(_boneco)
	_boneco.rotation.y = PI
	_boneco.tocar(&"parado", 0.0)
	_boneco.definir_influencia_pose(1.0)
	_boneco.aplicar_imediato(_pose(Vector2(0.5, 0.5), 0.0))
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3(0, 0.0, 0), 0.035, 0.17, 8, Color(0.82, 0.16, 0.14))
	m.cilindro(Vector3(0, 0.1, 0), 0.02, 0.04, 6, Color(0.9, 0.9, 0.86))
	_lata = PontoDoMundo.instancia_de(m)
	add_child(_lata)
	_nevoa = CPUParticles3D.new()
	_nevoa.amount = 8 if Configuracoes.reduzir_efeitos else 34
	_nevoa.lifetime = 0.32
	_nevoa.local_coords = false
	_nevoa.direction = global_basis * Vector3(0, 0.25, 1)  # a tinta que volta da parede
	_nevoa.spread = 24.0
	_nevoa.gravity = Vector3(0, 0.25, 0)
	_nevoa.initial_velocity_min = 0.5
	_nevoa.initial_velocity_max = 1.1
	_nevoa.damping_min = 1.0
	_nevoa.damping_max = 2.0
	var grao := QuadMesh.new()
	grao.size = Vector2(0.13, 0.13)
	var pele := StandardMaterial3D.new()
	pele.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pele.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pele.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pele.albedo_color = Color(0.2, 0.19, 0.21, 0.2)
	grao.material = pele
	_nevoa.mesh = grao
	_nevoa.emitting = false
	add_child(_nevoa)


## Do lado em que há espaço livre; empurra devagar para perto do muro.
func _montar_camera() -> void:
	_camera_do_jogo = get_viewport().get_camera_3d()
	_camera = Camera3D.new()
	_camera.fov = 58.0
	if _camera_do_jogo:
		_camera.far = _camera_do_jogo.far
	add_child(_camera)
	var melhor := -1.0
	var espaco := get_world_3d().direct_space_state
	_olho = Vector3(0, 1.4, 0.2)
	for lado: float in [1.0, -1.0, 1.7, -1.7]:
		var ate := Vector3(1.75 * lado, 1.75, 3.9)
		var raio := PhysicsRayQueryParameters3D.create(global_transform * Vector3(0, 1.5, 0.6), global_transform * ate, Constantes.CAMADA_MUNDO)
		var batida := espaco.intersect_ray(raio)
		var livre := 1.0
		if not batida.is_empty():
			livre = (batida["position"] as Vector3).distance_to(raio.from) / raio.from.distance_to(raio.to) - 0.08
		if livre > melhor + 0.02:
			melhor = livre
			_de = Vector3(0, 1.5, 0.6).lerp(ate, maxf(livre, 0.3))
	_para = _de.lerp(_olho, 0.24)
	_camera.current = true
	_hud = get_tree().current_scene.find_child("HUD", true, false) as CanvasItem if get_tree().current_scene else null
	if _hud:
		_hud.visible = false


## Zumbi de perto fica no lugar, respirando. Quem está na frente da lente (ou onde o skatista pinta) sai do quadro.
func _segurar_zumbis() -> void:
	var olho := global_transform * _de
	var alvo := global_transform * Vector3(0, 0.9, LONGE_DO_MURO)
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
	for z: Inimigo in (gerenciador.ativos if gerenciador else []):
		if not z.ativo or z.rig == null or z.global_position.distance_to(alvo) > ALCANCE_DOS_ZUMBIS:
			continue
		_parados.append([z, z.velocity, z.animador.process_mode, z.rig.process_mode])
		z.velocity = Vector3.ZERO
		z.animador.process_mode = Node.PROCESS_MODE_ALWAYS
		z.rig.process_mode = Node.PROCESS_MODE_ALWAYS
		var perto := Geometry3D.get_closest_point_to_segment(z.global_position + Vector3(0, 0.9, 0), olho, alvo)
		if perto.distance_to(z.global_position + Vector3(0, 0.9, 0)) < 1.15 and z.visible:
			z.visible = false
			_escondidos.append(z)


func _process(delta: float) -> void:
	if _fechou:
		return
	_t += delta
	_atualizar(delta)
	if _t >= DURACAO:
		_terminar()


## Ponto da tag (0 a 1, de cima para baixo) onde o jato está em `fracao` do desenho.
func ponto_do_jato(fracao: float) -> Vector2:
	var falta := fracao * _comprimento
	for traco: Array in _tracos:
		for i in range(1, traco.size()):
			var de: Vector2 = traco[i - 1]
			var ate: Vector2 = traco[i]
			var d := ((ate - de) * _area).length()
			if falta <= d:
				return de.lerp(ate, falta / maxf(d, 0.0001))
			falta -= d
	return (_tracos[-1] as Array)[-1]


func _na_parede(p: Vector2) -> Vector3:
	return _centro + Vector3((p.x - 0.5) * _area.x, (0.5 - p.y) * _area.y, 0)


## Braço direito esticado para o ponto; joelho dobra quando o traço é baixo. `chacoalho` sacode a lata.
func _pose(p: Vector2, chacoalho: float) -> Dictionary:
	var alvo := _na_parede(p)
	var lado := alvo.x - (_boneco.position.x if _boneco else 0.0)
	var agacha := clampf((1.25 - alvo.y) * 0.5, 0.0, 0.3)
	var alto := rad_to_deg(atan2(alvo.y - (1.4 - agacha), LONGE_DO_MURO - 0.1))
	if chacoalho != 0.0:
		return {"tronco": Vector3(4, 14, 0), "cabeca": Vector3(6, 10, 0), "braco_d": Vector3(-42 + chacoalho * 9.0, 0, -12),
			"antebraco_d": Vector3(-78 + chacoalho * 24.0, 0, 0), "braco_e": Vector3(6, 0, 10), "antebraco_e": Vector3(-18, 0, 0),
			"perna_e": Vector3(-6, 0, 5), "canela_e": Vector3(8, 0, 0), "perna_d": Vector3(2, 0, -5), "canela_d": Vector3(4, 0, 0)}
	return {"tronco": Vector3(5.0 + agacha * 50.0, -10, 0), "cabeca": Vector3(-alto * 0.25, -lado * 22.0, 0),
		"braco_d": Vector3(-86.0 - alto, -lado * 34.0, 0), "antebraco_d": Vector3(-10, 0, 0),
		"braco_e": Vector3(10, 0, 14), "antebraco_e": Vector3(-30, 0, 0),
		"quadril_pos": Vector3(0, -agacha, 0), "perna_e": Vector3(-20.0 - agacha * 150.0, 0, 8), "canela_e": Vector3(24.0 + agacha * 240.0, 0, 0),
		"perna_d": Vector3(4.0 - agacha * 110.0, 0, -8), "canela_d": Vector3(14.0 + agacha * 230.0, 0, 0)}


func _atualizar(delta: float) -> void:
	var fracao := clampf((_t - CHACOALHAR) / PINTAR, 0.0, 1.0)
	var pintando := _t >= CHACOALHAR and fracao < 1.0
	var p := ponto_do_jato(fracao)
	_tinta.set_shader_parameter("andou", fracao * 250.0 / 255.0 + (0.02 if fracao >= 1.0 else 0.0))
	# O corpo acompanha a tag de lado; o ombro direito (à esquerda de quem está de frente) fica no traço.
	var x := _na_parede(p).x - 0.22 if fracao < 1.0 else -_area.x * 0.5 - 0.42  # no fim, sai da frente para mostrar
	_boneco.position = Vector3(lerpf(_boneco.position.x, x, 1.0 - exp(-9.0 * delta)) if delta > 0.0 else x, 0, LONGE_DO_MURO + 0.05)
	if _t < CHACOALHAR:
		_boneco.aplicar(_pose(p, sin(_t * 42.0)), 40.0)
	elif pintando:
		_boneco.aplicar(_pose(p, 0.0), 26.0)
	else:  # olha o que fez
		_boneco.aplicar({"tronco": Vector3(-6, 0, 0), "cabeca": Vector3(-8, 0, 0), "braco_d": Vector3(-8, 0, -14), "antebraco_d": Vector3(-20, 0, 0),
			"braco_e": Vector3(-6, 0, 16), "antebraco_e": Vector3(-24, 0, 0)}, 12.0)
	var mao := _boneco.anexo("hand_r").global_transform * _boneco.posicao_repouso("hand_r")
	_lata.global_transform = Transform3D(global_basis * Basis(Vector3.BACK, deg_to_rad(8.0)), mao + global_basis * Vector3(0, -0.03, -0.09))
	_nevoa.emitting = pintando
	_nevoa.position = _na_parede(p) + Vector3(0, 0, 0.16)
	if pintando and not _chiou:
		_chiou = true
		Audio.tocar("spray_chiado", -5.0)
	if _t > 0.8 and not _rosnou:
		_rosnou = true
		_rosnar()
	var ida := clampf(_t / DURACAO, 0.0, 1.0)
	ida = 1.0 - (1.0 - ida) * (1.0 - ida)
	var tremor := 0.0 if Configuracoes.reduzir_efeitos else 0.012
	var olhar := _olho.lerp(Vector3(_na_parede(p).x * 0.25, 1.4, 0.2), 0.6)
	_camera.position = _de.lerp(_para, ida) + Vector3(sin(_t * 9.1), sin(_t * 11.7 + 1.0), 0) * tremor
	_camera.look_at(global_transform * olhar, Vector3.UP)


func _rosnar() -> void:
	var perto := _parados.filter(func(par: Array) -> bool: return is_instance_valid(par[0]))
	perto.sort_custom(func(a: Array, b: Array) -> bool: return a[0].global_position.distance_squared_to(global_position) < b[0].global_position.distance_squared_to(global_position))
	for i in mini(2, perto.size()):
		Audio.tocar_em("zumbi_gemido", perto[i][0].global_position, -9.0, 0.2)


func _terminar() -> void:
	if _fechou:
		return
	_fechou = true
	_soltar()
	if is_instance_valid(jogador):
		jogador.proteger(PROTECAO_NA_VOLTA)
	terminou.emit()
	queue_free()


func _soltar() -> void:
	for par: Array in _parados:
		if is_instance_valid(par[0]):
			par[0].velocity = par[1]
			par[0].animador.process_mode = par[2]
			par[0].rig.process_mode = par[3]
	for z: Variant in _escondidos:
		if is_instance_valid(z):
			z.visible = true
	_parados.clear()
	_escondidos.clear()
	if is_instance_valid(jogador):
		jogador.animacoes.visual.visible = true
	if is_instance_valid(_hud):
		_hud.visible = true
	if is_instance_valid(_camera_do_jogo):
		_camera_do_jogo.current = true
	if em_curso and is_inside_tree():
		get_tree().paused = false
	em_curso = false


func _exit_tree() -> void:
	if not _fechou:
		_soltar()
