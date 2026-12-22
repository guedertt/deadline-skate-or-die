class_name Quebraveis
extends Node3D
## Coisas pequenas que quebram ao passar por cima (caixotes, sacos, vasos, cones...), às dezenas por
## fase. Cada tipo é um MultiMesh só; um único nó procura por perto do skatista numa grade e os
## estilhaços saem de um grupo fixo de emissores. Os grandes, com efeito próprio, são Destrutivel.

const CASA := 5.0
const ALCANCE := 1.25
const VELOCIDADE := 4.5
const PONTOS := 40
const EMISSORES := 8

## Nome → {"malha", "cor", "som", "tom", "itens": Array[Transform3D], "multi"}.
var tipos: Dictionary = {}
var quebrados := 0
var _grade: Dictionary = {}
var _emissores: Array[CPUParticles3D] = []
var _proximo := 0
var _jogador: Jogador


func tipo(nome: String, malha: MalhaLowPoly, cor: Color, som := "impacto", tom := 1.3) -> void:
	tipos[nome] = {"malha": malha, "cor": cor, "som": som, "tom": tom, "itens": []}


func por(nome: String, posicao: Vector3, rotacao_y := 0.0, escala := 1.0) -> void:
	var itens: Array = tipos[nome]["itens"]
	var casa := _casa(posicao)
	if not _grade.has(casa):
		_grade[casa] = []
	_grade[casa].append([nome, itens.size(), posicao])
	itens.append(Transform3D(Basis(Vector3.UP, deg_to_rad(rotacao_y)).scaled(Vector3.ONE * escala), posicao))


func quantidade() -> int:
	var soma := 0
	for t: Dictionary in tipos.values():
		soma += (t["itens"] as Array).size()
	return soma


func pontos() -> PackedVector3Array:
	var lista := PackedVector3Array()
	for t: Dictionary in tipos.values():
		for i: Transform3D in t["itens"]:
			lista.append(i.origin)
	return lista


func _ready() -> void:
	for nome: String in tipos:
		var t: Dictionary = tipos[nome]
		var itens: Array = t["itens"]
		if itens.is_empty():
			continue
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = (t["malha"] as MalhaLowPoly).construir(Materiais.cenario())
		multi.instance_count = itens.size()
		for i in itens.size():
			multi.set_instance_transform(i, itens[i])
		var no := MultiMeshInstance3D.new()
		no.name = "Quebra_" + nome
		no.multimesh = multi
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(no)
		t["multi"] = multi
	for i in EMISSORES:
		_emissores.append(_novo_emissor())
	Eventos.manobra_executada.connect(_ao_manobrar)
	Eventos.golpe_executado.connect(func(_g: DadosDoGolpe, _a: int, _s: int) -> void: _quebrar_em_volta(2.4))


func _novo_emissor() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.8
	var caco := BoxMesh.new()
	caco.size = Vector3(0.22, 0.05, 0.15)
	caco.material = Materiais.malha_particula(0.1).material
	p.mesh = caco
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 7.5
	p.gravity = Vector3(0, -17, 0)
	p.angular_velocity_min = -500.0
	p.angular_velocity_max = 500.0
	p.particle_flag_rotate_y = true
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.7
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


func _casa(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CASA), floori(p.z / CASA))


func _ao_manobrar(manobra: DadosDaManobra, _dano: float, _pontos: int, _critico: bool) -> void:
	if manobra and manobra.classe >= 1:
		_quebrar_em_volta(3.0 + manobra.classe * 0.4)


func _physics_process(_delta: float) -> void:
	if _jogador == null or not is_instance_valid(_jogador):
		_jogador = get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
		return
	if _jogador.pode_agir() and _jogador.velocidade_horizontal() >= (VELOCIDADE if _jogador.no_skate else 5.5):
		_quebrar_em_volta(ALCANCE)


func _quebrar_em_volta(raio: float) -> void:
	if _jogador == null or not is_instance_valid(_jogador):
		return
	var p := _jogador.global_position
	var de := _casa(p - Vector3(raio, 0, raio))
	var ate := _casa(p + Vector3(raio, 0, raio))
	for x in range(de.x, ate.x + 1):
		for z in range(de.y, ate.y + 1):
			var lista: Array = _grade.get(Vector2i(x, z), [])
			for i in range(lista.size() - 1, -1, -1):
				var onde: Vector3 = lista[i][2]
				if absf(onde.y - p.y) < 2.0 and Vector2(onde.x - p.x, onde.z - p.z).length() < raio:
					var item: Array = lista[i]
					lista.remove_at(i)
					_quebrar(item[0], item[1], onde)


func _quebrar(nome: String, indice: int, onde: Vector3) -> void:
	var t: Dictionary = tipos[nome]
	(t["multi"] as MultiMesh).set_instance_transform(indice, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -50, 0)))
	quebrados += 1
	var p := _emissores[_proximo]
	_proximo = (_proximo + 1) % EMISSORES
	p.global_position = onde + Vector3(0, 0.4, 0)
	p.color = t["cor"]
	p.restart()
	Audio.tocar(t["som"], -8.0, 0.15, t["tom"])
	var pontuacao := get_tree().get_first_node_in_group(Constantes.GRUPO_PONTUACAO) as SistemaDePontuacao
	if pontuacao:
		pontuacao.adicionar(PONTOS, onde + Vector3(0, 1.4, 0))
	var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
	if recompensas and quebrados % 6 == 0:
		recompensas.soltar("latinha", onde, 1.0 + floorf(Corrida.ciclo * 0.5))
