# Etapa 08 — Força, dificuldade e Sufoco

**Prioridade do dono:** *"não tenho a sensação de estar ficando mais forte"*. E hoje o jogo está **difícil demais**.

## O que o código mostra hoje

- Vida dos zumbis: cresce 1,5× dentro da Fase 1 e chega a uns 7,4× no fim do Marco Zero
  (`mult_vida` 4,0 × 1,86 do tempo).
- A única melhoria de dano geral, a Lixa Afiada, dá +12% por nível, até 8: menos de 2×.
- Zumbi comum tem 24 de vida e a manobra fácil dá 10: morre em 3. Com a primeira Lixa dá 11,2 e **continua morrendo em 3**.
- `taxa_de_surgimento()` aumenta 3% por nível do jogador a partir do 5.

## Referências (só o princípio)

- *Vampire Survivors*: no começo você foge; no fim atravessa a tela. As evoluções mudam o que a arma faz.
- *Hades*: cada escolha muda o jeito de jogar, não só um número.
- *Left 4 Dead*: a pressão sobe, atinge um pico e **alivia**, de propósito.
- *Risk of Rain 2*: poder visível no corpo e na tela.

## Meta (é isto que precisa ser sentido)

- **Começo da corrida:** foge de grupo e escolhe a briga. Comum morre em 3 manobras fáceis.
- **Meio:** encara um grupo inteiro com um combo bom. Comum morre em 2.
- **Fim:** atravessa a horda; uma manobra média mata um comum. Só elite, tipos pesados e chefe seguram.

## Tarefas

### 1. Régua

Crie `ferramentas/qa/tabela_de_forca.gd`, que calcula com o código real e grava `documentacao/tabela_de_forca.md`: para
cada fase, no começo, meio e fim, quantos golpes cada tipo de zumbi aguenta e quantos segundos dura cada chefe, com três
montagens: **fraca** (escolhas aleatórias), **média** e **boa**. Gere o "antes" agora e o "depois" no fim. Estime o nível
do jogador por fase com a partida simulada.

### 2. Zumbis

- Campo novo em `DadosDoInimigo`: `escala_vida` (0 a 1), aplicado só no que passa de 1:
  `vida = base × (1 + (mult_vida − 1) × escala_vida)`.
- Ponto de partida: comum e corredor 0,25; bombado 0,3; cuspidor 0,5; mutante 0,8; tanque 1,0. Elite usa a do tipo.
- `mult_vida` das 6 fases: 1,0 / 1,45 / 2,0 / 2,6 / 3,3 / 4,0. `mult_dano`: 1,0 / 1,15 / 1,3 / 1,5 / 1,7 / 1,9.
- Crescimento por tempo dentro da fase: 0,6 → 0,35.
- Interpole surgimento, lotação e elites para as 6 fases, mantendo a primeira e a última perto do atual.
- Mantenha os 3% de surgimento por nível: com comuns mais fracos, vira mais gente para atropelar.

### 3. Jogador

- Cada nível dá **+4% de dano** próprio (fator à parte, em `balanceamento.tres`), além da carta.
- As três primeiras melhorias chegam em até 90 s de jogo normal na Fase 1.
- Lixa Afiada: +20% por nível. Revise as outras de combate para que **cada nível mude ao menos uma conta de golpes** ou um
  comportamento visível.
- **Marcos no nível 3 e no máximo**, em todas as melhorias e poderes. Escreva a tabela completa em dados (`marcos` em
  `DadosDaMelhoria`), com nome curto e efeito real. Exemplos:

| Melhoria | Nível 3 | Máximo |
|---|---|---|
| Lixa Afiada | a onda corta de novo 0,2 s depois | a segunda onda explode |
| Impacto Amplo | a onda puxa os zumbis antes de empurrar | deixa uma onda menor no lugar |
| Remada Forte | cada remada solta uma lufada que empurra | remada deixa rastro cortante |
| Ímã de Geladeira | puxa também latinhas longe | ao puxar 20 gemas, solta um pulso de dano |
| Escudo de Bueiro | quebra jogando estilhaços | volta como tampa arremessada |
| Boombox | o grave deixa tonto | duas caixas em dueto |

- **Cartas fracas**: junte ou reforce. Freio de Mão entra em Trucks Soltos; Pé de Borracha ganha queda evitada a cada 20 s;
  Olho Grande também transforma latinha em cura pequena; Asa-Delta e Mola no Shape viram uma só. Toda escolha precisa ser
  sentida em até 10 segundos. Migre melhorias removidas em corrida salva para a que as absorveu.

### 4. Força visível

Índice de força de 0 a 1 (dano total, área e níveis), usado para: tamanho e cor da onda, distância que o zumbi voa,
peso do som, número de estilhaços e brilho do shape. Cresce aos poucos, sem esconder avisos no chão.

### 5. Subir de nível

Explosão de 7 m que mata comuns, empurra o resto e cura 10% da vida, **antes** da tela de cartas. Chefe só sente o empurrão
visual e um dano pequeno.

### 6. Três dificuldades

| | Rolê | Quebrada (padrão) | Deadline |
|---|---|---|---|
| Quantidade de zumbis | 65% | 85% | 100% |
| Pausa entre ataques | +35% | +15% | normal |
| Tipos e golpes extras | nenhum a mais | nenhum a mais | zumbis combinam ataques e chefes ganham um golpe a mais |
| Vida / dano deles | 90% / 70% | 100% / 85% | 105% / 100% |
| Latinhas | 80% | 100% | 150% |

**Quebrada é mais fácil que o jogo de hoje; Deadline fica perto da dificuldade atual.** O jogador cresce igual nas três.
Dados em `dados/dificuldades/`. Escolha na seleção de skatista (três pichações ao lado de DROPAR, com uma frase cada);
guardada na corrida e mostrada na pausa e nos Recordes. A primeira corrida usa Quebrada sem perguntar. Saves antigos:
Quebrada. Sem ajuda extra para quem morre muito, e os avisos de golpe ficam como estão.

### 7. Ritmo em ondas

`SistemaDeOndas` alterna **aperta** (35 a 45 s, surgimento subindo), **pico** (horda) e **respiro** (12 a 15 s, só
vagantes). Cada ciclo é mais forte que o anterior. No respiro, a música baixa e as gemas próximas são puxadas. Chefe e
Sufoco têm ritmo próprio. No começo de cada fase, a partir da segunda, a primeira onda é só de zumbis que antes davam
trabalho e agora caem fácil; os tipos novos entram depois.

### 8. Relógio e Sufoco

- **Chefe da fase chega:** a `BarraDeTempo` sai da tela inteira; fica só a barra de vida dele no topo.
- **Chefe cai:** o relógio volta caindo com um baque, escrito **SUFOCO**, contando de 3:00 para trás.
- `DURACAO_SUFOCO` 180 s e `_peso_sufoco()` usando essa constante (hoje tem 300 fixo). Mais intenso que antes, na medida.
- Cor do relógio: vermelho → laranja → dourado. O céu clareia **aos poucos** junto (`hora_do_ceu()` de 1 a 2), sem salto.
- **Baú a cada 30 s, cada um melhor**: 1 comum, 2 comum com carta extra, 3 rara garantida, 4 duas escolhas, 5 épica
  garantida, 6 (amanhecer) épica e bônus de latinhas. Marcados na barra como tampinhas.
- **Saída**: 10 s depois do começo, um portão da arena abre com um letreiro. Encostar e segurar E por 1 s encerra: leva
  tudo que ganhou, mas não conta como amanhecer.
- **Morreu no Sufoco**: a fase conta como vencida, as melhorias ficam e perde **metade das latinhas do Sufoco** (só delas).
- Reajuste `LATINHAS_POR_SEGUNDO_SUFOCO`, a saída secreta da Pista Velha (continua sendo aguentar até o amanhecer), o
  texto do tutorial, a tela de fase concluída e conquistas que dependam disso.

## Testes

- Tabela "depois" cumpre a meta com a montagem média nas três dificuldades; chefe da fase dura de 60 a 120 s na média.
- Com qualquer melhoria de dano pega pela primeira vez, muda a conta de golpes de pelo menos um tipo.
- Todo marco tem efeito real; índice de força cresce com as escolhas; a explosão de nível não mata chefe.
- Relógio oculto no chefe; Sufoco: baús, saída, morte com metade das latinhas, amanhecer.
- Ritmo: respiro existe e a pressão média cresce ao longo da fase.

Atualize `dano_por_classe` nos testes só se mudar de propósito. No fim, escreva em `historico.md` a tabela de antes e
depois.
