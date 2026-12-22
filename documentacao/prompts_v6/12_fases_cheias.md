# Etapa 12 — Fases mais cheias e entrada das fases

Captura: `capturas/entrada_da_fase.png`. Arquivos: `scripts/fases/cenarios/*`, `construtor_de_bairro.gd`,
`construtor_de_lugar.gd`, `construtor_de_cenario.gd`, `scripts/fases/mundo/*`, `gerenciador_de_fases.gd`.

## Problema

Há áreas grandes sem nada, o que existe se repete e, onde há cenário, falta o que fazer nele.

## Referências (só o princípio)

- *Tony Hawk's Pro Skater 2 a 4*: tudo no cenário é usável, e toda manobra termina apontando para a próxima.
- *Jet Set Radio Future*: rotas em camadas (chão, meio, alto) que se cruzam.
- Mundo de fliperama: algo se mexendo em toda tela.

## Parte A — Medir o vazio

Crie `ferramentas/qa/mapa_de_vazios.gd`: divide a fase em células de 5 m, marca o que há para manobrar (trilho, rampa, bowl,
borda, lançador, gap, destrutível) e pinta o **tempo de skate até o ponto mais próximo** (a 9 m/s). Gera uma vista de cima
"antes" de cada fase e o número de vazios (mais de 3 s). Guarde para comparar.

## Parte B — Preencher

**Regra:** de qualquer ponto andável, algo para manobrar a **menos de 3 segundos**, e algo que chame de longe em cada
direção.

1. **Tamanho**: Pista Velha de 200 × 200 para uns 170 × 170 m; Marco Zero de 200 × 200 para uns 175 × 175 m. As outras ficam.
   Confira viatura, avenida, vagas, surgimento, arena, chefe e lotação depois de mexer.
2. **Linhas de combo**: ao menos **4 por fase**, ligando de 5 a 8 elementos (rampa → trilho → borda → bowl → gap), com
   distância certa para a janela do combo e para as linhas de trilho da etapa 04. Nomeie cada uma; a primeira vez rende bônus.
3. **Três alturas** com ida e volta: chão, meio, alto. Ao menos dois atalhos por fase que só se alcançam **deslizando**.
4. **3 ou 4 lugares para entrar por fase**, com espaço para a câmera, saída clara e algo para achar (latinhas, cura, cofre,
   esconderijo, piada). Zumbis conseguem entrar e sair; ninguém fica preso.
5. **Coisas que quebram**: triplique, com estilhaço e som, usando pool.
6. **Coisas que acontecem sozinhas** (3 a 5 por fase, uma a cada 20 a 40 s, com aviso se causarem dano).
7. **Decoração sempre do tema do lugar.** Objeto genérico que se repete de uma fase para outra não vale. Ao menos **12
   adereços próprios por fase**, com variações de cor, ângulo e estrago, e **uma imagem forte** que só existe ali.

| Fase | Entrar | Acontece sozinho | Adereços próprios |
|---|---|---|---|
| Pista Velha | padaria, garagem, quadra coberta, telhado do bar | alarme de carro que atrai zumbis, pombos, varal caindo, portão batendo | pipa no fio, cadeira de praia na calçada, banca de jornal, gol de chinelo |
| Pizzaria | câmara fria, escritório, estoque, forro | forno cospe fogo, pilha de caixas cai, letreiro falha | rolos de massa, sacos de farinha que estouram, caixas empilhadas, motos |
| Metrô | cabine, bilheteria, vagão, túnel de serviço | catraca gira, painel solta faísca, vento do trem levanta jornal | bancos, mapa de linhas inventado, carrinho de pipoca, máquina de recarga |
| Glub Park | vestiário, cozinha do quiosque, casa de máquinas | balde vira, boia escapa, som da festa volta sozinho | boias, cadeiras, placas de regra absurda, chinelos perdidos |
| Usina | sala de controle, laboratório, vestiário, duto | cano estoura, esteira liga, luz de alerta | jalecos, latas sem rótulo, quadro de "dias sem acidente: 0" |
| Marco Zero | loja de skate destruída, ônibus tombado, metrô exposto | placa cai, poste apaga, chão afunda um pouco | barracas, fotos queimadas, restos de **todas** as fases anteriores |

8. **Cartazes da Glub com o Pro Morto vivo e sorrindo** em todas as fases, cada vez mais rasgados: a história depende
   deles (etapa 13). Personagem inventado, sem lembrar skatista real.
9. Zumbis do lugar em situações (sentado no balcão, preso na catraca, dentro da boia) antes de perceberem você.

**Leitura**: o que é usável tem borda clara ou desgaste de uso; o que é só cenário fica mais apagado. A densidade não pode
esconder aviso de ataque nem criar canto que prende o skate.

**Desempenho**: tudo repetido em `MultiMeshInstance3D`, detalhes pequenos somem à distância, luzes no orçamento de
`LuzesProximas`. Meça cada fase, na qualidade média e lotação cheia; não pode ficar mais lenta que antes.

## Parte C — Entrada da fase

O painel preto (`HUD._cartao`, montado em `_montar_cartao()`) tampa a fase e cobre o relógio. Remova.

Crie `scripts/fases/entrada_da_fase.gd`: **passeio de câmera de uns 3 s**, em dois ou três planos, que mostra a imagem forte
do lugar, passa pelo nome e termina **exatamente** na câmera do jogador, sem corte seco.

O nome é um **objeto 3D do próprio lugar**, só com número e nome:

- **Pista Velha**: muro pichado, tinta ainda escorrendo · **Pizzaria 24h**: letreiro de neon que falha
- **Metrô Linha Final**: placa de estação balançando · **Glub Park**: portal na boca do mascote, luzes piscando
- **Usina Nuclear**: placa de perigo enferrujada · **Marco Zero**: placa de rua torta saindo da cratera

Zumbis, relógio, tutorial e entrada do jogador **parados** até acabar; qualquer tecla pula. HUD e avisos só entram depois.
Descrição e metas saem daqui: as metas ficam no tapume do mapa e **na pausa** (acrescente). Vale nas pistas bônus, em
versão de 1,5 s. "Reduzir efeitos" usa um plano só.

## Testes

- Mapa de vazios: menos de 3% das células andáveis acima de 3 s em cada fase.
- Todas as linhas podem ser feitas por simulação ou por checagem de distância e altura.
- Navegação: zumbi chega ao jogador em todos os lugares para entrar; nenhum ponto prende o skate (varredura por simulação).
- Entrada: tempo parado, pulo por tecla, câmera final idêntica à do jogador, nenhum painel antigo.
- Partida simulada completa nas 6 fases.

## Capturas

Vista de cima antes e depois das 6 fases; imagem forte de cada; as 6 entradas em 3 quadros.
