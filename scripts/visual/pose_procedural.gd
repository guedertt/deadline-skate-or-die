class_name PoseProcedural
extends SkeletonModifier3D
## Aplica poses procedurais (dicionários "junta → rotação em graus") sobre o esqueleto real
## do humanoide, por cima do clipe de animação que estiver tocando.
##
## As poses usam as juntas simplificadas do jogo — quadril, tronco, cabeca, braco_e/d,
## antebraco_e/d, perna_e/d, canela_e/d — com rotações no espaço do personagem (+Z frente,
## +X lado esquerdo, Y para cima) a partir de uma pose de referência "em pé, braços caídos".
## Isso permite descrever posturas de skate, grind, queda, chutes etc. sem se preocupar com
## os eixos de cada osso. "quadril_pos" desloca o quadril (metros, espaço do personagem).
## A influência (0–1) mistura a pose procedural com o clipe de baixo.

## Junta simplificada de cada osso. Ossos intermediários seguem a junta mais próxima, de modo
## que a coluna e os ombros acompanham o tronco e pés/mãos acompanham canela/antebraço.
const MAPA := {
	"pelvis": "quadril",
	"spine_01": "tronco", "spine_02": "tronco", "spine_03": "tronco", "neck_01": "tronco",
	"clavicle_l": "tronco", "clavicle_r": "tronco",
	"Head": "cabeca",
	"upperarm_l": "braco_e", "lowerarm_l": "antebraco_e", "hand_l": "antebraco_e",
	"upperarm_r": "braco_d", "lowerarm_r": "antebraco_d", "hand_r": "antebraco_d",
	"thigh_l": "perna_e", "calf_l": "canela_e", "foot_l": "canela_e",
	"thigh_r": "perna_d", "calf_r": "canela_d", "foot_r": "canela_d",
}
const PAIS := {
	"quadril": "", "tronco": "quadril", "cabeca": "tronco",
	"braco_e": "tronco", "antebraco_e": "braco_e", "braco_d": "tronco", "antebraco_d": "braco_d",
	"perna_e": "quadril", "canela_e": "perna_e", "perna_d": "quadril", "canela_d": "perna_d",
}
const ORDEM_JUNTAS := ["quadril", "tronco", "cabeca", "braco_e", "antebraco_e", "braco_d",
	"antebraco_d", "perna_e", "canela_e", "perna_d", "canela_d"]
const DE_BAIXO := ["quadril", "perna_e", "canela_e", "perna_d", "canela_d"]
## Inclinação dos braços caídos na pose de referência (graus para fora).
const ABERTURA_BRACOS := 7.0

var suavidade := 14.0
## Descida extra do quadril (compensa o deslocamento vertical do modelo).
var correcao_altura := 0.0
## "quadril_pos" é escrito para o corpo-padrão; pernas curtas descem menos e compridas, mais.
var escala_do_quadril := 1.0
## Só da cintura para cima: quadril e pernas continuam no clipe (falar ou apontar andando).
var so_em_cima := false

var _ossos: PackedInt32Array = []       # ossos afetados, em ordem hierárquica
var _juntas_dos_ossos: PackedStringArray = []
var _pais_dos_ossos: PackedInt32Array = []  # índice em _ossos do pai afetado (-1 = usa pose atual)
var _ref_global: Array[Basis] = []      # base global de cada osso na pose de referência
var _ref_local_pos: PackedVector3Array = []
var _pelvis := -1
var _raiz_global := Transform3D.IDENTITY
var _ref_pelvis_modelo := Vector3.ZERO
var _atual: Dictionary = {}
var _alvo: Dictionary = {}
var _quadril_atual := Vector3.ZERO
var _quadril_alvo := Vector3.ZERO
var _pronto := false
var _imediato := false


func _ready() -> void:
	_preparar()


## Define a pose-alvo; a pose atual se aproxima dela suavemente a cada quadro.
func definir_alvo(pose: Dictionary, nova_suavidade: float = -1.0) -> void:
	_alvo = pose
	_quadril_alvo = pose.get("quadril_pos", Vector3.ZERO)
	if nova_suavidade > 0.0:
		suavidade = nova_suavidade


## Salta direto para a pose (sem transição).
func aplicar_imediato(pose: Dictionary) -> void:
	definir_alvo(pose)
	_imediato = true


## Fora da árvore (PassosBizarros assa os clipes assim), o esqueleto é o próprio pai.
func _esqueleto() -> Skeleton3D:
	return get_skeleton() if is_inside_tree() else get_parent() as Skeleton3D


func _preparar() -> void:
	var esqueleto := _esqueleto()
	if esqueleto == null:
		return
	# Pose de referência: repouso com os braços caídos ao lado do corpo.
	var n := esqueleto.get_bone_count()
	var locais: Array[Transform3D] = []
	locais.resize(n)
	for i in n:
		locais[i] = esqueleto.get_bone_rest(i)
	var globais := _globais(esqueleto, locais)
	for lado in ["l", "r"]:
		var braco := esqueleto.find_bone("upperarm_" + lado)
		var antebraco := esqueleto.find_bone("lowerarm_" + lado)
		if braco < 0 or antebraco < 0:
			continue
		var direcao := (globais[antebraco].origin - globais[braco].origin).normalized()
		var sinal := 1.0 if lado == "l" else -1.0
		var alvo := Vector3(sin(deg_to_rad(ABERTURA_BRACOS)) * sinal, -cos(deg_to_rad(ABERTURA_BRACOS)), 0.0).normalized()
		var giro := Basis(Quaternion(direcao, alvo))
		var nova_global := Basis(giro * globais[braco].basis)
		var pai := esqueleto.get_bone_parent(braco)
		locais[braco].basis = globais[pai].basis.inverse() * nova_global
		globais = _globais(esqueleto, locais)
	_ossos.clear()
	_juntas_dos_ossos.clear()
	_pais_dos_ossos.clear()
	_ref_global.clear()
	_ref_local_pos.clear()
	# Ordem hierárquica: o índice do osso no Skeleton3D já respeita pai antes de filho.
	var indices: Array[int] = []
	for nome: String in MAPA:
		var i := esqueleto.find_bone(nome)
		if i >= 0:
			indices.append(i)
	indices.sort()
	for i in indices:
		_ossos.append(i)
		_juntas_dos_ossos.append(MAPA[esqueleto.get_bone_name(i)])
		_ref_global.append(globais[i].basis.orthonormalized())
		_ref_local_pos.append(locais[i].origin)
		var pai := esqueleto.get_bone_parent(i)
		_pais_dos_ossos.append(indices.find(pai))
	_pelvis = esqueleto.find_bone("pelvis")
	var raiz := esqueleto.get_bone_parent(_pelvis)
	_raiz_global = globais[raiz] if raiz >= 0 else Transform3D.IDENTITY
	_ref_pelvis_modelo = globais[_pelvis].origin
	_pronto = true


func _globais(esqueleto: Skeleton3D, locais: Array[Transform3D]) -> Array[Transform3D]:
	var globais: Array[Transform3D] = []
	globais.resize(locais.size())
	for i in locais.size():
		var pai := esqueleto.get_bone_parent(i)
		globais[i] = locais[i] if pai < 0 else globais[pai] * locais[i]
	return globais


func _process_modification_with_delta(delta: float) -> void:
	if not _pronto:
		_preparar()
		if not _pronto:
			return
	var esqueleto := _esqueleto()
	var fator := 1.0 if _imediato else 1.0 - exp(-suavidade * delta)
	_imediato = false
	# Suaviza a pose atual em direção ao alvo e monta as rotações globais das juntas.
	var globais_juntas := {}
	for junta: String in ORDEM_JUNTAS:
		var alvo: Vector3 = _alvo.get(junta, Vector3.ZERO)
		var atual: Vector3 = _atual.get(junta, Vector3.ZERO)
		atual = atual.lerp(alvo, fator)
		_atual[junta] = atual
		var local := Basis.from_euler(atual * (PI / 180.0))
		var pai: String = PAIS[junta]
		globais_juntas[junta] = local if pai == "" else (globais_juntas[pai] as Basis) * local
	_quadril_atual = _quadril_atual.lerp(_quadril_alvo, fator)
	# Converte para poses locais dos ossos.
	var globais_ossos: Array[Basis] = []
	globais_ossos.resize(_ossos.size())
	for k in _ossos.size():
		var osso := _ossos[k]
		if so_em_cima and _juntas_dos_ossos[k] in DE_BAIXO:
			globais_ossos[k] = esqueleto.get_bone_global_pose(osso).basis.orthonormalized()
			continue
		var desejada: Basis = (globais_juntas[_juntas_dos_ossos[k]] as Basis) * _ref_global[k]
		globais_ossos[k] = desejada
		var indice_pai := _pais_dos_ossos[k]
		var base_pai: Basis
		if indice_pai >= 0:
			base_pai = globais_ossos[indice_pai]
		else:
			var pai := esqueleto.get_bone_parent(osso)
			base_pai = _raiz_global.basis if pai >= 0 and pai == esqueleto.get_bone_parent(_pelvis) else esqueleto.get_bone_global_pose(pai).basis
		var local := (base_pai.inverse() * desejada).orthonormalized()
		esqueleto.set_bone_pose_rotation(osso, local.get_rotation_quaternion())
		if osso == _pelvis:
			var alvo_modelo := _ref_pelvis_modelo + _quadril_atual * escala_do_quadril + Vector3(0, -correcao_altura, 0)
			esqueleto.set_bone_pose_position(osso, _raiz_global.affine_inverse() * alvo_modelo)
		else:
			esqueleto.set_bone_pose_position(osso, _ref_local_pos[k])
