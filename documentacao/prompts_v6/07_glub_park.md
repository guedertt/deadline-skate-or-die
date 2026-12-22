# Etapa 07 — Fase nova: Glub Park

Um parque aquático abandonado e patrocinado pela Glub Cola, **entre o Metrô e a Usina**. O jogo passa a ter 6 fases:
Pista Velha (0), Pizzaria (1), Metrô (2), **Glub Park (3)**, Usina (4), Marco Zero (5).

## Referências (só o princípio)

- Piscinas vazias da Califórnia dos anos 70, onde o skate de bowl nasceu.
- Parques aquáticos abandonados de verdade: azulejo solto, tobogã desbotado, mato no ralo, mascote rachado.
- *Tony Hawk's Pro Skater 3 e 4*: linhas que atravessam a fase inteira e um evento que muda o lugar.

## Parte A — Trocar os índices com segurança (faça primeiro)

Usina passa de 3 para 4 e Marco Zero de 4 para 5. Procure cada índice fixo; os que já foram achados:

- `ferramentas/gerar_dados.py` (FASES) e `dados/fases/*`; `ferramentas/gerar_cenas.py`;
- `fases` e `fases_destaque` dos poderes em `ferramentas/gerar_dados_v4.py`: 3→4, 4→5, e decida em quais o 3 entra;
- `MapaDaCorrida.NOS` e `CAMINHOS`; `PistaBonus._fase_base` (o `match 1/2/3` vira por **id** da fase);
- `Validacoes.validar_fases()` ("Esperadas 5 fases"); `cofre.gd` (`mini(indice_fase, 4)`);
- cutscenes (`_lugar(3, …)`, `_lugar(4, …)`) e textos "fase 4", "fase 5" em subtítulos, cutscenes e documentação;
- testes que usam `fase(4)` ou `indice_fase = 4`; `ferramentas/qa/capturar.gd` (`FASE=n`);
- dicionários por id sem o lugar novo: `SistemaDeClima.ambientes`, `AtaquesDeChefes.ATAQUE_DO_LUGAR`,
  `ConstrutorDeChefes.acessorios_do_lugar`, `AparenciaDeZumbis.FIGURINOS_DO_LUGAR`, `MapaMundi.BAIRROS`.

Sempre que der, troque índice por id.

### Migração do save

`migrar()` hoje roda sem olhar a versão. Suba `VERSAO` para 6 e faça a mudança **só quando a versão lida for menor que 6**,
para nunca aplicar duas vezes. Atenção: `_mesclar()` copia o `versao` antigo por cima do novo, então grave
`versao = VERSAO` depois de migrar. Migre:

- corrida salva: `indice_fase` 3→4, 4→5, e o mesmo em cada item de `historico_fases`;
- quem já tinha passado do Metrô (nó atual, concluído ou visto em `usina`, `revanche_do_rei` ou `marco_zero`) recebe
  `glub_park` em `nos_concluidos`, para não ficar preso;
- estatística `maior_fase`, que usa o total de fases por ciclo: converta de base 5 para base 6;
- crie `fases_vencidas` (lista de ids, permanente) a partir das estrelas e da corrida salva, e registre nela ao vencer
  uma fase. A etapa 14 usa.

Teste com saves de exemplo: antes do Metrô, na Usina, no Marco Zero, em ciclo 2 e já migrado.

## Parte B — O lugar

`scripts/fases/cenarios/glub_park.gd` (`extends ConstrutorDeLugar`), cena `cenas/pistas/glub_park.tscn`, uns 170 × 140 m,
relógio de 8 min 30 s. Use as ferramentas existentes (`bowl`, `half_pipe`, `rampa_entre`, `trilho`, `parede`, `neon`,
`vaga`, `gap`) e crie as que faltarem.

- **Entrada (sul):** catracas, bilheteria, boca do mascote como portal, fila com corrimões em zigue-zague.
- **Piscinas secas (oeste):** quatro bowls de formatos e profundidades diferentes (rim, redondo, gota e retangular com
  raia), ligados por canaletas em que dá para passar de um ao outro.
- **Rio lento:** pista em anel, rebaixada, dando a volta no parque, com bordas grindáveis e boias que empurram.
- **Torre dos tobogãs (nordeste):** escada em caracol e **quatro tobogãs**: um aberto que se desce rolando, dois com borda
  grindável em espiral e o **Goela do Glubão**, o mais alto, com a linha de grind mais longa do jogo.
- **Piscina de ondas (norte):** fundo inclinado, com Glub no lugar da água.
- **Palco (centro):** palco de show com caixas de som, cabos e luz de festa ligada. É a arena do chefe.
- **Praça de alimentação (leste):** quiosques, telhados de palha andáveis, guarda-sóis tortos, espreguiçadeiras.
- **Infantil:** balde gigante que vira, cogumelos que servem de trampolim.

Paleta: azulejo azul desbotado, amarelo e coral queimados de sol, verde Glub brilhando à noite. **Decoração só do tema.**

### Onda verde (mecânica do lugar)

A cada 40 a 55 s toca uma sirene, luzes amarelas giram e uma marca no chão mostra até onde a onda vai (3,5 s de aviso).
Ela varre a piscina de ondas e parte da praça: arrasta zumbis, empurra o skatista e causa dano leve. Quem ollar no tempo
certo **surfa** a onda, com velocidade e pontos. Bancos e telhados ficam a salvo.

### Pontos do mundo

Lançadores novos: cogumelo e jato de ralo. Destrutíveis: guarda-sol, quiosque, boia gigante, vitrine de sorvete. Gaps com
nome engraçado. Refri, cofre, esconderijo (cabine do salva-vidas), sobrevivente, Sucateiro.

### Dados

Metas 32.000 / 85.000 / 170.000. Climas: limpo, neblina, nublado. Dificuldade provisória entre Metrô e Usina; a etapa 08
acerta todas. Som ambiente `ambiente_parque`: bomba velha, goteira, festa abafada ao longe. Poderes em destaque aqui:
Boombox e Corrimão Elétrico.

## Parte C — Quem mora lá

**Zumbis banhistas**: sunga ou maiô, boia de patinho, touca, snorkel, pé de pato (andar batendo o pé), protetor no nariz;
funcionário de colete; mascote menor. Engraçado, nada sensual, e só adultos.

**Minichefe — O Salva-Vidas**: bronzeado, apito e boia. Vida 1.700. Apito que chama e acelera zumbis; boia arremessada em
arco que prende por 1 s se acertar; investida de barriga no chão molhado.

**Chefe — O Glubão**: mascote inflável gigante, uma gota verde de óculos escuros e sorriso pintado. Vida 9.000.

- Rig próprio que **infla e murcha** (escala por partes), costura e remendo visíveis.
- Ataques: *Quicada* (três saltos com sombra), *Rolo* (vira bola e atravessa a arena), *Jato de Glub* (leque com aviso),
  *Encher* (cresce, puxa o ar e solta uma onda que se pula).
- Fase 2: um furo faz ele voar pela arena soltando ar, com trajetória marcada; murcha por 4 s e fica **vulnerável (dano
  em dobro)** antes de encher de novo.
- Derrota: estoura, chove Glub e o corpo murcho cobre a piscina, revelando o cano que leva à Usina.

Ataque do lugar: **Onda da Piscina** (`onda_da_piscina`). Registre em `NOMES`, `ATAQUE_DO_LUGAR`, `criar()`,
`peso_por_distancia()` e `TIPOS_DE_ATAQUE_CONHECIDOS`. Todos com aviso no chão e desviáveis de skate (teste da etapa 04).

## Parte D — Mapa e pista bônus

- Caminhos: Metrô → Glub Park (normal), Trilho Energizado → Glub Park (volta do bônus), Glub Park → Usina (normal).
- **Saída secreta**: descer a Goela do Glubão inteira no grind, sem cair. Condição `goela_completa`; grave no resultado da
  fase.
- Ela leva a uma pista bônus nova, **Tobogã Sem Fim** (regra `grind`, 75 s, meta 50), que desemboca na Usina.
- O marco visual no mapa atual pode ser simples: a etapa 11 refaz o mapa.

## Testes

Todas as suítes de fase e mapa com 6 fases; migração; navegação dos zumbis dentro dos bowls e na torre; onda; condição da
Goela; chefe nas duas fases; partida simulada completa no parque. Meça o desempenho com a lotação cheia.

## Capturas

`panorama` e `ceu` do parque, cada zona, onda em três momentos, minichefe, chefe inflado e murcho, figurinos.
