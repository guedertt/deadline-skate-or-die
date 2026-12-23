class_name LigacaoDoMapa
extends Node3D
## A ligação entre duas ilhas: ponte de tapume, viaduto quebrado, trilho suspenso, tobogã, cano grosso,
## placas soltas de asfalto ou gambiarra de sucata pichada de verde (caminho das pistas bônus).
## Cada tramo é uma peça própria: fechada, só sobram os tocos das pontas com um tapume na frente;
## ao abrir, os tramos sobem do mar e se encaixam.

const LARGURA := 3.8
const VERDE := Color(0.55, 1.0, 0.3)
const ESTILOS := {
	"pista_velha>pizzaria": "tapume", "pizzaria>metro": "viaduto", "metro>glub_park": "trilho",
	"glub_park>usina": "toboga", "usina>marco_zero": "cano", "usina>revanche_do_rei": "placas", "revanche_do_rei>marco_zero": "placas",
}
## Desvio lateral do meio do caminho, em metros.
const CURVAS := {"pista_velha>pizzaria": 2.5, "metro>glub_park": -3.0, "glub_park>usina": 3.5, "usina>marco_zero": -2.0,
	"pista_velha>corrimao_sem_fim": -2.0, "toboga_sem_fim>usina": 2.0}
const DURACAO_DA_MONTAGEM := 2.6

var chave := ""
var estilo := "sucata"
var secreta := false
## Centro do caminho, no mapa.
var pontos := PackedVector3Array()
var aberta := false
var _tramos: Array[Node3D] = []
var _barreiras: Node3D
var _rng := RandomNumberGenerator.new()
var _montagem: Tween


func montar(caminho: Array, de: Vector3, ate: Vector3) -> void:
	chave = MapaDaCorrida.chave_do_caminho(caminho)
	name = chave.replace(">", "_para_")
	secreta = caminho[2] != "normal"
	estilo = ESTILOS.get(chave, "sucata")
	_rng.seed = hash(chave)
	# Entra um pouco nas duas ilhas, para o chão das pontas se sobrepor.
	var plano := Vector3(ate.x - de.x, 0, ate.z - de.z)
	var dir := plano.normalized()
	var a := de - dir * 2.6
	var b := ate + dir * 2.6
	var lado := dir.cross(Vector3.UP) * float(CURVAS.get(chave, 0.0))
	var n := maxi(6, roundi(a.distance_to(b) / 2.1))
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t) + lado * sin(t * PI)
		var s := clampf(inverse_lerp(0.1, 0.9, t), 0.0, 1.0)
		p.y = lerpf(de.y, ate.y, lerpf(s, smoothstep(0.0, 1.0, s), 0.45)) + 0.03
		pontos.append(p)
	for i in n:
		_tramos.append(_tramo(i, n))
	_barreiras = Node3D.new()
	add_child(_barreiras)
	_barreira(2)
	_barreira(n - 2)


func registrar(relevo: RelevoDoMapa) -> void:
	for i in pontos.size() - 1:
		var a := pontos[i]
		var b := pontos[i + 1]
		var plano := Vector2(b.x - a.x, b.z - a.z)
		var base := minf(a.y, b.y) - 0.4
		var sobra := 0.35
		var inclina := (b.y - a.y) / plano.length()
		var dir := Vector3(plano.x, 0, plano.y).normalized()
		relevo.rampa(Vector3(a.x, base, a.z) - dir * sobra, rad_to_deg(atan2(dir.x, dir.z)), LARGURA,
			PackedVector2Array([Vector2(0, a.y - base - inclina * sobra), Vector2(plano.length() + sobra * 2.0, b.y - base + inclina * sobra)]), chave)
	for x: float in _trilhos_laterais():
		var linha := PackedVector3Array()
		for i in range(1, pontos.size() - 1):
			linha.append(_ao_lado(i, x, _altura_do_trilho()))
		relevo.trilho(linha, chave, estilo)
	relevo.fechar(chave, not aberta)


func _trilhos_laterais() -> Array:
	match estilo:
		"trilho":
			return [-1.05, 1.05]
		"toboga", "viaduto", "cano":
			return [-LARGURA * 0.5, LARGURA * 0.5]
	return []


func _altura_do_trilho() -> float:
	return {"trilho": 0.34, "toboga": 0.72, "viaduto": 0.62, "cano": 0.8}.get(estilo, 0.5)


func _ao_lado(i: int, x: float, y: float) -> Vector3:
	var dir := (pontos[mini(i + 1, pontos.size() - 1)] - pontos[maxi(i - 1, 0)])
	dir.y = 0.0
	return pontos[i] + Vector3.UP.cross(dir.normalized()) * x + Vector3(0, y, 0)


# --- Abrir e fechar ------------------------------------------------------------------------------------
## Mostra o estado sem animação: chão e visual sempre juntos. Caminho secreto fechado não aparece nem quebrado.
func definir(aberto: bool, relevo: RelevoDoMapa) -> void:
	aberta = aberto
	relevo.fechar(chave, not aberto)
	_mostrar(aberto)


## Só o visual (a cena da ponte desmonta e remonta o que já está aberto; o chão não depende dela).
func _mostrar(aberto: bool) -> void:
	visible = aberto or not secreta
	_barreiras.visible = not aberto
	for i in _tramos.size():
		var toco := i < 2 or i >= _tramos.size() - 2
		_tramos[i].visible = aberto or toco
		_tramos[i].transform = Transform3D(Basis.IDENTITY, _meio(i))
		if not aberto and toco:
			_tramos[i].rotation = Vector3(_rng.randf_range(-0.1, 0.1), 0, _rng.randf_range(-0.14, 0.14))
			_tramos[i].position.y -= 0.12
		_pintar(_tramos[i], not aberto)


func _pintar(no: Node3D, apagado: bool) -> void:
	for g in no.find_children("*", "GeometryInstance3D", true, false):
		if g is Label3D:
			continue
		if (g as GeometryInstance3D).has_meta("brilho"):
			(g as GeometryInstance3D).visible = not apagado
			continue
		(g as GeometryInstance3D).set_instance_shader_parameter("sem_cor", 1.0 if apagado else 0.0)
		(g as GeometryInstance3D).set_instance_shader_parameter("tinta", IlhaDoMapa.CINZA if apagado else Color.WHITE)


## Antes da cena: a ponte já vale, mas ainda aparece quebrada.
func parecer_quebrada() -> void:
	_mostrar(false)


## Os tramos sobem do mar um a um e se encaixam. É só enfeite: o chão já está aberto.
func montar_na_frente() -> Tween:
	_mostrar(true)
	_montagem = create_tween().set_parallel(true)
	var n := _tramos.size()
	for i in n:
		var no := _tramos[i]
		var fim := no.transform
		var atraso := DURACAO_DA_MONTAGEM * 0.72 * i / n
		no.position.y -= 14.0
		no.rotation = Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(-0.8, 0.8), _rng.randf_range(-1.2, 1.2))
		_montagem.tween_property(no, "position", fim.origin, DURACAO_DA_MONTAGEM * 0.28).set_delay(atraso).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_montagem.tween_property(no, "rotation", Vector3.ZERO, DURACAO_DA_MONTAGEM * 0.28).set_delay(atraso)
		_montagem.tween_callback(Audio.tocar.bind("madeira_aperta" if i % 2 else "impacto", -7.0, 0.15)).set_delay(atraso + DURACAO_DA_MONTAGEM * 0.2)
	_montagem.finished.connect(_mostrar.bind(true))
	return _montagem


func terminar_montagem(relevo: RelevoDoMapa) -> void:
	if _montagem and _montagem.is_valid():
		_montagem.kill()
	definir(true, relevo)


func meio() -> Vector3:
	return pontos[pontos.size() / 2]


# --- Peças ---------------------------------------------------------------------------------------------
func _meio(i: int) -> Vector3:
	return (pontos[i] + pontos[i + 1]) * 0.5


## Barreira de tapume na boca da ligação quebrada, virada para a ilha.
func _barreira(i: int) -> void:
	var dir := (pontos[i + 1] - pontos[i - 1])
	dir.y = 0.0
	var m := MalhaLowPoly.new()
	m.base = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), Vector3.ZERO)
	for j in 6:
		var h := _rng.randf_range(1.1, 1.9)
		m.caixa(Vector3(-1.7 + j * 0.68, h * 0.5, 0), Vector3(0.62, h, 0.08), Color(0.62, 0.46, 0.3).darkened(_rng.randf() * 0.35), Vector3(_rng.randf_range(-5, 5), 0, _rng.randf_range(-7, 7)))
	m.caixa(Vector3(0, 0.95, 0.07), Vector3(4.2, 0.2, 0.07), Color(0.5, 0.36, 0.24), Vector3(0, 0, 9))
	m.caixa(Vector3(0, 0.95, 0.09), Vector3(4.2, 0.2, 0.07), Color(0.5, 0.36, 0.24), Vector3(0, 0, -9))
	var no := m.instancia()
	no.position = pontos[i]
	_barreiras.add_child(no)
	for lado: float in [-1.0, 1.0]:
		var r := Label3D.new()
		r.text = "INTERDITADO" if secreta else "VENÇA\n%s" % MapaDaCorrida.nome(chave.get_slice(">", 0)).to_upper()
		r.font = TemaDaInterface.fonte_pixo()
		r.font_size = 72
		r.line_spacing = -18.0
		r.pixel_size = 0.0062
		r.modulate = Color(0.85, 0.15, 0.12)
		r.outline_size = 0
		r.double_sided = false
		r.position = no.position + Vector3(0, 0.9, 0) + dir.normalized() * 0.2 * lado
		r.rotation = Vector3(0, atan2(dir.x, dir.z) + (0.0 if lado > 0.0 else PI), deg_to_rad(5.0))
		_barreiras.add_child(r)


func _tramo(i: int, n: int) -> Node3D:
	var no := Node3D.new()
	add_child(no)
	var a := pontos[i]
	var b := pontos[i + 1]
	var c := _meio(i)
	var plano := Vector3(b.x - a.x, 0, b.z - a.z)
	var comprimento := a.distance_to(b)
	# Eixo local: +Z ao longo do caminho, já inclinado.
	var z := (b - a) / comprimento
	var x := Vector3.UP.cross(plano.normalized())
	var base := Transform3D(Basis(x, z.cross(x), z), Vector3.ZERO)
	var m := MalhaLowPoly.new()
	m.base = base
	var brilho := MalhaLowPoly.new()
	brilho.base = base
	var l := comprimento + 0.16
	var meia := LARGURA * 0.5
	match estilo:
		"tapume":
			for j in 5:
				m.caixa(Vector3(-meia + 0.4 + j * 0.76, -0.07 + 0.02 * (j % 2), _rng.randf_range(-0.1, 0.1)), Vector3(0.72, 0.1, l), Color(0.68, 0.5, 0.31).darkened(_rng.randf() * 0.32), Vector3(0, _rng.randf_range(-2, 2), 0))
			m.caixa(Vector3(0, -0.2, 0), Vector3(LARGURA + 0.3, 0.16, 0.3), Color(0.4, 0.28, 0.18))
			for lado: float in [-1.0, 1.0]:
				m.caixa(Vector3(lado * (meia + 0.05), 0.5, 0), Vector3(0.12, 1.1, 0.12), Color(0.45, 0.32, 0.2))
				m.caixa(Vector3(lado * (meia + 0.05), 0.92, 0), Vector3(0.05, 0.05, l), Color(0.85, 0.8, 0.65), Vector3(3 * lado, 0, 0))
			if i % 3 == 1:
				for lado: float in [-1.0, 1.0]:
					m.cilindro(Vector3(lado * 1.3, -1.35, 0), 0.5, 1.15, 9, Color(0.24, 0.45, 0.62) if i % 2 else Color(0.75, 0.3, 0.2))
			if i % 4 == 2:
				m.caixa(Vector3(0.4, 0.0, 0), Vector3(1.8, 0.05, 1.3), Color(0.9, 0.88, 0.8), Vector3(0, 16, 0))
				m.caixa(Vector3(0.4, 0.02, 0), Vector3(1.5, 0.05, 0.3), Color(0.85, 0.2, 0.16), Vector3(0, 16, 0))
		"viaduto":
			m.caixa(Vector3(0, -0.3, 0), Vector3(LARGURA + 0.4, 0.55, l), Color(0.55, 0.53, 0.52), Vector3.ZERO, Color(0.3, 0.3, 0.33))
			m.caixa(Vector3(0, 0.0, 0), Vector3(0.16, 0.03, 1.1), Color(0.9, 0.8, 0.3))
			for lado: float in [-1.0, 1.0]:
				if (i + (0 if lado > 0 else 2)) % 5 == 3:
					for j in 3:  # falta um pedaço da mureta: só o ferro
						m.viga(Vector3(lado * meia, 0, -0.5 + j * 0.5), Vector3(lado * (meia + 0.2 * j), 0.7, -0.6 + j * 0.6), Vector2(0.05, 0.05), Color(0.55, 0.3, 0.18))
				else:
					m.caixa(Vector3(lado * meia, 0.3, 0), Vector3(0.24, 0.6, l), Color(0.62, 0.6, 0.58))
			if i % 4 == 2:
				m.base = Transform3D(Basis(Vector3.UP, atan2(plano.x, plano.z)), Vector3.ZERO)
				m.cilindro(Vector3(0, -c.y - 1.0, 0), 0.95, c.y + 0.6, 8, Color(0.48, 0.46, 0.46))
				m.caixa(Vector3(0, -0.9, 0), Vector3(LARGURA, 0.7, 1.2), Color(0.5, 0.48, 0.47))
		"trilho":
			m.caixa(Vector3(0, -0.02, 0), Vector3(1.5, 0.06, l), Color(0.5, 0.38, 0.26))
			for j in 3:
				m.caixa(Vector3(0, -0.06, -comprimento * 0.5 + (j + 0.5) * comprimento / 3.0), Vector3(LARGURA, 0.16, 0.42), Color(0.42, 0.29, 0.2).darkened(0.12 * (j % 2)), Vector3(0, _rng.randf_range(-3, 3), 0))
			for lado: float in [-1.0, 1.0]:
				m.caixa(Vector3(lado * 1.05, 0.14, 0), Vector3(0.14, 0.24, l), Color(0.66, 0.66, 0.7))
				m.caixa(Vector3(lado * 1.05, -0.35, 0), Vector3(0.18, 0.4, l), Color(0.45, 0.25, 0.16))
			if i % 3 == 0:
				for lado: float in [-1.0, 1.0]:
					m.viga(Vector3(lado * 1.05, -0.3, 0), Vector3(-lado * 0.4, -3.4, 0), Vector2(0.14, 0.14), Color(0.45, 0.25, 0.16))
				brilho.caixa(Vector3(meia, 0.5, 0), Vector3(0.18, 0.24, 0.18), Color.WHITE)
				m.caixa(Vector3(meia, 0.18, 0), Vector3(0.08, 0.5, 0.08), Color(0.3, 0.3, 0.32))
		"toboga":
			var cor: Color = Color(1.0, 0.8, 0.22) if i % 2 == 0 else Color(0.3, 0.72, 0.95)
			m.caixa(Vector3(0, -0.08, 0), Vector3(LARGURA - 0.9, 0.14, l), cor)
			for lado: float in [-1.0, 1.0]:
				m.caixa(Vector3(lado * (meia - 0.26), 0.16, 0), Vector3(0.75, 0.12, l), cor.darkened(0.08), Vector3(0, 0, 42 * lado))
				m.caixa(Vector3(lado * meia, 0.55, 0), Vector3(0.22, 0.3, l), cor.lightened(0.16))
			brilho.caixa(Vector3(_rng.randf_range(-0.6, 0.6), 0.01, 0), Vector3(0.5, 0.02, l * 0.8), Color.WHITE)
			if i % 3 == 1:
				m.base = Transform3D.IDENTITY
				m.cilindro(Vector3(0, -7.0, 0), 0.2, 6.9, 6, Color(0.85, 0.84, 0.8))
		"cano":
			if i < n * 0.55:
				m.cilindro(Vector3(0, -1.75, -l * 0.5), 1.6, l, 10, Color(0.62, 0.56, 0.32).darkened(0.1 * (i % 2)), Vector3(90, 0, 0))
				m.cilindro(Vector3(0, -1.75, l * 0.5 - 0.3), 1.8, 0.35, 10, Color(0.5, 0.44, 0.26), Vector3(90, 0, 0))
				m.caixa(Vector3(0, -0.06, 0), Vector3(LARGURA, 0.12, l), Color(0.42, 0.44, 0.47))
				for lado: float in [-1.0, 1.0]:
					m.caixa(Vector3(lado * meia, 0.4, 0), Vector3(0.07, 0.8, 0.07), Color(0.95, 0.75, 0.2))
					m.caixa(Vector3(lado * meia, 0.78, 0), Vector3(0.08, 0.08, l), Color(0.95, 0.75, 0.2))
			else:
				_placa_de_asfalto(m, l, i)
				for lado: float in [-1.0, 1.0]:
					m.caixa(Vector3(lado * meia, 0.76, 0), Vector3(0.07, 0.07, l), Color(0.55, 0.3, 0.18))
					m.caixa(Vector3(lado * meia, 0.36, 0), Vector3(0.06, 0.76, 0.06), Color(0.55, 0.3, 0.18), Vector3(0, 0, _rng.randf_range(-8, 8)))
		"placas":
			_placa_de_asfalto(m, l, i)
		_:
			_sucata(m, l, i)
	if secreta and i % 2 == 1:  # setas de spray verde
		for lado: float in [-1.0, 1.0]:
			brilho.caixa(Vector3(lado * 0.42, 0.06, 0.1), Vector3(0.2, 0.03, 1.1), Color.WHITE, Vector3(0, -42 * lado, 0))
	no.add_child(m.instancia())
	if not brilho.esta_vazia():
		var cor_brilho: Color = VERDE if secreta else {"trilho": Color(1.0, 0.3, 0.2), "toboga": Color(0.55, 0.95, 0.3)}.get(estilo, VERDE)
		var luz := brilho.instancia(Materiais.brilhante(cor_brilho, 1.5))
		luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		luz.set_meta("brilho", true)
		no.add_child(luz)
	return no


## Placa solta de rua: asfalto, concreto e terra pendurada, cada uma num ângulo.
func _placa_de_asfalto(m: MalhaLowPoly, l: float, i: int) -> void:
	var torto := _rng.randf_range(-3.0, 3.0)
	m.caixa(Vector3(0, -0.14, 0), Vector3(LARGURA + _rng.randf_range(0.0, 0.7), 0.26, l - 0.12), Color(0.3, 0.29, 0.32).lightened(_rng.randf() * 0.07), Vector3(0, torto, 0))
	m.caixa(Vector3(0, -0.4, 0), Vector3(LARGURA - 0.2, 0.3, l - 0.4), Color(0.5, 0.47, 0.45), Vector3(0, torto, 0))
	m.cilindro(Vector3(_rng.randf_range(-0.4, 0.4), -2.2 - _rng.randf(), 0), 0.12, 1.8, 6, Color(0.36, 0.25, 0.2), Vector3.ZERO, 1.35)
	if i % 2 == 0:
		m.caixa(Vector3(0, 0.0, 0), Vector3(0.18, 0.03, l * 0.6), Color(0.9, 0.82, 0.35), Vector3(0, torto, 0))
	m.viga(Vector3(1.2, -0.5, 0.4), Vector3(1.9, -1.3, 0.9), Vector2(0.06, 0.06), Color(0.5, 0.28, 0.18))


## Gambiarra: porta, colchão, capô, placa, geladeira deitada...
func _sucata(m: MalhaLowPoly, l: float, i: int) -> void:
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 1.3, -0.24, 0), Vector3(0.22, 0.2, l), Color(0.45, 0.32, 0.2))
	match i % 5:
		0:  # porta
			m.caixa(Vector3(0, -0.07, 0), Vector3(LARGURA - 0.3, 0.12, l), Color(0.42, 0.55, 0.62))
			m.caixa(Vector3(-0.8, 0.0, 0), Vector3(1.0, 0.04, l * 0.6), Color(0.36, 0.48, 0.55))
			m.esfera(Vector3(1.4, 0.05, 0.5), Vector3.ONE * 0.1, Color(0.9, 0.75, 0.3), 6, 4)
		1:  # tábuas
			for j in 4:
				m.caixa(Vector3(0, -0.06, -l * 0.5 + (j + 0.5) * l / 4), Vector3(LARGURA + _rng.randf_range(-0.3, 0.6), 0.1, l / 4 - 0.05), Color(0.64, 0.47, 0.3).darkened(_rng.randf() * 0.3), Vector3(0, _rng.randf_range(-4, 4), 0))
		2:  # colchão
			m.caixa(Vector3(0, -0.12, 0), Vector3(LARGURA - 0.2, 0.26, l - 0.06), Color(0.86, 0.82, 0.72))
			for j in 5:
				m.caixa(Vector3(-1.4 + j * 0.7, 0.015, 0), Vector3(0.2, 0.02, l - 0.1), Color(0.5, 0.62, 0.78))
		3:  # chapa ondulada
			for j in 8:
				m.caixa(Vector3(-meia_largura() + 0.24 + j * 0.47, -0.05 - 0.03 * (j % 2), 0), Vector3(0.48, 0.08, l), Color(0.6, 0.62, 0.62) if j % 2 else Color(0.55, 0.36, 0.26))
		4:  # placa de trânsito e capô
			m.caixa(Vector3(-0.95, -0.06, 0), Vector3(1.8, 0.1, l), Color(0.2, 0.42, 0.28))
			m.caixa(Vector3(-0.95, 0.0, 0), Vector3(1.4, 0.03, 0.2), Color(0.92, 0.92, 0.9))
			m.caixa(Vector3(0.95, -0.06, 0), Vector3(1.8, 0.12, l), Color(0.78, 0.24, 0.18))


func meia_largura() -> float:
	return LARGURA * 0.5
