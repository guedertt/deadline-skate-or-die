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


func configurar(nova_fase: DadosDaFase) -> void:
	fase = nova_fase


func _process(delta: float) -> void:
	tempo += delta
	if sufoco:
		tempo_sufoco += delta


## Peso extra do sufoco: 1 no começo, 1,5 no amanhecer.
func _peso_sufoco() -> float:
	return 1.0 + clampf(tempo_sufoco / GerenciadorDeFases.DURACAO_SUFOCO, 0.0, 1.0) * 0.5 if sufoco else 1.0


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
	var mult := fase.mult_dano * sqrt(multiplicador_ciclo()) * (1.0 + tempo / 600.0 * 0.3) * Corrida.dificuldade().mult_dano
	return mult * 1.35 * _peso_sufoco() if sufoco else mult


func chance_elite() -> float:
	var chance := fase.chance_elite + 0.04 * Corrida.ciclo
	if tempo > 150.0:
		chance += 0.01 + (tempo - 150.0) / 3000.0
	if sufoco:
		chance += 0.12
	return clampf(chance, 0.0, 0.45 if sufoco else 0.35)
