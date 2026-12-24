class_name PortaoDoSufoco
extends PontoDoMundo
## Saída do Sufoco: um pedaço do alambrado da arena que sobe com o portão aberto e um letreiro.
## Encostar e segurar a tecla de interagir por um segundo encerra a fase com tudo que foi ganho,
## mas sem contar como amanhecer.

signal saiu

const TEMPO_SEGURANDO := 1.0
const ALCANCE := 3.4
const ALTURA := 3.2
const SUBIDA := 0.9

var segurando := 0.0
var usado := false
## Latinhas do Sufoco que saem com o jogador agora.
var quanto_leva := Callable()
var _conta: Array[Label3D] = []
var _mostrado := -1
var _tempo := 0.0
var _visual: Node3D
var _barra: MeshInstance3D
var _folhas: Array[Node3D] = []


func _ready() -> void:
	super._ready()
	_visual = Node3D.new()
	add_child(_visual)
	var metal := Color(0.42, 0.44, 0.46)
	var m := MalhaLowPoly.new()
	for x: float in [-1.9, 1.9]:
		m.cilindro(Vector3(x, 0, 0), 0.12, ALTURA + 0.5, 6, metal.darkened(0.2))
		m.cilindro(Vector3(x + signf(x) * 0.7, 0, 0.1), 0.42, 0.5, 8, Color(0.1, 0.1, 0.1))
	m.viga(Vector3(-1.9, ALTURA + 0.4, 0), Vector3(1.9, ALTURA + 0.4, 0), Vector2(0.14, 0.14), metal)
	# Chapa torta do letreiro, com parafusos.
	m.caixa(Vector3(0, ALTURA + 1.05, 0), Vector3(3.1, 0.95, 0.08), Color(0.2, 0.42, 0.16), Vector3(0, 0, -2.5))
	for x: float in [-1.4, 1.4]:
		for y: float in [0.72, 1.38]:
			m.cilindro(Vector3(x, ALTURA + y - x * 0.04, 0.04), 0.05, 0.04, 6, metal, Vector3(90, 0, 0))
	_visual.add_child(PontoDoMundo.instancia_de(m))
	# As duas folhas do alambrado, abertas para fora.
	for lado: float in [-1.0, 1.0]:
		var folha := Node3D.new()
		folha.position = Vector3(1.8 * lado, 0, 0)
		var f := MalhaLowPoly.new()
		for y: float in [0.15, 1.5, 2.9]:
			f.viga(Vector3.ZERO + Vector3(0, y, 0), Vector3(-1.7 * lado, y, 0), Vector2(0.06, 0.06), metal)
		for i in 8:
			var x := -1.7 * lado * i / 7.0
			f.viga(Vector3(x, 0.15, 0), Vector3(x, 2.9, 0), Vector2(0.025, 0.025), metal.darkened(0.25))
		folha.add_child(PontoDoMundo.instancia_de(f))
		_visual.add_child(folha)
		_folhas.append(folha)
	var letreiro := PontoDoMundo.placa_a_mao("SAÍDA", 84, Constantes.COR_PAPEL, true)
	letreiro.position = Vector3(0, ALTURA + 1.05, 0.06)
	letreiro.rotation.z = deg_to_rad(-2.5)
	letreiro.double_sided = false
	_visual.add_child(letreiro)
	var verso := PontoDoMundo.placa_a_mao("SAÍDA", 84, Constantes.COR_PAPEL, true)
	verso.position = Vector3(0, ALTURA + 1.05, -0.06)
	verso.rotation = Vector3(0, PI, deg_to_rad(2.5))
	verso.double_sided = false
	_visual.add_child(verso)
	# Embaixo do letreiro, riscado numa tábua: quanto se leva saindo agora.
	var tabua := MalhaLowPoly.new()
	tabua.caixa(Vector3(0, ALTURA + 0.22, 0), Vector3(2.7, 0.46, 0.07), Color(0.62, 0.45, 0.28), Vector3(0, 0, 1.5))
	_visual.add_child(PontoDoMundo.instancia_de(tabua))
	for lado: float in [1.0, -1.0]:
		var conta := PontoDoMundo.placa_a_mao("0 LATINHAS", 46, Constantes.COR_PRETO, true)
		conta.position = Vector3(0, ALTURA + 0.22, 0.05 * lado)
		conta.rotation = Vector3(0, 0.0 if lado > 0.0 else PI, deg_to_rad(1.5 * lado))
		conta.double_sided = false
		_visual.add_child(conta)
		_conta.append(conta)
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.55, 1.0, 0.45)
	luz.omni_range = 9.0
	luz.light_energy = 2.0
	luz.shadow_enabled = false
	luz.position = Vector3(0, 2.4, 0.8)
	_visual.add_child(luz)
	# Barra de segurar: enche no chão do vão.
	_barra = MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(3.2, 0.06, 0.35)
	_barra.mesh = caixa
	_barra.material_override = Materiais.brilhante(Constantes.COR_VERDE_ACIDO, 1.5)
	_barra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_barra.visible = false
	_visual.add_child(_barra)
	_visual.position.y = -ALTURA - 2.0
	Audio.tocar("impacto_forte", -4.0, 0.0, 0.7)


func pode_interagir() -> bool:
	return not usado and distancia_ao_jogador() < ALCANCE


func texto_interacao() -> String:
	return "SEGURE PARA SAIR COM %d LATINHAS" % maxi(_mostrado, 0)


func cor_no_mapa() -> Color:
	return Constantes.COR_VERDE_ACIDO


func _physics_process(delta: float) -> void:
	_tempo += delta
	_visual.position.y = lerpf(-ALTURA - 2.0, 0.0, clampf(_tempo / SUBIDA, 0.0, 1.0))
	var abertura := clampf((_tempo - SUBIDA) / 0.6, 0.0, 1.0)
	_folhas[0].rotation.y = deg_to_rad(105.0) * abertura
	_folhas[1].rotation.y = deg_to_rad(-105.0) * abertura
	var agora := int(quanto_leva.call()) if quanto_leva.is_valid() else 0
	if agora != _mostrado:
		_mostrado = agora
		for conta in _conta:
			conta.text = "%s LATINHAS" % FuncoesAuxiliares.formatar_numero(agora)
	var j := jogador()
	if usado or j == null or not j.pode_agir():
		return
	if pode_interagir() and abertura >= 1.0 and Input.is_action_pressed("interagir"):
		segurando = minf(segurando + delta, TEMPO_SEGURANDO)
	else:
		segurando = maxf(segurando - delta * 2.0, 0.0)
	_barra.visible = segurando > 0.0
	_barra.scale.x = maxf(segurando / TEMPO_SEGURANDO, 0.01)
	if segurando >= TEMPO_SEGURANDO:
		usado = true
		Audio.tocar("compra", 0.0, 0.0, 0.8)
		saiu.emit()
