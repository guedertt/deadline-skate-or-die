class_name BaldeGigante
extends PontoDoMundo
## O balde do parquinho: enche de Glub, balança e vira de tempos em tempos. Um círculo no chão
## avisa onde cai. Zumbis embaixo são esmagados pela aguaceira; o skatista no chão leva um tranco,
## mas quem estiver no ar em cima da poça sobe junto com o esguicho.

const CICLO := 19.0
const AVISO := 2.2
const RAIO := 5.5
const ALTURA := 8.0

var _tempo := 6.0
var _avisou := false
var _virou := false
var _eixo: Node3D


func _ready() -> void:
	super()
	var m := MalhaLowPoly.new()
	var amarelo := Color(0.93, 0.74, 0.3)
	for x: float in [-3.4, 3.4]:
		for lado: float in [-1.0, 1.0]:
			m.viga(Vector3(x, 0, lado * 1.8), Vector3(x, ALTURA + 1.0, 0), Vector2(0.3, 0.3), amarelo)
		m.viga(Vector3(x, 3.0, -1.2), Vector3(x, 3.0, 1.2), Vector2(0.18, 0.18), Color(0.92, 0.5, 0.4))
		colisao(Vector3(x, 1.5, 0), Vector3(0.5, 3.0, 3.6))
	m.viga(Vector3(-3.6, ALTURA + 1.0, 0), Vector3(3.6, ALTURA + 1.0, 0), Vector2(0.3, 0.3), Color(0.92, 0.5, 0.4))
	add_child(instancia_de(m))
	_eixo = Node3D.new()
	_eixo.position = Vector3(0, ALTURA + 1.0, 0)
	add_child(_eixo)
	var b := MalhaLowPoly.new()
	var azul := Color(0.42, 0.7, 0.76)
	b.cilindro(Vector3(0, -3.0, 0), 1.35, 2.7, 10, azul, Vector3.ZERO, 1.95)
	b.cilindro(Vector3(0, -0.5, 0), 2.02, 0.24, 10, Color(0.95, 0.92, 0.82))
	b.cilindro(Vector3(0, -0.26, 0), 1.8, 0.03, 10, Color(0.4, 0.95, 0.3))
	b.caixa(Vector3(0, -1.7, 1.72), Vector3(1.5, 0.7, 0.1), Color(0.95, 0.92, 0.82), Vector3(-12, 0, 0))
	_eixo.add_child(instancia_de(b))
	var placa := placa_pichada("GLUB!", 90, Color(0.2, 0.6, 0.2), true)
	placa.position = Vector3(0, -1.7, 1.8)
	placa.rotation.x = deg_to_rad(-12.0)
	_eixo.add_child(placa)


func cor_no_mapa() -> Color:
	return COR_LANCADOR


func virar_em(segundos: float) -> void:
	_tempo = CICLO - segundos
	_avisou = false
	_virou = false


func _physics_process(delta: float) -> void:
	_tempo += delta
	var falta := CICLO - _tempo
	if falta < AVISO and not _avisou:
		_avisou = true
		if distancia_ao_jogador() < 60.0:
			EfeitosVisuais.telegrafo_circulo(global_position, RAIO, AVISO, Color(0.5, 1.0, 0.3, 0.75))
	if falta < AVISO and falta > 0.25:
		_eixo.rotation.x = sin(_tempo * 9.0) * 0.12
	elif falta <= 0.25 and not _virou:
		_virou = true
		var t := create_tween()
		t.tween_property(_eixo, "rotation:x", deg_to_rad(150.0), 0.35).set_trans(Tween.TRANS_BACK)
		t.tween_interval(0.9)
		t.tween_property(_eixo, "rotation:x", 0.0, 1.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if falta <= 0.0:
		_tempo = 0.0
		_avisou = false
		_virou = false
		_despejar()


func _despejar() -> void:
	SistemaDeDano.aplicar_em_area(get_tree(), global_position + Vector3(0, 0.5, 0), RAIO, 110.0 * Corrida.multiplicador_do_ciclo(),
		{"tipo": "agua", "classe": 2, "repulsao": 12.0, "origem": global_position, "cor": Color(0.5, 1.0, 0.35)})
	if distancia_ao_jogador() > 60.0:
		return
	EfeitosVisuais.particulas(global_position + Vector3(0, 1.0, 0), Color(0.55, 1.0, 0.35), 50, 9.0, 0.35, 0.9, 14.0)
	EfeitosVisuais.onda_de_impacto(global_position, RAIO * 1.2, Color(0.5, 1.0, 0.35), 0.5, 2.0)
	Audio.tocar_em("cuspe", global_position, 0.0, 0.05)
	Eventos.tremer_camera.emit(0.2)
	var j := jogador()
	if j == null or not j.pode_agir() or FuncoesAuxiliares.distancia_horizontal(j.global_position, global_position) > RAIO:
		return
	if j.esta_no_ar():
		j.velocity.y = 14.0
		recompensar(400, 4.0)
		EfeitosVisuais.texto_flutuante(j.global_position + Vector3(0, 1.8, 0), "BANHO DE GLUB!", Color(0.6, 1.0, 0.4), 28)
	elif j.global_position.y < global_position.y + 1.5 and j.receber_dano(8.0, global_position):
		var fora := FuncoesAuxiliares.achatar(j.global_position - global_position).normalized()
		j.velocity = fora * 9.0 + Vector3.UP * 3.0
