extends CasoDeTeste
## Interface de sucata: botões de tábua/placa, teclas 3D, guia de comandos e as opções novas.


func teste_todo_estado_do_botao_usa_a_mesma_peca() -> void:
	for tipo: int in TemaDaInterface.TipoDeBotao.values():
		var b := TemaDaInterface.botao("TESTE", func(): pass, 24, tipo)
		var esperada: int = TemaDaInterface.PECA_DO_TIPO[tipo]
		for estado: String in TemaDaInterface.ESTADOS_DO_BOTAO:
			var estilo := b.get_theme_stylebox(estado)
			verificar(b.has_theme_stylebox_override(estado), "Tipo %d: estado %s sem estilo próprio" % [tipo, estado])
			verificar_igual(estilo.get_meta("peca", -1), esperada, "Tipo %d: estado %s mudou de material" % [tipo, estado])
		b.free()


func teste_tema_global_nao_cai_no_padrao() -> void:
	var tema := TemaDaInterface.tema()
	for classe in ["Button", "OptionButton"]:
		for estado: String in TemaDaInterface.ESTADOS_DO_BOTAO:
			verificar(tema.has_stylebox(estado, classe) and tema.get_stylebox(estado, classe).has_meta("peca"),
				"%s/%s sem peça de sucata no tema" % [classe, estado])


func teste_texto_cabe_no_botao() -> void:
	for texto in ["OK", "SIM", "CONFIGURAÇÕES", "ABANDONAR CORRIDA", "REINICIAR A CORRIDA DO COMEÇO"]:
		for tipo: int in TemaDaInterface.TipoDeBotao.values():
			var b := TemaDaInterface.botao(texto, func(): pass, 26, tipo)
			b.theme = TemaDaInterface.tema()
			(Engine.get_main_loop() as SceneTree).root.get_node("Configuracoes").add_child(b)
			var minimo := b.get_combined_minimum_size()
			var fonte := b.get_theme_font("font")
			var letra := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 26)
			verificar(minimo.x >= letra.x + 30.0, "'%s' vaza na largura (%s < %s)" % [texto, minimo.x, letra.x])
			verificar(minimo.y >= fonte.get_ascent(26) + 8.0, "'%s' corta na altura" % texto)
			verificar(minimo.x < 1280.0, "'%s' passa da tela" % texto)
			b.free()


func teste_tecla_para_toda_acao() -> void:
	var cfg := ConfigFile.new()
	cfg.load("res://configuracoes/controles/controles_padrao.cfg")
	var secao := ""
	for s in cfg.get_sections():
		if cfg.has_section_key(s, "pausar") and cfg.get_value(s, "pausar") is Array:
			secao = s
	verificar(secao != "", "Seção das ações não encontrada")
	for acao in cfg.get_section_keys(secao):
		for controle in [false, true]:
			var s := TeclaDeSucata.simbolo_da_acao(acao, controle)
			verificar(s.has("texto") or s.has("seta") or s.has("sinal"), "%s sem símbolo (controle=%s)" % [acao, controle])
			verificar(String(s.get("texto", "")) != "?", "%s mostra ? (controle=%s)" % [acao, controle])
		var t := TemaDaInterface.tecla(acao, 40.0)
		verificar(t.custom_minimum_size.x >= 40.0 and t.custom_minimum_size.y == 40.0, "Tecla de %s com tamanho errado" % acao)
		t.free()


func teste_tecla_troca_com_o_dispositivo_e_afunda() -> void:
	var t := TemaDaInterface.tecla("pular", 40.0)
	var raiz := (Engine.get_main_loop() as SceneTree).root
	raiz.add_child.call_deferred(t)
	Configuracoes.usando_controle = false
	t.atualizar()
	verificar_igual(t.simbolo.get("texto"), "ESPAÇO", "Pular no teclado")
	Configuracoes.usando_controle = true
	t.atualizar()
	verificar_igual(t.simbolo.get("texto"), "A", "Pular no controle")
	Configuracoes.usando_controle = false
	t.definir_apertada(true)
	verificar(t.apertada, "A tecla não afundou")
	t.queue_free()


## Nenhum texto do tutorial ou das dicas tem tecla escrita à mão: vale a redefinida e a do controle.
func teste_textos_seguem_as_teclas_redefinidas() -> void:
	var frases: Array = Tutorial.PASSOS.map(func(p: Dictionary) -> String: return p["texto"]) + Array(MenuDePausa.DICAS)
	for frase: String in frases:
		for controle: bool in [false, true]:
			Configuracoes.usando_controle = controle
			var pronta := TeclaDeSucata.com_teclas(frase)
			verificar(not pronta.contains("{") and not pronta.contains("?  ") and not pronta.begins_with("?"), "Tecla sem nome: %s" % pronta)
		for escrita: String in ["ESPAÇO", "SHIFT", "CTRL", "Ctrl", "TAB "]:
			verificar(not frase.contains(escrita), "Tecla escrita à mão (%s): %s" % [escrita, frase])
	Configuracoes.usando_controle = false
	var antes := InputMap.action_get_events("derrapar")
	InputMap.action_erase_events("derrapar")
	var nova := InputEventKey.new()
	nova.physical_keycode = KEY_P
	InputMap.action_add_event("derrapar", nova)
	verificar(TeclaDeSucata.com_teclas("{derrapar} derrapa").begins_with("P "), "A frase usa a tecla redefinida")
	InputMap.action_erase_events("derrapar")
	for e in antes:
		InputMap.action_add_event("derrapar", e)
	verificar(TeclaDeSucata.com_teclas("{derrapar} derrapa").begins_with("Q "), "E volta para a padrão")


func teste_entrada_do_controle_avisa_a_interface() -> void:
	var avisos: Array = []
	var ouvir := func(c: bool) -> void: avisos.append(c)
	Eventos.dispositivo_alterado.connect(ouvir)
	Configuracoes.usando_controle = false
	var botao := InputEventJoypadButton.new()
	botao.pressed = true
	Configuracoes._input(botao)
	Configuracoes._input(botao)
	var tecla := InputEventKey.new()
	tecla.pressed = true
	Configuracoes._input(tecla)
	Eventos.dispositivo_alterado.disconnect(ouvir)
	verificar_igual(avisos, [true, false], "Troca de dispositivo")


func teste_opcoes_novas_sao_salvas() -> void:
	for opcao in ["reduzir_efeitos", "avisos_na_tela"]:
		verificar(opcao in Configuracoes.OPCOES, "Opção %s não é salva" % opcao)
	var antes := Configuracoes.reduzir_efeitos
	Configuracoes.reduzir_efeitos = false
	var cheio := Configuracoes.forca_do_tremor()
	Configuracoes.reduzir_efeitos = true
	verificar(Configuracoes.forca_do_tremor() <= cheio * 0.5, "Reduzir efeitos não reduz o tremor")
	Configuracoes.reduzir_efeitos = antes


# --- Madeira com volume (6.1) --------------------------------------------------------------------------
func _contraste(a: Color, b: Color) -> float:
	var la := a.srgb_to_linear()
	var lb := b.srgb_to_linear()
	var ya := 0.2126 * la.r + 0.7152 * la.g + 0.0722 * la.b
	var yb := 0.2126 * lb.r + 0.7152 * lb.g + 0.0722 * lb.b
	return (maxf(ya, yb) + 0.05) / (minf(ya, yb) + 0.05)


func teste_letra_contrasta_com_a_peca() -> void:
	for par: Array in [[Sucata3D.Peca.TABUA, Constantes.COR_PAPEL], [Sucata3D.Peca.TABUA_PINTADA, TemaDaInterface.COR_DA_LETRA_PRINCIPAL], [Sucata3D.Peca.PLACA, Constantes.COR_PAPEL]]:
		var c := _contraste(Madeira3D.cor_da_frente(par[0]), par[1])
		verificar(c >= 4.5, "Peça %d: letra com contraste %.2f (mínimo 4,5)" % [par[0], c])


func teste_letra_em_volume_ou_pintada() -> void:
	verificar(Madeira3D.letra_em_volume("JOGAR", 26), "Palavra curta e grande devia ser em volume")
	verificar(not Madeira3D.letra_em_volume("JOGAR", 21), "Letra pequena devia ser pintada")
	verificar(Madeira3D.letra_em_volume("ABANDONAR CORRID", 22), "16 letras ainda são em volume")
	verificar(not Madeira3D.letra_em_volume("ABANDONAR CORRIDA", 30), "Mais de 16 letras devia ser pintado")


## Toda letra da peça cabe na área do texto, com acento, cedilha e as fontes que os botões usam.
func teste_letra_cabe_na_tabua() -> void:
	for fonte: Font in [TemaDaInterface.fonte_titulo(), TemaDaInterface.fonte_pixo(), TemaDaInterface.fonte_texto()]:
		for texto in ["NÃO", "CONFIGURAÇÕES", "AÇÃO", "SALVAR E SAIR", "REINICIAR A CORRIDA DO COMEÇO", "8 0 Q R"]:
			for corpo: int in [18, 24, 34]:
				var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
				for sobra: float in [40.0, -largura * 0.25]:  # com folga e apertado de propósito
					var area := Rect2(30, 9, largura + sobra, corpo * 1.4)
					var p := Madeira3D.criar(Sucata3D.Peca.TABUA, area.size + Vector2(60, 22), 7, {"texto": texto, "fonte": fonte, "corpo": corpo,
						"cor": Constantes.COR_PAPEL, "alinhamento": HORIZONTAL_ALIGNMENT_CENTER, "area": area}, true)
					var letras := p.find_children("*", "MeshInstance3D", true, false).filter(func(n: Node) -> bool: return (n as MeshInstance3D).mesh is TextMesh)
					verificar(not letras.is_empty(), "%s sem letra na peça" % texto)
					for l: MeshInstance3D in letras:
						var medida := l.mesh.get_aabb().size.x * l.scale.x
						verificar(medida > 1.0 and medida <= area.size.x + 2.0, "%s (%d): letra com %.0f numa área de %.0f" % [texto, corpo, medida, area.size.x])
					p.free()


func teste_pose_da_tabua_e_leve_e_repetivel() -> void:
	for semente in 40:
		var a := Madeira3D.criar(Sucata3D.Peca.TABUA, Vector2(280, 60), semente, {}, true)
		var b := Madeira3D.criar(Sucata3D.Peca.TABUA, Vector2(280, 60), semente, {}, true)
		var desvio := a.repouso - Madeira3D.CAMERA
		verificar(absf(desvio.x) <= 4.01 and absf(desvio.y) <= 6.01, "Semente %d vira demais: %s" % [semente, desvio])
		verificar_igual(a.repouso, b.repouso, "A mesma tábua mudou de pose")
		verificar(a.espessura >= 8.0, "Tábua fina: %.1f" % a.espessura)
		a.free()
		b.free()


## O texto continua no botão; sem tela, é ele mesmo quem o desenha.
func teste_texto_continua_no_botao() -> void:
	var b := TemaDaInterface.botao("JOGAR", func(): pass, 26)
	verificar_igual(b.text, "JOGAR", "Texto do botão")
	verificar(b.get_theme_color("font_color").a > 0.9, "Sem tela, o botão tem de desenhar o próprio texto")
	TemaDaInterface.pintar_principal(b, false)
	verificar_igual(b.text, "JOGAR", "Texto depois de repintar")
	b.free()
