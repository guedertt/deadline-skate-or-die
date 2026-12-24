class_name VitrineDoSkate
extends ConstrutorDeCenario
## Cenário 3D da garagem: bancada, ferramentas, neon e um suporte flutuando sob o holofote.
## Mostra UMA peça por vez (shape, truck, roda ou rolamento), sozinha e em tamanho grande,
## ou o skate montado. A peça gira livre em qualquer ângulo:
## arrastar com o mouse (botão esquerdo ou direito) gira; a roda do mouse aproxima;
## `vista()` leva a ângulos prontos (cima, baixo, lado, frente); parada, ela gira sozinha.

## Maior medida da peça na tela (metros no cenário).
const TAMANHO_NA_TELA := 1.05
const CENTRO := Vector3(0, 1.12, 0)
const DISTANCIA_PADRAO := 2.5
const DISTANCIA_MINIMA := 1.3
const DISTANCIA_MAXIMA := 4.0
const ESPERA_PARA_GIRAR := 2.5
const VELOCIDADE_AUTOMATICA := 0.45
## Ângulo inicial (giro, inclinação) em graus de cada tipo de peça.
const VISTA_INICIAL := {
	"deck": Vector2(90, 38), "trucks": Vector2(28, 18), "rodas": Vector2(58, 12),
	"rolamentos": Vector2(24, 14), "lixa": Vector2(90, 60), "montado": Vector2(62, 22),
}
const VISTAS := {
	"cima": Vector2(90, 88), "baixo": Vector2(90, -92), "lado": Vector2(90, 0), "frente": Vector2(0, 8),
}

var _prato: Node3D
var _suporte: Node3D
var _peca: Node3D
var presenca: PresencaDaPeca
var _camera: Camera3D
var _anel: MeshInstance3D
var _giro := 0.0
var _inclinacao := 0.0
var _giro_alvo := 0.0
var _inclinacao_alvo := 0.0
var _arrastando := false
var _distancia := DISTANCIA_PADRAO
var _distancia_alvo := DISTANCIA_PADRAO
var _parado_ha := 0.0
var girar_sozinho := true
## Tipo mostrado agora ("deck", "trucks", "rodas", "rolamentos", "lixa" ou "montado") — para testes e UI.
var tipo_mostrado := ""


func _construir() -> void:
	limites = Rect2(-8, -8, 16, 16)
	chao(Rect2(-8, -8, 16, 16), 0.0, Color(0.24, 0.23, 0.22), Color(0.2, 0.2, 0.2), 2.0)
	bloco(Vector3(0, 2.5, -4.2), Vector3(12, 5, 0.3), Color(0.2, 0.19, 0.22))
	bloco(Vector3(-5.5, 2.5, 0), Vector3(0.3, 5, 9), Color(0.18, 0.17, 0.2))
	bloco(Vector3(5.5, 2.5, 0), Vector3(0.3, 5, 9), Color(0.18, 0.17, 0.2))
	# Bancada de trabalho e prateleiras.
	bloco(Vector3(-2.8, 0.9, -3.5), Vector3(3.2, 0.12, 1.0), COR_MADEIRA)
	bloco(Vector3(-4.2, 0.45, -3.5), Vector3(0.12, 0.9, 0.9), COR_METAL)
	bloco(Vector3(-1.4, 0.45, -3.5), Vector3(0.12, 0.9, 0.9), COR_METAL)
	bloco(Vector3(2.8, 1.6, -3.9), Vector3(3.0, 0.08, 0.5), COR_MADEIRA)
	bloco(Vector3(2.8, 2.4, -3.9), Vector3(3.0, 0.08, 0.5), COR_MADEIRA)
	for i in 5:
		bloco(Vector3(1.6 + i * 0.6, 1.8, -3.9), Vector3(0.25, 0.35, 0.25), CORES_GRAFITE[i])
	pneus(Vector3(4.3, 0, -2.6), 4)
	barril(Vector3(-4.6, 0, -1.8))
	cone(Vector3(-4.4, 0, 1.0))
	grafite(Vector3(-2.5, 2.8, -4.0), 0.0, "OFICINA", 180, CORES_GRAFITE[1])
	placa(Vector3(2.8, 3.6, -4.0), 0.0, "PEÇAS & SUCATA", Color(0.08, 0.08, 0.1), Constantes.COR_LARANJA, 3.4)
	# Prato giratório.
	_prato = Node3D.new()
	_prato.name = "Prato"
	add_child(_prato)
	malha.cilindro(Vector3.ZERO, 0.8, 0.12, 16, Color(0.12, 0.12, 0.14))
	malha.cilindro(Vector3(0, 0.09, 0), 0.82, 0.025, 16, Constantes.COR_LARANJA)
	var neon := OmniLight3D.new()
	neon.light_color = Color(0.95, 0.4, 0.9)
	neon.light_energy = 0.8
	neon.omni_range = 6.0
	neon.position = Vector3(2.5, 2.0, 1.0)
	add_child(neon)
	var verde := OmniLight3D.new()
	verde.light_color = Constantes.COR_TOXICO
	verde.light_energy = 0.6
	verde.omni_range = 6.0
	verde.position = Vector3(-2.5, 1.5, 1.5)
	add_child(verde)
	# Luz de frente (do lado da câmera) para a peça ficar legível em qualquer ângulo.
	var frente := OmniLight3D.new()
	frente.light_color = Color(1.0, 0.94, 0.86)
	frente.light_energy = 1.7
	frente.omni_range = 5.0
	frente.position = Vector3(0.9, 1.9, 2.2)
	add_child(frente)
	# Preenchimento de baixo: a estampa do shape aparece quando ele vira.
	var baixo := OmniLight3D.new()
	baixo.light_color = Color(0.9, 0.86, 1.0)
	baixo.light_energy = 0.7
	baixo.omni_range = 3.5
	baixo.position = Vector3(-0.4, 0.35, 1.6)
	add_child(baixo)
	var spot := SpotLight3D.new()
	spot.light_color = Color(1.0, 0.9, 0.75)
	spot.light_energy = 6.0
	spot.spot_range = 8.0
	spot.spot_angle = 28.0
	spot.shadow_enabled = true
	spot.position = Vector3(0, 4.0, 0.6)
	spot.rotation_degrees = Vector3(-84, 0, 0)
	add_child(spot)
	# Suporte flutuante onde a peça gira, com um anel de neon embaixo.
	_suporte = Node3D.new()
	_suporte.name = "Suporte"
	_suporte.position = CENTRO
	add_child(_suporte)
	_anel = MeshInstance3D.new()
	var malha_anel := TorusMesh.new()
	malha_anel.inner_radius = 0.62
	malha_anel.outer_radius = 0.66
	malha_anel.rings = 24
	malha_anel.ring_segments = 6
	_anel.mesh = malha_anel
	_anel.material_override = Materiais.brilhante(Constantes.COR_ROSA, 2.2)
	_anel.position = Vector3(0, 0.32, 0)
	add_child(_anel)
	_criar_ambiente()
	_camera = Camera3D.new()
	_camera.fov = 40.0
	add_child(_camera)
	_camera.make_current()


func _criar_ambiente() -> void:
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.025, 0.04)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.36, 0.45)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.fog_enabled = true
	env.fog_light_color = Color(0.1, 0.08, 0.12)
	env.fog_density = 0.03
	ambiente.environment = env
	add_child(ambiente)


## Mostra só a peça `id` do `tipo` (as outras peças em `pecas` servem de contexto: a roda
## mostra o rolamento equipado no miolo).
func mostrar_peca(tipo: String, id: String, pecas: Dictionary) -> void:
	_trocar_peca(PecasDoSkate.construir(tipo, id, pecas), tipo)
	_por_presenca(BancoDeDados.componente(StringName(id)))


## Mostra o skate montado com as peças dadas.
func mostrar(pecas: Dictionary) -> void:
	_trocar_peca(ConstrutorDeSkate.construir(pecas), "montado")
	var raras := RastroDoShape.por_ordem(pecas)
	_por_presenca(raras[0] if not raras.is_empty() else BancoDeDados.componente(StringName(pecas.get("deck", "deck_basico"))))


## O clima da raridade em volta da peça (PresencaDaPeca). A mesma peça não recomeça.
func _por_presenca(comp: DadosDoComponente) -> void:
	if presenca and comp and presenca.peca == comp:
		return
	if presenca:
		presenca.queue_free()
		presenca = null
	if comp:
		presenca = PresencaDaPeca.criar(self, comp, 0.115 - CENTRO.y)
		presenca.position = CENTRO


func _trocar_peca(nova: Node3D, tipo: String) -> void:
	if _peca:
		_peca.queue_free()
	var mudou_tipo := tipo != tipo_mostrado
	tipo_mostrado = tipo
	# Centraliza pela caixa envolvente e ajusta o tamanho para ocupar a mesma área na tela.
	var caixa := PecasDoSkate.caixa_envolvente(nova)
	var maior := maxf(caixa.size.x, maxf(caixa.size.y, caixa.size.z))
	var escala := TAMANHO_NA_TELA / maxf(maior, 0.001)
	_peca = Node3D.new()
	_peca.name = "Peca"
	_suporte.add_child(_peca)
	nova.position = -caixa.get_center()
	_peca.add_child(nova)
	_peca.scale = Vector3.ONE * escala
	if mudou_tipo:
		var inicial: Vector2 = VISTA_INICIAL.get(tipo, Vector2(30, 20))
		_giro_alvo = deg_to_rad(inicial.x)
		_inclinacao_alvo = deg_to_rad(inicial.y)
		_parado_ha = 0.0
	# Entra com um pulinho.
	var t := _peca.create_tween()
	_peca.scale = Vector3.ONE * escala * 0.6
	t.tween_property(_peca, "scale", Vector3.ONE * escala, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Leva a peça a um ângulo pronto: "cima", "baixo", "lado", "frente" ou "inicial".
func vista(nome: String) -> void:
	var angulos: Vector2 = VISTAS.get(nome, VISTA_INICIAL.get(tipo_mostrado, Vector2(30, 20)))
	# Vai pelo caminho mais curto a partir do ângulo atual.
	_giro_alvo = _giro + wrapf(deg_to_rad(angulos.x) - _giro, -PI, PI)
	_inclinacao_alvo = _inclinacao + wrapf(deg_to_rad(angulos.y) - _inclinacao, -PI, PI)
	_distancia_alvo = DISTANCIA_PADRAO
	_parado_ha = -3.0


## Gira a peça (radianos) — usado pelo arraste, pelos botões e pelo controle.
func girar(delta_giro: float, delta_inclinacao: float) -> void:
	_giro_alvo += delta_giro
	_inclinacao_alvo += delta_inclinacao
	_parado_ha = 0.0


func aproximar(passo: float) -> void:
	_distancia_alvo = clampf(_distancia_alvo + passo, DISTANCIA_MINIMA, DISTANCIA_MAXIMA)


func peca_atual() -> Node3D:
	return _peca


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton:
		var botao := evento as InputEventMouseButton
		if botao.button_index == MOUSE_BUTTON_LEFT or botao.button_index == MOUSE_BUTTON_RIGHT:
			_arrastando = botao.pressed
		elif botao.button_index == MOUSE_BUTTON_WHEEL_UP and botao.pressed:
			aproximar(-0.18)
		elif botao.button_index == MOUSE_BUTTON_WHEEL_DOWN and botao.pressed:
			aproximar(0.18)
	elif evento is InputEventMouseMotion and _arrastando:
		var movimento := (evento as InputEventMouseMotion).relative
		girar(movimento.x * 0.012, movimento.y * 0.012)


func _process(delta: float) -> void:
	if _suporte == null:
		return
	# Controle: analógico direito gira, gatilhos aproximam.
	var analogico := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if analogico.length() > 0.2:
		girar(analogico.x * delta * 2.6, analogico.y * delta * 2.6)
	var gatilhos := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	if absf(gatilhos) > 0.2:
		aproximar(-gatilhos * delta * 2.0)
	_parado_ha += delta
	if girar_sozinho and not _arrastando and _parado_ha > ESPERA_PARA_GIRAR:
		if tipo_mostrado == "deck":
			# O shape gira em torno do próprio comprimento (um kickflip lento): lixa e estampa.
			_inclinacao_alvo += delta * VELOCIDADE_AUTOMATICA * 1.3
		else:
			_giro_alvo += delta * VELOCIDADE_AUTOMATICA
	var suave := 1.0 - exp(-delta * 10.0)
	_giro = lerpf(_giro, _giro_alvo, suave)
	_inclinacao = lerpf(_inclinacao, _inclinacao_alvo, suave)
	_distancia = lerpf(_distancia, _distancia_alvo, suave)
	# Inclinação em torno do eixo horizontal da tela, depois o giro em torno do eixo da peça.
	_suporte.basis = Basis(Vector3.RIGHT, _inclinacao) * Basis(Vector3.UP, _giro)
	_suporte.position = CENTRO + Vector3(0, sin(Time.get_ticks_msec() * 0.0018) * 0.025, 0)
	if _prato:
		_prato.rotation.y = _giro
	if _anel:
		_anel.rotation.y += delta * 0.6
	if _camera:
		_camera.position = CENTRO + Vector3(0.0, 0.18, _distancia)
		_camera.look_at(CENTRO + Vector3(0, -0.04, 0), Vector3.UP)
		# O Olho encara quem está olhando para ele.
		if _peca and is_instance_valid(_peca) and _camera.is_inside_tree():
			for vivas: PecasVivas in _peca.find_children("PecasVivas", "PecasVivas", true, false):
				vivas.olhar_para = _camera.global_position
