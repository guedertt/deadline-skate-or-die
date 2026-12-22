class_name DadosDaConquista
extends Resource
## Conquista permanente. Quando a estatística acumulada (Salvamento.estatisticas) chega à meta,
## a conquista é obtida e entrega as recompensas: manobras de skate, golpes a pé, personagens
## ou latinhas. Os arquivos ficam em dados/conquistas/ (gerados por ferramentas/gerar_dados.py).

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
## Chave em Salvamento.dados["estatisticas"] (ex.: "abates", "golpes_a_pe", "melhor_combo").
@export var estatistica: String = ""
@export var meta: float = 1.0
## Ícone (nome do arquivo em recursos/interface/icones/, sem extensão).
@export var icone: String = "award"
## Recompensas no formato "tipo:id" — manobra:kickflip, golpe:voadora, personagem:rata, latinhas:500.
@export var recompensas: PackedStringArray = PackedStringArray()
## Ordem de exibição (as conquistas formam uma trilha do fácil ao difícil).
@export var ordem: int = 0


func recompensas_do_tipo(tipo: String) -> PackedStringArray:
	var lista: PackedStringArray = []
	for r in recompensas:
		if r.begins_with(tipo + ":"):
			lista.append(r.get_slice(":", 1))
	return lista
