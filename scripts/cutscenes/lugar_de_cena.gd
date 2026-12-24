class_name LugarDeCena
extends Node3D
## Um lugar da cutscene: a pista de verdade de uma fase ou um cenário feito só para a cena, com o céu e
## a luz dele. Todos os lugares da cutscene são montados antes de começar; trocar de um para outro é só ligar e desligar.
##
## Definição: {"fase": id da fase (céu e pista), "hora": 0–2, "clima": "", "cenario": CenarioDeCutscene (no lugar da pista), "luz": energia}

const SORTEIO := 1955

var definicao: Dictionary = {}
## Lida pelo SistemaDeClima (acende as luzes da pista).
var pista: ConstrutorDeCenario
var cenario: CenarioDeCutscene
var _clima: SistemaDeClima
var _ambiente: Environment
var _luz: OmniLight3D
var _energia := 0.0


func montar(nova: Dictionary) -> void:
	definicao = nova
	var fase := BancoDeDados.fase(BancoDeDados.indice_da_fase(String(nova["fase"])))
	AparenciaDeZumbis.lugar = String(fase.id)
	if nova.has("cenario"):
		cenario = nova["cenario"].new() if nova["cenario"] is GDScript else nova["cenario"]
		add_child(cenario)
		cenario.construir()
	else:
		# Sempre o mesmo sorteio: os pontos do mundo nunca caem na frente da câmera.
		seed(SORTEIO)
		pista = (load(fase.cena_pista) as PackedScene).instantiate() as ConstrutorDeCenario
		add_child(pista)
		randomize()
		# Placa de desafio é coisa da partida, não da história.
		for no in pista.find_children("*", "Cofre", true, false):
			(no as Cofre)._placa.visible = false
	_clima = SistemaDeClima.new()
	_clima.name = "Clima"
	_clima.hora_fixa = float(nova.get("hora", 0.5))
	add_child(_clima)
	_clima.configurar(fase, String(nova.get("clima", "limpo")))
	_ambiente = _clima.ambiente.environment
	# Luz de cinema: acompanha quem está em quadro, para ninguém virar sombra de noite.
	_energia = float(nova.get("luz", 1.0))
	_luz = OmniLight3D.new()
	_luz.light_color = nova.get("cor_da_luz", Color(1.0, 0.9, 0.78))
	_luz.omni_range = 9.0
	_luz.omni_attenuation = 1.2
	_luz.shadow_enabled = false
	_luz.light_energy = _energia
	add_child(_luz)
	desligar()


func ligar(hora := -1.0) -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	if hora >= 0.0:
		_clima.hora_fixa = hora
	_clima.ambiente.environment = _ambiente
	_clima.aplicar_hora(_clima.hora_fixa)
	SistemaDeClima.tocar_som_ambiente(String(definicao["fase"]), _clima.clima)


func desligar() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	_clima.ambiente.environment = null


## O trilho da pista mais perto de um ponto (as cutscenes grindam os corrimãos de verdade do lugar).
func trilho_perto(ponto: Vector3) -> Trilho:
	var melhor: Trilho = null
	var menor := 3.0
	for t: Trilho in pista.find_children("*", "Trilho", true, false):
		var d := t.ponto_mais_proximo(to_global(ponto)).distance_to(to_global(ponto))
		if d < menor:
			menor = d
			melhor = t
	if melhor == null:
		push_error("Cutscene: nenhum trilho a menos de 3 m de %s" % ponto)
	return melhor


func atualizar(delta: float, camera: CameraDeCena) -> void:
	if cenario:
		cenario.atualizar(delta)
	var mira := camera._mira
	var para_ca := camera.position - mira
	para_ca.y = 0.0
	_luz.position = mira + para_ca.normalized() * minf(para_ca.length() * 0.6, 2.4) + Vector3(0, 1.9, 0)
