class_name PassivaDoPersonagem
extends Node
## Passiva própria de cada personagem (DadosDoPersonagem.passiva). É o motivo para trocar de
## skatista: cada um muda o jeito de jogar.
##  - teimosia (Bode): a cada 25 s, a primeira queda vira um "se segurou": não cai e o combo segue.
##  - entrega_expressa (Corre): cada latinha pega dá +4% de velocidade por 4 s (acumula 6×).
##  - pogo (Marrom): golpes a pé em sequência batem cada vez mais forte (+10% por acerto, até +60%).
##  - variedade (Rata): cada manobra DIFERENTE no combo vale +6% de pontos e dano (até +60%).
##  - muralha (Tijolo): a pé leva 30% menos dano e quem bate nele é empurrado para trás.

const RECARGA_TEIMOSIA := 25.0
const DURACAO_ENTREGA := 4.0
const MAX_ENTREGAS := 6

var jogador: Jogador
var id: StringName = &""
var _recarga := 0.0
var _entregas: Array[float] = []


func configurar(novo_jogador: Jogador, dados: DadosDoPersonagem) -> void:
	jogador = novo_jogador
	id = dados.passiva if dados else &""
	if id == &"entrega_expressa":
		Eventos.item_coletado.connect(_ao_coletar)


func _physics_process(delta: float) -> void:
	_recarga = maxf(_recarga - delta, 0.0)
	if not _entregas.is_empty():
		for i in range(_entregas.size() - 1, -1, -1):
			_entregas[i] -= delta
			if _entregas[i] <= 0.0:
				_entregas.remove_at(i)


## Pronta para usar (para o HUD e para os testes).
func pronta() -> bool:
	return id == &"teimosia" and _recarga <= 0.0


# --- Bode -------------------------------------------------------------------------------------
## Chamado pelo skate antes de cair. Retorna true se o Bode se segurou.
func segurar_queda() -> bool:
	if id != &"teimosia" or _recarga > 0.0 or jogador == null or not jogador.pode_agir():
		return false
	_recarga = RECARGA_TEIMOSIA
	EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 2.2, 0), "SE SEGUROU!", Constantes.COR_AMARELO, 34)
	EfeitosVisuais.poeira(jogador.global_position, 8)
	Audio.tocar("aterrissagem", -4.0, 0.05, 0.8)
	Salvamento.incrementar_do_personagem("teimosias")
	return true


# --- Corre ------------------------------------------------------------------------------------
func _ao_coletar(tipo: String, _valor: float) -> void:
	if tipo != "latinha":
		return
	_entregas.append(DURACAO_ENTREGA)
	if _entregas.size() > MAX_ENTREGAS:
		_entregas.pop_front()


func mult_velocidade() -> float:
	return 1.0 + 0.04 * _entregas.size()


func entregas_ativas() -> int:
	return _entregas.size()


# --- Marrom -----------------------------------------------------------------------------------
func mult_dano_golpe(sequencia: int) -> float:
	if id != &"pogo":
		return 1.0
	return 1.0 + minf(sequencia * 0.1, 0.6)


# --- Rata -------------------------------------------------------------------------------------
## `variedade` = quantas manobras diferentes já entraram no combo atual.
func mult_variedade(variedade: int) -> float:
	if id != &"variedade" or variedade <= 1:
		return 1.0
	return 1.0 + minf((variedade - 1) * 0.06, 0.6)


# --- Tijolo -----------------------------------------------------------------------------------
## Ajusta o dano recebido (e empurra quem bateu). Retorna o dano final.
func filtrar_dano(dano: float, origem: Vector3) -> float:
	if id != &"muralha" or jogador == null or jogador.no_skate:
		return dano
	if origem != Vector3.INF and is_inside_tree():
		SistemaDeDano.aplicar_em_area(get_tree(), origem, 1.2, 1.0, {"tipo": "muralha", "repulsao": 9.0,
			"origem": jogador.global_position, "cor": Constantes.COR_PAPEL})
	return dano * 0.7
