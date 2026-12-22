extends CasoDeTeste
## v4: opções padrão (lo-fi desligado), ícones de pixel para tudo o que aparece na tela e as
## dicas da página de pausa.


func teste_lofi_vem_desligado() -> void:
	var script := load("res://scripts/sistemas/gerenciador_de_configuracoes.gd") as GDScript
	var opcoes: Node = script.new()
	verificar(opcoes.get("filtro_retro") == false, "O visual lo-fi deve vir desligado num jogo novo")
	verificar(int(script.get_script_constant_map().get("VERSAO_OPCOES", 0)) >= 4, "Arquivos de opções antigos devem migrar (lo-fi desligado)")
	opcoes.free()


func teste_toda_melhoria_tem_icone_pixel() -> void:
	for m in BancoDeDados.melhorias():
		var melhoria := m as DadosDaMelhoria
		var nome := {"_cura": "cura", "_latinhas": "latinhas"}.get(String(melhoria.id), String(melhoria.id)) as String
		verificar(TemaDaInterface.existe_icone_pixel("melhoria_" + nome),
			"Melhoria %s deve ter ícone de pixel" % melhoria.id)


func teste_toda_conquista_tem_icone_pixel() -> void:
	for c in BancoDeDados.conquistas():
		var conquista := c as DadosDaConquista
		verificar(TemaDaInterface.existe_icone_pixel("conquista_" + String(conquista.id)),
			"Conquista %s deve ter ícone de pixel" % conquista.id)


func teste_dicas_da_pausa() -> void:
	verificar(MenuDePausa.DICAS.size() >= 5, "A página de pausa deve ter várias dicas")
	for dica: String in MenuDePausa.DICAS:
		verificar(dica.length() < 110, "Dica curta o bastante para caber na folha: %s" % dica)
