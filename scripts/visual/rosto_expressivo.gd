class_name RostoExpressivo
extends Node3D
## Rosto cartunesco preso à cabeça de um ModeloHumanoide: olhos e boca em pixel art (grades de
## caracteres neste arquivo, uma por expressão) e sobrancelhas grossas em malha, por cima do
## relevo da cabeça (nariz, maçãs, arcada e queixo do CorpoGeometrico). Troca de expressão,
## pisca sozinho, olha para os lados e mostra o ESTRAGO conforme a vida (arranhão, curativo, olho
## roxo, gosma, dente faltando). Usado no retrato do HUD, na loja, na seleção, nas cutscenes e
## na cena de morte.

enum Expressao { NORMAL, FELIZ, DOR, RAIVA, MEDO, CONCENTRADO, MORTO, PROVOCANDO, CANSADO, GRITO }

const CORES := {
	"#": Color(0.08, 0.05, 0.06), "w": Color(0.96, 0.95, 0.9), "g": Color(0.78, 0.77, 0.74), "p": Color(0.08, 0.05, 0.06),
	"r": Color(0.33, 0.04, 0.07), "l": Color(0.92, 0.42, 0.46), "d": Color(0.97, 0.95, 0.86), "v": Color(0.8, 0.16, 0.14),
}
## i = íris, s = pálpebra (pele mais escura), b = olheira. O olho é o da esquerda de quem vê; o outro é espelhado.
const OLHOS := {
	Expressao.NORMAL: [
		"................",
		"..############..",
		".##ssssssssss##.",
		".#ssssssssssss#.",
		".##############.",
		".#wwwwiiiiwwww#.",
		".#wwwiiwpiiwww#.",
		".#wwwiippiiwww#.",
		".#wwwiippiiwww#.",
		".#wwwwiiiiwwww#.",
		"..#wwwwwwwwww#..",
		"...##########...",
		"................"],
	Expressao.FELIZ: [
		"................",
		"................",
		".....######.....",
		"...##########...",
		"..####....####..",
		".###........###.",
		".##..........##.",
		"................",
		"...bbbbbbbbbb...",
		"................",
		"................",
		"................",
		"................"],
	Expressao.DOR: [
		"................",
		"................",
		".###............",
		".#####..........",
		"...######.......",
		"......######....",
		".........#####..",
		"......######....",
		"...######.......",
		".#####..........",
		".###............",
		"................",
		"................"],
	Expressao.RAIVA: [
		"................",
		"................",
		".####...........",
		".########.......",
		".#ssss#######...",
		".#########ssss#.",
		".#wwwwwi#######.",
		".#wwwwiipiwwww#.",
		".#wvwwiiiiwwww#.",
		"..#wwvwwwwwvw#..",
		"...##########...",
		"................",
		"................"],
	Expressao.MEDO: [
		"...##########...",
		"..#wwwwwwwwww#..",
		".#wwwwwwwwwwww#.",
		".#wwwwwwwwwwww#.",
		".#wwwwwwwwwwww#.",
		".#wwwwwppwwwww#.",
		".#wwwwwppwwwww#.",
		".#wwwwwwwwwwww#.",
		".#wwwwwwwwwwww#.",
		".#wwwwwwwwwwww#.",
		"..#wwwwwwwwww#..",
		"...##########...",
		"................"],
	Expressao.CONCENTRADO: [
		"................",
		"................",
		"................",
		".##############.",
		".#ssssssssssss#.",
		".##############.",
		".#wwwwiippiiww#.",
		".#wwwwiippiiww#.",
		".##############.",
		"..bbbbbbbbbbbb..",
		"................",
		"................",
		"................"],
	Expressao.MORTO: [
		"................",
		".###........###.",
		".####......####.",
		"..####....####..",
		"....####.###....",
		"......####......",
		"......####......",
		"....###.####....",
		"..####....####..",
		".####......####.",
		".###........###.",
		"................",
		"................"],
	Expressao.CANSADO: [
		"................",
		"................",
		"..############..",
		".#ssssssssssss#.",
		".#ssssssssssss#.",
		".#ssssssssssss#.",
		".##############.",
		".#wwwwiiiiwwww#.",
		".#wwwwippiwwww#.",
		"..############..",
		"..bbbbbbbbbbbb..",
		"...bbbbbbbbbb...",
		"................"],
	Expressao.GRITO: [
		"................",
		"..############..",
		".#wwwwwwwwwwww#.",
		".#wwwwiiiiwwww#.",
		".#wwwiippiiwww#.",
		".#wwwiippiiwww#.",
		".#wwwwiiiiwwww#.",
		"..#wwwwwwwwww#..",
		"...##########...",
		"................",
		"................",
		"................",
		"................"],
}
## Piscada e o olho fechado da provocação (o outro fica aberto).
const FECHADO := [
	"................", "................", "................", "................", "................",
	".##############.", "..############..", "................", "...bbbbbbbbbb...", "................",
	"................", "................", "................"]
const BOCAS := {
	Expressao.NORMAL: [
		"......................",
		"......................",
		"......................",
		"..................#...",
		".................##...",
		"....##############....",
		"....############......",
		"......................",
		"........bbbbbb........",
		"......................",
		"......................",
		"......................"],
	Expressao.FELIZ: [
		"##..................##",
		"######################",
		".#dddddddddddddddddd#.",
		".#dddddddddddddddddd#.",
		".####################.",
		"..#rrrrrrrrrrrrrrrr#..",
		"..#rrrrrllllllrrrrr#..",
		"...#rrrllllllllrrr#...",
		"....##llllllllll##....",
		"......##########......",
		"......................",
		"......................"],
	Expressao.DOR: [
		"......................",
		"...################...",
		"..#ddd#ddd#ddd#ddd##..",
		".##ddd#ddd#ddd#ddd###.",
		".#ddd#ddd#ddd#ddd#dd#.",
		".####################.",
		".#ddd#ddd#ddd#ddd#dd#.",
		".##ddd#ddd#ddd#ddd###.",
		"..#ddd#ddd#ddd#ddd##..",
		"..##################..",
		".##................##.",
		"......................"],
	Expressao.RAIVA: [
		"......................",
		"....##############....",
		"..##dddddddddddddd##..",
		".#dd#dddddddddddd#dd#.",
		".#rrrrrrrrrrrrrrrrrr#.",
		".#rrrrrrrrrrrrrrrrrr#.",
		".#rrrrrllllllllrrrrr#.",
		".#d#rrllllllllllrr#d#.",
		".#dddddddddddddddddd#.",
		".####################.",
		"##..................##",
		"......................"],
	Expressao.MEDO: [
		"......................",
		"......................",
		"...###....###....##...",
		"..#####..#####..####..",
		".##rrr####rrr####rr##.",
		".#rrrrrrrrrrrrrrrrrr#.",
		".##rr####rrr####rrr##.",
		"..####..#####..#####..",
		"...##....###....###...",
		"......................",
		"......................",
		"......................"],
	Expressao.CONCENTRADO: [
		"......................",
		"......................",
		"......................",
		"......................",
		"...##############.....",
		"...################...",
		"............#lllll##..",
		"............#llllll#..",
		"............#llvlll#..",
		".............#llll#...",
		"..............####....",
		"......................"],
	Expressao.MORTO: [
		"......................",
		"......................",
		"....##############....",
		"..##rrrrrrrrrrrrrr##..",
		"..#rrrrrrrrrrrrrrrr#..",
		"..##rrr########rrr##..",
		"....###llllllll###....",
		"......#lllvvlll#......",
		"......#lllvvlll#......",
		"......#llllllll#......",
		".......########.......",
		"......................"],
	Expressao.PROVOCANDO: [
		"......................",
		"..................###.",
		"...............######.",
		"..........######ddd#..",
		".....######dddd#dd#...",
		"...###dddd#dddd###....",
		"...#######dd####......",
		"......#lllll#.........",
		"......#llvll#.........",
		"......#llvll#.........",
		".......#lll#..........",
		"........###..........."],
	Expressao.CANSADO: [
		"......................",
		"......##########......",
		"....##rrrrrrrrrr##....",
		"....#rrrrrrrrrrrr#....",
		"....#rrrrrrrrrrrr#....",
		"....#rrllllllllrr#....",
		"....##llllllllll##....",
		"......#lllvvlll#......",
		"......#lllvvlll#......",
		"......#llllllll#......",
		".......########.......",
		"......................"],
	Expressao.GRITO: [
		".####################.",
		"#dddddddddddddddddddd#",
		"#d#dddddddddddddddd#d#",
		"#rrrrrrrrrrrrrrrrrrrr#",
		"#rrrrrrrrrrrrrrrrrrrr#",
		"#rrrrrrrrrrrrrrrrrrrr#",
		"#rrrrrrrllllllrrrrrrr#",
		"#rrrrrllllllllllrrrrr#",
		".#rrrllllllllllllrrr#.",
		".##dddddddddddddddd##.",
		"..##################..",
		"......................"],
}
## Sobrancelhas: [giro (graus, + = brava), altura, diferença entre as duas].
const SOBRANCELHAS := {
	Expressao.NORMAL: [7.0, 0.0, 0.0], Expressao.FELIZ: [-12.0, 0.012, 0.0], Expressao.DOR: [-24.0, -0.002, 0.0],
	Expressao.RAIVA: [30.0, -0.014, 0.0], Expressao.MEDO: [-28.0, 0.016, 0.0], Expressao.CONCENTRADO: [14.0, -0.018, 0.0],
	Expressao.MORTO: [-8.0, 0.004, 0.0], Expressao.PROVOCANDO: [6.0, 0.004, 0.02], Expressao.CANSADO: [-18.0, -0.006, 0.0],
	Expressao.GRITO: [22.0, 0.008, 0.0],
}

## Criança tonta: espirais no lugar dos olhos e a boca mole, com a língua de fora.
const OLHO_TONTO := [
	"....########....",
	"..##wwwwwwww##..",
	".#wwww####wwww#.",
	".#www#wwww#www#.",
	"#www#wwwwww#www#",
	"#ww#www##www#ww#",
	"#ww#ww#ww#ww#ww#",
	"#ww#ww#wwww#www#",
	"#ww#www####wwww#",
	".#ww#wwwwwwww#..",
	".#www######ww#..",
	"..##wwwwwwww##..",
	"....########...."]
const BOCA_TONTA := [
	"......................",
	"......................",
	"......................",
	"...###......###.......",
	"..#...##..##...##..##.",
	".#......##.......##...",
	"........##............",
	".......#ll#...........",
	".......#lvl#..........",
	"........#ll#..........",
	".........##...........",
	"......................"]

static var _texturas: Dictionary = {}

var expressao := Expressao.NORMAL
## 0 = limpo, 1 = arranhão e curativo, 2 = olho roxo e gosma, 3 = dente faltando, dois curativos e muita gosma.
var estrago := 0
var _olho_e: MeshInstance3D
var _olho_d: MeshInstance3D
var _boca: MeshInstance3D
var _sobrancelhas: Array[MeshInstance3D] = []
var _estragos: Array[Node3D] = []
var _gotas: Array[MeshInstance3D] = []
var _centro := Vector3.ZERO
var _pele := Color(0.78, 0.56, 0.42)
## Colunas da boca sem dente mesmo sem apanhar (dentes separados, janelinha).
var _falhas: Array = []
var _cabelo := Color(0.12, 0.08, 0.06)
var _iris := Color(0.36, 0.2, 0.08)
## Criança (`aparencia.crianca`): em vez de machucado fica suja e descabelada, e tonta no lugar dos olhos em X.
var _crianca := false
var _piscar := 3.0
var _piscando := 0.0
var _tempo := 0.0
## Suando (vida baixa): gotas escorrem e a boca ofega.
var suando := false
## Falando (cutscenes): a boca abre e fecha no ritmo das letras.
var falando := false:
	set(valor):
		if falando != valor:
			falando = valor
			_boca_aberta = false
			_aplicar(_piscando > 0.0)
var _boca_aberta := false


## Cria e prende o rosto na cabeça do modelo (coordenadas do modelo em repouso).
static func prender(modelo: ModeloHumanoide) -> RostoExpressivo:
	var rosto := RostoExpressivo.new()
	rosto.name = "RostoExpressivo"
	var aparencia := modelo.aparencia
	rosto._pele = aparencia.get("pele", rosto._pele)
	modelo.anexo("Head").add_child(rosto)
	rosto._montar(modelo)
	return rosto


func _montar(modelo: ModeloHumanoide) -> void:
	var f := CorpoGeometrico.feitio_do_rosto(modelo.aparencia)
	_iris = f["iris"]
	_falhas = f["dentes"]
	_crianca = bool(modelo.aparencia.get("crianca", false))
	_centro = modelo.olhos
	var olho: float = f["olho"]
	_olho_e = _placa(Vector2(0.094, 0.086) * olho, _centro + Vector3(-0.052, 0.0, 0.013))
	_olho_d = _placa(Vector2(0.094, 0.086) * olho, _centro + Vector3(0.052, 0.0, 0.013))
	_olho_e.rotation.y = deg_to_rad(-13.0)
	_olho_d.rotation.y = deg_to_rad(13.0)
	_boca = _placa(Vector2(0.128, 0.078) * float(f["boca"]), _centro + Vector3(0, -CorpoGeometrico.QUEDA_DA_BOCA, 0.02))
	var cabelo: Color = modelo.aparencia.get("cor_cabelo", Color(0.12, 0.08, 0.06))
	_cabelo = cabelo
	for lado: float in [-1.0, 1.0]:
		var malha := MalhaLowPoly.new()
		# Mais grossa perto do nariz.
		var g: float = 0.0105 * float(f["sobrancelha"])
		malha.viga(Vector3(-lado * 0.034, 0, 0), Vector3(lado * 0.004, 0.002, 0.001), Vector2(0.018, g * 2.2), cabelo.darkened(0.2))
		malha.viga(Vector3(lado * 0.002, 0.002, 0.001), Vector3(lado * 0.036, -0.002, -0.008), Vector2(0.016, g * 1.5), cabelo.darkened(0.28))
		var s := malha.instancia()
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.set_meta("lado", lado)
		add_child(s)
		_sobrancelhas.append(s)
	# Os traços fixos do boneco (superfície 1) saem: o rosto desenhado tem os seus.
	for m in modelo.malhas:
		var instancia := m as MeshInstance3D
		if instancia and instancia.mesh and instancia.mesh.get_surface_count() > 1:
			instancia.set_surface_override_material(1, _material_invisivel())
	definir(Expressao.NORMAL)


static var _invisivel: ShaderMaterial


static func _material_invisivel() -> ShaderMaterial:
	if _invisivel == null:
		var sh := Shader.new()
		sh.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nvoid fragment() { discard; }\n"
		_invisivel = ShaderMaterial.new()
		_invisivel.shader = sh
	return _invisivel


func _placa(tamanho: Vector2, posicao: Vector3) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = tamanho
	var instancia := MeshInstance3D.new()
	instancia.mesh = quad
	instancia.position = posicao
	instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instancia)
	return instancia


## Centro do rosto no mundo (entre os olhos e a boca) e para onde ele olha (cena de morte).
func centro_do_rosto() -> Vector3:
	return (to_global(_centro) + _boca.global_position) * 0.5


func frente_do_rosto() -> Vector3:
	return _boca.global_transform.basis.z.normalized()


func cima_do_rosto() -> Vector3:
	return _boca.global_transform.basis.y.normalized()


func definir(nova: Expressao) -> void:
	expressao = nova
	_aplicar(_piscando > 0.0)


func _aplicar(fechados: bool) -> void:
	var provoca := expressao == Expressao.PROVOCANDO
	var base := Expressao.NORMAL if provoca else expressao
	_olho_e.material_override = _material(_textura_do_olho(base, fechados, false))
	_olho_d.material_override = _material(_textura_do_olho(base, fechados or provoca, true))
	_boca.material_override = _material(_textura_da_boca(expressao, estrago >= 3))
	var s: Array = SOBRANCELHAS[expressao]
	for peca in _sobrancelhas:
		var lado: float = peca.get_meta("lado")
		peca.position = _centro + Vector3(0.052 * lado, 0.05 + float(s[1]) - lado * float(s[2]), 0.017)
		peca.rotation = Vector3(0, 0, deg_to_rad(float(s[0])) * lado)


func _process(delta: float) -> void:
	_tempo += delta
	if falando and (int(_tempo * 8.0) % 3 != 0) != _boca_aberta:
		_boca_aberta = not _boca_aberta
		_boca.material_override = _material(_textura_da_boca(Expressao.GRITO if _boca_aberta else expressao, estrago >= 3))
	if suando:
		_boca.scale = Vector3(1.0, 1.0 + 0.12 * sin(_tempo * 9.0), 1.0)
		for i in _gotas.size():
			var fase := fmod(_tempo * 0.55 + i * 0.37, 1.0)
			var lado := -1.0 if i % 2 == 0 else 1.0
			_gotas[i].position = _centro + Vector3(lado * (0.088 + 0.012 * i), 0.055 - fase * 0.16, 0.0)
			_gotas[i].scale = Vector3.ONE * (1.0 - fase * 0.4)
	# Piscadas automáticas (não pisca com o olho já fechado ou arregalado).
	if expressao in [Expressao.MORTO, Expressao.FELIZ, Expressao.DOR, Expressao.GRITO]:
		return
	if _piscando > 0.0:
		_piscando -= delta
		if _piscando <= 0.0:
			_aplicar(false)
		return
	_piscar -= delta
	if _piscar <= 0.0:
		_piscar = randf_range(2.2, 4.8)
		_piscando = 0.12
		_aplicar(true)


func definir_suor(ativo: bool) -> void:
	if suando == ativo:
		return
	suando = ativo
	if ativo and _gotas.is_empty():
		for i in 3:
			var malha := MalhaLowPoly.new()
			malha.esfera(Vector3.ZERO, Vector3(0.008, 0.0135, 0.0065), Color(0.62, 0.85, 1.0), 5, 3)
			var gota := malha.instancia()
			add_child(gota)
			_gotas.append(gota)
	for gota in _gotas:
		gota.visible = ativo
	if not ativo:
		_boca.scale = Vector3.ONE


# --- Estrago ---------------------------------------------------------------------------------------
## Estágio do estrago para uma fração de vida (0 a 3).
static func estagio_do_estrago(fracao: float) -> int:
	if fracao > 0.75:
		return 0
	if fracao > 0.5:
		return 1
	return 2 if fracao > 0.25 else 3


## Põe e tira as marcas (curar desfaz na mesma ordem).
func definir_estrago(novo: int) -> void:
	if novo == estrago:
		return
	estrago = novo
	for peca in _estragos:
		peca.queue_free()
	_estragos.clear()
	if _crianca:
		_sujar()
		_aplicar(false)
		return
	if estrago >= 1:
		_arranhao(Vector3(-0.07, -0.056, 0.016), 14.0)
		_curativo(Vector3(0.082, -0.054, 0.009), 24.0, 28.0)
	if estrago >= 2:
		_olho_roxo(Vector3(0.05, -0.006, 0.0085))
		_gosma(Vector3(-0.072, 0.075, 0.014), 0.021, 0.05)
	if estrago >= 3:
		_curativo(Vector3(0.03, 0.079, 0.016), -16.0, 4.0)
		_gosma(Vector3(0.09, 0.05, -0.012), 0.024, 0.075)
		_gosma(Vector3(-0.05, -0.135, 0.016), 0.022, 0.03)
		_gosma(Vector3(-0.1, 0.0, -0.022), 0.02, 0.06)
	_aplicar(false)


## Manchas de terra nas bochechas e na testa, mecha solta e gosma: nada de arranhão nem olho roxo.
func _sujar() -> void:
	if estrago >= 1:
		_mancha(Vector3(-0.078, -0.05, 0.004), 0.024, -26.0)
	if estrago >= 2:
		_mancha(Vector3(0.084, -0.062, 0.0), 0.03, 28.0)
		_mecha(Vector3(-0.03, 0.085, 0.03), 32.0)
		_gosma(Vector3(-0.072, 0.075, 0.014), 0.021, 0.04)
	if estrago >= 3:
		_mancha(Vector3(0.02, 0.07, 0.012), 0.026, 4.0)
		_mecha(Vector3(0.05, 0.088, 0.026), -38.0)
		_gosma(Vector3(0.09, 0.05, -0.012), 0.024, 0.06)


func _mancha(lugar: Vector3, raio: float, vira: float) -> void:
	var m := MalhaLowPoly.new()
	var terra := _pele.lerp(Color(0.26, 0.19, 0.13), 0.62)
	for i in 8:
		var a0 := TAU * i / 8.0
		var a1 := TAU * (i + 1) / 8.0
		var r0 := raio * (1.0 if i % 2 else 0.72)
		var r1 := raio * (0.72 if i % 2 else 1.0)
		m.triangulo(Vector3(0, 0, 0.004), Vector3(cos(a0) * r0, sin(a0) * r0 * 0.7, 0), Vector3(cos(a1) * r1, sin(a1) * r1 * 0.7, 0), terra)
	_por(m, lugar, Vector3(0, vira, 12))


func _mecha(lugar: Vector3, giro: float) -> void:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(0.02, 0.085, 0.016), _cabelo)
	_por(m, lugar, Vector3(0, 0, giro))


func _por(malha: MalhaLowPoly, lugar: Vector3, giro: Vector3) -> void:
	var peca := malha.instancia()
	peca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	peca.position = _centro + lugar
	peca.rotation_degrees = giro
	add_child(peca)
	_estragos.append(peca)


func _arranhao(lugar: Vector3, giro: float) -> void:
	var m := MalhaLowPoly.new()
	var cor := _pele.lerp(Color(0.55, 0.12, 0.12), 0.7)
	for i in 3:
		m.caixa(Vector3(0, -0.011 + i * 0.011, 0), Vector3(0.036 - absi(i - 1) * 0.01, 0.0042, 0.004), cor, Vector3(0, 0, 8.0 * (i - 1)))
	_por(m, lugar, Vector3(0, 24.0 * signf(lugar.x), giro))


func _curativo(lugar: Vector3, giro: float, vira: float) -> void:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(0.056, 0.02, 0.006), Color(0.93, 0.76, 0.56))
	m.caixa(Vector3(0, 0, 0.002), Vector3(0.02, 0.0165, 0.006), Color(0.98, 0.9, 0.76))
	for x: float in [-0.021, -0.016, 0.016, 0.021]:
		m.caixa(Vector3(x, 0.004, 0.0032), Vector3(0.0025, 0.0025, 0.002), Color(0.66, 0.46, 0.3))
		m.caixa(Vector3(x, -0.004, 0.0032), Vector3(0.0025, 0.0025, 0.002), Color(0.66, 0.46, 0.3))
	_por(m, lugar, Vector3(0, vira, giro))


func _olho_roxo(lugar: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var roxo := _pele.lerp(Color(0.36, 0.1, 0.42), 0.78)
	for i in 9:
		var a0 := TAU * i / 9.0
		var a1 := TAU * (i + 1) / 9.0
		m.triangulo(Vector3.ZERO, Vector3(cos(a0) * 0.053, sin(a0) * 0.05, -0.002), Vector3(cos(a1) * 0.053, sin(a1) * 0.05, -0.002),
			roxo.darkened(0.06 * (i % 3)))
	_por(m, lugar, Vector3(0, 13, 0))


func _gosma(lugar: Vector3, raio: float, escorre: float) -> void:
	var m := MalhaLowPoly.new()
	var verde := Color(0.5, 0.92, 0.2)
	m.esfera(Vector3.ZERO, Vector3(1.25, 0.8, 0.45) * raio, verde, 7, 4)
	m.esfera(Vector3(raio * 0.9, raio * 0.6, 0), Vector3(1, 1, 0.6) * raio * 0.35, verde.lightened(0.1), 5, 3)
	m.caixa(Vector3(-raio * 0.3, -escorre * 0.5, 0.001), Vector3(raio * 0.42, escorre, raio * 0.4), verde.darkened(0.08))
	m.esfera(Vector3(-raio * 0.3, -escorre, 0.001), Vector3(1, 1.3, 0.8) * raio * 0.32, verde, 5, 3)
	m.caixa(Vector3(raio * 0.3, raio * 0.28, raio * 0.42), Vector3(raio * 0.5, raio * 0.2, 0.002), verde.lightened(0.55))
	_por(m, lugar, Vector3(0, 40.0 * signf(lugar.x) if absf(lugar.x) > 0.085 else 0.0, 0))


# --- Texturas ------------------------------------------------------------------------------
func _material(textura: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = textura
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.roughness = 0.9
	return m


func _textura_do_olho(e: Expressao, fechado: bool, espelhado: bool) -> Texture2D:
	var grade: Array = OLHOS[e]
	if fechado:
		grade = FECHADO
	if _crianca and e == Expressao.MORTO:
		return _da_grade("olho|tonto|%s" % espelhado, OLHO_TONTO, espelhado, [])
	return _da_grade("olho|%d|%s|%s" % [e, fechado, espelhado], grade, espelhado, [])


func _textura_da_boca(e: Expressao, sem_dente: bool) -> Texture2D:
	var falta := _falhas + ([6, 7, 8] if sem_dente and not _crianca else [])
	if _crianca and e == Expressao.MORTO:
		return _da_grade("boca|tonta", BOCA_TONTA, false, [])
	return _da_grade("boca|%d|%s" % [e, falta], BOCAS[e], false, falta)


## Pinta uma grade de caracteres. `falta` = colunas em que os dentes viram buraco.
func _da_grade(chave: String, grade: Array, espelhado: bool, falta: Array) -> Texture2D:
	chave += "|%s|%s" % [_pele.to_html(), _iris.to_html()]
	if _texturas.has(chave):
		return _texturas[chave]
	var largura := (grade[0] as String).length()
	var img := Image.create(largura, grade.size(), false, Image.FORMAT_RGBA8)
	for y in grade.size():
		for x in largura:
			var c := (grade[y] as String)[x]
			if c == "." or (c == "d" and x in falta and y < 5):
				if c == "d":
					img.set_pixel(x, y, CORES["r"])
				continue
			var cor: Color
			match c:
				"i": cor = _iris
				"s": cor = _pele.darkened(0.22)
				"b": cor = _pele.darkened(0.3)
				_: cor = CORES[c]
			img.set_pixel(largura - 1 - x if espelhado else x, y, cor)
	_texturas[chave] = ImageTexture.create_from_image(img)
	return _texturas[chave]
