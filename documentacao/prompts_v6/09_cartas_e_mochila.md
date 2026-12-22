# Etapa 09 — Cartas de melhoria e mochila

Captura: `capturas/cartas_de_melhoria.png`. Arquivos: `scripts/interfaces/tela_de_melhorias.gd`,
`progressao/sistema_de_melhorias.gd`, `interfaces/hud.gd`, `interfaces/hud/rodape_de_acoes.gd`, `menu_de_pausa.gd`.

## Problema

- Nome em duas linhas empurra o conteúdo e o texto **vaza para fora da carta**, por cima da barra de vida (Pé de
  Borracha). A carta tem altura fixa (`TAMANHO_CARTA`) e o conteúdo não.
- "COMUM" e "RARA" têm quase a mesma cor, e os três quadros são iguais.
- "6.9 s" com ponto. Não existe tela para ver o que já foi escolhido.

## Referências (só o princípio)

- *Hades*: a raridade se reconhece antes de ler. *Balatro*: a carta tem peso, som e reação ao toque.
- *Resident Evil 4* e *Backpack Hero*: a mochila é um lugar, e cada item é um objeto que se pega e olha.
- Tampa de bueiro, chapa de ferro-velho, papelão de feira: objetos reais da rua brasileira.

## Parte A — Cartas em 3D

Cada carta é um objeto low-poly de `Sucata3D`, com o texto em `Label` por cima.

| Raridade | Objeto | Entrada | Efeito parado |
|---|---|---|---|
| **Comum** | papelão sujo com silver tape e ponta rasgada | cai seco e solta poeira | nenhum |
| **Rara** | chapa de metal amassada, pintada de roxo descascado, rebites | cai com faísca e som metálico | um brilho atravessa o metal a cada 3 s |
| **Épica** | tampa de bueiro rachada com Glub verde vazando | a tela treme, a gosma escorre | bolhas sobem e a luz pulsa |
| **Fusão** | duas peças diferentes soldadas, em chamas | tudo escurece, os dois ícones batem e explodem, som próprio | fogo contínuo e solda pingando |

Fusão é qualquer melhoria com `evolucao_de`. A raridade também fica escrita. A cor de categoria vira detalhe pequeno,
para não competir.

**Conteúdo com espaço fixo**, de cima para baixo: tecla e raridade; ícone; nome (até 2 linhas, a letra diminui até caber);
nível ou NOVA; efeito em número (até 2 fichas); **uma frase** de até 60 caracteres. Se a melhoria sobe para nível de
marco (etapa 08), a frase é a do marco, com selo "MUDA". A descrição completa fica na mochila. Reescreva as frases de
todas as melhorias, poderes e fusões para caber, com humor de rua e sem perder o sentido.

**Ordem**: aparecem uma por uma, da mais comum para a mais rara, em menos de 1 s no total. Qualquer tecla completa a
entrada. Depois disso, espere 0,2 s antes de aceitar a escolha, para ninguém escolher sem querer. Cada carta mantém a sua
tecla (1 a 4) pela posição.

**Escolha**: a escolhida é esmagada, o ícone voa até o skatista e a peça visual dele aparece; as outras quebram. Até 0,6 s,
e então o jogo volta com 0,5 s de proteção contra dano.

**HUD some** enquanto a escolha está aberta e volta depois. O título ("SUBIU DE NÍVEL!") continua, menor.

## Parte B — Mochila (tecla I)

- Ação nova **`mochila`**: tecla **I**; no controle, **L3** (`joy_botao:7`). O direcional para cima, pedido pelo dono,
  **já é usado por `manobra_cima`**. Redefinível em Configurações.
- `[I] MEUS ITENS` no rodapé, junto de TAB, ESC e Q.
- **Pausa o jogo.** I ou Esc fecha. Não abre durante cartas, cutscene, morte nem apresentação de chefe.

A tela é a **mochila do skatista aberta no chão**, vista de cima, em 3D low-poly:

- cada melhoria, poder e fusão é um **objeto** espalhado em volta (capacete rachado, mola, ímã, lata, boombox...).
  Reaproveite as malhas de `VisualDasMelhorias` e dos poderes. Tamanho e sujeira crescem com o nível;
- posições fixas por ordem de escolha, sem sobrepor, com espaço para todas (teste com 25 itens);
- selecionar levanta o objeto, que gira, e abre uma ficha de papelão: nome, nível, **efeito atual**, **próximo nível**,
  próximo marco e raridade;
- **dica de fusão**: se você já tem uma das duas metades, mostra "falta X no máximo para liberar Y". Só com melhorias que
  já pegou; nunca revela fusão da qual não tem nenhuma parte;
- à direita, o **skatista em 3D com as peças** e os atributos somados que importam: dano, crítico, área, velocidade, vida,
  defesa, derrapadas. Cada um com o valor e quanto subiu desde o começo da corrida;
- mochila vazia: uma latinha amassada e "por enquanto, só ar".

**Tire os adesivos de melhorias da pausa** (`_adesivos` em `MenuDePausa`) e reequilibre a folha, sem buraco.

## Testes

- **Teste do vazamento**: monta a carta de todas as melhorias, poderes, fusões, `_cura` e `_latinhas`, em todos os níveis,
  e falha se algum texto sair do quadro, passar do limite ou se cortar.
- Quatro raridades com material e cor diferentes; HUD oculto e de volta; escolha acidental bloqueada.
- Mochila com 0, 1, 12 e 25 itens; dica de fusão não revela o que não deve; abre e fecha por teclado, mouse e controle.

## Capturas

As 4 raridades juntas; pior caso de texto; mochila vazia, média e cheia.
