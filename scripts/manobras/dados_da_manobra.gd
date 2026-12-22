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

## Cor do rastro de fita do shape.
const COR_DA_FAMILIA := {
	Familia.OLLIE: Color(0.96, 0.95, 0.9), Familia.FLIP: Color(1.0, 0.86, 0.15), Familia.GIRO: Color(0.25, 0.6, 1.0),
	Familia.PEGADA: Color(1.0, 0.52, 0.12), Familia.GRIND: Color(0.95, 0.18, 0.15), Familia.MANUAL: Color(0.4, 0.95, 0.3),
}
## Altura do som "manobra" por família.
const TOM_DA_FAMILIA := {
	Familia.OLLIE: 1.0, Familia.FLIP: 1.12, Familia.GIRO: 0.86, Familia.PEGADA: 0.74, Familia.GRIND: 1.0, Familia.MANUAL: 1.0,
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
## "pegada" põe a manobra na família PEGADA; o desenho do corpo vem todo de `quadros`.
@export var pose: String = ""
@export var som: String = "manobra"
@export var desbloqueada_inicialmente: bool = true
## Exclusiva de um personagem: liberada desde o início só para ele, invisível para os outros.
@export var personagem: StringName = &""
## Quanto o shape sobe além do pulo no meio da manobra (m).
@export var altura_shape: float = 0.34
## Ponto do shape em volta do qual ele gira (m; zero = o meio). No Impossible é o pé de trás.
@export var eixo_do_giro: Vector3 = Vector3.ZERO
## Velocidade do giro: pontos (tempo 0–1, fração do giro 0–1). Vazio = acelera e freia. Dois pontos na
## mesma altura = pausa. O corpo tem a curva dele (Bigspin: corpo e shape em ritmos diferentes).
@export var curva_da_prancha: PackedVector2Array = PackedVector2Array()
@export var curva_do_corpo: PackedVector2Array = PackedVector2Array()
## Poses-chave (ver BonecoNoSkate). Cada quadro tem "t" (0–1) e, do que mudar:
## juntas em graus (tronco, cabeca, braco_e/d, antebraco_e/d, perna_e/d, canela_e/d; e = trás, d = frente);
## "pe_f"/"pe_t" (m): para onde o pé da frente/de trás vai (+X = peito, -X = costas, +Z = nariz);
## "cola_f"/"cola_t" (0–1): pé preso no tampo; "agacha" (0–1): quadril acima do pé (1 = perna esticada);
## "shape_pos" (m) e "shape_rot" (graus) somados ao shape; "corpo" (graus): inclina o conjunto;
## "raiz" (graus): 90 = de lado, 0 = de frente para onde anda. Contínuas usam só o primeiro quadro.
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


func cor_da_familia() -> Color:
	return COR_DA_FAMILIA[familia()]


## Fração do giro do shape feita no progresso `p` (0–1).
func giro_da_prancha_em(p: float) -> float:
	return _na_curva(curva_da_prancha, p)


func giro_do_corpo_em(p: float) -> float:
	return _na_curva(curva_do_corpo, p)


static func _na_curva(curva: PackedVector2Array, p: float) -> float:
	if curva.size() < 2:
		return p * p * (3.0 - 2.0 * p)
	var i := 0
	while i < curva.size() - 2 and p > curva[i + 1].x:
		i += 1
	return lerpf(curva[i].y, curva[i + 1].y, smoothstep(curva[i].x, curva[i + 1].x, p))


func papel() -> String:
	return PAPEL_DA_FAMILIA[familia()]
