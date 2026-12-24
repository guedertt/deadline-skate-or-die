class_name SistemaDeRecompensas
extends Node3D
## Itens deixados no chão: gemas de XP (cor pelo valor), latinhas (moeda permanente),
## cura, ímã (puxa todos os itens) e baú (escolha extra de melhoria, deixado por minichefes).
## Os itens são reaproveitados (pool) e atraídos pelo jogador dentro do raio de coleta.

const RAIO_COLETA_BASE := 3.2
const MAXIMO_GEMAS := 260
## Chão cheio: o XP novo entra na gema mais perto, até este valor por gema; depois, na próxima.
const XP_POR_GEMA := 25.0
## Ímã: puxa o XP de até este raio (m), em ondas cada vez maiores ao longo da duração (s).
const RAIO_DO_IMA := 45.0
const DURACAO_DO_IMA := 6.0
const ONDAS_DO_IMA := 6
## Na pista bônus nível e melhorias não mudam: nada disto cai lá.
const FORA_DO_BONUS := ["xp", "fita", "bau"]
## Fita misteriosa: drop raro dos zumbis (mais comum nos elites) que abre uma escolha de 3 melhorias.
const CHANCE_FITA := 0.006
const CHANCE_FITA_ELITE := 0.18
## Elites largam cura com mais frequência.
const CHANCE_CURA_ELITE := 0.3

var jogador: Jogador
var sistema_xp: SistemaDeXP
var sistema_melhorias: SistemaDeMelhorias
var ativos: Array[Dictionary] = []
var _livres: Dictionary = {}
var _malhas: Dictionary = {}
var _materiais: Dictionary = {}
var _ima_ativo := 0.0
## Filtro opcional (tipo -> bool) de quais itens podem ser puxados agora (pista bônus de grind:
## latinha só grindando).
var filtro_de_coleta := Callable()
var _tempo := 0.0
## Fração de latinha que sobrou do multiplicador da dificuldade.
var _resto_de_latinha := 0.0


func _ready() -> void:
	add_to_group(Constantes.GRUPO_RECOMPENSAS)
	_criar_recursos()
	Eventos.inimigo_morto.connect(_ao_matar)


func configurar(novo_jogador: Jogador, xp: SistemaDeXP, melhorias: SistemaDeMelhorias) -> void:
	jogador = novo_jogador
	sistema_xp = xp
	sistema_melhorias = melhorias


func _criar_recursos() -> void:
	var gema := MalhaLowPoly.new()
	var topo := Vector3(0, 0.22, 0)
	var base := Vector3(0, -0.22, 0)
	var pontos := []
	for i in 4:
		var a := TAU * i / 4.0
		pontos.append(Vector3(cos(a), 0, sin(a)) * 0.14)
	for i in 4:
		var p1: Vector3 = pontos[i]
		var p2: Vector3 = pontos[(i + 1) % 4]
		gema.triangulo(topo, p2, p1, Color.WHITE)
		gema.triangulo(base, p1, p2, Color(0.7, 0.7, 0.7))
	_malhas["xp"] = gema.construir()
	# Latinha amassada (a moeda): verde ácido com contorno preto e um brilho leve para a noite.
	_malhas["latinha"] = ModeloDeLatinha.malha()
	# Cura: marmita de primeiros socorros (caixinha branca com cruz vermelha e alça).
	var cura := MalhaLowPoly.new()
	cura.caixa(Vector3.ZERO, Vector3(0.5, 0.34, 0.3), Color(0.95, 0.93, 0.88))
	cura.caixa(Vector3(0, 0, 0.155), Vector3(0.3, 0.09, 0.02), Color(0.9, 0.1, 0.1))
	cura.caixa(Vector3(0, 0, 0.155), Vector3(0.09, 0.26, 0.02), Color(0.9, 0.1, 0.1))
	cura.caixa(Vector3(0, 0, -0.155), Vector3(0.3, 0.09, 0.02), Color(0.9, 0.1, 0.1))
	cura.caixa(Vector3(0, 0, -0.155), Vector3(0.09, 0.26, 0.02), Color(0.9, 0.1, 0.1))
	cura.caixa(Vector3(0, 0.22, 0), Vector3(0.24, 0.05, 0.06), Color(0.2, 0.2, 0.2))
	_malhas["cura"] = cura.construir()
	# Fita misteriosa: fita cassete preta com etiqueta amarela pichada e dois carretéis.
	var fita := MalhaLowPoly.new()
	fita.caixa(Vector3.ZERO, Vector3(0.6, 0.38, 0.1), Color(0.08, 0.08, 0.1))
	fita.caixa(Vector3(0, 0.06, 0.055), Vector3(0.5, 0.18, 0.02), Color(1.0, 0.85, 0.15))
	for x: float in [-0.13, 0.13]:
		fita.caixa(Vector3(x, 0.05, 0.068), Vector3(0.08, 0.08, 0.02), Color(0.95, 0.95, 0.9))
	fita.caixa(Vector3(0, -0.12, 0.055), Vector3(0.36, 0.08, 0.02), Color(0.3, 0.3, 0.32))
	_malhas["fita"] = fita.construir()
	var ima := MalhaLowPoly.new()
	ima.caixa(Vector3(-0.12, 0, 0), Vector3(0.1, 0.36, 0.12), Color(0.9, 0.15, 0.1))
	ima.caixa(Vector3(0.12, 0, 0), Vector3(0.1, 0.36, 0.12), Color(0.2, 0.3, 0.9))
	ima.caixa(Vector3(0, 0.16, 0), Vector3(0.34, 0.1, 0.12), Color(0.6, 0.6, 0.6))
	_malhas["ima"] = ima.construir()
	var bau := MalhaLowPoly.new()
	bau.caixa(Vector3(0, 0.2, 0), Vector3(0.8, 0.45, 0.55), Color(0.45, 0.28, 0.12))
	bau.caixa(Vector3(0, 0.47, 0), Vector3(0.84, 0.12, 0.58), Color(0.35, 0.2, 0.08))
	bau.caixa(Vector3(0, 0.3, 0.285), Vector3(0.14, 0.16, 0.03), Color(1.0, 0.8, 0.2))
	bau.caixa(Vector3(0.3, 0.25, 0), Vector3(0.06, 0.5, 0.6), Color(0.3, 0.3, 0.32))
	bau.caixa(Vector3(-0.3, 0.25, 0), Vector3(0.06, 0.5, 0.6), Color(0.3, 0.3, 0.32))
	_malhas["bau"] = bau.construir()
	_materiais["xp1"] = Materiais.brilhante(Color(0.35, 0.9, 1.0), 1.6)
	_materiais["xp2"] = Materiais.brilhante(Color(0.6, 1.0, 0.25), 1.8)
	_materiais["xp3"] = Materiais.brilhante(Color(1.0, 0.35, 0.9), 2.0)
	_materiais["xp4"] = Materiais.brilhante(Color(1.0, 0.75, 0.15), 2.2)
	_materiais["latinha"] = ModeloDeLatinha.material_de_item()
	_materiais["cura"] = Materiais.personagem()
	_materiais["fita"] = Materiais.personagem()
	_materiais["ima"] = Materiais.personagem()
	_materiais["bau"] = Materiais.personagem()


# --- Drops -------------------------------------------------------------------------------------
func _ao_matar(posicao: Vector3, dados: DadosDoInimigo, elite: bool) -> void:
	var bal := BancoDeDados.balanceamento()
	var extra := jogador.atributos.chance_drop_extra if jogador else 0.0
	var valor_xp := float(dados.xp) * (4.0 if elite else 1.0)
	soltar("xp", posicao, valor_xp)
	if randf() < dados.chance_latinha * (1.0 + extra * 4.0) or elite:
		soltar("latinha", posicao, 1.0 + (3.0 if elite else 0.0) + floorf(Corrida.ciclo * 0.5))
	if randf() < bal.chance_cura + extra * 0.2 or (elite and randf() < CHANCE_CURA_ELITE):
		soltar("cura", posicao, 20.0)
	if randf() < (CHANCE_FITA_ELITE if elite else CHANCE_FITA) * (1.0 + extra * 2.0):
		soltar("fita", posicao, 1.0)
	if randf() < bal.chance_ima + extra * 0.05:
		soltar("ima", posicao, 1.0)
	if randf() < extra:
		soltar("xp", posicao, valor_xp)


## Recompensa de chefe: chuva de gemas, latinhas, cura e (minichefe) baú de melhoria.
func recompensa_de_chefe(posicao: Vector3, dados: DadosDoChefe) -> void:
	var total_xp := float(dados.xp)
	var gemas := 12
	for i in gemas:
		soltar("xp", posicao + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5)), total_xp / gemas)
	var latinhas := int(dados.latinhas * (1.0 + Corrida.ciclo * 0.5))
	for i in 6:
		soltar("latinha", posicao + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)), ceilf(latinhas / 6.0))
	soltar("cura", posicao + Vector3(1.5, 0, 0), 40.0)
	if dados.eh_mini:
		soltar("bau", posicao, 1.0)


## `parado`: fica flutuando exatamente ali, sem o pulinho de quando cai de um zumbi (latinhas
## das pistas bônus, em cima dos corrimãos). `so_no_trilho`: só quem está deslizando pega.
## Devolve o item (vazio se o valor foi somado a uma gema que já existia).
func soltar(tipo: String, posicao: Vector3, valor: float, parado := false, so_no_trilho := false) -> Dictionary:
	if tipo in FORA_DO_BONUS and Corrida.em_bonus():
		return {}
	if tipo == "xp" and _contar("xp") >= MAXIMO_GEMAS:
		_somar_nas_gemas(posicao, valor)
		return {}
	var no := _obter_no(tipo)
	var altura := 0.0 if parado else 0.55
	var item := {"tipo": tipo, "valor": valor, "no": no, "atraido": false, "velocidade": Vector3.ZERO,
		"fase": randf() * TAU, "base_y": posicao.y + altura, "vida": 0.0, "so_no_trilho": so_no_trilho}
	no.visible = true
	no.global_position = posicao + Vector3(0, altura, 0)
	if not parado:
		item["velocidade"] = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * randf_range(1.0, 2.5)
	_atualizar_material(item)
	ativos.append(item)
	return item


## Muitas gemas no chão (evita queda de desempenho): o valor se espalha pelas mais próximas. Com todas cheias, o
## resto fica na mais perto: nenhum XP some.
func _somar_nas_gemas(posicao: Vector3, valor: float) -> void:
	while valor > 0.0001:
		var perto: Dictionary = {}
		var qualquer: Dictionary = {}
		var menor := INF
		var menor_de_todas := INF
		for item in ativos:
			if item["tipo"] != "xp":
				continue
			var d := (item["no"] as Node3D).position.distance_squared_to(posicao)
			if d < menor_de_todas:
				menor_de_todas = d
				qualquer = item
			if d < menor and float(item["valor"]) < XP_POR_GEMA:
				menor = d
				perto = item
		var alvo := perto if not perto.is_empty() else qualquer
		var cabe := minf(valor, XP_POR_GEMA - float(alvo["valor"])) if not perto.is_empty() else valor
		alvo["valor"] += cabe
		valor -= cabe
		_atualizar_material(alvo)


## Tira um item do mundo sem dar nada (fileiras dos trilhos que ficaram longe).
func recolher(item: Dictionary) -> void:
	for i in ativos.size():
		if is_same(ativos[i], item):
			ativos.remove_at(i)
			_devolver(item)
			return


## Respiro entre as ondas: puxa as gemas que ficaram por perto.
func puxar_gemas(raio: float) -> void:
	for item in ativos:
		if item["tipo"] == "xp" and not item["atraido"] and not item["so_no_trilho"] \
				and FuncoesAuxiliares.distancia_horizontal((item["no"] as Node3D).global_position, jogador.global_position) < raio:
			item["atraido"] = true
			item["vida"] = maxf(item["vida"], 0.5)


## Latinhas de verdade para um valor, já com a dificuldade (guarda a fração para a próxima).
func converter_latinhas(valor: float) -> int:
	_resto_de_latinha += valor * Corrida.dificuldade().mult_latinhas
	var inteiras := int(_resto_de_latinha + 0.0001)
	_resto_de_latinha -= inteiras
	return inteiras


func _contar(tipo: String) -> int:
	var total := 0
	for item in ativos:
		if item["tipo"] == tipo:
			total += 1
	return total


func _obter_no(tipo: String) -> MeshInstance3D:
	var lista: Array = _livres.get(tipo, [])
	if not lista.is_empty():
		return lista.pop_back()
	var no := MeshInstance3D.new()
	no.mesh = _malhas[tipo]
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if tipo == "bau":
		no.scale = Vector3.ONE * 1.4
	elif tipo == "fita" or tipo == "cura":
		no.scale = Vector3.ONE * 1.25
		no.add_child(_brilho_do_item(Constantes.COR_OURO if tipo == "fita" else Color(1.0, 0.3, 0.3)))
	elif tipo == "latinha":
		no.scale = Vector3.ONE * 0.8
		no.rotation.z = deg_to_rad(-18.0)
	add_child(no)
	return no


func _atualizar_material(item: Dictionary) -> void:
	var no: MeshInstance3D = item["no"]
	match item["tipo"]:
		"xp":
			var v: float = item["valor"]
			var chave := "xp1" if v < 2.0 else ("xp2" if v < 5.0 else ("xp3" if v < 15.0 else "xp4"))
			no.material_override = _materiais[chave]
			no.scale = Vector3.ONE * clampf(0.8 + v * 0.05, 0.8, 1.8)
		_:
			no.material_override = _materiais[item["tipo"]]


func _devolver(item: Dictionary) -> void:
	var no: MeshInstance3D = item["no"]
	no.visible = false
	var lista: Array = _livres.get(item["tipo"], [])
	lista.append(no)
	_livres[item["tipo"]] = lista


# --- Atualização ----------------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_tempo += delta
	var onda_de_antes := onda_do_ima()
	_ima_ativo = maxf(_ima_ativo - delta, 0.0)
	if jogador == null:
		return
	var onda := onda_do_ima()
	if onda > 0 and onda != onda_de_antes:
		puxar_gemas(RAIO_DO_IMA * onda / ONDAS_DO_IMA)
		EfeitosVisuais.onda_de_impacto(jogador.global_position + Vector3(0, 0.1, 0), 3.0 + onda, Color(0.35, 0.9, 1.0), 0.5, 1.2)
	var alvo := jogador.global_position + Vector3(0, 0.8, 0)
	var raio := RAIO_COLETA_BASE * jogador.atributos.raio_coleta
	var raio_quadrado := raio * raio
	var vivo := jogador.pode_agir()
	var ima_de_latinha := jogador.marcos.tem("ima_de_latinha")
	var no_trilho := jogador.corrimao.no_trilho()
	for i in range(ativos.size() - 1, -1, -1):
		var item: Dictionary = ativos[i]
		var no: MeshInstance3D = item["no"]
		item["vida"] += delta
		var posicao := no.global_position
		if not item["atraido"]:
			var vel: Vector3 = item["velocidade"]
			vel = vel.move_toward(Vector3.ZERO, 4.0 * delta)
			item["velocidade"] = vel
			posicao += vel * delta
			posicao.y = item["base_y"] + sin(_tempo * 3.0 + item["fase"]) * 0.12
			no.rotation.y += delta * 2.0
			var coletavel: bool = not item["tipo"] in ["bau", "fita"] or item["vida"] > 0.8
			if item["so_no_trilho"] and not no_trilho:
				coletavel = false
			if coletavel and filtro_de_coleta.is_valid():
				coletavel = filtro_de_coleta.call(item["tipo"])
			if vivo and coletavel and item["vida"] > 0.25:
				var d2 := posicao.distance_squared_to(alvo)
				if ima_de_latinha and item["tipo"] in ["latinha", "cura", "fita"] and d2 < raio_quadrado * 9.0 and not item["so_no_trilho"]:
					item["atraido"] = true
					jogador.marcos.usou("ima_de_latinha")
				if d2 < raio_quadrado:
					item["atraido"] = true
			no.global_position = posicao
		else:
			var para := alvo - posicao
			var distancia := para.length()
			var rapidez: float = 14.0 + float(item["vida"]) * 4.0 + jogador.velocidade_horizontal()
			if distancia < 0.7:
				_coletar(item)
				ativos.remove_at(i)
				continue
			no.global_position = posicao + para / distancia * min(rapidez * delta, distancia)


func ligar_ima() -> void:
	_ima_ativo = DURACAO_DO_IMA


## 1 a ONDAS_DO_IMA enquanto ele puxa; 0 desligado.
func onda_do_ima() -> int:
	return clampi(int((DURACAO_DO_IMA - _ima_ativo) / DURACAO_DO_IMA * ONDAS_DO_IMA) + 1, 1, ONDAS_DO_IMA) if _ima_ativo > 0.0 and _ima_ativo < DURACAO_DO_IMA else 0


func _coletar(item: Dictionary) -> void:
	item["coletado"] = true
	_devolver(item)
	var valor: float = item["valor"]
	match item["tipo"]:
		"xp":
			if sistema_xp:
				sistema_xp.adicionar(valor)
			Audio.tocar("coleta_xp", -12.0, 0.15, 1.0 + min(valor, 20.0) * 0.02)
		"latinha":
			var ganho := converter_latinhas(ceilf(valor * jogador.atributos.mult_latinhas))
			Corrida.latinhas_coletadas += ganho
			Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
			Audio.tocar("coleta_moeda", -6.0, 0.1)
		"cura":
			jogador.curar(valor)
			Audio.tocar("coleta_moeda", -4.0, 0.0, 0.7)
		"ima":
			ligar_ima()
			Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "ÍMÃ! O XP de perto vem até você.", {})
			Audio.tocar("coleta_moeda", -2.0, 0.0, 1.4)
		"bau":
			# Valor 11 a 15 = baú 1 a 5 do Sufoco.
			var numero := int(valor) - 10
			Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "BAÚ DO SUCATEIRO!" if numero <= 0 else "BAÚ DO SUFOCO %d!" % numero, {})
			Audio.tocar("estrela", 0.0)
			if sistema_melhorias:
				sistema_melhorias.solicitar_escolha("bau" if numero <= 0 else "sufoco_%d" % numero)
		"fita":
			Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "FITA MISTERIOSA! Escolha uma melhoria.", {})
			Audio.tocar("estrela", -2.0, 0.0, 1.2)
			if sistema_melhorias:
				sistema_melhorias.solicitar_escolha("fita")
	if item["tipo"] == "latinha":
		Salvamento.incrementar_do_personagem("latinhas", int(valor))
	Eventos.item_coletado.emit(item["tipo"], valor)


## Halo luminoso que gira com o item (cura e fita se destacam no meio das gemas).
func _brilho_do_item(cor: Color) -> MeshInstance3D:
	var halo := MeshInstance3D.new()
	var malha := QuadMesh.new()
	malha.size = Vector2(1.1, 1.1)
	halo.mesh = malha
	var chave := "halo_%s" % cor.to_html()
	if not _materiais.has(chave):
		var sombreador := Shader.new()
		sombreador.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 cor : source_color;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float raios = 0.75 + 0.25 * sin(atan(UV.y - 0.5, UV.x - 0.5) * 8.0 + TIME * 3.0);
	ALBEDO = cor.rgb;
	ALPHA = clamp((1.0 - d) * raios, 0.0, 1.0) * cor.a;
}"""
		var material := ShaderMaterial.new()
		material.shader = sombreador
		material.set_shader_parameter("cor", Color(cor, 0.55))
		_materiais[chave] = material
	halo.material_override = _materiais[chave]
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.position = Vector3(0, 0, -0.05)
	return halo


## Atrai todos os itens (fim de fase).
func atrair_tudo() -> void:
	for item in ativos:
		if not item["tipo"] in ["bau", "fita"] and not item["so_no_trilho"]:
			item["atraido"] = true
			item["vida"] = max(item["vida"], 1.0)


func limpar() -> void:
	for item in ativos:
		_devolver(item)
	ativos.clear()
