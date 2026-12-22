# Etapa 10 — Loja e seleção de skatista

Capturas: `capturas/volte_sempre.png`, `capturas/balcao.png`, `capturas/cartas_de_skatista.png`,
`capturas/ficha_do_skatista.png`. Arquivos: `scripts/interfaces/cenario_do_menu.gd`, `menu_principal.gd`.

## Referências (só o princípio)

- Skate shop de bairro: apertada, cheia de adesivo, com dono que cochila no balcão.
- Night Shift: um lugar pequeno à noite, com luz própria, em que cada objeto conta algo.
- Pichação e estêncil de calçada; *Street Fighter 6* e *Jet Set Radio*: a personalidade aparece antes do texto.

## Parte A — Loja

1. **Tire o neon "VOLTE SEMPRE"** (`_montar_loja()`, `_neon.append(_letreiro(... "VOLTE SEMPRE" ...))`) e o comentário dele.
   Confira que nada mais dependia da lista `_neon`.
2. **Separe os três pontos do balcão.** Hoje TV, caixa registradora e caderno ficam juntos, e a moldura da Oficina envolve
   o balcão inteiro, inclusive a TV:
   - **Oficina**: bancada própria com morsa, ferramentas num painel, shapes desmontados e luminária;
   - **Configurações**: TV de tubo sobre uma pilha de engradados num canto, com videogame genérico velho e fios;
   - **Recordes**: um fliperama com o placar na tela (os nomes reais do ranking);
   - **Balcão**: vira cenário, com o **dono da loja cochilando** e a caixa registradora mostrando as latinhas do jogador.
3. Reorganize para que, **vistos pela câmera**, os sete pontos fiquem separados, sem área de clique sobreposta e na ordem
   da esquerda para a direita. Atualize `ORDEM_DOS_PONTOS`, `POSICAO_DO_ROTULO` e a colisão de cada um.
4. **Escolhido sem moldura de linha**: remova o contorno (`_destaque`). O objeto recebe um foco de luz, **se mexe** (TV chia,
   ferramenta balança, fliperama pisca, shapes tilintam, papéis da cortiça voam) e o resto da loja escurece uns 35%.
5. **Nome só no escolhido**, numa plaquinha de madeira. Tire "CONQUISTAS" e "AJUSTES" fixos.
6. **Câmera** chega um pouco mais perto do escolhido e volta, sem enjoar (0,35 s, sem passar do ponto).
7. **Mouse e teclado juntos**: vale o último que foi usado. O mouse só muda a escolha se andar mais de 6 px; objeto que
   passa sob o cursor parado não conta. A/D segue da posição atual.

## Parte B — Seleção na calçada

**Remova a faixa de cartas** (`_cartas_personagens`, `_carta_personagem()`). Os cinco já estão ali em 3D.

1. **Nome em spray no chão**, na frente de cada um, na perspectiva da calçada, com fonte de pichação, leve escorrido e
   ângulo próprio.
   - Escolhido: maior, verde ácido, com um círculo de spray em volta dos pés que se pinta em 0,25 s, e o apelido embaixo.
   - Não escolhido: papel gasto. Bloqueado: cinza e "???", com a silhueta de xerox atual.
2. **Enquadramento**: os cinco e os cinco nomes cabem na tela ao abrir, sem a ficha cobrir ninguém. Se não couber em
   1280×720, afaste a câmera, estreite a ficha ou diminua o espaço entre eles; não volte com as cartas.
3. Clicar no boneco ou no nome escolhe. A/D anda entre eles. Enter dropa.
4. Embaixo ficam só DROPAR, VOLTAR e as três dificuldades (etapa 08).

## Parte C — Animação própria

Substitua a manobra igual para todos (`_manobra_do_escolhido()`). Cada um tem uma **curta** (até 0,8 s, ao passar) e uma
**completa** (1,5 a 2,2 s, ao confirmar, e só então a cena troca; Enter de novo pula):

| | Curta | Completa |
|---|---|---|
| **Bode** | ergue o queixo e bufa | cabeçada no ar, berro que balança o poste, monta no shape |
| **Rata** | gira o shape no dedo | flip rápido com o pé, pega o shape no ar sem olhar e pisca |
| **Tijolo** | estala os dedos | bate o shape no chão, a calçada treme e racha, os outros pulam |
| **Corre** | olha o celular | guarda o celular, ajeita a bag e sai na remada para fora do quadro |
| **Marrom** | bate cabeça uma vez | roda o cabelo, chuta o ar, faz o sinal com a mão e cospe no chão |

Poses procedurais por cima da UAL, com antecipação, golpe e volta. Os vizinhos reagem de leve. Passar rápido entre eles
não acumula animação. Sons próprios. Bloqueado: a silhueta balança a cabeça.

## Parte D — Ficha do skatista

Hoje: cinco cores, quatro blocos de texto do mesmo peso e números que ninguém lê ali.

- **Tapume 3D** com a ficha pregada e um objeto dele: chifre (Bode), ratoeira (Rata), tijolo (Tijolo), bag (Corre), baqueta
  quebrada (Marrom).
- **Uma cor só**, a do skatista; o resto é madeira, preto e papel.
- De cima para baixo: apelido; **uma frase** de até 70 caracteres; **três ícones grandes** (passiva, manobra ou golpe, poder)
  com até 5 palavras cada; as **cinco barras**, finas e discretas. O nome não aparece: já está no chão.
- **Segurar Shift** (no controle, LT) abre os detalhes: textos completos, números e sequência de teclas. Soltar fecha. Uma
  tecla pequena avisa disso.
- Enquanto a ficha está aberta, o boneco **demonstra o movimento exclusivo** na calçada a cada 6 s.
- Bloqueado: o que falta para liberar, com barra de progresso, e o preço em latinhas com botão.

Exemplos de ícones: "Primeira queda não conta" · "Chifrada pra frente" · "Berro que empurra". Escreva os dos cinco.

## Testes

- Áreas dos 7 pontos não se sobrepõem na tela; A/D na ordem visual; mouse parado não rouba a escolha.
- Não existe mais "VOLTE SEMPRE" nem carta de skatista.
- Nomes dentro da tela e fora da ficha, em 1280×720 e 1920×1080. Textos da ficha nos limites.
- As 10 animações tocam sem erro, com os 5 liberados e bloqueados.

## Capturas

Loja geral e cada ponto em foco; seleção com cada um escolhido; quadros das 5 animações completas; ficha simples e com
detalhes.
