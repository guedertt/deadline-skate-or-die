extends CasoDeTeste
## v4: opções padrão (lo-fi desligado), ícones de pixel para tudo o que aparece na tela e as
## dicas da página de pausa.


func teste_lofi_vem_desligado() -> void:
	var script := load("res://scripts/sistemas/gerenciador_de_configuracoes.gd") as GDScript
	var opcoes: Node = script.new()
	verificar(opcoes.get("estilo") == EstiloVisual.PS1 and opcoes.get("filtro_retro") == false, "O visual lo-fi deve vir desligado num jogo novo")
	verificar(int(script.get_script_constant_map().get("VERSAO_OPCOES", 0)) >= 4, "Arquivos de opções antigos devem migrar (lo-fi desligado)")
	opcoes.free()


## v6.3: lo-fi vai para o estilo Lo-fi, o resto para o PS1; a qualidade antiga vira a predefinição de mesmo nome.
func teste_migracao_do_video() -> void:
	var script := load("res://scripts/sistemas/gerenciador_de_configuracoes.gd") as GDScript
	for caso: Array in [[5, true, 0, 0], [5, false, 2, 1], [3, true, 1, 1]]:
		var cfg := ConfigFile.new()
		cfg.set_value("opcoes", "versao", caso[0])
		cfg.set_value("opcoes", "filtro_retro", caso[1])
		cfg.set_value("opcoes", "qualidade", caso[2])
		cfg.set_value("opcoes", "tela_cheia", true)
		cfg.set_value("opcoes", "volume_musica", 0.31)
		var opcoes: Node = script.new()
		opcoes._qualidade_cfg.load(Constantes.ARQUIVO_QUALIDADE)
		opcoes.ler(cfg)
		verificar_igual(opcoes.estilo, caso[3], "Estilo de quem vinha da versão %d" % caso[0])
		verificar_igual(opcoes.predefinicao, caso[2], "A qualidade vira a predefinição de mesmo nome")
		verificar_igual(opcoes.sombras, caso[2], "Com os níveis dela")
		verificar(opcoes.modo_de_tela == 1 and is_equal_approx(opcoes.volume_musica, 0.31), "Tela cheia e volume continuam")
		opcoes.free()
	# Arquivo novo: nada é migrado de novo.
	var salvo := ConfigFile.new()
	salvo.set_value("opcoes", "versao", int(script.get_script_constant_map()["VERSAO_OPCOES"]))
	salvo.set_value("opcoes", "estilo", 2)
	salvo.set_value("opcoes", "predefinicao", 4)
	salvo.set_value("opcoes", "sombras", 3)
	var novas: Node = script.new()
	novas.ler(salvo)
	verificar(novas.estilo == 2 and novas.predefinicao == 4 and novas.sombras == 3, "As opções novas voltam como foram salvas")
	novas.free()


func teste_toda_melhoria_tem_icone_pixel() -> void:
	for m in BancoDeDados.melhorias():
		var melhoria := m as DadosDaMelhoria
		var nome := {"_cura": "cura", "_latinhas": "latinhas"}.get(String(melhoria.id), String(melhoria.id)) as String
		verificar(TemaDaInterface.existe_icone_pixel("melhoria_" + nome),
			"Melhoria %s deve ter ícone de pixel" % melhoria.id)


func teste_dicas_da_pausa() -> void:
	verificar(MenuDePausa.DICAS.size() >= 5, "A página de pausa deve ter várias dicas")
	for dica: String in MenuDePausa.DICAS:
		verificar(dica.length() < 110, "Dica curta o bastante para caber na folha: %s" % dica)
