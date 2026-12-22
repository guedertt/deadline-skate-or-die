class_name TelaDeEstatisticas
extends Control
## Estatísticas gerais (em blocos com ícone e número grande), estrelas por fase e ranking local
## de pontuações (recordes salvos).

const BLOCOS := [
	["ZUMBIS ABATIDOS", "abates", "skull", Constantes.COR_VERDE_ACIDO],
	["NA MÃO", "abates_a_pe", "hand", Constantes.COR_VERMELHO],
	["MANOBRAS", "manobras", "arrow_rotate", Constantes.COR_CONCRETO_CLARO],
	["GRINDS", "grinds", "tag_infinite", Constantes.COR_CONCRETO_CLARO],
	["MAIOR COMBO", "melhor_combo", "extra_corrente", Constantes.COR_PAPEL],
	["MAIOR SEQUÊNCIA A PÉ", "melhor_sequencia_a_pe", "dice_sword", Constantes.COR_VERMELHO],
	["COMBOS ESPECIAIS", "combos_especiais", "fire", Constantes.COR_VERMELHO],
	["CHEFES", "chefes", "crown_b", Constantes.COR_VERMELHO],
	["MINICHEFES", "minichefes", "crown_a", Constantes.COR_VERMELHO],
	["ELITES", "elites", "dice_skull", Constantes.COR_CONCRETO_CLARO],
	["CORRIDAS", "corridas", "flag_triangle", Constantes.COR_PAPEL],
	["MORTES", "mortes", "suit_hearts_broken", Constantes.COR_PAPEL],
	["FASES CONCLUÍDAS", "fases_concluidas", "structure_tower", Constantes.COR_PAPEL],
	["CICLOS COMPLETOS", "vitorias", "award", Constantes.COR_PAPEL],
	["LATINHAS GANHAS", "latinhas_totais", "latinha", Constantes.COR_VERDE_ACIDO],
	["TEMPO JOGADO", "tempo_jogado", "hourglass", Constantes.COR_CONCRETO_CLARO],
]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	add_child(TemaDaInterface.fundo_pixo(0.95, 91))
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 28)
	add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	margem.add_child(coluna)
	var topo := HBoxContainer.new()
	coluna.add_child(topo)
	var titulo := TemaDaInterface.titulo_pixo("ESTATÍSTICAS", 60, Constantes.COR_CIANO)
	titulo.rotation = deg_to_rad(-2.0)
	topo.add_child(titulo)
	var vao := Control.new()
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(vao)
	var voltar := TemaDaInterface.botao("VOLTAR", queue_free, 22)
	voltar.custom_minimum_size = Vector2(200, 52)
	voltar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(voltar)
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 22)
	colunas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(colunas)
	colunas.add_child(_blocos_gerais())
	colunas.add_child(_bloco_fases_e_recordes())
	voltar.grab_focus.call_deferred()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		queue_free()


func _blocos_gerais() -> Control:
	var grade := GridContainer.new()
	grade.columns = 4
	grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grade.add_theme_constant_override("h_separation", 10)
	grade.add_theme_constant_override("v_separation", 10)
	for b in BLOCOS:
		var valor = Salvamento.estatistica(b[1])
		var numero := 0.0 if valor == null else float(valor)
		var texto := FuncoesAuxiliares.formatar_numero(int(numero))
		if b[1] == "tempo_jogado":
			texto = "%dh%02d" % [int(numero / 3600.0), int(fmod(numero, 3600.0) / 60.0)]
		elif b[1] in ["melhor_combo", "melhor_sequencia_a_pe"]:
			texto = "x" + texto
		var cor: Color = b[3]
		var painel := PanelContainer.new()
		painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		painel.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(Color(0.11, 0.11, 0.11, 0.95), Constantes.COR_TINTA, 3, 5, 0.05, 10))
		var c := VBoxContainer.new()
		c.add_theme_constant_override("separation", 0)
		painel.add_child(c)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		c.add_child(linha)
		linha.add_child(TemaDaInterface.icone(b[2], 32, cor))
		linha.add_child(TemaDaInterface.rotulo_pixo(texto, 32, cor, 6))
		c.add_child(TemaDaInterface.rotulo_marcador(b[0], 13, Constantes.COR_TEXTO, 4))
		grade.add_child(painel)
	return grade


func _bloco_fases_e_recordes() -> Control:
	var painel := TemaDaInterface.painel(Color(0.11, 0.11, 0.11, 0.95))
	painel.custom_minimum_size = Vector2(420, 0)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	painel.add_child(coluna)
	coluna.add_child(TemaDaInterface.rotulo_pixo("ESTRELAS", 28, Constantes.COR_AMARELO, 6))
	for f in BancoDeDados.fases():
		var fase := f as DadosDaFase
		var linha := HBoxContainer.new()
		var nome := TemaDaInterface.rotulo("%d. %s" % [fase.indice + 1, fase.nome.to_upper()], 18, Constantes.COR_TEXTO, true, 4)
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(nome)
		linha.add_child(TemaDaInterface.rotulo(TemaDaInterface.estrelas_texto(Salvamento.estrelas_da_fase(fase.id)), 22, Constantes.COR_AMARELO, true, 4))
		coluna.add_child(linha)
	coluna.add_child(TemaDaInterface.espacador(10))
	coluna.add_child(TemaDaInterface.rotulo_pixo("RANKING", 28, Constantes.COR_ROSA, 6))
	var recordes := Salvamento.recordes()
	if recordes.is_empty():
		coluna.add_child(TemaDaInterface.rotulo_marcador("nenhuma corrida ainda. vai dropar!", 16, Constantes.COR_TEXTO_SECUNDARIO, 4))
	var cores_podio := [Constantes.COR_AMARELO, Color(0.85, 0.88, 0.92), Color(0.9, 0.55, 0.3)]
	for i in recordes.size():
		var r: Dictionary = recordes[i]
		var personagem := BancoDeDados.personagem(StringName(String(r.get("personagem", ""))))
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		linha.add_child(TemaDaInterface.selo("%dº" % (i + 1), cores_podio[i] if i < 3 else Color(0.41, 0.41, 0.4), 15))
		var pontos := TemaDaInterface.rotulo(FuncoesAuxiliares.formatar_numero(int(r.get("pontos", 0))), 20, Color.WHITE if i >= 3 else cores_podio[i], true, 4)
		pontos.custom_minimum_size = Vector2(110, 0)
		linha.add_child(pontos)
		var info := TemaDaInterface.rotulo("%s • %s • %s" % [personagem.nome if personagem else "?", String(r.get("fase", "?")),
			BancoDeDados.dificuldade(String(r.get("dificuldade", ""))).nome], 14, Constantes.COR_TEXTO_SECUNDARIO, false, 3)
		info.clip_text = true
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(info)
		coluna.add_child(linha)
	return painel
