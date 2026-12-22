class_name Sobrevivente
extends PontoDoMundo
## Sobrevivente encurralado em cima de um carro, pedindo socorro. Chegando perto, os zumbis
## em volta acordam: derrube todos antes do tempo acabar e ele agradece (escolha de melhoria,
## cura e latinhas). Se o tempo acabar, ele vira zumbi (um elite pula do carro).

enum Estado { ESPERANDO, CERCADO, SALVO, PERDIDO }

const RAIO_DE_ALERTA := 14.0
const TEMPO_LIMITE := 45.0
const FALAS_SALVO := ["VALEU, SKATISTA!", "TE DEVO UMA!", "SOBREVIVI POR UM SHAPE!", "AQUI, PEGA ISSO!"]
const FALAS_SOCORRO := ["SOCORRO!", "ME TIRA DAQUI!", "ELES TÃO SUBINDO!", "ALGUÉM?!"]

var estado := Estado.ESPERANDO
var _tempo := 0.0
var _cercando: Array = []
var _modelo: ModeloHumanoide
var _fala: Label3D
var _fala_tempo := 0.0


func _ready() -> void:
	super()
	var m := MalhaLowPoly.new()
	# Carro amassado servindo de ilha (teto a 1,5 m).
	m.caixa(Vector3(0, 0.55, 0), Vector3(1.9, 0.7, 4.2), Color(0.35, 0.36, 0.4))
	m.caixa(Vector3(0, 1.15, -0.2), Vector3(1.7, 0.6, 2.3), Color(0.3, 0.31, 0.35))
	m.caixa(Vector3(0, 1.16, 0.95), Vector3(1.55, 0.5, 0.04), Color(0.12, 0.14, 0.16))
	for x: float in [-0.95, 0.95]:
		for z: float in [-1.4, 1.4]:
			m.cilindro(Vector3(x, 0.3, z), 0.32, 0.22, 8, Color(0.1, 0.1, 0.1), Vector3(0, 0, 90))
	add_child(instancia_de(m))
	colisao(Vector3(0, 0.75, 0), Vector3(1.9, 1.5, 4.2))
	_modelo = ModeloHumanoide.criar(_aparencia())
	_modelo.position = Vector3(0, 1.45, -0.2)
	add_child(_modelo)
	_modelo.tocar(&"negar")
	_fala = placa_pichada("", 40, COR_AJUDA)
	_fala.position = Vector3(0, 3.8, 0)
	add_child(_fala)


func _aparencia() -> Dictionary:
	var a := ModeloHumanoide.aparencia_padrao()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(global_position) + Corrida.indice_fase
	a["corpo"] = "feminino" if rng.randf() < 0.5 else "masculino"
	a["pele"] = [Color(0.92, 0.74, 0.6), Color(0.78, 0.56, 0.42), Color(0.55, 0.38, 0.27), Color(0.36, 0.24, 0.17)][rng.randi() % 4]
	a["camisa"] = Color.from_hsv(rng.randf(), 0.55, 0.75)
	a["calca"] = Color.from_hsv(rng.randf(), 0.35, 0.35)
	a["tipo_manga"] = rng.randi() % 4
	a["sujeira"] = 0.45
	a["acessorios"] = [["bone", "gorro", "fone", "bandana"][rng.randi() % 4]]
	return a


func aparece_no_mapa() -> bool:
	return estado == Estado.ESPERANDO or estado == Estado.CERCADO


func cor_no_mapa() -> Color:
	return COR_AJUDA


func _process(delta: float) -> void:
	_fala_tempo -= delta
	if _fala_tempo <= 0.0 and (estado == Estado.ESPERANDO or estado == Estado.CERCADO):
		_fala_tempo = 3.0
		if distancia_ao_jogador() < 45.0:
			_fala.text = FALAS_SOCORRO[randi() % FALAS_SOCORRO.size()]
	_fala.modulate.a = 1.0 if estado != Estado.PERDIDO else 0.0
	_modelo.rotation.y = lerp_angle(_modelo.rotation.y, _rumo_para_o_jogador(), 4.0 * delta)


func _rumo_para_o_jogador() -> float:
	var j := jogador()
	if j == null:
		return _modelo.rotation.y
	var d := to_local(j.global_position)
	return atan2(d.x, d.z)


func _physics_process(delta: float) -> void:
	match estado:
		Estado.ESPERANDO:
			if distancia_ao_jogador() < RAIO_DE_ALERTA:
				_cercar()
		Estado.CERCADO:
			_tempo -= delta
			var vivos := 0
			for z in _cercando:
				if is_instance_valid(z) and z.esta_vivo():
					vivos += 1
			_fala.text = "SOBRAM %d · %ds" % [vivos, ceili(_tempo)] if _fala_tempo > 1.5 else _fala.text
			if vivos == 0:
				_salvar()
			elif _tempo <= 0.0:
				_perder()


func _cercar() -> void:
	estado = Estado.CERCADO
	_tempo = TEMPO_LIMITE
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE)
	var ondas: SistemaDeOndas = fase.ondas if fase else null
	var quantidade := 6 + Corrida.indice_fase * 2 + Corrida.ciclo * 3
	for i in quantidade:
		var angulo := TAU * i / quantidade
		var ponto := global_position + Vector3(cos(angulo), 0, sin(angulo)) * randf_range(4.0, 7.0)
		var z: Inimigo = ondas.gerar_um(ponto) if ondas else null
		if z:
			_cercando.append(z)
			if z.ia:
				z.ia.alertar()
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "SOBREVIVENTE CERCADO! Limpe a área em %ds" % int(TEMPO_LIMITE), {})
	Audio.tocar("zumbi_gemido", -2.0, 0.1, 0.8)


func _salvar() -> void:
	estado = Estado.SALVO
	_fala.text = FALAS_SALVO[randi() % FALAS_SALVO.size()]
	_fala.modulate = Constantes.COR_VERDE_ACIDO
	_modelo.tocar(&"comemorar")
	recompensar(2000, 30.0)
	soltar("cura", 35.0, 1, 1.0)
	soltar("latinha", 2.0 + Corrida.ciclo, 4, 1.5)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "SOBREVIVENTE SALVO!", {})
	Audio.tocar("estrela", 0.0)
	Salvamento.incrementar("sobreviventes")
	Eventos.sobrevivente_resolvido.emit(true)
	pedir_melhoria("sobrevivente")
	# Depois de agradecer, ele sai correndo de cena.
	var t := create_tween()
	t.tween_interval(3.0)
	t.tween_property(_modelo, "scale", Vector3(0.01, 0.01, 0.01), 0.4)
	t.tween_callback(func(): _fala.text = "")


func _perder() -> void:
	estado = Estado.PERDIDO
	_modelo.visible = false
	Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "Tarde demais... ele virou zumbi.", {})
	Eventos.sobrevivente_resolvido.emit(false)
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE)
	var inimigos: GerenciadorDeInimigos = fase.inimigos if fase else null
	if inimigos:
		var dados := BancoDeDados.inimigo(&"comum")
		inimigos.gerar(dados, global_position + Vector3(0, 0.2, 2.6), true, 1.5, 1.2)
