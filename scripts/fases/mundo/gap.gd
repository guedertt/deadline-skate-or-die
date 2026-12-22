class_name Gap
extends PontoDoMundo
## Gap nomeado: um vão (escadaria, metrô, entre telhados, sobre o ônibus...) que vale pontos
## quando o skatista passa por cima dele NO AR e pousa do outro lado (fora da caixa do vão).
## A primeira vez na fase rende o prêmio cheio ("NOVO GAP!"); as seguintes, metade.
## Uma seta pichada no chão marca a decolagem.

## Caixa do vão em coordenadas locais (y = 0 é o chão da decolagem).
@export var tamanho := Vector3(6, 6, 6)
@export var nome_do_gap := "GAP"
@export var pontos := 800

var feito := false
var _no_ar_dentro := false
var _recarga := 0.0
var _seta: Label3D


func _ready() -> void:
	super()
	_seta = placa_pichada("%s ›" % nome_do_gap, 46, Color(1, 1, 1, 0.75), true)
	_seta.rotation = Vector3(deg_to_rad(-90.0), 0, 0)
	_seta.position = Vector3(0, 0.05, tamanho.z * 0.5 + 0.9)
	_seta.double_sided = true
	add_child(_seta)


func aparece_no_mapa() -> bool:
	return not feito


func cor_no_mapa() -> Color:
	return COR_GAP


func dentro(ponto_global: Vector3) -> bool:
	var local := to_local(ponto_global)
	return absf(local.x) <= tamanho.x * 0.5 and absf(local.z) <= tamanho.z * 0.5 and local.y >= -1.0 and local.y <= tamanho.y


func _physics_process(delta: float) -> void:
	_recarga = maxf(_recarga - delta, 0.0)
	var j := jogador()
	if j == null or not j.pode_agir() or not j.no_skate:
		_no_ar_dentro = false
		return
	if FuncoesAuxiliares.distancia_horizontal_quadrada(j.global_position, global_position) > pow(maxf(tamanho.x, tamanho.z) + 8.0, 2):
		_no_ar_dentro = false
		return
	var estado := j.skate.estado
	var no_ar := estado == ControladorDoSkate.EstadoSkate.NO_AR
	var esta_dentro := dentro(j.global_position)
	if no_ar and esta_dentro:
		_no_ar_dentro = true
	elif _no_ar_dentro and not no_ar:
		# Pousou (ou caiu, ou encaixou num grind): só vale se foi do outro lado e de pé.
		_no_ar_dentro = false
		if not esta_dentro and estado != ControladorDoSkate.EstadoSkate.CAIDO and _recarga <= 0.0:
			completar()


func completar() -> void:
	_recarga = 3.0
	var primeira := not feito
	feito = true
	var valor := pontos if primeira else pontos / 2
	recompensar(valor, 12.0 if primeira else 3.0, jogador().global_position + Vector3(0, 2.6, 0))
	var texto := ("NOVO GAP! %s" if primeira else "GAP: %s") % nome_do_gap
	Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, texto, {"cor": Constantes.COR_VERDE_ACIDO if primeira else Constantes.COR_PAPEL})
	Audio.tocar("estrela" if primeira else "coleta_moeda", -4.0, 0.0, 1.2)
	_seta.modulate = Color(Constantes.COR_VERDE_ACIDO, 0.6)
	Salvamento.incrementar("gaps")
	Eventos.gap_concluido.emit(nome_do_gap, primeira)
