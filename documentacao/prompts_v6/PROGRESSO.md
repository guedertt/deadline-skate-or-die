# PROGRESSO da v6

## Onde parei

Etapas 01 a 15 prontas: versão 6.0.0 no ramo `v6`, sem push, merge nem Release (o dono decide depois de jogar).

## Tarefas

### [x] 01 — Pendências da 5.0.0
- [x] 1. Commit na main
- [x] 2. Medição de partida
- [x] 3. Zerar o save (com cópia)
- [x] 4. Ícone do executável (bode em pixel art)
- [x] 5. Pasta executavel/
- [x] 6. CLAUDE.md, commit e ramo v6

### [x] 02 — Interface de sucata
- [x] 1. Sucata3D
- [x] 2. Botões (COMUM, PRINCIPAL, PERIGO) no jogo inteiro
- [x] 3. Teclas 3D
- [x] 4. Guia de comandos do menu
- [x] 5. Rodapé da fase
- [x] 6. Sons
- [x] 7. Opções "Reduzir efeitos" e "Avisos na tela"
- [x] Testes e capturas

### [x] 03 — HUD
- [x] 1. Avisos por tipo
- [x] 2. Queda e combo perdido
- [x] 3. Teclas digitadas perto do skatista
- [x] 4. Manobra da Vez
- [x] 5. Retrato e rostos
- [x] 6. Roteiro hud_cheio
- [x] Testes e capturas

### [x] 04 — Movimento
- [x] A. Derrapada (controle, direções, cargas, ar, desvio perfeito)
- [x] A. Curva em baixa velocidade
- [x] A. Melhorias novas (Rastro de Borracha, Roda Reserva, Freada Brusca)
- [x] A. Chefes desviáveis
- [x] B1. Corrimão turbina (aceleração, carga, explosão)
- [x] B2. Latinhas/gemas nos trilhos e linhas
- [x] B3. Equilíbrio por reação
- [x] B4. Leitura no boneco
- [x] B5. Zumbi agarrado no trilho
- [x] B6. Sem troca de manobra
- [x] Testes e capturas

### [x] 05 — Manobras
- [x] A. Efeitos por classe
- [x] B. Transformar no ar e sequências novas das Lendárias
- [x] C. Classe 6 Maldita (6 manobras, conquistas, efeitos)
- [x] Testes e capturas

### [x] 06 — Animações e filmadora
- [x] A. Manobras reconhecíveis (dados de pose, rastro por família)
- [x] B. Menu de fitas (prateleira)
- [x] C. Filmadora
- [x] Número com vírgula em toda a interface
- [x] Testes e capturas

### [x] 07 — Glub Park
- [x] A. Troca de índices e migração do save
- [x] B. O lugar, onda verde, pontos do mundo, dados
- [x] C. Zumbis banhistas, Salva-Vidas, Glubão
- [x] D. Mapa, saída secreta e Tobogã Sem Fim
- [x] Testes e capturas

### [x] 08 — Força e dificuldade
- [x] 1. Régua (tabela de força)
- [x] 2. Zumbis
- [x] 3. Jogador, marcos e cartas fracas
- [x] 4. Força visível
- [x] 5. Explosão ao subir de nível
- [x] 6. Três dificuldades
- [x] 7. Ritmo em ondas
- [x] 8. Relógio e Sufoco
- [x] Testes e tabela depois

### [x] 09 — Cartas e mochila
- [x] A. Cartas em 3D
- [x] B. Mochila
- [x] Testes e capturas

### [x] 10 — Loja e seleção
- [x] A. Loja
- [x] B. Seleção na calçada
- [x] C. Animação própria
- [x] D. Ficha do skatista
- [x] Testes e capturas

### [x] 11 — Mapa novo
- [x] Ilhas, mar de Glub e ligações
- [x] Skatista do mapa e câmera
- [x] Fases, barreiras e cena da ponte
- [x] Latinhas, segredos e personagens
- [x] Tapume da fase
- [x] Erro do nome (TituloPixo)
- [x] Fluxo e salvamento
- [x] Testes e capturas

### [x] 12 — Fases cheias
- [x] A. Mapa de vazios
- [x] B. Preencher (tamanho, linhas, alturas, lugares, quebráveis, eventos, adereços, cartazes, zumbis em situação)
- [x] C. Entrada da fase
- [x] Testes e capturas

### [x] 13 — História
- [x] A. Motor de passos
- [x] B. 7 cutscenes principais e 5 ligações
- [x] C. Integração
- [x] Testes e capturas

### [x] 14 — Loja que muda
- [x] 7 estados
- [x] A turma na loja
- [x] Testes e capturas

### [x] 15 — Revisão final
- [x] 1. Pendências
- [x] 2. Lista de decisões
- [x] 3. Restos
- [x] 4. Jornada do jogador novo
- [x] 5. Jornada do jogador antigo
- [x] 6. Partida simulada
- [x] 7. Força
- [x] 8. Consistência visual
- [x] 9. Conforto e acesso
- [x] 10. Desempenho
- [x] 11. Documentação
- [x] 12. Versão 6.0.0 e exportação
- [x] 13. Commit

## Decisões tomadas
- **01**: o Godot grava no `.exe` os tamanhos 16, 32, 48, 64, 128 e 256 (o de 24 px fica só no `.ico`; o Windows reduz o de 32).
- **01**: testes de integração divididos em cenários independentes, um processo por cenário
  (`ferramentas/qa/testes.sh`): 159 s → 45 s, com as mesmas verificações.
- **01**: o `.exe` antigo com nome canônico era a versão 3; em `antigas/` ele se chama `... 3.0.exe`.
- **02**: `Button.new()` soltos: carta de melhoria (fica carta até a etapa 07), carta do skatista na seleção (etiqueta), linha da
  lista de golpes e fita VHS (são linhas/objetos, não botões) ficam; mercadoria do Sucateiro virou papelão; a tecla a
  redefinir virou tábua. Etiquetas de peça da Garagem continuam de papel (são itens de lista).
- **02**: a tecla da lista de golpes (Tab) virou ação de verdade (`lista_de_golpes`), redefinível; no controle é o LB (durante o
  tutorial o LB continua pulando o tutorial).
- **02**: o balanço do botão é proporcional à largura (tábua larga gira menos); com "Reduzir efeitos" só cresce, sem balançar.
- 03: na luta com chefe a linha da meta de pontos some, para o topo não invadir o meio da tela.
- 03: o histórico do combo ficou em uma linha só (a manobra mais antiga sai); adesivo de manobra comprido quebra em duas linhas.
- 03: Corre ganhou o boné; feitio de cada rosto em `aparencia.rosto` (`gerar_dados.py`).
- **04**: a derrapada pede direção segurada; Ctrl sem direção (ou segurado) continua freio e powerslide.
- **04**: linhas ligam pontas a até 7 m com folga lateral de 1,2 m + metade da distância; a Pista Velha tem poucas (os trilhos dela são cruzados), a etapa 12 cria mais.
- **04**: gemas e latinhas em até 10 trilhos por fase, recolhidas longe do skatista, para não pesar. Subir de nível em cima do trilho pausa o jogo como sempre.
- **04**: chuva de destroços e desabamento dos chefes causavam dano antes do fim do aviso; o aviso ficou mais longo (1,1 s), sem mexer na invencibilidade.
- **05**: transformar vale a partir do primeiro toque depois do botão; antes disso o Kickflip comum continua igual (sem espera nem gravidade leve).
- **05**: duração das Lendárias baixou (0,72 a 0,80 s) para caberem num ollie sem rampa digitando a ~0,12 s por toque; antes só cabiam em rampa.
- **05**: o Darkslide digitado antes do trilho fica guardado 0,8 s e encaixa ao chegar.
- **05**: os objetos das Malditas aparecem à frente do skatista e somem do lado da câmera, para não tampar a tela; o nome em 3D ficou só na Lendária.
- **05**: a contagem para as Malditas vê o combo no momento do H; a manobra ainda no ar não conta.
- **06**: a manobra ao vivo na filmadora usa o skatista atual mesmo nas exclusivas dos outros (só aparecem na lista as que ele pode usar).
- **06**: nome comprido com seis ou sete teclas usa a fonte estreita dos títulos na lombada, para não descer de 18 px.
- **06**: a estante congela enquanto a filmadora está ligada, para só um SubViewport desenhar.
- **07**: a onda verde não sai durante a luta com o chefe final (ele já traz a Onda da Piscina).
- **07**: o furo da fase 2 é o ataque que abre a fúria do Glubão e volta de vez em quando depois dela.
- **07**: a boia prende o movimento por 1 s, mas pulo, golpe e derrapada continuam valendo; só prende quem levou o dano.
- **07**: no parque 90% dos zumbis comuns vêm de banhista (nos outros lugares, 55%).
- **07**: cutscene de entrada GLUB DE GRAÇA curta, para a fase não ficar sem; a etapa 13 a reescreve.
- **07**: na Goela vale pular zumbi agarrado e voltar para a mesma borda; cair, largar ou entrar no meio não vale.
- **07**: a horda do teste de desempenho agora mede também o Glub Park.
- **08**: curva de XP de 1,11 para 1,07 por nível, senão as três primeiras cartas não chegavam em 90 s nem os marcos no fim da corrida.
- **08**: a explosão de nível também mata o corredor (menos vida que o comum); chefe perde 1% e nunca morre com ela.
- **08**: "rara garantida" nos baús do Sufoco = pelo menos esse tanto de cartas raras ou melhores; o amanhecer paga um sexto baú.
- **08**: latinha do Sufoco é tudo que entra durante ele (por segundo e apanhada); cair custa metade.
- **08**: vida dos chefes ajustada pela régua (65 a 111 s na Quebrada, montagem média) e conferida com o robô (78 a 82 s em lutas de verdade). A revanche do Rei passou a 180 s.
- **08**: na carta com marco, o texto do marco substitui a descrição comum, para caber.
- **08**: o portão procura lugar aberto na borda da arena e chega mais perto do centro se não achar.
- **09**: a frase da carta é um campo próprio (`frase`, ferramentas/frases_das_cartas.json); a descrição longa fica na mochila.
- **09**: o ícone da carta continua em pixel art (o objeto 3D aparece na mochila); peça que no corpo é só adereço ganha objeto próprio na mochila.
- **09**: 46 lugares fixos na mochila: cabe tudo o que um skatista pode ter, não só 25.
- **09**: a dica de fusão cita as duas metades quando nenhuma está no máximo.
- **09**: testes pulam a animação das cartas (`TelaDeMelhorias.instantanea`); o cenário `_cartas_de_verdade` testa com ela.
- **Etapa 10**: a Oficina virou bancada e o balcão ficou de cenário; Recordes virou fliperama. W/S trocam a dificuldade e A/D o skatista (sem foco de botão). Comprar skatista pede dois toques. Defeito achado no caminho: fogo do Desabamento e poça tóxica disparavam depois de o chefe sair de cena (`AtaquesDeChefes.depois`).
- **11**: o chão do mapa é calculado (RelevoDoMapa), sem motor de física: dá para provar por teste que ninguém cai no mar e aonde se chega.
- **11**: cada bônus tem 2 latinhas; as fases têm 8. Latinha do mapa vale 2. O shape das 12 douradas é o **Shape Glub Premiado** (conquista Doze de Ouro).
- **11**: entrar na fase ficou em Enter / X, porque Espaço / A é o ollie. Tab / RB seguram a vista de cima.
- **11**: quando abrem três ligações juntas, a cena mostra todas ao mesmo tempo para caber em 4 s. No modo de teste (mapa liberado) não há cena.
- **11**: defeito achado no caminho: perto da beirada o skatista escorregava em vez de voar o vão; corrigido e coberto por teste.
- **12**: tamanhos: Pista Velha 172 m, Marco Zero 175 m. A rua de saída da Pista Velha perdeu a árvore que ficava bem na frente do skatista.
- **12**: a primeira volta de cada linha paga 1.800 pontos e 4 latinhas; as seguintes, 450.
- **12**: nas pistas bônus o nome vem com a letra B no lugar do número; o Corrimão Sem Fim usa a placa de estação (o muro taparia a pista).
- **12**: para o desempenho não piorar, zumbi a mais de 22 m não faz sombra, zumbi parado não calcula movimento e o mini planeta só redesenha quando os dados mudam. Medido lado a lado com a versão anterior (lotação cheia, qualidade média): 135 a 147 quadros por segundo na largada nas duas.
- **12**: a partida simulada nas 6 fases salta os trechos iguais do relógio e enfraquece o chefe (2% da vida); o combate inteiro é medido pela régua de força.

### Continuidade da história (etapa 13)
| Cutscene | Hora | Quem está | Roupa e estrago | Onde está a lata |
|---|---|---|---|---|
| A LATINHA | fim de tarde | os cinco, Seu Waldemar | todos limpos; Tijolo de roupa comum | no chão, depois na mão e na cintura do Bode |
| Trezentas caixas | começo da noite | Bode | Bode 1 | cintura; a vazia rola do bolso do Zelador |
| ENTREGA ATRASADA | começo da noite | Bode, Rata, Corre, cliente | Bode 1 | cintura |
| Carona | noite | Bode, Rata, Corre | Bode 1 | cintura |
| ÚLTIMA COMPOSIÇÃO | noite | Bode, Rata, Corre | Bode 1 | cintura |
| Nota de entrega | noite | Bode, Rata, Corre | Bode e Rata 1 | cintura |
| GLUB DE GRAÇA | noite alta | Marrom; depois os três | Bode 2, outros 1 | cintura; copos na plateia |
| O ralo | noite alta | os quatro | Bode 2, outros 1 | cintura |
| INGREDIENTE SECRETO | madrugada | os quatro, Tijolo de uniforme amarelo | Bode 2, outros 1 | na mão do Bode |
| Dez, nove | madrugada | os cinco | Bode e Tijolo 2, outros 1 | cintura |
| O DIA SEGUINTE | madrugada, céu vermelho | os cinco (Tijolo sem capacete) | todos 3 | cintura e mão, inteira |
| AMANHECEU | nascer do sol | os cinco, o Pro, moradores | todos 3 | na mão, no chão, esmagada |
- **13**: a fala espera o jogador (Enter); ação e quadro andam sozinhos. Enter não pula ação, só segurar Esc pula a cena.
- **13**: a pista das cutscenes é montada sempre com a mesma semente (1955), senão um enfeite sorteado podia parar na frente da câmera.
- **13**: a ligação da história fica guardada no save (`cutscene_pendente`) e toca antes do próximo mapa, mesmo para quem escolhe Salvar e sair.
- **13**: na sequência completa, pular uma cena volta para a loja. Quem viu a história antiga vê a nova desde o começo.
- **13**: o Zelador da intro ganhou nome, Seu Waldemar; o Pro vivo é figurante próprio.
- **13**: teste novo confere, em toda fala, se a cabeça de quem fala está no quadro (achou o Bode cortado na pizzaria: corrigido).
- **13**: defeito antigo achado pela bateria: em arena apertada o portão do Sufoco nascia no pé do jogador. A busca cresceu e um teste tenta 84 arenas sorteadas.
- **14**: a turma aparece no lugar de cada um e nunca na frente de um objeto do menu; por isso o sofá, a Rata e o Corre ficam baixos ou nas beiradas (o teste traça raios da câmera).
- **14**: na primeira vez num estado novo a turma olha espantada para a novidade por 5 s; fica guardado em `loja_vista`.
- **14**: a Marrom cola cartaz até o Glub Park; depois que o palco existe, afina a guitarra. O Bode lixa shape num estado e dorme no seguinte.
- **14**: no fim o neon grande encolhe para o pedaço de fachada que sobrou e o balcão ganha ABERTO DEPOIS DO FIM.
- **14**: para a loja não abrir mais devagar, `MalhaLowPoly` copia caixas de um molde (3 vezes mais rápido, geometria conferida vértice a vértice) e as partículas do clima aquecem em passos largos. Vale para todas as fases. Abertura até o 1º quadro: 45 ms antes, 38 ms (começo) a 45 ms (fim) agora.
- **15**: "Travado" estava vazio; as decisões das etapas 02 a 14 foram relidas uma por uma e conferidas no código (números, nomes e itens que deviam sumir).
- **15**: chefe final com **casca grossa** (`TetoDeDanoDoChefe`): sem ela, Lendárias com cartas fortes derrubavam chefe em 3,9 s; com ela, nenhuma combinação leva menos de 27 s. Montagem média e boa não mudam.
- **15**: um golpe só tira no máximo **70%** da vida do skatista (um golpe do Pro Morto no ciclo 2 matava a Rata de vida cheia).
- **15**: painel preto liso saiu também da fase concluída, do fim de jogo, do tutorial, das Configurações, das Conquistas, da Oficina, das Estatísticas e da Garagem: tudo virou papel colado com letra preta.
- **15**: tecla dentro de texto segue a configuração e o controle (`{acao}` + `TeclaDeSucata.com_teclas`).
- **15**: teste novo anda por todas as telas só com direções; achou a Garagem e o "CERTEZA?" sem foco e listas que não rolavam.
- **15**: 384 arquivos sem uso saíram do projeto (estão no histórico do git).
- **15**: "VOLTE SEMPRE!" que restava numa placa da Pista Velha virou "JÁ VAI TARDE!".
- **15**: metas de pontos ficaram como o pedido, mas o robô fez 510 mil na Fase 1 (meta maior: 80 mil): conferir no playtest.
- **15**: a bateria reprova também com erro de script, que antes podia passar como "0 falhas".

## Travado

## Resultado dos testes por etapa
| Etapa | Testes | Verificações | Falhas | Tempo | Desempenho com horda (física / processo) |
|---|---|---|---|---|---|
| base 5.0.0 | 58 | 1871 | 0 | 159 s (um processo) | 8,0 / 7,4 ms com 96 zumbis |
| 01 | 77 (contando um por processo) | 1871 | 0 | 45 s | 8,0 / 7,4 ms |
| 02 | 85 | 2114 | 0 | 45 s | 8,5 / 7,5 ms |
| 03 | 94 | 2853 | 0 | 42 s | 3,7 / 3,3 ms |
| 04 | 106 | 3130 | 0 | 47 s | 3,4 / 3,3 ms |
| 05 | 114 | 3443 | 0 | 52 s | 3,6 / 3,2 ms |
| 06 | 125 | 8449 | 0 | 50 s | 3,7 / 3,0 ms |
| 07 | 134 | 8769 | 0 | 78 s | 3,5 / 3,0 ms (Glub Park: 4,9 / 4,4 com 120 zumbis) |
| 08 | 150 | 9653 | 0 | 83 s | 3,7 / 3,0 ms |
| 09 | 158 | 31027 | 0 | 85 s | 3,4 / 3,3 ms |
| 10 | 161 | 32202 | 0 | 90 s | 3,7 / 3,0 ms |
| 11 | 165 | 33291 | 0 | 99 s | 3,5 / 3,3 ms (mapa: ~300 quadros por segundo) |
| 12 | 180 | 34059 | 0 | 151 s | 5,31 / 4,01 ms (120 zumbis; antes parte caía no vazio) |
| 13 | 189 | 34887 | 0 | 161 s | 5,08 / 4,05 ms (120 zumbis) |
| 14 | 192 | 35917 | 0 | 195 s | 4,92 / 4,10 ms (120 zumbis) |
| 15 | 196 | 36247 | 0 | 192 s | 4,15 / 3,58 ms (120 zumbis); 30 de 30 partidas com robô |
