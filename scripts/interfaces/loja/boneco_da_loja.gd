class_name BonecoDaLoja
extends Node3D
## Um morador da loja: corpo, rosto, a cabeça que se vira para um ponto e coisas na mão.

var rig: ModeloHumanoide
var rosto: RostoExpressivo
var _olhar: OlharDeCena


static func criar(aparencia: Dictionary) -> BonecoDaLoja:
	var b := BonecoDaLoja.new()
	b.rig = ModeloHumanoide.criar(aparencia)
	b.add_child(b.rig)
	b.rosto = RostoExpressivo.prender(b.rig)
	b._olhar = OlharDeCena.new()
	b.rig.esqueleto.add_child(b._olhar)
	b.rig.tocar(&"parado", 0.0, 0.9)
	b.rig.definir_influencia_pose(1.0)
	return b


## Pose inteira na hora (montagem) ou suave (a cada quadro).
func pose(p: Dictionary, delta := 0.0) -> void:
	if delta <= 0.0:
		rig.aplicar_imediato(p)
	else:
		rig.aplicar(p, 7.0, delta)


func cara(qual: RostoExpressivo.Expressao) -> void:
	if rosto:
		rosto.definir(qual)


## Vira a cabeça para um ponto do mundo; null = volta para o que está fazendo.
func olhar(ponto: Variant) -> void:
	_olhar.com_alvo = ponto != null
	if ponto != null:
		_olhar.alvo = ponto


func na_mao(no: Node3D, esquerda := false, desloca := Vector3.ZERO, giro := Vector3.ZERO) -> void:
	var osso := "hand_l" if esquerda else "hand_r"
	var lado := 1.0 if esquerda else -1.0
	rig.anexo(osso).add_child(no)
	no.transform = Transform3D(Basis.from_euler(giro * (PI / 180.0)), rig.posicao_repouso(osso) + Vector3(0.09 * lado, -0.03, 0.05) + desloca)
