class_name RetratoDeVida
extends Control
## Canto inferior esquerdo do HUD: retrato 3D do personagem escolhido (cabeça e ombros, de frente
## e um pouco de lado) numa moldura de tábuas com pregos. O rosto conta a vida sem ler o número:
## - reações: dano (dor, treme e vira para o lado do golpe), manobra (feliz), golpe a pé (raiva),
##   combo de 10 ou mais (grito), combo fechado grande (provoca), queda (careta), grind (língua de
##   lado), chefe chegando (medo), vida baixa (sua e ofega), morte (olhos em X);
## - estrago em quatro estágios conforme a vida (RostoExpressivo.definir_estrago), que a cura desfaz.
## Ao lado: nome em fita de papel, barra de vida (com rastro do dano), modo (skate/a pé) e o
## Escudo de Bueiro. Tudo vem dos eventos reais (vida_alterada, jogador_ferido, manobra_executada...).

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
var _rodinhas: RodinhasDaDerrapada
var _morto := false
var _concentrado := false
var _chefe_perto := 0.0
var _temporaria := RostoExpressivo.Expressao.NORMAL
var _tempo_temporaria := 0.0
var _tremor := 0.0
## Para onde a cabeça vira ao levar um golpe (−1 esquerda, 1 direita) e quanto falta para voltar.
var _virada := 0.0
var _frente := Vector3.BACK
var _combo := 0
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
	_retrato.position = Vector2(8, 8)
	_retrato.size = Vector2(LADO_RETRATO - 16, LADO_RETRATO - 16)
	_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retrato.material = _material_recorte()
	add_child(_retrato)
	var moldura := Panel.new()
	moldura.name = "Moldura"
	moldura.size = Vector2(LADO_RETRATO, LADO_RETRATO)
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if DisplayServer.get_name() != "headless":
		moldura.add_theme_stylebox_override("panel", Sucata3D.estilo(Sucata3D.Peca.MOLDURA, "normal", 5, Vector4.ZERO))
	else:
		moldura.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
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

	_rodinhas = RodinhasDaDerrapada.new()
	_rodinhas.name = "RodinhasDaDerrapada"
	linha_chips.add_child(_rodinhas)
	linha_chips.move_child(_rodinhas, 0)

	Eventos.vida_alterada.connect(_ao_alterar_vida)
	Eventos.jogador_ferido.connect(_ao_ferir)
	Eventos.manobra_executada.connect(func(_m, _d, _p, critico): _reagir(RostoExpressivo.Expressao.FELIZ, 1.2 if critico else 0.8))
	Eventos.manobra_falhou.connect(func(motivo: String):
		if motivo.begins_with("Aterrissou") or motivo.begins_with("Perdeu"):
			_reagir(RostoExpressivo.Expressao.DOR, 1.1, 0.7))
	Eventos.combo_atualizado.connect(func(contagem: int, _m, _n, _p):
		if contagem >= 10 and contagem != _combo:
			_reagir(RostoExpressivo.Expressao.GRITO, 1.1)
		_combo = contagem)
	Eventos.combo_pontuado.connect(func(contagem, _g):
		if contagem >= 3:
			_reagir(RostoExpressivo.Expressao.PROVOCANDO, 1.6))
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
	env.ambient_light_color = Color(0.5, 0.5, 0.62)
	env.ambient_light_energy = 0.42
	ambiente.environment = env
	_vista.add_child(ambiente)
	var chave := DirectionalLight3D.new()
	chave.rotation = Vector3(deg_to_rad(-32.0), deg_to_rad(48.0), 0)
	chave.light_color = Color(1.0, 0.84, 0.64)
	chave.light_energy = 1.05
	_vista.add_child(chave)
	# Luz de recorte verde ácido por trás (a "luz da rua" à noite).
	var recorte := DirectionalLight3D.new()
	recorte.rotation = Vector3(deg_to_rad(-14.0), deg_to_rad(212.0), 0)
	recorte.light_color = Constantes.COR_VERDE_ACIDO
	recorte.light_energy = 1.3
	_vista.add_child(recorte)
	_camera = Camera3D.new()
	_camera.fov = 24.0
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


## Centro da cabeça (com cabelo e chapéu) no mundo do retrato, acompanhando a animação.
func _posicao_cabeca() -> Vector3:
	if _osso_cabeca < 0:
		return Vector3(0, _modelo.altura_topo * _modelo.scale.y - 0.12, 0)
	var esqueleto := _modelo.esqueleto
	var pose := esqueleto.get_bone_global_pose(_osso_cabeca) * esqueleto.get_bone_global_rest(_osso_cabeca).affine_inverse()
	return esqueleto.global_transform * (pose * _modelo.cabeca.get_center())


## Para onde o rosto aponta, no plano: a câmera fica de frente para ele mesmo se a pose for torta.
func _frente_da_cabeca() -> Vector3:
	if _osso_cabeca < 0:
		return Vector3.BACK
	var esqueleto := _modelo.esqueleto
	var giro := (esqueleto.get_bone_global_pose(_osso_cabeca) * esqueleto.get_bone_global_rest(_osso_cabeca).affine_inverse()).basis
	var frente := (esqueleto.global_basis.orthonormalized() * giro.orthonormalized()).z
	return Vector3(frente.x, clampf(frente.y, -0.5, 0.2), frente.z).normalized()


func _posicionar_camera(peso: float) -> void:
	_alvo_camera = _alvo_camera.lerp(_posicao_cabeca(), peso)
	var tremor := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _tremor * (0.008 if Configuracoes.reduzir_efeitos else 0.03)
	# Cabeça inteira e ombros, com respiro em cima; o golpe vira a cabeça para o lado de onde veio.
	var altura := _modelo.cabeca.size.y * _modelo.scale.y
	var alvo := _alvo_camera + Vector3(0, -altura * 0.12, 0)
	_frente = _frente.lerp(_frente_da_cabeca(), peso).normalized()
	var olho := alvo + _frente.rotated(Vector3.UP, 0.36 - _virada * 0.75) * altura * 3.45 + tremor
	_camera.transform = Transform3D(Basis.looking_at(alvo + tremor - olho, Vector3.UP), olho)


## Posterização leve (cara de PS1).
func _material_recorte() -> ShaderMaterial:
	var s := Shader.new()
	s.code = """shader_type canvas_item;
uniform float flash = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	c.rgb = floor(c.rgb * 24.0 + 0.5) / 24.0;
	c.rgb = mix(c.rgb, vec3(0.95, 0.12, 0.1), flash * c.a);
	COLOR = c;
}"""
	var m := ShaderMaterial.new()
	m.shader = s
	return m


## Retícula na cor do personagem (degradê de xerox) atrás do rosto.
func _desenhar_fundo() -> void:
	var area := Rect2(6, 6, LADO_RETRATO - 12, LADO_RETRATO - 12)
	_fundo.draw_rect(area, _cor_destaque.darkened(0.68))
	var passo := 6.0
	var y := area.position.y + 2.0
	while y < area.end.y - 2.0:
		var x := area.position.x + 2.0
		while x < area.end.x - 2.0:
			var forca := clampf((x + LADO_RETRATO - y) / (LADO_RETRATO * 2.0), 0.0, 1.0)
			_fundo.draw_circle(Vector2(x, y), 2.2 * forca, _cor_destaque.darkened(0.42))
			x += passo
		y += passo


func _ao_ferir(_dano: float, origem: Vector3) -> void:
	_reagir(RostoExpressivo.Expressao.DOR, 0.75, 1.0)
	var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Node3D
	var camera := get_viewport().get_camera_3d()
	if jogador and camera and origem != Vector3.INF:
		var lado := camera.global_basis.x.dot(origem - jogador.global_position)
		_virada = 1.0 if lado > 0.0 else -1.0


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
	_virada = move_toward(_virada, 0.0, delta * 1.8)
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


## Escolhe a expressão: morte > reação passageira > estado (concentrado, medo, cansado) > normal.
func _atualizar_rosto() -> void:
	var e := RostoExpressivo.Expressao.NORMAL
	if _morto:
		e = RostoExpressivo.Expressao.MORTO
	elif _tempo_temporaria > 0.0:
		e = _temporaria
	elif _concentrado:
		e = RostoExpressivo.Expressao.CONCENTRADO
	elif _chefe_perto > 0.0:
		e = RostoExpressivo.Expressao.MEDO
	elif _fracao_vida < 0.3:
		e = RostoExpressivo.Expressao.CANSADO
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
	_rosto.definir_estrago(RostoExpressivo.estagio_do_estrago(_fracao_vida))
	_rosto.definir_suor(_fracao_vida < 0.3 and not _morto)
	_atualizar_rosto()


func _ao_alterar_modo(no_skate: bool) -> void:
	_rodinhas.visible = no_skate
	(_modo.get_node("Texto") as Label).text = "NO SKATE" if no_skate else "A PÉ — SAI NA MÃO"
	var estilo := (_modo.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
	estilo.bg_color = Constantes.COR_CONCRETO_CLARO if no_skate else Constantes.COR_VERMELHO
	_modo.add_theme_stylebox_override("panel", estilo)


## Expressão atual (para a QA e a cena de morte).
func expressao() -> RostoExpressivo.Expressao:
	return _rosto.expressao
