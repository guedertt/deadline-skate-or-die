# DEADLINE: SKATE OR DIE — contexto completo (versão 6.3.0)

Tudo o que o jogo tem, as regras, as decisões e as ideias, num arquivo só. **Arquivo gerado**: não edite aqui. Mude a fonte e rode
`python -I ferramentas/gerar_contexto.py`.

## Comece por aqui (pessoa ou IA, em qualquer computador)

1. Instale o **Godot 4.8 estável** (não a versão .NET) e clone o repositório.
2. Leia o `CLAUDE.md` da raiz (regras e comandos) e este arquivo.
3. Rode `--import` uma vez e depois `ferramentas/qa/testes.sh`. Só mude alguma coisa se a base estiver com 0 falhas.
4. Veja o fim de `documentacao/historico.md` e o último `PROGRESSO.md` para saber onde o trabalho parou.
5. Antes de propor algo, confira "O que ele já recusou", na Parte 3.

O salvamento fica fora do repositório e **não** vai junto para outro computador: copie `salvamento.json` e `configuracoes.cfg` da pasta de dados do
Godot, com o jogo fechado, se quiser levar o progresso.

### Para duas IAs não divergirem

- **Uma fonte por assunto.** Número e lista: `dados/`. Como o sistema funciona: `documentacao/sistemas.md`. Porquê e ideias: `documentacao/decisoes_e_ideias.md`.
  Regras de trabalho: `CLAUDE.md`.
- Se as fontes discordarem: dados do jogo, depois a decisão mais nova, depois o pedido antigo. Conserte a que ficou velha.
- Conteúdo se muda no gerador (`ferramentas/gerar_dados.py` e, em seguida, `gerar_dados_v4.py`), não só no `.tres`.
- Decisão nova do dono entra em `decisoes_e_ideias.md` no mesmo commit. Ideia de IA só entra marcada como sugestão não aprovada.
- `git pull` antes de começar e `git push` ao terminar: dois computadores nunca trabalham no mesmo ramo ao mesmo tempo sem juntar.

### Onde está cada coisa

| Arquivo | O que tem |
|---|---|
| `CLAUDE.md` | regras do dono, comandos, armadilhas, estado atual |
| `documentacao/sistemas.md` | cada sistema por dentro, com os arquivos |
| `documentacao/arquitetura.md` | autoloads, fluxo de cenas, pastas, desempenho |
| `documentacao/historico.md` | o que mudou em cada versão |
| `documentacao/controles.md` · `instalacao.md` | teclas · instalar e exportar |
| `documentacao/tabela_de_forca.md` · `tabela_de_pontos.md` | medições de força e de pontos |
| `documentacao/relatorio_de_testes.md` | resultado dos testes |
| `documentacao/pedidos_do_dono/`, `prompts_v6/`, `prompts_v6_1/` | os pedidos na íntegra e o andamento |

# Parte 1 — O jogo explicado e as regras

Você vai me ajudar a desenvolver o meu jogo, **DEADLINE: SKATE OR DIE** (eu chamo de "BODE").
Abaixo está tudo o que você precisa saber: a ideia, como o jogo está hoje (versão 6.3.0, dezembro
de 2026), como o código é organizado e as regras que valem para qualquer ajuda. Leia tudo antes de
responder. Se alguma coisa não estiver aqui, pergunte: não invente arquivos, funções, classes ou
sistemas que não foram descritos.

### 1. Regras para me ajudar (obrigatórias)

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

### 2. O jogo em poucas palavras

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

### 3. Tom e estética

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

### 4. História (v6)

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

### 5. Como é uma partida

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

### 6. Controles (teclado; tudo redefinível)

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

### 7. Skate e manobras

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

### 8. Luta a pé

Três botões (**Soco** J, **Chute** K, **Shape** L, em que o skate vira arma) mais as direções, com um
buffer de 1,6 s: sai o golpe liberado de sequência mais longa. Apertar durante um golpe enfileira o
próximo (cancelamento a partir de 55% do golpe). Contador de **HITS** no HUD. Começa só com o Soco; os outros também são fitas.

**14 golpes**: Soco (J), Direto (J J), Chute Frontal (K), Shape na Cara (L), Rasteira (↓ K, atordoa),
Gancho (↓ ↑ J, lança para cima), Chute Giratório (← → K), Ombrada (↑ ↑ J), Voadora (↑ ↑ K), Sequência
da Quebrada (J J K), Terremoto de Shape (↓ ↓ L) e três exclusivos: Chifrada do Bode (→ → J), Mosh da
Marrom (↑ ↓ K) e Tijolada do Tijolo (↓ ↓ J).

### 9. Os 6 skatistas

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

### 10. Inimigos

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

### 11. Chefes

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

### 12. Fases e lugares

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

### 13. Mapa da cidade e pistas bônus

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

### 14. Progressão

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

### 15. Interface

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

### 16. Áudio

Tudo original, sintetizado por um script Python (`ferramentas/gerar_audio.py`), sem amostras de
terceiros: trilha punk que acelera em quatro etapas com o relógio da fase (troca no compasso, em camadas), uma
faixa por chefe, uma de minichefe e três do Sufoco, com relógio de batida, 23 efeitos (rodas e grind em loop com tom pela velocidade, ollie,
impactos, explosão, zumbis, viatura...), sons ambientes por lugar e 8 sons de interface. Opção de
**som lo-fi** (caixinha de som velha). A cena de morte abafa o mundo com um passa-baixa.

### 17. Tecnologia e organização do código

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

### 18. Testes e ferramentas

- Executor próprio (`testes/executar_testes.tscn`): carrega **todos** os scripts, cenas e recursos do
  projeto (pega referência quebrada e script que não compila), roda as suítes unitárias e, no fim,
  partidas simuladas na cena real (integração). Hoje: **336 testes, 53.633 verificações**; resultado em `relatorio_de_testes.md`
  (~3 min em processos simultâneos; há um modo rápido sem a integração, ~10 s).
- `Validacoes` confere a integridade de todos os dados (sequências duplicadas, referências que não
  existem, valores fora de faixa).
- Ferramentas de QA tiram capturas de tela por roteiro (loja, mapa, pausa, cutscenes, rostos, morte...)
  para conferir o visual. O QA **nunca grava o salvamento do jogador**.

### 19. Armadilhas conhecidas do GDScript (Godot 4.8) neste projeto

- Evite lambdas de várias linhas dentro de argumentos de chamada; use um método.
- `var x := [a, b][i]` não infere tipo: declare o tipo.
- `"%d" % texto` com String dá erro: use `%s`.
- Timers que precisam correr com o jogo pausado: `get_tree().create_timer(t, true, true)`.
- Objetos 3D clicáveis precisam de `get_viewport().physics_object_picking = true`.
- `grab_focus` adiado num controle que pode sair da árvore dá erro: os menus usam um `_focar(controle)`.
- Pontos de trilho são locais: converta com `global_transform * ponto`.

### 20. Estado atual e onde a ajuda é útil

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

# Parte 2 — Catálogo do que existe

Tirado dos arquivos de `dados/`: é o que o jogo usa. Se um número de outra seção for diferente, vale o daqui.

### Manobras (41)

Direções e botões na ordem em que se aperta.

| Classe | Manobra | Como sai | Pontos | Só de | O que é |
|---|---|---|---|---|---|
| Fácil | Ollie | Pulo | 50 | — | O pulo que começou tudo. Bata o tail e suba. Cada ollie solta um pequeno impacto. |
| Fácil | Boneless | Flip | 70 | — | Segura o shape com a mão e pula com o pé de trás. Simples e estiloso. |
| Fácil | Shove-it | Giro | 80 | — | O shape gira 180° embaixo dos pés, sem pop. |
| Fácil | Manual | Grind | 100 | — | Equilibre nas rodas de trás. Mantém o combo vivo no chão. Equilibre com ↑ e ↓. |
| Fácil | Nose Manual | ↑ Grind | 120 | — | Manual nas rodas da frente. Mais difícil, mais pontos. |
| Média | 50-50 Grind | Grind | 150 | — | Os dois trucks raspando no corrimão. Equilibre com ← e →. |
| Média | Pop Shove-it | ↓ Giro | 180 | — | Shove-it com pop: mais alto, mais limpo. |
| Média | Frontside Shove-it | → Giro | 190 | — | Shove-it para o outro lado, com o peito aberto para a rua. |
| Média | Heelflip | → Flip | 200 | — | Flip com o calcanhar, girando para o lado oposto do kickflip. |
| Média | Kickflip | ← Flip | 200 | — | O clássico: o shape gira uma volta completa no eixo longo. |
| Média | 180 Ollie | ← Giro | 220 | — | Corpo e skate giram meia volta juntos. Você aterrissa de fakie. |
| Média | Impossible | ↑ Flip | 240 | — | O shape dá a volta enrolado no pé de trás. |
| Difícil | Nosegrind | ↑ Grind | 330 | — | Grind apenas no truck da frente. |
| Difícil | Boardslide | → Grind | 350 | — | Deslize com o meio do shape atravessado no corrimão. |
| Difícil | 360 Shove-it | ↓ ↓ Giro | 420 | — | O shape gira uma volta inteira embaixo dos pés. |
| Difícil | Heelflip Duplo | → → Flip | 430 | — | Duas voltas completas de heelflip. |
| Difícil | Kickflip Duplo | ← ← Flip | 430 | — | Duas voltas completas de kickflip. |
| Difícil | 360 Ollie | ← ← Giro | 440 | — | Corpo e skate dão uma volta inteira no ar. |
| Difícil | Varial Heelflip | ↓ → Flip | 450 | — | Heelflip combinado com frontside shove-it. |
| Difícil | Varial Kickflip | ↓ ← Flip | 450 | — | Kickflip combinado com pop shove-it. |
| Difícil | Hardflip | ↑ ↓ Flip | 480 | — | O shape passa na vertical entre as pernas. Feio e lindo ao mesmo tempo. |
| Especialista | Smith Grind | ↓ ← Grind | 650 | — | Grind no truck de trás: peso todo na rabeta, nariz torto no ar. |
| Especialista | Inward Heelflip | ↑ ↓ → Flip | 780 | — | Heelflip com giro para dentro. |
| Especialista | 360 Flip | ↓ ↓ ← Flip | 800 | — | O tre flip: kickflip com 360 shove-it. A manobra mais bonita do skate. |
| Especialista | Laser Flip | ↓ ↓ → Flip | 850 | — | Heelflip com 360 frontside shove-it. Pouquíssimos acertam. |
| Especialista | Bigspin Flip | ← ↓ ← Flip | 900 | — | Flip com 360 shove-it enquanto o corpo gira 180°. |
| Especialista | Entrega 540 | → → Giro | 900 | Corre | Exclusiva do Corre: 540 com a bag térmica girando junto. Família GIRO, empurra muito. |
| Especialista | Pião 540 | ↓ ↑ Giro | 900 | Fominha | Exclusiva do Fominha: volta e meia fechado que nem pião, braço colado e um pé só no shape. Família GIRO. |
| Especialista | Rata Flip | → ← Flip | 1.000 | Rata | Exclusiva da Rata: duplo flip com meio giro do shape, limpo e certeiro. Família FLIP. |
| Lendária | Kickflip Triplo | ← Flip ← ← Flip | 1.600 | — | Três voltas de kickflip. Precisa de MUITO tempo no ar. |
| Lendária | Darkslide | ↑ ↓ Flip ↑ Grind | 1.800 | — | Grind com o shape de cabeça para baixo. Lendário e destruidor de lixa. |
| Lendária | Bode Flip | ↑ ↓ Flip ← → Giro | 2.000 | — | Manobra assinatura do Bode: triplo flip com giro completo do corpo. Lendária. |
| Lendária | Ghetto Bird | ↑ Giro ↓ ↓ Flip | 2.200 | — | Hardflip com 180 de corpo. Manobra de rua pura. |
| Lendária | 900 do Apocalipse | ← → Giro ← → Giro Flip | 2.500 | — | Duas voltas e meia no ar. Só para quem tem rampa grande e coragem. |
| Maldita | Chifrada do Capeta | ← → Flip ↑ Giro Maldita | 6.000 | Bode | Exclusiva do Bode. Recolhe o corpo e dá a cabeçada: um bode de fumaça verde atravessa a rua. |
| Maldita | Embargo Total | ↓ ↓ Flip → Giro Maldita | 6.000 | Tijolo | Exclusiva do Tijolo. Cruza os braços, junta os punhos e marreta: um muro sobe em volta e desaba. |
| Maldita | Entrega Final | → → Giro ← Flip Maldita | 6.000 | Corre | Exclusiva do Corre. Pilota uma moto que não existe mais e joga a bag: a rua inteira vira marmita. |
| Maldita | Rei dos Ratos | → ← Giro ↓ Flip Maldita | 6.000 | Rata | Exclusiva da Rata. Gira o shape na ponta do dedo e chama a maré: os ratos jogam todo mundo pro alto. |
| Maldita | Roda Infernal | ↑ ↑ Giro ↓ Flip Maldita | 6.000 | Marrom | Exclusiva da Marrom. Deita no ar, vira hélice e abre a roda: sombras giram e o amplificador estoura. |
| Maldita | Skate or Die | ↑ ↓ Flip Giro Maldita | 6.000 | — | Ergue o shape acima da cabeça e crava no chão. Uma caveira de shapes quebrados sobe e fecha a boca. |
| Maldita | Só Mais Uma | ↓ ↑ Flip ← Giro Maldita | 6.000 | Fominha | Exclusiva do Fominha. Enrola o corpo, puxa a corda e solta: um pião gigante varre a rua inteira. |

### Combos especiais (8)

| Combo | Manobras | Dano | Pontos | O que faz |
|---|---|---|---|---|
| Bode Expiatório | Manual → Bode Flip | ×3,5 | 8.000 | Sai de um manual direto para o Bode Flip. Lendário. |
| Fogo Cruzado | Kickflip → Heelflip | ×1,6 | 500 | Kickflip seguido de heelflip incendeia o asfalto. |
| Furacão Podre | 360 Shove-it → 360 Ollie | ×2 | 1.500 | Giro de prancha e giro de corpo criam um redemoinho mortal. |
| Fúria Punk | Varial Kickflip → Varial Heelflip → Laser Flip | ×2,8 | 3.500 | Três variais em sequência. A plateia morta-viva vai ao delírio. |
| Linha de Rua | Ollie → Kickflip → 50-50 Grind | ×1,5 | 800 | Ollie, kickflip e um 50-50: a linha mais clássica de qualquer pico. |
| Rei do Corrimão | 50-50 Grind → Boardslide | ×1,8 | 1.200 | Dois grinds em sequência eletrificam tudo ao redor. |
| Sexta-Feira 13 | 13 manobras no mesmo combo | ×3 | 6.666 | Treze manobras no mesmo combo. Azar dos zumbis. |
| Trindade do Asfalto | Kickflip → Heelflip → 360 Flip | ×2,2 | 2.000 | Kickflip, heelflip e 360 flip: a santíssima trindade do street. |

### Golpes a pé (14)

| Golpe | Dano-base | Pontos | Só de | Como sai e o que faz |
|---|---|---|---|---|
| Soco | 1 | 40 | — | Jab rápido. O básico de quem desceu do skate. |
| Rasteira | 1,3 | 120 | — | ↓ CHUTE: derruba e atordoa todo mundo em volta. |
| Direto | 1,4 | 70 | — | Jab e direto encadeados: aperte SOCO duas vezes. |
| Chute Frontal | 1,5 | 80 | — | Chute que empurra o zumbi para longe. |
| Ombrada | 1,9 | 200 | — | ↑ ↑ SOCO: atropela a horda com o ombro. |
| Mosh | 2,2 | 400 | Marrom | ↑ ↓ CHUTE: exclusivo da Marrom. Pula na roda e cai com tudo: todo mundo em volta fica tonto. |
| Shape na Cara | 2,2 | 220 | — | SHAPE: tira o skate das costas e acerta de lado. |
| Gancho | 2,3 | 150 | — | ↓ ↑ SOCO: arremessa o zumbi para o alto. |
| Chute Giratório | 2,4 | 260 | — | ← → CHUTE: giro completo que varre tudo em volta. |
| Chifrada | 2,6 | 300 | Bode | → → SOCO: exclusivo do Bode. Abaixa a cabeça e atropela no peito, jogando longe. |
| Voadora | 2,8 | 250 | — | ↑ ↑ CHUTE: avança voando com os dois pés na frente. |
| Tijolada | 3 | 400 | Tijolo | ↓ ↓ SOCO: exclusivo do Tijolo. Soca o chão e a onda derruba quem estiver em volta. |
| Terremoto de Shape | 3,2 | 600 | — | ↓ ↓ SHAPE: bate o skate no chão e abre uma cratera. |
| Sequência da Quebrada | 3,6 | 500 | — | SOCO SOCO CHUTE: jab, direto e um giratório de finalização. |

### Skatistas (6)

- **Bode**, o equilibrado: "Cresceu nessa rua. Faz de tudo um pouco e não cai fácil." Skatista do bairro desde moleque. Equilibrado em tudo: anda, briga e manobra na média. Atributos: —. Passiva **Teimosia**: A cada 25 s, a primeira queda vira um "se segurou": não cai e o combo continua. Exclusivo: Chifrada. Poder: Berro do Bode. Como libera: liberado desde o começo.
- **Corre**, o entregador: "O mundo acabou, mas o pedido ainda está no prazo." Faz entrega de app no meio do apocalipse. Muito rápido, e a bag térmica carrega mais coisa: pega itens de mais longe e acha mais caçambas. Atributos: velocidade máxima +0,15, aceleração +0,15, raio de coleta +0,2, chance de item extra +0,06, vida máxima −10. Passiva **Entrega Expressa**: Cada latinha pega dá +4% de velocidade por 4 s (acumula até 6 vezes). Exclusivo: Entrega 540. Poder: Marmitas-Bomba. Como libera: conquista Maratonista ou 1.200 latinhas.
- **Fominha**, o moleque: "Só mais uma. Depois eu vou. Mentira." Tem uns 10 anos e não larga a pista pra ninguém. Leve e solto no ar; quem joga no ritmo da música vai longe com ele. Atributos: manuseio +0,12, controle aéreo +0,1, vida máxima −15, dano a pé −0,15. Passiva **No Ritmo**: Manobra que termina na batida vale +12% de dano e pontos, até +60%. Fora dela perde um degrau. O círculo no chão marca a hora. Exclusivo: Pião 540. Poder: Piões. Como libera: conquista Não Larga a Pista ou 1.600 latinhas.
- **Marrom**, a punk: "Indígena, punk e barulhenta. Resolve no braço e pede bis." Guitarrista da cidade, debochada e brava. O apelido vem do primeiro amplificador, uma caixa marrom de feira. No braço ela é a melhor: socos e chutes doem muito mais. Atributos: dano a pé +0,35, chance crítico +0,08, dano +0,05, vida máxima +10. Passiva **Pogo**: Golpes a pé em sequência batem cada vez mais forte: +10% por acerto, até +60%. Exclusivo: Mosh. Poder: Microfonia. Como libera: conquista Brigona ou 2.000 latinhas.
- **Rata**, a técnica: "Pequena, rápida e técnica. Ninguém pega, ninguém repete." Pequena, rápida e técnica. Aguenta pouco, mas ninguém a alcança e as manobras saem limpas. Atributos: velocidade máxima +0,12, manuseio +0,1, vida máxima −20. Passiva **Variedade**: Cada manobra DIFERENTE no combo vale +6% de pontos e dano (até +60%). Repetir não soma. Exclusivo: Rata Flip. Poder: Ratazanas. Como libera: conquista Manobreira ou 900 latinhas.
- **Tijolo**, o parede: "Anda devagar porque o chão é que sai da frente." Grandão e teimoso. Mais lento, mas aguenta tudo, bate com força e abre espaço no braço. Atributos: vida máxima +40, redução dano +0,1, velocidade máxima −0,08, raio do impacto +0,15, dano a pé +0,15. Passiva **Muralha**: A pé leva 30% menos dano, e quem bate nele é empurrado para trás. Exclusivo: Tijolada. Poder: Chuva de Tijolos. Como libera: conquista Caçador de Chefes ou 1.500 latinhas.

### Melhorias de carta (29)

| Nome | Nível máximo | O que faz | Marcos |
|---|---|---|---|
| Aterrissagem Sísmica | 5 | Aterrissar depois de bastante tempo no ar cria uma onda de choque. | nível 3, **Réplica**: Uma segunda onda sai logo depois da primeira.; nível 5, **Cratera**: O pouso deixa o chão queimando por 2,5 s. |
| Capacete Rachado | 5 | Melhor rachado do que nenhum. Aumenta a vida máxima. | nível 3, **Cabeçada**: Levou pancada? Você devolve uma cabeçada em 3 m.; nível 5, **Último gás**: Abaixo de 25% da vida, recupera 30% (a cada 60 s). |
| Corrente de Combos | 5 | Cada manobra no combo aumenta mais o multiplicador. | nível 3, **Puxão**: A cada 4 manobras no combo, puxa 4 zumbis até você.; nível 5, **Combo guardado**: O próximo combo começa com metade do multiplicador. |
| Energético Vencido | 5 | Regenera vida continuamente. Validade é só um número. | nível 3, **Gole de abate**: Cada abate cura 1 de vida.; nível 5, **Ligado no 220**: Com a vida cheia, as manobras dão +25% de dano. |
| Escudo de Bueiro | 4 | Uma tampa de bueiro presa nas costas bloqueia golpes periodicamente. | nível 3, **Estilhaços**: O escudo quebra jogando estilhaços em 6 zumbis.; nível 4, **Tampa arremessada**: Ao voltar, a tampa voa em 3 zumbis. |
| Estilo Lendário | 5 | Manobras de classe Difícil ou superior causam ainda mais dano. | nível 3, **Aplauso**: Difícil para cima solta um segundo anel, mais largo.; nível 5, **Plateia parada**: Difícil para cima deixa a plateia tonta por 1,2 s. |
| Fôlego de Combo | 5 | Mais tempo para emendar a próxima manobra. | nível 3, **Segundo fôlego**: A cada 5 manobras no combo você recupera 5% da vida.; nível 5, **Combo teimoso**: A cada 12 s, uma pancada não quebra o combo. |
| Freada Brusca | 4 | Parar de repente também é um golpe. | nível 3, **Freada que puxa**: Antes da onda, puxa quem está em volta.; nível 4, **Freada dupla**: A onda da freada sai duas vezes. |
| Giro Mortal | 5 | Manobras com giro de 360° ou mais criam um anel de lâminas giratórias. | nível 3, **Lâminas longas**: O anel de lâminas alcança 4,8 m.; nível 5, **Lâminas soltas**: No fim, as lâminas voam em 7 m. |
| Ímã de Geladeira | 5 | Atrai experiência e latinhas de mais longe. | nível 3, **Ímã de latinha**: Puxa latinhas, curas e fitas de muito longe.; nível 5, **Pulso de gemas**: A cada 20 gemas, um pulso de dano em 5 m. |
| Impacto Amplo | 5 | As ondas de impacto das manobras alcançam mais longe. | nível 3, **Puxão da onda**: A onda puxa os zumbis antes de empurrar.; nível 5, **Onda que fica**: Uma onda menor bate no mesmo lugar meio segundo depois. |
| Joelheiras Remendadas | 5 | Reduz todo dano recebido. | nível 3, **Queda de joelho**: Cair vira golpe: uma onda de 3,5 m.; nível 5, **Troco**: Quem te acerta leva de volta e fica tonto. |
| Leitura de Rua | 5 | Aprenda mais rápido com cada zumbi derrubado. | nível 3, **Lição de rua**: A explosão de nível fica maior: 10 m.; nível 5, **Embalo de nível**: Depois de subir de nível, 8 s com +35% de dano. |
| Lixa Afiada | 8 | Sua lixa corta como navalha. Todas as manobras causam mais dano. | nível 3, **Corte duplo**: A onda corta de novo 0,2 s depois, com metade do dano.; nível 8, **Corte explosivo**: A segunda onda explode, maior e com dano cheio. |
| Mola no Shape | 4 | Ollie mais alto e com direção no ar: sobra tempo para manobra difícil. | nível 3, **Queda pesada**: Pousar depois de 0,5 s no ar joga os zumbis para cima.; nível 4, **Planar**: Na descida do ollie você plana por um instante. |
| Nitro Punk | 4 | Combos de 4+ manobras ativam um turbo de velocidade e dano de atropelo. | nível 3, **Escapamento**: O turbo começa com uma explosão de 4 m.; nível 4, **Sem freio**: Cada abate no turbo dá mais 0,4 s dele. |
| Olho de Lince | 5 | Acerte o ponto fraco dos zumbis com mais frequência. | nível 3, **Ricochete**: O crítico salta para mais 1 zumbi.; nível 5, **Ricochete em cadeia**: O crítico salta para mais 4 zumbis. |
| Olho Grande | 5 | Mais latinhas, e cada uma ainda tem um gole dentro. | nível 3, **Latinha arremessada**: Pegou latinha? Ela voa no zumbi mais perto.; nível 5, **Latinha explosiva**: A latinha arremessada explode em 2,6 m. |
| Pancada Brutal | 5 | Acertos críticos arrebentam muito mais. | nível 3, **Crítico tonto**: Quem leva crítico fica tonto por 1,2 s.; nível 5, **Golpe final**: Crítico derruba na hora quem fica abaixo de 35% da vida. |
| Pé de Borracha | 4 | Sola que gruda: segura uma queda e equilibra melhor. | nível 3, **Sola grudada**: Manual e grind batem 50% mais forte.; nível 4, **Quique**: A queda evitada volta em 10 s e solta uma onda. |
| Pés Ligeiros | 5 | Manobras executadas mais rápido: dá tempo de encaixar mais no ar. | nível 3, **Manobra dobrada**: A cada 3 manobras, uma bate duas vezes.; nível 5, **Pé quente**: Concluir manobra te protege por 0,4 s (a cada 2,5 s). |
| Rastro de Borracha | 4 | A roda canta tanto que o asfalto pega fogo por onde você derrapa. | nível 3, **Borracha derretida**: O rastro gruda: quem pisa fica tonto.; nível 4, **Rastro que explode**: No fim da derrapada o rastro explode. |
| Remada Forte | 5 | Cada remada empurra muito mais. | nível 3, **Lufada**: Cada remada solta uma lufada que empurra quem está perto.; nível 5, **Remada cortante**: A remada deixa um rastro que corta por 1,5 s. |
| Roda Reserva | 3 | Uma rodinha a mais no bolso: mais uma derrapada antes de esperar. | nível 2, **Troco de roda**: Cada abate devolve 0,3 s da recarga da derrapada.; nível 3, **Arrancada**: A derrapada explode o lugar de onde você saiu. |
| Rodas Elétricas | 5 | Cada manobra solta raios que saltam para zumbis próximos. | nível 3, **Choque tonto**: O raio deixa tonto por 0,7 s.; nível 5, **Raio dobrado**: A descarga sai duas vezes. |
| Rolamentos Turbinados | 5 | Rolamentos lubrificados com óleo de motor queimado. | nível 3, **Atropelo pesado**: O atropelo bate em dobro e joga longe.; nível 5, **Cometa**: Acima de 11 m/s cada atropelo explode em 2,4 m. |
| Skate Flamejante | 5 | Suas manobras incendeiam os zumbis atingidos e você deixa um rastro de fogo em alta velocidade. | nível 3, **Fogo que pega**: Zumbi que morre queimando passa o fogo para os vizinhos.; nível 5, **Asfalto em brasa**: O rastro de fogo sai já a 5 m/s e dura o dobro. |
| Trevo Podre | 4 | Zumbis deixam cair itens de cura e ímãs com mais frequência. | nível 3, **Trevo-bomba**: 10% dos abates explodem em 2,6 m.; nível 4, **Quarta folha**: Toda escolha de nível vem com uma carta a mais. |
| Trucks Soltos | 5 | Afrouxe os parafusos: curva como cobra e para quase na hora. | nível 3, **Curva cortante**: Curva fechada em velocidade corta em volta do skate.; nível 5, **Freada seca**: Frear forte solta uma onda que derruba a frente. |

### Poderes (17)

| Nome | Nível máximo | O que faz | Marcos |
|---|---|---|---|
| Berro do Bode | 5 | Exclusivo do Bode: um BÉÉÉ tão alto que empurra a horda e deixa todo mundo tonto. | nível 3, **Berro que joga**: O berro joga os zumbis para cima.; nível 5, **Bis**: O berro sai duas vezes. |
| Boombox Pirata | 5 | Larga uma boombox no chão: cada batida do grave empurra e machuca quem estiver perto. | nível 3, **Grave tonto**: O grave deixa tonto por 0,5 s.; nível 5, **Dueto**: Duas caixas por vez, uma de cada lado. |
| Cachorro Punk | 5 | Um vira-lata de coleira de spike te segue e morde qualquer zumbi que aparecer. | nível 3, **Dupla de rua**: Mais um vira-lata na turma.; nível 5, **Mordida que espalha**: A mordida acerta todo mundo em 2 m. |
| Câmera Lenta | 5 | Combo de 5 ou mais: o mundo desacelera e as manobras machucam mais. Vídeo de skate dos anos 90. | nível 3, **Câmera ligeira**: A câmera lenta entra já no combo de 4.; nível 5, **Corta!**: No fim da câmera lenta, uma onda de 8 m. |
| Chuva de Tijolos | 5 | Exclusivo do Tijolo: tijolos caem do céu na cabeça dos zumbis por perto. | nível 3, **Tijolo que quebra**: O tijolo estilhaça em 2,6 m.; nível 5, **Muro inteiro**: Cai o dobro de tijolos. |
| Clone Fantasma | 5 | Um eco fantasma seu repete cada manobra logo depois, no mesmo lugar. | nível 3, **Eco que puxa**: O eco puxa os zumbis para dentro dele.; nível 5, **Eco do eco**: O eco repete duas vezes. |
| Corrente com Cadeado | 5 | Zumbi chegou perto? A corrente com cadeado gira em volta e manda ele embora. | nível 3, **Cadeado pesado**: O cadeado joga os zumbis para cima.; nível 5, **Volta larga**: Uma segunda volta alcança 5,6 m. |
| Corrimão Elétrico | 5 | Gambiarra na fiação: no grind, raios pulam do trilho para os zumbis em volta. | nível 3, **Trilho que prende**: Os raios deixam tonto por 0,8 s.; nível 5, **Curto-circuito**: Sair do trilho explode em 4,5 m. |
| Latas-Bomba | 5 | Latas de spray viram granadas caseiras: você arremessa no zumbi mais perto. | nível 3, **Lata dupla**: Duas latas por arremesso.; nível 5, **Lata de fragmento**: Cada lata solta 3 explosões menores. |
| Marmitas-Bomba | 5 | Exclusivo do Corre: em alta velocidade, larga marmitas para trás que explodem na cara da horda. | nível 3, **Marmita quente**: A explosão deixa fogo no chão.; nível 5, **Combo da casa**: Larga 3 marmitas por vez. |
| Microfonia | 5 | Exclusivo da Marrom: o amplificador nas costas solta anéis de microfonia (dobra a pé). | nível 3, **Quarto anel**: Mais um anel, o maior de todos.; nível 5, **Zumbido**: Os anéis deixam tonto por 0,6 s. |
| Piões | 5 | Exclusivo do Fominha: a cada 4 batidas da música sai um pião que ricocheteia de zumbi em zumbi. | nível 3, **Fieira dupla**: Mais um pião por vez.; nível 5, **Pião-bomba**: Quando para, o pião explode em 2,8 m. |
| Ratazanas | 5 | Exclusivo da Rata: as ratazanas do esgoto saem correndo e mordem os zumbis. | nível 3, **Ninhada**: Mais duas ratazanas por vez.; nível 5, **Rato-bomba**: A mordida explode em 2,2 m. |
| Rojão no Ollie | 5 | Todo ollie solta um rojão teleguiado no zumbi mais perto. | nível 3, **Rojão duplo**: Mais um rojão por ollie.; nível 5, **Rojão de vara**: A explosão solta 3 faíscas que caçam outros zumbis. |
| Shape-Bumerangue | 5 | A pé, você arremessa o shape como bumerangue: acerta na ida e na volta. | nível 3, **Também no skate**: O bumerangue sai também em cima do skate.; nível 5, **Bumerangue duplo**: Dois shapes, um para cada lado. |
| Spray Tóxico | 5 | Em manual ou grind você solta uma nuvem tóxica que corrói quem passar nela. | nível 3, **Nuvem grossa**: As nuvens ficam 50% maiores.; nível 5, **Spray solto**: Também solta nuvem andando acima de 7 m/s. |
| Trilha de Gasolina | 5 | O tanque vaza: no skate você deixa poças de gasolina, e cada manobra põe fogo nelas. | nível 3, **Poça larga**: As poças ficam 50% maiores.; nível 5, **Gasolina explosiva**: A poça acesa explode antes de queimar. |

### Fusões (5)

| Nome | Nível máximo | O que faz | Origem |
|---|---|---|---|
| Inferno de Rojão | 1 | FUSÃO de Trilha de Gasolina + Rojão no Ollie: dois rojões por ollie e cada explosão vira um lago de fogo. | nasce de Trilha de Gasolina + Rojão no Ollie |
| Matilha Fantasma | 1 | FUSÃO de Cachorro Punk + Clone Fantasma: três cães fantasmas mordem mais forte. | nasce de Cachorro Punk + Clone Fantasma |
| Nuvem Química | 1 | FUSÃO de Spray Tóxico + Latas-Bomba: as latas explodem em nuvens tóxicas e o spray fica enorme. | nasce de Spray Tóxico + Latas-Bomba |
| Shape Acorrentado | 1 | FUSÃO de Corrente + Shape-Bumerangue: um shape preso na corrente gira em volta de você sem parar. | nasce de Corrente com Cadeado + Shape-Bumerangue |
| Show de Alta Tensão | 1 | FUSÃO de Boombox + Corrimão Elétrico: cada batida do grave solta raios em cadeia. | nasce de Boombox Pirata + Corrimão Elétrico |

### Inimigos (6)

| Tipo | Vida | Velocidade | Dano | XP | Pontos | Como é |
|---|---|---|---|---|---|---|
| Corredor | 14 | 6,2 | 6 | 1 | 70 | Era maratonista. Ainda é. Rápido, agressivo e dá botes. |
| Zumbi Comum | 24 | 2,3 | 8 | 1 | 50 | Lento e fraco, mas nunca está sozinho. Vem em bandos. |
| Bombado | 30 | 3,2 | 32 | 2 | 120 | Inchado de gás tóxico. Explode perto de você — e também ao morrer. Use isso a seu favor. |
| Cuspidor | 32 | 2,7 | 10 | 3 | 150 | Mantém distância e cospe ácido. Não fique parado. |
| Mutante | 95 | 3,9 | 15 | 5 | 400 | Algo deu muito errado aqui. Se move de forma imprevisível e salta sobre a vítima. |
| Tanque | 160 | 1,6 | 22 | 6 | 300 | Pedreiro gigante. Lento, muita vida e uma pancada que derruba. |

### Chefes e minichefes (11)

Vida antes dos multiplicadores de fase, dificuldade e ciclo.

| Nome | Papel | Vida | Formas e golpes | Como é |
|---|---|---|---|---|
| O Açougueiro | minichefe | 3.800 | **Balcão aberto**: investida, giro cutelo, varrida<br>**Ganchos**: puxão, giro cutelo | Ainda usa o avental do mercadinho. E o cutelo. |
| O Inchado | minichefe | 5.000 | **Cheio**: vômito em leque, poça tóxica<br>**A metade rápida**: investida, onda circular | Uma bolha ambulante de bile tóxica. |
| O Salva-Vidas | minichefe | 5.400 | **De plantão**: apito, boia, barrigada<br>**Nado no seco**: nado, barrigada | Nunca salvou ninguém. Continua de plantão, bronzeado e apitando. |
| O Vulto | minichefe | 5.600 | **Um**: teleporte, investida, varrida<br>**Três**: divisão, varrida | Uma sombra com garras. Some e reaparece onde você menos espera. |
| Brutamontes | minichefe | 5.700 | **Na porta**: salto esmagador, pancada, onda circular<br>**Taco de poste**: varrida, salto esmagador | Ex-segurança de balada. Salta e esmaga. |
| O Zelador | chefe | 13.600 | **O turno da noite**: varrida, pancada, invocar<br>**De quatro pelo corredor**: investida, salto esmagador, onda circular<br>**Os esfregões acordaram**: esfregoes vivos, giro cutelo, onda circular | Cuidou da pista por 30 anos. Agora cuida dela para sempre. Varre tudo com sua vassoura gigante. |
| Rei do Trânsito | chefe | 17.300 | **Blindado de porta**: investida, chuva de destroços, varrida<br>**Farol alto**: sequência, onda circular, investida<br>**Perda total**: capotagem, salto esmagador, onda circular | Fundiu-se com as ferragens de um engavetamento. Usa portas de carro como armadura. |
| O Pro Morto | chefe | 17.600 | **Volta de aquecimento**: cópia da manobra, investida, onda circular, invocar<br>**Um só com o skate**: salto esmagador, varrida, investida<br>**O sorriso do cartaz**: sorriso, chuva de destroços, vômito em leque, onda circular | A lenda do skate local. Morreu fazendo o que amava. Voltou fazendo o que amava: destruindo. |
| O Glubão | chefe | 18.600 | **Mascote cheio**: quicada, rolo, encher<br>**Furado**: jato de glub, quicada, poça tóxica<br>**Só a casca**: gêiser de Glub, onda circular, jato de glub | O mascote inflável do parque. Remendado, sorridente e cheio de Glub até a tampa. |
| A Prensa | chefe | 19.000 | **Operário padrão**: pancada em linha, onda circular, invocar<br>**O braço manda**: puxão, giro cutelo, pancada em linha<br>**Linha de montagem**: linha de montagem, poça tóxica, onda circular | Um operário mutado com um braço hidráulico. Esmaga tudo em linha reta. |
| Mãe do Metrô | chefe | 19.900 | **Atrás das pernas**: invocar, emergir, poça tóxica<br>**Leve demais**: bote da grade, vômito em leque, onda circular<br>**Linha final**: vagao sem fim, emergir, vômito em leque | Uma coisa de muitas pernas que vive nos túneis. Ela pariu metade da horda. |

### Fases (6)

| # | Fase | Relógio | Minichefe | Chefe | Metas de estrelas | Como é |
|---|---|---|---|---|---|---|
| 1 | A Pista Velha | 6:00 | O Açougueiro | O Zelador | 33.000 / 140.000 / 850.000 | A pista abandonada do bairro, do fim de tarde até a madrugada. Rampas, corrimãos e muito zumbi. |
| 2 | Pizzaria 24h | 7:00 | O Inchado | Rei do Trânsito | 45.000 / 180.000 / 900.000 | A maior pizzaria da cidade, aberta até o fim do mundo: cozinha gigante, fornos que lançam, balcões de inox, motos de entrega e a placa no telhado. |
| 3 | Metrô Linha Final | 8:00 | Brutamontes | Mãe do Metrô | 65.000 / 225.000 / 905.000 | Estação a céu aberto em dois andares: escadas rolantes para grind, trens parados, um trem que passa sem parar, túneis escuros e o trilho energizado. |
| 4 | Glub Park | 8:30 | O Salva-Vidas | O Glubão | 78.000 / 285.000 / 1.800.000 | O parque aquático da Glub Cola, fechado desde o recall: piscinas secas que viraram bowl, rio sem água, quatro tobogãs para descer no grind e uma onda verde que ninguém desligou. |
| 5 | Usina Nuclear | 9:00 | O Vulto | A Prensa | 83.000 / 385.000 / 2.250.000 | A usina que fazia o ingrediente do refri: passarelas para ir pulando, tanques, esteiras, piscinas verdes e a torre de resfriamento que virou bowl. |
| 6 | Marco Zero | 10:00 | Brutamontes | O Pro Morto | 110.000 / 570.000 / 2.500.000 | O que sobrou da cidade depois que a usina explodiu: prédios caídos viraram rampas, fogo por todo lado e a cratera que virou o último bowl. O Pro Morto espera lá no fundo. |

### Dificuldades (3)

| Nome | Frase | Zumbis | Vida | Dano | Latinhas |
|---|---|---|---|---|---|
| Rolê | Só dar um rolê. Dá tempo de errar. | ×0,65 | ×0,9 | ×0,7 | ×0,8 |
| Quebrada | A rua como ela é. | ×0,85 | ×1 | ×0,85 | ×1 |
| Deadline | Eles combinam ataque. Paga melhor. | ×1 | ×1,05 | ×1 | ×1,5 |

### Garagem (89 peças)

#### Shapes (45)

| Peça | Raridade | Como consegue | Atributos | Efeito | Conjunto | Como é |
|---|---|---|---|---|---|---|
| Shape da Loja | Comum | desde o começo | — | — | — | Shape genérico comprado na última loja que ainda estava aberta. |
| Caveira Punk | Comum | 400 latinhas | manuseio +0,08 | — | — | Leve e responsivo. Manobras saem mais rápido. |
| Xadrez Velho | Comum | 600 latinhas | estabilidade +0,05, controle aéreo +0,15 | — | — | Shape old school largo: estável no ar e na aterrissagem. |
| Caixote | Comum | 700 latinhas | manuseio +0,05 | — | — | Três ripas, dois pregos e um carimbo de laranja. |
| Tábua de Feira | Comum | 700 latinhas | estabilidade +0,04 | — | — | Saiu da barraca de tomate. Ainda tem preço por quilo. |
| Bandeja de Pastel | Comum | 800 latinhas | aceleração +0,05 | — | lata velha | Alumínio com gordura de verdade. Escorrega que é uma beleza. |
| Tábua de Passar | Comum | 850 latinhas | controle aéreo +0,12, curva −0,03 | — | — | Comprida e pontuda. O paninho florido é da avó de alguém. |
| Boia Furada | Comum | 900 latinhas | estabilidade +0,06, velocidade máxima −0,02 | — | — | Murchou no verão do recall. Com remendo, ainda anda. |
| Placa de Rua | Comum | 900 latinhas | velocidade máxima +0,04 | — | lata velha | Rua Sem Saída, número nenhum. Metal amassado no capricho. |
| Porta de Geladeira | Comum | 1.000 latinhas | vida máxima +14, manuseio −0,02 | — | lata velha | Pesada, larga e com o bilhete da mãe grudado. |
| Capô Velho | Comum | 1.200 latinhas | velocidade máxima +0,05, vida máxima +6 | — | lata velha | Era de um Chevette. A faixa de corrida deixa mais rápido, juram. |
| Shape de Alvenaria | Raro | o Tijolo fez dois. um ele quebrou. | vida máxima +25, redução dano +0,04 | — | — | Shape do personagem: só sai por conquista. |
| Shape Chifrudo | Raro | o Bode sabe quem esculpiu esse. | manuseio +0,1, vida máxima +15 | — | — | Shape do personagem: só sai por conquista. |
| Shape da Entrega | Raro | o Corre guarda um na bag. | velocidade máxima +0,06, raio de coleta +0,2 | — | — | Shape do personagem: só sai por conquista. |
| Shape Hardcore | Raro | a Marrom só dá pra quem bate de frente. | dano a pé +0,12, dano +0,04 | — | — | Shape do personagem: só sai por conquista. |
| Shape da Rataria | Raro | a Rata achou no esgoto. e escondeu. | manuseio +0,15, janela de combo +0,15 | — | — | Shape do personagem: só sai por conquista. |
| Shape Recreio | Raro | o Fominha riscou com giz. não pisa na linha. | manuseio +0,1, controle aéreo +0,06 | — | — | Shape do personagem: só sai por conquista. |
| Inferno na Rua | Raro | 2.400 latinhas | manuseio +0,1, vida máxima +10 | — | fogo | Chamas pintadas à mão. Rápido e resistente. |
| Risco Biológico | Raro | 2.600 latinhas | estabilidade +0,08, vida máxima +25 | — | — | Compensado reforçado com placas de contenção. Durável. |
| Jornal de Ontem | Raro | 2.600 latinhas | manuseio +0,12, vida máxima −5 | — | — | Papel machê com a manchete do fim do mundo. |
| Caixa de Pizza | Raro | 2.800 latinhas | vida máxima +14, aceleração +0,05 | — | — | Quadrada. A tampa bate e a borda ainda tá recheada. |
| Lixa Neon | Raro | 3.000 latinhas | manuseio +0,1, velocidade máxima +0,03 | — | — | Shape clássico com risco de luz na beirada. |
| Descarga | Raro | 3.000 latinhas | manuseio +0,18, estabilidade −0,03, chance crítico +0,03 | — | — | Shape agressivo: manobras muito rápidas e mais críticos, porém menos estável. |
| Raio-X | Raro | 3.200 latinhas | controle aéreo +0,18 | — | — | Chapa do pé quebrado de alguém. O skate saiu ileso. |
| Disco Riscado | Raro | 3.300 latinhas | curva +0,12, janela de combo +0,08 | — | barulho | Redondo. Toca sempre a mesma faixa. |
| Fliperama | Raro | 3.400 latinhas | janela de combo +0,15, manuseio +0,06 | — | — | Ainda aceita ficha. A tela da ponta roda sozinha. |
| Vitral | Raro | 3.600 latinhas | estabilidade +0,06, controle aéreo +0,1 | — | — | Cacos da igreja da esquina, colados com chumbo. |
| Shape do Bode | Raro | 3.800 latinhas | manuseio +0,15, vida máxima +20, dano +0,08 | — | — | O shape assinatura. Para quem já provou o que vale. |
| Shape de Alvenaria Dourado | Épico | obra embargada, shape liberado. | vida máxima +37,5, redução dano +0,06 | latinha | — | Versão dourada do shape do personagem: só para quem fez por merecer. |
| Amplificador | Épico | segredo: Glub Park | janela de combo +0,1, dano +0,04 | empurrao | barulho | Liga no onze. O cone empurra quem tá na frente. |
| Aquário | Épico | cai do chefe O Glubão | estabilidade +0,08, vida máxima +12 | peixe | glub | Tem água, tem pedrinha e tem um peixe que não morreu direito. |
| Shape Chifrudo Dourado | Épico | só pra bode teimoso de verdade. | manuseio +0,15, vida máxima +22,5 | latinha | — | Versão dourada do shape do personagem: só para quem fez por merecer. |
| Shape da Entrega Dourado | Épico | gorjeta de quem nunca atrasou. | velocidade máxima +0,09, raio de coleta +0,3 | latinha | — | Versão dourada do shape do personagem: só para quem fez por merecer. |
| Freezer | Épico | segredo: Pizzaria 24h | vida máxima +20, estabilidade +0,04 | gelo | — | Pinga, solta fumaça e deixa o chão uma pista de gelo. |
| Shape Hardcore Dourado | Épico | arrancado da mão de cinco chefes. | dano a pé +0,18, dano +0,06 | latinha | — | Versão dourada do shape do personagem: só para quem fez por merecer. |
| Lava | Épico | cai do chefe O Pro Morto | dano +0,05, velocidade máxima +0,03 | brasa | fogo | A crosta racha e brilha. Não encosta a mão. |
| Shape da Rataria Dourado | Épico | a coroa do esgoto virou shape. | manuseio +0,23, janela de combo +0,23 | latinha | — | Versão dourada do shape do personagem: só para quem fez por merecer. |
| Shape Recreio Dourado | Épico | tocou o sinal e ninguém foi embora. | manuseio +0,15, controle aéreo +0,09 | latinha | — | Versão dourada do shape do personagem: só para quem fez por merecer. |
| TV de Tubo | Épico | cai do chefe Rei do Trânsito | janela de combo +0,2, manuseio +0,05 | chiado | barulho | Só pega um canal: o teu. |
| Asfalto Vivo | Lendário | a rua inteira, de uma vez só. | dano +0,06, velocidade máxima +0,06 | fenda | fogo | Um pedaço da rua que se quebra e se remonta no ar. |
| Caixão | Lendário | cinco mil enterros e ele é teu. | vida máxima +30, dano +0,03 | fantasma | — | A tampa abre no flip. Quem mora dentro não reclama. |
| Shape Glub Premiado | Lendário | doze latinhas douradas espalhadas pela cidade. a promoção ainda vale. | velocidade máxima +0,05, manuseio +0,1, raio de coleta +0,25, dano +0,05 | latinha | glub | Prêmio da promoção que ninguém ganhou: doze latinhas douradas, um shape. |
| Glub Pura | Lendário | ela só aparece pra quem vê o sol nascer em todo lugar. | manuseio +0,12, raio de coleta +0,25 | gosma | glub | A fórmula sem gás. Derrete, estica e volta. |
| Boca do Inferno | Maldito | ela só respeita quem não encosta no chão: trinta seguidas. | dano +0,08, vida máxima −10 | mordida | fogo | Boceja parada, baba no combo 5 e ruge no 10. |
| O Prazo | Maldito | o Marco Zero, no Deadline. sem choro. | janela de combo +0,3, vida máxima −8 | badalada | — | O ponteiro anda com o combo. Todo mundo sabe que horas são. |

#### Trucks (17)

| Peça | Raridade | Como consegue | Atributos | Efeito | Conjunto | Como é |
|---|---|---|---|---|---|---|
| Trucks de Aço | Comum | desde o começo | — | — | — | Trucks padrão. Fazem o trabalho. |
| Trucks Ocos | Comum | 450 latinhas | curva +0,15, controle aéreo +0,1 | — | — | Eixos ocos: leves e ágeis nas curvas. |
| Cabide | Comum | 500 latinhas | controle aéreo +0,12 | — | — | Do armário da avó. Ainda segura uma calça. |
| Dobradiça | Comum | 600 latinhas | curva +0,1, estabilidade +0,03 | — | — | Range em toda curva. Óleo é pra quem tem dinheiro. |
| Trucks Blindados | Comum | 650 latinhas | estabilidade +0,08, curva −0,05, vida máxima +15 | — | lata velha | Pesados e firmes. Aterrissagens seguras. |
| Garfo e Faca | Raro | 2.500 latinhas | curva +0,12, manuseio +0,05 | — | — | Um pra cada roda. A mesa já não existe. |
| Trucks de Corneta | Raro | 2.600 latinhas | curva +0,12, janela de combo +0,1 | — | barulho | Dois bocais de corneta. Apitam na curva. |
| Trucks de Latinha | Raro | 2.600 latinhas | raio de coleta +0,2, estabilidade +0,04 | — | glub | Alumínio reciclado na marra: seis latas por eixo. |
| Guidão | Raro | 2.800 latinhas | curva +0,16, aceleração +0,04 | — | — | Da bicicleta de alguém que não volta pra buscar. Com fitinha. |
| Trucks de Titânio | Raro | 3.000 latinhas | curva +0,2, estabilidade +0,05 | — | — | O melhor dos dois mundos. |
| Torneira | Raro | 3.000 latinhas | estabilidade +0,06, aderência +0,08 | — | — | Pinga. Sempre pingou. Ninguém nunca consertou. |
| Mandíbula | Épico | cai do chefe Mãe do Metrô | curva +0,12, dano +0,05 | dentada | — | Range os dentes sozinha. No corrimão, abocanha quem chega perto. |
| Mola de Colchão | Épico | 6.500 latinhas | controle aéreo +0,16, estabilidade +0,05 | quique | — | Colchão de casal, uso severo. Quem cai do lado, quica. |
| Trucks de Brasa | Épico | 7.000 latinhas | curva +0,14, dano +0,04 | — | fogo | Forjados no forno a lenha. Nunca esfriaram. |
| Mãos de Zumbi | Lendário | cem elites abatidos. alguma mão vai sobrar. | curva +0,2, vida máxima +14 | agarrao | — | Agarraram o eixo e não soltaram mais. Tamborilam quando você para. |
| Trilho de Trem | Lendário | cinco minutos de corrimão na mesma corrida. o trem agradece. | velocidade máxima +0,08, estabilidade +0,08 | descarga | — | Arrancado da Linha Final, com dormente e tudo. Corrimão vira linha viva. |
| Algema | Maldito | um chefe, no Deadline, sem cair nenhuma vez. só assim ela abre. | dano +0,08, curva −0,06 | corrente | — | A corrente segura até o combo 10. Depois, ninguém segura. |

#### Rodas (17)

| Peça | Raridade | Como consegue | Atributos | Efeito | Conjunto | Como é |
|---|---|---|---|---|---|---|
| Rodas 52mm | Comum | desde o começo | — | — | — | Rodas de street comuns. |
| Rodas Macias 60mm | Comum | 400 latinhas | aderência +0,25, aceleração +0,1, velocidade máxima −0,03 | — | — | Grudam no chão: curvas firmes e boa arrancada. |
| Rolha | Comum | 450 latinhas | aderência +0,14, velocidade máxima −0,01 | — | — | Quatro garrafas depois. Não faz barulho nenhum. |
| Rodas Duras 99A | Comum | 500 latinhas | velocidade máxima +0,1, aderência −0,1 | — | lata velha | Muito rápidas, mas escorregam nas curvas. |
| Carrinho de Mercado | Comum | 650 latinhas | aceleração +0,1, aderência −0,04 | — | — | Uma delas sempre puxa pra esquerda. É de lei. |
| Rodas de Tampinha | Raro | 2.500 latinhas | aceleração +0,12, aderência +0,08 | — | glub | Dentadas como tampa de garrafa. Mordem o chão. |
| Rodas de Vinil | Raro | 2.500 latinhas | velocidade máxima +0,06, janela de combo +0,08 | — | barulho | Dois compactos por roda. Lado B não gruda. |
| Pizza | Raro | 2.600 latinhas | aceleração +0,1, vida máxima +8 | — | — | Calabresa. Se cair no chão, ainda vale. |
| Queijo | Raro | 2.700 latinhas | aderência +0,2, aceleração +0,06 | — | — | Falta uma fatia. A Rata jura que não viu nada. |
| Rodas Neon | Raro | 2.800 latinhas | velocidade máxima +0,08, aceleração +0,12, aderência +0,1 | — | — | Brilham no escuro. E são ótimas. |
| Moeda | Raro | 3.000 latinhas | velocidade máxima +0,07, raio de coleta +0,08 | — | — | Cara: anda. Coroa: anda também. |
| Hélice de Ventilador | Épico | cai do chefe A Prensa | velocidade máxima +0,08, controle aéreo +0,12 | vento | — | Três velocidades e um barulho no meio. A derrapada espalha quem tá perto. |
| Rodas de Fogo | Épico | 6.800 latinhas | velocidade máxima +0,09, aceleração +0,08 | — | fogo | Uretano que não apaga. |
| Globo de Festa | Épico | 6.900 latinhas | janela de combo +0,16, velocidade máxima +0,05 | reflexo | — | A festa acabou, a luz ficou. Deixa zumbi olhando pro teto. |
| Glub Efervescente | Lendário | uma pastilha em cada pista bônus. são cinco. | aceleração +0,14, raio de coleta +0,2 | efervescer | glub | Uma pastilha por roda. Solte na rua e saia de perto. |
| Planeta | Lendário | oito segundos no ar no mesmo combo. pode ser em pedaços. | controle aéreo +0,2, velocidade máxima +0,06 | orbita | — | Quatro mundos, um anel em cada. A gravidade é por conta deles. |
| Olho | Maldito | dez desvios perfeitos na mesma fase. ele tá contando. | dano +0,06, janela de combo +0,18, vida máxima −8 | encarada | — | Olha pro zumbi mais perto. Do combo 5 em diante, ele olha de volta e trava. |

#### Rolamentos (4)

| Peça | Raridade | Como consegue | Atributos | Efeito | Conjunto | Como é |
|---|---|---|---|---|---|---|
| Rolamentos ABEC 3 | Comum | desde o começo | — | — | — | Rolamentos de entrada. |
| Rolamentos ABEC 7 | Comum | 400 latinhas | aceleração +0,12, eficiência +0,1 | — | — | Arrancada melhor e perdem menos velocidade. |
| Rolamentos de Cerâmica | Raro | 2.500 latinhas | eficiência +0,25, velocidade máxima +0,05 | — | — | Quase não perdem velocidade ao deslizar. |
| Rolamentos Suicidas | Épico | 5.000 latinhas | aceleração +0,25, velocidade máxima +0,1, estabilidade −0,05 | — | — | Sem blindagem, sem freio, sem medo. |

#### Lixas (só visuais) (6)

| Peça | Raridade | Como consegue | Atributos | Efeito | Conjunto | Como é |
|---|---|---|---|---|---|---|
| Lixa Preta | Comum | desde o começo | — | — | — | A de sempre. Come o tênis do mesmo jeito. |
| Lixa Vermelha | Comum | 350 latinhas | — | — | — | Vermelho de placa de pare. Ninguém para. |
| Lixa Furada | Comum | 400 latinhas | — | — | lata velha | Gasta no lugar do pé. Prova de serviço. |
| Lixa Tabuleiro | Raro | 1.200 latinhas | — | — | barulho | Preto e branco, dois tons, pé trocado. |
| Tapete de Banheiro | Raro | 1.300 latinhas | — | — | glub | Felpudo e úmido. Melhor não perguntar. |
| Lixa Brasa | Épico | 3.000 latinhas | — | — | fogo | Grão de carvão aceso. A sola agradece. |

### Oficina (8 melhorias permanentes)

| Melhoria | Níveis | Custo inicial | Aumenta por nível | Estrelas pedidas | O que faz |
|---|---|---|---|---|---|
| Bolso Magnético | 3 | 60 | 40 | 0 | Raio de coleta inicial maior. |
| Mente Afiada | 5 | 70 | 50 | 0 | Ganha mais experiência em toda corrida. |
| Respiração de Combo | 3 | 100 | 80 | 1 | Janela de combo inicial maior. |
| Saúde de Ferro | 5 | 60 | 45 | 0 | Começa toda corrida com mais vida máxima. |
| Segunda Chance | 1 | 500 | 0 | 5 | Uma vez por corrida, levanta do chão com metade da vida ao morrer. |
| Sorte Grande | 3 | 120 | 100 | 2 | Permite rerrolar as opções de melhoria uma vez por subida de nível (por nível comprado). |
| Sucateiro | 5 | 90 | 60 | 0 | Ganha mais latinhas em todas as corridas. |
| Treino de Rua | 5 | 80 | 60 | 0 | Anos de treino: todas as manobras causam mais dano. |

### Conquistas (60)

| Conquista | Como se faz | O que libera |
|---|---|---|
| Primeiro Sangue | Abata 50 zumbis. | 60 latinhas |
| Mão Pesada | Acerte 20 golpes a pé. | 60 latinhas |
| Na Manha | Acerte 25 manobras. | Boneless |
| Trilheiro | Faça 10 grinds em corrimãos e bordas. | Boardslide |
| Abatedor | Abata 150 zumbis. | 120 latinhas |
| Chute de Rua | Acerte 60 golpes a pé. | 120 latinhas |
| Combo de Cinco | Faça um combo de 5 manobras. | 180 Ollie |
| Brigão | Abata 20 zumbis lutando a pé. | 120 latinhas |
| Manobreira | Acerte 150 manobras. Libera a Rata. | Rata, Impossible |
| Açougue Ambulante | Abata 400 zumbis. Libera o shape Risco Biológico. | Risco Biológico |
| Voadora | Abata 50 zumbis lutando a pé. | 150 latinhas |
| Combo de Dez | Faça um combo de 10 manobras. Libera o shape Descarga. | Descarga |
| Não Larga a Pista | Faça um combo de 15 manobras. Libera o Fominha. | Fominha |
| Rei do Corrimão | Faça 50 grinds. Libera os Trucks de Titânio. | Trucks de Titânio |
| Rasteira | Acerte 150 golpes a pé. | 200 latinhas |
| Girador | Acerte 400 manobras. Libera os Rolamentos de Cerâmica. | Rolamentos de Cerâmica |
| Brigona | Abata 100 zumbis lutando a pé. Libera a Marrom. | Marrom |
| Caçador de Minichefes | Derrote 3 minichefes. Libera os Trucks de Brasa. | Trucks de Brasa |
| Caçador de Chefes | Derrote um chefe de fase. Libera o Tijolo. | Tijolo |
| Na Sequência | Acerte 8 golpes a pé seguidos sem parar. | 250 latinhas |
| Maratonista | Jogue 40 minutos no total. Libera o Corre. | Corre |
| Combo de Vinte | Faça um combo de 20 manobras. | 360 Ollie |
| Especialista | Dispare 5 combos especiais. | Inward Heelflip |
| Terremoto | Abata 250 zumbis lutando a pé. | 400 latinhas |
| Sobrevivente | Conclua 5 fases. Libera o Shape do Bode. | Shape do Bode |
| Exterminador | Abata 1.500 zumbis. Libera o shape Raio-X. | Raio-X |
| Elite da Quebrada | Abata 10 zumbis de elite. | 400 latinhas |
| Ferro-Velho | Junte 2.500 latinhas ao longo das corridas. Libera os Trucks de Latinha. | Trucks de Latinha |
| Pacto com o Asfalto | Feche 25 combos de 15 ou mais. Libera a Maldita Skate or Die. | Skate or Die |
| Chifre Quente | Com o Bode, acerte 150 Lendárias ou Especialistas. Libera a Chifrada do Capeta. | Chifrada do Capeta |
| Coroa de Esgoto | Com a Rata, faça um combo com 12 manobras diferentes. Libera o Rei dos Ratos. | Rei dos Ratos |
| Alvará Vencido | Com o Tijolo, abata 1.000 zumbis. Libera o Embargo Total. | Embargo Total |
| Cinco Estrelas | Com o Corre, pegue 6.000 latinhas. Libera a Entrega Final. | Entrega Final |
| Última Música | Com a Marrom, derrote um chefe terminando a pé. Libera a Roda Infernal. | Roda Infernal |
| A Mãe Já Chamou | Com o Fominha, feche 10 combos de 15 ou mais. Libera a Maldita Só Mais Uma. | Só Mais Uma |
| Lenda do Apocalipse | Vença o Marco Zero. | 1.000 latinhas |
| Cabra da Peste | Conclua 5 fases com o Bode. Libera o Shape Chifrudo. | Shape Chifrudo |
| Teimoso que Nem Bode | Se segure 40 vezes com a Teimosia do Bode. Libera o Shape Chifrudo Dourado. | Shape Chifrudo Dourado |
| Entrega no Prazo | Pegue 1.500 latinhas com o Corre. Libera o Shape da Entrega. | Shape da Entrega |
| Motoboy do Apocalipse | Conclua 10 fases com o Corre. Libera o Shape da Entrega Dourado. | Shape da Entrega Dourado |
| No Compasso | Acerte 8 manobras seguidas na batida com o Fominha. Libera o Shape Recreio. | Shape Recreio |
| Dono do Recreio | Conclua 10 fases com o Fominha. Libera o Shape Recreio Dourado. | Shape Recreio Dourado |
| Roda Punk | Derrube 300 zumbis a pé com a Marrom. Libera o Shape Hardcore. | Shape Hardcore |
| Sem Chefe, Sem Patrão | Derrote 5 chefes com a Marrom. Libera o Shape Hardcore Dourado. | Shape Hardcore Dourado |
| Rata de Pista | Faça um combo de 12 manobras com a Rata. Libera o Shape da Rataria. | Shape da Rataria |
| Rainha do Esgoto | Faça um combo de 25 manobras com a Rata. Libera o Shape da Rataria Dourado. | Shape da Rataria Dourado |
| Parede de Tijolo | Derrote 3 chefes com o Tijolo. Libera o Shape de Alvenaria. | Shape de Alvenaria |
| Obra Embargada | Conclua 10 fases com o Tijolo. Libera o Shape de Alvenaria Dourado. | Shape de Alvenaria Dourado |
| Doze de Ouro | Ache as 12 latinhas douradas escondidas na cidade. Libera o Shape Glub Premiado. | Shape Glub Premiado |
| A Rua Inteira | Vença as 6 fases numa corrida só. Libera o Asfalto Vivo. | Asfalto Vivo |
| Sol na Cara | Aguente até o amanhecer nas 6 fases. Libera a Glub Pura. | Glub Pura |
| Coveiro | Abata 5.000 zumbis. Libera o Caixão. | Caixão |
| Língua de Fogo | Faça um combo de 30 manobras. Libera a Boca do Inferno. | Boca do Inferno |
| Dentro do Prazo | Vença o Marco Zero no Deadline. Libera O Prazo. | O Prazo |
| Linha Final | Some 5 minutos de corrimão numa corrida só. Libera o Trilho de Trem. | Trilho de Trem |
| Mão na Roda | Abata 100 zumbis de elite. Libera as Mãos de Zumbi. | Mãos de Zumbi |
| Fugitivo | Vença um chefe no Deadline sem cair do skate nenhuma vez. Libera a Algema. | Algema |
| Fora de Órbita | Fique 8 segundos no ar num combo só. Libera as rodas Planeta. | Planeta |
| Todos os Sabores | Vença as 5 pistas bônus. Libera a Glub Efervescente. | Glub Efervescente |
| Olho Vivo | Faça 10 desvios perfeitos numa fase. Libera as rodas Olho. | Olho |

# Parte 3 — Decisões e ideias

O **porquê** do jogo: o que foi decidido em cada rodada, o que foi recusado e as ideias que ainda não viraram jogo. Serve para outra pessoa ou
outra IA continuar sem desfazer escolhas. Os textos originais estão em `documentacao/pedidos_do_dono/`, `prompts_v6/`, `prompts_v6_1/` e `prompts_v6_2/`.

**Quando duas fontes discordam, a mais nova vence**: dados do jogo → esta página (rodada mais recente) → pedidos antigos.

### 1. A ideia, em uma frase

Um jogo de skate primeiro, com um apocalipse zumbi em volta: **as manobras são a arma**. A pergunta que decide qualquer dúvida é *isso faz andar de
skate ser mais gostoso ou mais importante?*

### 2. O que nunca muda

1. A manobra é a arma principal. Manobra difícil e combo variado valem mais. Levar dano ou cair quebra o combo.
2. Não se passa de fase sem derrubar o chefe. Desde a v6.1, a vitória conta na queda dele.
3. Nada de botão falso, melhoria que só mostra número, inimigo parado ou cenário vazio.
4. Todo texto e todo código em português do Brasil. Só nome de manobra fica em inglês.
5. Noturno, engraçado e perigoso. **Bizarro, sem susto** (6.3; antes era "sem terror"): nada de jumpscare, som alto repentino, tortura, vísceras ou sangue. Gosma no lugar.
6. Trash, PS1, low poly, zine punk. Interface feita de objetos, com personalidade ("menos IA", como ele diz).
7. Só material original ou com licença CC0, OFL ou Apache. Referência é princípio, nunca cópia.

### 3. O que ele já recusou (não propor de novo sem ele pedir)

| Recusado | No lugar |
|---|---|
| Painel preto liso, cartão marrom, botão chapado, visual de papel plano | madeira 3D com volume, papel pregado, metal, objetos |
| Madeira com cara de pixel art chapado (6.0) | tábua 3D grossa, cor chapada por face, letra pregada |
| Pixo como texto flutuando na frente do muro (6.1) | tinta projetada, com o tijolo por baixo |
| Lista de cartão bege com ícone de pixel em Conquistas, Oficina e Estatísticas (6.1) | cortiça, bancada e fliperama 3D |
| Conquista que solta duas ou três manobras de uma vez (6.1) | uma fita por vez |
| Lo-fi forte ligado por padrão | existe, desligado; quem quiser liga |
| Desgaste de manobra repetida além do combo; zumbi com fraqueza a certa manobra | cada família tem um papel, e a Manobra da Vez vale ×3 |
| Desafios de rua dentro de um círculo; juntar as letras B-O-D-E | gaps, linhas com nome, cofre, sobrevivente, Sucateiro |
| Prévia de modelos antes de fazer todos | fazer todos de uma vez |
| Modelos "quadrados tipo Unturned" e zumbi preto sem rosto | bonecos geométricos e zumbis tortos, com roupa e rosto |
| Mapa vazio, em que só se dá voltas | linhas, atalhos, lugares para entrar, acontecimentos |
| Fases parecidas entre si | lugares exóticos, cada um com tamanho, visual e melhorias próprias |
| Placa SHAPES, placa OFICINA, "mural da fama", botão SAIR na volta da loja | GARAGEM, CONQUISTAS, sair pelo Esc |
| Dificuldade pichada no rodapé da seleção de skatista | três tábuas na porta de cada fase |
| Tela de abertura com nome do jogo e da engine | só um bode 3D low-poly |
| Ctrl para derrapar e Q para descer do skate | Q derrapa, R sobe e desce, Ctrl só freia |
| Pizzaria com mascotes robóticos | lugar próprio, sem lembrar jogo conhecido |
| Zumbi só simpático (6.2) | bizarro e engraçado, mas sem susto |
| Skatista genérico, com o mesmo corpo de todo mundo (6.2) | proporção, roupa, jeito de andar e atuação de cada um |
| Chefe que só fica vermelho e mais rápido (6.2) | formas, com corpo, ataque e arena novos |
| Conversa parada em cutscene (6.2) | cada fala com alguém fazendo alguma coisa |
| Chuva de cartas: várias telas de melhoria seguidas (6.2) | no máximo duas seguidas; o resto entra sozinho, com etiqueta |
| Levar todas as melhorias para a próxima fase (6.2) | três na mochila, até o nível 3 |
| Fonte paga "Street" | fonte original feita por script |

### 4. Decisões por rodada

#### v1 — o começo
Documento original: skate com física, manobras em classes, combos, zumbis por tipo, minichefe e chefe, melhorias ao subir de nível, peças de skate, moeda
permanente. As cinco fases daquele texto e as estrelas por tempo foram **trocadas** depois.

#### v2 — a reformulação
- Modelos CC0 com visual PS1, mirando a energia de Megabonk; mapas de uns 200 × 200 m.
- Manobras e golpes saem de **conquistas permanentes**. Começa só com Ollie, 50-50 e Soco.
- Luta a pé à altura do skate, no espírito de jogo de luta.
- **Viatura** no limite do mapa: aviso, 5 segundos, atropela.
- **Cinco skatistas**, visíveis mesmo bloqueados, liberados por conquista **ou** compra. Entram o Corre (entregador de app) e a Marrom (punk toda tatuada).

#### v3 — noite, relógio e zine
- Fim de tarde que escurece com o tempo; minichefe a 55%, chefe no fim, depois o **Sufoco** até o amanhecer.
- Estrelas por **metas de pontos**, não por tempo.
- Identidade zine punk xerocada: preto, concreto, verde ácido, vermelho e papel velho.
- Moeda: **latinhas amassadas**. HUD com mini planeta 3D e rosto do skatista que reage.
- Morte com câmera até o rosto e a tela "SE FERROU!".

#### v4 — personalidade
- Humanos geométricos, cabeça grande, roupa de skate dos anos 2000, cor viva um pouco gasta; zumbis tortos e apagados. "Humanos coloridos num mundo decadente."
- Papel para cada família de manobra. Passiva, golpe ou manobra e poder exclusivos por skatista.
- Todos os poderes sugeridos e as fusões. Coisas do mundo **diferentes em cada fase**.
- Menu dentro de uma loja de skate; pausa como página de zine; mapa da cidade com saídas secretas e pistas bônus.
- Apresentação de chefe, arena que fecha, zumbi que solta cura ou escolha de melhoria.

#### v5 — história e lugares
- Fio da história: a latinha de **Glub Cola**, marca inventada. Escrita pelo Claude, a pedido dele.
- Primeiro JOGAR sem seleção nem mapa: cutscene, pergunta do tutorial, fase 1.
- Pizzaria, Metrô, Usina e Marco Zero. Chefes reaproveitados, com roupa e ataque do lugar.
- Cutscene toca uma vez e pode ser revista. Nome em fita Dymo. Golpes em fita VHS. Pausa numa mesa 3D.

#### v6 — sucata, força e mundo cheio
- Interface de sucata; meio da tela livre durante a fase.
- Sentir que ficou mais forte: marcos nas melhorias, explosão de nível, três dificuldades.
- Derrapada que desvia de tudo; corrimão que vale a pena; Malditas difíceis de propósito.
- **Glub Park** entre o Metrô e a Usina. Mapa em ilhas para andar livre. A loja muda para sempre conforme as fases vencidas.

#### v6.1 — consertar e caprichar
- Ponte que sempre abre; vitória gravada na queda do chefe; arena de onde não se foge.
- Madeira 3D de verdade; ficha do skatista entendida sem ler.
- Dificuldade na porta de cada fase; metas de estrelas medidas, que dão orgulho.
- 25 shapes absurdos, com raridade, movimento e efeito pequeno: "é tempero, não obrigação" (no máximo 8% do dano).

#### v6.2 — cada coisa com cara própria
- **Pixo é tinta na parede**, estilo pixação paulistana; bomb colorido só em poucos muros. Cada skatista tem a sua tag.
- **Uma manobra por vez**, cada uma com o seu jeito de conseguir e um efeito próprio pequeno (até 8% do dano). Cerca de 1 em cada 4 vem de conquista.
  Domínio só visual. Sem lembrete de teclas no HUD e sem "manobra quente".
- **Conquistas, Oficina e Recordes** são três lugares diferentes à primeira vista: cortiça, bancada e fliperama. Nada de ícone de pixel genérico.
- **Pista Velha** é a menor das seis. Nenhuma fase com parede piscando, sala sem teto sem motivo ou chão sem nada do tema por perto.

#### v6.3 — cada fase conta a sua história
- **Toda fase começa no nível 1**, só com o que cabe na mochila: três melhorias, até o nível 3. A força se sente dentro de cada fase, e a seguinte é mais difícil.
- **Bizarro, sem susto**: zumbi e chefe podem ser estranhos e engraçados; nunca sustinho, sangue, víscera ou tortura.
- **Chefe com formas**: muda de corpo, de ataque e de arena no meio da luta. Minichefe continua simples.
- **Três estilos de vídeo** (Lo-fi, PS1 e Bonito) e opções separadas. O PS1 é o padrão e não muda. Vídeo nunca muda quantos zumbis aparecem.
- **Trilha original que acelera** conforme a fase aperta e troca com a forma do chefe.
- **Fominha**, o sexto da turma: a criança atrás da grade, que joga no ritmo da música.
- **Cutscene curta**: até 45 s, todo plano muda alguma coisa, ninguém fala parado.

As decisões miúdas que o Claude tomou no caminho estão na seção "Decisões tomadas" dos três `PROGRESSO.md`.

### 5. Como ele gosta do trabalho

- Manda listas grandes. Quer **todas as perguntas de uma vez**, numeradas, com alternativas e recomendação; responde em bloco e pede para trabalhar sem parar.
- Quer ver: captura de tela olhada antes de dizer que está pronto.
- Reclama, com razão, do que fica genérico, vazio, bugado, cortado ou "duro". Texto demais cansa.
- "Abre o jogo" quer dizer rodar para ele jogar.

### 6. Ideias que ainda não viraram jogo

**Citadas pelo dono e ainda sem cenário próprio**: shopping abandonado, loja de conveniência, zona industrial com contêineres. São candidatas naturais a fase ou
pista bônus novas.

**Em aberto, esperando ele jogar a 6.3**: ritmo das fitas, força dos efeitos próprios, metas de estrelas, preços da Garagem, força dos efeitos dos shapes, derrapada, Malditas, ritmo das ondas, Sufoco, força dentro de cada fase
e as formas dos chefes.

**Sugestões do Claude, que o dono ainda NÃO aprovou** (perguntar antes de fazer):
- Aquário e Lava machucam muito pouco nas partidas medidas: hoje valem mais pelo visual. Dá para dar a eles um efeito de utilidade em vez de mais dano.
- O robô de teste joga mais certinho que gente. Um modo que grave o resumo das partidas reais ajudaria a acertar as metas sem adivinhar.
- Testar com um controle de verdade na mão: até hoje foi só por eventos simulados.
