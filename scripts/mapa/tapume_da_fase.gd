class_name TapumeDaFase
extends Node3D
## A ficha da parada: um tapume fincado ao lado da entrada, que sobe do chão quando o skatista chega perto
## e se vira para a câmera. Nome em spray (pequeno: o letreiro da porta já diz), recorte pregado do lugar,
## três tampinhas de Glub com as metas de pontos, o rosto do chefe (silhueta até a vitória), o recorde riscado
## na madeira com o objeto da dificuldade em que foi feito e, se falta achar a saída
## secreta, um rabisco verde que não explica nada.

const LARGURA := 4.7
const ALTURA := 3.3
const ENTERRADO := -4.2
## O que o rabisco verde diz (não explica: dá a pista).
const RABISCOS := {
	"pista_velha": "o sol sabe o caminho", "pizzaria": "três tampas, uma porta",
	"metro": "vinte no escuro", "glub_park": "desce a goela sem soltar",
}
const REGRAS := {"grind": "SÓ GRIND", "manobras": "SÓ MANOBRA", "revanche": "REVANCHE"}
const COR_DO_NOME := {
	"pista_velha": Color(0.72, 0.24, 0.02), "pizzaria": Color(0.7, 0.05, 0.04), "metro": Color(0.03, 0.2, 0.62),
	"glub_park": Color(0.72, 0.06, 0.3), "usina": Color(0.08, 0.07, 0.07), "marco_zero": Color(0.6, 0.08, 0.02),
}

var id := ""
var _corpo: Node3D
var _exposto := 0.0
var _alvo := 0.0
var _m := MalhaLowPoly.new()
var _rng := RandomNumberGenerator.new()


static func criar(novo_id: String) -> TapumeDaFase:
	var t := TapumeDaFase.new()
	t.id = novo_id
	t.name = "Tapume_" + novo_id
	return t


func _ready() -> void:
	refazer()


## Monta tudo de novo com o que o jogador já fez.
func refazer() -> void:
	if _corpo:
		_corpo.free()
	_corpo = Node3D.new()
	add_child(_corpo)
	_corpo.position.y = lerpf(ENTERRADO, 0.0, _exposto)
	_m = MalhaLowPoly.new()
	_rng.seed = hash(id)
	_montar_madeira()
	var bonus := MapaDaCorrida.eh_bonus(id)
	var nome := MapaDaCorrida.nome(id).to_upper()
	if bonus:
		nome = nome.replace("REVANCHE: ", "")
		_pixar(nome, Rect2(-2.15, 2.34, 4.3, 0.8), Color(0.12, 0.42, 0.06), 2.0)
		_texto(REGRAS[String(MapaDaCorrida.no(id)["regra"])], Rect2(-0.1, 1.4, 2.2, 0.6), TemaDaInterface.fonte_pixo(), Constantes.COR_PRETO, 3.0, "Regra")
		_texto("FEITO!" if MapaDaCorrida.concluido(id) else "1 MELHORIA", Rect2(-0.1, 0.85, 2.2, 0.42), TemaDaInterface.fonte_marcador(), Color(0.7, 0.12, 0.1), -2.0, "Premio")
	else:
		var indice := MapaDaCorrida.indice_da_fase(id)
		_texto(str(indice + 1), Rect2(-2.2, 2.5, 0.5, 0.7), TemaDaInterface.fonte_pixo(), Constantes.COR_PRETO, 5.0, "Numero")
		_pixar(nome, Rect2(-1.5 if id == "usina" else -1.6, 2.52, 3.75, 0.68), COR_DO_NOME[id], 1.6)
		var fase := BancoDeDados.fase(indice)
		_tampinhas(Salvamento.estrelas_da_fase(fase.id), fase.metas_de_pontos)
		_chefe(String(fase.chefe), Salvamento.fase_vencida(String(fase.id)))
		_recorde(Salvamento.recorde_da_fase(String(fase.id)), Salvamento.dificuldade_do_recorde(String(fase.id)))
		if String(fase.id) in Salvamento.dados["fases_amanhecidas"]:
			_carimbo()
		if RABISCOS.has(id) and not MapaDaCorrida.secreta_achada(id):
			_texto(RABISCOS[id], Rect2(-2.1, 0.18, 4.2, 0.36), TemaDaInterface.fonte_marcador(), Color(0.16, 0.56, 0.1), -2.6, "Rabisco")
	_recorte(Vector3(-1.45, 1.42, 0.16) if bonus else Vector3(-1.66, 1.5, 0.16), 1.0 if bonus else 0.74)
	var madeira := _m.instancia()
	Pixo.aceitar(madeira)
	_corpo.add_child(madeira)
	visible = _exposto > 0.01


## Os cantos da madeira no mundo, virada para a porta (é o que a câmera precisa mostrar).
func cantos() -> PackedVector3Array:
	var p := PackedVector3Array()
	for x: float in [-LARGURA * 0.5 - 0.1, LARGURA * 0.5 + 0.1]:
		for y: float in [0.1, ALTURA + 0.32]:
			p.append(position + Vector3(x, y, 0.25))
	return p


func nome_escrito() -> String:
	return String(_corpo.get_node("Nome").get_meta("texto"))


func mostrar(perto: bool) -> void:
	if perto and _alvo == 0.0:
		Audio.tocar("madeira_foco", -4.0)
	_alvo = 1.0 if perto else 0.0


func mostrado() -> bool:
	return _alvo > 0.0


func _process(delta: float) -> void:
	if is_equal_approx(_exposto, _alvo):
		if not visible:
			return
	else:
		_exposto = move_toward(_exposto, _alvo, delta * 3.4)
		var t := _exposto
		_corpo.position.y = lerpf(ENTERRADO, 0.0, 1.0 - pow(1.0 - t, 3.0) * (1.0 - 1.4 * t))
		visible = _exposto > 0.01
	var camera := get_viewport().get_camera_3d()
	if camera:
		var d := camera.global_position - global_position
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-9.0 * delta))


# --- Peças -----------------------------------------------------------------------------------------------
func _montar_madeira() -> void:
	for x: float in [-1.9, 1.9]:
		_m.caixa(Vector3(x, 1.2, -0.12), Vector3(0.2, 4.4, 0.16), Color(0.42, 0.3, 0.2), Vector3(0, 0, _rng.randf_range(-2, 2)))
	var n := 7
	for i in n:  # tábuas em pé, cada uma de um tamanho
		var l := LARGURA / n
		var h := ALTURA + _rng.randf_range(-0.16, 0.2)
		# A madeira dos botões, mais clara: aqui se escreve por cima.
		var cor := Madeira3D.PONTA_CRUA.darkened(_rng.randf() * 0.16)
		var giro := Basis(Vector3.BACK, PI * 0.5 + deg_to_rad(_rng.randf_range(-0.9, 0.9)))
		Madeira3D.prancha(_m, Transform3D(giro, Vector3(-LARGURA * 0.5 + (i + 0.5) * l, 0.1 + h * 0.5, -0.05)), Vector3(h, l - 0.02, 0.22), cor, _rng, true)


## O nome em spray, direto na madeira (a tinta pega o relevo das tábuas).
func _pixar(texto: String, lugar: Rect2, cor: Color, giro: float) -> void:
	var id_do_pixo := Pixo.apelido(texto)
	var d := Pixo.criar("nome", id_do_pixo, Pixo.letra_que_cabe("nome", id_do_pixo, 1.0, lugar.size), cor)
	d.name = "Nome"
	d.set_meta("texto", texto)
	d.distance_fade_enabled = false
	_corpo.add_child(d)
	d.transform = Transform3D(Pixo.base_da_parede(0.0, giro), Vector3(lugar.get_center().x, lugar.get_center().y, 0.06))
	d.size.y = 0.5
	d.normal_fade = 0.0


## Texto que se ajusta para caber no retângulo (metros; origem = canto de baixo à esquerda).
func _texto(texto: String, lugar: Rect2, fonte: Font, cor: Color, giro: float, nome: String, contorno := 0) -> Label3D:
	var r := Label3D.new()
	r.name = nome
	r.text = texto
	r.font = fonte
	r.font_size = 96
	var medida := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 96)
	r.pixel_size = minf(lugar.size.x / medida.x, lugar.size.y / (fonte.get_ascent(96) * 0.95))
	r.modulate = cor
	r.outline_size = contorno
	r.outline_modulate = Constantes.COR_PRETO
	r.double_sided = false
	r.position = Vector3(lugar.get_center().x, lugar.get_center().y, 0.09)
	r.rotation.z = deg_to_rad(giro)
	r.set_meta("largura", medida.x * r.pixel_size)
	r.set_meta("lugar", lugar)
	_corpo.add_child(r)
	return r


## Metas de pontos: tampinhas amassadas e sem brilho até conquistar.
func _tampinhas(conquistadas: int, metas: PackedInt32Array) -> void:
	for i in 3:
		var feita := i < conquistadas
		var x := -0.78 + i * 0.7
		var c := Vector3(x, 1.98 + 0.05 * (i % 2), 0.1)
		_texto(meta_curta(metas[i]), Rect2(x - 0.19, 1.4, 0.48, 0.27), TemaDaInterface.fonte_titulo(), Color(0.13, 0.36, 0.08) if feita else Color(0.22, 0.13, 0.07), 0.0, "Meta%d" % i)
		var cor := Color(0.36, 0.86, 0.26) if feita else Color(0.4, 0.38, 0.36)
		var alvo := MalhaLowPoly.new()
		var achata := Vector3(1, 1, 1) if feita else Vector3(1.0, 0.78 + 0.08 * i, 1)
		alvo.base = Transform3D(Basis.from_euler(Vector3(0, 0, 0.5 * i)) * Basis.from_scale(achata), Vector3.ZERO)
		for k in 14:  # a coroa serrilhada
			var a := TAU * k / 14
			var b := TAU * (k + 1) / 14
			var ra := 0.24 if k % 2 == 0 else 0.205
			var rb := 0.24 if k % 2 == 1 else 0.205
			var pa := Vector3(cos(a) * ra, sin(a) * ra, 0)
			var pb := Vector3(cos(b) * rb, sin(b) * rb, 0)
			var ta := Vector3(cos(a), sin(a), 0) * 0.17 + Vector3(0, 0, 0.07)
			var tb := Vector3(cos(b), sin(b), 0) * 0.17 + Vector3(0, 0, 0.07)
			alvo.quad(pa, pb, tb, ta, cor.darkened(0.25 if k % 2 else 0.05), pa + Vector3(0, 0, 0.1))
			alvo._triangulo_orientado(Vector3(0, 0, 0.07 if feita else 0.03), ta, tb, cor.lightened(0.1) if feita else cor.darkened(0.1 * (k % 3)), Vector3.BACK)
		if feita:
			alvo.caixa(Vector3(0, 0, 0.08), Vector3(0.05, 0.2, 0.02), Color(0.95, 1.0, 0.85), Vector3(0, 0, 25))
			alvo.caixa(Vector3(0.0, 0, 0.08), Vector3(0.2, 0.05, 0.02), Color(0.95, 1.0, 0.85), Vector3(0, 0, 25))
		var no := alvo.instancia()
		no.name = "Tampinha%d" % i
		no.position = c
		no.set_instance_shader_parameter("brilho_extra", 0.55 if feita else 0.0)
		no.set_meta("feita", feita)
		_corpo.add_child(no)


## "15 MIL", "1,2 MI": a meta do jeito que se fala.
static func meta_curta(pontos: int) -> String:
	if pontos >= 1000000:
		return String.num(pontos / 1000000.0, 2).trim_suffix(".0").replace(".", ",") + " MI"
	return String.num(pontos / 1000.0, 1).trim_suffix(".0").replace(".", ",") + " MIL"


func _chefe(id_do_chefe: String, vencido: bool) -> void:
	# Folha pregada torta com o rosto por cima.
	_m.caixa(Vector3(1.62, 1.36, 0.07), Vector3(1.2, 1.5, 0.02), Color(0.9, 0.87, 0.77) if vencido else Color(0.72, 0.68, 0.6), Vector3(0, 0, -4))
	_m.caixa(Vector3(1.66, 2.06, 0.1), Vector3(0.08, 0.08, 0.05), Color(0.8, 0.15, 0.12))
	var rosto := RostoDeChefe.criar(id_do_chefe, vencido)
	rosto.name = "Chefe"
	rosto.scale = Vector3(0.5, 0.56, 0.7)
	rosto.position = Vector3(1.6, 1.34, 0.08)
	rosto.rotation.z = deg_to_rad(-4.0)
	rosto.set_meta("vencido", vencido)
	_corpo.add_child(rosto)


func _recorde(pontos: int, dificuldade: String) -> void:
	if pontos <= 0:
		return
	var texto := FuncoesAuxiliares.formatar_numero(pontos)
	var lugar := Rect2(-0.62, 0.74, 1.5, 0.42)
	# Riscado na madeira: a letra escura e a farpa clara um dedo para baixo.
	var farpa := _texto(texto, lugar, TemaDaInterface.fonte_marcador(), Color(0.95, 0.82, 0.6), 1.5, "Farpa")
	farpa.position += Vector3(0.012, -0.016, -0.012)
	_texto(texto, lugar, TemaDaInterface.fonte_marcador(), Color(0.27, 0.16, 0.09), 1.5, "Recorde")
	var m := MalhaLowPoly.new()
	m.base = Transform3D(Basis(Vector3.BACK, deg_to_rad(-14.0)).scaled(Vector3.ONE * 0.0062), Vector3.ZERO)
	ObjetoDeDificuldade.desenhar(m, dificuldade)
	var objeto := m.instancia()
	objeto.name = "DificuldadeDoRecorde"
	objeto.position = Vector3(-0.86, 0.92, 0.12)
	objeto.set_meta("dificuldade", dificuldade)
	_corpo.add_child(objeto)


## Aguentou o Sufoco inteiro nesta fase: carimbo vermelho, torto, por cima da folha do chefe.
func _carimbo() -> void:
	var tinta := Color(0.72, 0.05, 0.05)
	var no := Node3D.new()
	no.name = "Carimbo"
	no.position = Vector3(1.5, 0.7, 0.2)
	no.rotation.z = deg_to_rad(9.0)
	_corpo.add_child(no)
	var moldura := MalhaLowPoly.new()
	for y: float in [-0.2, 0.2]:
		moldura.caixa(Vector3(0, y, 0), Vector3(1.46, 0.035, 0.01), tinta)
	for x: float in [-0.73, 0.73]:
		moldura.caixa(Vector3(x, 0, 0), Vector3(0.035, 0.43, 0.01), tinta)
	no.add_child(moldura.instancia())
	var letra := _texto("SOBREVIVEU", Rect2(0, 0, 1.34, 0.32), TemaDaInterface.fonte_titulo(), tinta, 0.0, "Sobreviveu", 14)
	letra.outline_modulate = Color(0.93, 0.88, 0.76)
	letra.reparent(no, false)
	letra.position = Vector3(0, 0, 0.02)


## O objeto pregado que diz que lugar é este.
func _recorte(c: Vector3, escala := 1.0) -> void:
	var m := MalhaLowPoly.new()
	var bonus := MapaDaCorrida.eh_bonus(id)
	match id if not bonus else String(MapaDaCorrida.no(id)["regra"]):
		"pista_velha":  # meio shape quebrado
			m.caixa(Vector3(-0.1, 0.12, 0), Vector3(0.42, 1.1, 0.08), Color(0.9, 0.32, 0.2), Vector3(0, 0, 16))
			m.caixa(Vector3(0.12, -0.56, 0.02), Vector3(0.42, 0.42, 0.08), Color(0.9, 0.32, 0.2), Vector3(0, 0, -20))
			for y: float in [0.42, -0.6]:
				m.caixa(Vector3(-0.18 if y > 0 else 0.14, y, 0.1), Vector3(0.5, 0.09, 0.09), Color(0.7, 0.72, 0.75), Vector3(0, 0, 16 if y > 0 else -20))
				for x: float in [-0.24, 0.24]:
					m.cilindro(Vector3((-0.18 if y > 0 else 0.14) + x, y + x * (0.28 if y > 0 else -0.36), 0.1), 0.11, 0.1, 8, Color(0.95, 0.92, 0.8), Vector3(90, 0, 0))
		"pizzaria":  # tampa de caixa com a fatia
			m.caixa(Vector3.ZERO, Vector3(1.25, 1.25, 0.05), Color(0.88, 0.78, 0.6), Vector3(0, 0, 6))
			m._triangulo_orientado(Vector3(0, -0.5, 0.07), Vector3(0.42, 0.35, 0.07), Vector3(-0.42, 0.35, 0.07), Color(0.98, 0.76, 0.28), Vector3.BACK)
			m.caixa(Vector3(0, 0.42, 0.07), Vector3(0.95, 0.17, 0.1), Color(0.75, 0.46, 0.22))
			for p: Vector2 in [Vector2(-0.14, 0.16), Vector2(0.16, 0.06), Vector2(0.0, -0.18)]:
				m.cilindro(Vector3(p.x, p.y, 0.07), 0.085, 0.03, 8, Color(0.78, 0.14, 0.1), Vector3(90, 0, 0))
		"metro":  # placa redonda de estação
			m.cilindro(Vector3(0, 0, 0), 0.62, 0.06, 14, Color(0.2, 0.45, 0.8), Vector3(90, 0, 0))
			m.cilindro(Vector3(0, 0, 0.05), 0.46, 0.04, 14, Color(0.95, 0.95, 0.92), Vector3(90, 0, 0))
			m.caixa(Vector3(0, 0, 0.1), Vector3(1.4, 0.26, 0.06), Color(0.2, 0.45, 0.8))
			m.caixa(Vector3(0.1, 0, 0.14), Vector3(0.7, 0.07, 0.02), Color(0.95, 0.95, 0.92))
		"glub_park":  # boia
			for i in 10:
				var a := TAU * i / 10
				m.caixa(Vector3(cos(a) * 0.46, sin(a) * 0.46, 0.03), Vector3(0.32, 0.26, 0.2), Color(1.0, 0.42, 0.55) if i % 2 == 0 else Color(0.96, 0.95, 0.9), Vector3(0, 0, rad_to_deg(a) + 90))
		"usina":  # símbolo de perigo
			m._triangulo_orientado(Vector3(0, 0.66, 0.02), Vector3(-0.72, -0.56, 0.02), Vector3(0.72, -0.56, 0.02), Color(0.1, 0.1, 0.1), Vector3.BACK)
			m._triangulo_orientado(Vector3(0, 0.5, 0.05), Vector3(-0.58, -0.48, 0.05), Vector3(0.58, -0.48, 0.05), Color(1.0, 0.84, 0.16), Vector3.BACK)
			for i in 3:
				var a := TAU * i / 3 + PI * 0.5
				m.caixa(Vector3(cos(a) * 0.17, -0.18 + sin(a) * 0.17, 0.07), Vector3(0.18, 0.17, 0.03), Color(0.1, 0.1, 0.1), Vector3(0, 0, rad_to_deg(a)))
		"marco_zero":  # pedaço de asfalto com a rachadura em brasa
			m.caixa(Vector3.ZERO, Vector3(1.15, 0.95, 0.14), Color(0.27, 0.26, 0.29), Vector3(0, 0, 9))
			var antes := Vector3(-0.5, 0.3, 0.08)
			for p: Vector3 in [Vector3(-0.2, 0.05, 0.08), Vector3(-0.05, 0.22, 0.08), Vector3(0.15, -0.14, 0.08), Vector3(0.48, -0.3, 0.08)]:
				m.viga(antes, p, Vector2(0.09, 0.05), Color(1.0, 0.45, 0.12))
				antes = p
		"grind":
			m.viga(Vector3(-0.6, -0.35, 0.05), Vector3(0.6, 0.35, 0.05), Vector2(0.12, 0.12), Color(0.7, 0.72, 0.76))
			for x: float in [-0.35, 0.35]:
				m.viga(Vector3(x, x * 0.58, 0.05), Vector3(x, -0.6, 0.05), Vector2(0.09, 0.09), Color(0.5, 0.52, 0.56))
			m.caixa(Vector3(0.05, 0.2, 0.1), Vector3(0.8, 0.09, 0.2), Color(0.4, 0.85, 0.3), Vector3(0, 0, 30))
		"manobras":
			m.caixa(Vector3(0, -0.12, 0), Vector3(0.9, 0.95, 0.12), Color(0.12, 0.12, 0.14))
			m.cilindro(Vector3(0, -0.22, 0.06), 0.32, 0.04, 10, Color(0.42, 0.42, 0.46), Vector3(90, 0, 0))
			m.cilindro(Vector3(0, 0.2, 0.06), 0.12, 0.04, 8, Color(0.42, 0.42, 0.46), Vector3(90, 0, 0))
		"revanche":
			for i in 4:
				m.caixa(Vector3(0, -0.45 + i * 0.27, 0.03), Vector3(0.95 - i * 0.24, 0.26, 0.12), Color(1.0, 0.45, 0.1) if i % 2 == 0 else Color(0.95, 0.95, 0.9))
			for x: float in [-0.2, 0.0, 0.2]:
				m.caixa(Vector3(x, 0.62, 0.05), Vector3(0.12, 0.26, 0.08), Color(1.0, 0.8, 0.2))
	m.caixa(Vector3(0, 0.0, 0.14), Vector3(0.07, 0.07, 0.05), Color(0.55, 0.55, 0.58))
	var no := m.instancia()
	no.name = "Recorte"
	no.scale = Vector3.ONE * escala
	no.position = c
	_corpo.add_child(no)
