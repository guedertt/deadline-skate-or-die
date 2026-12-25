# Prompt de contexto para outra IA

Texto pronto para colar numa outra IA (ChatGPT, Gemini, outro Claude...) que vá ajudar no jogo.
Ele descreve a ideia, o estado atual (versão **6.3.0**) e as regras do projeto.
**Copie tudo a partir da linha abaixo.** Atualize este arquivo a cada versão e rode `python -I ferramentas/gerar_contexto.py`: ele
entra no `CONTEXTO_COMPLETO.md`, que traz também o catálogo inteiro e as decisões.

---

Você vai me ajudar a desenvolver o meu jogo, **DEADLINE: SKATE OR DIE** (eu chamo de "BODE").
Abaixo está tudo o que você precisa saber: a ideia, como o jogo está hoje (versão 6.3.0, dezembro
de 2026), como o código é organizado e as regras que valem para qualquer ajuda. Leia tudo antes de
responder. Se alguma coisa não estiver aqui, pergunte: não invente arquivos, funções, classes ou
sistemas que não foram descritos.

## 1. Regras para me ajudar (obrigatórias)

1. **Tudo em português do Brasil**: a conversa, os textos do jogo, a documentação e também o
   **código** (variáveis, funções, classes, sinais, arquivos). Exemplo: `class_name SistemaDeCombos`,
   `func aplicar_dano(quantidade: float) -> void`. Só os nomes de manobras de skate ficam em inglês
   (Kickflip, 50-50, Boardslide...). Nunca proponha tela, menu ou texto em inglês.
2. **Godot 4.8 estável com GDScript** (não C#/.NET, não Godot 3). Tipagem estática, `class_name`,
   sinais e `@export` do Godot 4. Renderizador Forward+, física Jolt. Interface pensada na base
   1280×720 com `stretch canvas_items`.
3. **Assets**: só originais (gerados por código) ou com licença livre **CC0, OFL ou Apache**, com a
   licença guardada junto do arquivo. Nada de música com direitos. Não usar a fonte paga "Street".
   Jogos servem de referência de estilo, mas **não recriamos jogos existentes** (nome, personagens,
   arte, música, fases).
4. **Sem plugins nem pacotes externos**: o jogo não usa addons; as ferramentas são Python puro
   (só a biblioteca padrão).
5. **Conteúdo é dado**: manobras, golpes, conquistas, inimigos, chefes, melhorias, peças do skate,
   fases e personagens são `Resource` (`.tres`) em `dados/`, muitos gerados por scripts Python em
   `ferramentas/`. Conteúdo novo = dado novo, não `if` espalhado pelo código.
6. **Sinais para comunicação**: eventos globais passam pelo autoload `Eventos`; a interface só
   escuta, nunca muda a lógica do jogo diretamente.
7. Toda mudança precisa manter os **testes passando** e a **documentação** (`documentacao/`) atualizada.
8. Em tarefas grandes, faça **todas as perguntas de uma vez**, numeradas, com alternativas (a/b/c) e
   uma recomendação. Eu respondo em bloco ("1a, 2b, 3c...") e depois você segue sem perguntar de novo.
9. Ao sugerir código, diga o **caminho do arquivo**, mostre o trecho e explique em poucas linhas. Se
   precisar ver um arquivo, peça pelo caminho que eu colo. O projeto também é tocado com o Claude Code
   (que tem o repositório, roda os testes e tira capturas de tela), então muitas vezes eu vou levar a
   sua sugestão para ele aplicar: prefira propostas claras (o quê, onde e por quê) a reescrever
   arquivos inteiros que você não viu.

## 2. O jogo em poucas palavras

Roguelite 3D de sobrevivência zumbi em que **as manobras de skate são a arma**. Você rema, pula, gira
o shape, desliza em corrimãos e encadeia combos: cada manobra concluída solta uma **onda de impacto**
que fere os zumbis em volta. Quando desce do skate, **a briga é na mão**, com golpes e sequências no
estilo jogo de luta. A estrutura é de roguelite de horda: zumbis cada vez mais numerosos, XP, subir de
nível pausa o jogo e oferece melhorias em cartas, poderes automáticos. O centro de tudo é andar de skate
com física de verdade.

- Câmera em terceira pessoa, 3D low-poly com cara de PS1. Teclado e mouse ou controle (layout Xbox).
- Uma **corrida** é uma sequência de fases escolhidas num **mapa da cidade**. Morreu, perde a corrida,
  mas guarda o progresso permanente (latinhas, conquistas, peças, skatistas).
- Plataforma: Windows (`.exe` + `.pck` exportados); roda em Linux/macOS pelo editor.

## 3. Tom e estética

- Noturno, lo-fi e **bizarro, sem susto**: estranho, perigoso e engraçado; nada de jumpscare, som alto repentino, tortura, vísceras ou sangue. **Gosma** cartunesca verde,
  roxa ou laranja no lugar de sangue.
- Identidade **zine punk / xerox**: preto, cinza concreto, verde ácido, vermelho e branco de papel
  velho. Fitas de papel, adesivos tortos, letras recortadas, carimbos gastos, pixação.
- Humanos são **bonecos geométricos**: cabeça grande, sólidos facetados, roupas de skate dos anos
  2000, cores vivas um pouco gastas, nada infantil. **Zumbis** usam a mesma linguagem, mas tortos,
  assimétricos (pescoço torto, mandíbula deslocada, braços diferentes) e dessaturados.
- Mundo 3D estilo **PS1**: vértices presos numa grade, texturas sem filtro, escuro com **bolsões de
  luz** (postes, vitrines, fogo, faróis). Filtro lo-fi (pontilhado, grão, vinheta) existe, mas fica
  desligado por padrão.
- Os menus usam **objetos 3D PS1 low-poly** (loja de skate, mesa com tralhas, prateleira de fitas VHS)
  em vez de painéis com cara de desenho animado. Só os ícones são pixel art, no estilo "achado no lixo"
  (moldura de lixa de shape, chapa enferrujada, papelão com silver tape, faixa zebrada...).
- Inspirações citadas pelo dono (só referência, nunca cópia): Night Shift da Puppet Combo (o clima
  noturno, sem o terror), Crow Country, a estética de PS1 e o mapa de mundo dos jogos de plataforma
  dos anos 90.

## 4. História (v6)

O fio é uma latinha de **Glub Cola**, um refrigerante verde que transforma quem bebe. O Bode carrega uma, fechada, do começo ao fim:
ela aparece em todas as cutscenes. A turma segue o caminhão da pista até a fábrica embaixo da usina (o "ingrediente secreto" é lixo
radioativo), a usina explode e o garoto-propaganda dos cartazes, o primeiro a beber, espera na cratera. O tom é engraçado e
perigoso e bizarro, sem susto nem sangue. Vozes: Bode direto e teimoso; Rata esperta e impaciente; Tijolo seco; Corre ansioso (prazo e nota);
Marrom debochada e brava. São sete cutscenes principais (40 a 45 s) e cinco ligações (até 12 s), com **bonecos 3D nos
lugares do jogo**, falas em papel com o nome em **fita Dymo** e no máximo dois quadros de zine cada. Cada uma toca **uma vez** e pode
ser revista no menu do Esc da loja, uma a uma ou em sequência.

| Cutscene | Quando toca | O que acontece |
|---|---|---|
| **A LATINHA** (intro) | primeiro JOGAR | fim de tarde: cada um dá a sua notícia andando de skate; atrás do Bode sorrindo, o Seu Waldemar, zelador da pista, bebe uma Glub e muda; fuga pela rua, pelo caminhão e pelos telhados, com a latinha fechada |
| ↳ Trezentas caixas | 1ª vitória na Pista Velha | uma lata vazia rola do bolso do Zelador; as caixas têm o endereço da pizzaria |
| **ENTREGA ATRASADA** | 1ª vez na Pizzaria | o caminhão quase bate no Bode, a Rata chega em velocidade; o cliente do Corre vira zumbi no meio da avaliação; a cozinha explode |
| ↳ Carona | 1ª vitória na Pizzaria | o motorista zumbi arranca e a Rata se pendura atrás do caminhão |
| **ÚLTIMA COMPOSIÇÃO** | 1ª vez no Metrô | metade é luta em cima do caminhão; ele cai na estação, o trem leva a carga, silêncio, "O trem já passou." e a Mãe aparece |
| ↳ Nota de entrega | 1ª vitória no Metrô | a nota: "GLUB PARK, HOJE, FESTA DE LANÇAMENTO, TUDO DE GRAÇA" |
| **GLUB DE GRAÇA** | 1ª vez no Glub Park | o amplificador marrom falha e ela chuta; no brinde a música desafina e cada fileira muda; os olhos do Glubão acendem |
| ↳ O ralo | 1ª vitória no Glub Park | o Glubão murcha e mostra o cano que tampava; a Marrom dropa primeiro |
| **INGREDIENTE SECRETO** | 1ª vez na Usina | a esteira explica o refri sem fala; disfarce de zumbi estragado por um shape que rola até a bota do Tijolo; "Então pede as contas." |
| ↳ Dez, nove | 1ª vitória na Usina | a Prensa cai em cima do painel e a contagem começa |
| **O DIA SEGUINTE** | 1ª vez no Marco Zero | fogem pela passarela, clarão e um plano longo e calado da cidade destruída; o rosto do cartaz está no fundo da cratera |
| **AMANHECEU** (final) | 1ª vitória no Marco Zero | o Pro volta a ser ele por um instante; os cinco na beira; o Bode esmaga a lata com um ollie; sessão na cratera e créditos com os moradores |

**Primeira vez no jogo**: o primeiro JOGAR não mostra seleção de skatista nem mapa. Toca a intro,
a cutscene pergunta **"QUER APRENDER O BÁSICO?"** (sim liga o tutorial de 8 passos) e a Fase 1 começa
com o Bode. Depois da primeira morte ou vitória, o JOGAR passa a abrir a seleção e o mapa.

## 5. Como é uma partida

1. **Abertura**: só um bode 3D low-poly girando; qualquer tecla pula. Vai direto para a loja.
2. **Menu = loja de skate de bairro, à noite**, vista por dentro numa visão geral que mostra o
   skatista. **A/D** ou o mouse escolhem um objeto de cada vez: parede de shapes (Garagem), o seu
   skatista (Continuar, só com corrida salva), porta de vidro (Jogar), cortiça (Conquistas), TV em
   engradados (Configurações), fliperama com o ranking (Recordes) e bancada (Oficina). O escolhido ganha
   um foco de luz, se mexe e mostra o nome numa plaquinha de madeira; o resto escurece. Enter
   entra; **Esc** abre um menu de zine (Configurações, Controles, Cutscenes, Sair).
   **A loja muda para sempre a cada fase vencida** (7 estados: tábuas na porta, caixas de pizza, bancos do metrô,
   boias e palco, máscaras de gás e, no fim, a parede caída com a cidade amanhecendo) e a rua acompanha. Os
   skatistas liberados que não são o escolhido moram ali, cada um na sua, junto com o dono, o Seu Zé.
3. **Seleção de skatista**: os 5 lado a lado na calçada, com o nome pichado no chão. O escolhido dá um
   passo à frente dentro de um círculo de spray e faz uma graça curta só dele; ao confirmar, faz a
   completa antes de a cena trocar. Bloqueado é silhueta e "???". A ficha é uma folha pregada num tapume
   com um objeto do skatista (chifre, ratoeira, tijolo, bag, baqueta quebrada): apelido, uma frase, três
   ícones com poucas palavras e cinco atributos em parafusos; segurar Shift mostra tudo. Trocar de skatista
   arranca a folha.
4. **Mapa da cidade**: um mundo de **ilhas de cidade quebrada** num mar de Glub Cola, por onde se anda livre de
   skate (ollie, grind, vãos), sem nunca cair no mar. Cada fase tem uma porta de verdade; diante
   dela descem três tábuas para escolher a dificuldade daquela fase (Rolê, Quebrada ou Deadline).
5. **Fase**: começa no **fim de tarde** e escurece com o relógio (6 a 10 min, conforme a fase). Os
   zumbis aumentam; XP sobe o nível, que pausa o jogo e oferece 3 cartas de melhoria. A 55% do relógio
   é **noite** e chega um **minichefe**. No fim é **madrugada** e chega o **chefe**, com uma cutscene
   curta de apresentação e uma **arena de sucata** que sobe do chão e fecha a luta. Derrubou o chefe?
   Aguente o **Sufoco** (3 min de hordas sem trégua) até o amanhecer, com um
   baú melhor a cada 30 s; dá para sair antes pelo portão, com tudo, ou cair e perder metade das latinhas.
6. **Fim de fase**: a vitória vale na queda do chefe (o Sufoco é lucro). Estrelas por metas de pontos e volta ao mapa. **Morte**: câmera lenta até o rosto
   do skatista (olhos em X), som abafado e a tela **"SE FERROU!"** com as estatísticas da partida.
7. Depois da última parada, a corrida recomeça num **ciclo** mais difícil (Novo Jogo+).

## 6. Controles (teclado; tudo redefinível)

| Ação | Tecla | No skate | A pé |
|---|---|---|---|
| Mover | W A S D | curva limitada pelos trucks e rema; apontar para trás freia | anda |
| Pular | Espaço | ollie (também sai do grind) | pulo |
| Acelerar | Shift | remada forte | correr |
| Derrapar / rolar | Q | **derrapada**: esquiva invencível curta para o lado, trás (meia-volta) ou frente, com 2 cargas | **rolamento** (esquiva invencível curta) |
| Interagir | E | caixas, muros de grafite, máquina de refri, cofre, esconderijo, Sucateiro | idem |
| Frear (com curva: powerslide) | Ctrl | freio | |
| Subir/descer do skate | R | | |
| Flip / Soco | J ou clique esquerdo | finaliza manobras de flip | soco |
| Giro / Chute | K ou clique direito | finaliza giros (shove-it, 180, 360) | chute |
| Grind / Shape | L ou F | grind perto de corrimão; manual no chão | golpe com o skate |
| Lista de golpes | TAB | | |
| Pausa | Esc | | |

No controle: A pula, X flip/soco, B giro/chute, Y grind/shape, RT acelera, RB derrapa/rola, LT freia, segurar LB + RB = Maldita, LB interage,
R3 sobe/desce do skate.

## 7. Skate e manobras

**Física própria** (não é um personagem deslizando): momento que se mantém e se perde por atrito,
remada, curva limitada pelos trucks e mais fechada em baixa velocidade, derrapagem quando vira rápido
demais, rampas e bowls com gravidade ao longo da superfície, decolagem nas bordas, volta de **fakie**,
controle aéreo limitado e aterrissagem com tolerância de ângulo. Acima de 7 m/s, atropelar zumbis dá dano.

**Como sai uma manobra**: o jogador digita direções e finaliza com um botão (Flip, Giro ou Grind).
O jogo procura a manobra **liberada** de sequência mais longa que bate com o fim do que foi digitado,
dentro de uma janela de tempo. No chão, as aéreas saem com ollie automático. A manobra precisa
**terminar antes de tocar o chão**; aterrissar no meio dela = queda (o skatista rola, o shape voa) e o
combo se perde.

**41 manobras em 6 classes** (9 delas exclusivas de skatista). O jogador começa só com o **Ollie** e o
**50-50**; cada uma das outras é uma **fita VHS** ganha uma por vez: desafio da própria manobra (Fáceis e Médias), fita escondida
ou desafio (Difíceis), fita escondida ou pista bônus (Especialistas), queda de chefe (Lendárias); umas 1 em cada 4 vêm de conquista.
Cada manobra e golpe tem um **efeito próprio** pequeno (até 8% do dano dela), um desenho próprio no chão e **domínio** bronze, prata e ouro, só visual.
Sequências (↑ ↓ ← → direções; F = Flip, G = Giro, R = Grind, P = Pulo, H = Maldita):

| Classe (dano-base / raio) | Manobras |
|---|---|
| 1 · Fácil (10 / 3,5 m) | Ollie (P), Boneless (F), Shove-it (G), Manual (R no chão), Nose Manual (↑ R) |
| 2 · Média (18 / 4,5 m) | Kickflip (← F), Heelflip (→ F), Impossible (↑ F), 180 Ollie (← G), Frontside Shove-it (→ G), Pop Shove-it (↓ G), 50-50 Grind (R) |
| 3 · Difícil (32 / 5,5 m) | Hardflip (↑ ↓ F), Varial Kickflip (↓ ← F), Varial Heelflip (↓ → F), Kickflip Duplo (← ← F), Heelflip Duplo (→ → F), 360 Ollie (← ← G), 360 Shove-it (↓ ↓ G), Boardslide (→ R), Nosegrind (↑ R) |
| 4 · Especialista (55 / 6,5 m) | 360 Flip (↓ ↓ ← F), Laser Flip (↓ ↓ → F), Bigspin Flip (← ↓ ← F), Inward Heelflip (↑ ↓ → F), Smith Grind (↓ ← R); exclusivas: Rata Flip (→ ← F), Entrega 540 (→ → G) |
| 5 · Lendária (95 / 8 m) | Kickflip Triplo (← F ← ← F), Ghetto Bird (↑ G ↓ ↓ F), Bode Flip (↑ ↓ F ← → G), 900 do Apocalipse (← → G ← → G F), Darkslide (↑ ↓ F ↑ R) |
| 6 · Maldita (150 / 9,5 m) | Skate or Die (↑ ↓ F G H, todos), Chifrada do Capeta (← → F ↑ G H, Bode), Rei dos Ratos (→ ← G ↓ F H, Rata), Embargo Total (↓ ↓ F → G H, Tijolo), Entrega Final (→ → G ← F H, Corre), Roda Infernal (↑ ↑ G ↓ F H, Marrom) |

**Transformar no ar**: nas que misturam botões, o primeiro botão solta uma manobra comum; completar o resto antes de ela acabar
a transforma na maior. **Malditas**: só no ar, com combo de 10 ou mais, liberadas por conquista; errar o H é queda feia.

**Dano de cada onda**:

```text
dano = base_da_classe × multiplicador_da_manobra × multiplicador_do_combo
       × transição (1 + 0,25 × máx(0, classe_anterior + classe − 2))
       × 0,6 ^ repetições_no_combo × bônus_de_dano × bônus_especial × crítico
```

- **Combo**: cada manobra reinicia a janela (2,6 s base); grind e manual pausam o relógio. O
  multiplicador cresce 0,25 por manobra nova (até ×6); repetir rende menos. Quando a janela acaba, o
  combo fecha e os pontos entram. **Levar dano ou cair perde o combo.**
- **Famílias** com papéis diferentes no combate: Ollie (onda básica), Flip (**certeiro**: o zumbi mais
  perto leva ×2,4), Giro (**vendaval**: área maior e empurrão), Pegada (**atordoa**), Grind (**linha**: o
  dano corre pelo trilho à frente) e Manual (**fôlego**: cura aos poucos e reduz o dano recebido).
- **Manobra da Vez**: de tempos em tempos uma manobra é pichada nos muros e anunciada no HUD; acertá-la
  dá ×3 pontos e ×1,5 de dano.
- **8 combos especiais** (sequências de manobras no mesmo combo) soltam fogo, raios, nuvem tóxica,
  explosão ou redemoinho. Ex.: Kickflip → Heelflip = Fogo Cruzado; 13 manobras num combo = Sexta-Feira 13.
- **Críticos**: 5% base, ×1,75 de dano.
- **Grind**: com o grind automático (padrão), cair alinhado em cima do corrimão já encaixa; um
  indicador destaca o trilho mais próximo. O corrimão **acelera** e enche uma carga que
  **explode** no pouso. O corpo **pende** e pede um toque (A/D) para o lado contrário; enferrujados e tortos
  pendem mais. Pulando perto da ponta, mira o próximo trilho (**linha**). Há gemas e latinhas sobre trilhos
  e zumbis agarrados para pular. Manual equilibra com W/S.

## 8. Luta a pé

Três botões (**Soco** J, **Chute** K, **Shape** L, em que o skate vira arma) mais as direções, com um
buffer de 1,6 s: sai o golpe liberado de sequência mais longa. Apertar durante um golpe enfileira o
próximo (cancelamento a partir de 55% do golpe). Contador de **HITS** no HUD. Começa só com o Soco; os outros também são fitas.

**14 golpes**: Soco (J), Direto (J J), Chute Frontal (K), Shape na Cara (L), Rasteira (↓ K, atordoa),
Gancho (↓ ↑ J, lança para cima), Chute Giratório (← → K), Ombrada (↑ ↑ J), Voadora (↑ ↑ K), Sequência
da Quebrada (J J K), Terremoto de Shape (↓ ↓ L) e três exclusivos: Chifrada do Bode (→ → J), Mosh da
Marrom (↑ ↓ K) e Tijolada do Tijolo (↓ ↓ J).

## 9. Os 6 skatistas

| Skatista | Estilo | Atributos | Passiva | Exclusivos | Como liberar |
|---|---|---|---|---|---|
| **Bode** | o equilibrado; skatista do bairro desde moleque | na média em tudo | **Teimosia**: a cada 25 s, a primeira queda vira "se segurou!" e o combo continua | Chifrada (golpe), Berro do Bode (poder) | inicial |
| **Rata** | a técnica; pequena e rápida | +12% velocidade, +10% manuseio, −20 de vida | **Variedade**: cada manobra diferente no combo vale +6% de pontos e dano (até +60%) | Rata Flip (manobra), Ratazanas (poder) | conquista Manobreira ou 900 latinhas |
| **Tijolo** | o parede; grandão e teimoso | +40 de vida, +10% defesa, ondas 15% maiores, +15% dano a pé, −8% velocidade | **Muralha**: a pé leva 30% menos dano e empurra quem bate nele | Tijolada (golpe), Chuva de Tijolos (poder) | Caçador de Chefes ou 1.500 |
| **Corre** | o entregador de app no apocalipse, com bag térmica | +15% velocidade e remada, ímã maior, mais drops, −10 de vida | **Entrega Expressa**: cada latinha dá +4% de velocidade por 4 s (até 6×) | Entrega 540 (manobra), Marmitas-Bomba (poder) | Maratonista ou 1.200 |
| **Marrom** | a punk, toda tatuada, criada no hardcore | +35% dano a pé, +8% crítico, +5% dano, +10 de vida | **Pogo**: golpes a pé seguidos batem +10% por acerto (até +60%) | Mosh (golpe), Microfonia (poder) | Brigona ou 2.000 |
| **Fominha** | moleque de 10 anos que não larga a pista; capa de chuva amarela e fone de duas latinhas | +12% manuseio, +10% controle no ar, −15 de vida, −15% dano a pé | **No Ritmo**: manobra que termina na batida da música vale +12% (até +60%) | Pião 540 (manobra), Piões (poder) | Não Larga a Pista ou 1.600 |

Cada um tem corpo, roupa, porte e animações próprios (parado, andar, comemorar) e **shapes próprios**
(comum e dourado) liberados por conquistas do personagem. O retrato do HUD tem um **rosto expressivo**
(normal, feliz, dor, raiva, medo, concentrado, morto com olhos em X).

## 10. Inimigos

| Tipo | Vida-base | Comportamento |
|---|---|---|
| Comum | 24 | lento, vem em bandos; mordida |
| Corredor | 14 | rápido; bote curto |
| Cuspidor | 32 | mantém distância; cusparada ácida com mira prevista |
| Bombado | 30 | corre até você e explode (fere outros zumbis também) |
| Mutante | 95 | errático; salta sobre a vítima |
| Tanque | 160 | lento; pancada pesada em área com aviso no chão |
| **Elite** (qualquer tipo) | ×3,5 | maior, coroa de espinhos, olhos brilhando, dano ×1,5, sempre solta latinhas |

- Aparências variadas: civis (trabalhador, executivo, torcedor, médico, punk...), presidiário-bomba,
  tropa de choque e figurinos de cada lugar (cozinheiros, entregadores, seguranças do metrô, macacões
  com máscara de gás, bombeiros).
- IA: perseguir pela malha de navegação, preparar o golpe com **aviso no chão** antes de atacar.
  Parte dos zumbis **vaga** espalhada pelo mapa e só persegue quando percebe o jogador (a 19 m, ou 27 m
  se ele estiver rápido no skate, porque o barulho chama). Quem fica longe demais desiste.
- Surgimento: 60% perseguidores em grupinhos de 1 a 3, de preferência fora da visão da câmera; 40%
  vagantes espalhados; **hordas** a cada ~55 s. Lotação de ~42 zumbis vivos na Fase 1 a ~71 na Fase 5
  (igual em toda predefinição de vídeo). Desempenho medido: 120 zumbis a ~4,5 ms de física por quadro.
- Drops: gemas de XP, latinhas, cura, ímã e, raramente, uma **fita misteriosa** (abre uma escolha de melhoria).

## 11. Chefes

| Fase | Minichefe (noite) | Chefe (madrugada) | Vida do chefe |
|---|---|---|---|
| A Pista Velha | O Açougueiro | **O Zelador** | 8.000 |
| Pizzaria 24h | O Inchado | **Rei do Trânsito** | 11.400 |
| Metrô Linha Final | Brutamontes | **Mãe do Metrô** (criatura montada por peças) | 16.800 |
| Glub Park | O Salva-Vidas | **O Glubão** (mascote inflável que fura, voa e murcha) | 18.200 |
| Usina Nuclear | O Vulto | **A Prensa** | 18.000 |
| Marco Zero | Brutamontes | **O Pro Morto** | 22.900 |

- 12 ataques reaproveitáveis (investida, pancada, pancada em linha, salto esmagador, giro de cutelo,
  vômito em leque, chuva de destroços, poça tóxica, onda circular, invocar, teleporte, emergir), todos
  com **telegrafia** no chão (área vermelha que enche antes do golpe).
- Na v5, cada chefe ganha um adereço do lugar (chapéu de chef, quepe do metrô, máscara de gás,
  capacete de bombeiro) e um **ataque do lugar**: pizza giratória, trem fantasma, onda da piscina, barris radioativos,
  desabamento.
- **Segunda fase** com 50% de vida (mais ataques, dano e velocidade). Barra de vida no topo, cartão de
  apresentação com nome e título, música própria. Minichefes deixam um **baú** (escolha extra de melhoria).

## 12. Fases e lugares

| # | Lugar | Tamanho | Relógio | O que tem |
|---|---|---|---|---|
| 1 | **A Pista Velha** (rua e skatepark) | 131 × 131 m, 3 × 3 quarteirões | 6 min | bairro com skatepark, bowl, half-pipe, telhados ligados por pontes, praça, obras, posto; cercado por uma avenida proibida |
| 2 | **Pizzaria 24h** | 150 × 130 m | 7 min | estacionamento com motos de entrega, salão xadrez sem teto com balcão de inox, cozinha com **3 fornos que lançam** o skatista, estoque com telhado andável e pizza gigante, terraço com half-pipe, drive-thru |
| 3 | **Metrô Linha Final** | 180 × 110 m | 8 min | estação a céu aberto em dois andares: vala com plataformas, trem parado com teto grindável, **trem que não para** (luz vermelha e buzina 3,2 s antes; atropela zumbis e empurra o skatista), terceiro trilho eletrificado, escadas rolantes com gap, praças em cima |
| 4 | **Glub Park** (v6) | 170 × 140 m | 8,5 min | parque aquático abandonado: quatro piscinas secas ligadas, rio lento em anel, palco, torre com quatro tobogãs (a **Goela do Glubão** é o maior grind do jogo) e a **onda verde** que varre a praça a cada 40 a 55 s (3,5 s de aviso; no ar, dá para surfar) |
| 5 | **Usina Nuclear** | 160 × 160 m | 9 min | vertical: passarelas, 3 tanques, esteiras, sala de controle no alto, cano inclinado comprido para grind, **torre de resfriamento que é um bowl**, cúpula do reator, piscinas verdes |
| 6 | **Marco Zero** (a cidade destruída) | 175 × 175 m | 10 min | a **cratera** no meio é um bowl de 6 m (arena do Pro Morto), prédio tombado que vira rampa de 14 m, viaduto quebrado com vão, torre deitada (50 m de grind), acampamento de sobreviventes, fogo e carros amassados |

- Metas de estrelas (pontos na fase): de 30.000 / 120.000 / 900.000 na Fase 1 até 430.000 / 1.150.000 /
  4.800.000 na Fase 6, medidas com três robôs e iguais nas três dificuldades. Três dificuldades: **Rolê**, **Quebrada** (padrão) e **Deadline**. Zumbis em ondas: aperta, pico, respiro. A dificuldade cresce com o relógio e com o nível do jogador.
- **Pontos do mundo**, diferentes em cada fase: lançadores (colchão, bueiro, carro capotado, forno),
  destrutíveis (hidrante, barril, vitrine, poste que tomba), **gaps** com nome e bônus, **fios** altos
  para grind (elétricos no Metrô e na Usina), **máquina de refri** (paga latinhas e cura, ou chute e
  torça), **cofre** (desafio de combo com tempo), **esconderijo** trancado (pague ou estoure o cadeado
  com um flip), **sobrevivente** encurralado num carro e o **Sucateiro**, que vende tralha. Também caixas
  de suprimentos e **muros de taguear** (tecla E): o jogo para 2 s e o skatista pixa a tag dele.
- **Pixo** nas paredes é tinta projetada (Decal): letra de pixação paulistana, camadas, tags dos seis skatistas e quatro turmas rivais.
- **Viatura**: patrulha a avenida da Pista Velha (e das pistas bônus de bairro). Cruzou a linha
  vermelha, o HUD avisa "VOLTA PRA ÁREA!" com contagem de 5 s; se zerar, a viatura atropela. Os lugares
  das fases 2 a 6 são cercados e não têm viatura.
- Céu e luz seguem o relógio (sol laranja → noite → madrugada quase preta); clima sorteado (neblina,
  chuva com relâmpagos, nublado); som ambiente próprio em cada lugar.
- Cada fase tem **4 linhas de combo com nome**, **2 atalhos** altos só alcançáveis deslizando, **3 a 5 lugares para entrar**, coisas
  que quebram por todo lado, acontecimentos a cada 20 a 40 s, zumbis em situações e cartazes da Glub cada vez mais rasgados.
- **Entrada da fase**: 3 s de câmera (imagem forte, nome como objeto 3D do lugar, pouso na câmera do skatista). Qualquer tecla pula.

## 13. Mapa da cidade e pistas bônus

- Uma ilha para cada lugar, com relevo, corrimãos, piadas visuais e zumbizinhos; ilha fechada fica cinza e apagada. As
  ligações (tapume, viaduto, trilho, tobogã, cano, placas pichadas) se montam na frente do jogador quando abrem.
- A ficha da fase é um **tapume** na porta: nome em spray, três tampinhas (metas), rosto do chefe (silhueta até vencer), recorde
  riscado e um rabisco enigmático em verde se falta achar a saída secreta.
- Cinco moradores com falas de 1 a 3 frases que mudam com a história. Latinhas por ciclo e 12 latinhas douradas permanentes
  (shape exclusivo).
- **Saídas secretas**: aguentar até o amanhecer na Pista Velha, 3 estrelas na Pizzaria, combo de 20
  no Metrô, Goela do Glubão inteira no grind no Glub Park. A Usina sempre oferece um desvio.
- **5 pistas bônus** (curtas, sem horda, com relógio e meta; cada uma com o visual do lugar mais perto):
  Corrimão Sem Fim (latinhas que só contam grindando), Show de Manobras (meta de pontos com plateia de
  zumbis), Trilho Energizado (grind em fios elétricos), Tobogã Sem Fim (espirais) e Revanche do Rei (o Rei do Trânsito de novo).

## 14. Progressão

**Na corrida (roguelite)**
- XP para o próximo nível: (6 + 4·n) × 1,07ⁿ. Cada nível dá +4% de dano e solta uma explosão que limpa os zumbis comuns. Toda
  melhoria tem um **marco** no nível 3 e outro no máximo, com efeito novo. Subir de nível pausa e oferece 3 cartas (4 com baú),
  com raridade pelo material (papelão, chapa roxa, tampa de bueiro com Glub, fusão soldada em chamas), números e uma frase curta.
  Tudo o que foi pego fica na **mochila** (tecla I): objetos 3D na calçada, com ficha, próximo marco e dica de fusão.
- **29 melhorias** em 5 categorias, todas com efeito real e uma **peça visual** no personagem ou no
  skate que cresce com o nível (capacete rachado, asinhas, serra circular no nariz do shape, fogo na
  rabeta, rodas elétricas...):
  - Movimento: Rolamentos Turbinados, Remada Forte, Trucks Soltos, Mola no Shape,
    Rastro de Borracha, Roda Reserva, Freada Brusca.
  - Combate: Lixa Afiada, Impacto Amplo, Pancada Brutal, Estilo Lendário, Olho de Lince, Corrente de
    Combos, Fôlego de Combo, Pés Ligeiros.
  - Sobrevivência: Capacete Rachado, Joelheiras Remendadas, Pé de Borracha, Energético Vencido, Escudo de Bueiro.
  - Utilidade: Ímã de Geladeira, Leitura de Rua, Olho Grande, Trevo Podre.
  - Especial: Aterrissagem Sísmica, Skate Flamejante, Rodas Elétricas, Nitro Punk, Giro Mortal.
- **Poderes** (armas automáticas): 11 de rua (Boombox, Cachorro Punk, Câmera Lenta, Clone Fantasma,
  Corrente, Corrimão Elétrico, Latas-Bomba, Rojão, Shape Bumerangue, Spray Tóxico, Trilha de Gasolina),
  5 exclusivos (um por skatista) e **5 fusões** que aparecem com duas melhorias específicas no máximo
  (Inferno de Rojão, Matilha Fantasma, Nuvem Química, Shape Acorrentado, Show de Alta Tensão).
- Algumas melhorias só aparecem ou aparecem mais em certas fases, para cada lugar ter cara própria.
- A corrida é salva no início de cada fase (Continuar no menu).

**Permanente**
- **Latinhas** são a moeda. Na morte ou ao abandonar, as latinhas da corrida vão para a conta.
- **Oficina**: 8 melhorias permanentes de atributo (Saúde de Ferro, Treino de Rua, Mente Afiada, Bolso
  Magnético, Sucateiro, Sorte Grande, Respiração de Combo, Segunda Chance).
- **Garagem**: 89 peças (45 shapes, 17 trucks, 17 rodas, 4 rolamentos, 6 lixas só visuais) em cinco raridades.
  Comum tem forma própria (tábua de feira, porta de geladeira, tábua de passar...); Raro deixa rastro; Épico tem
  estampa viva e um efeito pequeno (Aquário, Lava, TV de Tubo, Amplificador, Freezer); Lendário muda de forma no
  ar (Asfalto Vivo, Glub Pura, Caixão); Maldito reage ao combo (Boca do Inferno, O Prazo). Compra-se com
  latinhas, ganha-se de chefe (25%, garantido na 4ª vitória), acha-se escondido em fase ou vence-se um desafio.
  Trucks e rodas também têm forma própria (Garfo e Faca, Mandíbula, Trilho de Trem, Algema que arrebenta no combo 10; Pizza, Planeta, Olho que encara
  o zumbi mais perto) e, de Épico para cima, efeito. O skate inteiro divide um orçamento de 8% do dano, e a peça mais rara manda no rastro.
  Quatro conjuntos (Fogo, Glub, Lata Velha, Barulho). VER EM AÇÃO mostra a peça na filmadora antes de comprar.
- **60 conquistas permanentes** por estatísticas (abates, golpes a pé, manobras, grinds, combos,
  chefes, fases, tempo de jogo...) dão skatistas, peças do skate, latinhas e no máximo uma manobra cada. Ex.:
  10 grinds → Boardslide; 150 manobras → Rata e Impossible; 100 abates a pé → Marrom; combo de 15 → Fominha.
- **Pontuação** separada de XP: abates e combos × **Multiplicador de Rua** (até ×8, cai sem ação ou ao
  levar dano). Ranking local com os 10 melhores; tampinhas (estrelas) guardadas nas três dificuldades.

## 15. Interface

- **HUD** em componentes independentes, que só leem sinais e dados reais: mini planeta 3D com o mapa
  na superfície (topo esquerdo), relógio com a hora (FIM DE TARDE → NOITE → MADRUGADA — CHEFE! →
  SUFOCO), nível e XP, abates e latinhas, pontos e multiplicador no topo, painel de manobras e combo no
  centro, retrato 3D do skatista com rosto expressivo e barra de vida (baixo esquerdo) e rodapé com as
  teclas ([TAB] LISTA DE GOLPES, [I] MEUS ITENS, [ESC] MENU, [R] SAIR DO SKATE).
- **Pausa**: uma página de zine xerocada em cima de uma **mesa 3D PS1** (lata de spray, Glub Cola, VHS,
  caneca, lápis, rolamentos, luminária), com relatório da corrida e
  uma dica do zine. Ações destrutivas pedem confirmação num **post-it 3D** que cai na mesa ("CERTEZA?").
- **Lista de golpes** (TAB): uma **estante 3D com uma fita VHS por manobra, golpe e combo**; a escolhida vai para uma
  **filmadora de ombro**, que mostra o movimento ao vivo na telinha com as teclas acendendo na hora certa.
- **Conquistas** = cortiça 3D com 50 objetos pregados (o que falta é silhueta a giz); **Oficina** = bancada 3D com oito peças e
  parafusos; **Recordes** = gabinete de fliperama 3D com tela de tubo e cinco páginas.
- **Fita nova**: aviso na hora sem pausar e, no fim da fase, cada fita passa na filmadora. A pausa mostra a próxima e quanto falta.
- **Botões**: tábuas de madeira 3D pregadas; o de ação principal leva tinta verde falhada e o perigoso é uma placa de
  rua enferrujada. As teclas são de teclado velho e afundam. Nomes de personagem em **fita Dymo**.
- **Mochila** (I): os itens da corrida viram objetos espalhados na calçada, com ficha e dica de fusão.
- **Tutorial** de 8 passos com cartão no HUD (remar, ollie, grind, descer, soco, subir, lista, relógio).
- **Configurações**: áudio (com som lo-fi), vídeo (estilos Lo-fi, PS1 e Bonito, predefinições), jogo (sensibilidade,
  câmera automática, tremor, números de dano, grind automático, tutorial) e controles redefiníveis.
- **Fontes**: Rua Bode (original, pincel anguloso, para letreiros) e Pixo Bode (original, pixação),
  Anton, Rubik Dirt, Barlow Condensed, Sedgwick Ave Display (OFL) e Permanent Marker (Apache).

## 16. Áudio

Tudo original, sintetizado por um script Python (`ferramentas/gerar_audio.py`), sem amostras de
terceiros: trilha punk que acelera em quatro etapas com o relógio da fase (troca no compasso, em camadas), uma
faixa por chefe, uma de minichefe e três do Sufoco, com relógio de batida, 23 efeitos (rodas e grind em loop com tom pela velocidade, ollie,
impactos, explosão, zumbis, viatura...), sons ambientes por lugar e 8 sons de interface. Opção de
**som lo-fi** (caixinha de som velha). A cena de morte abafa o mundo com um passa-baixa.

## 17. Tecnologia e organização do código

- **Recursos de terceiros** (todos CC0): esqueleto e animações da Quaternius (Universal Base
  Characters, Universal Animation Library), peças de cenário, carros e ícones da Kenney. Os corpos
  dos bonecos, skates, cenários dos lugares, mapa, loja, texturas, ícones pixel, fontes originais e
  áudio são **gerados por código**.
- **Autoloads** (só o que é global): `Eventos` (barramento de ~48 sinais), `Configuracoes`,
  `Salvamento` (`user://salvamento.json`, com versão e migração), `Audio`, `Corrida` (estado da corrida
  que sobrevive à troca de fase e o progresso no mapa) e `Cenas` (troca de cenas e fluxo, incluindo
  primeira corrida e cutscenes).
- **Fluxo de cenas**: `inicializacao.tscn` (bode 3D) → `menu_principal.tscn` (loja; seleção, Oficina,
  Conquistas, Recordes e Configurações são telas da mesma cena) → `mapa_mundi.tscn` (ilhas) →
  `jogo.tscn` (uma cena genérica para todas as fases; o `GerenciadorDeFases` lê a fase em `Corrida` e
  instancia a pista). `garagem.tscn` à parte. Cutscenes: uma cena só (`cenas/cutscenes/cutscene.tscn`)
  com o roteiro escolhido por `Cenas.cutscene_atual`.
- **Cena da fase**: `GerenciadorDeFases` (orquestrador) com filhos `SistemaDeClima`,
  `GerenciadorDeInimigos` (pool), `GerenciadorDeChefes`, `SistemaDeDificuldade`, `SistemaDeOndas`,
  `SistemaDeMelhorias`, `SistemaDeXP`, `SistemaDePontuacao`, `SistemaDeRecompensas`, `Tutorial`, a
  pista, a viatura, `ManobraDaVez`, `ApresentacaoDeChefe`, `ArenaDoChefe`, `ModoBonus`, o jogador e a
  `Interface` (HUD e telas).
- **Jogador** (`CharacterBody3D`): `Movimentacao` (a pé), `ControladorDoSkate` (estados ROLANDO, NO_AR,
  GRIND, MANUAL, CAIDO), `SistemaDeManobras` → `RegistroDeManobras`, `SistemaDeCombos`,
  `SistemaDeCombate` (com `LutaAPe`), `HabilidadesEspeciais`, `PassivaDoPersonagem`, `SistemaDePoderes`,
  `AnimacoesDoJogador`, `CameraDoJogador`, `IndicadorDeTrilho`, `VisualDasMelhorias`.
- **Cenários**: a Pista Velha e as pistas bônus usam o `ConstrutorDeBairro` (quarteirões com 13 tipos
  de zona); Pizzaria, Metrô, Usina e Marco Zero usam o `ConstrutorDeLugar` (mapa livre do tamanho do
  tema, com funções como `parede`, `balcao`, `rampa_entre`, `neon`, `vaga` para pontos do mundo).
- **Visual**: `ModeloHumanoide` + `CorpoGeometrico` (bonecos numa malha só, presa aos ossos), shaders
  `ps1`, `boneco`, `ceu`, `filtro_retro`, `silhueta_xerox`, `papel_xerox`. Animações da UAL com poses
  procedurais por cima (postura de skate, grind, manobras, golpes). Interface 3D com `SubViewport` de
  mundo próprio, em baixa resolução ampliada sem filtro para o visual PS1.
- **Pastas**: `cenas/`, `scripts/` (um subdiretório por sistema: jogador, manobras, combate, inimigos,
  chefes, progressao, skate, fases, cutscenes, mapa, interfaces, sistemas, visual, utilidades),
  `dados/`, `recursos/`, `audio/`, `configuracoes/` (inclui `balanceamento.tres`, o balanceamento
  global), `testes/`, `ferramentas/` (geradores Python e ferramentas de QA) e `documentacao/`.
  São cerca de 150 scripts GDScript.
- **Como estender**: manobra nova = novo `DadosDaManobra`; golpe = `DadosDoGolpe` + uma conquista que
  o libere; chefe = `DadosDoChefe` (ataques da biblioteca) + modelo no `ConstrutorDeChefes`; melhoria =
  `DadosDaMelhoria` + uma peça em `VisualDasMelhorias`; fase = `DadosDaFase` + script de cenário + cena.
- **Desempenho**: pools de zumbis e projéteis, LOD de IA, física e animação por distância, peças de
  cenário em `MultiMeshInstance3D`, orçamento de luzes (só as mais próximas da câmera viram luz de
  verdade), lotação por fase e reciclagem de zumbis distantes, qualidade Baixa/Média/Alta.

## 18. Testes e ferramentas

- Executor próprio (`testes/executar_testes.tscn`): carrega **todos** os scripts, cenas e recursos do
  projeto (pega referência quebrada e script que não compila), roda as suítes unitárias e, no fim,
  partidas simuladas na cena real (integração). Hoje: **336 testes, 53.633 verificações**; resultado em `relatorio_de_testes.md`
  (~3 min em processos simultâneos; há um modo rápido sem a integração, ~10 s).
- `Validacoes` confere a integridade de todos os dados (sequências duplicadas, referências que não
  existem, valores fora de faixa).
- Ferramentas de QA tiram capturas de tela por roteiro (loja, mapa, pausa, cutscenes, rostos, morte...)
  para conferir o visual. O QA **nunca grava o salvamento do jogador**.

## 19. Armadilhas conhecidas do GDScript (Godot 4.8) neste projeto

- Evite lambdas de várias linhas dentro de argumentos de chamada; use um método.
- `var x := [a, b][i]` não infere tipo: declare o tipo.
- `"%d" % texto` com String dá erro: use `%s`.
- Timers que precisam correr com o jogo pausado: `get_tree().create_timer(t, true, true)`.
- Objetos 3D clicáveis precisam de `get_viewport().physics_object_picking = true`.
- `grab_focus` adiado num controle que pode sair da árvore dá erro: os menus usam um `_focar(controle)`.
- Pontos de trilho são locais: converta com `global_transform * ponto`.

## 20. Estado atual e onde a ajuda é útil

Tudo descrito acima está **feito e testado** na versão 6.3.0. Histórico resumido:
- **v1**: base (skate com física, manobras como combate, inimigos, chefes, 5 fases, melhorias).
- **v2**: modelos CC0 com visual PS1, conquistas permanentes, viatura, mapas 200 × 200 m, 5 skatistas,
  luta a pé, gosma no lugar de sangue.
- **v3**: estética noturna lo-fi sem terror, fase guiada pelo relógio, Sufoco, identidade zine punk,
  moeda de latinhas, HUD novo.
- **v4**: bonecos geométricos, famílias de manobra, grind com zona verde, pontos do mundo por fase,
  poderes e fusões, mapa da cidade com saídas secretas e pistas bônus, menu como loja 3D, pausa em zine.
- **v5**: história da Glub Cola com 6 cutscenes, os 4 lugares exóticos, chefes e zumbis com visual do
  lugar, abertura com o bode 3D, mesa 3D na pausa, fitas VHS, botões novos e rostos refeitos.
- **v6**: interface de sucata (madeira, teclas, papel), derrapada com desvio perfeito, corrimão que acelera, Lendárias e
  Malditas, filmadora, Glub Park, força e três dificuldades, cartas 3D e mochila, seleção na calçada, mapa de ilhas para
  andar livre, fases cheias, doze cutscenes novas e a loja que muda com a história.
- **v6.1**: pontes que sempre abrem, vitória na queda do chefe, arena sem fuga, Q derrapa e R desce do skate, madeira 3D
  com letra pregada, dificuldade escolhida na porta de cada fase, metas de estrelas medidas, ficha de papel pregado e 25
  shapes novos com raridade, efeito e conjunto.
- **v6.2**: fases cheias do próprio tema e sem defeito, Pista Velha menor, pixo de verdade, muro de taguear com mini cutscene,
  manobras e golpes em fita com efeito próprio e domínio, Conquistas em cortiça, Oficina em bancada e Recordes em fliperama.
- **v6.3**: toda fase começa no nível 1 com três melhorias na mochila, três estilos de vídeo, trilha que acelera e muda com o chefe, Sufoco em três
  atos, zumbis bizarros, chefes com formas, os quatro skatistas refeitos e o Fominha (o sexto), dez trucks e dez rodas novos, as doze cutscenes
  refeitas em até 45 s e a força toda recalibrada.

O que ainda **não** foi feito ou está em aberto:
- Não houve **playtest humano extenso** da versão 6.3. Espere ajustes de balanceamento e de sensação: derrapada,
  pendidas do corrimão, dificuldade das Malditas, ritmo das fitas e das ondas, metas de pontos, Sufoco e formas dos chefes.

Frentes em que você pode ajudar (quando eu pedir):
- Balanceamento (dano, vida, curvas de XP, metas de estrelas, preços), com números e justificativa.
- Ideias de conteúdo que caibam no tom: lugares, chefes, ataques, manobras, golpes, poderes, fusões,
  conquistas, pontos do mundo, pistas bônus.
- Roteiro e falas das cutscenes, textos curtos de interface, dicas do zine, nomes (em PT-BR, com
  humor de rua).
- Design de fase (rotas de grind, gaps, linhas de combo) e de encontros com chefes.
- Revisão de código que eu colar, caça a bugs e otimização.
- Direção de arte dentro da estética (bonecos geométricos, PS1, zine punk).

Responda sempre em português do Brasil, direto ao ponto, respeitando as regras da seção 1.
