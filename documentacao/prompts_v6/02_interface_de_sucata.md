# Etapa 02 — Interface de sucata: botões de tábua e teclas 3D

Capturas: `capturas/botao_parado.png`, `capturas/botao_foco.png`, `capturas/faixa_do_menu.png`.

## Problema

- `TemaDaInterface.botao()` só troca o estado `normal` quando recebe `cor`. O botão começa como adesivo vermelho liso e
  vira placa de lixa com parafusos ao receber foco: muda de material no meio do caminho.
- A faixa de instruções da loja (`MenuPrincipal._faixa_de_instrucoes()`) é uma tarja preta com teclas brancas lisas que
  parecem de outro programa. As setas entre A e D sugerem quatro teclas.

## Referências (só o princípio)

- Tapume de obra e palete de feira: madeira barata, lascada, com prego torto, resto de cartaz, spray e silver tape.
- Teclado bege de computador de lan house dos anos 2000, amarelado, com letra gasta.
- Crow Country e jogos de PS1: objeto pequeno, facetado, textura de 32 a 64 px sem filtro, luz dura de um lado.
- *Hi-Fi Rush* e *Persona 5*: todo botão responde na hora, com movimento e som, e nunca se perde qual está escolhido.

## Tarefas

### 1. Oficina de peças 3D da interface

Crie `scripts/interfaces/sucata_3d.gd` (`class_name Sucata3D`), usada por todas as próximas etapas:

- monta com `MalhaLowPoly` a **tábua** (1 ou 2 ripas tortas, pontas quebradas em ângulos diferentes, 4 pregos), a
  **placa enferrujada** e a **tecla**;
- renderiza num único `SubViewport` compartilhado, em baixa resolução ampliada sem filtro, e guarda a textura em cache
  por (peça, tamanho arredondado, estado, semente). Uma peça já pedida não é renderizada de novo;
- a semente vem do texto do botão, para tábuas vizinhas não saírem iguais, mas a mesma tábua ser sempre a mesma;
- em `--headless`, devolve um `StyleBoxFlat` marrom com as mesmas margens.

A forma não estica: gere no tamanho pedido em vez de deformar uma imagem. Prego e lasca mantêm a proporção.

### 2. Botões

Troque o parâmetro solto `cor` por um tipo: `enum TipoDeBotao { COMUM, PRINCIPAL, PERIGO }`.

| Tipo | Visual | Onde |
|---|---|---|
| COMUM | madeira crua `#80552f`, sombra `#4b3018`, letra papel com contorno preto | voltar, opções, menus |
| PRINCIPAL | mesma tábua com demão de tinta verde ácida falhada (madeira aparece nas bordas), letra preta | JOGAR, DROPAR, ENTRAR, CONTINUAR |
| PERIGO | placa de rua vermelha enferrujada, octogonal alongada, amassada, letra papel | sair, abandonar corrida, reiniciar, "SIM" da confirmação |

Restos sorteados pela semente em cerca de um terço das tábuas: pedaço de cartaz, risco de spray, silver tape. **Nunca
atrás da letra**: precisa continuar legível.

Estados, **sempre no mesmo material**:

- **Foco / mouse em cima:** a peça vem para a frente (escala 1,06), balança em torno do prego de cima por uns 0,4 s até
  assentar e a madeira clareia. Som curto de madeira. Contorno verde ácido fino para quem não percebe o movimento.
- **Apertado:** só afunda um pouco (3 px, sombra some). Nada de quebrar.
- **Desligado:** madeira cinza, sem prego brilhando, letra apagada, mas legível.

Aplique no **jogo inteiro**: `botao()`, `botao_principal()`, `pintar_principal()`, o tema global (`tema()`: Button e
OptionButton), as opções de `FolhaDeZine.opcao()` e `MenuDePausa._opcao()`, a tela de morte, a de fase concluída, a
Garagem, o Sucateiro e o post-it de confirmação. Procure também cada `Button.new()` solto em `scripts/` e decida um por
um: vira tábua, ou é uma linha de lista que não deve virar. Anote a decisão no `PROGRESSO.md`.

Remova `placa_de_grip`, `adesivo_com_fita` e auxiliares quando ninguém mais usar.

### 3. Teclas

Refaça `TemaDaInterface.tecla()`, `icone_do_token()` e `teclas_da_sequencia()`:

- tecla 3D de teclado velho: caixa chanfrada, bege encardido `#cfc4a3`, lateral mais escura, letra preta gasta; Enter,
  Shift e Espaço com a largura certa;
- quando a última entrada foi do controle, mostra o botão do controle no mesmo estilo (A, B, X, Y, LB, RB, LT, RT, L3,
  R3, direcional), trocando na hora. Crie um sinal `Eventos.dispositivo_alterado(controle: bool)`;
- a tecla **afunda** quando a ação dela é apertada, com clique de teclado velho;
- respeita teclas redefinidas, como hoje.

Vale em **todo lugar que mostra tecla**: loja, rodapé da fase, mapa, tutorial, lista de golpes, cartas, Manobra da Vez.

### 4. Guia de comandos do menu

Substitua a faixa preta por uma tábua com as teclas pregadas, **no centro embaixo**, sem tarja e sem setas:

`[A] [D] ESCOLHER    [ENTER] ENTRAR    [ESC] MENU`

Depois que a pessoa usa os comandos, a tábua desce e some. Volta se passarem 5 s sem nenhuma entrada. Ela não pode
cobrir o skatista nem objetos selecionáveis.

### 5. Rodapé da fase

`RodapeDeAcoes` usa as mesmas teclas pequenas. Já deixe a estrutura pronta para receber a ação da mochila (etapa 09).

### 6. Sons

Em `ferramentas/gerar_audio.py`: `madeira_foco`, `madeira_aperta`, `placa_balanca`, `tecla_velha`. Curtos, secos, sem
cansar em repetição (variação leve de tom).

### 7. Opções

Crie em `Configuracoes` as opções "Reduzir efeitos" e "Avisos na tela" descritas no arquivo mestre.

## Testes

- Para cada `TipoDeBotao`, os estados usam a mesma família de textura (nenhum estado cai no estilo padrão do Godot).
- Botão com texto curto, longo e com acento não corta nem vaza em 1280×720.
- `tecla()` devolve peça para todas as ações do `controles_padrao.cfg`, em teclado e controle.
- O guia some depois do uso e volta após 5 s parado.

## Capturas

Loja, Configurações, Garagem, pausa com confirmação, morte e uma folha com os 3 tipos × 4 estados.
