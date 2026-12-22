# Etapa 04 — Movimento: derrapada e corrimão

Arquivos centrais: `scripts/jogador/controlador_do_skate.gd`, `movimentacao.gd` (modelo do rolamento a pé),
`controlador_do_jogador.gd` (`esquivar`), `animacoes_do_jogador.gd`, `scripts/fases/trilho.gd`,
`scripts/combate/sistema_de_combate.gd`, `scripts/manobras/sistema_de_manobras.gd`.

## Referências (só o princípio)

- *Rollerdrome*: patins e combate; a esquiva perfeita desacelera o tempo e premia quem espera o último instante.
- *Hades*: a esquiva sai no mesmo quadro do botão, com cargas claras e curta invencibilidade.
- *Sunset Overdrive*: deslizar em corrimão é o jeito mais seguro e mais forte de atravessar a horda.
- *Jet Set Radio* / *Bomb Rush Cyberfunk*: trilhos ligados formam uma rota, e inclinar na hora certa dá impulso.
- Vídeos de rua: powerslide de verdade, com o shape atravessado, roda cantando e corpo jogado para trás.

## Parte A — Derrapada (o dash do skate)

### Problema

De skate só dá para seguir reto ou curvar, então vários ataques de chefe não têm como ser desviados.

### Controle

- Ação `frear` (Ctrl / LT). **Ao apertar com uma direção segurada**, sai a derrapada na hora, sem esperar soltar.
- Continuou segurando depois dela, ou apertou sem direção: freio e powerslide como hoje.
- Sem carga disponível: só o freio, com um som seco de "não deu".

### Comportamento

Compare a direção pedida (relativa à câmera) com o rumo do skate:

| Direção | O que faz |
|---|---|
| Lados | shape atravessado, deslize lateral de uns 4 m em 0,28 s, faísca e marca de roda; volta ao rumo mantendo 90% da velocidade |
| Trás | giro de 180° na rabeta, sai para o outro lado com 80% da velocidade |
| Frente | remada explosiva de uns 5 m que atravessa zumbis; termina com 115% da velocidade, até o teto normal |

- **Invencível por 0,22 s** (reaproveite `Jogador.esquivar()`), inclusive contra ataque de chefe e atropelo do trem.
- **2 cargas**, uma volta a cada 2 s. Concluir uma manobra devolve uma na hora. Mostre as cargas como duas rodinhas
  pequenas junto da barra de vida.
- Não atravessa parede, beirada fechada nem o limite da arena. Não derruba o skatista nem zera o combo.
- **Parado ou muito devagar também funciona**, com distância mínima de 3 m: é quando mais se precisa.
- **No ar**: uma vez por pulo, com deslocamento menor (2,5 m), sem cancelar a manobra em andamento.
- **Desvio perfeito**: se um golpe teria acertado nos 0,15 s depois do começo, o tempo desacelera por 0,35 s (respeite
  "Reduzir efeitos"), soma 1 no combo e a próxima manobra causa +50% de dano. No máximo um a cada 1,5 s.
- A pé continua o rolamento atual, sem mudança.

Crie `scripts/jogador/derrapada.gd` (`class_name Derrapada`) como nó do jogador, em vez de inchar o controlador.
Ajuste os números em `balanceamento.tres`.

### Curva em baixa velocidade

`CURVA_PARADO` 35% maior até 5 m/s, com transição suave. Acima disso, nada muda.

### Melhorias novas (dados)

- **Rastro de Borracha** (rara): a derrapada deixa fogo no chão.
- **Roda Reserva** (rara, 2 níveis): +1 carga por nível.
- **Freada Brusca** (épica): onda de choque no fim da derrapada.

Cada uma com ícone em pixel (`gerar_icones_pixel.py`) e peça visual em `VisualDasMelhorias`.

### Chefes desviáveis

Teste de integração que, para **cada ataque** de `AtaquesDeChefes`, simula o skatista no pior ponto do aviso e verifica
se existe uma derrapada que o tira ileso. O que não passar ganha aviso mais longo ou área menor, nunca invencibilidade
maior.

## Parte B — Corrimão que vale a pena

### Problema

Hoje o trilho tira velocidade (0,4 m/s por segundo no plano), o dano é fixo e o equilíbrio é uma tarefa só: segurar o
ponteiro na zona verde. Usar corrimão atrasa.

### 1. O corrimão vira turbina

- Acelera enquanto desliza: +1,2 m/s por segundo no plano, até 1,4× a velocidade máxima; descida soma, subida reduz sem
  parar o skatista.
- **Carga** de 0 a 1 em uns 4 s. O dano do pulso vai de 1× a 3× com ela, e faísca, luz e som crescem junto.
- Zumbi comum não alcança quem está no trilho. Quem está **em cima** dele voa longe, com dano.
- **Ao sair** (pulo ou fim do trilho), solta uma explosão proporcional à carga: raio de 3 a 8 m, dano de 1× a 5× o da
  manobra do grind. Sair caindo perde a carga.

### 2. Coisas que só o corrimão dá

- Latinhas e gemas em cima dos trilhos, repostas em intervalos.
- **Linhas**: ao sair de um trilho, se houver outro alinhado a até 7 m na direção do movimento, o ollie encaixa nele com
  uma correção leve, e a carga continua. Grave no cenário quais trilhos formam uma linha.
- A etapa 12 põe atalhos e lugares altos que só se alcançam assim.

### 3. Equilíbrio por reação

Tire o ponteiro e a zona verde do corrimão:

- De tempos em tempos o corpo **pende** para um lado. O jogador dá **um toque** na tecla do lado oposto (A/D).
- Janela inicial de 0,6 s, caindo até 0,35 s; intervalo de 1,4 s caindo até 0,7 s em trilho longo. A primeira pendida
  só depois de 0,8 s.
- Na primeira metade da janela = **perfeito**: impulso de velocidade e +10% de carga. Segunda metade = segurou.
- Errou o lado ou perdeu a janela: um tropeço. Dois seguidos derrubam. Um acerto limpa o tropeço.
- Segurar a tecla não conta: precisa ser um toque novo.
- `equilibrio` (melhorias e peças) aumenta a janela e o intervalo.
- Tipos: **enferrujado** pende mais vezes e solta lascas; **torto** pode pedir dois toques seguidos. Sem martelar botão.
- O manual continua com W/S, como hoje.

### 4. Como se lê

O **boneco mostra tudo**: braços girando e tronco caindo para o lado, faíscas mais fortes nesse lado. Um indicador
pequeno nos pés confirma a direção. Remova o medidor grande (`_equilibrio`) do modo corrimão.

### 5. Zumbi que atrapalha

Alguns zumbis se agarram ao trilho à frente com aviso claro. Pular por cima (ollie e volta ao mesmo trilho) rende
bônus e não encerra a linha. Encostar neles conta como tropeço.

### 6. Sem troca de manobra

Continua uma manobra só do começo ao fim do trilho.

Atualize o texto do tutorial, da lista de golpes e as dicas da pausa.

## Testes

- Derrapada: distância, direção, cargas, recarga por manobra, parede, ar, invencibilidade, parado, desvio perfeito.
- Corrimão: termina mais rápido do que entrou; carga e explosão; reação certa, errada, atrasada e tecla segurada; queda no
  segundo tropeço; linha entre dois trilhos; pulo sobre o zumbi.
- Atualize `teste_tipos_de_trilho`, `teste_dano_continuo_de_grind` e a integração.

## Capturas

Sequência quadro a quadro das três derrapadas e de uma linha de dois trilhos com pendida dos dois lados.
