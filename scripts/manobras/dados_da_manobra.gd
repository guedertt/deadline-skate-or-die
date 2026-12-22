class_name DadosDaManobra
extends Resource
## Definição de uma manobra de skate. Cada arquivo .tres em dados/manobras/ é uma manobra.
## Para criar uma nova manobra basta duplicar um .tres e ajustar os campos — nenhum código
## precisa ser alterado.

enum Tipo {
	OLLIE,  ## O pulo básico (tecla de pulo sobre o skate).
	AEREA,  ## Manobra executada no ar (flips, giros). Se feita no chão, o skatista pula sozinho.
	SOLO,   ## Manobra de chão contínua (manual).
	GRIND,  ## Manobra em trilho/borda (grinds e slides).
}

## Família (papel no combate): cada uma é boa numa coisa, para valer a pena variar.
enum Familia {
	OLLIE,   ## O básico.
	FLIP,    ## Certeiro: muito dano no zumbi mais perto.
	GIRO,    ## Vendaval: área maior e empurrão forte.
	PEGADA,  ## Atordoa quem estiver em volta.
	GRIND,   ## Linha: dano contínuo ao longo do trilho, à frente do skatista.
	MANUAL,  ## Fôlego: cura aos poucos e protege (menos dano recebido).
}

const NOME_DA_FAMILIA := {
	Familia.OLLIE: "OLLIE", Familia.FLIP: "FLIP", Familia.GIRO: "GIRO", Familia.PEGADA: "PEGADA",
	Familia.GRIND: "GRIND", Familia.MANUAL: "MANUAL",
}
const PAPEL_DA_FAMILIA := {
	Familia.OLLIE: "BÁSICO", Familia.FLIP: "CERTEIRO", Familia.GIRO: "VENDAVAL", Familia.PEGADA: "ATORDOA",
	Familia.GRIND: "LINHA", Familia.MANUAL: "FÔLEGO",
}
const DESCRICAO_DO_PAPEL := {
	Familia.OLLIE: "Pulo básico: onda de impacto pequena em volta.",
	Familia.FLIP: "Certeiro: o zumbi mais perto leva muito dano (×2,4); os outros, pouco.",
	Familia.GIRO: "Vendaval: onda maior e empurrão forte, com um pouco menos de dano.",
	Familia.PEGADA: "Atordoa: quem estiver em volta fica tonto por um tempo.",
	Familia.GRIND: "Linha: o dano contínuo corre pelo trilho, à frente do skatista.",
	Familia.MANUAL: "Fôlego: enquanto dura, cura aos poucos e você leva menos dano.",
}

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
@export_range(1, 6) var classe: int = 1
@export var tipo: Tipo = Tipo.AEREA
## Sequência de tokens: C/B/E/D (direções), F (flip), G (giro), R (grind), P (pulo), M (maldita).
## Com um botão no meio, a manobra sai por transformação no ar (ver SistemaDeManobras).
@export var sequencia: PackedStringArray = PackedStringArray()
## Tempo máximo (s) entre dois comandos consecutivos da sequência.
@export var janela_entrada: float = 0.45
## Tempo máximo (s) para digitar a sequência inteira.
@export var tempo_maximo: float = 1.4
## Tempo de execução no ar (s). Aterrissar antes disso causa queda.
@export var duracao: float = 0.35
@export var pontos: int = 100
@export var multiplicador_dano: float = 1.0
## Rotação total da prancha em graus: X = flip (rolagem), Y = shove (giro), Z = hard/impossible.
@export var rotacao_prancha: Vector3 = Vector3.ZERO
## Giro total do corpo em graus (180, 360, 900...).
@export var rotacao_corpo: float = 0.0
## Pose especial do corpo: "", "pegada", "grind_50", "grind_lateral", "grind_nose", "grind_smith",
## "grind_dark", "manual", "nose_manual".
@export var pose: String = ""
@export var som: String = "manobra"
@export var desbloqueada_inicialmente: bool = true
## Exclusiva de um personagem: liberada desde o início só para ele, invisível para os outros.
@export var personagem: StringName = &""
## Poses-chave do corpo e do shape durante a manobra (vazio = pose normal de voo). Cada quadro tem "t"
## (0–1), juntas em graus, "shape_pos", "shape_rot" e "corpo" (ver AnimacoesDoJogador).
@export var quadros: Array[Dictionary] = []


func eh_continua() -> bool:
	return tipo == Tipo.GRIND or tipo == Tipo.SOLO


## Mistura botões (ex.: ← FLIP ← ← FLIP): só sai transformando a manobra que já está no ar.
func eh_mista() -> bool:
	return primeiro_botao() >= 0 and primeiro_botao() < sequencia.size() - 1


## Posição do primeiro botão na sequência (-1 = nenhum).
func primeiro_botao() -> int:
	for i in sequencia.size():
		if not sequencia[i] in RegistroDeManobras.TOKENS_DIRECAO:
			return i
	return -1


func eh_maldita() -> bool:
	return classe >= 6


func texto_da_sequencia() -> String:
	return FuncoesAuxiliares.sequencia_para_texto(sequencia)


func botao_final() -> String:
	return sequencia[sequencia.size() - 1] if sequencia.size() > 0 else ""


## Indica se a manobra gira a prancha ou o corpo 360° ou mais (usado pela habilidade Giro Mortal).
func tem_giro_completo() -> bool:
	return abs(rotacao_prancha.y) >= 359.0 or abs(rotacao_corpo) >= 359.0


## Família da manobra (papel no combate), deduzida do tipo, da pose e dos giros.
func familia() -> Familia:
	match tipo:
		Tipo.OLLIE:
			return Familia.OLLIE
		Tipo.GRIND:
			return Familia.GRIND
		Tipo.SOLO:
			return Familia.MANUAL
	if pose == "pegada":
		return Familia.PEGADA
	var flip := absf(rotacao_prancha.x) + absf(rotacao_prancha.z)
	var giro := absf(rotacao_prancha.y) + absf(rotacao_corpo)
	if flip > 0.0 and flip >= giro:
		return Familia.FLIP
	return Familia.GIRO


func nome_da_familia() -> String:
	return NOME_DA_FAMILIA[familia()]


func papel() -> String:
	return PAPEL_DA_FAMILIA[familia()]
