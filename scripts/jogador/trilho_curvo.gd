class_name TrilhoCurvo
extends Trilho
## Trilho que faz curva: uma linha de pontos (bordas de tobogã em espiral, cantos do rio lento).
## Para o grind é um trilho só, do primeiro ao último ponto; `t` é a fração do caminho percorrido.

var pontos := PackedVector3Array()

var _globais := PackedVector3Array()
## Distância percorrida até cada ponto.
var _marcos := PackedFloat32Array()
var _comprimento := 0.0
var _caixa := AABB()


static func criar(novos: PackedVector3Array, nome: String) -> TrilhoCurvo:
	var t := TrilhoCurvo.new()
	t.pontos = novos
	t.ponto_a = novos[0]
	t.ponto_b = novos[novos.size() - 1]
	t.nome_superficie = nome
	return t


func atualizar() -> void:
	super()
	_medir(global_transform)


## Só o caminho, fora da árvore (as boias do rio seguem um): não entra na conta dos trilhos.
static func caminho(novos: PackedVector3Array) -> TrilhoCurvo:
	var t := criar(novos, "")
	t._medir(Transform3D.IDENTITY)
	return t


func _medir(onde: Transform3D) -> void:
	_globais.clear()
	_marcos.clear()
	_comprimento = 0.0
	for p in pontos:
		var g := onde * p
		if not _globais.is_empty():
			_comprimento += _globais[_globais.size() - 1].distance_to(g)
		_globais.append(g)
		_marcos.append(_comprimento)
	_caixa = AABB(_globais[0], Vector3.ZERO)
	for g in _globais:
		_caixa = _caixa.expand(g)


func comprimento() -> float:
	return _comprimento


func _dentro_do_circulo(centro: Vector2, raio: float) -> PackedVector2Array:
	var pedacos := PackedVector2Array()
	var passos := maxi(int(_comprimento / 0.25), 1)
	var de := -1.0
	for i in passos + 1:
		var t := float(i) / passos
		var p := ponto_em(t)
		if Vector2(p.x, p.z).distance_to(centro) <= raio:
			if de < 0.0:
				de = t
			if i == passos:
				pedacos.append(Vector2(de, 1.0))
		elif de >= 0.0:
			pedacos.append(Vector2(de, float(i - 1) / passos))
			de = -1.0
	return pedacos


## Trecho [índice, fração] em que cai o parâmetro.
func _trecho(t: float) -> Vector2:
	var d := clampf(t, 0.0, 1.0) * _comprimento
	var i := clampi(_marcos.bsearch(d) - 1, 0, _globais.size() - 2)
	var tamanho := _marcos[i + 1] - _marcos[i]
	return Vector2(i, clampf((d - _marcos[i]) / maxf(tamanho, 0.001), 0.0, 1.0))


func ponto_em(t: float) -> Vector3:
	var trecho := _trecho(t)
	var i := int(trecho.x)
	return _globais[i].lerp(_globais[i + 1], trecho.y)


## Direção no parâmetro, suavizada entre os trechos (o skatista vira sem dar tranco).
func direcao_em(t: float) -> Vector3:
	var trecho := _trecho(t)
	var i := int(trecho.x)
	var aqui := _globais[i + 1] - _globais[i]
	var ultimo := _globais.size() - 2
	var vizinho := aqui
	var peso := 0.0
	if trecho.y > 0.5 and i < ultimo:
		vizinho = _globais[i + 2] - _globais[i + 1]
		peso = (trecho.y - 0.5)
	elif trecho.y < 0.5 and i > 0:
		vizinho = _globais[i] - _globais[i - 1]
		peso = (0.5 - trecho.y)
	return aqui.normalized().lerp(vizinho.normalized(), peso).normalized()


func parametro(p: Vector3) -> float:
	var melhor := 0.0
	var menor := INF
	for i in _globais.size() - 1:
		var ab := _globais[i + 1] - _globais[i]
		var f := clampf((p - _globais[i]).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var d := (_globais[i] + ab * f).distance_squared_to(p)
		if d < menor:
			menor = d
			melhor = _marcos[i] + ab.length() * f
	return melhor / maxf(_comprimento, 0.001)


## De longe basta a caixa em volta (muita gente pergunta "qual o trilho mais perto?" por quadro).
func ponto_mais_proximo(p: Vector3) -> Vector3:
	var perto := p.clamp(_caixa.position, _caixa.end)
	if perto.distance_squared_to(p) > 36.0:
		return perto
	return ponto_em(parametro(p))
