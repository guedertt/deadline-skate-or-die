class_name GuardaDosBracos
extends SkeletonModifier3D
## Não deixa cotovelo nem mão entrar no tronco. Os clipes foram feitos para um corpo fino; o boneco geométrico é mais
## largo, então braço caído, braço cruzado e mistura de pose com clipe sumiam dentro da camiseta. Roda por último,
## depois do clipe e da PoseProcedural: mede cada junta contra a seção do tronco naquela altura e, se entrou, gira o
## braço (ou o antebraço) só o bastante para sair pelo lado mais perto.

## Grossura do braço no cotovelo e na mão (m): com o meio dele mais perto que isso, a manga já entra no tronco.
const GROSSURA_DO_COTOVELO := 0.08
const GROSSURA_DA_MAO := 0.055
## Além da grossura, um vão pequeno: de três quartos, o braço de trás aparece ao lado do corpo.
const VAO := 0.03
## Do pulso até o meio da mão.
const MEIO_DA_MAO := 0.06
const PASSADAS := 3
## Onde o antebraço é conferido, do cotovelo (0) ao meio da mão (1).
const PONTOS_DO_ANTEBRACO: Array[float] = [0.35, 0.7, 1.0]

## Perfil do tronco em repouso: [altura, meia largura, meia profundidade] de baixo para cima (CorpoGeometrico).
var perfil: Array = []

## Quanto cotovelos e mãos entravam no tronco antes e depois da correção, no último quadro (0 = nada). Os testes cobram.
var antes := 0.0
var depois := 0.0

var _ossos := {}
var _repouso := {}


func _process_modification_with_delta(_delta: float) -> void:
	var esq := get_skeleton()
	if perfil.is_empty() or esq == null:
		return
	if _ossos.is_empty():
		for nome: String in ["spine_01", "spine_02", "spine_03", "upperarm_l", "lowerarm_l", "hand_l", "upperarm_r", "lowerarm_r", "hand_r"]:
			_ossos[nome] = esq.find_bone(nome)
			_repouso[nome] = esq.get_bone_global_rest(_ossos[nome])
	antes = _enterrado(esq)
	for lado: String in ["l", "r"]:
		var braco: int = _ossos["upperarm_" + lado]
		var antebraco: int = _ossos["lowerarm_" + lado]
		var mao: int = _ossos["hand_" + lado]
		var sinal := 1.0 if lado == "l" else -1.0
		for i in PASSADAS:
			var cotovelo := esq.get_bone_global_pose(antebraco).origin
			var fora := _para_fora(esq, cotovelo, GROSSURA_DO_COTOVELO + VAO, Vector3(sinal, 0, 0))
			if fora.is_equal_approx(cotovelo):
				break
			_girar(esq, braco, cotovelo, fora)
		# O antebraço inteiro: a mão pode estar fora e o meio dele, dentro.
		for i in PASSADAS:
			var mexeu := false
			for k: float in PONTOS_DO_ANTEBRACO:
				var cotovelo := esq.get_bone_global_pose(antebraco).origin
				var ponto := cotovelo.lerp(_palma(esq, antebraco, mao), k)
				var fora := _para_fora(esq, ponto, GROSSURA_DA_MAO + VAO, Vector3(sinal * 0.4, 0, 1))
				if not fora.is_equal_approx(ponto):
					_girar(esq, antebraco, ponto, fora)
					mexeu = true
			if not mexeu:
				break
	depois = _enterrado(esq)


static func _palma(esq: Skeleton3D, antebraco: int, mao: int) -> Vector3:
	var pulso := esq.get_bone_global_pose(mao).origin
	return pulso + (pulso - esq.get_bone_global_pose(antebraco).origin).normalized() * MEIO_DA_MAO


## Gira o osso em volta da própria junta para o ponto `de` (que ele carrega) ir na direção de `ate`.
func _girar(esq: Skeleton3D, osso: int, de: Vector3, ate: Vector3) -> void:
	var pose := esq.get_bone_global_pose(osso)
	var a := (de - pose.origin).normalized()
	var b := (ate - pose.origin).normalized()
	if a.dot(b) > 0.99999 or a.dot(b) < -0.999:
		return
	pose.basis = Basis(Quaternion(a, b)) * pose.basis
	esq.set_bone_global_pose(osso, pose)


## O ponto (espaço do esqueleto) empurrado para fora do tronco; o mesmo ponto se já está fora.
func _para_fora(esq: Skeleton3D, ponto: Vector3, folga: float, preferido: Vector3) -> Vector3:
	var quadro := _quadro_do_tronco(esq, ponto)
	var p := quadro.affine_inverse() * ponto
	var raio := raio_em(perfil, p.y)
	if raio == Vector2.ZERO:
		return ponto
	raio += Vector2(folga, folga)
	var q := Vector2(p.x / raio.x, p.z / raio.y)
	if q.length_squared() >= 0.999:
		return ponto
	# Sai pelo lado em que está; bem no meio, sai pelo preferido.
	var rumo := (q + Vector2(preferido.x, preferido.z) * 0.12).normalized()
	return quadro * Vector3(rumo.x * raio.x, p.y, rumo.y * raio.y)


## Para onde o pedaço do tronco nessa altura foi (as costas dobram entre as vértebras).
func _quadro_do_tronco(esq: Skeleton3D, ponto: Vector3) -> Transform3D:
	var melhor := "spine_02"
	var menor := INF
	for nome: String in ["spine_01", "spine_02", "spine_03"]:
		var d := absf((esq.get_bone_global_pose(_ossos[nome]).affine_inverse() * ponto).length())
		if d < menor:
			menor = d
			melhor = nome
	return esq.get_bone_global_pose(_ossos[melhor]) * (_repouso[melhor] as Transform3D).affine_inverse()


## Meia largura e meia profundidade do tronco numa altura (zero = acima ou abaixo dele).
static func raio_em(linhas: Array, y: float) -> Vector2:
	if linhas.is_empty() or y < float(linhas[0][0]) or y > float(linhas[linhas.size() - 1][0]):
		return Vector2.ZERO
	for i in linhas.size() - 1:
		var a: Array = linhas[i]
		var b: Array = linhas[i + 1]
		if y <= float(b[0]):
			var t := clampf((y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0)
			return Vector2(lerpf(a[1], b[1], t), lerpf(a[2], b[2], t))
	return Vector2.ZERO


## 0 = braço inteiro (com a grossura) fora do tronco; 1 = no meio dele.
func _enterrado(esq: Skeleton3D) -> float:
	var pior := 0.0
	for lado: String in ["l", "r"]:
		var cotovelo := esq.get_bone_global_pose(_ossos["lowerarm_" + lado]).origin
		var palma := _palma(esq, _ossos["lowerarm_" + lado], _ossos["hand_" + lado])
		for k: float in [0.0] + PONTOS_DO_ANTEBRACO:
			var ponto := cotovelo.lerp(palma, k)
			var p := _quadro_do_tronco(esq, ponto).affine_inverse() * ponto
			var raio := raio_em(perfil, p.y)
			if raio != Vector2.ZERO:
				raio += Vector2.ONE * (GROSSURA_DO_COTOVELO if k == 0.0 else GROSSURA_DA_MAO)
				pior = maxf(pior, 1.0 - Vector2(p.x / raio.x, p.z / raio.y).length())
	return pior
