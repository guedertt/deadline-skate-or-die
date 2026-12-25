# Relatório de testes

**Data:** 25/12/2026 (versão 6.3.0 e versão para celular) · **Engine:** Godot 4.8 estável · **Sistema:** Windows 11
**Comando:** `ferramentas/qa/testes.sh` (um processo por cenário de integração, vários ao mesmo tempo)

## Resultado

```text
6.3.0 (PC):   Testes: 328 | verificações: 53.194 | falhas: 0 | processos: 159
Com o celular: Testes: 336 | verificações: 53.633 | falhas: 7 | processos: 159
```

As 7 falhas da versão com celular são todas de medida de tempo, com o computador ocupado por outro jogo:

- **Relógio de batida** (2): repetido sozinho, passou (erro médio de 0,8 ms).
- **Desempenho** (5): repetido, continuou falhando. A 6.3.0 original, medida no mesmo computador ocupado, falha nos mesmos 5 pontos com
  números parecidos (horda em 110 a 125 ms na 6.3.0 e 31 a 198 ms aqui, limite 12). Não há sinal de piora, mas o limite **não foi confirmado**: falta repetir
  `--desempenho` com o computador livre.

Qualquer `SCRIPT ERROR` na saída também reprova a bateria, mesmo sem falha contada. O `CONTEXTO_COMPLETO.md` desatualizado também.

## O que é testado

- **Carregamento**: todos os `.gd`, `.tscn`, `.tres` e `.gdshader` abrem e compilam; `Validacoes.validar_tudo()` confere os dados.
- **Manobras** (`testes/manobras/`): sequências sem repetição e reconhecíveis, transformação no ar, Malditas, equilíbrio do
  corrimão por reação, linhas de trilhos, nenhuma animação repetida, pés no shape nos seis corpos.
- **Combate e força** (`testes/combate/`, `testes/progressao/`): dano por classe, a régua de força nas três dificuldades, nenhuma
  combinação derruba chefe em menos de 35 s, toda melhoria de dano muda uma conta de golpes, marcos em todas as melhorias.
- **Progressão e salvamento**: conquistas, latinhas, peças, estrelas, recordes e a migração dos salvamentos da v2 à 6.2.
- **Fitas**: cada manobra e golpe tem uma única forma de conseguir, nunca duas de uma vez, Lendária só por chefe, efeito com teto, domínio sem bônus.
- **Cenário** (`testes/faces_sobrepostas.gd`, `testes/vazio_de_cenario.gd`): nenhuma parede piscando nas 11 pistas e nos cenários das cutscenes; no máximo 5% do chão longe de objeto do tema; pixo só em parede livre.
- **Conquistas, Oficina e Recordes**: objeto certo, contas do salvamento, compra, páginas, ranking, salvamento vazio.
- **Interface** (`testes/interface/`): nenhum texto vaza da carta, contraste das fitas, tecla certa para toda ação no teclado e no
  controle, texto que segue tecla redefinida, avisos por prioridade, HUD cheio sem sobreposição em 1280×720 e 1920×1080.
- **Integração** (`testes/jogador/teste_integracao.gd`, na cena real): tutorial, partidas simuladas nas 6 fases, derrapada, todo
  ataque de chefe desviável, corrimão, fuga da arena (60 arenas por fase), vitória na queda do chefe, dificuldade na porta, shapes e Garagem, câmera, ondas, Sufoco e portão, Glub Park, mapa (bordas, entradas, tapumes, moradores), fases cheias
  (linhas, atalhos, lugares, vazios), pistas bônus, as 12 cutscenes avançando e pulando, os 7 estados da loja, seleção, mochila,
  filmadora, todas as telas só com direções, viatura e morte.
- **Novos na 6.3**: chão sem furo nas 11 pistas, também no ciclo 2 (`_chao_sem_furo`); trocar de fase não deixa sobra na memória (`_fases_sem_sobra`); Sufoco em atos,
  com a cura rareando; formas dos chefes; três estilos de vídeo sem mudar a luta; trilha que acelera; Fominha no ritmo; trucks e rodas.

## Conferências fora da bateria

| Conferência | Ferramenta | Resultado |
|---|---|---|
| Corrida inteira com teclas: jogador novo, 6 fases, 5 pistas bônus, escolha das três melhorias e virada de ciclo | `COMPLETA=1 jornada.sh` | completa, 86 fotos |
| Jornada do jogador novo no executável | `no_executavel.sh jornada` | completa, 44 fotos olhadas |
| Salvamentos da v2 à 6.2 no executável (cópias) | `no_executavel.sh jogador_antigo` | seis salvamentos, nada se perdeu |
| Quantos vencem cada fase, com robô que pode morrer | `medir_vitorias.sh` | robô médio, fases 1 a 6: 75, 75, 69, 69, 38 e 44% |
| Quantos chegam ao amanhecer | `medir_sufoco.sh` | dentro do alvo nas três dificuldades (tabela em `sistemas.md`) |
| Metas de estrelas e os seis skatistas | `medir_pontos.sh` | 380 partidas na Quebrada, 50 no Rolê e 180 dos outros cinco skatistas (`tabela_de_pontos.md`) |

Defeitos achados jogando, e não pela bateria, viraram teste: Show de Manobras sem chão (vinha da 6.2) e memória que crescia a cada fase.

## Celular (Android)

Conferido no Android 14 virtual (2400×1080), tocando na tela: abrir, loja, cutscene e pular, tutorial, remar, manobra com combo, descer e
subir no skate, golpes, câmera, mapa e entrada da fase, voltar e segundo plano pausando, progresso guardado ao reabrir e as Configurações.
A última partida não deixou erro no registro e usou cerca de 485 MB de memória. `testes/interface/teste_toque.gd` cobre os botões: tamanho, distância, ações e telas.

**Não testado**: um celular de verdade (desempenho, calor, bateria) e o APK publicado em si, que é arm64; o Android virtual roda a versão x86_64 do mesmo código.

## Desempenho

Com gráficos, estilo PS1, janela de 1280×720 nas duas versões, uma de cada vez e com a ordem invertida a cada volta. Mediana de quatro medidas, em quadros por segundo.

| Situação | 6.2.0 | 6.3.0 |
|---|---|---|
| Pista Velha lotada: largada · arena · dois cantos | 48 · 50 · 84 · 76 | 45 · 54 · 83 · 70 |
| Pizzaria | 46 · 88 · 93 · 70 | 48 · 84 · 88 · 75 |
| Metrô | 49 · 76 · 82 · 90 | 54 · 76 · 80 · 82 |
| Glub Park | 45 · 82 · 123 · 124 | 46 · 84 · 126 · 128 |
| Usina | 46 · 88 · 90 · 78 | 50 · 84 · 86 · 76 |
| Marco Zero | 49 · 86 · 92 · 76 | 49 · 84 · 92 · 74 |
| Loja · mapa | 106 · 113 | 110 · 105 |
| Conquistas · Oficina · Recordes | 190 · 171 · 158 | 208 · 194 · 188 |
| Filmadora · pausa · Configurações · mochila cheia | 100 · 104 · 100 · 95 | 96 · 102 · 100 · 98 |

Somando os quatro pontos, nenhuma fase ficou mais de 1,5% mais lenta, e a média das seis é igual (−0,1%). Ponto a ponto a medida varia uns 5%; os que ficaram mais abaixo
foram um canto do Metrô (−8%), um canto da Pista Velha (−7%) e o mapa (−7%), menos de 1,5 milésimo de segundo por quadro. Estes números não se comparam com os dos relatórios
antigos: a 6.2 e as anteriores abrem em tela cheia, e isso muda o resultado.

## Verificação visual

Capturas olhadas em todas as etapas: as 6 fases por dentro e por fora, cutscenes, pixos de perto e de longe, muro de taguear, fitas na filmadora, cortiça,
bancada e fliperama lado a lado (1280×720 e 1920×1080) e a jornada inteira.

## Limitações

- Os testes não substituem jogar: sensação de controle, dificuldade e ritmo precisam de partidas reais.
- A trilha foi conferida por medida (volume, emenda, compasso); ninguém ouviu.
- As metas de estrelas descontam o que o robô joga melhor que gente, e o desconto do robô bom vem de só duas partidas do dono.
- Áudio é verificado por carregamento e reprodução, não por audição.
- O controle foi testado por eventos simulados, não com um controle na mão.
- "Resources still in use at exit" ao encerrar o executor é conhecido e não afeta o jogo.
