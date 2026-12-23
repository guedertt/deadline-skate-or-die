class_name OndaVerde
extends Node3D
## A onda que ninguém desligou (Glub Park): a cada 40 a 55 s a máquina da piscina solta uma parede
## de Glub que atravessa a piscina e entra pela praça. Antes toca a sirene, as luzes amarelas giram e
## uma marca no chão mostra até onde ela vai (AVISO). Ela carrega os zumbis e dá um tranco no
## skatista; quem estiver NO AR em cima do skate quando ela chega SURFA até o fim.
## Quem está mais alto que o chão (banco, telhado, corrimão) fica a salvo.
##
## Corre no +Z local, de z = 0 até `comprimento`, com `meia_largura` para cada lado. Os primeiros
## `piscina` metros descem até `fundo` (o chão da piscina é inclinado).

const AVISO := 3.5
const DANO := 9.0
const DANO_NOS_ZUMBIS := 45.0
const VELOCIDADE := 13.0
const ALTURA := 2.3
const INTERVALO := Vector2(40.0, 55.0)

var comprimento := 60.0
var piscina := 30.0
var fundo := 2.6
var meia_largura := 22.0

var surfando := false
var passando := false
var z := 0.0
var _espera := 25.0
var _avisou := false
var _molhou := false
var _tique := 0.0
var _pontos_da_onda := 0
var _visual: Node3D
var _espuma: CPUParticles3D
var _luzes: Array[Node3D] = []
var _jogador: Jogador


func _ready() -> void:
	_visual = Node3D.new()
	_visual.visible = false
	add_child(_visual)
	var m := MalhaLowPoly.new()
	# Perfil da onda visto de lado (z, y): costas, crista dobrada para a frente e o tubo.
	var perfil := [Vector2(-3.4, 0.0), Vector2(-2.0, 0.9), Vector2(-0.7, 1.9), Vector2(0.4, 2.3), Vector2(1.3, 2.1),
		Vector2(1.7, 1.6), Vector2(1.0, 1.5), Vector2(0.7, 0.8), Vector2(1.1, 0.0)]
	var colunas := 14
	for c in colunas:
		var x0 := lerpf(-meia_largura, meia_largura, float(c) / colunas)
		var x1 := lerpf(-meia_largura, meia_largura, float(c + 1) / colunas)
		var h0 := _alto_da_coluna(c, colunas)
		var h1 := _alto_da_coluna(c + 1, colunas)
		for i in perfil.size() - 1:
			var p: Vector2 = perfil[i]
			var q: Vector2 = perfil[i + 1]
			var cor := Color(0.16, 0.62, 0.2).lerp(Color(0.5, 1.0, 0.35), clampf(p.y / 2.3, 0.0, 1.0))
			if i == 3 or i == 4:
				cor = Color(0.92, 1.0, 0.86)
			var d := q - p
			m.quad(Vector3(x0, p.y * h0, p.x), Vector3(x1, p.y * h1, p.x), Vector3(x1, q.y * h1, q.x), Vector3(x0, q.y * h0, q.x),
				cor.darkened(0.06 * (c % 2)), Vector3(0, d.x, -d.y))
	var corpo := MeshInstance3D.new()
	corpo.mesh = m.construir(Materiais.cenario())
	corpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_visual.add_child(corpo)
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.5, 1.0, 0.35)
	luz.omni_range = 14.0
	luz.light_energy = 1.6
	luz.position = Vector3(0, 2.6, 1.5)
	luz.shadow_enabled = false
	_visual.add_child(luz)
	_espuma = CPUParticles3D.new()
	_espuma.amount = 70
	_espuma.lifetime = 0.8
	_espuma.emitting = false
	_espuma.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_espuma.emission_box_extents = Vector3(meia_largura, 0.4, 0.8)
	_espuma.direction = Vector3(0, 1, 0.6)
	_espuma.spread = 30.0
	_espuma.initial_velocity_min = 2.0
	_espuma.initial_velocity_max = 5.0
	_espuma.gravity = Vector3(0, -9, 0)
	_espuma.color = Color(0.8, 1.0, 0.65)
	_espuma.mesh = Materiais.malha_particula(0.28)
	_espuma.position = Vector3(0, 1.8, 0.8)
	_espuma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_visual.add_child(_espuma)


func _alto_da_coluna(c: int, colunas: int) -> float:
	var ponta := minf(c, colunas - c) / 2.0
	return minf(0.35 + ponta * 0.65, 1.0) * (0.92 + 0.12 * sin(c * 2.1))


## Poste com luz amarela giratória (gira só no aviso e durante a onda).
func adicionar_luz(posicao: Vector3) -> void:
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3.ZERO, 0.07, 3.0, 5, Color(0.35, 0.36, 0.38))
	m.cilindro(Vector3(0, 3.0, 0), 0.2, 0.1, 7, Color(0.2, 0.2, 0.22))
	var poste := MeshInstance3D.new()
	poste.mesh = m.construir(Materiais.cenario())
	add_child(poste)
	poste.position = posicao
	var giro := Node3D.new()
	giro.position = Vector3(0, 3.22, 0)
	poste.add_child(giro)
	var b := MalhaLowPoly.new()
	b.cilindro(Vector3(0, -0.12, 0), 0.15, 0.26, 7, Color.WHITE)
	var lampada := MeshInstance3D.new()
	lampada.mesh = b.construir(Materiais.brilhante(Color(1.0, 0.72, 0.1), 3.5))
	giro.add_child(lampada)
	var facho := SpotLight3D.new()
	facho.light_color = Color(1.0, 0.75, 0.15)
	facho.spot_range = 13.0
	facho.spot_angle = 32.0
	facho.light_energy = 5.0
	facho.shadow_enabled = false
	giro.add_child(facho)
	giro.visible = false
	_luzes.append(giro)


## A próxima onda parte daqui a `segundos` (o aviso começa AVISO antes).
func agendar(segundos: float) -> void:
	if not passando:
		_espera = segundos
		_avisou = false


func em_aviso() -> bool:
	return not passando and _espera <= AVISO


func altura_do_chao(em_z: float) -> float:
	return -fundo * clampf(1.0 - em_z / maxf(piscina, 0.1), 0.0, 1.0)


func _physics_process(delta: float) -> void:
	if not passando:
		if _espera > AVISO and _chefe_na_arena():
			return  # Na briga com o chefe final a máquina espera (ele traz a própria onda).
		_espera -= delta
		if _espera <= AVISO and not _avisou:
			_avisar()
		if em_aviso():
			_girar_luzes(delta)
		if _espera <= 0.0:
			_soltar()
		return
	_girar_luzes(delta)
	z += VELOCIDADE * delta
	var some := clampf((comprimento - z) / 6.0, 0.05, 1.0)
	_visual.position = Vector3(0, altura_do_chao(z), z)
	_visual.scale = Vector3(1.0, some * clampf(z / 5.0, 0.15, 1.0), 1.0)
	_tique -= delta
	if _tique <= 0.0:
		_tique = 0.12
		_arrastar_zumbis()
	_cuidar_do_jogador(delta)
	if z >= comprimento:
		_acabar()


func _chefe_na_arena() -> bool:
	var chefes := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_CHEFES) as GerenciadorDeChefes
	return chefes != null and chefes.chefe_final_vivo()


func _avisar() -> void:
	_avisou = true
	EfeitosVisuais.telegrafo_retangulo(to_global(Vector3(0, 0.03, piscina)), global_basis.z, comprimento - piscina, meia_largura * 2.0,
		AVISO + comprimento / VELOCIDADE, Color(1.0, 0.75, 0.1, 0.55))
	for luz in _luzes:
		luz.visible = true
	var j := _achar_jogador()
	if j and _perto(j.global_position, 30.0):
		Audio.tocar("sirene", -5.0, 0.0, 0.8)
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "ONDA VERDE!", {"duracao": 1.8})
		if Salvamento.contar_dica("onda_verde") <= 2:
			Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "Pule na hora em que ela chega: dá para surfar.", {})


func _perto(ponto: Vector3, folga: float) -> bool:
	var l := to_local(ponto)
	return absf(l.x) < meia_largura + folga and l.z > -folga and l.z < comprimento + folga


func _girar_luzes(delta: float) -> void:
	for luz in _luzes:
		luz.rotation.y += delta * 7.0


func _soltar() -> void:
	passando = true
	z = 0.0
	_molhou = false
	_pontos_da_onda = 0
	_visual.visible = true
	_espuma.emitting = true
	var j := _achar_jogador()
	if j and _perto(j.global_position, 30.0):
		Audio.tocar("chefe_pancada", -6.0, 0.05, 0.5)
		Eventos.tremer_camera.emit(0.25)


func _acabar() -> void:
	if surfando:
		_sair_da_onda()
	passando = false
	_avisou = false
	_espera = randf_range(INTERVALO.x, INTERVALO.y)
	_visual.visible = false
	_espuma.emitting = false
	for luz in _luzes:
		luz.visible = false


func _achar_jogador() -> Jogador:
	if not is_instance_valid(_jogador):
		_jogador = get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	return _jogador


func _arrastar_zumbis() -> void:
	var y := altura_do_chao(z)
	var atras := to_global(Vector3(0, y, z - 30.0))
	var x := -meia_largura + 3.0
	while x < meia_largura:
		SistemaDeDano.aplicar_em_area(get_tree(), to_global(Vector3(x, y + 0.5, z + 0.8)), 3.4, DANO_NOS_ZUMBIS,
			{"tipo": "agua", "classe": 1, "repulsao": 15.0, "origem": atras, "cor": Color(0.5, 1.0, 0.35)})
		x += 5.0


func _cuidar_do_jogador(delta: float) -> void:
	var j := _achar_jogador()
	if j == null or not j.pode_agir():
		surfando = false
		return
	if _na_cerca_da_arena(j):
		surfando = false
		return
	if surfando:
		_surfar(j, delta)
		return
	var l := to_local(j.global_position)
	var alto := l.y - altura_do_chao(l.z)
	if absf(l.x) > meia_largura or l.z < z - 1.8 or l.z > z + 2.0:
		return
	if j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.NO_AR and alto > 0.1 and alto < 3.4:
		_comecar_a_surfar(j)
	elif alto < 0.4 and not _molhou and not (j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND):
		if j.esquivando():
			j.receber_dano(DANO, to_global(Vector3(l.x, l.y, z - 2.0)))
			return
		_molhou = true
		j.receber_dano(DANO, to_global(Vector3(l.x, l.y, z - 2.0)))
		j.velocity = global_basis.z * 11.0 + Vector3.UP * 5.0
		if j.no_skate:
			j.skate._decolar()
		EfeitosVisuais.particulas(j.global_position + Vector3(0, 0.6, 0), Color(0.6, 1.0, 0.4), 20, 5.0, 0.2, 0.7)
		Audio.tocar("cuspe", -4.0, 0.05, 0.6)


## A arena do chefe não deixa a onda levar ninguém embora: ela solta o skatista na cerca.
func _na_cerca_da_arena(j: Jogador) -> bool:
	var arena := get_tree().get_first_node_in_group(Constantes.GRUPO_ARENA) as ArenaDoChefe
	if arena == null or FuncoesAuxiliares.distancia_horizontal(j.global_position + global_basis.z * 2.0, arena.centro) < arena.raio - 1.0:
		return false
	if surfando:
		j.velocity = FuncoesAuxiliares.achatar(arena.centro - j.global_position).normalized() * 8.0 + Vector3.UP * 3.0
	return true


func _comecar_a_surfar(j: Jogador) -> void:
	surfando = true
	_molhou = true
	j.rumo = FuncoesAuxiliares.rumo_da_direcao(global_basis.z)
	j.combos.acrescentar("Surfou a Onda", 800)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "SURFOU!", {})
	Audio.tocar("combo", -2.0, 0.0, 1.2)


## Em cima da crista: A/D levam para os lados e as manobras de ar valem normalmente.
func _surfar(j: Jogador, delta: float) -> void:
	if not j.no_skate or j.skate.estado != ControladorDoSkate.EstadoSkate.NO_AR:
		surfando = false
		return
	var l := to_local(j.global_position)
	var lado := to_global(l + Vector3.RIGHT) - to_global(l)
	var x := clampf(l.x + j.entrada_no_mundo().dot(lado) * 7.0 * delta, -meia_largura + 1.0, meia_largura - 1.0)
	var crista := altura_do_chao(z) + ALTURA * _visual.scale.y
	j.global_position = to_global(Vector3(x, lerpf(l.y, crista, 1.0 - exp(-12.0 * delta)), z + 0.3))
	j.velocity = global_basis.z * VELOCIDADE
	j.skate.tempo_no_ar = 0.1
	_pontos_da_onda += 1
	if _pontos_da_onda % 20 == 0:
		var pontuacao := get_tree().get_first_node_in_group(Constantes.GRUPO_PONTUACAO) as SistemaDePontuacao
		if pontuacao:
			pontuacao.adicionar(120, j.global_position + Vector3(0, 1.6, 0))


func _sair_da_onda() -> void:
	surfando = false
	var j := _achar_jogador()
	if j == null:
		return
	j.velocity = global_basis.z * 15.0 + Vector3.UP * 6.5
	j.skate.ativar_turbo(1.35, 2.5)
