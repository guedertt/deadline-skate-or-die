# Etapa 05 — Manobras: efeitos por classe, Lendárias e a classe Maldita

Arquivos centrais: `scripts/manobras/*`, `scripts/combate/sistema_de_combate.gd`, `scripts/visual/efeitos_visuais.gd`,
`dados/manobras/`, `dados/conquistas/`, `ferramentas/gerar_dados.py`, `configuracoes/controles/controles_padrao.cfg`.

## Referências (só o princípio)

- *Tony Hawk's Pro Skater 2 a 4*: manobra especial tem comando difícil, animação longa e recompensa que vale o risco.
- *OlliOlli*: executar no tempo certo importa tanto quanto acertar o comando.
- *Hi-Fi Rush* e *Marvel vs. Capcom*: o impacto congela a imagem por um instante, e o golpe final toma a tela.
- Vídeo de skate com olho de peixe: ângulo baixo, câmera lenta só no melhor momento.

## Parte A — Efeitos por classe (só visual e som)

Crie `scripts/visual/efeitos_de_manobra.gd` (`class_name EfeitosDeManobra`), acionado quando a manobra é **aterrissada**.
Não muda dano, atordoamento nem área.

| Classe | Efeito |
|---|---|
| 1 Fácil | poeira e onda simples |
| 2 Média | faíscas e onda colorida |
| 3 Difícil | rachadura no chão que some em 4 s, tremor curto, zumbis atingidos voam mais longe (só no visual) |
| 4 Especialista | imagem congela por 0,06 s, raios ou fogo na cor do skatista, som grave |
| 5 Lendária | câmera lenta de 0,6 s com ângulo baixo de vídeo de skate, nome da manobra em 3D, tela em xerox preto e branco por 0,2 s, explosão visual |
| 6 Maldita | efeito único de cada uma (parte C) |

- Câmera lenta no máximo **uma vez a cada 10 s**. Fora disso, a Lendária usa a versão sem câmera lenta.
- A câmera lenta não atrapalha o controle: o jogador continua podendo digitar, e a física volta sem tranco.
- "Reduzir efeitos" troca câmera lenta, congelamento e xerox por um brilho.
- A cor da família (etapa 06) aparece no rastro; a **forma** do efeito mostra a classe.
- Use pools. Teste com 60 zumbis e combo rápido.

## Parte B — Lendárias misturando J e K

Hoje J ou K solta a manobra na hora (`_pressionou_botao`), e `RegistroDeManobras` só aceita botão no fim da sequência.

**Regra nova — transformar no ar:** o primeiro botão começa a manobra normal. Se, antes de ela terminar, o jogador
completar o resto da sequência de uma manobra maior, a atual **se transforma** nela. Errou o resto? A primeira termina
normalmente, sem punição.

- Se o primeiro botão não corresponder a nenhuma manobra liberada, sai um ollie neutro que ainda pode ser transformado.
- Permita tokens de botão no meio da sequência e guarde os botões no histórico com o tempo.
- A transformação reaproveita o progresso: a rotação do shape continua de onde está, sem estalo, e o tempo restante se
  ajusta à duração da manobra nova.
- Só conta a manobra final no combo (nada de contar duas).
- Se não houver tempo para terminar antes do chão, vale a regra atual de queda. Aumente um pouco o tempo no ar de quem
  transforma (gravidade 15% menor durante a Lendária) para ser difícil, não impossível.

Sequências novas (F = J, G = K):

| Lendária | Nova sequência |
|---|---|
| Kickflip Triplo | ← F ← ← F |
| Ghetto Bird | ↑ G ↓ ↓ F |
| Bode Flip | ↑ ↓ F ← → G |
| 900 do Apocalipse | ← → G ← → G F |
| Darkslide | ↑ ↓ F ↑ R (encaixa no trilho no fim) |

Confira com `Validacoes` se nenhuma fica impossível por outra manobra casar antes; se ficar, ajuste a direção e anote.
`janela_entrada` 0,5 s e `tempo_maximo` 2,0 s para as que misturam botões. Mostre a sequência completa na lista de golpes.

## Parte C — Classe 6: Maldita

- Ação nova **`manobra_maldita`**: tecla **H**, controle **RB** (`joy_botao:10`, livre hoje). Redefinível. Token `M`.
- Só funciona **no ar e com combo de 10 ou mais**. Abaixo disso, o botão não faz nada além de um som abafado.
- Quando o combo chega a 10, o contador ganha uma chama verde e a tecla H aparece ao lado.
- Usa as três teclas (J, K e H) e a transformação da parte B, em até 2,6 s.
- O H é sempre o último botão. **Apertar H no ar com a sequência errada, ou tocar o chão no meio da Maldita, é queda feia**
  (mais longa) e perde o combo. Isso só vale para quem já liberou alguma Maldita; para os outros o H não faz nada.
- Durante a Maldita a gravidade cai 35%, para caber sem rampa em quem tem reflexo. Em rampa ou bowl sobra tempo.
- Conta como a manobra mais forte do combo. Repetir a mesma Maldita no combo não vale.

`dano_por_classe` ganha 150 e `raio_por_classe` ganha 9,5 m. Ajuste `@export_range`, `nome_da_classe`, `cor_da_classe`
(roxo quase preto com brilho verde), `Validacoes`, ícones, lista de golpes e testes que supõem 5 classes.

| Dono | Manobra | Sequência | Efeito único |
|---|---|---|---|
| Todos | **Skate or Die** | ↑ ↓ F G H | caveira feita de shapes quebrados sobe do chão e fecha a boca sobre a horda |
| Bode | **Chifrada do Capeta** | ← → F ↑ G H | bode gigante de fumaça verde atravessa a tela dando cabeçada |
| Rata | **Rei dos Ratos** | → ← G ↓ F H | maré de ratos espirala em volta e joga os zumbis para cima |
| Tijolo | **Embargo Total** | ↓ ↓ F → G H | parede de tijolos sobe e desaba em círculo |
| Corre | **Entrega Final** | → → G ← F H | rastro de moto fantasma e a bag explode em marmitas |
| Marrom | **Roda Infernal** | ↑ ↑ G ↓ F H | roda punk de sombras gira e o amplificador estoura |

Animação do corpo e do shape própria para cada uma, com pelo menos três poses marcantes. Efeitos legíveis em 1 s, sem
esconder avisos de chefe.

**Liberação por conquista** (dados novos, com ícone pixel):

| Conquista | Meta |
|---|---|
| Pacto com o Asfalto (todos) | fechar 25 combos de 15 ou mais |
| Chifre Quente | com o Bode, 150 Lendárias ou Especialistas |
| Coroa de Esgoto | com a Rata, um combo com 12 manobras diferentes |
| Alvará Vencido | com o Tijolo, 1.000 abates |
| Cinco Estrelas | com o Corre, pegar 6.000 latinhas |
| Última Música | com a Marrom, derrotar um chefe terminando a pé |

Crie as estatísticas por personagem que faltarem. **Atenção:** `Salvamento.manobra_desbloqueada()` libera na hora tudo que
tem `personagem`; as Malditas precisam exigir o dono **e** a conquista, sem mudar Rata Flip e Entrega 540.

## Testes

- Transformação no ar: certa, errada, tarde demais, no trilho; uma só contagem no combo.
- Toda manobra continua reconhecível e nenhuma sequência duplicada, com a classe 6 incluída.
- Maldita: bloqueada com combo 9, liberada com 10, dono errado, sem conquista, queda ao errar.
- Limite de 10 s da câmera lenta e `Engine.time_scale` sempre volta a 1 (pausa, morte e troca de cena no meio).

## Capturas

Folha com as 6 classes lado a lado e uma sequência de cada Maldita.
