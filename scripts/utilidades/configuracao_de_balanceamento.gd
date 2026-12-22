class_name ConfiguracaoDeBalanceamento
extends Resource
## Parâmetros globais de balanceamento. O arquivo editável fica em
## configuracoes/balanceamento/balanceamento.tres — altere lá sem tocar no código.

@export_group("Dano das manobras")
## Dano-base por classe de manobra (índice 0 = classe 1).
@export var dano_por_classe: PackedFloat32Array = PackedFloat32Array([10.0, 18.0, 32.0, 55.0, 95.0])
## Raio (m) da onda de impacto por classe.
@export var raio_por_classe: PackedFloat32Array = PackedFloat32Array([3.5, 4.5, 5.5, 6.5, 8.0])
## Quanto cada manobra adicional aumenta o multiplicador do combo.
@export var crescimento_combo: float = 0.25
@export var multiplicador_combo_maximo: float = 6.0
## Bônus por "transição difícil": 1 + fator * (classe_anterior + classe_atual - 2).
@export var fator_transicao: float = 0.25
## Fator aplicado a cada repetição da mesma manobra dentro do combo.
@export var penalidade_repeticao: float = 0.6
@export var chance_critico_base: float = 0.05
@export var multiplicador_critico_base: float = 1.75
## Redução de dano em inimigos blindados (elites) para manobras abaixo da classe 3.
@export var reducao_blindagem: float = 0.6

@export_group("Combo")
@export var janela_combo_base: float = 2.6
@export var pontos_por_segundo_grind: float = 120.0
@export var pontos_por_segundo_manual: float = 80.0
@export var intervalo_pulso_grind: float = 0.35
@export var fator_dano_grind: float = 0.45

@export_group("Jogador")
@export var vida_base: float = 100.0
@export var invencibilidade_apos_dano: float = 0.55
@export var tolerancia_aterrissagem_base: float = 0.06
@export var duracao_queda: float = 1.3
@export var dano_atropelo_base: float = 4.0
@export var velocidade_minima_atropelo: float = 7.0
@export var dano_pancada_a_pe: float = 9.0

@export_group("Progressão")
@export var xp_nivel_base: float = 6.0
@export var xp_crescimento_linear: float = 4.0
@export var xp_crescimento_exponencial: float = 1.11
@export var opcoes_de_melhoria: int = 3

@export_group("Pontuação")
@export var multiplicador_rua_maximo: float = 8.0
@export var ganho_multiplicador_por_abate: float = 0.04
@export var ganho_multiplicador_por_combo: float = 0.35
@export var tempo_decaimento_multiplicador: float = 4.0
@export var pontos_chefe: int = 5000
@export var pontos_minichefe: int = 1500
@export var pontos_fase_concluida: int = 3000
@export var pontos_por_estrela: int = 2500

@export_group("Recompensas")
@export var latinhas_por_estrela: int = 20
@export var latinhas_fase_concluida: int = 30
@export var chance_cura: float = 0.012
@export var chance_ima: float = 0.004
