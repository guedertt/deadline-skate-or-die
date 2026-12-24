class_name ModeloHumanoide
extends Node3D
## Humanoide (skatistas, zumbis e chefes): esqueleto dos corpos-base CC0 da Quaternius com o
## corpo trocado por um boneco geométrico (CorpoGeometrico: humanos estilizados de cabeça grande,
## zumbis assimétricos), animado com os clipes da Universal Animation Library (ver
## ferramentas/importar_animacoes.gd) e com poses procedurais por cima (PoseProcedural).
##
## A aparência vem de um dicionário (ver `aparencia_padrao()`): corpo, cabelo, cores, tipo de
## roupa, estampas, nível de "zumbi", rasgos e acessórios (gorro, boné, corrente, joelheira...).
## A interface imita a do antigo RigProcedural (raiz, aplicar, definir_flash...), então os
## animadores existentes continuam funcionando.

const CORPOS := {
	"masculino": "res://recursos/modelos_3d/personagens/base/Superhero_Male_FullBody.gltf",
	"feminino": "res://recursos/modelos_3d/personagens/base/Superhero_Female_FullBody.gltf",
}
const BIBLIOTECA := "res://recursos/animacoes/humanoide.res"
## Sem dedos: usada pelos zumbis (hordas grandes).
const BIBLIOTECA_LEVE := "res://recursos/animacoes/humanoide_leve.res"
## Altura do quadril do manequim usado nas animações (o modelo é deslocado para os pés tocarem o chão).
const ALTURA_QUADRIL_ANIMACOES := 0.9167

static var _cenas: Dictionary = {}
static var _biblioteca: AnimationLibrary
static var _biblioteca_leve: AnimationLibrary

var raiz: Node3D
var esqueleto: Skeleton3D
var tocador: AnimationPlayer
var pose: PoseProcedural
var malhas: Array[GeometryInstance3D] = []
var _com_sombra := true
var aparencia: Dictionary = {}
var animacao_atual: StringName = &""
var altura_topo := 1.8
## Caixa da cabeça em repouso (coordenadas do modelo) e altura/frente dos olhos.
var cabeca := AABB(Vector3(-0.09, 1.58, -0.1), Vector3(0.18, 0.23, 0.2))
var olhos := Vector3(0, 1.7, 0.09)
## Seções do tronco (ver CorpoGeometrico) e quem mantém os braços fora dele.
var tronco: Array = []
var guarda: GuardaDosBracos
## Proporções deste corpo (null = corpo-padrão). `cabeca`, `olhos` e `posicao_repouso` são sempre do corpo-padrão: é
## nessas coordenadas que se desenha adereço, e `anexo()` converte.
var proporcoes: ProporcoesDoCorpo
## Só em quem leva a bag térmica (nula nos outros).
var tampa_da_bag: TampaDaBag
var _corpo: Node3D
var _anexos: Dictionary = {}
var _deslocamento := 0.0


static func aparencia_padrao() -> Dictionary:
	return {
		"corpo": "masculino", "cabelo": "Hair_SimpleParted", "barba": false,
		"pele": Color(0.78, 0.56, 0.42), "camisa": Color(0.3, 0.4, 0.22), "manga": null,
		"calca": Color(0.16, 0.17, 0.22), "tenis": Color(0.92, 0.9, 0.84), "sola": Color(0.95, 0.95, 0.92),
		"detalhe": Color(0.92, 0.4, 0.1), "detalhe2": Color(0.1, 0.1, 0.1), "cor_cabelo": Color(0.12, 0.08, 0.06),
		"olhos": Color(1, 1, 1), "cor_tatuagem": Color(0.08, 0.1, 0.16),
		"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 0, "estampa_calca": 0,
		"altura_tenis": 0.13, "meias": false, "luvas": false, "gola_alta": false,
		"tatuagem": 0.0, "sujeira": 0.0, "zumbi": 0.0, "rasgos": 0.0, "semente": 0.0, "brilho_olhos": 0.0,
		"gosma": Color(0.45, 0.95, 0.2), "acessorios": [], "escala": 1.0,
	}


## Cria o modelo. `animado` = false gera só a malha (miniaturas), sem AnimationPlayer.
## `leve` usa a biblioteca sem dedos (hordas).
static func criar(dados_aparencia: Dictionary, animado: bool = true, leve: bool = false) -> ModeloHumanoide:
	var modelo := ModeloHumanoide.new()
	modelo.name = "ModeloHumanoide"
	modelo._montar(dados_aparencia, animado, leve)
	return modelo


func _montar(dados_aparencia: Dictionary, animado: bool, leve: bool = false) -> void:
	raiz = self
	aparencia = aparencia_padrao()
	aparencia.merge(dados_aparencia, true)
	var corpo: String = aparencia["corpo"] if CORPOS.has(aparencia["corpo"]) else "masculino"
	_corpo = (_cena(CORPOS[corpo]) as PackedScene).instantiate()
	_corpo.name = "Corpo"
	add_child(_corpo)
	esqueleto = _corpo.find_children("*", "Skeleton3D", true, false)[0]
	var instancias := esqueleto.find_children("*", "MeshInstance3D", false, false)
	var corpo_malha: MeshInstance3D = null
	for m: MeshInstance3D in instancias:
		if corpo_malha == null or m.mesh.surface_get_array_len(0) > corpo_malha.mesh.surface_get_array_len(0):
			corpo_malha = m
	# O corpo realista vira boneco geométrico (direção de arte v4): mesma skin e esqueleto, então
	# as animações continuam valendo. Olhos e sobrancelhas originais saem (o boneco tem os seus).
	for m: MeshInstance3D in instancias:
		if m != corpo_malha:
			m.free()
	proporcoes = ProporcoesDoCorpo.de(aparencia, esqueleto, corpo_malha.skin)
	var boneco := CorpoGeometrico.construir(aparencia, esqueleto, corpo_malha.skin, proporcoes)
	var quadril := esqueleto.get_bone_global_rest(esqueleto.find_bone("pelvis")).origin.y
	if proporcoes:
		proporcoes.vestir(esqueleto)
		corpo_malha.skin = proporcoes.pele
	corpo_malha.mesh = boneco["malha"]
	corpo_malha.name = "Boneco"
	var material := CorpoGeometrico.material(aparencia)
	corpo_malha.set_surface_override_material(0, material)
	corpo_malha.set_surface_override_material(1, material)
	cabeca = boneco["cabeca"]
	olhos = boneco["olhos"]
	altura_topo = boneco["topo"]
	tronco = boneco["tronco"]
	malhas.append(corpo_malha)
	if aparencia.has("contorno"):
		ContornoDoCorpo.prender(self, float(aparencia["contorno"]))
	# Pés no chão: as animações usam o quadril do manequim.
	_deslocamento = quadril - ALTURA_QUADRIL_ANIMACOES
	if proporcoes:
		# Perna mais curta ou mais comprida: o quadril dos clipes sobe e desce na mesma medida.
		esqueleto.motion_scale = proporcoes.quadril
		_deslocamento *= proporcoes.quadril
	_corpo.position.y = _deslocamento
	scale = Vector3.ONE * float(aparencia["escala"])
	if animado:
		tocador = AnimationPlayer.new()
		tocador.name = "Animacoes"
		_corpo.add_child(tocador)
		tocador.root_node = NodePath("..")
		if float(aparencia["zumbi"]) > 0.5:
			PassosBizarros.por_na_biblioteca(_biblioteca_animacoes(leve), _corpo, esqueleto)
		tocador.add_animation_library(&"", _biblioteca_animacoes(leve))
		tocador.playback_default_blend_time = 0.15
		tocador.deterministic = false
		# A pose procedural só fica pendurada no esqueleto enquanto tem influência: com qualquer
		# modificador presente, o Skeleton3D recalcula todos os ossos em todo quadro (caro em hordas).
		if aparencia.has("jeito"):
			esqueleto.add_child(JeitoDoCorpo.criar(aparencia["jeito"]))
		if aparencia.has("batida"):
			BalancoDaBatida.prender(self, float(aparencia["batida"]))
		pose = PoseProcedural.new()
		pose.name = "PoseProcedural"
		pose.correcao_altura = _deslocamento
		pose.escala_do_quadril = escala_do_quadril()
		pose.influence = 0.0
	if "bag_entrega" in aparencia["acessorios"]:
		tampa_da_bag = TampaDaBag.prender(self)
	for m in malhas:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


# --- Animação --------------------------------------------------------------------------------
## Toca um clipe da biblioteca (nomes em português, ver importar_animacoes.gd).
func tocar(nome: StringName, mistura: float = 0.15, velocidade: float = 1.0, reiniciar: bool = false) -> void:
	if tocador == null:
		return
	if not tocador.has_animation(nome):
		return
	tocador.speed_scale = velocidade
	if animacao_atual == nome and not reiniciar and tocador.is_playing():
		return
	animacao_atual = nome
	tocador.play(nome, mistura)
	if reiniciar:
		tocador.seek(0.0, true)


func tem_animacao(nome: StringName) -> bool:
	return tocador != null and tocador.has_animation(nome)


func duracao(nome: StringName) -> float:
	return tocador.get_animation(nome).length if tem_animacao(nome) else 0.0


## Peso da pose procedural sobre o clipe (0 = só clipe, 1 = só pose).
func definir_influencia_pose(valor: float) -> void:
	if pose == null:
		return
	pose.influence = clampf(valor, 0.0, 1.0)
	var ligada := pose.influence > 0.001
	if ligada and pose.get_parent() == null:
		esqueleto.add_child(pose)
		if guarda:
			esqueleto.move_child(guarda, -1)  # ele confere a pose pronta
	elif not ligada and pose.get_parent() != null:
		esqueleto.remove_child(pose)


## Liga a conferência que mantém cotovelos e mãos fora do tronco (cutscenes: poucos bonecos, vistos de perto).
func guardar_bracos() -> void:
	if guarda:
		return
	guarda = GuardaDosBracos.new()
	guarda.name = "GuardaDosBracos"
	guarda.perfil = tronco
	esqueleto.add_child(guarda)


func influencia_pose() -> float:
	return pose.influence if pose and pose.get_parent() != null else 0.0


func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_PREDELETE and pose and is_instance_valid(pose) and pose.get_parent() == null:
		pose.free()


## Compatível com RigProcedural: define a pose-alvo (e liga a pose procedural se estava desligada).
func aplicar(nova_pose: Dictionary, suavidade: float, _delta: float = 0.0) -> void:
	if pose == null:
		return
	pose.definir_alvo(nova_pose, suavidade)


func aplicar_imediato(nova_pose: Dictionary) -> void:
	if pose:
		pose.aplicar_imediato(nova_pose)


# --- Efeitos ---------------------------------------------------------------------------------
func definir_flash(valor: float) -> void:
	for m in malhas:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("flash", valor)


func definir_tinta(cor: Color) -> void:
	if cor.a <= 0.0:
		cor = Color(1, 1, 1, 1)
	for m in malhas:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("tinta", cor)


func definir_brilho(valor: float) -> void:
	for m in malhas:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("brilho_extra", valor)


func definir_sombras(ativas: bool) -> void:
	if ativas == _com_sombra:
		return
	_com_sombra = ativas
	for m in malhas:
		if is_instance_valid(m):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ativas else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# --- Anexos ----------------------------------------------------------------------------------
## Nó que acompanha um osso e usa as coordenadas do modelo em repouso (+Z frente, Y para cima,
## origem nos pés): um filho na posição P fica onde P estaria no corpo em repouso e passa a seguir
## o osso. Também aceita os nomes das juntas antigas ("tronco", "cabeca"...).
func junta(nome: String) -> Node3D:
	var osso := nome
	match nome:
		"quadril": osso = "pelvis"
		"tronco": osso = "spine_03"
		"cabeca": osso = "Head"
		"braco_e": osso = "upperarm_l"
		"braco_d": osso = "upperarm_r"
		"antebraco_e", "mao_e": osso = "hand_l"
		"antebraco_d", "mao_d": osso = "hand_r"
		"perna_e": osso = "thigh_l"
		"perna_d": osso = "thigh_r"
		"canela_e": osso = "calf_l"
		"canela_d": osso = "calf_r"
	return anexo(osso)


## `vestido` = peça que abraça o corpo (joelheira, colete, pulseira): engrossa e estica junto com ele. Sem isso, a peça
## vai junto sem mudar de tamanho (shape nas costas, coisa na mão).
func anexo(osso: String, vestido := false) -> Node3D:
	vestido = vestido and proporcoes != null and osso != "Head"
	var chave := osso + ("|v" if vestido else "")
	if _anexos.has(chave):
		return _anexos[chave]
	var indice := esqueleto.find_bone(osso)
	if indice < 0:
		return self
	var preso := BoneAttachment3D.new()
	preso.name = "Anexo_" + osso + ("_vestido" if vestido else "")
	preso.bone_name = osso
	esqueleto.add_child(preso)
	var alinhado := Node3D.new()
	alinhado.name = "Alinhado"
	alinhado.transform = esqueleto.get_bone_global_rest(indice).affine_inverse()
	if proporcoes:
		alinhado.transform *= proporcoes.do_anexo(osso, vestido)
	preso.add_child(alinhado)
	_anexos[chave] = alinhado
	return alinhado


## Quanto o quadril deste corpo fica mais alto ou mais baixo que o do corpo-padrão ("quadril_pos" das poses vale para o padrão).
func escala_do_quadril() -> float:
	return proporcoes.quadril if proporcoes else 1.0


## Posição de repouso de um osso no corpo-padrão (para posicionar acessórios dentro de um `anexo`).
func posicao_repouso(osso: String) -> Vector3:
	return proporcoes.antes.get(osso, Vector3.ZERO) if proporcoes else posicao_real(osso)


## Posição de repouso de um osso neste corpo, com as proporções dele (IK das pernas).
func posicao_real(osso: String) -> Vector3:
	var indice := esqueleto.find_bone(osso)
	return esqueleto.get_bone_global_rest(indice).origin if indice >= 0 else Vector3.ZERO


## Um ponto do corpo-padrão preso ao osso, no mundo e na pose de agora.
func no_mundo(ponto: Vector3, osso: String) -> Vector3:
	var i := esqueleto.find_bone(osso)
	var t := esqueleto.get_bone_global_pose(i) * esqueleto.get_bone_global_rest(i).affine_inverse()
	if proporcoes:
		t *= proporcoes.do_anexo(osso)
	return esqueleto.global_transform * (t * ponto)


## Altura da cabeça (com cabelo e chapéu) no tamanho em que ela aparece.
func altura_da_cabeca() -> float:
	return cabeca.size.y * scale.y * (proporcoes.cabeca if proporcoes else 1.0)


## Prende uma malha desenhada em coordenadas do modelo em repouso a um osso.
func adicionar_malha_no_osso(osso: String, malha: Mesh, material: Material = null) -> MeshInstance3D:
	var alvo := anexo(osso, true)
	var instancia := MeshInstance3D.new()
	instancia.mesh = malha
	instancia.material_override = material if material else Materiais.personagem()
	alvo.add_child(instancia)
	if instancia.material_override is ShaderMaterial:
		malhas.append(instancia)
	return instancia


# --- Montagem interna ------------------------------------------------------------------------
## Gira o corpo dentro do modelo (ex.: de lado em cima de um skate) sem girar os adereços da raiz.
func girar_corpo(graus: float) -> void:
	_corpo.rotation.y = deg_to_rad(graus)


## Sobe o corpo (ex.: em cima de um skate) mantendo a correção de altura do quadril.
func elevar_corpo(altura: float) -> void:
	_corpo.position.y = _deslocamento + altura


## Gera de antemão malhas e materiais de uma aparência (evita engasgos no meio da partida).
static func preaquecer(dados_aparencia: Dictionary) -> void:
	var modelo := criar(dados_aparencia, false)
	modelo.free()


static func _cena(caminho: String) -> PackedScene:
	if not _cenas.has(caminho):
		_cenas[caminho] = load(caminho)
	return _cenas[caminho]


static func _biblioteca_animacoes(leve: bool = false) -> AnimationLibrary:
	if leve:
		if _biblioteca_leve == null:
			_biblioteca_leve = load(BIBLIOTECA_LEVE)
		return _biblioteca_leve
	if _biblioteca == null:
		_biblioteca = load(BIBLIOTECA)
	return _biblioteca
