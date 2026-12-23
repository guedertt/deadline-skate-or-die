class_name DadosDoComponente
extends Resource
## Peça do skate (shape, trucks, rodas, rolamentos ou lixa). Os atributos alteram de verdade a física
## e o combate; a lixa é só visual. Os arquivos ficam em dados/componentes/.

enum Raridade { COMUM, RARO, EPICO, LENDARIO, MALDITO }

const NOME_DA_RARIDADE := ["COMUM", "RARO", "ÉPICO", "LENDÁRIO", "MALDITO"]
const COR_DA_RARIDADE := [Color(0.72, 0.7, 0.64), Color(0.25, 0.62, 1.0), Color(0.78, 0.36, 1.0), Color(1.0, 0.72, 0.12), Color(0.95, 0.12, 0.14)]

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
## "deck", "trucks", "rodas", "rolamentos" ou "lixa".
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
## Silhueta do shape (ver FormasDeShape) ou o desenho próprio do truck e da roda ("" = o comum).
@export var formato: String = "popsicle"
## Se verdadeiro, a peça emite brilho (rodas neon etc.).
@export var brilho: bool = false
@export var inicial: bool = false
@export var raridade: Raridade = Raridade.COMUM
## Rastro colorido nas manobras (ver RastroDoShape.RASTROS); "" = nenhum.
@export var rastro: String = ""
## Como a estampa e as partes se mexem (ver ShapeVivo); "" = parado.
@export var vida: String = ""
## Marca que fica no chão ao aterrissar ("racho", "gosma", "cruz"); "" = nenhuma.
@export var marca: String = ""
## Efeito pequeno no jogo (ver EfeitosDoShape.EFEITOS) e os números dele.
@export var efeito: String = ""
@export var efeito_valores: Dictionary = {}
## Como se consegue: "" = Garagem ou conquista, "chefe:<id>" ou "segredo:<fase>".
@export var obtencao: String = ""
## Dica de quem ainda não tem.
@export var dica: String = ""
## Conjunto a que pertence (ver ConjuntosDePecas); "" = nenhum.
@export var conjunto: String = ""


func nome_da_raridade() -> String:
	return NOME_DA_RARIDADE[raridade]


func cor_da_raridade() -> Color:
	return COR_DA_RARIDADE[raridade]


## Peça que cai de chefe ou fica escondida num lugar: nem loja, nem conquista.
func eh_achado() -> bool:
	return obtencao != ""
