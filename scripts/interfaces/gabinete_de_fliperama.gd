class_name GabineteDeFliperama
extends Palco3D
## Gabinete do fliperama da loja, de perto: madeira gasta, adesivos de skate e da Glub, queimado de cigarro,
## alavanca e botões que se mexem quando o jogador navega. Só desenha; a tela de tubo e os números são da
## TelaDeEstatisticas. Câmera reta: 100 pixels por metro.

const PIXELS := 100.0
## Vão da tela de tubo, em pixels da base.
const TUBO := Rect2(210, 92, 860, 432)
## Botões do painel (metros): um por página e o de parar.
const BOTOES := [-1.55, -0.4, 0.75, 1.9, 3.05]
const PARAR := 4.62
const ALAVANCA := -3.55
const CORES := [Color("e5484d"), Color("3fb6e8"), Color("f5b82e"), Color("7fd13b"), Color("c56be0")]
const TOMBO := 52.0

var _botoes: Array[Node3D] = []
var _luzes: Array[StandardMaterial3D] = []
var _alavanca: Node3D
var _empurrao := 0.0
var _apertado := {}
var _acesa := 0
var _painel: Node3D
var _tempo := 0.0


func _init() -> void:
	super()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 7.2
	camera.far = 40.0
	por_camera(Vector3(0, 0, 20))
	ambiente(Color("120d1c"), Color(0.62, 0.56, 0.82), 0.62)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-52, 24, 0)
	luz.light_color = Color(1.0, 0.88, 0.76)
	luz.light_energy = 0.75
	luz.shadow_enabled = true
	luz.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	vista.add_child(luz)
	var brilho := OmniLight3D.new()  # o tubo ilumina o painel
	brilho.position = Vector3(0, -0.6, 2.6)
	brilho.light_color = Color(0.55, 1.0, 0.7)
	brilho.light_energy = 1.4
	brilho.omni_range = 5.0
	vista.add_child(brilho)
	_montar_caixa()
	_montar_painel()


## Retângulo de um botão do painel na tela (−1 = o de parar).
static func retangulo_do_botao(i: int) -> Rect2:
	var x: float = PARAR if i < 0 else BOTOES[i]
	return Rect2(BASE.x * 0.5 + x * PIXELS - 54, 548, 108, 158)


func _montar_caixa() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var roxo := Color("3a2748")
	var m := MalhaLowPoly.new()
	# Laterais de compensado com friso vermelho.
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 5.55, 0, 0.2), Vector3(1.75, 7.4, 1.0), roxo)
		m.caixa(Vector3(lado * 6.42, 0, 0.75), Vector3(0.12, 7.4, 0.2), Color("b3262a"))
		m.caixa(Vector3(lado * 4.66, 0.52, 0.72), Vector3(0.1, 4.6, 0.1), Color("b3262a"))
		for i in 26:  # tinta descascada mostrando a madeira
			var p := Vector3(lado * rng.randf_range(4.8, 6.3), rng.randf_range(-3.4, 3.4), 0.703)
			var r := rng.randf_range(0.03, 0.14) * (1.8 if i % 9 == 0 else 1.0)
			m.quad(p + Vector3(-r, -r * 0.4, 0), p + Vector3(r * 0.5, -r, 0), p + Vector3(r, r * 0.5, 0), p + Vector3(-r * 0.3, r, 0), Color("a77846").darkened(rng.randf_range(0.0, 0.25)), Vector3.BACK)
	# Moldura funda da tela: quatro abas inclinadas para dentro.
	var fora := Rect2(-4.62, -1.74, 9.24, 4.56)
	var dentro := Rect2((TUBO.position.x - 640) / PIXELS + 0.06, (360 - TUBO.end.y) / PIXELS + 0.06, TUBO.size.x / PIXELS - 0.12, TUBO.size.y / PIXELS - 0.12)
	var preto := Color("1b1722")
	var f := [Vector3(fora.position.x, fora.position.y, 0.7), Vector3(fora.end.x, fora.position.y, 0.7), Vector3(fora.end.x, fora.end.y, 0.7), Vector3(fora.position.x, fora.end.y, 0.7)]
	var d := [Vector3(dentro.position.x, dentro.position.y, 0.0), Vector3(dentro.end.x, dentro.position.y, 0.0), Vector3(dentro.end.x, dentro.end.y, 0.0), Vector3(dentro.position.x, dentro.end.y, 0.0)]
	for i in 4:
		m.quad(f[i], f[(i + 1) % 4], d[(i + 1) % 4], d[i], preto.lightened([0.12, 0.06, 0.0, 0.04][i]), Vector3.BACK)
	m.quad(d[0], d[1], d[2], d[3], Color("08110c"), Vector3.BACK)
	# Letreiro de cima.
	m.caixa(Vector3(0, 3.24, 0.6), Vector3(12.9, 0.76, 0.9), roxo.darkened(0.2))
	m.caixa(Vector3(0, 2.83, 0.95), Vector3(12.9, 0.08, 0.3), Color("b3262a"))
	malha(m)
	# Adesivos nas laterais, cada um com sua grossura.
	var o := OficinaDeObjetos.new()
	_colar(o, Vector3(-5.5, 1.75, 0.72), 0.0125, 14)
	o.placa(OficinaDeObjetos.pontos([-20, 44, -10, 52, 10, 52, 20, 44, 20, -44, 10, -52, -10, -52, -20, -44]), 0, 1.4, Color("2f9fb0"))  # shape
	o.disco(Vector3(0, 0, 1.6), 13, 1, OficinaDeObjetos.OURO, 10)
	o.placa(OficinaDeObjetos.estrela(Vector2.ZERO, 9), 1.8, 2.6, OficinaDeObjetos.TINTA)
	for y: float in [-34.0, 34.0]:
		for x: float in [-7.0, 7.0]:
			o.disco(Vector3(x, y, 1.6), 2.2, 1, OficinaDeObjetos.FERRO, 6)
	_colar(o, Vector3(5.55, 1.7, 0.72), 0.0115, -9)
	o.disco(Vector3.ZERO, 50, 1.4, OficinaDeObjetos.PAPEL, 18)  # lata de Glub no adesivo redondo
	o.lata(Vector3(0, 0, -11), 20, 66, OficinaDeObjetos.GOSMA)
	_colar(o, Vector3(-5.55, -0.55, 0.72), 0.0105, -12)
	o.placa(OficinaDeObjetos.pontos([-54, 24, 54, 28, 52, -24, -52, -28]), 0, 1.4, OficinaDeObjetos.OURO)  # raio
	o.placa(OficinaDeObjetos.pontos([12, 24, -24, -2, -4, -4, -14, -24, 24, 4, 4, 6]), 1.4, 2.4, OficinaDeObjetos.TINTA)
	_colar(o, Vector3(5.5, -0.5, 0.72), 0.011, 8)
	o.placa(OficinaDeObjetos.pontos([-42, 34, 42, 34, 34, -8, 0, -40, -34, -8]), 0, 1.4, OficinaDeObjetos.VERMELHO)  # cabeça de bode
	o.placa(OficinaDeObjetos.pontos([-12, 8, 12, 8, 9, -16, 0, -28, -9, -16]), 1.4, 2.6, OficinaDeObjetos.PAPEL)
	o.placa(OficinaDeObjetos.pontos([-8, 8, -26, 28, -30, 12, -14, 0]), 1.4, 2.4, OficinaDeObjetos.PAPEL)
	o.placa(OficinaDeObjetos.pontos([8, 8, 26, 28, 30, 12, 14, 0]), 1.4, 2.4, OficinaDeObjetos.PAPEL)
	for x: float in [-5.0, 5.0]:
		o.disco(Vector3(x, -4, 2.8), 2, 0.8, OficinaDeObjetos.TINTA, 6)
	malha(o.m)


## Leva a mão para outro ponto do gabinete: `escala` é o tamanho de uma unidade do desenho.
static func _colar(o: OficinaDeObjetos, onde: Vector3, escala: float, graus: float) -> void:
	o.m.base = Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(graus)).scaled(Vector3.ONE * escala), onde)


func _montar_painel() -> void:
	_painel = Node3D.new()
	_painel.position = Vector3(0, -2.62, 1.6)
	_painel.rotation_degrees = Vector3(TOMBO, 0, 0)
	vista.add_child(_painel)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var m := MalhaLowPoly.new()
	var chapa := Color("574064")
	m.caixa(Vector3(0, -0.15, 0), Vector3(12.8, 0.3, 2.9), chapa)
	m.caixa(Vector3(0, -0.1, 1.42), Vector3(12.9, 0.36, 0.14), Color("b3262a"))
	for i in 60:  # riscado de moeda, chave e unha
		var p := Vector3(rng.randf_range(-6.2, 6.2), 0.004, rng.randf_range(-1.2, 1.2))
		m.caixa(p, Vector3(rng.randf_range(0.06, 0.34), 0.004, 0.015), chapa.lightened(rng.randf_range(0.15, 0.4)), Vector3(0, rng.randf_range(0, 180), 0))
	for p: Vector3 in [Vector3(-5.2, 0, 0.3), Vector3(-4.95, 0, 0.75), Vector3(3.95, 0, -0.9), Vector3(-2.35, 0, 0.95)]:  # queimado de cigarro
		m.cilindro(p, 0.15, 0.006, 9, Color("8a6034"))
		m.cilindro(p, 0.1, 0.009, 9, Color("1a0f0a"))
	for x: float in [-5.9, 5.9]:
		for z: float in [-1.0, 1.0]:
			m.cilindro(Vector3(x, 0, z), 0.07, 0.03, 6, OficinaDeObjetos.FERRO)
	# Base da alavanca e a chapinha de cada botão.
	m.cilindro(Vector3(ALAVANCA, 0, -0.05), 0.46, 0.04, 12, OficinaDeObjetos.FERRO)
	m.cilindro(Vector3(ALAVANCA, 0.04, -0.05), 0.2, 0.05, 10, OficinaDeObjetos.TINTA)
	malha(m, _painel)
	for i in BOTOES.size():
		_por_botao(BOTOES[i], CORES[i], 0.36)
	_por_botao(PARAR, Color("f2efe6"), 0.45)
	_alavanca = Node3D.new()
	_alavanca.position = Vector3(ALAVANCA, 0.05, -0.05)
	_painel.add_child(_alavanca)
	var a := MalhaLowPoly.new()
	a.cilindro(Vector3.ZERO, 0.075, 0.95, 8, OficinaDeObjetos.FERRO.lightened(0.15))
	a.esfera(Vector3(0, 1.05, 0), Vector3.ONE * 0.28, OficinaDeObjetos.VERMELHO, 10, 7)
	a.esfera(Vector3(-0.08, 1.2, 0.12), Vector3.ONE * 0.07, Color(1, 0.8, 0.78), 6, 4)
	malha(a, _alavanca)


func _por_botao(x: float, cor: Color, raio: float) -> void:
	var aro := MalhaLowPoly.new()
	aro.tubo(Vector3(x, 0, -0.35), raio * 1.28, raio, 0.1, 14, OficinaDeObjetos.TINTA.lightened(0.08))
	malha(aro, _painel)
	var no := Node3D.new()
	no.position = Vector3(x, 0, -0.35)
	_painel.add_child(no)
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3.ZERO, raio * 0.96, 0.2, 14, Color.WHITE)
	m.cilindro(Vector3(0, 0.2, 0), raio * 0.96, 0.05, 14, Color.WHITE, Vector3.ZERO, raio * 0.8)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = cor
	mat.emission_enabled = true
	mat.emission = cor
	mat.emission_energy_multiplier = 0.0
	var corpo := MeshInstance3D.new()
	corpo.mesh = m.construir(mat)
	no.add_child(corpo)
	_botoes.append(no)
	_luzes.append(mat)


## Página trocada: a alavanca vai para o lado, o botão dela acende e afunda.
func pagina(i: int, sentido: int) -> void:
	_acesa = i
	_empurrao = float(signi(sentido))
	_apertado[i] = 1.0


func parar(parada: bool) -> void:
	_apertado[_botoes.size() - 1] = 1.0
	_luzes[-1].set_meta("ligada", parada)


func inclinacao_da_alavanca() -> float:
	return _alavanca.rotation.z


func _process(delta: float) -> void:
	_tempo += delta
	_empurrao = move_toward(_empurrao, 0.0, delta * 2.2)
	_alavanca.rotation.z = lerpf(_alavanca.rotation.z, -_empurrao * 0.55, 1.0 - exp(-delta * 22.0))
	for i in _botoes.size():
		_apertado[i] = move_toward(_apertado.get(i, 0.0), 0.0, delta * 4.0)
		_botoes[i].position.y = -0.13 * sin(float(_apertado[i]) * PI * 0.5)
		var acesa: bool = i == _acesa if i < _botoes.size() - 1 else bool(_luzes[i].get_meta("ligada", false))
		var alvo := (0.85 + 0.15 * sin(_tempo * 5.0)) if acesa else 0.05
		_luzes[i].emission_energy_multiplier = lerpf(_luzes[i].emission_energy_multiplier, alvo, 1.0 - exp(-delta * 12.0))
