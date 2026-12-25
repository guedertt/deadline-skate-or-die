class_name ApresentacaoDeChefe
extends Node
## Mini-cutscene quando um minichefe ou chefe aparece: o jogo pausa, a câmera voa até ele
## (ângulo baixo, de frente), ele termina de sair do chão e faz a sua provocação (golpe no ar,
## dança, rugido), enquanto entram as faixas de cinema e o cartão de zine com o nome.
## Qualquer tecla de pulo/confirmar pula. No chefe da fase, a arena se fecha no fim.

## Desliga as apresentações (testes automatizados).
static var ativa := true

const DURACAO_MINI := 2.6
const DURACAO_CHEFE := 3.6
const IDA := 0.7
const VOLTA := 0.45

## Provocação de cada chefe (clipe da biblioteca de animações).
const PROVOCACAO := {
	"acougueiro": "golpe_amplo", "brutamontes": "gancho", "inchado": "zumbi_arranhar", "vulto": "salto_aterrissar",
	"zelador": "golpe_combo", "rei_do_transito": "arremesso", "a_prensa": "empurrar", "pro_morto": "danca",
}
const FALAS := {
	"acougueiro": "CARNE FRESCA!", "brutamontes": "VEM PRO PAU!", "inchado": "BLEEEARGH!", "vulto": "...",
	"zelador": "SAI DA MINHA PISTA!", "rei_do_transito": "AQUI NÃO PASSA NINGUÉM!", "a_prensa": "VOU TE AMASSAR!",
	"mae_do_metro": "SSSSSHHHHHH...", "pro_morto": "MEU ÚLTIMO SHOW!",
}

signal terminou

var chefe: Node3D
var dados: DadosDoChefe
var _camera: Camera3D
var _camera_jogo: Camera3D
var _tempo := 0.0
var _duracao := DURACAO_MINI
var _de := Transform3D.IDENTITY
var _para := Transform3D.IDENTITY
var _camada: CanvasLayer
var _faixas: Array[ColorRect] = []
var _cartao: Control
var _hud: Control
var _provocou := false
var _tremor := 0.0
var _lugar := Vector3.INF
var _pausou := false


func iniciar(novo_chefe: Node3D, novos_dados: DadosDoChefe) -> void:
	chefe = novo_chefe
	dados = novos_dados
	process_mode = Node.PROCESS_MODE_ALWAYS
	_duracao = DURACAO_MINI if dados.eh_mini else DURACAO_CHEFE
	_camera_jogo = get_viewport().get_camera_3d()
	if _camera_jogo == null or not is_instance_valid(chefe):
		_terminar()
		return
	_pausou = not get_tree().paused
	get_tree().paused = true
	# O chefe continua surgindo do chão durante a pausa.
	chefe.process_mode = Node.PROCESS_MODE_ALWAYS
	_camera = Camera3D.new()
	_camera.name = "CameraDaApresentacao"
	_camera.fov = _camera_jogo.fov
	_camera.far = _camera_jogo.far
	add_child(_camera)
	_de = _camera_jogo.global_transform
	_camera.global_transform = _de
	_camera.current = true
	_para = _enquadramento()
	_hud = get_tree().current_scene.find_child("HUD", true, false) as Control if get_tree().current_scene else null
	if _hud:
		_hud.visible = false
	_montar_tela()
	Audio.tocar("chefe_rugido", -6.0, 0.0, 0.8 if not dados.eh_mini else 1.1)


## Câmera baixa, de frente para o chefe (do lado do jogador), olhando para o peito/cabeça.
func _enquadramento() -> Transform3D:
	var escala := maxf(dados.escala, 1.0)
	var alvo := chefe.global_position + Vector3(0, 1.35 * escala, 0)
	var para_jogador := FuncoesAuxiliares.achatar(_camera_jogo.global_position - chefe.global_position).normalized()
	if para_jogador.length() < 0.1:
		para_jogador = Vector3.BACK
	# O lugar é escolhido uma vez só: a câmera não pula de lado no meio da cena.
	if _lugar == Vector3.INF:
		var dir := para_jogador.rotated(Vector3.UP, deg_to_rad(12.0))
		_lugar = CameraDeChefe.olho(chefe, alvo, dir, 2.8 * escala + 1.5, 0.7 * escala) - chefe.global_position
	var olho := chefe.global_position + _lugar
	return Transform3D(Basis.looking_at(alvo - olho, Vector3.UP), olho)


func _montar_tela() -> void:
	_camada = CanvasLayer.new()
	_camada.layer = 40
	add_child(_camada)
	for topo in [true, false]:
		var faixa := ColorRect.new()
		faixa.color = Constantes.COR_PRETO
		faixa.anchor_right = 1.0
		faixa.anchor_top = 0.0 if topo else 1.0
		faixa.anchor_bottom = 0.0 if topo else 1.0
		faixa.offset_top = 0.0 if topo else 0.0
		faixa.offset_bottom = 0.0
		faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_camada.add_child(faixa)
		_faixas.append(faixa)
	_cartao = VBoxContainer.new()
	_cartao.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_cartao.position = Vector2(70, 0)
	_cartao.add_theme_constant_override("separation", 2)
	_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartao.modulate.a = 0.0
	_camada.add_child(_cartao)
	var selo := TemaDaInterface.fita("MINICHEFE" if dados.eh_mini else "CHEFE", 20,
		Constantes.COR_LARANJA if dados.eh_mini else Constantes.COR_VERMELHO, Constantes.COR_PAPEL, 0.1)
	selo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	selo.rotation = deg_to_rad(-3.0)
	_cartao.add_child(selo)
	var nome := TemaDaInterface.titulo_pixo(dados.nome.to_upper(), 72 if dados.nome.length() < 14 else 58,
		Constantes.COR_AMARELO if not dados.eh_mini else Constantes.COR_PAPEL)
	_cartao.add_child(nome)
	if dados.titulo != "" and dados.titulo != "Minichefe":
		_cartao.add_child(TemaDaInterface.rotulo_marcador(dados.titulo.to_upper(), 22, Constantes.COR_PAPEL, 6))
	var fala: String = FALAS.get(String(dados.modelo), "")
	if fala != "":
		var r := TemaDaInterface.rotulo_pixo("\"%s\"" % fala, 30, Constantes.COR_VERDE_ACIDO, 8)
		_cartao.add_child(r)
	var dica := TemaDaInterface.linha_de_comandos([[["pular"], "PULAR"]], 26.0, 16)
	dica.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	_camada.add_child(dica)


func _process(delta: float) -> void:
	if _camera == null:
		return
	_tempo += delta
	var altura_tela := get_viewport().get_visible_rect().size.y
	var barra := minf(_tempo / 0.35, 1.0) * altura_tela * 0.11
	if _tempo > _duracao - VOLTA:
		barra *= clampf((_duracao - _tempo) / VOLTA, 0.0, 1.0)
	_faixas[0].offset_bottom = barra
	_faixas[1].offset_top = -barra
	_cartao.position.y = altura_tela - barra - _cartao.size.y - 24.0
	_cartao.modulate.a = clampf((_tempo - 0.5) / 0.3, 0.0, 1.0) * clampf((_duracao - VOLTA - _tempo) / 0.25, 0.0, 1.0)
	if is_instance_valid(chefe):
		_para = _enquadramento()
	var ida := clampf(_tempo / IDA, 0.0, 1.0)
	ida = ida * ida * (3.0 - 2.0 * ida)
	var transformacao := _de.interpolate_with(_para, ida)
	if _tempo > _duracao - VOLTA:
		var volta := clampf((_tempo - (_duracao - VOLTA)) / VOLTA, 0.0, 1.0)
		volta = volta * volta * (3.0 - 2.0 * volta)
		transformacao = _para.interpolate_with(_camera_jogo.global_transform, volta)
	# Provocação: quando termina de sair do chão, o chefe congela no lugar e faz a sua pose.
	if not _provocou and _tempo > 1.55:
		_provocar()
	_tremor = move_toward(_tremor, 0.0, delta * 1.5)
	transformacao.origin += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _tremor * 0.15
	_camera.global_transform = transformacao
	if _tempo >= _duracao:
		_terminar()


func _provocar() -> void:
	_provocou = true
	if not is_instance_valid(chefe):
		return
	chefe.process_mode = Node.PROCESS_MODE_INHERIT
	var rig = chefe.get("rig")
	var clipe := StringName(PROVOCACAO.get(String(dados.modelo), "comemorar"))
	if rig is ModeloHumanoide:
		var modelo := rig as ModeloHumanoide
		modelo.raiz.position.y = 0.0
		modelo.process_mode = Node.PROCESS_MODE_ALWAYS
		if modelo.tem_animacao(clipe):
			modelo.tocar(clipe, 0.15, 1.0, true)
	elif rig != null and rig.get("raiz") is Node3D:
		var raiz: Node3D = rig.raiz
		raiz.position.y = 0.0
		var t := raiz.create_tween()
		t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		var escala := raiz.scale
		t.tween_property(raiz, "scale", escala * Vector3(1.15, 0.85, 1.15), 0.15)
		t.tween_property(raiz, "scale", escala * Vector3(0.92, 1.18, 0.92), 0.2)
		t.tween_property(raiz, "scale", escala, 0.3)
	_tremor = 1.0 if not dados.eh_mini else 0.6
	Audio.tocar("chefe_rugido", 0.0 if not dados.eh_mini else -3.0, 0.0, 0.9 if not dados.eh_mini else 1.15)
	EfeitosVisuais.onda_de_impacto(chefe.global_position, 5.0, dados.cor_detalhe, 0.5, 2.0)


func _unhandled_input(evento: InputEvent) -> void:
	if _camera == null or _tempo > _duracao - VOLTA:
		return
	if evento.is_action_pressed("pular") or evento.is_action_pressed("ui_accept") or (_tempo > 1.0 and FuncoesAuxiliares.tocou_na_tela(evento)):
		get_viewport().set_input_as_handled()
		if not _provocou:
			_provocar()
		_tempo = _duracao - VOLTA


func _terminar() -> void:
	if is_instance_valid(chefe):
		chefe.process_mode = Node.PROCESS_MODE_INHERIT
		var rig = chefe.get("rig")
		if rig is ModeloHumanoide:
			(rig as ModeloHumanoide).process_mode = Node.PROCESS_MODE_INHERIT
	if _camera_jogo and is_instance_valid(_camera_jogo):
		_camera_jogo.current = true
	if _hud and is_instance_valid(_hud):
		_hud.visible = true
	if _pausou:
		get_tree().paused = false
	terminou.emit()
	queue_free()
	_camera = null
