class_name CartaDeMelhoria
extends Button
## Uma carta de melhoria: objeto da Sucata3D com o texto em Label por cima, em espaços fixos.
## A raridade é o MATERIAL, não só a cor: papelão (comum), chapa roxa (rara), tampa de bueiro com
## Glub (épica) e duas peças soldadas em chamas (fusão). Cada uma cai, soa e se mexe do seu jeito.

enum Tipo { COMUM, RARA, EPICA, FUSAO }

const TAMANHO := Vector2(270, 390)
const PECAS := [Sucata3D.Peca.CARTA_COMUM, Sucata3D.Peca.CARTA_RARA, Sucata3D.Peca.CARTA_EPICA, Sucata3D.Peca.CARTA_FUSAO]
## Exemplares diferentes de cada peça (duas cartas iguais lado a lado ficam raras).
const VARIACOES := 2
const NOMES := ["COMUM", "RARA", "ÉPICA", "FUSÃO"]
const SONS := ["carta_papelao", "carta_metal", "carta_bueiro", "carta_fusao"]
## Segundos da entrada de cada tipo (a fusão tem a batida dos dois ícones antes).
const ENTRADA := [0.2, 0.2, 0.26, 0.44]
const TINTA := Color("1c130a")
const COR_DO_NUMERO := [Color("3b1206"), Color("ffe14a"), Color("b6ff4d"), Color("ffc23d")]
const COR_DO_NOME_DA_RARIDADE := [Color("1c130a"), Color("dcb8ff"), Color("a6ff3a"), Color("ffb02e")]
const INTERVALO_DO_BRILHO := 3.0
const LIMITE_DA_FRASE := 60

# Espaços fixos do conteúdo (dentro de TAMANHO).
const LUGAR_DA_RARIDADE := Rect2(76, 18, 158, 26)
const LUGAR_DO_ICONE := Rect2(91, 48, 88, 88)
const LUGAR_DO_NOME := Rect2(26, 138, 218, 52)
const LUGAR_DO_NIVEL := Rect2(26, 192, 218, 24)
const LUGAR_DAS_FICHAS := Rect2(26, 218, 218, 72)
const LUGAR_DA_FRASE := Rect2(28, 294, 214, 74)
const ALTURA_DO_MUDA := 21.0

var melhoria: DadosDaMelhoria
var tipo := Tipo.COMUM
var inclinacao := 0.0
## Entrou inteira na tela?
var pousou := false
## Todo texto da carta: [Label, espaço reservado] (o teste do vazamento confere um por um).
var textos: Array[Array] = []

var _foto: TextureRect
var _material: ShaderMaterial
var _conteudo: Control
var _icone: Control
var _tempo := 0.0
var _entrada: Tween
var _movimento: Tween
var _gosma: Control
var _efeitos: Array[CPUParticles2D] = []


static func tipo_da(m: DadosDaMelhoria) -> Tipo:
	return Tipo.FUSAO if m.eh_evolucao() else (clampi(m.raridade, 1, 3) - 1) as Tipo


static func criar(nova: DadosDaMelhoria, indice: int, nivel_atual: int) -> CartaDeMelhoria:
	var c := CartaDeMelhoria.new()
	c.melhoria = nova
	c.tipo = tipo_da(nova)
	c._montar(indice, nivel_atual)
	return c


func _montar(indice: int, nivel_atual: int) -> void:
	size = TAMANHO
	custom_minimum_size = TAMANHO
	pivot_offset = TAMANHO * 0.5
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for estado in ["normal", "hover", "focus", "pressed", "disabled"]:
		add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	_montar_efeitos_de_tras()
	_foto = TextureRect.new()
	_foto.position = -Vector2.ONE * Sucata3D.FOLGA
	_foto.size = TAMANHO + Vector2.ONE * Sucata3D.FOLGA * 2
	_foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_foto.stretch_mode = TextureRect.STRETCH_SCALE
	_foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = load("res://recursos/shaders/carta_de_sucata.gdshader")
	_material.set_shader_parameter("tipo", tipo)
	_foto.material = _material
	add_child(_foto)
	_vestir("normal")
	if tipo == Tipo.EPICA:
		_gosma = Control.new()
		_gosma.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gosma.draw.connect(_desenhar_gosma)
		add_child(_gosma)
	_conteudo = Control.new()
	_conteudo.size = TAMANHO
	_conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_conteudo)
	_escrever(indice, nivel_atual)
	mouse_entered.connect(grab_focus)
	focus_entered.connect(destacar.bind(true))
	focus_exited.connect(destacar.bind(false))
	button_down.connect(_vestir.bind("apertado"))


func _vestir(estado: String) -> void:
	_foto.texture = Sucata3D.textura(PECAS[tipo], TAMANHO, estado, Sucata3D.semente_do_texto(String(melhoria.id)) % VARIACOES + 1)


## Fotografa as peças antes da primeira escolha (senão a primeira carta cairia lisa).
static func preparar() -> void:
	for peca: Sucata3D.Peca in PECAS:
		for i in VARIACOES:
			Sucata3D.textura(peca, TAMANHO, "normal", i + 1)


# --- Conteúdo --------------------------------------------------------------------------------------
func _escrever(indice: int, nivel_atual: int) -> void:
	var recompensa := String(melhoria.id).begins_with("_")
	var tecla := TemaDaInterface.tecla("escolha_%d" % (indice + 1), 32)
	tecla.position = Vector2(24, 15)
	_conteudo.add_child(tecla)
	_texto(TemaDaInterface.fonte_titulo(), "BÔNUS" if recompensa else NOMES[tipo], LUGAR_DA_RARIDADE, 24, 14,
		COR_DO_NOME_DA_RARIDADE[tipo], 1, HORIZONTAL_ALIGNMENT_RIGHT)
	_icone = TemaDaInterface.icone_de_melhoria(melhoria, LUGAR_DO_ICONE.size.x)
	_icone.position = LUGAR_DO_ICONE.position
	_icone.size = LUGAR_DO_ICONE.size
	_icone.pivot_offset = LUGAR_DO_ICONE.size * 0.5
	_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_conteudo.add_child(_icone)
	_texto(TemaDaInterface.fonte_pixo(), melhoria.nome, LUGAR_DO_NOME, 28, 14, TINTA if tipo == Tipo.COMUM else Color.WHITE, 2)
	if not recompensa:
		_escrever_nivel(nivel_atual)
	_escrever_fichas(FichasDeMelhoria.de(melhoria, nivel_atual + 1))
	var marco := melhoria.marco_do_nivel(nivel_atual + 1)
	var lugar := LUGAR_DA_FRASE
	if not marco.is_empty():
		var muda := TemaDaInterface.selo("MUDA", Constantes.COR_AMARELO, 15)
		muda.name = "Muda"
		_conteudo.add_child(muda)
		muda.position = Vector2(LUGAR_DA_FRASE.get_center().x - muda.get_combined_minimum_size().x * 0.5, LUGAR_DA_FRASE.position.y - 5.0)
		lugar = lugar.grow_individual(0, -ALTURA_DO_MUDA, 0, 0)
	var frase := _texto(TemaDaInterface.fonte_marcador(), String(marco.get("texto", melhoria.frase)), lugar, 18, 12,
		TINTA if tipo == Tipo.COMUM else Constantes.COR_PAPEL, 4)
	frase.name = "Frase"


func _texto(fonte: Font, texto: String, lugar: Rect2, maximo: int, minimo: int, cor: Color, linhas := 1,
		alinhamento := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var r := TemaDaInterface.rotulo_com_fonte("", fonte, maximo, cor, 0 if tipo == Tipo.COMUM else 6)
	r.position = lugar.position
	r.horizontal_alignment = alinhamento
	r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_constant_override("line_spacing", -3)
	if linhas > 1:
		r.autowrap_mode = TextServer.AUTOWRAP_WORD
	r.size = lugar.size
	r.text = texto
	_conteudo.add_child(r)
	r.set_meta("coube", TemaDaInterface.caber(r, lugar.size, maximo, minimo, linhas))
	r.size = lugar.size
	textos.append([r, lugar])
	return r


## NOVA ou bolinhas de nível (a que você vai ganhar pisca). A cor da categoria aparece só aqui.
func _escrever_nivel(atual: int) -> void:
	if atual == 0:
		_texto(TemaDaInterface.fonte_titulo(), "NOVA!", LUGAR_DO_NIVEL, 20, 14, COR_DO_NUMERO[tipo])
		return
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 5)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.position = LUGAR_DO_NIVEL.position
	linha.size = LUGAR_DO_NIVEL.size
	_conteudo.add_child(linha)
	for i in maxi(melhoria.nivel_maximo, atual + 1):
		var ponto := Panel.new()
		ponto.custom_minimum_size = Vector2(20, 13)
		ponto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ponto.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var c := TelaDeMelhorias.cor_da_categoria(melhoria) if i < atual else (Color.WHITE if i == atual else Color(0.16, 0.14, 0.13))
		ponto.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(c, Constantes.COR_TINTA, 2, 2, 0.3, 0))
		linha.add_child(ponto)
		if i == atual:
			ponto.name = "Proximo"


func _escrever_fichas(fichas: Array[Array]) -> void:
	var altura := LUGAR_DAS_FICHAS.size.y / FichasDeMelhoria.MAXIMO
	var topo := LUGAR_DAS_FICHAS.position.y + (altura * 0.5 if fichas.size() == 1 else 0.0)
	for i in fichas.size():
		var f := fichas[i]
		var y := topo + altura * i
		var numero := _texto(TemaDaInterface.fonte_titulo(), f[1], Rect2(LUGAR_DAS_FICHAS.position.x + 32, y, 82, altura), 30, 18, COR_DO_NUMERO[tipo], 1, HORIZONTAL_ALIGNMENT_RIGHT)
		numero.name = "Numero%d" % i
		_texto(TemaDaInterface.fonte_marcador(), f[2], Rect2(LUGAR_DAS_FICHAS.position.x + 122, y, 96, altura), 17, 10, TINTA if tipo == Tipo.COMUM else Constantes.COR_PAPEL, 1, HORIZONTAL_ALIGNMENT_LEFT)
		var icone := TemaDaInterface.icone(f[0], 26, TINTA if tipo == Tipo.COMUM else COR_DO_NUMERO[tipo])
		icone.position = Vector2(LUGAR_DAS_FICHAS.position.x + 2, y + (altura - 26) * 0.5)
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_conteudo.add_child(icone)


## Área da tela em que o ícone está agora (o voo até o skatista sai daqui).
func icone_na_tela() -> Rect2:
	return _icone.get_global_rect()


# --- Efeitos ------------------------------------------------------------------------------------------
## Partículas quadradas de poucos pixels, como as do jogo. Rodam com a fase pausada.
func _particulas(cores: Array, quantas: int, vida: float, lado: float, uma_vez: bool) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = maxi(2, quantas / 3 if Configuracoes.reduzir_efeitos else quantas)
	p.lifetime = vida
	p.one_shot = uma_vez
	p.emitting = false
	p.explosiveness = 0.92 if uma_vez else 0.0
	p.scale_amount_min = lado * 0.5
	p.scale_amount_max = lado
	p.gravity = Vector2.ZERO
	var rampa := Gradient.new()
	rampa.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	rampa.set_color(0, cores[0])
	rampa.set_offset(1, 0.34)
	rampa.set_color(1, cores[1])
	rampa.add_point(0.68, cores[2])
	p.color_ramp = rampa
	add_child(p)
	return p


## Fogo atrás da carta da fusão (o texto nunca fica embaixo dele).
func _montar_efeitos_de_tras() -> void:
	if tipo != Tipo.FUSAO:
		return
	for lado: Array in [[Vector2(135, 12), Vector2(128, 4), 46], [Vector2(2, 210), Vector2(5, 170), 26], [Vector2(268, 210), Vector2(5, 170), 26]]:
		var p := _particulas([Color("fff0a0"), Color("ff8a1c"), Color("b32408")], lado[2], 0.55, 15.0, false)
		p.position = lado[0]
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = lado[1]
		p.direction = Vector2.UP
		p.spread = 16.0
		p.initial_velocity_min = 60.0
		p.initial_velocity_max = 130.0
		_efeitos.append(p)


## O que cai junto com ela: poeira, faísca, gosma ou solda.
func _soltar_na_queda() -> void:
	match tipo:
		Tipo.COMUM:
			var p := _particulas([Color("d8bd90"), Color("a98455"), Color("6b5132", 0.6)], 26, 0.4, 9.0, true)
			_na_base(p, 190.0, 60.0)
		Tipo.RARA:
			var p := _particulas([Color.WHITE, Color("ffd257"), Color("d98cff")], 30, 0.42, 5.0, true)
			_na_base(p, 380.0, 70.0)
			p.gravity = Vector2(0, 900)
		Tipo.EPICA:
			var p := _particulas([Color("d6ff9a"), Color("6fdc1e"), Color("2f7a10")], 34, 0.5, 10.0, true)
			_na_base(p, 420.0, 75.0)
			p.gravity = Vector2(0, 1100)
			var bolhas := _particulas([Color("6fdc1e"), Color("a6ff3a"), Color("d6ff9a")], 9, 1.5, 9.0, false)
			bolhas.position = Vector2(135, 384)
			bolhas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			bolhas.emission_rect_extents = Vector2(120, 4)
			bolhas.direction = Vector2.UP
			bolhas.spread = 8.0
			bolhas.initial_velocity_min = 22.0
			bolhas.initial_velocity_max = 48.0
			bolhas.show_behind_parent = true
			bolhas.emitting = true
			_efeitos.append(bolhas)
		Tipo.FUSAO:
			var p := _particulas([Color.WHITE, Color("ffc23d"), Color("e0420a")], 60, 0.55, 9.0, true)
			p.position = TAMANHO * 0.5
			p.spread = 180.0
			p.initial_velocity_min = 200.0
			p.initial_velocity_max = 620.0
			p.emitting = true
			for e in _efeitos:
				e.emitting = true
			# Solda pingando do cordão, pelas duas pontas.
			for x: float in [4.0, 266.0]:
				var pingo := _particulas([Color("fff0a0"), Color("ff8a1c"), Color("b32408")], 4, 0.9, 7.0, false)
				pingo.position = Vector2(x, 176)
				pingo.gravity = Vector2(0, 620)
				pingo.initial_velocity_max = 20.0
				pingo.emitting = true
				_efeitos.append(pingo)


func _na_base(p: CPUParticles2D, forca: float, abertura: float) -> void:
	p.position = Vector2(135, 386)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(125, 2)
	p.direction = Vector2.UP
	p.spread = abertura
	p.initial_velocity_min = forca * 0.3
	p.initial_velocity_max = forca
	p.emitting = true


## Fios de Glub escorrendo da beirada de baixo da tampa (em degraus de 2 px, como o resto).
func _desenhar_gosma() -> void:
	var cresce := clampf(_tempo * 1.6, 0.0, 1.0) if pousou else 0.0
	var pisca := 0.5 + 0.5 * sin(_tempo * 3.0)
	for i in 6:
		var x: float = [38.0, 62.0, 74.0, 118.0, 196.0, 232.0][i]
		var largura: float = [10.0, 6.0, 8.0, 6.0, 8.0, 6.0][i]
		var comprimento: float = ([26.0, 14.0, 34.0, 12.0, 20.0, 10.0][i] + 3.0 * sin(_tempo * 1.4 + i)) * cresce
		comprimento = snappedf(comprimento, 2.0)
		if comprimento < 2.0:
			continue
		_gosma.draw_rect(Rect2(x - 2, 380, largura + 4, comprimento + 2), Color("16330a"))
		_gosma.draw_rect(Rect2(x, 380, largura, comprimento), Color("6fdc1e").lightened(0.18 * pisca))
		_gosma.draw_rect(Rect2(x - 2, 378 + comprimento, largura + 4, 6), Color("6fdc1e").lightened(0.18 * pisca))
		_gosma.draw_rect(Rect2(x, 382, 2, maxf(comprimento - 6.0, 0.0)), Color("d6ff9a"))


func _process(delta: float) -> void:
	if not pousou:
		return
	_tempo += delta
	var proximo := _conteudo.find_child("Proximo", true, false) as Control
	if proximo:
		proximo.modulate.a = 1.0 if fmod(_tempo, 0.7) < 0.42 else 0.35
	match tipo:
		Tipo.RARA:
			_material.set_shader_parameter("brilho", lerpf(-0.2, 1.7, fmod(_tempo, INTERVALO_DO_BRILHO) / 0.55))
		Tipo.EPICA:
			_material.set_shader_parameter("pulso", 0.5 + 0.5 * sin(_tempo * 3.0))
			_gosma.queue_redraw()
		Tipo.FUSAO:
			_material.set_shader_parameter("pulso", 0.55 + 0.3 * sin(_tempo * 7.0) + 0.15 * sin(_tempo * 17.0))


# --- Movimento ------------------------------------------------------------------------------------------
## Some até a hora dela. `atraso` = quando começa a cair.
func esperar_a_vez(atraso: float) -> void:
	visible = false
	_entrada = create_tween()
	_entrada.tween_interval(atraso)
	_entrada.tween_callback(_cair)


func _cair() -> void:
	visible = true
	var queda: float = ENTRADA[tipo]
	position = Vector2(0, -620)
	rotation = inclinacao + deg_to_rad(9.0 if inclinacao <= 0.0 else -9.0)
	var antes := 0.0
	if tipo == Tipo.FUSAO:
		antes = queda - 0.14
		queda = 0.14
	_entrada = create_tween()
	_entrada.tween_interval(antes)
	_entrada.tween_property(self, "position", Vector2.ZERO, queda).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_entrada.parallel().tween_property(self, "rotation", inclinacao, queda)
	_entrada.tween_callback(_pousar)


func _pousar() -> void:
	if pousou:
		return
	pousou = true
	visible = true
	position = Vector2.ZERO
	rotation = inclinacao
	scale = Vector2(1.06, 0.94)
	_soltar_na_queda()
	Audio.tocar(SONS[tipo], [-7.0, -6.0, -3.0, -1.0][tipo])
	_mexer(1.0, inclinacao, 0.0)


## Pula para o fim da entrada (qualquer tecla).
func completar() -> void:
	if pousou:
		return
	if _entrada:
		_entrada.kill()
	_pousar()


func destacar(ativo: bool) -> void:
	if disabled or not is_inside_tree():
		return
	_vestir("foco" if ativo else "normal")
	z_index = 1 if ativo else 0
	if not pousou:
		return
	if ativo:
		Audio.tocar("selecionar", -14.0)
	_mexer(1.06 if ativo else 1.0, 0.0 if ativo else inclinacao, -14.0 if ativo else 0.0)


func _mexer(escala: float, giro: float, y: float) -> void:
	if _movimento:
		_movimento.kill()
	_movimento = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_movimento.tween_property(self, "scale", Vector2.ONE * escala, 0.14)
	_movimento.tween_property(self, "rotation", giro, 0.14)
	_movimento.tween_property(self, "position:y", y, 0.14)


## A escolhida é amassada de cima para baixo; o ícone sai dela (quem voa é a tela).
func esmagar() -> void:
	disabled = true
	z_index = 1
	_icone.visible = false
	for e in _efeitos:
		e.emitting = false
	if _movimento:
		_movimento.kill()
	pivot_offset = Vector2(TAMANHO.x * 0.5, TAMANHO.y)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.2, 0.1), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(self, "scale", Vector2(1.34, 0.03), 0.09)
	t.parallel().tween_property(self, "modulate:a", 0.0, 0.16)


## As outras quebram: a foto vira cacos que caem.
func quebrar() -> void:
	disabled = true
	for e in _efeitos:
		e.emitting = false
	_conteudo.visible = false
	if _gosma:
		_gosma.visible = false
	_foto.visible = false
	var cacos := CacosDeCarta.new()
	cacos.textura = _foto.texture
	add_child(cacos)


## A carta partida em pedaços triangulares que voam e caem.
class CacosDeCarta extends Control:
	const COLUNAS := 3
	const LINHAS := 4
	var textura: Texture2D
	var _t := 0.0
	var _pedacos: Array[Dictionary] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var grade: Array = []
		for j in LINHAS + 1:
			for i in COLUNAS + 1:
				var p := Vector2(float(i) / COLUNAS, float(j) / LINHAS)
				if i > 0 and i < COLUNAS:
					p.x += randf_range(-0.09, 0.09)
				if j > 0 and j < LINHAS:
					p.y += randf_range(-0.07, 0.07)
				grade.append(p)
		for j in LINHAS:
			for i in COLUNAS:
				var a: int = j * (COLUNAS + 1) + i
				for tri: Array in [[a, a + 1, a + COLUNAS + 1], [a + 1, a + COLUNAS + 2, a + COLUNAS + 1]]:
					var uv := PackedVector2Array([grade[tri[0]], grade[tri[1]], grade[tri[2]]])
					var meio := (uv[0] + uv[1] + uv[2]) / 3.0
					var pontos := PackedVector2Array()
					for p in uv:
						pontos.append((p - meio) * TAMANHO)
					_pedacos.append({"uv": uv, "pontos": pontos, "meio": meio * TAMANHO,
						"vel": Vector2((meio.x - 0.5) * 520.0 + randf_range(-90, 90), randf_range(-260, 60)), "giro": randf_range(-7, 7)})

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var cor := PackedColorArray([Color(1, 1, 1, clampf(1.8 - _t * 3.6, 0.0, 1.0))])
		for p in _pedacos:
			var lugar: Vector2 = p["meio"] + (p["vel"] as Vector2) * _t + Vector2(0, 1300.0 * _t * _t)
			draw_set_transform(lugar, float(p["giro"]) * _t)
			draw_polygon(p["pontos"], cor, p["uv"], textura)
