# Conferência do pedido da v6.3, item por item

Onde está cada coisa pedida em `PEDIDO.md` e o que cobra que ela continue certa. Cenários começam com `_` (rode com
`-- --cenario=_nome`); os outros são testes rápidos (`-- --suite=trecho`).

## 01 Conferir a 6.2
| Pedido | Onde está | Quem cobra |
|---|---|---|
| B. Manobra liberada na hora | `SistemaDeManobras`, `ManobraDaVez` | `_manobra_na_hora` |
| C. Grind no corrimão de verdade | gesto `trilho` em `CenaDeCutscene` | `_cutscenes_1` a `_8` |
| D. Braços das cutscenes | `GuardaDosBracos`, `PoseProcedural` | `_bracos_fora_do_corpo` |
| E. Números da documentação | `ferramentas/numeros_da_documentacao.py` | suíte `documentacao` |

## 02 Melhorias e mochila
| Pedido | Onde está | Quem cobra |
|---|---|---|
| A. Duas telas seguidas, melhoria sozinha, teto por gema, ímã de 45 m | `SistemaDeMelhorias`, `MelhoriasSozinhas`, `SistemaDeRecompensas` | `_chuva_de_cartas` |
| B. O que vai na mochila | `TelaDaMochila.abrir_escolha`, `Corrida.fechar_mochila` | `_o_que_vai_na_mochila`, `_mochila_no_mapa`, jornada completa |
| C. MANOBRA NOVA e fita no respiro | `CentralDeAvisos`, `FitasNovas` | `_manobra_nova_no_respiro` |

## 03 Vídeo
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Três estilos | `EstiloVisual`, `recursos/shaders/*_bonito`, `comum_*.gdshaderinc` | `_trocar_de_estilo` (20 trocas) |
| Opções separadas, FICOU BOM?, detectar | `AbaDeVideo`, `MedidorDeVideo`, `ContadorDeFps` | `_aba_de_video`, `teste_migracao_do_video` |
| Vídeo não muda zumbi | `max_inimigos` em `configuracao_de_balanceamento.gd` | `_video_nao_muda_a_luta` |

## 04 Música
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Quatro etapas, minichefe, chefes por forma, Sufoco | `TrilhaSonora`, `ferramentas/gerar_audio.py` | `_trilha_acelera`, `amostras_da_trilha.py` |
| Relógio de batida | `Audio.batida_atual()` e irmãs, `Eventos.batida` | `_relogio_de_batida` |

## 05 Sufoco
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Três atos, minichefe de volta, baú extra | `SistemaDeDificuldade.ATOS`, `SistemaDeOndas` | `_sufoco_em_atos` |
| Vermelho contínuo, bordas, relógio rachado | `BordaDoSufoco`, `BarraDeTempo`, céu da fase | `_sufoco_em_atos`, fotos `sufoco_atos` |
| Prêmios e portão | `LATINHAS_POR_SEGUNDO_SUFOCO`, `LATINHAS_DO_BAU`, `PortaoDoSufoco`, tapume | `_sufoco_em_atos` |
| Alvo de quantos aguentam; a cura rareia a cada ato | `pesos_do_sufoco`, `cura_do_sufoco` | `ferramentas/qa/medir_sufoco.sh`, `_sufoco_em_atos` |

## 06 Zumbis bizarros
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Seis tipos, elites, roupa do lugar | `CorpoBizarro`, `AparenciaDeZumbis` | `_zumbis_bizarros` |
| Movimento em 10 a 12 poses, mortes por tipo | `PassosBizarros` | `_zumbis_bizarros` |
| Gosma e vozes (no máximo 4, com silêncio) | `GosmaNoChao`, `VozesDaHorda` | `_zumbis_bizarros` |

## 07 Chefes com formas
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Formas nos dados, nenhum golpe pula | `dados/chefes/*.formas`, `Chefe` | `_formas_e_limites`, `teste_formas_dos_chefes` |
| Troca de 2 s e apresentação, sem nada na frente | `TrocaDeForma`, `CameraDeChefe` | `_troca_de_forma`, `_camera_do_chefe` |
| Ataques e perigo da arena | `AtaquesDeFormas`, `PerigoDaArena` | `_perigos_da_arena`, `_chefes_sem_derrapar`, `_fuga_da_arena_*` |
| Brutamontes de cinza no Marco Zero | `segunda_forma_em` | `teste_formas_dos_chefes` |

## 08 e 09 Skatistas
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Corpo por dado | `ProporcoesDoCorpo`, `JeitoDoCorpo`, `TralhaDosSkatistas`, `TampaDaBag` | suíte `corpos_dos_skatistas` |
| Fominha no ritmo | `BalancoDaBatida`, `AnelDaBatida`, `dados/personagens/fominha.tres` | suíte `fominha` |
| Pião 540, Piões, Só Mais Uma, shapes e história | `dados/manobras`, `poder_pioes`, `deck_recreio*`, `intro.gd` | suíte `fominha`, `_cutscenes_*` |

## 10 Trucks e rodas
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Vinte peças novas e forma das antigas | `ferramentas/pecas_do_skate.py`, `TrucksERodas`, `PecasVivas` | `teste_dez_trucks_e_dez_rodas_novos`, `teste_nada_atravessa_o_shape` |
| Partículas por raridade | `PresencaDaPeca`, `RastroDoShape` | `teste_a_mais_rara_manda_no_rastro` |
| Um orçamento de 8% | `EfeitosDoShape.LIMITE` | suíte `shapes` |

## 11 Cutscenes
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Tempo e número de falas | `CatalogoDeCutscenes.RITMO` | `_cutscenes_*`, `_falas_com_acao` |
| VERSÃO NOVA | `TelaDeCutscenes` | `_cutscenes_*` |

## 12 Balanceamento
| Pedido | Onde está | Quem cobra |
|---|---|---|
| Força | `ferramentas/gerar_dados.py`, `TetoDeDanoDoChefe` | suíte `forca`, `medir_vitorias.sh` |
| Metas de estrelas | `documentacao/tabela_de_pontos.md` | `teste_metas_de_estrelas_medidas` |
| Corrida inteira com teclas | `COMPLETA=1 ferramentas/qa/jornada.sh` | a própria jornada |
| Toda pista tem chão, também no ciclo 2 | `ConstrutorDeBairro` | `_chao_sem_furo` |
| Trocar de fase não deixa sobra na memória | `ConstrutorDeCenario`, `EstiloVisual` | `_fases_sem_sobra` |
