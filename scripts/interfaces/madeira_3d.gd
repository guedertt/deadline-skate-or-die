class_name Madeira3D
extends Node3D
## Uma peça de madeira ou metal com volume: corpo grosso de quinas chanfradas, letra pregada por cima e
## contorno de foco. A mesma peça serve para a foto em cache (Sucata3D) e para o desenho ao vivo
## (PecaViva): mesmo shader, mesma pose, então uma vira a outra sem salto.
##
## Uma unidade = um pixel da interface; quem monta escala o nó pela resolução da janela. A perspectiva e
## a luz são contas do shader, por isso várias peças cabem na mesma foto, cada uma com o seu ponto de fuga.

const SHADER := preload("res://recursos/shaders/sucata.gdshader")
const MADEIRA := Color("875a33")
const PONTA_CRUA := Color("b98a54")
const METAL := Color("77757c")
const LATA := Color("c22a20")
## Direção de onde vem a luz (de cima, à esquerda, um pouco de frente).
const LUZ := Vector3(-0.46, 0.7, 0.55)
## A câmera olha a peça assim (graus): aparecem a frente, a parte de baixo e um lado.
const CAMERA := Vector2(-16.0, 7.0)
const LETRA_MINIMA_3D := 22
const LETRAS_NO_MAXIMO_3D := 16

static var _material: ShaderMaterial
static var _materiais_de_icone := {}

var espessura := 14.0
## Altura (z) da face da frente, onde a letra é pregada.
var frente := 0.0
var tamanho := Vector2.ONE
## Pose parada: x e y em graus (já com a câmera).
var repouso := Vector2.ZERO
var _eixo: Node3D
var _partes: Array[MeshInstance3D] = []
var _iluminadas: Array[MeshInstance3D] = []
var _casca: MeshInstance3D


## Peças com volume (as outras continuam de frente, em pixel grande).
static func tem_volume(peca: Sucata3D.Peca) -> bool:
	return peca in [Sucata3D.Peca.TABUA, Sucata3D.Peca.TABUA_PINTADA, Sucata3D.Peca.PLACA, Sucata3D.Peca.TECLA, Sucata3D.Peca.MOLDURA]


## A letra é cortada em volume (palavra curta e grande) ou pintada na tábua?
static func letra_em_volume(texto: String, corpo: int) -> bool:
	return corpo >= LETRA_MINIMA_3D and texto.length() <= LETRAS_NO_MAXIMO_3D


## Quanto a luz deixa passar da cor numa face virada para `normal` (igual ao shader).
static func luz_na_face(normal: Vector3) -> float:
	return 0.36 + 0.76 * maxf(normal.normalized().dot(LUZ.normalized()), 0.0)


## Cor da frente como aparece na tela (para conferir a leitura da letra).
static func cor_da_frente(peca: Sucata3D.Peca) -> Color:
	var cor := MADEIRA
	if peca == Sucata3D.Peca.TABUA_PINTADA:
		cor = Constantes.COR_VERDE_ACIDO.darkened(0.05)
	elif peca == Sucata3D.Peca.PLACA:
		cor = LATA
	var l := luz_na_face(Vector3(0, sin(deg_to_rad(-CAMERA.x)), 1))
	return Color(cor.r * l, cor.g * l, cor.b * l).clamp()


## Monta a peça. `letra`: {} ou {texto, fonte, corpo, cor, alinhamento, area (Rect2 no botão), icone, icone_cor}.
static func criar(peca: Sucata3D.Peca, t: Vector2, semente: int, letra := {}, inclinada := false, apertada := false) -> Madeira3D:
	var p := Madeira3D.new()
	p.tamanho = t
	p._eixo = Node3D.new()
	p.add_child(p._eixo)
	var rng := RandomNumberGenerator.new()
	rng.seed = semente * 7919 + int(peca) * 131 + 17
	p.espessura = clampf(t.y * 0.36, 8.0, 20.0)
	p.repouso = Vector2(CAMERA.x, 0.0)
	var m := MalhaLowPoly.new()
	match peca:
		Sucata3D.Peca.TABUA:
			p.frente = p._tabua(m, t, rng, false)
		Sucata3D.Peca.TABUA_PINTADA:
			p.frente = p._tabua(m, t, rng, true)
		Sucata3D.Peca.PLACA:
			p.frente = p._placa(m, t, rng)
		Sucata3D.Peca.TECLA:
			p._tecla(m, t, apertada)
		Sucata3D.Peca.MOLDURA:
			p._moldura(m, t, rng)
	if inclinada:
		# Peça comprida vira menos: o que conta é quanto a ponta entra na tela.
		var folga := minf(1.0, 330.0 / maxf(t.x, 1.0))
		p.repouso = Vector2(CAMERA.x + rng.randf_range(-4.0, 4.0), (CAMERA.y + rng.randf_range(-6.0, 6.0)) * folga)
	var malha := m.construir(null)
	if peca != Sucata3D.Peca.TECLA and peca != Sucata3D.Peca.MOLDURA:
		p._casca = p._parte(malha, Constantes.COR_VERDE_ACIDO, true)
		p._casca.position.z = 0.0
	p._iluminadas.append(p._parte(malha, Color.WHITE))
	if String(letra.get("texto", "")) != "" or letra.get("icone") != null:
		p.pregar_letra(letra)
	p.posar(p.repouso)
	return p


## Põe a peça na pose: giro em graus, avanço para a câmera, balanço no prego de cima (radianos).
func posar(giro: Vector2, avanco := 0.0, balanco := 0.0, foco := 0.0, faixa := -99999.0) -> void:
	var base := Basis.from_euler(Vector3(deg_to_rad(giro.x), deg_to_rad(giro.y), 0.0))
	var prego := Vector3(0, tamanho.y * 0.36, 0)
	var pendulo := Transform3D(Basis(Vector3.BACK, balanco), prego) * Transform3D(Basis.IDENTITY, -prego)
	_eixo.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0, avanco)) * pendulo * Transform3D(base, Vector3.ZERO)
	if _casca:
		var g := 3.0 * foco
		_casca.visible = foco > 0.02
		_casca.scale = Vector3((tamanho.x + g * 2.0) / tamanho.x, (tamanho.y + g * 2.0 + 1.0) / tamanho.y, 0.02)
	for parte in _iluminadas:
		parte.set_instance_shader_parameter("brilho", 1.0 + 0.1 * foco)
		parte.set_instance_shader_parameter("faixa", faixa)


## Conta ao shader onde fica o centro da peça e a distância do olho (na escala do mundo da foto).
func no_lugar(centro: Vector3, escala: float) -> void:
	position = centro
	scale = Vector3.ONE * escala
	for parte in _partes:
		parte.set_instance_shader_parameter("centro", centro)
		parte.set_instance_shader_parameter("escala", escala)
		parte.set_instance_shader_parameter("distancia", tamanho.x * 1.1 + 190.0)


## Peça solta que acompanha esta (corrente, objeto pendurado), com o mesmo ponto de fuga.
func anexar(malha: Mesh, pai: Node3D, tinta := Color.WHITE, chapada := false) -> MeshInstance3D:
	var no := _parte(malha, tinta, chapada)
	no.reparent(pai, false)
	if not chapada:
		_iluminadas.append(no)
	return no


## Escurece ou acende a peça inteira, letra pintada também (1 = normal). Chamar depois de `posar`.
func clarear(quanto: float) -> void:
	for parte in _partes:
		parte.set_instance_shader_parameter("brilho", quanto)


func desligar() -> void:
	for parte in _partes:
		parte.set_instance_shader_parameter("cinza", 1.0)


func _parte(malha: Mesh, tinta: Color, chapada := false, lado := Color(0, 0, 0, 0)) -> MeshInstance3D:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.material_override = _material
	# Em Vector4: uma Color aqui chegaria ao shader já convertida para linear.
	no.set_instance_shader_parameter("tinta", Vector4(tinta.r, tinta.g, tinta.b, tinta.a))
	no.set_instance_shader_parameter("lado", Vector4(lado.r, lado.g, lado.b, lado.a))
	no.set_instance_shader_parameter("chapada", 1.0 if chapada else 0.0)
	no.set_instance_shader_parameter("faixa", -99999.0)
	_eixo.add_child(no)
	_partes.append(no)
	return no


# --- Letra -----------------------------------------------------------------------------------------
## Prega mais uma letra na frente da peça. `quebrar`: o texto quebra em linhas na largura da área.
func pregar_letra(letra: Dictionary) -> void:
	var area: Rect2 = letra["area"]
	var corpo: int = letra["corpo"]
	var cor: Color = letra["cor"]
	var meio := Vector3(area.get_center().x - tamanho.x * 0.5, tamanho.y * 0.5 - area.get_center().y, frente)
	if letra.get("icone") != null:
		var lado: float = letra["icone_lado"]
		var q := QuadMesh.new()
		q.size = Vector2.ONE * lado
		var icone := _parte(q, letra["icone_cor"], true)
		icone.material_override = _material_do_icone(letra["icone"])
		icone.position = Vector3(letra["icone_x"] - tamanho.x * 0.5, meio.y, frente + 1.0)
	if String(letra["texto"]) == "":
		return
	var em_volume := letra_em_volume(letra["texto"], corpo)
	var malha := TextMesh.new()
	malha.font = letra["fonte"]
	malha.font_size = corpo
	malha.pixel_size = 1.0
	malha.curve_step = 3.0 if em_volume else 1.0
	malha.depth = clampf(corpo * 0.24, 5.0, 11.0) if em_volume else 0.0
	malha.text = letra["texto"]
	malha.horizontal_alignment = letra["alinhamento"]
	malha.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if letra.get("quebrar", false):
		malha.autowrap_mode = TextServer.AUTOWRAP_WORD
		malha.width = area.size.x
	var largura := malha.get_aabb().size.x
	var aperto := minf(1.0, area.size.x / maxf(largura, 1.0))
	if letra["alinhamento"] == HORIZONTAL_ALIGNMENT_LEFT:
		meio.x = area.position.x - tamanho.x * 0.5
	var fundura := malha.depth
	# A letra em volume perde luz na inclinação: a cor compensa.
	var no := _parte(malha, cor * 1.14 if em_volume else cor, not em_volume, Color(0.5, 0.33, 0.17) if em_volume and cor.get_luminance() > 0.3 else (Color(0.36, 0.44, 0.08) if em_volume else Color(0, 0, 0, 0)))
	no.scale = Vector3(aperto, aperto, 1.0)
	no.position = meio + Vector3(0, 0, fundura * 0.5 + 0.4)
	if em_volume:
		_iluminadas.append(no)
	# Sombra da letra na tábua: a mesma letra achatada, caída para o lado contrário da luz.
	if em_volume or cor.get_luminance() > 0.3:
		var sombra := _parte(malha, Color(0.13, 0.07, 0.03) if cor.get_luminance() > 0.3 else Color(0.36, 0.55, 0.03), true)
		sombra.scale = Vector3(aperto, aperto, 0.01)
		var cai := fundura * 0.55 if em_volume else 1.3
		sombra.position = meio + Vector3(cai, -cai, 0.15)


static func _material_do_icone(textura: Texture2D) -> ShaderMaterial:
	if not _materiais_de_icone.has(textura):
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter("figura", textura)
		mat.set_shader_parameter("tem_figura", true)
		_materiais_de_icone[textura] = mat
	return _materiais_de_icone[textura]


# --- Formas ----------------------------------------------------------------------------------------
## Bloco grosso com o contorno dado (em volta, no sentido do relógio): frente lascada em poucas faces,
## chanfro em toda a beirada e laterais. `dobra` levanta as pontas (chapa torta).
static func bloco(m: MalhaLowPoly, contorno: PackedVector2Array, z0: float, z1: float, chanfro: float, cor: Color, cor_lado: Color,
		rng: RandomNumberGenerator, relevo := 1.8, dobra := 0.0) -> void:
	var n := contorno.size()
	var dentro := PackedVector2Array()
	var zf := PackedFloat32Array()
	var maior := 1.0
	for p in contorno:
		maior = maxf(maior, absf(p.x))
	for i in n:
		var a := contorno[(i + n - 1) % n]
		var b := contorno[i]
		var c := contorno[(i + 1) % n]
		var na := (b - a).normalized()
		var nb := (c - b).normalized()
		var para_dentro := (Vector2(na.y, -na.x) + Vector2(nb.y, -nb.x)).normalized()
		dentro.append(b + para_dentro * chanfro * rng.randf_range(0.75, 1.3))
		var ponta := maxf(absf(b.x) / maior - 0.72, 0.0) / 0.28
		zf.append(z1 + rng.randf_range(0.0, relevo) + dobra * ponta)
	var faces := Geometry2D.triangulate_polygon(dentro)
	for i in range(0, faces.size(), 3):
		_tri(m, _v(dentro, zf, faces[i]), _v(dentro, zf, faces[i + 1]), _v(dentro, zf, faces[i + 2]), cor)
	for i in n:
		var j := (i + 1) % n
		var fora := (contorno[i] + contorno[j]) * 0.5
		var normal := (contorno[j] - contorno[i]).normalized()
		var para_fora := Vector3(-normal.y, normal.x, 0.0)
		var zi := zf[i] - chanfro * 0.75
		var zj := zf[j] - chanfro * 0.75
		var oi := Vector3(contorno[i].x, contorno[i].y, zi)
		var oj := Vector3(contorno[j].x, contorno[j].y, zj)
		m.quad(_v(dentro, zf, i), _v(dentro, zf, j), oj, oi, cor.lightened(0.06), para_fora + Vector3.BACK)
		m.quad(oi, oj, Vector3(oj.x, oj.y, z0), Vector3(oi.x, oi.y, z0), cor_lado if absf(fora.x) < maior * 0.9 else cor_lado.lightened(0.12), para_fora)


static func _v(p: PackedVector2Array, z: PackedFloat32Array, i: int) -> Vector3:
	return Vector3(p[i].x, p[i].y, z[i])


static func _tri(m: MalhaLowPoly, a: Vector3, b: Vector3, c: Vector3, cor: Color) -> void:
	if (b - a).cross(c - a).z < 0.0:
		m.triangulo(a, c, b, cor)
	else:
		m.triangulo(a, b, c, cor)


## Contorno de tábua serrada e quebrada à mão: pontas em ângulos diferentes, um ou dois entalhes.
static func _contorno_de_tabua(t: Vector2, quebra: float, rng: RandomNumberGenerator, entalhes := true) -> PackedVector2Array:
	var h := t * 0.5
	var p := PackedVector2Array()
	var trechos := clampi(int(t.x / 130.0), 1, 5)
	var mordida := rng.randi() % (trechos * 2) if entalhes and t.x > 90.0 else -1
	for lado in 2:  # em cima da esquerda para a direita; embaixo da direita para a esquerda
		var s := 1.0 if lado == 0 else -1.0
		var x0 := -h.x + rng.randf_range(0.2, 1.0) * quebra
		var x1 := h.x - rng.randf_range(0.2, 1.0) * quebra
		for i in trechos + 1:
			p.append(Vector2(lerpf(x0, x1, float(i) / trechos), h.y - rng.randf_range(0.0, 1.8)) * s)
			if i < trechos and mordida == lado * trechos + i:
				var x := lerpf(x0, x1, (i + rng.randf_range(0.25, 0.75)) / trechos)
				var fundo := minf(t.y * 0.11, 6.0)
				p.append(Vector2(x - rng.randf_range(5, 10), h.y - 0.8) * s)
				p.append(Vector2(x, h.y - fundo) * s)
				p.append(Vector2(x + rng.randf_range(4, 14), h.y - 1.0) * s)
		# Ponta quebrada: dois ou três dentes grandes.
		var dentes := 2 if t.y < 44.0 else 3
		for i in dentes:
			var y := lerpf(h.y, -h.y, (i + rng.randf_range(0.75, 1.25)) / (dentes + 1))
			p.append(Vector2(h.x - (rng.randf_range(0.0, 0.35) if i % 2 == 0 else rng.randf_range(0.7, 1.25)) * quebra, y) * s)
	return p


## Tábua avulsa, da mesma família das da interface, para objetos do mundo (tapumes, mesa): `lugar` põe o
## centro; `medida` = comprimento (x), largura (y) e grossura (z), em metros.
static func prancha(m: MalhaLowPoly, lugar: Transform3D, medida: Vector3, cor: Color, rng: RandomNumberGenerator, com_pregos := false) -> void:
	var antes := m.base
	var e := maxf(medida.y / 46.0, 0.001)  # uma tábua de botão tem uns 46 de largura
	m.base = antes * lugar * Transform3D(Basis.from_scale(Vector3.ONE * e), Vector3.ZERO)
	var t := Vector2(medida.x, medida.y) / e
	var g := medida.z / e * 0.5
	bloco(m, _contorno_de_tabua(t, 6.0, rng), -g, g, minf(4.0, g), cor, cor.darkened(0.12), rng, 1.2)
	if com_pregos:
		for lado: float in [-1.0, 1.0]:
			var p := Vector3(lado * (t.x * 0.5 - 26.0), rng.randf_range(-6.0, 6.0), g)
			m.cilindro(p, 3.4, 3.0, 6, Color(0.72, 0.7, 0.68), Vector3(90 + rng.randf_range(-20, 20), 0, rng.randf_range(-20, 20)))
	m.base = antes


## Devolve a altura (z) da frente, onde a letra é pregada.
func _tabua(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator, pintada: bool) -> float:
	var ripas := clampi(int(round(t.y / 66.0)), 1, 8)
	var altura := t.y / ripas
	var e := espessura
	var c := clampf(altura * 0.085, 2.0, 5.0)
	var quebra := minf(9.0, t.x * 0.07)
	var tom_da_tabua := MADEIRA.lightened(rng.randf_range(0.0, 0.03))
	for r in ripas:
		var tom := tom_da_tabua if r % 2 == 0 else tom_da_tabua.darkened(rng.randf_range(0.05, 0.14))
		var torto := deg_to_rad(rng.randf_range(-1.0, 1.0) * minf(1.0, 110.0 / t.x))
		m.base = Transform3D(Basis(Vector3.BACK, torto), Vector3(0, t.y * 0.5 - altura * (r + 0.5) + e * 0.06, -r % 2 * 1.5))
		var corpo := Vector2(t.x, altura - e * 0.12 + (2.0 if ripas > 1 else 0.0))
		bloco(m, _contorno_de_tabua(corpo, quebra, rng), -e * 0.5, e * 0.5, c, tom, tom.darkened(0.12), rng)
		if pintada:
			var tinta := Constantes.COR_VERDE_ACIDO.darkened(0.05)
			var demao := corpo - Vector2(c * 2.6 + 5.0, c * 2.2)
			bloco(m, _contorno_de_tabua(demao, quebra * 1.5, rng), e * 0.5, e * 0.5 + 3.4, 1.8, tinta, tinta.darkened(0.25), rng, 0.6)
			for k in 2 if t.x > 110.0 else 1:
				var lado := -1.0 if k == 0 else 1.0
				_lasca(m, Vector3(lado * (demao.x * 0.5 - rng.randf_range(12.0, 20.0)), rng.randf_range(-0.22, 0.22) * demao.y, e * 0.5 + 4.2), minf(7.5, altura * 0.13), tom, rng)
		elif t.x > 150.0:
			# Lascado de formão numa das pontas: duas faces, uma na luz e outra na sombra.
			var lado := -1.0 if rng.randf() < 0.5 else 1.0
			_talho(m, Vector3(lado * t.x * rng.randf_range(0.36, 0.41), rng.randf_range(-0.2, 0.2) * altura, e * 0.5 + 2.0), minf(26.0, t.x * 0.09), altura * 0.09, tom, rng)
	m.base = Transform3D.IDENTITY
	var frente := e * 0.5 + (4.2 if pintada else 1.9)
	var recuo := Vector2(minf(13.0, t.x * 0.085), minf(12.0, t.y * 0.22))
	var raio := clampf(t.y * 0.062, 2.2, 4.0)
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		_prego(m, Vector3(canto.x * (t.x * 0.5 - recuo.x), canto.y * (t.y * 0.5 - recuo.y), frente - 1.0), raio, rng)
	# Fita prateada numa ponta, em cerca de uma em cada cinco tábuas compridas.
	if not pintada and rng.randf() < 0.2 and t.x > 190.0:
		var lado := -1.0 if rng.randf() < 0.5 else 1.0
		m.caixa(Vector3(lado * (t.x * 0.5 - 24.0), 0, frente), Vector3(13, t.y * 0.98, 1.2), Color(0.6, 0.62, 0.66), Vector3(0, 0, lado * 7.0))
	return frente


## Tinta que soltou: buraco facetado mostrando a madeira, com a beirada grossa da tinta em volta.
func _lasca(m: MalhaLowPoly, c: Vector3, r: float, madeira: Color, rng: RandomNumberGenerator) -> void:
	var fora: Array[Vector3] = []
	var dentro: Array[Vector3] = []
	for i in 6:
		var a := -TAU * i / 6.0 + rng.randf_range(-0.25, 0.25)
		var d := Vector3(cos(a) * 1.25, sin(a), 0) * r * rng.randf_range(0.7, 1.25)
		fora.append(c + d)
		dentro.append(c + d * 0.72)
	for i in 6:
		var j := (i + 1) % 6
		# A parede do buraco olha para dentro: escura do lado de cima, clara do de baixo.
		m.quad(fora[i], fora[j], dentro[j], dentro[i], Constantes.COR_VERDE_ACIDO.darkened(0.1), (c - (fora[i] + fora[j]) * 0.5).normalized() + Vector3.BACK * 0.3)
	for i in range(1, 5):
		_tri(m, dentro[0], dentro[i], dentro[i + 1], madeira.lightened(0.05))


func _talho(m: MalhaLowPoly, c: Vector3, comprimento: float, altura: float, madeira: Color, rng: RandomNumberGenerator) -> void:
	var a := c + Vector3(-comprimento, rng.randf_range(-1, 1), 0)
	var b := c + Vector3(comprimento, rng.randf_range(-1, 1), 0)
	var cima := c + Vector3(comprimento * 0.2, altura, 0)
	var baixo := c + Vector3(-comprimento * 0.15, -altura * 0.8, 0)
	m.triangulo(a, b, cima, madeira.darkened(0.42))
	m.triangulo(a, baixo, b, madeira.lightened(0.2))


## Prego saltado e torto: sombra na tábua, haste e cabeça facetada.
func _prego(m: MalhaLowPoly, p: Vector3, raio: float, rng: RandomNumberGenerator) -> void:
	var torto := Vector3(90 + rng.randf_range(-24, 24), 0, rng.randf_range(-24, 24))
	var eixo := Basis.from_euler(torto * (PI / 180.0)) * Vector3.UP
	m.cilindro(p + Vector3(raio * 0.45, -raio * 0.55, 0.6), raio * 1.15, 0.3, 6, Color(0.3, 0.18, 0.1), Vector3(90, 0, 0))
	m.cilindro(p, raio * 0.42, raio * 1.3, 5, Color(0.42, 0.4, 0.4), torto)
	m.cilindro(p + eixo * raio * 1.2, raio, raio * 0.6, 6, Color(0.86, 0.84, 0.8), torto)


## Placa de rua: chapa grossa de pontas chanfradas, dobrada nas duas pontas, com borda clara.
func _placa(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> float:
	var e := espessura * 0.75
	espessura = e
	bloco(m, _contorno_de_placa(t), -e * 0.5, e * 0.5, 1.6, Constantes.COR_PAPEL.darkened(0.16), METAL, rng, 0.0, 5.0)
	bloco(m, _contorno_de_placa(t - Vector2(11, 11)), e * 0.5 - 1.0, e * 0.5 + 1.6, 1.4, LATA, LATA.darkened(0.3), rng, 1.4, 5.0)
	for lado: float in [-1.0, 1.0]:
		_prego(m, Vector3(lado * (t.x * 0.5 - 15.0), 0, e * 0.5 + 4.5), clampf(t.y * 0.07, 2.4, 4.2), rng)
		# Amassado: duas faces grandes, sem ferrugem pintada.
		_talho(m, Vector3(lado * t.x * rng.randf_range(0.31, 0.37), rng.randf_range(-0.24, 0.24) * t.y, e * 0.5 + 4.4), minf(16.0, t.x * 0.05), t.y * 0.1, LATA, rng)
	return e * 0.5 + 8.2  # acima da dobra: as faces compridas ligam uma ponta à outra


static func _contorno_de_placa(t: Vector2) -> PackedVector2Array:
	var h := t * 0.5
	var c := minf(h.y * 0.6, h.x * 0.3)
	var d := h.x * 0.74
	return PackedVector2Array([Vector2(c - h.x, h.y), Vector2(-minf(d, h.x - c - 1.0), h.y), Vector2(minf(d, h.x - c - 1.0), h.y), Vector2(h.x - c, h.y), Vector2(h.x, h.y - c),
		Vector2(h.x, c - h.y), Vector2(h.x - c, -h.y), Vector2(minf(d, h.x - c - 1.0), -h.y), Vector2(-minf(d, h.x - c - 1.0), -h.y), Vector2(c - h.x, -h.y), Vector2(-h.x, c - h.y), Vector2(-h.x, h.y - c)])


## Moldura de quatro ripas grossas pregadas nos cantos, com o meio vazado.
func _moldura(m: MalhaLowPoly, t: Vector2, rng: RandomNumberGenerator) -> void:
	var g := 14.0
	espessura = 10.0
	for lado: float in [-1.0, 1.0]:
		m.base = Transform3D(Basis(Vector3.BACK, PI * 0.5 + deg_to_rad(rng.randf_range(-0.8, 0.8))), Vector3(lado * (t.x * 0.5 - g * 0.5), 0, -4.0))
		bloco(m, _contorno_de_tabua(Vector2(t.y - 4.0, g), 3.0, rng), -5.0, 5.0, 2.4, MADEIRA.darkened(0.1), MADEIRA.darkened(0.2), rng, 0.8)
	for lado: float in [1.0, -1.0]:
		m.base = Transform3D(Basis(Vector3.BACK, deg_to_rad(rng.randf_range(-1.2, 1.2))), Vector3(0, lado * (t.y * 0.5 - g * 0.5), 4.0))
		bloco(m, _contorno_de_tabua(Vector2(t.x + 5.0, g), 5.0, rng), -5.0, 5.0, 2.6, MADEIRA.lightened(0.05), MADEIRA.darkened(0.1), rng, 0.8)
	m.base = Transform3D.IDENTITY
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		_prego(m, Vector3(canto.x * (t.x * 0.5 - g * 0.6), canto.y * (t.y * 0.5 - g * 0.5), 9.2), 2.6, rng)


## Tecla de teclado velho: base de cantos cortados que afunila até o tampo.
func _tecla(m: MalhaLowPoly, t: Vector2, apertada: bool) -> void:
	var h := t.y
	espessura = h * 0.36
	var e := espessura * (0.45 if apertada else 1.0)
	var c := h * 0.09
	var aba := h * 0.11
	var baixo := -h * 0.05 if apertada else 0.0
	var aneis := [[t * 0.5, -espessura * 0.5, Sucata3D.TECLA_COR.darkened(0.22)], [t * 0.5, -espessura * 0.5 + e * 0.35, Sucata3D.TECLA_COR.darkened(0.12)],
		[t * 0.5 - Vector2(aba, aba), -espessura * 0.5 + e, Sucata3D.TECLA_COR.lightened(0.12)]]
	var pontos: Array[PackedVector3Array] = []
	for a: Array in aneis:
		var r: Vector2 = a[0]
		var linha := PackedVector3Array()
		for q: Vector2 in [Vector2(-r.x + c, r.y), Vector2(r.x - c, r.y), Vector2(r.x, r.y - c), Vector2(r.x, c - r.y), Vector2(r.x - c, -r.y), Vector2(c - r.x, -r.y), Vector2(-r.x, c - r.y), Vector2(-r.x, r.y - c)]:
			linha.append(Vector3(q.x, q.y * 0.94 + baixo, a[1]))
		pontos.append(linha)
	for k in 2:
		for i in 8:
			var j := (i + 1) % 8
			var meio := (pontos[k][i] + pontos[k][j]) * 0.5
			m.quad(pontos[k][i], pontos[k][j], pontos[k + 1][j], pontos[k + 1][i], aneis[k + 1][2], Vector3(meio.x / t.x, (meio.y - baixo) / t.y, 0.12))
	for i in range(1, 7):
		_tri(m, pontos[2][0], pontos[2][i], pontos[2][i + 1], Sucata3D.TECLA_COR.lightened(0.08))
