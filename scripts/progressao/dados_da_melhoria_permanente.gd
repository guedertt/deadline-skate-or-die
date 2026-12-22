class_name DadosDaMelhoriaPermanente
extends Resource
## Desbloqueio permanente comprado na Oficina com latinhas (moeda persistente).

enum Tipo {
	ATRIBUTO,    ## Bônus inicial permanente (efeitos somados em toda corrida).
	MANOBRA,     ## Libera uma manobra (normalmente lendária).
	PERSONAGEM,  ## Libera um personagem jogável.
}

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
@export var tipo: Tipo = Tipo.ATRIBUTO
@export var nivel_maximo: int = 1
@export var custo_base: int = 100
@export var custo_incremento: int = 50
@export var efeitos: Dictionary = {}
@export var estrelas_necessarias: int = 0
## ID da manobra ou personagem liberado (para os tipos MANOBRA e PERSONAGEM).
@export var alvo_id: StringName = &""
@export var icone: String = "★"


func custo_do_nivel(nivel_atual: int) -> int:
	return custo_base + custo_incremento * nivel_atual
