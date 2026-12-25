# PROGRESSO da v6.3

O pedido inteiro está em `PEDIDO.md`, nesta pasta. Tarefa sem `x` não está pronta.

## Onde parei

As 12 etapas estão prontas na versão 6.3.0, com commit local no ramo `v6.3`. Falta o dono jogar.

## Tarefas

### [x] 01 — Conferir a 6.2 e corrigir erros
- [x] A. Comparar 6.2 com v6.1.0 e completar documentação
- [x] B. Manobra liberada funciona na hora (teste com teclas, inclusive Maldita)
- [x] C. Grind das cutscenes no trilho de verdade
- [x] D. Braços sumindo nas cutscenes
- [x] E. Números velhos em sistemas.md, com trava na bateria

### [x] 02 — Melhorias, passagem de fase e manobra liberada
- [x] A. Chuva de cartas
- [x] B. O que vai na mochila
- [x] C. Manobra liberada

### [x] 03 — Vídeo
- [x] Três estilos (Lo-fi, PS1, Bonito)
- [x] Opções separadas e predefinições
- [x] Quantidade de zumbis igual para todos
- [x] Tela, detectar, "FICOU BOM?", migração

### [x] 04 — Música
- [x] 1. Quatro etapas por fase
- [x] 2. Minichefe e chefes
- [x] 3. Sufoco
- [x] 4. Relógio de batida
- [x] 5. Camadas, tamanho e amostras

### [x] 05 — Sufoco
- [x] Três atos
- [x] Vermelho crescente
- [x] Prêmio
- [x] Alvo medido (na etapa 12, com a curva final)

### [x] 06 — Zumbis bizarros
- [x] Seis tipos e roupas do lugar
- [x] Movimento, olho, gosma e mortes
- [x] Vozes
- [x] Loja, mapa, cutscenes, estúdio e trilho

### [x] 07 — Chefes com formas
- [x] Lista de formas e troca
- [x] Seis chefes
- [x] Minichefes
- [x] Perigo da arena e luta justa

### [x] 08 — Rata, Tijolo, Corre e Marrom
- [x] Proporções por dado (`aparencia.proporcoes` → `ProporcoesDoCorpo`; `aparencia.jeito` → `JeitoDoCorpo`)
- [x] Quatro corpos (`TralhaDosSkatistas`, `TampaDaBag`)
- [x] Tudo que muda junto: seleção, silhueta, ficha, retratos e 10 expressões, loja, morte, filmadora, cutscenes, Malditas e melhorias presas ao corpo

### [x] 09 — Fominha
- [x] Corpo, atributos e passiva No Ritmo
- [x] Pião 540, Piões e Só Mais Uma
- [x] Desbloqueio, shapes e história
- [x] Nada mais supõe cinco skatistas

### [x] 10 — Trucks, rodas e partículas
- [x] Dez trucks e dez rodas
- [x] Forma das 14 atuais
- [x] Partículas por raridade

### [x] 11 — Cutscenes
- [x] Sete principais
- [x] Cinco ligações
- [x] VERSÃO NOVA em rever

### [x] 12 — Balanceamento e fechamento
- [x] 1. Força
- [x] 2. Metas de estrelas e Sufoco
- [x] 3. Revisão
- [x] 4. Documentação, 6.3.0, exportação e commit

## Decisões tomadas

### Etapa 01
- **6.2 × 6.1.0, o que mudou e o que ficou velho no pedido**: 776 arquivos. Manobra virou **fita** (`Salvamento.ganhar_fita()` → `Eventos.fita_nova`), não vem mais
  de `conquista_obtida`; a lista de disponíveis já é refeita na hora (item B conferido com teclas de verdade, inclusive Maldita no meio de um Kickflip).
  O aviso FITA NOVA e a filmadora no fim da fase já existem (etapa 02-C completa o que falta). Pista Velha encolheu para 131 m: o corrimão da intro
  fica em z = 9,91, não 12,9. O salvamento está na versão 9. Conquistas, Oficina e Recordes são telas 3D. `historico.md` e `decisoes_e_ideias.md` já falavam da 6.2.
- **Grind das cutscenes**: `grinda(quem, manobra, trilho perto de, duração)` acha o `Trilho` de verdade do lugar e leva o ator por ele.
- **Braços sumindo, causa**: a grossura da manga entrava no tronco (até 26 cm em `varre` e `puxa`), as mãos de seis poses giravam para dentro com o sinal
  trocado, e a manga tinha a mesma cor da camisa. Correção na origem: `GuardaDosBracos` (só nas cutscenes, a pose da partida não muda), sinais das
  poses e manga 12% mais escura.
- **Objetos na mão**: guitarra presa na correia, na frente da barriga (subia até a boca); bandeja e pizza sempre niveladas; papel de pé e do tamanho da mão.
- **Câmera**: não atravessa mais a parede da cozinha nem o carro caído do Dia Seguinte.
- **Fica para a etapa 11** (as doze cutscenes são refeitas lá): vassoura do zelador em pé quando ele cai.
- **Números da documentação**: `ferramentas/numeros_da_documentacao.py` escreve vida dos chefes, metas e totais; a bateria reprova se ficarem velhos.
- **Base da 6.2**: medida numa cópia, com 4 processos de cada vez. Quatro cenários falharam (`cartas_de_verdade`, `desempenho`, `efeitos_de_manobra`, `mochila`), com a máquina cheia.

### Etapa 02
- **Etiquetas de melhoria sozinha** ficam na direita, acima do rodapé (o canto do retrato já é cheio), até 4 e por 2,6 s.
- **Duas telas seguidas** contam só as que vieram de nível; baú, fita, prêmio de bônus e baú do Sufoco não gastam a conta.
- **Fusão na mochila** leva as metades inteiras escondidas: os poderes leem o nível delas para funcionar.
- **Escolha pendente** reabre no mapa (fechar o jogo, SALVAR E SAIR ou corrida antiga). Sem melhoria nenhuma, não abre tela.
- **Qualquer botão** fecha a fita depois de 0,5 s; Esc ou Start pula todas. O aviso MANOBRA NOVA usa o lugar do aviso de perigo, no alto.
- **Salvamento versão 10**, a única subida da 6.3: o que as outras etapas guardarem entra nela.

### Etapa 03
- **Trocar de estilo** troca o código dos shaders compartilhados: todos os materiais mudam juntos, sem recarregar a fase.
- **PS1 idêntico**: a mesma cena parada, na 6.2 e agora, só difere na manga (12% mais escura desde a etapa 01, até 8 de 255 por ponto).
- **Média** é exatamente o visual de antes; o antisserrilhado só entra na Ultra. Tela cheia antiga virou "Sem borda".
- **Quantidade de zumbis**: teto único de 110 no balanceamento. Saiu também o alcance da IA, que mudava com a qualidade.
- **Detectar** mede a placa e o processador numa rua cheia fora da tela; se nem a Baixa couber em 60 FPS, diz isso e baixa a escala do 3D para 75%.
- **Fitas e peças novas** não abrem mais por cima das configurações do menu.

### Etapa 04
- **Camadas por etapa**: base e riff são da fase; bateria e horda são divididas pelas fases da mesma família. Total de 38 MB antes da compressão do Godot.
- **Volume medido sem os graves** (acima de 160 Hz), que enchem o medidor e quase não se ouvem: no máximo 0,4 dB entre etapas da mesma fase.
- **Câmera lenta**: a música não desacelera, então o relógio também não; `distancia_da_batida` é em segundos de verdade.
- **Pausa**: a música continua tocando, como antes, mas o relógio congela e não emite batida.
- **Pista bônus** usa a trilha do lugar mais perto e passa pelas quatro etapas no tempo dela.
- As faixas antigas `exploracao`, `tensao` e `chefe` ficaram para as cutscenes; `horda` não é mais usada na partida.
- **Não dá para eu ouvir**: conferi por medida (volume, emenda, silêncio, compasso). As passagens para ouvir estão em `documentacao/amostras/`.

### Etapa 05
- **Dano da fase pela metade no Sufoco**: nas últimas fases, dois golpes acabavam com o robô bom em 7 s.
- **Velocidade**: o teto é 93% do cruzeiro do skate. As cartas do amanhecer esperam a luz limpar.

### Etapa 06
- **Poses assadas em clipes**: o movimento novo é calculado uma vez e vira animação comum, para a horda de 120 custar o mesmo.
- **Ataque e morte sem grito**: os dois sons antigos saíram da luta; tudo passa pelas quatro caixas de voz.
- **Meio segundo de espanto** só vale quando o zumbi percebe; quem já nasce perseguindo não para.

### Etapa 07
- **Troca pausa a árvore inteira**, como o muro de pichar: é o jeito de combo, corrimão, carga e pulo voltarem intactos sem congelar cada sistema. Com o skatista
  caído pelo chão ou preso a cena acontece igual; morto, troca sem cena.
- **O que passa do limite se perde** em vez de sobrar para a forma seguinte: assim nenhum golpe pula forma, e a casca grossa continua valendo.
- **A colisão fica igual em todas as formas** (regra 5): só o desenho cresce ou encolhe.
- **Minichefe sem perigo da arena**: ele luta no meio da fase, sem cerca. Cada forma dele tem ao menos um golpe que se responde pelo ar.
- **Encher do Glubão** parava de puxar perto demais e o skatista encostava nele: agora o puxão freia antes. **Barrigada, jato e nado** passam por baixo de quem está no ar.
- **"Desviar sem derrapada"** foi medido assim: parado no pior ponto e andando ou pulando; se não der, passando ali de skate a 8 m/s. Os 32 golpes que ferem têm saída.
- **Dano por forma** 1 / 1,15 / 1,22: a dificuldade vem dos golpes novos, não do número.
- **Robô das partidas** aprendeu a dispensar a tela da manobra nova; era o que travava as seis partidas na bateria da etapa 02. E subir de nível duas vezes em 3 s agora
  protege até as cartas mesmo sem a segunda explosão.

### Etapa 08
- **Proporção é um mapa por osso**, não um corpo novo: o boneco continua desenhado nas medidas-padrão e `ProporcoesDoCorpo` leva cada vértice, o repouso do esqueleto e a pele para o corpo de verdade. A altura geral continua sendo `escala`. Nenhum `if` por personagem.
- **Vestido × carregado**: joelheira, colete e pulseira engrossam com o corpo (`anexo(osso, true)`); shape nas costas e coisa na mão, não.
- **Bag do Corre**: marca inventada "JÁ VAI". A tampa abre para trás, longe das costas dele, no poder, na Entrega 540 e na Entrega Final.
- **Marrom**: as tatuagens são três X, um raio de traço simples e um shape com rodinhas; nada que lembre grafismo de povo. O objeto da ficha virou uma palheta (era baqueta, e ela é guitarrista). A descrição conta o apelido.
- **Rata** ficou com `parado` (estava em `parado_conversando`), porque o jeito agachado é que dá a cara dela.
- Colisão, alcance e câmera não mudaram.

### Etapa 09
- **Sequências**: Pião 540 = ↓ ↑ Giro e Só Mais Uma = ↓ ↑ Flip ← Giro Maldita, como no pedido; nenhuma colide com a 6.2.
- **Ajuste de duração** só empurra a manobra para a batida mais perto, até 8%. A janela é a mesma em qualquer música.
- **Círculo no chão** aparece sempre que ele está em jogo, no chão ou no ar. Não pisca, então não muda com "Reduzir efeitos"; o balanço do corpo cai pela metade.
- **Contorno** é uma segunda malha virada do avesso, só nele: os outros cinco não pagam nada.
- **Morte**: a câmera para a 2,5 m e mostra ele sentado, em vez de colar no rosto.
- **Conquistas novas**: Não Larga a Pista, No Compasso, Dono do Recreio e A Mãe Já Chamou. A cortiça só tem 15 casas por quadro, então os skatistas viraram dois quadros.
- **Mapa**: liberado, ele muda de conversa; escolhido, some da ilha (é ele que está andando).
- **Cor da fala, tom da voz e shape de cutscene** foram para os dados do personagem.

### Etapa 10
- **Queda de chefe**: Mandíbula com a Mãe do Metrô e Hélice de Ventilador com a Prensa. Mola de Colchão e Globo de Festa ficaram na loja.
- **As peças antigas não ganharam efeito de luta**, mesmo as épicas de fogo: quem já usa não vê o skate mudar de força.
- **Efeito com recarga própria e orçamento único**: três peças épicas agem mais vezes, mas não causam mais que uma.
- **Pistas bônus vencidas antes da 6.3 contam** para o Glub Efervescente: dá para saber pelas fitas que elas deram.
- **O Olho na Garagem encara quem está olhando para ele**; na partida, o zumbi mais perto.

### Etapa 11
- **A latinha não passa pela esteira da usina**: a lata que a câmera segue é da fábrica; a do Bode continua fechada e com ele.
- **O tempo-alvo é teto, com folga de 8%** para quem lê devagar; a abertura ficou em 47,6 s e as outras abaixo do alvo.
- **VERSÃO NOVA vale para as doze** e some ao rever; quem assiste pela primeira vez não vê o selo.
- **Placa de desafio da partida (cofre) some nas cutscenes.**

### Etapa 12
- **Preços ficam**: a renda foi conferida depois da força nova e não pediu mudança.
- **Robôs que morrem**: a chance de escapar cai com cada zumbi a menos de 3 m. Sem isso o robô atravessava horda fechada como se estivesse sozinho.
- **A cura rareia no Sufoco**: engordar zumbi quase não mudava quem aguentava, porque a cura segurava. Agora ela rende menos a cada ato, conforme a dificuldade.
- **O dano da fase pesa 20% no Sufoco** (era metade, etapa 05): no Deadline, Glub Park e Usina davam 0 amanhecer em 20 partidas do robô bom.
- **Curva do Sufoco antes das metas**: metade dos pontos do robô bom vem do Sufoco, então as metas foram medidas com a curva final.
- **Metas de estrelas** desceram nas últimas fases, porque ninguém chega mais nelas com a força da corrida inteira. As três primeiras de 3 estrelas ficaram quase iguais
  (o robô bom faz pontos parecidos nelas) e baixas o bastante para o Metrô ser possível no Rolê.
- **Corre mais fraco**: estava 22% acima da média; ímã de +50% para +20% e item extra de 15% para 6%. Medido de novo: +12%.
- **Casca grossa em 110 s**: deixa a combinação mais forte acima de 35 s sem encostar na montagem média.
- **XP do tutorial fica guardada** até ele acabar, para as cartas não abrirem por cima da explicação.
- **Câmera de chefe** procura um lugar limpo em volta em vez de um ponto fixo.
- **Volta 20 vezes** virou teste da bateria (`_fases_sem_sobra`), com menos voltas, para não deixá-la lenta.

## Travado

Nada.

## Resultado dos testes por etapa

Cada etapa de 01 a 11 foi para o commit com os testes dela passando. No fechamento (25/12/2026), bateria completa numa cópia congelada:

- 328 testes, 53.194 verificações, 159 processos. Duas falhas, do mesmo motivo: a ficha do Corre passou a mostrar velocidade como ponto forte (era coleta), por causa do
  corte no ímã. A resposta esperada do teste foi atualizada e o cenário rodou de novo sem falha.
- Desempenho contra a 6.2 na mesma máquina e na mesma janela: média igual (−0,1%); pior fase, −1,5%.
- Medições: Sufoco, vitórias, metas de estrelas e skatistas em `sistemas.md`, `tabela_de_forca.md` e `tabela_de_pontos.md`.
- Item por item do pedido: `CONFERENCIA.md`.

## O que ainda é frágil

- 3 estrelas do Metrô no Rolê: 1 em 20 partidas do robô bom.
- A meta de 3 estrelas depende de um desconto do robô calculado com só duas partidas do dono.
- Usina e Marco Zero, no robô médio: 38 e 44% de vitórias (o alvo era cair até 35 a 50%).
- A trilha foi conferida por medida, não de ouvido. `horda.wav` ficou no projeto sem uso.
