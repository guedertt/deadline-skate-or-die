class_name DadosDoGolpe
extends DadosDeMovimento
## Golpe da luta a pé (estilo jogo de luta). A sequência usa direções relativas à câmera
## (C = frente/↑, B = trás/↓, E = ←, D = →) e termina num botão: S = soco (J), K = chute (K),
## X = shape (L, o skate vira arma). Sequências podem encadear botões (ex.: S S K).
## Os arquivos ficam em dados/golpes/ (gerados por ferramentas/gerar_dados.py).

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
@export var sequencia: PackedStringArray = PackedStringArray()
## Multiplicador sobre o dano base a pé (balanceamento.dano_pancada_a_pe).
@export var dano: float = 1.0
@export var alcance: float = 2.4
## Golpe em área ao redor (360°) em vez de à frente.
@export var em_area: bool = false
@export var repulsao: float = 5.0
## Arremessa o alvo para cima (gancho).
@export var lancamento: float = 0.0
@export var atordoamento: float = 0.0
## Avanço do lutador durante o golpe (m/s, voadora e investida).
@export var impulso: float = 0.0
## Tempo total em que o lutador fica preso no golpe (s).
@export var duracao: float = 0.4
## Fração da duração em que o golpe acerta.
@export var momento_impacto: float = 0.4
## Clipe da biblioteca de animações (vazio = só pose procedural).
@export var clipe: StringName = &""
@export var velocidade_clipe: float = 1.0
## Pose procedural por cima do clipe (chutes): "chute", "voadora", "giratorio", "pisao" ou "".
@export var pose: String = ""
## Usa o skate na mão como arma.
@export var com_shape: bool = false
@export var classe: int = 1
@export var pontos: int = 50
@export var inicial: bool = false
## Janela máxima entre um comando e o próximo (s).
@export var janela: float = 0.5
## Exclusivo de um personagem: liberado desde o início só para ele, invisível para os outros.
@export var personagem: StringName = &""


func botao_final() -> String:
	return sequencia[sequencia.size() - 1] if not sequencia.is_empty() else ""
