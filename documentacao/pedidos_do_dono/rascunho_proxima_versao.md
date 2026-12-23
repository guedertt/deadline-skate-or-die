# Rascunho da próxima versão — lista de pedidos

Lista viva. O dono manda os pedidos aos poucos; cada um entra aqui com as dúvidas e o que foi decidido.
Quando a lista fechar, ela vira prompts no formato de `documentacao/prompts_v6_1/` (um mestre + uma etapa por assunto).

Perguntas: só as que mudam de verdade o prompt, numa rodada por pedido; o resto vira DEFAULT (pedido do dono, 23/12/2026: mais rápido, menos perguntas).

Situação de cada pedido: **ideia** (chegou, falta esclarecer) · **decidido** (pronto para virar prompt).

## Pedidos

### 1. Pixo de verdade na parede — **decidido**

**O que o dono disse (23/12):** os pixos espalhados pelo mapa estão muito feios; tem que ser literalmente um pixo na parede.
Captura: muro de tijolo da fase 1 com "1 PISTA VELHA" (HUD "FIM DE TARDE").

**Como é hoje (código):**
- `ConstrutorDeCenario.grafite()` (`scripts/fases/construtor_de_cenario.gd:638`), chamado umas 40 vezes nas fases: um `Label3D`
  (texto que flutua de frente para o muro) com a fonte Sedgwick Ave, contorno preto grosso, cor viva, e 5 caixinhas como respingo.
- Muro de taguear (`scripts/fases/interativo.gd`): "?" que vira uma frase na hora, e "DA VEZ: KICKFLIP ×3" em cima. Também `Label3D`.
- No mapa de ilhas: letreiros soltos (`IlhaDoMapa.letra()`) e o nome em spray do tapume (`tapume_da_fase.gd`), com a fonte `rua_bode`.
- Já existe uma fonte original de pixação paulistana, `pixo_bode.ttf` (`ferramentas/gerar_fonte_pixo.py`), quase sem uso.
- Por que fica feio: o texto é uma "etiqueta" na frente da parede. Não pega o tijolo por baixo, a borda é limpa demais, o contorno
  preto é de desenho animado e os escorridos são palitos retos.

**Rumo técnico (DEFAULT, se o dono não disser outra coisa):** trocar o `Label3D` por um **Decal** do Godot (uma "projeção" que pinta
por cima da superfície que estiver embaixo, como adesivo de tinta) com a textura gerada por código: borda borrada de spray,
névoa de tinta em volta, falha onde o jato passou rápido, escorrido torto só onde acumulou. O tijolo, a sombra e a luz da fase
aparecem através da tinta.

**Critério de aceite (rascunho):** de perto e de longe, nenhum pixo parece flutuar nem ser um adesivo; dá para ver a parede
através da tinta; folha de capturas das 6 fases; desempenho da fase não piora (`peso_da_fase`).

**Decidido (23/12):**
- **Estilo:** pixação paulistana (alta, reta, angulosa, uma cor, quase sempre preto) na maioria; grafite "bomb" colorido só em poucos
  muros grandes (o nome da fase, por exemplo).
- **Onde:** todos os pixos das fases + muro de taguear. Mapa de ilhas não vira pixo (ver letreiros abaixo).
- **Lugares altos:** sim — topo de prédio (estilo SP), portas de aço, viaduto, vagão do metrô, caixa d'água, em cada fase onde existirem.
- **Camadas:** sim — pixo velho desbotado por baixo, novo por cima, atropelo (riscado) e retângulo cinza da prefeitura cobrindo pedaço.
- **Escorrido:** poucos, finos, tortos, só onde a tinta acumulou.
- **Textos:** manter as 16 frases + cada um dos 5 skatistas tem a sua tag, espalhada pelas fases (marca de território) + turmas rivais inventadas.
- **Muro de taguear:** o pixo é pintado traço por traço, com chiado de spray, na tag do skatista em uso. **Mini cutscene de ~2 s**:
  a câmera aproxima e mostra o skatista pixando; os zumbis não se aproximam durante ela.
- **"DA VEZ" e setas:** o texto pintado com spray; as setas como tecla 3D (`TeclaDeSucata`) coladas na parede, sem flutuar.
- **Referência:** sem fotos; o prompt descreve o estilo em palavras.
- **Letreiros do mapa de ilhas:** viram placa, neon ou letra pintada de verdade conforme o lugar (luminoso na pizzaria, placa de estação no metrô...).

- **Cutscene do muro:** zumbis param de andar e atacar, mas seguem se mexendo parados (balançam, rosnam); o relógio da fase e o
  do Sufoco param; o skatista fica invulnerável (inclusive a tiro e poça já no ar); não dá para pular; com o chefe vivo o muro não
  funciona (no Sufoco funciona); o boneco chacoalha a lata, o braço acompanha o traço, sai névoa de tinta, som de chacoalhar e
  chiado gerado em `ferramentas/gerar_audio.py`.
- **Turmas rivais:** o Claude Code inventa 3 ou 4, nome em PT-BR e letra própria, cada uma "dona" de uma ou duas fases. Só cenário.
- **Recompensa do muro:** igual à de hoje (XP, +750 pontos, Multiplicador de Rua), para não mexer nas metas medidas na 6.1.

### 2. Manobras novas que o jogador percebe e quer usar — **decidido**

**O que o dono disse (23/12):** a questão das manobras ainda incomoda. A pessoa não sabe que liberou manobra nova e não tem
estímulo para usar. Tem que ter algo que diferencia; tem que ser mais visível quando liberar, e uma por uma; talvez dificultar mais
conseguir; talvez, ao ganhar, mostrar na tela como ela é.

**Como é hoje (código e documentação):**
- Começa com Ollie e 50-50; as outras 37 saem de **28 conquistas** por estatística (abates, total de manobras, combos...).
  Quase todas liberam **2 ou 3 manobras de uma vez** (Girador → 360 Ollie, 360 Shove-it e Hardflip). Ver `documentacao/controles.md`.
- Ao conquistar, só um aviso no HUD com a recompensa, no meio da luta.
- As conquistas não pedem nada da manobra em si: libera-se o Hardflip por acertar 400 manobras quaisquer.
- O que já diferencia: dano por classe, papel por família (Flip certeiro, Giro vendaval, Pegada atordoa...), transição entre
  classes, Manobra da Vez (×3 pontos), efeitos de aterrissagem por classe.
- Já existe a **Filmadora** (estante de fitas VHS + cena 3D ao vivo mostrando a manobra com as teclas acendendo): dá para usar no
  momento da liberação.
- Obs.: `documentacao/controles.md` ainda diz "Desça do skate (Q)"; desde a 6.1 é R. Corrigir de passagem.

**Decidido (23/12):**
- **Como liberar:** vários tipos de forma de conseguir (quais e quanto de cada: pergunta 2.11).
- **Uma por uma:** cada forma libera uma manobra só; a pausa mostra a "próxima fita" (qual está perto e quanto falta).
- **Quando mostrar:** na hora, aviso grande e curto sem pausar ("FITA NOVA: HARDFLIP"); no fim da fase, a apresentação completa.
- **Como mostrar:** a fita VHS cai na filmadora e roda a manobra com o skatista atual e as teclas acendendo, uma fita por vez;
  o jogador confirma e ela vai para a estante.
- **Diferenciar:** cada manobra com um efeito próprio pequeno no combate (além do papel da família) e um visual próprio
  reconhecível de longe (rastro, forma da onda).
- **Estímulo extra:** nenhum (sem "manobra quente", sem mexer na Manobra da Vez): o efeito próprio é o estímulo.
- **Domínio:** bronze, prata e ouro pelo uso, **só visual** (efeito mais bonito, fita muda de cor na estante), sem bônus de força.
- **Lembrete de teclas no HUD:** não.
- **Golpes a pé:** mesmo tratamento (formas de conseguir, uma por uma, fita na filmadora, efeito próprio, domínio).
- **Salvamento:** só o dono joga. DEFAULT: o que já está liberado no save dele continua liberado; sem migração elaborada.

- **Formas de conseguir (por classe):** Fácil e Média = desafio da própria manobra, ligado a manobras que já tem; Difícil =
  desafio ou fita escondida num lugar difícil da fase; Especialista = fita escondida ou vencer uma pista bônus; Lendária = queda
  de chefe; Maldita = exclusiva do skatista (como já é). Sem compra na loja e sem conquista geral.
  DEFAULT: golpes a pé seguem a mesma régua (básicos por desafio, os fortes por fita escondida ou chefe).
- **Ritmo:** Fáceis e Médias nas 2 primeiras fases, Difíceis e Especialistas no meio, Lendárias só depois de vencer chefes;
  tudo liberado por volta do segundo ciclo.
- **Efeitos próprios:** o Claude Code inventa, combinando com a família e com o nome da manobra, e documenta numa tabela.
  Pequenos, com teto como o dos shapes (no máximo ~8% do dano cada), sem mexer nas metas de estrelas.
- **Conquistas (correção do dono, 23/12):** algumas conquistas liberam manobras, assim como skatistas e alguns itens do skate.
  Conquista vira uma das formas de conseguir, sempre uma manobra por conquista: **cerca de 1 em cada 4 manobras**, em todas as
  classes menos Lendária, sempre com conquista que combina (Trilheiro → Boardslide; Combo de Vinte → uma de giro).
  **Peças do skate:** algumas raras e épicas passam a sair de conquistas, uma por conquista, combinando com o tema
  (Exterminador → shape de caveira); as lendárias continuam de chefe e segredo.

### 3. Telas de Conquistas e Oficina com personalidade — **decidido**

**O que o dono disse (23/12):** a página de conquistas está ruim; precisa de mais personalidade e coisas 3D. Os ícones pixelados
estão genéricos e muitas vezes não fazem sentido com a conquista. O mesmo vale para a Oficina, mas as duas têm que ser diferentes
entre si, para lembrar o que cada uma faz.
Captura: lista de cartões beges em duas colunas, ícone pixel, barra de progresso, selo "FEITO!", 7 / 50.

**Ligação com o pedido 2:** cada conquista agora mostra a recompensa nova (no máximo uma manobra, ou skatista, ou peça do skate).
O subtítulo "libera manobras, golpes a pé e skatistas novos" muda junto.

**DEFAULT:** as duas telas seguem o visual de sucata da v6 (madeira, prego, papelão, papel, nada de painel liso) e usam os
componentes 3D que já existem (`Madeira3D`, `Sucata3D`, `TeclaDeSucata`).

**Decidido (23/12):**
- **Conquistas = quadro de cortiça 3D** (a cortiça da loja já leva a ela). Cada conquista é um troféu-objeto pregado ou pendurado
  (dente de zumbi, pedaço de corrimão torto, lata amassada...). As que faltam: silhueta a giz com o progresso riscado à mão.
  Ao escolher, o objeto vem para perto e gira, com o nome, a regra e a recompensa.
- **Oficina = bancada de trabalho 3D** (morsa, ferramentas, potes). Cada uma das 8 melhorias é uma peça montada na bancada
  (coração de motor = Saúde de Ferro, ímã = Bolso Magnético...); o nível são parafusos apertados. Comprar martela ou parafusa a peça na hora.
- **Ícones:** saem os ícones pixelados das duas telas; cada conquista e melhoria vira o próprio objeto 3D, que tem que fazer
  sentido com ela. DEFAULT: objetos low-poly gerados por código (como os bonecos), uma tabela conquista → objeto documentada.
- DEFAULT: teclado, controle e mouse funcionam nas duas; captura das duas lado a lado para provar que são diferentes à primeira vista.

### 4. Tela de Estatísticas com personalidade — **decidido**

**O que o dono disse (23/12):** a interface de estatísticas também está ruim e sem personalidade.
Captura: 16 cartões beges com ícone pixel e número, painel bege com estrelas por fase e ranking.

**DEFAULT:** mesmo tratamento do pedido 3 (sucata, 3D, sem ícone pixel genérico) e precisa ser diferente da cortiça (Conquistas)
e da bancada (Oficina) à primeira vista.

**Decidido (23/12):** a tela inteira é um **gabinete de fliperama 3D** (original, sem copiar máquina real): os números no placar
da tela do fliperama e o ranking como lista de recordes. DEFAULT: tela de tubo com brilho e linhas de varredura, gabinete
gasto e adesivado no estilo sucata; as estatísticas passam em páginas como no modo "atração" de fliperama, e o jogador também
troca de página com setas/controle; estrelas por fase numa página própria; ranking com o ícone do skatista e da dificuldade.

### 5. Fases arrumadas pelo tema, sem vazio nem defeito, e Pista Velha menor — **decidido** (sem perguntas, a pedido do dono)

**O que o dono disse (23/12):** arrumar os mapas de acordo com o tema; muitos estão vazios ou bugados (sem teto, paredes
piscando). Diminuir o primeiro mapa para fazer sentido junto com os outros. Sem perguntar: do jeito que fizer sentido e ficar bom.

**Como é hoje:** Pista Velha 172 × 172 m (3 × 3 quarteirões de 48 m + avenida de perímetro, `construtor_de_bairro.gd`);
Pizzaria 150 × 130, Metrô 180 × 110, Glub Park 170 × 140, Usina 160 × 160, Marco Zero 175 × 175 (`ConstrutorDeLugar` +
`scripts/fases/cenarios/`). O `RecheioDaFase` já garante que não sobra chão sem manobra (`testes/mapa_de_vazios.gd`), mas isso mede
**jogabilidade**, não **cenário**: o lugar pode ter rampa em todo canto e ainda parecer vazio e sem cara de pizzaria, metrô etc.

**O que fazer (vai detalhado no prompt):**

A. **Caçar defeitos em todas as 6 fases e nas 5 pistas bônus** (primeiro, porque é erro):
   - **Paredes piscando** (z-fighting: duas superfícies no mesmo lugar brigando para aparecer): procurar no código caixas
     coplanares (piso sobre piso, parede sobre parede, faixa/adesivo/placa colados a 0 mm) e separar ou fundir. Ferramenta nova
     em `ferramentas/qa/` que varre a malha de cada fase e lista faces sobrepostas, com teste que reprova se aparecer alguma.
   - **Sem teto / buraco**: todo espaço que se apresenta como interior (cozinha, vestiário, estoque, estação, sala de controle)
     ou tem teto de verdade ou tem motivo visível para não ter (desabou, telhado arrancado com vigas e entulho). Nada de sala
     aberta para o céu sem explicação. Conferir também paredes sem fundo (só uma face), quinas abertas e prédio oco visto de cima.
   - **Visto da câmera do jogo**: o teto não pode tampar o skatista; onde a câmera entra, usar teto que some perto dela
     (recorte/transparência) ou pé-direito alto. Testar com a câmera real em cada interior.
   - Roteiro de captura que percorre cada fase em pontos fixos (térreo, alto, dentro de cada interior) e gera uma folha por fase.

B. **Cada fase com a cara do tema, sem área vazia de cenário:**
   - Para cada fase, listar as áreas (do `iniciar_lugar`/zonas) e garantir que cada uma tem **objeto que diz onde estou**:
     Pizzaria = caixas de pizza empilhadas, motos, cardápio luminoso, mesas e cadeiras, forno, sacos de farinha, lixo de
     delivery; Metrô = bancos, lixeiras, placas de estação, mapa da linha, catracas, bilheteria, anúncios, fios; Glub Park =
     boias, espreguiçadeiras, guarda-sóis, placas de profundidade, quiosques, mascote, toalhas; Usina = barris, placas de
     radiação, tubulação, painéis, macacões pendurados, empilhadeira; Marco Zero = entulho, carros amassados, fogo, barracas,
     outdoor caído, vergalhão; Pista Velha = o bairro do Bode, rua de verdade (bancas, orelhão, bar, varal, carros, muros pixados — ver pedido 1).
   - Régua nova "**vazio de cenário**": em grade de 6 × 6 m, nenhuma célula andável sem pelo menos um objeto de tema a menos de
     8 m (exceto arenas, que precisam de espaço para lutar, e pistas, que precisam de linha livre). Teste reprova acima de 5% de células vazias.
   - Os objetos novos **não atrapalham a linha de skate**: não nascem em cima de rampa, corrimão, gap ou caminho entre eles; o
     `mapa_de_vazios` (jogabilidade) não pode piorar.
   - Desempenho: objeto repetido em `MultiMeshInstance3D` (como as peças Kenney); medir com `ROTEIRO=peso_da_fase` antes e depois
     de cada fase; o tempo por quadro não pode subir mais de 10%.

C. **Pista Velha menor:**
   - Ela é a primeira e a de casa: deve ser a **menor das seis**, por volta de **130 × 130 m** (as outras ficam entre 150 e 180 m
     de lado). Manter a ideia de bairro com quarteirões, mas mais apertado: quarteirões e ruas menores ou um quarteirão a menos,
     o que deixar o lugar mais cheio sem ficar apertado para andar de skate.
   - Só a Pista Velha muda: as pistas bônus que usam o mesmo `ConstrutorDeBairro` mantêm o tamanho.
   - Tudo que depende do tamanho acompanha: limite e viatura de patrulha, avenida/fita de área proibida, arena do chefe,
     lugares de surgimento dos zumbis, pontos do mundo, mini planeta do HUD, recheio e o portão do Sufoco.
   - Mapa menor muda os pontos: **medir de novo as metas de estrelas da Pista Velha** com os robôs (`medir_pontos.sh 1`,
     `tabela_de_pontos.py --sugerir`) e atualizar `tabela_de_pontos.md`; as outras fases não mudam de meta.

D. **Cutscenes também (o dono avisou que o problema aparece nelas):** os cenários das 12 cutscenes
   (`scripts/cutscenes/cenarios/`, roteiros em `scripts/cutscenes/roteiros/`) passam pela mesma caça de A (faces sobrepostas,
   sala sem teto sem motivo, parede de uma face só) e pelo mesmo cuidado de B (cada cenário com objetos do lugar, nada vazio
   no enquadramento). Só se conserta o que **aparece na câmera** de cada tomada. Prova: `ROTEIRO=cutscene` com `CUTSCENE=id` e
   `FOTOS` em 3 a 5 momentos de cada uma, folha por cutscene, antes e depois.

**Critério de aceite:** nenhuma face sobreposta nas 11 pistas e nos 12 cenários de cutscene; nenhum interior sem teto sem motivo visível; vazio de cenário ≤ 5%
em todas; `mapa_de_vazios` igual ou melhor; Pista Velha a menor das seis, com metas medidas de novo; folha de capturas antes e
depois por fase em `documentacao/mapas_de_vazios/` (ou pasta nova ao lado), conferida antes de dar como pronto.

## Dúvidas em aberto

(nenhuma)

## Decisões gerais da versão

- Número da versão: 6.2.0 (DEFAULT). Prompts montados em `documentacao/prompts_v6_2/` (00 a 06) em 23/12/2026.
- **Regra do mestre (pedido do dono, 23/12):** o Claude Code **não faz perguntas**: só trabalha e **só para quando tudo estiver
  pronto** (todas as etapas feitas, testes passando, documentação atualizada, capturas conferidas). Dúvida vira a decisão mais
  coerente com este rascunho e com `documentacao/decisoes_e_ideias.md`, registrada em "Decisões tomadas" do `PROGRESSO.md`.
  Travou: tentar outras abordagens, registrar em "Travado", seguir para a próxima etapa e voltar no fim.
