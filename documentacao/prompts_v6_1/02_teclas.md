# Etapa 02 — Teclas novas

| Ação | Teclado | Controle |
|---|---|---|
| **Derrapada** (skate) e **rolamento** (a pé) | **Q** | RB |
| **Subir / descer do skate** | **R** | R3 (como hoje) |
| **Freio e powerslide** | **Ctrl** | LT |
| Interagir | E | LB (como hoje) |
| Maldita | H | **segurar LB + RB** |

1. Ação nova `derrapar` em `controles_padrao.cfg` (nome "Derrapar (skate) · Rolar (a pé)"), redefinível. `alternar_skate` passa de Q
   para R. Troque a leitura de `frear` por `derrapar` em `controlador_do_skate.gd` (chamada da derrapada) e em
   `movimentacao.gd` (rolamento). `frear` fica só com freio e powerslide. Procure outros usos (`marcos_de_melhoria.gd` usa `frear` de propósito:
   a Freada Seca continua no freio).
2. **Sem direção segurada, a derrapada sai para a frente** (a remada explosiva). A pé, o rolamento sem direção continua indo para onde ele
   olha.
3. A derrapada responde **no mesmo quadro** do botão, e um toque até 0,12 s antes de poder derrapar fica guardado.
4. **Maldita no controle:** `controles_padrao.cfg` não tem combinação de botões. Acrescente um formato (ex.: `joy_combo:9+10`) em
   `gerenciador_de_configuracoes.gd`, na leitura, no texto mostrado, na redefinição e no desenho da tecla. Segurar LB e apertar RB solta a
   Maldita e **não** derrapa. RB sozinho derrapa na hora, sem esperar para ver se vem combinação. `ver_mapa` continua no RB dentro do mapa.
5. **Quem já redefiniu mantém a escolha.** Se `configuracoes.cfg` guarda também as teclas nunca mexidas, compare com o padrão antigo:
   igual ao antigo = passa para o novo; diferente = fica. Se a tecla escolhida pelo jogador colidir com Q ou R, mantenha a dele e avise na
   tela de Controles. O dono tem um `configuracoes.cfg` da 6.0: teste com uma cópia.
6. Atualize **todo texto e desenho**: tutorial, rodapé (`[R] SAIR DO SKATE`), lista de golpes, dicas da pausa ("{frear} derrapa no skate..."),
   cartas e marcos que citam Ctrl, configurações, `documentacao/controles.md` e README.

Testes: cada ação responde à tecla certa e só a ela; combinação e RB sozinho; migração das teclas; nenhum texto ainda diz que Ctrl
derrapa ou que Q desce do skate; nenhuma tecla repetida em ações do mesmo contexto.
