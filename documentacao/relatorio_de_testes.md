# Relatório de testes

**Data:** 22/12/2026 (versão 5.0.0) · **Engine:** Godot 4.8 estável · **Sistema:** Windows 11
**Comando:** `godot --headless --path . res://testes/executar_testes.tscn`

## Resultado

```text
Testes: 58 | verificações: 1871 | falhas: 0 | tempo: ≈159 s
TODOS OS TESTES PASSARAM.
```

## O que é testado

### Carregamento do projeto (`testes/executar_testes.gd`)
Carrega **todos** os 396 arquivos `.gd`, `.tscn`, `.tres` e `.gdshader` do projeto e verifica se
cada script compila (`can_instantiate`). Detecta referências quebradas, caminhos errados e erros de
sintaxe. Resultado: **396 arquivos, 0 com problema**. Também roda `Validacoes.validar_tudo()` sobre os dados.

### Suítes unitárias

| Suíte | Testes | O que verifica |
|---|---|---|
| `testes/manobras/teste_manobras.gd` | 12 | Dados válidos; Kickflip (← F) e Heelflip (→ F); a sequência mais longa vence; janela de tempo expirada não reconhece; grind exige trilho; todas as 5 classes têm manobras; as manobras pedidas no design existem; todas são reconhecíveis pela própria sequência; combo especial dispara; **famílias** das manobras; **Manobra da Vez**; **tipos de trilho** (enferrujado, torto) |
| `testes/combate/teste_dano.gd` | 7 | Fácil sozinha = 10; referências de combo; classes altas causam muito mais; transição e repetição; crítico e melhoria de dano valem de verdade; taxa de crítico (4.000 sorteios); dano contínuo de grind e manual |
| `testes/progressao/teste_conquistas.gd` | 5 | Começa só com Ollie, 50-50 e Soco; toda recompensa existe e toda manobra/golpe tem uma conquista que o libera; **abater 50 zumbis libera o Kickflip**; personagem liberado por conquista ou compra; reconhecimento dos golpes a pé (sequência mais longa, encadeamento) |
| `testes/progressao/teste_progressao.gd` | 11 | Curva de XP crescente; melhorias válidas; **cada melhoria altera atributos**; peças alteram atributos; estrelas por metas de pontos; compra de peça (latinhas, estrelas, posse); ranking ordenado (pontuação zero não entra); **checkpoint da corrida** gravado em JSON e restaurado (botão Continuar); **migração do salvamento antigo** (parafusos → latinhas) e **das fases de antes da v5** (estrelas e corrida salva passam para os ids novos); textos das **seis estatísticas da tela de morte** e o maior multiplicador no checkpoint |
| `testes/progressao/teste_personagens.gd` | 5 | Cada skatista tem passiva, movimento e poder exclusivos; exclusivos só para o dono; poderes por fase e fusões; passivas funcionando; shapes de personagem só por conquista |
| `testes/progressao/teste_interface_v4.gd` | 4 | Lo-fi desligado por padrão (e migração das opções); **toda melhoria e toda conquista tem ícone de pixel**; dicas da página de pausa |
| `testes/fases/teste_mapa.gd` | 5 | Dados do mapa consistentes (paradas, caminhos, segredos); caminhos abrem ao concluir (inclusive saída secreta); o fim do ciclo recomeça o mapa; o mapa é salvo e restaurado com a corrida; modo de teste com o mapa todo liberado |
| `testes/inimigos/teste_inimigos.gd` | 4 | Dados válidos; os 6 tipos obrigatórios existem; todos os modelos constroem (com aparências variadas); o pool reaproveita instâncias |
| `testes/fases/teste_fases.gd` | 3 | Dados válidos; as 5 fases montam o cenário (Pista Velha com quarteirões, Pizzaria, Metrô, Usina e Marco Zero como lugares: ponto inicial e arena dentro dos limites, muitas colisões, caixas de suprimentos, trilhos de grind); climas válidos; Marco Zero tem elites |

### Integração (`testes/jogador/teste_integracao.gd`) — 344 verificações na cena real

1. **Tutorial:** começa depois da apresentação da fase, segura as hordas, mostra o cartão no HUD, avança
   ao remar, é pulado com Backspace, solta as hordas e fica marcado como concluído.
2. **Partida completa na Fase 1:** jogador nasce apoiado no chão; navegação pronta; HUD presente; ponto
   de retomada gravado; segurar W move o skate e o embalo continua; zumbis surgem; **← + J executa um
   Kickflip** que fere um Tanque; XP sobe de nível, **pausa o jogo** e a escolha aplica a melhoria;
   a fase começa no fim de tarde; com o relógio esgotado chega o chefe; derrotado, começa o **sufoco**
   (mais zumbis, latinhas, céu indo para o amanhecer) e aguentar até o amanhecer **conclui a fase**.
3. **Viatura:** o bairro tem a viatura; o jogador na avenida conta como fora da área; zerada a
   contagem, a viatura alcança e atropela; de volta ao bairro, ele deixa de estar fora e a viatura
   retoma a ronda.
4. **Grind e queda:** o indicador aparece perto do corrimão (com a tecla); cair em cima de um corrimão
   alinhado **encaixa o grind sozinho**; cruzar na perpendicular não encaixa; a queda termina com o
   skatista de pé e o shape de volta no lugar.
5. **Distribuição de zumbis:** com o tempo adiantado, os vivos não passam da lotação da fase; há
   perseguidores perto e **vagantes espalhados** (longe do jogador e uns dos outros); um vagante a 10 m
   percebe e persegue, um a 45 m continua vagando; um perseguidor a 70 m desiste e volta a vagar.
6. **Visual das melhorias:** escolher o Capacete Rachado põe o capacete preso ao osso da cabeça; subir
   de nível troca a peça sem acumular cópias; Giro Mortal põe a serra no skate; 6 níveis mostram a aura;
   **todas as 28 melhorias** têm peça visual e montam sem erro.
7. **Morte:** vida a zero → corrida encerrada na hora → **cena de morte** (rosto com olhos em X) → tela
   **"SE FERROU!"** com frase da lista, seis estatísticas e botões travados até a tela entrar.
8. **Desempenho com horda:** 120 zumbis ativos perseguindo o jogador; física + IA abaixo de 12 ms por quadro.
9. **Todas as 5 fases carregam** com o jogador no chão e navegação pronta.
9a. **Pontos do mundo e poderes:** a Pizzaria tem todos os tipos de ponto do mundo; destrutível quebra
    uma vez só; fio de poste é trilho de grind; os poderes disparam de verdade perto de zumbis.
9b. **Rolamento e interação:** Ctrl a pé rola, fica invencível por um instante, respeita a recarga e
    desloca o jogador; o aviso de interação aparece perto do objeto e some depois de usar.
9c. **Mapa e pistas bônus:** o mapa mostra as paradas e o skatista viaja até a vizinha; Corrimão Sem Fim
    (latinhas só no grind, queda custa tempo, meta → resumo → concluída), Show de Manobras (plateia,
    pontos; morrer = falha, a pista continua aberta) e Revanche do Rei (derrubar o Rei = sucesso, sem sufoco).
10. **Menus da partida:** pausa (pausa a árvore) como página de zine em cima da **mesa 3D**, com relatório,
    adesivos das melhorias e dica; lista de golpes com as categorias em **fitas VHS** (clicar numa fita troca a
    categoria e puxa a fita), Configurações (abas preenchidas), confirmação de ações destrutivas no
    **post-it 3D** (aparece e some com a confirmação), Continuar e lista pelo TAB.
11. **Menus fora da partida:** a loja do menu tem os objetos e nenhum botão na tela (só a fita com as
    instruções de A/D, Enter e Esc); câmera na visão geral; começa na porta; **D/A** passam ao objeto
    vizinho e dão a volta; Sair não está na volta; Continuar só entra na volta com corrida salva;
    **Esc** abre o menu da loja (cutscenes, controles, sair do jogo) e fecha de novo; **Enter** no caderno abre os recordes e, ao fechar, volta ao mesmo objeto;
    clicar no objeto abre a tela; seleção com os 5 skatistas na calçada (bloqueado como silhueta de xerox,
    liberado normal, câmera no escolhido, ficha com PASSIVA e PODER EXCLUSIVO), Oficina,
    Conquistas, Estatísticas, Configurações e a Garagem percorrendo os 4 tipos e as 19 peças (a vitrine
    mostra **só a peça escolhida**, a vista de baixo vira a peça e o botão MONTADO mostra o skate inteiro).

12. **Cutscenes e primeira vez:** salvamento novo começa na "primeira vez" e deixa de ser depois da
    primeira morte/vitória; toda fase depois da Pista Velha tem cutscene de entrada; **as 6 cutscenes**
    montam o lugar, os bonecos e a linha do tempo, avançam fala a fala até o fim, ficam marcadas como
    vistas e devolvem o fluxo; a intro termina com a pergunta do tutorial e "NÃO" marca o tutorial como visto.

### Desempenho medido (sem gráficos)

| Situação | Física | Processo |
|---|---|---|
| 120 zumbis ativos | 4,4–5,1 ms/quadro | 3,8–4,1 ms/quadro |
| Navegação assada por fase | 119–135 ms (uma vez, no carregamento) | — |

## Verificação visual

Além dos testes automáticos, o jogo foi executado com gráficos (capturas 1920×1080 com entradas
simuladas e gravação do salvamento desligada) em: **v5** — as 6 cutscenes do começo ao fim (roteiro
`cutscene`), rostos dos 5 skatistas com expressões (`rostos`), vistas aéreas dos 4 lugares novos
(`panorama`), mapa da cidade com os marcos novos e o skatista viajando no skate (`mapa`), loja em visão
geral e menu do Esc, seleção com nomes em fita Dymo, garagem com o shape visto de baixo, botões novos
(`morte`), pausa na mesa 3D, post-it 3D e fitas VHS (`pausa_zine`); e, das versões anteriores, loja do menu sem texto (volta completa com D, Esc e o
skatista de Continuar com corrida salva; roteiros `loja_sem_texto` e `loja_continuar`), loja do menu (cada objeto em foco), seleção na
calçada (escolhido, manobra, bloqueado), mapa da cidade, as três pistas bônus, página de pausa e
post-it, poderes em ação e peças dos poderes no corpo, ícones novos, menu principal e seleção de skatista, Garagem (cada
tipo de peça e vistas), as 5 fases (vistas aéreas e de rua), tutorial, luta a pé, tela de nível, grind
com o indicador, sequência quadro a quadro da queda, viatura (aviso e atropelo), distribuição dos zumbis
vista de cima e o personagem com todas as melhorias (níveis 1 e 5, corpo, cabeça e skate). Os problemas
encontrados foram corrigidos (ver `historico.md`).

## Limitações

- Os testes não substituem jogar: sensação de controle, dificuldade e ritmo precisam de partidas reais.
- O teste de desempenho roda sem renderização; o custo de GPU depende da máquina e da qualidade gráfica.
- Áudio é verificado por carregamento e reprodução, não por audição.
- Às vezes o Godot acusa objetos "vazados" ao encerrar o executor de testes; não se repete com
  `--verbose` nem nas execuções seguintes e não afeta o jogo.
