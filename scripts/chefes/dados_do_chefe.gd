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
## As formas, na ordem (chefe: 3, minichefe: 2). Cada uma: {nome, limite (parte da vida em que começa), ataques, intervalo,
## velocidade e escala (multiplicam as do chefe), fala, perigo ("" ou o tipo do PerigoDaArena)}. O modelo sai do número da forma
## (ConstrutorDeChefes) e a faixa da luta também (TrilhaSonora.nome_do_chefe).
@export var formas: Array[Dictionary] = []
## Fase em que ele já chega na segunda forma ("" = nenhuma).
@export var segunda_forma_em: String = ""
## Golpe a mais, só na dificuldade Deadline.
@export var ataque_extra: String = ""
## Tipo de zumbi invocado pelo ataque "invocar".
@export var invocacao: StringName = &"comum"
@export var xp: int = 40
@export var latinhas: int = 30
@export var pontos: int = 5000
@export var cor_principal: Color = Color(0.4, 0.5, 0.35)
@export var cor_secundaria: Color = Color(0.3, 0.25, 0.3)
@export var cor_detalhe: Color = Color(0.8, 0.2, 0.1)


func forma(numero: int) -> Dictionary:
	return formas[clampi(numero, 0, formas.size() - 1)]


## Todos os golpes de todas as formas, sem repetir.
func golpes() -> PackedStringArray:
	var todos := PackedStringArray()
	for f in formas:
		for ataque: String in f["ataques"]:
			if not todos.has(ataque):
				todos.append(ataque)
	if modelo == "glubao":
		todos.append("furo")  # a passagem da primeira para a segunda forma
	return todos
