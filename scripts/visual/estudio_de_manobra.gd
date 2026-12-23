class_name EstudioDeManobra
extends SubViewport
## O que passa na telinha da filmadora: uma cena 3D de verdade, com mundo próprio, em que o skatista
## atual e o shape equipado fazem o movimento escolhido. As poses vêm do BonecoNoSkate (as mesmas do
## jogo). Tudo é função do relógio do ciclo: velocidade normal → câmera lenta → repete.
## Funciona com o jogo pausado e some inteiro com queue_free().

const TAMANHO := Vector2i(480, 300)
const VELOCIDADE := 4.4
const LENTA := 0.28
const DURACAO_DO_AR := 0.72
const ALTURA_DO_TRILHO := 0.5
const TEMPO_DE_GRIND := 1.0
const INTERVALO_DAS_TECLAS := 0.13
const TEMPO_APERTADA := 0.16
## O combo sem sequência fixa (Sexta-Feira 13) mostra esta fila repetida.
const FILA_LIVRE := ["kickflip", "pop_shove_it", "heelflip", "ollie_180"]

var ficha: FichaDeMovimento
## Skate filmado (vazio = o equipado). A Garagem põe aqui a peça que está sendo olhada.
var pecas: Dictionary = {}
## Cada passo: {"tipo", "recurso", "ini", "fim", "sai", "pousa", "altura", "teclas": [[token, tempo]...]}.
var passos: Array[Dictionary] = []
var relogio := 0.0
var duracao := 0.0
var lento := false
## Quantos ciclos já terminaram (testes e chiado da troca).
var ciclos := 0

var _inicio_lento := 0.0
var _mundo: Node3D
var _boneco: BonecoNoSkate
var _camera: Camera3D
var _zumbis: Array[Dictionary] = []
var _eventos: Array[Array] = []
var _proximo_evento := 0
var _golpe_tocado := false
var _influencia := 1.0


func _init() -> void:
	name = "EstudioDeManobra"
	size = TAMANHO
	own_world_3d = true
	gui_disable_input = true
	msaa_3d = Viewport.MSAA_DISABLED
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS


## Monta a cena da ficha. Chame com o estúdio já na árvore.
func filmar(nova: FichaDeMovimento) -> void:
	ficha = nova
	_mundo = Node3D.new()
	_mundo.name = "Mundo"
	add_child(_mundo)
	EfeitosVisuais.destino = _mundo
	_montar_passos()
	_montar_cenario()
	var dados := BancoDeDados.personagem(StringName(Salvamento._personagem_em_jogo()))
	_boneco = BonecoNoSkate.new()
	_mundo.add_child(_boneco)
	_boneco.montar(dados.aparencia_completa(), dados.ajuste_postura, ConstrutorDeSkate.pecas_equipadas() if pecas.is_empty() else pecas)
	if ficha.tipo == "golpe":
		_boneco.shape_nas_costas()
	if ficha.bloqueado:
		_virar_silhueta(_boneco)
	_montar_zumbis()
	_montar_eventos()
	_recomecar()


func _exit_tree() -> void:
	if EfeitosVisuais.destino == _mundo:
		EfeitosVisuais.destino = null


func _virar_silhueta(no: Node) -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/silhueta_xerox.gdshader")
	for filho in no.find_children("*", "GeometryInstance3D", true, false):
		(filho as GeometryInstance3D).material_override = material
	_boneco.fita.visible = false
	_boneco.fita.set_process(false)
	if _boneco.rastro:
		_boneco.rastro.visible = false
		_boneco.rastro.process_mode = Node.PROCESS_MODE_DISABLED


# --- Roteiro do ciclo ------------------------------------------------------------------------------
func _montar_passos() -> void:
	var t := 0.0
	match ficha.tipo:
		"golpe":
			t = _teclas_antes(ficha.tokens.size()) + 0.25
			var g := ficha.recurso as DadosDoGolpe
			passos.append({"tipo": "golpe", "recurso": g, "ini": t, "fim": t + g.duracao, "teclas": _teclas(g.sequencia, t)})
			duracao = t + g.duracao + 0.7
			return
		"manobra":
			t = _passo_da_manobra(ficha.recurso as DadosDaManobra, 0.45)
		"combo":
			t = 0.45
			for m in _manobras_do_combo(ficha.recurso as DadosDoComboEspecial):
				t = _passo_da_manobra(m, t) + 0.05
	_inicio_lento = maxf(float(passos[-1]["ini"]) - 0.55, 0.0) if passos.size() > 1 else 0.0
	duracao = t + 0.7


static func _manobras_do_combo(c: DadosDoComboEspecial) -> Array[DadosDaManobra]:
	var lista: Array[DadosDaManobra] = []
	for id in c.sequencia:
		lista.append(BancoDeDados.manobra(StringName(id)))
	while lista.size() < c.contagem_minima:
		lista.append(BancoDeDados.manobra(StringName(FILA_LIVRE[lista.size() % FILA_LIVRE.size()])))
	return lista


static func _teclas_antes(n: int) -> float:
	return n * INTERVALO_DAS_TECLAS


## Põe a manobra no roteiro a partir de `t` e devolve quando ela acaba (já no chão).
func _passo_da_manobra(m: DadosDaManobra, t: float) -> float:
	var passo := {"recurso": m, "ini": 0.0, "fim": 0.0, "sai": 0.0, "pousa": 0.0, "altura": 0.0}
	var tokens := PackedStringArray(["P"]) if m.tipo == DadosDaManobra.Tipo.OLLIE else m.sequencia
	var n := tokens.size()
	match m.tipo:
		DadosDaManobra.Tipo.SOLO:
			passo["tipo"] = "manual"
			passo["ini"] = t + _teclas_antes(n)
			passo["fim"] = passo["ini"] + 1.2
			passo["teclas"] = _teclas(tokens, passo["ini"])
		DadosDaManobra.Tipo.GRIND:
			passo["tipo"] = "grind"
			passo["sai"] = t + maxf(_teclas_antes(n) - 0.2, 0.05)
			passo["ini"] = passo["sai"] + 0.34
			passo["fim"] = passo["ini"] + TEMPO_DE_GRIND
			passo["pousa"] = passo["fim"] + 0.36
			passo["teclas"] = _teclas(tokens, passo["ini"] - 0.06)
			passos.append(passo)
			return passo["pousa"]
		_:
			passo["tipo"] = "aerea"
			# Mista: o primeiro botão tira do chão e o resto entra no ar.
			var no_chao := m.primeiro_botao() + 1 if m.eh_mista() else n
			var no_ar := n - no_chao
			passo["sai"] = t + _teclas_antes(no_chao)
			var teclas := _teclas(tokens.slice(0, no_chao), passo["sai"])
			var passo_no_ar := 0.075
			for i in no_ar:
				teclas.append([tokens[no_chao + i], passo["sai"] + (i + 1) * passo_no_ar])
			passo["teclas"] = teclas
			passo["ini"] = passo["sai"] + 0.04 + no_ar * passo_no_ar * 0.5
			var giro := m.duracao if m.tipo == DadosDaManobra.Tipo.AEREA else DURACAO_DO_AR - 0.1
			passo["fim"] = passo["ini"] + giro
			passo["pousa"] = maxf(passo["fim"] + 0.05, passo["sai"] + DURACAO_DO_AR)
			passo["altura"] = 0.95 + 0.12 * m.classe
			passos.append(passo)
			return passo["pousa"]
	passos.append(passo)
	return passo["fim"]


## A última tecla cai em `fim`; as outras vêm antes, no ritmo de quem digita.
static func _teclas(tokens: PackedStringArray, fim: float) -> Array:
	var lista := []
	for i in tokens.size():
		lista.append([tokens[i], fim - (tokens.size() - 1 - i) * INTERVALO_DAS_TECLAS])
	return lista


## Passo que está valendo (o das teclas mostradas embaixo da telinha).
func passo_atual() -> int:
	for i in passos.size():
		var fim: float = maxf(float(passos[i].get("pousa", 0.0)), float(passos[i]["fim"]))
		if relogio <= fim + 0.05:
			return i
	return passos.size() - 1


## Estado da tecla `i` do passo atual: 0 = ainda não, 1 = apertando agora, 2 = já foi.
func estado_da_tecla(i: int) -> int:
	var teclas: Array = passos[passo_atual()]["teclas"]
	if i >= teclas.size() or relogio < float(teclas[i][1]):
		return 0
	return 1 if relogio < float(teclas[i][1]) + TEMPO_APERTADA else 2


# --- Cenário -----------------------------------------------------------------------------------------
func _z(t: float) -> float:
	return 0.0 if ficha.tipo == "golpe" else t * VELOCIDADE


func _montar_cenario() -> void:
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.34, 0.3, 0.42)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.7, 0.82)
	env.ambient_light_energy = 0.75
	ambiente.environment = env
	_mundo.add_child(ambiente)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48, 62, 0)
	sol.light_color = Color(1.0, 0.86, 0.66)
	sol.light_energy = 1.25
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 18.0
	_mundo.add_child(sol)
	var m := MalhaLowPoly.new()
	var fim := _z(duracao) + 14.0
	var concreto := Color(0.58, 0.56, 0.54)
	var i := 0
	var z := -12.0
	while z < fim:
		var tom := concreto.darkened([0.0, 0.06, 0.03, 0.09][i % 4])
		for x: float in [-6.0, -2.0, 2.0, 6.0]:
			m.caixa(Vector3(x, -0.1, z), Vector3(3.95, 0.2, 2.95), tom.darkened(0.04 if (i + int(x)) % 3 == 0 else 0.0))
		# Muro de tijolo pintado no fundo, com uma faixa de cartaz de vez em quando.
		m.caixa(Vector3(-6.2, 1.1, z), Vector3(0.3, 2.2, 2.96), Color(0.5, 0.27, 0.22).darkened([0.0, 0.1, 0.05][i % 3]))
		if i % 3 == 1:
			m.caixa(Vector3(-6.0, 1.2, z), Vector3(0.06, 1.1, 1.7), [Color(0.92, 0.82, 0.3), Color(0.35, 0.7, 0.62), Color(0.88, 0.86, 0.78)][i % 9 / 3], Vector3(4, 0, 0))
		z += 3.0
		i += 1
	# Rampinha e caixote: dão escala e movimento atrás do skatista.
	z = -4.0
	while z < fim:
		m.prisma(PackedVector2Array([Vector2(-1.1, 0), Vector2(1.1, 0), Vector2(1.1, 0.7)]), 1.8, Color(0.62, 0.45, 0.28), Transform3D(Basis.from_euler(Vector3(0, PI * 0.5, 0)), Vector3(-4.2, 0, z)))
		m.caixa(Vector3(-3.9, 0.22, z + 5.2), Vector3(0.7, 0.44, 0.7), Color(0.72, 0.28, 0.2), Vector3(0, 18, 0))
		z += 10.0
	for passo in passos:
		if passo["tipo"] == "grind":
			_trilho(m, _z(float(passo["ini"])) - 0.35, _z(float(passo["fim"])) + 0.35)
	var chao := MeshInstance3D.new()
	chao.mesh = m.construir(Materiais.cenario())
	_mundo.add_child(chao)
	_camera = Camera3D.new()
	_camera.fov = 68.0
	_mundo.add_child(_camera)
	_camera.make_current()


func _trilho(m: MalhaLowPoly, de: float, ate: float) -> void:
	var ferro := Color(0.85, 0.7, 0.15)
	m.viga(Vector3(0, ALTURA_DO_TRILHO - 0.04, de), Vector3(0, ALTURA_DO_TRILHO - 0.04, ate), Vector2(0.08, 0.08), ferro)
	var n := maxi(int((ate - de) / 1.6), 1)
	for i in n + 1:
		var z := lerpf(de + 0.2, ate - 0.2, float(i) / n)
		m.caixa(Vector3(0, ALTURA_DO_TRILHO * 0.5 - 0.04, z), Vector3(0.07, ALTURA_DO_TRILHO - 0.08, 0.07), ferro.darkened(0.25))


func _montar_zumbis() -> void:
	var lugares: Array[Vector3] = []
	if ficha.tipo == "golpe":
		var g := ficha.recurso as DadosDoGolpe
		var perto := minf(g.alcance * 0.5, 1.15) + g.impulso * 0.06
		lugares.append(Vector3(0, 0, perto))
		if g.em_area:
			lugares.append(Vector3(-1.2, 0, -0.5))
			lugares.append(Vector3(0.5, 0, -1.5))
	elif ficha.tipo == "combo" or (ficha.recurso as DadosDaManobra).eh_maldita():
		var z := _z(float(passos[-1]["fim"]))
		lugares = [Vector3(-1.6, 0, z + 1.7), Vector3(0.3, 0, z + 2.6), Vector3(-2.2, 0, z - 0.6)]
	for i in lugares.size():
		var dados: DadosDoInimigo = load("res://dados/inimigos/comum.tres")
		var zumbi := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(dados, false, i), true, true)
		_mundo.add_child(zumbi)
		var centro := Vector3(0, 0, _z(float(passos[-1]["fim"])))
		_zumbis.append({"modelo": zumbi, "lugar": lugares[i], "fuga": FuncoesAuxiliares.achatar(lugares[i] - centro).normalized()})


# --- Efeitos ----------------------------------------------------------------------------------------
func _montar_eventos() -> void:
	for i in passos.size():
		var passo := passos[i]
		if passo["tipo"] == "golpe":
			var g := passo["recurso"] as DadosDoGolpe
			_eventos.append([float(passo["ini"]) + g.duracao * g.momento_impacto, _impacto_do_golpe.bind(g)])
			continue
		_eventos.append([float(passo["fim"]), _concluir.bind(passo, i == passos.size() - 1)])
		if float(passo["pousa"]) > 0.0:
			_eventos.append([float(passo["pousa"]), _poeira])
	_eventos.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])


func _poeira() -> void:
	EfeitosVisuais.poeira(_boneco.global_position, 8)


func _impacto_do_golpe(g: DadosDoGolpe) -> void:
	var cor := FuncoesAuxiliares.cor_viva_da_classe(g.classe)
	var ponto := Vector3(0, 1.1, minf(g.alcance * 0.5, 1.2))
	EfeitosVisuais.faiscas(ponto, cor, 12)
	EfeitosVisuais.sangue(ponto, 0.6)
	if g.em_area or g.classe >= 4:
		EfeitosVisuais.onda_de_impacto(Vector3.ZERO, g.alcance, cor, 0.3, 0.8)
	Audio.tocar("impacto" if g.classe < 3 else "impacto_forte", -10.0)


func _concluir(passo: Dictionary, ultimo: bool) -> void:
	var m := passo["recurso"] as DadosDaManobra
	var centro := Vector3(0, 0, _boneco.position.z)
	if ultimo and ficha.tipo == "combo":
		_efeito_do_combo(ficha.recurso as DadosDoComboEspecial, centro)
	elif m.eh_maldita():
		EfeitosMalditos.soltar(m.id, centro, Vector3(-1, 0, 0.25))
	elif passo["tipo"] == "aerea":
		EfeitosVisuais.onda_de_impacto(centro, 1.2 + m.classe * 0.45, FuncoesAuxiliares.cor_viva_da_classe(m.classe), 0.3, 0.5)
		if m.classe >= 5:
			EfeitosVisuais.explosao(centro + Vector3(-1.5, 0, 0), 2.0, FuncoesAuxiliares.cor_viva_da_classe(m.classe))
		Audio.tocar("impacto", -14.0)


func _efeito_do_combo(c: DadosDoComboEspecial, centro: Vector3) -> void:
	EfeitosVisuais.explosao(centro, 2.6, c.cor)
	Audio.tocar("combo_especial", -10.0, 0.0)
	match c.efeito:
		"fogo":
			EfeitosVisuais.particulas(centro + Vector3(0, 0.4, 0), Color(1.0, 0.5, 0.1), 40, 7.0, 0.3, 0.9, -3.0, true)
		"raio":
			for z in _zumbis:
				EfeitosVisuais.raio_eletrico(centro + Vector3(0, 1.0, 0), (z["lugar"] as Vector3) + Vector3(0, 1.1, 0), c.cor)
		"toxico", "furacao":
			for i in 10:
				var a := i * TAU / 10.0
				EfeitosVisuais.particulas(centro + Vector3(cos(a), 0.2 + i * 0.16, sin(a)) * Vector3(1.6, 1.0, 1.6), c.cor, 6, 2.0, 0.3, 1.0, -2.0, false)


# --- Relógio e poses -----------------------------------------------------------------------------------
func _recomecar() -> void:
	relogio = _inicio_lento if lento else 0.0
	_proximo_evento = 0
	while _proximo_evento < _eventos.size() and float(_eventos[_proximo_evento][0]) < relogio:
		_proximo_evento += 1
	_golpe_tocado = false
	_boneco.fita.limpar()
	if _boneco.rastro:
		_boneco.rastro.limpar()
	if ficha.tipo == "golpe":
		_influencia = 0.0
		_boneco.rig.definir_influencia_pose(0.0)
		if (ficha.recurso as DadosDoGolpe).com_shape:
			_boneco.shape_nas_costas()
	_posar(0.0, true)


func _process(delta: float) -> void:
	if _boneco == null:
		return
	avancar(delta)


func avancar(delta: float) -> void:
	var passo := delta * (LENTA if lento else 1.0)
	relogio += passo
	if relogio >= duracao:
		lento = not lento
		ciclos += 1
		_recomecar()
		return
	while _proximo_evento < _eventos.size() and relogio >= float(_eventos[_proximo_evento][0]):
		(_eventos[_proximo_evento][1] as Callable).call()
		_proximo_evento += 1
	_posar(passo, false)


func _posar(delta: float, imediato: bool) -> void:
	if ficha.tipo == "golpe":
		_posar_golpe(delta)
	else:
		_posar_skate(delta, imediato)
	_mover_zumbis()
	_mover_camera(delta, imediato)


func _posar_skate(delta: float, imediato: bool) -> void:
	var b := _boneco
	var pose := b.pose_base()
	b.rot_raiz = PI * 0.5
	b.position = Vector3(0, 0, _z(relogio))
	b.fita.ligada = false
	# Cada 180 já pousado deixa o skatista de fakie (como no jogo).
	var virado := 0.0
	var ativo: Dictionary = {}
	for p in passos:
		if relogio >= float(p["fim"]) and p["tipo"] == "aerea":
			virado += (p["recurso"] as DadosDaManobra).rotacao_corpo
		var de: float = p["sai"] if float(p["sai"]) > 0.0 else p["ini"]
		if relogio >= de and relogio < maxf(float(p["pousa"]), float(p["fim"])):
			ativo = p
	b.rotation.y = deg_to_rad(fmod(virado, 360.0))
	var pos := Vector3(0, BonecoNoSkate.ALTURA_PIVO, 0)
	var rot := Vector3.ZERO
	if ativo.is_empty():
		b.giro_corpo.rotation = Vector3.ZERO
		b.pes_no_shape(pose, 0.86)
	else:
		var m := ativo["recurso"] as DadosDaManobra
		b.fita.ligada = not ficha.bloqueado
		b.fita.cor = m.cor_da_familia()
		match ativo["tipo"]:
			"aerea":
				var s := inverse_lerp(float(ativo["sai"]), float(ativo["pousa"]), relogio)
				b.position.y = float(ativo["altura"]) * 4.0 * s * (1.0 - s)
				var p := inverse_lerp(float(ativo["ini"]), float(ativo["fim"]), relogio)
				if p >= 0.0 and p < 1.0 and m.tipo == DadosDaManobra.Tipo.AEREA:
					b.posar_aerea(pose, m, p, m.rotacao_prancha * m.giro_da_prancha_em(p), m.rotacao_corpo * m.giro_do_corpo_em(p))
					_aplicar(pose, delta, imediato)
					return
				b.giro_corpo.rotation = Vector3.ZERO
				pos.y += BonecoNoSkate.SUBIDA_NO_AR * sin(clampf(s, 0.0, 1.0) * PI)
				b.pose_de_voo(pose)
			_:
				var fim: float = ativo["fim"]
				if ativo["tipo"] == "grind":
					var subida := ALTURA_DO_TRILHO
					if relogio < float(ativo["ini"]):
						var s := inverse_lerp(float(ativo["sai"]), float(ativo["ini"]), relogio)
						b.position.y = subida * s + 1.1 * s * (1.0 - s)
					elif relogio < fim:
						b.position.y = subida
					else:
						var s := inverse_lerp(fim, float(ativo["pousa"]), relogio)
						b.position.y = subida * (1.0 - s) + 1.1 * s * (1.0 - s)
				if relogio >= float(ativo["ini"]) - 0.08 and relogio < fim:
					var alvos := b.posar_continua(pose, m)
					pos = alvos["pos"]
					rot = alvos["rot"]
				else:
					b.pose_de_voo(pose)
	var fator := 1.0 if imediato else 1.0 - exp(-20.0 * delta)
	b.pivo_skate.position = b.pivo_skate.position.lerp(pos, fator)
	b.pivo_skate.rotation = b.pivo_skate.rotation.lerp(rot, fator) if b.pivo_skate.rotation.length() < 4.0 else rot
	# Depois de girar, o shape para na posição certa (180 = o mesmo shape, ponta com ponta).
	if ativo.is_empty() or ativo["tipo"] == "aerea":
		b.pivo_skate.rotation = Vector3.ZERO
	_aplicar(pose, delta, imediato)


func _aplicar(pose: Dictionary, delta: float, imediato: bool) -> void:
	var rig := _boneco.rig
	if imediato:
		rig.raiz.rotation.y = _boneco.rot_raiz
		rig.aplicar_imediato(pose)
		return
	rig.raiz.rotation.y = lerp_angle(rig.raiz.rotation.y, _boneco.rot_raiz, 1.0 - exp(-12.0 * delta))
	# A suavidade do rig usa o tempo real: em câmera lenta ela afrouxa na mesma proporção.
	rig.aplicar(pose, _boneco.suavidade * (LENTA if lento else 1.0), delta)


func _posar_golpe(delta: float) -> void:
	var passo := passos[0]
	var g := passo["recurso"] as DadosDoGolpe
	var rig := _boneco.rig
	var ritmo := LENTA if lento else 1.0
	rig.raiz.rotation.y = 0.0
	var t := inverse_lerp(float(passo["ini"]), float(passo["fim"]), relogio)
	_boneco.position.z = g.impulso * 0.06 * smoothstep(0.0, 0.6, t)
	if t < 0.0:
		rig.tocar(&"parado", 0.2, ritmo)
		return
	if not _golpe_tocado:
		_golpe_tocado = true
		if g.com_shape:
			_boneco.shape_na_mao()
		if g.clipe != &"":
			rig.tocar(g.clipe, 0.06, g.velocidade_clipe * ritmo, true)
	var alvo := 0.0
	if t < 1.0 and g.pose != "":
		rig.aplicar(LutaAPe.pose_do_golpe(t, g.pose), 22.0 * ritmo, delta)
		alvo = sin(t * PI) * 0.9 + 0.1
	_influencia = move_toward(_influencia, alvo, 14.0 * delta)
	rig.definir_influencia_pose(_influencia)
	if t >= 1.0:
		if g.com_shape and _boneco.skate_modelo.get_parent() == rig.anexo("hand_r"):
			_boneco.shape_nas_costas()
		rig.tocar(&"parado", 0.2, ritmo)


## Zumbi de treino: apanha, voa na direção do golpe, cai e volta no ciclo seguinte.
func _mover_zumbis() -> void:
	if _zumbis.is_empty():
		return
	var passo := passos[-1]
	var impacto: float = passo["fim"]
	var forca := 1.6
	var salto := 1.0
	if passo["tipo"] == "golpe":
		var g := passo["recurso"] as DadosDoGolpe
		impacto = float(passo["ini"]) + g.duracao * g.momento_impacto
		forca = 0.5 + g.repulsao * 0.09
		salto = 0.12 + g.lancamento * 0.4
	var t := relogio - impacto
	for z in _zumbis:
		var modelo: ModeloHumanoide = z["modelo"]
		var fuga: Vector3 = z["fuga"]
		if fuga == Vector3.ZERO:
			fuga = Vector3(0, 0, 1)
		var k := clampf(t / 0.55, 0.0, 1.0)
		modelo.position = (z["lugar"] as Vector3) + fuga * forca * k * (2.0 - k) + Vector3(0, salto * 4.0 * k * (1.0 - k) + 0.12 * k, 0)
		modelo.rotation = Vector3(0, atan2(-fuga.x, -fuga.z), 0)
		modelo.rotate_object_local(Vector3.RIGHT, deg_to_rad(-88.0) * smoothstep(0.0, 1.0, k))
		modelo.tocar(&"zumbi_parado" if t < 0.0 else &"dano_forte", 0.1, 0.25 if lento else 1.0)


## Quem filma vai do lado, baixinho, com a mão um pouco trêmula.
func _mover_camera(delta: float, imediato: bool) -> void:
	var alvo := _boneco.position
	var mao := Vector3(sin(relogio * 5.3) * 0.02, sin(relogio * 7.1) * 0.025, 0)
	var lugar := Vector3(2.5, 0.62 + alvo.y * 0.3, alvo.z + 1.4)
	var olhar := Vector3(0, 0.88 + alvo.y * 0.8, alvo.z + 0.12)
	if ficha.tipo == "golpe":
		lugar = Vector3(2.7, 1.0, 0.25)
		olhar = Vector3(0, 0.92, 0.6)
	elif ficha.tipo == "combo" or (ficha.recurso as DadosDaManobra).classe >= 5:
		lugar = Vector3(3.0, 0.7 + alvo.y * 0.3, alvo.z + 1.5)
		olhar = Vector3(-0.3, 0.95 + alvo.y * 0.75, alvo.z + 0.25)
	_camera.position = lugar + mao if imediato else _camera.position.lerp(lugar + mao, 1.0 - exp(-14.0 * delta))
	_camera.look_at(olhar, Vector3.UP)
