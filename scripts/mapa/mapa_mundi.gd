class_name MapaMundi
extends Node3D
## O mapa da corrida: ilhas de cidade quebrada num mar de Glub Cola, para andar livre de skate.
##
## Esta cena junta as peças: as ilhas (IlhaDoMapa), as ligações (LigacaoDoMapa), o chão em números
## (RelevoDoMapa), o skatista, a câmera, os tapumes das fases, os moradores e as latinhas. Quem diz o que está
## aberto é o MapaDaCorrida; aqui uma ligação fechada simplesmente não tem chão. Uma ligação que
## abriu desde a última visita se monta na frente do jogador.

const LUGARES := {
	"pista_velha": "ilha_pista_velha", "pizzaria": "ilha_pizzaria", "metro": "ilha_metro",
	"glub_park": "ilha_glub_park", "usina": "ilha_usina", "marco_zero": "ilha_marco_zero",
}
const VALOR_DA_LATINHA := 2
const ALCANCE_DA_ENTRADA := 5.2
const ALCANCE_DO_TAPUME := 9.5
const ALCANCE_DA_LATINHA := 1.3
const LONGE := 70.0
## Zumbizinhos passeando e carros boiando no mar: [centro, raio, velocidade, modelo].
const BOIANDO := [[Vector2(28, 22), 9.0, 0.05, "taxi.glb"], [Vector2(84, 30), 12.0, -0.04, "van.glb"], [Vector2(84, -62), 7.0, 0.06, "sedan.glb"],
	[Vector2(28, -52), 8.0, -0.05, "police.glb"], [Vector2(148, -4), 8.0, 0.05, "hatchback-sports.glb"]]

var no_atual := ""
var relevo := RelevoDoMapa.new()
var ilhas: Dictionary = {}
var ligacoes: Dictionary = {}
var tapumes: Dictionary = {}
var moradores: Array[MoradorDoMapa] = []
var skatista: SkatistaDoMapa
var camera: CameraDoMapa
var interface: InterfaceDoMapa
## Nó cuja entrada está ao alcance ("" = nenhum).
var entrada_perto := ""

var _itens: Array = []  # [id, nó, posição, dourada]
var _zumbizinhos: Array = []  # [modelo, pontos, progresso]
var _boiando: Array = []
var _bate_bate: Array = []
var _menu: MenuDoMapa
var _conversa: Array = []
var _falando_com: MoradorDoMapa
## As três tábuas na porta (nulo = ninguém escolhendo).
var escolha_de_dificuldade: EscolhaDeDificuldade
var _entrando := false
var _em_cena := false
## Só abre para a escolha que ficou pendente (jogo fechado antes de escolher, SALVAR E SAIR ou corrida antiga).
var mochila: TelaDaMochila
var _pular_cena := false
var _tempo := 0.0
var _material_dourado: StandardMaterial3D


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not Corrida.ativa:
		Corrida.nova_corrida(Salvamento.personagem_selecionado())
	no_atual = Corrida.no_do_mapa if not MapaDaCorrida.no(Corrida.no_do_mapa).is_empty() else MapaDaCorrida.INICIO
	_montar_ambiente()
	_montar_ilhas()
	_montar_ligacoes()
	_montar_itens()
	_montar_vida()
	_montar_skatista()
	interface = InterfaceDoMapa.new()
	add_child(interface)
	interface.entrar_pedido.connect(entrar)
	Audio.tocar_musica("menu", 1.0)
	Audio.tocar_ambiente("vento", -16.0)
	Audio.iniciar_loop("mapa_rodas", "rodas_loop")
	Audio.iniciar_loop("mapa_grind", "grind_loop")
	FitasNovas.criar(self, pode_apresentar)
	PecaNova.criar(self, pode_apresentar)
	_abrir_novas()
	mochila = TelaDaMochila.new()
	interface.add_child(mochila)
	mochila.escolha_feita.connect(interface.atualizar)
	if Cenas.perguntar_dificuldade:
		Cenas.perguntar_dificuldade = false
		entrada_perto = MapaDaCorrida.INICIO
		_abrir_escolha(true)


func _exit_tree() -> void:
	Audio.parar_loop("mapa_rodas")
	Audio.parar_loop("mapa_grind")


# --- Montagem ------------------------------------------------------------------------------------------------
func _montar_ambiente() -> void:
	var mundo := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.1, 0.17)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.6, 0.86)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	mundo.environment = env
	add_child(mundo)
	EstiloVisual.vestir_ambiente(env)
	var lua := DirectionalLight3D.new()
	lua.light_color = Color(0.86, 0.84, 1.0)
	lua.light_energy = 0.95
	lua.rotation_degrees = Vector3(-50, -38, 0)
	lua.shadow_enabled = true
	lua.directional_shadow_max_distance = 60.0
	add_child(lua)
	# O verde do mar batendo por baixo nas encostas.
	var reflexo := DirectionalLight3D.new()
	reflexo.light_color = Color(0.45, 1.0, 0.35)
	reflexo.light_energy = 0.32
	reflexo.rotation_degrees = Vector3(28, 150, 0)
	add_child(reflexo)
	var mar := MeshInstance3D.new()
	mar.name = "MarDeGlub"
	var plano := PlaneMesh.new()
	plano.size = Vector2(620, 520)
	plano.subdivide_width = 90
	plano.subdivide_depth = 76
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/mar_de_glub.gdshader")
	material.set_shader_parameter("neblina", env.background_color)
	plano.material = material
	mar.mesh = plano
	mar.position = Vector3(70, 0, -45)
	add_child(mar)


func _montar_ilhas() -> void:
	for id: String in MapaDaCorrida.NOS:
		var roteiro: GDScript = load("res://scripts/mapa/ilhas/%s.gd" % LUGARES.get(id, "ilhotas_bonus"))
		var ilha: IlhaDoMapa = roteiro.new()
		ilha.id = id
		ilha.name = "Ilha_" + id
		for c: Array in MapaDaCorrida.CAMINHOS:
			if id == c[0] or id == c[1]:
				ilha.saidas.append((MapaDaCorrida.posicao(c[1] if id == c[0] else c[0]) - MapaDaCorrida.posicao(id)).normalized())
		add_child(ilha)
		var p := MapaDaCorrida.posicao(id)
		ilha.position = Vector3(p.x, ilha.altura, p.y)
		ilha.registrar(relevo)
		ilhas[id] = ilha
		var tapume := TapumeDaFase.criar(id)
		tapume.position = ilha.no_mapa(ilha.lugar_do_tapume)
		add_child(tapume)
		tapumes[id] = tapume
		ilha.acender(ilha_aberta(id) and not _vai_abrir(id))


func ilha_aberta(id: String) -> bool:
	return MapaDaCorrida.alcancaveis().has(id)


## A ilha só ficou ao alcance agora (a cena da ponte é que acende)?
func _vai_abrir(id: String) -> bool:
	if id == no_atual:
		return false
	var nova := false
	for c: Array in MapaDaCorrida.CAMINHOS:
		if (c[0] == id or c[1] == id) and MapaDaCorrida.caminho_aberto(c):
			if Corrida.caminhos_vistos.has(MapaDaCorrida.chave_do_caminho(c)):
				return false
			nova = true
	return nova


func _montar_ligacoes() -> void:
	for c: Array in MapaDaCorrida.CAMINHOS:
		var a: IlhaDoMapa = ilhas[c[0]]
		var b: IlhaDoMapa = ilhas[c[1]]
		var dir := MapaDaCorrida.posicao(c[1]) - MapaDaCorrida.posicao(c[0])
		var sai := a.borda_na_direcao(dir)
		var chega := b.borda_na_direcao(-dir)
		var l := LigacaoDoMapa.new()
		add_child(l)
		l.montar(c, a.no_mapa(Vector3(sai.x, 0, sai.y)), b.no_mapa(Vector3(chega.x, 0, chega.y)))
		l.registrar(relevo)
		# O estado vem sempre das fases vencidas. A cena da ponte é só enfeite por cima.
		l.definir(MapaDaCorrida.caminho_aberto(c), relevo)
		if _ligacao_nova(l.chave, c):
			l.parecer_quebrada()
		ligacoes[l.chave] = l


func _ligacao_nova(chave: String, caminho: Array) -> bool:
	return MapaDaCorrida.caminho_aberto(caminho) and not Corrida.caminhos_vistos.has(chave)


func _montar_itens() -> void:
	_material_dourado = ModeloDeLatinha.material_de_item().duplicate()
	_material_dourado.next_pass = ModeloDeLatinha.material_de_contorno(0.02)
	_material_dourado.albedo_color = Color(1.0, 0.74, 0.16)
	_material_dourado.emission_enabled = true
	_material_dourado.emission = Color(1.0, 0.62, 0.1)
	_material_dourado.emission_energy_multiplier = 0.9
	for id: String in ilhas:
		var ilha: IlhaDoMapa = ilhas[id]
		for i in ilha.latinhas.size():
			var chave := "%s:%d" % [id, i]
			if not Corrida.latinhas_do_mapa.has(chave):
				_por_item(chave, ilha.no_mapa(ilha.latinhas[i]), false)
		for i in ilha.douradas.size():
			var chave := "%s:%d" % [id, i]
			if not Salvamento.achou_dourada(chave):
				_por_item(chave, ilha.no_mapa(ilha.douradas[i]), true)


func _por_item(chave: String, p: Vector3, dourada: bool) -> void:
	var lata := ModeloDeLatinha.criar(1.35 if dourada else 1.05)
	if dourada:
		lata.material_override = _material_dourado
	lata.position = p + Vector3(0, 0.5, 0)
	add_child(lata)
	_itens.append([chave, lata, p, dourada])


func _montar_vida() -> void:
	for id: String in MoradorDoMapa.GENTE:
		if MoradorDoMapa.GENTE[id].get("skatista", "") == String(Corrida.personagem_id):
			continue  # é ele mesmo que está andando no mapa
		var m := MoradorDoMapa.criar(id)
		var ilha: IlhaDoMapa = ilhas[MoradorDoMapa.GENTE[id]["ilha"]]
		add_child(m)
		m.position = ilha.no_mapa(MoradorDoMapa.GENTE[id]["lugar"])
		moradores.append(m)
		relevo.cilindro(m.position, 0.45, 1.8)
	AparenciaDeZumbis.lugar = ""
	var comum := BancoDeDados.inimigo(&"comum")
	var n := 0
	for id: String in ilhas:
		var ilha: IlhaDoMapa = ilhas[id]
		for rota: Array in ilha.rotas:
			var z := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(comum, false, n), true, true)
			add_child(z)
			z.scale = Vector3.ONE * 0.92
			z.tocar(AparenciaDeZumbis.clipe_andar(comum), 0.0, 0.8)
			var pontos: Array = []
			for p: Vector3 in rota:
				pontos.append(ilha.no_mapa(p))
			_zumbizinhos.append([z, pontos, n * 0.31, id])
			n += 1
	for b: Array in BOIANDO:
		var carro := Node3D.new()
		for parte: Array in PecasKenney.partes(PecasKenney.PASTA_CARROS + String(b[3])):
			var mi := MeshInstance3D.new()
			mi.mesh = parte[0]
			mi.transform = parte[1]
			carro.add_child(mi)
		carro.scale = Vector3.ONE * 1.5
		add_child(carro)
		_boiando.append([carro, b])
	for i in 3:
		var m := MalhaLowPoly.new()
		var cor: Color = [Color(0.9, 0.25, 0.3), Color(0.25, 0.55, 0.9), Color(0.95, 0.75, 0.2)][i]
		m.cilindro(Vector3(0, 0.1, 0), 0.72, 0.24, 9, Color(0.12, 0.12, 0.13))
		m.caixa(Vector3(0, 0.42, 0.05), Vector3(0.85, 0.34, 1.05), cor)
		m.caixa(Vector3(0, 0.75, -0.35), Vector3(0.7, 0.5, 0.16), cor.darkened(0.2))
		m.viga(Vector3(0, 0.5, -0.5), Vector3(0, 2.4, -0.6), Vector2(0.04, 0.04), Color(0.6, 0.6, 0.62))
		var no := m.instancia()
		add_child(no)
		_bate_bate.append([no, Vector2(-1.8 + i * 1.8, (i - 1) * 1.1), Vector2.RIGHT.rotated(1.1 + i * 2.0) * (1.5 + 0.3 * i)])


func _montar_skatista() -> void:
	skatista = SkatistaDoMapa.new()
	skatista.relevo = relevo
	add_child(skatista)
	skatista.montar(BancoDeDados.personagem(StringName(Corrida.personagem_id)))
	skatista.pulou.connect(func() -> void: Audio.tocar("ollie", -4.0))
	skatista.pousou.connect(func(forca: float) -> void: Audio.tocar("aterrissagem", -12.0 + minf(forca, 9.0)))
	skatista.entrou_no_trilho.connect(func(_n: String) -> void: Audio.tocar("aterrissagem", -8.0, 0.1, 1.3))
	var lugar := _lugar_de_partida()
	skatista.colocar(lugar[0], lugar[1])
	camera = CameraDoMapa.new()
	camera.relevo = relevo
	camera.skatista = skatista
	camera.centro = Vector3(71, 4, -35)
	add_child(camera)
	camera.make_current()
	camera.colocar(0.0)


## Onde o skatista aparece: onde estava, se ainda for chão aberto; senão na porta do nó.
func _lugar_de_partida() -> Array:
	var ilha: IlhaDoMapa = ilhas[no_atual]
	var porta := ilha.no_mapa(ilha.chegada)
	var s := Corrida.lugar_no_mapa
	if s.size() == 4:
		var p := Vector3(float(s[0]), float(s[1]), float(s[2]))
		if ilha_em(p) == no_atual and relevo.aperto(Vector2(p.x, p.z), p.y + 0.2) == 0:
			return [p, float(s[3])]
	return [porta, PI]


## Ilha aberta em cima da qual o ponto está ("" = ligação ou mar).
func ilha_em(p: Vector3) -> String:
	for id: String in ilhas:
		var c := MapaDaCorrida.posicao(id)
		if Vector2(p.x, p.z).distance_to(c) < 24.0 and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z) - c, (ilhas[id] as IlhaDoMapa).contorno):
			return id if ilha_aberta(id) else ""
	return ""


# --- A ponte que se monta --------------------------------------------------------------------------------------
## Instantes da cena (s): a montagem começa, a montagem acabou, a câmera volta.
const CENA_MONTA := 0.5
const CENA_PRONTA := CENA_MONTA + LigacaoDoMapa.DURACAO_DA_MONTAGEM
const CENA_ACABA := CENA_PRONTA + 0.7

var _novas: Array[LigacaoDoMapa] = []
var _tempo_da_cena := 0.0
var _etapa_da_cena := 0


func _abrir_novas() -> void:
	for c: Array in MapaDaCorrida.CAMINHOS:
		var chave := MapaDaCorrida.chave_do_caminho(c)
		if _ligacao_nova(chave, c):
			_novas.append(ligacoes[chave])
	if _novas.is_empty():
		return
	if MapaDaCorrida.liberado() and _novas.size() > 4:
		# Tudo aberto de uma vez (modo de teste): sem cena.
		_concluir_ligacoes()
		return
	_em_cena = true
	skatista.parado = true
	interface.em_cena(true)
	# Enquadra todas as ligações novas de uma vez: a cena inteira dura menos de 4 s.
	var meio := Vector3.ZERO
	for l in _novas:
		meio += l.meio()
	meio /= _novas.size()
	var raio := 14.0
	for l in _novas:
		raio = maxf(raio, l.meio().distance_to(meio) + 12.0)
	camera.mostrar(meio + Vector3(0, 0.72, 1.0).normalized() * raio * 1.75 + Vector3(0, 0, 5), meio + Vector3(0, 1, 5))
	Audio.tocar("placa_balanca", -3.0)


## Anda pelo relógio do mapa, um quadro por vez: não há espera que possa se perder no caminho.
func _avancar_cena(delta: float) -> void:
	_tempo_da_cena += delta
	if _pular_cena:
		_pular_cena = false
		_tempo_da_cena = maxf(_tempo_da_cena, CENA_PRONTA)
	if _etapa_da_cena == 0 and _tempo_da_cena >= CENA_MONTA:
		_etapa_da_cena = 1
		if _tempo_da_cena < CENA_PRONTA:
			for l in _novas:
				l.montar_na_frente()
	if _etapa_da_cena == 1 and _tempo_da_cena >= CENA_PRONTA:
		_etapa_da_cena = 2
		_concluir_ligacoes()
		Audio.tocar("compra", -4.0)
	if _tempo_da_cena >= CENA_ACABA:
		camera.devolver()
		interface.em_cena(false)
		skatista.parado = false
		_em_cena = false


func _concluir_ligacoes() -> void:
	for l in _novas:
		l.terminar_montagem(relevo)
		if not Corrida.caminhos_vistos.has(l.chave):
			Corrida.caminhos_vistos.append(l.chave)
	_novas = []
	for id: String in ilhas:
		var ilha: IlhaDoMapa = ilhas[id]
		if not ilha.esta_acesa() and ilha_aberta(id):
			ilha.acender(true)


func em_cena() -> bool:
	return _em_cena


## Fita e peça novas esperam a ponte terminar de abrir e a porta da fase estar livre.
func pode_apresentar() -> bool:
	return not get_tree().paused and not _em_cena and escolha_de_dificuldade == null and not Corrida.escolha_pendente


# --- Quadro a quadro ---------------------------------------------------------------------------------------------
func _process(delta: float) -> void:
	_tempo += delta
	_animar_vida(delta)
	if _em_cena:
		_avancar_cena(delta)
	if _entrando:
		return
	if Corrida.escolha_pendente:
		if not _em_cena and not mochila.visible:
			mochila.abrir_escolha()
		skatista.pedido = Vector2.ZERO
		return
	_ler_comandos(delta)
	_conferir_entradas()
	_conferir_itens(delta)
	_conferir_moradores(delta)
	_nomes_do_alto()
	var rodando := skatista.estado == SkatistaDoMapa.Estado.ROLANDO
	var rapidez := skatista.velocidade.length()
	Audio.ajustar_loop("mapa_rodas", lerpf(-34.0, -13.0, clampf(rapidez / 9.0, 0.0, 1.0)) if rodando and rapidez > 0.5 else -80.0, 0.75 + rapidez * 0.035)
	Audio.ajustar_loop("mapa_grind", -9.0 if skatista.estado == SkatistaDoMapa.Estado.NO_TRILHO else -80.0)
	var aqui := ilha_em(skatista.position)
	if aqui != "" and aqui != no_atual:
		no_atual = aqui
		Corrida.no_do_mapa = aqui


## O skatista obedece agora? (sem cena, menu nem escolha de dificuldade na frente)
func livre_para_andar() -> bool:
	return not _em_cena and not _entrando and _menu == null and not Corrida.escolha_pendente


func _ler_comandos(delta: float) -> void:
	var livre := not _em_cena and _menu == null
	camera.no_alto = livre and Input.is_action_pressed("ver_mapa")
	var comando := Input.get_vector("mover_esquerda", "mover_direita", "mover_frente", "mover_tras") if livre and not camera.no_alto else Vector2.ZERO
	skatista.pedido = camera.para_o_mundo(comando)
	skatista.forte = livre and Input.is_action_pressed("acelerar")
	skatista.freando = livre and Input.is_action_pressed("frear")
	if livre:
		camera.girar(Input.get_vector("camera_esquerda", "camera_direita", "camera_cima", "camera_baixo") * 2.2 * delta)


func _conferir_entradas() -> void:
	entrada_perto = ""
	for id: String in ilhas:
		var ilha: IlhaDoMapa = ilhas[id]
		var d := ilha.no_mapa(ilha.entrada).distance_to(skatista.position)
		var pode := MapaDaCorrida.pode_entrar(id)
		(tapumes[id] as TapumeDaFase).mostrar(d < ALCANCE_DO_TAPUME and ilha.esta_acesa() and not _em_cena)
		ilha.acender_entrada(clampf(1.0 - (d - ALCANCE_DA_ENTRADA) / 5.0, 0.0, 1.0) if pode and ilha.esta_acesa() else 0.0)
		if d < ALCANCE_DA_ENTRADA and pode:
			entrada_perto = id
	var enquadra := entrada_perto != "" and not _em_cena and _menu == null
	camera.olhar_a_porta(pontos_da_porta(entrada_perto) if enquadra else PackedVector3Array())
	if not _em_cena:
		var rotulo := ""
		if entrada_perto != "" and _menu == null:
			rotulo = "REJOGAR" if MapaDaCorrida.concluido(entrada_perto) else "ENTRAR"
		if camera.altura_do_mapa > 0.0:
			rotulo = ""
		interface.oferecer(rotulo, morador_perto() != null and _menu == null and camera.altura_do_mapa == 0.0)


## O que tem de caber na tela diante da porta: o skatista, o nome do lugar e o tapume inteiro.
func pontos_da_porta(id: String) -> PackedVector3Array:
	var ilha: IlhaDoMapa = ilhas[id]
	var p := PackedVector3Array([skatista.position, skatista.position + Vector3(0, 2.1, 0)])
	for q in ilha.cantos_do_letreiro():
		p.append(ilha.no_mapa(q))
	p.append_array((tapumes[id] as TapumeDaFase).cantos())
	return p


func _conferir_itens(delta: float) -> void:
	for i in range(_itens.size() - 1, -1, -1):
		var item: Array = _itens[i]
		var no: MeshInstance3D = item[1]
		var d := (item[2] as Vector3).distance_to(skatista.position)
		no.visible = d < LONGE or camera.altura_do_mapa > 0.3
		if d > LONGE:
			continue
		no.rotation.y += delta * 2.4
		no.position.y = (item[2] as Vector3).y + 0.5 + sin(_tempo * 2.6 + i) * 0.09
		if d < ALCANCE_DA_LATINHA:
			_itens.remove_at(i)
			_pegar(item)


func _pegar(item: Array) -> void:
	var no: MeshInstance3D = item[1]
	if item[3]:
		Salvamento.guardar_dourada(item[0])
		Audio.tocar("nivel_acima", -4.0)
		Audio.tocar("lata_abrindo", -2.0)
	else:
		Corrida.latinhas_do_mapa.append(item[0])
		Corrida.latinhas_coletadas += VALOR_DA_LATINHA
		Salvamento.incrementar_do_personagem("latinhas", VALOR_DA_LATINHA)
		Audio.tocar("coleta_moeda", -5.0, 0.1)
	interface.pulsar(item[3])
	var sobe := create_tween().set_parallel(true)
	sobe.tween_property(no, "position:y", no.position.y + 1.6, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	sobe.tween_property(no, "scale", Vector3.ONE * 0.05, 0.35)
	sobe.chain().tween_callback(no.queue_free)


func morador_perto() -> MoradorDoMapa:
	for m in moradores:
		if m.position.distance_to(skatista.position) < MoradorDoMapa.ALCANCE:
			return m
	return null


func _conferir_moradores(delta: float) -> void:
	for m in moradores:
		var d := m.position.distance_to(skatista.position)
		m.visible = d < LONGE or camera.altura_do_mapa > 0.3
		m.process_mode = Node.PROCESS_MODE_INHERIT if d < LONGE else Node.PROCESS_MODE_DISABLED
		if d < 7.0:
			m.olhar(skatista.position, delta)
	if _falando_com:
		if _falando_com.position.distance_to(skatista.position) > MoradorDoMapa.ALCANCE + 2.5 or _em_cena:
			_calar()
		else:
			interface.seguir(camera, _falando_com.cabeca())


## Começa a conversa ou passa para a próxima frase.
func falar() -> void:
	if _falando_com == null:
		var m := morador_perto()
		if m == null:
			return
		_falando_com = m
		_conversa = m.conversar().duplicate()
	if _conversa.is_empty():
		_calar()
		return
	Audio.tocar("folha", -9.0, 0.15)
	interface.falar(_falando_com.nome(), _conversa.pop_front())
	interface.seguir(camera, _falando_com.cabeca())


func _calar() -> void:
	_falando_com = null
	_conversa = []
	interface.calar()


func _nomes_do_alto() -> void:
	var lista: Array = []
	for id: String in ilhas:
		if MapaDaCorrida.eh_bonus(id) and not ilha_aberta(id):
			continue
		var ilha: IlhaDoMapa = ilhas[id]
		lista.append([MapaDaCorrida.nome(id).to_upper().replace("REVANCHE: ", ""), ilha.position + Vector3(0, 0, 13.0 if not MapaDaCorrida.eh_bonus(id) else 5.0), ilha.esta_acesa(),
			Constantes.COR_AMARELO if not MapaDaCorrida.eh_bonus(id) else Constantes.COR_VERDE_ACIDO])
	interface.mostrar_nomes(camera, lista, camera.altura_do_mapa)


func _animar_vida(delta: float) -> void:
	for z: Array in _zumbizinhos:
		var modelo: ModeloHumanoide = z[0]
		var a: Vector3 = z[1][0]
		var b: Vector3 = z[1][1]
		var perto := camera == null or a.distance_to(camera.global_position) < LONGE or camera.altura_do_mapa > 0.3
		modelo.visible = perto
		modelo.process_mode = Node.PROCESS_MODE_INHERIT if perto else Node.PROCESS_MODE_DISABLED
		if not perto:
			continue
		z[2] = fmod(float(z[2]) + delta * 0.55 / a.distance_to(b), 2.0)
		var indo: bool = z[2] < 1.0
		modelo.position = a.lerp(b, z[2] if indo else 2.0 - z[2])
		var dir := (b - a) if indo else (a - b)
		modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-4.0 * delta))
	for par: Array in _boiando:
		var b: Array = par[1]
		var ang := _tempo * float(b[2]) + float(b[1])
		var c: Vector2 = b[0]
		(par[0] as Node3D).position = Vector3(c.x + cos(ang) * b[1], -0.75 + sin(_tempo * 0.9 + b[1]) * 0.2, c.y + sin(ang) * b[1])
		(par[0] as Node3D).rotation = Vector3(0.3 + sin(_tempo * 0.7) * 0.08, -ang, sin(_tempo * 0.8 + b[1]) * 0.12)
	var centro := (ilhas["glub_park"] as IlhaDoMapa).no_mapa(Vector3(-1.6, 0.05, 11.6))
	for c: Array in _bate_bate:
		var p: Vector2 = c[1] + c[2] * delta
		if absf(p.x) > 2.3:
			c[2].x = -signf(p.x) * absf(c[2].x)
		if absf(p.y) > 1.5:
			c[2].y = -signf(p.y) * absf(c[2].y)
		c[1] = p.clamp(Vector2(-2.3, -1.5), Vector2(2.3, 1.5))
		var no: Node3D = c[0]
		no.position = centro + Vector3(c[1].x, 0, c[1].y)
		no.rotation.y = lerp_angle(no.rotation.y, atan2(c[2].x, c[2].y), 1.0 - exp(-3.0 * delta))


# --- Entrada e saída ------------------------------------------------------------------------------------------------
func _unhandled_input(evento: InputEvent) -> void:
	if _entrando or _menu != null or (Corrida.escolha_pendente and not _em_cena):
		return
	if _em_cena:
		if evento.is_action_pressed("ui_accept") or evento.is_action_pressed("ui_cancel"):
			_pular_cena = true
		return
	if evento is InputEventMouseMotion and (evento as InputEventMouseMotion).button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
		camera.girar((evento as InputEventMouseMotion).relative * CameraDoMapa.SENSIBILIDADE)
	elif evento.is_action_pressed("entrar_na_fase"):
		entrar()
	elif evento.is_action_pressed("pular"):
		skatista.pular()
	elif evento.is_action_pressed("interagir"):
		falar()
	elif evento.is_action_pressed("pausar"):
		abrir_menu()


func abrir_menu() -> void:
	_calar()
	_menu = MenuDoMapa.new()
	interface.add_child(_menu)
	_menu.sair_pedido.connect(voltar_ao_menu)
	_menu.tree_exited.connect(func() -> void: _menu = null)


## ENTRAR ou REJOGAR na porta ao alcance: antes de entrar, a dificuldade.
func entrar() -> void:
	if _entrando or _em_cena or entrada_perto == "" or not MapaDaCorrida.pode_entrar(entrada_perto):
		return
	Audio.tocar("selecionar")
	_abrir_escolha(false)


## A câmera chega na porta e as três tábuas descem.
func _abrir_escolha(primeira_vez: bool) -> void:
	_calar()
	guardar_lugar()
	_entrando = true
	skatista.parado = true
	skatista.pedido = Vector2.ZERO
	Audio.ajustar_loop("mapa_rodas", -80.0)
	Audio.ajustar_loop("mapa_grind", -80.0)
	interface.esconder(true)
	(tapumes[entrada_perto] as TapumeDaFase).mostrar(false)
	var ilha: IlhaDoMapa = ilhas[entrada_perto]
	var porta := ilha.no_mapa(ilha.entrada)
	# Entre o skatista e a porta: a cabeça dele não fica atrás das tábuas.
	camera.mostrar(porta + Vector3(0, 3.4, 3.4), porta + Vector3(0, 2.7, -4.0))
	escolha_de_dificuldade = EscolhaDeDificuldade.criar(primeira_vez)
	escolha_de_dificuldade.escolhida.connect(_entrar_com)
	escolha_de_dificuldade.cancelada.connect(_desistir_da_entrada)
	add_child(escolha_de_dificuldade)


func _desistir_da_entrada() -> void:
	escolha_de_dificuldade.sumir()
	escolha_de_dificuldade = null
	camera.devolver()
	interface.esconder(false)
	skatista.parado = false
	_entrando = false


func _entrar_com(dificuldade: String) -> void:
	Corrida.escolher_dificuldade(dificuldade)
	Corrida.no_do_mapa = entrada_perto
	Corrida.lugar_no_mapa = []
	Corrida.salvar_checkpoint()
	Cenas.entrar_no_do_mapa(entrada_perto)


## Guarda onde o skatista está, para o Continuar.
func guardar_lugar() -> void:
	if ilha_em(skatista.position) == no_atual and skatista.estado == SkatistaDoMapa.Estado.ROLANDO:
		var p := skatista.position
		Corrida.lugar_no_mapa = [p.x, p.y, p.z, skatista.rumo()]
	else:
		Corrida.lugar_no_mapa = []


## Guarda a corrida com o skatista onde está (sair pelo menu ou fechar a janela).
func guardar() -> void:
	if not _entrando:
		guardar_lugar()
	Corrida.salvar_checkpoint()


func voltar_ao_menu() -> void:
	if _entrando:
		return
	guardar()
	_entrando = true
	Cenas.ir_para_menu()
