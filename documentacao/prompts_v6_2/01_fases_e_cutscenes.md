# Etapa 01 — Fases e cutscenes: sem defeito, com a cara do tema, Pista Velha menor

O dono: "arrumar o mapa de acordo com o tema; muitos estão vazios ou bugados (sem teto ou paredes piscando); diminuir o primeiro
mapa para fazer sentido junto com os outros". E: "isso acontece também nas cutscenes".

Arquivos de partida: `scripts/fases/construtor_de_cenario.gd`, `construtor_de_bairro.gd`, `construtor_de_lugar.gd`,
`scripts/fases/cenarios/*.gd`, `scripts/fases/recheio/`, `scripts/cutscenes/cenarios/`, `testes/mapa_de_vazios.gd`,
`documentacao/mapas_de_vazios/`.

Tamanhos hoje: Pista Velha 172 × 172 m (3 × 3 quarteirões de 48 m + avenida de perímetro); Pizzaria 150 × 130; Metrô 180 × 110;
Glub Park 170 × 140; Usina 160 × 160; Marco Zero 175 × 175.

## A. Defeitos primeiro (6 fases, 5 pistas bônus)

1. **Paredes piscando** (z-fighting: duas superfícies no mesmo plano disputando o mesmo pixel). Ferramenta nova em
   `ferramentas/qa/` que monta cada fase e lista faces coplanares sobrepostas (mesma normal, distância < 2 mm, áreas que se
   cruzam), com posição e quem criou (função do construtor). Corrija na origem: separe (2 a 5 cm), funda ou apague a de dentro.
   Casos prováveis: piso sobre piso, parede de lugar encostada em parede de bairro, faixa, adesivo, placa, cartaz e respingo
   colados a 0 mm, caixas repetidas no mesmo lugar por dois construtores.
2. **Sem teto / buraco.** Todo espaço que se apresenta como interior (cozinha, estoque, vestiário, estação, sala de controle,
   quiosque, loja) tem teto de verdade **ou** um motivo visível para não ter: telhado desabado com vigas tortas, telha caída e
   entulho no chão. Sala aberta para o céu sem explicação é defeito. Também: parede de uma face só (vista por trás some),
   quinas abertas, prédio oco visto do alto, piso que termina no vazio.
3. **Câmera em interiores.** O teto nunca tampa o skatista: onde a câmera do jogo entra, o teto some perto dela (recorte por
   distância ou transparência, no material, sem custo por objeto) ou o pé-direito é alto o bastante. Teste com a câmera real.
4. Roteiro de captura novo (`ROTEIRO=defeitos`, com `FASE=n`) que percorre pontos fixos de cada fase: térreo, alto e dentro de
   cada interior, e gera uma folha por fase. Olhe todas.

Testes: zero faces sobrepostas nas 11 pistas; cada interior registrado tem teto ou "desabamento" com peças; a câmera em cada
interior vê o skatista.

## B. Cada fase com a cara do tema

O `RecheioDaFase` já garante que não sobra chão sem manobra, mas isso mede **jogabilidade**. Agora é o **cenário**: o lugar não
pode parecer vazio nem genérico.

1. Para cada fase, liste as áreas e dê a cada uma objetos que dizem onde estou (low-poly, gerados por código, cor do lugar):
   - **Pista Velha** (bairro do Bode, rua brasileira): banca de jornal, orelhão, bar com mesa de plástico, varal, carros
     velhos, portão de aço, poste com fios embolados, lixeira, entulho de obra, muro pixado (os pixos são da etapa 02).
   - **Pizzaria 24h**: caixas de pizza empilhadas, motos e baús de entrega, cardápio luminoso, mesas e cadeiras, sacos de
     farinha, latas de molho, lixo de delivery, pedidos colados na parede.
   - **Metrô Linha Final**: bancos, lixeiras, placas de estação, mapa da linha, catracas, bilheteria, anúncios, fios, extintores, faixa amarela.
   - **Glub Park**: boias, espreguiçadeiras, guarda-sóis, placas de profundidade, toalhas, quiosques, mascote quebrado, chinelos.
   - **Usina Nuclear**: barris, placas de radiação, tubulação, painéis com luz, macacões e capacetes pendurados, empilhadeira, carrinho.
   - **Marco Zero**: entulho, vergalhão, carros amassados, fogo, barracas e varais dos sobreviventes, outdoor caído, poeira.
2. Régua nova "**vazio de cenário**" (`testes/vazio_de_cenario.gd`): grade de 6 × 6 m sobre o chão andável; célula vazia = nenhum
   objeto de tema a menos de 8 m. Arena do chefe e o miolo das linhas de skate ficam de fora (precisam de espaço). Reprova acima
   de 5% de células vazias. Guarde antes e depois em `documentacao/mapas_de_vazios/` (imagem por fase + números).
3. Os objetos **não atrapalham o skate**: não nascem sobre rampa, corrimão, borda, gap, lançador, nem no caminho entre eles
   (use as linhas que o recheio já conhece). O `mapa_de_vazios` de jogabilidade não pode piorar.
4. Desempenho: objeto repetido vira `MultiMeshInstance3D`; meça `ROTEIRO=peso_da_fase` (com `FASE=n`) antes e depois. O tempo por
   quadro de cada fase não sobe mais de 10%.

## C. Pista Velha menor

1. A Pista Velha é a primeira e a de casa: vira **a menor das seis, por volta de 130 × 130 m**. Continua bairro com quarteirões,
   mas mais apertado: quarteirões e ruas menores ou um quarteirão a menos — o que deixar o lugar mais cheio sem ficar apertado para
   andar de skate. Decida olhando as capturas e o mapa de vazios.
2. Só a Pista Velha muda: as pistas bônus que usam o `ConstrutorDeBairro` mantêm o tamanho.
3. Tudo que depende do tamanho acompanha: limite e viatura, fita da área proibida, arena do chefe, surgimento de zumbis, pontos
   do mundo, mini planeta do HUD, recheio, portão do Sufoco, saída secreta, tutorial e primeira vez.
4. Mapa menor muda os pontos: **meça de novo as metas de estrelas da Pista Velha** com os robôs (`PARTIDAS=20 SAIDA=pontos.jsonl
   ferramentas/qa/medir_pontos.sh 1` e `python -I ferramentas/qa/tabela_de_pontos.py pontos.jsonl --sugerir`), mude no gerador de
   dados e atualize `documentacao/tabela_de_pontos.md` e `testes/medidas_de_pontos.json`. As outras fases não mudam de meta.

## D. Cutscenes

Os cenários das 12 cutscenes (`scripts/cutscenes/cenarios/`, roteiros em `scripts/cutscenes/roteiros/`) passam pela mesma caça
de A (faces sobrepostas, sala sem teto sem motivo, parede de uma face) e pelo cuidado de B (objetos do lugar, nada vazio no
enquadramento). Só importa o que **aparece na câmera** de cada tomada. Prova: `ROTEIRO=cutscene CUTSCENE=id FOTOS="..."` em 3 a 5
momentos de cada uma, folha por cutscene, antes e depois.

## Pronto quando

Nenhuma face sobreposta nas 11 pistas e nos 12 cenários de cutscene; nenhum interior sem teto sem motivo visível; vazio de
cenário ≤ 5% em todas as fases; `mapa_de_vazios` igual ou melhor; Pista Velha a menor das seis, com metas medidas de novo;
desempenho dentro do limite; folhas antes e depois conferidas; `sistemas.md` (tamanhos e régua nova) atualizado.
