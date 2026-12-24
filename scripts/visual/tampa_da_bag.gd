class_name TampaDaBag
extends Node3D
## A tampa da bag térmica, com a dobradiça do lado de fora (não bate nas costas dele): abre sozinha no poder e na Entrega 540 e fecha depois.

const ABERTA := -104.0
var _quanto := 0.0
var _fica := 0.0


## Prende a tampa no modelo que leva a bag (ModeloHumanoide chama).
static func prender(modelo: ModeloHumanoide) -> TampaDaBag:
	var t := TampaDaBag.new()
	t.name = "TampaDaBag"
	var cor: Color = modelo.aparencia["detalhe"]
	var b := TralhaDosSkatistas.BAG
	t.position = Vector3(0, modelo.posicao_repouso("spine_03").y - 0.06 + b.y * 0.5, TralhaDosSkatistas.BAG_Z - b.z * 0.5)
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.022, b.z * 0.5), Vector3(b.x + 0.03, 0.045, b.z + 0.03), cor.darkened(0.22))
	m.caixa(Vector3(0, 0.05, b.z * 0.5), Vector3(0.2, 0.016, 0.05), Color(0.1, 0.1, 0.12))
	m.caixa(Vector3(0, -0.002, b.z * 0.5), Vector3(b.x - 0.06, 0.006, b.z - 0.06), Color(0.8, 0.84, 0.86))
	m.caixa(Vector3(0, 0.004, -0.018), Vector3(0.1, 0.05, 0.012), Color(0.86, 0.9, 0.86))
	modelo.anexo("spine_03").add_child(t)
	var malha := MeshInstance3D.new()
	malha.mesh = m.construir()
	malha.material_override = Materiais.personagem()
	t.add_child(malha)
	modelo.malhas.append(malha)
	# O fundo escuro só aparece com a tampa aberta.
	var dentro := MalhaLowPoly.new()
	dentro.caixa(Vector3(0, 0.001, b.z * 0.5), Vector3(b.x - 0.05, 0.002, b.z - 0.05), Color(0.13, 0.12, 0.13))
	var fundo := MeshInstance3D.new()
	fundo.mesh = dentro.construir()
	fundo.material_override = Materiais.personagem()
	fundo.position = t.position
	modelo.anexo("spine_03").add_child(fundo)
	modelo.malhas.append(fundo)
	t.set_process(false)
	return t


## Abre num estalo, fica aberta por `segundos` e fecha.
func abrir(segundos: float) -> void:
	_fica = maxf(_fica, segundos)
	set_process(true)


func aberta() -> bool:
	return _quanto > 0.5


func _process(delta: float) -> void:
	_fica -= delta
	_quanto = move_toward(_quanto, 1.0 if _fica > 0.0 else 0.0, delta * (9.0 if _fica > 0.0 else 4.0))
	rotation.x = deg_to_rad(ABERTA) * ease(_quanto, 0.5)
	if _quanto <= 0.0 and _fica <= 0.0:
		_fica = 0.0
		set_process(false)
