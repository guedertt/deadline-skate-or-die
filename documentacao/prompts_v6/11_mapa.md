# Etapa 11 — Mapa novo

Capturas: `capturas/mapa_atual.png`, `capturas/ficha_da_fase.png`. Arquivos: `scripts/mapa/mapa_mundi.gd` (visual) e
`mapa_da_corrida.gd` (regras).

## Problema

O mapa é um chão plano com caixas quase iguais. Nenhum lugar se destaca, o skatista fica minúsculo e a ficha cobre um
pedaço grande da tela.

## Referências (só o princípio)

- *Super Mario World*: regiões com relevo e silhueta própria, caminho que se lê de longe, segredo que abre outro caminho.
- *Cuphead*: andar livre pelo mapa, perto do personagem, com gente para falar e coisa escondida atrás do cenário.
- *A Short Hike*: mundo pequeno, denso, em que explorar é o prazer.
- Maquete de papelão e sucata, com cola aparecendo.

É para ser **trash, bem 3D e low poly**: nada de grama fofinha, ilha verde nem castelo.

## O mundo

**Ilhas de cidade quebrada** num **mar de Glub Cola** verde, brilhando e borbulhando devagar. Alturas diferentes, com o
corte da terra aparecendo: asfalto, cano, tijolo, ferro torcido, raiz.

| Ilha | O que tem | Ligação |
|---|---|---|
| Pista Velha | a mais baixa; loja de skate, bowl, quadra, casas | ponte de tapume |
| Pizzaria | pizza gigante no telhado, motos, fumaça de forno | viaduto quebrado |
| Metrô | cortada por uma vala, com trem parado na ponta caindo no mar | trilho suspenso |
| Glub Park | torre de tobogãs, mascote rachado, luzes de festa | tobogã comprido |
| Usina | a mais alta; torre de resfriamento, canos despejando Glub no mar | cano grosso |
| Marco Zero | cratera flutuando em pedaços, fogo, prédio tombado | placas soltas de asfalto |

Pistas bônus em ilhotas próprias, meio escondidas. Cada ilha se reconhece **pela silhueta**, sem ler o nome. Moradores e
zumbizinhos andando, luzes acesas, fumaça, carrinhos. Nada de caixas repetidas.

## Andar de skate

O jogador anda **livre**, com W A S D, em cima do skate:

- controlador próprio e simples (`scripts/mapa/skatista_do_mapa.gd`), com a sensação do jogo e sem combate: rema, curva,
  freia, **ollie** e **grind automático**. Sem queda, sem manobra complicada;
- rampinhas, bordas, corrimões e pequenos vãos entre partes da ilha;
- **não dá para cair no mar**: as bordas seguram o skatista com um muro baixo, entulho ou uma força suave. Pulo que não
  alcança o outro lado é impedido antes da borda;
- skatista grande na tela (uns 15% da altura), com o personagem, o shape e as peças atuais.

### Câmera

Perto, atrás e acima, seguindo com suavidade e desviando de prédio. **Segurar TAB** (no controle, RB) sobe para o mapa
inteiro, com os nomes das ilhas; soltar volta.

### Fases

- Cada uma tem uma **entrada física** (portão, escada, boca do mascote). Chegar perto acende e mostra a ficha; Enter entra.
- **Fechada**: ilha visível, apagada e sem cor, com a ligação quebrada e tapume. Ao liberar, na próxima volta ao mapa, uma
  cena curta (até 4 s, pulável) monta a ponte e acende as luzes.
- Saída secreta aberta: a ligação da pista bônus aparece pichada em verde.
- Pode voltar e rejogar, como hoje.

`MapaDaCorrida` continua a única fonte das regras (nós, caminhos, segredos). Andar livre **não abre** nada fechado: a
barreira física segue `caminho_aberto()`. O `mapa_liberado` de teste abre tudo.

### Coisas para achar

- **Latinhas** espalhadas (umas 8 por ilha), inclusive em lugar que só se alcança com ollie ou grind. Uma vez por ciclo,
  guardadas na corrida.
- **Dois segredos por ilha**: atalho, latinha rara dourada (permanente, 12 no total; todas = shape exclusivo da Garagem) ou
  piada visual.
- **Personagens com falas curtas** (1 a 3 frases, tecla E), que mudam conforme a história: o dono da loja, o Sucateiro, um
  motoboy, uma senhora que alimenta pombo-zumbi, um fã do Pro Morto com o cartaz dele. Uma frase útil para cada duas
  engraçadas. Sem spoiler de fase não vista.

## Ficha da fase: tapume

A ficha grande some. No lugar, **um tapume 3D fincado ao lado da entrada**, visível só de perto e virado para a câmera:

- número e **nome em spray**; recorte pregado do lugar (caixa de pizza, placa de estação, boia, símbolo de perigo...);
- metas de pontos com **três tampinhas de Glub** pregadas: amassadas e apagadas até conquistar, brilhando depois;
- **silhueta do rosto do chefe**, que vira o rosto pintado depois da vitória;
- **seu recorde** na fase riscado na madeira (crie `recordes_por_fase` no save);
- se houver segredo não achado, um rabisco pequeno em verde, **enigmático**. Exemplos: "o sol sabe o caminho" (Pista
  Velha), "três tampas, uma porta" (Pizzaria), "vinte no escuro" (Metrô), "desce a goela sem soltar" (Glub Park).

Sem parágrafo de descrição. Precisa ser lido em 2 segundos.

### Erro do nome

Hoje todas as fases mostram "A PISTA VELHA". Causa: em `MapaMundi._atualizar_ficha()`, `_ficha_nome.texto = ...` muda a
variável do `TituloPixo` sem redesenhar; o certo é `definir_texto()`. A ficha antiga vai sair, mas proteja o componente:
transforme `texto` em propriedade com `set` que mede e redesenha, e procure outros usos iguais.

## Fluxo

- Continuar volta para onde o skatista estava (grave posição e ilha, com reserva na entrada da fase).
- Ciclo novo: tudo fecha de novo, menos os achados permanentes.
- Topo: só skatista, nível e latinhas, pequenos. SALVAR E SAIR vai para o Esc.
- Carregamento parecido com o de hoje.

## Testes

- Regras atuais do mapa continuam passando, com 6 fases e 5 bônus.
- Todas as entradas abertas são alcançáveis andando (simule) e nenhuma fechada é. Varredura das bordas: nunca cai no mar.
- Nome certo em **todas** as paradas. Itens não se repetem; posição salva e restaurada; save antigo abre no lugar certo.

## Capturas

Mapa inteiro no começo, no meio e completo; cada ilha de perto; tapume novo, parcial e vencido; cena da ponte; grind.
