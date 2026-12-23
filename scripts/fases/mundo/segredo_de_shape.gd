class_name SegredoDeShape
extends PontoDoMundo
## Shape escondido num lugar que só se alcança pulando ou no corrimão: gira devagar com a luz da raridade e
## é de quem encostar nele em cima do skate. Achado uma vez, nunca mais aparece.

const ALCANCE := 1.25

var peca: DadosDoComponente
var achado := false
var _eixo: Node3D
var _tempo := 0.0


## O shape desta fase ("segredo:<id>"), ou nulo se não há ou se já é do jogador.
static func da_fase(id_fase: String) -> SegredoDeShape:
	var comp := SistemaDeComponentes.peca_do_achado("segredo:" + id_fase)
	if comp == null or Salvamento.possui_peca(comp.id):
		return null
	var s := SegredoDeShape.new()
	s.name = "SegredoDeShape"
	s.peca = comp
	return s


func _ready() -> void:
	super()
	_eixo = Node3D.new()
	_eixo.name = "Eixo"
	add_child(_eixo)
	var raiz := Node3D.new()
	ConstrutorDeSkate.por_shape(raiz, peca, "lixa_preta")
	raiz.position = Vector3(0, -ConstrutorDeSkate.ALTURA_SHAPE, 0)
	raiz.rotation.z = 0.0
	_eixo.add_child(raiz)
	_eixo.rotation.x = deg_to_rad(68.0)
	var luz := OmniLight3D.new()
	luz.light_color = peca.cor_da_raridade()
	luz.light_energy = 1.6
	luz.omni_range = 4.0
	luz.shadow_enabled = false
	add_child(luz)


## Segredo não ganha pino no mini mapa.
func aparece_no_mapa() -> bool:
	return false


func _process(delta: float) -> void:
	if achado:
		return
	_tempo += delta
	_eixo.rotation.y = _tempo * 1.3
	_eixo.position.y = 0.1 * sin(_tempo * 2.0)
	var j := jogador()
	if j and j.no_skate and j.pode_agir() and (j.global_position + Vector3(0, 0.6, 0)).distance_to(global_position) < ALCANCE:
		pegar()


func pegar() -> void:
	if achado:
		return
	achado = true
	visible = false
	Salvamento.ganhar_peca(String(peca.id), true)
	recompensar(1500, 15.0)
	EfeitosVisuais.onda_de_impacto(global_position, 2.5, peca.cor_da_raridade(), 0.4, 1.0)
	EfeitosVisuais.faiscas(global_position, peca.cor_da_raridade(), 18)
	queue_free()
