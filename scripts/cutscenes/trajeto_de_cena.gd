class_name TrajetoDeCena
extends RefCounted
## Um caminho para boneco, objeto ou câmera de cutscene: pontos ligados por uma curva suave, percorridos
## em velocidade constante. `amostra(p)` devolve o lugar e `direcao(p)` para onde se vai (p de 0 a 1).

const DIVISOES := 8

var comprimento := 0.0
var _pontos: PackedVector3Array = []
var _acumulado: PackedFloat32Array = []


## `curvo` = false liga os pontos com retas (telhado, corrimão, queda).
func _init(pontos: Array, curvo := true) -> void:
	var n := pontos.size()
	if n == 0:
		pontos = [Vector3.ZERO]
		n = 1
	_pontos.append(pontos[0])
	for i in n - 1:
		var a: Vector3 = pontos[i]
		var b: Vector3 = pontos[i + 1]
		if not curvo or n < 3:
			_pontos.append(b)
			continue
		var antes: Vector3 = pontos[i - 1] if i > 0 else a - (b - a)
		var depois: Vector3 = pontos[i + 2] if i + 2 < n else b + (b - a)
		for k in range(1, DIVISOES + 1):
			_pontos.append(a.cubic_interpolate(b, antes, depois, float(k) / DIVISOES))
	_acumulado.append(0.0)
	for i in range(1, _pontos.size()):
		comprimento += _pontos[i].distance_to(_pontos[i - 1])
		_acumulado.append(comprimento)


func amostra(p: float) -> Vector3:
	if _pontos.size() < 2 or comprimento < 0.0001:
		return _pontos[-1]
	var s := clampf(p, 0.0, 1.0) * comprimento
	var i := clampi(_acumulado.bsearch(s) - 1, 0, _pontos.size() - 2)
	var trecho := _acumulado[i + 1] - _acumulado[i]
	return _pontos[i].lerp(_pontos[i + 1], clampf((s - _acumulado[i]) / maxf(trecho, 0.0001), 0.0, 1.0))


func direcao(p: float) -> Vector3:
	var e := 0.02
	return amostra(minf(p + e, 1.0)) - amostra(maxf(minf(p + e, 1.0) - 2.0 * e, 0.0))


func fim() -> Vector3:
	return _pontos[-1]
