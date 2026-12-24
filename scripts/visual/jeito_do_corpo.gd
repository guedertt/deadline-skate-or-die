class_name JeitoDoCorpo
extends SkeletonModifier3D
## O jeito de cada skatista ficar em pé e andar, por dado (`aparencia.jeito`), somado ao clipe que estiver tocando:
## a Rata agachada, o Tijolo parado como parede, o Corre que nunca para quieto. Roda antes da PoseProcedural, então em
## cima do shape (pose inteira) ele não aparece e nenhum pé sai do lugar.
##
## jeito = {"pose": {junta: graus}, "desce": metros, "balanco": {junta: graus}, "ritmo": vezes por segundo}

const OSSOS := {"tronco": "spine_01", "cabeca": "Head", "braco_e": "upperarm_l", "antebraco_e": "lowerarm_l", "braco_d": "upperarm_r",
	"antebraco_d": "lowerarm_r", "perna_e": "thigh_l", "canela_e": "calf_l", "pe_e": "foot_l", "perna_d": "thigh_r", "canela_d": "calf_r", "pe_d": "foot_r"}

var _pose := {}
var _balanco := {}
var _desce := 0.0
var _ritmo := 1.0
var _t := 0.0


static func criar(jeito: Dictionary) -> JeitoDoCorpo:
	var j := JeitoDoCorpo.new()
	j.name = "Jeito"
	j._pose = jeito.get("pose", {})
	j._balanco = jeito.get("balanco", {})
	j._desce = jeito.get("desce", 0.0)
	j._ritmo = jeito.get("ritmo", 1.0)
	return j


func _process_modification_with_delta(delta: float) -> void:
	var esq := get_skeleton()
	if esq == null:
		return
	_t += delta
	if _desce > 0.0:
		var pelvis := esq.find_bone("pelvis")
		esq.set_bone_pose_position(pelvis, esq.get_bone_pose_position(pelvis) + esq.get_bone_global_rest(esq.get_bone_parent(pelvis)).basis.inverse() * Vector3(0, -_desce, 0))
	for junta: String in OSSOS:
		var graus: Vector3 = _pose.get(junta, Vector3.ZERO)
		if _balanco.has(junta):
			# Duas ondas de tempo diferente: não vira pêndulo.
			var fase := float(OSSOS.keys().find(junta)) * 1.7
			graus += (_balanco[junta] as Vector3) * (sin(_t * TAU * _ritmo + fase) * 0.7 + sin(_t * TAU * _ritmo * 0.37 + fase * 2.0) * 0.3)
		if graus == Vector3.ZERO:
			continue
		var osso := esq.find_bone(OSSOS[junta])
		var pose := esq.get_bone_global_pose(osso)
		pose.basis = Basis.from_euler(graus * (PI / 180.0)) * pose.basis
		esq.set_bone_global_pose(osso, pose)
