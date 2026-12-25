# Sistemas do jogo

Visão de cada sistema: o que faz, onde está e quais números o controlam. Os valores globais ficam
em `configuracoes/balanceamento/balanceamento.tres`; os de conteúdo, em `dados/`.

---

## 1. Movimento

### A pé — `scripts/jogador/movimentacao.gd`
Mais lento que o skate, de propósito: anda, corre (Shift), pula, sobe escadas e **luta** (seção 3).
**R** sobe e desce do skate. **Q** (ação `derrapar`) a pé é o **rolamento** (`tentar_rolar`): 0,45 s de deslocamento
rápido na direção do movimento, invencível nos primeiros 0,3 s (sem piscar), recarga de 0,8 s.

### Skate — `scripts/jogador/controlador_do_skate.gd`
Física própria (não é um personagem deslizando):

- **Momento**: velocidade acumulada que se mantém ao soltar as teclas e se perde por atrito.
- **Remada**: W acelera até a velocidade de cruzeiro; **Shift** rema forte até a máxima.
- **Curva** limitada pelos trucks e mais fechada em baixa velocidade; apontar para trás freia em vez de girar.
- **Aderência**: virar rápido demais faz a direção real atrasar em relação ao shape (derrapagem).
  Segurar **Ctrl** (ou apertar sem direção) freia; com curva em alta velocidade vira **powerslide**.
- **Combinação do controle** (`joy_combo:9+10` em `controles_padrao.cfg`): `Configuracoes` lê os botões, aciona a ação e
  `Configuracoes.apertou_agora(acao)` ignora o último botão da combinação na ação simples dele (LB + RB = Maldita, sem derrapar).
  Toque até 0,12 s antes de poder derrapar ou rolar fica guardado.
- **Derrapada** (Q / RB, ação `derrapar`, `scripts/jogador/derrapada.gd`): esquiva invencível para o **lado**, para **trás** (meia-volta) ou
  para a **frente** (empurrão); no ar também. Tem **cargas** (rodinhas ao lado do retrato), deixa marca de roda no chão e,
  se um golpe passar durante ela, é **desvio perfeito**: câmera lenta curta. Números em `balanceamento.tres`, grupo Derrapada.
- **Rampas e bowls**: a gravidade age ao longo da superfície; o skate decola nas bordas e volta em
  **fakie** quando desce de ré.
- **No ar**: controle aéreo limitado, manobras e grind; aterrissagem com tolerância de ângulo.
- **Grind**: botão de Grind perto de um corrimão, borda ou coping. Com o **grind automático**
  (`Configuracoes.grind_automatico`, ligado por padrão), cair em cima de um trilho alinhado já encaixa
  (até 1 m de distância na horizontal, alinhamento mínimo de 60° com a direção do trilho). O encaixe
  é suavizado no visual. O **IndicadorDeTrilho** (`scripts/jogador/indicador_de_trilho.gd`) destaca o
  trilho mais próximo (branco ao se aproximar, amarelo pulsando com o ícone da tecla quando dá para grindar).
- **Equilíbrio no corrimão por reação** (`equilibrio_do_corrimao.gd`): sem barra. O corpo pende para um lado e pede um
  toque para o contrário; ver a seção 3. O **manual** continua com barra (W/S) e carência de ~0,7 s.
- **Queda (bail)**: aterrissar no meio de uma manobra ou perder o equilíbrio. O skatista mergulha e
  rola (clipe "rolamento"), o shape voa num arco, quica e para de cabeça para baixo à frente e depois
  volta para os pés. Perde o combo e fica no chão ~0,9 s.
- **Atropelo**: acima de 7 m/s, encostar em zumbis causa dano.

Os atributos do skate (peças da Garagem), do personagem, da Oficina e das melhorias mudam de verdade
velocidade, aceleração, curva, aderência, manuseio (duração das manobras), estabilidade e durabilidade.

### Câmera — `scripts/jogador/camera_do_jogador.gd`
Terceira pessoa com órbita pelo mouse/analógico, sensibilidade e eixo Y configuráveis, retorno automático
para trás do skate (opcional), **colisão** com o cenário (não atravessa paredes), FOV que abre com a
velocidade e **tremor** proporcional aos impactos (intensidade configurável).

---

## 2. Manobras e combate no skate

### Reconhecimento — `scripts/manobras/registro_de_manobras.gd`, `sistema_de_manobras.gd`
O jogador digita direções e finaliza com um botão (Flip, Giro ou Grind). O registro procura a manobra
**liberada** mais longa cuja sequência bate com o final do histórico, respeitando a **janela de entrada**
entre comandos e o **tempo máximo** da sequência de cada manobra. O contexto importa: Grind perto de um
trilho = grind; no chão = manual. Manobras aéreas digitadas no chão saem com ollie automático.

**Transformar no ar** (Lendárias e Malditas misturam botões, ex.: ← F ← ← F): o primeiro botão começa a manobra normal e,
se o resto da sequência chega antes de ela acabar, ela **vira** a maior (`_transformar`): o giro continua de onde está, o
tempo gasto é descontado e só a final conta no combo. `RegistroDeManobras.em_andamento` diz o que está sendo digitado: a
manobra atual espera no fim do giro e a gravidade cai (15% na Lendária, 35% na Maldita). Errou o resto, a primeira termina
normal. Botão sem manobra liberada sai como **ollie neutro**, que também se transforma.

**Malditas** (classe 6, tecla **H**; no controle, **LB + RB**; token `M`): só no ar, com combo de **10 ou mais** e a fita dela, que sai de conquista (as
exclusivas pedem também o dono: `Salvamento.manobra_desbloqueada`). O H é o último botão. H com sequência errada ou chão no
meio = **queda feia** (1,7× mais longa). Não repete no mesmo combo. As poses vêm de `DadosDaManobra.quadros`.

**41 manobras** em 6 classes (lista completa, com como se consegue cada uma, em [controles.md](controles.md)).
O jogador **começa só com o Ollie e o 50-50**.

| Classe | Dano-base | Raio da onda | Exemplos |
|---|---|---|---|
| 1 · Fácil | 10 | 3,5 m | Ollie, Shove-it, Manual |
| 2 · Média | 18 | 4,5 m | Kickflip, Heelflip, Pop Shove-it, 50-50 |
| 3 · Difícil | 32 | 5,5 m | Hardflip, Varial Kickflip, Boardslide |
| 4 · Especialista | 55 | 6,5 m | 360 Flip, Laser Flip, Smith Grind |
| 5 · Lendária | 95 | 8 m | Kickflip Triplo, 900 do Apocalipse, Bode Flip |
| 6 · Maldita | 150 | 9,5 m | Skate or Die (todos) e uma exclusiva por skatista |

### Efeitos por classe — `scripts/visual/efeitos_de_manobra.gd`, `efeitos_malditos.gd`
Só visual e som. Ao concluir sai a onda; ao **aterrissar** sai o efeito da maior classe do voo: 1 poeira, 2 faíscas, 3
rachadura (4 s) e corpos voando mais longe, 4 imagem congelada 0,06 s com raios ou fogo na cor do skatista, 5 câmera lenta
de 0,6 s com tomada baixa, nome em 3D, xerox de 0,2 s e explosão, 6 objeto próprio de cada Maldita (na conclusão).
Câmera lenta no máximo a cada 10 s; "Reduzir efeitos" troca tudo isso por um brilho. `Engine.time_scale` volta a 1 na pausa,
na morte e na troca de cena, e o nó larga o tempo se outro sistema assumir.

### Dano — `scripts/manobras/calculadora_de_dano.gd`
Cada manobra **concluída** solta uma onda de impacto (`scripts/combate/sistema_de_combate.gd`):

```text
dano = base_da_classe × multiplicador_da_manobra × multiplicador_do_combo
       × (1 + 0,04 × (nível − 1))
       × transição (1 + 0,25 × máx(0, classe_anterior + classe − 2))
       × 0,6 ^ repetições_no_combo × bônus_de_dano × bônus_especial × crítico
```

Valores padrão, somando as manobras do combo (verificados nos testes): Fácil sozinha = **10**;
Fácil → Média = **38** (10 + 28); Média → Média = **52** (18 + 34); Lendária ≥ 8× uma Fácil.
Grinds e manuais causam dano contínuo em pulsos.

### Combos — `scripts/manobras/sistema_de_combos.gd`
- Cada manobra reinicia a **janela do combo** (2,6 s base, melhorável); grind, manual e manobra em
  execução pausam o relógio.
- O multiplicador cresce 0,25 por manobra nova (até ×6); repetir rende menos.
- Quando a janela acaba, o combo **fecha** e os pontos entram na pontuação.
- **Levar dano ou cair interrompe o combo** e os pontos são perdidos.
- **8 combos especiais** (`dados/combos/`) disparam efeitos extras: fogo, raios, veneno, explosão, redemoinho.

### Famílias de manobra — `DadosDaManobra.familia()`, `SistemaDeCombate._aplicar_por_familia`
Cada manobra pertence a uma família com um papel diferente no combate (mostrado na lista de golpes),
para que valha a pena variar:

| Família | Papel | Efeito |
|---|---|---|
| Ollie | básico | onda de impacto pequena em volta |
| Flip | **certeiro** | o zumbi mais perto leva ×2,4; os outros, numa área menor, ×0,45 |
| Giro | **vendaval** | área ×1,45, empurrão ×2,2, dano ×0,85 |
| Pegada | **atordoa** | dano ×0,9 e 1,4 s de atordoamento ("TONTO") |
| Grind | **linha** | o dano contínuo corre pelo trilho, à frente do skatista |
| Manual | **fôlego** | cura aos poucos e reduz o dano recebido enquanto dura |

- **Manobra da vez** (`scripts/manobras/manobra_da_vez.gd`): de tempos em tempos uma manobra aérea
  liberada é pichada nos muros e anunciada num adesivo do HUD; acertá-la rende **×3 pontos** e **×1,5 de dano**.
- **Corrimão** (`scripts/jogador/corrimao.gd`, números no grupo Corrimão do balanceamento): deslizar **acelera** e enche
  uma **carga** (luz e faíscas nos pés); ao pousar, a carga vira **explosão**. Uma manobra só por trilho.
  - **Equilíbrio**: `EquilibrioDoCorrimao` pende o corpo para um lado; o toque contrário rende PERFEITO, SEGUROU ou MEIO
    conforme a rapidez. Sem reação, tropeça e depois cai. A setinha aos pés e a pose do boneco mostram o lado.
  - **Tipos** (`ConstrutorDeCenario.tipo_de_trilho`): **enferrujado** e **torto** pendem mais vezes que o liso.
  - **Linhas**: `ConstrutorDeCenario.ligar_trilhos` liga pontas próximas e alinhadas; pulando perto da ponta o skate mira o
    trilho seguinte e o combo ganha LINHA ×N.
  - **Itens** (`itens_dos_trilhos.gd`): fileiras de gemas e latinhas em até 10 trilhos, só pegas em cima deles.
  - **Zumbi agarrado** (`zumbi_no_trilho.gd`): aparece à frente com um "!"; pule por cima.
  - Zumbi comum não alcança quem está no trilho.

### Críticos — `scripts/combate/sistema_de_criticos.gd`
5% de chance base, ×1,75 de dano; ambos aumentam com melhorias. Críticos aparecem com número maior e amarelo.

### Habilidades especiais — `scripts/combate/habilidades_especiais.gd`
Melhorias da categoria **Especial** mudam o jogo de verdade: Aterrissagem Sísmica (onda ao aterrissar de
um salto longo), Skate Flamejante (queimadura e rastro de fogo), Rodas Elétricas (raios em cadeia),
Nitro Punk (turbo em combos de 4+), Giro Mortal (anel de lâminas em giros ≥ 360°), Escudo de Bueiro
(bloqueia um golpe periodicamente).

---

## 3. Luta a pé — `scripts/combate/luta_a_pe.gd`

Alternativa forte ao skate, no estilo jogo de luta:

- **Três botões**: SOCO (J), CHUTE (K) e SHAPE (L, o skate vira arma), mais as quatro direções.
- **Buffer com tempo** (1,6 s): o golpe liberado de sequência mais longa que bate com o fim do buffer sai.
- **Encadeamento**: apertar durante um golpe enfileira o próximo, que sai a partir de 55% do golpe atual.
- **14 golpes** (`dados/golpes/`, classe `DadosDoGolpe`): cada um com multiplicador de dano, alcance,
  ângulo, repulsão, lançamento para cima (gancho), atordoamento (rasteira), avanço (voadora, ombrada) e
  clipe de animação próprio. O dano-base é `dano_pancada_a_pe` (9) × o atributo `dano_a_pe` do personagem.
- **Contador de HITS** no HUD: acertos seguidos sem parar.
- Começa só com o **Soco**; os outros vêm em fita (lista em [controles.md](controles.md)).

---

## 3.1 Fitas: como se consegue, efeito próprio e domínio (v6.2)

Manobra e golpe são **fitas** (`DadosDeMovimento`, base de `DadosDaManobra` e `DadosDoGolpe`), chamadas pelo alvo `manobra:<id>` ou
`golpe:<id>`. Tudo sai de `ferramentas/fitas_e_efeitos.py`.

- **Uma forma para cada fita** (`forma`): `inicial`, `skatista` (só do dono), `desafio`, `fita:<fase>` (escondida), `bonus:<pista>`,
  `chefe:<chefe>` ou `conquista:<id>`. Fácil e Média saem de desafio; Difícil, de desafio ou fita escondida; Especialista, de pista bônus;
  Lendária, só de chefe; Maldita, da conquista dela. Cerca de 1 em 4 sai de conquista. `Validacoes.validar_conquistas()` confere.
- **Desafio** (`DesafiosDasFitas`, no Jogador): `acertar` (com combo mínimo), `zumbis` (tantos de uma vez), `seguidas` e `mesmo_combo`.
  Uma fita por vez, com 4 s de folga entre duas.
- **Fita escondida** (`FitaEscondida`): uma por fase, no alto, girando com brilho fraco. Vale ao encostar, mesmo morrendo depois.
- **Save** (versão 10): `fitas`, `fitas_a_mostrar`, `desafios` e `usos`. Quem vem da 6.1 mantém tudo que as conquistas já tinham liberado.
- **Mostrar**: na hora, aviso "MANOBRA NOVA!" no alto, sem pausar; no próximo respiro entre ondas, no resultado ou na morte (ou no menu e no mapa, se sobrou), `FitasNovas` passa cada uma na
  filmadora e espera a pessoa confirmar. `BilheteDasFitas` mostra as próximas na pausa (2) e na estante (1), por `CaminhoDasFitas.proximas()`.
- **Efeito próprio** (`EfeitosProprios`): uma ação pequena que só aquela fita tem. O que ela fere para em **8%** do que a própria
  manobra feriu na fase; medição em [tabela_de_forca.md](tabela_de_forca.md).
- **Visual próprio**: desenho no chão (`DesenhosDeImpacto`, 18 formas), cor e jeito do rastro (`FitaDeRastro.JEITOS`).
- **Domínio**: bronze, prata e ouro pelo uso (`dominio_*` no balanceamento, por classe). Só enfeita o desenho e a etiqueta na estante.

<!-- fitas:efeitos -->
| Fita | Só dela |
|---|---|
| Boneless | O pé no chão levanta o zumbi mais perto. |
| Manual | Rola mais solto: um empurrãozinho de velocidade. |
| Nose Manual | Quem está na frente fica lerdo por um instante. |
| Ollie | Afasta um tiquinho quem está colado. |
| Shove-it | O shape varre: quem está em volta sai girando. |
| 180 Ollie | De costas para o perigo: 0,25 s sem levar dano. |
| 50-50 Grind | As faíscas do truck pegam o zumbi mais perto. |
| Frontside Shove-it | Puxa o zumbi mais longe para dentro da onda. |
| Heelflip | O calcanhar empurra quem está na frente. |
| Impossible | Enrola o skate e prende um zumbi por 0,5 s. |
| Kickflip | Uma faísca pula para mais um zumbi. |
| Pop Shove-it | Deixa três zumbis lerdos por 1 s. |
| 360 Ollie | O vento do giro leva todo mundo de lado. |
| 360 Shove-it | A onda volta: bate fraquinho outra vez. |
| Boardslide | A barriga do shape varre os dois lados do trilho. |
| Hardflip | Atravessa o primeiro zumbi e acerta o de trás. |
| Heelflip Duplo | Os dois calcanhares riscam uma linha na frente. |
| Kickflip Duplo | Bate de novo no mesmo zumbi. |
| Nosegrind | O nariz abre o trilho: empurra quem está na frente. |
| Varial Heelflip | Abre caminho: joga os da frente para os lados. |
| Varial Kickflip | Puxa os zumbis um pouco para o meio. |
| 360 Flip | Segura o combo: +0,6 s para emendar a próxima. |
| Bigspin Flip | O giro largo deixa três zumbis zonzos. |
| Entrega 540 | Às vezes cai uma latinha da bag. |
| Inward Heelflip | Vira para dentro: puxa três que estavam longe. |
| Laser Flip | Um risco reto corta quem estiver na linha. |
| Pião 540 | Zumbi que encosta no pião sai rodando. |
| Rata Flip | Limpo: devolve um quarto de uma derrapada. |
| Smith Grind | O truck torto risca e deixa lerdo quem está perto. |
| 900 do Apocalipse | O chão fica em brasa por 1,5 s. |
| Bode Flip | Chifre no chão: joga cinco zumbis para cima. |
| Darkslide | De cabeça para baixo: suga quem está em volta do trilho. |
| Ghetto Bird | A sombra do pássaro bate meio segundo depois. |
| Kickflip Triplo | Bate mais duas vezes no mesmo zumbi. |
| Chifrada do Capeta | Rasga uma linha de fogo na frente. |
| Embargo Total | Obra parada: oito zumbis travam por 0,8 s. |
| Entrega Final | Prazo esticado: +1 s de combo. |
| Rei dos Ratos | Quatro mordidas saem correndo pela horda. |
| Roda Infernal | A roda gira e fecha: todo mundo para o meio. |
| Skate or Die | Meio segundo em que nada te acerta. |
| Só Mais Uma | Mais uma: o giro bate de novo. |
| Soco | Quem leva fica lerdo por meio segundo. |
| Direto | O tranco passa para o zumbi de trás. |
| Chute Frontal | O chutado vira boliche: esbarra em mais dois. |
| Rasteira | Quem levanta, levanta devagar. |
| Gancho | O zumbi cai e a queda bate em quem está embaixo. |
| Shape na Cara | Estrelinhas: o acertado trava por 0,6 s. |
| Chifrada | O chifre levanta mais um do lado. |
| Chute Giratório | O vento da perna leva todo mundo de lado. |
| Ombrada | O ombro abre a horda no meio. |
| Voadora | Passa reto: pega quem vem atrás na linha. |
| Mosh | A roda puxa mais gente para dentro. |
| Sequência da Quebrada | Lava a alma: cura 1% da vida. |
| Tijolada | Poeira de obra: arde três vezes. |
| Terremoto de Shape | A cratera treme mais uma vez. |
<!-- fim fitas:efeitos -->

---

## 4. Conquistas — `dados/conquistas/`, `Salvamento.verificar_conquistas`

**60 conquistas permanentes** baseadas nas estatísticas gravadas (abates, abates a pé, golpes a pé,
sequência de golpes, manobras, grinds, combos, combos especiais, chefes, minichefes, elites, fases,
tempo de jogo, latinhas juntadas, vitória na última fase). Cada uma libera recompensas
(`latinhas:<n>`, `personagem:<id>`, `peca:<id>` e, em algumas, uma fita `manobra:<id>`). Ao conquistar, o HUD mostra um
aviso com a recompensa. A tela **Conquistas** é a cortiça da loja vista de perto.

**Cortiça** (v6.2, `TelaDeConquistas` + `QuadroDeCortica`): um trecho por grupo e um objeto por conquista (`TrofeusDasConquistas`). Feita =
objeto pregado; faltando = silhueta a giz (`giz.gdshader` sobre a foto de `FotoDaPeca`) com palitinhos (meta até 12) ou número. A escolhida
se solta e gira na direita; o papel mostra regra, conta e o prêmio em miniatura (`MiniaturaDeObjeto`). A que foi feita jogando espera em
`conquistas_a_pregar` no salvamento: a placa da loja diz quantas são novas e elas são marteladas na entrada. LB/RB, Page Up/Down e a roda trocam de grupo.

Exemplos: **Trilheiro** (10 grinds) → Boardslide; **Manobreira** (150 manobras) → Rata e Impossible; **Brigona** (100 abates
a pé) → Marrom; **Exterminador** (1.500 abates) → shape Raio-X; **Maratonista** (40 min de jogo) → Corre.

| Grupo | Conquista | Regra | Objeto |
|---|---|---|---|
| Combate | Primeiro Sangue | Abata 50 zumbis. | dente de zumbi arrancado |
| Combate | Mão Pesada | Acerte 20 golpes a pé. | punho enfaixado |
| Combate | Abatedor | Abata 150 zumbis. | colar de dentes |
| Combate | Chute de Rua | Acerte 60 golpes a pé. | coturno |
| Combate | Brigão | Abata 20 zumbis lutando a pé. | soqueira de cano |
| Combate | Açougue Ambulante | Abata 400 zumbis. | cutelo lascado |
| Combate | Voadora | Abata 50 zumbis lutando a pé. | tênis com asa de papelão |
| Combate | Rasteira | Acerte 150 golpes a pé. | casca de banana |
| Combate | Brigona | Abata 100 zumbis lutando a pé. | luva de boxe remendada |
| Combate | Na Sequência | Acerte 8 golpes a pé seguidos sem parar. | corrente de oito elos |
| Combate | Terremoto | Abata 250 zumbis lutando a pé. | asfalto rachado com pegada |
| Combate | Exterminador | Abata 1.500 zumbis. | dentadura de zumbi |
| Combate | Elite da Quebrada | Abata 10 zumbis de elite. | olho de elite no pote |
| Combate | Coveiro | Abata 5.000 zumbis. | pá de coveiro |
| Skate | Na Manha | Acerte 25 manobras. | rodinha gasta |
| Skate | Trilheiro | Faça 10 grinds em corrimãos e bordas. | pedaço de corrimão torto |
| Skate | Combo de Cinco | Faça um combo de 5 manobras. | cinco dominós caindo |
| Skate | Manobreira | Acerte 150 manobras. | shape partido |
| Skate | Combo de Dez | Faça um combo de 10 manobras. | pilha estourada |
| Skate | Rei do Corrimão | Faça 50 grinds. | coroa em cima do truck |
| Skate | Girador | Acerte 400 manobras. | pião |
| Skate | Combo de Vinte | Faça um combo de 20 manobras. | mola de vinte voltas |
| Skate | Especialista | Dispare 5 combos especiais. | bomba de cinco pavios |
| Skate | Pacto com o Asfalto | Feche 25 combos de 15 ou mais. | contrato carimbado |
| Skate | Língua de Fogo | Faça um combo de 30 manobras. | isqueiro aceso |
| Skate | Não Larga a Pista | Faça um combo de 15 manobras. | boné de aba para cima |
| Fases | Caçador de Minichefes | Derrote 3 minichefes. | três plaquinhas de identidade |
| Fases | Caçador de Chefes | Derrote um chefe de fase. | coroa de papelão |
| Fases | Maratonista | Jogue 40 minutos no total. | relógio parado |
| Fases | Sobrevivente | Conclua 5 fases. | maleta de curativo |
| Fases | Ferro-Velho | Junte 2.500 latinhas ao longo das corridas. | fardo de latas prensadas |
| Fases | Lenda do Apocalipse | Vença o Marco Zero. | taça feita de lata |
| Fases | Doze de Ouro | Ache as 12 latinhas douradas escondidas na cidade. | latinha dourada |
| Fases | A Rua Inteira | Vença as 6 fases numa corrida só. | placa de rua arrancada |
| Fases | Sol na Cara | Aguente até o amanhecer nas 6 fases. | sol de óculos escuros |
| Fases | Dentro do Prazo | Vença o Marco Zero no Deadline. | ampulheta |
| Skatistas | Chifre Quente | Com o Bode, acerte 150 Lendárias ou Especialistas. | chifre em chamas |
| Skatistas | Cabra da Peste | Conclua 5 fases com o Bode. | par de chifres na tábua |
| Skatistas | Teimoso que Nem Bode | Se segure 40 vezes com a Teimosia do Bode. | cincerro de bode |
| Skatistas | Rata de Pista | Faça um combo de 12 manobras com a Rata. | ratoeira |
| Skatistas | Coroa de Esgoto | Com a Rata, faça um combo com 12 manobras diferentes. | tampa de bueiro com coroa |
| Skatistas | Rainha do Esgoto | Faça um combo de 25 manobras com a Rata. | desentupidor dourado |
| Skatistas | Alvará Vencido | Com o Tijolo, abata 1.000 zumbis. | capacete de obra rachado |
| Skatistas | Parede de Tijolo | Derrote 3 chefes com o Tijolo. | três tijolos com massa |
| Skatistas | Obra Embargada | Conclua 10 fases com o Tijolo. | cone de obra |
| Skatistas | Cinco Estrelas | Com o Corre, pegue 6.000 latinhas. | celular com cinco estrelas |
| Skatistas | Entrega no Prazo | Pegue 1.500 latinhas com o Corre. | mochila de entrega |
| Skatistas | Motoboy do Apocalipse | Conclua 10 fases com o Corre. | capacete de moto |
| Skatistas | Última Música | Com a Marrom, derrote um chefe terminando a pé. | guitarra rachada |
| Skatistas | Roda Punk | Derrube 300 zumbis a pé com a Marrom. | pulseira de espinhos |
| Skatistas | Sem Chefe, Sem Patrão | Derrote 5 chefes com a Marrom. | crachá rasgado |
| Skatistas | No Compasso | Acerte 8 manobras seguidas na batida com o Fominha. | fone de duas latinhas |
| Skatistas | Dono do Recreio | Conclua 10 fases com o Fominha. | sino da escola |
| Skatistas | A Mãe Já Chamou | Com o Fominha, feche 10 combos de 15 ou mais. | janta fria com bilhete |

Na cortiça, os skatistas ocupam dois quadros: TURMA 1 (Bode, Rata, Tijolo) e TURMA 2 (Corre, Marrom, Fominha).

---

## 5. Skatistas — `dados/personagens/`, `scripts/jogador/dados_do_personagem.gd`

| Skatista | Estilo | Diferenças | Como liberar |
|---|---|---|---|
| **Bode** | o equilibrado | Na média em tudo | Inicial |
| **Rata** | a técnica | +12% velocidade, +10% manuseio, −20 de vida | Manobreira ou 900 latinhas |
| **Tijolo** | o parede | +40 de vida, +10% defesa, ondas 15% maiores, +15% dano a pé, −8% velocidade | Caçador de Chefes ou 1.500 |
| **Corre** | o entregador | +15% velocidade e remada, ímã maior, mais drops, −10 de vida; bag térmica nas costas | Maratonista ou 1.200 |
| **Marrom** | a punk | +35% dano a pé, +8% crítico, +5% dano, +10 de vida; amplificador marrom nas costas | Brigona ou 2.000 |
| **Fominha** | o moleque | +12% manuseio, +10% controle no ar, −15 de vida, −15% dano a pé | Não Larga a Pista (combo de 15) ou 1.600 |

Cada um tem corpo, cabelo, roupa, acessórios e **animações próprias** (parado, andar, comemorar) e um
ajuste de postura. Na seleção, os bloqueados aparecem como silhueta de xerox e podem ser comprados.

**Corpos (6.3)**: cada um é reconhecido só pela sombra. Bode, o corpo-padrão; **Rata**, a menor dos adultos, moletom enorme com capuz de orelhas
remendadas, pernas finas, meias diferentes, sempre agachada; **Tijolo**, um bloco de ombros enormes e mãos gigantes, regata de obra, cinto de
ferramentas e botina; **Corre**, magro e comprido, bag térmica "JÁ VAI" maior que o tronco (abre no poder e na Entrega 540), capacete de moto, celular
no braço, nunca para quieto; **Marrom**, indígena, punk e guitarrista, cabelo comprido raspado de um lado com mecha verde, jaqueta jeans com remendos,
coturno e o primeiro amplificador nas costas; **Fominha**, o menor de todos com a maior cabeça, capa de chuva amarela de adulto, fone de duas latinhas,
boné verde de aba para cima e caixinha de som.
Só ele tem `contorno` (traço preto, `contorno_do_corpo.gd`), `batida` (balança com a música, `balanco_da_batida.gd`) e `crianca`: fica sujo e
descabelado em vez de machucado e, no lugar da morte, senta tonto com estrelinhas (`estrelinhas_de_tonto.gd`).

**No Ritmo** (`passiva_do_personagem.gd`): janela de 0,10 s para cada lado da batida (0,13 s no controle). A duração da manobra dele estica ou encolhe até
8% para terminar na batida mais perto. O círculo aos pés (`anel_da_batida.gd`) fecha a cada batida e acende uma marca por degrau: dá para jogar sem som.
Os degraus zeram com o combo.
Tudo por dado, em `aparencia`: `proporcoes` (`scripts/visual/proporcoes_do_corpo.gd`: ombro, quadril, corpo, tronco, pernas, braços, grossuras, mãos,
pés, cabeça), `jeito` (`jeito_do_corpo.gd`: pose e balanço somados ao clipe, só a pé), `acessorios` e `cabelo` (`tralha_dos_skatistas.gd`). Adereço se
desenha sempre no corpo-padrão; `ModeloHumanoide.anexo()` converte. `posicao_repouso()` é do padrão, `posicao_real()` é do corpo.

**Motivo para jogar com cada um** (v4): uma **passiva** (`scripts/jogador/passiva_do_personagem.gd`),
um **movimento exclusivo** e um **poder exclusivo** (seção 9), além de conquistas próprias que liberam
**shapes de personagem** (comum e dourado, só por conquista).

| Skatista | Passiva | Movimento exclusivo | Poder exclusivo |
|---|---|---|---|
| Bode | **Teimosia**: a cada 25 s, a primeira queda vira um "se segurou!" (não cai e o combo continua) | Chifrada (golpe a pé) | Berro do Bode |
| Corre | **Entrega Expressa**: cada latinha pega dá +4% de velocidade por 4 s (até 6 vezes) | Entrega 540 (manobra) | Marmitas-Bomba |
| Marrom | **Pogo**: golpes a pé em sequência batem +10% por acerto, até +60% | Mosh (golpe a pé) | Microfonia |
| Fominha | **No Ritmo**: manobra que termina na batida vale +12% de pontos e dano, até +60%; fora dela perde um degrau | Pião 540 (manobra) | Piões |
| Rata | **Variedade**: cada manobra diferente no combo vale +6% de pontos e dano (até +60%) | Rata Flip (manobra) | Ratazanas |
| Tijolo | **Muralha**: a pé leva 30% menos dano, e quem bate nele é empurrado | Tijolada (golpe a pé) | Chuva de Tijolos |

---

## 6. Inimigos — `scripts/inimigos/`

| Tipo | Vida-base | Comportamento | Ataque |
|---|---|---|---|
| Zumbi Comum | 24 | Lento, vem em bandos | Mordida/golpe corpo a corpo |
| Corredor | 14 | Rápido e agressivo | Bote (avanço curto) |
| Cuspidor | 32 | Mantém distância | Cusparada ácida (projétil com mira prevista) |
| Bombado | 30 | Corre até você | Explode perto do jogador e ao morrer (fere outros zumbis) |
| Mutante | 95 | Movimento errático | Salto sobre a vítima |
| Tanque | 160 | Lento, muita vida | Pancada pesada em área (com aviso no chão) |
| **Elite** (qualquer tipo) | ×3,5 | Maior (×1,25), coroa de espinhos, olhos brilhantes, rótulo "ELITE", +10% de velocidade | Dano ×1,5 |

- **Bizarros** (6.3; `aparencia_de_zumbis.gd` + `corpo_bizarro.gd`): corpo quase gente com **uma coisa muito errada**, e seis silhuetas que se leem a 25 m.
  Comum com rosto esticado e um de 10 erros (saco de pão, cartaz da Glub, mandíbula no peito, cabide, balde...) ou o erro do lugar (rosto de massa,
  janela, boia fundida, máscara que respira, brasa por dentro); Corredor de quatro; Cuspidor de pescoço mole e garganta acesa; Bombado balão;
  Mutante de dois corpos costurados; Tanque com porta de geladeira ou carcaça no peito. Elite tem o erro exagerado e um segundo rosto. Nenhum é criança.
- **Movimento** (`passos_bizarros.gd` + `animador_de_zumbi.gd`): clipes `bz_*` assados uma vez na biblioteca, 11 poses por segundo com deslocamento liso;
  preparo do golpe suave; tiques; parado, segue o skatista só com a cabeça; uma morte para cada tipo. Zumbi longe atualiza menos.
- **Espanto**: ao perceber, fica 0,5 s imóvel, entorta a cabeça e vem (`ESPANTO`).
- **Gosma no chão** (`gosma_no_chao.gd`): 48 poças reaproveitadas, verde-musgo, roxo-petróleo e laranja queimado.
- **Vozes** (`vozes_da_horda.gd`): três sons por tipo, no máximo 4 ao mesmo tempo; o aviso de golpe sempre passa; às vezes a horda cala por 1 s.
- **IA** (`inteligencia_artificial.gd`): estados PERSEGUINDO, PREPARANDO, ATACANDO, RECUPERANDO,
  SALTANDO e **VAGANDO**. Perseguição pela malha de navegação, separação entre zumbis e preparação do
  golpe com aviso no chão (círculo ou faixa) antes de atacar.
  - **Vagantes** zanzam perto de onde surgiram até **perceber** o jogador: a 19 m (27 m se ele estiver
    no skate acima de 9 m/s, o barulho chama), ao levar dano ou quando um vizinho a até 9 m percebe.
  - Quem persegue e fica a mais de 58 m **desiste** e volta a vagar ali mesmo (não forma um bolo atrás do jogador).
- **Drops**: gemas de XP (×4 em elites), latinhas (sempre em elites), cura e ímã raros.

### Surgimento e lotação — `scripts/fases/sistema_de_ondas.gd`
- **Lotação**: teto de zumbis vivos = 60 × `max_inimigos_mult` da fase (0,7 na Fase 1 até 1,18 na
  Fase 5) + 6 por ciclo, crescendo com o tempo (35% no início, 100% aos ~2 min): ~42 vivos na Fase 1 e
  ~71 na Fase 5. O teto geral é `max_inimigos` (110) do balanceamento. **Nenhuma opção de vídeo muda a
  quantidade de zumbis** (cenário `_video_nao_muda_a_luta`).
- **Perseguidores (60%)**: fluxo contínuo pela taxa da dificuldade, num anel de 24–40 m em volta do
  jogador, **de preferência fora da visão da câmera**, em **grupinhos de 1 a 3**; nunca a menos de 16 m.
- **Vagantes (40%)**: espalhados pelo bairro inteiro, a mais de 38 m do jogador e a mais de 9 m uns dos
  outros. Metade já aparece no início; o resto é reposto aos poucos.
- **Ritmo em voltas** (`Ritmo`): **aperta** por 35 a 45 s (o surgimento sobe de 0,75 a 1,5 vez a taxa), **pico** de 14 s
  com uma horda vinda de uma direção (entra a camada de horda) e **respiro** de 12 a 15 s, em que só surgem vagantes (música só com baixo e chimbal,
  uma cura cai perto). Cada volta traz 12% mais gente. Chefe: fluxo baixo e meia horda a cada 40 s; Sufoco: três atos (seção 8).
- **Primeira onda** (`DadosDaFase.primeira_onda`): da segunda fase em diante, a primeira volta só tem tipos já vistos, sem elites.
- Lotado? O **vagante mais distante** (> 58 m) é reciclado para abrir vaga perto da ação. Zumbis a mais
  de 95 m do jogador reaparecem como vagantes em outro canto do bairro.
- 4 s de carência no início da fase; o tutorial segura as hordas até terminar.

## 7. Chefes — `scripts/chefes/`

| Fase | Minichefe (de noite, a 55% do relógio) | Chefe final (de madrugada) | Vida (minichefe / chefe) |
|---|---|---|---|
| A Pista Velha | O Açougueiro | **O Zelador** | 3.800 / 13.600 |
| Pizzaria 24h | O Inchado | **Rei do Trânsito** | 5.000 / 17.300 |
| Metrô Linha Final | Brutamontes | **Mãe do Metrô** | 5.700 / 19.900 |
| Glub Park | O Salva-Vidas | **O Glubão** (mascote inflável) | 5.400 / 18.600 |
| Usina Nuclear | O Vulto | **A Prensa** | 5.600 / 19.000 |
| Marco Zero | Brutamontes | **O Pro Morto** | 5.700 / 17.600 |

- Modelos humanoides com adereços próprios (`scripts/visual/construtor_de_chefes.gd`); a Mãe do Metrô
  é uma criatura montada por peças (`RigProcedural`) e o Glubão é um `RigDoGlubao`, que infla, murcha, estica e vira bola pela escala das juntas.
- **Casca grossa** (`TetoDeDanoDoChefe`): só no chefe final. Ele aceita o dano que o derrubaria em 110 s, com folga de 18% da vida para um golpe
  grande valer; o que passa disso entra a 5%. Montagem média quase não encosta no teto; só as combinações mais fortes esbarram nele e levam mais de
  um minuto (o combinado é nunca menos de 35 s).
- **Golpe máximo**: um golpe só nunca tira mais de 70% da vida do skatista (`golpe_maximo` no balanceamento).
- **12 ataques** reutilizáveis em `ataques_de_chefes.gd` (investida, pancada, pancada em linha, salto
  esmagador, giro de cutelo, vômito em leque, chuva de destroços, poça tóxica, onda circular, invocar,
  teleporte, emergir). Todos têm **telegrafia** no chão (área vermelha que enche antes do golpe).
- **Visual e ataque do lugar** (v5): o chefe ganha adereços do lugar onde aparece
  (`ConstrutorDeChefes.acessorios_do_lugar`: chapéu de chef na pizzaria, quepe no metrô, máscara de gás
  na usina, capacete de bombeiro no Marco Zero) e um ataque a mais do lugar (`ATAQUE_DO_LUGAR`):
  **pizza giratória**, **trem fantasma**, **onda da piscina**, **barris radioativos** e **desabamento**.
- **O Salva-Vidas** (v6): Apito (chama reforço e acelera por 5 s os zumbis no círculo, `Inimigo.apressar`), Boia no Laço
  (arco com a marca no chão; prende por 1 s, `Jogador.prender`) e Barrigada no Molhado (faixa azul).
- **O Glubão** (v6): Quicada (três saltos com sombra), Rolo (atravessa a arena; em fúria vai e volta), Jato de Glub (leque),
  Encher (puxa o ar e solta uma onda que se pula). Aos 66% ele **fura** (`Furo`): voa pelo caminho marcado e murcha por 4 s,
  levando **dano em dobro** (`Chefe.mult_dano_recebido`). Derrotado, estoura e deixa a casca com o cano da Usina (`CascaDoGlubao`).
- **Formas** (v6.3, `DadosDoChefe.formas`): chefe tem 3 (100, 66 e 33% da vida) e minichefe 2 (100 e 50%). Cada forma é uma linha de dados com nome, limite,
  golpes, intervalo, velocidade, escala, fala e perigo da arena; o corpo sai do `ConstrutorDeFormas` e o passo de `clipe_andar`. A vida **para no limite**: nenhum
  golpe pula forma. Dano 1 / 1,15 / 1,22. A cápsula de colisão não muda com o corpo.
- **Troca** (`TrocaDeForma`): o jogo inteiro pausa (combo, corrimão, carga e pulo voltam intactos), projéteis, poças e avisos somem, o corpo velho encolhe enquanto o
  novo cresce de dentro. 2 s na primeira vez, 1 s depois (`formas_vistas` no salvamento), PULAR encerra, e o skatista volta 0,7 s protegido. Sem skatista de pé troca sem cena.
- **Golpes das formas** (`ataques_de_formas.gd`): varrida, esfregões vivos, sequência, capotagem, bote da grade, vagão sem fim, gêiser, puxão, linha de montagem,
  cópia da manobra, o sorriso, nado e divisão. Todo golpe tem saída com derrapada (`_chefes_desviaveis`) e também sem ela, pulando, andando ou passando de skate
  (`_chefes_sem_derrapar`); os da lista `PELO_AR` não pegam quem está no ar nem no corrimão.
- **Perigo da arena** (`PerigoDaArena`, só na forma 3): sabão (escorrega, não fere), óleo em chamas, trilho elétrico, maré de Glub, pistões e jatos. Avisa 1,5 s antes,
  pega no máximo metade do chão, não alcança quem está no ar ou no trilho e some em 0,6 s na queda.
- O furo do Glubão é a passagem da primeira para a segunda forma. No Marco Zero o Brutamontes já chega na segunda (`segunda_forma_em`), coberto de cinza. Revanche:
  as três formas com 60% da vida (`VIDA_NA_REVANCHE`). A barra tem um risco em cada limite e o `RostoDoChefe` muda junto.
- Barra de vida própria no topo do HUD, cartão de apresentação com nome e título, uma música por chefe.
- **Recompensas**: muitos pontos (5.000 chefe / 1.500 minichefe), XP, latinhas; minichefes deixam um **baú**
  (escolha extra de melhoria). Derrubar o chefe final abre o **Sufoco** (seção 8), que vai até o amanhecer.
- **Apresentação** (`apresentacao_de_chefe.gd`): quando um minichefe ou chefe aparece, o jogo pausa, a
  câmera voa até ele (ângulo baixo, de frente), ele termina de sair do chão e faz a sua provocação, com
  faixas de cinema e um cartão de zine com o nome. Pular/confirmar encerra.
- **Lugar da arena** (`lugar_da_arena.gd`, v6.1): 33 centros por 6 raios (18 a 30 m), nota por trilhos inteiros, cortados, borda do mapa e
  distância do ideal; os 7 melhores passam por raios de física na cerca e pelo caminho entre jogador e chefe. Uns 2 ms.
- **Trilho na arena**: `Trilho.limitar(centro, raio)` guarda os `trechos` que valem (reto e curvo) e `liberar()` devolve tudo. No corte, a
  saída explode e joga para dentro; trilho `interditado` não encaixa nem é mirado. `ArenaDoChefe` confere jogador e chefe a cada quadro de
  física e devolve quem saiu. A cerca usa a `CAMADA_ARENA`.
- **Arena** (`arena_do_chefe.gd`): no chefe da fase, uma barricada de sucata (alambrado com arame farpado,
  pneus, tambores em chamas, carcaças) sobe do chão num círculo em volta do jogador e do chefe; ninguém
  entra nem sai até o chefe cair, e então tudo afunda.

## 8. Fases e o bairro — `scripts/fases/`

| # | Fase | Relógio (fim de tarde → madrugada) | Metas ★ / ★★ / ★★★ (pontos na fase) |
|---|---|---|---|
| 1 | A Pista Velha | 6:00 | 33.000 / 140.000 / 850.000 |
| 2 | Pizzaria 24h | 7:00 | 45.000 / 180.000 / 900.000 |
| 3 | Metrô Linha Final | 8:00 | 65.000 / 225.000 / 905.000 |
| 4 | Glub Park | 8:30 | 78.000 / 285.000 / 1.800.000 |
| 5 | Usina Nuclear | 9:00 | 83.000 / 385.000 / 2.250.000 |
| 6 | Marco Zero | 10:00 | 110.000 / 570.000 / 2.500.000 |

A história (v5) segue uma latinha de **Glub Cola**, um refrigerante verde: a Pista Velha (rua e
skatepark) é o bairro do Bode; as outras cinco são lugares de verdade, cada um com o seu construtor
(`ConstrutorDeLugar`, abaixo), e vão mostrando o caminho até a cidade destruída do fim.

### Relógio da fase e Sufoco — `gerenciador_de_fases.gd`, `sistema_de_estrelas.gd`
- **Toda fase começa no fim de tarde** e escurece com o relógio (`tempo / duracao`): a 55% já é
  **noite** e chega o **minichefe**; no fim do relógio é **madrugada** e chega o **chefe final**. A
  dificuldade (surgimento, vida e dano dos zumbis) cresce junto com o tempo.
- **Vitória na queda do chefe** (v6.1): `_registrar_vitoria()` paga, marca o nó (`Corrida.vencer_no`) e salva; `_concluir()` acerta só a diferença
  no fim do Sufoco. No Marco Zero, `Corrida.ciclo_a_fechar` espera o fim do Sufoco (ou o Continuar) para `fechar_ciclo()`.
- Etapas: `ANOITECENDO` → `CHEFE` → `SUFOCO`. A barra de tempo do HUD enche com o relógio (não com abates).
- Com o **chefe em campo** a barra de tempo some; ela volta no Sufoco com seis tampinhas, uma por baú.
- **Sufoco** (depois do chefe): 3 minutos até o amanhecer, em **três atos** de 1 min (`SistemaDeDificuldade.ATOS`):

  | Ato | Velocidade dos zumbis | Hordas | Latinhas por segundo |
  |---|---|---|---|
  | 1 | normal | a cada 20 s, de um lado | 1 |
  | 2 | +15%, mais elites | a cada 15 s, de dois lados | 1 |
  | 3 | +30%, elites em metade das hordas, minichefe de volta (60% da vida, baú extra) | a cada 10 s, de dois lados | 3 |

  Nenhum zumbi passa de 93% da velocidade de cruzeiro do skate (`TETO_DA_PRESSA`). Lotação cheia troca comuns distantes por tipos mais fortes. O dano da fase
  pesa só 20%, para o amanhecer ser possível também nas últimas. A **cura rende menos a cada ato** (`cura_do_sufoco`, por
  dificuldade): sem isso, zumbi mais forte quase não mudava quem aguentava. Um **baú a cada 30 s** (`BAUS_DO_SUFOCO`); os baús 4, 5 e do amanhecer pagam 60, 100 e 200 latinhas. O vermelho cresce sem parar
  (céu, neblina, borda da tela, relógio rachando) e clareia em menos de 2 s ao amanhecer. O tapume da fase ganha o carimbo **SOBREVIVEU**.
  Quantos chegam ao amanhecer (dezembro de 2026, `ferramentas/qa/medir_sufoco.sh`, 20 partidas por fase, 120 por casa):

  | Dificuldade | Robô bom | Alvo | Robô médio | Alvo |
  |---|---|---|---|---|
  | Rolê | 31% | 30 a 40% | 7% | até 10% |
  | Quebrada | 11% | 10 a 15% | 2%, com curva um pouco mais fácil que a final | até 2% |
  | Deadline | 7,5% | 3 a 8% | 0% (119 partidas) | 0% |

  Com 20 partidas por fase, uma fase sozinha varia bastante; no Deadline, Pizzaria e Marco Zero ficaram em 0 de 20 nessa medida.
  Aos 10 s sobe o **portão de SAÍDA** (`PortaoDoSufoco`) na borda da arena, sempre em lugar aberto:
  - segurar **interagir** por 1 s: sai com tudo (a tábua do portão mostra quantas latinhas);
  - amanhecer: tudo, mais o bônus e o sexto baú;
  - cair: **não encerra a corrida**, mas custa metade das latinhas do Sufoco. A próxima fase começa com a vida cheia.
- **Estrelas** pelas metas de pontos feitos na fase (o HUD mostra quanto falta para a próxima).

### Lugares (fases 2 a 6) — `construtor_de_lugar.gd` + `scripts/fases/cenarios/`
`ConstrutorDeLugar` (filho de `ConstrutorDeBairro`) monta um mapa livre, do tamanho que o tema pede,
sem a grade de quarteirões: `iniciar_lugar(meio, inicio, rumo)`, `cercar`, `fundo_do_lugar`, `piso_xadrez`,
`parede` (com vãos), `balcao` (bordas grindáveis), `rampa_entre`, `guarda_corpo`, `neon`, `moto`,
`engradados`, `caminhao_glub`, e as `vaga`/`vaga_de_trecho` onde os pontos do mundo podem cair;
`fechar_lugar()` distribui interativos e pontos do mundo nessas vagas.

| Fase | Tamanho | O que tem |
|---|---|---|
| **Pizzaria 24h** (`pizzaria.gd`) | 150 × 130 m | estacionamento com motos de entrega (PULO DO DELIVERY), salão de piso xadrez sem teto com balcão de inox, **cozinha com 3 fornos** que lançam o skatista (`Lancador.Tipo.FORNO`, "FUUUM!"), estoque com telhado andável e a pizza gigante, beco de carga, terraço com half-pipe e o drive-thru |
| **Metrô Linha Final** (`metro.gd`) | 180 × 110 m | estação a céu aberto em dois andares: vala com plataformas, trem parado (teto grindável), **trem que não para** (`TremDaLinha`: luz vermelha e buzina 3,2 s antes; atropela zumbis e empurra o skatista), terceiro trilho eletrificado, 4 escadas rolantes com gap, passarelas e as praças de cima (catracas, banca, ônibus, o caminhão da Glub caído na vala) |
| **Glub Park** (`glub_park.gd`, v6) | 170 × 140 m | parque aquático abandonado: portal na boca do mascote, **quatro piscinas secas** (rim, redonda, gota e raia) ligadas por canaletas, **rio lento** seco em anel com boias que empurram, palco (arena do chefe), piscina de ondas, praça de quiosques com telhado andável, parquinho com balde gigante e cogumelos, e a **torre com quatro tobogãs** — o mais alto é a **Goela do Glubão**, a linha de grind mais longa do jogo |
| **Usina Nuclear** (`usina.gd`) | 160 × 160 m | vertical: vestiário, passarelas, 3 tanques (PULO RADIOATIVO), esteiras, sala de controle no alto, cano inclinado comprido para grind, **torre de resfriamento** que é um bowl, cúpula do reator, chaminés listradas e piscinas verdes |
| **Marco Zero** (`marco_zero.gd`) | 175 × 175 m | a cidade destruída: a **cratera** no meio é um bowl redondo de 6 m (arena do Pro Morto), prédio tombado que vira rampa de 14 m, viaduto quebrado com vão, torre deitada (50 m de grind), acampamento dos sobreviventes, outdoor caído da Glub, fogo e carros amassados; ao longe, a torre da usina partida |

**Onda verde** (`mundo/onda_verde.gd`, Glub Park): a cada 40 a 55 s a sirene toca, as luzes amarelas giram e uma marca no chão
mostra até onde ela vai (3,5 s). Ela carrega zumbis, dá um tranco e dano leve no skatista; quem está **no ar em cima do skate**
quando ela chega **surfa** (velocidade e pontos). Lugar alto fica a salvo; na luta com o chefe a máquina espera.

**Trilhos curvos** (`TrilhoCurvo`): borda de tobogã e canto de canal são um trilho só, com direção por ponto
(`Trilho.direcao_em`); o corpo acompanha a curva. `GoelaDoGlubao` vigia a descida inteira e emite `Eventos.feito_da_fase`;
os feitos entram no resultado da fase e podem abrir saídas secretas. Ferramentas novas do `ConstrutorDeLugar`:
`chao_com_buracos`, `piscina`, `canaleta`, `canal_em_anel`, `toboga`, `trilho_curvo`.

Cada lugar tem o seu **som ambiente** (`ambiente_pizzaria/metro/parque/usina/destrocos`), zumbis com o
figurino do lugar misturados aos comuns (`AparenciaDeZumbis.FIGURINOS_DO_LUGAR`: cozinheiros, entregadores,
seguranças do metrô, banhistas de boia de patinho, macacões com máscara de gás, bombeiros) e céu/luz próprios (`dados/fases/*.tres`).

### Bairro (Pista Velha e pistas bônus) — `construtor_de_bairro.gd`
- A **Pista Velha** é a menor das seis: **131 × 131 m** em **3 × 3 quarteirões** de 37 m, ruas de 6 m e carro parado de um lado só
  (`construtor_de_bairro.gd`: `MEIO`, `CENTROS`, `RUAS`, `METADE_QUARTEIRAO`). As outras: Pizzaria 150 × 130, Metrô 180 × 110,
  Glub Park 170 × 140, Usina 160 × 160 e Marco Zero 175 × 175. Depois da borda vem a área proibida (fita e viatura) e os prédios de
  fundo. A montagem é sempre a mesma: caixas, muros e nomes de loja saem de semente fixa.
- Cada fase (`scripts/fases/cenarios/*.gd`) escolhe a **paleta** e a **zona** de cada quarteirão, e o
  quarteirão central é a "assinatura" da fase (onde fica a arena dos chefes).
- **13 zonas**: skatepark com **bowl**, half-pipe, praça com terraço, estacionamento com rampa para o
  terraço, **telhados ligados por pontes**, quadra, obras, comércio, terreno baldio com acampamento,
  contêineres, posto, parque com bacia e metrô a céu aberto. Elas têm rampas, quarter pipes, funbox,
  kickers, escadas com corrimão, bancos, ledges, plataformas, perigos (poças tóxicas, trilho
  eletrificado, fogo), grafites e decoração (carros, árvores, postes, barreiras, tendas, andaimes).
- **Peças CC0 da Kenney** (`scripts/visual/pecas_kenney.gd`) desenhadas em `MultiMeshInstance3D`;
  geometria própria em blocos de 40 m (`MalhaLowPoly.tamanho_bloco`); atlas de texturas
  (`recursos/texturas/atlas_cenario.png`) aplicado em projeção triplanar pelo shader PS1.
- **Luzes**: `LuzesProximas` registra todos os pontos de luz e só os mais próximos da câmera ganham uma
  luz de verdade (trocam a cada meio segundo, com esmaecimento).
- **Interativos** (tecla E): **Caixa de suprimentos** (cura, XP ou latinhas) e **Muro de grafite** (XP, pontos e Multiplicador de Rua).
- **Pixo** (`scripts/fases/pixo/`, 6.2): tinta é **`Decal`**, nunca texto solto. `ferramentas/gerar_pixos.py` lê os textos do próprio jogo (frases, saltos,
  linhas, manobras, nomes das fases) e pinta um PNG para cada um em `recursos/pixos/` (rode de novo ao criar texto; o teste acusa o que faltar).
  `Pixo.criar()` monta o Decal, que só pinta a camada `Pixo.CAMADA` (cenário fixo: gente, zumbi e objeto que se mexe nunca saem pichados).
  `ConstrutorDeCenario.grafite()` é o pixo posto à mão; `PixosDaFase` espalha o resto em parede sólida com a frente livre: tag, turma, topo de prédio,
  prédios do horizonte e as camadas (pixo velho desbotado, atropelo riscado, tinta cinza da prefeitura). Letra gorda colorida só no nome da fase e em um
  ou dois muros grandes. Teto de 64 Decals no cenário de cada fase; o custo ficou dentro da variação da medida (até 5%).
- **Tags dos skatistas** (a de quem é do pedaço aparece mais): Bode (chifres e barbicha) na Pista Velha, Corre (riscos de velocidade) na Pizzaria, Rata
  (orelhas e rabo) no Metrô, Marrom (estrela) no Glub Park, Tijolo (fileira de tijolos) na Usina; no Marco Zero passaram Bode, Rata e Marrom.
- **Turmas rivais** (só cenário, fora da história): **Insones** (Pista Velha e Pizzaria), **Laje Fria** (Metrô), **Mão Suja** (Glub Park e Usina) e
  **Resto de Nada** (Marco Zero). Cada uma tem a sua letra.
- **Muro de taguear** (`Interativo` + `PichacaoDoMuro`): mini cutscene de uns 2 s, sem pular. O jogo inteiro fica pausado (relógio, Sufoco, tiro, poça);
  os zumbis de perto só balançam e rosnam. O skatista chacoalha a lata e pinta a própria tag, com o braço no traço (`TracosDasTags`). Na volta há 0,7 s
  de proteção. Com o chefe da fase vivo o muro fica fechado com tábuas (minichefe não fecha). A "manobra da vez" é spray no alto do muro com as teclas
  parafusadas embaixo (`TeclaNaParede`). A recompensa é a mesma: XP, 750 pontos e +0,5 no Multiplicador de Rua.
- **Pontos do mundo** (`scripts/fases/mundo/`, v4): cada fase define no seu script (`mundo = {...}`)
  quantos de cada aparecem, então cada bairro tem brinquedos diferentes:
  **lançadores** (colchão, bueiro, carro capotado) que jogam o skatista para o alto; **destrutíveis**
  (hidrante, barril, vitrine, poste que tomba); **gaps** com nome e bônus de pontos; **linhas de fio**
  altas para grind (no Metrô e na Usina, **elétricas**: dão choque em quem está embaixo); **máquina de refri**
  (paga latinhas e cura — ou chute e torça); **cofre** (desafio de combo em X segundos: escolha de
  melhoria e latinhas); **esconderijo** trancado (pague ou estoure o cadeado com um FLIP colado no
  portão); **sobrevivente** encurralado em cima de um carro (derrube os zumbis antes do tempo); e o
  **Sucateiro**, que vende tralha em troca das latinhas da corrida e muda de canto de tempos em tempos. Todos aparecem como pinos no mini planeta (`Interativo.cor_no_mapa`).

### Defeitos de cenário: as réguas da 6.2
- **Parede piscando** (`testes/faces_sobrepostas.gd`, ferramenta `ferramentas/qa/faces_sobrepostas.gd`, `SO=ids` ou `SO=cutscenes`): duas faces
  no mesmo plano (menos de 2 mm), viradas para o mesmo lado e que se cruzam. Vale zero nas 11 pistas e nos cenários das cutscenes. Conserta-se
  na origem, separando de 2 a 5 cm. Gente e o shape do segredo (que gira) ficam fora da régua.
- **Sala sem teto** (`testes/interiores.gd`): todo lugar de `pista.lugares` tem teto desenhado, ou o teto **desabou à vista**
  (`pista.desabados`): o salão da Pizzaria (telhas só nas beiradas, chapas penduradas, terças partidas, entulho no chão), a estação do Metrô
  (laje quebrada com vergalhão) e a telha da quadra coberta. A mesma régua confere que a câmera do jogo vê o skatista lá dentro,
  olhando para oito lados.
- **Vazio de cenário** (`testes/vazio_de_cenario.gd`, ferramenta de mesmo nome): grade de 6 × 6 m; casa vazia = nenhum objeto do lugar a menos
  de 8 m. No máximo 5% por fase. Mapas antes e depois em `documentacao/mapas_de_vazios/cenario_*.png` e `cenario.json`.
- Conferir no olho: `FASE=n ROTEIRO=defeitos ferramentas/qa/foto_jogo.sh` (ou `BONUS=id`), folhas `fotos_qa/defeitos_*`.

### Recheio das fases — `scripts/fases/recheio/`
O **tema** (`CenarioDoTema`, funções `objetos_do_tema()` de cada recheio) diz onde a gente está: 9 a 11 objetos de chão e 3 de parede por
fase (orelhão, mesa de bar e carro no tijolo na Pista Velha; moto com baú e caixas de pizza na Pizzaria; catraca e mapa da linha no Metrô;
guarda-sol e mascote quebrado no Glub Park; barril tóxico e empilhadeira na Usina; barraca de sobrevivente e tambor com fogo no Marco Zero).
Nascem só em chão livre, longe de peça de skate, linha e porta, uma malha por tipo repetida em `MultiMesh`.

Depois que a planta da fase está pronta, `RecheioDaFase` (uma subclasse por fase) enche o lugar com semente fixa. A régua é
`testes/mapa_de_vazios.gd`: menos de 3% do chão pode ficar a mais de 3 s de skate de alguma manobra
(antes e depois em `documentacao/mapas_de_vazios/`).
- **Linhas de combo** (`LinhaDeCombo`): 4 por fase, 5 a 8 peças apontando uma para a outra, nome pichado nas pontas. Passar por
  todas sem o combo cair paga 1.800 pontos e latinhas na primeira vez, um quarto depois. Valem nos dois sentidos.
- **Atalhos**: 2 lajes a 3,4 m do chão por fase, só alcançáveis deslizando, com uma mochila de prêmio em cima.
- **Lugares para entrar** (`comodo`, lista `lugares`): 3 a 5 por fase, com teto, luz, algo para achar (`AchadoDoLugar`), coisas
  para quebrar e zumbis que entram e saem.
- **Coisas que quebram** (`Quebraveis`): cerca de 60 a 80 por fase, em `MultiMesh`, com estilhaço e som próprios.
- **Acontecimentos** (`Acontecimentos`): um a cada 20 a 40 s (algo tomba, jato, alarme, revoada, porta batendo, coisa que corre ou
  afunda). O que machuca avisa 1,5 s antes, com o mesmo desenho no chão dos chefes.
- **Situações** (`SituacoesDeZumbi`): zumbis sentados, presos, boiando ou fuçando até perceberem o skatista.
- **Cartazes da Glub** (`CartazDaGlub`): o Pro Morto ainda vivo e sorrindo, mais rasgado a cada fase.

### Entrada da fase — `entrada_da_fase.gd`, `nome_da_fase.gd`
Três segundos com o jogo parado: a imagem forte do lugar, o **nome da fase como objeto 3D** (muro pichado, neon, placa de
estação, letreiro do parque, placa de perigo, placa de rua) e a câmera pousa na do skatista, sem corte. Qualquer tecla pula. Nas
bônus dura 1,5 s; com "Reduzir efeitos" é um plano só. As metas de pontos ficam no tapume do mapa e na pausa.

### Viatura — `patrulha_policial.gd`, `scripts/interfaces/aviso_de_area_proibida.gd`
- A viatura dá voltas pela avenida com o giroflex ligado.
- Cruzou a **linha vermelha**: o HUD mostra "VOLTA PRA ÁREA!" com contagem de **5 s** (`Eventos.area_proibida`).
- Se a contagem zerar com o jogador fora, a viatura acelera, **atropela** (dano pesado, arremesso de
  volta para o bairro, tremor e som) e tenta de novo enquanto ele continuar fora.

### Outros
- **Três dificuldades** (`dados/dificuldades/`, `DadosDaDificuldade`), escolhidas **na porta de cada fase e pista bônus**
  (`EscolhaDeDificuldade`: três tábuas 3D penduradas, cada uma com um objeto, o que muda e quanto paga em latinhas):
  **Rolê** (menos zumbis, ataques espaçados, 0,8× latinhas), **Quebrada** (o padrão) e **Deadline** (zumbis emendam golpes,
  chefes com um ataque a mais, 1,5× latinhas). A última escolha já vem marcada. Na primeira
  vez do jogo as tábuas descem sozinhas depois da intro. O recorde de cada fase guarda a dificuldade em que foi feito (tapume, resultado
  e Estatísticas mostram o objeto dela); no ranking vale a **mais baixa** usada na corrida.
- **Na porta** a câmera do mapa se ajeita (`CameraDoMapa.olhar_a_porta`) para o tapume e o nome da ilha caberem inteiros, em qualquer
  proporção de tela; girar a câmera com a mão solta o enquadramento.
- **Vida dos zumbis**: `vida = base × (1 + (mult_vida − 1) × escala_vida)`. Quanto cada tipo engorda de uma fase para outra está em `escala_vida`.
- **Força dentro de cada fase** (6.3): toda fase começa no nível 1 com três melhorias, então a conta se repete seis vezes. Na Quebrada, com montagem média: três
  cartas em menos de 90 s, nível 13 a 20 no chefe, comum em 3 golpes fáceis no começo e 1 ou 2 no fim, minichefe em 30 a 45 s e chefe em 80 a 120 s. A fase
  seguinte é mais dura por `mult_vida` e `mult_dano`; `mult_xp` segura o nível nas últimas, que têm mais zumbis.
- **Régua**: `ferramentas/qa/tabela_de_forca.gd` conta golpes por zumbi e segundos por chefe com o código real e grava
  `documentacao/tabela_de_forca.md`. Três robôs jogam a fase de verdade: `partida_simulada.gd` (ritmo), `robo_de_pontos.gd` (pontos) e `robo_da_vitoria.gd`, que
  pode morrer e busca cura (`ferramentas/qa/medir_vitorias.sh`).
- **Dificuldade da fase** (`sistema_de_dificuldade.gd`): taxa de surgimento, lotação, vida e dano crescem com o relógio
  da fase e com o nível do jogador; chance de elite por fase. Durante o chefe, a taxa cai; no sufoco, dispara.
- **Céu e luz** (`sistema_de_clima.gd`): o céu procedural segue o relógio — sol baixo e laranja no fim de
  tarde, azul de anoitecer, noite e madrugada quase preta. O mundo fica **escuro com bolsões de luz**
  (postes, vitrines, fogo, faróis): a parâmetro global de shader `noite` escurece tudo e as
  `LuzesProximas` acendem conforme escurece. Clima sorteado entre os da fase (neblina, chuva com relâmpagos, nublado).
- **Ciclos (Novo Jogo+)**: depois da última parada do mapa, a corrida volta ao começo do mapa com
  dificuldade maior e mais recompensas.

### Mapa da cidade — `scripts/mapa/`
Depois de JOGAR (e de cada fase), a corrida passa por um **mundo de ilhas de cidade quebrada** num mar de
Glub Cola, por onde se anda livre de skate: remada, ollie, grind automático e pulo de vãos.

- `MapaDaCorrida` (só dados) é a **única fonte das regras**: 6 fases, 5 pistas bônus, ligações normais, secretas e de bônus.
- `MapaMundi` (cena) junta tudo: ambiente, ilhas, ligações, skatista, câmera, itens, moradores e entrada nas fases.
- `IlhaDoMapa` é a base (herda o `ConstrutorDeCenario`); cada lugar tem seu roteiro em `scripts/mapa/ilhas/`. Ilha a que ainda
  não se chega fica **cinza e sem luz** (`acender`).
- `LetreiroDoLugar`: o nome do lugar é objeto, com letra de volume presa numa placa: luminoso (Pizzaria), caixa de luz (Loja do Seu Zé), placa de
  estação (Metrô), placa de obra (Usina), chapa recortada (Pista Velha e Marco Zero), tábua com lâmpadas (Show). No tapume, o nome é pixo na madeira.
- `LigacaoDoMapa`: pontes de tapume, viaduto, trilho, tobogã, cano, placas pichadas (secretas) e sucata. Fechada, não tem chão. Uma
  ligação nova **se monta na frente do jogador** numa cena de menos de 4 s, que dá para pular.
- `RelevoDoMapa`: o chão em números (caixas, rampas, cilindros, pisos e trilhos), sem motor de física. Responde altura, parede e
  "há sólido aqui?", e calcula aonde se chega rolando (usado nos testes).
- `SkatistaDoMapa`: movimento. **Nunca cai no mar**: na beirada, só decola quando a conta do voo termina em chão ou trilho; senão escorrega
  de lado. `resgates` conta a rede de segurança e deve ser sempre 0.
- `CameraDoMapa`: atrás e acima, desvia de prédio; segurar a tecla do mapa mostra a cidade inteira com os nomes.
- `TapumeDaFase`: a ficha. Sobe do chão perto da entrada com nome em spray, objeto do lugar, três tampinhas (metas),
  `RostoDeChefe` (silhueta até vencer), recorde riscado e, se a saída secreta não foi achada, um rabisco verde.
- `MoradorDoMapa`: cinco personagens com falas curtas que mudam conforme as fases vencidas.
- **Achados**: 8 latinhas por ilha de fase (2 em cada bônus), uma vez por ciclo, valendo 2 cada; e **12 latinhas douradas**
  permanentes (duas por ilha), que liberam o **Shape Glub Premiado** (conquista Doze de Ouro).
- **Continuar** volta ao ponto exato (`Corrida.lugar_no_mapa`); se ele não existir mais, aparece na porta da fase.
- **Saídas secretas** (`SEGREDOS`): A Pista Velha abre a sua se você **aguentar até o amanhecer**; a
  Pizzaria, com **3 estrelas**; o Metrô, com um **combo de 20**; o Glub Park, com a
  **Goela do Glubão descida inteira no grind**. O rabisco verde do tapume dá a pista.
- A **Usina** sempre oferece a **Revanche do Rei** como desvio antes do Marco Zero.
- Salvamentos antigos são migrados (`Salvamento.migrar`, `FASES_RENOMEADAS`): estrelas e corrida salva
  das fases de antes da v5 passam para os ids novos. Na v6 (`VERSAO = 6`) a Usina e o Marco Zero andaram um índice por causa
  do Glub Park; quem já tinha passado do Metrô recebe o parque como concluído. `fases_vencidas` guarda as fases já vencidas.
- Esc abre o `MenuDoMapa` (voltar, configurações, controles, salvar e sair).
- O progresso fica em `Corrida` (`no_do_mapa`, `lugar_no_mapa`, `nos_concluidos`, `saidas_secretas`, `caminhos_vistos`, `latinhas_do_mapa`) e é salvo com a corrida.
- **Modo de teste**: com `"mapa_liberado": true` no `salvamento.json`, todos os caminhos ficam abertos em
  toda corrida e as pistas bônus podem ser jogadas de novo (`MapaDaCorrida.liberado()`). Apagar a chave volta ao normal.

### Pistas bônus — `scripts/fases/modo_bonus.gd`, `cenarios/pista_bonus.gd`
Pistas curtas, sem horda, com relógio e uma meta (que cresce com o ciclo). Cada uma tem o **visual do
lugar mais perto** no mapa (Pista Velha; Pizzaria com motos, engradados e neon; Metrô com azulejo, vagão,
terceiro trilho e a placa LINHA FINAL; Usina com barris verdes e o neon GLUB QUÍMICA). Ao cumprir: latinhas e uma
escolha de melhoria; a pista fica concluída. Ao falhar (tempo ou morte), dá para tentar de novo pelo mapa.

| Pista | Tipo | Regra |
|---|---|---|
| Corrimão Sem Fim (depois da Pista Velha) | grind | latinhas em fila sobre os corrimões e fios; só contam **grindando**; cair custa 3 s |
| Show de Manobras (saída secreta da Pizzaria) | manobras | palco e skatepark com plateia de zumbis; meta de pontos |
| Trilho Energizado (saída secreta do Metrô) | grind | como o Corrimão Sem Fim, com fios elétricos |
| Tobogã Sem Fim (saída secreta do Glub Park) | grind | duas espirais e uma calha que dá a volta na pista; 75 s, 50 latinhas; desemboca na Usina |
| Revanche do Rei (desvio depois da Usina) | revanche | o Rei do Trânsito de novo, numa arena pintada; vencer é a meta |

### Primeira vez e cutscenes — `scripts/cutscenes/`, `Cenas.iniciar_primeira_corrida`
- No **primeiro JOGAR** não há seleção de skatista nem mapa: toca a cutscene de abertura, a cutscene
  pergunta **"QUER APRENDER O BÁSICO?"** (sim liga o tutorial, não marca como visto) e a Fase 1 começa
  com o Bode. Depois da primeira morte ou da primeira fase vencida (`Salvamento.marcar_primeira_corrida_feita`),
  o JOGAR volta a abrir a seleção e o mapa.
- **Cutscenes** (`cenas/cutscenes/cutscene.tscn`): doze, com roteiro em `scripts/cutscenes/roteiros/<id>.gd` e lista em
  `CatalogoDeCutscenes` (tipo `principal` ou `ligacao`, na ordem da história). A história é sempre a da turma, mesmo jogando com
  outro skatista.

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

- **Motor por passos** (`RoteiroDeCutscene` descreve, `CenaDeCutscene` executa): `cena` troca de lugar (corte seco, fusão, preto ou
  xerox; todos os lugares são montados antes de começar), `acao` corre sozinha, `fala` e `narra` **esperam o jogador**, `quadro` é a
  página de zine com letras recortadas, `credito` é a etiqueta do fim. Enquanto a fala espera, a cena continua viva.
- **Gestos** de cada passo: pôr, andar, rolar de skate, manobra, grind, pose, expressão, olhar, segurar e levar objetos, estrago,
  efeitos, som, música, câmera (fixa, em trilho, seguindo, olhando, olho de peixe, tremida). `em(t, gesto)` marca a hora.
- **Peças**: `AtorDeCena` (boneco com pose, olhar, skate e boca que mexe ao falar), `CameraDeCena`, `LegendaDeCutscene`,
  `LugarDeCena` (a fase de verdade ou um cenário próprio de `cenarios/`: rua, telhados, cano, passarela e fábrica).
  O sorteio dos objetos do lugar é fixo (`LugarDeCena.SORTEIO`), para nada cair na frente da câmera.
- **Controles**: Enter / A / clique completa a fala e depois avança (nunca pula ação). Um toque em Esc só avisa; **segurar Esc por
  1 s** pula, com um círculo enchendo.
- Cada uma toca **uma vez** (`cutscenes_vistas` no salvamento; as da v5 ficam com o sufixo `_v5`). A de depois da vitória espera em
  `cutscene_pendente` e toca antes do próximo mapa, mesmo para quem usou "Salvar e sair". Pista bônus não tem.
- **Rever** (Esc da loja, `tela_de_cutscenes.gd`): só as já vistas, mais **VER EM SEQUÊNCIA** (pular volta para a loja). Quem viu a versão antiga
  encontra a fita **VERSÃO NOVA** até assistir de novo (`cutscenes_refeitas_vistas`, sem subir a versão do salvamento).
- **Ritmo** (6.3, `CatalogoDeCutscenes.RITMO`): tempo-alvo e máximo de falas de cada uma. A bateria mede a duração assistindo no ritmo de
  leitura e reprova passar do alvo, fala com mais de 60 letras, fala sem ninguém agindo ou três falas seguidas sem ação. Principais em
  40 a 45 s (a final sem contar os créditos) e ligações em até 12 s.
- **Arma que cai** (`larga_arma`): o que o chefe segura deita no chão ao lado dele, em vez de ficar em pé sozinho.

### Tutorial — `tutorial.gd`, `scripts/interfaces/cartao_do_tutorial.gd`
Na primeira partida, se o jogador pediu na pergunta da abertura (ou se reativado nas configurações), **8 passos** com cartão no HUD, ícones das
teclas e contador ("TUTORIAL 3/8"): remar, ollie, grind, descer do skate, soco (num zumbi de treino), subir de
novo, conquistas/lista de movimentos e o relógio até o amanhecer (minichefe, chefe, sufoco e viatura). Começa 3,2 s depois da apresentação da
fase, **segura as hordas** até terminar e pode ser **pulado** a qualquer momento (Backspace / Back).
Sinais: `Eventos.tutorial_passo`, `tutorial_passo_concluido`, `tutorial_encerrado`.

## 9. Progressão da corrida (roguelite) — `scripts/progressao/`

- **XP** vem das gemas deixadas pelos zumbis (atraídas pelo raio de coleta). XP para o próximo nível: (6 + 4·n) × 1,07ⁿ.
  As três primeiras melhorias chegam em até 90 s na Fase 1.
- **Cada nível dá +4% de dano** (`dano_por_nivel`) e solta uma **explosão de 7 m** que mata comuns e corredores, empurra o
  resto e cura 10%; chefe perde só 1% e nunca morre com ela; no máximo uma a cada 3 s. As cartas abrem 0,4 s depois.
- **Marcos** (`DadosDaMelhoria.marcos`, tabela em `ferramentas/marcos_das_melhorias.json`): toda melhoria e todo poder ganha um
  efeito novo no nível 3 e outro no máximo (nas curtas, no 2 e no 3). A carta avisa. Efeitos em `MarcosDeMelhoria`,
  `HabilidadesEspeciais`, `Derrapada` e `SistemaDePoderes`; `MarcosDeMelhoria.usos` conta quantas vezes cada um agiu.
- **Força visível** (`AtributosDoJogador.forca`, 0 a 1, de dano, área e níveis): aumenta e esquenta a onda, joga os zumbis mais
  longe, engrossa o som, solta mais estilhaços e acende o shape.
- **Subir de nível pausa o jogo** e oferece 3 melhorias em cartas (4 com baú) — teclas 1–4 ou clique.
  Vindas de nível, são **no máximo 2 telas seguidas** (menos de 15 s de jogo entre elas). Do terceiro nível em diante a **melhoria é
  automática**: sobe 1 nível de algo que a pessoa já tem (nunca poder novo nem fusão), sem pausar; `MelhoriasSozinhas` soma as etiquetas
  na direita ("+2 LIXA AFIADA") e a ficha da mochila marca. Nada para melhorar: cura ou latinhas direto. Baú e fita sempre abrem a tela.
- **Gemas e ímã**: com 260 gemas no chão, o XP novo soma na gema mais perto, até 25 cada, e depois na próxima. O ímã puxa num raio de
  45 m, em 6 ondas ao longo de 6 s. Nenhum XP some.
- **O QUE VAI NA MOCHILA?** (`TelaDaMochila.abrir_escolha`): depois do resultado de cada fase (e na virada de ciclo) a pessoa escolhe **3**
  coisas, que seguem até o **nível 3**. Fusão conta como uma, vai inteira e leva as metades sem ocupar lugar. O skatista volta ao nível 1,
  XP zero e vida cheia; os bônus do Sucateiro valem só na fase. Com 3 ou menos, só mostra. Pista bônus não muda nível nem melhorias, e o
  prêmio dela soma às 3. `Corrida.escolha_pendente` fica no salvamento: quem fechou o jogo escolhe ao voltar, no mapa.
- **Cartas** (`CartaDeMelhoria`, peças `CARTA_*` da `Sucata3D`): a raridade é o MATERIAL. Comum = papelão com silver tape;
  Rara = chapa roxa descascada com brilho que atravessa; Épica = tampa de bueiro rachada vazando Glub; Fusão (`evolucao_de`)
  = duas peças soldadas em chamas. Conteúdo em espaços fixos: tecla e raridade, ícone, nome, nível, até duas **fichas**
  (`FichasDeMelhoria`) e **uma frase de até 60 letras** (`frase`, de `ferramentas/frases_das_cartas.json`); em nível de marco, a frase
  é a do marco, com selo MUDA. `TemaDaInterface.caber` diminui a letra até caber (o teste do vazamento confere todas, em todos os níveis).
  Entram da mais comum para a mais rara em menos de 1 s; qualquer tecla completa; 0,2 s de trava; a escolhida é amassada, o ícone
  voa até o skatista e as outras quebram (0,55 s), com 0,5 s de proteção na volta. O HUD some (`Eventos.hud_coberto`).
  Nos testes, `TelaDeMelhorias.instantanea` pula as animações.
- **Mochila** (`TelaDaMochila`, ação `mochila`): a mochila aberta na calçada, vista de cima em 3D, com cada melhoria, poder e fusão como
  objeto (`PecasDasMelhorias.objeto`, o mesmo construtor das peças do corpo) em 46 lugares fixos, na ordem em que foram pegos; tamanho e
  sujeira crescem com o nível. O escolhido levanta e gira; a ficha diz o efeito agora, o próximo nível, o próximo marco e a **dica de
  fusão** (só com uma das metades já pega). À direita, o skatista com as peças e sete atributos com quanto subiram.
  Não abre durante cartas, apresentação de chefe, cutscene nem depois de morrer.
  **Rerrolagem** disponível via Oficina.
- **29 melhorias** em 5 categorias, todas com efeito real nos atributos ou habilidades:

| Categoria | Melhorias |
|---|---|
| Movimento | Rolamentos Turbinados, Remada Forte, Trucks Soltos, Mola no Shape, Rastro de Borracha, Roda Reserva, Freada Brusca |
| Combate | Lixa Afiada, Impacto Amplo, Pancada Brutal, Estilo Lendário, Olho de Lince, Corrente de Combos, Fôlego de Combo, Pés Ligeiros |
| Sobrevivência | Capacete Rachado, Joelheiras Remendadas, Pé de Borracha, Energético Vencido, Escudo de Bueiro |
| Utilidade | Ímã de Geladeira, Leitura de Rua, Olho Grande, Trevo Podre |
| Especial | Aterrissagem Sísmica, Skate Flamejante, Rodas Elétricas, Nitro Punk, Giro Mortal |

- **Poderes** (v4, categoria Especial, `scripts/combate/sistema_de_poderes.gd`): armas automáticas que
  funcionam sozinhas enquanto você anda de skate. **11 de rua** (Boombox, Cachorro Punk, Câmera Lenta,
  Clone Fantasma, Corrente, Corrimão Elétrico, Latas-Bomba, Rojão, Shape Bumerangue, Spray Tóxico,
  Trilha de Gasolina), **5 exclusivos** (um por skatista, tabela da seção 5) e **5 fusões**: com duas
  melhorias específicas no máximo, a carta da fusão aparece (Inferno de Rojão, Matilha Fantasma, Nuvem
  Química, Shape Acorrentado, Show de Alta Tensão). `SistemaDePoderes.descrever` gera o texto das cartas.
- Algumas melhorias aparecem só em certas fases ou com mais frequência no "tema" da fase
  (`DadosDaMelhoria.fases`, `fases_destaque`), para cada bairro ter cara própria.
- **Drops**: zumbis às vezes soltam **cura** e, mais raramente, uma **fita misteriosa** (elites com
  muito mais chance) que abre uma escolha de melhoria, como subir de nível.
- Raridades (comum, rara, épica — as raras aparecem menos) e nível máximo por melhoria.
- A corrida (vida, nível, melhorias, pontuação) é salva no início de cada fase: **Continuar** no menu retoma.

### Visual das melhorias — `scripts/jogador/visual_das_melhorias.gd`
Cada melhoria aparece no personagem ou no skate, e a peça cresce, ganha detalhes e brilho com o nível:

| No corpo | No skate |
|---|---|
| Capacete (rachado → adesivos → faixa dourada), óculos de proteção com lentes verdes (Olho de Lince), óculos de leitura, coroa (Estilo Lendário), corrente dourada com pingente, broche de trevo, asinhas nas costas (Mola no Shape), tampa de bueiro no antebraço, munhequeiras com espinhos (Lixa Afiada), relógio no pulso (Fôlego de Combo), mãos enfaixadas, luvas de slide, ombreiras, joelheiras e cotoveleiras, polainas listradas, solado de borracha, biqueira de aço, asinhas no tênis (Pés Ligeiros), latinha de energético, pochete de latinhas, ímã de ferradura, chave de boca | Molas embaixo do shape, serra circular girando no nariz (Giro Mortal), tanque de nitro na rabeta, aros azuis e faíscas nas rodas (Rodas Elétricas), calotas laranja (Rolamentos Turbinados), brilho de fogo embaixo e chamas saindo da rabeta (Skate Flamejante) |

As peças do corpo ficam presas aos ossos do esqueleto (acompanham as animações). Ao escolher uma
melhoria, a peça surge com um "pop", o corpo pisca na cor da categoria e sai uma onda de cor. Com 6+
níveis somados aparece um **anel de aura** sob o skate (cor da categoria dominante); com 12+, faíscas em volta do corpo.

## 10. Progressão permanente

- **Latinhas** (`Salvamento`): moeda permanente coletada nas fases. Na morte ou ao abandonar, as latinhas
  da corrida vão para a conta.
- **Oficina** (`scripts/interfaces/tela_de_desbloqueios.gd`): 8 melhorias permanentes de atributo
  (Saúde de Ferro, Treino de Rua, Mente Afiada, Bolso Magnético, Sucateiro, Sorte Grande, Respiração de
  Combo, Segunda Chance). Manobras e golpes vêm em **fita** (3.1); personagens, de conquista ou compra.
  A tela é a **bancada 3D** do Sucateiro (`BancadaDaOficina`, v6.2): uma peça por melhoria (Saúde de Ferro = coração de motor; Treino de Rua = halter de cano; Mente Afiada = rádio velho; Bolso Magnético = ímã com latinhas; Sucateiro = carrinho de sucata; Sorte Grande = dado de porca; Respiração de Combo = fole; Segunda Chance = coração remendado).
  Nível = parafuso apertado na chapa, preço a giz na madeira (vermelho = não dá). Comprar aperta o parafuso com faísca; sem latinhas a chave
  escorrega e o preço treme; sem estrelas a peça fica no escuro. `Palco3D` é a base das telas 3D (cortiça, bancada e fliperama).
- **Garagem** (`scripts/skate/personalizacao_do_skate.gd`) — 89 peças: 45 shapes, 17 trucks, 17 rodas, 4 rolamentos e 6 lixas (contando a de
  fábrica de cada tipo). Mural em duas colunas com a **foto 3D** de cada peça (`FotoDaPeca`) na cor da raridade, filtro por
  raridade e por TENHO / FALTA, **VER EM AÇÃO** (a filmadora com a peça que está sendo olhada), o que muda, o conjunto e o que falta dele.
  Bloqueada é silhueta com dica. A **vitrine** (`vitrine_do_skate.gd`) mostra só a peça escolhida, girando ou na mão do jogador.

### Shapes, raridades e efeitos (v6.1)

- **Raridade** (`DadosDoComponente.raridade`): Comum (forma e estampa), Raro (+ rastro), Épico (+ estampa viva e efeito), Lendário (+ muda de
  forma e deixa marca no chão), Maldito (+ som próprio e reação ao combo). `Validacoes` cobra o que cada uma precisa ter e que toda peça
  tenha um jeito de ser conseguida.
- **Dados**: `ferramentas/pecas_do_skate.py` (lido por `gerar_dados.py` e `gerar_dados_v4.py`). **Forma**: `FormasDeShape` (contorno,
  curvas, letreiros e enfeites por `formato`); é só visual: física e colisão não mudam e o tampo fica na altura dos pés. **Estampa e lixa**:
  `DesenhosDosShapes` (48 × 160). **Montagem**: `ConstrutorDeSkate` (malhas e materiais em cache).
- **Vida** (`ShapeVivo` + `shape_vivo.gdshader`): água, crosta de lava, chiado com o rosto do skatista, cone que pulsa, ponteiros, boca...
  Reage a `atividade` (manobra), `combo` e `pulso`.
- **Rastro** (`RastroDoShape`): vem por baixo da fita da família da manobra, mais fraco; Lendário e Maldito marcam o chão na aterrissagem.
  "Reduzir efeitos" diminui partículas e rastro.
- **Efeito** (`EfeitosDoShape`, nó `jogador.shape`): tabela evento → função, com os números no `.tres`. Tudo que o shape causa sai de um
  orçamento de **8% do dano que o skatista já causou na fase** e não mexe no teto de dano dos chefes. Poças com pool de 10.
- **Conjuntos** (`ConjuntosDePecas`): Fogo, Glub, Lata Velha e Barulho. Shape, trucks, rodas e lixa do mesmo tema acendem faíscas nas rodas
  e dão um bônus de até 3%.
- **Como se consegue**: comum e raro na loja; **queda de chefe** (Aquário no Glubão, Lava no Pro Morto, TV no Rei do Trânsito): 25% por
  vitória e garantida na quarta; **segredo no mapa** (`SegredoDeShape`: Freezer no telhado da Pizzaria, Amplificador em cima do palco do
  Glub Park), só de skate, com pulo ou corrimão; lendários e malditos por **desafio** (conquistas). Nunca repete.
- **Trucks e rodas** (v6.3): `TrucksERodas` desenha os 34 formatos (a Garagem e o skate montado usam o mesmo desenho) e `PecasVivas` cuida do que se
  mexe: mola, mandíbula, trilho, mãos, algema (a corrente arrebenta no combo 10), globo, hélice, planeta, efervescente e olho (encara o zumbi mais perto).
  `teste_shapes.gd` confere que nenhum atravessa os 45 shapes nem o chão, parado e em movimento.
- **Várias peças com efeito**: cada uma tem a sua recarga, mas o orçamento de 8% é **um só para o skate inteiro**.
- **Partícula por raridade**: na partida, só durante a manobra. Comum nada, Raro rastro fino, Épico partículas, Lendário rastro forte e marca no pouso, Maldito
  cresce com o combo. A peça mais rara aparece inteira (`RastroDoShape.por_ordem`) e as outras dão um toque de até 3 partículas. Na Garagem, `PresencaDaPeca`
  faz o clima: poeira, brilho leve, partículas do tema, luz com o chão reagindo e, no Maldito, algo vivo saindo.
- **Desafios da 6.3**: `grind_numa_corrida` (300 s, Trilho de Trem), `elites` (100, Mãos de Zumbi), `chefe_sem_cair_no_deadline` (Algema), `ar_num_combo` (8 s,
  Planeta), `bonus_diferentes` (5, Glub Efervescente; pista repetida conta uma vez) e `desvios_numa_fase` (10 perfeitos, Olho). Mandíbula cai da Mãe do Metrô e
  Hélice de Ventilador cai da Prensa.
- **Peça nova** (`PecaNova`): o shape cai girando por até 2 s, pulável. Chefe e segredo mostram na hora, com a fase parada; desafio espera
  o resultado, a loja ou o mapa.

## 11. Pontuação — `scripts/progressao/sistema_de_pontuacao.gd`

Separada de XP e de latinhas. Abates e combos fechados dão pontos multiplicados pelo **Multiplicador de Rua**
(até ×8: +0,04 por abate, +0,35 por combo; cai após 4 s sem ação e ao levar dano) e pelo ciclo.
- **Abate** sozinho leva a rua só até ×1,5 e é multiplicado por ela até ×1,5, e só **com um combo aberto**; fora de combo vale
  metade. Passar disso é com combo.
- No **Sufoco** tudo vale metade dos pontos: o prêmio dele são as latinhas e os baús.
- As **metas de estrelas** saem de medição com três robôs (`testes/robo_de_pontos.gd`, `ferramentas/qa/medir_pontos.sh`); a conta e a
  tabela estão em `documentacao/tabela_de_pontos.md`. São iguais nas três dificuldades.

Bônus por chefes, fase concluída, estrelas e tempo. **Ranking local** com os 10 melhores (Recordes, no fliperama)
e recorde exibido no HUD.

### Recordes no fliperama (6.2) — `scripts/interfaces/tela_de_estatisticas.gd`
O **gabinete** é 3D (`GabineteDeFliperama`, em cima do `Palco3D`): madeira gasta, adesivos de skate e da Glub, queimado de cigarro, uma alavanca
que vai para o lado da troca e um botão por página, que acende e afunda. A tela é de **tubo** (`tubo_de_fliperama.gdshader`: fósforo atrás do
texto, vidro com linhas e canto escuro na frente); o texto no meio é `Label` nítido.
- **Cinco páginas**: Combate, Skate, Corrida, Estrelas (tampinhas por fase nas três dificuldades) e Recordes (os 10 melhores, com skatista, fase
  e dificuldade). Save novo mostra zeros e SEM RECORDE.
- Troca sozinha a cada 7 s. Setas, botões do painel, ombros do controle, Page Up/Down e roda do mouse também trocam; Enter, clique ou PARAR seguram a página.
- Números sobem de 0 ao valor em 0,8 s. Cada um tem o próprio desenho em `SpriteDePlacar` (grade de 14 × 14 no código, sem PNG).
- **Estrelas por dificuldade**: `estrelas_por_dificuldade` no salvamento. `estrelas` continua sendo a melhor de todas (é ela que abre caminhos). Save
  antigo: as estrelas vão para a dificuldade em que o recorde da fase foi feito.

## 12. Interface — `scripts/interfaces/`

Identidade **zine punk / xerox**: preto, cinza concreto, verde ácido, vermelho e branco envelhecido
(`Constantes.COR_PRETO`, `COR_CONCRETO*`, `COR_VERDE_ACIDO`, `COR_VERMELHO`, `COR_PAPEL`). Letreiros na
fonte original **Rua Bode** (pincel anguloso, `ferramentas/gerar_fonte_rua.py`), números e botões em
**Anton**, carimbos gastos em **Rubik Dirt**, apoio em **Barlow** (todas OFL). Rótulos como fitas de papel
(`TemaDaInterface.fita`), números "xerox" com sombra fora de registro (`rotulo_xerox`), adesivos tortos
com contorno grosso. **Só os ícones são pixel art** (melhorias, oficina, conquistas, moeda e estatísticas:
`ferramentas/gerar_icones_pixel.py` → `recursos/interface/icones_pixel/`). Na v4 os ícones ficaram
"achados no lixo": a moldura é de um **material por categoria** — lixa de shape (movimento, manobras),
chapa enferrujada com rebites (combate, abates), papelão com silver tape (sobrevivência), faixa zebrada
(utilidade), concreto com spray escorrendo (especial e poderes), caixote (oficina, a pé), ouro (chefes),
ouro com gosma tóxica (fusões), trilho (grind), concreto rachado (jornada) e xerox (conquistas de
personagem) — e o fundo leva sujeira, ferrugem e escorridos.

### HUD — `hud.gd` (orquestra) + componentes em `scripts/interfaces/hud/`
Cada peça é um componente independente que só lê sinais e dados reais (nada de valores inventados):

| Onde | Componente | O que mostra |
|---|---|---|
| Topo esquerdo | `MiniPlaneta` | Planetinha 3D com o bairro na superfície (chão em retícula de xerox, prédios em volume) que gira com o jogador sempre no centro; zumbis, elites, chefes (pulsando, com seta na borda quando escondidos), caixas e muros. |
| | `BarraDeTempo` | Relógio MM:SS e barra verde ácido que enche com o tempo da fase, marcas do minichefe e do chefe, nome da hora (FIM DE TARDE → ANOITECENDO → NOITE → MADRUGADA — CHEFE! → SUFOCO). |
| Topo direito | `PainelDeNivel` | Número grande do nível e barra de XP; ao subir, o número cresce e pisca verde. |
| | `ContadorPunk` ×2 | Abates (caveira, números vermelhos) e latinhas (latinha 3D girando, verde ácido), com "+N ABATES / +N LATINHAS" somados na janela de 0,45 s. |
| Topo central | (hud.gd) | Pontos, Multiplicador de Rua, meta da próxima estrela, recorde e barras de chefe. |
| Centro | `PainelDeManobras` | Nome da manobra com entrada animada, classe/dano/pontos, combo (×N, pontos × multiplicador reais), janela do combo, histórico das últimas manobras e o carimbo final "COMBO ×N +ganho" (`Eventos.combo_pontuado`) ou "PERDIDO". |
| Baixo esquerdo | `RetratoDeVida` | Retrato 3D (cabeça e ombros) em moldura de tábuas. Rosto `RostoExpressivo` com 10 expressões e `definir_estrago(0..3)`: >75% limpo, 75–50% arranhão e curativo, 50–25% olho roxo e gosma, <25% dente faltando. Vira para o lado do dano (`jogador_ferido(dano, origem)`), grita no combo ≥10, sua abaixo de 30%, língua no grind. Ao lado: nome, vida, modo e as **rodinhas** da derrapada (`RodinhasDaDerrapada`). |
| Perto do skatista | `PertoDoSkatista` | Teclas digitadas no lado livre e adesivo de manobra no outro (desvia do tutorial). |
| Vários | `CentralDeAvisos` | `Eventos.aviso(tipo, texto, dados)`: PERIGO (placa no topo), MANOBRA (adesivo), PREMIO (papelão à direita), ERRO (combo racha), DICA (rodapé). Fila por tipo, perigo na frente, descarte após 3 s salvo `fixo`. O terço central da tela fica sem texto. |
| Baixo direito | `RodapeDeAcoes` | "[TAB] LISTA DE GOLPES", "[ESC] ABRIR MENU", "[R] SAIR DO SKATE" com as **teclas configuradas**; clicar aciona a ação de verdade. |

Também: contador de HITS na luta a pé, sequência digitada, equilíbrio, mensagens, cartão do tutorial,
aviso de área proibida, aviso de conquista e lista de golpes (TAB).

### Morte — `scripts/fases/cena_de_morte.gd` + `tela_de_game_over.gd`
1. **Cena de morte** (uma vez por morte, não dá para pular sem querer): câmera lenta, o rosto do skatista
   vira "morto" (olhos em X), a pose de morte toca; o mundo congela, o som é abafado (passa-baixa no
   barramento de Efeitos, `Audio.abafar`), o HUD some e entram as faixas de cinema. A câmera vai suave até
   o **rosto no centro da tela** (segue o osso da cabeça: serve para qualquer personagem, altura ou pose,
   sem atravessar paredes, chão ou zumbis), pausa dramática, baque surdo e corte para preto.
2. **"SE FERROU!"**: FIM DE JOGO / PARTIDA ENCERRADA, frase sorteada da lista `frases` (editável na cena),
   e as seis **ESTATÍSTICAS DA PARTIDA** em adesivos de papel tortos com contagem subindo — tempo
   sobrevivido, zumbis eliminados, latinhas coletadas, nível alcançado, pontuação total e maior
   multiplicador (`Corrida.maior_multiplicador`). Ao lado, o **mini planeta congelado** com o marcador
   do jogador piscando em vermelho, recorde/ranking e as latinhas levadas para a Oficina. Botões
   **JOGAR NOVAMENTE** (verde ácido, mesma personagem, mantém tudo que é permanente) e **VOLTAR AO MENU**,
   liberados só depois que a tela entra. Os números são fechados (`Corrida.encerrar`) no instante da morte.

### Outras telas
- **Botões** (v6.1): objetos 3D com volume. `TemaDaInterface.botao(texto, ação, tamanho, tipo)`: COMUM = tábua crua, PRINCIPAL =
  tábua com tinta verde que descasca, PERIGO = placa de metal dobrada. `Madeira3D` monta a peça (corpo chanfrado, pregos, letra) e o
  shader `sucata.gdshader` faz a perspectiva e a luz por face. Em `--headless` a peça é um StyleBoxFlat marrom.
  - **Letra**: `TextMesh` em volume com 22 px ou mais e até 16 letras; fora disso, pintada na tábua. O texto continua no `Button`, transparente.
    Placa com Label: `TemaDaInterface.pregar_letra()`.
  - **Foto e ao vivo**: `Sucata3D.foto()` fotografa a peça parada na resolução da janela (cache). O botão em foco é desenhado ao vivo por uma
    `PecaViva`, com o mesmo shader e a mesma pose; no máximo duas ao mesmo tempo.
  - **Objetos do mundo** (tapume do mapa, tapume da ficha, mesa da pausa): `Madeira3D.prancha()`.
  - Prova com placa de vídeo: `ROTEIRO=madeira_prova ferramentas/qa/foto_jogo.sh`; folha dos tipos e estados: `ROTEIRO=madeira`.
- **Teclas** (v6): `TeclaDeSucata` mostra a tecla configurada ou o botão do controle (sinal `Eventos.dispositivo_alterado`,
  emitido por `Configuracoes`) e afunda com a ação. `TemaDaInterface.linha_de_comandos()` monta "[tecla] AÇÃO";
  `GuiaDeComandos` é a tábua da loja que some com o uso e volta após 5 s.
- **Opções de conforto** (v6): `reduzir_efeitos` (tremor a 25%, sem balanço, menos clarão) e `avisos_na_tela`.
- **Menu de fitas** (v6, `lista_de_movimentos.gd` + `PrateleiraDeFitas`; TAB / pausa / opções): uma estante 3D com uma
  prateleira por categoria (golpes a pé, manobras, grind e manual, combos especiais, controles) e **uma fita VHS por
  movimento**, com nome e teclas na lombada e a cor da classe. Bloqueada fica sem etiqueta, com "???" e cadeado. A escolhida
  sai da pilha e a capa de baixo mostra a ficha em até três linhas (`FichaDeMovimento`, também usada pelos testes).
- **Filmadora** (v6, `filmadora.gd` + `EstudioDeManobra`): VER MANOBRA / VER GOLPE põe a fita numa filmadora de ombro. A
  telinha é uma **cena 3D ao vivo** num `SubViewport` de mundo próprio, com o skatista e o shape atuais e as mesmas funções
  de animação do jogo (`BonecoNoSkate`, `LutaAPe.pose_do_golpe`, `EfeitosDeManobra`, `EfeitosMalditos`). Alterna velocidade
  normal e câmera lenta, e as teclas acendem na hora certa. Bloqueada passa em silhueta, com o que falta ("0 / 50 abates").
  Enquanto está ligada, `EfeitosVisuais.destino` aponta para o estúdio e a estante congela; ao fechar, tudo é solto.
- **Números** na interface: sempre `FuncoesAuxiliares.numero_com_virgula(valor, casas)`, nunca `"%.1f"` direto.
- **Abertura** (`inicializacao.gd`): só um **bode 3D low-poly** (`ModeloDoBode`) girando, e vai direto
  para a loja.
- **A loja muda** (`scripts/interfaces/loja/`): o estado é o da fase mais avançada em `fases_vencidas`
  (`DadosDaLoja.das_fases`, em qualquer ordem) e nunca volta atrás. Os sete estados são dados (`dados/loja/*.tres`, gerados
  por `gerar_dados_da_loja.py`: hora e cor do céu, zumbis na rua, estrago do cartaz, o que o Seu Zé faz, falha do letreiro,
  trem, sirene).
  - `MudancasDaLoja`: uma função por estado, que só acrescenta. Peças repetidas em `MultiMesh`; `ocupados` guarda o volume
    de cada coisa. A cada 40 s o trem passa: luz pisca, câmera treme e o que está pendurado balança (sem isso com
    **Reduzir efeitos**).
  - No estado 6 o próprio `CenarioDoMenu` troca a casca (`_aberta()`): sem a parede da vitrine, com teto recortado e cidade ao fundo.
  - `TurmaDaLoja`: os liberados que não são o escolhido (`BonecoDaLoja`) e o Seu Zé. Olham de vez em quando para o objeto
    escolhido; na primeira vez que a loja aparece num estado novo (`loja_vista` no salvamento), param e olham para a novidade.
    Turma e moradores são montados um por quadro.
  - Os sete pontos do menu ficam no mesmo lugar e à vista em todos os estados (o teste traça raios da câmera a 25 pontos de cada um).
- **Menu principal** (`menu_principal.gd` + `cenario_do_menu.gd`): uma **loja de skate de bairro, à noite**, em visão
  geral. Sete pontos, da esquerda para a direita: **parede de shapes** (Garagem), **o seu skatista** (Continuar, só com
  corrida salva), **porta de vidro** (Jogar), **cortiça** (Conquistas), **TV** em engradados (Configurações), **fliperama**
  com o ranking de verdade (Recordes) e **bancada** (Oficina). O balcão é só cenário: o Seu Zé fica ali e a caixa registradora
  mostra as latinhas. Cada ponto está em `_pontos` (centro, tamanho, luz, móveis) e as áreas nunca se sobrepõem
  (`area_na_tela`). O escolhido ganha um **foco de luz** e se mexe (porta abre, papéis voam, TV chia...), o resto da loja
  escurece 35% e só ele tem nome, numa **plaquinha de madeira** 2D presa dentro da tela. A câmera vai em 0,35 s, sem passar
  do ponto. O mouse só escolhe depois de andar mais de 6 px; vale o último que foi usado e A/D segue de onde ele deixou.
  **Esc** abre o menu de zine (`menu_da_loja.gd`).
- **Seleção de skatista** (`fila_de_skatistas.gd`): os cinco na calçada, com o **nome pichado no chão**; o escolhido fica verde
  ácido, dá um passo à frente e um círculo de spray se fecha em volta (`circulo_de_spray.gdshader`). Bloqueado é silhueta e
  "???". As animações são dado (`animacoes_de_skatista.gd`: curta, completa e exclusivo de cada um) e quem toca é
  `AtuacaoDoSkatista`: curta ao passar, movimento exclusivo a cada 6 s parado, completa ao confirmar (a cena só troca no fim;
  confirmar de novo pula). Vizinhos reagem. Não há foco de botão: cada tecla tem um papel (`MenuPrincipal._input`).
- **Ficha do skatista** (`ficha_do_skatista.gd`): tapume 3D com uma folha de papel velho pregada (`papel_pregado.gdshader`: a ponta de baixo
  balança) e um objeto dele pendurado; uma cor só. Trocar de skatista arranca a folha e a próxima assenta. Apelido, frase (até 70 letras),
  três ícones (`skatista_<id>_<qual>`) com etiqueta (SEMPRE, GOLPE ou MANOBRA, PODER) e até 5 palavras, e cinco atributos em **parafusos**
  (cinco por linha, com meio), o forte na cor dele e o fraco apagado. Segurar `detalhes` (Shift / LT) mostra os textos completos, os
  números e a sequência. Bloqueado: conquista com progresso e compra em dois toques.
- **Pausa** (`menu_de_pausa.gd`): uma **página de zine xerocada** (`papel_xerox.gdshader`) em cima de uma
  **mesa 3D low-poly** (`MesaDePausa`, renderizada em 1/3 da resolução e ampliada sem filtro, cara de PS1:
  lata de spray, Glub Cola, fita VHS, caneca, lápis, rolamentos, fita crepe e luminária), com fitas nos cantos, título de letras recortadas, opções escritas à mão (a escolhida ganha
  marca-texto e seta), o **relatório da corrida** (skatista, parada, ciclo, nível, abates, latinhas,
  combo, tempo), e uma **dica do zine** diferente a cada
  pausa. Opções: Continuar, Lista de golpes, Configurações, Reiniciar corrida, Menu principal e Abandonar
  corrida; as ações destrutivas pedem confirmação num **post-it 3D** que cai na mesa (com "CERTEZA?"
  escrito nele; a pergunta e os botões SIM/NÃO ficam por cima).
- **Telas**: escolha de melhoria (cartas), fase concluída (papéis com fita: estrelas, metas, bônus, prêmio do Sufoco). Todo papel é
  `TemaDaInterface.folha_colada()` / `papel_colado()` com letra preta sem contorno; trancado ou por fazer usa `COR_PAPEL_VELHO`.
  Configurações, Garagem, tutorial e fim de jogo seguem isso (nada de painel preto liso). Conquistas, Oficina e Recordes são cenas 3D próprias (`Palco3D`).
- **Teclas dentro de texto**: escreva `{acao}` e passe por `TeclaDeSucata.com_teclas()`, que troca pela tecla configurada ou pelo
  botão do controle. Nunca escreva o nome da tecla à mão.
- **Só com direções**: toda tela abre com um botão em foco, todos se alcançam pelas setas ou pelo direcional e as listas rolam
  junto com o foco (cenário `_telas_so_com_direcoes`).
- **Configurações**: Áudio (volumes e **som lo-fi**), Vídeo (`aba_de_video.gd`: estilo com
  miniatura 3D, tela, predefinição e cada opção dela, "Detectar para mim", contador de FPS), Jogo (sensibilidade, inverter Y, câmera automática, tremor, números de dano,
  **grind automático**, tutorial), Controles (redefinição), Golpes (lista de manobras e golpes).

## 13. Áudio — `scripts/sistemas/gerenciador_de_audio.gd`

Tudo original, sintetizado por `ferramentas/gerar_audio.py` (sem amostras de terceiros):

- **Trilha que acelera** (`scripts/sistemas/trilha_sonora.gd`, filha do `Audio`): cada fase tem quatro etapas, aos 0, 25, 55
  e 80% do relógio, em 144/152/162/174 bpm (Metrô e Usina: 100/110/122/136), cada uma gerada no próprio andamento. O tom nunca muda.
- **Camadas** tocadas juntas (`AudioStreamSynchronized`): base (baixo e chimbal da fase), bateria, riff (o timbre da fase) e horda. A horda troca a
  bateria pela camada dela; o respiro deixa só a base. Bateria e horda são divididas pelas fases da mesma família.
- **Trocas no começo do compasso**, com virada de bateria nos dois tempos antes. A partida só pede (`Audio.pedir_musica`); menus, cutscenes e fim de
  fase cruzam os volumes (`Audio.tocar_musica`).
- **Lutas**: uma faixa por chefe, 8% mais rápida na forma 2 e 16% na 3 (a revanche usa a do Rei), e uma para os minichefes, a 164 bpm. **Sufoco**: 180, 192 e
  204 bpm, uma por minuto.
- **Relógio de batida**: `Audio.batida_atual`, `fracao_da_batida`, `distancia_da_batida` (segundos até a mais perto) e o sinal `Eventos.batida`. Segue a posição real
  da música, descontado o atraso da placa; para na pausa, ignora a câmera lenta (como a música) e conta sozinho sem música. Erro médio medido: 1,5 ms.
- `python -I ferramentas/amostras_da_trilha.py gravar` confere volume, emendas e tamanho, e refaz `documentacao/amostras/`.
- **Efeitos** (23): rodas e grind (loops com tom pela velocidade), fogo, ollie, manobra, aterrissagem, queda,
  impactos (também dos golpes a pé), crítico, combo, combo especial, explosão, raio, cusparada,
  gemido/ataque/morte de zumbi, rugido e pancada de chefe, jogador ferido, sirene e batida da viatura.
- **Ambiente**: vento, chuva, horror. **Interface** (8): clique, seleção, erro, compra, estrela,
  coleta de XP, coleta de latinhas, subir de nível.
- Barramentos **Música** e **Efeitos** com volumes independentes nas configurações.
- **Som lo-fi** (opção, ligado por padrão): o Master corta graves e agudos e reduz a resolução das
  amostras, como caixinha de som velha. O barramento de Efeitos tem um passa-baixa que a cena de morte
  usa para abafar o mundo (`Audio.abafar`).

## 14. Visual

- **Personagens** (`scripts/visual/modelo_humanoide.gd` + `corpo_geometrico.gd`, v4): **bonecos
  geométricos** sobre o esqueleto CC0 da Quaternius. Cada personagem é uma única malha com pele presa aos
  ossos, feita de sólidos facetados (tronco, mangas, calça baggy, tênis grosso, cabeça grande, cabelo e
  acessórios), pintada pelo shader `boneco.gdshader` (superfície 0 = corpo, superfície 1 = traços do
  rosto). Humanos são simétricos e organizados, em cores vivas um pouco gastas; **zumbis** usam a mesma
  linguagem, mas **assimétricos** (pescoço torto, mandíbula deslocada, braços diferentes, corcunda, roupa
  rasgada, feridas, costelas) e dessaturados. As animações da biblioteca continuam valendo.
- **Animação**: clipes da *Universal Animation Library* (CC0) em `recursos/animacoes/humanoide.res`
  (gerada por `ferramentas/importar_animacoes.gd`), com **poses procedurais** por cima
  (`pose_procedural.gd`, um `SkeletonModifier3D`) para postura de skate, grind, manobras e golpes.
- **Animação das manobras por dado** (v6): cada `DadosDaManobra` traz `altura_shape`, `eixo_do_giro`, as curvas
  `curva_da_prancha` / `curva_do_corpo` e os `quadros` (juntas em graus, posição e cola de cada pé, agachamento, shape e
  corpo ao longo do salto). `BonecoNoSkate` lê isso, sem `if` por manobra, e prende os pés com IK; o jogo e a filmadora usam a
  mesma classe. Os dados ficam em `ferramentas/poses_das_manobras.py`. Conferir com `ferramentas/qa/folha_de_manobras.gd`.
- **Rastro por família** (v6, `FitaDeRastro`): fita fina atrás do shape. Ollie branco, Flip amarelo, Giro azul, Pegada
  laranja, Grind vermelho, Manual verde; o som também muda de tom (`DadosDaManobra.TOM_DA_FAMILIA`).
- **Três estilos** (`scripts/visual/estilo_visual.gd`), trocados na hora: o `EstiloVisual` troca o código dos
  shaders compartilhados, então nada é recarregado. `comum_cenario.gdshaderinc` e `comum_boneco.gdshaderinc`
  guardam o que vale para todos.
- **Bonito** (`*_bonito.gdshader`): cor, relevo e rugosidade por ladrilho, sombra macia, oclusão, brilho só no que
  emite luz, neblina com volume, chão molhado e gosma que refletem. Os níveis vêm de
  `configuracoes/renderizacao/qualidade.cfg`.
- **Estilo PS1** (padrão, `recursos/shaders/ps1.gdshader`): vértices presos a uma grade de baixa resolução,
  texturas sem filtro, cor por vértice e textura triplanar do atlas no cenário.
- **Estilo Lo-fi** (`filtro_retro.gdshader`, intensidade ajustável): o mundo 3D em baixa resolução, redução de cores com pontilhado, grão, vinheta e leve aberração cromática — o HUD fica nítido
  por cima. Intensidade ajustável ou desligável; a mesma intensidade solta os vértices na grade
  (`grade_vertices`) e entorta as texturas (`textura_afim`).
- **Gosma** cartunesca verde, roxa ou laranja no lugar de sangue.

## 15. Salvamento e configurações

- `Salvamento` grava `user://salvamento.json`: latinhas, peças e equipadas, desbloqueios, conquistas,
  estatísticas (usadas pelas conquistas), estrelas por fase, recordes, tutorial e corrida em andamento.
- `Configuracoes` grava `user://configuracoes.cfg`: opções e teclas redefinidas (o padrão vem de
  `configuracoes/controles/controles_padrao.cfg`).
