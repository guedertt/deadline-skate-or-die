# Etapa 03 — HUD: avisos, teclas, Manobra da Vez e retrato

Capturas: `capturas/mensagens_no_meio.png`, `capturas/teclas_por_cima.png`, `capturas/retrato.png`.

## Problema

- Mais de 40 frases saem por `Eventos.mensagem` e caem todas em `HUD.mostrar_mensagem()`: mesmo lugar (meio da tela),
  mesma letra, mesmo peso. "Clima: céu aberto" parece tão importante quanto "O CHEFE CHEGOU".
- Uma queda aparece duas vezes ao mesmo tempo ("COMBO PERDIDO — ATERRISSOU NO MEIO DO..." e "QUEDA!").
- As teclas digitadas (`_sequencia`) ficam por cima da Manobra da Vez, à direita.
- O retrato parece um balão: cabeça cortada, bochecha vazia, olhos e boca pequenos num canto, sem nariz, luz chapada.

## Referências (só o princípio)

- *Hades* e *Dead Cells*: o meio da tela é do jogador; a informação mora nas bordas.
- *DOOM* (1993): o rosto na barra conta sua vida sem você ler o número, e olha para o lado de onde veio o golpe.
- *Tony Hawk's Pro Skater*: a manobra e o combo ficam sempre no mesmo lugar, e o fim do combo se sente.

## Tarefas

### 1. Avisos por tipo

Troque `signal mensagem(texto, cor, duracao)` por `signal aviso(tipo: int, texto: String, dados: Dictionary)` e crie
`scripts/interfaces/hud/central_de_avisos.gd` (`class_name CentralDeAvisos`), com `enum Tipo { PERIGO, MANOBRA, PREMIO,
ERRO, DICA }`:

| Tipo | Lugar | Aparência | Duração |
|---|---|---|---|
| PERIGO | topo, abaixo dos pontos | placa de metal amassada que cai, bate e treme; som de alerta | até 2,2 s |
| MANOBRA | perto do skatista, ao lado, nunca por cima | adesivo pequeno que pula e some | até 1,0 s |
| PREMIO | direita, abaixo das latinhas | pedaço de papelão que entra pela borda | até 1,8 s |
| ERRO | no painel de combo | sem frase: o contador racha e os cacos caem | 0,8 s |
| DICA | rodapé, acima das teclas | letra pequena, uma linha | até 3,0 s |

Classifique **todas** as chamadas atuais. Guia: chefe, minichefe, horda, arena, onda de choque, trem, viatura,
anoitecer e Sufoco = PERIGO. Manobra da Vez acertada, gap, Nitro Punk, Câmera Lenta = MANOBRA. Baú, cofre, esconderijo,
sobrevivente, ímã, fita, amanheceu, bônus concluído = PREMIO. Combo perdido, queda no bônus = ERRO. Corrimão
enferrujado, faltam latinhas, motivo da queda = DICA.

**Saem de vez**: "Clima: ..." e "NOVA MANOBRA DA VEZ: ..." (o adesivo da direita pisca no lugar).

Fila: um PERIGO por vez e ele passa na frente; um PREMIO por vez; os outros não empilham (o novo troca o antigo). Aviso
que esperou mais de 3 s é descartado. "AMANHECEU" e chefe derrotado nunca são descartados. Com "Avisos na tela: só
importantes", ficam PERIGO, PREMIO e ERRO.

**Regra fixa: nada de texto no terço central da tela durante a fase**, salvo o adesivo pequeno de manobra.

### 2. Queda e combo perdido

- Tire "COMBO PERDIDO — ..." e "QUEDA!". Fica o tombo, o som e o contador de combo rachando.
- O motivo aparece como DICA só nas **três primeiras quedas de cada motivo** no save (use o esquema de `dica_vista`).

### 3. Teclas digitadas

Mova `_sequencia` para **perto do skatista**: ancorada à posição dele projetada na tela, deslocada para o lado livre,
suavizada, sem cobrir o corpo nem sair da tela. Só mostra o que foi apertado, com as teclas da etapa 02 em tamanho
pequeno, e some quando a janela de tempo acaba. Não sugere manobra.

### 4. Manobra da Vez

Em `AdesivoDaManobraDaVez`, a sequência vira **ícones de tecla** que acendem um a um conforme o jogador digita certo e
apagam se errar. Acertou tudo: o adesivo carimba "×3". Quando muda de manobra, pisca e balança por 1 s.

### 5. Retrato

Refaça o rosto e o retrato (`RetratoDeVida`, `RostoExpressivo`, `CorpoGeometrico._pescoco_e_cabeca()` e `_rosto()`).

**Rosto novo, usado no jogo inteiro** (HUD, seleção, cutscenes, morte, pausa):

- volume de verdade: nariz em cunha, maçã do rosto, queixo e arcada das sobrancelhas facetados;
- olhos e boca maiores e bem espaçados, ocupando cerca de 60% da altura do rosto; sobrancelha grossa em malha;
- silhueta própria: Bode com cavanhaque e queixo comprido; Rata pequena, nariz pontudo, olhos grandes; Tijolo com cabeça
  larga e quadrada, pescoço grosso; Corre magro, com boné e fone; Marrom com maxilar firme, cabelo punk e tatuagem no
  pescoço. Respeite a roupa e as cores que cada um já tem;
- expressões atuais (normal, feliz, dor, raiva, medo, concentrado, morto) mais **"provocando"** e **"cansado"**. Cada uma
  muda sobrancelha, olho **e** boca, e precisa ser reconhecida com o retrato a 130 px.

**Enquadramento**: cabeça inteira e ombros, de frente e levemente de lado, com respiro em cima. Uma luz quente forte de um
lado, contraluz verde atrás. Moldura de tábua com prego (`Sucata3D`) no lugar da moldura inclinada.

**Reações exageradas**: treme e vira para o lado de onde veio o dano; grita no combo de 10 ou mais; sua e ofega com menos
de 30% de vida; prende a língua de lado no grind; faz careta ao cair.

**Estrago por vida**: acima de 75% limpo; 75–50% arranhão e curativo; 50–25% olho roxo e gosma; abaixo de 25% dente
faltando, dois curativos e muita gosma. Curar desfaz, na mesma ordem. Sem sangue.

Gere uma folha com os 5 skatistas × todas as expressões e outra com os 4 estágios de estrago. Olhe com atenção, refine o
que não se distinguir e **continue sem esperar aprovação**; o dono confere as folhas depois.

### 6. Teste do HUD cheio

Crie o roteiro de QA `hud_cheio` com tudo ao mesmo tempo: chefe, combo, Manobra da Vez, teclas digitadas, aviso de cada
tipo, conquista, viatura, tutorial e 4 dígitos de latinhas.

## Testes

- Nenhum componente do HUD intersecta outro no estado cheio, em 1280×720 e 1920×1080 (compare os `get_global_rect()`).
- Não existe mais nenhum `Eventos.mensagem` no projeto.
- Prioridade, descarte após 3 s e avisos que nunca se descartam.
- Motivo da queda some depois da terceira vez.
- Estágio do retrato para 100%, 60%, 40% e 10% de vida, e a volta ao curar.
