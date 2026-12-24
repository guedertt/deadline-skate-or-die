class_name CenaDeCutscene
extends Node3D
## Toca as cutscenes da história (o id vem de Cenas.cutscene_atual; a lista está no CatalogoDeCutscenes e os
## roteiros em scripts/cutscenes/roteiros/<id>.gd).
##
## O roteiro é uma sequência de passos (ver RoteiroDeCutscene). Ação corre direto; fala espera ENTER,
## clique ou (A): o primeiro completa o texto, o segundo avança. Enquanto espera, tudo continua vivo:
## bonecos respiram, olham e gesticulam, zumbis perambulam, a câmera respira.
## ENTER nunca pula ação. SEGURAR ESC (ou START) por 1 s pula a cutscene; um toque só mostra o aviso.
## No fim chama Cenas.cutscene_terminou().

const TEMPO_DE_PULAR := 1.0
const TEMPO_DAS_PASSAGENS := {"fusao": 0.7, "xerox": 0.75, "preto": 0.6}
const PASTA := "res://scripts/cutscenes/roteiros/%s.gd"

var id := ""
var roteiro: RoteiroDeCutscene
var camera: CameraDeCena
var legenda: LegendaDeCutscene
var lugar_atual: LugarDeCena
## Avança as falas sozinha (capturas de QA e testes).
var automatico := false
var indice := -1
var terminando := false
var pergunta_aberta := false

var _lugares: Dictionary = {}
var _atores: Dictionary = {}
var _objetos: Dictionary = {}
## chave → {"trajeto", "t", "dur", "arco", "giro", "facil", "vira"}
var _levando: Dictionary = {}
## Objetos que ficam deitados na mão: chave → AtorDeCena.
var _nivelados: Dictionary = {}
var _t := 0.0
var _gestos: Array = []
var _segurando := 0.0
var _apertou := false
var _velocidade_do_mundo := 0.0
var _rodas := false
var _pronta := false
## Quanto levou para montar lugares, elenco e objetos (ms).
var tempo_de_montagem := 0
var pulada := false


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	id = Cenas.cutscene_atual if Cenas.cutscene_atual != "" else "intro"
	if CatalogoDeCutscenes.dados(id).is_empty():
		id = "intro"
	EfeitosVisuais.destino = self
	legenda = LegendaDeCutscene.new()
	add_child(legenda)
	legenda.montar()
	camera = CameraDeCena.new()
	camera.far = 600.0
	add_child(camera)
	camera.make_current()
	roteiro = (load(PASTA % id) as GDScript).new()
	roteiro.c = self
	roteiro.escrever()
	var antes := Time.get_ticks_msec()
	for chave: String in roteiro.lugares:
		var l := LugarDeCena.new()
		l.name = "Lugar_" + chave
		add_child(l)
		l.montar(roteiro.lugares[chave])
		_lugares[chave] = l
	for chave: String in roteiro.elenco:
		var a: AtorDeCena = (roteiro.elenco[chave] as Callable).call()
		a.visible = false
		_atores[chave] = a
		add_child(a)
	for chave: String in roteiro.objetos:
		var o: Node3D = (roteiro.objetos[chave] as Callable).call()
		o.name = "Objeto_" + chave
		o.set_meta("escala", o.scale.x)
		o.visible = false
		_objetos[chave] = o
		add_child(o)
	tempo_de_montagem = Time.get_ticks_msec() - antes
	_pronta = true
	_proximo()


func _exit_tree() -> void:
	if EfeitosVisuais.destino == self:
		EfeitosVisuais.destino = null
	Audio.parar_loop("rodas")


# --- Execução dos passos ----------------------------------------------------------------------------------
func _process(delta: float) -> void:
	_ler_pular(delta)
	simular(minf(delta, 0.1))


## Um quadro da cutscene (os testes chamam direto, com o tempo que quiserem).
func simular(delta: float) -> void:
	if not _pronta or not is_inside_tree():
		return
	if not terminando and not pergunta_aberta and indice < roteiro.passos.size():
		_t += delta
		_soltar_gestos(_t)
		var passo := roteiro.passos[indice]
		match String(passo["tipo"]):
			"acao", "quadro", "credito":
				if _t >= float(passo["dur"]):
					_proximo()
			"fala", "narracao":
				if automatico and legenda.terminou_de_escrever() and _t > 1.2 + String(passo["texto"]).length() * 0.045:
					_proximo()
	_atualizar_cena(delta)


func _atualizar_cena(delta: float) -> void:
	var quem_fala := _quem_fala()
	for chave: String in _atores:
		var a: AtorDeCena = _atores[chave]
		if not a.visible:
			continue
		a.falando = a == quem_fala and not legenda.terminou_de_escrever()
		a.quem_fala = quem_fala
		a.velocidade_do_mundo = _velocidade_do_mundo if a.de_skate and not a.andando_no_mundo else 0.0
		a.atualizar(delta)
	for chave: String in _nivelados:
		var o: Node3D = _objetos[chave]
		if not _levando.has(chave) and o.is_visible_in_tree() and is_instance_valid(_nivelados[chave]):
			nivelar(_nivelados[chave], o)
	_levar_objetos(delta)
	if lugar_atual:
		lugar_atual.atualizar(delta, camera)
	camera.atualizar(delta)
	legenda.atualizar(delta, esperando())
	_som_das_rodas()


func _quem_fala() -> AtorDeCena:
	if indice < 0 or indice >= roteiro.passos.size() or terminando:
		return null
	return _atores.get(String(roteiro.passos[indice].get("quem", "")))


## Parada numa fala ou narração, à espera do jogador.
func esperando() -> bool:
	return not terminando and not pergunta_aberta and indice >= 0 and indice < roteiro.passos.size() \
		and String(roteiro.passos[indice]["tipo"]) in ["fala", "narracao"]


func _soltar_gestos(ate: float) -> void:
	while not _gestos.is_empty() and float(_gestos[0][0]) <= ate:
		var g: Callable = _gestos.pop_front()[1]
		g.call()


func _proximo() -> void:
	_soltar_gestos(INF)
	if indice >= 0 and indice < roteiro.passos.size():
		match String(roteiro.passos[indice]["tipo"]):
			"quadro": legenda.esconder_quadro()
			"fala", "narracao": legenda.esconder_texto()
	indice += 1
	_t = 0.0
	if indice >= roteiro.passos.size():
		terminar()
		return
	var passo := roteiro.passos[indice]
	_gestos = []
	for g: Variant in passo["gestos"]:
		_gestos.append(g if g is Array else [0.0, g])
	_gestos.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	match String(passo["tipo"]):
		"cena":
			_trocar_de_lugar(passo)
			_soltar_gestos(INF)
			_proximo()
			return
		"fala":
			legenda.falar(passo["quem"], nome_de(passo["quem"]), passo["texto"])
		"narracao":
			legenda.falar("", "", passo["texto"])
		"quadro":
			legenda.mostrar_quadro(passo["titulo"], passo["texto"])
		"credito":
			legenda.mostrar_credito(passo["titulo"], passo["texto"])
		"pergunta":
			if Cenas.perguntar_tutorial:
				_perguntar_tutorial()
			else:
				_proximo()
			return
	_soltar_gestos(0.0)


## ENTER, clique ou (A). Só age em texto: completa o que está sendo escrito, depois avança. Ação não se pula.
func avancar() -> void:
	if terminando or pergunta_aberta or indice < 0 or indice >= roteiro.passos.size():
		return
	match String(roteiro.passos[indice]["tipo"]):
		"fala", "narracao":
			if legenda.terminou_de_escrever():
				_proximo()
			else:
				legenda.completar_texto()
		"quadro":
			if _t > 0.35:
				_proximo()


func terminar() -> void:
	if terminando:
		return
	terminando = true
	Cenas.cutscene_pulada = pulada
	_gestos = []
	legenda.esconder_texto()
	Audio.parar_loop("rodas")
	# Pulou a primeira intro: a pergunta do tutorial ainda é feita.
	if Cenas.perguntar_tutorial and id == "intro":
		_perguntar_tutorial()
		return
	Cenas.cutscene_terminou()


func _unhandled_input(evento: InputEvent) -> void:
	if terminando or pergunta_aberta:
		return
	if evento.is_action("pausar") or evento.is_action("ui_cancel"):
		get_viewport().set_input_as_handled()
		if evento.is_pressed() and not evento.is_echo():
			_apertou = true
			legenda.avisar_como_pular()
		elif not evento.is_pressed():
			_apertou = false
	elif evento.is_action_pressed("ui_accept") or evento.is_action_pressed("pular") \
			or (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		avancar()


## O círculo enche enquanto ESC (ou START) está apertado; soltou antes, esvazia.
func _ler_pular(delta: float) -> void:
	if terminando or pergunta_aberta:
		legenda.pulando = 0.0
		return
	_segurando = _segurando + delta if _apertou else move_toward(_segurando, 0.0, delta * 3.0)
	legenda.pulando = clampf(_segurando / TEMPO_DE_PULAR, 0.0, 1.0)
	if _segurando >= TEMPO_DE_PULAR:
		_apertou = false
		pulada = true
		terminar()


# --- Serviços para os gestos ---------------------------------------------------------------------------------
func ator(chave: String) -> AtorDeCena:
	return _atores[chave]


func objeto(chave: String) -> Node3D:
	return _objetos[chave]


## Ator ou objeto com essa chave.
func no_de(chave: String) -> Node3D:
	return _atores[chave] if _atores.has(chave) else _objetos[chave]


func nome_de(quem: String) -> String:
	var dados := BancoDeDados.personagem(StringName(quem))
	if dados and String(dados.id) == quem:
		return dados.nome
	return String({"cliente": "Cliente", "plateia": "Plateia", "pro": "Pro (vivo)", "z_operario": "Colega", "alto_falante": "Alto-falante"}.get(quem, quem.capitalize()))


func _trocar_de_lugar(passo: Dictionary) -> void:
	var tipo := String(passo["corte"])
	if tipo != "seco":
		legenda.passar_cena(tipo, TEMPO_DAS_PASSAGENS[tipo])
	for chave: String in _atores:
		var a: AtorDeCena = _atores[chave]
		_soltar_do_mundo(a)
		a.visible = false
	for chave: String in _objetos:
		var o: Node3D = _objetos[chave]
		_soltar_do_mundo(o)
		o.visible = false
	_levando.clear()
	var novo: LugarDeCena = _lugares[passo["lugar"]]
	if novo != lugar_atual:
		if lugar_atual:
			lugar_atual.desligar()
		lugar_atual = novo
	novo.ligar(float(passo["hora"]))
	definir_velocidade_do_mundo(0.0)
	camera.tremor = 0.0
	camera.peixe = 0.0
	legenda.definir_peixe(0.0)


func _soltar_do_mundo(no: Node3D) -> void:
	if lugar_atual and lugar_atual.cenario:
		lugar_atual.cenario.largar(no)
	if no.get_parent() != self:
		no.reparent(self, false)


func por_ator(quem: String, pos: Vector3, olhando: Vector3, opcoes: Dictionary) -> void:
	var a := ator(quem)
	var pai: Node3D = self
	if opcoes.has("em"):
		pai = objeto(String(opcoes["em"]))
	if a.get_parent() != pai:
		_soltar_do_mundo(a)
		if pai != self:
			a.reparent(pai, false)
	a.andando_no_mundo = false
	a.por(pos, olhando, opcoes if pai == self else opcoes.merged({"chao": false}))


func por_objeto(chave: String, pos: Vector3, giro: Vector3, escala: float) -> void:
	var o := objeto(chave)
	_soltar_do_mundo(o)
	_levando.erase(chave)
	o.visible = true
	o.transform = Transform3D(Basis.from_euler(giro * (PI / 180.0)).scaled(Vector3.ONE * escala * float(o.get_meta("escala"))), pos)


func segurar(quem: String, chave: String, onde: String) -> void:
	var a := ator(quem)
	var o := objeto(chave)
	_levando.erase(chave)
	if lugar_atual and lugar_atual.cenario:
		lugar_atual.cenario.largar(o)
	prender(a, o, onde)
	_nivelados.erase(chave)
	if onde.begins_with("mao") and o.has_meta("nivelado"):
		_nivelados[chave] = a


## Põe o objeto no lugar do corpo: mão, cintura, costas ou "correia" (guitarra na frente da barriga, com o braço dela
## para a esquerda do skatista: na mão, ela subia até a boca).
static func prender(a: AtorDeCena, o: Node3D, onde: String) -> void:
	var osso := {"mao_d": "hand_r", "mao_e": "hand_l", "cintura": "pelvis", "costas": "spine_03", "correia": "spine_02"}[onde] as String
	o.reparent(a.rig.anexo(osso), false)
	o.visible = true
	var escala := Vector3.ONE * float(o.get_meta("escala", 1.0)) * float(o.get_meta("escala_na_mao", 1.0)) / maxf(a.rig.scale.x, 0.01)
	var base: Variant = o.get_meta("pega") if o.has_meta("pega") else null
	match onde:
		"cintura":
			o.transform = Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(-8.0))).scaled(escala), a.rig.posicao_repouso("pelvis") + Vector3(-0.2, -0.02, -0.03))
		"costas":
			o.transform = Transform3D(Basis.IDENTITY.scaled(escala), a.rig.posicao_repouso("spine_03") + Vector3(0, 0, -0.25))
		"correia":
			o.transform = Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(8.0), deg_to_rad(20.0))).scaled(escala), a.rig.posicao_repouso("spine_02") + Vector3(-0.08, -0.12, 0.2))
		_:
			var lado := -1.0 if onde == "mao_d" else 1.0
			var t := Transform3D(Basis.from_euler(Vector3(0, 0, PI * 0.5 * lado)).scaled(escala), a.rig.posicao_repouso(osso) + Vector3(0.09 * lado, -0.03, 0.05))
			o.transform = Transform3D(t.basis * (base as Transform3D).basis, t.origin + (base as Transform3D).origin) if base is Transform3D else t


## Bandeja e caixa de pizza (meta "nivelado") ficam deitadas em cima da mão, qualquer que seja a pose do braço.
## Papel (meta "de_pe" também) fica de pé, virado para quem lê.
static func nivelar(a: AtorDeCena, o: Node3D) -> void:
	var mao := o.get_parent_node_3d()
	if mao == null or not a.rig.is_ancestor_of(mao):
		return
	var escala := o.global_basis.get_scale()
	var palma := mao.global_transform * (a.rig.posicao_repouso("hand_r") + Vector3(-0.09, -0.03, 0.0))
	if o.has_meta("de_pe"):
		# Papel: de pé, um pouco deitado, com o texto virado para quem lê.
		o.global_transform = Transform3D((Basis(Vector3.UP, a.global_rotation.y + PI) * Basis(Vector3.RIGHT, deg_to_rad(-28.0))).scaled(escala), palma + Vector3(0, 0.16, 0))
		return
	o.global_transform = Transform3D(Basis(Vector3.UP, a.global_rotation.y).scaled(escala), palma + Vector3(0, 0.09, 0))


## Move um objeto pelos pontos (sai de onde estiver, inclusive da mão de alguém).
func levar(chave: String, pontos: Array, duracao: float, opcoes: Dictionary) -> void:
	var o := objeto(chave)
	if o.get_parent() != self:
		var estava := o.global_transform if o.is_inside_tree() else o.transform
		_soltar_do_mundo(o)
		o.global_transform = estava
	o.visible = true
	var lista: Array = [o.position]
	lista.append_array(pontos)
	_levando[chave] = {"trajeto": TrajetoDeCena.new(lista, not bool(opcoes.get("reto", false))), "t": 0.0, "dur": maxf(duracao, 0.05),
		"arco": float(opcoes.get("arco", 0.0)), "giro": opcoes.get("giro", Vector3.ZERO), "facil": bool(opcoes.get("facil", false)), "vira": bool(opcoes.get("vira", false)),
		"acelera": bool(opcoes.get("acelera", false))}


func _levar_objetos(delta: float) -> void:
	for chave: String in _levando.keys():
		var l: Dictionary = _levando[chave]
		var o := objeto(chave)
		l["t"] = float(l["t"]) + delta
		var p := clampf(float(l["t"]) / float(l["dur"]), 0.0, 1.0)
		var q := p * p * (3.0 - 2.0 * p) if l["facil"] else (p * p if l["acelera"] else p)
		var trajeto: TrajetoDeCena = l["trajeto"]
		o.position = trajeto.amostra(q) + Vector3(0, float(l["arco"]) * 4.0 * p * (1.0 - p), 0)
		if l["vira"]:
			var d := trajeto.direcao(q)
			if Vector2(d.x, d.z).length() > 0.005:
				o.rotation.y = lerp_angle(o.rotation.y, atan2(d.x, d.z), 1.0 - exp(-10.0 * delta))
		elif (l["giro"] as Vector3) != Vector3.ZERO:
			o.rotation += (l["giro"] as Vector3) * (PI / 180.0) * delta
		if p >= 1.0:
			_levando.erase(chave)


func definir_velocidade_do_mundo(v: float) -> void:
	_velocidade_do_mundo = v
	if lugar_atual and lugar_atual.cenario:
		lugar_atual.cenario.velocidade = v


func _som_das_rodas() -> void:
	var mais := 0.0
	for chave: String in _atores:
		var a: AtorDeCena = _atores[chave]
		if a.visible and a.de_skate and not a.manobrando():
			mais = maxf(mais, a.velocidade_de_skate())
	if mais > 0.5 and not _rodas:
		_rodas = true
		Audio.iniciar_loop("rodas", "rodas_loop", -30.0)
	if _rodas:
		Audio.ajustar_loop("rodas", lerpf(-34.0, -13.0, clampf(mais / 9.0, 0.0, 1.0)), 0.8 + clampf(mais / 14.0, 0.0, 0.5))
		if mais <= 0.5:
			_rodas = false
			Audio.parar_loop("rodas")


func efeito(tipo: String, pos: Vector3, tamanho: float) -> void:
	match tipo:
		"poeira": EfeitosVisuais.poeira(pos, int(10 * tamanho))
		"gosma": EfeitosVisuais.sangue(pos, tamanho)
		"faiscas": EfeitosVisuais.faiscas(pos, Color(1.0, 0.85, 0.3), int(12 * tamanho))
		"explosao":
			EfeitosVisuais.explosao(pos, 2.5 * tamanho)
			Audio.tocar("explosao", -4.0)
		"onda": EfeitosVisuais.onda_de_impacto(pos, 2.5 * tamanho, Constantes.COR_VERDE_ACIDO)
		"farinha": EfeitosVisuais.particulas(pos, Color(0.96, 0.94, 0.88), int(46 * tamanho), 4.0, 0.34, 1.5, -1.4, false)
		"fumaca": EfeitosVisuais.particulas(pos, Color(0.35, 0.33, 0.32), int(24 * tamanho), 2.4, 0.5, 1.8, 1.0, false)
		"glub": EfeitosVisuais.particulas(pos, Color(0.5, 1.0, 0.25), int(40 * tamanho), 6.0, 0.22, 1.2, -9.0, true)


# --- Primeira vez: quer tutorial? ----------------------------------------------------------------------
func _perguntar_tutorial() -> void:
	pergunta_aberta = true
	var coluna := legenda.mostrar_quadro("QUER APRENDER O BÁSICO?", "")
	var opcoes := VBoxContainer.new()
	opcoes.alignment = BoxContainer.ALIGNMENT_CENTER
	opcoes.add_theme_constant_override("separation", 6)
	coluna.add_child(opcoes)
	var sim := FolhaDeZine.opcao("SIM, ME ENSINA O BÁSICO", escolher_tutorial.bind(true), 0, TemaDaInterface.TipoDeBotao.PRINCIPAL, 28, 520.0)
	var nao := FolhaDeZine.opcao("NÃO, JÁ SEI ANDAR", escolher_tutorial.bind(false), 1, TemaDaInterface.TipoDeBotao.COMUM, 28, 520.0)
	opcoes.add_child(sim)
	opcoes.add_child(nao)
	sim.grab_focus.call_deferred()


func escolher_tutorial(quer: bool) -> void:
	if not pergunta_aberta:
		return
	pergunta_aberta = false
	terminando = true
	Cenas.perguntar_tutorial = false
	if quer:
		Configuracoes.mostrar_tutorial = true
		Salvamento.dados["tutorial_concluido"] = false
	else:
		Salvamento.marcar_tutorial_concluido()
	Audio.tocar("selecionar", -4.0)
	Cenas.cutscene_terminou()
