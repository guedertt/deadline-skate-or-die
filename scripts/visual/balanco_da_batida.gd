class_name BalancoDaBatida
extends SkeletonModifier3D
## Balança a cabeça e o tronco na batida da música (`aparencia.batida` = força, 1 = normal). Roda por último, em cima
## do clipe e da pose; pés, mãos e shape ficam onde estão.

const CABECA := 11.0
const TRONCO := 3.5

var forca := 1.0
## Os autoloads pelo caminho: as ferramentas de foto abrem o boneco sem eles.
var _audio: Node
var _opcoes: Node


func _ready() -> void:
	_audio = get_node_or_null("/root/Audio")
	_opcoes = get_node_or_null("/root/Configuracoes")


static func prender(modelo: ModeloHumanoide, nova_forca: float) -> void:
	var b := BalancoDaBatida.new()
	b.name = "Batida"
	b.forca = nova_forca
	modelo.esqueleto.add_child(b)
	modelo.esqueleto.child_order_changed.connect(b._ficar_por_ultimo)


## A pose procedural entra e sai do esqueleto: este continua depois dela.
func _ficar_por_ultimo() -> void:
	var esq := get_skeleton()
	if esq and esq.get_child(-1) != self:
		_mover.call_deferred()


func _mover() -> void:
	var esq := get_skeleton()
	if esq and is_inside_tree() and esq.get_child(-1) != self:
		esq.move_child(self, -1)


func _process_modification_with_delta(_delta: float) -> void:
	var esq := get_skeleton()
	if esq == null:
		return
	# Desce de uma vez na batida e volta devagar até a próxima.
	if _audio == null:
		return
	var resta := 1.0 - float(_audio.get("fracao_da_batida"))
	var k := resta * resta * forca * (0.5 if _opcoes.get("reduzir_efeitos") else 1.0)
	_inclinar(esq, "spine_02", TRONCO * k)
	_inclinar(esq, "Head", CABECA * k)


func _inclinar(esq: Skeleton3D, osso: String, graus: float) -> void:
	var i := esq.find_bone(osso)
	var pose := esq.get_bone_global_pose(i)
	pose.basis = Basis(pose.basis.orthonormalized().x if osso == "Head" else Vector3.RIGHT, deg_to_rad(graus)) * pose.basis
	esq.set_bone_global_pose(i, pose)
