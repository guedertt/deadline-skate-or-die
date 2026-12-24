class_name TrocaDeForma
extends Node
## A cena em que o chefe muda de forma: 2 s na primeira vez, 1 s depois, e dá para pular. O jogo inteiro fica pausado, então
## combo, corrimão, carga e pulo voltam exatamente de onde pararam. O corpo antigo se contorce e encolhe enquanto o novo cresce
## de dentro dele, à vista. Na volta, um instante de proteção para o jogador se achar.

## Desliga a cena (testes e robôs): o corpo troca na hora.
static var ativa := true
static var em_curso := false

const DURACAO := 2.0
const DURACAO_CURTA := 1.0
const PROTECAO_NA_VOLTA := 0.7
## Partes da cena: a câmera chega, o corpo muda, e a câmera volta.
const MUDA := Vector2(0.3, 0.68)
const VOLTA := 0.86

var chefe: Chefe
var numero := 1
var duracao := DURACAO
var _t := 0.0
var _camera: Camera3D
var _camera_do_jogo: Camera3D
var _de := Transform3D.IDENTITY
var _para := Transform3D.IDENTITY
var _luz: OmniLight3D
var _hud: CanvasItem
var _camada: CanvasLayer
var _faixas: Array[ColorRect] = []
var _cartao: VBoxContainer
var _antigo = null
var _escala_nova := Vector3.ONE
var _escala_antiga := Vector3.ONE
var _trocou := false
var _fechou := false
var _gotas := 0.0


static func chave(dados: DadosDoChefe, forma: int) -> String:
	return "%s:%d" % [dados.id, forma]


func iniciar(novo_chefe: Chefe) -> void:
	chefe = novo_chefe
	numero = chefe.forma + 1
	process_mode = Node.PROCESS_MODE_ALWAYS
	var vistas: Array = Salvamento.dados.get("formas_vistas", [])
	duracao = DURACAO_CURTA if chave(chefe.dados, numero) in vistas else DURACAO
	if duracao == DURACAO:
		vistas.append(chave(chefe.dados, numero))
		Salvamento.dados["formas_vistas"] = vistas
	_camera_do_jogo = get_viewport().get_camera_3d()
	em_curso = true
	get_tree().paused = true
	_escala_antiga = chefe.rig.raiz.scale
	chefe.rig.definir_flash(0.0)
	# Luz de cena: acende e apaga aos poucos, para dar para ver o corpo mudando de madrugada.
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.94, 0.82)
	_luz.light_energy = 0.0
	_luz.omni_range = chefe.dados.escala * 5.0
	_luz.shadow_enabled = false
	add_child(_luz)
	if _camera_do_jogo:
		_de = _camera_do_jogo.global_transform
		_camera = Camera3D.new()
		_camera.fov = 58.0
		_camera.far = _camera_do_jogo.far
		add_child(_camera)
		_camera.global_transform = _de
		_camera.current = true
	_hud = get_tree().current_scene.find_child("HUD", true, false) as CanvasItem if get_tree().current_scene else null
	if _hud:
		_hud.visible = false
	_montar_tela()
	Audio.tocar("impacto_grave", -3.0, 0.0, 0.7)


func _montar_tela() -> void:
	_camada = CanvasLayer.new()
	_camada.layer = 40
	add_child(_camada)
	for em_cima: bool in [true, false]:
		var faixa := ColorRect.new()
		faixa.color = Constantes.COR_PRETO
		faixa.anchor_right = 1.0
		faixa.anchor_top = 0.0 if em_cima else 1.0
		faixa.anchor_bottom = faixa.anchor_top
		faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_camada.add_child(faixa)
		_faixas.append(faixa)
	var forma := chefe.dados.forma(numero)
	_cartao = VBoxContainer.new()
	_cartao.position = Vector2(70, 0)
	_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartao.modulate.a = 0.0
	_camada.add_child(_cartao)
	_cartao.add_child(TemaDaInterface.titulo_pixo(String(forma["nome"]).to_upper(), 50, Constantes.COR_AMARELO))
	if String(forma["fala"]) != "":
		_cartao.add_child(TemaDaInterface.rotulo_pixo("\"%s\"" % forma["fala"], 30, Constantes.COR_VERDE_ACIDO, 8))
	var dica := TemaDaInterface.linha_de_comandos([[["pular"], "PULAR"]], 26.0, 16)
	dica.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	_camada.add_child(dica)


## Baixa e de frente, do lado do skatista. Com parede ou poste no caminho, procura o ângulo livre mais perto; escolhido uma vez.
func _enquadramento() -> Transform3D:
	if _para != Transform3D.IDENTITY:
		return _para
	var e := maxf(chefe.dados.escala, 1.0)
	var alto := 1.35 if chefe.dados.modelo == "mae_do_metro" else 0.95  # a Mãe passa dos outros em altura
	var centro := chefe.global_position + Vector3(0, alto * e, 0)
	var dir := FuncoesAuxiliares.achatar(_de.origin - chefe.global_position).normalized()
	if dir.length() < 0.1:
		dir = Vector3.BACK
	var melhor := centro + dir * 3.0
	var maior := 0.0
	for graus: float in [14.0, -14.0, 40.0, -40.0, 70.0, -70.0, 110.0, -110.0, 180.0]:
		var olho := chefe.global_position + dir.rotated(Vector3.UP, deg_to_rad(graus)) * (3.2 * alto * e + 1.0) + Vector3(0, 0.75 * e, 0)
		var batida := chefe.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(centro, olho, Constantes.CAMADA_MUNDO))
		if batida.is_empty():
			melhor = olho
			break
		var livre := centro.distance_to(batida["position"])
		if livre > maior:
			maior = livre
			melhor = centro.lerp(batida["position"], 0.92)
	_para = Transform3D(Basis.looking_at(centro - melhor, Vector3.UP), melhor)
	return _para


func _process(delta: float) -> void:
	if _fechou:
		return
	if not is_instance_valid(chefe):
		_terminar()
		return
	_t = minf(_t + delta / duracao, 1.0)
	var tela := get_viewport().get_visible_rect().size.y
	var abre := smoothstep(0.0, 0.14, _t) * (1.0 - smoothstep(VOLTA, 1.0, _t))
	_faixas[0].offset_bottom = abre * tela * 0.11
	_faixas[1].offset_top = -abre * tela * 0.11
	_cartao.position.y = tela * (1.0 - 0.11 * abre) - _cartao.size.y - 24.0
	_cartao.modulate.a = smoothstep(MUDA.x, MUDA.x + 0.15, _t) * (1.0 - smoothstep(VOLTA - 0.06, VOLTA, _t))
	if _camera and is_instance_valid(_camera_do_jogo):
		_camera.global_transform = _de.interpolate_with(_enquadramento(), smoothstep(0.0, MUDA.x, _t) * (1.0 - smoothstep(VOLTA, 1.0, _t)))
	_luz.light_energy = abre * 4.0
	if _camera:
		_luz.global_position = _para.origin.lerp(chefe.global_position, 0.35) + Vector3(0, chefe.dados.escala * 1.4, 0)
	_mudar_corpo(delta)
	if _t >= 1.0:
		_terminar()


func _mudar_corpo(delta: float) -> void:
	chefe._animar(delta)
	var treme := 0.0 if Configuracoes.reduzir_efeitos else 0.05 * chefe.dados.escala
	if _t < MUDA.x:
		var forca := _t / MUDA.x
		var s := sin(_t * duracao * 38.0) * 0.12 * forca
		chefe.rig.raiz.scale = _escala_antiga * Vector3(1.0 + s, 1.0 - s, 1.0 + s)
		chefe.rig.raiz.position = Vector3(sin(_t * duracao * 47.0), 0, 0) * treme * forca
		return
	if not _trocou:
		_trocar()
	var m := clampf((_t - MUDA.x) / (MUDA.y - MUDA.x), 0.0, 1.0)
	if is_instance_valid(_antigo):
		_antigo.scale = _escala_antiga * Vector3(1.0 - m * 0.9, 1.0 - m * 0.75, 1.0 - m * 0.9)
		_antigo.position.y = chefe.dados.escala * 0.6 * m
		if m >= 0.6:
			_antigo.queue_free()
			_antigo = null
	# Cresce de dentro, passa um pouco do tamanho e assenta.
	var cresce := 1.0 - pow(1.0 - m, 3.0)
	var sobra := sin(m * PI * 3.0) * 0.14 * (1.0 - m)
	chefe.rig.raiz.scale = _escala_nova * Vector3(cresce - sobra, cresce + sobra, cresce - sobra).clampf(0.05, 1.3)
	_gotas -= delta
	if m < 1.0 and _gotas <= 0.0:
		_gotas = 0.12 if Configuracoes.reduzir_efeitos else 0.05
		var p := chefe.global_position + Vector3(randf_range(-0.6, 0.6), randf_range(0.4, 1.8), randf_range(-0.6, 0.6)) * chefe.dados.escala
		EfeitosVisuais.particulas(p, chefe.dados.cor_detalhe.lerp(Color(0.5, 0.8, 0.2), 0.5), 6, 5.0, 0.3, 0.6, 10.0)


func _trocar() -> void:
	_trocou = true
	var antigo = chefe.vestir_forma(numero, true)
	_antigo = antigo.raiz if antigo else null
	if _antigo:
		_antigo.process_mode = Node.PROCESS_MODE_DISABLED
	_escala_nova = chefe.rig.raiz.scale
	chefe.rig.raiz.scale = _escala_nova * 0.05
	if chefe.rig is ModeloHumanoide:
		(chefe.rig as ModeloHumanoide).process_mode = Node.PROCESS_MODE_ALWAYS
	Audio.tocar("chefe_rugido", -4.0, 0.0, 1.0 - 0.12 * numero)
	EfeitosVisuais.onda_de_impacto(chefe.global_position, 5.0, chefe.dados.cor_detalhe, 0.6, 1.6)


func _unhandled_input(evento: InputEvent) -> void:
	if _t < 0.05 or _t > VOLTA:
		return
	if evento.is_action_pressed("pular") or evento.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_t = VOLTA


func _terminar() -> void:
	if _fechou:
		return
	_fechou = true
	if is_instance_valid(chefe):
		if not _trocou:
			_trocar()
		if is_instance_valid(_antigo):
			_antigo.queue_free()
		chefe.rig.raiz.scale = _escala_nova
		chefe.rig.raiz.position = Vector3.ZERO
		if chefe.rig is ModeloHumanoide:
			(chefe.rig as ModeloHumanoide).process_mode = Node.PROCESS_MODE_INHERIT
	_soltar()
	if is_instance_valid(chefe):
		chefe.terminar_troca()
	queue_free()


func _soltar() -> void:
	if not em_curso:
		return
	em_curso = false
	if is_instance_valid(_camera_do_jogo):
		_camera_do_jogo.current = true
	if is_instance_valid(_hud):
		_hud.visible = true
	if is_inside_tree():
		get_tree().paused = false


func _exit_tree() -> void:
	if not _fechou:
		_soltar()
