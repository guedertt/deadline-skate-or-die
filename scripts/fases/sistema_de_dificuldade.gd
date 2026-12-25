class_name SistemaDeDificuldade
extends Node
## Escala a dificuldade ao longo da fase: taxa de surgimento, lotação máxima, vida e dano dos
## zumbis e chance de elites. Também considera o ciclo (Novo Jogo+) e o nível do jogador
## (quem está muito forte enfrenta hordas maiores).

var fase: DadosDaFase
var tempo := 0.0
var chefe_em_combate := false
var nivel_jogador := 1
## Sufoco (depois do chefe final, até o amanhecer): tudo bem mais forte. Quem joga muito bem
## sobrevive; o resto cai, mas leva o prêmio do que aguentou.
var sufoco := false
var tempo_sufoco := 0.0
const CRESCIMENTO_DA_VIDA := 0.35
## Os três atos do Sufoco, um por minuto: velocidade dos zumbis, chance extra de elite, segundos entre hordas,
## de quantas direções elas vêm e quanto os comuns ainda aparecem (o resto vira tipo mais forte).
const DURACAO_DO_ATO := 60.0
const ATOS := [
	{"velocidade": 1.0, "elite": 0.12, "horda": 20.0, "direcoes": 1, "comuns": 1.0},
	{"velocidade": 1.15, "elite": 0.24, "horda": 15.0, "direcoes": 2, "comuns": 0.5},
	{"velocidade": 1.3, "elite": 0.32, "horda": 10.0, "direcoes": 2, "comuns": 0.2},
]
## Peso do Sufoco (surgimento, vida e dano) aos 0, 1, 2 e 3 minutos, por dificuldade: começa perto do normal, para
## ninguém cair por azar no primeiro minuto, e sobe cada vez mais depressa.
## Medido com ferramentas/qa/medir_sufoco.sh (que experimenta outros valores com PESOS="...").
static var pesos_do_sufoco := {
	"role": [0.7, 1.35, 3.15, 6.0],
	"quebrada": [0.65, 2.0, 6.0, 14.5],
	"deadline": [0.65, 2.2, 7.0, 16.5],
}

## Quanto a cura rende em cada ato do Sufoco: ela rareia, e quem aguenta até o fim aguenta porque não apanhou.
static var cura_do_sufoco := {
	"role": [0.62, 0.22, 0.02],
	"quebrada": [0.36, 0.03, 0.0],
	"deadline": [0.3, 0.0, 0.0],
}


func configurar(nova_fase: DadosDaFase) -> void:
	fase = nova_fase


func _process(delta: float) -> void:
	tempo += delta
	if sufoco:
		tempo_sufoco += delta


func _peso_sufoco() -> float:
	if not sufoco:
		return 1.0
	var minutos := clampf(tempo_sufoco / DURACAO_DO_ATO, 0.0, 3.0)
	var i := mini(int(minutos), 2)
	var pesos: Array = pesos_do_sufoco[String(Corrida.dificuldade().id)]
	return lerpf(pesos[i], pesos[i + 1], minutos - i)


## Ato do Sufoco: 1, 2 ou 3 (0 fora dele).
func ato() -> int:
	return clampi(1 + int(tempo_sufoco / DURACAO_DO_ATO), 1, 3) if sufoco else 0


func mult_cura() -> float:
	return float(cura_do_sufoco[String(Corrida.dificuldade().id)][ato() - 1]) if sufoco else 1.0


func do_ato(chave: String) -> float:
	return float(ATOS[maxi(ato() - 1, 0)][chave])


## Zumbis mais rápidos a cada ato. A mudança entra em 3 segundos, para ninguém dar um pulo.
func mult_velocidade() -> float:
	if not sufoco:
		return 1.0
	var agora := do_ato("velocidade")
	var antes := float(ATOS[maxi(ato() - 2, 0)]["velocidade"])
	return lerpf(antes, agora, clampf(fmod(minf(tempo_sufoco, 179.0), DURACAO_DO_ATO) / 3.0, 0.0, 1.0))


func multiplicador_ciclo() -> float:
	return Corrida.multiplicador_do_ciclo()


## Zumbis por segundo.
func taxa_de_surgimento() -> float:
	var taxa := fase.taxa_spawn_base * (1.0 + fase.taxa_spawn_crescimento * tempo)
	taxa *= (1.0 + 0.35 * Corrida.ciclo) * Corrida.dificuldade().mult_quantidade
	taxa *= 1.0 + clampf((nivel_jogador - 5) * 0.03, 0.0, 0.6)
	if chefe_em_combate:
		taxa *= 0.45
	if sufoco:
		taxa *= 2.5 * _peso_sufoco()
	return taxa


## Fração (0–1) do limite de zumbis permitida agora (começa vazio e lota com o tempo).
func fator_lotacao() -> float:
	var fator := clampf(0.35 + tempo / 200.0, 0.35, 1.0) * Corrida.dificuldade().mult_quantidade
	return fator * 1.55 if sufoco else fator


func mult_vida() -> float:
	var mult := fase.mult_vida * multiplicador_ciclo() * (1.0 + tempo / 420.0 * CRESCIMENTO_DA_VIDA) * Corrida.dificuldade().mult_vida
	return mult * 1.45 * _peso_sufoco() if sufoco else mult


func mult_dano() -> float:
	# No Sufoco o dano da fase pesa pouco: a pressão vem do relógio, e o amanhecer tem de ser possível também nas últimas.
	var da_fase := lerpf(1.0, fase.mult_dano, 0.2) if sufoco else fase.mult_dano
	var mult := da_fase * sqrt(multiplicador_ciclo()) * (1.0 + tempo / 600.0 * 0.3) * Corrida.dificuldade().mult_dano
	return mult * 1.35 * _peso_sufoco() if sufoco else mult


func chance_elite() -> float:
	var chance := fase.chance_elite + 0.04 * Corrida.ciclo
	if tempo > 150.0:
		chance += 0.01 + (tempo - 150.0) / 3000.0
	if sufoco:
		chance += do_ato("elite")
	return clampf(chance, 0.0, 0.6 if sufoco else 0.35)
