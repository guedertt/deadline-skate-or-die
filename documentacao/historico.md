# Histórico de desenvolvimento

## Versão 6.3.0 para celular (25/12/2026)

- **O mesmo jogo no Android**, do mesmo projeto: direcional flutuante na mão esquerda, manobras na direita, câmera arrastando na área vazia. Guia em `celular.md`.
- Botões mudam sozinhos (skate, a pé, mapa) e os de ocasião só aparecem na hora. Tamanho e transparência na aba **Toque**.
- Voltar do Android = ESC; sair do aplicativo pausa e salva; controle Bluetooth esconde os botões.
- Tutorial, dicas e teclas desenhadas falam de toque. Cutscene mostra sempre o botão de pular. CARREGANDO na troca de cena.
- Telas sobre cena 3D (golpes, conquistas, oficina, recordes, mochila) ficam em 16:9: em tela mais larga os botões caíam fora do desenho. Vale no PC também.
- Corrigido: sinal ligado duas vezes em `PecaViva` e miniaturas de estilo que mostravam lixo antes do primeiro quadro.

## Versão 6.3.0 (dezembro de 2026)

### Conferência da 6.2 e correções (etapa 01)
- **Grind das cutscenes no corrimão de verdade**: o Tijolo não desliza mais no ar na intro. Toda cena de grind procura o trilho do lugar.
- **Braços não somem mais nas cutscenes**: a manga entrava no tronco, e seis poses viravam a mão para dentro.
- Guitarra na correia, bandeja nivelada, papel de pé na mão, e câmera que não atravessa parede nem carro.
- Vida de chefe, metas e totais da documentação saem dos dados; a bateria reprova número velho.

### Melhorias, passagem de fase e manobra liberada (etapa 02)
- **Fim da chuva de cartas**: no máximo duas telas seguidas; o resto sobe sozinho, sem pausar. Ímã em ondas, gema com teto e uma explosão a cada 3 s.
- **O QUE VAI NA MOCHILA?**: três coisas passam de fase, até o nível 3, e o skatista volta ao nível 1. Corrida antiga escolhe uma vez, no mapa.
- **MANOBRA NOVA!** no alto da tela, com as teclas; a filmadora passa no respiro, no resultado ou na morte. Dá para pular todas.
- Salvamento versão 10.

### Vídeo (etapa 03)
- **Três estilos na hora**: Lo-fi, PS1 (o de sempre, padrão) e **Bonito** (textura com relevo, sombra macia, chão molhado, gosma e mar de Glub que refletem).
- Aba Vídeo nova, com miniatura 3D de cada estilo, predefinições até Ultra, "Detectar para mim" e "FICOU BOM?" que volta em 10 s.
- **Vídeo não muda mais a luta**: o teto é de 110 zumbis para todo mundo (antes era 70, 110 ou 150 conforme a qualidade).

### Música (etapa 04)
- **A trilha acelera com o relógio** em quatro etapas, trocando no compasso e com virada. Cada fase tem o timbre dela (sanfona, trilho, surfe, ferro, sirene).
- Horda e respiro viraram camadas. **Uma faixa para cada chefe**, mais rápida a cada forma, uma para os minichefes e três para o Sufoco.
- **Relógio de batida** no `Audio`, com erro médio de 1,5 ms.

### Sufoco (etapa 05)
- **Três atos**: zumbis mais rápidos, mais elites, hordas dos dois lados e o minichefe de volta no último minuto.
- O vermelho cresce sem parar (céu, borda, relógio rachando) e a luz da manhã limpa tudo.
- **Prêmio que vale o risco**: 3 latinhas por segundo no fim, bônus de amanhecer dobrado, baús com latinhas e o carimbo SOBREVIVEU.

### Zumbis bizarros (etapa 06)
- **Seis tipos refeitos**, cada um com uma coisa muito errada no corpo, um erro próprio de cada lugar e elite de dois rostos.
- Movimento aos trancos, meio segundo de espanto, cabeça que segue o skatista, uma morte por tipo, vozes por tipo e gosma que fica no chão.
- O tom do jogo passa a ser **bizarro, sem susto**. Vida, dano, velocidade e tempo de aviso não mudaram.

### Chefes com formas (etapa 07)
- Os seis chefes lutam em três formas (100, 66 e 33% da vida) e os cinco minichefes em duas: 17 corpos novos, 13 golpes novos e nenhum golpe pula forma.
- Troca à vista em 2 s (1 s a partir da segunda vez, dá para pular): o jogo pausa e combo, corrimão, carga e pulo voltam como estavam.
- Na última forma a arena vira perigo: sabão, óleo em chamas, trilho elétrico, maré de Glub, pistões ou jatos, sempre com metade do chão livre.
- A barra ganhou riscos e o rosto do chefe, que muda junto; a música sobe a cada forma. Revanche com as três formas e 60% da vida.

### Rata, Tijolo, Corre e Marrom (etapa 08)
- **Quatro corpos novos**, cada um reconhecido só pela sombra, com proporções, roupa, rosto e jeito próprios. O Bode não mudou.
- A **bag do Corre** abre de verdade no poder e na Entrega 540. A **Marrom** leva nas costas o amplificador que deu o apelido dela.
- Retratos, 10 expressões, seleção, loja, cutscenes e as melhorias presas ao corpo acompanham cada corpo.
- Teste rápido dividido em pedaços: `--pasta=interface`, `--suite=corpos`. O executor reprova se nada rodar.

### Fominha, o sexto skatista (etapa 09)
- **Moleque de uns 10 anos que não larga a pista**: o menor de todos, a maior cabeça, contorno de desenho animado e balanço na batida da música.
- Passiva **No Ritmo**, manobra **Pião 540**, poder **Piões** e a Maldita **Só Mais Uma**. Um círculo no chão marca a batida para quem joga sem som.
- Libera com **Não Larga a Pista** (combo de 15, vale para quem já fez) ou 1.600 latinhas. Dois shapes, quatro conquistas, tag própria nas paredes.
- Aparece atrás da grade na abertura, mora na ilha da Pista Velha no mapa e fura a fila no final: "Minha vez."
- Seleção, loja, legendas, cutscenes e testes leem o banco de dados: nada mais supõe cinco skatistas.

### Trucks, rodas e partículas (etapa 10)
- **Dez trucks e dez rodas novos**, com forma que se reconhece no meio do flip: Garfo e Faca, Mandíbula, Trilho de Trem, Algema, Pizza, Planeta, Olho...
  As 14 que já existiam também ganharam forma; as de fábrica continuam simples.
- De Épico para cima, efeito na luta, tudo dentro de **um orçamento de 8%** para o skate inteiro. Seis desafios novos e duas quedas de chefe.
- **Partículas por raridade** em shape, trucks, rodas e lixa: a mais rara manda e as outras só dão um toque.

### Cutscenes (etapa 11)
- As doze foram reescritas: principais em 36 a 48 s (eram 59 a 86) e ligações em até 10 s, com 5 a 7 falas nas principais e 2 nas ligações.
- Saiu a roda de conversa: as notícias vêm no meio da sessão, o refri é explicado pela esteira, o disfarce dá errado por causa de um shape solto.
- Fominha atrás da grade na abertura e no meio da turma no final.
- Rever marca VERSÃO NOVA em quem viu a antiga; a bateria cobra duração, número e tamanho das falas.
- A vassoura do Zelador cai com ele; a barra do chefe voltou a deixar o meio da tela livre.

### Força, metas e fechamento (etapa 12)
- **A conta de força se repete em cada fase**: vida, dano, XP e chefes refeitos para quem começa no nível 1 com três melhorias. Entre uma fase e outra só o mundo
  fica mais duro.
- **Robô que pode morrer** (`robo_da_vitoria.gd`): bate, sai de perto, busca cura e mostra quantas vezes a fase é vencida de verdade. Antes todos os robôs eram imortais,
  e a dificuldade real não aparecia.
- Chefe final aguenta mais de um minuto até contra a montagem mais forte que existe.
- **No Sufoco a cura rende menos a cada minuto**, mais ainda nas dificuldades altas: a pressão cresce até o amanhecer sem ninguém morrer de um golpe só.
- Metas de estrelas, curva do Sufoco e skatistas medidos de novo. Números em `tabela_de_forca.md` e `tabela_de_pontos.md`.
- O capacete de melhoria não é mais furado pelo boné do Fominha.
- **Defeitos achados jogando a corrida inteira com teclas**:
  - O **Show de Manobras não tinha chão** entre a pista e a moldura, e a plateia morta-viva não nascia (vinha da 6.2). A bateria agora procura buraco no chão das 11 pistas.
  - Nível e melhorias da fase anterior podiam voltar na fase seguinte, se ainda houvesse XP voando na hora de sair.
  - As cartas de nível abriam por cima da explicação do tutorial: a XP do tutorial fica guardada até ele acabar.
  - A câmera da apresentação e da troca de forma dos chefes parava dentro de árvore ou prédio (`CameraDeChefe` escolhe um lugar limpo).
  - Cada fase jogada deixava uns 65 objetos na memória; agora entrar e sair não soma nada.
  - Erro ao trocar de aba depressa na Garagem, erro nos nomes do mapa, título comprido saindo da tela no resultado e aviso no muro da Pista Velha do ciclo 2.

## Versão 6.2.0 — Fases cheias, pixo na parede, fitas e telas de objeto (dezembro de 2026)

### Fases e cutscenes (etapa 01)
- **Paredes piscando**: caçadas com uma ferramenta que acha duas faces no mesmo lugar, nas 11 pistas e nos cenários das cutscenes. A bateria reprova se voltar.
- Interior sem teto agora tem motivo à vista (telhado desabado, vigas, laje caída).
- **Objetos do lugar em toda parte**: no máximo 5% do chão andável fica longe de algo do tema, sem atrapalhar linha de skate.
- **Pista Velha menor**: 131 × 131 m, a menor das seis, com metas de estrelas medidas de novo.

### Pixo de verdade (etapa 02)
- O texto flutuante saiu: o pixo é **tinta projetada na parede**, com borda de spray, falha e escorrido, e o tijolo aparece por baixo.
- Letra de pixação paulistana, camadas (velho desbotado, atropelo, cinza da prefeitura), topo de prédio, uma **tag por skatista** e quatro turmas rivais.
- **Muro de taguear**: mini cutscene em que o skatista pixa a tag dele, traço por traço, com o jogo parado.
- Letreiros do mapa viraram placa, neon ou letra pintada, conforme o lugar.

### Manobras em fita (etapa 03)
- **Cada manobra e golpe tem um jeito próprio de ser conseguido**, um por vez: desafio, fita escondida, pista bônus, chefe ou conquista.
- Aviso **FITA NOVA** na hora; no fim da fase a fita passa na filmadora. A pausa e a estante mostram a próxima e quanto falta.
- **Efeito próprio** e desenho próprio no chão para cada uma, com teto de 8% do dano. **Domínio** bronze, prata e ouro, só visual.
- Conquistas passaram a dar peças do skate. Quem já tinha manobra continua com ela.

### Conquistas e Oficina (etapa 04)
- **Conquistas** é a cortiça da loja: 50 objetos 3D, um por conquista; o que falta é silhueta a giz com a conta riscada. A nova é pregada a martelada.
- **Oficina** é a bancada: oito peças de sucata, e o nível é parafuso apertado.

### Recordes (etapa 05)
- **Fliperama 3D** com tela de tubo: cinco páginas que trocam sozinhas ou pelo jogador, números que sobem, um desenho para cada número.
- As **tampinhas** passaram a ser guardadas nas três dificuldades.

### Fechamento (etapa 06)
- Saíram 60 ícones de pixel sem uso e o código que os desenhava.
- **Conquistas, Oficina e Recordes três vezes mais leves**: a loja atrás delas deixou de ser desenhada enquanto estão abertas.
- Enter com a fita nova ainda caindo não aperta mais o "Voltar ao mapa" que ficou atrás; no mapa, a fita espera a ponte terminar de abrir.
- Nenhum pixo atrás de cano, extintor ou outro objeto preso na parede.

## Versão 6.1.0 — Pontes, arena, teclas, madeira de verdade e metas novas (dezembro de 2026)

### Documentação para continuar em outro computador
- `documentacao/CONTEXTO_COMPLETO.md`, um arquivo com tudo o que o jogo tem, gerado dos dados; `decisoes_e_ideias.md`; e os pedidos originais do dono.
- A bateria de testes avisa quando o documento ficou velho.

### Câmera (etapa 07)
- A câmera não atravessa mais o chão quando o skatista sobe de repente (saindo da piscina, de rampa ou para um telhado).

### Shapes novos, raridades e efeitos (etapa 06)
- **25 shapes novos** que se reconhecem pela silhueta: porta de geladeira, tábua de passar, caixa de pizza, disco, aquário, TV, caixão, boca...
- **Cinco raridades**: Raro deixa rastro, Épico tem estampa que se mexe e um efeito, Lendário muda de forma no ar, Maldito reage ao combo.
- Épicos caem de chefe ou estão **escondidos** em duas fases; Lendários e Malditos vêm de **desafios**. A peça ganha cai girando na tela.
- **Lixa** é peça nova, só visual. Mais 3 trucks e 3 rodas, e **quatro conjuntos** (Fogo, Glub, Lata Velha e Barulho).
- **Garagem** com foto 3D de cada peça, filtros, dica do que falta e **VER EM AÇÃO** antes de comprar.
- O shape equipado aparece também nas cutscenes, com o skatista escolhido.

### Ficha do skatista (etapa 05)
- Folha de papel velho **pregada no tapume**, com a ponta de baixo balançando no vento. Trocar de skatista **arranca a folha** e a próxima assenta.
- Atributos em **parafusos** (cinco por linha, com meio parafuso). O forte de cada um vai na cor dele e o fraco, apagado.
- 13 dos 15 ícones redesenhados para se entender sem ler, com etiquetas SEMPRE, GOLPE ou MANOBRA e PODER.
- O objeto pendurado aparece inteiro e a tecla SHIFT ganhou margem.

### Dificuldade na porta e metas novas (etapa 04)
- A dificuldade saiu da seleção: agora são **três tábuas 3D que descem na porta da fase**, com objeto, o que muda e quanto paga. Dá para
  mudar a cada fase.
- O recorde de cada fase guarda a **dificuldade** em que foi feito.
- Diante da porta, o **tapume e o nome da ilha aparecem inteiros**.
- **Metas de estrelas medidas** com robôs de três níveis. Matar em massa e ficar no Sufoco rendem menos pontos; combo variado, mais.

### Madeira 3D de verdade (etapa 03)
- Botões, plaquinhas, placas, moldura e teclas são **objetos grossos em perspectiva**, com chanfro, ponta quebrada, prego saltado e sombra.
- A **letra é 3D**, pregada na tábua (texto pequeno ou comprido é pintado nela).
- O botão escolhido **gira de frente, vem para perto e balança no prego**, com a luz correndo pelas faces; apertado, afunda.
- O tapume do mapa, o da ficha e a mesa da pausa usam a mesma madeira.

### Teclas novas (etapa 02)
- **Q** (RB) derrapa e rola; **R** (R3) sobe e desce do skate; **Ctrl** (LT) só freia. Sem direção, a derrapada sai para a frente.
- Um toque dado um pouco antes da hora fica guardado. No controle, a Maldita é **segurar LB e apertar RB**.
- Quem já tinha trocado teclas mantém as escolhas. A tela de Controles mostra teclado e controle e aponta tecla repetida.

### Erros graves (etapa 01)
- **As pontes abrem**: a corrida vencida era trocada por uma nova quando se apertava Enter na loja. A loja agora abre em CONTINUAR e
  JOGAR pergunta antes de fechar uma corrida que está andando.
- **A vitória vale quando o chefe cai**: fase, estrelas e latinhas são gravadas na hora. O Sufoco paga só o que render a mais.
- **Ponte fechada diz o que falta**: "VENÇA PIZZARIA 24H".
- **Ninguém foge da arena**: ela escolhe um lugar com corrimãos inteiros, longe da borda do mapa; corrimão cortado acaba numa chapa de
  sucata e devolve o skatista para dentro; cerca mais alta, com parede invisível em cima. Zumbis de fora pulam a cerca.

## Versão 6.0.0 — Sucata, Glub Park e a história nova (dezembro de 2026)

### Revisão final (etapa 15)
- **Chefe com casca grossa**: combinações de Lendárias derrubavam um chefe final em 4 s; agora nenhuma leva menos de 27 s.
- **Nenhum golpe mata de vida cheia**: o máximo que um golpe tira é 70% da vida.
- **Papel em vez de painel preto**: fase concluída, fim de jogo, tutorial, Configurações, Conquistas, Oficina, Estatísticas e
  Garagem foram refeitos com o mesmo papel e a mesma madeira do resto.
- **A tecla certa em todo texto**: tutorial, dicas e avisos mostram a tecla que você configurou ou o botão do controle.
- **Tudo só com direções**: Garagem e "CERTEZA?" abriam sem nada escolhido e as listas não rolavam junto; corrigido e testado.
- Seu Zé varre o chão nos créditos (a vassoura ficava erguida).
- Saíram 384 arquivos sem uso (modelos, texturas e ícones), além de funções e sinais mortos.
- Ferramentas novas: 30 partidas com robô (`partidas.sh`), jornada do jogador novo (`jornada.sh`), salvamentos antigos
  (`jogador_antigo.sh`), pesagem das telas e busca de vazamento.

### A loja que muda e a turma (etapa 14)
- A loja tem **sete estados**: cada fase vencida deixa alguma coisa nela e nada volta ao normal. Tábua na porta, caixas de pizza,
  bancos do metrô, boias no teto, máscaras de gás e, no fim, a parede da vitrine caída com a cidade amanhecendo.
- A **rua** acompanha: carro batido, fenda que brilha, mascote murcho no poste, céu verde e, por último, vizinhos de volta.
- Os skatistas liberados **moram na loja**: Bode lixa um shape ou dorme no sofá de pneu, Rata desmonta rolamento, Tijolo carrega
  sempre a mesma caixa, Corre reclama da nota e Marrom cola cartaz ou afina a guitarra no palco.
- O **Seu Zé** cochila, varre o vidro, segura a caixa, põe máscara e serve café no fim.
- O cartaz do Pro envelhece junto: bigode, rasgo e alvo de dardo.
- `MalhaLowPoly` ficou cerca de 3 vezes mais rápida para caixas e o clima abre mais rápido: a loja cheia abre no mesmo tempo da vazia de antes.

### História nova (etapa 13)
- **Doze cutscenes refeitas do zero**: sete principais e cinco ligações que tocam depois da primeira vitória em cada fase.
- Motor novo por passos: a ação corre, a **fala espera o jogador**, a câmera se move e cada cutscene passa por vários lugares, com
  perseguição, luta, grind e manobra. A latinha está em todas.
- Pular agora é **segurar Esc por 1 s**; um toque só avisa.
- Três músicas novas (perseguição, show da Marrom e amanhecer), cinco cenários próprios e créditos com os moradores.
- **Rever cutscenes** mostra só as já vistas e toca tudo em sequência. Quem viu a história antiga vê a nova.

### Fases cheias e entrada da fase (etapa 12)
- As seis fases foram **preenchidas**: 4 linhas de combo com nome, 2 atalhos só para quem desliza, lugares para entrar, o triplo de
  coisas que quebram, acontecimentos, adereços próprios, cartazes da Glub e zumbis em situações. Nenhum ponto fica a mais de 3 s de
  uma manobra (no Marco Zero eram 10,6% do chão).
- Pista Velha e Marco Zero **encolheram**: de 200 para 172 e 175 m de lado.
- O painel da entrada saiu: agora é um **passeio de câmera de 3 s** e o nome é um objeto do lugar. As metas foram para a pausa.
- O portão do Sufoco só sobe em chão plano e longe de corrimão; o skatista larga sem árvore na frente.
- Desempenho igual ao de antes, com a lotação cheia: sombra só nos zumbis de perto, mini planeta redesenhado só quando muda.

### Mapa da cidade novo (etapa 11)
- A maquete virou um **mundo de ilhas** num mar de Glub Cola, para andar livre de skate, com ollie, grind e vãos; não dá para cair no mar.
- As ligações novas **se montam na frente do jogador**; ilha fechada fica apagada e cinza.
- A ficha da fase virou um **tapume** ao lado da porta: tampinhas, rosto do chefe, recorde riscado e a pista da saída secreta.
- Cinco **moradores** com falas que acompanham a história, zumbizinhos passeando, bate-bate e carros boiando.
- **Latinhas** pelas ilhas e **12 douradas** permanentes, que liberam o Shape Glub Premiado.
- Continuar volta ao ponto exato; Esc tem SALVAR E SAIR; segurar Tab (RB) mostra a cidade inteira.
- Corrigido: todas as fases mostravam "A PISTA VELHA" (`TituloPixo.texto` agora mede e redesenha sozinho).

### Pendências e ícone (etapa 01)
- Ícone novo: a cabeça do bode em pixel art, na janela e no `.exe` (`ferramentas/gerar_icone_do_jogo.py`).
- Testes de integração divididos em cenários que rodam em processos simultâneos (`ferramentas/qa/testes.sh`).

### Interface de sucata (etapa 02)
- Todos os botões viraram peças 3D de sucata (`Sucata3D`): tábua crua, tábua pintada de verde (ação principal) e placa de
  rua enferrujada (ação perigosa), com balanço no prego, som de madeira e o mesmo material em todos os estados.
- Teclas 3D de teclado velho em toda a interface; viram botões do controle assim que ele é usado e afundam quando apertadas.
- Guia de comandos da loja numa tábua que some depois do uso; opções **Reduzir efeitos** e **Avisos na tela**.

### HUD, avisos e rostos (etapa 03)
- Os avisos têm **tipo e lugar** (`Eventos.aviso`): perigo em placa no topo, manobra em adesivo ao lado do skatista, prêmio
  em papelão à direita, dica no rodapé, erro sem frase (o contador de combo racha). Nada mais no meio da tela.
- Teclas digitadas acompanham o skatista; a Manobra da Vez acende as teclas certas uma a uma e carimba ×3.
- **Rostos novos** no jogo inteiro: nariz, maçãs, arcada e queixo facetados, feitio próprio para cada skatista, 10 expressões.
- Retrato em moldura de tábua com quatro estágios de estrago, que a cura desfaz; vira para o lado do golpe, grita, sua.

### Movimento: derrapada e corrimão (etapa 04)
- **Ctrl no skate virou derrapada**: esquiva para o lado, para trás (meia-volta) e para a frente, no chão e no ar, com 2
  cargas, marca de roda no chão e desvio perfeito em câmera lenta. Curva mais fechada em baixa velocidade.
- **Corrimão refeito**: acelera, carrega e explode no pouso; o corpo pende e pede um toque para o lado contrário (saiu a barra
  com zona verde e o martelar do L); linhas entre trilhos, gemas e latinhas em cima deles e zumbi agarrado para pular.
- Melhorias novas: **Rastro de Borracha**, **Roda Reserva** e **Freada Brusca**.
- Chefes: todo ataque dá para desviar. A chuva de destroços caía antes do fim do aviso e o desabamento acendia fogo junto
  com o aviso; os dois foram corrigidos.

### Manobras: classes, Lendárias e Malditas (etapa 05)
- **Cada classe tem o seu efeito** ao aterrissar, da poeira à câmera lenta de vídeo de skate com nome em 3D e tela em xerox.
- **Lendárias misturam J e K** e saem **transformando** a manobra que já está no ar; as cinco têm sequência nova.
- **Classe 6, Maldita** (tecla H / RB): seis manobras com pose e efeito próprios, para combos de 10 ou mais; seis conquistas
  novas liberam uma para todos e uma para cada skatista.

### Animações, menu de fitas e filmadora (etapa 06)
- **Cada manobra tem a sua animação**, descrita em dado: pé que chuta, braços, ombros, altura do shape e curva do giro. O
  Frontside Shove-it agora gira para o outro lado; Hardflip e Impossible foram refeitos; os cinco grinds têm silhueta própria.
- **Rastro fino por família** atrás do shape e tom de som diferente para cada uma.
- **Menu de fitas**: a lista preta virou uma estante com uma fita VHS por movimento e ficha de até três linhas.
- **Filmadora**: a fita escolhida passa ao vivo na telinha, com o seu skatista, em velocidade normal e em câmera lenta.
- Todo número da interface usa vírgula.

### Glub Park (etapa 07)
- **Fase nova entre o Metrô e a Usina**: parque aquático da Glub Cola com piscinas secas ligadas, rio lento, palco, praça,
  parquinho e a torre dos tobogãs. O jogo passa a ter 6 fases; saves antigos são migrados sem prender ninguém.
- **Onda verde**: sirene, luzes e marca no chão; arrasta zumbis, empurra e pode ser **surfada**.
- **Trilhos curvos**: a borda dos tobogãs é grindável; a **Goela do Glubão** inteira abre a pista bônus **Tobogã Sem Fim**.
- Minichefe **O Salva-Vidas** e chefe **O Glubão**, inflável, que fura, sai voando e murcha (dano em dobro).
- Zumbis banhistas, cogumelo e jato de ralo que lançam, guarda-sol, quiosque, boia e vitrine de sorvete que quebram.

### Força, dificuldade e Sufoco (etapa 08)
- **Você sente que ficou mais forte**: +4% de dano por nível, Lixa Afiada +20% por carta, e **90 marcos**: toda melhoria e todo
  poder ganha efeito novo no nível 3 e no máximo. A onda cresce, esquenta, joga mais longe e o shape acende.
- **Subir de nível explode** e limpa os zumbis comuns em volta antes das cartas.
- **Três dificuldades** pichadas ao lado de DROPAR: Rolê, Quebrada e Deadline.
- **Ondas com respiro**: aperta, pico com horda, pausa para respirar; cada volta mais forte.
- **Sufoco refeito**: 3 minutos, baús cada vez melhores, portão para sair com tudo; cair custa metade das latinhas dele.
- Freio de Mão entrou em Trucks Soltos e Asa-Delta em Mola no Shape (corridas salvas são migradas).
- Antes e depois, com a montagem média (tabela inteira em `tabela_de_forca.md`):

| | Antes | Depois |
|---|---|---|
| Manobras fáceis para um comum: começo da Fase 1 | 3 | 3 |
| Meio da Fase 1 | 3 | 2 |
| Fim do Marco Zero | 12 | 1 |
| Segundos por chefe (fases 1 a 6) | 43 · 76 · 167 · 139 · 133 · 315 | 65 · 71 · 80 · 86 · 90 · 111 |

### Cartas e mochila (etapa 09)
- **Cartas de melhoria em 3D**: papelão (comum), chapa roxa (rara), tampa de bueiro com Glub (épica) e duas peças soldadas em chamas
  (fusão), cada uma com queda, som e efeito próprios. Nenhum texto vaza mais: espaços fixos e uma frase por carta.
- A escolhida é amassada e o ícone voa até o skatista; as outras quebram. O HUD some durante a escolha.
- **Mochila** (tecla I ou L3): tudo o que você pegou, em objetos 3D na calçada, com ficha, próximo marco, dica de fusão e os
  atributos somados. Os adesivos saíram da pausa.
- Corrigidos: cinto do poder do Tijolo (um disco de 2 m em volta do corpo) e latinhas da pochete flutuando em nível alto.

### Loja e seleção (etapa 10)
- **Loja arrumada**: sete pontos separados, na ordem da tela; a Oficina ganhou bancada própria, os recordes foram para um
  fliperama com o ranking de verdade e o dono cochila no balcão. Saíram o neon "VOLTE SEMPRE" e a moldura: agora é um foco de
  luz, o objeto se mexendo e o nome numa plaquinha.
- O **mouse** só troca a escolha quando anda de verdade, e o teclado segue de onde ele deixou.
- **Seleção sem cartas**: nomes pichados no chão, círculo de spray, quinze animações próprias (curta, completa e movimento
  exclusivo de cada skatista) e vizinhos que reagem. Compra em dois toques.
- **Ficha nova** num tapume, com uma cor só e pouco texto; Shift (LT) mostra tudo.
- Corrigido: o fogo do Desabamento e a poça tóxica continuavam agendados depois que o chefe saía de cena.

## Versão 5.0.0 — O caminho da latinha (dezembro de 2026)

### História e cutscenes
- **Glub Cola**, um refrigerante verde, é o fio da história: a abertura mostra o Bode na Pista Velha
  se despedindo da turma, pegando a mochila e o shape, achando uma latinha fechada no chão... e o
  primeiro zumbi. Cada lugar novo tem a sua cutscene (Pizzaria, Metrô, Usina, Marco Zero) e o fim do
  ciclo tem a cutscene final com os créditos.
- Cutscenes com os **bonecos 3D** no cenário de verdade da fase (rosto expressivo, poses, câmera),
  **falas em legenda de zine** com o nome em fita Dymo, narração e **quadros de página inteira**.
  Enter avança, Esc pula; tocam só na primeira vez e podem ser revistas no Esc da loja.
- **Primeiro JOGAR**: sem seleção nem mapa — abertura, pergunta "QUER APRENDER O BÁSICO?" e a Fase 1
  com o Bode. A seleção e o mapa aparecem depois da primeira morte ou da primeira fase vencida.

### Lugares novos (fases 2 a 5)
- Saíram Cidade Morta, Zona Industrial, Subterrâneo e Último Parque. Entraram **Pizzaria 24h**,
  **Metrô Linha Final**, **Usina Nuclear** e **Marco Zero**, cada uma montada por um construtor novo
  (`ConstrutorDeLugar`), com tamanho próprio, som ambiente, céu e luz, e zumbis vestidos do lugar.
- Mecânicas dos lugares: **fornos** que lançam o skatista, o **trem que não para** (aviso de luz e
  buzina; atropela zumbis), terceiro trilho, escadas rolantes, torre de resfriamento que é um bowl,
  cano inclinado comprido, prédio tombado e torre deitada para grind, a **cratera** como arena final.
- Chefes de antes, com adereços e **um ataque do lugar** (pizza giratória, trem fantasma, barris
  radioativos, desabamento). As pistas bônus pegam o visual do lugar mais perto no mapa.
- Salvamentos antigos migram as estrelas e a corrida salva para os ids novos.

### Mapa da cidade
- Marcos novos na maquete (pizzaria com a pizza gigante, vala do metrô com o trem, usina com vapor,
  cratera em chamas), carrinhos, postes, zumbizinhos e a lata gigante da Glub em cima da mesa.
- O skatista agora anda **em cima do skate**, com as rodas no chão e postura de skate (bombeando e
  inclinando nas curvas), em vez de flutuar. A ficha da parada não corta mais.

### Menu, telas e interface
- Abertura com um **bode 3D low-poly** girando (saiu a tela com o nome do jogo e da engine).
- Loja: volta a **visão geral** com o skatista; A/D acendem os objetos, uma faixa embaixo explica os
  comandos, sem o neon de Sair; **Esc** abre o menu de zine (Configurações, Controles, Cutscenes, Sair
  do jogo). Placas GARAGEM e CONQUISTAS; saiu o poste da frente da seleção e a placa da oficina;
  parede de shapes refeita.
- **Nomes em fita Dymo** na seleção de skatistas.
- **Botões com personalidade**: placa de lixa com parafusos (comuns) e adesivo com fita crepe (principais).
- **Pausa numa mesa 3D low-poly** (cara de PS1) com a bagunça de quem faz zine; a confirmação é um
  **post-it 3D** que cai na mesa.
- Lista de golpes: as categorias viraram **fitas VHS numa prateleira 3D** (a escolhida sai da pilha).
- Garagem: o shape aparece primeiro **por baixo** (a estampa muda na hora), lista de peças e EQUIPAR
  sem cortes, saíram os botões de vista.
- HUD: as manobras não passam mais por trás do painel de vida; retrato mais de frente.
- **Rostos** dos bonecos refeitos: olhos maiores com íris e brilho, sobrancelha grossa, queixo redondo.

## Versão 4.0.1 — A loja sem letreiro de menu (dezembro de 2026)

- **Menu principal só com o 3D**: saíram o título, os botões, a faixa de latinhas/estrelas/recorde e a
  versão. **A/D** (ou setas/analógico) levam a câmera de objeto em objeto na loja, dando a volta; **Enter**
  entra; **Esc** vai até o neon de Sair; o mouse continua clicando direto nos objetos.
- **Continuar** agora é o seu skatista parado na loja (só aparece na volta com corrida salva); o nome
  dele mostra a parada do mapa e o ciclo.
- O nome do objeto em foco flutua com o mesmo tamanho na tela, fora das placas (MURAL DA FAMA, SHAPES).
- Correção: o objeto que passa sob o cursor parado enquanto a câmera anda não rouba mais o foco.
- Testes: navegação por A/D, volta completa, Esc, Enter e a tela sem texto nem botões.

## Versão 4.0.0 — A cidade inteira (dezembro de 2026)

### Modelos novos
- **Bonecos geométricos** (`CorpoGeometrico` + `boneco.gdshader`): humanos organizados e simétricos,
  cabeça grande e facetada, roupas de skate dos anos 2000; **zumbis assimétricos** (pescoço torto,
  mandíbula deslocada, braços diferentes, corcunda, roupa rasgada, feridas) e dessaturados. Uma malha
  com pele por personagem (mesmo custo nas hordas). Saíram `humanoide.gdshader` e os acessórios avulsos.

### Correções de HUD e interface
- Lo-fi **desligado por padrão** (arquivos antigos migram) e desligar o lo-fi não some mais com o mundo.
- O aviso de interação some assim que você usa o objeto; a sequência digitada fica à direita, sob as
  latinhas; caveira 3D no contador de abates; texto de botão pressionado não fica mais preto.
- "Respiração de Combo" com o nome em uma linha na Oficina; pinos dos interativos no mini planeta.

### Jogabilidade
- **Rolamento** com Ctrl a pé (esquiva invencível).
- **Famílias de manobra** com papéis diferentes (flip certeiro, giro vendaval, pegada atordoa, grind em
  linha, manual de fôlego) e a **Manobra da Vez** pichada nos muros (×3 pontos, ×1,5 dano).
- **Grind mais difícil**: zona verde no medidor, corrimãos enferrujados (martele o Grind) e tortos.
- **Pontos do mundo** diferentes por fase: lançadores, destrutíveis, gaps, fios de grind (elétricos no
  Subterrâneo), máquina de refri, cofre, esconderijo, sobrevivente e o Sucateiro.
- **Poderes**: 11 de rua, 5 exclusivos e 5 fusões, com peças no personagem e no skate; melhorias com
  tema por fase. Zumbis soltam **cura** e, às vezes, uma **fita misteriosa** (escolha de melhoria).
- **Motivo para cada skatista**: passiva (Teimosia, Entrega Expressa, Pogo, Variedade, Muralha),
  movimento exclusivo, poder exclusivo e conquistas que liberam shapes próprios.
- **Chefes**: cutscene curta de apresentação (zoom e provocação) e **arena de sucata** que fecha em
  volta do chefe final.

### Mapa da cidade e pistas bônus
- Depois de JOGAR, a corrida passa por uma **maquete 3D da cidade** com caminhos pintados de spray,
  bifurcações e **saídas secretas** (amanhecer na Pista Velha, 3 estrelas na Cidade Morta, combo de 20 no
  Subterrâneo).
- **Pistas bônus** curtas, sem horda: Corrimão Sem Fim e Trilho Energizado (só grind), Show de Manobras
  (só pontos) e a Revanche do Rei.

### Menus com personalidade
- **Menu principal = loja de skate 3D à noite**: porta, parede de shapes, cortiça, balcão, caderno, TV de
  tubo e neon são as opções (clicáveis); a câmera vai até cada objeto.
- **Seleção de skatista na calçada, sob o poste**: a câmera desliza até o escolhido, que manda uma
  manobra; bloqueados como silhueta de xerox; ficha de zine com passiva, movimento e poder exclusivos.
- **Pausa = página de zine xerocada** com relatório da corrida, melhorias como adesivos, dica do zine e
  confirmação em post-it.
- **Ícones trash**: moldura de material por categoria (lixa, chapa enferrujada, papelão com silver tape,
  faixa zebrada, spray escorrido, caixote, ouro, trilho, concreto, xerox), sujeira e escorridos; ícones
  novos para os 21 poderes/fusões e as 10 conquistas de personagem.

### Testes
- 57 testes, 1.808 verificações: mapa (dados, caminhos, ciclo, salvamento), pistas bônus (grind,
  manobras, revanche), poderes e passivas, loja do menu, fila da seleção, página de pausa, rolamento,
  aviso de interação, lo-fi padrão e ícones de todas as melhorias e conquistas.

## Versão 3.0.0 — Night Shift sem terror (dezembro de 2026)

Estética lo-fi noturna inspirada em jogos de câmera baixa resolução — sem ser jogo de terror — e
identidade visual zine punk / xerox.

### Fases pelo relógio
- Toda fase começa no **fim de tarde** e escurece com o tempo (6 a 10 min): minichefe de **noite**
  (55% do relógio), chefe final de **madrugada**. A Ameaça e o Rádio Pirata saíram.
- **Sufoco** depois do chefe: 5 min muito difíceis até o amanhecer; quanto mais se aguenta, mais
  latinhas (0,6/s) e baús (um por minuto). Cair no sufoco não encerra a corrida.
- Estrelas por **metas de pontos** feitas na fase.

### Visual e som lo-fi
- Céu que segue o relógio, mundo escuro com bolsões de luz (postes, vitrines, fogo, luz do skatista).
- Filtro lo-fi forte mas jogável (~480×270, pontilhado, grão, vértices soltos, texturas tortas) com o
  HUD nítido por cima; som lo-fi opcional no Master.
- Animações de remada (o pé encosta no chão) e de freio (pé de trás em cima do tail) refeitas com IK.

### Identidade zine punk
- Paleta preto / concreto / verde ácido / vermelho / papel envelhecido. Fonte original **Rua Bode**
  (pincel anguloso) + Anton, Rubik Dirt e Barlow (OFL). Ícones em pixel art com moldura colorida para
  melhorias, oficina, conquistas, moeda e estatísticas.
- A moeda **parafusos** virou **latinhas** (salvamentos antigos são convertidos sozinhos); latinha 3D
  amassada no chão e no HUD.
- Botão de ação principal verde ácido com letra preta em todas as telas.

### HUD novo, em componentes
- Mini planeta 3D com o bairro (gira com o jogador no centro, marcadores de zumbis, elites, chefes e
  pontos de interesse), barra de tempo, nível e XP, contadores de abates e latinhas com "+N", painel
  de manobras e combo com os valores reais, retrato 3D do skatista com expressões e vida, rodapé com
  as teclas configuradas (clicáveis).

### Morte
- Cena de morte: câmera lenta, rosto com olhos em X, mundo congelado e som abafado, câmera até o rosto,
  pausa e corte para preto.
- Tela **"SE FERROU!"** com frase sorteada, seis estatísticas da partida, mini planeta congelado e
  JOGAR NOVAMENTE / VOLTAR AO MENU.

### Exportação
- Executável final gerado com os modelos de exportação oficiais da 4.8 (release).

## Versão 2.0.0 — reformulação (dezembro de 2026)

Reformulação a partir do retorno de quem jogou a 1.0: combos desbloqueáveis, luta a pé de verdade,
tutorial, cenário e mapa maiores e mais interessantes, mais zumbis diferentes, personagens detalhados
e interface com identidade de pixação.

### A — Modelos e animações
- Corpos-base CC0 (Quaternius) no lugar dos bonecos quadrados, com roupas, estampas, tatuagens e
  zumbificação pintadas pelo shader `humanoide.gdshader`; acessórios low-poly presos aos ossos.
- Clipes da *Universal Animation Library* (CC0) convertidos por `ferramentas/importar_animacoes.gd`;
  poses procedurais por cima (`PoseProcedural`, um `SkeletonModifier3D`).
- Zumbis com várias aparências por tipo (`AparenciaDeZumbis`), biblioteca de animação "leve" e LOD;
  chefes humanoides com adereços.

### B — Cinco skatistas
- Bode, Rata, Tijolo, **Corre** (entregador, muito rápido) e **Marrom** (punk tatuada, forte na mão),
  cada um com atributos, porte e animações próprios. Os bloqueados aparecem na seleção e são liberados
  por conquista ou comprados com latinhas.

### C — Menu principal
- Oficina e Estatísticas abriam no canto superior esquerdo; agora são painéis centralizados.

### D — Bairro de 200 × 200 m e viatura
- `ConstrutorDeBairro`: 3 × 3 quarteirões com 13 tipos de zona (skatepark com bowl, half-pipe, telhados
  com pontes, obras, metrô a céu aberto...), peças CC0 da Kenney em MultiMesh, atlas de texturas
  original em triplanar, geometria em blocos e orçamento de luzes.
- Avenida de perímetro proibida: viatura em ronda, aviso com contagem de 5 s e atropelo.

### E — Conquistas e luta a pé
- 28 conquistas permanentes liberam manobras, golpes, personagens e latinhas; o jogador começa só
  com o Ollie, o 50-50 e o Soco (ex.: 50 abates liberam o Kickflip).
- `LutaAPe`: 11 golpes no estilo jogo de luta (buffer, sequências, encadeamento, HITS).

### F — Interface com pixação
- Fonte original **Pixo Bode**, fontes OFL de grafite/spray, botões e painéis como adesivos, barras de
  spray, selos; HUD, tela de nível (cartas com fichas de efeito em vez de texto), lista de golpes no
  estilo jogo de luta, menus, Oficina, Estatísticas, Conquistas, fase concluída e game over.

### G — Tutorial
- 8 passos com cartão no HUD, segura as hordas e pode ser pulado (Backspace).

### H — Garagem
- A vitrine mostra só a peça escolhida (shape sozinho, truck, roda e rolamento detalhados), girando
  sozinha ou com o mouse/analógico, com zoom, vistas prontas e o botão MONTADO.

### I — Grind e queda
- Encaixe automático ao cair em cima do corrimão (opção), indicador do trilho mais próximo, carência no
  equilíbrio e barra acima da cabeça.
- Queda nova: mergulho e rolamento, o shape voa, quica e volta; HUD reorganizado para não sobrepor.

### J — Distribuição dos zumbis
- Estado VAGANDO na IA: parte dos zumbis fica espalhada pelo bairro e só persegue ao perceber o jogador
  (distância, barulho do skate rápido, dano ou aviso de um vizinho); quem fica para trás desiste.
- Lotação por fase (≈42 vivos na Fase 1, ≈71 na Fase 5, na qualidade média), perseguidores em grupinhos
  fora da visão da câmera, hordas limitadas e reciclagem do vagante mais distante.
- `gerar_dados.py` passou a reproduzir a iluminação ajustada das fases (antes sobrescrevia os `.tres`).

### K — Visual das melhorias
- Cada uma das 28 melhorias ganhou uma peça no corpo ou no skate que cresce e brilha com o nível; pulso
  de cor ao escolher; aura e faíscas com muitas melhorias.
- Correção: as rodas do skate do jogo estavam deslocadas 5 cm para um lado.

### L — Documentação e testes
- README, `documentacao/` e READMEs de `recursos/` atualizados (créditos CC0/OFL).
- 38 testes, 949 verificações (conquistas, tutorial, viatura, grind automático, distribuição de
  zumbis, visual das melhorias e garagem cobertos na integração).

### Exportação
- Preset "Windows Desktop" (`export_presets.cfg`) e pasta `executavel/` com o jogo pronto para
  abrir com dois cliques (pacote `.pck` + lançador do Godot 4.8). Os `.cfg` de `configuracoes/`
  entram no pacote por filtro, já que não são recursos.

## Versão 1.0.0 — dezembro de 2026

Primeira versão jogável completa, desenvolvida de forma incremental a partir de uma pasta vazia.

### Etapa 1 — Estrutura e dados
- Estrutura de pastas `bode/` conforme a especificação; `project.godot` com 6 autoloads, mapa de
  entradas, física Jolt, viewport 1280×720.
- Classes de dados (`Resource`) para manobras, combos, inimigos, chefes, melhorias, melhorias
  permanentes, componentes, montagens de skate, fases e personagens.
- `ferramentas/gerar_dados.py` gera todos os `.tres` (31 manobras, 8 combos, 6 inimigos, 9 chefes,
  28 melhorias, 15 desbloqueios, 19 peças, 5 fases, 3 personagens).
- Balanceamento central em `configuracoes/balanceamento/balanceamento.tres`.

### Etapa 2 — Visual procedural PS1
- Shader `ps1.gdshader` (vértices presos à grade, granulado), malhas low-poly com cor por vértice,
  rig procedural de juntas, construtores do skatista (3 personagens), zumbis (6 tipos + elite),
  chefes (9) e skate (peças e estampas em pixel art).
- Céu procedural, clima (pôr do sol, nublado, chuva com relâmpagos, neblina, noite) e filtro retrô.

### Etapa 3 — Jogador e skate
- Física do skate (momento, remada, curva, aderência/derrapagem, rampas, fakie, ar, aterrissagem,
  grind, manual, equilíbrio, queda), movimentação a pé, câmera com colisão e tremor.
- Animações procedurais de todos os estados, com rotação do shape por manobra.

### Etapa 4 — Manobras e combate
- Reconhecimento de sequências com janela de tempo, combos com multiplicador e combos especiais.
- Fórmula de dano (classe, combo, transição, repetição, críticos, melhorias), ondas de impacto,
  dano contínuo de grind/manual, habilidades especiais.

### Etapa 5 — Inimigos, chefes e fases
- Gerenciador de inimigos com pool, navegação, separação e projéteis; IA com preparação de golpe.
- Chefes com máquina de estados, biblioteca de 12 ataques telegrafados e segunda fase.
- Cinco pistas construídas por código, objetos interativos, perigos, sistema de ondas e hordas,
  dificuldade progressiva, Ameaça, estrelas por tempo e tutorial da Fase 1.

### Etapa 6 — Progressão, interface e áudio
- XP, níveis, melhorias com rerrolagem e baús, pontuação com Multiplicador de Rua e ranking.
- Salvamento, Oficina, Garagem com vitrine 3D, comparação de peças e perfil do skate.
- HUD completo com minimapa, menus (principal, pausa, configurações com redefinição de teclas),
  telas de melhoria, fase concluída e fim de jogo. Tema visual próprio com fontes do sistema.
- `ferramentas/gerar_audio.py`: sintetizador em Python puro para 7 músicas e 32 efeitos originais;
  música dinâmica (exploração, tensão, horda, chefe, vitória, derrota).

### Etapa 7 — Testes e correções
- Executor de testes que carrega todos os recursos do projeto, 6 suítes unitárias e uma partida
  simulada completa (movimento, manobra, nível, chefe, fase concluída, morte, horda, todas as fases,
  menus).
- Correções encontradas pelos testes e pela verificação visual:
  - inferência de tipos do GDScript (`minf`/`maxf`, tipos explícitos);
  - sinais conectados antes de o nó pai estar pronto (uso de `get_node` para irmãos);
  - eixo não normalizado em `Vector3.slerp` com vetores quase paralelos (`slerp_seguro`);
  - custo de física com hordas grandes (LOD de física por distância: de 12,9 ms para ~5 ms com 110+ zumbis);
  - instabilidade de filtros no sintetizador de áudio (sons saturados);
  - malha de navegação com raio/altura de agente incompatíveis com a célula.

### Etapa 8 — Revisão visual e polimento
- Captura de telas de todas as fases e menus em 1280×720 e correções a partir delas:
  - pontilhado do filtro retrô com pixel inteiro (removia faixas onduladas no chão);
  - listras de sombra com sol rasante (elevação mínima e bias da sombra);
  - paleta mais escura e contrastada; luz ambiente compensada em chuva/noite e no Subterrâneo
    (mais luzes fluorescentes e de emergência);
  - grafite "PISTA VELHA" num muro em vez de flutuar sobre a pista;
  - menu principal e Garagem reorganizados para caber em 720p sem sobreposição;
  - botão "Controles e manobras" da pausa não abria (referência de nó por nome automático);
  - tela de fase concluída abria junto com a escolha de melhoria — agora espera a escolha terminar;
  - "novo recorde" deixou de aparecer com pontuação zero;
  - 4 s de carência sem zumbis no início de cada fase; cuspidores e mutantes das fases 4 e 5 liberados após alguns segundos;
  - música e som ambiente liberados ao sair (sem recursos de áudio presos);
  - "Continuar" não funcionava se o jogador saísse para o menu durante a primeira fase de uma corrida
    nova — agora toda fase grava o ponto de retomada ao começar;
  - sair pelo botão SAIR ou fechando a janela agora grava o progresso e libera o áudio antes de encerrar;
  - novos testes automáticos para os menus (pausa, configurações, seleção, Oficina, Estatísticas, Garagem) e para o checkpoint.
- Documentação completa em português (README e `documentacao/`).

## Pendências conhecidas e ideias futuras

- Balanceamento fino depende de horas de jogo real (taxas de surgimento, vida dos chefes nos ciclos 2+).
- Referências de dano do documento de design, somando as manobras do combo (sem melhorias):
  Fácil = **10** (igual), Média → Média = **52** (referência 50), Fácil → Média = **38** (referência 25).
  A última ficou acima de propósito: com a mesma fórmula, baixar Fácil → Média para 25 deixaria uma
  Média encadeada mais fraca que uma Média isolada. Ajustável em `balanceamento.tres`
  (`dano_por_classe`, `crescimento_combo`, `fator_transicao`).
- Exportação: não há `export_presets.cfg` versionado (configurar no editor, ver `instalacao.md`).
- Ideias: placar online, modo desafio diário, mais pistas e editor de pistas.
