# PROGRESSO da v6.1

## Onde parei

Etapas 01, 02 e 03 prontas (o dono pediu uma pausa para testar em 22/12 e depois mandou continuar). Etapa 04 em andamento.

## Tarefas

### [x] 01 — Erros graves
- [x] A1. Olhar a cópia do save e os logs do dono
- [x] A2. Reproduzir (executável e editor, todos os fins e botões)
- [x] A3. Conferir os caminhos suspeitos
- [x] A4. Ponte fechada diz o que falta vencer
- [x] A5. Corrigir a causa; estado recalculado de `nos_concluidos`
- [x] A6. Teste de ponta a ponta nas 6 fases e no executável
- [x] B1. Vitória registrada e salva na queda do chefe
- [x] B2. Sufoco vira prêmio extra, sem pagar duas vezes
- [x] B3. Fechar em cada momento e continuar; Marco Zero separado
- [x] B4. Aviso FASE VENCIDA! O RESTO É LUCRO
- [x] C1. Arena que se ajusta ao lugar
- [x] C2. Trilho cortado vale só por dentro
- [x] C3. Ninguém fica do lado de fora
- [x] C4. Cerca alta, zumbis e volta ao normal
- [x] C5. Teste de fuga (6 fases e Revanche, 60 arenas)
- [x] Testes e capturas

### [x] 02 — Teclas novas
- [x] 1. Ação `derrapar` (Q / RB) e skate no R
- [x] 2. Sem direção sai para a frente
- [x] 3. Mesmo quadro e toque guardado 0,12 s
- [x] 4. Maldita no controle (LB + RB)
- [x] 5. Migração das teclas
- [x] 6. Textos e desenhos
- [x] Testes e capturas

### [x] 03 — Madeira 3D
- [x] 1. Tábua com volume
- [x] 2. Letra 3D
- [x] 3. Movimento ao vivo
- [x] 4. Onde vale
- [x] Testes e capturas

### [ ] 04 — Dificuldade na entrada e metas
- [x] 1. Tirar da seleção
- [x] 2. Três tábuas na entrada
- [x] 3. Dificuldade de cada fase
- [x] 4. Recordes com dificuldade
- [x] 5. Primeira vez
- [x] 6. Tapume e nome inteiros
- [ ] 7. Metas de estrelas medidas
- [ ] Testes e capturas

### [ ] 05 — Ficha do skatista
- [ ] 1. Tecla SHIFT
- [ ] 2. Papel
- [ ] 3. 15 ícones
- [ ] 4. Objeto inteiro
- [ ] 5. Etiquetas
- [ ] 6. Parafusos
- [ ] 7. Forte e fraco
- [ ] 8. Tapume e folha
- [ ] 9. Troca
- [ ] 10. Detalhes
- [ ] Testes e capturas

### [ ] 06 — Shapes
- [ ] 1. Raridades
- [ ] 2. 25 shapes
- [ ] 3. Como consegue
- [ ] 4. Trucks, rodas, lixa e conjuntos
- [ ] 5. Garagem
- [ ] 6. Cuidados
- [ ] Testes e capturas

### [ ] 07 — Fechamento 6.1.0
- [ ] 1. Travado
- [ ] 2. Conferir cada item
- [ ] 3. Caminho do dono no executável
- [ ] 4. Cópia do save do dono
- [ ] 5. Restos
- [ ] 6. Folha de telas
- [ ] 7. Pontos e desempenho de novo
- [ ] 8. Documentação
- [ ] 9. Versão, exportação e commit

## Causa das pontes (etapa 01)

- **O que aconteceu no save do dono:** a Pista Velha estava em `fases_vencidas`, com recorde e com a cutscene de ligação pendente, mas a
  corrida salva estava zerada (`nos_concluidos` vazio) e a corrida vencida não tinha ido para o ranking. Ela foi **sobrescrita**.
- **O caminho:** vitória, SALVAR E SAIR, a loja abria com o foco em JOGAR, Enter: começava outra corrida por cima da salva, sem avisar, e o
  mapa novo vinha com a ponte fechada. Reproduzido na 6.0, no editor e no executável.
- **Segundo erro:** fechar o jogo no Sufoco ou no resultado perdia a vitória inteira. Também reproduzido.
- **Correção:** vitória gravada na queda do chefe; a loja abre em CONTINUAR; JOGAR com corrida andando pergunta antes; o chão e o visual da
  ponte saem sempre de `nos_concluidos`, e a cena é só enfeite.
- **Prova:** `caminho_da_ponte.sh` joga fase, chefe, Sufoco, resultado, cutscene e mapa e atravessa a ponte rolando. 30 de 30 caminhos no
  executável exportado da 6.1. A cópia do save do dono abre com a Pista Velha vencida de volta.

## Decisões tomadas

- **01** Save na versão 7. Quem perdeu a corrida pelo erro da 6.0 recebe de volta as fases vencidas (só nesse caso exato, uma vez).
- **01** A corrida trocada por JOGAR entra no ranking antes de sumir.
- **01** O tapume da ponte fechada diz "VENÇA" e o nome da fase; INTERDITADO ficou só nas passagens secretas.
- **01** Arena: além do pedido, foge da borda do mapa (perto do limite, metade dela ficava no vazio).
- **01** Zumbi do lado de fora pula a cerca. A cerca tem camada de colisão própria: segura skatista, chefe e projétil.
- **01** A onda verde do Glub Park solta o skatista na cerca, em vez de carregá-lo contra ela.
- **01** As 60 arenas por fase foram divididas em três processos de 20; metade em lugar escolhido, metade em lugar ruim de propósito.
- **02** Se Q ou R já eram de outra ação do jogador, a dele fica e a nova vai para a primeira livre de C, V, X, Z, G, B; a tela de Controles avisa.
- **02** O toque guardado (0,12 s) vale também para o rolamento a pé.
- **02** A tela de Controles mostra teclado e controle lado a lado ("Q · RB").
- **03** A foto sai na resolução da janela, com aresta limpa, em vez de pixel grande: lado a lado, foi o que mais leu como objeto.
- **03** A câmera das peças olha de cima para baixo o bastante para a parte de baixo aparecer; a grossura fica entre 8 e 20 px.
- **03** Tábua que leva papel ou etiqueta solta por cima (sem texto próprio) fica reta, para o conteúdo não descolar dela.
- **04** Save na versão 8 (a 7 já tinha saído no executável de teste): recorde da fase vira pontos + dificuldade.
- **04** A câmera do mapa se afasta sozinha na porta; mexer nela com a mão desfaz.
- **04** O mouse só troca de tábua quando anda: parado em cima de uma, não briga com o teclado.
- **04** Ranking da corrida: vale a dificuldade mais baixa usada nela.
- **04** No tapume as metas aparecem curtas ("15 MIL"); na pausa e no resultado, por extenso como antes.
- **04** Pontos: abate era 85 a 97% dos pontos do iniciante e mais da metade dos do médio. Agora a rua conta até ×1,5 para abate, só com combo aberto; fora de combo vale metade;
  no Sufoco tudo vale metade.
- **04** As ferramentas de QA desligavam a gravação só depois de o jogo abrir, e a abertura podia tentar gravar no save do dono (o arquivo dele não
  foi trocado: conferido). Agora qualquer abertura por ferramenta ou teste nasce sem gravar (`FuncoesAuxiliares.aberto_por_ferramenta`).
- **04** De quebra, um erro do jogo: o que se ganhava ao abrir (conquista nova em save antigo) não ia para o disco, porque o arquivo ainda estava aberto.

## Travado

## Resultado dos testes por etapa
| Etapa | Testes | Verificações | Falhas | Tempo | Desempenho com horda (física / processo) |
|---|---|---|---|---|---|
| base (6.0) | 196 | 36.246 | 0 | 192 s | 4,55 / 3,55 ms |
| 01 | 227 | 39.615 | 0 | 362 s | 4,11 / 3,87 ms |
| 02 | 232 | 40.655 | 0 | 391 s | 4,53 / 3,77 ms |
| 03 | 237 | 41.129 | 0 | 398 s | 4,16 / 3,60 ms |
