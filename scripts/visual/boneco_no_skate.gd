class_name BonecoNoSkate
extends Node3D
## O skatista em cima do shape, sem nada do jogo em volta: hierarquia (inclinação → giro do corpo →
## boneco e shape), IK das pernas e as poses das manobras lidas de DadosDaManobra. O jogo
## (AnimacoesDoJogador) e a filmadora do menu (EstudioDeManobra) usam ESTE nó, então a manobra do menu
## é sempre a manobra real.
##
## Eixos: frente do skate = +Z; o peito aponta para +X (base regular). O pé da frente é a perna "d".

const SUAVIDADE := 14.0
## Suavidade das poses calculadas por IK: resposta rápida para o pé acompanhar o alvo.
const SUAVIDADE_IK := 30.0
const ALTURA_PIVO := 0.16
## Altura do tampo do shape no meio (sem os kicks), relativa ao chão.
const TOPO_DO_SHAPE := ConstrutorDeSkate.ALTURA_SHAPE + 0.0125
const PE_DA_FRENTE := 0.21
const PE_DE_TRAS := -0.23
## Fração do ciclo da remada em que o pé fica no chão.
const CONTATO_DA_REMADA := 0.52
## Quanto o shape já está acima do chão da raiz durante uma manobra no ar (o ollie puxa ele junto).
const SUBIDA_NO_AR := 0.14
## Folga entre a sola e o eixo do shape com os pés soltos (o shape gira embaixo sem bater no pé).
const FOLGA_DOS_PES := 0.15
## Chaves dos quadros que não são juntas do boneco.
const PARAMETROS := ["t", "shape_pos", "shape_rot", "corpo", "pe_f", "pe_t", "cola_f", "cola_t", "agacha", "raiz"]

var inclinacao: Node3D
var giro_corpo: Node3D
var rig: ModeloHumanoide
var pivo_skate: Node3D
var skate_modelo: Node3D
var fita: FitaDeRastro
## Rastro da raridade do shape e a parte que se mexe (nulos no shape comum).
var rastro: RastroDoShape
var vida: ShapeVivo
## O que se mexe nos trucks e nas rodas (nulo nas peças paradas).
var pecas_vivas: PecasVivas
## Giro do boneco em relação ao shape: PI/2 = de lado (base de skate), 0 = de frente.
var rot_raiz := PI * 0.5
## Suavidade pedida pela última pose montada.
var suavidade := SUAVIDADE
var ajuste_postura: Dictionary = {}

var _pernas := {}  # medidas de repouso de cada perna (para a IK), por lado "l"/"r"


## Monta tudo. Chame com o nó já na árvore.
func montar(aparencia: Dictionary, postura: Dictionary, pecas: Dictionary) -> void:
	ajuste_postura = postura
	inclinacao = Node3D.new()
	inclinacao.name = "Inclinacao"
	add_child(inclinacao)
	giro_corpo = Node3D.new()
	giro_corpo.name = "GiroCorpo"
	inclinacao.add_child(giro_corpo)
	rig = ModeloHumanoide.criar(aparencia)
	giro_corpo.add_child(rig)
	rig.tocar(&"parado")
	rig.definir_influencia_pose(1.0)
	pivo_skate = Node3D.new()
	pivo_skate.name = "PivoSkate"
	pivo_skate.position = Vector3(0, ALTURA_PIVO, 0)
	giro_corpo.add_child(pivo_skate)
	skate_modelo = ConstrutorDeSkate.construir(pecas)
	skate_modelo.position = Vector3(0, -ALTURA_PIVO, 0)
	pivo_skate.add_child(skate_modelo)
	fita = FitaDeRastro.new()
	fita.name = "FitaDeRastro"
	pivo_skate.add_child(fita)
	rastro = RastroDoShape.criar(pivo_skate, fita, pecas)
	vida = skate_modelo.get_node_or_null("Vida") as ShapeVivo
	if vida:
		vida.fonte = fita
	pecas_vivas = skate_modelo.get_node_or_null("PecasVivas") as PecasVivas
	if pecas_vivas:
		pecas_vivas.fonte = fita
	rig.aplicar_imediato(pose_base())


# --- Poses ---------------------------------------------------------------------------------------
func pose_base() -> Dictionary:
	var pose := {
		"quadril_pos": Vector3(0, 0.1, 0),
		"tronco": Vector3(8, 0, 0),
		"cabeca": Vector3(0, -70, 0),
		"perna_e": Vector3(-25, 0, 14), "canela_e": Vector3(45, 0, -6),
		"perna_d": Vector3(-25, 0, -14), "canela_d": Vector3(45, 0, 6),
		"braco_e": Vector3(0, 0, 28), "antebraco_e": Vector3(-25, 0, 0),
		"braco_d": Vector3(0, 0, -28), "antebraco_d": Vector3(-25, 0, 0),
	}
	# Cada personagem tem um jeitinho próprio em cima do shape.
	for junta: String in ajuste_postura:
		pose[junta] = pose.get(junta, Vector3.ZERO) + (ajuste_postura[junta] as Vector3)
	return pose


## Voo sem manobra: pernas encolhidas com os pés colados no shape.
func pose_de_voo(pose: Dictionary) -> void:
	pes_no_shape(pose, 0.72)
	pose["braco_e"] = Vector3(0, 0, 55)
	pose["braco_d"] = Vector3(0, 0, -55)
	pose["tronco"] = Vector3(15, 0, 0)


## Manobra aérea no progresso `p` (0–1), com o shape em `giro` (graus, eixos de rotacao_prancha) e o
## corpo em `giro_do_corpo` (graus). Escreve a pose por cima de `pose` e posiciona shape e corpo.
func posar_aerea(pose: Dictionary, m: DadosDaManobra, p: float, giro: Vector3, giro_do_corpo: float) -> void:
	var q := misturar_quadros(m.quadros, p)
	if rig.tampa_da_bag and m.personagem != &"":
		rig.tampa_da_bag.abrir(0.2)  # a manobra só dele é com a bag aberta
	pose["braco_e"] = Vector3(-30, 0, 70)
	pose["braco_d"] = Vector3(-30, 0, -70)
	pose["tronco"] = Vector3(15, 0, 0)
	var corpo: Vector3 = q["corpo"]
	giro_corpo.rotation = Vector3(deg_to_rad(corpo.x), deg_to_rad(giro_do_corpo), deg_to_rad(corpo.z))
	var extra: Vector3 = q["shape_rot"]
	pivo_skate.rotation = Vector3(giro.z, giro.y, giro.x) * (PI / 180.0) + extra * (PI / 180.0)
	var subida := Vector3(0, ALTURA_PIVO + SUBIDA_NO_AR + sin(p * PI) * m.altura_shape, 0)
	# Shape enrolando num ponto fora do meio (Impossible: o pé de trás).
	var eixo := m.eixo_do_giro
	pivo_skate.position = subida + (q["shape_pos"] as Vector3) + eixo - pivo_skate.basis * eixo
	var topo := topo_local()
	var solto := subida + Vector3(0, topo + FOLGA_DOS_PES * sin(clampf(p, 0.0, 1.0) * PI), 0)
	# Shape virado (180°): o pé da frente cola na ponta que está na frente agora, seja nariz ou rabeta.
	_pousar_pes(pose, q, solto, topo, cos(deg_to_rad(giro.y)) < 0.0)
	_juntas_dos_quadros(pose, q)
	rot_raiz = deg_to_rad(float(q["raiz"]))


## Manobra contínua (grind, manual): pose de um quadro só. Devolve os alvos do shape
## {"pos", "rot"} para quem chama aproximar com a suavidade que quiser.
func posar_continua(pose: Dictionary, m: DadosDaManobra) -> Dictionary:
	var q := misturar_quadros(m.quadros, 0.0)
	pose["braco_e"] = Vector3(0, 0, 75)
	pose["braco_d"] = Vector3(0, 0, -75)
	pose["tronco"] = Vector3(12, 0, 0)
	rot_raiz = deg_to_rad(float(q["raiz"]))
	if rot_raiz == 0.0:
		pose["cabeca"] = Vector3.ZERO
	_pousar_pes(pose, q, Vector3.ZERO, topo_local())
	_juntas_dos_quadros(pose, q)
	return {"pos": Vector3(0, ALTURA_PIVO, 0) + (q["shape_pos"] as Vector3), "rot": (q["shape_rot"] as Vector3) * (PI / 180.0)}


## Remada: o corpo vira para a frente, o pé da frente fica sobre o truck dianteiro e o de trás
## desce até o chão, empurra para trás e volta pelo ar. Os pés são posicionados por IK, então o
## pé encosta no chão em qualquer personagem (as medidas vêm do esqueleto de cada um). `ciclo` vai de 0 a 1.
func posar_remada(pose: Dictionary, ciclo: float) -> void:
	suavidade = SUAVIDADE_IK
	rot_raiz = deg_to_rad(28.0)
	var tornozelo := altura_tornozelo()
	var perna := comprimento_perna()
	var alvo_tras: Vector3
	var afundar := 0.0
	var fase_bracos: float
	if ciclo < CONTATO_DA_REMADA:
		# Pé no chão, empurrando de frente para trás.
		var s := ciclo / CONTATO_DA_REMADA
		alvo_tras = Vector3(0.29, tornozelo, lerpf(0.2, -0.42, s))
		afundar = sin(s * PI)
		fase_bracos = s
	else:
		# Pé no ar, voltando para a frente.
		var s := (ciclo - CONTATO_DA_REMADA) / (1.0 - CONTATO_DA_REMADA)
		var suave := s * s * (3.0 - 2.0 * s)
		alvo_tras = Vector3(lerpf(0.29, 0.2, sin(s * PI)), tornozelo + sin(s * PI) * 0.16, lerpf(-0.42, 0.2, suave))
		fase_bracos = 1.0 - suave
	# O quadril desce o bastante para a perna de trás alcançar o chão; afunda mais no meio do empurrão.
	pose["quadril_pos"] = quadril_na_altura(tornozelo + perna * 0.9 - afundar * 0.035)
	alcancar(pose, "r", Vector3(-0.03, TOPO_DO_SHAPE + tornozelo, 0.17))
	alcancar(pose, "l", alvo_tras)
	pose["tronco"] = Vector3(20.0 + afundar * 8.0, lerpf(8.0, -8.0, fase_bracos), 0)
	pose["cabeca"] = Vector3(-6, -22, 0)
	var balanco := lerpf(-1.0, 1.0, fase_bracos)
	pose["braco_e"] = Vector3(balanco * 38.0, 0, 16)
	pose["antebraco_e"] = Vector3(-30, 0, 0)
	pose["braco_d"] = Vector3(-balanco * 38.0, 0, -16)
	pose["antebraco_d"] = Vector3(-30, 0, 0)


## Mistura os dois quadros-chave em volta de `p`. Parâmetro ausente vale o neutro (pés colados no
## começo e no fim, soltos no meio); junta ausente fica marcada para usar a da pose de voo.
static func misturar_quadros(quadros: Array[Dictionary], p: float) -> Dictionary:
	if quadros.is_empty():
		return _neutro(0.0 if p < 0.12 or p > 0.88 else 0.5)
	var i := 0
	while i < quadros.size() - 2 and p > float(quadros[i + 1]["t"]):
		i += 1
	var de := quadros[i]
	var ate := quadros[mini(i + 1, quadros.size() - 1)]
	var s := smoothstep(float(de["t"]), maxf(float(ate["t"]), float(de["t"]) + 0.001), p)
	var q := {}
	var neutro_de := _neutro(float(de["t"]))
	var neutro_ate := _neutro(float(ate["t"]))
	for chave: String in neutro_de:
		q[chave] = lerp(de.get(chave, neutro_de[chave]), ate.get(chave, neutro_ate[chave]), s)
	for junta: String in ate.merged(de):
		if not junta in PARAMETROS:
			# [valor de um lado, valor do outro, mistura]; null = a pose de voo.
			q[junta] = [de.get(junta), ate.get(junta), s]
	return q


static func _neutro(t: float) -> Dictionary:
	var colado := 1.0 if t <= 0.0 or t >= 1.0 else 0.0
	return {"shape_pos": Vector3.ZERO, "shape_rot": Vector3.ZERO, "corpo": Vector3.ZERO, "pe_f": Vector3.ZERO,
		"pe_t": Vector3.ZERO, "cola_f": colado, "cola_t": colado, "agacha": 0.62, "raiz": 90.0}


func _juntas_dos_quadros(pose: Dictionary, q: Dictionary) -> void:
	for junta: String in q:
		if junta in PARAMETROS:
			continue
		var base: Vector3 = pose.get(junta, Vector3.ZERO)
		var par: Array = q[junta]
		var a: Vector3 = par[0] if par[0] != null else base
		var b: Vector3 = par[1] if par[1] != null else base
		pose[junta] = a.lerp(b, par[2])


## Põe cada pé no seu alvo: colado no tampo (acompanha o giro do shape) ou solto em volta de `solto`
## (espaço do giro do corpo), e o quadril a `agacha` × perna acima do pé mais baixo.
func _pousar_pes(pose: Dictionary, q: Dictionary, solto: Vector3, topo: float, virado := false) -> void:
	suavidade = SUAVIDADE_IK
	var alvos := {}
	var mais_baixo := INF
	for par: Array in [["r", PE_DA_FRENTE, "pe_f", "cola_f"], ["l", PE_DE_TRAS, "pe_t", "cola_t"]]:
		var desvio: Vector3 = q[par[2]]
		var meio := Vector3(0, 0, par[1]) + desvio
		var colado := pivo_skate.transform * (Vector3(-meio.x if virado else meio.x, meio.y + topo, -meio.z if virado else meio.z))
		var alvo := (solto + meio).lerp(colado, float(q[par[3]]))
		alvos[par[0]] = alvo
		mais_baixo = minf(mais_baixo, alvo.y)
	pose["quadril_pos"] = quadril_na_altura(mais_baixo + comprimento_perna() * float(q["agacha"]), giro_corpo)
	for lado: String in alvos:
		alcancar(pose, lado, alvos[lado], giro_corpo)


func topo_local() -> float:
	return TOPO_DO_SHAPE - ALTURA_PIVO + altura_tornozelo()


# --- A pé ------------------------------------------------------------------------------------------
## Shape em pé nas costas (atrás do que a pessoa carrega: `fundo_das_costas` na aparência), em coordenadas do corpo em repouso.
func shape_nas_costas() -> void:
	skate_modelo.reparent(rig.junta("tronco"), false)
	var atras := float(rig.aparencia.get("fundo_das_costas", -0.24))
	skate_modelo.transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(90.0), 0, deg_to_rad(12.0))), Vector3(0, 1.28, atras))
	skate_modelo.scale = Vector3.ONE / maxf(rig.scale.x, 0.01)


func shape_na_mao() -> void:
	skate_modelo.reparent(rig.anexo("hand_r"), false)
	var mao := rig.posicao_repouso("hand_r")
	# Pose T: a mão direita aponta para -X; o shape sai da mão para a frente (+Z), de cutelo.
	skate_modelo.transform = Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(90.0))), mao + Vector3(-0.06, 0.0, 0.42))
	skate_modelo.scale = Vector3.ONE / maxf(rig.scale.x, 0.01)


# --- IK ------------------------------------------------------------------------------------------
## Prende os dois pés ao tampo do shape no espaço do PivoSkate (acompanha giros, inclinações e o
## shape subindo no ollie) e põe o quadril numa altura que deixa as pernas com a dobra pedida
## (fração do comprimento da perna entre o tornozelo e a pélvis).
func pes_no_shape(pose: Dictionary, fracao_perna: float) -> void:
	suavidade = SUAVIDADE_IK
	var alvo := topo_local()
	var topo := (global_transform.affine_inverse() * (pivo_skate.global_transform * Vector3(0, alvo, 0))).y
	pose["quadril_pos"] = quadril_na_altura(topo + comprimento_perna() * fracao_perna)
	alcancar(pose, "r", Vector3(0.0, alvo, PE_DA_FRENTE), pivo_skate)
	alcancar(pose, "l", Vector3(0.0, alvo, PE_DE_TRAS), pivo_skate)


## IK de duas juntas: coxa e canela de um lado ("l" ou "r") para o tornozelo alcançar um ponto
## no espaço deste nó (chão em y = 0, shape ao longo de +Z) ou de outro nó de referência.
## O joelho dobra para a frente.
func alcancar(pose: Dictionary, lado: String, alvo_local: Vector3, referencia: Node3D = null) -> void:
	var p := _dados_perna(lado)
	if p.is_empty():
		return
	var esqueleto := rig.esqueleto
	var base := referencia if referencia else self as Node3D
	var alvo := esqueleto.global_transform.affine_inverse() * (base.global_transform * alvo_local)
	var deslocamento: Vector3 = (pose.get("quadril_pos", Vector3.ZERO) as Vector3) * rig.escala_do_quadril() - Vector3(0, rig.pose.correcao_altura, 0)
	var origem: Vector3 = (p["quadril"] as Vector3) + deslocamento
	var l1: float = p["l1"]
	var l2: float = p["l2"]
	var v := alvo - origem
	var u := v.normalized()
	var d := clampf(v.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.002)
	var dica := Vector3(0, 0, 1)
	dica = (dica - u * dica.dot(u)).normalized()
	var alfa := acos(clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0))
	var coxa := (u * cos(alfa) + dica * sin(alfa)).normalized()
	var joelho := origem + coxa * l1
	var canela := (origem + u * d - joelho).normalized()
	var angulos := _angulos_da_direcao(coxa) - (p["ref"] as Vector2)
	var dobra := rad_to_deg(acos(clampf(coxa.dot(canela), -1.0, 1.0)))
	var junta := "e" if lado == "l" else "d"
	pose["perna_" + junta] = Vector3(angulos.x, 0, angulos.y)
	pose["canela_" + junta] = Vector3(dobra, 0, 0)


## Ângulos (graus, em X e Z da ordem YXZ) que levam a direção "para baixo" até a direção dada.
static func _angulos_da_direcao(d: Vector3) -> Vector2:
	return Vector2(rad_to_deg(atan2(-d.z, -d.y)), rad_to_deg(asin(clampf(d.x, -1.0, 1.0))))


func _dados_perna(lado: String) -> Dictionary:
	if _pernas.has(lado):
		return _pernas[lado]
	var quadril := rig.posicao_real("thigh_" + lado)
	var joelho := rig.posicao_real("calf_" + lado)
	var tornozelo := rig.posicao_real("foot_" + lado)
	if quadril == Vector3.ZERO or joelho == Vector3.ZERO:
		_pernas[lado] = {}
		return {}
	_pernas[lado] = {
		"quadril": quadril, "tornozelo_y": tornozelo.y,
		"l1": quadril.distance_to(joelho), "l2": joelho.distance_to(tornozelo),
		"ref": _angulos_da_direcao((joelho - quadril).normalized()),
	}
	return _pernas[lado]


## Altura do tornozelo acima da sola, já na escala do modelo.
func altura_tornozelo() -> float:
	return float(_dados_perna("l").get("tornozelo_y", 0.09)) * rig.esqueleto.global_basis.get_scale().y


func comprimento_perna() -> float:
	var p := _dados_perna("l")
	return (float(p.get("l1", 0.41)) + float(p.get("l2", 0.44))) * rig.esqueleto.global_basis.get_scale().y


## Deslocamento do quadril (espaço do esqueleto) que põe a pélvis numa altura deste nó (ou de outro).
func quadril_na_altura(altura: float, referencia: Node3D = null) -> Vector3:
	var base := referencia if referencia else self as Node3D
	var alvo := rig.esqueleto.global_transform.affine_inverse() * (base.global_transform * Vector3(0, altura, 0))
	return Vector3(0, (alvo.y - rig.posicao_real("pelvis").y + rig.pose.correcao_altura) / rig.escala_do_quadril(), 0)
