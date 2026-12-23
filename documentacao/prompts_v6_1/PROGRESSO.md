# PROGRESSO da v6.1

## Onde parei

**Tudo pronto: 6.1.0 fechada em 23/12/2026.** Próximo passo: o dono jogar e dizer o que sentiu.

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

### [x] 04 — Dificuldade na entrada e metas
- [x] 1. Tirar da seleção
- [x] 2. Três tábuas na entrada
- [x] 3. Dificuldade de cada fase
- [x] 4. Recordes com dificuldade
- [x] 5. Primeira vez
- [x] 6. Tapume e nome inteiros
- [x] 7. Metas de estrelas medidas
- [x] Testes e capturas

### [x] 05 — Ficha do skatista
- [x] 1. Tecla SHIFT
- [x] 2. Papel
- [x] 3. 15 ícones
- [x] 4. Objeto inteiro
- [x] 5. Etiquetas
- [x] 6. Parafusos
- [x] 7. Forte e fraco
- [x] 8. Tapume e folha
- [x] 9. Troca
- [x] 10. Detalhes
- [x] Testes e capturas

### [x] 06 — Shapes
- [x] 1. Raridades
- [x] 2. 25 shapes
- [x] 3. Como consegue
- [x] 4. Trucks, rodas, lixa e conjuntos
- [x] 5. Garagem
- [x] 6. Cuidados
- [x] Testes e capturas

### [x] 07 — Fechamento 6.1.0
- [x] 1. Travado
- [x] 2. Conferir cada item
- [x] 3. Caminho do dono no executável
- [x] 4. Cópia do save do dono
- [x] 5. Restos
- [x] 6. Folha de telas
- [x] 7. Pontos e desempenho de novo
- [x] 8. Documentação
- [x] 9. Versão, exportação e commit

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
- **05** Só a chifrada e o berro do Bode ficaram como eram; os outros 13 ícones foram refeitos, em três tintas (preto, cor e claro).
- **05** A média do jogo são 3 parafusos: assim sobra lugar para cima e para baixo e os cinco skatistas ficam diferentes.
- **05** Na troca, a folha nova chega em branco e só escreve quando a velha sai da frente.
- **05** O preço nos botões com latinha saía espremido (o ícone não entrava na largura): corrigido em todos.

- **06** A peça de chefe ou de segredo para a fase por até 2 s (pulável); a de desafio não corta nada e aparece no resultado, na loja ou no mapa.
- **06** Desafio já cumprido no save libera a peça ao abrir (quem já fez combo de 30 ganha a Boca do Inferno).
- **06** Nas cutscenes, o skatista escolhido usa o shape equipado; os outros continuam com o deles. Com o shape de fábrica, cada um usa o seu.
- **06** Limite de 8%: o efeito tira o dano de um orçamento feito do dano do próprio skatista. Passou, aparece mas não machuca.
- **06** A Lixa Neon usa a silhueta clássica de propósito ("clássico, linhas neon nas bordas"); os outros 24 têm contorno próprio.

- **06** Preços pela renda medida nas duas primeiras fases (570 a 1.780 latinhas por partida): comum 350 a 1.200, raro 1.200 a 3.800, épico à venda 3.000 a
  7.000. As peças antigas (120 a 650) entraram na mesma régua; o que já foi comprado continua do jogador.
- **06** Efeitos medidos em partidas inteiras do robô bom: nenhum passou de 1,3% do dano, então peixe, lava, mordida e fantasma ficaram mais fortes. O teto de 8% segura.
- **04** Mesmo com o teto da rua, o abate ainda dava 66 a 70% dos pontos do médio nas fases 3 a 6. Agora ele paga metade dos pontos do zumbi, e as partidas já medidas
  foram recontadas (a parcela do abate é separada na conta).
- **04** Show de Manobras: meta de 25 mil para 60 mil pontos em 90 s. Só entra quem fez três estrelas na Pizzaria, e o robô médio já faz 50 mil nesse tempo na fase.
- **07** A jornada mostrou a câmera embaixo do chão no Sufoco: o ponto que ela segue anda atrasado e ficava do outro lado do piso numa subida brusca (69 de 320
  quadros no teste). Agora ele para antes de chão ou parede.
- **06** Medidos de novo, já reforçados: Caixão 4,0% do dano, Asfalto Vivo 0,7%, Boca e O Prazo 0,5%, o resto quase zero (empurram, atrasam ou atordoam). Peixe e
  lava contam mais pelo que se vê do que pelo dano. Tabela em `documentacao/tabela_de_forca.md`.
- **07** Pontes: 30 de 30 caminhos no projeto, em duas rodadas, e 30 de 30 no executável 6.1. Na cópia do salvamento do dono, a ponte do Metrô abre e dá para atravessar.
- **07** Pedido novo do dono em 23/12: ao terminar tudo, criar um repositório público, lançar a 6.1 e escrever um documento com tudo que o jogo tem e as ideias,
  para continuar em outro computador. Vale no lugar do "sem push nem Release".

- **07** O teste do fim do Glub Park falhava às vezes: a casca do Glubão aparece até 0,4 s depois de o Sufoco abrir e ele conferia na hora. O jogo estava certo; o teste agora espera.
- **07** Três estrelas no Rolê: possíveis nas seis fases (o robô bom conseguiu em todas, em ao menos uma partida).

## Travado

Nada ficou travado.

## Resultado dos testes por etapa
| Etapa | Testes | Verificações | Falhas | Tempo | Desempenho com horda (física / processo) |
|---|---|---|---|---|---|
| base (6.0) | 196 | 36.246 | 0 | 192 s | 4,55 / 3,55 ms |
| 01 | 227 | 39.615 | 0 | 362 s | 4,11 / 3,87 ms |
| 02 | 232 | 40.655 | 0 | 391 s | 4,53 / 3,77 ms |
| 03 | 237 | 41.129 | 0 | 398 s | 4,16 / 3,60 ms |
| 04 a 07 | 255 | 42.784 | 0 | 410 s | 6,70 / 4,48 ms com 10 processos juntos; 4,42 / 3,87 ms com a máquina mais livre |
