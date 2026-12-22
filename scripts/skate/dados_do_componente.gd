class_name DadosDoComponente
extends Resource
## Peça do skate (shape, trucks, rodas ou rolamentos). Os atributos alteram de verdade a física
## e o combate. Os arquivos ficam em dados/componentes/.

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
## "deck", "trucks", "rodas" ou "rolamentos".
@export var tipo: String = "deck"
@export var preco: int = 100
@export var estrelas_necessarias: int = 0
## Bônus de atributos (mesmas chaves de AtributosDoJogador).
@export var atributos: Dictionary = {}
@export var cor_primaria: Color = Color(0.5, 0.5, 0.5)
@export var cor_secundaria: Color = Color(0.2, 0.2, 0.2)
## Estampa do shape: "listras", "caveira", "chamas", "biohazard", "xadrez", "raio", "bode", "lisa",
## e as de personagem: "chifres", "entrega", "anarquia", "rato", "tijolos".
@export var estampa: String = "lisa"
## Formato do shape: "popsicle", "old_school", "cruiser".
@export var formato: String = "popsicle"
## Se verdadeiro, a peça emite brilho (rodas neon etc.).
@export var brilho: bool = false
@export var inicial: bool = false


func texto_dos_atributos() -> String:
	var linhas: PackedStringArray = []
	for chave in atributos:
		var nome_atributo: String = Constantes.NOMES_ATRIBUTOS.get(chave, chave)
		linhas.append("%s %s" % [FuncoesAuxiliares.formatar_atributo(chave, float(atributos[chave])), nome_atributo])
	if linhas.is_empty():
		return "Sem bônus (peça padrão)"
	return "\n".join(linhas)
