# BODE v6.2 — arquivo mestre

Leia primeiro `documentacao/prompts_v6/00_mestre.md`: **todas as regras dele continuam valendo** (o que é "pronto", estética,
regras técnicas, referências sem copiar). Leia também `CLAUDE.md`, `documentacao/decisoes_e_ideias.md`, as "Decisões tomadas"
dos `PROGRESSO.md` da v6 e da v6.1, e `documentacao/pedidos_do_dono/rascunho_proxima_versao.md` (os pedidos desta versão, com
as respostas do dono). Aqui está só o que muda.

## Regra principal: não pergunte, trabalhe até o fim

- **Não faça nenhuma pergunta ao dono.** Tudo o que ele decidiu está nas etapas e no rascunho. Faltou um detalhe: escolha o que
  for mais coerente com o rascunho, com `decisoes_e_ideias.md` e com a seção 3 do mestre da v6, anote em "Decisões tomadas" do
  `PROGRESSO.md` e siga.
- **Só pare quando tudo estiver pronto**: todas as etapas feitas e verificadas, todos os testes com 0 falhas, documentação
  atualizada, capturas tiradas **e olhadas**, executável exportado. Não pare entre etapas e não peça confirmação.
- Parou por qualquer motivo (contexto cheio, erro, sessão nova)? Volte: abra o `PROGRESSO.md`, ache a primeira tarefa não
  marcada, rode os testes rápidos e continue dali.
- Travou: tente ao menos três abordagens diferentes. Não resolveu: deixe o jogo funcionando, registre em "Travado" o que tentou,
  siga e volte nela na etapa 06.
- Nunca declare pronto o que não verificou. Dê atualizações curtas em português do Brasil enquanto trabalha.

## Como trabalhar

- Ramo novo `v6.2` criado a partir da `main` (a `main` é a versão publicada: não trabalhe nela).
- Crie `documentacao/prompts_v6_2/PROGRESSO.md` com as etapas 01 a 06 e as tarefas numeradas de cada arquivo. Atualize a cada
  tarefa. Seções: "Onde parei", "Decisões tomadas", "Travado", "Resultado dos testes por etapa".
- Testes: `ferramentas/qa/testes.sh`. Base da 6.1.0: 255 testes, 42.784 verificações, 0 falhas. Refaça a medição antes de começar.
- Um commit local em português por etapa, com os testes passando. **Sem push, merge ou Release** (o dono decide depois).
- Capturas do dono, com os problemas apontados, em `documentacao/prompts_v6_2/capturas/`.
- Só o dono joga o jogo: não precisa de migração elaborada de salvamento, mas **nada do que ele já liberou pode sumir** e o
  save dele não pode quebrar. Teste com uma cópia; nunca grave o save real.

## Etapas

| Arquivo | Conteúdo |
|---|---|
| 01 | Fases e cutscenes: defeitos (parede piscando, sem teto), cara do tema, Pista Velha menor |
| 02 | Pixo de verdade na parede, muro de taguear com mini cutscene, letreiros do mapa |
| 03 | Manobras: formas de conseguir, uma por uma, fita na filmadora, efeito próprio, domínio |
| 04 | Conquistas (cortiça 3D) e Oficina (bancada 3D) |
| 05 | Estatísticas (fliperama 3D) |
| 06 | Fechamento e versão 6.2.0 |

A ordem importa: 01 mexe no tamanho e no recheio das fases e vem antes do pixo (02), que se apoia nas paredes; 03 muda o que
as conquistas dão e vem antes da tela nova de Conquistas (04).
