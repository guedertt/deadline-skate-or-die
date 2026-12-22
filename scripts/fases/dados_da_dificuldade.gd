class_name DadosDaDificuldade
extends Resource
## Uma das três dificuldades da corrida (dados/dificuldades/*.tres). Só mexe nos zumbis, nos
## chefes e nas latinhas: o skatista cresce igual em todas.

@export var id: StringName = &""
## Ordem na seleção: 0 = mais fácil.
@export var indice: int = 0
@export var nome: String = ""
## A frase da pichação na seleção.
@export var frase: String = ""
@export var cor: Color = Color.WHITE
@export_group("Zumbis e chefes")
## Surgimento, lotação e tamanho das hordas.
@export var mult_quantidade: float = 1.0
## Pausa entre os ataques de zumbis e chefes.
@export var mult_intervalo: float = 1.0
@export var mult_vida: float = 1.0
@export var mult_dano: float = 1.0
## Chance de um zumbi emendar um segundo ataque logo depois do primeiro.
@export var chance_emendar: float = 0.0
## Chefes usam também o DadosDoChefe.ataque_extra.
@export var golpe_extra: bool = false
@export_group("Prêmio")
@export var mult_latinhas: float = 1.0
