class_name ConfiguracaoDeBalanceamento
extends Resource
## Parâmetros globais de balanceamento. O arquivo editável fica em
## configuracoes/balanceamento/balanceamento.tres — altere lá sem tocar no código.

@export_group("Horda")
## Zumbis vivos ao mesmo tempo, no máximo. Um valor só para todo computador: vídeo não muda a luta.
@export var max_inimigos: int = 110

@export_group("Dano das manobras")
## Dano-base por classe de manobra (índice 0 = classe 1).
@export var dano_por_classe: PackedFloat32Array = PackedFloat32Array([10.0, 18.0, 32.0, 55.0, 95.0, 150.0])
## Raio (m) da onda de impacto por classe.
@export var raio_por_classe: PackedFloat32Array = PackedFloat32Array([3.5, 4.5, 5.5, 6.5, 8.0, 9.5])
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
## Nenhum golpe tira mais do que esta parte da vida máxima.
@export var golpe_maximo: float = 0.7
@export var tolerancia_aterrissagem_base: float = 0.06
@export var duracao_queda: float = 1.3
@export var dano_atropelo_base: float = 4.0
@export var velocidade_minima_atropelo: float = 7.0
@export var dano_pancada_a_pe: float = 9.0

@export_group("Derrapada")
@export var derrapada_duracao: float = 0.28
@export var derrapada_invencivel: float = 0.22
@export var derrapada_distancia_lado: float = 4.0
@export var derrapada_distancia_frente: float = 5.0
@export var derrapada_distancia_ar: float = 2.5
## Parado ou devagar, a derrapada para trás ainda percorre isto.
@export var derrapada_distancia_minima: float = 3.0
@export var derrapada_cargas: int = 2
## Segundos para uma carga voltar sozinha.
@export var derrapada_recarga: float = 2.0
## Fração da velocidade que sobra em cada direção.
@export var derrapada_manter_lado: float = 0.9
@export var derrapada_manter_tras: float = 0.8
@export var derrapada_ganho_frente: float = 1.15
## Desvio perfeito: golpe que acertaria até tantos segundos depois do começo.
@export var derrapada_janela_perfeita: float = 0.15
@export var derrapada_tempo_lento: float = 0.35
@export var derrapada_intervalo_perfeito: float = 1.5
@export var derrapada_bonus_perfeito: float = 0.5

@export_group("Corrimão")
@export var corrimao_aceleracao: float = 1.2
## Teto no trilho, em relação à velocidade máxima do chão.
@export var corrimao_teto: float = 1.4
@export var corrimao_tempo_de_carga: float = 4.0
@export var corrimao_mult_pulso: float = 3.0
@export var corrimao_carga_minima: float = 0.08
@export var corrimao_raio_minimo: float = 3.0
@export var corrimao_raio_maximo: float = 8.0
@export var corrimao_mult_explosao: float = 5.0
@export var corrimao_impulso_perfeito: float = 1.2
@export var corrimao_carga_perfeita: float = 0.1
@export var corrimao_dano_do_lancamento: float = 18.0
## A cada 1,2 s num trilho longo, a chance de um zumbi se agarrar nele à frente.
@export var corrimao_chance_de_zumbi: float = 0.22
@export var corrimao_pontos_por_cima: int = 400

@export_group("Progressão")
## Dano a mais por nível do jogador, à parte das cartas.
@export var dano_por_nivel: float = 0.04
## Explosão de subir de nível: raio e dano (× mult_dano); comum e corredor morrem direto.
@export var raio_da_explosao_de_nivel: float = 7.0
@export var dano_da_explosao_de_nivel: float = 25.0
@export var cura_da_explosao_de_nivel: float = 0.1
@export var xp_nivel_base: float = 4.0
@export var xp_crescimento_linear: float = 1.5
@export var xp_crescimento_exponencial: float = 1.16
@export var opcoes_de_melhoria: int = 3

@export_group("Domínio das fitas")
## Usos para bronze, prata e ouro, por classe (1 a 6). Só muda o desenho e a cor da fita na estante.
@export var dominio_bronze: PackedInt32Array = PackedInt32Array([80, 60, 40, 25, 12, 6])
@export var dominio_prata: PackedInt32Array = PackedInt32Array([250, 200, 130, 80, 40, 20])
@export var dominio_ouro: PackedInt32Array = PackedInt32Array([700, 500, 350, 220, 110, 60])

@export_group("Pontuação")
@export var multiplicador_rua_maximo: float = 8.0
## Até onde os abates levam o Multiplicador de Rua, e o máximo que ele multiplica um abate feito com um
## combo aberto. Dali para cima, só combo: matar em massa não rende como
## andar bem.
@export var teto_da_rua_por_abate: float = 1.5
## Abate sem combo aberto (poder que mata sozinho, trombada) vale esta parte.
@export var abate_fora_de_combo: float = 0.5
## Parte dos pontos do zumbi que o abate paga (o resto dos pontos da fase tem que vir de manobra, corrimão e combo).
@export var peso_do_abate: float = 0.5
## No Sufoco a rua está lotada: tudo vale esta parte dos pontos (o prêmio dele são as latinhas e os baús).
@export var pontos_no_sufoco: float = 0.5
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
