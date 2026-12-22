class_name DadosDoPersonagem
extends Resource
## Personagem jogável: aparência do modelo humanoide, jeito de se mexer (clipes próprios),
## modificadores de atributos e forma de desbloqueio (conquista ou compra com latinhas).

@export var id: StringName = &""
@export var nome: String = ""
## Apelido/estilo exibido na seleção (ex.: "o equilibrado").
@export var estilo: String = ""
@export_multiline var descricao: String = ""
## Ficha da seleção: uma frase (até 70 letras) e três resumos de até 5 palavras.
@export var frase: String = ""
@export var resumo_passiva: String = ""
@export var resumo_exclusivo: String = ""
@export var resumo_poder: String = ""
@export var atributos: Dictionary = {}
## Aparência para o ModeloHumanoide (ver ModeloHumanoide.aparencia_padrao()).
@export var aparencia: Dictionary = {}
## Clipes próprios (nomes da biblioteca de animações).
@export var animacao_parado: StringName = &"parado"
@export var animacao_andar: StringName = &"andar"
@export var animacao_correr: StringName = &"correr"
@export var animacao_comemorar: StringName = &"comemorar"
## Base sobre o skate: pequenos ajustes da pose (graus por junta, somados à pose base).
@export var ajuste_postura: Dictionary = {}
@export var inicial: bool = false
## Desbloqueio: compra por latinhas (0 = não vende) ou conquista (id em dados de conquistas).
@export var preco: int = 0
@export var conquista: StringName = &""
## Cores usadas na interface (cartão de seleção, HUD).
@export var cor_destaque: Color = Color(0.95, 0.45, 0.1)
## Passiva própria (implementada em PassivaDoPersonagem): id, nome e descrição.
@export var passiva: StringName = &""
@export var nome_passiva: String = ""
@export_multiline var descricao_passiva: String = ""
## Manobra ou golpe exclusivo (id em dados/manobras ou dados/golpes).
@export var exclusivo: StringName = &""
## Poder exclusivo no sorteio de melhorias (id em dados/melhorias).
@export var poder: StringName = &""


## Nome e sequência do movimento exclusivo, para as telas (ex.: "Chifrada · → → SOCO").
func movimento_exclusivo() -> Resource:
	var golpe := BancoDeDados.golpe(exclusivo) if exclusivo != &"" else null
	if golpe:
		return golpe
	return BancoDeDados.manobra(exclusivo) if exclusivo != &"" else null


func aparencia_completa() -> Dictionary:
	var completa := ModeloHumanoide.aparencia_padrao()
	completa.merge(aparencia, true)
	return completa
