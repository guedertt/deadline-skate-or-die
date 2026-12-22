class_name DadosDoChefe
extends Resource
## Definição de um chefe ou minichefe. Os arquivos ficam em dados/chefes/.
## Os ataques são identificados por nome e implementados em scripts/chefes/ataques_de_chefes.gd.

@export var id: StringName = &""
@export var nome: String = ""
@export var titulo: String = ""
@export_multiline var descricao: String = ""
@export var eh_mini: bool = false
## Identificador do modelo procedural (ver scripts/visual/construtor_de_chefes.gd).
@export var modelo: String = ""
@export var vida: float = 1000.0
@export var velocidade: float = 3.0
@export var dano_contato: float = 12.0
@export var dano_ataques: float = 25.0
@export var escala: float = 2.0
@export var raio_colisao: float = 1.0
## Ataques usados na fase 1 do combate.
@export var ataques: PackedStringArray = PackedStringArray()
## Ataques adicionais liberados abaixo de 50% de vida (fase 2, enfurecido).
@export var ataques_fase2: PackedStringArray = PackedStringArray()
## Golpe a mais, só na dificuldade Deadline.
@export var ataque_extra: String = ""
@export var intervalo_entre_ataques: float = 2.2
## Tipo de zumbi invocado pelo ataque "invocar".
@export var invocacao: StringName = &"comum"
@export var xp: int = 40
@export var latinhas: int = 30
@export var pontos: int = 5000
@export var cor_principal: Color = Color(0.4, 0.5, 0.35)
@export var cor_secundaria: Color = Color(0.3, 0.25, 0.3)
@export var cor_detalhe: Color = Color(0.8, 0.2, 0.1)
