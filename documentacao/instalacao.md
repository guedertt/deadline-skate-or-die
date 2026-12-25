# Instalação e execução

## Requisitos

| Item | Mínimo | Recomendado |
|---|---|---|
| Sistema | Windows 10 64 bits | Windows 11 64 bits |
| Godot | 4.8 (versão padrão, não .NET) | 4.8 estável |
| Placa de vídeo | Compatível com Vulkan 1.0 (Forward+) | Qualquer GPU dedicada dos últimos 8 anos |
| Python (opcional) | 3.10 | 3.12+ — só para os geradores de `ferramentas/` |

## 1. Instalar o Godot

**Opção A — winget (Windows):**

```powershell
winget install GodotEngine.GodotEngine
```

**Opção B — site oficial:** baixe o Godot 4.8 em <https://godotengine.org/download> e descompacte em
qualquer pasta (o Godot não precisa de instalação).

## 2. Abrir o projeto

Se o projeto veio do GitHub, clone antes (`git clone <endereço do repositório> bode`). O cache
`.godot/` e o executável não vão para o repositório: são recriados na primeira importação e na exportação.

1. Abra o Godot.
2. No Gerenciador de Projetos, clique em **Importar**.
3. Selecione `bode/project.godot` e confirme em **Importar e editar**.
4. Na primeira abertura o Godot cria a pasta `.godot/` (cache de importação) e importa modelos 3D,
   texturas, fontes, ícones e áudios. Isso leva cerca de um minuto e só acontece uma vez.

## 3. Executar

- **No editor:** pressione **F5** (ou o botão ▶ no canto superior direito).
- **Linha de comando** (dentro da pasta `bode/`):

```bash
godot --path .
```

> Se o executável não estiver no PATH, use o caminho completo, por exemplo
> `"C:\caminho\Godot_v4.8-stable_win64.exe" --path .`

## 4. Executar os testes

```bash
godot --headless --path . res://testes/executar_testes.tscn             # completo, num processo só
godot --headless --path . res://testes/executar_testes.tscn -- --rapido  # sem a partida simulada (~10 s)
GODOT=<Godot console> ferramentas/qa/testes.sh                            # completo, em paralelo (~3 min)
```

O código de saída é `0` se todos os testes passarem e `1` caso contrário. Os testes **não** gravam
o salvamento do jogador.

## 5. Gerar um executável para Windows (opcional)

O projeto já tem o preset **Windows Desktop** em `export_presets.cfg`. Ele exporta para
`executavel/` (pasta com `.gdignore`, ignorada pelo editor e pelo `.gitignore`), deixa de fora
`testes/` e `ferramentas/` e inclui os arquivos `.cfg` de `configuracoes/`, que não são recursos
e seriam esquecidos sem esse filtro.

O executável em `executavel/` é a **exportação final** (modelo de exportação oficial *release* da 4.8):
`DEADLINE - SKATE OR DIE 6.3.exe` + `DEADLINE - SKATE OR DIE 6.3.pck`, que precisam ficar juntos e com o mesmo nome.

**Gerar de novo:**

1. Modelos de exportação da 4.8 instalados em `%APPDATA%\Godot\export_templates\4.8.stable\`
   (no editor: **Editor → Gerenciar Modelos de Exportação → Baixar e instalar**; basta ter os
   arquivos `windows_release_x86_64.exe` e `windows_debug_x86_64.exe` e o `version.txt`).
2. **Projeto → Exportar… → Windows Desktop → Exportar Projeto** (desmarque "Exportar com
   depuração"), ou pela linha de comando:
   `godot --headless --path . --export-release "Windows Desktop" "executavel/DEADLINE - SKATE OR DIE 6.3.exe"`.

Na exportação o Godot converte os `.tres` para binário e guarda a conversão em `.godot/exported/`.
O jogo valida os dados ao abrir (`Validacoes.validar_tudo`, que inclui "toda manobra e golpe tem uma
conquista que o libera"); se o executável mostrar "Em breve." no lugar de COMO LIBERAR ou acusar
problemas de validação, apague `.godot/exported/` e exporte de novo. Listas exportadas
(`PackedStringArray`) são declaradas com `PackedStringArray()`, nunca `= []`.

**Sem os modelos de exportação.** Exporte só o pacote (`--export-pack "Windows Desktop"
"executavel/DEADLINE - SKATE OR DIE.pck"`) e copie o executável do próprio Godot com o mesmo nome
do `.pck` ao lado: ele funciona como lançador (maior, com ícone do Godot e verificações de depuração).

O jogo exportado usa o mesmo salvamento do editor (veja abaixo).

## 5b. Gerar o APK para Android (opcional)

`ferramentas/exportar_celular.sh`. O que precisa estar instalado e onde fica a chave: [celular.md](celular.md#gerar-o-apk).

## 6. Regenerar conteúdo (opcional, Python)

Os dados, as cenas, o áudio, o atlas de texturas, os ícones extras e a fonte Pixo Bode são produzidos
por scripts em Python (só biblioteca padrão):

```bash
python ferramentas/gerar_dados.py              # dados/*.tres (manobras, golpes, conquistas, inimigos, fases...)
python ferramentas/gerar_cenas.py              # cenas/**/*.tscn
python ferramentas/gerar_audio.py              # audio/**/*.wav (tudo)
python ferramentas/gerar_audio.py efeitos      # só efeitos, interface e ambiente
python ferramentas/gerar_audio.py musicas      # só músicas
python ferramentas/gerar_audio.py trilha       # só a trilha das fases, chefes e Sufoco
python ferramentas/gerar_texturas.py           # recursos/texturas/atlas_cenario.png
python ferramentas/gerar_icones.py             # ícones extras em recursos/interface/icones/
python ferramentas/gerar_fonte_pixo.py         # recursos/fontes/pixo_bode.ttf
```

As bibliotecas de animação são convertidas pelo próprio Godot:

```bash
godot --headless --path . -s res://ferramentas/importar_animacoes.gd   # recursos/animacoes/*.res
```

Depois de regenerar, abra o editor (ou rode `godot --headless --path . --import`) para reimportar.

## Onde ficam os arquivos do jogador

| Arquivo | Conteúdo |
|---|---|
| `user://salvamento.json` | Latinhas, peças, desbloqueios, conquistas, estrelas, estatísticas, recordes, tutorial e corrida em andamento |
| `user://configuracoes.cfg` | Volume, vídeo, sensibilidade, opções de jogo e teclas redefinidas |

No Windows, `user://` é `%APPDATA%\Godot\app_userdata\DEADLINE- SKATE OR DIE\`.
Para começar do zero, apague `salvamento.json` (as configurações são preservadas).

## Problemas comuns

| Sintoma | Solução |
|---|---|
| "Your video card drivers seem not to support Vulkan" | Atualize o driver de vídeo. Como alternativa, rode com `--rendering-method gl_compatibility` (alguns efeitos ficam mais simples). |
| Desempenho baixo | **Configurações → Vídeo**: **Detectar para mim**, ou a predefinição "Baixa" (sem sombras, menos partículas e luzes; a luta é a mesma). Se preciso, baixe a escala de imagem. |
| Textos com fonte comum em vez da pixação | Os arquivos de `recursos/fontes/` não foram importados. Abra o projeto no editor (ou rode `--import`) uma vez. |
| Mouse "preso" na janela | É o modo de câmera durante a partida. **ESC** pausa e libera o cursor. |
