# Etapa 04 — Conquistas (cortiça 3D) e Oficina (bancada 3D)

O dono: "a página de conquistas tá ruim, tem que ter mais personalidade e coisas 3D; os ícones pixelados estão muito genéricos e
muitas vezes não fazem sentido com a conquista. A mesma coisa serve para a Oficina, porém as duas têm que ser diferentes para
lembrar o que cada uma faz" (captura `capturas/conquistas.png`).

Hoje: `scripts/interfaces/tela_de_conquistas.gd` (cartões beges em duas colunas, 50 conquistas, ícone pixel, barra, selo FEITO!)
e `tela_de_desbloqueios.gd` (Oficina do Sucateiro, 8 melhorias). Sucata da v6: `Madeira3D`, `Sucata3D`, `TeclaDeSucata`,
`TemaDaInterface.folha_colada`. As duas telas têm que ser **diferentes à primeira vista**.

## 1. Conquistas = quadro de cortiça 3D

- A loja já tem a cortiça que leva às Conquistas: a tela é **essa cortiça de perto**, cheia, pendurada na parede da loja.
- Cada conquista é um **troféu-objeto** pregado, pendurado num barbante ou espetado com tachinha, que é a cara dela: dente de
  zumbi (abates), pedaço de corrimão torto (grinds), lata amassada (latinhas), coroa de papelão (chefe), tênis gasto (golpes a pé),
  relógio parado (tempo), etc. Faça a tabela conquista → objeto e documente; **todo objeto tem que fazer sentido com a conquista**.
- **As que faltam**: silhueta desenhada a giz/caneta na cortiça, com o progresso **riscado à mão** (palitinhos ou "112 / 150").
- **Ao escolher uma**: o objeto se solta, vem para perto da câmera e gira devagar; ao lado, num papel colado, nome, regra e
  **recompensa** (a manobra, o skatista ou a peça da etapa 03 — com o objeto da recompensa em miniatura).
- Navegação por grupos (combate, skate, fases, skatistas...) com teclado, controle e mouse; o subtítulo antigo ("libera manobras,
  golpes a pé e skatistas novos") muda conforme a etapa 03.
- Conquista feita na hora (num retorno à loja): o objeto é pregado com uma martelada e poeira.

## 2. Oficina = bancada de trabalho 3D

- Bancada do Sucateiro com morsa, ferramentas, potes de parafuso, lâmpada pendurada.
- Cada uma das 8 melhorias é **uma peça montada na bancada**, que é a cara dela: coração de motor (Saúde de Ferro), halter de cano
  (Treino de Rua), rádio velho (Mente Afiada), ímã (Bolso Magnético), carrinho de sucata (Sucateiro), dado de porca (Sorte Grande),
  fole (Respiração de Combo), coração com remendo (Segunda Chance). Ajuste se achar objeto melhor; documente.
- **Nível = parafusos apertados** na peça (vazios até comprar). Preço escrito a giz na bancada.
- **Comprar**: a peça é martelada/parafusada na hora, com faísca e som; sem latinhas, a ferramenta "escorrega" e o preço treme.

## 3. Ícones

Saem os ícones pixelados das duas telas (`icone_pixel("oficina_...")` e os de conquista). Cada conquista e melhoria vira o próprio
objeto 3D low-poly gerado por código. Fotos dos objetos com o mesmo esquema de `FotoDaPeca` (renderiza uma vez, cache), só o
objeto em foco anima ao vivo. Caminho reserva sem desenho para `--headless`.

## Testes

Toda conquista tem objeto e recompensa coerente com a etapa 03; toda melhoria tem peça; progresso e nível corretos; compra com e
sem latinhas; navegação completa por teclado, controle e mouse; nada de `icone_pixel` nessas telas; o save do dono abre igual.

## Capturas

As duas telas lado a lado (tem que dar para dizer qual é qual sem ler), uma conquista em foco, uma faltando, a compra na Oficina
em 3 quadros, em 1280×720 e 1920×1080.
