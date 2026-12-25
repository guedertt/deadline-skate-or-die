# Arquitetura

## Princípios

1. **Dados separados da lógica.** Tudo que é conteúdo (manobras, golpes, combos, conquistas, inimigos,
   chefes, melhorias, peças do skate, fases, personagens) é um `Resource` em `dados/`. Os sistemas leem esses dados via
   `BancoDeDados` e não conhecem nenhum item específico. Adicionar uma manobra nova = adicionar um `.tres`.
2. **Sistemas pequenos com uma responsabilidade.** Nenhum script controla o jogo inteiro; o maior
   (`ataques_de_chefes.gd`, ~590 linhas) é uma biblioteca de ataques independentes.
3. **Sinais para comunicação.** Eventos globais passam pelo autoload `Eventos`; nós vizinhos usam
   sinais locais. A interface (HUD, telas) **só escuta** — nunca altera a lógica diretamente.
4. **Sem dependências circulares.** A direção é sempre: utilidades ← dados ← sistemas ← orquestrador
   (`GerenciadorDeFases`) ← interface. Filhos não acessam o pai por caminho de nó; recebem referências
   em `configurar(...)` ou emitem sinais.
5. **Autoloads só para o que é global.** Sete no total (abaixo). Todo o resto vive dentro da cena da fase.
6. **Recursos livres + geração por código.** O esqueleto e as animações (UAL) e peças de cenário vêm de
   pacotes **CC0** (Quaternius e Kenney) e as fontes são **OFL/Apache**, com as licenças junto dos arquivos.
   Os corpos (bonecos geométricos dos humanos e zumbis assimétricos, `CorpoGeometrico`), skates, layout
   do bairro, mapa-múndi, loja do menu, atlas de texturas, ícones em pixel, a fonte Pixo Bode e todo o
   áudio são gerados por código e originais.

## Autoloads

| Nome | Script | Responsabilidade |
|---|---|---|
| `Eventos` | `scripts/sistemas/gerenciador_de_eventos.gd` | Barramento de 48 sinais globais (manobras, golpes, combate, progressão, conquistas, fase, área proibida, tutorial, grind, interface) |
| `Configuracoes` | `scripts/sistemas/gerenciador_de_configuracoes.gd` | Vídeo, áudio, jogabilidade, mapeamento de teclas (redefinição) e presets de qualidade |
| `Salvamento` | `scripts/sistemas/sistema_de_salvamento.gd` | Progresso permanente em `user://salvamento.json` (com número de versão; campos novos são preenchidos com valores padrão), estatísticas e verificação das conquistas |
| `Audio` | `scripts/sistemas/gerenciador_de_audio.gd` | Pool de efeitos, loops (rodas, grind), a trilha em camadas e o relógio de batida (`TrilhaSonora`), som ambiente, barramentos |
| `Corrida` | `scripts/sistemas/estado_da_corrida.gd` | Estado da corrida atual que sobrevive à troca de fase (vida, nível, melhorias, pontuação, ciclo) e o progresso no mapa (parada atual, paradas concluídas, saídas secretas, ligações já montadas, lugar exato do skatista, latinhas do mapa já pegas) |
| `Cenas` | `scripts/sistemas/gerenciador_de_cenas.gd` | Troca de cenas com fade e atalhos do fluxo (menu, garagem, nova corrida → mapa, continuar → mapa, entrar numa parada do mapa, primeira corrida, tocar uma cutscene e voltar) |
| `Toque` | `scripts/toque/controles_de_toque.gd` | Controles na tela do celular: um dono por dedo, botões conforme o momento (no skate, a pé, mapa), pausa ao sair do aplicativo. Parado no PC. Ver `celular.md` |

## Fluxo de cenas

```text
inicializacao.tscn ──► menu_principal.tscn ──► mapa_mundi.tscn ──► jogo.tscn (parada do mapa)
   (bode 3D girando,    (loja de skate 3D)  ▲  (maquete da cidade)  │  fase normal ou pista bônus
    valida dados no        │    ▲            │                       ├─► Tela de fase concluída ─► voltar ao mapa / salvar e sair
    modo debug)            ▼    │            └───────────────────────┤   (última parada: cutscene final na 1ª vez, ciclo seguinte)
                       garagem.tscn                                  ├─► Game over ─► tentar de novo / garagem / menu
                                                                     └─► Pausa (zine na mesa 3D) ─► golpes / configurações / reiniciar / menu

Primeiro JOGAR: menu ──► cutscenes/cutscene.tscn ("intro") ──► pergunta do tutorial ──► jogo.tscn (Fase 1, Bode)
Entrada numa fase pela 1ª vez: mapa ──► cutscene da fase ──► jogo.tscn   (CatalogoDeCutscenes.da_fase)
Primeira vitória numa fase: resultado ──► ligação (ou a final) ──► mapa   (`cutscene_pendente`, Cenas.ir_para_mapa)

menu_principal: seleção de skatista (lá fora, sob o poste), Oficina, Conquistas, Recordes e
Configurações são painéis da mesma cena; cada botão tem um objeto clicável na loja. Esc abre o
menu de zine (`MenuDaLoja`: configurações, controles, cutscenes, sair).
```

`jogo.tscn` é **uma única cena genérica** para todas as fases: o `GerenciadorDeFases` lê
`Corrida.indice_fase`, carrega `DadosDaFase` e instancia a pista (`cena_pista`) e o ambiente. Numa
pista bônus (`Corrida.em_bonus()`) ele usa `cenas/pistas/pista_bonus.tscn` e entrega a regra ao
`ModoBonus` (sem ondas, tutorial nem sufoco).

## Estrutura da cena `jogo.tscn`

```text
Jogo (GerenciadorDeFases)                 orquestrador — PROCESS_MODE_ALWAYS
├── Ambiente (SistemaDeClima)             céu que segue o relógio (fim de tarde → madrugada), neblina, chuva
├── GerenciadorDeInimigos                 pool de zumbis e projéteis, navegação, LOD de física
├── GerenciadorDeChefes                   minichefe de noite (55% do relógio), chefe final de madrugada
├── SistemaDeDificuldade                  escala taxa de surgimento, lotação, vida, dano, elites
├── SistemaDeOndas                        fluxo contínuo + hordas, pontos de surgimento seguros
├── SistemaDeMelhorias                    sorteio/aplicação das melhorias da corrida
├── SistemaDeXP                           XP e níveis
├── SistemaDePontuacao                    pontos e Multiplicador de Rua
├── SistemaDeRecompensas                  gemas de XP, latinhas, cura, ímã, baús
├── Tutorial                              8 passos, segura as hordas (primeira partida ou se reativado)
├── Efeitos                               nó-alvo dos efeitos visuais
├── FiltroRetro (CanvasLayer -1)          pós-processamento lo-fi (o HUD fica nítido por cima)
├── <Pista>                               instanciada em tempo de execução (cenas/pistas/*.tscn); o script
│   └── LuzesProximas                     da fase monta o bairro (ConstrutorDeBairro) e o orçamento de luzes
├── <PatrulhaPolicial>                    viatura da avenida do perímetro (criada pelo GerenciadorDeFases)
├── <ManobraDaVez>                        manobra sorteada que vale ×3 e picha muros
├── <ApresentacaoDeChefe>                 cutscene curta (zoom + ação) quando chega minichefe/chefe
├── <ArenaDoChefe>                        fecha uma área em volta do chefe final
├── <ModoBonus>                           só nas pistas bônus: grind, manobras ou revanche, com relógio
├── <Jogador>                             instanciado em tempo de execução (cenas/jogador/jogador.tscn)
├── <CenaDeMorte>                         criada na morte: câmera até o rosto, som abafado, fade
└── Interface (CanvasLayer 2)             HUD (componentes de scripts/interfaces/hud/, CartaoDoTutorial,
                                          AvisoDeAreaProibida), TelaDeMelhorias, TelaDeFaseConcluida,
                                          TelaDeGameOver ("SE FERROU!"), MenuDePausa
```

**HUD em componentes:** `hud.gd` só monta e liga; cada peça (`MiniPlaneta`, `BarraDeTempo`,
`PainelDeNivel`, `ContadorPunk`, `PainelDeManobras`, `RetratoDeVida`, `RodapeDeAcoes`) é independente,
reutilizável (o `MiniPlaneta` também aparece congelado na tela de fim de jogo) e lê só sinais do
`Eventos` e dados reais (`Corrida`, `GerenciadorDeFases`) — nenhuma fórmula paralela de pontos ou combo.
Elementos 3D do HUD (planeta, retrato, latinha) são `SubViewport` com mundo próprio.

**Pausa:** o orquestrador e a `Interface` rodam sempre; todos os outros filhos são `PAUSABLE`.
As telas de melhoria, pausa e fim de fase pausam a árvore. Os loops de áudio também pausam.

## Estrutura do jogador (`jogador.tscn`)

```text
Jogador (CharacterBody3D, Jogador)        vida, dano, modo a pé/skate, interação, atributos
├── Colisao (cápsula)
├── Movimentacao                          andar/correr/pular a pé
├── ControladorDoSkate                    física do skate (estados ROLANDO, NO_AR, GRIND, MANUAL, CAIDO)
├── Derrapada, Corrimao                   esquiva com cargas; carga, linhas e equilíbrio por reação do grind
├── SistemaDeManobras                     lê comandos → RegistroDeManobras → executa no ar
├── SistemaDeCombos                       janela do combo, multiplicador, combos especiais
├── SistemaDeCombate                      manobra concluída → onda de impacto → dano
│   └── LutaAPe (criado no _ready)        golpes a pé: buffer, sequências, encadeamento, HITS
├── HabilidadesEspeciais                  efeitos das melhorias "Especial"
├── PassivaDoPersonagem (criado no _ready) passiva do skatista (Teimosia, Entrega Expressa, Pogo, Variedade, Muralha)
├── SistemaDePoderes (criado no _ready)   poderes de rua, exclusivos e fusões (projéteis, cães, minas, órbitas...)
├── AnimacoesDoJogador                    ModeloHumanoide (clipes UAL + PoseProcedural), skate, queda
├── CameraDoJogador                       órbita, colisão, tremor, FOV por velocidade
├── IndicadorDeTrilho (criado no _ready)  destaque do corrimão mais próximo e tecla de grind
└── VisualDasMelhorias (criado no _ready) peças das melhorias presas aos ossos e ao skate, aura
```

Fluxo de uma manobra:

```text
Input ─► SistemaDeManobras ──reconhece──► RegistroDeManobras (dados/manobras/*.tres)
             │ manobra_concluida
             ├──────────────► SistemaDeCombos ──► Eventos.combo_atualizado ──► HUD
             └──────────────► SistemaDeCombate ──► CalculadoraDeDano ──► SistemaDeDano
                                                         │ SistemaDeCriticos     │
                                                         ▼                       ▼
                                              Eventos.dano_causado      Zumbi/Chefe.receber_dano
                                                         ▼                       ▼ morreu
                                              números de dano, tremor   GerenciadorDeInimigos ─► Eventos.inimigo_morto
                                                                                 ▼
                                                     XP (gemas), pontuação, latinhas
```

## Pastas

| Pasta | Conteúdo |
|---|---|
| `cenas/principal/` | `inicializacao.tscn` (cena principal do projeto) e `jogo.tscn` |
| `cenas/jogador/`, `inimigos/`, `chefes/`, `itens/` | Cenas reutilizáveis instanciadas pelos gerenciadores e pelo construtor de cenário |
| `cenas/ambientes/` | `ambiente.tscn` (SistemaDeClima) |
| `cenas/pistas/` | Uma cena por fase; o script de cada uma (em `scripts/fases/cenarios/`) monta a geometria |
| `cenas/interfaces/`, `menus/` | Telas de jogo e menus (`menus/mapa_mundi.tscn` é o mapa da corrida) |
| `cenas/efeitos/` | `filtro_retro.tscn` |
| `scripts/<sistema>/` | Um subdiretório por sistema (ver README) |
| `scripts/visual/` | Modelo humanoide, corpo geométrico (bonecos), poses procedurais, aparências de zumbis, chefes, skate e peças da garagem, estampas, malhas low-poly, peças Kenney, luzes, efeitos e materiais |
| `scripts/mapa/` | `MapaDaCorrida` (paradas, caminhos, saídas secretas: só dados), `MapaMundi` (a cena), ilhas (`ilhas/`), ligações, relevo, skatista, câmera, tapumes, moradores e interface do mapa |
| `scripts/fases/mundo/` | Pontos interativos do bairro (`PontoDoMundo`): lançadores, destrutíveis, gaps, fios de grind, máquina de refri, cofre, esconderijo, sobrevivente, sucateiro |
| `scripts/fases/cenarios/` | `pista_velha.gd` e `pista_bonus.gd` (quarteirões do `ConstrutorDeBairro`); `pizzaria.gd`, `metro.gd`, `glub_park.gd`, `usina.gd` e `marco_zero.gd` (lugares livres sobre `ConstrutorDeLugar`) |
| `scripts/cutscenes/` | `CatalogoDeCutscenes` (as doze, em ordem), `RoteiroDeCutscene` (passos e gestos), `CenaDeCutscene` (executa), `AtorDeCena`, `CameraDeCena`, `LugarDeCena`, `LegendaDeCutscene`; `roteiros/` (um por cutscene) e `cenarios/` (rua, telhados, cano, passarela, fábrica) |
| `cenas/cutscenes/` | `cutscene.tscn` (uma cena só; `Cenas.cutscene_atual` diz qual roteiro tocar) |
| `recursos/shaders/` | `ps1.gdshader` (vértices tremidos, triplanar do atlas), `boneco.gdshader` (bonecos geométricos: cor chapada + traços do rosto), `ceu.gdshader`, `filtro_retro.gdshader`, `silhueta_xerox.gdshader` (skatista bloqueado), `papel_xerox.gdshader` (página da pausa) e outros |
| `recursos/modelos_3d/` | `personagens/` (esqueleto Quaternius), `originais/` (UAL, ignorada pelo Godot), `cenarios/` e `objetos/` (kits Kenney); as outras subpastas explicam o que é gerado por código |
| `recursos/animacoes/` | `humanoide.res` e `humanoide_leve.res` (bibliotecas de clipes, a leve sem dedos para zumbis) |
| `recursos/texturas/`, `fontes/`, `interface/` | Atlas do cenário; fontes OFL/Apache + Pixo Bode; ícones e teclas (Kenney + gerados) |
| `recursos/materiais/`, `icones/` | Materiais compartilhados e ícone do jogo |
| `audio/` | `musicas/`, `efeitos_sonoros/`, `ambiente/`, `interface/` (.wav gerados por `ferramentas/gerar_audio.py`) |
| `dados/` | `manobras/`, `golpes/`, `combos/`, `conquistas/`, `inimigos/`, `chefes/`, `melhorias/`, `melhorias_permanentes/`, `componentes/`, `skates/`, `fases/`, `personagens/` |
| `configuracoes/` | `controles/controles_padrao.cfg`, `balanceamento/balanceamento.tres`, `renderizacao/qualidade.cfg` |
| `testes/` | `executar_testes.tscn` + suítes em `jogador/`, `manobras/`, `combate/`, `inimigos/`, `progressao/`, `fases/` |
| `ferramentas/` | Geradores em Python de dados, cenas, áudio, texturas, ícones e da fonte Pixo Bode; `importar_animacoes.gd` (converte os clipes da UAL). Não são carregados pelo jogo |

## Camadas de física

| Camada | Valor | Uso |
|---|---|---|
| MUNDO | 1 | Pista, obstáculos, rampas |
| JOGADOR | 2 | Jogador |
| INIMIGOS | 4 | Zumbis |
| CHEFES | 8 | Chefes e minichefes |
| PROJETEIS | 16 | Cusparadas e destroços |

## Desempenho

- **Pools**: zumbis e projéteis são reaproveitados (ativar/desativar) em vez de criados e destruídos.
- **LOD de física e IA**: zumbis longe fazem `move_and_slide` e decidem com menos frequência (a mais de
  38 m, perseguindo ou vagando, a IA roda 1 a cada 4 quadros).
- **LOD de animação**: os zumbis usam um `AnimationPlayer` avançado manualmente, menos vezes quando estão
  longe, e a biblioteca "leve" sem ossos dos dedos.
- **Aparências compartilhadas**: cada variação de zumbi gera um material único, reaproveitado por todos.
- **Cenário**: peças Kenney repetidas num `MultiMeshInstance3D` por peça; geometria própria em blocos de
  40 m (descartados fora da câmera); orçamento de luzes (`LuzesProximas`).
- **Lotação** por fase e reciclagem de zumbis distantes (`SistemaDeOndas`).
- **Navegação** assada uma vez por fase (≈100 ms) a partir da geometria do bairro.
- **Qualidade** (Baixa/Média/Alta) muda limite de zumbis (70/110/150), sombras, partículas de clima e luzes.

Medição da 6.0.0 (teste de integração, sem gráficos): 120 zumbis ativos ≈ 4,2 ms de física e 3,6 ms de processamento por
quadro (na 5.0.0, 96 zumbis custavam 8,0 / 7,4). A 6.1.0 fica no mesmo patamar: ver `relatorio_de_testes.md`. Com gráficos, lado a lado com a 5.0.0 na mesma máquina, a diferença fica entre
2 e 5%, sempre acima de 140 quadros por segundo. Menu → fase → menu dez vezes: a memória para de crescer assim que as seis
fases foram visitadas (`ROTEIRO=vazamento`).

## Como estender

| Para adicionar... | Faça |
|---|---|
| Manobra | Novo `DadosDaManobra` em `dados/manobras/` (ou em `ferramentas/gerar_dados.py`). Aparece no guia, no reconhecimento e no dano automaticamente. |
| Combo especial | Novo `DadosDoComboEspecial` em `dados/combos/` com a sequência de IDs e o efeito. |
| Tipo de zumbi | Novo `DadosDoInimigo` + um figurino em `aparencia_de_zumbis.gd`. Inclua o ID na `composicao` das fases. |
| Golpe a pé | Novo `DadosDoGolpe` em `dados/golpes/` (sequência com C/B/E/D + S/K/X, dano, alcance, efeitos, clipe) e a linha dele em `ferramentas/fitas_e_efeitos.py` (como se consegue, efeito próprio e visual). |
| Conquista | Novo `DadosDaConquista` em `dados/conquistas/` (estatística, meta, recompensas). |
| Personagem | Novo `DadosDoPersonagem` em `dados/personagens/` (atributos, aparência, animações, preço/conquista). |
| Chefe | Novo `DadosDoChefe` com lista de ataques (nomes da biblioteca em `ataques_de_chefes.gd`) e um modelo em `construtor_de_chefes.gd`. |
| Melhoria | Novo `DadosDaMelhoria` com os modificadores de atributos (ou uma habilidade especial) e uma peça em `VisualDasMelhorias._construir`. |
| Peça de skate | Novo `DadosDoComponente` em `dados/componentes/` (tipo, atributos, preço, estrelas, cores, estampa). |
| Fase | Novo `DadosDaFase` + um script de cenário em `scripts/fases/cenarios/` (tema e zonas do `ConstrutorDeBairro`) + a cena em `cenas/pistas/` (gerada por `gerar_cenas.py`). |
| Zona do bairro | Nova função `zona_*` em `construtor_de_bairro.gd` (coordenadas locais do quarteirão, −28 a 28). |

Depois de qualquer mudança: `python ferramentas/gerar_dados.py` (se usou o gerador) e rode os testes —
`Validacoes` verifica a integridade de todos os dados (sequências duplicadas, referências inexistentes,
valores fora de faixa).
