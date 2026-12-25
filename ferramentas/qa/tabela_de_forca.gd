extends SceneTree
## Régua de força: calcula com o código real quantos golpes cada zumbi aguenta e quanto dura cada
## chefe, por fase e montagem, e grava documentacao/tabela_de_forca.md. Uso (na raiz):
##   MODO=depois   "$GODOT" --headless --path . -s ferramentas/qa/tabela_de_forca.gd
## DIFICULDADE=role,quebrada,deadline escolhe as tabelas (ou a da partida); SO_MOSTRAR=1 não grava.
##   MODO=partida FASE=0 "$GODOT" --headless --path . -s ferramentas/qa/tabela_de_forca.gd
##   MODO=shapes MEDIDAS=arquivo.jsonl ...   compara os shapes (partidas de medir_pontos.sh com SHAPE=id)
##   MODO=fitas MEDIDAS=arquivo.jsonl ...    quanto o efeito próprio de cada manobra feriu nessas partidas
## "antes", "depois", "shapes" e "fitas" trocam só a própria parte do arquivo. "partida" põe um robô para jogar a
## fase de verdade e imprime nível por minuto, abates, dano e segundos de chefe (CHEFE=1).

const ARQUIVO := "res://documentacao/tabela_de_forca.md"
var _quadros := 0


func _process(_delta: float) -> bool:
	_quadros += 1
	if _quadros == 3:
		_comecar()
	return false


func _comecar() -> void:
	var salvamento := root.get_node("Salvamento")
	salvamento.gravacao_ativa = false
	salvamento.dados = salvamento._dados_padrao()
	salvamento.dados["tutorial_concluido"] = true
	var modo := OS.get_environment("MODO")
	if modo == "partida":
		_partida()
		return
	var regua = load("res://testes/regua_de_forca.gd")
	var parte := ""
	if modo == "shapes":
		parte = _shapes(OS.get_environment("MEDIDAS"))
	elif modo == "fitas":
		parte = _fitas(OS.get_environment("MEDIDAS"))
	elif modo == "antes":
		parte = regua.em_markdown(regua.calcular(), "Antes (v5, medida em 22/12/2026)")
	else:
		for d: String in (OS.get_environment("DIFICULDADE") if OS.get_environment("DIFICULDADE") != "" else "quebrada,role,deadline").split(","):
			var nome: String = {"role": "Rolê", "quebrada": "Quebrada", "deadline": "Deadline"}[d]
			parte += regua.em_markdown(regua.calcular(d), "Depois (v6.3), dificuldade %s" % nome, regua.no_limite(d)) + "\n"
	if OS.get_environment("SO_MOSTRAR") != "":
		print(parte)
		quit()
		return
	_gravar(modo, parte)
	print(parte)
	quit()


func _gravar(modo: String, parte: String) -> void:
	var texto := FileAccess.get_file_as_string(ARQUIVO) if FileAccess.file_exists(ARQUIVO) else ""
	var partes := {"antes": "", "depois": "", "shapes": "", "fitas": ""}
	for chave: String in partes:
		var a := texto.find("<!-- %s -->" % chave)
		var b := texto.find("<!-- fim %s -->" % chave)
		if a >= 0 and b > a:
			partes[chave] = texto.substr(a, b - a).trim_prefix("<!-- %s -->" % chave).strip_edges()
	partes[modo] = parte.strip_edges()
	var saida := """# Tabela de força

Gerada por `ferramentas/qa/tabela_de_forca.gd` com o código real do jogo (não edite à mão). Cada número é a mediana
de 9 corridas sorteadas. Montagem **fraca** = cartas ao acaso; **média** = metade das cartas pensando em dano;
**boa** = sempre a melhor carta de dano. Golpes contados sem combo, sem crítico e sem poderes.
"""
	for chave: String in ["depois", "shapes", "fitas", "antes"]:
		if partes[chave] != "":
			saida += "\n<!-- %s -->\n%s\n<!-- fim %s -->\n" % [chave, partes[chave], chave]
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	f.store_string(saida)
	f.close()


## Quanto cada shape com efeito pesa: o bônus de dano da peça e a parte do dano que o efeito causou de verdade.
func _shapes(arquivo: String) -> String:
	var banco = load("res://scripts/utilidades/banco_de_dados.gd")
	var saida := "## Shapes com efeito\n\nUma partida inteira do robô bom na Pista Velha com cada um. O efeito para em 8% do dano do skatista.\n\n"
	saida += "| Shape | Raridade | Dano da peça | Vida | Vezes que o efeito agiu | Dano do efeito |\n|---|---|---|---|---|---|\n"
	for linha in FileAccess.get_file_as_string(arquivo).split("\n", false):
		var m: Dictionary = JSON.parse_string(linha)
		var c = banco.componente(StringName(m["shape"]))
		if c == null or c.efeito == "":
			continue
		saida += "| %s | %s | %+d%% | %+d | %d | %s%% |\n" % [c.nome, c.nome_da_raridade(), roundi(float(c.atributos.get("mult_dano", 0.0)) * 100.0), int(c.atributos.get("vida_maxima", 0.0)),
			int(m["usos_do_shape"]), ("%.1f" % (100.0 * float(m["dano_do_shape"]) / maxf(float(m["dano_do_skatista"]), 1.0))).replace(".", ",")]
	return saida


## Efeito próprio das manobras: o dano da manobra e o do efeito dela, somados nas partidas medidas.
func _fitas(arquivo: String) -> String:
	var banco = load("res://scripts/utilidades/banco_de_dados.gd")
	var da_fita := {}
	var do_efeito := {}
	var partidas := 0
	for linha in FileAccess.get_file_as_string(arquivo).split("\n", false):
		var m: Dictionary = JSON.parse_string(linha)
		partidas += 1
		for par: Array in [[da_fita, m["dano_da_fita"]], [do_efeito, m["dano_do_efeito"]]]:
			for alvo: String in par[1]:
				par[0][alvo] = float(par[0].get(alvo, 0.0)) + float(par[1][alvo])
	var saida := "## Efeito próprio das manobras (6.2)\n\nO robô bom em %d partidas (fases 1, 3 e 6). O efeito de cada manobra para em 8%% do que ela feriu; quem não aparece com dano só empurra, puxa, prende ou ajuda o skatista. O dano da manobra conta o golpe inteiro, mesmo quando o zumbi morre com muito menos; por isso a parte do efeito parece menor do que se sente, principalmente nas últimas fases.\n\n" % partidas
	saida += "| Manobra | O que o efeito faz | Dano da manobra | Dano do efeito |\n|---|---|---|---|\n"
	for m in banco.manobras():
		var alvo := "manobra:%s" % m.id
		if da_fita.has(alvo):
			saida += "| %s | %s | %d | %s%% |\n" % [m.nome, m.efeito_texto, int(da_fita[alvo]), ("%.1f" % (100.0 * float(do_efeito.get(alvo, 0.0)) / maxf(da_fita[alvo], 1.0))).replace(".", ",")]
	return saida


func salvar_dificuldade(id: String) -> void:
	root.get_node("Salvamento").dados["dificuldade"] = id


func _partida() -> void:
	load("res://scripts/chefes/apresentacao_de_chefe.gd").ativa = false
	var robo = load("res://testes/partida_simulada.gd").new()
	robo.politica = OS.get_environment("MONTAGEM") if OS.get_environment("MONTAGEM") != "" else "media"
	var indice := int(OS.get_environment("FASE"))
	var nivel := maxi(int(OS.get_environment("NIVEL")), 1)
	robo.limite = float(OS.get_environment("LIMITE")) if OS.get_environment("LIMITE") != "" else 360.0
	if OS.get_environment("DIFICULDADE") != "":
		salvar_dificuldade(OS.get_environment("DIFICULDADE"))
	robo.com_chefe = OS.get_environment("CHEFE") != ""
	root.add_child(robo)
	current_scene = robo
	var melhorias := {}
	if nivel > 1:
		var regua = load("res://testes/regua_de_forca.gd")
		root.get_node("Corrida").personagem_id = "bode"
		var por_fase: Array = []
		for i in indice + 1:
			por_fase.append(int(nivel / float(indice + 1)))
		melhorias = regua.montar(robo.politica, por_fase, 104)
	# 30 passos por segundo bastam para medir ritmo e cortam o tempo pela metade.
	Engine.physics_ticks_per_second = 30
	Engine.max_physics_steps_per_frame = 64
	Engine.time_scale = 12.0
	robo.iniciar(indice, melhorias, nivel)
	if robo.com_chefe:
		robo.jogo.tempo = robo.jogo.fase.duracao - 1.0
		robo.limite = robo.jogo.fase.duracao + 400.0
	var medidas: Dictionary = await robo.terminou
	print("MEDIDAS fase=%d %s" % [indice, JSON.stringify(medidas)])
	Engine.time_scale = 1.0
	quit()
