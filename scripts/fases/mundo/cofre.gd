class_name Cofre
extends PontoDoMundo
## Cofre com cadeado: ao interagir começa o desafio "faça um combo de N manobras em X
## segundos". Conseguindo, o cadeado estoura: escolha de melhoria e latinhas. Falhando, dá
## para tentar de novo depois de um tempo. N cresce com a fase.

const TEMPO := 28.0
const ESPERA_APOS_FALHA := 8.0

var manobras_necessarias := 4
var aberto := false
var _desafio := 0.0
var _espera := 0.0
var _melhor := 0
var _placa: Label3D
var _porta: Node3D


func _ready() -> void:
	super()
	manobras_necessarias = 4 + roundi(4.0 * Corrida.indice_fase / maxi(BancoDeDados.total_de_fases() - 1, 1)) + Corrida.ciclo
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.6, 0), Vector3(1.1, 1.2, 0.9), Color(0.3, 0.33, 0.3))
	m.caixa(Vector3(0, 0.02, 0), Vector3(1.2, 0.04, 1.0), Color(0.2, 0.2, 0.2))
	m.caixa(Vector3(0.3, 0.9, -0.2), Vector3(0.4, 0.3, 0.01), Color(0.7, 0.35, 0.15))
	add_child(instancia_de(m))
	var porta := MalhaLowPoly.new()
	porta.caixa(Vector3(0.45, 0, 0), Vector3(0.9, 1.0, 0.06), Color(0.38, 0.42, 0.38))
	porta.cilindro(Vector3(0.6, 0, 0.03), 0.14, 0.05, 8, Color(0.75, 0.75, 0.7), Vector3(90, 0, 0))
	# Corrente e cadeado na frente.
	porta.caixa(Vector3(0.45, 0.05, 0.08), Vector3(1.1, 0.05, 0.04), Color(0.55, 0.55, 0.58), Vector3(0, 0, 18))
	porta.caixa(Vector3(0.45, 0.05, 0.08), Vector3(1.1, 0.05, 0.04), Color(0.55, 0.55, 0.58), Vector3(0, 0, -18))
	porta.caixa(Vector3(0.45, -0.12, 0.12), Vector3(0.2, 0.22, 0.08), Constantes.COR_AMARELO)
	_porta = Node3D.new()
	_porta.position = Vector3(-0.45, 0.62, 0.46)
	_porta.add_child(instancia_de(porta))
	add_child(_porta)
	colisao(Vector3(0, 0.6, 0), Vector3(1.1, 1.2, 0.9))
	_placa = placa_pichada("", 34, COR_DESAFIO)
	_placa.position = Vector3(0, 2.0, 0)
	add_child(_placa)
	_atualizar_placa()
	Eventos.combo_atualizado.connect(_ao_combo)
	Eventos.combo_finalizado.connect(_ao_fim_do_combo)


func pode_interagir() -> bool:
	return not aberto and _desafio <= 0.0 and _espera <= 0.0


func aparece_no_mapa() -> bool:
	return not aberto


func cor_no_mapa() -> Color:
	return COR_DESAFIO


func texto_interacao() -> String:
	return "Cofre trancado: combo de %d manobras em %ds" % [manobras_necessarias, int(TEMPO)]


func interagir(_j: Jogador) -> void:
	_desafio = TEMPO
	_melhor = 0
	Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "COFRE: combo de %d manobras!" % manobras_necessarias, {})
	Audio.tocar("nivel_acima", -6.0, 0.0, 0.8)


func _process(delta: float) -> void:
	_espera = maxf(_espera - delta, 0.0)
	if _desafio > 0.0 and not get_tree().paused:
		_desafio -= delta
		if _desafio <= 0.0 and not aberto:
			_espera = ESPERA_APOS_FALHA
			Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "O cofre continua trancado...", {})
	_atualizar_placa()


func _atualizar_placa() -> void:
	if aberto:
		_placa.text = ""
	elif _desafio > 0.0:
		_placa.text = "COMBO %d/%d · %ds" % [_melhor, manobras_necessarias, ceili(_desafio)]
	else:
		_placa.text = "COFRE · COMBO ×%d" % manobras_necessarias


func _ao_combo(contagem: int, _multiplicador: float, _nomes: PackedStringArray, _pontos: int) -> void:
	if _desafio <= 0.0 or aberto:
		return
	_melhor = maxi(_melhor, contagem)
	if contagem >= manobras_necessarias:
		abrir()


func _ao_fim_do_combo(_contagem: int, _pontos: int, _interrompido: bool) -> void:
	if _desafio > 0.0 and not aberto:
		_melhor = 0


func abrir() -> void:
	aberto = true
	_desafio = 0.0
	var t := create_tween()
	t.tween_property(_porta, "rotation:y", deg_to_rad(-110.0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	EfeitosVisuais.particulas(global_position + Vector3(0, 1.0, 0.6), Constantes.COR_OURO, 30, 5.0, 0.15, 0.8, 6.0, true)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "COFRE ABERTO!", {})
	Audio.tocar("estrela", 0.0)
	recompensar(1500, 25.0)
	soltar("latinha", 2.0 + Corrida.ciclo, 5, 1.2)
	Salvamento.incrementar("cofres")
	pedir_melhoria("cofre")
