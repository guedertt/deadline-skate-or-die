class_name DadosDaFase
extends Resource
## Configuração completa de uma fase (pista): ambiente, dificuldade, composição de zumbis,
## duração, minichefe, chefe final e metas de pontos para as estrelas.
##
## A fase é guiada pelo tempo: começa no fim de tarde e escurece até a madrugada em `duracao`
## segundos. O minichefe chega em `fracao_minichefe` da duração (já de noite) e o chefe final
## quando o tempo acaba. Depois do chefe vem o sufoco, até o amanhecer.

@export var id: StringName = &""
@export var indice: int = 0
@export var nome: String = ""
@export var subtitulo: String = ""
@export_multiline var descricao: String = ""
## Cena da pista (cenas/pistas/*.tscn).
@export var cena_pista: String = ""
## Fase da trilha (TrilhaSonora.FAMILIA): quatro etapas que aceleram com o relógio.
@export var musica: String = "pista_velha"

@export_group("Tempo e estrelas")
## Segundos do início da fase até o chefe final (fim de tarde → madrugada).
@export var duracao: float = 360.0
## Fração da duração em que o minichefe aparece.
@export_range(0.1, 0.95) var fracao_minichefe: float = 0.55
## Pontos feitos nesta fase para 1, 2 e 3 estrelas.
@export var metas_de_pontos: PackedInt32Array = PackedInt32Array([15000, 40000, 80000])

@export_group("Chefes")
## Minichefe da fase (o primeiro da lista).
@export var minichefes: PackedStringArray = PackedStringArray()
@export var chefe: StringName = &""

@export_group("Hordas")
## {id_do_inimigo: peso}
@export var composicao: Dictionary = {}
## Tempo (s) a partir do qual cada tipo pode surgir nesta fase: {id: segundos}.
@export var tempo_liberacao: Dictionary = {}
## Tipos da primeira onda {id: peso}, sem elites: gente que dava trabalho antes e agora cai fácil.
## Vazio (Pista Velha) = o sorteio normal.
@export var primeira_onda: Dictionary = {}
@export var mult_vida: float = 1.0
## Quanto vale a XP desta fase: as últimas têm mais zumbis, e sem isto o nível no chefe passaria do combinado (13 a 20).
@export var mult_xp: float = 1.0
@export var mult_dano: float = 1.0
@export var taxa_spawn_base: float = 1.0
@export var taxa_spawn_crescimento: float = 0.012
## Teto de zumbis vivos da fase = SistemaDeOndas.TETO_BASE × este valor.
@export var max_inimigos_mult: float = 1.0
@export var chance_elite: float = 0.0

@export_group("Ambiente")
## Climas possíveis (sorteado a cada visita): "por_do_sol", "limpo", "nublado", "chuva", "neblina".
## A hora (fim de tarde → madrugada → amanhecer) não é clima: vem do relógio da fase.
@export var climas: PackedStringArray = PackedStringArray(["por_do_sol"])
## Partículas atmosféricas: "poeira", "cinzas", "vagalumes", "esporos", "brasas".
@export var particulas: String = "poeira"
@export var cor_ceu_topo: Color = Color(0.2, 0.15, 0.3)
@export var cor_ceu_horizonte: Color = Color(0.9, 0.45, 0.2)
@export var cor_chao: Color = Color(0.1, 0.08, 0.08)
@export var cor_sol: Color = Color(1.0, 0.6, 0.35)
@export var energia_sol: float = 1.0
## X = elevação (graus), Y = azimute (graus).
@export var angulo_sol: Vector2 = Vector2(12, 60)
@export var cor_ambiente: Color = Color(0.35, 0.3, 0.4)
@export var energia_ambiente: float = 0.6
@export var cor_neblina: Color = Color(0.5, 0.35, 0.3)
@export var densidade_neblina: float = 0.015
@export var recompensa_base: int = 25
