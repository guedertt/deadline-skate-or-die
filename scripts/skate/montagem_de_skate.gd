class_name MontagemDeSkate
extends Resource
## Montagem pré-definida de skate (conjunto de peças). A montagem padrão define o
## equipamento inicial de um jogador novo.

@export var nome: String = "Montagem"
@export var deck: StringName = &"deck_basico"
@export var trucks: StringName = &"trucks_basico"
@export var rodas: StringName = &"rodas_basicas"
@export var rolamentos: StringName = &"rol_basico"
@export var lixa: StringName = &"lixa_preta"


func como_dicionario() -> Dictionary:
	return {"deck": String(deck), "trucks": String(trucks), "rodas": String(rodas), "rolamentos": String(rolamentos),
		"lixa": String(lixa)}
