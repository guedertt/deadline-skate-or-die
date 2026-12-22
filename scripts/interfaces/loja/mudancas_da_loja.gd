class_name MudancasDaLoja
extends Node3D
## O que cada fase vencida deixou na loja. Uma função por estado, que só acrescenta ou troca; a loja do
## estado 4 roda as funções 0 a 4. As paredes que caem no fim são do CenarioDoMenu (`_montar_casca`).
##
## Regra: nada fica na frente dos sete objetos do menu. Tudo que tem volume passa por `_ocupa`, e o teste
## `_loja_que_muda` confere isso com a câmera em cada objeto.

const VERDE := Color(0.3, 0.72, 0.26)
const PAPELAO := Color(0.72, 0.54, 0.36)
const MADEIRA := Color(0.5, 0.35, 0.22)
const DURACAO_DO_TREM := 3.2
const CARTAZ := Vector3(4.0, 1.86, -4.97)
const ESCALA_DO_CARTAZ := 0.5

var loja: CenarioDoMenu
var dados: DadosDaLoja
## [nome, AABB] de cada coisa com volume dentro da loja.
var ocupados: Array = []
## 0 a 1: o trem passando.
var trem := 0.0

var _ate_o_trem := 14.0
var _t_trem := -1.0
var _ate_a_sirene := 7.0
var _tempo := 0.0
## [nó, amplitude em graus, velocidade, fase]: coisas penduradas, que balançam mais com o trem.
var _pendurados: Array = []
## Pisca-pisca do palco: dois grupos que se revezam.
var _fios: Array[MultiMeshInstance3D] = []
## Moradores: [nó, velocidade].
var _gente: Array = []
var _a_chegar: Array[Callable] = []


func montar(nova_loja: CenarioDoMenu, novos: DadosDaLoja) -> void:
	loja = nova_loja
	dados = novos
	name = "Mudancas"
	var funcoes: Array[Callable] = [_comeco, _pista_velha, _pizzaria, _metro, _glub_park, _usina, _marco_zero]
	for i in dados.indice + 1:
		funcoes[i].call()


func _ate(indice: int) -> bool:
	return dados.indice < indice


# --- Ferramentas -------------------------------------------------------------------------------------------
func _ocupa(nome: String, centro: Vector3, tamanho: Vector3) -> void:
	ocupados.append([nome, AABB(centro - tamanho * 0.5, tamanho)])


func _peca(m: MalhaLowPoly, p := Vector3.ZERO, giro := Vector3.ZERO, material: Material = null) -> MeshInstance3D:
	var no := m.instancia(material if material else Materiais.cenario())
	no.position = p
	no.rotation_degrees = giro
	add_child(no)
	return no


## A mesma peça em vários lugares: um MultiMesh. `onde`: [posição, giro em graus] ou [posição, giro, cor].
func _repetir(m: MalhaLowPoly, onde: Array, material: Material = null) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = m.construir(material if material else Materiais.cenario())
	multi.instance_count = onde.size()
	for i in onde.size():
		var giro: Vector3 = onde[i][1]
		multi.set_instance_transform(i, Transform3D(Basis.from_euler(giro * (PI / 180.0)), onde[i][0]))
	var no := MultiMeshInstance3D.new()
	no.multimesh = multi
	add_child(no)
	return no


## Pendurado por cima: a origem da peça é o prego. Balança sempre um pouco.
func _pendurar(no: Node3D, amplitude := 2.0) -> void:
	_pendurados.append([no, amplitude, 0.9 + 0.23 * (_pendurados.size() % 5), _pendurados.size() * 1.7, no.rotation])


func _texto(texto: String, p: Vector3, giro: Vector3, tamanho: float, cor: Color, fonte: Font = null) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = fonte if fonte else TemaDaInterface.fonte_titulo()
	r.font_size = 64
	r.pixel_size = tamanho
	r.outline_size = 0
	r.modulate = cor
	r.double_sided = false
	r.shaded = false
	r.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	r.position = p
	r.rotation_degrees = giro
	add_child(r)
	return r


func _luz(p: Vector3, cor: Color, alcance: float, energia: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = cor
	l.omni_range = alcance
	l.light_energy = energia
	add_child(l)
	return l


## Poça: um polígono achatado que brilha um pouco.
func _poca(p: Vector3, raio: float, cor := VERDE, brilho := 0.9) -> void:
	var m := loja._malha_brilho(cor, brilho)
	var antes := Vector3.ZERO
	for i in 13:
		var a := TAU * i / 12.0
		var r := raio * (0.8 + 0.14 * sin(a * 3.0 + p.x) + 0.08 * sin(a * 5.0 + p.z))
		var q := p + Vector3(cos(a) * r, 0, sin(a) * r * 0.7)
		if i > 0:
			m.triangulo(p, q, antes, Color.WHITE)
		antes = q


# --- Estados ------------------------------------------------------------------------------------------------
## Começo: só o cartaz do Pro, novinho.
func _comeco() -> void:
	var m := loja.malha
	CartazDaGlub.na_malha(m, _letra_do_cartaz, CARTAZ, 0.0, ESCALA_DO_CARTAZ, dados.estrago_do_cartaz)
	for x: float in [-1.0, 1.0]:
		for y: float in [0.42, 3.08]:
			m.caixa(CARTAZ + Vector3(x, y, 0.09) * Vector3(ESCALA_DO_CARTAZ, ESCALA_DO_CARTAZ, 1.0), Vector3(0.16, 0.06, 0.004), Color(0.86, 0.82, 0.62), Vector3(0, 0, 40.0 * signf(x) * (1.0 if y < 1.0 else -1.0)))


func _letra_do_cartaz(p: Vector3, rot: float, texto: String, tamanho: int, cor: Color) -> void:
	var r := _texto(texto, Vector3(p.x, p.y, CARTAZ.z + 0.15), Vector3(0, rot, 0), 0.0036, cor)
	r.font_size = int(tamanho * 2.6)


## Ponto do cartaz (coordenadas do desenho, centro na cara) no mundo.
func _no_cartaz(x: float, y: float, z := 0.27) -> Vector3:
	return CARTAZ + Vector3(x * ESCALA_DO_CARTAZ, (1.75 + y) * ESCALA_DO_CARTAZ, z * ESCALA_DO_CARTAZ + 0.02)


## Pista Velha: a primeira noite. Tábuas na porta, vidro trincado e a máquina de Glub vazando.
func _pista_velha() -> void:
	var m := loja.malha
	# Tábuas pregadas nos batentes, em cima e embaixo: o vidro do meio continua livre.
	var porta: Node3D = loja._pontos["jogar"]["moveis"][0]
	var tabuas := MalhaLowPoly.new()
	for t: Array in [[Vector3(0.84, 0.42, 0.06), 1.72, -7.0], [Vector3(0.84, 0.72, 0.09), 1.66, 9.0], [Vector3(0.84, 2.44, 0.06), 1.7, 5.0]]:
		tabuas.caixa(t[0], Vector3(t[1], 0.17, 0.035), MADEIRA.lightened(0.1 * absf(float(t[2])) * 0.1), Vector3(0, 0, t[2]))
		for x: float in [-0.74, 0.74]:
			tabuas.caixa((t[0] as Vector3) + Vector3(x, tan(deg_to_rad(t[2])) * x, 0.022), Vector3(0.035, 0.035, 0.012), Color(0.75, 0.75, 0.78))
	porta.add_child(tabuas.instancia(Materiais.cenario()))
	# Vidro trincado: as linhas saem da pedrada; fita em cruz por cima.
	if _ate(6):
		for lugar: Array in [[Vector3(-2.05, 2.15, -5.07), 0.62, 9], [Vector3(-5.2, 1.95, -5.07), 0.4, 7]]:
			var c: Vector3 = lugar[0]
			for i in int(lugar[2]):
				var a := TAU * i / float(lugar[2]) + 0.35 * sin(i * 5.1)
				var p := c
				for k in 3:
					a += 0.3 * sin(i * 3.7 + k * 2.1)
					var q := p + Vector3(cos(a), sin(a), 0) * float(lugar[1]) * (0.3 + 0.12 * ((i + k) % 3))
					q.y = clampf(q.y, 0.95, 2.8)
					m.viga(p, q, Vector2(0.012 - 0.002 * k, 0.012), Color(0.85, 0.93, 0.97))
					p = q
			for g: float in [38.0, -44.0]:
				m.caixa(c + Vector3(0, 0, 0.02), Vector3(float(lugar[1]) * 1.9, 0.055, 0.006), Color(0.84, 0.78, 0.55), Vector3(0, 0, g))
	# Cacos no chão, varridos para um montinho.
	var caco := MalhaLowPoly.new()
	caco.triangulo(Vector3(-0.06, 0, -0.03), Vector3(-0.01, 0.03, 0.06), Vector3(0.07, 0, 0), Color(0.72, 0.86, 0.92))
	var cacos: Array = []
	for i in 22:
		cacos.append([Vector3(-3.05 + 0.34 * sin(i * 2.4) * (i % 5) * 0.3, 0.012, -2.35 + 0.3 * cos(i * 1.7) * (i % 4) * 0.35), Vector3(0, i * 67.0, 0)])
	_repetir(caco, cacos)
	# Máquina de Glub num canto, vazando.
	var maquina := PecasDeCena.maquina_de_glub()
	maquina.position = Vector3(-2.72, 0, -4.5)
	maquina.rotation_degrees = Vector3(0, 6, -3.5)
	add_child(maquina)
	_ocupa("máquina", Vector3(-2.72, 0.97, -4.5), Vector3(1.05, 1.94, 0.8))
	_poca(Vector3(-2.6, 0.012, -3.72), 0.62)
	_poca(Vector3(-1.75, 0.011, -3.5), 0.26)
	for i in 3:
		var x := -2.95 + i * 0.24
		loja._malha_brilho(VERDE, 0.9).viga(Vector3(x, 0.62 - i * 0.1, -4.03), Vector3(x + 0.02, 0.02, -3.98), Vector2(0.035, 0.02), Color.WHITE)
	# Fora: um carro no poste e outro atravessado na rua.
	loja.carro(Vector3(6.2, 0, -6.35), -90.0, Color(0.62, 0.55, 0.2))
	for i in 5:
		m.caixa(Vector3(4.12 + 0.09 * i, 0.66 + 0.1 * (i % 2), -6.9 + i * 0.26), Vector3(0.24, 0.36, 0.22), Color(0.4, 0.36, 0.16), Vector3(i * 31.0, i * 47.0, 18))
	loja.carro(Vector3(0.7, 0, -15.6), 62.0, Color(0.5, 0.14, 0.12), true)
	loja.cone(Vector3(-1.1, 0, -13.6))


## Pizzaria: o Corre trouxe serviço para casa.
func _pizzaria() -> void:
	var caixa := MalhaLowPoly.new()
	caixa.caixa(Vector3(0, 0.03, 0), Vector3(0.5, 0.055, 0.5), Color(0.86, 0.8, 0.68))
	caixa.caixa(Vector3(0, 0.059, 0), Vector3(0.36, 0.004, 0.36), Color(0.8, 0.18, 0.14))
	caixa.caixa(Vector3(0, 0.03, 0.252), Vector3(0.22, 0.03, 0.004), Color(0.8, 0.18, 0.14))
	var caixas: Array = []
	for i in 11:
		caixas.append([Vector3(2.02 + 0.03 * sin(i * 2.0), i * 0.062, -3.35 + 0.03 * cos(i * 3.1)), Vector3(0, 14.0 * sin(i * 1.9), 0)])
	for i in 4:
		caixas.append([Vector3(1.42, i * 0.062, -4.55), Vector3(0, 11.0 * i, 0)])
	for i in 3:
		caixas.append([Vector3(-5.25, 1.05 + i * 0.062, -4.2), Vector3(0, 9.0 * i - 12.0, 0)])
	caixas.append([Vector3(-0.35, 0.0, 1.9), Vector3(0, 28, 0)])
	_repetir(caixa, caixas)
	_ocupa("caixas de pizza", Vector3(2.02, 0.36, -3.35), Vector3(0.56, 0.72, 0.56))
	_ocupa("caixas de pizza no canto", Vector3(1.42, 0.14, -4.55), Vector3(0.56, 0.28, 0.56))
	# Fatia esquecida na caixa do chão.
	var m := loja.malha
	m.triangulo(Vector3(-0.42, 0.072, 1.82), Vector3(-0.38, 0.072, 2.05), Vector3(-0.2, 0.072, 1.9), Color(0.95, 0.75, 0.3))
	m.caixa(Vector3(-0.35, 0.08, 1.92), Vector3(0.05, 0.012, 0.05), Color(0.75, 0.15, 0.1))
	# A bag dele, no chão ao lado da promoção.
	var bag := MalhaLowPoly.new()
	bag.caixa(Vector3(0, 0.27, 0), Vector3(0.52, 0.54, 0.46), Color(0.92, 0.42, 0.12))
	bag.caixa(Vector3(0, 0.55, 0), Vector3(0.54, 0.05, 0.48), Color(0.75, 0.3, 0.08))
	bag.caixa(Vector3(0, 0.3, 0.232), Vector3(0.4, 0.2, 0.006), Color(0.95, 0.93, 0.85))
	for x: float in [-0.14, 0.14]:
		bag.caixa(Vector3(x, 0.28, -0.25), Vector3(0.06, 0.46, 0.04), Color(0.12, 0.12, 0.13))
	_peca(bag, Vector3(-2.25, 0, -2.75), Vector3(0, 24, 0))
	_texto("CORRE", Vector3(-2.25, 0.31, -2.75) + Vector3(0.245 * sin(deg_to_rad(24.0)), 0, 0.245 * cos(deg_to_rad(24.0))), Vector3(0, 24, 0), 0.0024, Color(0.85, 0.3, 0.08))
	_ocupa("bag do Corre", Vector3(-2.25, 0.29, -2.75), Vector3(0.6, 0.58, 0.6))
	# Bigode e chifres de canetão no cartaz.
	var preto := Color(0.05, 0.05, 0.06)
	for x: float in [-1.0, 1.0]:
		m.viga(_no_cartaz(0.0, 0.13), _no_cartaz(0.24 * x, 0.1), Vector2(0.05, 0.008), preto)
		m.viga(_no_cartaz(0.24 * x, 0.1), _no_cartaz(0.36 * x, 0.24), Vector2(0.03, 0.008), preto)
		m.viga(_no_cartaz(0.22 * x, 0.74), _no_cartaz(0.42 * x, 0.98), Vector2(0.045, 0.008), preto)
		m.viga(_no_cartaz(0.42 * x, 0.98), _no_cartaz(0.36 * x, 1.2), Vector2(0.03, 0.008), preto)
	# Fora: moto no chão e fumaça ao longe.
	for lugar: Array in [[Vector3(1.98, 0.02, -6.12), Vector3(0, 90, 38)], [Vector3(-3.0, 0.3, -15.4), Vector3(0, -35, 82)]]:
		var moto := PecasDeCena.moto()
		moto.position = lugar[0]
		moto.rotation_degrees = lugar[1]
		add_child(moto)
	if _ate(6):
		_fumaca(Vector3(1.4, 0.5, -36))


func _fumaca(p: Vector3) -> void:
	var f := CPUParticles3D.new()
	f.amount = 16
	f.lifetime = 7.0
	f.preprocess = 7.0
	f.position = p
	f.direction = Vector3(0.12, 1, 0)
	f.spread = 9.0
	f.gravity = Vector3(0.12, 0.1, 0)
	f.initial_velocity_min = 1.0
	f.initial_velocity_max = 1.5
	f.scale_amount_min = 0.8
	f.scale_amount_max = 1.7
	f.color = Color(0.2, 0.18, 0.2, 0.7)
	f.mesh = Materiais.malha_particula(1.8, false)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(f)


## Metrô: móveis de estação. A cada 40 s o trem passa embaixo da loja.
func _metro() -> void:
	var m := loja.malha
	# Banco de estação (laranja) no lugar do banco velho e a mesinha feita de placa.
	var fibra := Color(0.92, 0.46, 0.12)
	for i in 3:
		var z := 0.75 + i * 0.6
		m.caixa(Vector3(-4.05, 0.44, z), Vector3(0.46, 0.06, 0.52), fibra)
		m.caixa(Vector3(-4.28, 0.72, z), Vector3(0.06, 0.52, 0.52), fibra.lightened(0.08), Vector3(0, 0, 8))
	m.caixa(Vector3(-4.1, 0.36, 1.35), Vector3(0.12, 0.08, 1.9), Color(0.4, 0.42, 0.45))
	for z: float in [0.7, 2.0]:
		m.caixa(Vector3(-4.1, 0.17, z), Vector3(0.1, 0.34, 0.1), Color(0.4, 0.42, 0.45))
	_ocupa("banco da estação", Vector3(-4.12, 0.48, 1.35), Vector3(0.6, 0.96, 1.9))
	for x: float in [-3.35, -2.75]:
		m.caixa(Vector3(x, 0.16, -1.95), Vector3(0.24, 0.32, 0.3), Color(0.2, 0.36, 0.55))
	m.caixa(Vector3(-3.05, 0.35, -1.95), Vector3(1.25, 0.05, 0.5), Color(0.1, 0.24, 0.55))
	_texto("← SAÍDA", Vector3(-3.05, 0.378, -1.95), Vector3(-90, 0, 0), 0.0042, Color(0.96, 0.96, 0.92))
	_ocupa("mesa de placa", Vector3(-3.05, 0.19, -1.95), Vector3(1.25, 0.38, 0.5))
	# Placa da estação presa no teto.
	var placa := MalhaLowPoly.new()
	for x: float in [-0.75, 0.75]:
		placa.viga(Vector3(x, 0, 0), Vector3(x, -0.18, 0), Vector2(0.025, 0.025), Color(0.5, 0.52, 0.55))
	placa.caixa(Vector3(0, -0.36, 0), Vector3(1.9, 0.36, 0.08), Color(0.1, 0.24, 0.55))
	placa.caixa(Vector3(0, -0.515, 0.042), Vector3(1.9, 0.05, 0.004), Color(0.95, 0.75, 0.15))
	var no := _peca(placa, Vector3(3.5, 3.58, -1.6), Vector3(0, -12, 0))
	_texto("LINHA FINAL", Vector3(0, -0.34, 0.045), Vector3.ZERO, 0.0046, Color(0.96, 0.96, 0.92)).reparent(no, false)
	_pendurar(no, 0.7)
	_ocupa("placa da estação", Vector3(3.5, 3.24, -1.6), Vector3(1.95, 0.4, 0.45))
	# Fora: o asfalto abriu e brilha por dentro.
	_fenda([Vector3(3.75, 0.006, -5.35), Vector3(3.2, 0.006, -6.1), Vector3(3.6, 0.006, -7.0), Vector3(3.0, 0.006, -7.9), Vector3(3.5, 0.006, -8.95)], 0.13)
	_fenda([Vector3(3.6, -0.044, -9.05), Vector3(1.9, -0.044, -10.6), Vector3(2.3, -0.044, -12.2), Vector3(-0.2, -0.044, -13.2), Vector3(-1.0, -0.044, -15.0), Vector3(-4.4, -0.044, -15.8), Vector3(-6.2, -0.044, -18.8)], 0.3)
	_luz(Vector3(0.2, 0.5, -13.2), Color(0.55, 1.0, 0.35), 5.0, 1.6)
	_luz(Vector3(3.3, 0.4, -7.2), Color(0.55, 1.0, 0.35), 2.4, 0.9)


func _fenda(pontos: Array, largura: float) -> void:
	var brilho := loja._malha_brilho(Color(0.6, 1.0, 0.35), 1.5)
	for i in pontos.size() - 1:
		var a: Vector3 = pontos[i]
		var b: Vector3 = pontos[i + 1]
		var lado := (b - a).normalized().cross(Vector3.UP) * largura
		var la := 0.35 if i == 0 else 1.0
		var lb := 0.3 if i == pontos.size() - 2 else 1.0
		loja.malha.quad(a - lado * la, a + lado * la, b + lado * lb, b - lado * lb, Color(0.05, 0.05, 0.05), Vector3.UP)
		var c := Vector3(0, 0.006, 0)
		brilho.quad(a - lado * la * 0.4 + c, a + lado * la * 0.4 + c, b + lado * lb * 0.4 + c, b - lado * lb * 0.4 + c, Color.WHITE, Vector3.UP)


## Glub Park: sobrou decoração de verão. O palco da Marrom.
func _glub_park() -> void:
	var cores := [Color(0.95, 0.45, 0.65), Color(0.98, 0.8, 0.25), Color(0.35, 0.75, 0.95)]
	var onde := [Vector3(-2.3, 3.6, -1.1), Vector3(0.35, 3.6, -2.4), Vector3(1.9, 3.6, -0.7)] if _ate(6) else [Vector3(0.35, 3.6, -2.4), Vector3(1.9, 3.6, -0.7), Vector3(4.6, 3.6, -0.4)]
	for i in 3:
		var boia := MalhaLowPoly.new()
		boia.viga(Vector3.ZERO, Vector3(0, -0.2, 0), Vector2(0.015, 0.015), Color(0.8, 0.8, 0.8))
		for k in 10:
			var a := TAU * k / 10.0
			var b := TAU * (k + 1) / 10.0
			boia.viga(Vector3(cos(a) * 0.36, sin(a) * 0.09 - 0.3, sin(a) * 0.36), Vector3(cos(b) * 0.36, sin(b) * 0.09 - 0.3, sin(b) * 0.36), Vector2(0.17, 0.17), cores[i] if k % 2 == 0 else Color(0.96, 0.95, 0.9))
		_pendurar(_peca(boia, onde[i], Vector3(0, i * 40.0, 0)), 3.0)
		_ocupa("boia", (onde[i] as Vector3) - Vector3(0, 0.3, 0), Vector3(0.9, 0.36, 0.9))
	# Guarda-sol fincado no balcão.
	var sol := MalhaLowPoly.new()
	sol.viga(Vector3.ZERO, Vector3(0, 1.55, 0), Vector2(0.035, 0.035), Color(0.9, 0.9, 0.86))
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		var cor: Color = Color(0.92, 0.25, 0.22) if k % 2 == 0 else Color(0.96, 0.94, 0.88)
		var pa := Vector3(cos(a) * 0.72, 1.28, sin(a) * 0.72)
		var pb := Vector3(cos(b) * 0.72, 1.28, sin(b) * 0.72)
		sol.triangulo(Vector3(0, 1.58, 0), pb, pa, cor)
		sol.quad(pa, pb, pb - Vector3(0, 0.1, 0), pa - Vector3(0, 0.1, 0), cor.darkened(0.1), Vector3(pa.x, 0, pa.z).normalized())
	_pendurar(_peca(sol, Vector3(-4.95, 1.04, -4.05), Vector3(0, 0, 5)), 0.5)
	_ocupa("guarda-sol", Vector3(-5.05, 2.45, -4.05), Vector3(1.45, 0.45, 1.45))
	# Palco: estrado, amplificador e o fio de luzes.
	var m := loja.malha
	var p := Vector3(-3.15, 0, -0.75)
	for i in 4:
		m.caixa(p + Vector3(0, 0.09, -0.45 + i * 0.3), Vector3(1.55, 0.18, 0.28), MADEIRA.lightened(0.05 * (i % 2)))
	m.caixa(p + Vector3(0, 0.08, 0.602), Vector3(1.55, 0.14, 0.01), Color(0.08, 0.08, 0.09))
	_texto("MARROM AO VIVO", p + Vector3(0, 0.09, 0.61), Vector3.ZERO, 0.0019, Constantes.COR_ROSA, TemaDaInterface.fonte_marcador())
	var amp := p + Vector3(-0.5, 0.18, -0.35)
	m.caixa(amp + Vector3(0, 0.3, 0), Vector3(0.55, 0.6, 0.34), Color(0.09, 0.09, 0.1))
	m.caixa(amp + Vector3(0, 0.26, 0.172), Vector3(0.46, 0.42, 0.01), Color(0.3, 0.27, 0.24))
	m.caixa(amp + Vector3(0, 0.54, 0.175), Vector3(0.46, 0.06, 0.01), Color(0.8, 0.7, 0.4))
	_ocupa("palco", p + Vector3(0, 0.09, 0), Vector3(1.55, 0.18, 1.2))
	_ocupa("amplificador", amp + Vector3(0, 0.3, 0), Vector3(0.55, 0.6, 0.34))
	var lampadas: Array = [[], []]
	for lado in 3:
		for i in 7:
			var f := i / 6.0
			var q := Vector3(-0.78 + 1.56 * f, 0.2, 0.6) if lado == 0 else Vector3(-0.78 if lado == 1 else 0.78, 0.2, 0.55 - 1.05 * f)
			(lampadas[(i + lado) % 2] as Array).append([p + q, Vector3.ZERO])
	for g in 2:
		var luzinha := MalhaLowPoly.new()
		luzinha.caixa(Vector3.ZERO, Vector3(0.05, 0.05, 0.05), Color.WHITE)
		var fio := _repetir(luzinha, lampadas[g], Materiais.brilhante([Color(1.0, 0.35, 0.55), Color(1.0, 0.85, 0.35)][g], 2.0))
		fio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fios.append(fio)
	# Fora: poças e o mascote que murchou.
	for q: Array in [[Vector3(4.2, 0.012, -8.1), 0.6], [Vector3(2.05, 0.012, -7.05), 0.3], [Vector3(-2.2, -0.035, -12.4), 1.1], [Vector3(1.0, -0.035, -17.4), 1.3], [Vector3(-7.0, -0.035, -16.4), 1.5]]:
		_poca(q[0], q[1])
	_mascote(Vector3(3.85, 3.35, -6.0), 180.0)
	loja.poste_urbano(Vector3(-5.6, 0, -19.6), 180.0)
	_mascote(Vector3(-5.6, 3.7, -19.3), 0.0)




## A lata inflável do parque, sem ar, enroscada pelo pescoço.
func _mascote(p: Vector3, rot: float) -> void:
	var m := MalhaLowPoly.new()
	var creme := Color(0.95, 0.94, 0.86)
	m.cilindro(Vector3(0, -0.42, 0.12), 0.26, 0.34, 8, creme, Vector3(14, 0, 6), 0.2)
	m.cilindro(Vector3(0.04, -1.0, 0.2), 0.36, 0.62, 8, VERDE, Vector3(10, 0, -5), 0.27)
	m.cilindro(Vector3(0.0, -1.42, 0.22), 0.24, 0.44, 8, VERDE.darkened(0.12), Vector3(6, 0, 4), 0.36)
	m.caixa(Vector3(0.05, -0.72, 0.52), Vector3(0.4, 0.13, 0.03), creme, Vector3(-10, 0, -8))
	for x: float in [-0.11, 0.11]:
		m.caixa(Vector3(x, -0.24, 0.36), Vector3(0.1, 0.12, 0.03), Color(0.06, 0.06, 0.07), Vector3(14, 0, 45))
	m.viga(Vector3(-0.1, -0.4, 0.38), Vector3(0.12, -0.36, 0.38), Vector2(0.03, 0.02), Color(0.06, 0.06, 0.07))
	for x: float in [-1.0, 1.0]:
		m.viga(Vector3(0.28 * x, -0.62, 0.2), Vector3(0.42 * x, -1.15, 0.26), Vector2(0.13, 0.08), VERDE)
		m.viga(Vector3(0.42 * x, -1.15, 0.26), Vector3(0.36 * x, -1.55, 0.3), Vector2(0.12, 0.07), creme)
		m.viga(Vector3(0.12 * x, -1.4, 0.22), Vector3(0.16 * x, -2.0, 0.24), Vector2(0.14, 0.09), VERDE.darkened(0.2))
	_pendurar(_peca(m, p, Vector3(0, rot, 0), Materiais.personagem()), 2.6)


## Usina: ninguém sai sem máscara. O céu ficou verde.
func _usina() -> void:
	var m := loja.malha
	# Barril no vão entre a vitrine e a porta.
	var b := Vector3(-1.22, 0, -4.62)
	m.cilindro(b, 0.27, 0.86, 10, Color(0.92, 0.75, 0.1))
	for y: float in [0.26, 0.56]:
		m.cilindro(b + Vector3(0, y, 0), 0.285, 0.04, 10, Color(0.3, 0.28, 0.1))
	m.caixa(b + Vector3(0.0, 0.42, 0.275), Vector3(0.22, 0.22, 0.01), Color(0.08, 0.08, 0.08), Vector3(0, 0, 45))
	loja._malha_brilho(Color(0.6, 1.0, 0.3), 1.6).cilindro(b + Vector3(0, 0.86, 0), 0.22, 0.02, 10, Color.WHITE)
	_poca(b + Vector3(0.1, 0.013, 0.42), 0.3, Color(0.6, 1.0, 0.3), 1.2)
	_ocupa("barril", b + Vector3(0, 0.44, 0), Vector3(0.56, 0.9, 0.56))
	_luz(b + Vector3(0, 1.2, 0.3), Color(0.55, 1.0, 0.3), 1.8, 0.8)
	# Máscaras penduradas em cima da cortiça.
	m.viga(Vector3(1.05, 3.42, -4.93), Vector3(3.2, 3.42, -4.93), Vector2(0.05, 0.05), Color(0.4, 0.3, 0.2))
	for i in 4:
		var mascara := MalhaLowPoly.new()
		desenhar_mascara(mascara, Vector3(0, -0.36, 0.08), 1.15)
		mascara.viga(Vector3(-0.1, -0.24, 0.02), Vector3(0, 0, 0), Vector2(0.02, 0.02), Color(0.1, 0.1, 0.1))
		mascara.viga(Vector3(0.1, -0.24, 0.02), Vector3(0, 0, 0), Vector2(0.02, 0.02), Color(0.1, 0.1, 0.1))
		_pendurar(_peca(mascara, Vector3(1.35 + i * 0.52, 3.4, -4.88), Vector3(0, 6.0 * (i - 1.5), 0)), 2.2)
	# Cartaz rasgado ao meio: um zigue-zague de parede de cima a baixo.
	var antes := 0.12
	for i in 9:
		var y := 1.45 - i * 0.363
		var x := 0.2 * (1.0 if i % 2 == 0 else -0.8)
		var a := _no_cartaz(antes, y)
		var c := _no_cartaz(x, y - 0.363)
		for k in 2:
			var l := Vector3([0.085, 0.06][k], 0, 0)
			var frente := Vector3(0, 0, 0.004 * k)
			m.quad(c - l + frente, c + l + frente, a + l + frente, a - l + frente, [Color(0.95, 0.93, 0.85), Color(0.2, 0.19, 0.21)][k], Vector3(0, 0, 1))
		antes = x
	if not _ate(6):
		return
	# Só enquanto a noite não acaba: verde entrando pela vitrine, cinza caindo.
	var verde := SpotLight3D.new()
	verde.position = Vector3(-3.6, 3.4, -9.0)
	verde.light_color = Color(0.5, 1.0, 0.3)
	verde.light_energy = 13.0
	verde.spot_range = 13.0
	verde.spot_angle = 42.0
	add_child(verde)
	verde.look_at(Vector3(-2.6, 0.4, -1.5), Vector3.UP)
	_luz(Vector3(-3.4, 1.9, -5.7), Color(0.5, 1.0, 0.3), 5.5, 3.4)
	_luz(Vector3(2.4, 2.2, -8.6), Color(0.5, 1.0, 0.3), 5.0, 0.9)
	var cinza := CPUParticles3D.new()
	cinza.amount = 90
	cinza.lifetime = 6.0
	cinza.preprocess = 6.0
	cinza.position = Vector3(0, 5.0, -13.2)
	cinza.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cinza.emission_box_extents = Vector3(13, 0.5, 7.6)
	cinza.direction = Vector3(0.2, -1, 0)
	cinza.spread = 20.0
	cinza.gravity = Vector3(0.08, -0.06, 0)
	cinza.initial_velocity_min = 0.5
	cinza.initial_velocity_max = 0.9
	cinza.color = Color(0.62, 0.64, 0.6, 0.85)
	cinza.mesh = Materiais.malha_particula(0.07, false)
	cinza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	SistemaDeClima.soltar_particulas(self, cinza)


## Máscara de gás (serve no rosto do Seu Zé também). `c` = entre os olhos.
static func desenhar_mascara(m: MalhaLowPoly, c: Vector3, e := 1.0) -> void:
	var borracha := Color(0.13, 0.14, 0.13)
	m.caixa(c + Vector3(0, -0.05, 0) * e, Vector3(0.25, 0.27, 0.1) * e, borracha)
	for x: float in [-1.0, 1.0]:
		m.cilindro(c + Vector3(0.062 * x, 0.02, 0.045) * e, 0.05 * e, 0.03 * e, 8, Color(0.62, 0.8, 0.45), Vector3(90, 0, 0))
		m.cilindro(c + Vector3(0.1 * x, -0.14, 0.03) * e, 0.048 * e, 0.08 * e, 8, Color(0.5, 0.52, 0.48), Vector3(90, 0, 40.0 * x))
	m.cilindro(c + Vector3(0, -0.13, 0.05) * e, 0.05 * e, 0.05 * e, 8, Color(0.3, 0.31, 0.3), Vector3(90, 0, 0))


## Marco Zero: a parede caiu, amanheceu e a turma mora aqui.
func _marco_zero() -> void:
	var m := loja.malha
	# Entulho onde era a vitrine: baixo, para a cidade aparecer.
	for i in 26:
		var x := -5.7 + 4.6 * fposmod(i * 0.371, 1.0)
		var tam := 0.14 + 0.2 * fposmod(i * 0.617, 1.0)
		m.caixa(Vector3(x, tam * 0.4, -5.05 + 0.55 * sin(i * 2.1)), Vector3(tam * 1.4, tam, tam), [Color(0.42, 0.28, 0.24), Color(0.5, 0.48, 0.46), Color(0.3, 0.3, 0.33)][i % 3], Vector3(i * 23.0, i * 51.0, i * 17.0))
	for i in 5:
		m.viga(Vector3(-5.6 + i * 1.05, 3.62, -2.5), Vector3(-5.5 + i * 1.07, 3.3 - 0.12 * (i % 3), -2.95 - 0.1 * (i % 2)), Vector2(0.025, 0.025), Color(0.45, 0.25, 0.16))
	# Varal de ponta a ponta do buraco.
	var a := Vector3(-5.6, 3.15, -4.5)
	var b := Vector3(-1.0, 3.2, -4.75)
	var meio := (a + b) * 0.5 - Vector3(0, 0.22, 0)
	m.viga(a, meio, Vector2(0.015, 0.015), Color(0.9, 0.9, 0.86))
	m.viga(meio, b, Vector2(0.015, 0.015), Color(0.9, 0.9, 0.86))
	var roupas := [["camisa", Color(0.45, 0.6, 0.4)], ["meia", Color(0.95, 0.95, 0.9)], ["camisa", Color(0.55, 0.35, 0.7)], ["calca", Color(0.25, 0.32, 0.5)], ["camisa", Color(0.95, 0.55, 0.2)], ["meia", Color(0.9, 0.35, 0.45)], ["camisa", Color(0.13, 0.13, 0.14)]]
	for i in roupas.size():
		var f := (i + 0.7) / (roupas.size() + 0.4)
		var q := a.lerp(meio, f * 2.0) if f < 0.5 else meio.lerp(b, f * 2.0 - 1.0)
		var pano := MalhaLowPoly.new()
		var cor: Color = roupas[i][1]
		match roupas[i][0]:
			"camisa":
				pano.caixa(Vector3(0, -0.26, 0), Vector3(0.34, 0.46, 0.02), cor)
				for x: float in [-1.0, 1.0]:
					pano.caixa(Vector3(0.23 * x, -0.12, 0), Vector3(0.17, 0.15, 0.02), cor.darkened(0.1), Vector3(0, 0, -28.0 * x))
			"calca":
				pano.caixa(Vector3(0, -0.1, 0), Vector3(0.32, 0.18, 0.02), cor)
				for x: float in [-1.0, 1.0]:
					pano.caixa(Vector3(0.085 * x, -0.4, 0), Vector3(0.14, 0.46, 0.02), cor.darkened(0.06))
			_:
				for x: float in [-1.0, 1.0]:
					pano.caixa(Vector3(0.08 * x, -0.14, 0), Vector3(0.09, 0.26, 0.02), cor)
					pano.caixa(Vector3(0.08 * x + 0.03, -0.28, 0), Vector3(0.15, 0.07, 0.02), cor.darkened(0.15))
		_pendurar(_peca(pano, q), 5.0)
	# Colchões, cobertor, travesseiro e o fogareiro com a panela.
	for c: Array in [[Vector3(2.15, 0.0, 0.0), 8.0, Color(0.62, 0.68, 0.8), Color(0.75, 0.25, 0.22)], [Vector3(-2.7, 0.0, 2.75), 82.0, Color(0.8, 0.72, 0.58), Color(0.25, 0.5, 0.42)]]:
		var colchao := MalhaLowPoly.new()
		colchao.caixa(Vector3(0, 0.08, 0), Vector3(0.95, 0.16, 1.7), c[2])
		for i in 4:
			colchao.caixa(Vector3(0, 0.163, -0.6 + i * 0.4), Vector3(0.95, 0.004, 0.05), (c[2] as Color).darkened(0.25))
		colchao.caixa(Vector3(0.03, 0.19, 0.42), Vector3(1.0, 0.07, 0.8), c[3], Vector3(0, 6, 0))
		colchao.caixa(Vector3(0, 0.22, -0.65), Vector3(0.6, 0.12, 0.3), Color(0.94, 0.92, 0.86), Vector3(0, -8, 0))
		_peca(colchao, c[0], Vector3(0, c[1], 0))
	_ocupa("colchão", Vector3(2.15, 0.14, 0.0), Vector3(1.2, 0.28, 1.8))
	var fogo := Vector3(0.45, 0, 0.35)
	m.cilindro(fogo, 0.17, 0.12, 8, Color(0.3, 0.42, 0.62))
	m.cilindro(fogo + Vector3(0, 0.12, 0), 0.05, 0.05, 8, Color(0.2, 0.2, 0.22))
	loja._malha_brilho(Color(0.35, 0.6, 1.0), 2.2).cilindro(fogo + Vector3(0, 0.165, 0), 0.08, 0.03, 8, Color.WHITE, Vector3.ZERO, 0.04)
	m.cilindro(fogo + Vector3(0, 0.2, 0), 0.15, 0.13, 10, Color(0.62, 0.64, 0.67))
	m.cilindro(fogo + Vector3(0, 0.325, 0), 0.13, 0.01, 10, Color(0.85, 0.5, 0.2))
	m.viga(fogo + Vector3(0.15, 0.3, 0), fogo + Vector3(0.4, 0.33, 0.06), Vector2(0.03, 0.02), Color(0.1, 0.1, 0.1))
	_ocupa("fogareiro", fogo + Vector3(0, 0.17, 0), Vector3(0.4, 0.34, 0.4))
	_vapor(fogo + Vector3(0, 0.38, 0))
	# O cartaz virou alvo: anéis, dardos e os furos de quem erra.
	for i in 2:
		var raio: float = [0.86, 0.5][i]
		for k in 16:
			var t := TAU * k / 16.0
			var u := TAU * (k + 1) / 16.0
			m.viga(_no_cartaz(cos(t) * raio, 0.28 + sin(t) * raio, 0.34), _no_cartaz(cos(u) * raio, 0.28 + sin(u) * raio, 0.34), Vector2(0.006, 0.075), [Constantes.COR_VERMELHO, Constantes.COR_PAPEL][i])
	m.cilindro(_no_cartaz(0, 0.28, 0.33), 0.1, 0.012, 10, Constantes.COR_VERMELHO, Vector3(90, 0, 0))
	for d: Array in [[0.05, 0.33, Color(0.95, 0.8, 0.2)], [-0.52, 0.72, Color(0.3, 0.7, 0.95)], [0.62, -0.1, Color(0.95, 0.35, 0.5)], [0.95, -0.95, Color(0.4, 0.85, 0.35)]]:
		var onde := _no_cartaz(d[0], d[1], 0.3)
		var rabo := onde + Vector3(0.03, 0.05, 0.2)
		m.viga(onde, rabo, Vector2(0.03, 0.03), Color(0.85, 0.86, 0.9))
		m.caixa(rabo, Vector3(0.15, 0.022, 0.09), d[2], Vector3(0, 0, 45))
		m.caixa(rabo, Vector3(0.022, 0.15, 0.09), d[2], Vector3(0, 0, 45))
	# A lata, numa moldura em cima da porta.
	var quadro := Vector3(0, 3.14, -4.95)
	m.caixa(quadro, Vector3(0.74, 0.6, 0.05), Color(0.78, 0.58, 0.2))
	m.caixa(quadro + Vector3(0, 0, 0.022), Vector3(0.6, 0.46, 0.02), Color(0.93, 0.9, 0.8))
	var lata := PecasDeCena.lata_esmagada()
	lata.position = quadro + Vector3(0, 0.04, 0.05)
	lata.rotation_degrees = Vector3(72, 0, 0)
	lata.scale = Vector3.ONE * 1.9
	add_child(lata)
	_texto("NÃO BEBEMOS", quadro + Vector3(0, -0.17, 0.036), Vector3.ZERO, 0.0015, Color(0.15, 0.13, 0.12), TemaDaInterface.fonte_marcador())
	var foco := SpotLight3D.new()
	foco.position = Vector3(0, 3.5, -3.9)
	foco.light_color = Color(1.0, 0.86, 0.6)
	foco.light_energy = 2.4
	foco.spot_range = 2.0
	foco.spot_angle = 24.0
	add_child(foco)
	foco.look_at(quadro, Vector3.UP)
	# O sol entra pelo buraco.
	var sol := SpotLight3D.new()
	sol.position = Vector3(-7.5, 6.0, -13.0)
	sol.light_color = Color(1.0, 0.72, 0.45)
	sol.light_energy = 34.0
	sol.spot_range = 24.0
	sol.spot_angle = 24.0
	add_child(sol)
	sol.look_at(Vector3(-2.4, 0.2, -1.2), Vector3.UP)
	_moradores()


func _vapor(p: Vector3) -> void:
	var v := CPUParticles3D.new()
	v.amount = 7
	v.lifetime = 1.6
	v.position = p
	v.direction = Vector3.UP
	v.spread = 12.0
	v.gravity = Vector3(0, 0.12, 0)
	v.initial_velocity_min = 0.2
	v.initial_velocity_max = 0.32
	v.color = Color(0.95, 0.95, 0.95, 0.4)
	v.mesh = Materiais.malha_particula(0.07, false)
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(v)


## Gente voltando para a rua, e uma criança num skate. Andam na frente do buraco da parede; na escolha do
## skatista a calçada é da fila, e só a vizinha continua ali.
## Chegam um por quadro, para a loja abrir no mesmo tempo de sempre.
func _moradores() -> void:
	for info: Array in [["senhora", Vector3(-4.6, 0, -8.4), 0.42], ["sucateiro", Vector3(3, 0, -10.6), -0.5], ["motoboy", Vector3(-9, 0, -7.4), 0.6]]:
		_a_chegar.append(_passante.bind(info[0], info[1], info[2]))
	_a_chegar.append(_vizinha_na_calcada)
	_a_chegar.append(_crianca_de_skate)


## Quem falta chegar, de uma vez (testes).
func montar_tudo() -> void:
	while not _a_chegar.is_empty():
		(_a_chegar.pop_front() as Callable).call()


func _passante(quem: String, onde: Vector3, passo: float) -> void:
	var rig := ModeloHumanoide.criar(MoradorDoMapa.GENTE[quem]["aparencia"])
	add_child(rig)
	rig.position = onde
	rig.rotation.y = PI * 0.5 * signf(passo)
	rig.tocar(&"andar", 0.0, 0.8)
	_gente.append([rig, passo])


## Na calçada da loja (aparece na escolha do skatista).
func _vizinha_na_calcada() -> void:
	var vizinha := ModeloHumanoide.criar(MoradorDoMapa.GENTE["senhora"]["aparencia"].merged({"camisa": Color(0.85, 0.55, 0.3), "cor_cabelo": Color(0.3, 0.22, 0.18)}, true))
	add_child(vizinha)
	vizinha.position = Vector3(0.66, 0, -5.62)
	vizinha.rotation.y = PI * 1.05
	vizinha.tocar(&"parado")


func _crianca_de_skate() -> void:
	var crianca := Node3D.new()
	add_child(crianca)
	var shape := ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas().merged({"deck": "deck_basico"}, true))
	crianca.add_child(shape)
	var rig := ModeloHumanoide.criar({"corpo": "masculino", "cabelo": "Hair_SimpleParted", "cor_cabelo": Color(0.2, 0.14, 0.1), "pele": Color(0.62, 0.42, 0.3), "camisa": Color(0.95, 0.8, 0.2), "tipo_manga": 1,
		"calca": Color(0.25, 0.35, 0.6), "tipo_calca": 1, "meias": true, "acessorios": ["bone_tras"]})
	crianca.add_child(rig)
	rig.scale *= 0.68
	rig.position.y = 0.13
	rig.rotation.y = -PI * 0.42
	rig.tocar(&"parado")
	rig.definir_influencia_pose(1.0)
	rig.aplicar_imediato({"quadril_pos": Vector3(0, -0.14, 0), "tronco": Vector3(12, 20, 0), "cabeca": Vector3(-6, 45, 0), "braco_e": Vector3(0, 0, 70), "antebraco_e": Vector3(-14, 0, 0),
		"braco_d": Vector3(0, 0, -76), "antebraco_d": Vector3(-14, 0, 0), "perna_e": Vector3(-34, 0, 14), "canela_e": Vector3(50, 0, 0), "perna_d": Vector3(-30, 0, -14), "canela_d": Vector3(50, 0, 0)})
	crianca.position = Vector3(-6, 0.0, -6.9)
	_gente.append([crianca, 2.2])


# --- Quadro a quadro -----------------------------------------------------------------------------------------
func _process(delta: float) -> void:
	_tempo += delta
	if not _a_chegar.is_empty():
		(_a_chegar.pop_front() as Callable).call()
	_passar_trem(delta)
	if dados.espera_da_sirene > 0.0:
		_ate_a_sirene -= delta
		if _ate_a_sirene <= 0.0:
			_ate_a_sirene = dados.espera_da_sirene
			Audio.tocar("sirene", -27.0, 0.05, 0.8)
	for p: Array in _pendurados:
		var no: Node3D = p[0]
		var forca := deg_to_rad(float(p[1])) * (1.0 + 4.0 * trem)
		no.rotation = (p[4] as Vector3) + Vector3(sin(_tempo * float(p[2]) * (1.0 + trem) + float(p[3])) * forca * 0.5, 0, sin(_tempo * float(p[2]) * 1.3 + float(p[3])) * forca)
	for i in _fios.size():
		_fios[i].visible = Configuracoes.reduzir_efeitos or int(_tempo * 1.6) % 2 == i
	for g: Array in _gente:
		var no: Node3D = g[0]
		no.position.x += float(g[1]) * delta
		no.visible = not loja.la_fora()
		if absf(no.position.x) > 14.0 and signf(no.position.x) == signf(float(g[1])):
			g[1] = -float(g[1])
		var alvo := PI * 0.5 * signf(float(g[1]))
		no.rotation.y = rotate_toward(no.rotation.y, alvo, delta * 3.0)


## O trem passa embaixo: som, luz que pisca e tudo que está pendurado balança.
func _passar_trem(delta: float) -> void:
	if dados.espera_do_trem <= 0.0:
		return
	if _t_trem < 0.0:
		_ate_o_trem -= delta
		if _ate_o_trem <= 0.0:
			chamar_trem()
		return
	_t_trem += delta
	var f := _t_trem / DURACAO_DO_TREM
	trem = clampf(sin(clampf(f, 0.0, 1.0) * PI) * 1.4, 0.0, 1.0)
	if f >= 1.0:
		trem = 0.0
		_t_trem = -1.0
		_ate_o_trem = dados.espera_do_trem


func chamar_trem() -> void:
	_t_trem = 0.0
	Audio.tocar("trem", -14.0, 0.04, 0.8)
