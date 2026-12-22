class_name Acontecimentos
extends Node3D
## Coisas que acontecem sozinhas na fase, uma a cada 20–40 s, de preferência perto do skatista:
##  - TOMBA: balança, avisa no chão, cai e machuca quem estiver embaixo (pilha, placa, poste). Volta
##    ao lugar quando ninguém está olhando.
##  - JATO: círculo no chão e um jato de fogo, vapor ou faísca (forno, cano, painel).
##  - ALARME: luz piscando e barulho; pode chamar os zumbis em volta (carro, sirene, som da festa).
##  - REVOADA: bando que levanta voo e some (pombos, jornais, roupas do varal, mosquitos).
##  - VAIVEM: peça que gira ou bate no eixo (portão, catraca, letreiro solto, ventilador).
##  - CORRE: peça que sai andando e volta (boia, carrinho, vagoneta); quem encosta leva um tranco.
##  - AFUNDA: placa de chão que cede uns centímetros e volta.
## Tudo que dá dano avisa antes, com o mesmo desenho no chão dos golpes dos chefes.

enum Tipo { TOMBA, JATO, ALARME, REVOADA, VAIVEM, CORRE, AFUNDA }

const INTERVALO := Vector2(20.0, 40.0)
const PRIMEIRO := 12.0
const AVISO := 1.5
const PERTO := Vector2(6.0, 75.0)

## Desligado nos testes que contam zumbis ou vida.
static var ativos := true

## Cada um: {"nome", "tipo", "no", "cor", "som", "dano", "raio", "alcance", "chama"}.
var lista: Array[Dictionary] = []
var ultimo := ""
var total := 0
var _espera := PRIMEIRO
var _recentes: Array[String] = []


func adicionar(nome: String, tipo: Tipo, posicao: Vector3, rotacao_y: float, malha: MalhaLowPoly, opcoes := {}) -> Dictionary:
	var no := Node3D.new()
	no.name = nome.to_pascal_case()
	no.position = posicao
	no.rotation.y = deg_to_rad(rotacao_y)
	add_child(no)
	if malha and not malha.esta_vazia():
		var visual := PontoDoMundo.instancia_de(malha)
		visual.visibility_range_end = 110.0
		no.add_child(visual)
	var novo := {"nome": nome, "tipo": tipo, "no": no, "cor": Color(1.0, 0.5, 0.15), "som": "impacto_forte", "tom": 1.0,
		"dano": 0.0, "raio": 2.5, "alcance": 4.0, "chama": false, "origem": no.transform, "ocupado": false}
	novo.merge(opcoes, true)
	lista.append(novo)
	return novo


func _process(delta: float) -> void:
	if not ativos:
		return
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = randf_range(INTERVALO.x, INTERVALO.y)
	var escolhido := escolher()
	if not escolhido.is_empty():
		disparar(escolhido)


func escolher() -> Dictionary:
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if j == null or not j.pode_agir():
		return {}
	var melhor := {}
	var nota := INF
	for a in lista:
		if a["ocupado"]:
			continue
		var d := FuncoesAuxiliares.distancia_horizontal((a["no"] as Node3D).global_position, j.global_position)
		if d < PERTO.x or d > PERTO.y:
			continue
		var n := d + randf() * 25.0 + (80.0 if _recentes.has(a["nome"]) else 0.0)
		if n < nota:
			nota = n
			melhor = a
	return melhor


func disparar(a: Dictionary) -> void:
	ultimo = a["nome"]
	total += 1
	_recentes.append(ultimo)
	if _recentes.size() > 2:
		_recentes.pop_front()
	a["ocupado"] = true
	match a["tipo"]:
		Tipo.TOMBA:
			_tombar(a)
		Tipo.JATO:
			_jato(a)
		Tipo.ALARME:
			_alarme(a)
		Tipo.REVOADA:
			_revoada(a)
		Tipo.VAIVEM:
			_vaivem(a)
		Tipo.CORRE:
			_correr(a)
		Tipo.AFUNDA:
			_afundar(a)


func _liberar(a: Dictionary) -> void:
	a["ocupado"] = false


func _ferir(a: Dictionary, onde: Vector3, raio: float) -> void:
	var dano: float = a["dano"]
	if dano <= 0.0:
		return
	SistemaDeDano.aplicar_em_area(get_tree(), onde + Vector3(0, 0.5, 0), raio, dano * 6.0 * Corrida.multiplicador_do_ciclo(),
		{"tipo": "especial", "classe": 2, "repulsao": 9.0, "origem": onde, "cor": a["cor"]})
	SistemaDeDano.ferir_jogador_em_area(get_tree(), onde + Vector3(0, 0.5, 0), raio, dano)


func _tombar(a: Dictionary) -> void:
	var no: Node3D = a["no"]
	var frente := FuncoesAuxiliares.achatar(no.global_basis.z).normalized()
	var alcance: float = a["alcance"]
	EfeitosVisuais.telegrafo_retangulo(no.global_position, frente, alcance, a["raio"] * 2.0, AVISO)
	Audio.tocar_em("derrapada", no.global_position, -6.0, 0.1)
	var origem: Transform3D = a["origem"]
	var t := create_tween()
	t.tween_method(func(v: float) -> void: no.transform = origem * Transform3D(Basis(Vector3.RIGHT, sin(v * 30.0) * 0.05 * v), Vector3.ZERO), 0.0, 1.0, AVISO)
	t.tween_method(func(v: float) -> void: no.transform = origem * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(86.0) * v), Vector3.ZERO), 0.0, 1.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		for i in 3:
			_ferir(a, no.global_position + frente * alcance * (0.2 + i * 0.3), a["raio"])
		EfeitosVisuais.poeira(no.global_position + frente * alcance * 0.6, 16)
		Eventos.tremer_camera.emit(0.2)
		Audio.tocar_em(a["som"], no.global_position, 0.0, 0.1))
	t.tween_interval(18.0)
	t.tween_property(no, "transform", origem, 1.2).set_trans(Tween.TRANS_CUBIC)
	t.tween_callback(_liberar.bind(a))


func _jato(a: Dictionary) -> void:
	var no: Node3D = a["no"]
	var alvo := no.global_position + FuncoesAuxiliares.achatar(no.global_basis.z).normalized() * float(a["alcance"])
	if a["dano"] > 0.0:
		EfeitosVisuais.telegrafo_circulo(alvo, a["raio"], AVISO, Color(a["cor"] as Color, 0.8))
	Audio.tocar_em("cuspe", no.global_position, -6.0, 0.05)
	var t := create_tween()
	t.tween_interval(AVISO)
	for i in 5:
		t.tween_callback(func() -> void:
			EfeitosVisuais.particulas(no.global_position.lerp(alvo, 0.25 + i * 0.18) + Vector3(0, 0.8, 0), a["cor"], 14, 5.0, 0.32, 0.6, -2.0, true)
			if i % 2 == 0:
				_ferir(a, alvo, a["raio"])
			if i == 0:
				Audio.tocar_em(a["som"], no.global_position, -2.0, 0.1))
		t.tween_interval(0.22)
	t.tween_callback(_liberar.bind(a))


func _alarme(a: Dictionary) -> void:
	var no: Node3D = a["no"]
	var luz := OmniLight3D.new()
	luz.light_color = a["cor"]
	luz.omni_range = 9.0
	luz.light_energy = 0.0
	luz.shadow_enabled = false
	luz.position = Vector3(0, 2.2, 0.8)
	no.add_child(luz)
	var t := create_tween()
	var suave := Configuracoes.reduzir_efeitos
	for i in 7:
		t.tween_callback(func() -> void: Audio.tocar_em(a["som"], no.global_position, -4.0, 0.0))
		t.tween_property(luz, "light_energy", 1.2 if suave else 3.5, 0.45 if suave else 0.15)
		t.tween_property(luz, "light_energy", 0.8 if suave else 0.0, 0.45)
	if a["chama"]:
		var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
		if gerenciador:
			gerenciador.alertar_proximos(no.global_position, 32.0)
	t.tween_callback(luz.queue_free)
	t.tween_callback(_liberar.bind(a))


func _revoada(a: Dictionary) -> void:
	var no: Node3D = a["no"]
	Audio.tocar_em(a["som"], no.global_position, -4.0, 0.15)
	var bando: Array[Node] = no.get_children()
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.8
	p.amount = 22
	p.lifetime = 3.4
	var asa := QuadMesh.new()
	asa.size = Vector2(0.55, 0.3)
	var material := Materiais.malha_particula(0.1).material.duplicate() as StandardMaterial3D
	material.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	asa.material = material
	p.mesh = asa
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(2.2, 0.4, 2.2)
	p.direction = Vector3(0.5, 1, 0.3)
	p.spread = 30.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 9.0
	p.gravity = a.get("vento", Vector3(1.5, 1.5, 0.8))
	p.angular_velocity_min = -260.0
	p.angular_velocity_max = 260.0
	p.particle_flag_rotate_y = true
	p.color = a["cor"]
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	for b in bando:
		(b as Node3D).visible = false
	var t := create_tween()
	t.tween_interval(25.0)
	t.tween_callback(func() -> void:
		for b in bando:
			if is_instance_valid(b):
				(b as Node3D).visible = true
		_liberar(a))


func _vaivem(a: Dictionary) -> void:
	var no: Node3D = a["no"]
	var origem: Transform3D = a["origem"]
	var eixo: Vector3 = a.get("eixo", Vector3.UP)
	var graus: float = a.get("graus", 70.0)
	var t := create_tween()
	for i in 4:
		var forca := graus * (1.0 - i * 0.2)
		t.tween_method(func(v: float) -> void: no.transform = origem * Transform3D(Basis(eixo, deg_to_rad(v)), Vector3.ZERO), 0.0, forca, 0.45).set_trans(Tween.TRANS_SINE)
		t.tween_method(func(v: float) -> void: no.transform = origem * Transform3D(Basis(eixo, deg_to_rad(v)), Vector3.ZERO), forca, 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(func() -> void: Audio.tocar_em(a["som"], no.global_position, -6.0 - i * 3.0, 0.1))
	t.tween_callback(_liberar.bind(a))


func _correr(a: Dictionary) -> void:
	var no: Node3D = a["no"]
	var origem: Transform3D = a["origem"]
	var alcance: float = a["alcance"]
	var frente := FuncoesAuxiliares.achatar(no.global_basis.z).normalized()
	EfeitosVisuais.telegrafo_retangulo(no.global_position, frente, alcance, a["raio"] * 2.0, AVISO, Color(1.0, 0.75, 0.15, 0.7))
	Audio.tocar_em("derrapada", no.global_position, -5.0, 0.1)
	var t := create_tween()
	t.tween_interval(AVISO)
	var andar := func(v: float) -> void:
		no.transform = origem.translated_local(Vector3(0, absf(sin(v * 18.0)) * 0.12, v * alcance))
	t.tween_method(andar, 0.0, 1.0, alcance / 9.0)
	for i in 4:
		t.parallel().tween_callback(func() -> void: _ferir(a, no.global_position, a["raio"])).set_delay(alcance / 9.0 * (i + 0.5) / 4.0)
	t.tween_callback(func() -> void: Audio.tocar_em(a["som"], no.global_position, -4.0, 0.1))
	t.tween_interval(6.0)
	t.tween_method(andar, 1.0, 0.0, alcance / 3.0)
	t.tween_callback(_liberar.bind(a))


func _afundar(a: Dictionary) -> void:
	var no: Node3D = a["no"]
	EfeitosVisuais.poeira(no.global_position, 18)
	Eventos.tremer_camera.emit(0.25)
	Audio.tocar_em(a["som"], no.global_position, -2.0, 0.1)
	var origem: Transform3D = a["origem"]
	var t := create_tween()
	t.tween_property(no, "position:y", origem.origin.y - 0.16, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_interval(12.0)
	t.tween_property(no, "position:y", origem.origin.y, 3.0)
	t.tween_callback(_liberar.bind(a))
