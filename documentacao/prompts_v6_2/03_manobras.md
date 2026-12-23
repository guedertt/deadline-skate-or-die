# Etapa 03 — Manobras que o jogador percebe, busca e quer usar

O dono: "a pessoa não sabe que liberou manobras novas e não tem estímulo para usar elas; tem que ter algo que diferencia, tem que
ser mais visível quando liberar, e uma por uma, talvez dificultando mais conseguir; quando ganhar, mostrar na tela como ela é".

**Hoje:** começa com Ollie, 50-50 e Soco; o resto sai de conquistas por estatística geral (`dados/conquistas/`,
`Salvamento.verificar_conquistas`), quase sempre 2 ou 3 de uma vez; ao conquistar, só um aviso no HUD. Ver a tabela em
`documentacao/controles.md`. Vale para manobras **e golpes a pé**.

## 1. Formas de conseguir (uma manobra ou golpe por vez, sempre)

| Classe | Forma |
|---|---|
| 1 Fácil e 2 Média | **desafio da própria manobra**, ligado a manobras que o jogador já tem (ex.: Kickflip pede "acerte 15 Ollies com combo de 3 ou mais"; Hardflip pede "Kickflip e Pop Shove-it no mesmo combo, 10 vezes") — as manobras formam uma árvore |
| 3 Difícil | desafio **ou fita escondida** num lugar difícil de uma fase (alto de prédio, fim de linha de corrimão, atrás de saída secreta) |
| 4 Especialista | fita escondida **ou vencer uma pista bônus** (uma por pista) |
| 5 Lendária | **queda de chefe** (o chefe derrotado solta a fita) |
| 6 Maldita | exclusiva do skatista, como já é |

- **Cerca de 1 em cada 4 manobras sai de conquista**, em todas as classes menos Lendária, sempre de uma conquista que combina
  (Trilheiro → Boardslide; Combo de Vinte → uma de giro). As outras conquistas param de liberar manobra e golpe, mas continuam
  dando latinhas, skatistas e (etapa 04 usa) **algumas peças raras e épicas do skate** — uma por conquista, combinando com o tema
  (Exterminador → shape de caveira). Peças lendárias continuam de chefe e segredo.
- Golpes a pé seguem a mesma régua: básicos por desafio, os fortes por fita escondida ou chefe.
- Fita escondida é um objeto 3D (fita VHS girando, com brilho fraco), pego ao passar; conta mesmo se o jogador morrer depois.
- **Ritmo**: Fáceis e Médias nas 2 primeiras fases; Difíceis e Especialistas no meio; Lendárias só depois de vencer chefes; tudo
  liberado por volta do segundo ciclo. Prove com os robôs de `ferramentas/qa/partidas.sh` (simule quando cada uma sairia).
- Tudo em dados (`dados/manobras`, conquistas, desafios), gerado por `ferramentas/gerar_dados*.py`: mude o gerador.
- **Save do dono**: o que ele já liberou continua liberado.

## 2. Mostrar a liberação

- **Na hora**: aviso grande e curto, sem pausar ("FITA NOVA: HARDFLIP"), no lugar de prêmio da `CentralDeAvisos`, sem tampar o
  terço central.
- **No fim da fase** (tela de resultado), a apresentação completa: **a fita VHS cai na filmadora** (`filmadora.gd` +
  `EstudioDeManobra`) e roda a manobra com o skatista e o shape atuais, as teclas acendendo, normal e câmera lenta, **uma fita por
  vez**; o jogador confirma e ela vai para a estante (`PrateleiraDeFitas`).
- Na pausa e na estante: a **"próxima fita"** — qual manobra está perto de sair, como se consegue e quanto falta (ex.: "HARDFLIP:
  Kickflip + Pop Shove-it no mesmo combo · 6 / 10"; fita escondida: "na Pizzaria, lá no alto"). Mostre de 1 a 3, sem poluir.
- Sem lembrete de teclas no HUD durante a fase.

## 3. O que diferencia

- **Cada manobra e golpe ganha um efeito próprio pequeno no combate**, além do papel da família, combinando com a família e com o
  nome (ex.: Hardflip atravessa o primeiro zumbi e acerta o de trás; Varial puxa os zumbis um pouco para o meio; Impossible
  enrola o skate e prende um zumbi por 0,5 s). Invente todos, documente numa tabela em `sistemas.md` e na ficha da fita.
- **Teto de força** como o dos shapes: cada efeito no máximo ~8% do dano da manobra numa partida; meça com o robô bom
  (`tabela_de_forca.gd`) e registre em `documentacao/tabela_de_forca.md`. As metas de estrelas não mudam.
- **Visual próprio reconhecível de longe**: cor/forma do rastro, forma da onda de impacto, faísca — sem brigar com os efeitos por
  classe (`efeitos_de_manobra.gd`). "Reduzir efeitos" respeitado.
- Sem "manobra quente" e sem mexer na Manobra da Vez: o efeito próprio é o estímulo.

## 4. Domínio

Bronze, prata e ouro pelo uso (números por classe, em dados). **Só visual**: o efeito próprio fica mais bonito e a fita muda de
cor na estante. Nenhum bônus de força. Aviso curto ao subir de domínio.

## Testes

Cada manobra e golpe tem exatamente uma forma de conseguir; nenhuma liberação solta duas de uma vez; Lendária só por chefe;
desafio conta só o que pede; fita escondida alcançável (robô chega lá); aviso sem pausar; fitas no fim da fase uma por vez;
"próxima fita" bate com o progresso; efeito próprio ≤ 8%; domínio sem bônus; save antigo mantém o que tinha.

## Capturas

Aviso na hora, a filmadora no fim da fase com duas fitas novas, a "próxima fita" na pausa, uma fita escondida em 3 fases, e 6
manobras de famílias diferentes mostrando o visual próprio.
