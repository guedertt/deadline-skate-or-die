# CLAUDE.md — como continuar este projeto

Guia para quem (humano ou Claude) for continuar o **DEADLINE: SKATE OR DIE** (o dono chama de
"BODE"): roguelite 3D de sobrevivência zumbi em que as manobras de skate são a arma, feito em
**Godot 4.8 + GDScript**. Versão atual: **6.0.0** (ramo `v6`, ainda sem merge na `main`). Leia também o `README.md` e a pasta `documentacao/`.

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
| Testes rápidos, sem a partida simulada (~10 s) | `"$GODOT" --headless --path . res://testes/executar_testes.tscn -- --rapido` |
| 30 partidas inteiras com robô (6 fases × 5 skatistas, 3 dificuldades, ciclo 2) | `ferramentas/qa/partidas.sh` |
| Jornada do jogador novo, com teclas de verdade e salvamento temporário | `ferramentas/qa/jornada.sh` (fotos em `fotos_qa/jornada/`) |
| Percorrer o caminho que abre cada ponte (fase até a travessia) | `ferramentas/qa/caminho_da_ponte.sh` (`JOGO="x.exe"` roda no exportado) |
| Abrir cópias de salvamentos antigos e conferir que nada se perde | `ferramentas/qa/jogador_antigo.sh [a.json ...]` |
| Refazer a tabela de força | `"$GODOT" --headless --path . -s ferramentas/qa/tabela_de_forca.gd` |
| Pesar telas e fases, procurar vazamento | `ROTEIRO=peso_das_telas`, `peso_da_fase` (com `FASE=n`) ou `vazamento` no `foto_jogo.sh` |
| Exportar o `.exe` (Windows) | `rm -rf .godot/exported && "$GODOT" --headless --path . --export-release "Windows Desktop" "executavel/DEADLINE - SKATE OR DIE.exe"` |
| Capturas de QA de um roteiro | `ROTEIRO=loja ferramentas/qa/foto_jogo.sh` (fotos em `fotos_qa/`) |
| Juntar capturas numa folha | `python -I ferramentas/qa/folha.py fotos_qa/folha.png 3 2 fotos_qa/a.png fotos_qa/b.png` |
| Folha com todas as manobras em 6 quadros | `PERSONAGEM=bode MANOBRAS=kickflip,heelflip "$GODOT" --path . -s ferramentas/qa/folha_de_manobras.gd --resolution 1920x1080` |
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
  `cartas`, `mochila`, `recheio` (com `FASE=n`), `fins`, `vazamento`, `peso_das_telas` e outros. Para um caso novo,
  acrescente um roteiro com os passos que já existem (`cena`, `fase`, `esperar`, `foto`, `pressionar`,
  `apertar`, `metodo_menu`, `no`, `zumbis`, `melhorias_visuais`...).

## Repositório (git)

- GitHub **privado**: `https://github.com/oudbreno/deadline-skate-or-die`, ramo `main`.
- Commits com mensagem em PT-BR. Faça commit/push quando o dono pedir (ou ao fechar uma versão que ele aprovou).
- Fora do git (`.gitignore`): `.godot/` (cache, recriado com `--import`), `executavel/`, `fotos_qa/`.
  O `.gitattributes` mantém LF (padrão do Godot) e marca os binários.
- Ao clonar numa máquina nova: instale o Godot 4.8, rode `--import`, depois os testes.
- **Releases**: o jogo pronto vai como `.zip` numa Release (já estão lá a 4.0.0, tag `v4.0.0`, e a 5.0.0, tag `v5.0.0`), porque o
  `.exe` passa do limite de 100 MB por arquivo do git. Para uma versão nova: exportar, zipar o `.exe` e o
  `.pck` (mesmo nome, com um LEIA-ME), criar a Release pela API do GitHub e enviar o `.zip` como asset.
  Não há `gh` instalado na máquina do dono; o git usa o Git Credential Manager.

## Mapa do código

- **Arquitetura, autoloads, fluxo de cenas, pastas**: `documentacao/arquitetura.md`.
- **Todos os sistemas** (movimento, manobras e famílias, luta a pé, skatistas e passivas, inimigos,
  chefes com apresentação e arena, fases e pontos do mundo, mapa da cidade, pistas bônus, poderes,
  interface, áudio, visual): `documentacao/sistemas.md`.
- **Controles**: `documentacao/controles.md`. **Instalação e exportação**: `documentacao/instalacao.md`.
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

- Evite lambdas de várias linhas dentro de argumentos de chamada; use um método.
- `var x := [a, b][i]` não infere tipo: declare o tipo.
- `"%d" % texto` com String dá erro "a number is required": use `%s`.
- Timers que precisam correr com o jogo pausado: `get_tree().create_timer(t, true, true)`.
- `Trilho.ponto_a/ponto_b` são locais: use `trilho.global_transform * trilho.ponto_a`.
- Objetos 3D clicáveis precisam de `get_viewport().physics_object_picking = true`.
- `grab_focus` adiado num controle que pode sair da árvore: use o `_focar(controle)` dos menus.
- Escala da interface: base 1280×720 com `stretch canvas_items` (tamanhos de UI pensados nessa base).

## Estado atual (v6.0.0, dezembro de 2026)

Feito e testado (196 testes, 36.247 verificações, 0 falhas). O andamento de cada etapa, com as decisões tomadas, está em
`documentacao/prompts_v6/PROGRESSO.md`:
- **Interface de sucata**: botões de tábua (`Sucata3D`), teclas 3D que seguem teclado/controle (`TeclaDeSucata`), papel colado
  (`TemaDaInterface.folha_colada`). Nada de painel preto liso. Em texto, tecla é `{acao}` + `TeclaDeSucata.com_teclas()`.
- **HUD**: `Eventos.aviso(tipo, texto, dados)` com lugar por tipo (`CentralDeAvisos`); terço central livre; rostos novos.
- **Movimento**: `Derrapada` (Q / RB no skate; freio no Ctrl; skate no R, 2 cargas, desvio perfeito); corrimão acelera, carrega e explode; equilíbrio por
  reação (um toque para o lado contrário).
- **Manobras**: 39 em 6 classes; Lendárias transformam a manobra no ar; Malditas com H e combo de 10 ou mais.
- **Filmadora** e estante de fitas VHS; **cartas 3D** por raridade; **mochila** (I / L3).
- **6 fases** (Glub Park é a de índice 3) cheias de linhas, atalhos e lugares; **5 pistas bônus**.
- **Força**: +4% por nível, marcos no 3 e no máximo, explosão de nível, 3 dificuldades (`dados/dificuldades/`), ondas com respiro,
  Sufoco de 3 min com baús e portão. Chefe final tem casca grossa (`TetoDeDanoDoChefe`); golpe único tira no máximo 70% da vida.
- **Mapa** de ilhas para andar livre (`scripts/mapa/`); **seleção na calçada**; **12 cutscenes** por passos
  (`scripts/cutscenes/roteiros/`); **loja em 7 estados** conforme `fases_vencidas`.
- Modo de teste: `"mapa_liberado": true` no salvamento abre o mapa todo (`MapaDaCorrida.liberado()`).

Pendências conhecidas:
- `executavel/`: o nome canônico (`DEADLINE - SKATE OR DIE.exe`) ainda é a **5.0.0**; a nova é `DEADLINE - SKATE OR DIE 6.0.exe`.
  O dono decide depois de jogar: trocar a canônica, juntar o ramo `v6` na `main`, push e Release.
- O save do dono foi zerado a pedido dele em 22/12/2026 (cópia em `salvamento_antes_da_v6_2026-12-22.json`, na
  pasta do salvamento). **Não zerar de novo.**
- Sem playtest humano da v6: espere ajustes na derrapada, nas pendidas do corrimão, nas Malditas, no ritmo das ondas e na duração
  das cutscenes. As metas de pontos podem estar fáceis (o robô fez 510 mil na Fase 1; a maior meta é 80 mil).

## Decisões do dono ao longo das versões (resumo)

- **v2**: modelos de pacotes CC0 com visual PS1; manobras e golpes liberados por **conquistas
  permanentes** (começa com Ollie, 50-50 e Soco); viatura patrulha o limite do mapa (aviso, 5 s,
  atropela); mapas ~200×200 m; **5 skatistas** (Bode, Rata, Tijolo, Corre — o entregador — e Marrom,
  punk toda tatuada), visíveis mesmo bloqueados, liberados por conquista ou compra; luta a pé estilo
  jogo de luta; gosma cartunesca em vez de sangue.
- **v3**: estética noturna lo-fi **sem terror**; fase guiada pelo **relógio** (fim de tarde → madrugada;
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
