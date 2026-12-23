# PROGRESSO da v6.2

## Onde parei

Etapa 03.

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

### [ ] 03 — Manobras
- [ ] 1. Formas de conseguir
- [ ] 2. Mostrar a liberação
- [ ] 3. Efeito próprio
- [ ] 4. Domínio
- [ ] Testes, capturas e documentação

### [ ] 04 — Conquistas e Oficina
- [ ] 1. Cortiça 3D
- [ ] 2. Bancada 3D
- [ ] 3. Objetos no lugar dos ícones
- [ ] Testes, capturas e documentação

### [ ] 05 — Estatísticas
- [ ] 1. Gabinete
- [ ] 2. Tela de tubo
- [ ] 3. Páginas
- [ ] 4. Troca sozinha e pelo jogador
- [ ] 5. Números
- [ ] 6. Sprites de placar
- [ ] Testes, capturas e documentação

### [ ] 06 — Fechamento 6.2.0
- [ ] 1. Travado
- [ ] 2. Conferir cada item
- [ ] 3. Caminho do dono no executável
- [ ] 4. Cópia do save do dono
- [ ] 5. Pontos e desempenho
- [ ] 6. Restos
- [ ] 7. Documentação
- [ ] 8. Versão, exportação e commit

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

## Travado

Nada até agora.

## Resultado dos testes por etapa
- Bateria da etapa 02: 264 testes, 44.717 verificações, 130 processos. Nove falhas na primeira rodada: seis eram do próprio teste da vitória (uma troca de
  texto tinha estragado como ele dá os pontos; o jogo estava certo) e três eram o tempo de escolher a arena com a máquina ocupada por outras janelas do jogo.
  Teste corrigido e tudo rodado de novo, sem outros programas: 0 falhas.
