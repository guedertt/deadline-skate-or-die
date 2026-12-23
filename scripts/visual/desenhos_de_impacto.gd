class_name DesenhosDeImpacto
extends Node
## O desenho que cada fita deixa no chão por um instante: forma e cor só dela, para reconhecer de longe. É tinta chapada
## rente ao chão, menor que a onda da classe, e some em meio segundo. O domínio enfeita: bronze ganha uma cópia por
## dentro, prata solta lascas e ouro fica com borda dourada e uma volta a mais.

const DURACAO := 0.55
const MAXIMO := 5

## Linhas do desenho em raio 1 (X, Z), com a frente para -Z. Cada linha é [pontos, fechada].
static var _malhas := {}

var _nos: Array[Node3D] = []
var _proximo := 0
## Quantos já saíram e o último ("forma", domínio): testes.
var mostrados := 0
var ultimo := ["", 0]


static func _circulo(raio := 1.0, n := 20, de := 0.0, ate := TAU) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n + (0 if is_equal_approx(ate - de, TAU) else 1):
		var a := de + (ate - de) * i / n
		p.append(Vector2(sin(a), -cos(a)) * raio)
	return p


static func _dentes(n: int, fora: float, dentro: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n * 2:
		var a := TAU * i / (n * 2)
		p.append(Vector2(sin(a), -cos(a)) * (fora if i % 2 == 0 else dentro))
	return p


static func _pontos(lista: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in range(0, lista.size(), 2):
		p.append(Vector2(lista[i], lista[i + 1]))
	return p


static func linhas(forma: String) -> Array:
	match forma:
		"anel":
			return [[_circulo(), true]]
		"duplo":
			return [[_circulo(), true], [_circulo(0.62), true]]
		"estrela":
			return [[_dentes(5, 1.0, 0.42), true]]
		"flor":
			return [[_dentes(8, 1.0, 0.7), true], [_circulo(0.3, 10), true]]
		"serra":
			return [[_dentes(14, 1.0, 0.82), true]]
		"triangulo":
			return [[_circulo(1.0, 3), true], [_circulo(0.45, 3), true]]
		"quadrado":
			return [[_pontos([-0.8, -0.8, 0.8, -0.8, 0.8, 0.8, -0.8, 0.8]), true], [_pontos([-0.8, 0.0, 0.8, 0.0]), false]]
		"espiral":
			var p := PackedVector2Array()
			for i in 34:
				var a := i * 0.42
				p.append(Vector2(sin(a), -cos(a)) * (0.12 + 0.88 * i / 33.0))
			return [[p, false]]
		"cruz":
			return [[_pontos([0, -1, 0, 1]), false], [_pontos([-1, 0, 1, 0]), false], [_circulo(0.4, 10), true]]
		"xis":
			return [[_pontos([-0.75, -0.75, 0.75, 0.75]), false], [_pontos([0.75, -0.75, -0.75, 0.75]), false]]
		"seta":
			return [[_pontos([-0.75, -0.1, 0, -1, 0.75, -0.1]), false], [_pontos([-0.75, 0.55, 0, -0.35, 0.75, 0.55]), false]]
		"raio":
			return [[_pontos([0.25, -1, -0.45, 0.1, 0.05, 0.1, -0.25, 1, 0.5, -0.2, 0.0, -0.2]), true]]
		"meia_lua":
			var p := _circulo(1.0, 14, -2.2, 2.2)
			var q := _circulo(0.72, 12, -1.7, 1.7)
			q.reverse()
			for v in q:
				p.append(v + Vector2(0, 0.24))
			return [[p, true]]
		"ferradura":
			return [[_circulo(1.0, 14, -2.4, 2.4), false], [_circulo(0.62, 12, -2.4, 2.4), false]]
		"leque":
			return [[_pontos([0, 0.5, -0.9, -0.5]), false], [_pontos([0, 0.5, -0.45, -0.85]), false], [_pontos([0, 0.5, 0, -1]), false],
				[_pontos([0, 0.5, 0.45, -0.85]), false], [_pontos([0, 0.5, 0.9, -0.5]), false]]
		"coroa":
			return [[_pontos([-0.85, 0.6, -0.95, -0.5, -0.45, 0.0, 0, -0.9, 0.45, 0.0, 0.95, -0.5, 0.85, 0.6]), true]]
		"ziguezague":
			return [[_pontos([-0.3, 1, -0.75, 0.5, -0.15, 0.1, -0.75, -0.4, -0.3, -1]), false], [_pontos([0.3, 1, 0.75, 0.5, 0.15, 0.1, 0.75, -0.4, 0.3, -1]), false]]
		"trilhos":
			return [[_pontos([-0.4, 1, -0.4, -1]), false], [_pontos([0.4, 1, 0.4, -1]), false], [_pontos([-0.7, 0.5, 0.7, 0.5]), false],
				[_pontos([-0.7, 0, 0.7, 0]), false], [_pontos([-0.7, -0.5, 0.7, -0.5]), false]]
	return []


static func malha(forma: String) -> ArrayMesh:
	if not _malhas.has(forma):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for linha: Array in linhas(forma):
			_fita(st, linha[0], linha[1], 0.075)
		_malhas[forma] = st.commit()
	return _malhas[forma]


static func _fita(st: SurfaceTool, p: PackedVector2Array, fechada: bool, meia: float) -> void:
	var n := p.size()
	for i in (n if fechada else n - 1):
		var a := p[i]
		var b := p[(i + 1) % n]
		var d := (b - a).normalized()
		# Um pouco além da ponta: as quinas se fecham sem calcular junção.
		var l := d.orthogonal() * meia
		a -= d * meia * 0.6
		b += d * meia * 0.6
		for v: Vector2 in [a - l, b - l, b + l, a - l, b + l, a + l]:
			st.add_vertex(Vector3(v.x, 0, v.y))


func mostrar(m: DadosDeMovimento, centro: Vector3, raio: float, dominio: int, rumo: float) -> void:
	mostrados += 1
	ultimo = [m.desenho, dominio]
	if DisplayServer.get_name() == "headless":
		return
	var reduzido := Configuracoes.reduzir_efeitos
	_por(m.desenho, centro, raio, m.cor_propria, rumo, 0.0)
	if reduzido:
		return
	if dominio >= 1:
		_por(m.desenho, centro, raio * 0.5, m.cor_propria.lerp(CaminhoDasFitas.CORES_DO_DOMINIO[dominio], 0.6), rumo, -0.9)
	if dominio >= 2:
		EfeitosVisuais.faiscas(centro + Vector3(0, 0.3, 0), CaminhoDasFitas.CORES_DO_DOMINIO[dominio], 8 + 6 * dominio)
	if dominio >= 3:
		_por(m.desenho, centro - Vector3(0, 0.02, 0), raio * 1.18, CaminhoDasFitas.CORES_DO_DOMINIO[3], rumo, 0.5)


func _por(forma: String, centro: Vector3, raio: float, cor: Color, rumo: float, giro: float) -> void:
	var no: MeshInstance3D
	if _nos.size() < MAXIMO:
		no = MeshInstance3D.new()
		no.top_level = true
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		no.material_override = mat
		add_child(no)
		_nos.append(no)
	else:
		no = _nos[_proximo]
		_proximo = (_proximo + 1) % _nos.size()
		(no.get_meta("tween") as Tween).kill()
	no.mesh = malha(forma)
	var mat := no.material_override as StandardMaterial3D
	mat.albedo_color = Color(cor, 0.95)
	no.visible = true
	no.global_position = centro + Vector3(0, 0.09 + 0.012 * _proximo, 0)
	no.rotation = Vector3(0, rumo + PI, 0)
	no.scale = Vector3(raio * 0.35, 1.0, raio * 0.35)
	var t := no.create_tween().set_parallel(true)
	no.set_meta("tween", t)
	t.tween_property(no, "scale", Vector3(raio, 1.0, raio), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(no, "rotation:y", rumo + PI + giro, DURACAO)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.25).set_delay(DURACAO - 0.25)
	t.chain().tween_callback(no.hide)
