class_name DadosDoInimigo
extends Resource
## Definição de um tipo de zumbi. Os arquivos ficam em dados/inimigos/.

enum Comportamento {
	COMUM,      ## Lento, fraco, em grandes grupos.
	CORREDOR,   ## Rápido, agressivo, pouca vida, dá botes.
	TANQUE,     ## Grande, lento, muita vida, golpe pesado em área.
	EXPLOSIVO,  ## Se aproxima e explode (também explode ao morrer).
	ATIRADOR,   ## Mantém distância e cospe projéteis.
	MUTANTE,    ## Movimento errático, saltos e ataques em sequência.
}

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
@export var comportamento: Comportamento = Comportamento.COMUM
@export var vida: float = 20.0
## Quanto do multiplicador de vida da fase este tipo sente (0 = nada, 1 = tudo). Comum e corredor
## quase não endurecem: é neles que o jogador sente que ficou mais forte.
@export_range(0.0, 1.0) var escala_vida: float = 1.0
@export var velocidade: float = 2.5
@export var dano: float = 8.0
@export var alcance_ataque: float = 1.5
@export var tempo_preparo: float = 0.45
@export var intervalo_ataque: float = 1.2
@export var raio_explosao: float = 0.0
@export var alcance_projetil: float = 0.0
@export var velocidade_projetil: float = 12.0
@export var xp: int = 1
@export var chance_latinha: float = 0.08
@export var pontos: int = 50
@export var escala: float = 1.0
@export var raio_colisao: float = 0.4
@export var cor_pele: Color = Color(0.45, 0.55, 0.38)
@export var cor_roupa: Color = Color(0.30, 0.28, 0.35)
@export var cor_detalhe: Color = Color(0.5, 0.1, 0.1)


## Vida final com o multiplicador da dificuldade (só o que passa de 1 é amortecido).
func vida_com(mult: float) -> float:
	return vida * (1.0 + (mult - 1.0) * escala_vida) if mult > 1.0 else vida * mult
