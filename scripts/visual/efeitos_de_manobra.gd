class_name EfeitosDeManobra
extends Node
## Efeito de cada classe de manobra (só visual e som: dano, área e atordoamento ficam no
## SistemaDeCombate). Ao concluir a manobra sai a onda do golpe; ao aterrissar sai o efeito da maior
## classe daquele voo:
##   1 poeira · 2 faíscas · 3 rachadura no chão · 4 imagem congela e raios ou fogo na cor do skatista ·
##   5 câmera lenta de vídeo de skate, nome em 3D, xerox e explosão · 6 EfeitosMalditos (na conclusão).
## Rachaduras e emissores de partículas são reaproveitados. O tempo do jogo sempre volta a 1: na pausa,
## na morte, na troca de cena e quando outro sistema assume a câmera lenta.

const ESCALA_LENTA := 0.3
const DURACAO_LENTA := 0.6
const VOLTA_DA_LENTA := 0.2
const INTERVALO_DA_LENTA := 10.0
const ESCALA_CONGELADA := 0.02
const DURACAO_CONGELADA := 0.06
const COR_DA_FORCA := Color(1.0, 0.95, 0.72)
const DURACAO_XEROX := 0.2
const DURACAO_RACHADURA := 4.0
const MAXIMO_RACHADURAS := 6
const MAXIMO_EMISSORES := 14
const TREMOR_POR_CLASSE := [0.06, 0.1, 0.18, 0.3, 0.5, 0.7]

var jogador: Jogador
## Tempo real até a próxima câmera lenta poder acontecer.
var recarga_da_lenta := 0.0
## Quantas câmeras lentas já saíram (testes).
var lentas := 0

var _pendente: DadosDaManobra = null
var _raio_pendente := 0.0
var _lenta := 0.0
var _congelada := 0.0
## Escala que este nó pôs em Engine.time_scale (1 = não está mandando no tempo).
var _escala := 1.0
var _rachaduras: Array[MeshInstance3D] = []
var _proxima_rachadura := 0
var _emissores: Array[CPUParticles3D] = []
var _proximo_emissor := 0
var _nome: MeshInstance3D
var _sombra_do_nome: MeshInstance3D
var _malhas_de_nome := {}
var _xerox: ColorRect
var _camada: CanvasLayer
var _tempo_xerox := 0.0

static var _malhas_de_rachadura: Array[ArrayMesh] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	jogador = get_parent() as Jogador
	jogador.skate.aterrissou.connect(func(_t, _v): _soltar_pendente())
	jogador.skate.grind_iniciado.connect(func(_m): _soltar_pendente())
	jogador.skate.caiu.connect(func(_m): _pendente = null)
	Eventos.jogador_morreu.connect(devolver_o_tempo)
	Eventos.pausa_alterada.connect(func(pausado: bool): if pausado: devolver_o_tempo())


func _exit_tree() -> void:
	devolver_o_tempo()


func _process(delta: float) -> void:
	if get_tree().paused:
		devolver_o_tempo()
		return
	var real := delta / maxf(Engine.time_scale, 0.01)
	recarga_da_lenta = maxf(recarga_da_lenta - real, 0.0)
	if _tempo_xerox > 0.0:
		_tempo_xerox -= real
		_camada.visible = _tempo_xerox > 0.0
	if _escala < 1.0 and not is_equal_approx(Engine.time_scale, _escala):
		# Outro sistema assumiu o tempo: não mexe mais nele.
		_escala = 1.0
		_lenta = 0.0
		_congelada = 0.0
	if _congelada > 0.0:
		_congelada -= real
		if _congelada <= 0.0:
			_mudar_tempo(1.0)
	elif _lenta > 0.0:
		_lenta -= real
		_mudar_tempo(1.0 if _lenta <= 0.0 else lerpf(1.0, ESCALA_LENTA, clampf(_lenta / VOLTA_DA_LENTA, 0.0, 1.0)))
	# A câmera desce depressa e volta com calma.
	var alvo := 1.0 if _lenta > 0.0 else 0.0
	jogador.camera.tomada = move_toward(jogador.camera.tomada, alvo, real / (0.12 if alvo > 0.0 else 0.35))


func _mudar_tempo(escala: float) -> void:
	_escala = escala
	Engine.time_scale = escala


## Solta a câmera lenta ou o congelamento agora (só se forem deste nó).
func devolver_o_tempo() -> void:
	if _escala < 1.0 and is_equal_approx(Engine.time_scale, _escala):
		Engine.time_scale = 1.0
	_escala = 1.0
	_lenta = 0.0
	_congelada = 0.0
	_tempo_xerox = 0.0
	if _camada:
		_camada.visible = false
	if is_instance_valid(jogador) and jogador.camera:
		jogador.camera.tomada = 0.0


# --- Conclusão e aterrissagem ------------------------------------------------------------------
## A manobra acabou de completar (o dano já saiu): onda do golpe, tremor e som.
func ao_concluir(manobra: DadosDaManobra, calculo: Dictionary, centro: Vector3, cor: Color) -> void:
	var classe := clampi(manobra.classe, 1, 6)
	var raio: float = calculo["raio"]
	# A Lendária usa onda rasteira e rápida: logo depois a câmera desce até quase o chão.
	var forca := jogador.atributos.forca
	if classe == 5:
		EfeitosVisuais.onda_de_impacto(centro, raio, cor, 0.24, 0.25)
	else:
		EfeitosVisuais.onda_de_impacto(centro, raio, cor.lerp(COR_DA_FORCA, forca * 0.45), 0.28 + classe * 0.05, (0.8 + classe * 0.3) * (1.0 + forca))
		_mostrar_forca(centro, raio, forca)
	Eventos.tremer_camera.emit(TREMOR_POR_CLASSE[classe - 1] + (0.12 if calculo["critico"] else 0.0))
	Audio.tocar("impacto" if classe <= 2 else "impacto_forte", -4.0 + minf(classe, 5.0), 0.08)
	if calculo["critico"]:
		Audio.tocar("critico", -2.0)
	if classe >= 6:
		EfeitosMalditos.soltar(manobra.id, _chao(centro), -jogador.camera.camera.global_basis.z)
		return
	if _pendente == null or classe >= _pendente.classe:
		_pendente = manobra
		_raio_pendente = raio
	if jogador.skate.estado != ControladorDoSkate.EstadoSkate.NO_AR:
		_soltar_pendente()


## Corrida forte aparece na tela: segundo anel por dentro, estilhaços do chão e pancada grave.
## Nada disso cobre os avisos: o anel some em 0,2 s e os estilhaços voam para cima.
func _mostrar_forca(centro: Vector3, raio: float, forca: float) -> void:
	if forca < 0.15:
		return
	Audio.tocar("impacto_grave", lerpf(-22.0, -5.0, forca), 0.06, lerpf(1.25, 0.85, forca))
	if forca > 0.4:
		EfeitosVisuais.onda_de_impacto(centro, raio * 0.65, COR_DA_FORCA, 0.2, 0.4 + forca)
	var quantidade := int(26.0 * forca * (0.4 if Configuracoes.reduzir_efeitos else 1.0))
	if quantidade > 0:
		_soltar(centro + Vector3(0, 0.2, 0), Color(0.2, 0.18, 0.18), quantidade, 4.0 + 5.0 * forca, 0.14, 0.7, 13.0, false, 40.0, raio * 0.35)


func _soltar_pendente() -> void:
	if _pendente == null:
		return
	var manobra := _pendente
	_pendente = null
	efeito_da_classe(manobra, jogador.global_position, _raio_pendente)


func efeito_da_classe(manobra: DadosDaManobra, centro: Vector3, raio: float) -> void:
	var cor := FuncoesAuxiliares.cor_viva_da_classe(manobra.classe)
	match manobra.classe:
		1:
			_poeira(centro, 8)
		2:
			_poeira(centro, 5)
			_faiscas(centro, cor, 16, 6.0)
		3:
			_poeira(centro, 10)
			_faiscas(centro, cor, 10, 7.0)
			_rachar(centro, raio * 0.42)
			Eventos.tremer_camera.emit(0.16)
		4:
			_rachar(centro, raio * 0.42)
			_do_skatista(centro, raio)
			Audio.tocar("impacto_grave", -2.0, 0.04)
			if Configuracoes.reduzir_efeitos:
				_brilho(centro, cor, raio)
			else:
				_congelar()
		5:
			_rachar(centro, raio * 0.55)
			_do_skatista(centro, raio)
			_explodir(centro, raio, cor)
			Audio.tocar("impacto_grave", 0.0, 0.0, 0.85)
			_nome_no_mundo(manobra, centro)
			if Configuracoes.reduzir_efeitos:
				_brilho(centro, cor, raio)
			else:
				_passar_xerox()
				_camera_lenta()


# --- Tempo e tela ---------------------------------------------------------------------------------
func _congelar() -> void:
	if Engine.time_scale > 0.99:
		_congelada = DURACAO_CONGELADA
		_mudar_tempo(ESCALA_CONGELADA)


## Uma vez a cada INTERVALO_DA_LENTA segundos; fora disso a Lendária sai em velocidade normal.
func _camera_lenta() -> bool:
	if recarga_da_lenta > 0.0 or Engine.time_scale < 0.99:
		return false
	recarga_da_lenta = INTERVALO_DA_LENTA
	lentas += 1
	_lenta = DURACAO_LENTA
	_mudar_tempo(ESCALA_LENTA)
	return true


func _passar_xerox() -> void:
	if _camada == null:
		_camada = CanvasLayer.new()
		_camada.name = "Xerox"
		_camada.layer = 0  # Acima do mundo, abaixo do HUD.
		_xerox = ColorRect.new()
		_xerox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_xerox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var material := ShaderMaterial.new()
		material.shader = load("res://recursos/shaders/tela_em_xerox.gdshader")
		_xerox.material = material
		_camada.add_child(_xerox)
		add_child(_camada)
	_tempo_xerox = DURACAO_XEROX
	_camada.visible = true


func _brilho(centro: Vector3, cor: Color, raio: float) -> void:
	EfeitosVisuais.luz_rapida(centro + Vector3(0, 1.4, 0), cor, raio * 1.8, 0.35)


# --- Peças reaproveitadas -------------------------------------------------------------------------
func _emissor() -> CPUParticles3D:
	if _emissores.size() < MAXIMO_EMISSORES:
		var novo := CPUParticles3D.new()
		novo.one_shot = true
		novo.emitting = false
		novo.explosiveness = 0.95
		novo.damping_min = 1.0
		novo.damping_max = 3.0
		novo.scale_amount_min = 0.6
		novo.scale_amount_max = 1.3
		novo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		novo.top_level = true
		var rampa := Gradient.new()
		rampa.set_color(0, Color.WHITE)
		rampa.set_color(1, Color(1, 1, 1, 0))
		novo.color_ramp = rampa
		add_child(novo)
		_emissores.append(novo)
		return novo
	_proximo_emissor = (_proximo_emissor + 1) % _emissores.size()
	return _emissores[_proximo_emissor]


func _soltar(posicao: Vector3, cor: Color, quantidade: int, rapidez: float, tamanho: float, duracao: float,
		gravidade: float, aditivo: bool, abertura := 180.0, anel := 0.0) -> void:
	var e := _emissor()
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING if anel > 0.0 else CPUParticles3D.EMISSION_SHAPE_POINT
	e.emission_ring_axis = Vector3.UP
	e.emission_ring_radius = anel
	e.emission_ring_inner_radius = anel * 0.8
	e.emission_ring_height = 0.1
	e.amount = quantidade
	e.lifetime = duracao
	e.mesh = Materiais.malha_particula(tamanho, aditivo)
	e.direction = Vector3.UP
	e.spread = abertura
	e.initial_velocity_min = rapidez * 0.4
	e.initial_velocity_max = rapidez
	e.gravity = Vector3(0, -gravidade, 0)
	e.color = cor
	e.global_position = posicao
	e.restart()


func _poeira(centro: Vector3, quantidade: int) -> void:
	_soltar(centro + Vector3(0, 0.1, 0), Color(0.55, 0.5, 0.45, 0.7), quantidade, 2.6, 0.3, 0.6, 1.0, false)


func _faiscas(centro: Vector3, cor: Color, quantidade: int, rapidez: float) -> void:
	_soltar(centro + Vector3(0, 0.25, 0), cor, quantidade, rapidez, 0.09, 0.45, 12.0, true, 80.0)


## Explosão que abre em anel em volta do skatista: ele continua visível na câmera lenta.
func _explodir(centro: Vector3, raio: float, cor: Color) -> void:
	# Baixa e curta: a tomada põe a câmera a 3 m, e a onda não pode passar por cima da lente.
	EfeitosVisuais.onda_de_impacto(centro, minf(raio * 0.5, 2.4), cor, 0.4, 0.3)
	_soltar(centro + Vector3(0, 0.2, 0), cor, 30, 6.0, 0.16, 0.8, 7.0, true, 35.0, 2.2)
	# Lascas do chão.
	_soltar(centro + Vector3(0, 0.2, 0), Color(0.16, 0.14, 0.15), 26, 8.0, 0.2, 0.9, 13.0, false, 30.0, 1.8)


## Raios (skatista de cor fria) ou fogo (cor quente), sempre na cor dele.
func _do_skatista(centro: Vector3, raio: float) -> void:
	var cor := cor_do_skatista()
	if cor.r > cor.b:
		# Labaredas num anel em volta dos pés.
		_soltar(centro + Vector3(0, 0.1, 0), cor, 44, 3.4, 0.26, 0.6, -5.0, false, 18.0, raio * 0.3)
		_soltar(centro + Vector3(0, 0.1, 0), cor.lightened(0.45), 26, 4.6, 0.12, 0.45, -3.0, true, 12.0, raio * 0.3)
	else:
		var n := 7
		for i in n:
			var angulo := TAU * i / n + randf_range(-0.2, 0.2)
			var ponta := centro + Vector3(cos(angulo) * raio * 0.75, 0.2, sin(angulo) * raio * 0.75)
			EfeitosVisuais.raio_eletrico(centro + Vector3(0, 1.0, 0), ponta, cor.lightened(0.2))
	EfeitosVisuais.luz_rapida(centro + Vector3(0, 1.5, 0), cor, raio * 0.9, 0.25)


func cor_do_skatista() -> Color:
	return jogador.dados_personagem.cor_destaque if jogador.dados_personagem else Constantes.COR_LARANJA


func _rachar(centro: Vector3, raio: float) -> void:
	if not jogador.is_on_floor():
		return  # Em cima do corrimão não há chão para rachar.
	var r: MeshInstance3D
	if _rachaduras.size() < MAXIMO_RACHADURAS:
		r = MeshInstance3D.new()
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.top_level = true
		add_child(r)
		_rachaduras.append(r)
	else:
		_proxima_rachadura = (_proxima_rachadura + 1) % _rachaduras.size()
		r = _rachaduras[_proxima_rachadura]
	r.mesh = _malha_de_rachadura(randi() % 3)
	var normal := jogador.get_floor_normal()
	var frente := normal.cross(Vector3.RIGHT if absf(normal.x) < 0.9 else Vector3.FORWARD).normalized()
	r.global_transform = Transform3D(Basis(normal.cross(frente), normal, frente).rotated(normal, randf() * TAU), centro + normal * 0.03)
	r.visible = true
	r.transparency = 0.0
	if r.has_meta("tween"):
		(r.get_meta("tween") as Tween).kill()
	r.scale = Vector3(raio * 0.25, 1.0, raio * 0.25)
	var t := r.create_tween()
	r.set_meta("tween", t)
	t.tween_property(r, "scale", Vector3(raio, 1.0, raio), 0.1).set_ease(Tween.EASE_OUT)
	t.tween_interval(DURACAO_RACHADURA - 1.2)
	t.tween_property(r, "transparency", 1.0, 1.1)
	t.tween_callback(r.hide)


## Rachadura de raio 1 no plano XZ: galhos em zigue-zague que afinam.
static func _malha_de_rachadura(qual: int) -> ArrayMesh:
	if _malhas_de_rachadura.is_empty():
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		for semente in 3:
			var sorte := RandomNumberGenerator.new()
			sorte.seed = 40 + semente
			var m := MalhaLowPoly.new()
			var galhos := 7
			for g in galhos:
				var angulo := TAU * g / galhos + sorte.randf_range(-0.25, 0.25)
				var ponto := Vector3.ZERO
				var alcance := sorte.randf_range(0.7, 1.0)
				var largura := 0.07
				for passo in 4:
					angulo += sorte.randf_range(-0.55, 0.55)
					var novo := ponto + Vector3(cos(angulo), 0, sin(angulo)) * alcance * 0.27
					var fina := largura * 0.62
					# Borda lascada clara por baixo e o buraco escuro por cima.
					_faixa(m, ponto, novo, largura * 1.9, fina * 1.9, Color(0.62, 0.58, 0.54), 0.0)
					_faixa(m, ponto, novo, largura, fina, Color(0.03, 0.02, 0.03), 0.012)
					if passo == 1:
						var desvio := angulo + (0.9 if sorte.randf() < 0.5 else -0.9)
						_faixa(m, novo, novo + Vector3(cos(desvio), 0, sin(desvio)) * alcance * 0.24, fina, 0.0, Color(0.03, 0.02, 0.03), 0.012)
					ponto = novo
					largura = fina
			_malhas_de_rachadura.append(m.construir(material))
	return _malhas_de_rachadura[qual]


static func _faixa(m: MalhaLowPoly, a: Vector3, b: Vector3, la: float, lb: float, cor: Color, altura: float) -> void:
	var sobe := Vector3(0, altura, 0)
	var lado := (b - a).cross(Vector3.UP).normalized()
	m.quad(a - lado * la * 0.5 + sobe, b - lado * lb * 0.5 + sobe, b + lado * lb * 0.5 + sobe, a + lado * la * 0.5 + sobe, cor, Vector3.UP)


## Nome da manobra em letras 3D de pé no chão, viradas para a câmera.
func _nome_no_mundo(manobra: DadosDaManobra, centro: Vector3) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if _nome == null:
		_nome = MeshInstance3D.new()
		_nome.top_level = true
		_nome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_nome)
		_sombra_do_nome = MeshInstance3D.new()
		_sombra_do_nome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_sombra_do_nome.position = Vector3(0.05, -0.06, -0.12)
		_nome.add_child(_sombra_do_nome)
	if not _malhas_de_nome.has(manobra.id):
		var texto := TextMesh.new()
		texto.text = manobra.nome.to_upper()
		texto.font = TemaDaInterface.fonte_titulo()
		texto.font_size = 48
		texto.pixel_size = 0.014
		texto.depth = 0.14
		texto.curve_step = 6.0
		texto.material = Materiais.brilhante(Constantes.COR_PAPEL, 0.1)
		_malhas_de_nome[manobra.id] = texto
	_nome.mesh = _malhas_de_nome[manobra.id]
	_sombra_do_nome.mesh = _malhas_de_nome[manobra.id]
	_sombra_do_nome.material_override = Materiais.brilhante(FuncoesAuxiliares.cor_da_classe(manobra.classe).darkened(0.35), 0.1)
	var olhar := FuncoesAuxiliares.achatar(centro - jogador.camera.camera.global_position).normalized()
	if olhar == Vector3.ZERO:
		olhar = jogador.direcao_frente()
	# Atrás do skatista e acima da cabeça: aparece sem cobrir o corpo.
	_nome.global_transform = Transform3D(Basis.looking_at(olhar, Vector3.UP), centro + olhar * 2.6 + Vector3(0, 3.3, 0))
	_nome.visible = true
	_nome.scale = Vector3.ONE * 0.2
	if _nome.has_meta("tween"):
		(_nome.get_meta("tween") as Tween).kill()
	var t := _nome.create_tween()
	_nome.set_meta("tween", t)
	t.tween_property(_nome, "scale", Vector3.ONE, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.55)
	t.tween_property(_nome, "scale", Vector3(1.1, 0.01, 1.0), 0.12).set_ease(Tween.EASE_IN)
	t.tween_callback(_nome.hide)


## Ponto do chão embaixo de `ponto` (as Malditas completam no ar).
func _chao(ponto: Vector3) -> Vector3:
	var consulta := PhysicsRayQueryParameters3D.create(ponto + Vector3(0, 0.5, 0), ponto - Vector3(0, 14, 0), Constantes.CAMADA_MUNDO)
	var batida := jogador.get_world_3d().direct_space_state.intersect_ray(consulta)
	return batida["position"] if batida else ponto
