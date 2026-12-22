class_name RostoDeChefe
extends RefCounted
## O rosto de cada chefe em relevo baixo, para pregar no tapume da fase: silhueta preta até a vitória,
## pintado depois. Cabe num quadrado de 2 × 2 em volta da origem, olhando para +Z.

const PRETO := Color(0.09, 0.08, 0.09)


static func criar(id: String, pintado: bool) -> MeshInstance3D:
	var r := RostoDeChefe.new()
	r._pintado = pintado
	match id:
		"zelador":
			r._zelador()
		"rei_do_transito":
			r._rei_do_transito()
		"mae_do_metro":
			r._mae_do_metro()
		"glubao":
			r._glubao()
		"a_prensa":
			r._a_prensa()
		_:
			r._pro_morto()
	return r._m.instancia()


var _m := MalhaLowPoly.new()
var _pintado := false


func _cor(cor: Color) -> Color:
	return cor if _pintado else PRETO


## `detalhe` = coisa de dentro do rosto: na silhueta não aparece.
func _caixa(x: float, y: float, l: float, a: float, cor: Color, giro := 0.0, camada := 1, detalhe := true) -> void:
	if detalhe and not _pintado:
		return
	_m.caixa(Vector3(x, y, camada * 0.05), Vector3(l, a, 0.08), _cor(cor), Vector3(0, 0, giro))


func _disco(x: float, y: float, rx: float, ry: float, cor: Color, camada := 1, detalhe := true, lados := 10) -> void:
	if detalhe and not _pintado:
		return
	var c := Vector3(x, y, camada * 0.05 + 0.045)
	for i in lados:
		var a := TAU * i / lados
		var b := TAU * (i + 1) / lados
		var pa := c + Vector3(cos(a) * rx, sin(a) * ry, 0)
		var pb := c + Vector3(cos(b) * rx, sin(b) * ry, 0)
		_m._triangulo_orientado(c, pa, pb, _cor(cor), Vector3.BACK)
		_m.quad(pa - Vector3(0, 0, 0.09), pb - Vector3(0, 0, 0.09), pb, pa, _cor(cor).darkened(0.3), pa + pb - c * 2.0)


func _olhos(y: float, abertura: float, cor: Color, raio := 0.17) -> void:
	for lado: float in [-1.0, 1.0]:
		_disco(abertura * lado, y, raio, raio * 0.9, cor, 3)
		_disco(abertura * lado * 0.92, y - 0.02, raio * 0.35, raio * 0.4, PRETO, 4)


func _boca(y: float, l: float, dentes: int, cor := Color(0.2, 0.04, 0.06)) -> void:
	_caixa(0, y, l, 0.24, cor, 0, 3)
	for i in dentes:
		_caixa(-l * 0.42 + l * 0.84 * i / maxf(dentes - 1, 1), y + (0.06 if i % 2 else -0.05), 0.1, 0.13, Color(0.92, 0.88, 0.7), 0, 4)


func _zelador() -> void:
	_disco(0, -0.1, 0.66, 0.78, Color(0.55, 0.66, 0.45), 1, false)
	_caixa(0, 0.52, 1.36, 0.42, Color(0.25, 0.36, 0.55), 0, 2, false)  # boné
	_caixa(0.36, 0.34, 1.2, 0.14, Color(0.18, 0.26, 0.42), -5, 3, false)
	_caixa(0, -0.62, 1.05, 0.46, Color(0.68, 0.66, 0.62), 0, 2, false)  # barba
	_caixa(-0.3, -0.92, 0.4, 0.24, Color(0.68, 0.66, 0.62), 12, 2, false)
	_caixa(0.98, 0.1, 0.12, 1.9, Color(0.6, 0.42, 0.25), 7, 0, false)  # vassoura
	_caixa(0.86, 1.0, 0.56, 0.32, Color(0.85, 0.7, 0.3), 7, 1, false)
	_olhos(0.06, 0.27, Color(1.0, 0.95, 0.45))
	_caixa(0, -0.16, 0.2, 0.3, Color(0.48, 0.58, 0.4), 0, 3)
	_boca(-0.5, 0.56, 4)


func _rei_do_transito() -> void:
	_disco(0, -0.3, 0.68, 0.68, Color(0.56, 0.64, 0.46), 1, false)
	for i in 4:  # cone na cabeça
		_caixa(0, 0.28 + i * 0.22, 0.98 - i * 0.24, 0.23, Color(1.0, 0.45, 0.1) if i % 2 == 0 else Color(0.95, 0.95, 0.9), 0, 2, false)
	_caixa(0, 0.14, 1.36, 0.14, Color(1.0, 0.45, 0.1), 0, 3, false)
	_caixa(-0.92, -0.3, 0.1, 1.3, Color(0.7, 0.7, 0.72), 0, 0, false)
	_disco(-0.92, 0.42, 0.36, 0.36, Color(0.85, 0.12, 0.1), 1, false, 8)  # placa de pare
	_caixa(-0.92, 0.42, 0.46, 0.12, Color(0.95, 0.95, 0.95), 0, 3)
	_olhos(-0.16, 0.27, Color(1.0, 0.85, 0.3))
	_caixa(-0.26, 0.06, 0.42, 0.1, Color(0.2, 0.16, 0.14), -20, 4)
	_caixa(0.26, 0.06, 0.42, 0.1, Color(0.2, 0.16, 0.14), 20, 4)
	_boca(-0.62, 0.74, 5)


func _mae_do_metro() -> void:
	for lado: float in [-1.0, 1.0]:  # patas
		for i in 3:
			_caixa(lado * 0.72, 0.28 - i * 0.4, 0.86, 0.12, Color(0.45, 0.36, 0.5), lado * (38 - i * 34), 0, false)
			_caixa(lado * 1.02, 0.36 - i * 0.62, 0.12, 0.6, Color(0.38, 0.3, 0.44), lado * -14, 0, false)
	_disco(0, 0.3, 0.6, 0.58, Color(0.5, 0.42, 0.56), 1, false)
	_disco(0, -0.36, 0.46, 0.46, Color(0.58, 0.5, 0.62), 2, false)
	for i in 3:
		_disco(-0.3 + i * 0.3, -0.18, 0.12, 0.12, Color(1.0, 0.3, 0.25), 4)
		_disco(-0.2 + i * 0.2, -0.38, 0.07, 0.07, Color(1.0, 0.5, 0.3), 4)
	_caixa(0, 0.42, 0.7, 0.24, Color(0.2, 0.45, 0.8), 0, 3)  # faixa do trem
	for lado: float in [-1.0, 1.0]:
		_caixa(lado * 0.16, -0.72, 0.1, 0.34, Color(0.92, 0.88, 0.75), lado * 16, 4, false)


func _glubao() -> void:
	_caixa(0, -0.05, 1.24, 1.6, Color(0.36, 0.78, 0.3), 0, 1, false)
	_disco(0, 0.74, 0.62, 0.16, Color(0.8, 0.82, 0.84), 2, false)
	_disco(0, -0.86, 0.62, 0.14, Color(0.7, 0.72, 0.75), 1, false)
	_caixa(0.18, 0.96, 0.5, 0.1, Color(0.85, 0.86, 0.88), 28, 2, false)
	for lado: float in [-1.0, 1.0]:
		_caixa(lado * 0.84, -0.1, 0.5, 0.22, Color(0.36, 0.78, 0.3), lado * -32, 0, false)
		_disco(lado * 1.02, -0.26, 0.2, 0.2, Color(0.95, 0.95, 0.9), 1, false)
	_olhos(0.28, 0.28, Color(0.97, 0.96, 0.9), 0.24)
	_boca(-0.34, 0.92, 6)
	_caixa(0, -0.02, 1.26, 0.12, Color(0.95, 0.95, 0.9), 0, 2)


func _a_prensa() -> void:
	_caixa(0, -0.05, 1.16, 1.36, Color(0.42, 0.44, 0.48), 0, 1, false)  # máscara de solda
	_caixa(0, -0.78, 0.8, 0.3, Color(0.36, 0.38, 0.42), 0, 1, false)
	_caixa(0, 0.74, 0.9, 0.3, Color(0.5, 0.52, 0.56), 0, 1, false)
	_caixa(0.96, 0.16, 0.36, 1.2, Color(0.9, 0.7, 0.15), 0, 0, false)  # braço hidráulico
	_caixa(0.96, 0.9, 0.62, 0.3, Color(0.55, 0.57, 0.6), 0, 1, false)
	_caixa(0, 0.18, 0.84, 0.36, Color(0.1, 0.12, 0.1), 0, 2)
	_caixa(0, 0.18, 0.7, 0.2, Color(0.55, 1.0, 0.3), 0, 3)
	for i in 4:
		_caixa(0, -0.26 - i * 0.12, 0.5, 0.05, Color(0.2, 0.21, 0.24), 0, 2)
	for x: float in [-0.46, 0.46]:
		for y: float in [-0.58, 0.5]:
			_disco(x, y, 0.06, 0.06, Color(0.72, 0.73, 0.76), 3, true, 6)


func _pro_morto() -> void:
	_disco(0, -0.12, 0.62, 0.74, Color(0.62, 0.7, 0.55), 1, false)
	_caixa(0, 0.52, 1.2, 0.36, Color(0.15, 0.15, 0.18), 0, 2, false)  # boné para trás
	_caixa(-0.62, 0.42, 0.5, 0.12, Color(0.85, 0.15, 0.2), 8, 1, false)
	for i in 4:
		_caixa(-0.5 + i * 0.34, 0.22 - 0.06 * (i % 2), 0.28, 0.32, Color(0.92, 0.82, 0.4), 12 - i * 9, 3, false)
	_caixa(0.86, -0.1, 0.34, 1.7, Color(0.85, 0.15, 0.2), -9, 0, false)  # o shape
	_olhos(-0.04, 0.26, Color(0.95, 0.95, 0.9))
	_caixa(0, -0.26, 0.12, 0.24, Color(0.52, 0.6, 0.46), 0, 3)
	_boca(-0.5, 0.72, 7, Color(0.95, 0.94, 0.88))  # o sorriso de propaganda
	_caixa(0.3, -0.24, 0.05, 0.4, Color(0.4, 0.1, 0.12), 20, 4)
