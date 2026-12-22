class_name NomeDaFase
extends Node3D
## O nome da fase como objeto do lugar: muro pichado, neon falhando, placa de estação balançando,
## letreiro de parque com lâmpadas, placa de perigo enferrujada ou placa de rua torta. Só número e
## nome. A entrada (EntradaDaFase) passa por ele; depois ele fica ali, no caminho do skatista.

enum Estilo { MURO, NEON, ESTACAO, PARQUE, PERIGO, RUA }

const ESTILOS := {"pista_velha": Estilo.MURO, "pizzaria": Estilo.NEON, "metro": Estilo.ESTACAO, "glub_park": Estilo.PARQUE,
	"usina": Estilo.PERIGO, "marco_zero": Estilo.RUA}
## Altura do meio do letreiro em cada estilo (a câmera olha para cá).
const ALTURA := {Estilo.MURO: 1.9, Estilo.NEON: 4.7, Estilo.ESTACAO: 4.5, Estilo.PARQUE: 4.7, Estilo.PERIGO: 4.4, Estilo.RUA: 5.0}
const MEIA_LARGURA := 4.6

var estilo := Estilo.MURO
## Número da fase (nas pistas bônus, "B").
var numero := "1"
var nome := ""
var _parte: Node3D
var _letras: Array[Label3D] = []
var _escorridos: Array[MeshInstance3D] = []
var _lampadas: Array[MeshInstance3D] = []
var _brilho: StandardMaterial3D
var _luz: OmniLight3D
var _t := 0.0


static func criar(novo_estilo: Estilo, novo_numero: String, novo_nome: String) -> NomeDaFase:
	var n := NomeDaFase.new()
	n.name = "NomeDaFase"
	n.estilo = novo_estilo
	n.numero = novo_numero
	n.nome = novo_nome.to_upper()
	return n


func alvo() -> Vector3:
	return global_transform * Vector3(0, ALTURA[estilo], 0)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_parte = Node3D.new()
	add_child(_parte)
	var m := MalhaLowPoly.new()  # parado
	var p := MalhaLowPoly.new()  # o que balança
	_brilho = StandardMaterial3D.new()
	_brilho.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match estilo:
		Estilo.MURO:
			_muro(m)
		Estilo.NEON:
			_neon(m)
		Estilo.ESTACAO:
			_estacao(m, p)
		Estilo.PARQUE:
			_parque(m)
		Estilo.PERIGO:
			_perigo(m)
		Estilo.RUA:
			_rua(m, p)
	for par: Array in [[m, self], [p, _parte]]:
		if not (par[0] as MalhaLowPoly).esta_vazia():
			(par[1] as Node3D).add_child(PontoDoMundo.instancia_de(par[0]))
	_atualizar()


func _texto(texto: String, fonte: Font, tamanho: int, cor: Color, p: Vector3, pai: Node3D, largura := 8.4, contorno := 0) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = fonte
	r.font_size = tamanho
	r.modulate = cor
	r.outline_size = contorno
	r.outline_modulate = Constantes.COR_PRETO
	r.double_sided = false
	r.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var medida := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	r.pixel_size = minf(0.012, largura / maxf(medida, 1.0))
	r.position = p
	pai.add_child(r)
	_letras.append(r)
	return r


func _colisao(p: Vector3, t: Vector3) -> void:
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	corpo.collision_mask = 0
	var f := CollisionShape3D.new()
	var c := BoxShape3D.new()
	c.size = t
	f.shape = c
	f.position = p
	corpo.add_child(f)
	add_child(corpo)


func _acender(cor: Color, p: Vector3) -> void:
	_brilho.albedo_color = cor
	_luz = OmniLight3D.new()
	_luz.light_color = cor
	_luz.omni_range = 11.0
	_luz.light_energy = 2.2
	_luz.shadow_enabled = false
	_luz.position = p
	add_child(_luz)


## Dois postes nas pontas, com passagem livre por baixo.
func _postes(m: MalhaLowPoly, altura: float, cor: Color, grossura := 0.28) -> void:
	for x: float in [-MEIA_LARGURA, MEIA_LARGURA]:
		m.viga(Vector3(x, 0, 0), Vector3(x, altura, 0), Vector2(grossura, grossura), cor)
		m.caixa(Vector3(x, 0.15, 0), Vector3(0.8, 0.3, 0.8), Color(0.5, 0.48, 0.46))
		_colisao(Vector3(x, altura * 0.5, 0), Vector3(0.4, altura, 0.4))


func _muro(m: MalhaLowPoly) -> void:
	var cor := Color(0.78, 0.7, 0.6)
	m.caixa(Vector3(0, 1.75, 0), Vector3(8.2, 3.5, 0.45), cor)
	m.caixa(Vector3(0, 3.55, 0), Vector3(8.5, 0.2, 0.65), cor.darkened(0.25))
	for i in 9:
		m.caixa(Vector3(-3.6 + (i * 37 % 73) * 0.1, 0.3 + (i * 53 % 29) * 0.1, 0.23), Vector3(0.7, 0.26, 0.02), Color(0.66, 0.36, 0.28))
	m.caixa(Vector3(3.8, 3.5, 0), Vector3(0.9, 0.7, 0.7), cor.darkened(0.4), Vector3(0, 0, 30))
	_colisao(Vector3(0, 1.75, 0), Vector3(8.2, 3.5, 0.5))
	_texto(numero, TemaDaInterface.fonte_grafite(), 230, Constantes.COR_VERMELHO, Vector3(-3.15, 2.35, 0.27), self, 2.0, 18)
	_texto(nome, TemaDaInterface.fonte_grafite(), 180, Constantes.COR_VERDE_ACIDO, Vector3(0.65, 1.75, 0.28), self, 6.2, 18)
	# Tinta escorrendo: cresce com o tempo.
	for i in 9:
		var tinta := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.055, 1.0, 0.02)
		tinta.mesh = caixa
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Constantes.COR_VERMELHO if i < 2 else Constantes.COR_VERDE_ACIDO
		tinta.material_override = mat
		tinta.position = Vector3((-3.6 + i * 0.6) if i < 2 else (-2.1 + (i - 2) * 0.85), 1.45, 0.26)
		add_child(tinta)
		_escorridos.append(tinta)


func _neon(m: MalhaLowPoly) -> void:
	_postes(m, 5.8, Color(0.3, 0.28, 0.3))
	m.caixa(Vector3(0, 4.7, 0), Vector3(9.2, 2.3, 0.3), Color(0.2, 0.09, 0.09))
	for y: float in [3.5, 5.9]:
		m.caixa(Vector3(0, y, 0), Vector3(9.5, 0.14, 0.42), Color(0.82, 0.18, 0.13))
	_texto(numero, TemaDaInterface.fonte_titulo(), 190, Color(1.0, 0.36, 0.26), Vector3(-3.7, 4.7, 0.18), self, 1.5)
	_texto(nome, TemaDaInterface.fonte_titulo(), 150, Color(1.0, 0.88, 0.42), Vector3(0.75, 4.7, 0.18), self, 6.9)
	_acender(Color(1.0, 0.5, 0.3), Vector3(0, 4.6, 1.6))


func _estacao(m: MalhaLowPoly, p: MalhaLowPoly) -> void:
	_postes(m, 6.2, Color(0.5, 0.52, 0.56))
	m.viga(Vector3(-MEIA_LARGURA, 6.1, 0), Vector3(MEIA_LARGURA, 6.1, 0), Vector2(0.24, 0.24), Color(0.5, 0.52, 0.56))
	_parte.position = Vector3(0, 6.0, 0)
	for x: float in [-3.4, 3.4]:
		p.viga(Vector3(x, 0, 0), Vector3(x, -0.75, 0), Vector2(0.06, 0.06), Color(0.2, 0.2, 0.22))
	p.caixa(Vector3(0, -1.5, 0), Vector3(8.6, 1.5, 0.2), Color(0.12, 0.28, 0.7))
	p.caixa(Vector3(0, -2.18, 0.02), Vector3(8.6, 0.16, 0.2), Color(0.95, 0.8, 0.15))
	p.cilindro(Vector3(-3.5, -1.45, 0.08), 0.56, 0.06, 14, Color(0.95, 0.8, 0.15), Vector3(90, 0, 0))
	_texto(numero, TemaDaInterface.fonte_titulo(), 120, Constantes.COR_PRETO, Vector3(-3.5, -1.45, 0.18), _parte, 0.8)
	_texto(nome, TemaDaInterface.fonte_titulo(), 120, Color(0.96, 0.96, 0.92), Vector3(0.6, -1.42, 0.14), _parte, 6.6)


## Fica na boca do mascote (Glub Park) ou, na pista bônus, num pórtico próprio.
func _parque(m: MalhaLowPoly) -> void:
	var creme := Color(0.95, 0.92, 0.8)
	var y: float = ALTURA[estilo]
	if Corrida.em_bonus():
		_postes(m, 5.8, creme)
	m.caixa(Vector3(0, y, 0), Vector3(9.0, 1.7, 0.26), Color(0.93, 0.36, 0.32))
	m.caixa(Vector3(0, y, -0.02), Vector3(9.4, 2.1, 0.2), creme)
	_texto(numero, TemaDaInterface.fonte_titulo(), 150, Color(1.0, 0.88, 0.35), Vector3(-3.7, y, 0.16), self, 1.0, 14)
	_texto(nome, TemaDaInterface.fonte_titulo(), 140, creme, Vector3(0.6, y, 0.16), self, 6.4, 14)
	var bola := SphereMesh.new()
	bola.radius = 0.13
	bola.height = 0.26
	bola.radial_segments = 6
	bola.rings = 3
	for i in 26:
		var t := i / 26.0 * 22.0
		var q := Vector3(-4.55 + t, 0.93, 0) if t < 9.1 else (Vector3(4.55, 0.93 - (t - 9.1), 0) if t < 10.96 else (Vector3(4.55 - (t - 10.96), -0.93, 0) if t < 20.06 else Vector3(-4.55, -0.93 + (t - 20.06), 0)))
		var l := MeshInstance3D.new()
		l.mesh = bola
		l.material_override = _brilho
		l.position = q + Vector3(0, y, 0.14)
		add_child(l)
		_lampadas.append(l)
	_acender(Color(1.0, 0.9, 0.5), Vector3(0, y, 1.8))


func _perigo(m: MalhaLowPoly) -> void:
	var ferrugem := Color(0.5, 0.28, 0.16)
	_postes(m, 5.8, ferrugem)
	m.caixa(Vector3(0, 4.4, 0), Vector3(9.2, 2.5, 0.16), Color(0.9, 0.72, 0.14))
	for i in 12:
		for y: float in [3.3, 5.5]:
			m.caixa(Vector3(-4.2 + i * 0.76, y, 0.09), Vector3(0.3, 0.24, 0.03), Color(0.12, 0.11, 0.11), Vector3(0, 0, -28))
	for q: Array in [[-4.0, 5.1, 0.8], [3.9, 3.8, 1.0], [1.5, 3.6, 0.6], [-1.8, 5.3, 0.5]]:
		m.caixa(Vector3(q[0], q[1], 0.085), Vector3(q[2], float(q[2]) * 0.6, 0.02), ferrugem, Vector3(0, 0, 25))
	# Triângulo com o número dentro.
	m.triangulo(Vector3(-4.35, 3.65, 0.12), Vector3(-2.55, 3.65, 0.12), Vector3(-3.45, 5.25, 0.12), Color(0.12, 0.11, 0.11))
	_texto(numero, TemaDaInterface.fonte_titulo(), 110, Color(0.95, 0.78, 0.15), Vector3(-3.45, 4.2, 0.15), self, 0.8)
	_texto(nome, TemaDaInterface.fonte_titulo(), 140, Color(0.12, 0.11, 0.11), Vector3(0.95, 4.4, 0.12), self, 6.3)


func _rua(m: MalhaLowPoly, p: MalhaLowPoly) -> void:
	var metal := Color(0.45, 0.42, 0.4)
	for i in 6:
		var a := TAU * i / 6.0
		m.caixa(Vector3(cos(a) * 1.1, 0.25, sin(a) * 1.1), Vector3(1.2, 0.7, 0.9), Color(0.32, 0.29, 0.28), Vector3(i * 9, rad_to_deg(a), i * 13))
	_parte.rotation.z = deg_to_rad(-9.0)
	p.viga(Vector3(0, -1.5, 0), Vector3(0, 6.6, 0), Vector2(0.26, 0.26), metal)
	p.caixa(Vector3(0.5, 5.2, 0.14), Vector3(7.8, 1.35, 0.12), Color(0.14, 0.34, 0.24), Vector3(0, 0, 3))
	p.caixa(Vector3(0.5, 5.2, 0.1), Vector3(8.1, 1.6, 0.1), Color(0.86, 0.84, 0.76), Vector3(0, 0, 3))
	p.caixa(Vector3(-0.2, 3.85, 0.14), Vector3(1.5, 1.1, 0.12), Color(0.8, 0.2, 0.14), Vector3(0, 0, -7))
	p.caixa(Vector3(4.2, 4.95, 0.16), Vector3(0.9, 0.9, 0.14), Color(0.2, 0.14, 0.12), Vector3(0, 0, 40))
	_colisao(Vector3(0, 1.0, 0), Vector3(2.2, 2.0, 2.0))
	_texto(nome, TemaDaInterface.fonte_titulo(), 130, Color(0.95, 0.94, 0.88), Vector3(0.4, 5.2, 0.22), _parte, 6.6).rotation.z = deg_to_rad(3)
	_texto(numero, TemaDaInterface.fonte_titulo(), 120, Color(0.95, 0.94, 0.88), Vector3(-0.2, 3.85, 0.22), _parte, 0.9).rotation.z = deg_to_rad(-7)


func _process(delta: float) -> void:
	_t += delta
	_atualizar()


func _atualizar() -> void:
	var suave := Configuracoes.reduzir_efeitos
	match estilo:
		Estilo.MURO:
			for i in _escorridos.size():
				var c := clampf(_t * 0.35 - (i * 7 % 5) * 0.07, 0.02, 0.45 + 0.25 * (i % 3))
				_escorridos[i].scale.y = c
				_escorridos[i].position.y = 1.5 - c * 0.5
			if _t > 5.0:
				set_process(false)
		Estilo.NEON:
			# Falha em soluços (parado com "reduzir efeitos").
			var falha := not suave and (fmod(_t, 2.7) < 0.09 or (fmod(_t, 2.7) > 0.2 and fmod(_t, 2.7) < 0.27))
			_letras[1].modulate = Color(0.4, 0.2, 0.12) if falha else Color(1.0, 0.88, 0.42)
			_luz.light_energy = 0.5 if falha else 2.2
		Estilo.ESTACAO:
			_parte.rotation.x = sin(_t * 1.9) * (0.05 if suave else 0.16)
			_parte.rotation.z = sin(_t * 1.3 + 0.6) * 0.03
		Estilo.PARQUE:
			if not suave:
				var passo := int(_t * 6.0)
				for i in _lampadas.size():
					_lampadas[i].visible = (i + passo) % 3 != 0
