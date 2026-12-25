# CLAUDE.md — como continuar este projeto

Guia para quem (humano ou Claude) for continuar o **DEADLINE: SKATE OR DIE** (o dono chama de
"BODE"): roguelite 3D de sobrevivência zumbi em que as manobras de skate são a arma, feito em
**Godot 4.8 + GDScript**. Versão atual: **6.3.0**. Leia também o `README.md` e a pasta `documentacao/`.

## Regras do dono do projeto (obrigatórias)

1. **Tudo em português do Brasil**: código (nomes de variáveis, funções, classes, arquivos), interface,
   documentação, mensagens de commit e a conversa com ele. Nunca entregar tela, menu ou explicação em
   inglês "por conveniência". Só os nomes de manobras de skate podem ficar em inglês (Kickflip, 50-50...).
2. **Assets**: só originais (gerados por código) ou com licença livre **CC0 / OFL / Apache**, com a
   licença guardada junto do arquivo. Nada de música com direitos. **Não usar a fonte paga "Street"**
   (a fonte de títulos é original: `ferramentas/gerar_fonte_rua.py`). Referências de estilo (Night Shift,
   Crow Country, PS1, Super Mario World...) servem de inspiração; **não recriar jogos existentes**.
3. Arquivos baixados da internet são **não confiáveis**: cada download numa pasta nova e vazia, e
   Python que os lê roda com `python -I`. **Não instalar pacotes**: as ferramentas são Python puro.
4. **Manter `documentacao/` atualizada** a cada mudança e **rodar os testes antes de entregar**.
   Atualizar `documentacao/historico.md` e `relatorio_de_testes.md` a cada versão.
5. **QA nunca grava o salvamento do jogador** (`Salvamento.gravacao_ativa = false`; as ferramentas
   de `ferramentas/qa/` já fazem isso). Ao rodar o `.exe` exportado para teste, redirecione `APPDATA`
   para uma pasta temporária.
6. **Só encerre processos que você mesmo abriu.** O dono costuma deixar o jogo aberto.
7. "**Abre o jogo**" = rodar o jogo com gráficos em segundo plano
   (`"$GODOT" --path .` com o executável sem `_console`, ou o `.exe` exportado).
8. Não commitar segredos. Não colocar o e-mail do dono em serviços externos.

## Como ele gosta de trabalhar

- Manda listas grandes de pedidos. Antes de uma rodada grande, faça **todas as perguntas de uma vez**,
  numeradas e com alternativas (a/b/c/d) e uma recomendação. Depois ele responde em bloco
  ("a, sim, b/d, todos...") e pede para **"trabalhar sem parar"**: aí não pergunte de novo, siga as decisões.
- Dê **atualizações curtas em PT-BR** enquanto trabalha.
- Mostre o resultado visual: tire capturas com `ferramentas/qa/` e confira antes de dizer que está pronto.
- No fim, diga o que foi feito, o resultado dos testes e onde está o executável.

## Ambiente e comandos

Godot **4.8 estável (não .NET)**. Defina a variável `GODOT` com o executável **console**, por exemplo:

```bash
# instalação via winget no Windows:
export GODOT="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.8-stable_win64_console.exe"
```

| Tarefa | Comando (na raiz do projeto) |
|---|---|
| Reimportar (depois de criar um `class_name` novo ou PNG novo) | `"$GODOT" --headless --path . --import` |
| Todos os testes, em processos simultâneos (~3 min) | `ferramentas/qa/testes.sh` |
| Um cenário de integração só | `"$GODOT" --headless --path . res://testes/executar_testes.tscn -- --cenario=_tutorial` |
| Testes rápidos, sem a partida simulada (~4 min) | `"$GODOT" --headless --path . res://testes/executar_testes.tscn -- --rapido` |
| Só uma pasta de testes rápidos (`carregar`, `manobras`, `combate`, `progressao`, `inimigos`, `fases`, `interface`) ou uma suíte | `... -- --pasta=combate` ou `... -- --suite=shapes` |
| 30 partidas inteiras com robô (6 fases × 6 skatistas, 3 dificuldades, ciclo 2) | `ferramentas/qa/partidas.sh` |
| Jornada do jogador novo, com teclas de verdade e salvamento temporário | `ferramentas/qa/jornada.sh` (fotos em `fotos_qa/jornada/`) |
| Percorrer o caminho que abre cada ponte (fase até a travessia) | `ferramentas/qa/caminho_da_ponte.sh` (`JOGO="x.exe"` roda no exportado) |
| Abrir cópias de salvamentos antigos e conferir que nada se perde | `ferramentas/qa/jogador_antigo.sh [a.json ...]` |
| Jornada ou salvamento copiado, dentro do `.exe` exportado | `JOGO="x.exe" ferramentas/qa/no_executavel.sh jornada` (ou `jogador_antigo copia.json`) |
| Refazer a tabela de força | `"$GODOT" --headless --path . -s ferramentas/qa/tabela_de_forca.gd` |
| Pesar telas e fases, procurar vazamento | `ROTEIRO=peso_das_telas`, `peso_da_fase` (com `FASE=n`) ou `vazamento` no `foto_jogo.sh` |
| Exportar o `.exe` (Windows) | `rm -rf .godot/exported && "$GODOT" --headless --path . --export-release "Windows Desktop" "executavel/DEADLINE - SKATE OR DIE 6.3.exe"` |
| Exportar o APK (Android; ver `documentacao/celular.md`) | `ferramentas/exportar_celular.sh` |
| Fotos como se fosse celular | `TOQUE=1 RES=1600x720 ROTEIRO=toque ferramentas/qa/foto_jogo.sh` |
| Capturas de QA de um roteiro | `ROTEIRO=loja ferramentas/qa/foto_jogo.sh` (fotos em `fotos_qa/`) |
| Juntar capturas numa folha | `python -I ferramentas/qa/folha.py fotos_qa/folha.png 3 2 fotos_qa/a.png fotos_qa/b.png` |
| Folha com todas as manobras em 6 quadros | `PERSONAGEM=bode MANOBRAS=kickflip,heelflip "$GODOT" --path . -s ferramentas/qa/folha_de_manobras.gd --resolution 1920x1080` |
| Os shapes em folha (`SO=ids`, `LADO=baixo/cima/montado/manobra/combo`, `TIPO=trucks/rodas`) | `SO=deck_lava LADO=manobra SAIDA=folha.png "$GODOT" --path . -s ferramentas/qa/folha_de_shapes.gd --resolution 1920x1080` |
| As poses das cutscenes nos seis corpos (`POSES=cruza,bebe`, `LADO=frente/tras/perfil`, `SEGURA=guitarra@correia`) | `SAIDA=folha.png "$GODOT" --path . -s ferramentas/qa/folha_de_poses.gd --resolution 1280x720` |
| Vida dos chefes, metas e totais em `sistemas.md` (depois de mudar dados) | `python -I ferramentas/numeros_da_documentacao.py` |
| Os 60 troféus ou as 8 peças da bancada em folha | `DE=trofeus SAIDA=folha.png "$GODOT" --path . -s ferramentas/qa/folha_de_objetos.gd --resolution 1920x1080` |
| Achar parede piscando (duas faces no mesmo lugar) | `"$GODOT" --headless --path . -s ferramentas/qa/faces_sobrepostas.gd` |
| Em que ordem as fitas saem (robô em dois ciclos; demora) | `PERFIL=medio SEMENTE=1 "$GODOT" --headless --path . -s ferramentas/qa/ritmo_das_fitas.gd` |
| Refazer as tabelas de fitas da documentação (depois de mudar dados) | `python -I ferramentas/tabelas_das_fitas.py` |
| Refazer as texturas do estilo Bonito | `python -I ferramentas/gerar_texturas_bonitas.py` e depois `--import` |
| Refazer a trilha (ou só um nome) e conferir volume, emendas e tamanho | `python -I ferramentas/gerar_audio.py trilha [zelador]`, `python -I ferramentas/amostras_da_trilha.py gravar` e depois `--import` |
| Refazer os pixos | `python -I ferramentas/gerar_pixos.py` e depois `--import` |
| Medir pontos por fase com três robôs (demora; `CONTINUAR=1` retoma) | `PARTIDAS=20 SAIDA=pontos.jsonl ferramentas/qa/medir_pontos.sh 11` e depois `python -I ferramentas/qa/tabela_de_pontos.py pontos.jsonl --sugerir` |
| Quantas vezes cada robô **vence** a fase morrendo de verdade (e nível, três cartas, tempo dos chefes) | `PARTIDAS=20 PERFIS="iniciante medio bom" SAIDA=vitorias.jsonl ferramentas/qa/medir_vitorias.sh 8` |
| Quantas vezes o robô chega ao amanhecer no Sufoco | `PARTIDAS=20 SAIDA=sufoco.jsonl ferramentas/qa/medir_sufoco.sh 8` (`PESOS="0.85,1.2,2.3,4.2"` experimenta outra curva) |
| Vitrine dos bonecos | `VITRINE=humanos ferramentas/qa/vitrine.sh` (ou `zumbis`, `chefes`, `perto`) |
| Liberar tudo no save para testar (jogo fechado!) | `python -I ferramentas/qa/liberar_tudo.py . "<salvamento.json>" "<copia.json>"` |

- Ícone do jogo (janela e `.exe`): `python -I ferramentas/gerar_icone_do_jogo.py` (desenho em grade dentro do script).
- A saída dos testes termina com `Testes: N | verificações: N | falhas: 0`. O executor também carrega
  **todos** os `.gd/.tscn/.tres/.gdshader` do projeto: scripts soltos fora de pastas com `.gdignore`
  precisam compilar (por isso `ferramentas/qa/` tem `.gdignore`).
- O aviso "N resources still in use at exit" ao encerrar é conhecido e inofensivo.
- Para exportar é preciso ter os export templates 4.8 em `%APPDATA%\Godot\export_templates\4.8.stable`.
  `executavel/` não vai para o git (o `.exe` tem ~105 MB).
- Salvamento do jogador: `%APPDATA%\Godot\app_userdata\DEADLINE- SKATE OR DIE\salvamento.json`
  (e `configuracoes.cfg`). Com o jogo aberto, ele sobrescreve edições externas.
- Roteiros de QA disponíveis em `ferramentas/qa/capturar.gd` (bloco `match roteiro`): `menu`, `loja`,
  `mapa`, `bonus` (com `BONUS=...`), `pausa_zine`, `poderes`, `pecas_poderes`, `mundo`, `intro_chefe`,
  `intro_mini`, `hud`, `hud_v4`, `morte`, `luta`, `grind`, `queda`, `garagem`, `oficina`, `tutorial`,
  `policia`, `distribuicao`, `visual_melhorias`, `ceu` (com `FASE=n`), `panorama` (com `FASE=n`), `loja_sem_texto`,
  `loja_continuar`, `cutscene` (com `CUTSCENE=id` e `FOTOS="1.5,4,9"` em segundos), `rostos`, `fitas` (com `SO=id1,id2`), `telas`, `menus_da_loja`,
  `cartas`, `garagem_shapes`, `peca_nova` (com `SO=id`), `segredos` (com `FASE=1` ou `3`), `shape_nas_telas` e `shape_em_acao` (com `SO=id`), `fichas`, `mochila`, `cortica`, `oficina`, `fliperama`, `fliperama_vazio`, `fitas_novas`, `o_que_vai`, `estilos` (com `FASE=n` e `NIVEL=0..3`), `aba_de_video`, `bonito` e `bonito_mapa` (com `ESTILO=0..2`), `fita_escondida` (com `FASE=n`), `visual_das_fitas` (com `SO=ids`), `pixos`, `muro` e `defeitos` (com `FASE=n`), `recheio` (com `FASE=n`), `fins`, `vazamento`, `peso_das_telas` e outros. Para um caso novo,
  acrescente um roteiro com os passos que já existem (`cena`, `fase`, `esperar`, `foto`, `pressionar`,
  `apertar`, `metodo_menu`, `no`, `zumbis`, `melhorias_visuais`...).

## Repositório (git)

- **Público, do dono (é aqui que o trabalho continua)**: `https://github.com/guedertt/deadline-skate-or-die` (remoto `guedertt`). Ramos `v6.3` e `celular` (o mesmo jogo com toque e exportação Android).
- Público anterior: `https://github.com/oudbreno/deadline-skate-or-die-publico`, ramo `main`, a partir da 6.1.0. Só leitura.
- Privado e antigo: `https://github.com/oudbreno/deadline-skate-or-die` (até a 5.0.0). Os históricos têm os mesmos commits, mas com identificadores diferentes: no
  público o e-mail do autor foi trocado pelo anônimo do GitHub. **Não misture os dois** e não faça push do repositório antigo no público.
- O público é visível para qualquer pessoa: nunca comite e-mail, senha, salvamento do jogador nem caminho de pasta pessoal. Antes do primeiro commit numa máquina
  nova: `git config user.email "oudbreno@users.noreply.github.com"`.
- Commits com mensagem em PT-BR. Faça commit/push quando o dono pedir (ou ao fechar uma versão que ele aprovou).
- Fora do git (`.gitignore`): `.godot/` (cache, recriado com `--import`), `executavel/`, `fotos_qa/`.
  O `.gitattributes` mantém LF (padrão do Godot) e marca os binários.
- Ao clonar numa máquina nova: instale o Godot 4.8, rode `--import`, depois os testes.
- **Releases**: o jogo pronto vai como `.zip` numa Release (6.1.0 no público; 4.0.0 e 5.0.0 no antigo), porque o
  `.exe` passa do limite de 100 MB por arquivo do git. Para uma versão nova: exportar, zipar o `.exe` e o
  `.pck` (mesmo nome, com um LEIA-ME), criar a Release pela API do GitHub e enviar o `.zip` como asset.
  Não há `gh` instalado na máquina do dono; o git usa o Git Credential Manager.

## Mapa do código

- **Arquitetura, autoloads, fluxo de cenas, pastas**: `documentacao/arquitetura.md`.
- **Todos os sistemas** (movimento, manobras e famílias, luta a pé, skatistas e passivas, inimigos,
  chefes com apresentação e arena, fases e pontos do mundo, mapa da cidade, pistas bônus, poderes,
  interface, áudio, visual): `documentacao/sistemas.md`.
- **Controles**: `documentacao/controles.md`. **Instalação e exportação**: `documentacao/instalacao.md`.
- **Tudo num arquivo só**: `documentacao/CONTEXTO_COMPLETO.md` (gerado por `python -I ferramentas/gerar_contexto.py`: o jogo explicado, o catálogo tirado de
  `dados/` e as decisões). Rode de novo sempre que mudar dados, o prompt ou as decisões; a bateria reprova se ele estiver velho.
- **Porquê, recusas e ideias do dono**: `documentacao/decisoes_e_ideias.md`. Leia antes de propor algo; decisão nova entra lá no mesmo commit. Os pedidos
  originais estão em `documentacao/pedidos_do_dono/`.
- **Prompt para outra IA**: `documentacao/prompt_para_outra_ia.md` (o jogo inteiro e as regras, para o dono
  colar em outra IA). Atualize junto com o `historico.md` a cada versão.
- Conteúdo é dado (`dados/*.tres`); muitos são gerados por `ferramentas/gerar_dados*.py`. Ícones:
  `ferramentas/gerar_icones_pixel.py`. Sons: `ferramentas/gerar_audio.py`.
- Pontos de entrada úteis: `scripts/fases/gerenciador_de_fases.gd` (orquestra a fase),
  `scripts/jogador/controlador_do_jogador.gd`, `scripts/sistemas/estado_da_corrida.gd` (autoload `Corrida`),
  `scripts/sistemas/sistema_de_salvamento.gd` (autoload `Salvamento`), `scripts/mapa/`,
  `scripts/interfaces/` (menus, HUD, `tema_da_interface.gd` com os componentes visuais),
  `scripts/visual/corpo_geometrico.gd` (bonecos), `scripts/combate/sistema_de_poderes.gd`.

## Armadilhas conhecidas (GDScript / Godot 4.8)

- **Celular**: toda tela nova precisa funcionar com o dedo (`Configuracoes.no_celular()`, `documentacao/celular.md`). Botão que fica na tela junto com os controles de toque
  não recebe o clique: o dedo tem de acioná-lo direto, como `InterfaceDoMapa.entrar_com_o_dedo`. A chave do APK mora fora do projeto e nunca vai para o git.

- Evite lambdas de várias linhas dentro de argumentos de chamada; use um método.
- `var x := [a, b][i]` não infere tipo: declare o tipo.
- `"%d" % texto` com String dá erro "a number is required": use `%s`.
- Timers que precisam correr com o jogo pausado: `get_tree().create_timer(t, true, true)`.
- `Trilho.ponto_a/ponto_b` são locais: use `trilho.global_transform * trilho.ponto_a`.
- Objetos 3D clicáveis precisam de `get_viewport().physics_object_picking = true`.
- `grab_focus` adiado num controle que pode sair da árvore: use o `_focar(controle)` dos menus.
- Escala da interface: base 1280×720 com `stretch canvas_items` (tamanhos de UI pensados nessa base).

## Estado atual (v6.3.0, dezembro de 2026)

6.3.0 no PC: 328 testes, 53.194 verificações, 0 falhas. Com o celular: 336 testes, 53.633 verificações; falta só repetir `--desempenho` com o computador livre (ver `relatorio_de_testes.md`). O andamento de cada etapa, com as decisões tomadas, está em
`documentacao/prompts_v6_1/PROGRESSO.md` (e o da 6.0 em `documentacao/prompts_v6/PROGRESSO.md`):
- **6.3, em uma linha cada** (ver `documentacao/prompts_v6_3/PROGRESSO.md`):
  - **Toda fase começa no nível 1** com até três melhorias (nível 3) escolhidas na `TelaDaMochila`; no máximo duas telas de cartas seguidas (`MelhoriasSozinhas`).
  - **Vídeo**: três estilos (Lo-fi, PS1, Bonito) e opções separadas; nada disso muda a quantidade de zumbis.
  - **Música**: `TrilhaSonora`, quatro etapas por fase e uma faixa por forma de chefe, com relógio de batida.
  - **Sufoco** em três atos; curva e cura por dificuldade em `SistemaDeDificuldade` (`pesos_do_sufoco`, `cura_do_sufoco`), medidas com `medir_sufoco.sh`.
  - **Zumbis bizarros, sem susto**; **chefes com formas** (`dados/chefes/*.formas`, `TrocaDeForma`, `AtaquesDeFormas`).
  - **Seis skatistas**: corpo por dado (`ProporcoesDoCorpo`, `JeitoDoCorpo`, `TralhaDosSkatistas`); Fominha joga no ritmo da música.
  - **Trucks e rodas** com forma própria e partícula por raridade (89 peças, 60 conquistas); teto de dano dos chefes: 35 s no pior caso.
  - **Cutscenes** em até 45 s (`CatalogoDeCutscenes.RITMO`), com VERSÃO NOVA para quem viu a antiga.
- **6.2, em uma linha cada** (ver `documentacao/prompts_v6_2/PROGRESSO.md`):
  - Fases cheias do próprio tema, sem parede piscando (`testes/faces_sobrepostas.gd`) e Pista Velha de 131 m.
  - **Pixo** é Decal (`scripts/fases/pixo/`, texturas de `ferramentas/gerar_pixos.py`); muro de taguear com mini cutscene.
  - **Fitas**: cada manobra e golpe tem uma forma de conseguir e um efeito próprio (`ferramentas/fitas_e_efeitos.py`, `CaminhoDasFitas`,
    `DesafiosDasFitas`, `EfeitosProprios` com teto de 8%). Salvamento versão 9 (10 na 6.3).
  - **Telas 3D** em cima do `Palco3D`: cortiça (`TelaDeConquistas`), bancada (`TelaDeDesbloqueios`) e fliperama (`TelaDeEstatisticas`). Objeto low poly se faz com
    `OficinaDeObjetos`; objeto no meio de texto é `MiniaturaDeObjeto`. Conquista ou melhoria nova precisa do objeto dela (o teste cobra).
- **Interface de sucata**: botões de tábua 3D com letra pregada (`Madeira3D` + `Sucata3D`), teclas 3D que seguem teclado/controle (`TeclaDeSucata`), papel colado
  (`TemaDaInterface.folha_colada`). Nada de painel preto liso. Em texto, tecla é `{acao}` + `TeclaDeSucata.com_teclas()`.
- **HUD**: `Eventos.aviso(tipo, texto, dados)` com lugar por tipo (`CentralDeAvisos`); terço central livre; rostos novos.
- **Movimento**: `Derrapada` (Q / RB no skate; freio no Ctrl; skate no R, 2 cargas, desvio perfeito); corrimão acelera, carrega e explode; equilíbrio por
  reação (um toque para o lado contrário).
- **Manobras**: 39 em 6 classes; Lendárias transformam a manobra no ar; Malditas com H e combo de 10 ou mais.
- **Filmadora** e estante de fitas VHS; **cartas 3D** por raridade; **mochila** (I / L3).
- **6 fases** (Glub Park é a de índice 3) cheias de linhas, atalhos e lugares; **5 pistas bônus**.
- **Força**: +4% por nível, marcos no 3 e no máximo, explosão de nível, 3 dificuldades (`dados/dificuldades/`) escolhidas **na porta de cada fase**, ondas com respiro,
  Sufoco de 3 min com baús e portão. Chefe final tem casca grossa (`TetoDeDanoDoChefe`); golpe único tira no máximo 70% da vida.
- **Mapa** de ilhas para andar livre (`scripts/mapa/`); **seleção na calçada**; **12 cutscenes** por passos
  (`scripts/cutscenes/roteiros/`); **loja em 7 estados** conforme `fases_vencidas`.
- **Vitória na queda do chefe**: fase, estrelas e latinhas são gravadas na hora; o Sufoco paga só o que render a mais. Pontes saem de `nos_concluidos`.
- **Metas de estrelas** medidas com robôs (`documentacao/tabela_de_pontos.md`, `testes/medidas_de_pontos.json`); iguais nas três dificuldades.
- **89 peças** (shapes, trucks e rodas) em 5 raridades (`ferramentas/pecas_do_skate.py`): forma (`FormasDeShape`), estampa (`DesenhosDosShapes`), vida (`ShapeVivo`), rastro
  (`RastroDoShape`), efeito com orçamento de 8% (`EfeitosDoShape`), conjuntos, segredos (`SegredoDeShape`) e queda de chefe.
- **Dados**: rode `python ferramentas/gerar_dados.py` SEMPRE seguido de `python ferramentas/gerar_dados_v4.py` (o primeiro limpa as pastas).
- Ferramentas e testes nascem **sem gravar** (`FuncoesAuxiliares.aberto_por_ferramenta`).
- Modo de teste: `"mapa_liberado": true` no salvamento abre o mapa todo (`MapaDaCorrida.liberado()`).

Pendências conhecidas:
- O executável canônico é o `DEADLINE - SKATE OR DIE 6.3.exe`; os
  antigos ficam em `executavel/antigas/`.
- O save do dono foi zerado a pedido dele em 22/12/2026, duas vezes. **Não zerar de novo sem ele pedir.**
- Sem playtest humano da v6.1, da v6.2 nem da v6.3: espere ajustes no ritmo das fitas, na força dos efeitos próprios, nas metas de pontos, nos preços da Garagem, na força dos efeitos dos shapes, na derrapada,
  nas Malditas e no ritmo das ondas.

## Decisões do dono ao longo das versões (resumo)

- **v2**: modelos de pacotes CC0 com visual PS1; manobras e golpes liberados por **conquistas
  permanentes** (mudou na 6.2: viraram fitas; começa com Ollie, 50-50 e Soco); viatura patrulha o limite do mapa (aviso, 5 s,
  atropela); mapas ~200×200 m; **5 skatistas** (Bode, Rata, Tijolo, Corre — o entregador — e Marrom,
  punk toda tatuada), visíveis mesmo bloqueados, liberados por conquista ou compra; luta a pé estilo
  jogo de luta; gosma cartunesca em vez de sangue.
- **v3**: estética noturna lo-fi **sem terror** (mudou na 6.3: **bizarro, sem susto**); fase guiada pelo **relógio** (fim de tarde → madrugada;
  minichefe a 55%, chefe no fim), **Sufoco** até o amanhecer depois do chefe; estrelas por metas de
  pontos; identidade **zine punk / xerox** (preto, concreto, verde ácido, vermelho, papel); moeda =
  **latinhas**; HUD com mini planeta 3D e retrato com expressões; textos sempre em PT-BR ("+1 ABATE").
- **v4**: humanos = bonecos geométricos (cabeça grande, roupas de skate dos anos 2000, cores vivas um
  pouco gastas, nada infantil); zumbis = mesma linguagem, mas tortos, assimétricos e dessaturados;
  lo-fi desligado por padrão; cada família de manobra com um papel + manobra da vez (sem penalizar
  repetição além do combo); corrimãos com desequilíbrio e 3 tipos; pontos do mundo e melhorias
  **diferentes em cada fase** (não ficar repetitivo); todos os poderes sugeridos + fusões; ícones
  pixel "trash"; menu = loja diegética, pausa = zine; mapa estilo "mundo de plataforma" punk com
  bifurcações, saídas secretas e pistas bônus; seleção sob o poste com silhuetas de xerox; rolamento
  no Ctrl; cutscene curta de minichefe/chefe; arena que fecha no chefe final; zumbis soltam cura e
  um item de escolha de melhoria.
- **v5**: loja em visão geral mostrando o skatista, A/D com faixa de instruções, sem Sair na volta, Esc =
  menu (configurações, controles, cutscenes, sair); fase 1 = rua/skatepark, as outras **exóticas** e de
  tamanho próprio (pizzaria, metrô, usina, marco zero); **cutscenes** de bonecos 3D + quadros de zine, só
  na primeira vez (rever pelo Esc), contando aos poucos o caminho até a cidade destruída; história
  escrita pelo Claude com o refri verde Glub Cola; abertura = bode 3D low-poly; nomes em fita Dymo;
  botões adesivo com fita e placa de lixa com parafusos; pausa e confirmação numa mesa 3D PS1 (post-it
  3D); lista de golpes = fitas VHS; chefes reaproveitados com visual e ataque do lugar; zumbis temáticos;
  cutscene final e créditos; pistas bônus com o visual do lugar mais perto.
- **v6**: visual de sucata (madeira, prego, papelão, papel), sem painel preto, cartão marrom nem botão chapado; meio da tela livre;
  sentir que ficou mais forte; três dificuldades; derrapada para desviar de tudo; corrimão que vale a pena; Malditas difíceis de
  propósito; Glub Park entre o Metrô e a Usina; mapa em ilhas "trash", andar livre; fases sem vazio; história mostrada com skate, a
  latinha fechada até o fim; a loja muda para sempre conforme as fases vencidas.
- **v6.1**: ponte que sempre abre; vitória vale na queda do chefe; arena sem fuga; Q derrapa, R sobe e desce do skate, Ctrl só freia; madeira
  com volume de verdade e letra pregada; dificuldade na porta da fase; metas de estrelas que dão orgulho; ficha entendida sem ler; shapes
  absurdos com raridade, que se mexem e têm efeito pequeno (tempero, não obrigação).
- **v6.2**: fases com cara do lugar e sem defeito; pixo pintado de verdade na parede; uma fita por vez, cada uma com o seu jeito de conseguir e um efeito
  pequeno só dela; domínio só visual; conquistas dão peça e skatista; cortiça, bancada e fliperama no lugar das listas de cartão.
- **v6.3**: cada fase começa do nível 1 com três melhorias na mochila; bizarro, sem susto; chefe com formas; trilha que acelera; três estilos de vídeo;
  Fominha; cutscene de até 45 s em que ninguém fala parado.
