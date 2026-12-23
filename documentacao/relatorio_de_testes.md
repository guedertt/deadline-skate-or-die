# Relatório de testes

**Data:** 23/12/2026 (versão 6.1.0) · **Engine:** Godot 4.8 estável · **Sistema:** Windows 11
**Comando:** `ferramentas/qa/testes.sh` (um processo por cenário de integração, vários ao mesmo tempo)

## Resultado

```text
Testes: 255 | verificações: 42.784 | falhas: 0 | processos: 121 | tempo total: 410 s
TODOS OS TESTES PASSARAM.
```

Qualquer `SCRIPT ERROR` na saída também reprova a bateria, mesmo sem falha contada. O `CONTEXTO_COMPLETO.md` desatualizado também.

## O que é testado

- **Carregamento**: todos os `.gd`, `.tscn`, `.tres` e `.gdshader` abrem e compilam; `Validacoes.validar_tudo()` confere os dados.
- **Manobras** (`testes/manobras/`): sequências sem repetição e reconhecíveis, transformação no ar, Malditas, equilíbrio do
  corrimão por reação, linhas de trilhos, nenhuma animação repetida, pés no shape nos cinco corpos.
- **Combate e força** (`testes/combate/`, `testes/progressao/`): dano por classe, a régua de força nas três dificuldades, nenhuma
  combinação derruba chefe em menos de 25 s, toda melhoria de dano muda uma conta de golpes, marcos em todas as melhorias.
- **Progressão e salvamento**: conquistas, latinhas, peças, estrelas, recordes e a migração dos salvamentos da v2 à v5.
- **Interface** (`testes/interface/`): nenhum texto vaza da carta, contraste das fitas, tecla certa para toda ação no teclado e no
  controle, texto que segue tecla redefinida, avisos por prioridade, HUD cheio sem sobreposição em 1280×720 e 1920×1080.
- **Integração** (`testes/jogador/teste_integracao.gd`, na cena real): tutorial, partidas simuladas nas 6 fases, derrapada, todo
  ataque de chefe desviável, corrimão, fuga da arena (60 arenas por fase), vitória na queda do chefe, dificuldade na porta, shapes e Garagem, câmera, ondas, Sufoco e portão, Glub Park, mapa (bordas, entradas, tapumes, moradores), fases cheias
  (linhas, atalhos, lugares, vazios), pistas bônus, as 12 cutscenes avançando e pulando, os 7 estados da loja, seleção, mochila,
  filmadora, todas as telas só com direções, viatura e morte.

## Conferências fora da bateria

| Conferência | Ferramenta | Resultado |
|---|---|---|
| Caminho até atravessar cada ponte: 6 fases, todos os fins e botões | `caminho_da_ponte.sh` | 30 de 30 no projeto |
| O mesmo no executável exportado | `JOGO=... caminho_da_ponte.sh` | 30 de 30 |
| Jornada do jogador novo, da abertura à segunda corrida, com teclas de verdade e salvamento novo | `jornada.sh` | completa, 37 fotos olhadas |
| Salvamentos da v2, v4, v5 e uma cópia do salvamento do dono | `jogador_antigo.sh` | nada se perdeu nos quatro |
| Pontos por fase com três robôs | `medir_pontos.sh` | 360 partidas na Quebrada, mais 118 em Rolê e Deadline |
| Pontos com o shape de efeito mais forte (Caixão) | `SHAPE=deck_caixao medir_pontos.sh` | 8 partidas, dentro da variação normal |
| Cópia do salvamento do dono no executável: CONTINUAR, cutscene pendente e ponte do Metrô | `SALVAMENTO=... caminho_da_ponte.sh` | ponte aberta e atravessada, pulando e assistindo |
| Jornada do jogador novo no executável | `no_executavel.sh jornada` | completa, 38 fotos olhadas |
| Efeito de cada shape numa partida inteira | `tabela_de_forca.gd` | no máximo 4,0% do dano (limite: 8%) |

## Desempenho

Com gráficos, 1280×720, as duas versões medidas uma depois da outra na mesma máquina (quadros por segundo):

| Situação | 6.0.0 | 6.1.0 |
|---|---|---|
| Pista Velha lotada: largada · arena · dois cantos | 155 · 171 · 356 · 301 | 158 · 174 · 329 · 286 |
| Loja / mapa | 473 / 333 | 450 / 311 |
| Filmadora / pausa / Configurações | 420 / 441 / 434 | 409 / 426 / 416 |
| Mochila com 46 itens | 420 | 415 |

A 6.1.0 fica entre 8% abaixo e 2% acima da anterior.

## Verificação visual

Capturas olhadas em todas as etapas: pontes, arenas, madeira em todas as telas, tábuas de dificuldade, tapumes, as cinco fichas, os 25 shapes, trucks e rodas,
Garagem, cutscenes e a jornada inteira. Na última delas apareceu a câmera embaixo do chão no Sufoco, já corrigida e com teste.

## Limitações

- Os testes não substituem jogar: sensação de controle, dificuldade e ritmo precisam de partidas reais.
- As metas de estrelas descontam o que o robô joga melhor que gente, e o desconto do robô bom vem de só duas partidas do dono.
- Áudio é verificado por carregamento e reprodução, não por audição.
- O controle foi testado por eventos simulados, não com um controle na mão.
- "Resources still in use at exit" ao encerrar o executor é conhecido e não afeta o jogo.
