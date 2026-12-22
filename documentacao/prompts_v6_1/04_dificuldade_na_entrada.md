# Etapa 04 — Dificuldade na entrada da fase e metas de estrelas

Capturas: `capturas/dificuldade_na_selecao.png`, `capturas/entrada_no_mapa.png`. Arquivos: `scripts/interfaces/pichacoes_de_dificuldade.gd`,
`menu_principal.gd`, `scripts/mapa/mapa_mundi.gd`, `interface_do_mapa.gd`, `tapume_da_fase.gd`, `camera_do_mapa.gd`.

## 1. Tirar da seleção de skatista

Remova `PichacoesDeDificuldade` da seleção, inclusive W/S e a dica. Ajuste o espaço do rodapé.

## 2. Escolher ao entrar

No mapa, ENTRAR (ou REJOGAR) **não entra direto**: a câmera chega perto da entrada em 0,5 s, o HUD do mapa sai e **três tábuas 3D**
(etapa 03) descem penduradas em corda ou corrente, na frente da entrada:

| | Objeto pendurado | Tom |
|---|---|---|
| **Rolê** | chinelo velho balançando | azul |
| **Quebrada** | shape ralado e quebrado na ponta | verde |
| **Deadline** | caveira pegando fogo | vermelho |

- Cada uma mostra: **nome** em letra 3D, a frase dos dados (`frase`) e **quanto paga** ("LATINHAS ×0,8", "×1", "×1,5", lido de
  `mult_latinhas`).
- A escolhida gira para a frente, acende e o objeto se mexe (o fogo cresce, o chinelo bate). As outras escurecem, mas continuam legíveis.
- A/D ou mouse trocam; Enter ou clique entra; Esc volta para o mapa, com a câmera e o skatista onde estavam.
- **Já vem marcada a última usada** (`Salvamento.dificuldade_selecionada()`): dois Enter seguidos entram rápido.
- Animação de entrada pulável e curta, porque a pessoa vai ver isso muitas vezes.
- Vale nas fases, ao rejogar e nas pistas bônus.

## 3. Troca por fase

- A dificuldade passa a ser **de cada fase**: grave a escolha na `Corrida` ao entrar. Dentro da fase não muda.
- Reiniciar pela pausa ou pela tela de morte usa a dificuldade da corrida, e a próxima entrada no mapa pergunta de novo.
- Latinhas, zumbis, chefes e Sufoco leem a dificuldade da fase atual.
- Conquistas não mudam.

## 4. Recordes

- Recorde da fase e ranking mostram **em qual dificuldade** foram feitos: ícone pequeno (chinelo, shape ou caveira), no tapume, na tela
  de resultado e nos Recordes. `recordes_por_fase` guarda pontos **e** dificuldade; migre os antigos como Quebrada, só uma vez
  (suba a versão do save, com teste).
- No ranking geral, uma corrida com mais de uma dificuldade mostra a **mais baixa** usada.

## 5. Primeira vez no jogo

Depois da intro e da pergunta do tutorial, o jogo pergunta a dificuldade **uma vez**, com as mesmas três tábuas na frente da Pista Velha,
marcando Quebrada. Então entra na fase. Com o tutorial ligado, a escolha continua valendo.

## 6. Tapume cortado e nome tampado

Na captura, ao parar na entrada, o **tapume sai pela direita da tela** e um **poste passa na frente** da última letra de "PISTA VELHA".

- Na zona de entrada, a câmera se ajusta para enquadrar **skatista, nome do lugar e tapume inteiro**, sem o jogador precisar girar.
- Se não couber, o tapume se aproxima e gira para a câmera, sem tampar o skatista nem o botão.
- Mova postes, grades e luzes que cruzam o nome, em **todas** as ilhas e pistas bônus.
- O nome da fase já está no letreiro: no tapume ele pode ficar menor, para dar espaço ao que é útil.

## 7. Metas de estrelas

**Problema:** o robô de teste fez uns 510 mil pontos na Fase 1, e a meta de três estrelas é 80 mil. As metas vieram da v5, antes do
corrimão turbinado, das Malditas, das cartas mais fortes e do Sufoco novo. O dono confirmou que é para ajustar.

1. **Meça antes de mudar.** Rode ao menos 20 partidas por fase com três robôs: **iniciante** (manobras fáceis, combos curtos, apanha),
   **médio** e **bom** (corrimão, combos longos, desvio). Anote pontos **até a queda do chefe** e **com o Sufoco**, em cada dificuldade.
   Veja de onde vêm os pontos (abate, combo, grind por segundo, multiplicador de rua, Sufoco).
2. **Corrija a fonte, se houver exagero.** Se uma coisa sozinha dá mais da metade dos pontos (ficar no mesmo trilho, repetir manobra,
   Sufoco), ajuste a conta dela primeiro. Pontuação premia variedade e risco, não repetição.
3. **Metas novas**, arredondadas, crescendo de fase em fase:
   - **1 estrela:** quem vence a fase jogando de forma simples consegue quase sempre (uns 85% das vitórias do iniciante);
   - **2 estrelas:** uns 55% das vitórias do médio;
   - **3 estrelas:** uns 35% das vitórias do bom, e quase nunca do iniciante. Tem que dar orgulho, sem exigir sorte.
   O robô não erra como gente: se ele joga melhor que uma pessoa, desconte isso, e registre quanto e por quê.
4. **As metas são as mesmas nas três dificuldades.** Se o Deadline render muito mais pontos por ter mais zumbis, tudo bem: é o prêmio dele. Só
   confira que três estrelas continuam possíveis no Rolê.
5. **Estrelas já ganhas não são tiradas.** Peças da Garagem que pedem estrelas (`estrelas_necessarias`) e a saída secreta da Pizzaria (três
   estrelas) precisam continuar alcançáveis: confira e ajuste.
6. Confira também metas parecidas: `show_de_manobras` e conquistas de pontos ou combo que ficaram fáceis demais. Conquista já obtida
   não muda.
7. Mude no gerador (`ferramentas/gerar_dados.py`) e gere de novo. Mostre as metas novas no tapume, na pausa e no resultado.
8. Guarde a tabela de antes e depois em `documentacao/tabela_de_pontos.md`. **Refaça a medição na etapa 07**, já com os shapes novos.

## Testes

- Metas crescem dentro da fase e de uma fase para a outra; a taxa de estrelas dos três robôs fica perto do alvo (margem de 15 pontos).
- Para cada ilha e bônus, na posição em que se para diante da porta, projete os cantos do tapume e do letreiro: 100% dentro da tela, nada
  na frente, em 1280×720 e 1920×1080.
- Escolher, trocar, voltar com Esc, entrar, rejogar, bônus, primeira vez, reiniciar; teclado, mouse e controle.
- Números da fase batem com a dificuldade escolhida; recorde guarda a certa; save migrado uma vez.
- Não existe mais escolha de dificuldade na seleção.

## Capturas

As três opções marcadas em duas ilhas; a primeira vez; entrada de todas as ilhas com tapume e nome inteiros.
