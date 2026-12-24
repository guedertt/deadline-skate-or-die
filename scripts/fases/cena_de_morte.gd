class_name CenaDeMorte
extends Node
## Cena de morte (uma vez por morte, sem como pular sem querer):
## 1. câmera lenta no impacto e o rosto vira "morto" (olhos em X) — a pose de morte toca;
## 2. o jogo congela (pausa), som do mundo abafado, HUD some e entram as faixas de cinema;
## 3. a câmera sai de onde estava e se aproxima até o rosto ficar no centro da tela;
## 4. pausa dramática com um leve avanço; no último quadro, um baque surdo;
## 5. corte para preto — aí quem chamou abre a tela de fim de jogo (sinal `terminou`).
## Serve para qualquer personagem: segue o rosto de verdade (altura, escala e pose da cabeça)
## e não atravessa paredes nem o chão (raio de colisão do rosto até a câmera).

signal terminou

const CAMERA_LENTA := 0.6
const ESCALA_DE_TEMPO := 0.35
const INICIO_APROXIMACAO := 0.15
const DURACAO_APROXIMACAO := 1.7
const DURACAO_PAUSA := 1.25
const DURACAO_FADE := 0.6
const DISTANCIA_DO_ROSTO := 0.55
## Criança (o Fominha): a câmera para mais longe e mostra ele sentado, tonto, com as estrelinhas.
const DISTANCIA_DA_CRIANCA := 2.5
## Abertura final da câmera (zoom de cinema: o rosto enche o centro).
const ABERTURA_FINAL := 34.0
## Zumbis mais perto que isso da câmera somem durante a cena (nada atravessa a lente).
const RAIO_LIVRE := 0.9
const ALTURA_DAS_FAIXAS := 0.1

var _jogador: Jogador
var _hud: Control
var _camera: Camera3D
var _rosto: RostoExpressivo
var _inicio: Transform3D
var _abertura_inicial := 70.0
var _camada: CanvasLayer
var _faixas: Array[ColorRect] = []
var _preto: ColorRect
var _relogio := 0.0
var _ultimo_tique := 0
var _congelado := false
var _no_preto := false
var _acabou := false


## Começa a cena. `hud` some durante a cena (e para de receber teclas).
func iniciar(jogador: Jogador, hud: Control) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_jogador = jogador
	_hud = hud
	_ultimo_tique = Time.get_ticks_msec()
	var modelo := jogador.animacoes.rig
	# Com o mundo congelado, só o corpo do skatista segue: termina a queda e a pose de morte.
	jogador.process_mode = Node.PROCESS_MODE_ALWAYS
	_rosto = RostoExpressivo.prender(modelo)
	_rosto.definir(RostoExpressivo.Expressao.MORTO)
	Engine.time_scale = ESCALA_DE_TEMPO
	Audio.abafar(true, 0.8)
	if _hud:
		_hud.process_mode = Node.PROCESS_MODE_DISABLED
		var some := create_tween()
		some.tween_property(_hud, "modulate:a", 0.0, 0.3)
	var original := jogador.camera.camera if jogador.camera else get_viewport().get_camera_3d()
	_camera = Camera3D.new()
	_camera.name = "CameraDaMorte"
	add_child(_camera)
	if original:
		_camera.fov = original.fov
		_camera.global_transform = original.global_transform
		_camera.near = 0.05
	_inicio = _camera.global_transform
	_abertura_inicial = _camera.fov
	_camera.current = true
	_montar_camada()


func _montar_camada() -> void:
	_camada = CanvasLayer.new()
	_camada.layer = 60
	add_child(_camada)
	for i in 2:
		var faixa := ColorRect.new()
		faixa.color = Constantes.COR_PRETO
		faixa.mouse_filter = Control.MOUSE_FILTER_STOP
		faixa.anchor_right = 1.0
		if i == 0:
			faixa.anchor_bottom = 0.0
		else:
			faixa.anchor_top = 1.0
			faixa.anchor_bottom = 1.0
		_camada.add_child(faixa)
		_faixas.append(faixa)
	_preto = ColorRect.new()
	_preto.color = Color(0, 0, 0, 0)
	_preto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camada.add_child(_preto)


func _process(_delta: float) -> void:
	if _acabou or _jogador == null:
		return
	# Relógio real: não depende da câmera lenta nem da pausa.
	var agora := Time.get_ticks_msec()
	var dt := (agora - _ultimo_tique) / 1000.0
	_ultimo_tique = agora
	_relogio += dt
	if not _congelado and _relogio >= CAMERA_LENTA:
		_congelado = true
		Engine.time_scale = 1.0
		get_tree().paused = true
	# Faixas de cinema entrando.
	var altura := get_viewport().get_visible_rect().size.y * ALTURA_DAS_FAIXAS * clampf(_relogio / 0.5, 0.0, 1.0)
	_faixas[0].offset_bottom = altura
	_faixas[1].offset_top = -altura
	# Câmera: de onde estava até o rosto, depois um avanço lento na pausa.
	var fim_aproximacao := INICIO_APROXIMACAO + DURACAO_APROXIMACAO
	var peso := smoothstep(0.0, 1.0, clampf((_relogio - INICIO_APROXIMACAO) / DURACAO_APROXIMACAO, 0.0, 1.0))
	var avanco := 1.0 - 0.12 * clampf((_relogio - fim_aproximacao) / DURACAO_PAUSA, 0.0, 1.0)
	_camera.global_transform = _inicio.interpolate_with(transform_do_rosto(avanco), peso)
	_camera.fov = lerpf(_abertura_inicial, ABERTURA_FINAL, peso)
	_liberar_lente()
	# Último quadro: baque surdo e corte para preto.
	if not _no_preto and _relogio >= fim_aproximacao + DURACAO_PAUSA:
		_no_preto = true
		Audio.tocar("impacto_forte", -10.0, 0.0, 0.55)
		var fade := create_tween()
		fade.tween_property(_preto, "color:a", 1.0, DURACAO_FADE)
		fade.tween_callback(_terminar)


## Esconde zumbis (e chefes) que ficariam colados na lente no caminho da câmera.
func _liberar_lente() -> void:
	var lente := _camera.global_position
	for grupo in [Constantes.GRUPO_INIMIGOS, Constantes.GRUPO_CHEFES]:
		for no in get_tree().get_nodes_in_group(grupo):
			var corpo := no as Node3D
			if corpo == null or not corpo.visible:
				continue
			var meio := corpo.global_position + Vector3.UP
			if lente.distance_to(meio) < RAIO_LIVRE + 0.5 or _perto_do_segmento(lente, _rosto.centro_do_rosto(), meio, 0.5):
				corpo.visible = false


static func _perto_do_segmento(a: Vector3, b: Vector3, p: Vector3, raio: float) -> bool:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t) < raio


func _terminar() -> void:
	_acabou = true
	if is_instance_valid(_jogador):
		_jogador.process_mode = Node.PROCESS_MODE_INHERIT
	terminou.emit()


## Depois que a tela de fim de jogo abriu por baixo: tira o preto e as faixas (o rosto congelado
## fica ao fundo, atrás da tela).
func revelar() -> void:
	var tween := create_tween()
	tween.tween_property(_preto, "color:a", 0.0, 0.45)
	tween.parallel().tween_property(_faixas[0], "offset_bottom", 0.0, 0.45)
	tween.parallel().tween_property(_faixas[1], "offset_top", 0.0, 0.45)


## Onde a câmera fica para o rosto ocupar o centro: na frente dele (ou por cima, se caiu de
## bruços), com o "cima" da cabeça para cima na tela, sem atravessar paredes nem o chão.
func transform_do_rosto(avanco := 1.0) -> Transform3D:
	var centro := _rosto.centro_do_rosto()
	var frente := _rosto.frente_do_rosto()
	var cima := _rosto.cima_do_rosto()
	var direcao := frente
	if direcao.y < -0.25:
		var lado := Vector3(frente.x, 0.0, frente.z)
		direcao = (Vector3.UP * 0.85 + (lado.normalized() if lado.length() > 0.01 else Vector3.BACK) * 0.5).normalized()
	var escala := _jogador.animacoes.rig.global_transform.basis.get_scale().y
	var crianca := bool(_jogador.animacoes.rig.aparencia.get("crianca", false))
	if crianca:  # de frente e na horizontal: a cabeça balança, a câmera não
		direcao = (Vector3(frente.x, 0.0, frente.z).normalized() + Vector3.UP * 0.18).normalized()
		centro += Vector3.UP * 0.06
	var distancia := (DISTANCIA_DA_CRIANCA if crianca else DISTANCIA_DO_ROSTO * escala) * avanco
	var posicao := centro + direcao * distancia
	var espaco := _jogador.get_world_3d().direct_space_state
	if espaco:
		var consulta := PhysicsRayQueryParameters3D.create(centro, centro + direcao * (distancia + 0.15), Constantes.CAMADA_MUNDO)
		var batida := espaco.intersect_ray(consulta)
		if not batida.is_empty():
			posicao = centro + direcao * maxf(centro.distance_to(batida["position"]) - 0.15, 0.22)
	posicao.y = maxf(posicao.y, _jogador.global_position.y + 0.18)
	var para_o_rosto := centro - posicao
	if para_o_rosto.length() < 0.01:
		para_o_rosto = Vector3.DOWN
	if crianca:
		return Transform3D(Basis.looking_at(para_o_rosto, Vector3.UP), posicao)
	var cima_da_tela := cima if absf(para_o_rosto.normalized().dot(cima)) < 0.97 else Vector3.FORWARD
	return Transform3D(Basis.looking_at(para_o_rosto, cima_da_tela), posicao)
