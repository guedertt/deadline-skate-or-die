# Modelos — personagens

| Pasta | Conteúdo | Licença |
|---|---|---|
| `base/` | *Universal Base Characters* (versão gratuita) — corpos masculino e feminino com esqueleto — Quaternius. Na v4 só o **esqueleto** é usado (as animações da biblioteca continuam valendo); a malha original fica escondida | CC0 (`Licenca_Quaternius_CC0.txt`) |
| `cabelos/` | Cabelos, barba e sobrancelhas do mesmo pacote. **Sem uso desde a v4** (os cabelos agora são geométricos); mantidos com a licença | CC0 |

Os 5 skatistas, os zumbis e os chefes são montados por `scripts/visual/modelo_humanoide.gd` sobre o
esqueleto desses corpos:

- **Corpo de boneco geométrico** (`scripts/visual/corpo_geometrico.gd`): uma única malha com pele
  presa aos ossos, feita de sólidos facetados — tronco, mangas, calça baggy, tênis grosso, cabeça
  grande, cabelo e acessórios (gorro, boné, bandana, fone, moicano, bag de entrega...). Os humanos
  são simétricos e organizados; os zumbis usam a mesma linguagem, mas tortos e assimétricos
  (pescoço torto, mandíbula deslocada, braços de tamanhos diferentes, roupa rasgada, feridas).
- **Cor e traços do rosto** pintados pelo shader `recursos/shaders/boneco.gdshader` (tecido, pele,
  jeans, estampa, olhos, feridas), sem texturas.
- **Peças das melhorias e dos poderes** (capacete, joelheiras, chifres, boombox, máscara...) em
  `scripts/jogador/visual_das_melhorias.gd`.
- Aparência, atributos, passiva, movimento e poder exclusivos de cada skatista: `dados/personagens/*.tres`.
