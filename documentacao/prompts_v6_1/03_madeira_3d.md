# Etapa 03 — Madeira 3D de verdade

Captura: `capturas/botao_de_madeira.png`. Arquivos: `scripts/interfaces/sucata_3d.gd`, `estilo_de_sucata.gd`, `tema_da_interface.gd`.

## Problema

A peça já é uma malha, mas é fotografada de frente, sem perspectiva, em baixa resolução e com veios desenhados. O resultado parece
**pixel art plano**. O foco só muda contraste e contorno.

**Teste do olho:** quem vê uma captura parada deve dizer "é um objeto 3D", sem ver o movimento.

## Referências (só o princípio)

- Menus de PS1 com objetos girando; *Crow Country*; a mesa da pausa e a mochila do próprio jogo.
- Maquete de MDF cortada à mão: face lisa, aresta viva, luz contando a forma.

## 1. A tábua

- **Grossa**: a espessura aparece, com lateral e parte de baixo visíveis. Câmera em perspectiva leve, um pouco acima e de lado.
- Poucas faces grandes, **cor chapada por face**. Tire os veios e o ruído. No lugar deles, a forma: chanfro irregular, lasca, entalhe,
  pontas quebradas em ângulos diferentes.
- Três tons bem separados pela luz: topo claro, frente média, baixo escuro. Luz quente de cima à esquerda, contraluz verde fraca.
- **Pregos saltados e tortos**, com cabeça facetada e sombra. Sombra da tábua no que está atrás.
- Resolução da foto suficiente para a aresta ficar limpa. Pode manter pixel grande, mas a **leitura é de volume**, não de desenho. Compare
  lado a lado com a versão atual e escolha o melhor ponto.
- Parada, cada tábua fica **levemente virada** (até 6° em y e 4° em x, pela semente).
- Principal: a mesma tábua com tinta verde grossa que descasca em **faces**, mostrando madeira. Perigo: placa de metal grossa, dobrada.

## 2. Letra 3D

- Palavra curta: letra em **volume**, como cortada em madeira ou lata e pregada na tábua, com lateral escura e sombra. Use `TextMesh` com
  as fontes do projeto e poucos segmentos nas curvas. Confira acentos, Ç e letras com furo.
- Texto pequeno (menos de 22 px) ou comprido (mais de 16 letras): **pintado na tábua**, acompanhando a inclinação.
- Legível sempre: contraste de 4,5:1 e altura mínima atual. Se a letra 3D perder leitura, reduza a inclinação antes de desistir dela.
- O texto do `Button` continua existindo para foco, testes e busca; só não é desenhado duas vezes.

## 3. Movimento

- **Selecionada:** gira de frente para a pessoa, vem para a frente, balança no prego de cima e assenta em uns 0,5 s, **em 3D**, com a
  **luz correndo pelas faces**. Enquanto está em foco, um vaivém mínimo.
- **Apertada:** afunda de verdade no eixo da câmera. **Desligada:** madeira cinza.
- Só a peça em foco (e a que está saindo do foco) é desenhada ao vivo; as outras usam a foto em cache, na mesma pose, para não haver
  salto entre foto e 3D. No máximo dois desenhos ao vivo ao mesmo tempo. Tela com 20 botões não pode pesar mais que 1 ms a mais.
- "Reduzir efeitos": gira sem balançar.

## 4. Onde vale

**Tudo que é de madeira**: botões do jogo inteiro, plaquinhas da loja, guia de comandos, moldura do retrato, tapume da ficha do skatista,
fichas e placas da pausa, Garagem, Conquistas, Recordes, mapa e resultado. As teclas ganham o mesmo cuidado de volume. Objetos de madeira que
já estão no mundo 3D (tapume do mapa) usam a mesma paleta e espessura. Cartas de melhoria, papelão e metal ficam como estão, a não ser
que destoem ao lado da madeira nova.

## Testes

- Foto e versão ao vivo coincidem na pose parada (diferença pequena de imagem).
- Nenhum texto cortado em todas as telas, nas duas resoluções; fonte e regra de letra 3D ou pintada.
- Navegação rápida entre 20 botões sem peça vazia, engasgo ou `SubViewport` esquecido ligado.
- `--headless` continua funcionando com a reserva.

## Capturas

Antes e depois do JOGAR; folha com os 3 tipos em 4 estados; o foco em 6 quadros; todas as telas com madeira. Se ainda parecer pixel art
chapado, refaça.
