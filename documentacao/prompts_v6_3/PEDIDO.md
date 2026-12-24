Vamos fazer a versão 6.3 do DEADLINE: SKATE OR DIE. O pedido inteiro está neste texto: não há outro arquivo para procurar.

PRIMEIRO PASSO: salve este texto inteiro, sem mudar nada, em documentacao/prompts_v6_3/PEDIDO.md. Se a sessão parar ou o contexto encher, releia esse arquivo e o PROGRESSO.md da mesma pasta e continue da primeira tarefa não marcada.

##### COMO TRABALHAR

- NÃO ME FAÇA PERGUNTAS. Não peça confirmação, não mostre plano para aprovar, não pare entre etapas. Faça da 01 à 12 e só me chame quando estiver pronto. Faltou um detalhe: escolha o que mais combina com o jogo e anote em "Decisões tomadas". Travou: tente três caminhos, anote em "Travado", siga e volte na etapa 12.
- Leia CLAUDE.md, documentacao/decisoes_e_ideias.md, documentacao/sistemas.md, documentacao/prompts_v6/00_mestre.md (se existir; as regras gerais dele valem) e o último PROGRESSO.md.
- Este pedido foi escrito lendo o código da 6.1.0. O projeto já está na 6.2, que mexeu principalmente na interface. Confirme cada arquivo, função e número antes de mexer. Se a 6.2 mudou o lugar, siga a 6.2. Se já fez algo daqui, confira e complete. Se contradiz, vale este pedido. "Causa confirmada" = vista no código da 6.1, sem rodar: reproduza antes de corrigir.
- Ramo v6.3 a partir da 6.2 (commit antes, se houver algo solto). Rode ferramentas/qa/testes.sh e anote a base. Se algo já falhar, conserte primeiro.
- Crie documentacao/prompts_v6_3/PROGRESSO.md com as etapas e tarefas, atualizado a cada tarefa: Onde parei, Decisões tomadas, Travado, Resultado dos testes por etapa.
- Um commit local em português por etapa, com testes passando. Não faça push, merge nem Release. Não apague nem altere meu salvamento.
- Conteúdo se muda no gerador (ferramentas/gerar_dados.py e depois gerar_dados_v4.py), não só no .tres.
- Suba a versão do salvamento e a das opções uma vez cada, com migração e teste.
- Tire capturas e olhe cada uma. Não declare pronto o que não verificou.
- Tudo em português do Brasil, inclusive código e commits. Só material original por código ou CC0/OFL/Apache com licença junto.
- Tudo que treme, pisca, avermelha ou distorce respeita "Reduzir efeitos".
- Teclado, mouse e controle funcionam em toda tela tocada.

##### REGRAS QUE NÃO PODEM SER QUEBRADAS

1. Nenhuma opção de vídeo muda a quantidade de zumbis. É igual para todo mundo.
2. Tom novo, no lugar de "sem terror": BIZARRO, SEM SUSTO. Zumbis e chefes têm um creepy de PS1 antigo: a pessoa olha e pensa "que negócio bizarro". Proibido: jumpscare, som alto de repente, tortura, vísceras e sangue. Continua a gosma, mais escura e nojenta. Humanos, interface, loja e mapa não ficam creepy. Atualize essa regra na documentação.
3. O estilo PS1 continua sendo o padrão e idêntico ao de hoje, fora os modelos que este pedido manda refazer. A fase cheia não fica mais lenta nele.
4. Ninguém perde progresso ao atualizar.
5. Física, colisão, altura do shape e pés no shape não mudam por causa de visual.

##### ETAPA 01 — CONFERIR A 6.2 E CORRIGIR ERROS

A. Compare a 6.2 com a etiqueta v6.1.0 e anote no PROGRESSO o que mudou e o que ficou velho neste pedido. Complete historico.md e decisoes_e_ideias.md se não falarem da 6.2, sem inventar motivo.

B. Manobra liberada não funciona na hora. Causa confirmada: SistemaDeManobras preenche _disponiveis só no _ready(); atualizar_disponiveis() só é chamada nos testes. A manobra ganha no meio da fase só sai quando outra fase carrega. Atualize ao receber Eventos.conquista_obtida, sem cortar a manobra em execução nem o que está sendo digitado. ManobraDaVez e a lista de golpes também enxergam na hora. Teste na cena real com teclas de verdade, inclusive uma Maldita.

C. Tijolo desliza num corrimão que não existe, na intro. Causa confirmada: em scripts/cutscenes/roteiros/intro.gd, _sessao(), o grind é em z = 15, mas _p() do ConstrutorDeBairro multiplica pela escala ENCOLHER (24/28). O corrimão real fica em z ≈ 12,9, de x ≈ 3,4 a 17,1. Não troque só o número: crie um gesto que encontra o Trilho de verdade do lugar e leva o ator por ele. Teste em todas as cutscenes: em cada quadro de grind, distância entre skate e trilho visível menor que 0,15 m.

D. Braços sumindo nas cutscenes. Causa NÃO encontrada: reproduza. Fotografe as 12 cutscenes a cada 0,25 s, no editor e no executável, e olhe todas. Suspeitas: braço entrando no tronco (poses cruza, lata_na_mao, bebe, celular, mao_na_cara, guitarra); mistura de pose com clipe (so_em_cima, definir_influencia_pose); malha invertida ou com escala zero; objeto ou câmera cortando. Corrija a causa em CorpoGeometrico, PoseProcedural ou AtorDeCena, não cena por cena. Procure também pé no chão, objeto flutuando, ator que surge ou some à vista. Teste: em todas as poses e corpos, mãos e cotovelos fora do tronco.

E. sistemas.md tem números velhos: vida dos chefes (certo na 6.1: 8.000 / 11.400 / 16.800 / 18.200 / 18.000 / 22.900), 50 conquistas (não 28), 14 golpes (não 11), Maldita no controle é LB + RB. Corrija e faça a bateria reprovar quando não bater com dados/.

##### ETAPA 02 — MELHORIAS, PASSAGEM DE FASE E MANOBRA LIBERADA

A. Chuva de cartas no fim da fase, principalmente com o ímã. Causa confirmada, quatro coisas somadas: com 260 gemas (MAXIMO_GEMAS) todo XP novo vai para a primeira gema da lista, que vira gigante; o ímã puxa o XP do mapa inteiro de uma vez; SistemaDeXP.adicionar() pede uma tela por nível; a explosão de nível mata zumbis que soltam mais gemas. Com tudo no máximo, ainda abre tela só para cura ou latinhas. Como fica:
- No máximo 2 telas de cartas seguidas vindas de nível (menos de 15 s de jogo entre elas). Do terceiro nível em diante vira melhoria automática.
- Melhoria automática: sobe 1 nível de algo que a pessoa já tem e não está no máximo. Não escolhe poder novo nem fusão. Não pausa: o ícone voa para o skatista e um aviso pequeno soma ("+1 LIXA AFIADA"). Aparece na mochila marcada como automática.
- Nada para melhorar: cura ou latinhas entram direto, sem tela.
- Baú e fita misteriosa sempre abrem a tela.
- No máximo uma explosão de nível a cada 3 s; os níveis contam do mesmo jeito.
- Passou do limite de gemas: o valor vai para a gema mais perto de onde o zumbi caiu, até 25 por gema, depois para a próxima.
- Ímã puxa num raio de 45 m, em ondas ao longo dos 6 s. Nenhum XP some.
- Teste: 260 gemas + 5.000 de XP excedente + ímã = no máximo 2 telas e nível final certo.

B. Passar de fase. Hoje nível e melhorias vão inteiros e a próxima fica fácil demais.
- Depois do resultado, a tela "O QUE VAI NA MOCHILA?" (aproveite a TelaDaMochila) mostra tudo e a pessoa escolhe 3. O resto fica na calçada.
- As 3 mantêm o nível, até o 3. Mostre antes de confirmar ("NÍVEL 7 → 3").
- Fusão conta como uma escolha e vai inteira; as metades não ocupam lugar nem voltam a aparecer.
- Skatista volta ao nível 1, XP zero, vida cheia.
- Tinha 3 ou menos: só mostra e segue.
- Bônus do Sucateiro valem só na fase em que foram comprados; mude o texto dele.
- Pista bônus não muda nível nem melhorias; a melhoria de prêmio soma às 3.
- Vale também na virada de ciclo.
- Não mudam: latinhas, peças, Oficina, conquistas, skatistas e manobras.
- A escolha fica pendente no salvamento: fechar o jogo ou usar SALVAR E SAIR reabre nela. Corrida antiga com mais de 3 pede a escolha uma vez, com uma linha explicando.
- As fases 2 a 6 já ficam jogáveis para quem entra assim; o ajuste fino é na etapa 12.

C. Manobra liberada. Hoje é um cartão pequeno no canto (HUD._proxima_conquista).
- Na hora: aviso grande "MANOBRA NOVA!", nome em pichação, teclas (TeclaDeSucata) e cor da classe, 2,5 s, sem pausar e sem tampar o skatista nem o centro da tela.
- No próximo respiro entre ondas: o jogo para e a filmadora (Filmadora + EstudioDeManobra) mostra a manobra, as teclas na hora certa e uma linha dizendo o que ela faz na luta. Qualquer botão fecha depois de 0,5 s.
- Várias: uma fita atrás da outra, com contador e botão de pular todas.
- Sem respiro pela frente: vai para o resultado ou a tela de morte.
- Vale para golpe a pé e Maldita. Nunca junto com PecaNova, combo, grind, carta ou apresentação de chefe.

##### ETAPA 03 — VÍDEO

Três estilos, trocados na hora, com miniatura 3D ao vivo:
- Lo-fi: o filtro que já existe, com intensidade.
- PS1 (padrão): o de hoje, sem mudar nada. Compare capturas.
- Bonito: os mesmos bonecos e cenários low-poly, com texturas próprias (cor, relevo, rugosidade) para cada ladrilho do atlas, sombras suaves, oclusão, brilho só em néon/fogo/gosma, neblina com volume, reflexo no chão molhado, no mar de Glub e nas piscinas, tecido com trama e gosma molhada. Não é realismo. Troque shader ou parâmetros nos materiais compartilhados de Materiais, com o comum num .gdshaderinc. Nada que exija luz pré-calculada. Marcas de golpe, corrimão, gemas e zumbis à noite continuam claros.

Opções separadas: predefinição (Baixa, Média, Alta, Ultra, Personalizada); textura; iluminação; sombras; reflexos; efeitos e partículas; distância de visão; antisserrilhado (desligado, FXAA, MSAA 2×, 4×); escala de resolução 50 a 100%; modo de tela (janela, sem borda, cheia); resolução e monitor; VSync; limite de FPS (30, 60, 75, 120, 144, 165, 240, sem limite); mostrar FPS (não, número, detalhado); campo de visão; brilho.

ZUMBIS: hoje max_inimigos sai da qualidade (70, 110, 150). Tire do qualidade.cfg e deixe um valor só no balanceamento, 110 para todos. Não crie opção de quantidade. O jogo também não reduz zumbis quando o FPS cai. PC fraco ganha desempenho só pelo visual. Corte outras ligações entre qualidade e luta (limite em gerenciador_de_inimigos.gd, _limite_atual() em sistema_de_ondas.gd, distancia_ia_reduzida). Teste que reprova a bateria: mesma fase, tempo e dificuldade em todas as predefinições = lotação e surgimento idênticos.

A tela: grupos Estilo, Tela, Qualidade e Desempenho; uma linha explicando a opção e quanto pesa; "Detectar para mim" escolhe a predefinição que segura 60 FPS; troca de resolução pergunta "FICOU BOM?" e volta em 10 s; funciona no menu e na pausa. Migração: quem usa lo-fi vai para Lo-fi, o resto para PS1; a qualidade antiga vira a predefinição de mesmo nome. Teste trocar de estilo 20 vezes numa fase cheia, sem erro nem vazamento, e registre FPS dos três estilos.

##### ETAPA 04 — MÚSICA

Hoje: exploracao (152 bpm) em quatro fases, tensao (100) em duas, horda (178) e chefe (140) para todos. Minichefe não tem música.

1. A fase acelera em 4 etapas: começo (144 / 100 bpm: baixo e bateria simples), 25% do relógio (152 / 110: guitarra), 55% (162 / 122: segunda guitarra, bateria dobrada), 80% (174 / 136: solo, prato, tudo aberto). Primeiro número exploração, segundo tensão. NUNCA use pitch_scale para acelerar: gere cada etapa no andamento dela em ferramentas/gerar_audio.py. Troca no começo do compasso, com virada de bateria, sem silêncio nem estalo. Horda vira camada no andamento da etapa; respiro deixa baixo e chimbal. Cada fase ganha um timbre ou riff próprio.
2. Minichefes: uma faixa, 164 bpm. Uma para cada chefe: Zelador (riff arrastado, vassoura e chaveiro); Rei do Trânsito (motor como baixo, buzinas); Mãe do Metrô (trilho batendo, voz distante); Glubão (musiquinha de parque virando hardcore); Prensa (industrial, metal na caixa); Pro Morto (a música da Pista Velha distorcida). Mudam a cada forma: forma 2 com andamento +8%, forma 3 com +16%. Revanche usa a do Rei.
3. Sufoco: faixa própria, 180, 192 e 204 bpm, uma por minuto.
4. Relógio de batida no Audio (batida_atual, fracao_da_batida, distancia_da_batida) e sinal Eventos.batida, pela posição real da música, descontando o atraso do som. Funciona com música no zero, para na pausa e acompanha a câmera lenta. Erro médio abaixo de 15 ms.
5. Camadas sincronizadas em vez de muitos arquivos; músicas abaixo de 40 MB no total; volume igual entre etapas. Deixe amostras das passagens em documentacao/amostras/.

##### ETAPA 05 — SUFOCO

3 minutos, dificuldade crescendo sem parar, o final quase impossível:
- Ato 1 (0:00 a 1:00): como hoje.
- Ato 2 (1:00 a 2:00): zumbis 15% mais rápidos, mais elites, hordas a cada 15 s vindas de duas direções.
- Ato 3 (2:00 a 3:00): 30% mais rápidos, elites em metade das hordas, hordas a cada 10 s e o minichefe da fase de volta, com 60% da vida, já na segunda forma, sem cutscene. Derrubá-lo dá um baú extra.
Zumbi continua mais lento que o skate em cruzeiro, e todo golpe é avisado e desviável. Lotação cheia: troque comuns por tipos mais fortes.

Alvo (20 partidas por fase): robô bom chega ao amanhecer em 30 a 40% no Rolê, 10 a 15% na Quebrada, 3 a 8% no Deadline; médio até 10%, 2% e 0%. Tem que ser possível em toda fase: a saída secreta da Pista Velha e o shape Glub Pura dependem disso.

Vermelho crescendo de forma contínua: céu vermelho sujo com nuvens girando no fim, postes falhando e avermelhando, neblina ao longe (sem esconder zumbi a menos de 25 m), bordas da tela avançando e pulsando na batida, centro sempre limpo, relógio rachando a cada ato. No amanhecer, a luz limpa entra em menos de 2 s. O aviso de dano recebido e as marcas de golpe continuam visíveis. Nada pisca mais de 3 vezes por segundo.

Prêmio: 3 latinhas por segundo no ato 3; dobro do bônus de amanhecer; carimbo SOBREVIVEU no tapume da fase; baús 4, 5 e do amanhecer também dão 60, 100 e 200 latinhas; o portão mostra quanto se leva saindo agora.

##### ETAPA 06 — ZUMBIS BIZARROS

Referência do dono: inimigos de FPS dos anos 90, um esqueleto de boca aberta sob luz vermelha e um espantalho com saco na cabeça, corpo de palha e costelas de madeira. Tire o princípio, sem copiar: corpo quase gente com uma coisa muito errada, rosto de máscara, material no lugar errado (pano, palha, madeira, arame, plástico), textura suja, luz dura, movimento que não encaixa. Refaça os 6 tipos, reconhecíveis pela silhueta a 25 m:
- Comum: rosto liso e esticado, boca que não fecha, braços compridos; arrasta e para no meio do passo. Ao menos 8 variações de erro (saco de pão na cabeça, cartaz da Glub colado no rosto, mandíbula no peito...).
- Corredor: dobrado para trás, corre de quatro com a cabeça para cima, aos trancos.
- Cuspidor: pescoço comprido e mole, garganta que acende antes da cusparada.
- Bombado: pele esticada como balão, veias de Glub, na ponta dos pés; estica antes de explodir.
- Mutante: dois corpos costurados que discordam, anda de lado.
- Tanque: porta de geladeira ou carcaça enfiada no peito, sem rosto, só um buraco; o tronco gira depois das pernas.
Roupas do lugar continuam, com o bizarro do lugar (rosto de massa na pizzaria, boia fundida no Glub Park, máscara que respira na usina, brasa por dentro no Marco Zero). Elite: erro exagerado e segundo rosto. Nenhum zumbi criança.

Movimento: animação em 10 a 12 poses por segundo com deslocamento liso; o preparo do golpe continua suave e legível. Tiques sorteados. Parados, acompanham o skatista só com a cabeça. Ao perceber: meio segundo imóvel, a cabeça entorta, e vem. Mortes por tipo.
Olho: buraco escuro com ponto de luz, visível à noite. Gosma verde-musgo, roxo-petróleo e laranja queimado que fica no chão alguns segundos. Troque por gosma tudo que ainda for vermelho em ferida (COR_FERIDA, tipo 5 do boneco.gdshader).
Vozes por tipo: respiração molhada, fala ao contrário, risada abafada, rangido. No máximo 4 ao mesmo tempo, sem grito repentino, e às vezes um segundo de silêncio na horda.
Vida, dano, velocidade, colisão e tempo de aviso não mudam. Mesmo desempenho com 120. Atualize loja, mapa, cutscenes, estúdio e ZumbiNoTrilho. Para cada um: é bizarro ou só feio? Só feio, refaça.

##### ETAPA 07 — CHEFES COM FORMAS

Hoje, aos 50%, só ficam vermelhos, mais rápidos e somam ataques. DadosDoChefe ganha uma lista de formas (limite de vida, modelo, escala, velocidade, ataques, intervalo, música, perigo da arena) no lugar de ataques_fase2. Chefes: 3 formas (100, 66, 33%). Minichefes: 2 (100, 50%). Nenhum golpe pula forma. Cada forma troca ao menos metade dos ataques; a forma 3 de cada chefe tem um ataque novo só dele.

Troca: cena de 2 s, corpo mudando à vista, ele invencível, skatista sem levar dano, combo/grind/carga congelados e devolvidos, projéteis somem, pulável, 1 s a partir da segunda vez. Barra com riscos e cara nova; a música muda.

Chefes (forma 1 → 2 → 3 | perigo da arena na forma 3):
- Zelador: varre devagar → vassoura quebra, braços esticam, corre de quatro → esfregões vivos saem das costas | poças de sabão que escorregam.
- Rei do Trânsito: armadura de portas → sem portas, farol no peito, investe em sequência → carro torto de quatro patas com rosto no para-brisa | faixas de óleo que pegam fogo.
- Mãe do Metrô: escondida nas pernas, usa as crias → a barriga cai, fica leve e sobe nas grades → estica como vagão com rostos nas janelas | trechos eletrificados.
- Glubão: mascote cheio que quica → furado, torto, jorrando → casca vazia vestida por algo líquido | o Glub sobe em metade da arena por vez.
- Prensa: operário com braço hidráulico → o braço cresce e puxa o corpo → a máquina engole o homem, com o rosto dele no meio | pistões em faixas marcadas.
- Pro Morto: de skate, copia a última manobra do jogador → o skate parte e se funde às pernas → o sorriso do cartaz descola e o corpo cresce atrás | a cratera solta jatos verdes.
O furo do Glubão vira a passagem da forma 1 para a 2, com o dano em dobro. O fim do Pro combina com a cutscene final. Revanche: 3 formas, 60% da vida.

Minichefes, forma 2: Açougueiro puxa com ganchos; Inchado estoura e segue como metade rápida; Brutamontes usa um poste como taco (no Marco Zero já entra na forma 2, com variação coberta de cinza); Salva-Vidas nada pelo chão; Vulto se divide em três e só um tem sombra.

Luta justa: todo ataque avisa e pode ser desviado com derrapada e também com ollie ou distância. Perigo da arena avisa 1,5 s antes e deixa metade do chão livre. Em cada forma há um momento em que corrimão ou manobra no ar é a melhor resposta. Tudo some em 1 s na queda. Teste a troca com o skatista no ar, no trilho, caído, a pé, preso, morrendo e pausando, e 60 arenas por fase sem fuga.

##### ETAPA 08 — RATA, TIJOLO, CORRE E MARROM

Fora o Bode, estão genéricos. Nomes, passivas, poderes, golpes e atributos ficam; muda corpo, silhueta, rosto, roupa e jeito. O Bode não muda. Cada um reconhecido só pela sombra a 15 m. Acrescente proporções por dado no CorpoGeometrico (altura, ombro, quadril, pernas, braços, mãos, pés, cabeça), sem if por personagem.
- Rata: a menor dos adultos, pernas finas, moletom enorme com capuz de orelhas remendadas, olhos grandes, dentes separados, meias diferentes; agachada e rápida.
- Tijolo: um bloco, ombros enormes, cabeça pequena, mãos gigantes, regata de obra, cinto de ferramentas, botina; parado como parede.
- Corre: magro e comprido, bag térmica quadrada maior que o tronco (a primeira coisa que se vê, abre no poder e na Entrega 540), capacete de moto, jaqueta com refletivo, celular no braço, marca inventada; nunca para quieto.
- Marrom: mulher indígena de hoje, punk, guitarrista, da cidade, debochada e brava. Pele morena, traços indígenas, cabelo preto liso comprido raspado de um lado com mecha verde, jaqueta jeans com remendos, coturno, amplificador pequeno nas costas. Sem cocar, pena, roupa típica, pintura de festa ou arco; nada de fala errada, "tribo", misticismo ou poder da natureza. Tatuagens de skate e punk; não invente nem copie grafismo de povo real. Ficha: "Indígena, punk e barulhenta. Resolve no braço e pede bis." O apelido vem do primeiro amplificador, uma caixa marrom de feira com MARROM escrito em fita. Ninguém faz piada com a cor da pele dela.
Mude junto: seleção, silhueta, ficha, retrato e 10 expressões, loja, mapa, pausa, morte, filmadora, cutscenes, Malditas, melhorias presas ao corpo e ícones. Colisão, alcance e câmera iguais. Teste pés no shape em todas as manobras e as 29 melhorias em todos os corpos.

##### ETAPA 09 — FOMINHA, O SEXTO SKATISTA

Moleque de uns 10 anos que não larga a pista para ninguém. "Só mais uma. Depois eu vou. Mentira." Clima de jogo de ritmo: balança na batida, contorno forte, cabeção, atitude. Friday Night Funkin' só pela energia: visual ORIGINAL, sem lembrar personagem de lá. O menor de todos, com a maior cabeça; capa de chuva amarela enorme; fones feitos de duas latinhas; boné verde de aba para cima; caixinha de som nas costas; falta um dente; curativo no queixo; meias diferentes.
Por ser criança: nada de romance, bebida ou cigarro; não aparece machucado (fica sujo, descabelado e bravo); na morte, senta tonto com estrelinhas, sem olhos em X.

- Atributos: manuseio +0,12, controle aéreo +0,1, vida −15, dano a pé −0,15.
- Passiva No Ritmo: manobra concluída na batida vale +12% de dano e pontos, até +60%; fora da batida perde um degrau e o combo continua. Janela ±0,10 s (±0,13 s no controle). Círculo aos pés fecha a cada batida: dá para jogar sem som. Tem que dar para acertar de propósito de 100 a 204 bpm; se preciso, ajuste a duração da manobra em até 8%, só para ele.
- Manobra Pião 540: ↓ ↑ Giro, Especialista, 900 pontos.
- Poder Piões: a cada 4 batidas, um pião que ricocheteia. Nível 3: mais um. Nível 5: explode ao parar.
- Maldita Só Mais Uma: ↓ ↑ Flip ← Giro Maldita: um pião gigante varre a rua.
(Se alguma sequência colidir com a 6.2, use outra livre.)
- Libera com a conquista "Não Larga a Pista" (combo de 15) ou 1.600 latinhas; vale para quem já fez. Maldita: 10 combos de 15 ou mais com ele. Shape Recreio (raro): 8 manobras seguidas no ritmo. Recreio Dourado (épico): 10 fases com ele.
- História, pequena: na intro, 1 a 2 s atrás da grade copiando o Bode e caindo; morador do mapa na Pista Velha com pista de como liberá-lo; no final, entra na sessão da cratera e fura a fila: "Minha vez."
Troque por leitura do banco de dados tudo que supõe cinco skatistas: calçada e câmera, loja nos 7 estados, ator_de_cena.gd, legenda_de_cutscene.gd, animacoes_de_skatista.gd, efeitos_malditos.gd, ícones, sons, recordes, ferramentas e testes.

##### ETAPA 10 — TRUCKS, RODAS E PARTÍCULAS

Dez trucks: Cabide e Dobradiça (Comum); Garfo e Faca, Guidão e Torneira (Raro); Mola de Colchão e Mandíbula (Épico); Trilho de Trem e Mãos de Zumbi (Lendário); Algema (Maldito, a corrente arrebenta no combo 10).
Dez rodas: Rolha e Carrinho de Mercado (Comum); Pizza, Moeda e Queijo (Raro); Globo de Festa e Hélice de Ventilador (Épico); Planeta e Glub Efervescente (Lendário); Olho (Maldito, olha para o zumbi mais perto).
- Forma de verdade, que se reconhece durante um flip. Refaça também a forma das 14 peças atuais; as de fábrica ficam simples. Nada atravessa os 43 shapes.
- Atributos na faixa das peças atuais. Efeito em luta só de épica para cima, dentro de UM orçamento de 8% do dano para o skate inteiro.
- Comum e raro na loja, na régua atual; épico na loja, de chefe ou segredo; lendário e maldito por desafio possível, com dica: Trilho de Trem por 5 min de grind numa corrida; Mãos de Zumbi por 100 elites; Algema por vencer um chefe no Deadline sem cair; Planeta por 8 s no ar num combo; Glub Efervescente pelas 5 pistas bônus; Olho por 10 desvios perfeitos numa fase.
- Partículas por raridade para shape, trucks, rodas e lixa. Garagem: comum poeira, raro brilho leve, épico partículas do tema, lendário com luz e chão reagindo, maldito com algo vivo saindo. Na partida, SÓ durante manobra e mais sutil: comum nada, raro rastro fino, épico rastro com partículas, lendário rastro forte e marca no pouso, maldito cresce com o combo. O tema manda, a raridade dá a força. Várias raras juntas: a mais rara aparece inteira e as outras só um toque. Nunca tampa zumbi, marca de golpe, corrimão nem a fita da família da manobra.

##### ETAPA 11 — CUTSCENES

A história e as ligações entre as cenas estão boas. O que cansa são partes paradas e sem importância. Tempo estimado hoje → alvo (máximo de falas): A LATINHA 86 → 45 s (7); ENTREGA ATRASADA 76 → 45 (6); INGREDIENTE SECRETO 69 → 42 (6); O DIA SEGUINTE 63 → 40 (5); ÚLTIMA COMPOSIÇÃO 62 → 40 (5); GLUB DE GRAÇA 59 → 40 (5); AMANHECEU 45 sem créditos (7); ligações até 12 s (2).

Regras: todo plano muda alguma coisa, senão sai. Fala só com alguém fazendo algo, até 60 letras, no máximo duas seguidas sem ação. Mostre em vez de explicar. Cada principal tem uma imagem que se conta para um amigo, e o skate ajuda a resolver a cena.

Não pode sair: a latinha fechada em todas; "Amanhã cedo, Bode." e a resposta (o final repete com "Já é amanhã."); a uma estrela do Corre (final: "Cinco estrelas."); o bico do Tijolo, a festa da Marrom e o celular do Corre; o cartaz do Pro e "Ele foi o primeiro a beber."; seu Waldemar bebendo; o Glubão tampando o cano; a contagem que pula o oito.

- A LATINHA: some a roda de conversa de _conversa(); as notícias viram uma fala cada durante a sessão de skate. Waldemar bebe ao fundo. Fominha atrás da grade. Fuga em três momentos: rua, caminhão, telhados.
- ENTREGA ATRASADA: começa com o caminhão quase batendo no Bode; o encontro com a Rata é em velocidade; o cliente vira zumbi no meio da frase; a cozinha é o ponto alto.
- ÚLTIMA COMPOSIÇÃO: a luta no caminhão é metade do tempo; depois, silêncio e "O trem já passou."
- GLUB DE GRAÇA: o brinde é o centro, a música desafina e cada fileira muda. O amplificador marrom falha, a Marrom chuta e ele volta: "Meu primeiro amplificador. Marrom. O apelido pegou."
- INGREDIENTE SECRETO: disfarce tenso de verdade; a fábrica explica o refri sem fala, seguindo uma lata na esteira; ficam a revelação do Tijolo e "Então pede as contas."
- O DIA SEGUINTE: passarela, clarão e a cidade destruída num plano longo e silencioso.
- AMANHECEU: pode respirar mais; Pro volta por um instante, ollie esmaga a lata, sessão na cratera.
- Ligações: uma ação, uma piada, corta.
Zumbis e chefes novos entram com o jeito bizarro, sem susto; chefe antes da luta está na forma 1. Continuam o pular, tocar uma vez, rever e a sequência; em rever, marque VERSÃO NOVA. Olhe um quadro por segundo de todas e assista a cada uma inteira.

##### ETAPA 12 — BALANCEAMENTO E FECHAMENTO

1. Força: antes se chegava ao Marco Zero no nível 40 e com 5,6 vezes o dano. Agora cada fase começa no nível 1 com 3 melhorias até o nível 3. Atualize regua_de_forca.gd, o robô e tabela_de_forca.gd e ajuste vida, dano, quantidade, XP e chefes. Alvos na Quebrada, montagem média: três primeiras cartas em até 90 s em toda fase; nível 13 a 20 no chefe; comum cai com 3 golpes fáceis no começo e 1 a 2 no fim; tanque no máximo 16 e 12; chefe em 80 a 120 s; minichefe em 30 a 45 s; nenhuma combinação derruba chefe em menos de 35 s; robô médio vence 70 a 85% na fase 1, caindo até 35 a 50% na 6. A pessoa sente que ficou forte dentro de cada fase, e a seguinte é mais difícil.
2. Refaça as metas de estrelas com os três robôs (1 estrela: 85% das vitórias do iniciante; 2: 55% do médio; 3: 35% do bom), iguais nas três dificuldades e possíveis no Rolê. Estrela já ganha não sai. Nenhum dos seis skatistas passa de 15% acima da média. Confira renda e preços. Feche o alvo do Sufoco.
3. Revisão: volte em "Travado"; confira cada item deste pedido e anote onde está; jogue pelo caminho real com teclas de verdade (jogador novo, corrida completa com a escolha das 3, 5 bônus, virada de ciclo), no projeto e no executável; abra cópias de salvamentos da v2 à v6.2; procure restos; troque de fase, estilo e tela 20 vezes atrás de vazamento; no PS1, no máximo 5% mais lento que a 6.2; olhe todas as telas em 1280×720 e 1920×1080.
4. Atualize toda a documentação e decisoes_e_ideias.md (rodada v6.3 e recusas: zumbi só simpático, skatista genérico, chefe que só fica vermelho, conversa parada em cutscene, chuva de cartas, levar tudo para a próxima fase). Rode python -I ferramentas/gerar_contexto.py por último. Versão 6.3.0, exporte, commit local.

##### NO FIM

Só me chame quando as 12 etapas estiverem prontas. Uma mensagem só: o que ficou pronto, o que ficou travado, as decisões que você tomou por conta própria, o resultado dos testes, onde está o executável e as 5 coisas que devo jogar primeiro.
