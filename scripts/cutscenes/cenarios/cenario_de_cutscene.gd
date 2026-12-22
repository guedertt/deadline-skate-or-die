class_name CenarioDeCutscene
extends Node3D
## Base dos cenários feitos para as cutscenes (rua em movimento, telhados, cano, fábrica...).
## Os que passam correndo (`comprimento` > 0) têm trechos reciclados: o skatista rema no lugar e o mundo vem vindo;
## `passar()` solta no mundo um objeto que chega ao skatista na hora marcada.

const MARCA := "GLUB COLA"
const VERDE_GLUB := Color(0.42, 0.9, 0.3)

var velocidade := 0.0
## Tamanho de cada trecho reciclado (0 = cenário parado).
var comprimento := 0.0
var andado := 0.0
var _trechos: Array[Node3D] = []
var _atras := 2.0
var _soltos: Array[Node3D] = []


## Sobrescrito: monta tudo.
func construir() -> void:
	pass


## Repete `n` trechos ao longo de Z; `desenhar(malha, i, no)` desenha o trecho i em 0..comprimento.
## `atras`: quantos trechos ficam às costas do skatista (o resto vai na frente).
func repetir(n: int, tamanho: float, desenhar: Callable, atras := 2.0) -> void:
	_atras = atras
	comprimento = tamanho
	for i in n:
		var no := Node3D.new()
		no.name = "Trecho_%d" % i
		add_child(no)
		var m := MalhaLowPoly.new()
		desenhar.call(m, i, no)
		var malha := MeshInstance3D.new()
		malha.mesh = m.construir(Materiais.cenario())
		no.add_child(malha)
		_trechos.append(no)
	_arrumar()


func atualizar(delta: float) -> void:
	if velocidade == 0.0:
		return
	var passo := velocidade * delta
	andado += passo
	for no: Node3D in _soltos.duplicate():
		if not is_instance_valid(no):
			_soltos.erase(no)
			continue
		no.position.z -= passo
		if no.position.z < -60.0:
			no.visible = false
			_soltos.erase(no)
	_arrumar()


func _arrumar() -> void:
	var total := comprimento * _trechos.size()
	for i in _trechos.size():
		_trechos[i].position.z = fposmod(i * comprimento - andado + comprimento * _atras, total) - comprimento * _atras


## Solta um objeto no mundo em movimento, para passar pela marca z = 0 daqui a `segundos`.
func passar(no: Node3D, x: float, y: float, segundos: float) -> void:
	if no.get_parent() != self:
		if no.get_parent():
			no.get_parent().remove_child(no)
		add_child(no)
	no.visible = true
	no.position = Vector3(x, y, velocidade * segundos)
	if not no in _soltos:
		_soltos.append(no)


func largar(no: Node3D) -> void:
	_soltos.erase(no)


func rotulo(texto: String, tamanho: int, cor: Color, pos: Vector3, giro_y: float, pai: Node3D = null, fonte: Font = null) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = fonte if fonte else TemaDaInterface.fonte_titulo()
	r.font_size = tamanho
	r.outline_size = 0
	r.modulate = cor
	r.pixel_size = 0.01
	r.double_sided = false
	r.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	r.position = pos
	r.rotation_degrees.y = giro_y
	(pai if pai else self as Node3D).add_child(r)
	return r


func luz(pos: Vector3, cor: Color, alcance: float, energia: float, pai: Node3D = null) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = cor
	l.omni_range = alcance
	l.light_energy = energia
	l.shadow_enabled = false
	l.position = pos
	(pai if pai else self as Node3D).add_child(l)
	return l


func brilho(m: MalhaLowPoly, cor: Color, energia: float, pai: Node3D = null) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = m.construir(Materiais.brilhante(cor, energia))
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(pai if pai else self as Node3D).add_child(no)
	return no
