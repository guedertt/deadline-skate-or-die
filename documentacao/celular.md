# Versão de celular (Android)

É o mesmo jogo e o mesmo projeto: fases, chefes, cutscenes, salvamento e números são iguais. O que muda no celular são os controles na tela,
o tamanho de alguns botões e o ajuste inicial de vídeo.

## Instalar no celular

1. No celular, abra a página **Releases** do repositório e baixe o `.apk`.
2. Toque no arquivo baixado. O Android pede para permitir a instalação por esse aplicativo (navegador ou Arquivos): permita e toque em **Instalar**.
3. Se o Play Protect avisar que não conhece o desenvolvedor, escolha **Instalar mesmo assim**. O aviso aparece porque o jogo não veio da Play Store.

Precisa de Android 64 bits (arm64) com Vulkan. O jogo não pede nenhuma permissão e funciona sem internet. O salvamento fica no celular, separado do salvamento do PC;
desinstalar o jogo apaga o salvamento.

## Controles na tela

| Onde | No skate | A pé |
|---|---|---|
| Lado esquerdo, arrastar | rema e vira; até a borda, rema forte | anda; até a borda, corre |
| Botão maior | OLLIE | PULO |
| Os três em volta | FLIP, GIRO, GRIND | SOCO, CHUTE, SHAPE |
| DERRAPA / ROLA | derrapa (um instante sem levar dano) | rolamento |
| FREIO | freia | não aparece |
| DESCER / SKATE | sai do skate | sobe no skate |
| MALDITA | aparece com combo de 10 ou mais e a manobra liberada | não aparece |
| Botão comprido | aparece perto de baú, máquina, morador | igual |
| Área vazia, arrastar | gira a câmera | igual |
| Alto da tela | GOLPES, ITENS, MENU | igual |

- **Manobra**: direção na mão esquerda, botão na direita. Dedo para a esquerda e FLIP = Kickflip. Para repetir a seta, volte o dedo ao meio e saia de novo.
- **Menus**: toque direto. Listas rolam com o dedo; na Garagem, dois dedos aproximam a peça.
- **Voltar do Android** é o ESC. Sair do aplicativo pausa a fase e salva.
- **Controle Bluetooth**: ligou, os botões da tela somem. Tocou na tela, eles voltam.
- **Configurações → Toque**: tamanho dos botões e quanto eles aparecem.

## Vídeo

Começa na predefinição leve: imagem 3D a 75% e 60 quadros por segundo. A aba Vídeo muda tudo. O estilo Bonito perde no celular o que o renderizador móvel do Godot não faz
(reflexo na tela, névoa volumétrica e sombra de contato).

## Como funciona no código

- `scripts/toque/controles_de_toque.gd` (autoload `Toque`) dá um dono a cada dedo: botão, direcional ou câmera. Os botões apertam **as mesmas ações do teclado**
  (`InputEventAction`), então nenhuma regra do jogo tem versão de celular. `BotaoDeToque` e `DirecionalDeToque` são as peças.
- `Configuracoes.no_celular()` diz se é celular; `Configuracoes.usando_toque` diz se a pessoa está usando o dedo.
- `BaseFixa` põe 16:9 com faixas nas telas montadas sobre cena 3D (golpes, conquistas, oficina, recordes, mochila).
- **Testar no PC**: `TOQUE=1` faz o jogo achar que está no celular. `TOQUE=1 RES=1600x720 ROTEIRO=toque ferramentas/qa/foto_jogo.sh` tira as fotos.
- Testes: `testes/interface/teste_toque.gd`.

## Gerar o APK

Em `%APPDATA%\Godot`: `java-sdk-17` (Java 17), `android-sdk` (`platform-tools`, `build-tools/36.1.0`, `platforms/android-36`, `cmdline-tools/latest`) e os modelos
`android_release.apk` e `android_debug.apk` em `export_templates\4.8.stable`. Depois:

```bash
GODOT=<Godot console> ferramentas/exportar_celular.sh      # sai em executavel/
```

**A chave de assinatura** fica em `%APPDATA%\Godot\keystores` (`deadline_celular.keystore` e o arquivo da senha), fora do projeto e do git. Guarde uma cópia dos dois
em lugar seguro: sem eles, uma versão nova não instala por cima da antiga. A cada versão nova, aumente `version/code` em `export_presets.cfg`.

## O que não foi testado

Só rodou no Android virtual (Android 14) e no PC com toque simulado. Falta celular de verdade: desempenho, calor, bateria e conforto dos botões na mão.
