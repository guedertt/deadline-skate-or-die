# BODE v6 — arquivo mestre

Leia este arquivo inteiro antes de qualquer etapa. Ele vale para todas (01 a 15). Leia também
`CLAUDE.md`, `documentacao/arquitetura.md` e `documentacao/sistemas.md`.

## 1. Como trabalhar: sem parar e sem perguntar

- **Não faça perguntas.** As decisões do dono já estão nas etapas. Se faltar um detalhe, escolha a opção
  que melhor respeita a seção 3, anote em `PROGRESSO.md` (seção "Decisões tomadas") e siga.
- **Não pare entre etapas** e não peça confirmação para continuar. Terminou uma, comece a próxima.
- **Se parar por qualquer motivo** (contexto cheio, erro, queda, sessão nova), volte: abra `PROGRESSO.md`,
  ache a primeira tarefa não marcada, rode os testes rápidos para ver o estado e continue dali.
- Travou num problema? Tente ao menos três abordagens diferentes. Se não resolver, deixe o jogo funcionando,
  registre em `PROGRESSO.md` (seção "Travado") o que tentou, siga para a próxima tarefa e volte nela na etapa 15.
- **Nunca declare pronto o que não verificou.** Tarefa pela metade fica desmarcada e explicada.
- Únicas ações que você **não** faz sozinho: push, Release, apagar arquivos do dono e fechar programas que você
  não abriu. A etapa 01 traz as exceções autorizadas. Diante de uma dessas, anote e siga com o resto.
- Dê atualizações curtas em português do Brasil enquanto trabalha.

### PROGRESSO.md

Na primeira execução, crie `documentacao/prompts_v6/PROGRESSO.md` com uma lista marcável: as 15 etapas e, dentro
de cada uma, as tarefas numeradas do arquivo. Atualize **a cada tarefa concluída**, não só no fim. Mantenha as
seções: "Onde parei", "Decisões tomadas", "Travado", "Resultado dos testes por etapa".

### Git

Crie o ramo `v6` a partir da `main` depois da etapa 01. Faça um commit local em português no fim de cada etapa,
com os testes passando. Não faça push nem Release.

## 2. O que significa "pronto" em cada etapa

1. Reimportou (`--import`) quando criou `class_name` ou PNG novo.
2. Testes rápidos durante o trabalho e **todos** no fim da etapa, com 0 falhas. Teste antigo que verifica um
   comportamento trocado de propósito é atualizado para o novo; nunca apagado só para passar.
3. Cada tarefa tem o teste pedido na etapa.
4. Capturas com `ferramentas/qa/` abertas e **olhadas** por você. Confira texto cortado, sobreposição, contraste,
   objeto atravessando outro e se o resultado parece com o descrito. Achou defeito, corrija e fotografe de novo.
5. Teclado, mouse **e** controle funcionam em toda tela tocada.
6. `documentacao/sistemas.md`, `controles.md` e `historico.md` atualizados com o que mudou.
7. O código substituído foi removido (sem função órfã, sem dois caminhos para a mesma coisa).

## 3. O que o jogo é (não fugir disto)

Roguelite 3D de sobrevivência zumbi em que **as manobras de skate são a arma**. Antes de decidir qualquer coisa,
pergunte: *isso faz andar de skate ser mais gostoso ou mais importante?* Se atrapalha o skate, está errado.

- **Trash, PS1, low poly.** Objetos de sucata, malhas facetadas de poucos polígonos, vértices presos à grade,
  textura pequena sem filtro, luz dura. A interface é feita de **objetos 3D**, não de painéis lisos.
- **Zine punk / xerox**: preto, concreto, verde ácido, vermelho, papel velho. Torto de propósito, mas legível.
- **Noturno, engraçado e perigoso, sem terror.** Gosma no lugar de sangue. Humor de rua brasileiro.
- O dono rejeitou: painel preto liso, cartão marrom igual ao outro, botão chapado, visual de papel plano,
  excesso de cor e de texto. Na dúvida, **menos informação e mais objeto**.
- Tudo em **português do Brasil**, inclusive código, arquivos e commits. Só nome de manobra fica em inglês.
- Número com vírgula na tela ("6,9 s"). Só originais gerados por código ou CC0/OFL/Apache com licença junto.
- Nada de addon nem pacote. Conteúdo é dado (`.tres`, gerado por `ferramentas/gerar_dados*.py`: **mude o gerador e
  rode de novo**, para o próximo uso dele não desfazer a mudança).
- Interface escuta sinais de `Eventos`; não muda a lógica do jogo.

### Referências

Cada etapa cita jogos e coisas reais. Use para entender **o princípio** (ritmo, leitura, sensação). Não copie
nome, personagem, arte, música, fase nem layout. Não baixe imagens delas para o projeto.

As capturas do jogo atual, com os problemas apontados pelo dono, estão em `documentacao/prompts_v6/capturas/`.

## 4. Regras técnicas que valem para tudo

- Godot 4.8, GDScript com tipagem estática. Armadilhas conhecidas: ver `CLAUDE.md`.
- **Texto sempre em `Label`/`Label3D` com fonte do projeto**, nunca desenhado dentro de textura: precisa continuar
  nítido em 1280×720 e em 1920×1080. O 3D é a moldura; a letra fica por cima.
- **Desempenho**: a fase cheia, em qualidade média, não pode ficar mais lenta do que antes da etapa. Meça antes e
  depois. Reaproveite `MalhaLowPoly`, `Materiais`, `MultiMeshInstance3D`, `LuzesProximas` e os pools existentes.
- `SubViewport` ao vivo é caro. Imagem parada: renderize uma vez, guarde em cache e desligue. Só o objeto em foco
  anima ao vivo.
- Em `--headless` não há desenho: toda peça 3D de interface precisa de um caminho reserva que não quebre os testes.
- Opções novas em Configurações, no grupo Jogo: **"Reduzir efeitos"** (menos tremor, clarão, partícula e câmera
  lenta) e **"Avisos na tela"** (todos / só importantes). Crie na etapa 02 e respeite em todas as outras.
- QA nunca grava o salvamento do jogador.

## 5. Ordem das etapas

| Arquivo | Conteúdo |
|---|---|
| 01 | Pendências da 5.0.0 |
| 02 | Interface de sucata: botões de tábua e teclas 3D |
| 03 | HUD: avisos por tipo, teclas perto do skatista, Manobra da Vez, retrato |
| 04 | Movimento: derrapada e corrimão |
| 05 | Manobras: efeitos por classe, Lendárias, classe Maldita |
| 06 | Animações das manobras, menu de fitas e filmadora |
| 07 | Fase nova: Glub Park |
| 08 | Força, dificuldade e Sufoco |
| 09 | Cartas de melhoria e mochila |
| 10 | Loja e seleção de skatista |
| 11 | Mapa novo |
| 12 | Fases mais cheias e entrada das fases |
| 13 | História e cutscenes |
| 14 | A loja que muda com a história |
| 15 | Revisão final e versão 6.0.0 |

A ordem importa: 02 cria peças usadas em quase tudo, 07 muda os índices das fases e precisa vir antes de 08, 11, 12,
13 e 14.
