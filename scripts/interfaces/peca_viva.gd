class_name PecaViva
extends SubViewport
## Desenho ao vivo do botão em foco: a peça gira de frente, vem para perto, balança no prego de cima e
## assenta. Só existem duas (a que entra e a que sai do foco); fora disso ficam desligadas.

const FOLGA := Sucata3D.FOLGA_COM_VOLUME

var dono: Control
var pronta := false
var saindo := false
var _peca: Madeira3D
var _camera: Camera3D
var _chave := ""
var _giro := Vector2.ZERO
var _vel_giro := Vector2.ZERO
var _avanco := 0.0
var _vel_avanco := 0.0
var _balanco := 0.0
var _vel_balanco := 0.0
var _foco := 0.0
var _tempo := 0.0


func _init() -> void:
	name = "PecaViva"
	process_mode = Node.PROCESS_MODE_ALWAYS
	own_world_3d = true
	transparent_bg = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	_camera = Sucata3D.camera_de_foto()
	add_child(_camera)
	set_process(false)


## Começa (ou retoma) o desenho ao vivo deste botão, da pose em que a foto o deixou.
func assumir(b: Control) -> void:
	if dono == b:
		saindo = false
		_empurrar()
		return
	soltar()
	dono = b
	saindo = false
	pronta = false
	_foco = 0.0
	_tempo = 0.0
	_avanco = 0.0
	_balanco = 0.0
	_vel_giro = Vector2.ZERO
	_vel_avanco = 0.0
	_vel_balanco = 0.0
	_chave = ""
	if not _montar():
		dono = null
		return
	_giro = _peca.repouso
	_peca.posar(_giro)
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	set_process(true)
	_empurrar()
	if not RenderingServer.frame_post_draw.is_connected(_primeiro_quadro):
		RenderingServer.frame_post_draw.connect(_primeiro_quadro, CONNECT_ONE_SHOT)


func _primeiro_quadro() -> void:
	if dono != null and is_instance_valid(dono):
		pronta = true
		dono.queue_redraw()


## O empurrão que faz a tábua balançar no prego.
func _empurrar() -> void:
	_tempo = 0.0
	if not Configuracoes.reduzir_efeitos:
		var largura := maxf(dono.size.x * 0.5, 50.0)
		_vel_balanco += clampf(6.0 / largura, 0.012, 0.06) * 26.0 * (1.0 if int(dono.get_instance_id()) % 2 == 0 else -1.0)


func soltar() -> void:
	var antigo := dono
	dono = null
	pronta = false
	set_process(false)
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	if _peca:
		_peca.queue_free()
		_peca = null
	if antigo != null and is_instance_valid(antigo):
		antigo.queue_redraw()


func _estilo() -> EstiloDeSucata:
	return dono.get_theme_stylebox("normal" if dono is Button else "panel") as EstiloDeSucata


func _montar() -> bool:
	var estilo := _estilo()
	if estilo == null or dono.size.x < 4.0:
		return false
	var chave := estilo.chave(dono.size)
	if chave == _chave:
		return true
	_chave = chave
	if _peca:
		_peca.queue_free()
	var escala := Sucata3D.escala_da_tela()
	var lado := Sucata3D.lado_da_foto(estilo.peca, dono.size, escala)
	size = lado
	_peca = estilo.montar(dono.size)
	add_child(_peca)
	Sucata3D.enquadrar(_camera, lado)
	_peca.no_lugar(Vector3(lado.x * 0.5, -lado.y * 0.5, 0), escala)
	return true


func _process(delta: float) -> void:
	if dono == null or not is_instance_valid(dono) or not dono.is_visible_in_tree():
		soltar()
		return
	if not _montar():
		soltar()
		return
	var calmo := Configuracoes.reduzir_efeitos
	_tempo += delta
	var apertada := dono is Button and ((dono as Button).button_pressed or (dono as Button).get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED])
	var alvo := _peca.repouso
	var alvo_avanco := 0.0
	if not saindo:
		alvo = Vector2(-5.0, 0.0)
		# Vem para perto só o que cabe na folga em volta da peça.
		alvo_avanco = clampf(9.0 * (_peca.tamanho.x * 1.1 + 190.0) / (_peca.tamanho.x * 0.5 + 20.0), 10.0, 40.0)
		if not calmo:
			alvo += Vector2(sin(_tempo * 1.9) * 0.7, sin(_tempo * 1.3) * 1.3 * minf(1.0, 330.0 / _peca.tamanho.x)) * smoothstep(0.4, 1.2, _tempo)
	if apertada:
		alvo_avanco = -_peca.espessura * 2.2
	var passos := clampi(int(ceilf(delta / 0.012)), 1, 5)
	var dt := minf(delta, 0.06) / passos
	var solto := 1.0 if calmo else 0.55
	for i in passos:
		var w := 30.0 if apertada else 17.0
		_vel_giro += ((alvo - _giro) * 17.0 * 17.0 - _vel_giro * 2.0 * solto * 17.0) * dt
		_giro += _vel_giro * dt
		_vel_avanco += ((alvo_avanco - _avanco) * w * w - _vel_avanco * 2.0 * maxf(solto, 0.75) * w) * dt
		_avanco += _vel_avanco * dt
		_vel_balanco += (-_balanco * 24.0 * 24.0 - _vel_balanco * 2.0 * 0.3 * 24.0) * dt
		_balanco += _vel_balanco * dt
	_foco = move_toward(_foco, 0.0 if saindo else 1.0, delta * 9.0)
	var meia := _peca.tamanho.x * 0.5 + 90.0
	var faixa := lerpf(-meia, meia, _tempo / 0.5) if _tempo < 0.5 and not saindo and not calmo else -99999.0
	_peca.posar(_giro, _avanco, _balanco, _foco, faixa)
	dono.queue_redraw()
	if saindo and _foco <= 0.0 and _giro.distance_to(_peca.repouso) < 0.15 and absf(_avanco) < 0.6 and absf(_balanco) < 0.002 and _foto_pronta():
		soltar()


func _foto_pronta() -> bool:
	var estilo := _estilo()
	return estilo == null or estilo.foto(dono.size).pronta


## Quanto a sombra se afasta da peça: longe quando ela vem para a frente, colada quando afunda.
func altura_da_sombra() -> float:
	return clampf(1.0 + _avanco / 24.0, 0.35, 2.4)
