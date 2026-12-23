# Relatório de testes

**Data:** 23/12/2026 (versão 6.2.0) · **Engine:** Godot 4.8 estável · **Sistema:** Windows 11
**Comando:** `ferramentas/qa/testes.sh` (um processo por cenário de integração, vários ao mesmo tempo)

## Resultado

```text
Testes: 284 | verificações: 46.055 | falhas: 0 | processos: 135
TODOS OS TESTES PASSARAM.
```

Qualquer `SCRIPT ERROR` na saída também reprova a bateria, mesmo sem falha contada. O `CONTEXTO_COMPLETO.md` desatualizado também.

## O que é testado

- **Carregamento**: todos os `.gd`, `.tscn`, `.tres` e `.gdshader` abrem e compilam; `Validacoes.validar_tudo()` confere os dados.
- **Manobras** (`testes/manobras/`): sequências sem repetição e reconhecíveis, transformação no ar, Malditas, equilíbrio do
  corrimão por reação, linhas de trilhos, nenhuma animação repetida, pés no shape nos cinco corpos.
- **Combate e força** (`testes/combate/`, `testes/progressao/`): dano por classe, a régua de força nas três dificuldades, nenhuma
  combinação derruba chefe em menos de 25 s, toda melhoria de dano muda uma conta de golpes, marcos em todas as melhorias.
- **Progressão e salvamento**: conquistas, latinhas, peças, estrelas, recordes e a migração dos salvamentos da v2 à 6.1.
- **Fitas**: cada manobra e golpe tem uma única forma de conseguir, nunca duas de uma vez, Lendária só por chefe, efeito com teto, domínio sem bônus.
- **Cenário** (`testes/faces_sobrepostas.gd`, `testes/vazio_de_cenario.gd`): nenhuma parede piscando nas 11 pistas e nos cenários das cutscenes; no máximo 5% do chão longe de objeto do tema; pixo só em parede livre.
- **Conquistas, Oficina e Recordes**: objeto certo, contas do salvamento, compra, páginas, ranking, salvamento vazio.
- **Interface** (`testes/interface/`): nenhum texto vaza da carta, contraste das fitas, tecla certa para toda ação no teclado e no
  controle, texto que segue tecla redefinida, avisos por prioridade, HUD cheio sem sobreposição em 1280×720 e 1920×1080.
- **Integração** (`testes/jogador/teste_integracao.gd`, na cena real): tutorial, partidas simuladas nas 6 fases, derrapada, todo
  ataque de chefe desviável, corrimão, fuga da arena (60 arenas por fase), vitória na queda do chefe, dificuldade na porta, shapes e Garagem, câmera, ondas, Sufoco e portão, Glub Park, mapa (bordas, entradas, tapumes, moradores), fases cheias
  (linhas, atalhos, lugares, vazios), pistas bônus, as 12 cutscenes avançando e pulando, os 7 estados da loja, seleção, mochila,
  filmadora, todas as telas só com direções, viatura e morte.

## Conferências fora da bateria

| Conferência | Ferramenta | Resultado |
|---|---|---|
| Caminho até atravessar cada ponte: 6 fases, todos os fins e botões, no executável | `JOGO=... caminho_da_ponte.sh` | 30 de 30 |
| Jornada do jogador novo: tutorial, muro de taguear, chefe, fitas na filmadora, Pizzaria, morte e segunda corrida | `jornada.sh` | completa, 42 fotos olhadas |
| A mesma jornada no executável | `no_executavel.sh jornada` | completa, 43 fotos olhadas |
| Salvamentos da v2, v4, v5 e uma cópia do salvamento do dono: manobras viram fitas, telas novas abrem | `jogador_antigo.sh` | nada se perdeu nos quatro |
| Cópia do salvamento do dono e o da v5 no executável | `no_executavel.sh jogador_antigo` | nada se perdeu |
| Em que ordem as fitas saem, três robôs em dois ciclos | `ritmo_das_fitas.gd` | 14 ou 15 na fase 1, 29 no fim do 1º ciclo, 38 no fim do 2º |
| Efeito próprio de cada manobra em três partidas | `tabela_de_forca.gd` | no máximo 0,2% do dano (limite: 8%) |
| Metas de estrelas | `medir_pontos.sh` | 72 partidas nas 6 fases e 60 da 6.1.0 na mesma máquina: fases 2 a 6 com os mesmos pontos (ver `tabela_de_pontos.md`) |

## Desempenho

Com gráficos, 1280×720, as duas versões medidas uma depois da outra na mesma máquina (quadros por segundo). É outro computador, mais fraco que o das
medições da 6.1.0; só a comparação entre as colunas vale.

| Situação | 6.1.0 | 6.2.0 |
|---|---|---|
| Pista Velha lotada: largada · arena · dois cantos | 34 · 37 · 56 · 52 | 34 · 35 · 52 · 47 |
| Pizzaria | 34 · 52 · 60 · 52 | 33 · 54 · 56 · 49 |
| Metrô | 36 · 52 · 58 · 54 | 35 · 50 · 55 · 53 |
| Glub Park | 32 · 56 · 68 · 66 | 33 · 54 · 66 · 65 |
| Usina | 37 · 60 · 63 · 54 | 35 · 56 · 58 · 51 |
| Marco Zero | 36 · 57 · 56 · 48 | 35 · 54 · 60 · 53 |
| Loja / mapa | 49 / 59 | 52 / 59 |
| Conquistas / Oficina / Recordes | 49 / 48 / 49 | 160 / 150 / 145 |
| Filmadora / pausa / Configurações / mochila cheia | 55 / 55 / 54 / 56 | 54 / 55 / 54 / 56 |

A Pista Velha e o Metrô são a mediana de quatro medidas; as outras, uma só. Nenhum ponto das fases ficou mais de 10% abaixo da 6.1.0.

## Verificação visual

Capturas olhadas em todas as etapas: as 6 fases por dentro e por fora, cutscenes, pixos de perto e de longe, muro de taguear, fitas na filmadora, cortiça,
bancada e fliperama lado a lado (1280×720 e 1920×1080) e a jornada inteira.

## Limitações

- Os testes não substituem jogar: sensação de controle, dificuldade e ritmo precisam de partidas reais.
- As metas de estrelas descontam o que o robô joga melhor que gente, e o desconto do robô bom vem de só duas partidas do dono.
- Áudio é verificado por carregamento e reprodução, não por audição.
- O controle foi testado por eventos simulados, não com um controle na mão.
- "Resources still in use at exit" ao encerrar o executor é conhecido e não afeta o jogo.
