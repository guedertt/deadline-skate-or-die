# PROGRESSO da v6.2

## Onde parei

Tudo pronto: a 6.2.0 está no ramo `v6.2`, sem push. Falta o dono jogar e decidir.

## Tarefas

### [x] 01 — Fases e cutscenes
- [x] A1. Paredes piscando: ferramenta e correção nas 11 pistas
- [x] A2. Sem teto / buraco
- [x] A3. Câmera em interiores
- [x] A4. ROTEIRO=defeitos
- [x] B1. Objetos do tema em cada fase
- [x] B2. Régua vazio de cenário (até 5%)
- [x] B3. Objetos não atrapalham o skate
- [x] B4. Desempenho por fase (até +10%)
- [x] C1. Pista Velha por volta de 130 × 130 m
- [x] C2. Pistas bônus mantêm o tamanho
- [x] C3. Tudo que depende do tamanho
- [x] C4. Metas da Pista Velha medidas de novo
- [x] D. Cenários das 12 cutscenes
- [x] Testes, capturas e documentação

### [x] 02 — Pixo de verdade
- [x] 1. Decal com textura gerada
- [x] 2. Estilo e camadas
- [x] 3. Textos, tags e turmas rivais
- [x] 4. Muro de taguear com mini cutscene
- [x] 5. Letreiros do mapa
- [x] Testes, capturas e documentação

### [x] 03 — Manobras
- [x] 1. Formas de conseguir
- [x] 2. Mostrar a liberação
- [x] 3. Efeito próprio
- [x] 4. Domínio
- [x] Testes, capturas e documentação

### [x] 04 — Conquistas e Oficina
- [x] 1. Cortiça 3D
- [x] 2. Bancada 3D
- [x] 3. Objetos no lugar dos ícones
- [x] Testes, capturas e documentação

### [x] 05 — Estatísticas
- [x] 1. Gabinete
- [x] 2. Tela de tubo
- [x] 3. Páginas
- [x] 4. Troca sozinha e pelo jogador
- [x] 5. Números
- [x] 6. Sprites de placar
- [x] Testes, capturas e documentação

### [x] 06 — Fechamento 6.2.0
- [x] 1. Travado
- [x] 2. Conferir cada item
- [x] 3. Caminho do dono no executável
- [x] 4. Cópia do save do dono
- [x] 5. Pontos e desempenho
- [x] 6. Restos
- [x] 7. Documentação
- [x] 8. Versão, exportação e commit

## Decisões tomadas

### Etapa 01
- **Parede piscando**: gente e o shape do segredo (que gira) ficam fora da régua; peças pequenas separadas por milímetros contam como resolvidas.
- **Montagem fixa**: caixas, muros e nomes de loja saem de semente fixa, para a régua medir sempre o mesmo lugar.
- **Vazio de cenário**: o "antes" é a mesma planta sem as peças novas. Enfeite com menos de 0,5 m não conta. A arena (raio de 9 m) e os bowls
  ficam livres de propósito.
- **Telhado da Pizzaria e laje do Metrô desabados à vista**: teto inteiro taparia a câmera; as peças penduradas não têm colisão.
- **Câmera em interior**: passa quando vê pelo menos 2 de 4 pontos do corpo, olhando para oito lados.
- **Pista Velha**: 131 × 131 m, quarteirões de 37 m, carro parado de um lado só da rua. A última linha tem vãos de 4 m e o atalho é mais curto.
- **Palcos das cutscenes**: o recheio não põe nada onde a turma conversa (`palcos_das_cutscenes()`); a máquina de Glub e as caixas da ligação
  foram para a calçada nova.
- **Testes**: o limite por processo passou de 170 s para 300 s (`TEMPO`), porque máquina mais lenta matava cenário bom.
- **Metas da Pista Velha**: 60 partidas no mapa menor. 1ª e 2ª estrela desceram (40 → 30 mil, 130 → 120 mil); a 3ª ficou em 900 mil.
- **Resultado**: 263 testes, 43.067 verificações; as 3 falhas da bateria foram corrigidas ou eram da máquina ocupada (a partida simulada agora aceita
  o skatista subir de nível sozinho antes; a medida da arena passou com a máquina livre: 2,7 a 4,5 ms).

### Etapa 02
- **Texturas prontas em PNG**, não geradas na hora: a fase abre sem espera e dá para olhar cada pixo. São 171, pintadas por `gerar_pixos.py`.
- **Turmas**: Insones, Laje Fria, Mão Suja e Resto de Nada.
- **Muro**: a pausa do jogo inteiro garante que nada anda nem machuca. Só o chefe da fase fecha o muro; com minichefe ele funciona. A câmera corta para o
  muro e corta de volta, como em vídeo de skate.
- **Tábuas em X** mostram o muro fechado.
- **Placas** (cofre, sucateiro, portão do Sufoco) não são pixo: ficaram com letra de pincel, sem contorno grosso.
- **Janelas**: pixo nunca fica por cima; vai para a faixa livre do prédio.

### Etapa 03
- **Desafio "uma logo depois da outra"**: o Ollie do pulo não quebra a linha. Os três robôs terminaram dois ciclos sem nenhum Varial Kickflip, porque quem
  anda sempre dá um Ollie entre as duas.
- **Desafios afrouxados depois de medir**: Pop Shove-it (2 zumbis, 8 vezes), Frontside Shove-it (combo 4, 8 vezes), Ombrada e Shape na Cara (6 vezes).
- **Efeito que fere vale no chefe**, com o mesmo teto de 8%. Antes só pegava zumbi, e como o zumbi já morre na onda, o "bate de novo" quase não existia. O que
  empurra, puxa ou prende continua sem mexer com chefe.
- **Força medida**: o robô bom em três partidas ficou muito abaixo do teto (no máximo 0,2% do dano da própria manobra; o dano inclui o excesso no zumbi que já
  morreu). O efeito vale mais por empurrar, puxar e prender do que por ferir. Se o dono achar fraco jogando, os números estão em `fitas_e_efeitos.py`.
- **Duas fitas nunca saem juntas**: a segunda espera a próxima manobra, com 4 s de folga.
- **Save antigo**: tudo o que uma conquista já feita liberava virou fita do jogador.
- **Domínio** só muda desenho e cor da fita; nenhum bônus.

### Etapa 04
- **Quatro trechos de cortiça**: Combate, Skate, Fases e Skatistas. Cinquenta objetos de uma vez viravam bagunça.
- **Feita** é malha 3D ao vivo; **faltando** é a foto do objeto virando risco de giz.
- **Conquista nova** é martelada quando a pessoa abre a cortiça, e a placa da loja diz quantas esperam.
- **Oficina**: clicar ou apertar Enter na peça já compra. Sem latinhas a chave escorrega; sem estrelas a peça fica no escuro.
- **Ícones de pixel** das conquistas e melhorias permanentes saíram das telas. Os PNG ficam no disco até o fechamento.

### Etapa 05
- **Estrelas por dificuldade**: o salvamento só guardava a melhor. Passou a guardar as três; as antigas entram na dificuldade em que o recorde foi feito.
- **Nome na tela**: "RECORDES", igual à placa do fliperama na loja.
- **Número grande** com ponto de milhar (1.929.946) e "x" nos combos; nenhum deles tem casa decimal.
- **Enter ou clique** param a página; a seta continua trocando mesmo parada.
- **Rosto do skatista** no ranking é a miniatura 3D dele, não ícone.

### Etapa 06
- **Ícones de pixel sem uso** (60) saíram do projeto; continuam no histórico do git.
- **Telas 3D da loja**: o que está atrás delas não é desenhado. Elas tinham ficado mais lentas que as antigas (40 a 44 quadros contra 49); agora fazem 145 a 160.
- **Fita nova**: o Enter não vaza para o botão de trás enquanto ela cai, e no mapa ela espera a ponte abrir. Achado pelo robô das pontes.
- **Robôs de QA** passaram a taguear o muro e a confirmar fitas e peças, como a pessoa.
- **Metas da Pista Velha**: medindo a 6.1 nesta máquina, viu-se que a descida (40 → 30 e 130 → 120 mil) vem mais do computador que do mapa menor. Ficaram as
  novas, que só facilitam a primeira fase; o dono pode pedir as antigas de volta. As fases 2 a 6 não mudaram.
- **Sem 6.1 para arquivar**: neste computador não havia executável antigo, então `executavel/antigas/` não foi criada.

## Travado

Nada.

## Resultado dos testes por etapa
- Bateria da etapa 02: 264 testes, 44.717 verificações, 130 processos. Nove falhas na primeira rodada: seis eram do próprio teste da vitória (uma troca de
  texto tinha estragado como ele dá os pontos; o jogo estava certo) e três eram o tempo de escolher a arena com a máquina ocupada por outras janelas do jogo.
  Teste corrigido e tudo rodado de novo, sem outros programas: 0 falhas.
- Ritmo das fitas (etapa 03), três robôs em dois ciclos inteiros: 14 ou 15 fitas no fim da fase 1, 29 no fim do 1º ciclo e 38 no fim do 2º. As 4 a 6 que
  faltam são quase todas golpes a pé (robô quase não desce do skate) e o Varial Kickflip, já corrigido.
- Bateria da etapa 03: 274 testes, 45.137 verificações, 133 processos, 0 falhas.
- Etapas 04 e 05: testes rápidos (146 e 150 testes) e os cenários das telas mexidas, 0 falhas. A bateria completa rodou sobre a árvore da 06, que contém as duas.
- Bateria final (etapa 06): 284 testes, 46.055 verificações, 135 processos, 0 falhas. 30 de 30 pontes no executável.
