# Etapa 06 — Fechamento e versão 6.2.0

1. Volte em tudo que está em "Travado".
2. Releia as etapas 01 a 05 e `documentacao/pedidos_do_dono/rascunho_proxima_versao.md`; marque cada item como feito **e
   verificado**. O que faltar, faça agora.
3. Jogue o caminho do dono no executável exportado, com `APPDATA` temporário: primeira vez → Pista Velha (menor) → muro de
   taguear → chefe → fitas novas na filmadora → Pizzaria. Depois `ferramentas/qa/jornada.sh` e `caminho_da_ponte.sh` no executável.
4. Repita com uma **cópia do save do dono** (`jogador_antigo.sh`): nada se perde, manobras liberadas continuam, telas novas abrem.
5. Meça de novo pontos e estrelas das 6 fases (`medir_pontos.sh`) para provar que só a Pista Velha mudou de meta; desempenho
   comparado à 6.1.0 em fase cheia, mapa, loja, Conquistas, Oficina e Estatísticas.
6. Restos: `Label3D` de pixo, ícones pixel sem uso, funções e textos antigos (ex.: `controles.md` ainda diz "Desça do skate (Q)";
   desde a 6.1 é R), `sistemas.md` dizendo 28 conquistas.
7. Documentação: `README.md`, `CLAUDE.md`, `sistemas.md`, `controles.md`, `historico.md`, `relatorio_de_testes.md`,
   `decisoes_e_ideias.md`, `prompt_para_outra_ia.md` e `python -I ferramentas/gerar_contexto.py`.
8. Versão 6.2.0. Todos os testes com 0 falhas. Exporte `executavel/DEADLINE - SKATE OR DIE 6.2.exe` (o 6.1 vai para
   `executavel/antigas/`). **Não mexa no save do dono.** Commit no ramo `v6.2`, sem push, merge nem Release.

## Relatório final (só agora fale com o dono)

Curto, em português: o que mudou por etapa, testes, decisões que você tomou sozinho, o que ficou diferente ou de fora, onde está
o executável e 6 coisas para ele sentir jogando.
