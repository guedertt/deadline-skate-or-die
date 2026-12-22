class_name LinhaDeFio
extends PontoDoMundo
## Linha de grind longa e alta: um fio esticado no meio da rua (como o fio de bonde), preso a
## cabos atravessados entre dois pares de postes nas calçadas. Só se alcança com um lançador
## (colchão, bueiro) ou vindo de um telhado. No fio elétrico (Metrô e Usina) o grind dá choque
## nos zumbis embaixo.

## Comprimento do fio (ao longo do eixo Z local) e altura.
@export var comprimento := 18.0
@export var altura := 4.6
## Distância dos postes até o fio (metade da largura da rua + calçada).
@export var afastamento := 5.6
@export var eletrico := false

var trilho: Trilho
var _pulso := 0.0


func _ready() -> void:
	super()
	var m := MalhaLowPoly.new()
	var madeira := Color(0.36, 0.26, 0.18)
	var cabo := Color(0.08, 0.08, 0.09)
	for z: float in [0.0, comprimento]:
		for x: float in [-afastamento, afastamento]:
			m.cilindro(Vector3(x, 0, z), 0.14, altura + 1.4, 6, madeira)
			m.caixa(Vector3(x, altura + 1.1, z), Vector3(0.9, 0.1, 0.1), madeira)
			if eletrico:
				m.caixa(Vector3(x, altura + 0.6, z), Vector3(0.3, 0.4, 0.25), Color(0.25, 0.27, 0.3))
		# Cabo atravessado (com barriga) segurando o fio no meio.
		var passos := 6
		for i in passos:
			var t0 := float(i) / passos
			var t1 := float(i + 1) / passos
			var y0 := altura + 1.05 - sin(t0 * PI) * 0.35
			var y1 := altura + 1.05 - sin(t1 * PI) * 0.35
			m.viga(Vector3(lerpf(-afastamento, afastamento, t0), y0, z), Vector3(lerpf(-afastamento, afastamento, t1), y1, z), Vector2(0.04, 0.04), cabo)
		m.viga(Vector3(0, altura + 0.7, z), Vector3(0, altura, z), Vector2(0.04, 0.04), cabo)
	# O fio grindável e os isoladores.
	m.viga(Vector3(0, altura, 0), Vector3(0, altura, comprimento), Vector2(0.07, 0.07),
		Color(0.85, 0.55, 0.2) if not eletrico else Color(0.3, 0.75, 1.0))
	var isoladores := int(comprimento / 3.0)
	for i in isoladores:
		m.caixa(Vector3(0, altura + 0.06, 1.5 + i * 3.0), Vector3(0.12, 0.12, 0.12), Color(0.85, 0.85, 0.8))
	add_child(instancia_de(m))
	for x: float in [-afastamento, afastamento]:
		for z: float in [0.0, comprimento]:
			colisao(Vector3(x, (altura + 1.4) * 0.5, z), Vector3(0.3, altura + 1.4, 0.3))
	trilho = Trilho.new()
	trilho.name = "Fio"
	trilho.ponto_a = Vector3(0, altura + 0.05, 0.3)
	trilho.ponto_b = Vector3(0, altura + 0.05, comprimento - 0.3)
	trilho.nome_superficie = "Fio elétrico" if eletrico else "Fio"
	add_child(trilho)
	# Se a posição da linha for definida depois de entrar na árvore, o trilho recalcula as pontas.
	trilho.atualizar.call_deferred()
	if eletrico:
		var zumbido := placa_pichada("ALTA TENSÃO", 36, Color(0.4, 0.85, 1.0), true)
		zumbido.position = Vector3(afastamento - 0.2, 2.2, -0.16)
		add_child(zumbido)


func cor_no_mapa() -> Color:
	return COR_LANCADOR


func _physics_process(delta: float) -> void:
	var j := jogador()
	if j == null or not j.no_skate or j.skate.trilho_atual != trilho:
		return
	if not eletrico:
		return
	# Fio elétrico: choque nos zumbis embaixo e faíscas sob as rodas.
	_pulso -= delta
	if _pulso > 0.0:
		return
	_pulso = 0.35
	var abaixo := Vector3(j.global_position.x, global_position.y, j.global_position.z)
	var dano := 14.0 * Corrida.multiplicador_do_ciclo() * j.atributos.mult_dano
	SistemaDeDano.aplicar_em_area(get_tree(), abaixo, 3.2, dano,
		{"tipo": "especial", "classe": 2, "repulsao": 2.0, "origem": abaixo, "cor": Color(0.5, 0.85, 1.0), "atordoamento": 0.4}, 6.0)
	EfeitosVisuais.faiscas(j.global_position, Color(0.5, 0.85, 1.0), 6)
