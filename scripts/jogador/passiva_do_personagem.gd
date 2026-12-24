class_name PassivaDoPersonagem
extends Node
## Passiva própria de cada personagem (DadosDoPersonagem.passiva). É o motivo para trocar de
## skatista: cada um muda o jeito de jogar.
##  - teimosia (Bode): a cada 25 s, a primeira queda vira um "se segurou": não cai e o combo segue.
##  - entrega_expressa (Corre): cada latinha pega dá +4% de velocidade por 4 s (acumula 6×).
##  - pogo (Marrom): golpes a pé em sequência batem cada vez mais forte (+10% por acerto, até +60%).
##  - variedade (Rata): cada manobra DIFERENTE no combo vale +6% de pontos e dano (até +60%).
##  - muralha (Tijolo): a pé leva 30% menos dano e quem bate nele é empurrado para trás.

##  - no_ritmo (Fominha): manobra que termina na batida vale +12% de pontos e dano, até +60%; fora dela perde um degrau.

const BONUS_DO_RITMO := 0.12
const MAX_DEGRAUS := 5
## Segundos para cada lado da batida que ainda valem (no controle o dedo é mais lento).
const JANELA := 0.10
const JANELA_NO_CONTROLE := 0.13
## Quanto a duração da manobra dele pode esticar ou encolher para terminar na batida.
const AJUSTE_DA_DURACAO := 0.08
const RECARGA_TEIMOSIA := 25.0
const DURACAO_ENTREGA := 4.0
const MAX_ENTREGAS := 6

var jogador: Jogador
var id: StringName = &""
var _recarga := 0.0
var _entregas: Array[float] = []
## Fominha: degraus do bônus agora e quantas manobras seguidas saíram na batida.
var degraus := 0
var seguidas := 0
signal bateu(na_batida: bool)


func configurar(novo_jogador: Jogador, dados: DadosDoPersonagem) -> void:
	jogador = novo_jogador
	id = dados.passiva if dados else &""
	if id == &"entrega_expressa":
		Eventos.item_coletado.connect(_ao_coletar)
	elif id == &"no_ritmo":
		Eventos.combo_finalizado.connect(func(_n: int, _p: int, _i: bool) -> void: degraus = 0)
		add_child(AnelDaBatida.criar(self))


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


## Tudo que a passiva soma a uma manobra (pontos e dano).
func mult_manobra(variedade: int) -> float:
	return mult_variedade(variedade) * (1.0 + BONUS_DO_RITMO * degraus)


# --- Fominha ----------------------------------------------------------------------------------
static func janela() -> float:
	return JANELA_NO_CONTROLE if Configuracoes.usando_controle else JANELA


static func na_batida() -> bool:
	return Audio.distancia_da_batida <= janela()


## A manobra acabou de ser concluída (antes de ela pagar): sobe ou desce um degrau.
func ao_concluir() -> void:
	if id != &"no_ritmo":
		return
	var certa := na_batida()
	if certa:
		seguidas += 1
		degraus = mini(degraus + 1, MAX_DEGRAUS)
		Salvamento.registrar_maximo_do_personagem("ritmo", seguidas)
		if degraus == MAX_DEGRAUS and seguidas == MAX_DEGRAUS:
			EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 2.0, 0), "NO TALO!", Constantes.COR_AMARELO, 34)
	else:
		seguidas = 0
		degraus = maxi(degraus - 1, 0)
	bateu.emit(certa)


## Duração que faz a manobra terminar na batida mais perto, se couber no ajuste.
func duracao_no_ritmo(duracao: float) -> float:
	return ajustar(duracao, Audio.fracao_da_batida, Audio.trilha.duracao_da_batida()) if id == &"no_ritmo" else duracao


static func ajustar(duracao: float, fracao: float, passo: float) -> float:
	return clampf((roundf(fracao + duracao / passo) - fracao) * passo, duracao * (1.0 - AJUSTE_DA_DURACAO), duracao * (1.0 + AJUSTE_DA_DURACAO))


# --- Tijolo -----------------------------------------------------------------------------------
## Ajusta o dano recebido (e empurra quem bateu). Retorna o dano final.
func filtrar_dano(dano: float, origem: Vector3) -> float:
	if id != &"muralha" or jogador == null or jogador.no_skate:
		return dano
	if origem != Vector3.INF and is_inside_tree():
		SistemaDeDano.aplicar_em_area(get_tree(), origem, 1.2, 1.0, {"tipo": "muralha", "repulsao": 9.0,
			"origem": jogador.global_position, "cor": Constantes.COR_PAPEL})
	return dano * 0.7
