# Etapa 14 — A loja que muda com a história

Depende das etapas 07 (`fases_vencidas`), 10 (loja) e 13 (história). Arquivo: `scripts/interfaces/cenario_do_menu.gd`.

## Referências (só o princípio)

- A casa de *Hades*, que muda aos poucos e premia quem volta.
- *Resident Evil 4* e *Animal Crossing*: um lugar conhecido conta o que você já viveu.

## Como funciona

- A etapa é a da **fase mais avançada já vencida**, em `fases_vencidas`. **Permanente**: não volta ao morrer, em corrida nova nem
  em ciclo novo.
- Sete estados, e **cada um soma aos anteriores**. Dados em `dados/loja/`, com uma função por estado que só acrescenta ou troca.
- A mudança **já está lá** quando o jogador volta. Sem passeio de câmera nem aviso.

| Depois de vencer | Dentro | Fora da porta |
|---|---|---|
| (começo) | arrumada do jeito dela; cartaz da Glub com o Pro Morto novinho | rua calma, poucos zumbis |
| **Pista Velha** | tábuas na porta, vidro trincado com fita, máquina de Glub vazando num canto | carro batido, mais zumbis |
| **Pizzaria** | caixas de pizza empilhadas, bag do Corre, neon falhando, cartaz com bigode desenhado | moto caída, fumaça ao longe |
| **Metrô** | bancos e placas de estação viram móveis; a luz pisca e tudo treme quando passa o trem (a cada 40 s) | rua rachada com brilho saindo da fresta |
| **Glub Park** | boias no teto, guarda-sol no balcão, palco da Marrom montado com amplificador e pisca-pisca | poças verdes, mascote murcho num poste |
| **Usina** | barril no canto, máscaras penduradas, brilho verde pela vitrine, cartaz rasgado ao meio | sirene distante, cinza caindo, céu verde |
| **Marco Zero** | parede dos fundos derrubada, mostrando a cidade ao **amanhecer**; varal, fogareiro, colchões: a turma mora ali; o cartaz virou alvo de dardo; a lata esmagada numa moldura | moradores voltando, uma criança num skate, sem zumbis perto |

## A turma na loja

Skatistas **liberados** que não são o escolhido aparecem fazendo algo próprio, em pontos que não cobrem objeto selecionável:

- **Bode** lixa um shape ou dorme no sofá de pneu · **Rata** desmonta um rolamento no chão
- **Tijolo** carrega caixa de um lado para o outro · **Corre** responde o celular e reclama da nota
- **Marrom** cola cartaz ou afina a guitarra

Olham para o objeto escolhido de vez em quando e reagem à mudança de estado. O dono da loja também muda: cochila, varre vidro,
usa máscara, serve café no fim.

## Cuidados

- Os sete pontos continuam no mesmo lugar, visíveis e fáceis de escolher em **todos** os estados. Mudança nunca tampa rótulo.
- Luz: mesmo no brilho verde e no amanhecer, o escolhido se destaca.
- O nome dos lugares, a vitrine e a seleção na calçada combinam com o estado (a rua da seleção também muda).
- O carregamento do menu não pode ficar mais lento. Peças repetidas em `MultiMesh`.

## Testes

- Os 7 estados montam sem erro, com 1 e com 5 skatistas liberados; os pontos continuam clicáveis e sem sobreposição.
- Vencer uma fase fora de ordem (`mapa_liberado`) escolhe o estado certo; morrer não regride; save antigo começa no estado
  certo.

## Capturas

Folha com os 7 estados na mesma câmera, e a rua em 3 deles.
