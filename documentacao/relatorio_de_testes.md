# Relatório de testes

**Data:** 22/12/2026 (versão 6.0.0) · **Engine:** Godot 4.8 estável · **Sistema:** Windows 11
**Comando:** `ferramentas/qa/testes.sh` (um processo por cenário de integração, vários ao mesmo tempo)

## Resultado

```text
Testes: 196 | verificações: 36.247 | falhas: 0 | tempo: 192 s
```

Qualquer `SCRIPT ERROR` na saída também reprova a bateria, mesmo sem falha contada.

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
  ataque de chefe desviável, corrimão, ondas, Sufoco e portão, Glub Park, mapa (bordas, entradas, tapumes, moradores), fases cheias
  (linhas, atalhos, lugares, vazios), pistas bônus, as 12 cutscenes avançando e pulando, os 7 estados da loja, seleção, mochila,
  filmadora, todas as telas só com direções, viatura e morte.

## Conferências fora da bateria

| Conferência | Ferramenta | Resultado |
|---|---|---|
| 30 partidas inteiras com robô: 6 fases × 5 skatistas, passando pelas 3 dificuldades e pelo ciclo 2 | `partidas.sh` | 30 de 30 |
| Jornada do jogador novo, da abertura à segunda corrida, com teclas de verdade e salvamento novo | `jornada.sh` | completa, 36 fotos olhadas |
| Salvamentos da v2, v4, v5 e a cópia do salvamento do dono | `jogador_antigo.sh` | nada se perdeu nos quatro |
| Menu → fase → menu dez vezes | `ROTEIRO=vazamento` | estável em 4.162 objetos e 382 MB da 7ª volta em diante |

## Desempenho

| Situação | 5.0.0 | 6.0.0 |
|---|---|---|
| Física / processo por quadro, sem gráficos | 8,0 / 7,4 ms (96 zumbis) | 4,2 / 3,6 ms (120 zumbis) |
| Pista Velha lotada: largada, arena, dois cantos (quadros por segundo) | 147 · 178 · 282 · 265 | 143 · 160 · 273 · 253 |
| Loja / mapa | 281 / 273 | 265 / 284 |
| Lista de golpes (hoje filmadora) / pausa | 288 / 270 | 253 / 261 |
| Mochila com 46 itens | não existia | 263 |

## Verificação visual

Capturas olhadas uma a uma em todas as etapas: rostos, manobras em 6 quadros, cartas, mochila, loja nos 7 estados, seleção, mapa,
seis fases, entradas, 12 cutscenes e todas as telas lado a lado.

## Limitações

- Os testes não substituem jogar: sensação de controle, dificuldade e ritmo precisam de partidas reais. O robô não digita como gente.
- O robô da jornada fez 510 mil pontos na Fase 1 (a maior meta é 80 mil): as metas de estrela podem estar fáceis.
- Áudio é verificado por carregamento e reprodução, não por audição.
- O controle foi testado por eventos simulados, não com um controle na mão.
- "Resources still in use at exit" ao encerrar o executor é conhecido e não afeta o jogo.
