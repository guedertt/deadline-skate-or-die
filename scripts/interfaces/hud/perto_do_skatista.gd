class_name PertoDoSkatista
extends Control
## O que o HUD mostra colado no skatista, sem nunca cobrir o corpo: as teclas digitadas (do lado
## livre da tela) e, do outro lado, o adesivo pequeno dos avisos de manobra. A posição segue o
## corpo projetado na tela, com suavização, e não sai da tela.

const MARGEM := 12.0
const ALTURA_DA_TECLA := 28.0
const JANELA_DAS_TECLAS := 1.2

## Cartão do tutorial: o adesivo troca de lado para não cobrir.
var tutorial: CartaoDoTutorial
var _teclas: HBoxContainer
var _adesivo: PanelContainer
## Coluna dos avisos da direita: o adesivo para antes dela.
var coluna_da_direita: Control
var _tempo_teclas := 0.0
var _tempo_adesivo := 0.0
var _duracao_adesivo := 1.0
var _teclas_na_direita := true
var _primeiro := true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_teclas = HBoxContainer.new()
	_teclas.name = "SequenciaDigitada"
	_teclas.add_theme_constant_override("separation", 3)
	_teclas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_teclas.visible = false
	add_child(_teclas)
	Eventos.sequencia_digitada.connect(_ao_digitar)


func _ao_digitar(tokens: PackedStringArray) -> void:
	for filho in _teclas.get_children():
		_teclas.remove_child(filho)
		filho.queue_free()
	for token in tokens:
		_teclas.add_child(TemaDaInterface.icone_do_token(token, ALTURA_DA_TECLA))
	_teclas.reset_size()
	_tempo_teclas = JANELA_DAS_TECLAS if tokens.size() > 0 else 0.0
	_primeiro = _primeiro or not _teclas.visible
	_teclas.visible = tokens.size() > 0


func mostrar_adesivo(texto: String, cor: Color, duracao: float) -> void:
	if _adesivo:
		_adesivo.queue_free()
	_adesivo = TemaDaInterface.selo(_em_duas_linhas(texto), cor, 17)
	(_adesivo.get_node("Texto") as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_adesivo)
	_adesivo.reset_size()
	_duracao_adesivo = duracao
	_tempo_adesivo = duracao
	_adesivo.pivot_offset = _adesivo.size * 0.5
	_adesivo.scale = Vector2(0.4, 0.4)
	_adesivo.rotation = deg_to_rad(-4.0)
	_adesivo.create_tween().tween_property(_adesivo, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_posicionar(1.0)


## Texto comprido quebra no espaço mais perto do meio: o adesivo fica pequeno ao lado do skatista.
static func _em_duas_linhas(texto: String) -> String:
	if texto.length() <= 16:
		return texto
	var melhor := -1
	for i in texto.length():
		if texto[i] == " " and (melhor < 0 or absi(i - texto.length() / 2) < absi(melhor - texto.length() / 2)):
			melhor = i
	return texto if melhor < 0 else texto.substr(0, melhor) + "\n" + texto.substr(melhor + 1)


func _process(delta: float) -> void:
	if _tempo_teclas > 0.0:
		_tempo_teclas -= delta
		_teclas.modulate.a = clampf(_tempo_teclas / 0.25, 0.0, 1.0)
		_teclas.visible = _tempo_teclas > 0.0
	if _adesivo:
		_tempo_adesivo -= delta
		_adesivo.modulate.a = clampf(_tempo_adesivo / 0.2, 0.0, 1.0)
		if _tempo_adesivo <= 0.0:
			_adesivo.queue_free()
			_adesivo = null
	if _teclas.visible or _adesivo:
		_posicionar(1.0 if _primeiro else 1.0 - exp(-14.0 * delta))
		_primeiro = false


## Retângulo do corpo do skatista na tela (vazio se não der para ver).
func retangulo_do_corpo() -> Rect2:
	var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Node3D
	var camera := get_viewport().get_camera_3d()
	if jogador == null or camera == null or camera.is_position_behind(jogador.global_position):
		return Rect2(size * 0.5 - Vector2(45, 40), Vector2(90, 170))
	var pe := camera.unproject_position(jogador.global_position - Vector3(0, 0.1, 0))
	var topo := camera.unproject_position(jogador.global_position + Vector3(0, 1.95, 0))
	var lado := camera.unproject_position(jogador.global_position + camera.global_basis.x * 0.75)
	var meia := maxf(absf(lado.x - pe.x), 20.0)
	return Rect2(pe.x - meia, minf(topo.y, pe.y), meia * 2.0, absf(pe.y - topo.y))


func _posicionar(peso: float) -> void:
	var corpo := retangulo_do_corpo()
	var centro := corpo.get_center()
	# Lado livre: o que tem mais tela sobrando (com folga, para não ficar trocando).
	if centro.x > size.x * 0.58:
		_teclas_na_direita = false
	elif centro.x < size.x * 0.52:
		_teclas_na_direita = true
	if _teclas.visible:
		_levar(_teclas, corpo, _teclas_na_direita, corpo.size.y * 0.32, peso)
	if _adesivo:
		var direita := not _teclas_na_direita
		var altura := corpo.size.y * 0.12
		if not direita and tutorial and tutorial.visible and corpo.position.x - MARGEM - _adesivo.size.x < tutorial.area().end.x + 10.0:
			direita = true
			altura = corpo.size.y * 0.32 - _adesivo.size.y - 10.0
		_levar(_adesivo, corpo, direita, altura, peso)


func _levar(peca: Control, corpo: Rect2, direita: bool, altura: float, peso: float) -> void:
	var x := corpo.end.x + MARGEM if direita else corpo.position.x - MARGEM - peca.size.x
	var alvo := Vector2(x, corpo.position.y + altura)
	if coluna_da_direita and direita:
		alvo.x = minf(alvo.x, coluna_da_direita.global_position.x - global_position.x - peca.size.x - 8.0)
	alvo = alvo.clamp(Vector2(8, 8), size - peca.size - Vector2(8, 8))
	peca.position = peca.position.lerp(alvo, peso)
