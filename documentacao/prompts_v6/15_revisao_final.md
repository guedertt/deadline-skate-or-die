# Etapa 15 — Revisão final e versão 6.0.0

Aqui se confere tudo junto. Não é formalidade: espere achar defeitos e corrija.

1. **Pendências**: volte em cada item de "Travado" do `PROGRESSO.md` e nas tarefas adiadas da etapa 01 (save, ícone e executável). Não zere o save outra vez
   se isso já foi feito. Tente
   de novo.
2. **Lista de decisões**: releia as etapas 02 a 14 e marque, uma por uma, cada decisão como feita e verificada. O que faltar,
   faça agora.
3. **Restos do que saiu**: procure e remova o que não deve mais existir — "VOLTE SEMPRE", cartas marrons de skatista, painel preto de
   entrada, `Eventos.mensagem`, placa de lixa, medidor do corrimão, adesivos na pausa, número com ponto decimal na tela, texto em
   inglês, arte, dados e sons sem uso.
4. **Jornada do jogador novo**, com save temporário limpo: abertura → loja → JOGAR → intro → tutorial → Fase 1 → chefe → Sufoco →
   ligação → mapa → Pizzaria → cartas → mochila → morte → loja mudada → seleção → nova corrida. Fotografe cada passo e olhe em
   ordem: a qualidade é a mesma do começo ao fim?
5. **Jornada do jogador antigo**: abra uma cópia do save guardado na etapa 01 (`salvamento_antes_da_v6_...`) e de saves de exemplo da v4 e v5. Nada se perde, nada trava.
6. **Partida simulada** nas 6 fases, nas 3 dificuldades e no ciclo 2, com os 5 skatistas.
7. **Força**: gere a tabela final e confirme a meta da etapa 08 com as 6 fases, a derrapada, o corrimão e as Malditas somados.
   Combinação que mata chefe em menos de 25 s é ajustada.
8. **Consistência visual**: monte uma folha com todas as telas. Mesma madeira, mesma tecla, mesma letra, mesma luz? Algum painel liso
   ou cor sobrando? Corrija.
9. **Conforto e acesso**: tudo só com teclado, só com controle e com mouse; teclas redefinidas refletem em todo lugar; "Reduzir
   efeitos" funciona; textos legíveis em 1280×720.
10. **Desempenho**: fase cheia, mapa, loja, mochila e filmadora, comparados à base da 5.0.0. Procure vazamento repetindo menu → fase
    → menu dez vezes.
11. **Documentação**: `README.md`, `CLAUDE.md` (estado atual, decisões da v6, comandos novos), `arquitetura.md`, `sistemas.md`,
    `controles.md`, `historico.md`, `relatorio_de_testes.md` e `prompt_para_outra_ia.md`, com os números novos (6 fases, classes,
    manobras, conquistas, cutscenes, testes).
12. **Versão**: `config/version` = 6.0.0 e no `export_presets.cfg`. Todos os testes com 0 falhas. Exporte como
    `executavel/DEADLINE - SKATE OR DIE 6.0.exe`, sem substituir o canônico. Abra com `APPDATA` temporário e
    confirme que roda e que o ícone do bode aparece no `.exe` e na janela.
13. Commit no ramo `v6`. **Sem push, sem merge na `main` e sem Release**: isso o dono decide depois de jogar.

## Relatório ao dono

Em português, curto e honesto:

- o que mudou, por etapa, em uma linha cada;
- resultado dos testes e tabela de força antes/depois;
- onde estão o executável e as folhas de captura (rostos, manobras, cartas, loja, mapa, fases, cutscenes);
- **o que não ficou pronto ou ficou diferente do pedido**, e por quê;
- decisões que você tomou sozinho;
- roteiro de playtest de 10 pontos: o que só um humano sente (derrapada, corrimão, dificuldade da Maldita, ritmo das ondas,
  duração das cutscenes).
