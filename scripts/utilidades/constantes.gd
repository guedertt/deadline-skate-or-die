class_name Constantes
## Constantes globais do jogo: caminhos de cenas, camadas de colisão, cores e nomes.
## Centralizar estes valores evita "números mágicos" espalhados pelo código.

# --- Caminhos de cenas -------------------------------------------------------
const CENA_INICIALIZACAO := "res://cenas/principal/inicializacao.tscn"
const CENA_MENU_PRINCIPAL := "res://cenas/menus/menu_principal.tscn"
const CENA_JOGO := "res://cenas/principal/jogo.tscn"
const CENA_MAPA := "res://cenas/menus/mapa_mundi.tscn"
const CENA_GARAGEM := "res://cenas/menus/garagem.tscn"
const CENA_CUTSCENE := "res://cenas/cutscenes/cutscene.tscn"
const CENA_JOGADOR := "res://cenas/jogador/jogador.tscn"
const CENA_ZUMBI := "res://cenas/inimigos/zumbi.tscn"
const CENA_PROJETIL := "res://cenas/inimigos/projetil.tscn"
const CENA_CHEFE := "res://cenas/chefes/chefe.tscn"
const CENA_AMBIENTE := "res://cenas/ambientes/ambiente.tscn"
const CENA_FILTRO_RETRO := "res://cenas/efeitos/filtro_retro.tscn"
const CENA_CONFIGURACOES := "res://cenas/menus/menu_de_configuracoes.tscn"

# --- Pastas de dados ------------------------------------------------------------
const PASTA_MANOBRAS := "res://dados/manobras"
const PASTA_COMBOS := "res://dados/combos"
const PASTA_INIMIGOS := "res://dados/inimigos"
const PASTA_CHEFES := "res://dados/chefes"
const PASTA_MELHORIAS := "res://dados/melhorias"
const PASTA_MELHORIAS_PERMANENTES := "res://dados/melhorias_permanentes"
const PASTA_COMPONENTES := "res://dados/componentes"
const PASTA_FASES := "res://dados/fases"
const PASTA_DIFICULDADES := "res://dados/dificuldades"
const PASTA_LOJA := "res://dados/loja"
const DIFICULDADE_PADRAO := "quebrada"
const PASTA_PERSONAGENS := "res://dados/personagens"
const ARQUIVO_BALANCEAMENTO := "res://configuracoes/balanceamento/balanceamento.tres"
const ARQUIVO_CONTROLES_PADRAO := "res://configuracoes/controles/controles_padrao.cfg"
const ARQUIVO_QUALIDADE := "res://configuracoes/renderizacao/qualidade.cfg"

# --- Arquivos do usuário ------------------------------------------------------
const ARQUIVO_SALVAMENTO := "user://salvamento.json"
const ARQUIVO_CONFIGURACOES := "user://configuracoes.cfg"

# --- Camadas de colisão (bits) ----------------------------------------------
const CAMADA_MUNDO := 1
const CAMADA_JOGADOR := 2
const CAMADA_INIMIGOS := 4
const CAMADA_CHEFES := 8
const CAMADA_PROJETEIS := 16

# --- Grupos -------------------------------------------------------------------
const GRUPO_INIMIGOS := "inimigos"
const GRUPO_CHEFES := "chefes"
const GRUPO_JOGADOR := "jogador"
const GRUPO_TRILHOS := "trilhos"
const GRUPO_INTERATIVOS := "interativos"
const GRUPO_EFEITOS := "efeitos"
const GRUPO_GERENCIADOR_INIMIGOS := "gerenciador_de_inimigos"
const GRUPO_GERENCIADOR_CHEFES := "gerenciador_de_chefes"
const GRUPO_RECOMPENSAS := "sistema_de_recompensas"
const GRUPO_MELHORIAS := "sistema_de_melhorias"
const GRUPO_XP := "sistema_de_xp"
const GRUPO_PONTUACAO := "sistema_de_pontuacao"
const GRUPO_FASE := "gerenciador_de_fases"
const GRUPO_PERIGOS := "perigos"
const GRUPO_ARENA := "arena_do_chefe"
const GRUPO_MANOBRA_DA_VEZ := "manobra_da_vez"

# --- Classes de manobra -------------------------------------------------------
const NOMES_CLASSES := ["", "FÁCIL", "MÉDIA", "DIFÍCIL", "ESPECIALISTA", "LENDÁRIA", "MALDITA"]
const CORES_CLASSES := [
	Color(1, 1, 1),
	Color(0.80, 0.85, 0.80),   # 1 — Fácil: cinza esverdeado
	Color(0.45, 0.95, 0.40),   # 2 — Média: verde tóxico
	Color(0.30, 0.70, 1.00),   # 3 — Difícil: azul elétrico
	Color(0.85, 0.35, 1.00),   # 4 — Especialista: roxo
	Color(1.00, 0.60, 0.10),   # 5 — Lendária: laranja fogo
	Color(0.20, 0.06, 0.28),   # 6 — Maldita: roxo quase preto (o brilho é COR_BRILHO_MALDITO)
]

# --- Tokens de entrada das manobras -------------------------------------------
const TOKEN_CIMA := "C"
const TOKEN_BAIXO := "B"
const TOKEN_ESQUERDA := "E"
const TOKEN_DIREITA := "D"
const TOKEN_FLIP := "F"
const TOKEN_GIRO := "G"
const TOKEN_GRIND := "R"
const TOKEN_PULO := "P"
const TOKEN_MALDITA := "M"
const COR_BRILHO_MALDITO := Color(0.45, 1.0, 0.25)
const SIMBOLOS_TOKENS := {
	"C": "↑", "B": "↓", "E": "←", "D": "→",
	"F": "FLIP", "G": "GIRO", "R": "GRIND", "P": "PULO", "M": "MALDITA",
}

# --- Paleta zine punk (v3) ------------------------------------------------------
# Xerox de fanzine: preto, concreto, verde ácido, vermelho e branco envelhecido (papel).
const COR_PRETO := Color(0.05, 0.05, 0.05)
const COR_CONCRETO := Color(0.55, 0.55, 0.53)
const COR_CONCRETO_CLARO := Color(0.76, 0.75, 0.71)
const COR_CONCRETO_ESCURO := Color(0.17, 0.17, 0.17)
const COR_VERDE_ACIDO := Color(0.7, 1.0, 0.16)
const COR_VERMELHO := Color(0.9, 0.13, 0.12)
const COR_PAPEL := Color(0.94, 0.9, 0.79)

# --- Paleta da interface ------------------------------------------------------
const COR_TOXICO := Color(0.62, 0.95, 0.25)
const COR_SANGUE := Color(0.80, 0.10, 0.12)
const COR_LARANJA := Color(1.0, 0.36, 0.22)
const COR_ROXO := Color(0.55, 0.30, 0.75)
const COR_TEXTO := COR_PAPEL
const COR_TEXTO_SECUNDARIO := Color(0.62, 0.61, 0.57)
const COR_FUNDO := Color(0.06, 0.06, 0.06, 0.92)
const COR_PAINEL := Color(0.12, 0.12, 0.12, 0.95)
const COR_OURO := Color(1.0, 0.82, 0.25)
# Nomes antigos (v2, pixação) apontam para a paleta zine: as telas mudam de identidade sem
# mudar o código de cada uma.
const COR_AMARELO := COR_PAPEL
const COR_ROSA := COR_VERMELHO
const COR_CIANO := COR_CONCRETO_CLARO
const COR_VERDE_SPRAY := COR_VERDE_ACIDO
const COR_ROXO_SPRAY := COR_CONCRETO
const COR_TINTA := COR_PRETO
const CORES_SPRAY := [COR_AMARELO, COR_ROSA, COR_CIANO, COR_VERDE_SPRAY, COR_LARANJA, COR_ROXO_SPRAY]

const NOMES_RARIDADE := ["", "COMUM", "RARA", "ÉPICA"]
const CORES_RARIDADE := [Color.WHITE, Color(0.75, 0.78, 0.75), Color(0.35, 0.65, 1.0), Color(0.85, 0.40, 1.0)]

const NOMES_CATEGORIA_MELHORIA := ["MOVIMENTO", "COMBATE", "SOBREVIVÊNCIA", "UTILIDADE", "HABILIDADE"]

const NOMES_TIPO_COMPONENTE := {
	"deck": "Shape",
	"trucks": "Trucks",
	"rodas": "Rodas",
	"rolamentos": "Rolamentos",
}
const ORDEM_TIPOS_COMPONENTE := ["deck", "trucks", "rodas", "rolamentos"]

const NOMES_ATRIBUTOS := {
	"vida_maxima": "Vida máxima",
	"regeneracao": "Regeneração (vida/s)",
	"reducao_dano": "Redução de dano",
	"velocidade_caminhada": "Velocidade a pé",
	"velocidade_maxima": "Velocidade máxima",
	"aceleracao": "Aceleração",
	"curva": "Curva",
	"aderencia": "Aderência",
	"frenagem": "Frenagem",
	"controle_aereo": "Controle aéreo",
	"impulso_pulo": "Altura do ollie",
	"estabilidade": "Estabilidade (aterrissagem)",
	"equilibrio": "Equilíbrio (grind/manual)",
	"manuseio": "Manuseio de manobras",
	"eficiencia": "Eficiência de rolagem",
	"mult_dano": "Dano das manobras",
	"chance_critico": "Chance de crítico",
	"mult_critico": "Dano crítico",
	"crescimento_combo": "Crescimento do combo",
	"janela_combo": "Duração do combo",
	"mult_dano_especial": "Dano de manobras difíceis",
	"raio_impacto_mult": "Raio de impacto",
	"raio_coleta": "Raio de coleta",
	"mult_xp": "Experiência",
	"mult_latinhas": "Latinhas",
	"chance_drop_extra": "Chance de itens extras",
	"segunda_chance": "Segunda chance",
	"rerrolagens": "Rerrolagens",
	"dano_a_pe": "Dano a pé",
}

# Atributos expressos como percentual na interface.
const ATRIBUTOS_PERCENTUAIS := [
	"velocidade_maxima", "aceleracao", "curva", "aderencia", "frenagem", "controle_aereo",
	"impulso_pulo", "manuseio", "eficiencia", "mult_dano", "chance_critico", "mult_critico",
	"mult_dano_especial", "raio_impacto_mult", "raio_coleta", "mult_xp", "mult_latinhas",
	"chance_drop_extra", "reducao_dano", "equilibrio", "velocidade_caminhada", "dano_a_pe",
]
