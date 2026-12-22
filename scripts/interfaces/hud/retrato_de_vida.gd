class_name RetratoDeVida
extends Control
## Canto inferior esquerdo do HUD: retrato 3D do personagem escolhido (cabeça e ombros, com a
## animação de parado) cujo rosto muda conforme o que acontece — leva dano (dor), acerta
## manobra ou fecha combo (feliz), dá golpe a pé (raiva), vida baixa ou chefe na área (medo),
## grind/manual (concentrado) e morte (olhos em X). Ao lado: nome em fita de papel, barra de
## vida vermelha inclinada (com rastro do dano), modo (skate/a pé) e o Escudo de Bueiro.
## Tudo vem dos eventos reais (vida_alterada, jogador_ferido, manobra_executada...).

const LADO_RETRATO := 138.0
const RESOLUCAO := 192

var _vista: SubViewport
var _camera: Camera3D
var _modelo: ModeloHumanoide
var _rosto: RostoExpressivo
var _retrato: TextureRect
var _fundo: Control
var _barra: BarraSpray
var _numero: Label
var _maximo: Label
var _modo: PanelContainer
var _escudo: PanelContainer
var _cor_destaque := Constantes.COR_VERMELHO
var _osso_cabeca := -1
var _alvo_camera := Vector3(0, 1.6, 0)
var _fracao_vida := 1.0
var _morto := false
var _concentrado := false
var _chefe_perto := 0.0
var _temporaria := RostoExpressivo.Expressao.NORMAL
var _tempo_temporaria := 0.0
var _tremor := 0.0
var _flash := 0.0
var _vida_anterior := -1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(470, LADO_RETRATO + 8)
	var personagem := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	if personagem:
		_cor_destaque = personagem.cor_destaque
	_fundo = Control.new()
	_fundo.position = Vector2.ZERO
	_fundo.size = Vector2(LADO_RETRATO, LADO_RETRATO)
	_fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fundo.draw.connect(_desenhar_fundo)
	add_child(_fundo)
	_montar_vista(personagem)
	_retrato = TextureRect.new()
	_retrato.texture = _vista.get_texture()
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_SCALE
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retrato.position = Vector2(4, 4)
	_retrato.size = Vector2(LADO_RETRATO - 8, LADO_RETRATO - 8)
	_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retrato.material = _material_recorte()
	add_child(_retrato)
	var moldura := Control.new()
	moldura.size = Vector2(LADO_RETRATO, LADO_RETRATO)
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.draw.connect(func(): _desenhar_moldura(moldura))
	add_child(moldura)

	var coluna := VBoxContainer.new()
	coluna.position = Vector2(LADO_RETRATO + 10, 26)
	coluna.size = Vector2(320, LADO_RETRATO - 26)
	coluna.add_theme_constant_override("separation", 6)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(coluna)
	var nome := TemaDaInterface.fita(personagem.nome if personagem else "BODE", 20, Constantes.COR_PAPEL)
	nome.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	nome.rotation = deg_to_rad(-3.0)
	coluna.add_child(nome)
	var linha_vida := HBoxContainer.new()
	linha_vida.add_theme_constant_override("separation", 8)
	linha_vida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(linha_vida)
	_barra = BarraSpray.criar(Constantes.COR_VERMELHO, Vector2(220, 24), 10, 14.0)
	_barra.escorridos = false
	_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha_vida.add_child(_barra)
	_numero = TemaDaInterface.rotulo_xerox("100", 34, Constantes.COR_PAPEL, 3)
	linha_vida.add_child(_numero)
	_maximo = TemaDaInterface.rotulo("/100", 16, Constantes.COR_TEXTO_SECUNDARIO, true, 4)
	_maximo.size_flags_vertical = Control.SIZE_SHRINK_END
	linha_vida.add_child(_maximo)
	var linha_chips := HBoxContainer.new()
	linha_chips.add_theme_constant_override("separation", 8)
	linha_chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(linha_chips)
	_modo = TemaDaInterface.fita("NO SKATE", 13, Constantes.COR_CONCRETO_CLARO)
	linha_chips.add_child(_modo)
	_escudo = TemaDaInterface.fita("ESCUDO DE BUEIRO", 13, Constantes.COR_VERDE_ACIDO)
	_escudo.visible = false
	linha_chips.add_child(_escudo)

	Eventos.vida_alterada.connect(_ao_alterar_vida)
	Eventos.jogador_ferido.connect(func(_dano): _reagir(RostoExpressivo.Expressao.DOR, 0.75, 1.0))
	Eventos.manobra_executada.connect(func(_m, _d, _p, critico): _reagir(RostoExpressivo.Expressao.FELIZ, 1.2 if critico else 0.8))
	Eventos.manobra_falhou.connect(func(_motivo): _reagir(RostoExpressivo.Expressao.DOR, 0.8))
	Eventos.combo_pontuado.connect(func(contagem, _g):
		if contagem >= 3:
			_reagir(RostoExpressivo.Expressao.FELIZ, 1.5))
	Eventos.golpe_executado.connect(func(_g, _a, _s): _reagir(RostoExpressivo.Expressao.RAIVA, 0.6))
	Eventos.subiu_de_nivel.connect(func(_n): _reagir(RostoExpressivo.Expressao.FELIZ, 1.2))
	Eventos.chefe_surgiu.connect(func(_c, _d):
		_chefe_perto = 2.5)
	Eventos.equilibrio_alterado.connect(func(_v, ativo, _t): _concentrado = ativo)
	Eventos.jogador_morreu.connect(func():
		_morto = true
		_atualizar_rosto())
	Eventos.jogador_reviveu.connect(func():
		_morto = false
		_atualizar_rosto())
	Eventos.modo_alterado.connect(_ao_alterar_modo)
	Eventos.escudo_alterado.connect(func(pronto: bool):
		_escudo.visible = true
		_escudo.modulate = Color.WHITE if pronto else Color(1, 1, 1, 0.35))


func _montar_vista(personagem: DadosDoPersonagem) -> void:
	_vista = SubViewport.new()
	_vista.name = "Retrato"
	_vista.size = Vector2i(RESOLUCAO, RESOLUCAO)
	_vista.transparent_bg = true
	_vista.own_world_3d = true
	_vista.msaa_3d = Viewport.MSAA_2X
	_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vista)
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.6, 0.66)
	env.ambient_light_energy = 0.75
	ambiente.environment = env
	_vista.add_child(ambiente)
	var chave := DirectionalLight3D.new()
	chave.rotation = Vector3(deg_to_rad(-25.0), deg_to_rad(28.0), 0)
	chave.light_color = Color(1.0, 0.86, 0.72)
	chave.light_energy = 1.25
	_vista.add_child(chave)
	# Luz de recorte verde ácido por trás (a "luz da rua" à noite).
	var recorte := DirectionalLight3D.new()
	recorte.rotation = Vector3(deg_to_rad(-10.0), deg_to_rad(200.0), 0)
	recorte.light_color = Constantes.COR_VERDE_ACIDO
	recorte.light_energy = 1.4
	_vista.add_child(recorte)
	_camera = Camera3D.new()
	_camera.fov = 23.0
	_vista.add_child(_camera)
	var aparencia := personagem.aparencia_completa() if personagem else ModeloHumanoide.aparencia_padrao()
	_modelo = ModeloHumanoide.criar(aparencia)
	_vista.add_child(_modelo)
	if personagem and _modelo.tem_animacao(personagem.animacao_parado):
		_modelo.tocar(personagem.animacao_parado)
	elif _modelo.tem_animacao(&"parado"):
		_modelo.tocar(&"parado")
	_rosto = RostoExpressivo.prender(_modelo)
	_osso_cabeca = _modelo.esqueleto.find_bone("Head")
	_alvo_camera = _posicao_cabeca()
	_posicionar_camera(1.0)


## Centro da cabeça no mundo do retrato (acompanha a animação e a altura do personagem).
func _posicao_cabeca() -> Vector3:
	if _osso_cabeca < 0:
		return Vector3(0, _modelo.altura_topo * _modelo.scale.y - 0.12, 0)
	var pose := _modelo.esqueleto.get_bone_global_pose(_osso_cabeca)
	# O boneco tem cabeça grande: o centro fica ~13 cm acima do osso.
	return _modelo.esqueleto.global_transform * (pose.origin + pose.basis.y * 0.13)


func _posicionar_camera(peso: float) -> void:
	_alvo_camera = _alvo_camera.lerp(_posicao_cabeca(), peso)
	var tremor := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _tremor * 0.02
	var olho := _alvo_camera + Vector3(0.34, 0.04, 0.98) + tremor
	_camera.transform = Transform3D(Basis.looking_at(_alvo_camera + Vector3(0, -0.05, 0) - olho, Vector3.UP), olho)


## Recorte do retrato num paralelogramo (o mesmo do fundo) e posterização leve (cara de PS1).
func _material_recorte() -> ShaderMaterial:
	var s := Shader.new()
	s.code = """shader_type canvas_item;
uniform float inclinacao = 0.12;
uniform float flash = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float x0 = inclinacao * (1.0 - UV.y);
	float x1 = 1.0 - inclinacao * UV.y;
	if (UV.x < x0 || UV.x > x1) { c.a = 0.0; }
	c.rgb = floor(c.rgb * 24.0 + 0.5) / 24.0;
	c.rgb = mix(c.rgb, vec3(0.95, 0.12, 0.1), flash * c.a);
	COLOR = c;
}"""
	var m := ShaderMaterial.new()
	m.shader = s
	return m


func _forma(margem: float) -> PackedVector2Array:
	var l := LADO_RETRATO
	var inc := l * 0.12
	return PackedVector2Array([Vector2(inc - margem, -margem), Vector2(l + margem, -margem), Vector2(l - inc + margem, l + margem),
		Vector2(-margem, l + margem)])


func _desenhar_fundo() -> void:
	var sombra := _forma(0.0)
	for i in sombra.size():
		sombra[i] += Vector2(6, 6)
	_fundo.draw_colored_polygon(sombra, Color(0, 0, 0, 0.7))
	_fundo.draw_colored_polygon(_forma(0.0), _cor_destaque.darkened(0.55))
	# Retícula na cor do personagem (degradê de xerox).
	var passo := 6.0
	var y := 2.0
	while y < LADO_RETRATO:
		var x := 2.0
		while x < LADO_RETRATO:
			var forca := clampf((x + LADO_RETRATO - y) / (LADO_RETRATO * 2.0), 0.0, 1.0)
			var inc := LADO_RETRATO * 0.12
			if x > inc * (1.0 - y / LADO_RETRATO) + 3.0 and x < LADO_RETRATO - inc * y / LADO_RETRATO - 3.0:
				_fundo.draw_circle(Vector2(x, y), 2.4 * forca, _cor_destaque.darkened(0.15))
			x += passo
		y += passo


func _desenhar_moldura(alvo: Control) -> void:
	var contorno := _forma(0.0)
	contorno.append(contorno[0])
	alvo.draw_polyline(contorno, Constantes.COR_PRETO, 6.0)
	var dentro := _forma(-4.0)
	dentro.append(dentro[0])
	alvo.draw_polyline(dentro, Constantes.COR_PAPEL, 2.0)


func _process(delta: float) -> void:
	if _tempo_temporaria > 0.0:
		_tempo_temporaria -= delta
		if _tempo_temporaria <= 0.0:
			_atualizar_rosto()
	if _chefe_perto > 0.0:
		_chefe_perto -= delta
		if _chefe_perto <= 0.0:
			_atualizar_rosto()
	_tremor = move_toward(_tremor, 0.0, delta * 4.0)
	_flash = move_toward(_flash, 0.0, delta * 3.0)
	(_retrato.material as ShaderMaterial).set_shader_parameter("flash", _flash * 0.55)
	_posicionar_camera(1.0 - exp(-10.0 * delta))
	if _concentrado != (_rosto.expressao == RostoExpressivo.Expressao.CONCENTRADO) and _tempo_temporaria <= 0.0:
		_atualizar_rosto()


func _reagir(expressao: RostoExpressivo.Expressao, duracao: float, tremor := 0.0) -> void:
	if _morto:
		return
	_temporaria = expressao
	_tempo_temporaria = duracao
	if tremor > 0.0:
		_tremor = tremor
		_flash = 1.0
	_atualizar_rosto()


## Escolhe a expressão: morte > reação passageira > estado (medo, concentrado) > normal.
func _atualizar_rosto() -> void:
	var e := RostoExpressivo.Expressao.NORMAL
	if _morto:
		e = RostoExpressivo.Expressao.MORTO
	elif _tempo_temporaria > 0.0:
		e = _temporaria
	elif _concentrado:
		e = RostoExpressivo.Expressao.CONCENTRADO
	elif _fracao_vida < 0.3 or _chefe_perto > 0.0:
		e = RostoExpressivo.Expressao.MEDO
	if e != _rosto.expressao:
		_rosto.definir(e)


func _ao_alterar_vida(atual: float, maxima: float) -> void:
	_barra.definir(atual, maxima)
	_fracao_vida = atual / maxf(maxima, 1.0)
	_barra.piscar = _fracao_vida < 0.3
	_numero.text = str(int(ceil(atual)))
	_maximo.text = "/%d" % int(maxima)
	_numero.add_theme_color_override("font_color", Constantes.COR_VERMELHO if _fracao_vida < 0.3 else Constantes.COR_PAPEL)
	if _vida_anterior >= 0.0 and atual > _vida_anterior + 0.5:
		_numero.pivot_offset = _numero.size * 0.5
		_numero.scale = Vector2.ONE * 1.25
		_numero.create_tween().tween_property(_numero, "scale", Vector2.ONE, 0.25)
	_vida_anterior = atual
	_atualizar_rosto()


func _ao_alterar_modo(no_skate: bool) -> void:
	(_modo.get_node("Texto") as Label).text = "NO SKATE" if no_skate else "A PÉ — SAI NA MÃO"
	var estilo := (_modo.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
	estilo.bg_color = Constantes.COR_CONCRETO_CLARO if no_skate else Constantes.COR_VERMELHO
	_modo.add_theme_stylebox_override("panel", estilo)


## Expressão atual (para a QA e a cena de morte).
func expressao() -> RostoExpressivo.Expressao:
	return _rosto.expressao
