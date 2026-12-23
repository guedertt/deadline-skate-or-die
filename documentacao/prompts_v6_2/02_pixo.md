# Etapa 02 — Pixo de verdade na parede

O dono: "esses pixes espalhados pelo mapa estão muito feios, tem que ser literalmente um pixe na parede mesmo"
(captura `capturas/pixo_pista_velha.png`).

**Por que está feio:** `ConstrutorDeCenario.grafite()` (`scripts/fases/construtor_de_cenario.gd`, ~40 chamadas) e o muro de
taguear (`scripts/fases/interativo.gd`) usam `Label3D`: texto que flutua na frente da parede como etiqueta, fonte de grafite
redonda com contorno preto de desenho animado, "respingos" que são 5 caixinhas e escorridos que são palitos retos. A tinta não
pega o tijolo, a borda é limpa demais.

## 1. Técnica

- Troque o `Label3D` por **`Decal`** (projeção que pinta por cima da superfície embaixo) com **textura gerada por código** e
  guardada em cache por texto+estilo: borda borrada de spray, névoa de tinta em volta, falhas onde o jato passou rápido, leve
  acúmulo nas curvas. O tijolo, a sombra e a luz da fase aparecem através da tinta.
- Exceção à regra "texto nunca dentro de textura" do mestre da v6: **pixo é cenário, não interface**, então pode (e deve) ser
  pintado na textura. Interface continua com `Label`.
- Use a fonte original `pixo_bode.ttf` (`ferramentas/gerar_fonte_pixo.py`) para pixação; para o bomb, uma fonte própria de letra
  gorda gerada no mesmo estilo (ou a Sedgwick Ave, OFL, já no projeto) desenhada sem o contorno grosso atual.
- Desempenho: Decals têm custo; limite por fase, cache de textura, e meça com `peso_da_fase` (até +5% no tempo por quadro).

## 2. Estilo

- **Pixação paulistana na maioria**: letra alta, reta, angulosa, de uma cor (quase sempre preto; às vezes vermelho, branco ou
  prata), sem contorno nem preenchimento, em fileiras.
- **Grafite "bomb" colorido só em poucos muros grandes** (o nome da fase, um ou dois por fase).
- **Escorrido**: poucos, finos, tortos, só onde a tinta acumulou (fim de traço vertical, letra grande).
- **Camadas**: pixo velho desbotado por baixo, pixo novo por cima, atropelo (um pixo riscado por cima de outro) e retângulo de
  tinta cinza da prefeitura cobrindo um pedaço.
- **Lugares**: muros, portas de aço de loja, viaduto, vagão do metrô, caixa d'água e **topo dos prédios** (pixo de escalada, do
  jeito clássico de São Paulo), em cada fase onde existirem. Fases exóticas também: no Glub Park, Usina e Marco Zero, o pixo
  conta que gente passou por ali.

## 3. Textos

- As 16 frases de `FRASES_GRAFITE` continuam.
- **Cada um dos 5 skatistas tem a sua tag** (assinatura de pixador, combinando com o nome e o jeito: Bode, Rata, Tijolo, Corre,
  Marrom), espalhada pelas fases como marca de território (a da Rata mais no Metrô, por exemplo).
- **3 ou 4 turmas rivais inventadas**, nome em português e letra própria, cada uma "dona" de uma ou duas fases. Só cenário, não
  entram na história. Registre os nomes e onde aparecem em `sistemas.md`.

## 4. Muro de taguear

- O pixo é **pintado traço por traço**, na **tag do skatista em uso**, numa **mini cutscene de ~2 s**: a câmera aproxima e mostra o
  skatista pixando (chacoalha a lata, braço acompanha o traço, névoa de tinta saindo). Som de chacoalhar e chiado gerados em
  `ferramentas/gerar_audio.py`. Não dá para pular.
- Durante ela: zumbis **param de andar e de atacar**, mas continuam se mexendo parados (balançam, rosnam); o **relógio da fase e o
  do Sufoco param**; o skatista fica **invulnerável**, inclusive a tiro e poça que já estavam no ar. No fim, câmera e tudo voltam.
- **Com o chefe vivo o muro não funciona** (mostra que está bloqueado); no Sufoco funciona normal.
- Recompensa igual à de hoje (XP, +750 pontos, Multiplicador de Rua): as metas medidas na 6.1 não mudam.
- "DA VEZ: KICKFLIP ×3" no alto do muro vira pixo pintado com spray; as setas da manobra ficam como **tecla 3D** (`TeclaDeSucata`)
  coladas na parede, sem flutuar.
- "Reduzir efeitos" diminui a névoa e o tremor, mas mantém a cutscene.

## 5. Letreiros do mapa de ilhas

Não viram pixo. Os letreiros soltos de `IlhaDoMapa.letra()` ("PISTA VELHA", "LINHA FINAL", "PIZZARIA 24H", "MARCO ZERO",
"PERIGO: TRABALHO", "SHOW", "LOJA DO SEU ZÉ") viram **objeto de verdade conforme o lugar**: luminoso na pizzaria, placa de estação
no metrô, placa de obra na usina, letra pintada na parede ou letreiro de metal onde fizer sentido. Nada flutuando. O nome em spray
do tapume (`tapume_da_fase.gd`) usa o pixo novo (Decal sobre a madeira).

## Testes

Nenhum `Label3D` de pixo nas fases nem no muro; cada fase tem pixo, bomb, tag de skatista e turma rival; nenhum Decal atravessa
porta, rampa ou personagem; durante a cutscene nenhum zumbi chega mais perto, nenhum dano entra e o relógio não anda; muro
bloqueado com chefe vivo; recompensa igual; letreiros do mapa sem `Label3D` flutuante.

## Capturas

Folha das 6 fases, de perto e de longe (muro, porta de aço, topo de prédio), a mini cutscene em 4 quadros, e as 6 ilhas do mapa.
Compare com `capturas/pixo_pista_velha.png`: tem que parecer tinta na parede.
