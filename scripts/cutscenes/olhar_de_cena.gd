class_name OlharDeCena
extends SkeletonModifier3D
## Vira só a cabeça para um ponto do mundo, por cima do clipe ou da pose que estiver tocando. O pescoço tem
## limite: passou dele, a cabeça vai até onde dá e o corpo continua como está.

const LIMITE_LADO := 72.0
const LIMITE_CIMA := 34.0

## Para onde olhar (mundo) e com que peso. Sem alvo, a cabeça volta sozinha ao que a animação manda.
var alvo := Vector3.ZERO
var com_alvo := false
## Balanço da cabeça de quem está falando (graus).
var aceno := 0.0
var _peso := 0.0
var _lado := 0.0
var _altura := 0.0
var _cabeca := -1
var _peito := -1
var _ref_cabeca := Basis.IDENTITY
var _ref_peito := Basis.IDENTITY


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	if _cabeca < 0:
		_cabeca = esqueleto.find_bone("Head")
		_peito = esqueleto.find_bone("spine_03")
		if _cabeca < 0 or _peito < 0:
			return
		_ref_cabeca = esqueleto.get_bone_global_rest(_cabeca).basis.orthonormalized()
		_ref_peito = esqueleto.get_bone_global_rest(_peito).basis.orthonormalized()
	_peso = move_toward(_peso, 1.0 if com_alvo else 0.0, delta * 4.0)
	if _peso <= 0.001:
		return
	var atual := esqueleto.get_bone_global_pose(_cabeca)
	var peito := esqueleto.get_bone_global_pose(_peito).basis.orthonormalized() * _ref_peito.inverse()
	var frente := peito * Vector3.BACK
	var lado_do_peito := atan2(frente.x, frente.z)
	if com_alvo:
		var d := esqueleto.global_transform.affine_inverse() * alvo - atual.origin
		var quer := clampf(wrapf(atan2(d.x, d.z) - lado_do_peito, -PI, PI), -deg_to_rad(LIMITE_LADO), deg_to_rad(LIMITE_LADO))
		var sobe := clampf(-atan2(d.y - 0.12, maxf(Vector2(d.x, d.z).length(), 0.2)), -deg_to_rad(LIMITE_CIMA), deg_to_rad(LIMITE_CIMA))
		var fator := 1.0 - exp(-7.0 * delta)
		_lado = lerpf(_lado, quer, fator)
		_altura = lerpf(_altura, sobe, fator)
	var desejada := Basis.from_euler(Vector3(_altura + deg_to_rad(aceno), lado_do_peito + _lado, 0.0)) * _ref_cabeca
	var global := Transform3D(Basis(atual.basis.get_rotation_quaternion().slerp(desejada.get_rotation_quaternion(), _peso)), atual.origin)
	esqueleto.set_bone_global_pose(_cabeca, global)
