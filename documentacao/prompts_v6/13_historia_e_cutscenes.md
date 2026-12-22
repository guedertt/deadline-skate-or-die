# Etapa 13 — História e cutscenes

Arquivos: `scripts/cutscenes/cena_de_cutscene.gd`, `catalogo_de_cutscenes.gd`, `scripts/sistemas/gerenciador_de_cenas.gd`,
`scripts/interfaces/tela_de_cutscenes.gd`.

## Problema

Cinco das seis duram de 24 a 36 s, cada uma num lugar só, quase sempre com dois bonecos parados. Ninguém anda de skate. As
falas passam sozinhas. Nenhuma mostra alguém bebendo a Glub e virando zumbi, e uma não explica a outra.

## Referências (só o princípio)

- Aberturas de PS1 e *Crow Country*: poucos polígonos, enquadramento forte, corte no momento certo.
- Vídeo de skate: câmera baixa correndo junto, olho de peixe, corte na batida.
- *Hot Fuzz* e *Scott Pilgrim* (o filme): corte rápido, piada visual, objeto comum tratado como épico.
- Quadrinhos de zine: página inteira só nos momentos que merecem.

## Parte A — Motor

A linha do tempo por segundos não serve para fala que espera. Troque por **passos** em sequência:

- `cena(lugar, hora)` com corte, fusão ou cortina de xerox; vários lugares por cutscene, carregados antes para não engasgar;
- `acao([...])`: movimentos em paralelo que correm direto; `fala(quem, texto)`: **espera Enter / clique / A**;
- enquanto espera, **a cena continua viva**: respiram, olham em volta, gesticulam, zumbis andam ao fundo, câmera respira.
  Nunca congelar;
- primeiro Enter completa o texto que está aparecendo, o segundo avança; uma tecla pequena pulsa quando pode avançar;
- `escolha`, `quadro`, `narracao`, `som`, `musica`, `espera`; bonecos com caminho, corrida, **skate de verdade** (rema, ollie,
  grind), pulo, soco, queda, olhar para alvo e segurar objeto;
- câmera em trilho, seguindo, tremida, contra-plongée, olho de peixe, cortes por batida.

**Pular: segurar Esc por 1 s**, com um círculo que enche. Um toque só mostra o aviso. Enter nunca pula ação sem fala.

Roteiros em arquivos separados: `scripts/cutscenes/roteiros/<id>.gd`. Falas de até 90 caracteres, no máximo duas linhas.
Continuam os rostos expressivos, a fita Dymo e os quadros de zine (no máximo dois por cutscene).

## Parte B — A história

**A lata.** O Bode acha uma Glub Cola fechada no primeiro minuto e **a carrega fechada até o fim**. Ela aparece em toda
cutscene. **O cartaz.** O garoto-propaganda da Glub, um skatista famoso e sorridente, está em toda parte. Ele é o **Pro
Morto**. Quem jogar com atenção percebe antes. **Glub transforma.** Isso é mostrado, não explicado.

Tom: engraçado, perigoso, sem terror nem sangue. Amizade de verdade por baixo da zoeira. Escreva falas com voz própria: Bode
direto e teimoso; Rata esperta e impaciente; Tijolo seco, de poucas palavras; Corre ansioso, fala de prazo e nota; Marrom
debochada e brava.

### 7 cutscenes principais (1 a 2 min, 4 a 6 cenários cada)

1. **A LATINHA** (primeiro JOGAR). Fim de tarde, a turma em sessão: cada um manda uma manobra e a câmera corre junto. O
   Tijolo conta que arrumou um bico numa fábrica; a Marrom, que vai tocar numa festa; o Corre sai para uma entrega. Ao fundo,
   o Zelador compra uma Glub na máquina e bebe; ninguém repara. O Bode fica por último, acha a lata, o Zelador aparece
   estranho, a rua enche. **Fuga de skate** pelo bairro, corrimão, telhado, e o caminhão da Glub quase o atropela. Ele cai de
   volta na Pista Velha, cercado. *Puxa a Fase 1.* Depois, a pergunta do tutorial.
2. **ENTREGA ATRASADA** (Pizzaria). Bode persegue o caminhão de skate e encontra a Rata no meio do caminho. Na pizzaria, o
   Corre discute a nota com um cliente, que bebe a Glub e **vira zumbi na frente deles**. Cozinha vira confusão: farinha,
   bandeja, forno. O estacionamento enche e o Rei do Trânsito fecha a saída. *"É o refri."*
3. **ÚLTIMA COMPOSIÇÃO** (Metrô). Em alta velocidade: a **Rata luta em cima do caminhão**; Bode e Corre correm atrás de
   skate e moto. O caminhão fura a barreira e despenca na vala; o trem que não para passa por cima da carga. A Glub escorre
   para os trilhos, e algo enorme se mexe no túnel.
4. **GLUB DE GRAÇA** (Glub Park). Luz de festa, multidão, copo na mão de todo mundo. A **Marrom** está no palco com a banda.
   Brinde geral. O som falha, a plateia muda, o show vira briga: guitarra, mosh, caixa de som. Os três chegam pelos
   tobogãs. Atrás do palco, o mascote inflável abre os olhos.
5. **INGREDIENTE SECRETO** (Usina). A turma **desce de skate por dentro do cano**. Sai nas esteiras, passa disfarçada entre
   operários zumbis e vê o lixo radioativo virar refri. Encontra o **Tijolo**, de uniforme, no primeiro dia de bico: *"Falei que
   o serviço era estranho."* Ele puxa a alavanca para desligar tudo. Errado: a Prensa acorda.
6. **O DIA SEGUINTE** (Marco Zero). Abre na **fuga da explosão**, os cinco de skate, passarela caindo atrás. Clarão. Silêncio.
   Poeira, a cidade destruída, a loja de skate sem teto. Eles atravessam a pé. Na beira da cratera, um cartaz rasgado: o rosto
   do garoto-propaganda. Lá embaixo, **o mesmo rosto**: o Pro Morto, o primeiro a beber. O Bode aperta a lata.
7. **AMANHECEU** (final, depois do Pro Morto). O Pro Morto cai e, por um instante, volta a ser ele: olha o shape, sorri, solta.
   Sol nascendo. Os cinco sentados na beira, machucados. O Bode olha a lata, todos olham para ele. Ele **não abre**: põe no
   chão, monta no skate e **esmaga com um ollie**. Riso. Primeira sessão na cratera, câmera subindo. Créditos com cenas
   curtas dos moradores.

### 5 cenas de ligação (15 a 20 s, depois do Sufoco de cada fase)

- **Pista Velha:** o Zelador cai e uma lata vazia rola do bolso; caixas da Glub no chão com endereço: Pizzaria 24h.
- **Pizzaria:** o Rei cai, mas o **motorista zumbi** arranca com o caminhão, e a Rata se pendura atrás.
- **Metrô:** no meio do entulho, a nota de entrega: "GLUB PARK — HOJE — FESTA DE LANÇAMENTO, TUDO DE GRAÇA".
- **Glub Park:** o Glubão murcha e revela o cano. A Marrom olha o buraco e dropa primeiro.
- **Usina:** a Prensa cai sobre o painel. Sirene, contagem, o Tijolo: *"Era só puxar a alavanca."* Corram.

Cada uma toca **só na primeira vez** que a fase é vencida, antes de voltar ao mapa. Pista bônus não toca cena.

### Coerência

- Uma cena só cita o que o jogador já viu. A ordem do mapa é linear entre as fases, então não há como pular; confira de novo
  com a etapa 11 pronta e proteja o caso do `mapa_liberado` (não quebra se faltar a anterior).
- A história é da turma, com o Bode no centro, mesmo se o jogador usa outro skatista.
- Mesma roupa, lata, machucado e hora do dia entre uma cena e a seguinte. Faça uma tabela de continuidade no `PROGRESSO.md`.
- O nome da fase não aparece mais no fim da cutscene: a entrada da etapa 12 já faz isso.

## Parte C — Integração

- `CatalogoDeCutscenes`: 12 entradas, com tipo (principal ou ligação) e ordem. "Rever cutscenes" mostra só as vistas e tem
  "ver em sequência".
- Save: quem já viu as antigas verá as novas. Migre `cutscenes_vistas` renomeando as antigas com sufixo `_v5`.
- Fluxo novo: fase vencida → tela de resultado → ligação → mapa. Marco Zero → final → créditos → ciclo novo.
- Música: use as faixas atuais e crie em `gerar_audio.py` ao menos `perseguicao`, `show_da_marrom` e `amanhecer`, originais.

## Qualidade (o ponto principal deste pedido)

- Nenhum plano parado por mais de 4 s sem fala; a cada 15 s, mudança de lugar, ângulo ou situação.
- Toda cutscene principal tem **pelo menos uma cena de ação de 10 s ou mais** e alguém andando de skate.
- Expressão, olhar e gesto combinam com cada fala. Ninguém atravessa parede nem flutua.
- Assista a cada uma inteira pelas capturas (uma a cada 1,5 s, em folha). Está chata, confusa ou travada? Refaça o trecho.

## Testes

- Todas tocam do começo ao fim, avançando e pulando em qualquer ponto; memória liberada; `time_scale` e pausa normais.
- Fala não avança sozinha; ação avança; um toque em Esc não pula; segurar 1 s pula.
- Cada uma toca uma vez, na hora certa; saves novos e antigos.
- Textos nos limites, sem inglês, sem cortar.
