extends SceneTree
## Abre o jogo com um salvamento antigo (copiado por jogador_antigo.sh para uma pasta temporária) e confere que nada
## se perde: carrega, compara, abre a loja, continua a corrida, grava, recarrega e compara de novo.

const LISTAS := ["conquistas", "pecas", "personagens"]
var _pasta := OS.get_environment("PASTA_FOTOS")
var _nome := OS.get_environment("NOME")
var _ruins := 0


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("jornada_bode"):
		push_error("Só roda com APPDATA numa pasta temporária 'jornada_bode'.")
		quit(1)
		return
	_comecar.call_deferred()


func _comecar() -> void:
	await _esperar(0.5)
	var salvamento := root.get_node("Salvamento")
	var antigo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("SALVAMENTO")))
	_comparar(antigo, salvamento.dados, "ao carregar")
	change_scene_to_file("res://cenas/menus/menu_principal.tscn")
	await _esperar(4.0)
	await _foto("loja")
	var menu = current_scene.get_node("Interface/Menu")
	# As telas da 6.2 abrem com o que a pessoa já tinha.
	for tela: String in ["conquistas", "desbloqueios", "estatisticas"]:
		menu._abrir("res://scripts/interfaces/tela_de_%s.gd" % tela)
		await _esperar(3.0)
		await _foto(tela)
		menu._sobreposicao.queue_free()
		await _esperar(0.4)
	if antigo.get("corrida_salva", {}).is_empty():
		menu._abrir_selecao()
		await _esperar(2.5)
		await _foto("selecao")
	else:
		menu._continuar()
		await _esperar(6.0)
		print(_nome, ": continuou em ", current_scene.scene_file_path.get_file(), " nó ", root.get_node("Corrida").no_do_mapa, " nível ", root.get_node("Corrida").nivel, " concluídos ", root.get_node("Corrida").nos_concluidos)
		await _foto("mapa")
	salvamento.salvar()
	salvamento.carregar()
	_comparar(antigo, salvamento.dados, "depois de gravar e abrir de novo")
	print(_nome, ": fitas ", (salvamento.dados["fitas"] as Array).size(), " conquistas ", (salvamento.dados["conquistas"] as Array).size())
	print(_nome, ": fases vencidas ", salvamento.dados["fases_vencidas"], " estrelas ", salvamento.dados["estrelas"], " latinhas ", salvamento.dados["latinhas"])
	print(_nome, ": ", "NADA SE PERDEU" if _ruins == 0 else "PROBLEMAS: %d" % _ruins)
	quit()


func _comparar(antigo: Dictionary, novo: Dictionary, quando: String) -> void:
	for lista: String in LISTAS:
		for id in antigo.get(lista, []):
			_conferir((novo[lista] as Array).has(id), "%s: perdeu %s de %s" % [quando, id, lista])
	_conferir(int(novo["latinhas"]) >= int(antigo.get("latinhas", 0)) + int(antigo.get("parafusos", 0)), "%s: latinhas" % quando)
	_conferir((novo["recordes"] as Array).size() == (antigo.get("recordes", []) as Array).size(), "%s: recordes" % quando)
	_conferir(novo["personagem_selecionado"] == antigo.get("personagem_selecionado", "bode"), "%s: skatista escolhido" % quando)
	for id in antigo.get("melhorias_permanentes", {}):
		_conferir(int(novo["melhorias_permanentes"].get(id, 0)) == int(antigo["melhorias_permanentes"][id]), "%s: oficina %s" % [quando, id])
	for tipo in antigo.get("equipados", {}):
		_conferir(novo["equipados"][tipo] == antigo["equipados"][tipo], "%s: peça equipada %s" % [quando, tipo])
	# Toda manobra que uma conquista antiga liberava continua liberada (vira fita).
	for id in antigo.get("conquistas", []):
		for alvo: String in root.get_node("Salvamento").FITAS_ATE_A_V8.get(String(id), []):
			_conferir((novo["fitas"] as Array).has(alvo), "%s: perdeu a fita %s" % [quando, alvo])
	for id in novo["estrelas"]:
		var melhor := 0
		for d in novo["estrelas_por_dificuldade"].get(id, {}).values():
			melhor = maxi(melhor, int(d))
		_conferir(melhor == int(novo["estrelas"][id]), "%s: estrelas por dificuldade de %s" % [quando, id])
	var estrelas := 0
	for id in antigo.get("estrelas", {}):
		estrelas += int(antigo["estrelas"][id])
	var agora := 0
	for id in novo["estrelas"]:
		agora += int(novo["estrelas"][id])
	_conferir(agora == estrelas, "%s: estrelas %d → %d" % [quando, estrelas, agora])
	for chave in antigo.get("estatisticas", {}):
		if chave in ["parafusos_totais", "maior_fase"]:
			continue
		_conferir(float(novo["estatisticas"].get(chave, -1)) >= float(int(antigo["estatisticas"][chave])), "%s: estatística %s" % [quando, chave])


func _conferir(certo: bool, texto: String) -> void:
	if not certo:
		_ruins += 1
		print(_nome, ": RUIM ", texto)


func _esperar(segundos: float) -> void:
	await create_timer(segundos, true, false, true).timeout


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(_pasta.path_join("antigo_%s_%s.png" % [_nome, nome]))
