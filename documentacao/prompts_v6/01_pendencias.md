# Etapa 01 — Pendências da 5.0.0

Fora o ícone, não mude nada do jogo nesta etapa.

1. **Commit na `main`**: versione `documentacao/prompt_para_outra_ia.md` e a pasta `documentacao/prompts_v6/` junto com
   as alterações pendentes de `CLAUDE.md` e `README.md`. Só commit local, sem push.
2. **Medição de partida**: rode todos os testes e anote em `PROGRESSO.md` o total, as falhas e o tempo. Se algo já
   falhar, registre: essa é a base de comparação das próximas etapas.
3. **Zerar o save inteiro** (autorizado e pedido pelo dono): ele quer recomeçar como jogador novo.
   - Confira se o jogo está fechado. **Se estiver aberto**, não feche e não espere: anote e tente de novo na etapa 15.
   - Mova (não apague) `%APPDATA%\Godot\app_userdata\DEADLINE- SKATE OR DIE\salvamento.json` para
     `salvamento_antes_da_v6_AAAA-MM-DD.json`, na mesma pasta. Confira que a cópia abre e é um JSON válido.
   - Não crie um save à mão: sem o arquivo, o jogo começa com `_dados_padrao()`. Some tudo, inclusive `mapa_liberado`, latinhas,
     peças, skatistas, conquistas e recordes. **Mantenha `configuracoes.cfg`** (volume, vídeo e teclas).
   - Faça isso **uma vez só**. Se o dono já tiver jogado depois, não zere de novo.
4. **Ícone do executável: um bode em pixel art.** Hoje o `.exe` sai com o ícone padrão do Godot, porque o `export_presets.cfg`
   tem `application/icon=""` e `application/modify_resources=false`. O `recursos/icones/icone.svg` é outro desenho, sem o bode.
   - É um **desenho novo, pixelado, feito à mão pixel a pixel**, no estilo dos ícones do jogo. O bode 3D da abertura
     (`ModeloDoBode`, `scripts/sistemas/inicializacao.gd`) é só **inspiração**: não renderize o modelo 3D nem reduza uma captura
     dele. Quem vê o ícone e depois abre o jogo deve sentir que é o mesmo símbolo.
   - Mantenha o que marca o bode da abertura: cabeça em três quartos, focinho comprido, chifres curvados para trás, orelhas de
     lado, barbicha, **olhos vermelhos brilhando**, pelo claro encardido, um toque de luz vermelha de um lado e verde ácido do outro.
   - Cara de mau e engraçado, trash, sem terror. Paleta curta (até 12 cores), contorno escuro de 1 pixel, sombra em blocos, sem
     degradê, sem suavização, sem texto. Fundo transparente, com a cabeça ocupando uns 90% do quadro.
   - Crie `ferramentas/gerar_icone_do_jogo.py` em Python puro, como `gerar_icones_pixel.py`: o desenho fica numa grade de cores no
     código, e o script salva os PNGs e monta o `.ico`.
   - **Dois desenhos**: um de 32 × 32 e um próprio de 16 × 16, mais simples (chifres, olhos e barbicha). Gere 64, 128 e 256 px
     ampliando o de 32 por múltiplos inteiros, sem filtro. Para 24 e 48 px, use o de 16 ou o de 24 ampliado, também sem pixel
     borrado ou de tamanho desigual (desenhe o de 24 à parte se precisar).
   - Faça ao menos três versões, ponha lado a lado em tamanho real sobre branco, preto e o azul da barra de tarefas, escolha a que
     melhor se lê como **bode** em 16 e 32 px (não cachorro, vaca nem diabo) e refine essa.
   - Salve `recursos/icones/icone.ico` e `icone.png` (256 px). Use o PNG em `config/icon` do `project.godot` (janela e barra de
     tarefas) e o `.ico` em `application/icon`, com `modify_resources=true`. Apague o `icone.svg` se nada mais usar.
   - Exporte de novo e confirme que o ícone **está dentro do `.exe`** (extraia do arquivo e olhe), e não só na configuração.
     Se a exportação exigir uma ferramenta externa, não instale: grave os recursos com Python puro, numa cópia, e teste. O
     Explorer guarda ícone antigo em cache; se ainda mostrar o velho, avise o dono em vez de concluir que falhou.
5. **Pasta `executavel/`** (autorizado): mova as versões 3, 4.0 e a 5.0 atual (`.exe` e `.pck`) para `executavel/antigas/`. A 5.0
   recém-exportada, já com o ícone novo, fica com o nome canônico `DEADLINE - SKATE OR DIE.exe` e o `.pck` de mesmo nome. Apague **só** o
   `.exe~RF33257ba.TMP`. Abra com `APPDATA` apontando para uma pasta temporária, confirme a versão e o ícone da janela, e feche
   apenas o processo que você abriu. Se um arquivo estiver em uso, anote e deixe para a etapa 15.
6. Tire do `CLAUDE.md` as pendências resolvidas, faça o commit e crie o ramo `v6`.

**Pronto quando:** `git status` limpo no ramo `v6`, cópia do save conferida, jogo abrindo como na primeira vez,
bode pixelado no ícone do `.exe` e da janela, e base dos testes anotada.
