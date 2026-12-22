# BODE v6.1 — arquivo mestre

Leia primeiro `documentacao/prompts_v6/00_mestre.md`: **todas as regras dele continuam valendo** (não perguntar, não parar, voltar se
parar, o que é "pronto", estética, regras técnicas, git). Leia também `CLAUDE.md` e as "Decisões tomadas" do `PROGRESSO.md` da v6.
Aqui está só o que muda.

## Como trabalhar

- Trabalhe num ramo novo `v6.1`, criado a partir de `v6`. Se houver alteração sem commit no `v6`, faça o commit antes.
- Crie `documentacao/prompts_v6_1/PROGRESSO.md` com as etapas 01 a 07 e suas tarefas. Atualize a cada tarefa. Mesmas seções da v6.
- Testes: `ferramentas/qa/testes.sh`. Base da 6.0.0: 196 testes, 36.247 verificações, 0 falhas. Refaça a medição antes de começar.
- Um commit local em português por etapa. **Sem push, merge ou Release.**
- Não pergunte e não pare. Travou: três abordagens, registre em "Travado", siga e volte na etapa 07.
- As capturas do dono estão em `documentacao/prompts_v6_1/capturas/`.

## O que ele disse da 6.0 (leve a sério)

- A madeira ficou com cara de **pixel art chapado**. Ele quer **objeto 3D low-poly com volume**.
- A dificuldade no rodapé da seleção "não ficou legal".
- A ficha do skatista **ficou legal**: ajustar, não refazer.
- Ele perdeu tempo com dois erros graves: ponte que não abre e fuga da arena. **Eles vêm primeiro.**

## Etapas

| Arquivo | Conteúdo |
|---|---|
| 01 | Erros graves: pontes, vitória e arena |
| 02 | Teclas novas: Q derrapa, R sobe e desce do skate, Ctrl só freia |
| 03 | Madeira 3D de verdade |
| 04 | Dificuldade na entrada da fase, tapume cortado e metas de estrelas |
| 05 | Ficha do skatista |
| 06 | Shapes novos, raridades e efeitos |
| 07 | Revisão e versão 6.1.0 |
