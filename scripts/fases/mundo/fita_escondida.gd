class_name FitaEscondida
extends PontoDoMundo
## Fita VHS escondida num lugar difícil da fase: gira devagar com um brilho fraco e é de quem passar por ela, no skate ou
## a pé. Fica gravada na hora (vale mesmo se o skatista morrer depois). Achada uma vez, nunca mais aparece.

const ALCANCE := 1.5
const TAMANHO := Vector3(0.94, 0.52, 0.14)
## Onde ela fica em cada fase: no alto, longe do caminho comum, mas sempre com jeito de chegar (o teste confere).
const LUGARES := {
	"pista_velha": Vector3(-3.0, 5.7, -63.4),
	"pizzaria": Vector3(-42.5, 6.8, -23.4),
	"metro": Vector3(-72.0, 4.9, 48.8),
	"glub_park": Vector3(60.6, 12.0, -44.4),
	"usina": Vector3(-4.0, 9.8, -33.4),
	"marco_zero": Vector3(-41.7, 15.7, -68.6),
}

var movimento: DadosDeMovimento
var achada := false
var _eixo: Node3D
var _tempo := 0.0


## A fita desta fase, ou nula se não há ou se já é do jogador.
static func da_fase(id_fase: String) -> FitaEscondida:
	var m := CaminhoDasFitas.do_lugar("fita:" + id_fase)
	if m == null:
		return null
	var f := FitaEscondida.new()
	f.name = "FitaEscondida"
	f.movimento = m
	return f


func _ready() -> void:
	super()
	_eixo = Node3D.new()
	_eixo.name = "Eixo"
	_eixo.rotation.z = 0.22
	add_child(_eixo)
	var no := MeshInstance3D.new()
	no.mesh = modelo(FuncoesAuxiliares.cor_viva_da_classe(int(movimento.get("classe"))))
	_eixo.add_child(no)
	var luz := OmniLight3D.new()
	luz.light_color = FuncoesAuxiliares.cor_viva_da_classe(int(movimento.get("classe")))
	luz.light_energy = 1.1
	luz.omni_range = 3.5
	luz.shadow_enabled = false
	add_child(luz)


## Fita VHS em pé: caixa preta, etiqueta com faixa da cor da classe, janela e os dois carretéis.
static func modelo(cor: Color) -> ArrayMesh:
	var m := MalhaLowPoly.new()
	var preto := Color(0.13, 0.13, 0.16)
	m.caixa(Vector3.ZERO, TAMANHO, preto)
	for lado: float in [1.0, -1.0]:
		var z := lado * (TAMANHO.z * 0.5 + 0.006)
		m.caixa(Vector3(0, 0.12, z), Vector3(0.78, 0.2, 0.012), Color("e9e3cf"))
		m.caixa(Vector3(0, 0.055, z * 1.12), Vector3(0.78, 0.05, 0.012), cor)
		m.caixa(Vector3(0, -0.11, z), Vector3(0.62, 0.17, 0.012), Color(0.05, 0.05, 0.07))
		for x: float in [-0.17, 0.17]:
			m.cilindro(Vector3(x, -0.11, z * 1.14), 0.062, 0.02, 8, Color(0.82, 0.8, 0.74), Vector3(90, 0, 0))
	return m.construir(Materiais.cenario())


## Segredo não ganha pino no mini mapa.
func aparece_no_mapa() -> bool:
	return false


func _process(delta: float) -> void:
	if achada:
		return
	_tempo += delta
	_eixo.rotation.y = _tempo * 1.5
	_eixo.position.y = 0.1 * sin(_tempo * 2.0)
	var j := jogador()
	if j and j.pode_agir() and (j.global_position + Vector3(0, 0.8, 0)).distance_to(global_position) < ALCANCE:
		pegar()


func pegar() -> void:
	if achada:
		return
	achada = true
	visible = false
	Salvamento.ganhar_fita(CaminhoDasFitas.alvo(movimento))
	recompensar(1000, 10.0)
	var cor := FuncoesAuxiliares.cor_viva_da_classe(int(movimento.get("classe")))
	EfeitosVisuais.onda_de_impacto(global_position, 2.2, cor, 0.4, 1.0)
	EfeitosVisuais.faiscas(global_position, cor, 16)
	queue_free()
