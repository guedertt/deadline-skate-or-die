# DEADLINE: SKATE OR DIE

Roguelite 3D de sobrevivência zumbi em que **as manobras de skate são a sua arma** e, quando
você desce do shape, **a briga é na mão**. Você rema, pula, gira o shape, desliza em corrimãos e
encadeia combos: cada manobra concluída solta uma **onda de impacto** que fere os zumbis em volta.
A pé, você luta com golpes e sequências no estilo jogo de luta. A história segue uma latinha de
**Glub Cola** pelo caminho do Bode: a pista velha do bairro, uma pizzaria 24h, o metrô, um
parque aquático, a usina nuclear e, no fim, o que sobrou da cidade.

- **Engine:** Godot 4.8 (GDScript, renderizador Forward+, física Jolt)
- **Plataformas:** Windows e **celular Android** (roda também em Linux/macOS pelo editor)
- **Visual:** 3D low-poly com bonecos geométricos (humanos organizados, zumbis tortos e
  assimétricos), filtro lo-fi opcional e interface zine punk / xerox com tipografia de **pixação** e **pixo de verdade** pintado nas paredes
- **Idioma:** todo o jogo, a documentação e o código em português do Brasil

**Tudo o que o jogo tem, as decisões e as ideias, num arquivo só:** [documentacao/CONTEXTO_COMPLETO.md](documentacao/CONTEXTO_COMPLETO.md)

| | |
|---|---|
| ![Fase da pizzaria](documentacao/capturas/fase.png) | ![Mapa em ilhas](documentacao/capturas/mapa.png) |
| ![Escolha da dificuldade](documentacao/capturas/dificuldade.png) | ![Garagem](documentacao/capturas/garagem.png) |

## Jogar no celular

![O jogo no Android](documentacao/capturas/celular.png)

Baixe o `.apk` na página **[Releases](https://github.com/guedertt/deadline-skate-or-die/releases)** e abra no celular Android. É o mesmo jogo, com botões na tela.
Passo a passo e controles: [documentacao/celular.md](documentacao/celular.md).

---

## Continuar o desenvolvimento (com outro Claude ou outra pessoa)

1. Clone o repositório: `git clone https://github.com/guedertt/deadline-skate-or-die bode` e entre na pasta `bode/`.
2. Leia o **[CLAUDE.md](CLAUDE.md)**: regras do dono do projeto, comandos (testes, exportação, QA visual),
   estado atual, pendências e decisões de cada versão. O Claude Code lê esse arquivo sozinho ao abrir a pasta. Outra IA deve
   receber o [CONTEXTO_COMPLETO.md](documentacao/CONTEXTO_COMPLETO.md).
3. Rode `godot --headless --path . --import` uma vez (cria o cache `.godot/`, que não vai para o git) e
   depois os testes (veja abaixo). O executável não fica no repositório: gere com o comando de exportação.

## Como abrir o projeto

1. Instale o **Godot 4.8** (versão padrão, *não* a .NET). Veja [documentacao/instalacao.md](documentacao/instalacao.md).
2. Abra o Godot, clique em **Importar** e selecione o arquivo `project.godot` desta pasta (`bode/`).
3. Na primeira abertura o Godot importa modelos, texturas, fontes, áudios e ícones (cerca de um minuto).

## Como executar o jogo

- No editor: pressione **F5** (cena principal: `cenas/principal/inicializacao.tscn`).
- Pela linha de comando (na pasta `bode/`):

```bash
godot --path .
```

- No celular Android: `.apk` na página [Releases](https://github.com/guedertt/deadline-skate-or-die/releases).
- No PC, pelo executável: `executavel/DEADLINE - SKATE OR DIE 6.3.exe` (precisa do `.pck` de mesmo nome
  ao lado). Como gerar de novo: [documentacao/instalacao.md](documentacao/instalacao.md#5-gerar-um-executável-para-windows-opcional).

## Como executar os testes

```bash
godot --headless --path . res://testes/executar_testes.tscn            # todos num processo só (vários minutos)
godot --headless --path . res://testes/executar_testes.tscn -- --rapido # sem a integração (≈10 s)
GODOT=<Godot console> ferramentas/qa/testes.sh                          # todos, em processos simultâneos (≈7 min)
```

O executor carrega **todos** os scripts, cenas e recursos do projeto (detecta referências quebradas
e scripts que não compilam), roda as suítes unitárias e, por fim, partidas simuladas na cena real.
O código de saída é `0` quando tudo passa. Resultado mais recente:
[documentacao/relatorio_de_testes.md](documentacao/relatorio_de_testes.md).

---

## O jogo em 30 segundos

| | |
|---|---|
| **História** | Doze **cutscenes** com bonecos 3D nos lugares do jogo contam o rastro de uma latinha de Glub Cola, da pista até a cratera: uma antes de cada fase, uma ligação curta depois da primeira vitória e a final com os créditos. A fala espera você; todas podem ser revistas no Esc da loja. |
| **Loop** | Escolha o skatista na calçada da loja e siga pelo **mapa da cidade** (ilhas de cidade quebrada para andar livre de skate, com saídas secretas e **pistas bônus**). Cada fase começa no **fim de tarde** e escurece com o relógio (6 a 10 min). Sobreviva, ganhe XP, suba de nível e escolha melhorias e **poderes** (o jogo pausa). De **noite** chega um minichefe; de **madrugada**, o chefe — com cutscene e **arena fechada**. Derrubou o chefe? Aguente o **Sufoco** até o amanhecer. |
| **Visual** | Zine punk / xerox: mundo 3D lo-fi escuro com bolsões de luz, HUD nítido com mini planeta 3D, retrato do skatista com expressões e ícones em pixel art. Morreu? Câmera no rosto (olhos em X) e a tela **"SE FERROU!"**. |
| **Skate** | 41 manobras em 6 classes, até as **Malditas** (só com combo de 10 ou mais), com famílias de papel diferente no combate (flip certeiro, giro vendaval, pegada que atordoa...), feitas com sequências de direções + botão (Flip/Giro/Grind). Você **começa só com o Ollie e o 50-50**; cada uma das outras é uma **fita** que se ganha de um jeito: desafio (15 Ollies em combo dão o Kickflip), fita escondida na fase, pista bônus, chefe ou conquista. Cada manobra tem um efeito só dela. |
| **A pé** | Luta estilo jogo de luta: 14 golpes (três exclusivos; soco, chute, gancho, voadora, rasteira, golpe com o shape...) com sequências e encadeamentos. Começa só com o **Soco**. |
| **Conquistas** | 60 conquistas permanentes dão skatistas, peças do skate, latinhas e algumas manobras. |
| **Skatistas** | 6 personagens com atributos, porte e animações próprios: **Bode**, **Rata**, **Tijolo**, **Corre**, **Marrom** e **Fominha**, cada um com **passiva**, **movimento exclusivo**, **poder exclusivo** e conquistas que liberam shapes próprios. Os bloqueados aparecem como silhueta de xerox e são liberados por conquista ou comprados com latinhas. |
| **Lugares** | **Pista Velha** (bairro de 131 × 131 m com skatepark, bowl, half-pipe e telhados), **Pizzaria 24h** (fornos que lançam, balcão de inox, estoque com telhado andável), **Metrô Linha Final** (vala com trem que não para, escadas rolantes, terceiro trilho), **Glub Park** (piscinas secas, tobogãs grindáveis e uma onda verde que dá para surfar), **Usina Nuclear** (passarelas, tanques, torre de resfriamento que é um bowl) e **Marco Zero** (a cidade destruída, com a cratera como arena final). Cada um com zumbis vestidos do lugar e brinquedos diferentes: colchões e bueiros que lançam, fios de grind, vitrines e postes que quebram, cofres, esconderijos, sobreviventes e o Sucateiro. Cruzou a linha vermelha da avenida? A **viatura** avisa e, depois de 5 s, atropela. |
| **Zumbis** | 6 tipos com várias aparências cada (civis, presidiário-bomba, tropa de choque...) + **Elite**. Parte deles vaga espalhada pelo bairro e só persegue quando percebe você. |
| **Dificuldade** | Rolê, Quebrada (padrão) e Deadline, escolhidas na porta de cada fase. Depois do chefe vem o **Sufoco**: 3 minutos de horda com baús cada vez melhores e um portão para sair antes. |
| **Chefes** | 5 minichefes e 6 chefes com ataques telegrafados e segunda fase. |
| **Progressão** | Latinhas para a **Oficina** (melhorias permanentes, numa bancada 3D) e a **Garagem** (89 peças em cinco raridades: shapes que se mexem, trucks, rodas, rolamentos e lixas, com efeitos e conjuntos). |
| **Visual das melhorias** | Cada melhoria aparece no personagem ou no skate: capacete, joelheiras, asinhas, corrente, serra no nariz do shape, rodas elétricas, fogo na rabeta... |

Controles completos: [documentacao/controles.md](documentacao/controles.md). No jogo, **TAB** mostra a lista de manobras e golpes.
Na primeira partida um **tutorial** de 8 passos ensina o básico (Backspace pula).

---

## Estrutura de pastas

```text
bode/
├── project.godot            configuração do projeto (autoloads, entradas, renderização)
├── export_presets.cfg       preset de exportação "Windows Desktop"
├── executavel/              jogo exportado (.exe + .pck), fora do controle de versão
├── README.md                este arquivo
├── CLAUDE.md                guia para continuar o projeto (regras do dono, comandos, estado, decisões)
├── .gitignore
├── cenas/                   cenas .tscn por funcionalidade
│   ├── principal/           inicializacao.tscn (splash) e jogo.tscn (uma fase)
│   ├── jogador/  inimigos/  chefes/  itens/  efeitos/
│   ├── ambientes/           ambiente.tscn (céu, clima, luz)
│   ├── pistas/              uma cena por fase (o cenário é montado por script)
│   ├── cutscenes/           cutscene.tscn (uma cena para as doze cutscenes)
│   ├── interfaces/          HUD, telas de melhoria, fim de fase, game over, pausa
│   └── menus/               menu principal, garagem, configurações
├── scripts/                 GDScript separado por sistema
│   ├── jogador/             controle, movimento a pé, física do skate, câmera, animações, visual das melhorias
│   ├── manobras/            reconhecimento de manobras, combos, cálculo de dano
│   ├── combate/             ondas de impacto, luta a pé, dano, críticos, habilidades especiais
│   ├── inimigos/            controlador, IA (perseguir/vagar), ataques, gerenciador (pool) e projéteis
│   ├── chefes/              controlador, biblioteca de ataques, gerenciador
│   ├── progressao/          XP, níveis, melhorias, conquistas, pontuação, recompensas
│   ├── skate/               garagem, componentes, atributos, vitrine 3D
│   ├── fases/               gerenciador da fase, bairro, viatura, ondas, dificuldade, clima, tutorial
│   │   └── cenarios/        o cenário de cada uma das 6 fases e das pistas bônus
│   ├── cutscenes/           catálogo e cena das cutscenes (roteiros com bonecos e quadros de zine)
│   ├── interfaces/          HUD, menus e telas (estilo pixação)
│   ├── sistemas/            autoloads (eventos, áudio, cenas, salvamento, configurações, corrida)
│   ├── visual/              modelo humanoide, poses, aparências, malhas low-poly, skate, efeitos, filtro
│   └── utilidades/          constantes, funções auxiliares, banco de dados, validações
├── recursos/                modelos 3D, animações, texturas, fontes, ícones, shaders e materiais
├── audio/                   músicas, efeitos sonoros, ambiente e interface (.wav originais)
├── dados/                   Resources .tres: manobras, golpes, combos, conquistas, inimigos, chefes,
│                            melhorias, melhorias permanentes, componentes, skates, fases, personagens
├── configuracoes/           controles padrão, balanceamento e presets de renderização
├── testes/                  executor + suítes por sistema (jogador, manobras, combate, ...)
├── ferramentas/             geradores (dados, cenas, áudio, texturas, ícones, fonte, animações)
│   └── qa/                  testes em paralelo, partidas com robô, jornada do jogador, capturas por roteiro,
│                            tabela de força, mapa de vazios, faces sobrepostas, vitrine dos bonecos
└── documentacao/            arquitetura, sistemas, controles, instalação, histórico, testes, decisões,
                             pedidos do dono e o CONTEXTO_COMPLETO.md
```

Detalhes de cada pasta e da comunicação entre sistemas: [documentacao/arquitetura.md](documentacao/arquitetura.md).

## Principais sistemas

- **Skate com física própria** (`scripts/jogador/controlador_do_skate.gd`): momento, remada, curva limitada pelos trucks, derrapagem, rampas e bowls, decolagem, controle aéreo, grind com **encaixe automático** ao cair em cima do corrimão, manual com equilíbrio, queda com rolamento.
- **Manobras como combate** (`scripts/manobras/`, `scripts/combate/`): sequência + botão → manobra → onda de impacto com dano pela classe, combo, transição, repetição, críticos e melhorias.
- **Luta a pé** (`scripts/combate/luta_a_pe.gd`): buffer de comandos com tempo, golpes por sequência, encadeamento e contador de HITS.
- **Conquistas** (`dados/conquistas/`, `Salvamento.verificar_conquistas`): estatísticas permanentes dão latinhas, personagens, peças e algumas fitas. As outras fitas (manobras e golpes) vêm de desafio, fita escondida, pista bônus e chefe (`CaminhoDasFitas`).
- **Bairro grande** (`scripts/fases/construtor_de_bairro.gd`): 13 tipos de zona, peças CC0 da Kenney em MultiMesh, geometria em blocos de 40 m e orçamento de luzes que acompanha a câmera.
- **Viatura** (`scripts/fases/patrulha_policial.gd`): ronda, aviso com contagem e atropelo para quem sai da área.
- **Hordas com desempenho** (`scripts/inimigos/`): pool, navegação, LOD de animação e física, lotação por fase e zumbis vagantes espalhados (120 zumbis a ~4,5 ms de física por quadro).
- **Roguelite** (`scripts/progressao/`): 29 melhorias, 16 poderes e 5 fusões, com marcos no nível 3 e no máximo, cada uma com uma peça visual no personagem ou no skate.
- **Áudio original** gerado por síntese (`ferramentas/gerar_audio.py`): músicas punk/dark que mudam com a situação e efeitos.

Descrição completa: [documentacao/sistemas.md](documentacao/sistemas.md).

## Dependências e créditos

- **Godot 4.8** — nenhum plugin ou addon.
- **Python 3.10+** — *somente* para regenerar dados, cenas, áudio, texturas, ícones ou a fonte com os scripts
  de `ferramentas/` (biblioteca padrão, sem pacotes externos). Não é necessário para jogar.
- **Recursos de terceiros** (todos com licença livre; os arquivos de licença estão junto de cada pasta):
  - Personagens-base: *Universal Base Characters* — **Quaternius** (CC0).
  - Animações: *Universal Animation Library* 1 e 2 — **Quaternius** (CC0).
  - Peças de cenário e carros: *Retro Urban Kit*, *Mini Skate*, *Car Kit*, *Survival Kit* — **Kenney** (CC0).
  - Ícones e teclas: *Board Game Icons*, *Input Prompts* — **Kenney** (CC0).
  - Fontes: Anton, Barlow Condensed, Rubik Dirt, Sedgwick Ave Display (SIL OFL 1.1) e
    Permanent Marker (Apache 2.0).
- **Originais do projeto:** fontes **Rua Bode** e **Pixo Bode** (`ferramentas/gerar_fonte_rua.py` e `gerar_fonte_pixo.py`), atlas de texturas do
  cenário (`gerar_texturas.py`), ícones extras (`gerar_icones.py`), skates, acessórios, zumbis, músicas e sons.

## Informações importantes para desenvolvimento

- **Dados separados da lógica:** para criar uma manobra, golpe, conquista, inimigo, chefe, melhoria, peça ou
  fase, edite `ferramentas/gerar_dados.py` e rode `python ferramentas/gerar_dados.py` **seguido de** `python ferramentas/gerar_dados_v4.py` (ou edite o `.tres`
  no editor e copie o valor para o gerador, que é a fonte). Os sistemas leem tudo via `BancoDeDados`.
- **Balanceamento** global em `configuracoes/balanceamento/balanceamento.tres` (editável no inspetor).
- **Cenas** são geradas por `ferramentas/gerar_cenas.py`; ao mudar a estrutura de nós de uma cena, atualize o gerador.
- **Animações:** os clipes da UAL viram `recursos/animacoes/humanoide.res` por `ferramentas/importar_animacoes.gd`.
- **Autoloads** (só sistemas globais): `Eventos`, `Configuracoes`, `Salvamento`, `Audio`, `Corrida`, `Cenas`.
- **Comunicação** por sinais (`Eventos` para eventos globais; sinais locais entre nós irmãos).
- **Salvamento** em `user://salvamento.json` e configurações em `user://configuracoes.cfg`
  (no Windows: `%APPDATA%\Godot\app_userdata\DEADLINE- SKATE OR DIE\`).
- Ao terminar uma mudança, rode os testes. Histórico de desenvolvimento: [documentacao/historico.md](documentacao/historico.md).
