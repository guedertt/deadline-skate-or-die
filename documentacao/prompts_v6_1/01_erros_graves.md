# Etapa 01 — Erros graves: pontes, vitória e arena

## A. As pontes não se conectam

**O que o dono viu na 6.0:** matou o chefe, foi **até o fim do Sufoco**, voltou para o mapa e a ponte **continuou quebrada**.

O teste `_mapa_da_corrida` passa, mas ele chama `Corrida.concluir_no()` direto. Falta quem percorra o caminho que o jogador faz. Não
suponha a causa: **reproduza antes de corrigir**.

1. Olhe uma **cópia** do save dele (`%APPDATA%\Godot\app_userdata\DEADLINE- SKATE OR DIE\salvamento.json`, e os `logs/`), sem alterar o
   original. Compare `fases_vencidas`, `historico_fases`, `nos_concluidos`, `caminhos_vistos`, `cutscene_pendente` e `no_do_mapa`:
   eles contam em que ponto a vitória se perdeu.
2. Reproduza no **executável exportado**, com `APPDATA` temporário, e no editor. Percorra: primeira corrida (intro) → Pista Velha →
   chefe → Sufoco → resultado → cutscene de ligação → mapa. Repita com cada fim (amanheceu, saiu pelo portão, caiu), cada botão do
   resultado (Voltar ao mapa, Salvar e sair + Continuar), pulando e assistindo à cutscene.
3. Caminhos a conferir:
   - `GerenciadorDeFases._concluir()` → `Corrida.concluir_no()` → `Cenas.ir_para_mapa()` → `_abrir_mapa()` → cutscene pendente →
     `MapaMundi._abrir_novas()`;
   - `_abrir_novas()` marca `caminhos_vistos` **antes** da cena terminar; `_cena_da_ponte()` depende de `_tempo` e de esperas: o que
     acontece se a janela perde o foco, a cena é pulada no primeiro quadro ou a troca de cena ainda não acabou?
   - `LigacaoDoMapa`: `definir()`, `montar_na_frente()`, `terminar_montagem()` e `relevo.fechar()`. O visual e o chão podem ficar em
     estados diferentes?
   - `nova_corrida()` chamada sem querer (por `MapaMundi._ready()` ou `GerenciadorDeFases._ready()` com `Corrida.ativa` falso);
   - ponte aberta que não encosta na ilha, ou barreira que continua na frente.
4. **Também confira a leitura:** morrer ou começar corrida nova fecha as pontes de propósito. Se o dono confundiu isso com erro, o jogo
   precisa explicar: ponte fechada mostra "VENÇA A PIZZARIA" (o nome certo) no tapume, em vez de só INTERDITADO.
5. Corrija a causa, não o sintoma. Como garantia, ao montar o mapa, o estado de cada ligação é **sempre recalculado** a partir de
   `nos_concluidos`: a cena da ponte é só enfeite, e falha nela nunca deixa a ponte fechada.
6. Escreva em `PROGRESSO.md` a causa encontrada. Se não conseguir reproduzir, diga isso claramente, com o que tentou.

**Teste novo de ponta a ponta**, sem atalho: joga a fase até o fim pelo caminho real, para **todas as fases** e todos os fins, e no
mapa verifica que a ponte está visível, sem barreira, com chão, e que o skatista **atravessa rolando** até a ilha seguinte. Rode também
uma vez no executável exportado.

## B. A vitória vale quando o chefe cai

Hoje a fase só conta no fim do Sufoco. Quem fecha o jogo antes perde tudo.

- Ao derrotar o **chefe da fase**, registre e **salve na hora**: nó concluído, `fases_vencidas`, estrelas e latinhas da fase com os pontos
  até ali, e a cutscene de ligação pendente.
- O Sufoco vira **prêmio extra**. No fim dele, atualize pontos, estrelas e latinhas pela diferença, **sem pagar duas vezes**.
- Sair pelo menu, fechar a janela ou cair durante o Sufoco: a fase continua vencida. Continuar abre o mapa com a ponte.
- A saída secreta da Pista Velha continua exigindo o amanhecer.
- **Cuidado com o Marco Zero:** `concluir_no()` da última fase aumenta o ciclo e zera o mapa. Isso só pode acontecer depois do Sufoco,
  senão os números dele mudam no meio. Separe "venceu a fase" de "fechou o ciclo"; se o jogo for fechado entre os dois, Continuar fecha
  o ciclo e toca o final.
- A tela logo depois do chefe diz "FASE VENCIDA! O RESTO É LUCRO", como aviso de prêmio.

Testes: fechar o jogo em cada momento depois da queda do chefe, em todas as fases, e continuar. Nada pago duas vezes. Contadores de
conquista sobem uma vez só.

## C. Fuga da arena pelo corrimão

**Causa confirmada:** em `ControladorDoSkate._grind()` a posição vem direto de `trilho.ponto_em()`, sem colisão. A cerca de `ArenaDoChefe`
corta o corrimão no meio, mas ele vale inteiro, e o skatista atravessa.

1. **Arena que se ajusta ao lugar.** Antes de subir, procure centro e raio perto do ideal (raio de 18 a 30 m), pontuando:
   - ao menos **dois trilhos inteiros** dentro, mais se der;
   - cerca longe de trilho, rampa, bowl e prédio (não corta nenhum no meio);
   - jogador e chefe dentro, com folga; chão alcançável pelos dois.
   Se nada for perfeito, fica o melhor resultado. Calcule rápido, sem engasgo (meta: menos de 5 ms).
2. **Trilho cortado vale só por dentro.** Durante a luta, todo trilho que cruza a cerca (inclusive `TrilhoCurvo` e as linhas ligadas)
   ganha limite de uso 1 m antes dela. Chegou no limite: solta a explosão normal da saída, com impulso **para dentro**. Marque a
   ponta com uma chapa de sucata bloqueando. Trilho de fora não encaixa nem é mirado no pulo entre trilhos.
3. **Ninguém fica do lado de fora.** Verifique jogador e chefe a cada quadro de física: saiu do raio, ou caiu abaixo do chão, volta ao
   ponto livre mais perto de dentro, com um baque e um segundo de proteção para o jogador. Vale para derrapada, ollie alto, rampa,
   lançadores, onda verde, trem, repulsão de golpe e ataques do chefe (Glubão voando, investida, salto).
4. A cerca tem altura para o maior pulo possível; acima dela, parede invisível até o topo da fase.
5. Zumbis também não ficam presos na cerca.
6. Tudo volta ao normal quando a arena abre.

**Teste de fuga:** nas 6 fases e na Revanche, em 60 arenas sorteadas cada, um robô tenta sair por corrimão, ollie, derrapada, rampa e
lançador durante 60 s de jogo. Zero fugas. E mais: todo trilho cortado respeita o limite nos dois sentidos.

## Capturas

Mapa antes, durante e depois da ponte; arena vista de cima nas 6 fases, com os trilhos de dentro; ponta de trilho cortado.
