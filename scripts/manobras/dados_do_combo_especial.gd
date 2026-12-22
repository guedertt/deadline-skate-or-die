class_name DadosDoComboEspecial
extends Resource
## Combinação especial de manobras. Quando a sequência de IDs aparece de forma consecutiva
## dentro de um combo (ou o combo atinge a contagem mínima), o combo especial é ativado,
## causando uma explosão extra com dano multiplicado e efeitos únicos.

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
## IDs das manobras, em ordem. Vazio = ativado apenas pela contagem mínima.
@export var sequencia: PackedStringArray = PackedStringArray()
## Número mínimo de manobras no combo (0 = ignorar).
@export var contagem_minima: int = 0
@export var multiplicador_dano: float = 2.0
@export var bonus_pontos: int = 1000
@export var raio_extra: float = 2.0
@export var cor: Color = Color(1, 0.5, 0.1)
## Efeito visual: "explosao", "fogo", "raio", "furacao", "toxico".
@export var efeito: String = "explosao"
