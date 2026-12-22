class_name DadosDaMelhoria
extends Resource
## Melhoria temporária (dura apenas a corrida atual), oferecida ao subir de nível.
## `efeitos` é um dicionário {atributo: valor_por_nivel} somado aos atributos do jogador.
## Se `habilidade` estiver preenchida, o nível da melhoria também ativa/fortalece uma
## habilidade especial (ver scripts/combate/habilidades_especiais.gd).

enum Categoria { MOVIMENTO, COMBATE, SOBREVIVENCIA, UTILIDADE, HABILIDADE }

@export var id: StringName = &""
@export var nome: String = ""
## Use {nivel} e {proximo} para valores dinâmicos; a descrição dos efeitos é gerada automaticamente.
@export_multiline var descricao: String = ""
@export var categoria: Categoria = Categoria.COMBATE
@export_range(1, 3) var raridade: int = 1
@export var nivel_maximo: int = 5
@export var efeitos: Dictionary = {}
@export var habilidade: String = ""
@export var icone: String = "✦"
@export var peso: float = 1.0
## Poder exclusivo de um personagem (só aparece jogando com ele). Vazio = qualquer um.
@export var personagem: StringName = &""
## Índices das fases em que a melhoria pode aparecer pela primeira vez (vazio = todas).
## Depois de pega, evolui em qualquer fase.
@export var fases: PackedInt32Array = PackedInt32Array()
## Fases em que ela aparece com mais frequência (o "tema" da fase).
@export var fases_destaque: PackedInt32Array = PackedInt32Array()
## Evolução (fusão): ids das duas melhorias que precisam estar no nível máximo.
@export var evolucao_de: PackedStringArray = PackedStringArray()


func eh_evolucao() -> bool:
	return not evolucao_de.is_empty()


## Pode ser oferecida agora? (personagem, fase e requisitos de fusão)
func disponivel_na_corrida() -> bool:
	if personagem != &"" and StringName(Corrida.personagem_id) != personagem:
		return false
	if eh_evolucao():
		for id in evolucao_de:
			var parte := BancoDeDados.melhoria(StringName(id))
			if parte == null or Corrida.nivel_da_melhoria(parte.id) < parte.nivel_maximo:
				return false
		return true
	if not fases.is_empty() and Corrida.nivel_da_melhoria(id) == 0 and not (Corrida.indice_fase in fases):
		return false
	return true


## Texto com os efeitos numéricos reais de UM nível desta melhoria.
func texto_dos_efeitos() -> String:
	var linhas: PackedStringArray = []
	for chave in efeitos:
		var nome_atributo: String = Constantes.NOMES_ATRIBUTOS.get(chave, chave)
		linhas.append("%s %s" % [FuncoesAuxiliares.formatar_atributo(chave, float(efeitos[chave])), nome_atributo])
	return "\n".join(linhas)
