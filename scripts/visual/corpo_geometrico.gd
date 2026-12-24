class_name CorpoGeometrico
extends RefCounted
## Corpo de "boneco" geométrico dos humanoides (direção de arte v4).
##
## Gera UMA malha com pele (skin) presa ao esqueleto do corpo-base CC0: cada peça (tronco, mangas,
## calça, tênis, cabeça grande facetada, cabelo, acessórios) é um sólido de anéis cujos vértices
## seguem um osso (ou dois, misturados, nas juntas). Assim as animações da biblioteca continuam
## valendo e cada personagem continua sendo um único desenho na GPU (importante nas hordas).
## Superfície 0 = corpo; superfície 1 = traços do rosto (olhos, sobrancelhas, boca), que o
## RostoExpressivo esconde quando põe o rosto animado por cima.
##
## Humanos (referência: bonecos estilizados de survival horror moderno-retrô): geometria
## organizada e simétrica, cabeça grande, mãos de luva, roupas de skate dos anos 2000 (camiseta
## oversized, moletom, calça baggy, tênis grosso) em cores vivas um pouco gastas.
## Zumbis: a mesma linguagem e resolução, mas assimétricos e irregulares (pescoço torto,
## mandíbula deslocada, braços de tamanhos diferentes, corcunda, roupa rasgada, feridas,
## costelas à mostra) e paleta dessaturada.

# Tipos de superfície (UV2.x) lidos por recursos/shaders/boneco.gdshader.
const TECIDO := 0
const PELE := 1
const JEANS := 2
const ESTAMPA := 3
const OLHO := 4
const FERIDA := 5
const CABELO := 6
const XADREZ := 7
const BORRACHA := 8
const METAL := 9
const GOSMA := 10

const SHADER := "res://recursos/shaders/boneco.gdshader"
## Ferida aberta: por dentro é gosma velha, nunca carne.
const COR_FERIDA := Color(0.17, 0.2, 0.08)
const COR_OSSO := Color(0.86, 0.82, 0.68)
const COR_METAL := Color(0.72, 0.72, 0.76)
const COR_TRACO := Color(0.07, 0.05, 0.05)
## Estampas do atlas (16×16 cada, lado a lado): caveira, raio, "13", anarquia, estrela, olho.
const N_ESTAMPAS := 6

static var _cache: Dictionary = {}
static var _materiais: Dictionary = {}
static var _atlas: ImageTexture

var a: Dictionary
var _esq: Skeleton3D
var _binds: Dictionary = {}
var _sup: Array = []
var _s := 0
var _xf := Transform3D.IDENTITY
var _rng := RandomNumberGenerator.new()
var _irregular := 0.0
var _zumbi := false
var _fem := false
## O que há de errado no zumbi (null nos vivos e nos chefes).
var _bizarro: CorpoBizarro
## Proporções do corpo de verdade (null = corpo-padrão). Tudo aqui é desenhado no corpo-padrão e convertido no vértice.
var _prop: ProporcoesDoCorpo
## A peça que está sendo desenhada é dura: acompanha o osso sem engordar nem esticar com ele.
var _rigido := false
## Falso enquanto desenha o que não conta no tamanho da cabeça (orelhas do capuz, cabelo nas costas).
var _mede := true
var _topo_real := 0.0
## Medidas do resultado (coordenadas do modelo em repouso).
var _cabeca_min := Vector3.INF
var _cabeca_max := -Vector3.INF
var _olhos := Vector3(0, 1.74, 0.12)
var _topo := 1.9
## Seções do tronco em repouso: [altura, meia largura, meia profundidade] (GuardaDosBracos).
var _perfil_do_tronco: Array = []
# Ossos em repouso.
var P: Dictionary = {}


## Malha (com cache) e medidas para uma aparência: {"malha", "cabeca" (AABB), "olhos", "topo"}.
static func construir(aparencia: Dictionary, esqueleto: Skeleton3D, skin: Skin, proporcoes: ProporcoesDoCorpo = null) -> Dictionary:
	var chave := var_to_str(aparencia).hash()
	if _cache.has(chave):
		return _cache[chave]
	var c := CorpoGeometrico.new()
	c._prop = proporcoes
	var resultado := c._gerar(aparencia, esqueleto, skin)
	_cache[chave] = resultado
	return resultado


## Material do boneco (compartilhado por tipo: vivo/zumbi e brilho dos olhos).
static func material(aparencia: Dictionary) -> ShaderMaterial:
	var zumbi := float(aparencia.get("zumbi", 0.0))
	var chave := "%.2f|%.2f|%.2f" % [zumbi, float(aparencia.get("brilho_olhos", 0.0)), float(aparencia.get("sujeira", 0.0))]
	if _materiais.has(chave):
		return _materiais[chave]
	var m := ShaderMaterial.new()
	m.shader = load(SHADER)
	m.set_shader_parameter("zumbi", zumbi)
	m.set_shader_parameter("brilho_olhos", float(aparencia.get("brilho_olhos", 0.0)))
	m.set_shader_parameter("sujeira", float(aparencia.get("sujeira", 0.0)) * (1.0 if zumbi > 0.5 else 0.4))
	m.set_shader_parameter("estampas", atlas_de_estampas())
	_materiais[chave] = m
	return m


# --- Geração ---------------------------------------------------------------------------------
func _gerar(aparencia: Dictionary, esqueleto: Skeleton3D, skin: Skin) -> Dictionary:
	a = aparencia
	_esq = esqueleto
	for b in skin.get_bind_count():
		var nome := String(skin.get_bind_name(b))
		if nome == "" and skin.get_bind_bone(b) >= 0:
			nome = esqueleto.get_bone_name(skin.get_bind_bone(b))
		_binds[nome] = b
	for i in esqueleto.get_bone_count():
		P[esqueleto.get_bone_name(i)] = esqueleto.get_bone_global_rest(i).origin
	_sup = [_nova_superficie(), _nova_superficie()]
	_zumbi = float(a.get("zumbi", 0.0)) > 0.5
	_fem = String(a.get("corpo", "masculino")) == "feminino"
	_rng.seed = int(float(a.get("semente", 0.0)) * 1000.0) + 17
	_irregular = 0.009 if _zumbi else 0.0
	if a.has("bizarro"):
		_bizarro = CorpoBizarro.new(self)
	_tronco()
	_bracos()
	_pernas()
	_pescoco_e_cabeca()
	_acessorios()
	if _bizarro:
		_bizarro.no_tronco()
		_bizarro = null  # solta a referência circular
	elif _zumbi:
		_feridas_extras()
	var malha := ArrayMesh.new()
	for i in _sup.size():
		var sup: Dictionary = _sup[i]
		if (sup["v"] as Array).is_empty():
			# Superfície vazia: um triângulo degenerado mantém o índice da superfície do rosto.
			_s = i
			_tri_bruto(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.UP, Color.BLACK, TECIDO, 0.0, "Head", "", 0.0)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(sup["v"])
		arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(sup["n"])
		arrays[Mesh.ARRAY_COLOR] = PackedColorArray(sup["c"])
		arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(sup["uv"])
		arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(sup["uv2"])
		arrays[Mesh.ARRAY_BONES] = PackedInt32Array(sup["b"])
		arrays[Mesh.ARRAY_WEIGHTS] = PackedFloat32Array(sup["w"])
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_s = 0
	malha.resource_name = "Boneco"
	return {"malha": malha, "cabeca": AABB(_cabeca_min, _cabeca_max - _cabeca_min), "olhos": _olhos, "topo": _topo_real if _prop else _topo, "tronco": _perfil_real()}


## Seções do tronco no corpo de verdade (quem usa é o GuardaDosBracos, com o esqueleto já nas proporções).
func _perfil_real() -> Array:
	if _prop == null:
		return _perfil_do_tronco
	var real := []
	for secao: Array in _perfil_do_tronco:
		var o := _ossos_do_tronco(secao[0])
		var c := _prop.misturado(Vector3(0, secao[0], 0), o[0], o[1], o[2])
		real.append([c.y, (_prop.misturado(Vector3(secao[1], secao[0], 0), o[0], o[1], o[2]) - c).x, (_prop.misturado(Vector3(0, secao[0], secao[2]), o[0], o[1], o[2]) - c).z])
	return real


## Listas comuns (referência): Packed*Array dentro de dicionário seria copiado a cada append.
static func _nova_superficie() -> Dictionary:
	return {"v": [], "n": [], "c": [], "uv": [], "uv2": [], "b": [], "w": []}


# --- Primitivas ------------------------------------------------------------------------------
## Anel de um sólido. `o`/`o2`/`p2`: ossos (o2 com peso p2). `incl` inclina o anel (frente sobe).
static func anel(c: Vector3, rx: float, rz: float, cor: Color, o: String, o2 := "", p2 := 0.0) -> Dictionary:
	return {"c": c, "rx": rx, "rz": rz, "cor": cor, "o": o, "o2": o2, "p2": p2}


## Sólido por anéis (prisma facetado com `lados` faces). `frente` orienta a seção (rz aponta para
## ela). Opções: tipo, tampa_ini/tampa_fim (fecha as pontas), ponta_ini/ponta_fim (abaula a tampa),
## giro (rad), rasgo (0–1: faces viram buracos com pele), cor_rasgo, faixa_dir/faixa_cor (pinta a
## face mais virada para essa direção), bainha (irregularidade do último anel, roupa rasgada).
func solido(aneis: Array, lados: int, frente: Vector3, op := {}) -> void:
	var tipo: int = op.get("tipo", TECIDO)
	var giro: float = op.get("giro", 0.0)
	var rasgo: float = op.get("rasgo", 0.0)
	var cor_rasgo: Color = op.get("cor_rasgo", a.get("pele", Color(0.7, 0.5, 0.4)))
	var faixa_dir: Vector3 = op.get("faixa_dir", Vector3.ZERO)
	var faixa_cor: Color = op.get("faixa_cor", Color.WHITE)
	var bainha: float = op.get("bainha", 0.0)
	var n := aneis.size()
	var pontos: Array = []
	var eixos: Array[Vector3] = []
	var comprimento := 0.0
	var vs: Array[float] = []
	var raio_medio := 0.0
	for i in n:
		var r: Dictionary = aneis[i]
		var c: Vector3 = r["c"]
		var eixo := Vector3.UP
		if n > 1:
			if i == 0:
				eixo = (aneis[1]["c"] as Vector3) - c
			elif i == n - 1:
				eixo = c - (aneis[i - 1]["c"] as Vector3)
			else:
				eixo = (aneis[i + 1]["c"] as Vector3) - (aneis[i - 1]["c"] as Vector3)
		eixo = eixo.normalized()
		var f := (frente - eixo * frente.dot(eixo)).normalized()
		var lado := f.cross(eixo).normalized()
		var incl: float = r.get("incl", 0.0)
		var ps: Array[Vector3] = []
		for k in lados:
			var ang := TAU * (k + 0.5) / lados + giro
			var p := c + lado * cos(ang) * float(r["rx"]) + f * sin(ang) * float(r["rz"]) + eixo * sin(ang) * incl
			if _irregular > 0.0:
				p += Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * _irregular
			if bainha > 0.0 and i == n - 1:
				p += eixo * _rng.randf_range(-bainha, bainha * 0.4)
			ps.append(p)
		pontos.append(ps)
		eixos.append(eixo)
		if i > 0:
			comprimento += c.distance_to(aneis[i - 1]["c"])
		vs.append(comprimento)
		raio_medio += (float(r["rx"]) + float(r["rz"])) * 0.5 / n
	var perimetro := TAU * raio_medio
	# Face da faixa (lateral, frente da jaqueta...).
	var faixas: Array[int] = []
	if faixa_dir != Vector3.ZERO and n > 1:
		var r0: Dictionary = aneis[0]
		var melhor := -INF
		var melhor_k := 0
		for k in lados:
			var meio := ((pontos[0][k] as Vector3) + (pontos[0][(k + 1) % lados] as Vector3)) * 0.5 - (r0["c"] as Vector3)
			if meio.normalized().dot(faixa_dir) > melhor:
				melhor = meio.normalized().dot(faixa_dir)
				melhor_k = k
		faixas.append(melhor_k)
	for i in n - 1:
		var ra: Dictionary = aneis[i]
		var rb: Dictionary = aneis[i + 1]
		var centro := ((ra["c"] as Vector3) + (rb["c"] as Vector3)) * 0.5
		var t: int = ra.get("t", tipo)
		for k in lados:
			var k2 := (k + 1) % lados
			var p0: Vector3 = pontos[i][k]
			var p1: Vector3 = pontos[i][k2]
			var p2: Vector3 = pontos[i + 1][k2]
			var p3: Vector3 = pontos[i + 1][k]
			var cor: Color = ra["cor"]
			var tq := t
			if k in faixas:
				cor = faixa_cor
			if rasgo > 0.0 and _rng.randf() < rasgo:
				# Buraco na roupa: a face afunda e mostra pele (às vezes ferida).
				var afundar := 0.82
				p0 = centro + (p0 - centro) * afundar
				p1 = centro + (p1 - centro) * afundar
				p2 = centro + (p2 - centro) * afundar
				p3 = centro + (p3 - centro) * afundar
				var ferida := _zumbi and _rng.randf() < 0.35
				cor = COR_FERIDA if ferida else cor_rasgo
				tq = FERIDA if ferida else PELE
			var saida := (p0 + p1 + p2 + p3) * 0.25 - centro
			var u0 := perimetro * k / lados
			var u1 := perimetro * (k + 1) / lados
			var suj: float = ra.get("s", 0.0)
			_quad_aneis(p0, p1, p2, p3, saida, cor, tq, suj, ra, rb,
				[Vector2(u0, vs[i]), Vector2(u1, vs[i]), Vector2(u1, vs[i + 1]), Vector2(u0, vs[i + 1])])
	# Tampas.
	if op.get("tampa_ini", true):
		_tampa(pontos[0], aneis[0], -eixos[0], float(op.get("ponta_ini", 0.0)), tipo)
	if op.get("tampa_fim", true) and n > 1:
		_tampa(pontos[n - 1], aneis[n - 1], eixos[n - 1], float(op.get("ponta_fim", 0.0)), tipo)


func _tampa(ps: Array, r: Dictionary, saida: Vector3, ponta: float, tipo: int) -> void:
	var centro := Vector3.ZERO
	for p: Vector3 in ps:
		centro += p
	centro = centro / ps.size() + saida * ponta
	var cor: Color = r["cor"]
	var t: int = r.get("t", tipo)
	for k in ps.size():
		var p0: Vector3 = ps[k]
		var p1: Vector3 = ps[(k + 1) % ps.size()]
		var meio := (p0 + p1 + centro) / 3.0
		var fora := saida + (meio - centro) * 0.01
		_tri(p0, p1, centro, fora, cor, t, float(r.get("s", 0.0)), r["o"], r["o2"], r["p2"],
			[Vector2(p0.x, p0.z), Vector2(p1.x, p1.z), Vector2(centro.x, centro.z)])


func _quad_aneis(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, saida: Vector3, cor: Color, tipo: int, suj: float,
		ra: Dictionary, rb: Dictionary, uvs: Array) -> void:
	# Cada vértice segue o osso do seu anel (as juntas dobram sem abrir).
	_vert_tri([p0, p1, p2], [ra, ra, rb], saida, cor, tipo, suj, [uvs[0], uvs[1], uvs[2]])
	_vert_tri([p0, p2, p3], [ra, rb, rb], saida, cor, tipo, suj, [uvs[0], uvs[2], uvs[3]])


func _vert_tri(ps: Array, rs: Array, saida: Vector3, cor: Color, tipo: int, suj: float, uvs: Array) -> void:
	var a0: Vector3 = ps[0]
	var b0: Vector3 = ps[1]
	var c0: Vector3 = ps[2]
	var ra: Dictionary = rs[0]
	var rb: Dictionary = rs[1]
	var rc: Dictionary = rs[2]
	var uva: Vector2 = uvs[0]
	var uvb: Vector2 = uvs[1]
	var uvc: Vector2 = uvs[2]
	# Godot: face da frente em sentido horário (o produto vetorial aponta para dentro).
	if (b0 - a0).cross(c0 - a0).dot(saida) > 0.0:
		var tmp := b0
		b0 = c0
		c0 = tmp
		var tr := rb
		rb = rc
		rc = tr
		var tu := uvb
		uvb = uvc
		uvc = tu
	var normal := -(b0 - a0).cross(c0 - a0).normalized()
	_vertice(a0, normal, cor, uva, tipo, suj, ra["o"], ra["o2"], ra["p2"])
	_vertice(b0, normal, cor, uvb, tipo, suj, rb["o"], rb["o2"], rb["p2"])
	_vertice(c0, normal, cor, uvc, tipo, suj, rc["o"], rc["o2"], rc["p2"])


## Triângulo com todos os vértices no mesmo osso (ou mistura).
func _tri(p0: Vector3, p1: Vector3, p2: Vector3, saida: Vector3, cor: Color, tipo: int, suj: float, o: String,
		o2 := "", p_2 := 0.0, uvs: Array = []) -> void:
	var r := {"o": o, "o2": o2, "p2": p_2}
	if uvs.is_empty():
		uvs = [Vector2(p0.x + p0.z, p0.y), Vector2(p1.x + p1.z, p1.y), Vector2(p2.x + p2.z, p2.y)]
	_vert_tri([p0, p1, p2], [r, r, r], saida, cor, tipo, suj, uvs)


func _tri_bruto(p0: Vector3, p1: Vector3, p2: Vector3, normal: Vector3, cor: Color, tipo: int, suj: float, o: String,
		o2: String, p_2: float) -> void:
	_vertice(p0, normal, cor, Vector2.ZERO, tipo, suj, o, o2, p_2)
	_vertice(p1, normal, cor, Vector2.ZERO, tipo, suj, o, o2, p_2)
	_vertice(p2, normal, cor, Vector2.ZERO, tipo, suj, o, o2, p_2)


func _vertice(p: Vector3, normal: Vector3, cor: Color, uv: Vector2, tipo: int, suj: float, o: String, o2: String, p_2: float) -> void:
	var sup: Dictionary = _sup[_s]
	var pos := _xf * p
	var real := pos
	normal = _xf.basis * normal
	if _prop:
		if _rigido:
			real = _prop.ponto_rigido(pos, o)
		else:
			real = _prop.misturado(pos, o, o2, p_2)
			normal = (_prop.escala[o] as Basis).inverse() * normal
		_topo_real = maxf(_topo_real, real.y)
	(sup["v"] as Array).append(real)
	(sup["n"] as Array).append(normal.normalized())
	(sup["c"] as Array).append(cor)
	(sup["uv"] as Array).append(uv)
	(sup["uv2"] as Array).append(Vector2(tipo, suj))
	var b1: int = _binds.get(o, 0)
	var b2: int = _binds.get(o2, 0) if o2 != "" else 0
	var w2 := clampf(p_2, 0.0, 1.0) if o2 != "" else 0.0
	(sup["b"] as Array).append_array([b1, b2, 0, 0])
	(sup["w"] as Array).append_array([1.0 - w2, w2, 0.0, 0.0])
	if o == "Head" and _s == 0 and _mede:
		_cabeca_min = _cabeca_min.min(pos)
		_cabeca_max = _cabeca_max.max(pos)
	_topo = maxf(_topo, pos.y)


## Caixa (6 faces) num osso, com rotação `base` em volta do centro.
func caixa(centro: Vector3, tamanho: Vector3, cor: Color, o: String, base := Basis.IDENTITY, tipo := TECIDO,
		o2 := "", p_2 := 0.0) -> void:
	var h := tamanho * 0.5
	var cantos: Array[Vector3] = []
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				cantos.append(centro + base * Vector3(h.x * sx, h.y * sy, h.z * sz))
	# Índices: x*4 + y*2 + z.
	var faces := [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
	for f in faces:
		var q: Array = f
		var p0 := cantos[q[0]]
		var p1 := cantos[q[1]]
		var p2 := cantos[q[2]]
		var p3 := cantos[q[3]]
		var saida := (p0 + p1 + p2 + p3) * 0.25 - centro
		var uvs := [Vector2(0, 0), Vector2(tamanho.x, 0), Vector2(tamanho.x, tamanho.y), Vector2(0, tamanho.y)]
		_tri(p0, p1, p2, saida, cor, tipo, 0.0, o, o2, p_2, [uvs[0], uvs[1], uvs[2]])
		_tri(p0, p2, p3, saida, cor, tipo, 0.0, o, o2, p_2, [uvs[0], uvs[2], uvs[3]])


## Retângulo plano (traços do rosto, estampas, remendos) virado para `normal`.
func placa(centro: Vector3, largura: float, altura: float, normal: Vector3, cima: Vector3, cor: Color, o: String,
		tipo := TECIDO, uv_rect := Rect2(), inclinacao := 0.0) -> void:
	normal = normal.normalized()
	var lado := cima.cross(normal).normalized()
	var acima := normal.cross(lado).normalized()
	if inclinacao != 0.0:
		var giro := Basis(normal, inclinacao)
		lado = giro * lado
		acima = giro * acima
	var hl := lado * largura * 0.5
	var ha := acima * altura * 0.5
	var p0 := centro - hl - ha
	var p1 := centro + hl - ha
	var p2 := centro + hl + ha
	var p3 := centro - hl + ha
	var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	if uv_rect.size != Vector2.ZERO:
		for i in 4:
			uvs[i] = uv_rect.position + uv_rect.size * (uvs[i] as Vector2)
	else:
		for i in 4:
			uvs[i] = (uvs[i] as Vector2) * Vector2(largura, altura)
	_tri(p0, p1, p2, normal, cor, tipo, 0.0, o, "", 0.0, [uvs[0], uvs[1], uvs[2]])
	_tri(p0, p2, p3, normal, cor, tipo, 0.0, o, "", 0.0, [uvs[0], uvs[2], uvs[3]])


## Pirâmide (espinho, nariz, dentes) com base quadrada centrada em `base_c`, apontando para `dir`.
func espinho(base_c: Vector3, dir: Vector3, raio: float, altura: float, cor: Color, o: String, tipo := TECIDO) -> void:
	var eixo := dir.normalized()
	var ref := Vector3.UP if absf(eixo.dot(Vector3.UP)) < 0.9 else Vector3.FORWARD
	var u := eixo.cross(ref).normalized() * raio
	var v := eixo.cross(u).normalized() * raio
	var topo := base_c + eixo * altura
	var b := [base_c + u, base_c + v, base_c - u, base_c - v]
	for k in 4:
		var p0: Vector3 = b[k]
		var p1: Vector3 = b[(k + 1) % 4]
		_tri(p0, p1, topo, (p0 + p1 + topo) / 3.0 - base_c + eixo * 0.001, cor, tipo, 0.0, o)
	_tri(b[0], b[2], b[1], -eixo, cor, tipo, 0.0, o)
	_tri(b[0], b[3], b[2], -eixo, cor, tipo, 0.0, o)


# --- Cores -----------------------------------------------------------------------------------
## Roupa de zumbi: dessaturada, escura e puxada para o marrom sujo.
func _roupa(cor: Color) -> Color:
	if not _zumbi:
		return cor
	var c := Color.from_hsv(cor.h, cor.s * 0.42, cor.v * 0.72)
	return c.lerp(Color(0.27, 0.24, 0.18), 0.28)


func _cor(chave: String, padrao := Color.GRAY) -> Color:
	var v = a.get(chave)
	return v if v is Color else padrao


func _pele() -> Color:
	return _cor("pele", Color(0.78, 0.56, 0.42))


# --- Ossos -----------------------------------------------------------------------------------
func _p(osso: String) -> Vector3:
	return P.get(osso, Vector3.ZERO)


## Ossos (e mistura) para uma altura do tronco: as costas dobram suaves entre as vértebras.
func _ossos_do_tronco(y: float) -> Array:
	var cadeia := ["pelvis", "spine_01", "spine_02", "spine_03"]
	if y <= _p("pelvis").y:
		return ["pelvis", "", 0.0]
	for i in cadeia.size() - 1:
		var y0: float = _p(cadeia[i]).y
		var y1: float = _p(cadeia[i + 1]).y
		if y <= y1:
			return [cadeia[i], cadeia[i + 1], clampf((y - y0) / maxf(y1 - y0, 0.01), 0.0, 1.0)]
	return ["spine_03", "", 0.0]


func _anel_tronco(y: float, rx: float, rz: float, cor: Color, z := 0.0, x := 0.0) -> Dictionary:
	var ossos := _ossos_do_tronco(y)
	return anel(Vector3(x, y, z), rx, rz, cor, ossos[0], ossos[1], ossos[2])


# --- Tronco ----------------------------------------------------------------------------------
func _tronco() -> void:
	var pelvis := _p("pelvis")
	var ombro_x := _p("upperarm_l").x
	var ombro_y := _p("upperarm_l").y
	var largura := ombro_x / 0.212
	var tipo_manga := int(a.get("tipo_manga", 3))
	var estampa := int(a.get("estampa_camisa", 0))
	var camisa := _roupa(_cor("camisa"))
	var detalhe := _roupa(_cor("detalhe"))
	var detalhe2 := _roupa(_cor("detalhe2"))
	var pele := _pele()
	var sem_camisa := tipo_manga == 0
	var cor_tronco := pele if sem_camisa else camisa
	var tipo_tronco := PELE if sem_camisa else (XADREZ if estampa == 5 else (JEANS if bool(a.get("jaqueta_jeans", false)) else TECIDO))
	var corcunda := _rng.randf_range(0.03, 0.07) if _zumbi else 0.0
	var inclina_x := _rng.randf_range(-0.03, 0.03) if _zumbi else 0.0
	var elite := float(a.get("brilho_olhos", 0.0)) >= 2.9 and _zumbi
	var porte := 1.12 if elite else 1.0
	# Perfil (altura → raios): camiseta larga que passa da cintura.
	var barra := pelvis.y - (0.06 if tipo_manga == 1 else 0.12) - float(a.get("barra_da_camisa", 0.0))
	var perfil := [
		[barra, 0.205 * porte if not _fem else 0.2, 0.148],
		[pelvis.y + 0.02, 0.198 * porte if not _fem else 0.19, 0.142],
		[_p("spine_01").y, 0.19 * porte if not _fem else 0.168, 0.136],
		[_p("spine_02").y + 0.02, 0.2 * largura * porte, 0.142 if not _fem else 0.15],
		[_p("spine_03").y + 0.07, 0.215 * largura * porte, 0.146 if not _fem else 0.15],
		[ombro_y + 0.035, 0.2 * largura * porte, 0.124],
		[_p("neck_01").y + 0.005, 0.09, 0.082],
	]
	var magreza := float(a.get("magreza", 1.0))
	if magreza != 1.0:
		for secao: Array in perfil:
			secao[1] *= magreza
			secao[2] *= lerpf(1.0, magreza, 0.6)
	# Roupa maior que a pessoa: mais larga embaixo que no ombro.
	var folga := float(a.get("folga_da_camisa", 1.0))
	if folga != 1.0:
		for i in 5:
			perfil[i][1] *= lerpf(folga, 1.0, i * 0.14)
			perfil[i][2] *= lerpf(folga, 1.0, i * 0.14)
	_perfil_do_tronco = perfil
	var aneis: Array = []
	var alturas: Array[float] = []
	var y_topo: float = perfil[perfil.size() - 1][0]
	var y := barra
	while y < y_topo - 0.02:
		alturas.append(y)
		y += 0.065
	alturas.append(y_topo)
	for indice in alturas.size():
		y = alturas[indice]
		var r := _interpolar_perfil(perfil, y)
		var cor := cor_tronco
		if estampa == 1 and not sem_camisa and indice % 2 == 1 and y < ombro_y:
			cor = detalhe
		if estampa == 3 and y < barra + 0.05 and not sem_camisa:
			cor = camisa.darkened(0.18)  # barra canelada do moletom
		var alto := clampf((y - _p("spine_02").y) / 0.4, 0.0, 1.0)
		var anel_t := _anel_tronco(y, r.x, r.y, cor, -corcunda * alto, inclina_x * alto)
		anel_t["t"] = tipo_tronco
		aneis.append(anel_t)
	var op := {"tipo": tipo_tronco, "ponta_fim": 0.0, "rasgo": float(a.get("rasgos", 0.0)) * 0.35 if _zumbi else 0.0,
		"bainha": 0.045 if _zumbi else 0.0}
	if estampa == 4 and not sem_camisa:
		# Jaqueta aberta: faixa da camiseta de baixo na frente.
		op["faixa_dir"] = Vector3.BACK
		op["faixa_cor"] = detalhe2
	if estampa == 6 and not sem_camisa:
		op["faixa_dir"] = Vector3.RIGHT
		op["faixa_cor"] = detalhe
	solido(aneis, 8, Vector3.BACK, op)
	var frente_z := 0.142 * folga + 0.008
	# Regata: alças e cava (pele nos ombros feita pelos braços).
	if not sem_camisa:
		match estampa:
			2:
				# Estampa no peito (do atlas).
				var idx := int(absf(float(a.get("semente", 0.0))) + hash(String(a.get("cabelo", "")))) % N_ESTAMPAS
				placa(Vector3(0, _p("spine_03").y + 0.02, frente_z + 0.006), 0.17, 0.17, Vector3.BACK, Vector3.UP, Color.WHITE,
					"spine_03", ESTAMPA, _rect_estampa(idx))
			3:
				# Moletom: bolso canguru, capuz nas costas e cordões.
				caixa(Vector3(0, pelvis.y + 0.06, frente_z - 0.006), Vector3(0.24, 0.13, 0.03), camisa.darkened(0.12), "spine_01",
					Basis.IDENTITY, TECIDO, "pelvis", 0.3)
				var capuz := [
					_anel_tronco(ombro_y + 0.02, 0.13, 0.07, camisa.darkened(0.1), -0.1),
					_anel_tronco(ombro_y + 0.08, 0.15, 0.08, camisa.darkened(0.1), -0.12),
					_anel_tronco(ombro_y + 0.15, 0.11, 0.06, camisa.darkened(0.15), -0.12),
				]
				solido(capuz, 6, Vector3.BACK, {"ponta_fim": 0.02})
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.04 * lado, ombro_y - 0.06, frente_z + 0.005), Vector3(0.012, 0.13, 0.012), detalhe2, "spine_03")
			4:
				# Gola da jaqueta.
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.07 * lado, ombro_y + 0.02, 0.07), Vector3(0.07, 0.05, 0.09), camisa.darkened(0.15), "spine_03",
						Basis(Vector3.FORWARD, 0.5 * lado))
			6:
				# Camisa de time: número nas costas e gola V.
				placa(Vector3(0, _p("spine_03").y - 0.02, -0.142 - 0.012), 0.16, 0.16, Vector3.FORWARD, Vector3.UP, Color.WHITE,
					"spine_03", ESTAMPA, _rect_estampa(2))
				for lado in [-1.0, 1.0]:
					placa(Vector3(0.022 * lado, ombro_y + 0.02, 0.128), 0.06, 0.016, Vector3(0, 0.35, 1), Vector3.UP, detalhe, "spine_03",
						TECIDO, Rect2(), 0.75 * lado)
	if bool(a.get("gola_alta", false)):
		solido([_anel_tronco(ombro_y + 0.02, 0.095, 0.09, camisa), anel(Vector3(0, _p("neck_01").y + 0.06, -0.03), 0.08, 0.08, camisa, "neck_01")],
			8, Vector3.BACK)
	if _zumbi and corcunda > 0.045:
		# Corcunda: um calombo nas costas.
		solido([_anel_tronco(_p("spine_03").y - 0.04, 0.09, 0.04, cor_tronco, -0.12 - corcunda),
			_anel_tronco(_p("spine_03").y + 0.08, 0.12, 0.06, cor_tronco, -0.13 - corcunda),
			_anel_tronco(ombro_y + 0.03, 0.07, 0.03, cor_tronco, -0.1 - corcunda)], 6, Vector3.FORWARD)
	# Calça: quadril (por baixo da camiseta) e cinto.
	var calca := _roupa(_cor("calca"))
	var tipo_tecido_calca := _tipo_da_calca(calca)
	var quadril := [
		anel(Vector3(0, pelvis.y + 0.07, -0.005), 0.178 if not _fem else 0.19, 0.128, calca, "pelvis", "spine_01", 0.3),
		anel(Vector3(0, pelvis.y - 0.06, -0.01), 0.182 if not _fem else 0.195, 0.13, calca, "pelvis"),
		anel(Vector3(0, pelvis.y - 0.14, -0.01), 0.15, 0.11, calca, "pelvis"),
	]
	for q in quadril:
		q["t"] = tipo_tecido_calca
	solido(quadril, 8, Vector3.BACK, {"tipo": tipo_tecido_calca, "ponta_fim": 0.03})


func _interpolar_perfil(perfil: Array, y: float) -> Vector2:
	for i in perfil.size() - 1:
		var y0: float = perfil[i][0]
		var y1: float = perfil[i + 1][0]
		if y <= y1:
			var t := clampf((y - y0) / maxf(y1 - y0, 0.001), 0.0, 1.0)
			return Vector2(lerpf(perfil[i][1], perfil[i + 1][1], t), lerpf(perfil[i][2], perfil[i + 1][2], t))
	var ultimo: Array = perfil[perfil.size() - 1]
	return Vector2(ultimo[1], ultimo[2])


func _tipo_da_calca(cor: Color) -> int:
	# Azul acinzentado = jeans (trama diagonal).
	return JEANS if cor.b > cor.r * 1.1 and cor.b > cor.g * 1.05 and cor.s > 0.15 else TECIDO


# --- Braços ----------------------------------------------------------------------------------
func _bracos() -> void:
	var tipo_manga := int(a.get("tipo_manga", 3))
	var manga_cor := _roupa(_cor("manga", _cor("camisa")) if a.get("manga") != null else _cor("camisa"))
	if int(a.get("estampa_camisa", 0)) == 1 and tipo_manga >= 3:
		manga_cor = _roupa(_cor("camisa"))
	# Manga da mesma cor do tronco some contra ele de perto (cutscenes): meio tom mais escura, o braço se lê.
	if manga_cor.is_equal_approx(_roupa(_cor("camisa"))):
		manga_cor = manga_cor.darkened(0.12)
	var pele := _pele()
	var luvas := bool(a.get("luvas", false))
	var cor_mao := _roupa(_cor("detalhe2")) if luvas else pele
	var folga := float(a.get("folga_da_camisa", 1.0))
	var tecido_da_manga := JEANS if bool(a.get("jaqueta_jeans", false)) else TECIDO
	var longo := 1.0 if _rng.randf() < 0.5 else -1.0
	var sem_mao := 0.0 if not _zumbi or _rng.randf() > 0.18 else (1.0 if _rng.randf() < 0.5 else -1.0)
	for s in [1.0, -1.0]:
		var sufixo := "_l" if s > 0 else "_r"
		var ombro := _p("upperarm" + sufixo)
		var cotovelo := _p("lowerarm" + sufixo)
		var pulso := _p("hand" + sufixo)
		var eixo := (pulso - ombro).normalized()
		var esticar := 0.0
		var grossura := 1.0
		if _zumbi:
			# Braços de tamanhos diferentes: um esticado e fino, o outro curto.
			esticar = _rng.randf_range(0.06, 0.12) if s == longo else _rng.randf_range(-0.04, 0.0)
			grossura = 0.82 if s == longo else 1.06
		if _bizarro:
			esticar += float(a.get("braco_extra", 0.0)) * (1.0 if s == longo else 0.75)
			grossura *= float(a.get("grossura_do_braco", 1.0))
		var fim_braco := pulso + eixo * esticar
		var up := "upperarm" + sufixo
		var low := "lowerarm" + sufixo
		var mao := "hand" + sufixo
		var dentro := ombro - eixo * 0.06
		match tipo_manga:
			3, 4:
				var fim_manga := fim_braco - eixo * 0.035 + eixo * (folga - 1.0) * 0.22 if tipo_manga == 3 else cotovelo + eixo * 0.12
				var aneis := [
					anel(dentro, 0.088, 0.088, manga_cor, up),
					anel(ombro + eixo * 0.03, 0.09, 0.09, manga_cor, up),
					anel(cotovelo, 0.08 * grossura, 0.08 * grossura, manga_cor, low, up, 0.5),
					anel(fim_manga - eixo * 0.04, 0.077 * grossura * folga, 0.077 * grossura * folga, manga_cor, low),
					anel(fim_manga, 0.07 * grossura * folga, 0.07 * grossura * folga, manga_cor.darkened(0.15), low),
				]
				solido(aneis, 6, Vector3.BACK, {"tipo": tecido_da_manga, "rasgo": float(a.get("rasgos", 0.0)) * 0.3 if _zumbi else 0.0,
					"bainha": 0.04 if _zumbi else 0.0, "ponta_fim": -0.02})
				if tipo_manga == 4:
					_antebraco_de_pele(fim_manga - eixo * 0.02, fim_braco, pele, low, grossura)
			2:
				# Manga curta larga (camiseta oversized) e braço de pele.
				solido([anel(dentro, 0.094, 0.094, manga_cor, up), anel(ombro + eixo * 0.05, 0.1, 0.098, manga_cor, up),
					anel(ombro + eixo * 0.17, 0.096, 0.092, manga_cor, up)], 6, Vector3.BACK,
					{"rasgo": float(a.get("rasgos", 0.0)) * 0.3 if _zumbi else 0.0, "bainha": 0.035 if _zumbi else 0.0,
					"tampa_fim": false})
				solido([anel(ombro + eixo * 0.1, 0.05 * grossura, 0.052 * grossura, pele, up),
					anel(cotovelo, 0.046 * grossura, 0.048 * grossura, pele, low, up, 0.5),
					anel(fim_braco - eixo * 0.01, 0.04 * grossura, 0.043 * grossura, pele, low)], 6, Vector3.BACK,
					{"tipo": PELE})
			_:
				# Regata ou sem camisa: braço de pele com ombro marcado.
				solido([anel(dentro, 0.062, 0.066, pele, up), anel(ombro + eixo * 0.04, 0.06 * grossura, 0.062 * grossura, pele, up),
					anel(cotovelo, 0.047 * grossura, 0.049 * grossura, pele, low, up, 0.5),
					anel(fim_braco - eixo * 0.01, 0.041 * grossura, 0.044 * grossura, pele, low)], 6, Vector3.BACK,
					{"tipo": PELE})
		if s == sem_mao:
			# Toco: sem mão, ponta em carne viva.
			solido([anel(fim_braco - eixo * 0.02, 0.04, 0.042, COR_FERIDA, low), anel(fim_braco + eixo * 0.02, 0.03, 0.03, COR_OSSO, low)],
				6, Vector3.BACK, {"tipo": FERIDA})
			continue
		_mao(fim_braco, eixo, s, cor_mao, low if esticar > 0.13 else mao, luvas)


func _antebraco_de_pele(de: Vector3, ate: Vector3, pele: Color, osso: String, grossura: float) -> void:
	solido([anel(de, 0.046 * grossura, 0.048 * grossura, pele, osso), anel(ate, 0.04 * grossura, 0.043 * grossura, pele, osso)],
		6, Vector3.BACK, {"tipo": PELE})


## Mão de luva (bloco de dedos + polegar), palma para baixo na pose T.
func _mao(pulso: Vector3, eixo: Vector3, lado: float, cor: Color, osso: String, luva: bool) -> void:
	var tipo := TECIDO if luva else PELE
	var aneis := [
		anel(pulso - eixo * 0.01, 0.028, 0.04, cor, osso),
		anel(pulso + eixo * 0.05, 0.033, 0.052, cor, osso),
		anel(pulso + eixo * 0.11, 0.029, 0.049, cor, osso),
		anel(pulso + eixo * 0.135, 0.02, 0.038, cor, osso),
	]
	solido(aneis, 6, Vector3.BACK, {"tipo": tipo, "giro": PI / 6.0})
	var base_polegar := pulso + eixo * 0.035 + Vector3(0, -0.006, 0.048)
	caixa(base_polegar + eixo * 0.02 + Vector3(0, 0, 0.012), Vector3(0.055, 0.026, 0.028), cor, osso,
		Basis(Vector3.UP, -0.6 * lado), tipo)
	if _zumbi and float(a.get("brilho_olhos", 0.0)) >= 2.9:
		# Elite: garras saindo dos dedos.
		for d in 3:
			espinho(pulso + eixo * 0.13 + Vector3(0, 0, (d - 1) * 0.03), eixo, 0.008, 0.05, COR_OSSO, osso)


# --- Pernas ----------------------------------------------------------------------------------
func _pernas() -> void:
	var calca := _roupa(_cor("calca"))
	var tipo_calca := int(a.get("tipo_calca", 2))
	var estampa_calca := int(a.get("estampa_calca", 0))
	var pele := _pele()
	var tipo_tecido := _tipo_da_calca(calca)
	var detalhe := _roupa(_cor("detalhe"))
	var detalhe2 := _roupa(_cor("detalhe2"))
	var perna_rasgada := (1.0 if _rng.randf() < 0.5 else -1.0) if _zumbi and _rng.randf() < 0.45 else 0.0
	for s in [1.0, -1.0]:
		var sufixo := "_l" if s > 0 else "_r"
		var coxa := _p("thigh" + sufixo)
		var joelho := _p("calf" + sufixo)
		var tornozelo := _p("foot" + sufixo)
		var th := "thigh" + sufixo
		var cf := "calf" + sufixo
		var x := coxa.x * 0.95
		var z := coxa.z + 0.005
		var bainha_y := tornozelo.y + 0.03
		match tipo_calca:
			1:
				bainha_y = joelho.y - 0.07
			3:
				bainha_y = coxa.y - 0.2
			0:
				bainha_y = coxa.y - 0.12
		if s == perna_rasgada:
			bainha_y = maxf(bainha_y, joelho.y + 0.06)
		var aneis: Array = [anel(Vector3(x, coxa.y - 0.05, z), 0.1, 0.106, calca, th, "pelvis", 0.25)]
		var pontos_y := [joelho.y + 0.14, joelho.y, joelho.y - 0.2, tornozelo.y + 0.08, tornozelo.y + 0.03]
		var raios := [0.097, 0.094, 0.095, 0.103, 0.108] if not bool(a.get("calca_justa", false)) else [0.088, 0.078, 0.072, 0.066, 0.068]
		for i in pontos_y.size():
			var py: float = pontos_y[i]
			if py <= bainha_y + 0.001:
				break
			var ossos := [th, "", 0.0] if py > joelho.y + 0.01 else ([cf, th, 0.5] if py > joelho.y - 0.01 else [cf, "", 0.0])
			aneis.append(anel(Vector3(x, py, z), raios[i], raios[i] + 0.006, calca, ossos[0], ossos[1], ossos[2]))
		var ossos_b := [th, "", 0.0] if bainha_y > joelho.y + 0.01 else [cf, "", 0.0]
		var r_bainha: float = raios[4] if tipo_calca == 2 else 0.1
		aneis.append(anel(Vector3(x, bainha_y, z), r_bainha, r_bainha + 0.006, calca.darkened(0.08), ossos_b[0], ossos_b[1], ossos_b[2]))
		var op := {"tipo": tipo_tecido, "tampa_ini": false, "ponta_fim": -0.03,
			"rasgo": (float(a.get("rasgos", 0.0)) * 0.3 if _zumbi else 0.0) + (0.1 if estampa_calca == 1 else 0.0),
			"bainha": 0.05 if _zumbi or estampa_calca == 1 else 0.0, "cor_rasgo": pele}
		if estampa_calca == 3:
			op["faixa_dir"] = Vector3(s, 0, 0)
			op["faixa_cor"] = detalhe
		solido(aneis, 6, Vector3.BACK, op)
		if estampa_calca == 1 and not _zumbi:
			# Rasgo no joelho (pele aparecendo).
			placa(Vector3(x, joelho.y + 0.01, z + 0.1), 0.07, 0.045, Vector3.BACK, Vector3.UP, pele, cf, PELE, Rect2(), 0.15 * s)
		if estampa_calca == 2:
			# Bolsos cargo nas laterais das coxas.
			caixa(Vector3(x + 0.1 * s, joelho.y + 0.2, z), Vector3(0.03, 0.12, 0.1), calca.darkened(0.12), th)
		# Pele / meia abaixo da bainha.
		if bainha_y > tornozelo.y + 0.1:
			var meias := bool(a.get("meias", false))
			var pele_aneis: Array = []
			if bainha_y > joelho.y + 0.02:
				pele_aneis.append(anel(Vector3(x, bainha_y + 0.01, z), 0.066, 0.07, pele, th))
				pele_aneis.append(anel(Vector3(x, joelho.y, z), 0.056, 0.06, pele, cf, th, 0.5))
			else:
				pele_aneis.append(anel(Vector3(x, bainha_y + 0.01, z), 0.056, 0.06, pele, cf))
			pele_aneis.append(anel(Vector3(x, tornozelo.y + 0.05, z), 0.043, 0.046, pele, cf))
			solido(pele_aneis, 6, Vector3.BACK, {"tipo": PELE, "tampa_ini": false})
			if meias:
				var meia := Color(0.93, 0.92, 0.88)
				var pares := a.has("meia_e")
				var listra := detalhe
				if pares:
					# Uma de cada par.
					meia = _cor("meia_e" if s > 0 else "meia_d")
					listra = meia.darkened(0.3) if s > 0 else Color(0.95, 0.94, 0.9)
				var cano := joelho.y - (0.12 if not pares else (0.03 if s > 0 else 0.14))
				solido([anel(Vector3(x, cano, z), 0.06, 0.064, listra, cf), anel(Vector3(x, cano - 0.045, z), 0.058, 0.062, meia, cf),
					anel(Vector3(x, tornozelo.y + 0.05, z), 0.052, 0.055, meia, cf)], 6, Vector3.BACK, {"tampa_ini": false})
		_tenis(s, tornozelo, _p("ball" + sufixo), "foot" + sufixo, "ball" + sufixo, detalhe, detalhe2)


## Tênis grosso de skate (cabedal, sola, faixa lateral, cadarço; cano alto se `altura_tenis`).
func _tenis(s: float, tornozelo: Vector3, dedos: Vector3, pe: String, ponta: String, detalhe: Color, detalhe2: Color) -> void:
	var tenis := _roupa(_cor("tenis", Color(0.9, 0.9, 0.85)))
	var sola := _roupa(_cor("sola", Color(0.95, 0.95, 0.92)))
	var x := tornozelo.x
	var alto := float(a.get("altura_tenis", 0.13)) >= 0.24
	var cabedal := [
		anel(Vector3(x, 0.07, -0.15), 0.058, 0.05, tenis, pe),
		anel(Vector3(x, 0.08, -0.06), 0.066, 0.064, tenis, pe),
		anel(Vector3(x, 0.066, dedos.z + 0.02), 0.07, 0.05, tenis, ponta, pe, 0.3),
		anel(Vector3(x, 0.055, dedos.z + 0.12), 0.062, 0.038, tenis, ponta),
	]
	solido(cabedal, 6, Vector3.UP, {"tipo": TECIDO, "ponta_fim": 0.02, "faixa_dir": Vector3(s, 0, 0), "faixa_cor": detalhe})
	var solado := [
		anel(Vector3(x, 0.02, -0.16), 0.064, 0.02, sola, pe),
		anel(Vector3(x, 0.02, dedos.z + 0.02), 0.075, 0.02, sola, ponta, pe, 0.3),
		anel(Vector3(x, 0.022, dedos.z + 0.14), 0.066, 0.02, sola, ponta),
	]
	solido(solado, 4, Vector3.UP, {"tipo": BORRACHA, "giro": PI * 0.25})
	# Lingueta/cadarço.
	caixa(Vector3(x, 0.115, -0.02), Vector3(0.06, 0.02, 0.1), detalhe2, pe, Basis(Vector3.RIGHT, -0.35))
	if a.has("biqueira"):
		# Botina: bico de aço por cima dos dedos.
		solido([anel(Vector3(x, 0.066, dedos.z + 0.03), 0.074, 0.056, _cor("biqueira"), ponta), anel(Vector3(x, 0.057, dedos.z + 0.125), 0.066, 0.044, _cor("biqueira"), ponta)],
			6, Vector3.UP, {"tipo": METAL, "ponta_fim": 0.024})
	if alto and bool(a.get("calca_justa", false)):
		# Coturno por fora da calça, com o cadarço subindo.
		var canela := "calf" + pe.right(2)
		solido([anel(Vector3(x, 0.1, -0.07), 0.068, 0.072, tenis, pe), anel(Vector3(x, 0.2, -0.072), 0.08, 0.084, tenis, pe, canela, 0.6),
			anel(Vector3(x, 0.31, -0.06), 0.09, 0.094, tenis, canela), anel(Vector3(x, 0.335, -0.06), 0.094, 0.098, tenis.lightened(0.12), canela)], 6, Vector3.BACK, {"tampa_ini": false})
		for i in 4:
			caixa(Vector3(x, 0.14 + i * 0.045, 0.004 + i * 0.012), Vector3(0.07, 0.012, 0.014), detalhe, canela if i > 1 else pe)
	elif alto:
		solido([anel(Vector3(x, 0.1, -0.07), 0.064, 0.066, tenis, pe), anel(Vector3(x, 0.2, -0.075), 0.06, 0.062, tenis, pe),
			anel(Vector3(x, 0.225, -0.075), 0.058, 0.06, detalhe2, pe)], 6, Vector3.BACK, {"tampa_ini": false})


# --- Pescoço e cabeça --------------------------------------------------------------------------
func _pescoco_e_cabeca() -> void:
	if _bizarro:
		_bizarro.pescoco_e_cabeca()
		return
	var pele := _pele()
	var pescoco := _p("neck_01")
	var cabeca := _p("Head")
	var feitio := feitio_do_rosto(a)
	var gp: float = 1.0 if _zumbi else feitio["pescoco"]
	solido([anel(Vector3(0, pescoco.y - 0.06, -0.03), 0.07 * gp, 0.066 * gp, pele, "spine_03", "neck_01", 0.4),
		anel(Vector3(0, pescoco.y + 0.02, -0.02), 0.058 * gp, 0.056 * gp, pele, "neck_01"),
		anel(Vector3(0, cabeca.y + 0.02, -0.01), 0.056 * gp, 0.054 * gp, pele, "Head", "neck_01", 0.3)], 6, Vector3.BACK, {"tipo": PELE})
	if _zumbi:
		# Pescoço torto: a cabeça inteira (com cabelo e adereços) sai tombada e caída.
		var pivo := Vector3(0, cabeca.y, -0.02)
		var tombo := _rng.randf_range(0.12, 0.3) * (1.0 if _rng.randf() < 0.5 else -1.0)
		var queda := _rng.randf_range(-0.12, 0.1)
		var giro := Basis(Vector3.FORWARD, tombo) * Basis(Vector3.RIGHT, queda)
		_xf = Transform3D(giro, pivo - giro * pivo)
	var base := cabeca.y - 0.045
	var fem := 0.93 if _fem else 1.0
	var rx: float = 0.138 * (fem if _zumbi else float(feitio["largura"]))
	var rz := 0.13 * fem
	var mandibula := Vector3.ZERO
	if _zumbi:
		mandibula = Vector3(_rng.randf_range(-0.03, 0.03), -_rng.randf_range(0.015, 0.04), _rng.randf_range(0.0, 0.02))
	if not _zumbi:
		_cabeca_humana(base, rx, rz)
		return
	var aneis := [
		anel(Vector3(0, base + 0.008, 0.026) + mandibula, 0.09 * fem, 0.08, pele, "Head"),
		anel(Vector3(0, base + 0.055, 0.012) + mandibula * 0.6, 0.126 * fem if not _fem else 0.11, 0.118, pele, "Head"),
		anel(Vector3(0, base + 0.12, 0.004), rx * 0.95, rz * 0.97, pele, "Head"),
		anel(Vector3(0, base + 0.195, 0.0), rx, rz, pele, "Head"),
		anel(Vector3(0, base + 0.27, -0.004), rx * 0.95, rz * 0.95, pele, "Head"),
		anel(Vector3(0, base + 0.32, -0.008), rx * 0.74, rz * 0.76, pele, "Head"),
		anel(Vector3(0, base + 0.345, -0.01), rx * 0.42, rz * 0.42, pele, "Head"),
	]
	solido(aneis, 8, Vector3.BACK, {"tipo": PELE, "ponta_ini": 0.01, "ponta_fim": 0.008})
	var cos8 := cos(PI / 8.0)
	var y_olhos := base + 0.18
	var z_frente := rz * cos8 + 0.0
	_olhos = Vector3(0, y_olhos, z_frente)
	# Orelhas.
	for lado in [-1.0, 1.0]:
		caixa(Vector3(rx * 0.97 * lado, base + 0.15, -0.015), Vector3(0.028, 0.06, 0.045), pele, "Head", Basis.IDENTITY, PELE)
	# Nariz (cunha).
	var nariz_y := base + 0.125
	if _rng.randf() >= 0.4:
		espinho(Vector3(0, nariz_y + 0.02, z_frente - 0.004), Vector3(0, -0.35, 1), 0.017, 0.032, pele.darkened(0.06), "Head", PELE)
	_rosto(y_olhos, z_frente, base, mandibula)
	_cabelo(base, rx, rz)
	_cabeca_acessorios(base, rx, rz, z_frente)
	_xf = Transform3D.IDENTITY


## Distância dos olhos até a boca no rosto humano.
const QUEDA_DA_BOCA := 0.098

## Feitio do rosto de cada skatista (aparencia.rosto), com os valores de um rosto comum.
## largura/pescoco/olho/boca/sobrancelha são multiplicadores; queixo = quanto ele desce (m) e
## queixo_largo = largura dele; nariz = [largura, comprimento]; maca = saliência da maçã do rosto.
static func feitio_do_rosto(aparencia: Dictionary) -> Dictionary:
	var f := {"largura": 0.93 if String(aparencia.get("corpo", "")) == "feminino" else 1.0, "pescoco": 1.0, "olho": 1.0, "boca": 1.0,
		"sobrancelha": 1.0, "queixo": 0.0, "queixo_largo": 1.0, "nariz": Vector2.ONE, "maca": 1.0, "cavanhaque": false,
		"pescoco_tatuado": false, "piercing": false, "curativo": false, "dentes": [], "iris": Color(0.36, 0.2, 0.08)}
	f.merge(aparencia.get("rosto", {}), true)
	return f


## Cabeça humana: crânio de anéis e, na frente, uma máscara facetada com arcada das
## sobrancelhas, cavidade dos olhos, maçãs, boca e queixo; nariz em cunha.
func _cabeca_humana(base: float, rx: float, rz: float) -> void:
	var pele := _pele()
	var f := feitio_do_rosto(a)
	var desce: float = f["queixo"]
	var ql: float = f["queixo_largo"]
	var maca: float = f["maca"]
	solido([
		anel(Vector3(0, base + 0.014, 0.0), 0.075 * ql, 0.07, pele, "Head"),
		anel(Vector3(0, base + 0.06, -0.008), rx * 0.86, rz * 0.82, pele, "Head"),
		anel(Vector3(0, base + 0.12, -0.012), rx * 0.95, rz * 0.86, pele, "Head"),
		anel(Vector3(0, base + 0.195, -0.012), rx, rz * 0.88, pele, "Head"),
		anel(Vector3(0, base + 0.27, -0.006), rx * 0.96, rz * 0.93, pele, "Head"),
		anel(Vector3(0, base + 0.32, -0.008), rx * 0.74, rz * 0.76, pele, "Head"),
		anel(Vector3(0, base + 0.345, -0.01), rx * 0.42, rz * 0.42, pele, "Head"),
	], 8, Vector3.BACK, {"tipo": PELE, "ponta_ini": 0.01, "ponta_fim": 0.008})
	var z := rz * cos(PI / 8.0)
	# Linhas da máscara, de cima para baixo: [y, z do meio, x1, z1, x2, z2, x3, z3].
	var linhas := [
		[base + 0.262, z - 0.006, 0.42 * rx, z - 0.01, 0.76 * rx, z - 0.045, 1.0 * rx, -0.01],
		[base + 0.208, z + 0.012, 0.44 * rx, z + 0.014, 0.8 * rx, z - 0.012, 1.02 * rx, 0.0],
		[base + 0.172, z + 0.002, 0.42 * rx, z - 0.004, 0.8 * rx, z - 0.022, 1.0 * rx, 0.0],
		[base + 0.118, z + 0.006, 0.44 * rx, z + 0.006, 0.8 * rx * maca, z - 0.014 + 0.006 * maca, 0.99 * rx, 0.004],
		[base + 0.07, z + 0.01, 0.4 * rx, z + 0.006, 0.7 * rx * lerpf(1.0, ql, 0.6), z - 0.02, 0.9 * rx * lerpf(1.0, ql, 0.4), -0.004],
		[base + 0.03 - desce * 0.5, z + 0.004, 0.32 * rx * ql, z + 0.004, 0.55 * rx * ql, z - 0.026, 0.76 * rx * ql, -0.006],
		[base + 0.002 - desce, z + 0.012, 0.24 * rx * ql, z + 0.004, 0.4 * rx * ql, z - 0.034, 0.56 * rx * ql, -0.004],
		[base + 0.004 - desce * 0.4, 0.02, 0.2 * rx * ql, 0.02, 0.34 * rx * ql, 0.01, 0.5 * rx * ql, -0.004],
	]
	var tons := [0.0, 0.05, -0.05, 0.02, -0.02, 0.0, -0.1]
	for i in linhas.size() - 1:
		var c: Array = linhas[i]
		var b: Array = linhas[i + 1]
		for lado: float in [-1.0, 1.0]:
			var pc := [Vector3(0, c[0], c[1]), Vector3(c[2] * lado, c[0], c[3]), Vector3(c[4] * lado, c[0], c[5]), Vector3(c[6] * lado, c[0], c[7])]
			var pb := [Vector3(0, b[0], b[1]), Vector3(b[2] * lado, b[0], b[3]), Vector3(b[4] * lado, b[0], b[5]), Vector3(b[6] * lado, b[0], b[7])]
			for k in 3:
				var tom: float = tons[i] - 0.03 * k
				var cor := pele.lightened(tom) if tom > 0.0 else pele.darkened(-tom)
				var saida: Vector3 = (pc[k] + pb[k + 1]) * 0.5 - Vector3(0, base + 0.12, -0.02)
				_tri(pc[k], pc[k + 1], pb[k + 1], saida, cor, PELE, 0.0, "Head")
				_tri(pc[k], pb[k + 1], pb[k], saida, cor.darkened(0.03), PELE, 0.0, "Head")
	_olhos = Vector3(0, base + 0.166, z)
	for lado: float in [-1.0, 1.0]:
		caixa(Vector3((rx * 0.97 + 0.004) * lado, base + 0.15, -0.015), Vector3(0.028, 0.062, 0.046), pele.darkened(0.04), "Head", Basis.IDENTITY, PELE)
	# Nariz em cunha: nasce entre os olhos, abre embaixo e tem ponta.
	var nl: float = 0.02 * float(f["nariz"].x)
	var nc: float = 0.034 * float(f["nariz"].y)
	var alto := Vector3(0, base + 0.186, z + 0.008)
	var ponta := Vector3(0, base + 0.12, z + 0.006 + nc)
	var meio := Vector3(0, base + 0.107, z + 0.006)
	for lado: float in [-1.0, 1.0]:
		var asa := Vector3(nl * lado, base + 0.108, z + 0.005)
		_tri(alto, ponta, asa, Vector3(lado, 0.2, 0.6), pele.lightened(0.07) if lado > 0.0 else pele.darkened(0.05), PELE, 0.0, "Head")
		_tri(asa, ponta, meio, Vector3(0, -1, 0.2), pele.darkened(0.24), PELE, 0.0, "Head")
	if bool(f["cavanhaque"]):
		# Cavanhaque de bode: tufo comprido no queixo.
		var pelo := _cor("cor_cabelo", COR_TRACO).lightened(0.04)
		var fundo := base - desce
		solido([anel(Vector3(0, fundo + 0.026, z - 0.004), 0.034, 0.02, pelo, "Head"), anel(Vector3(0, fundo - 0.006, z + 0.002), 0.03, 0.022, pelo, "Head"),
			anel(Vector3(0.002, fundo - 0.05, z + 0.012), 0.013, 0.011, pelo.darkened(0.1), "Head")], 6, Vector3.BACK, {"tipo": CABELO, "ponta_fim": 0.012})
	if bool(f["pescoco_tatuado"]):
		var tinta := Color(0.1, 0.16, 0.2)
		var y := _p("neck_01").y + 0.035
		# Três X de hardcore, um do lado do outro.
		for i in 3:
			for g: float in [-0.75, 0.75]:
				var px := (i - 1) * 0.027
				placa(Vector3(px, y, 0.051 * float(f["pescoco"]) - absf(px) * 0.3), 0.024, 0.006, Vector3(px * 9.0, 0, 1), Vector3.UP, tinta, "neck_01", TECIDO, Rect2(), g)
	if bool(f["piercing"]):
		# Argola no nariz e um pino na sobrancelha.
		caixa(Vector3(nl * 0.9, base + 0.106, z + 0.022), Vector3(0.012, 0.014, 0.014), COR_METAL, "Head", Basis(Vector3.BACK, 0.6), METAL)
		caixa(Vector3(-0.085, base + 0.215, z + 0.002), Vector3(0.012, 0.022, 0.014), COR_METAL, "Head", Basis(Vector3.BACK, 0.3), METAL)
	if bool(f["curativo"]):
		# Curativo no queixo, torto, de quem caiu ontem e já voltou.
		var onde := Vector3(0.022, base + 0.012 - desce, z + 0.012)
		caixa(onde, Vector3(0.066, 0.024, 0.01), Color(0.96, 0.8, 0.6), "Head", Basis(Vector3.BACK, 0.32))
		caixa(onde + Vector3(0, 0, 0.004), Vector3(0.022, 0.02, 0.008), Color(1.0, 0.94, 0.82), "Head", Basis(Vector3.BACK, 0.32))
	_rosto(base + 0.166, z, base, Vector3.ZERO)
	_cabelo(base, rx, rz)
	_cabeca_acessorios(base, rx, rz, z)


## Traços do rosto (superfície 1): olhos de ponto, sobrancelhas com atitude, boca de canto.
func _rosto(y_olhos: float, z_frente: float, base: float, mandibula: Vector3) -> void:
	_s = 1
	var z := z_frente + 0.005
	var n := Vector3.BACK
	var olho_x := 0.04
	if not _zumbi:
		# Rosto fixo (longe da câmera): os mesmos traços do RostoExpressivo, em peças simples.
		var f := feitio_do_rosto(a)
		var olho: float = f["olho"]
		for lado: float in [-1.0, 1.0]:
			var vira := Vector3(0.22 * lado, 0, 1)
			var c := Vector3(0.05 * lado, y_olhos, z + 0.006)
			placa(c, 0.074 * olho, 0.054 * olho, vira, Vector3.UP, COR_TRACO, "Head")
			placa(c + Vector3(0, -0.005, 0.002), 0.062 * olho, 0.034 * olho, vira, Vector3.UP, Color(0.95, 0.94, 0.9), "Head")
			placa(c + Vector3(-0.003 * lado, -0.004, 0.004), 0.022 * olho, 0.032 * olho, vira, Vector3.UP, COR_TRACO, "Head")
			placa(c + Vector3(0.002 * lado, 0.046, 0.009), 0.074, 0.02 * float(f["sobrancelha"]), vira, Vector3.UP,
				_cor("cor_cabelo", COR_TRACO).darkened(0.25), "Head", CABELO, Rect2(), 0.14 * lado)
		# Boca de canto (meio sorriso torto).
		var by := y_olhos - QUEDA_DA_BOCA
		placa(Vector3(-0.004, by, z + 0.016), 0.074 * float(f["boca"]), 0.011, n, Vector3.UP, COR_TRACO, "Head", TECIDO, Rect2(), 0.05)
		placa(Vector3(0.038 * float(f["boca"]), by + 0.007, z + 0.014), 0.018, 0.01, n, Vector3.UP, COR_TRACO, "Head", TECIDO, Rect2(), 0.6)
	else:
		var cor_olho := _cor("olhos", Color(1, 0.95, 0.4))
		var maior := 1.0 if _rng.randf() < 0.5 else -1.0
		var vazio := maior * -1.0 if _rng.randf() < 0.3 else 0.0
		for lado in [-1.0, 1.0]:
			var esc := 1.35 if lado == maior else 0.85
			if lado == vazio:
				placa(Vector3(olho_x * lado, y_olhos - 0.004, z), 0.03, 0.03, n, Vector3.UP, COR_TRACO, "Head")
				continue
			placa(Vector3(olho_x * lado, y_olhos - 0.004 * esc, z), 0.024 * esc, 0.022 * esc, n, Vector3.UP, cor_olho, "Head", OLHO)
		# Boca escancarada (mandíbula deslocada) com dentes amarelos e baba.
		var boca := Vector3(mandibula.x * 0.6, base + 0.07 + mandibula.y * 0.5, z - 0.006 + mandibula.z * 0.5)
		placa(boca, 0.065, 0.045, n, Vector3.UP, Color(0.12, 0.02, 0.03), "Head", FERIDA)
		for d in 4:
			placa(boca + Vector3(-0.022 + d * 0.015, 0.016, 0.001), 0.009, 0.012, n, Vector3.UP, Color(0.82, 0.76, 0.5), "Head")
		if _rng.randf() < 0.6:
			placa(boca + Vector3(0.015, -0.035, 0.001), 0.012, 0.04, n, Vector3.UP, _cor("gosma", Color(0.45, 0.95, 0.2)), "Head", GOSMA)
		if _rng.randf() < 0.5:
			# Buraco no nariz.
			placa(Vector3(0, base + 0.13, z), 0.02, 0.026, n, Vector3.UP, COR_TRACO, "Head")
	_s = 0


func _cabelo(base: float, rx: float, rz: float) -> void:
	var nome := String(a.get("cabelo", ""))
	var cor := _cor("cor_cabelo", Color(0.12, 0.08, 0.06))
	if _zumbi:
		cor = _roupa(cor)
	var tem_gorro := false
	for item in a.get("acessorios", []):
		if String(item) in ["gorro", "bone", "capacete_obra", "chapeu_chef", "quepe", "capacete_bombeiro", "touca", "cabeca_mascote", "bone_aba_alta"] or String(item) in TralhaDosSkatistas.COBRE_O_CABELO:
			tem_gorro = true
	var topo := base + 0.345
	if nome == "Hair_Punk" and not tem_gorro:
		TralhaDosSkatistas.cabelo_punk(self, base, rx, rz)
	elif nome != "" and not tem_gorro:
		# Casco de cabelo: entrada na testa, desce mais atrás e dos lados.
		var grosso := 0.012 if nome in ["Hair_Buzzed", "Hair_BuzzedFemale"] else 0.024
		var aneis := [
			anel(Vector3(0, base + 0.235, -0.01), rx + grosso, rz + grosso, cor, "Head"),
			anel(Vector3(0, base + 0.29, -0.012), rx * 0.97 + grosso, rz * 0.97 + grosso, cor, "Head"),
			anel(Vector3(0, base + 0.335 + grosso, -0.014), rx * 0.76 + grosso, rz * 0.78 + grosso, cor, "Head"),
			anel(Vector3(0, base + 0.36 + grosso * 1.4, -0.016), rx * 0.4, rz * 0.42, cor, "Head"),
		]
		aneis[0]["incl"] = 0.07
		aneis[1]["incl"] = 0.03
		solido(aneis, 8, Vector3.BACK, {"tipo": CABELO, "tampa_ini": false, "ponta_fim": 0.01})
		_topo = maxf(_topo, base + 0.37 + grosso * 1.4)
		match nome:
			"Hair_SimpleParted":
				# Franja jogada de lado.
				caixa(Vector3(0.05, base + 0.285, rz * 0.86), Vector3(0.16, 0.05, 0.06), cor, "Head", Basis(Vector3.BACK, -0.25), CABELO)
			"Hair_Long":
				# Cortina atrás até os ombros e mechas dos lados.
				solido([anel(Vector3(0, base + 0.28, -0.07), rx * 1.0, 0.08, cor, "Head"),
					anel(Vector3(0, base + 0.06, -0.1), rx * 1.02, 0.07, cor, "Head"),
					anel(Vector3(0, base - 0.08, -0.11), rx * 0.92, 0.05, cor, "Head")], 6, Vector3.BACK, {"tipo": CABELO})
				for lado in [-1.0, 1.0]:
					caixa(Vector3((rx + 0.01) * lado, base + 0.1, 0.03), Vector3(0.04, 0.2, 0.07), cor, "Head", Basis.IDENTITY, CABELO)
			"Hair_Buns":
				for lado in [-1.0, 1.0]:
					solido([anel(Vector3(0.1 * lado, topo - 0.01, -0.03), 0.045, 0.045, cor, "Head"),
						anel(Vector3(0.11 * lado, topo + 0.05, -0.03), 0.055, 0.055, cor, "Head"),
						anel(Vector3(0.115 * lado, topo + 0.1, -0.03), 0.03, 0.03, cor, "Head")], 6, Vector3.BACK, {"tipo": CABELO})
			"Hair_BuzzedFemale":
				caixa(Vector3(-0.06, base + 0.3, rz * 0.7), Vector3(0.12, 0.05, 0.1), cor, "Head", Basis(Vector3.BACK, 0.3), CABELO)
	if bool(a.get("barba", false)):
		# Barba em bloco: queixo, os dois lados do rosto, costeletas e bigode.
		var b := cor.darkened(0.1)
		var z := rz * cos(PI / 8.0)
		solido([anel(Vector3(0, base + 0.03, 0.02), rx * 0.86, z + 0.004, b, "Head"), anel(Vector3(0, base - 0.012, 0.028), rx * 0.72, z - 0.012, b.darkened(0.1), "Head"),
			anel(Vector3(0, base - 0.036, 0.034), rx * 0.42, z - 0.05, b.darkened(0.18), "Head")], 8, Vector3.BACK, {"tipo": CABELO, "ponta_fim": 0.01})
		for lado: float in [-1.0, 1.0]:
			caixa(Vector3(rx * 0.78 * lado, base + 0.06, z - 0.045), Vector3(0.045, 0.09, 0.07), b, "Head", Basis(Vector3.UP, 0.5 * lado), CABELO)
			caixa(Vector3(rx * 0.99 * lado, base + 0.13, 0.03), Vector3(0.022, 0.1, 0.05), b, "Head", Basis.IDENTITY, CABELO)


func _cabeca_acessorios(base: float, rx: float, rz: float, z_frente: float) -> void:
	var detalhe := _roupa(_cor("detalhe"))
	var detalhe2 := _roupa(_cor("detalhe2"))
	var testa := base + 0.235
	for item_v in a.get("acessorios", []):
		var item := String(item_v)
		if TralhaDosSkatistas.na_cabeca(self, item, base, rx, rz):
			continue
		match item:
			"gorro":
				var aneis := [
					anel(Vector3(0, testa - 0.01, -0.006), rx + 0.026, rz + 0.026, detalhe.darkened(0.25), "Head"),
					anel(Vector3(0, testa + 0.04, -0.008), rx + 0.026, rz + 0.026, detalhe.darkened(0.25), "Head"),
					anel(Vector3(0, testa + 0.05, -0.008), rx + 0.02, rz + 0.02, detalhe, "Head"),
					anel(Vector3(0, base + 0.335, -0.014), rx * 0.84 + 0.02, rz * 0.84 + 0.02, detalhe, "Head"),
					anel(Vector3(0, base + 0.39, -0.03), rx * 0.42, rz * 0.42, detalhe, "Head"),
				]
				aneis[0]["incl"] = 0.03
				aneis[1]["incl"] = 0.03
				solido(aneis, 8, Vector3.BACK, {"ponta_fim": 0.012})
				_topo = maxf(_topo, base + 0.41)
			"bone", "bone_tras":
				var frente := 1.0 if item == "bone" else -1.0
				solido([anel(Vector3(0, testa - 0.005, -0.008), rx + 0.034, rz + 0.034, detalhe, "Head"),
					anel(Vector3(0, base + 0.33, -0.012), rx * 0.9 + 0.034, rz * 0.9 + 0.034, detalhe, "Head"),
					anel(Vector3(0, base + 0.39, -0.014), rx * 0.5, rz * 0.5, detalhe, "Head")], 8, Vector3.BACK,
					{"tampa_ini": false, "ponta_fim": 0.01})
				caixa(Vector3(0, testa - 0.005, (rz + 0.08) * frente), Vector3(0.2, 0.016, 0.13), detalhe2, "Head",
					Basis(Vector3.RIGHT, -0.12 * frente))
				_topo = maxf(_topo, base + 0.38)
			"bandana":
				solido([anel(Vector3(0, testa - 0.01, -0.006), rx + 0.016, rz + 0.016, detalhe, "Head"),
					anel(Vector3(0, testa + 0.03, -0.006), rx + 0.016, rz + 0.016, detalhe, "Head")], 8, Vector3.BACK,
					{"tampa_ini": false, "tampa_fim": false})
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.025 * lado, testa - 0.05, -rz - 0.03), Vector3(0.03, 0.09, 0.015), detalhe.darkened(0.2), "Head",
						Basis(Vector3.FORWARD, 0.4 * lado))
			"fone":
				for i in 7:
					var ang := PI * float(i) / 6.0
					var p := Vector3(cos(ang) * (rx + 0.03), base + 0.16 + sin(ang) * 0.24, -0.01)
					caixa(p, Vector3(0.03, 0.03, 0.03), detalhe2, "Head", Basis(Vector3.BACK, ang))
				for lado in [-1.0, 1.0]:
					solido([anel(Vector3((rx + 0.01) * lado, base + 0.15, -0.01), 0.048, 0.048, detalhe, "Head"),
						anel(Vector3((rx + 0.05) * lado, base + 0.15, -0.01), 0.048, 0.048, detalhe, "Head")], 8, Vector3.UP)
			"oculos":
				_s = 1
				for lado in [-1.0, 1.0]:
					placa(Vector3(0.04 * lado, _olhos.y, z_frente + 0.012), 0.062, 0.036, Vector3.BACK, Vector3.UP, Color(0.04, 0.04, 0.06), "Head", METAL)
				_s = 0
				caixa(Vector3(0, _olhos.y + 0.01, z_frente + 0.01), Vector3(0.04, 0.01, 0.01), detalhe2, "Head")
			"capacete_obra":
				solido([anel(Vector3(0, testa - 0.02, -0.006), rx + 0.06, rz + 0.06, Color(0.95, 0.75, 0.1), "Head"),
					anel(Vector3(0, testa - 0.005, -0.006), rx + 0.03, rz + 0.03, Color(0.95, 0.75, 0.1), "Head"),
					anel(Vector3(0, base + 0.35, -0.01), rx * 0.8 + 0.03, rz * 0.8 + 0.03, Color(0.95, 0.75, 0.1), "Head"),
					anel(Vector3(0, base + 0.4, -0.01), rx * 0.3, rz * 0.3, Color(0.95, 0.75, 0.1), "Head")], 8, Vector3.BACK)
				_topo = maxf(_topo, base + 0.41)
			"chapeu_chef":
				# Chapéu de pizzaiolo: faixa reta e o topo estufado.
				var branco := _roupa(Color(0.96, 0.95, 0.9))
				solido([anel(Vector3(0, testa - 0.01, -0.006), rx + 0.03, rz + 0.03, branco, "Head"),
					anel(Vector3(0, base + 0.4, -0.01), rx + 0.03, rz + 0.03, branco, "Head"),
					anel(Vector3(0, base + 0.46, -0.01), rx + 0.07, rz + 0.07, branco, "Head"),
					anel(Vector3(0, base + 0.55, -0.01), rx + 0.05, rz + 0.05, branco, "Head"),
					anel(Vector3(0, base + 0.58, -0.01), rx * 0.5, rz * 0.5, branco, "Head")], 8, Vector3.BACK)
				_topo = maxf(_topo, base + 0.58)
			"quepe":
				# Quepe de segurança/condutor do metrô: copa azul, aba preta e distintivo.
				var azul := _roupa(Color(0.14, 0.2, 0.42))
				solido([anel(Vector3(0, testa - 0.01, -0.006), rx + 0.03, rz + 0.03, azul, "Head"),
					anel(Vector3(0, base + 0.34, -0.01), rx + 0.05, rz + 0.06, azul, "Head"),
					anel(Vector3(0, base + 0.37, -0.01), rx + 0.05, rz + 0.06, azul, "Head")], 8, Vector3.BACK)
				caixa(Vector3(0, testa - 0.01, rz + 0.06), Vector3(0.2, 0.014, 0.1), Color(0.05, 0.05, 0.06), "Head", Basis(Vector3.RIGHT, -0.15))
				caixa(Vector3(0, base + 0.3, rz + 0.04), Vector3(0.05, 0.04, 0.01), Color(0.95, 0.8, 0.2), "Head", Basis.IDENTITY, METAL)
				_topo = maxf(_topo, base + 0.38)
			"mascara_gas":
				# Máscara de gás (técnico da usina): vedação no rosto, dois visores e o filtro.
				_s = 1
				placa(Vector3(0, _olhos.y - 0.04, z_frente + 0.01), 0.2, 0.17, Vector3.BACK, Vector3.UP, Color(0.12, 0.12, 0.13), "Head", BORRACHA)
				for lado in [-1.0, 1.0]:
					placa(Vector3(0.045 * lado, _olhos.y, z_frente + 0.016), 0.05, 0.04, Vector3.BACK, Vector3.UP, Color(0.6, 0.85, 0.5), "Head", METAL)
				_s = 0
				solido([anel(Vector3(0, _olhos.y - 0.1, z_frente + 0.02), 0.035, 0.035, Color(0.25, 0.25, 0.26), "Head"),
					anel(Vector3(0, _olhos.y - 0.12, z_frente + 0.08), 0.045, 0.045, Color(0.25, 0.25, 0.26), "Head")], 6, Vector3.UP)
			"capacete_bombeiro":
				var vermelho := _roupa(Color(0.75, 0.12, 0.08))
				solido([anel(Vector3(0, testa - 0.04, -0.03), rx + 0.07, rz + 0.12, vermelho, "Head"),
					anel(Vector3(0, testa - 0.01, -0.01), rx + 0.035, rz + 0.035, vermelho, "Head"),
					anel(Vector3(0, base + 0.36, -0.01), rx * 0.8 + 0.03, rz * 0.8 + 0.03, vermelho, "Head"),
					anel(Vector3(0, base + 0.41, -0.01), rx * 0.3, rz * 0.3, vermelho, "Head")], 8, Vector3.BACK)
				caixa(Vector3(0, base + 0.33, rz + 0.04), Vector3(0.07, 0.07, 0.01), Color(0.95, 0.8, 0.25), "Head", Basis.IDENTITY, METAL)
				_topo = maxf(_topo, base + 0.42)
			"touca":
				# Touca de natação de borracha, com a faixa no meio.
				solido([anel(Vector3(0, testa - 0.015, -0.008), rx + 0.02, rz + 0.02, detalhe, "Head"),
					anel(Vector3(0, base + 0.33, -0.012), rx * 0.88 + 0.02, rz * 0.88 + 0.02, detalhe, "Head"),
					anel(Vector3(0, base + 0.385, -0.014), rx * 0.45, rz * 0.45, detalhe, "Head")], 8, Vector3.BACK, {"ponta_fim": 0.01})
				caixa(Vector3(0, base + 0.31, rz * 0.9 + 0.02), Vector3(0.035, 0.1, 0.02), Color(0.95, 0.93, 0.86), "Head", Basis(Vector3.RIGHT, -0.45))
				_topo = maxf(_topo, base + 0.4)
			"protetor_nariz":
				caixa(Vector3(0, _olhos.y - 0.05, z_frente + 0.03), Vector3(0.06, 0.05, 0.05), Color(0.97, 0.97, 0.95), "Head")
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.085 * lado, _olhos.y - 0.06, z_frente + 0.012), Vector3(0.05, 0.014, 0.01), Color(0.97, 0.97, 0.95), "Head")
			"snorkel":
				caixa(Vector3(0, _olhos.y, z_frente + 0.03), Vector3(0.25, 0.1, 0.05), Color(0.1, 0.12, 0.14), "Head", Basis.IDENTITY, BORRACHA)
				caixa(Vector3(0, _olhos.y, z_frente + 0.058), Vector3(0.21, 0.065, 0.01), Color(0.5, 0.85, 0.95), "Head", Basis.IDENTITY, METAL)
				caixa(Vector3(rx + 0.035, _olhos.y + 0.09, 0.05), Vector3(0.035, 0.42, 0.035), Color(0.95, 0.5, 0.15), "Head", Basis(Vector3.BACK, 0.12))
				caixa(Vector3(rx + 0.012, _olhos.y + 0.3, 0.05), Vector3(0.05, 0.04, 0.05), Color(0.95, 0.9, 0.3), "Head", Basis(Vector3.BACK, 0.12))
			"cabeca_mascote":
				# Fantasia do Glubão em tamanho de gente: gota de espuma furada com óculos escuros.
				var espuma := _roupa(Color(0.38, 0.85, 0.3))
				solido([anel(Vector3(0, base + 0.0, 0), rx * 1.1, rz * 1.1, espuma.darkened(0.15), "Head"),
					anel(Vector3(0, base + 0.12, 0), rx + 0.14, rz + 0.14, espuma, "Head"),
					anel(Vector3(0, base + 0.28, 0), rx + 0.13, rz + 0.13, espuma, "Head"),
					anel(Vector3(0, base + 0.43, 0), rx * 0.75, rz * 0.75, espuma, "Head"),
					anel(Vector3(0.03, base + 0.56, 0), rx * 0.2, rz * 0.2, espuma.lightened(0.1), "Head")], 9, Vector3.BACK, {"ponta_fim": 0.04})
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.09 * lado, base + 0.25, rz + 0.14), Vector3(0.14, 0.1, 0.05), Color(0.05, 0.05, 0.07), "Head", Basis.IDENTITY, METAL)
				caixa(Vector3(0, base + 0.1, rz + 0.145), Vector3(0.2, 0.04, 0.02), Color(0.95, 0.93, 0.86), "Head")
				_topo = maxf(_topo, base + 0.6)
			"moicano":
				for i in 6:
					var t := float(i) / 5.0
					var pz := lerpf(rz * 0.6, -rz * 0.95, t)
					var py := base + 0.36 - pow(t - 0.35, 2.0) * 0.12
					espinho(Vector3(0, py - 0.02, pz), Vector3(0, 1, -0.35 + t * 0.6), 0.024, 0.09 + sin(t * PI) * 0.05,
						_cor("cor_cabelo"), "Head", CABELO)
				_topo = maxf(_topo, base + 0.48)


# --- Acessórios do corpo -------------------------------------------------------------------------
func _acessorios() -> void:
	var detalhe := _roupa(_cor("detalhe"))
	var detalhe2 := _roupa(_cor("detalhe2"))
	var gosma := _cor("gosma", Color(0.45, 0.95, 0.2))
	var y3 := _p("spine_03").y
	var ombro_y := _p("upperarm_l").y
	for item_v in a.get("acessorios", []):
		var item := String(item_v)
		if TralhaDosSkatistas.no_corpo(self, item):
			continue
		match item:
			"corrente":
				# Corrente no pescoço com pingente.
				for i in 11:
					var ang := lerpf(-1.25, 1.25, float(i) / 10.0)
					caixa(Vector3(sin(ang) * 0.1, ombro_y + 0.02 - cos(ang) * 0.1 + 0.06, 0.09 + cos(ang) * 0.06), Vector3(0.022, 0.016, 0.01),
						COR_METAL, "spine_03", Basis(Vector3.BACK, ang), METAL)
				caixa(Vector3(0, ombro_y - 0.08, 0.152), Vector3(0.04, 0.05, 0.012), detalhe, "spine_03", Basis.IDENTITY, METAL)
			"spikes":
				for lado in [-1.0, 1.0]:
					for i in 3:
						espinho(Vector3((0.12 + i * 0.04) * lado, ombro_y + 0.04 - i * 0.012, -0.01), Vector3(0.35 * lado, 1, 0), 0.014, 0.05,
							COR_METAL, "spine_03", METAL)
			"joelheira_e", "joelheira_d":
				var sufixo := "_l" if item.ends_with("_e") else "_r"
				var joelho := _p("calf" + sufixo)
				# Em cima da calça comprida ou da pele (bermuda/shortinho).
				var frente := 0.11 if int(a.get("tipo_calca", 2)) == 2 else 0.062
				caixa(Vector3(joelho.x * 0.95, joelho.y - 0.01, joelho.z + frente), Vector3(0.13, 0.14, 0.05), detalhe2, "calf" + sufixo,
					Basis.IDENTITY, BORRACHA)
				caixa(Vector3(joelho.x * 0.95, joelho.y - 0.01, joelho.z + frente + 0.027), Vector3(0.08, 0.07, 0.01), detalhe, "calf" + sufixo)
			"munhequeira_e", "munhequeira_d":
				var sufixo := "_l" if item.ends_with("_e") else "_r"
				var pulso := _p("hand" + sufixo)
				var eixo := (pulso - _p("lowerarm" + sufixo)).normalized()
				solido([anel(pulso - eixo * 0.07, 0.056, 0.058, detalhe, "lowerarm" + sufixo),
					anel(pulso - eixo * 0.015, 0.054, 0.056, detalhe, "lowerarm" + sufixo)], 6, Vector3.BACK)
			"boia_patinho":
				# Boia de patinho na cintura, com a cabeça na frente.
				var yb := _p("pelvis").y + 0.1
				var amarelo := _roupa(Color(0.97, 0.8, 0.25))
				for i in 12:
					var a0 := TAU * i / 12.0
					var meio := Vector3(sin(a0) * 0.29, yb, cos(a0) * 0.25)
					caixa(meio, Vector3(0.17, 0.13, 0.14), amarelo if i % 3 != 0 else amarelo.lightened(0.15), "pelvis", Basis(Vector3.UP, a0), BORRACHA)
				caixa(Vector3(0, yb + 0.17, 0.33), Vector3(0.09, 0.2, 0.1), amarelo, "pelvis", Basis(Vector3.RIGHT, 0.2), BORRACHA)
				caixa(Vector3(0, yb + 0.29, 0.37), Vector3(0.15, 0.13, 0.16), amarelo, "pelvis", Basis.IDENTITY, BORRACHA)
				caixa(Vector3(0, yb + 0.27, 0.48), Vector3(0.1, 0.035, 0.09), Color(0.95, 0.5, 0.15), "pelvis")
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.076 * lado, yb + 0.32, 0.41), Vector3(0.01, 0.03, 0.03), Color(0.05, 0.05, 0.06), "pelvis")
			"pe_de_pato":
				for sufixo in ["_l", "_r"]:
					var pe := _p("foot" + sufixo)
					caixa(Vector3(pe.x, 0.035, pe.z + 0.24), Vector3(0.24, 0.025, 0.3), _roupa(_cor("tenis")), "foot" + sufixo, Basis.IDENTITY, BORRACHA)
					caixa(Vector3(pe.x, 0.05, pe.z + 0.12), Vector3(0.15, 0.06, 0.1), _roupa(_cor("tenis")).darkened(0.2), "foot" + sufixo, Basis.IDENTITY, BORRACHA)
			"colete_salva_vidas":
				for z in [0.17, -0.17]:
					caixa(Vector3(0, y3 - 0.03, z), Vector3(0.38, 0.36, 0.08), detalhe, "spine_03", Basis.IDENTITY)
				for y in [-0.12, 0.06]:
					caixa(Vector3(0, y3 + y, 0.215), Vector3(0.38, 0.035, 0.01), Color(0.12, 0.12, 0.13), "spine_03")
					caixa(Vector3(0, y3 + y, 0.225), Vector3(0.05, 0.05, 0.015), COR_METAL, "spine_03", Basis.IDENTITY, METAL)
			"mochila":
				caixa(Vector3(0, y3 - 0.06, -0.22), Vector3(0.3, 0.36, 0.15), detalhe, "spine_03")
				caixa(Vector3(0, y3 - 0.17, -0.3), Vector3(0.24, 0.13, 0.04), detalhe.darkened(0.25), "spine_03")
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.1 * lado, ombro_y - 0.03, 0.0), Vector3(0.04, 0.02, 0.3), detalhe2, "spine_03", Basis(Vector3.RIGHT, 0.2))
			"explosivos":
				var y2 := _p("spine_02").y - 0.08
				for i in 7:
					var ang := lerpf(-1.4, 1.4, float(i) / 6.0)
					solido([anel(Vector3(sin(ang) * 0.205, y2 - 0.09, cos(ang) * 0.15), 0.03, 0.03, Color(0.75, 0.16, 0.1), "spine_02"),
						anel(Vector3(sin(ang) * 0.205, y2 + 0.09, cos(ang) * 0.15), 0.03, 0.03, Color(0.75, 0.16, 0.1), "spine_02")],
						6, Vector3.BACK)
				solido([anel(Vector3(0, y2 + 0.03, 0.0), 0.215, 0.165, Color(0.25, 0.2, 0.15), "spine_02"),
					anel(Vector3(0, y2 + 0.06, 0.0), 0.215, 0.165, Color(0.25, 0.2, 0.15), "spine_02")], 8, Vector3.BACK,
					{"tampa_ini": false, "tampa_fim": false})
				caixa(Vector3(0, y2 + 0.1, 0.17), Vector3(0.08, 0.06, 0.03), Color(0.2, 0.2, 0.2), "spine_02")
				caixa(Vector3(0, y2 + 0.1, 0.188), Vector3(0.03, 0.02, 0.01), Color(1.0, 0.2, 0.1), "spine_02", Basis.IDENTITY, GOSMA)
			"pustulas":
				for i in 9:
					var ang := _rng.randf_range(-2.6, 2.6)
					var raio := _rng.randf_range(0.025, 0.055)
					var py := _rng.randf_range(_p("spine_02").y, ombro_y)
					var c := Vector3(sin(ang) * 0.2, py, cos(ang) * 0.14)
					solido([anel(c - c.normalized() * 0.0 + Vector3(0, -raio * 0.6, 0), raio, raio, gosma.lerp(Color(0.8, 0.75, 0.3), 0.4), "spine_03"),
						anel(c + Vector3(0, raio * 0.6, 0), raio * 0.7, raio * 0.7, gosma, "spine_03")], 5, Vector3.BACK,
						{"tipo": GOSMA, "ponta_fim": raio * 0.5, "ponta_ini": raio * 0.3})
			"garganta":
				var py := _p("neck_01").y
				solido([anel(Vector3(0, py - 0.04, 0.07), 0.06, 0.05, gosma.lerp(_pele(), 0.5), "neck_01"),
					anel(Vector3(0, py + 0.02, 0.09), 0.08, 0.07, gosma.lerp(_pele(), 0.3), "neck_01"),
					anel(Vector3(0, py + 0.07, 0.07), 0.05, 0.04, gosma.lerp(_pele(), 0.5), "neck_01")], 6, Vector3.BACK, {"tipo": GOSMA})
			"placas":
				var cor := Color(0.18, 0.2, 0.24)
				caixa(Vector3(0, y3, 0.17), Vector3(0.38, 0.3, 0.06), cor, "spine_03", Basis(Vector3.RIGHT, -0.1), METAL)
				caixa(Vector3(0, y3, -0.17), Vector3(0.38, 0.3, 0.06), cor, "spine_03", Basis(Vector3.RIGHT, 0.1), METAL)
				for lado in [-1.0, 1.0]:
					caixa(Vector3(0.23 * lado, ombro_y + 0.04, 0.0), Vector3(0.15, 0.06, 0.22), cor.lightened(0.05), "spine_03",
						Basis(Vector3.BACK, -0.35 * lado), METAL)
				caixa(Vector3(0, y3 + 0.07, 0.205), Vector3(0.16, 0.05, 0.01), Color(0.95, 0.85, 0.2), "spine_03")


## Zumbis: costelas à mostra, feridas e baba escorrendo.
func _feridas_extras() -> void:
	var y2 := _p("spine_02").y
	var lado := 1.0 if _rng.randf() < 0.5 else -1.0
	if _rng.randf() < 0.55:
		var centro := Vector3(0.12 * lado, y2 + 0.06, 0.13)
		var normal := Vector3(0.5 * lado, 0, 1).normalized()
		placa(centro, 0.11, 0.13, normal, Vector3.UP, COR_FERIDA, "spine_02", FERIDA)
		for i in 3:
			caixa(centro + normal * 0.006 + Vector3(0, -0.04 + i * 0.04, 0), Vector3(0.1, 0.014, 0.012), COR_OSSO, "spine_02",
				Basis(Vector3.UP, -0.45 * lado))
	for i in _rng.randi_range(1, 3):
		var ang := _rng.randf_range(-2.8, 2.8)
		var y := _rng.randf_range(_p("pelvis").y, _p("upperarm_l").y - 0.05)
		var normal := Vector3(sin(ang), 0, cos(ang))
		var raio := Vector2(0.2, 0.145)
		var pos := Vector3(sin(ang) * raio.x, y, cos(ang) * raio.y)
		var ossos := _ossos_do_tronco(y)
		_tri(pos + Vector3(-0.03, 0.03, 0), pos + Vector3(0.035, 0.01, 0), pos + Vector3(-0.005, -0.04, 0), normal, COR_FERIDA, FERIDA, 0.0,
			ossos[0], ossos[1], ossos[2])


# --- Atlas de estampas ---------------------------------------------------------------------------
static func _rect_estampa(indice: int) -> Rect2:
	return Rect2(float(indice) / N_ESTAMPAS, 0.0, 1.0 / N_ESTAMPAS, 1.0)


## Estampas de camiseta em pixel art 16×16 (geradas uma vez): caveira, raio, "13", anarquia,
## estrela e olho. Papel com contorno preto (vira cor sólida na roupa).
static func atlas_de_estampas() -> ImageTexture:
	if _atlas:
		return _atlas
	var desenhos := [
		["................", ".....######.....", "....########....", "...##########...", "...##########...", "...#..##..###...",
			"...#..##..###...", "...##########...", "....###..###....", ".....######.....", ".....#.#.#.#....", ".....######.....",
			"................", "...#........#...", "....#......#....", "................"],
		["................", "........####....", ".......####.....", "......####......", ".....####.......", "....#########...",
			"...#########....", ".......####.....", "......####......", ".....####.......", "....###.........", "...##...........",
			"..#.............", "................", "................", "................"],
		["................", "..##....#####...", ".###....######..", "####........##..", "..##.......###..", "..##.....####...",
			"..##.......###..", "..##........##..", "..##........##..", "..##...#######..", "######.######...", "######..####....",
			"................", "................", "................", "................"],
		["....########....", "...##......##...", "..##...##...##..", ".##...####...##.", ".#...##..##...#.", ".#..##....##..#.",
			".#..##########.#", ".#.##......##..#", ".#.#........#..#", ".##..........###", "..##........##..", "...##......##...",
			"....########....", "................", "................", "................"],
		["................", ".......##.......", ".......##.......", "......####......", "......####......", "##############..",
			".############...", "...########.....", "...#########....", "..####..####....", "..###....###....", ".##........##...",
			"................", "................", "................", "................"],
		["................", "................", "................", "....########....", "..##........##..", ".#....####....#.",
			"#....######....#", "#....##..##....#", "#....######....#", ".#....####....#.", "..##........##..", "....########....",
			"................", "................", "................", "................"],
	]
	var img := Image.create(16 * N_ESTAMPAS, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var papel := Color(0.95, 0.93, 0.85)
	var tinta := Color(0.08, 0.07, 0.07)
	for e in desenhos.size():
		var linhas: Array = desenhos[e]
		for y in 16:
			var linha: String = linhas[y]
			for x in 16:
				if linha[x] == "#":
					img.set_pixel(e * 16 + x, y, papel)
		# Contorno preto em volta do desenho.
		for y in 16:
			for x in 16:
				if img.get_pixel(e * 16 + x, y).a > 0.5:
					continue
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx := x + d.x
					var ny := y + d.y
					if nx >= 0 and nx < 16 and ny >= 0 and ny < 16 and (linhas[ny] as String)[nx] == "#":
						img.set_pixel(e * 16 + x, y, tinta)
						break
	_atlas = ImageTexture.create_from_image(img)
	return _atlas
